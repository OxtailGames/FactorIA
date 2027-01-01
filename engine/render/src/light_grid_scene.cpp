#include "light_grid_scene.h"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <limits>
#include <tuple>

#include "fa/core/log.h"

namespace fa::render {
namespace {

// A total order whatever the floats hold: who it is, its triangles and where they stand. The pieces of a voxel volume share
// the entity and the matrix, and the draw lists bring them in an order that follows the camera.
auto identity(const GridGlow& g) {
    return std::tuple(g.entity, g.part, std::bit_cast<std::array<std::uint32_t, 16>>(g.model.m), g.geometry->serial);
}

float order_distance(const GridGlow& g) {
    return std::isfinite(g.distance) ? g.distance : std::numeric_limits<float>::max();
}

}  // namespace

void LightGridScene::submit(const DVec3& origin, const Vec3& camera) {
    std::vector<GridGlow>& glows = input.glows;
    std::size_t triangles = 0;
    for (const GridGlow& g : glows) triangles += g.geometry->triangles.size();
    leftOut_ = 0;
    // More than the grid takes: the nearest stay, so that the thousands of triangles of the others cost nothing.
    if (glows.size() > kLightGridMaxEmitters || triangles > kLightGridMaxTriangles) {
        std::sort(glows.begin(), glows.end(), [](const GridGlow& a, const GridGlow& b) {
            const float x = order_distance(a), y = order_distance(b);
            return x < y || (x == y && identity(a) < identity(b));
        });
        std::size_t kept = 0, keptTriangles = 0;
        for (std::size_t i = 0; i < glows.size(); ++i) {
            const std::size_t n = glows[i].geometry->triangles.size();
            if (kept >= kLightGridMaxEmitters || keptTriangles + n > kLightGridMaxTriangles) continue;
            glows[kept++] = glows[i];
            keptTriangles += n;
        }
        leftOut_ = std::uint32_t(glows.size() - kept);
        glows.resize(kept);
    }
    // The order of the draw lists follows the camera; the grid's input must not, or it would be built again as it turns.
    std::sort(glows.begin(), glows.end(),
              [](const GridGlow& a, const GridGlow& b) { return identity(a) < identity(b); });

    std::uint64_t hash = 0xcbf29ce484222325ull;
    const auto mix = [&hash](const void* data, std::size_t bytes) {
        const unsigned char* p = static_cast<const unsigned char*>(data);
        std::size_t i = 0;
        for (; i + 8 <= bytes; i += 8) {
            std::uint64_t w;
            std::memcpy(&w, p + i, 8);
            hash = (hash ^ w) * 0x100000001b3ull;
            hash ^= hash >> 29;
        }
        for (; i < bytes; ++i) hash = (hash ^ p[i]) * 0x100000001b3ull;
    };
    static_assert(sizeof(GridLight) == 112 && sizeof(DVec3) == 24, "no padding: compared as bytes");
    mix(input.lights.data(), input.lights.size() * sizeof(GridLight));
    for (const GridGlow& g : glows) {
        const std::uint32_t side = g.twoSided ? 1u : 0u;
        mix(&g.entity, sizeof g.entity);
        mix(&g.geometry->serial, sizeof g.geometry->serial);
        mix(&g.part, sizeof g.part);
        mix(&side, sizeof side);
        mix(&g.radiance, sizeof g.radiance);
        mix(g.model.m, sizeof g.model.m);
    }
    mix(&origin, sizeof origin);
    // Past the cap on lights the grid chooses by the camera's distance.
    if (input.lights.size() + glows.size() > kLightGridMaxLights) mix(&camera, sizeof camera);
    live_ = true;
    if (filled_ && hash == inputHash_) {
        for (std::size_t i = 0; i < glows.size() && i < glowLights_.size(); ++i) glows[i].light = glowLights_[i];
        return;
    }
    inputHash_ = hash;
    filled_ = true;
    ++fills_;

    grid.begin();
    for (const GridLight& l : input.lights) grid.add(l);
    glowLights_.clear();
    for (const GridGlow& g : glows) {
        const Mat4& m = g.model;
        // A mirrored transform turns the winding over, and with it the side a one-sided emitter lights.
        const bool mirrored =
            dot(cross(m.transform_dir({1, 0, 0}), m.transform_dir({0, 1, 0})), m.transform_dir({0, 0, 1})) < 0.0f;
        placed_.clear();
        for (const GridTriangle& t : g.geometry->triangles) {
            GridTriangle w{m.transform_point(t.a), m.transform_point(t.b), m.transform_point(t.c), t.factor};
            if (mirrored) std::swap(w.b, w.c);
            placed_.push_back(w);
        }
        glowLights_.push_back(grid.add_emitter(g.entity, g.radiance, g.twoSided, placed_));
    }
    update(origin, camera);
    // From "which input light" to "which light of the grid" (-1: refused, or past a cap).
    const std::span<const std::uint32_t> order = grid.light_order();
    gridOf_.clear();
    for (std::size_t n = 0; n < order.size(); ++n) {
        if (order[n] >= gridOf_.size()) gridOf_.resize(order[n] + 1, -1);
        gridOf_[order[n]] = std::int32_t(n);
    }
    for (std::size_t i = 0; i < glowLights_.size(); ++i) {
        std::int32_t& light = glowLights_[i];
        if (light >= 0) light = std::size_t(light) < gridOf_.size() ? gridOf_[std::size_t(light)] : -1;
        glows[i].light = light;
    }
}

void LightGridScene::destroy(Stream& stream) {
    if (device_ && stream.buffer.id) device_->destroy_buffer(stream.buffer);
    if (device_ && stream.staging.id) device_->destroy_buffer(stream.staging);
    stream = {};
}

void LightGridScene::forget() {
    keys_.clear();
    remap_.clear();
    serial_ += 2;
}

void LightGridScene::release() {
    if (!live_) return;
    live_ = false;
    for (Stream& s : streams_) destroy(s);
    grid.clear();
    // Assigned from new ones, which gives the memory back.
    input = LightGridInput();
    placed_ = std::vector<GridTriangle>();
    glowLights_ = std::vector<std::int32_t>();
    gridOf_ = std::vector<std::int32_t>();
    dirty_ = true;
    stagedFrame_ = ~std::uint64_t(0);
    published_ = {};
    forget();
    entriesAndRemap_ = std::vector<RtGridEntry>();
    filled_ = false;
    leftOut_ = 0;
}

bool LightGridScene::upload(gpu::CommandList& list, Stream& stream, const void* data, std::size_t bytes,
                            const char* label) {
    if (!stream.buffer.id || bytes > stream.capacity) {
        destroy(stream);
        const std::size_t capacity = std::bit_ceil(std::max<std::size_t>(bytes, 256));
        gpu::BufferDesc bd;
        bd.size = capacity;
        bd.usage.storageBuffer = true;
        bd.usage.copyDst = true;
        bd.label = label;
        stream.buffer = device_->make_buffer(bd);
        bd = {};
        bd.size = capacity;
        bd.usage.stagingBuffer = true;
        bd.usage.writeTransient = true;
        bd.usage.copySrc = true;
        bd.label = "light grid staging";
        stream.staging = device_->make_buffer(bd);
        if (device_->state(stream.buffer) != gpu::ResourceState::Valid ||
            device_->state(stream.staging) != gpu::ResourceState::Valid) {
            destroy(stream);
            return false;
        }
        stream.capacity = capacity;
    }
    if (!bytes) return true;  // nothing to read: the counts say so
    gpu::BufferWrite w;
    w.data = gpu::Range{data, bytes};
    w.buffer = stream.staging;
    list.write_buffer(w);
    gpu::BufferCopy c;
    c.src = stream.staging;
    c.dst = stream.buffer;
    c.size = bytes;
    list.copy_buffer_to_buffer(c);
    return true;
}

bool LightGridScene::record(gpu::Device& device, gpu::CommandList& list, std::uint64_t frame) {
    if (device_ && device_ != &device) {
        for (Stream& s : streams_) destroy(s);
        dirty_ = true;
        published_ = {};
        forget();
    }
    device_ = &device;
    live_ = true;
    if (!dirty_) return true;
    if (stagedFrame_ == frame) return false;  // a staging buffer is written once per frame
    stagedFrame_ = frame;
    // Other lights than the buffers hold: the table that takes an index of theirs to one of these.
    const std::span<const GridLightKey> keys = grid.light_keys();
    const bool other = !std::equal(keys.begin(), keys.end(), keys_.begin(), keys_.end());
    if (other) light_grid_remap(keys_, keys, remap_);
    const std::span<const RtGridEntry> lists = grid.entries();
    entriesAndRemap_.assign(lists.begin(), lists.end());
    for (const std::int32_t now : remap_) entriesAndRemap_.push_back({std::uint32_t(now), 0.0f});
    const std::span<const RtGridEntry> entries = entriesAndRemap_;
    const bool ok =
        upload(list, streams_[0], grid.lights().data(), grid.lights().size_bytes(), "light grid lights") &&
        upload(list, streams_[1], grid.triangles().data(), grid.triangles().size_bytes(), "light grid triangles") &&
        upload(list, streams_[2], grid.table().data(), grid.table().size_bytes(), "light grid cells") &&
        upload(list, streams_[3], entries.data(), entries.size_bytes(), "light grid entries");
    dirty_ = !ok;
    // A failed upload may have replaced some buffers and not others: what they hold is no grid.
    published_ = ok ? grid.params() : RtGridParams{};
    if (!ok) {
        forget();
    } else {
        remapOffset_ = std::uint32_t(lists.size());
        if (other) {
            keys_.assign(keys.begin(), keys.end());
            ++serial_;
        }
    }
    if (!ok && !warned_) {
        warned_ = true;
        FA_WARN(
            "render",
            "Light grid: a GPU buffer could not be made, so ray traced effects take no light from the grid until it "
            "can (it is tried again every frame). Free GPU memory: fewer lights and emissive meshes, smaller "
            "textures.");
    }
    return ok;
}

}  // namespace fa::render
