#include "geo_cache_draw.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <exception>
#include <format>

#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "morph.h"

namespace fa::render {

namespace {

constexpr int kAhead = 4;  // frames asked from the workers ahead of the one on screen
// The narrowest delta image of a track on the GPU, as a morph target's (morph.h, kMorphMinWidth).
constexpr int kMinImageWidth = kMorphMinWidth;
// Builds another world may go without drawing before its instances are freed (an editor preview, a capture).
constexpr std::uint64_t kForeignGraceBuilds = 600;
// What a job reads of a track that goes to the GPU, and what one frame copies of its upload: a frame of the game never
// waits for the whole of either. Without workers the job runs on the main thread, so it takes less.
constexpr std::uint64_t kBakeChunk = 4u << 20, kBakeChunkInline = 1u << 20;
constexpr std::uint64_t kUploadChunk = 8u << 20;
// A longer step between two drawn frames is a jump, not motion: the velocities say nothing about it.
constexpr double kMaxMotionSeconds = 0.25;

// The linear part of a frame's transform. `cofactor` takes normals: det times the inverse transpose, so it keeps them
// across the surface under a shear or a mirror once it is multiplied by the sign of det.
struct Linear {
    Vec3 x, y, z;           // columns
    Vec3 cx, cy, cz;        // columns of the cofactor matrix, with det's sign
    bool mirrored = false;  // det < 0: the triangles turn over

    explicit Linear(const Mat4& m)
        : x(m.transform_dir({1, 0, 0})), y(m.transform_dir({0, 1, 0})), z(m.transform_dir({0, 0, 1})) {
        mirrored = dot(x, cross(y, z)) < 0.0f;
        const float sign = mirrored ? -1.0f : 1.0f;
        cx = cross(y, z) * sign;
        cy = cross(z, x) * sign;
        cz = cross(x, y) * sign;
    }
    Vec3 direction(Vec3 v) const { return x * v.x + y * v.y + z * v.z; }
    Vec3 normal(Vec3 n) const {
        const Vec3 r = cx * n.x + cy * n.y + cz * n.z;
        const float l = length(r);
        return l > 0.0f ? r / l : n;  // a transform that flattens the mesh leaves no normal to compute
    }
};

bool same(const Mat4& a, const Mat4& b) { return std::memcmp(a.m, b.m, sizeof(a.m)) == 0; }

// The cache's own time that `seconds` of playback name: inside the cache, and its start when it is not a number.
double cache_time(const GeoCacheInfo& info, float seconds) {
    const double at = info.times.front() + static_cast<double>(seconds);
    if (!(at > info.times.front())) return info.times.front();
    return std::min(at, info.times.back());
}

// Any direction across the normal, for vertices whose tangent nothing reads more of.
void any_tangents(std::vector<MeshVertex>& vertices) {
    for (MeshVertex& v : vertices) {
        const Vec3 nr{v.nx, v.ny, v.nz};
        const Vec3 d = normalize(std::fabs(v.ny) < 0.9f ? cross(Vec3{0, 1, 0}, nr) : cross(Vec3{1, 0, 0}, nr));
        v.tx = d.x;
        v.ty = d.y;
        v.tz = d.z;
    }
}

// Area-weighted normals for a track that has none.
void face_normals(const std::vector<MeshVertex>& v, const std::vector<std::uint32_t>& idx, std::vector<Vec3>& out) {
    out.assign(v.size(), Vec3{});
    for (std::size_t i = 0; i + 2 < idx.size(); i += 3) {
        const MeshVertex &a = v[idx[i]], &b = v[idx[i + 1]], &c = v[idx[i + 2]];
        const Vec3 n = cross(Vec3{b.px - a.px, b.py - a.py, b.pz - a.pz}, Vec3{c.px - a.px, c.py - a.py, c.pz - a.pz});
        for (int k = 0; k < 3; ++k) out[idx[i + std::size_t(k)]] = out[idx[i + std::size_t(k)]] + n;
    }
}

void set_face_normals(std::vector<MeshVertex>& vertices, const std::vector<std::uint32_t>& indices,
                      std::vector<Vec3>& scratch) {
    face_normals(vertices, indices, scratch);
    for (std::size_t i = 0; i < vertices.size(); ++i) {
        const Vec3 f = length(scratch[i]) > 0.0f ? normalize(scratch[i]) : Vec3{0, 1, 0};
        vertices[i].nx = f.x;
        vertices[i].ny = f.y;
        vertices[i].nz = f.z;
    }
}

// One material slot's mesh over `vb` and `ib`; `key` names it in the batches.
void set_slot_parts(MeshAsset& mesh, const GeoCacheTrackInfo& t, std::size_t slot,
                    const std::vector<GeoCacheSubmesh>& submeshes, gpu::Buffer vb, gpu::Buffer ib, std::size_t vertices,
                    bool hasUvs, Vec3 lo, Vec3 hi) {
    mesh.parts.clear();
    mesh.bmin = lo;
    mesh.bmax = hi;
    ++mesh.geometryVersion;
    for (const GeoCacheSubmesh& s : submeshes) {
        if (s.material != slot || s.count == 0) continue;
        SubMesh& part = mesh.parts.emplace_back();
        part.vb = vb;
        part.ib = ib;
        part.ibOffset = static_cast<int>(s.start * sizeof(std::uint32_t));
        part.indexCount = static_cast<int>(s.count);
        part.vertexCount = static_cast<int>(vertices);
        part.bmin = lo;
        part.bmax = hi;
        part.materialName = t.materials[slot];
        part.hasUv = hasUvs;
    }
}

}  // namespace

void GeoCacheMeshes::destroy_buffers(Track& k) {
    for (gpu::Buffer* b : {&k.vb, &k.ib, &k.vbStage, &k.ibStage}) {
        if (b->id) gpu_.device().destroy_buffer(*b);
        *b = {};
    }
    k.vbCap = k.ibCap = 0;
    k.stagedFrame = 0;
}

void GeoCacheMeshes::destroy(Instance& in) {
    for (const std::unique_ptr<Track>& k : in.tracks) {
        for (const std::unique_ptr<MeshAsset>& m : k->slots)
            if (release_) release_(m.get());
        destroy_buffers(*k);
        byId_.erase(k->id);
        k->baked.reset();
        k->wanted.reset();
    }
    in.tracks.clear();
    in.cache.reset();
}

void GeoCacheMeshes::clear() {
    for (auto& [key, in] : instances_) destroy(in);
    instances_.clear();
    byId_.clear();
    for (auto& [key, b] : baked_) destroy_baked(*b);
    baked_.clear();
    overTotal_.clear();
    plans_.clear();
    stream_.clear();
    library_.clear();
}

// The frames of a cache no instance plays any more are of no use to anyone.
void GeoCacheMeshes::forget_unused(const std::vector<std::shared_ptr<const GeoCache>>& caches) {
    for (const std::shared_ptr<const GeoCache>& c : caches) {
        const bool used =
            std::any_of(instances_.begin(), instances_.end(), [&](const auto& kv) { return kv.second.cache == c; });
        if (!used) stream_.forget(*c);
    }
}

void GeoCacheMeshes::sweep(const World* world, std::uint64_t build) {
    std::vector<std::shared_ptr<const GeoCache>> gone;
    for (auto it = instances_.begin(); it != instances_.end();) {
        const bool drop =
            it->first.first == world ? it->second.seen != build : build - it->second.seen > kForeignGraceBuilds;
        if (!drop) {
            ++it;
            continue;
        }
        if (it->second.cache) gone.push_back(it->second.cache);
        destroy(it->second);
        it = instances_.erase(it);
    }
    forget_unused(gone);
    drop_unused_baked(build);
}

void GeoCacheMeshes::reload(const std::string& path) {
    library_.forget(path);
    for (auto& [key, in] : instances_)
        if (in.path == path && in.cache) stream_.forget(*in.cache);
}

// Writes vertices_ (and indices_) into the buffers of `k`, without waiting for the GPU where the frame allows a copy.
bool GeoCacheMeshes::upload(Track& k, bool indicesChanged, std::size_t vbMost, std::size_t ibMost) {
    const std::size_t vbBytes = vertices_.size() * sizeof(MeshVertex);
    const std::size_t ibBytes = indices_.size() * sizeof(std::uint32_t);
    if (vbBytes == 0 || ibBytes == 0) return false;
    const bool canCopy = gpu_.commands().pass_state() == gpu::PassState::None;
    const std::uint64_t frameTag = gpu_.frame() + 1;
    gpu_.begin_transient_writes();
    ++uploads_;
    // A staging buffer is written once per frame: a second content in one frame goes into new buffers.
    const bool fits = k.vbStage.id && vbBytes <= k.vbCap && ibBytes <= k.ibCap && k.stagedFrame != frameTag;
    gpu::Device& device = gpu_.device();
    if (!canCopy) {
        destroy_buffers(k);
        gpu::BufferDesc d;
        d.size = vbBytes;
        d.usage.vertexBuffer = true;
        d.data = gpu::Range{vertices_.data(), vbBytes};
        d.label = "geocache-vb";
        k.vb = device.make_buffer(d);
        d = {};
        d.size = ibBytes;
        d.usage.indexBuffer = true;
        d.data = gpu::Range{indices_.data(), ibBytes};
        d.label = "geocache-ib";
        k.ib = device.make_buffer(d);
        k.vbCap = vbBytes;
        k.ibCap = ibBytes;
        return k.vb.id && k.ib.id;
    }
    if (!fits) {
        destroy_buffers(k);
        k.vbCap = (std::max(vbBytes, vbMost) + 3) & ~std::size_t(3);
        k.ibCap = (std::max(ibBytes, ibMost) + 3) & ~std::size_t(3);
        gpu::BufferDesc d;
        d.size = k.vbCap;
        d.usage.vertexBuffer = true;
        d.usage.copyDst = true;
        d.label = "geocache-vb";
        k.vb = device.make_buffer(d);
        d = {};
        d.size = k.ibCap;
        d.usage.indexBuffer = true;
        d.usage.copyDst = true;
        d.label = "geocache-ib";
        k.ib = device.make_buffer(d);
        d = {};
        d.size = k.vbCap;
        d.usage.stagingBuffer = true;
        d.usage.writeTransient = true;
        d.usage.copySrc = true;
        d.label = "geocache-vb-staging";
        k.vbStage = device.make_buffer(d);
        const bool separate = device.features().separateBufferTypes;
        d.size = k.ibCap;
        d.usage.stagingBuffer = !separate;
        d.usage.stagingIndexBuffer = separate;
        d.label = "geocache-ib-staging";
        k.ibStage = device.make_buffer(d);
        indicesChanged = true;
    }
    if (!k.vb.id || !k.ib.id || !k.vbStage.id || !k.ibStage.id) {
        destroy_buffers(k);
        return false;
    }
    gpu::CommandList& list = gpu_.commands();
    auto copy = [&](gpu::Buffer stage, gpu::Buffer dst, const void* data, std::size_t bytes) {
        gpu::BufferWrite w;
        w.buffer = stage;
        w.data = gpu::Range{data, bytes};
        list.write_buffer(w);
        gpu::BufferCopy c;
        c.src = stage;
        c.dst = dst;
        c.size = bytes;
        list.copy_buffer_to_buffer(c);
    };
    copy(k.vbStage, k.vb, vertices_.data(), vbBytes);
    if (indicesChanged) copy(k.ibStage, k.ib, indices_.data(), ibBytes);
    k.stagedFrame = frameTag;
    return true;
}

const GeoCacheAnimPlan& GeoCacheMeshes::plan(const std::shared_ptr<const GeoCache>& cache, std::size_t track,
                                             bool tangents) {
    Plan& p = plans_[{cache.get(), {track, tangents}}];
    if (!p.cache) p = {cache, geometry_cache_anim_plan(*cache, track, tangents)};
    return p.plan;
}

struct GeoCacheMeshes::BakeData {
    std::shared_ptr<const GeoCache> cache;
    std::size_t track = 0;
    GeoCacheAnimPlan anim;
    bool tangents = false;
    std::size_t floats = 0;  // of the delta image
    std::atomic<bool> cancelled{false};
    // Filled by read(), one call at a time; the main thread looks between calls.
    std::size_t next = 0;  // stored frames read
    std::vector<float> deltas;
    std::vector<MeshVertex> base;  // the vertices of the first stored frame
    std::vector<std::uint32_t> indices;
    std::vector<GeoCacheSubmesh> submeshes;
    bool hasUvs = false;
    std::string error;
    // Scratch.
    GeoCacheFrame frame;
    std::vector<MeshVertex> vertices;
    std::vector<Vec3> normals;

    // Reads up to `count` more stored frames. Any thread.
    void read(std::size_t count);
};

void GeoCacheMeshes::BakeData::read(std::size_t count) {
    if (!error.empty()) return;
    const GeoCacheTrackInfo& t = cache->info().tracks[track];
    const std::size_t stride = tangents ? 3 : 2;
    const std::size_t end = next + std::min(count, anim.targetFrame.size() - next);
    deltas.resize(floats);  // here and not on the main thread: zeroing hundreds of MB takes a while
    for (; next < end && error.empty() && !cancelled.load(std::memory_order_relaxed); ++next) {
        const std::size_t k = next, f = anim.targetFrame[k];
        const auto got = cache->read_frame(track, f, frame);
        if (!got) {
            error = got.error().message;
            return;
        }
        const Mat4& m = cache->frame(track, f).transform;
        const Linear linear(m);
        const std::size_t n = frame.positions.size();
        if (k == 0 && (n == 0 || n > t.maxVertices)) error = "it has no vertices";
        if (k != 0 && n != base.size()) error = "its vertex count changes between frames";
        if (!error.empty()) return;
        const bool hasNormals = frame.normals.size() == n;
        vertices.resize(n);
        for (std::size_t i = 0; i < n; ++i) {
            const Vec3 p = m.transform_point(frame.positions[i]);
            const Vec3 normal = hasNormals ? linear.normal(frame.normals[i]) : Vec3{0, 0, 1};
            vertices[i] = {p.x, p.y, p.z, normal.x, normal.y, normal.z, 0.0f, 0.0f};
        }
        if (k == 0) {
            indices = frame.indices;
            if (anim.mirrored)
                for (std::size_t i = 0; i + 2 < indices.size(); i += 3) std::swap(indices[i + 1], indices[i + 2]);
            if (indices.empty()) {
                error = "it has no triangles";
                return;
            }
            submeshes = frame.submeshes;
            hasUvs = frame.uvs.size() == n;
        }
        // The UVs and colors are the same in every frame (the plan), and the tangents follow them.
        for (std::size_t i = 0; i < n; ++i) {
            if (hasUvs && frame.uvs.size() == n) {
                vertices[i].u = frame.uvs[i].x;
                vertices[i].v = frame.uvs[i].y;
            }
            if (frame.colors.size() == n * 4) {
                const float* c = frame.colors.data() + i * 4;
                vertices[i].color = pack_vertex_color(c[0], c[1], c[2], c[3]);
            }
        }
        if (!hasNormals) set_face_normals(vertices, indices, normals);
        if (tangents)
            generate_tangents(vertices, indices);
        else
            any_tangents(vertices);
        if (k == 0) base = vertices;
        for (std::size_t i = 0; i < n; ++i) {
            const MeshVertex &v = vertices[i], &v0 = base[i];
            float* out = deltas.data() + (k * n + i) * stride * 4;
            out[0] = v.px - v0.px;
            out[1] = v.py - v0.py;
            out[2] = v.pz - v0.pz;
            out[4] = v.nx - v0.nx;
            out[5] = v.ny - v0.ny;
            out[6] = v.nz - v0.nz;
            if (tangents) {
                out[8] = v.tx - v0.tx;
                out[9] = v.ty - v0.ty;
                out[10] = v.tz - v0.tz;
            }
        }
    }
}

std::shared_ptr<GeoCacheMeshes::Baked> GeoCacheMeshes::bake(const std::shared_ptr<const GeoCache>& cache,
                                                            std::size_t track, bool tangents, bool mustSay) {
    const TrackKey key{cache.get(), {track, tangents}};
    if (const auto it = baked_.find(key); it != baked_.end()) return it->second->failed ? nullptr : it->second;
    const GeoCacheTrackInfo& t = cache->info().tracks[track];
    const std::uint64_t need = plan(cache, track, tangents).bytes + std::uint64_t(t.maxVertices) * sizeof(MeshVertex) +
                               std::uint64_t(t.maxIndices) * sizeof(std::uint32_t);
    if (!make_room(need)) {
        // Frames of the file as it was still take room while other entities have them: nothing to say until they go.
        const bool stale = std::any_of(baked_.begin(), baked_.end(), [&](const auto& kv) {
            return kv.second->cache != cache && kv.second->cache && kv.second->cache->path() == cache->path();
        });
        if (mustSay && !stale && overTotal_.insert(key).second)
            FA_WARN("geocache",
                    "'{}', track '{}' cannot play from the GPU: the tracks held there leave no room for its {} MB in "
                    "the {} MB they may take together. It streams.",
                    cache->path(), t.name, (need >> 20) + 1, total_ >> 20);
        return nullptr;
    }
    // One that cannot be made stays here without slots, so it is tried (and reported) once.
    const std::shared_ptr<Baked> made = baked_.emplace(key, std::make_shared<Baked>()).first->second;
    made->cache = cache;
    made->anim = plan(cache, track, tangents);
    made->track = track;
    made->reserved = need;
    return start_baked(*made, track, tangents) ? made : nullptr;
}

bool GeoCacheMeshes::make_room(std::uint64_t need) {
    std::uint64_t held = 0, unused = 0;
    for (const auto& [key, b] : baked_) {
        held += b->reserved;
        if (b.use_count() == 1) unused += b->reserved;
    }
    if (need > total_ || held - unused > total_ - need) return false;
    while (held > total_ - need) {
        auto oldest = baked_.end();
        for (auto it = baked_.begin(); it != baked_.end(); ++it)
            if (it->second.use_count() == 1 && it->second->reserved > 0 &&
                (oldest == baked_.end() || it->second->used < oldest->second->used))
                oldest = it;
        if (oldest == baked_.end()) return false;
        held -= oldest->second->reserved;
        destroy_baked(*oldest->second);
        baked_.erase(oldest);
    }
    return true;
}

void GeoCacheMeshes::refuse_baked(Baked& b, const std::string& why) {
    const std::size_t track = b.data ? b.data->track : 0;
    FA_WARN("geocache", "'{}', track '{}' cannot play from the GPU: {}. It streams.", b.cache->path(),
            b.cache->info().tracks[track].name, why);
    destroy_baked(b);
    b.reserved = 0;
    b.failed = true;
}

bool GeoCacheMeshes::start_baked(Baked& b, std::size_t track, bool tangents) {
    const GeoCacheTrackInfo& t = b.cache->info().tracks[track];
    gpu::Device& device = gpu_.device();
    b.data = std::make_shared<BakeData>();
    b.data->cache = b.cache;
    b.data->track = track;
    b.data->anim = b.anim;
    b.data->tangents = tangents;
    if (!device.pixel_format_caps(gpu::PixelFormat::Rgba32F).sample) {
        refuse_baked(b, "this GPU cannot sample 32-bit float textures in the vertex stage");
        return false;
    }
    const int side = device.limits().maxImageSize2d > 0 ? device.limits().maxImageSize2d : 4096;
    const std::size_t targets = b.anim.targetFrame.size();
    const std::uint64_t stride = tangents ? 3 : 2;
    const std::uint64_t texels = std::uint64_t(targets) * t.maxVertices * stride;
    if (texels == 0 || texels > std::uint64_t(side) * std::uint64_t(side)) {
        refuse_baked(b, std::format("its {} frames of {} vertices do not fit the largest image this GPU makes ({}x{})",
                                    targets, t.maxVertices, side, side));
        return false;
    }
    int width = std::min(kMinImageWidth, side);
    while (width < side && (texels + std::uint64_t(width) - 1) / std::uint64_t(width) > std::uint64_t(side)) width *= 2;
    width = std::min(width, side);
    const std::uint64_t rows = (texels + std::uint64_t(width) - 1) / std::uint64_t(width);
    if (rows > std::uint64_t(side)) {
        refuse_baked(b, "its frames do not fit the largest image this GPU makes");
        return false;
    }
    b.width = width;
    b.height = static_cast<int>(rows);
    b.flags = kMorphFlagNormals | (tangents ? kMorphFlagTangents : 0);
    b.data->floats = static_cast<std::size_t>(rows) * static_cast<std::size_t>(width) * 4;
    return true;
}

bool GeoCacheMeshes::take_turn(std::uint64_t bytes) {
    const std::uint64_t tag = gpu_.frame() + 1;
    if (turnFrame_ != tag) {
        turnFrame_ = tag;
        turnBytes_ = 0;
    }
    if (turnBytes_ > 0 && turnBytes_ + bytes > kUploadChunk) return false;
    turnBytes_ += bytes;
    return true;
}

void GeoCacheMeshes::step_baked(Baked& b) {
    if (!b.data) return;  // ready, or it cannot be
    BakeData& d = *b.data;
    const std::size_t targets = d.anim.targetFrame.size();
    if (wait_) {
        (void)jobs::wait(b.job);
        reads_ += targets - d.next;
        d.read(targets);  // what is left, and all of it when the pool dropped a job
    } else {
        const std::uint64_t tag = gpu_.frame() + 1;
        if (b.stepped == tag || !b.job.done()) return;
        b.stepped = tag;
    }
    if (!d.error.empty()) return refuse_baked(b, d.error);
    if (d.next < targets) {
        const bool workers = jobs::worker_count() > 0;
        if (!workers && !take_turn(kUploadChunk)) return;  // it is read on this thread: one track a frame
        const std::uint64_t chunk = workers ? kBakeChunk : kBakeChunkInline;
        const std::uint64_t perFrame = std::max<std::uint64_t>(1, d.floats * sizeof(float) / targets);
        const std::size_t count = static_cast<std::size_t>(std::max<std::uint64_t>(1, chunk / perFrame));
        reads_ += std::min(count, targets - d.next);
        b.job = jobs::submit("geocache.bake", [data = b.data, count] {
            try {
                data->read(count);
            } catch (const std::exception&) {  // the frames of a long cache take hundreds of MB
                data->error = "there is not enough memory to read its frames";
            }
        });
        return;
    }
    upload_baked(b);
}

void GeoCacheMeshes::upload_baked(Baked& b) {
    BakeData& d = *b.data;
    gpu::Device& device = gpu_.device();
    const std::size_t rowBytes = static_cast<std::size_t>(b.width) * 4 * sizeof(float);
    const int stageRows = std::max(1, static_cast<int>(kUploadChunk / rowBytes));
    const bool canCopy = gpu_.commands().pass_state() == gpu::PassState::None;
    // An upload begun over several frames that has to end now: made again in one go.
    if (b.stage.id && (wait_ || !canCopy)) {
        device.destroy_image(b.image);
        device.destroy_buffer(b.stage);
        b.image = {};
        b.stage = {};
        b.row = 0;
    }
    const bool spread = b.stage.id != 0 || (!wait_ && canCopy && b.height > stageRows);
    const std::size_t bytes =
        spread ? static_cast<std::size_t>(std::min(stageRows, b.height - b.row)) * rowBytes : d.floats * sizeof(float);
    if (!wait_ && !take_turn(bytes)) return;
    if (!b.image.id) {
        if (spread) {
            gpu::BufferDesc sd;
            sd.size = static_cast<std::size_t>(stageRows) * rowBytes;
            sd.usage.stagingBuffer = true;
            sd.usage.writeTransient = true;
            sd.usage.copySrc = true;
            sd.label = "geocache-anim-staging";
            b.stage = device.make_buffer(sd);
            b.row = 0;
        }
        gpu::ImageDesc id;
        id.width = b.width;
        id.height = b.height;
        id.pixelFormat = gpu::PixelFormat::Rgba32F;
        if (b.stage.id)
            id.usage.copyDst = true;
        else
            id.data.mipLevels[0] = gpu::Range{d.deltas.data(), d.deltas.size() * sizeof(float)};
        id.label = "geocache-anim";
        b.image = device.make_image(id);
        if (!b.image.id || device.state(b.image) != gpu::ResourceState::Valid)
            return refuse_baked(b, "the GPU could not make its texture");
    }
    if (b.stage.id) {
        const int rows = std::min(stageRows, b.height - b.row);
        gpu_.begin_transient_writes();
        gpu::BufferWrite w;
        w.buffer = b.stage;
        w.data = gpu::Range{d.deltas.data() + static_cast<std::size_t>(b.row) * static_cast<std::size_t>(b.width) * 4,
                            static_cast<std::size_t>(rows) * rowBytes};
        gpu_.commands().write_buffer(w);
        gpu::BufferImageCopy c;
        c.src = b.stage;
        c.bytesPerRow = static_cast<int>(rowBytes);
        c.bytesPerSlice = static_cast<int>(rowBytes) * rows;
        c.dst.image = b.image;
        c.dst.y = b.row;
        c.size.width = b.width;
        c.size.height = rows;
        gpu_.commands().copy_buffer_to_image(c);
        b.row += rows;
        if (b.row < b.height) return;
        device.destroy_buffer(b.stage);
        b.stage = {};
    }

    gpu::BufferDesc bd;
    bd.size = d.base.size() * sizeof(MeshVertex);
    bd.usage.vertexBuffer = true;
    bd.data = gpu::Range{d.base.data(), bd.size};
    bd.label = "geocache-anim-vb";
    b.vb = device.make_buffer(bd);
    bd = {};
    bd.size = d.indices.size() * sizeof(std::uint32_t);
    bd.usage.indexBuffer = true;
    bd.data = gpu::Range{d.indices.data(), bd.size};
    bd.label = "geocache-anim-ib";
    b.ib = device.make_buffer(bd);
    gpu::ViewDesc vd;
    vd.texture.image = b.image;
    vd.label = "geocache-anim";
    b.view = device.make_view(vd);
    if (!b.vb.id || !b.ib.id || !b.view.id) return refuse_baked(b, "the GPU could not make its buffers");

    const GeoCacheTrackInfo& t = b.cache->info().tracks[d.track];
    const std::size_t n = d.base.size();
    b.vertices = static_cast<int>(n);
    b.indices = d.indices.size();
    b.bytes = d.deltas.size() * sizeof(float) + n * sizeof(MeshVertex) + d.indices.size() * sizeof(std::uint32_t);
    const std::uint32_t key = ++nextId_;
    for (std::size_t m = 0; m < t.materials.size(); ++m) {
        b.slots.push_back(std::make_unique<MeshAsset>());
        MeshAsset& mesh = *b.slots.back();
        mesh.key = std::format("geocache-gpu:{}:{}", key, m);
        set_slot_parts(mesh, t, m, d.submeshes, b.vb, b.ib, n, d.hasUvs, t.boundsMin, t.boundsMax);
        for (SubMesh& part : mesh.parts) {
            part.morphView = b.view;
            part.morphTexWidth = b.width;
        }
    }
    b.data.reset();
    b.job = {};
}

void GeoCacheMeshes::destroy_baked(Baked& b) {
    for (const std::unique_ptr<MeshAsset>& m : b.slots)
        if (release_) release_(m.get());
    b.slots.clear();
    if (b.data) b.data->cancelled.store(true, std::memory_order_relaxed);  // a read in flight stops at its next frame
    b.data.reset();
    b.job = {};
    gpu::Device& device = gpu_.device();
    if (b.view.id) device.destroy_view(b.view);
    if (b.image.id) device.destroy_image(b.image);
    if (b.vb.id) device.destroy_buffer(b.vb);
    if (b.ib.id) device.destroy_buffer(b.ib);
    if (b.stage.id) device.destroy_buffer(b.stage);
    b.view = {};
    b.image = {};
    b.vb = b.ib = b.stage = {};
    b.bytes = 0;
}

// What no track has played for `keep_` builds, so that an effect that comes and goes is not read again, and at once what
// is of a file that changed. A failed one stays while its cache is in use, so it is not tried again.
void GeoCacheMeshes::drop_unused_baked(std::uint64_t build) {
    for (auto it = baked_.begin(); it != baked_.end();) {
        const Baked& b = *it->second;
        bool drop = false;
        if (b.failed) {
            drop = std::none_of(instances_.begin(), instances_.end(),
                                [&](const auto& kv) { return kv.second.cache == b.cache; });
        } else if (it->second.use_count() == 1) {
            drop = build - b.used > keep_ || !library_.holds(*b.cache);
        }
        if (drop) {
            destroy_baked(*it->second);
            it = baked_.erase(it);
        } else {
            ++it;
        }
    }
    std::erase_if(plans_, [&](const auto& kv) {
        return std::none_of(instances_.begin(), instances_.end(),
                            [&](const auto& in) { return in.second.cache == kv.second.cache; });
    });
}

void GeoCacheMeshes::leave_streaming(Track& k) {
    for (const std::unique_ptr<MeshAsset>& m : k.slots)
        if (release_) release_(m.get());
    k.slots.clear();
    destroy_buffers(k);
    k.built = false;
    k.stale = true;
    k.pending.reset();
    k.behind = false;
    k.positions = k.velocities = k.historyCur = k.historyPrev = nullptr;
    k.serial = k.motionSerial = 0;
}

void GeoCacheMeshes::leave_gpu(Track& k) {
    k.baked.reset();
    k.anim = {};
    k.visible = false;
}

void GeoCacheMeshes::pose_baked(Track& k, const GeometryCache& gc, const GeoCacheSample& sample) {
    const GeoCache& cache = *k.baked->cache;
    const GeoCacheAnimPlan& anim = k.baked->anim;
    const bool blends = gc.interpolate && sample.frame1 != sample.frame0 && sample.alpha > 0.0f;
    const std::size_t next = blends ? sample.frame1 : sample.frame0;
    GeoAnim::Pose pose{static_cast<std::int32_t>(anim.frameTarget[sample.frame0]),
                       static_cast<std::int32_t>(anim.frameTarget[next]), blends ? sample.alpha : 0.0f};
    if (pose.a == pose.b) pose.alpha = 0.0f;
    const GeoCacheFrameRef &ra = cache.frame(k.baked->track, sample.frame0), &rb = cache.frame(k.baked->track, next);
    k.anim.now = pose;
    k.anim.vertices = k.baked->vertices;
    k.anim.width = k.baked->width;
    k.anim.flags = k.baked->flags;
    k.anim.lo = min(ra.boundsMin, rb.boundsMin);
    k.anim.hi = max(ra.boundsMax, rb.boundsMax);
    k.visible = ra.visible;
}

bool GeoCacheMeshes::shows(const Track& k, const GeoCache& cache, std::size_t track, const Wanted& want,
                           bool tangents) {
    const GeoCacheFrameRef& ra = cache.frame(track, want.a);
    const GeoCacheFrameRef& rb = cache.frame(track, want.b);
    return k.built && !k.stale && k.geo0 == ra.geometryChunk && k.geo1 == rb.geometryChunk &&
           k.topo == ra.topologyChunk && k.alpha == want.alpha && k.offset == want.offset &&
           same(k.transform0, ra.transform) && same(k.transform1, rb.transform) && k.tangents == tangents;
}

// Brings `k` to what `sample` shows. With wait, and the first time, the frames are read now. Otherwise nothing waits and the
// last ready frame is shown: what was asked for is built as soon as it is there, and only then is another moment asked for,
// so the picture advances however `time` moves, with the reads of one moment at most in flight per track.
void GeoCacheMeshes::build_track(Track& k, const std::shared_ptr<const GeoCache>& cache, std::size_t track,
                                 const GeometryCache& gc, const GeoCacheSample& sample, double time, bool tangents) {
    const GeoCacheInfo& info = cache->info();
    const GeoCacheTrackInfo& t = info.tracks[track];
    // Two frames of one topology blend; frames whose topology changes cannot, so the nearest one is shown.
    Wanted want{sample.frame0, sample.frame0, 0.0f, 0.0f, time};
    if (gc.interpolate && sample.frame1 != sample.frame0 && sample.alpha > 0.0f) {
        if (t.constantTopology) {
            want.b = sample.frame1;
            want.alpha = sample.alpha;
        } else if (sample.alpha > 0.5f) {
            want.a = want.b = sample.frame1;
        }
    }
    if (gc.interpolate && !t.constantTopology && t.hasVelocities)
        want.offset = static_cast<float>(time - info.times[want.a]);
    k.behind = false;
    if (!cache->frame(track, want.a).visible) {
        // Hidden twice in a row: what was asked for before is too old to come back with.
        if (!k.visible && k.pending) k.pending->superseded = true;
        k.visible = false;
        return;
    }
    if (shows(k, *cache, track, want, tangents)) {
        k.visible = true;
        if (k.pending) k.pending->superseded = true;
        return;
    }
    const auto build = [&](const Wanted& w, const GeoFrameStream::Request& a, const GeoFrameStream::Request& b) {
        const std::shared_ptr<const GeoCacheFrame> fa = stream_.frame(*cache, a);
        const std::shared_ptr<const GeoCacheFrame> fb = stream_.frame(*cache, b);
        return fa && fb && show(k, *cache, track, w, *fa, *fb, tangents);
    };
    const auto ask = [&](bool wait) {
        Pending p{want, stream_.request(cache, track, want.a, wait), {}, false};
        p.b = want.b == want.a ? p.a : stream_.request(cache, track, want.b, wait);
        return p;
    };
    if (wait_ || !k.built) {
        k.pending.reset();
        const Pending p = ask(true);
        (void)build(want, p.a, p.b);  // frames that cannot be read leave the track as it was
        return;
    }
    // Read ahead, or still kept: shown at once.
    const std::shared_ptr<const GeoCacheFrame> fa = stream_.ready(cache, track, want.a);
    const std::shared_ptr<const GeoCacheFrame> fb = want.b == want.a ? fa : stream_.ready(cache, track, want.b);
    if (fa && fb && show(k, *cache, track, want, *fa, *fb, tangents)) {
        if (k.pending) k.pending->superseded = true;
        return;
    }
    if (k.pending && k.pending->a.done() && k.pending->b.done()) {
        const Pending p = *k.pending;
        k.pending.reset();
        const bool current = p.want.a == want.a && p.want.b == want.b;
        if ((current || !p.superseded) && build(current ? want : p.want, p.a, p.b) && current) return;
    }
    if (!k.pending) {
        Pending p = ask(false);
        // Without a pool a job has run by the time it is asked for.
        if (p.a.done() && p.b.done() && build(want, p.a, p.b)) return;
        k.pending = std::move(p);
    }
    k.behind = true;
}

bool GeoCacheMeshes::show(Track& k, const GeoCache& cache, std::size_t track, const Wanted& want,
                          const GeoCacheFrame& a, const GeoCacheFrame& b, bool tangents) {
    const GeoCacheTrackInfo& t = cache.info().tracks[track];
    const GeoCacheFrameRef& ra = cache.frame(track, want.a);
    const GeoCacheFrameRef& rb = cache.frame(track, want.b);
    const float alpha = want.alpha, offset = want.offset;
    const GeoCacheFrame *fa = &a, *fb = &b;
    if (fb->positions.size() != fa->positions.size()) return false;

    const Linear la(ra.transform), lb(rb.transform);
    const std::size_t n = fa->positions.size();
    const bool hasNormals = fa->normals.size() == n && fb->normals.size() == n;
    const bool hasVelocities = fa->velocities.size() == n;
    const bool hasUvs = fa->uvs.size() == n;
    const bool hasColors = fa->colors.size() == n * 4;
    vertices_.resize(n);
    auto positions = std::make_shared<std::vector<Vec3>>(t.constantTopology ? n : 0);
    auto velocities = std::make_shared<std::vector<Vec3>>(!t.constantTopology && hasVelocities ? n : 0);
    Vec3 lo{}, hi{};
    for (std::size_t i = 0; i < n; ++i) {
        Vec3 p = ra.transform.transform_point(fa->positions[i]);
        Vec3 normal = hasNormals ? la.normal(fa->normals[i]) : Vec3{0, 0, 1};
        if (alpha > 0.0f) {
            p = p + (rb.transform.transform_point(fb->positions[i]) - p) * alpha;
            if (hasNormals) normal = normalize(normal + (lb.normal(fb->normals[i]) - normal) * alpha);
        }
        if (hasVelocities && !t.constantTopology) {
            const Vec3 v = la.direction(fa->velocities[i]);
            (*velocities)[i] = v;
            p = p + v * offset;
        }
        if (t.constantTopology) (*positions)[i] = p;
        MeshVertex& v = vertices_[i];
        v = {p.x, p.y, p.z, normal.x, normal.y, normal.z, hasUvs ? fa->uvs[i].x : 0.0f, hasUvs ? fa->uvs[i].y : 0.0f};
        if (hasColors) {
            const float* c = fa->colors.data() + i * 4;
            v.color = pack_vertex_color(c[0], c[1], c[2], c[3]);
        }
        lo = i ? min(lo, p) : p;
        hi = i ? max(hi, p) : p;
    }
    indices_ = fa->indices;
    if (la.mirrored)
        for (std::size_t i = 0; i + 2 < indices_.size(); i += 3) std::swap(indices_[i + 1], indices_[i + 2]);
    if (!hasNormals) set_face_normals(vertices_, indices_, normals_);
    if (tangents)
        generate_tangents(vertices_, indices_);
    else
        any_tangents(vertices_);
    submeshes_ = fa->submeshes;

    const bool indicesChanged =
        !k.built || k.stale || k.topo != ra.topologyChunk || k.mirrored != la.mirrored || !t.constantTopology;
    // The buffers are made for the largest frame of the track, once.
    const bool drawn = upload(k, indicesChanged, std::size_t(t.maxVertices) * sizeof(MeshVertex),
                              std::size_t(t.maxIndices) * sizeof(std::uint32_t));
    k.vertexCount = n;
    k.indexCount = indices_.size();
    k.built = true;
    k.stale = false;
    k.visible = drawn;
    k.geo0 = ra.geometryChunk;
    k.geo1 = rb.geometryChunk;
    k.topo = ra.topologyChunk;
    k.alpha = alpha;
    k.offset = offset;
    k.transform0 = ra.transform;
    k.transform1 = rb.transform;
    k.mirrored = la.mirrored;
    k.tangents = tangents;
    k.time = want.time;
    k.positions = t.constantTopology ? std::move(positions) : nullptr;
    k.velocities = velocities->empty() ? nullptr : std::move(velocities);
    k.motionSerial = 0;  // an image already written for this game frame is of the vertices before

    // A file that was reloaded may name fewer materials.
    for (std::size_t m = t.materials.size(); m < k.slots.size(); ++m)
        if (release_) release_(k.slots[m].get());
    k.slots.resize(t.materials.size());
    for (std::size_t m = 0; m < k.slots.size(); ++m) {
        if (!k.slots[m]) {
            k.slots[m] = std::make_unique<MeshAsset>();
            k.slots[m]->key = std::format("geocache:{}:{}", k.id, m);
        }
        MeshAsset& mesh = *k.slots[m];
        // A part that was not uploaded draws nothing.
        set_slot_parts(mesh, t, m, drawn ? submeshes_ : std::vector<GeoCacheSubmesh>{}, k.vb, k.ib, n, hasUvs, lo, hi);
        for (SubMesh& part : mesh.parts) part.geoMotion = k.id;
    }
    return true;
}

// Asks the workers for the frames this track is likely to show next: those ahead in the direction of play, or, when `time`
// is moved from outside, those further along the step it last took.
void GeoCacheMeshes::prefetch(Track& k, const std::shared_ptr<const GeoCache>& cache, std::size_t track,
                              const GeometryCache& gc, const GeoCacheSample& sample) {
    const auto now = static_cast<std::ptrdiff_t>(sample.frame0);
    const std::ptrdiff_t step = k.asked < 0 ? 0 : now - k.asked;
    k.asked = now;
    if (!gc.playing || gc.speed == 0.0f) {
        const auto count = static_cast<std::ptrdiff_t>(cache->info().frame_count());
        std::ptrdiff_t at = now + step;
        for (int i = 0; step != 0 && i < kAhead && at >= 0 && at < count; ++i, at += step)
            stream_.prefetch(cache, track, static_cast<std::size_t>(at));
        return;
    }
    const GeoCacheInfo& info = cache->info();
    const GeoCacheRange range = geometry_cache_range(gc, info.duration());
    const auto first = static_cast<std::ptrdiff_t>(cache->sample(info.times.front() + range.start).frame0);
    const auto last = static_cast<std::ptrdiff_t>(cache->sample(info.times.front() + range.end).frame1);
    bool forward = (gc.speed > 0.0f) != (gc.loop == GeometryCacheLoop::PingPong && gc.backwards);
    auto at = static_cast<std::ptrdiff_t>(forward ? sample.frame1 : sample.frame0);
    for (int i = 0; i < kAhead; ++i) {
        at += forward ? 1 : -1;
        if (at > last || at < first) {
            if (gc.loop == GeometryCacheLoop::Once) return;
            if (gc.loop == GeometryCacheLoop::Loop) {
                at = forward ? first : last;
            } else {
                forward = !forward;
                at = forward ? first + 1 : last - 1;
            }
        }
        if (at < first || at > last) return;
        stream_.prefetch(cache, track, static_cast<std::size_t>(at));
    }
}

void GeoCacheMeshes::update(const World& world, Entity e, const GeometryCache& gc, std::uint64_t build,
                            std::vector<GeoCacheDraw>& out, bool canSampleFrames) {
    if (gc.cache.empty()) return;
    std::string path = fs::normalize(gc.cache);
    if (path.empty()) path = gc.cache;
    const std::shared_ptr<const GeoCache> opened = library_.get(path);
    Instance& in = instances_[{&world, e.bits()}];
    in.seen = build;
    if (in.path != path) {
        destroy(in);
        in.path = path;
    }
    if (opened && opened != in.cache) {
        // Another cache of this path (the file changed): what is on screen stays until its frames are read.
        if (in.cache) stream_.forget(*in.cache);
        if (in.tracks.size() != opened->info().tracks.size()) destroy(in);
        in.cache = opened;
        in.tracks.resize(opened->info().tracks.size());
        for (std::unique_ptr<Track>& k : in.tracks) {
            if (!k) {
                k = std::make_unique<Track>();
                k->id = ++nextId_;
                byId_[k->id] = k.get();
            }
            k->stale = true;
            k->pending.reset();  // its frames are of the cache before
            k->wanted.reset();   // ... and so is what it has on the GPU, which now makes room for the new one
            if (k->baked) leave_gpu(*k);
        }
    }
    if (!in.cache) return;
    const GeoCacheInfo& info = in.cache->info();
    if (info.times.empty()) return;
    const double time = cache_time(info, gc.time);
    const GeoCacheSample sample = in.cache->sample(time);
    const bool tangents = !gc.normalMap.empty() || !gc.material.empty() || !gc.materials.empty();
    const auto plays = [&](std::size_t t) { return gc.track.empty() || info.tracks[t].name == gc.track; };
    // "auto" decides for the entity as a whole: what the tracks it plays would take together.
    bool gpu = canSampleFrames && gc.playback != GeometryCachePlayback::Stream;
    if (opened && gpu && gc.playback == GeometryCachePlayback::Auto) {
        std::uint64_t bytes = 0;
        for (std::size_t t = 0; t < info.tracks.size() && bytes <= kGeoCacheAutoAnimBytes; ++t) {
            if (!plays(t)) continue;
            const GeoCacheAnimPlan& anim = plan(in.cache, t, tangents);
            if (anim.refusal.empty()) bytes += anim.bytes;  // each is at most kGeoCacheMaxAnimBytes
        }
        gpu = bytes <= kGeoCacheAutoAnimBytes;
    }
    for (std::size_t t = 0; t < info.tracks.size() && t < in.tracks.size(); ++t) {
        Track& k = *in.tracks[t];
        if (!plays(t)) {
            k.wanted.reset();
            if (k.baked) leave_gpu(k);  // held here it could never make room for another
            k.behind = false;
            continue;
        }
        if (opened) {  // a file that no longer opens keeps what is built
            k.wanted = gpu && plan(in.cache, t, tangents).refusal.empty()
                           ? bake(in.cache, t, tangents, gc.playback == GeometryCachePlayback::Gpu)
                           : nullptr;
            if (k.wanted) {
                k.wanted->used = build;
                step_baked(*k.wanted);
            }
            // Streamed until the whole of it is there.
            if (k.wanted && !k.wanted->slots.empty()) {
                if (!k.baked) leave_streaming(k);
                if (k.baked != k.wanted) k.anim = {};
                k.baked = k.wanted;
                pose_baked(k, gc, sample);
            } else {
                if (k.baked) leave_gpu(k);
                build_track(k, in.cache, t, gc, sample, time, tangents);
                prefetch(k, in.cache, t, gc, sample);
            }
        } else if (k.baked) {
            pose_baked(k, gc, sample);  // what is on the GPU needs the file no more
        }
        if (k.baked) {
            if (!k.visible) continue;
            for (std::size_t m = 0; m < k.baked->slots.size(); ++m)
                if (!k.baked->slots[m]->parts.empty())
                    out.push_back(
                        {k.baked->slots[m].get(), &k.baked->cache->info().tracks[t].materials[m], false, &k.anim});
            continue;
        }
        if (!k.built || !k.visible) continue;
        const bool moves = info.tracks[t].constantTopology ? info.frame_count() > 1 : k.velocities != nullptr;
        for (std::size_t m = 0; m < k.slots.size() && m < info.tracks[t].materials.size(); ++m)
            if (!k.slots[m]->parts.empty()) out.push_back({k.slots[m].get(), &info.tracks[t].materials[m], moves});
    }
}

bool GeoCacheMeshes::behind() const {
    for (const auto& [key, in] : instances_)
        for (const std::unique_ptr<Track>& k : in.tracks)
            if (k->behind) return true;
    return false;
}

bool GeoCacheMeshes::bounds(const World& world, Entity e, Vec3& lo, Vec3& hi) const {
    const auto found = instances_.find({&world, e.bits()});
    if (found == instances_.end()) return false;
    bool any = false;
    for (const std::unique_ptr<Track>& k : found->second.tracks) {
        if (!k->visible || (!k->baked && (!k->built || k->slots.empty()))) continue;
        // Every slot of a streamed track has the box of the whole of it.
        const Vec3 from = k->baked ? k->anim.lo : k->slots.front()->bmin;
        const Vec3 to = k->baked ? k->anim.hi : k->slots.front()->bmax;
        lo = any ? min(lo, from) : from;
        hi = any ? max(hi, to) : to;
        any = true;
    }
    return any;
}

bool GeoCacheMeshes::motion(const SubMesh& part, std::uint64_t serial, bool prevHistory) {
    const auto found = byId_.find(part.geoMotion);
    if (found == byId_.end() || !found->second->built) return false;
    Track& k = *found->second;
    if (k.serial != serial) {  // the first camera of this game frame: what was drawn becomes the frame before
        const bool next = k.serial != 0 && k.serial + 1 == serial;
        k.historyPrev = next ? k.historyCur : k.positions;
        k.historyPrevTime = next ? k.historyTime : k.time;
        k.historyCur = k.positions;
        k.historyTime = k.time;
        k.serial = serial;
    }
    if (!prevHistory) return false;
    const std::uint64_t frame = gpu_.frame() + 1;
    if (k.motionSerial == serial && k.motionFrame == frame) return k.motionMoves;
    k.motionSerial = serial;
    k.motionFrame = frame;
    k.motionMoves = false;

    const std::size_t n = k.vertexCount;
    const std::size_t width = kPrevPaletteWidth;
    const std::size_t rows = (n + width - 1) / width;
    if (rows == 0 || rows > static_cast<std::size_t>(gpu_.device().limits().maxImageSize2d)) return false;
    const double dt = k.time - k.historyPrevTime;
    const bool blends = k.positions && k.historyPrev && k.historyPrev != k.positions && k.historyPrev->size() == n &&
                        k.positions->size() == n;
    const bool drifts = k.velocities && k.velocities->size() == n && dt != 0.0 && std::fabs(dt) <= kMaxMotionSeconds;
    if (!blends && !drifts) return false;
    texels_.assign(rows * width * 4, 0.0f);
    bool moved = false;
    for (std::size_t i = 0; i < n; ++i) {
        const Vec3 d = blends ? (*k.historyPrev)[i] - (*k.positions)[i] : (*k.velocities)[i] * static_cast<float>(-dt);
        texels_[i * 4] = d.x;
        texels_[i * 4 + 1] = d.y;
        texels_[i * 4 + 2] = d.z;
        moved = moved || d.x != 0.0f || d.y != 0.0f || d.z != 0.0f;
    }
    if (!moved) return false;
    const Gpu::LightImage image = gpu_.write_palette_image(static_cast<int>(rows), texels_.data());
    k.motionView = image.view;
    k.motionMoves = true;
    for (const std::unique_ptr<MeshAsset>& mesh : k.slots)
        for (SubMesh& p : mesh->parts) {
            p.morphView = k.motionView;
            p.morphTexWidth = static_cast<int>(width);
        }
    return true;
}

GeoCacheStats GeoCacheMeshes::stats() const {
    GeoCacheStats s;
    s.instances = instances_.size();
    for (const auto& [key, in] : instances_)
        for (const std::unique_ptr<Track>& k : in.tracks) {
            s.gpuBytes += std::uint64_t(k->vbCap + k->ibCap) * (k->vbStage.id ? 2u : 1u);
            if (k->baked && k->visible) {
                s.vertices += std::uint64_t(k->baked->vertices);
                s.triangles += k->baked->indices / 3;
            }
            if (k->baked || !k->built || !k->visible) continue;
            s.vertices += k->vertexCount;
            s.triangles += k->indexCount / 3;
        }
    for (const auto& [key, b] : baked_) {
        if (b->data) ++s.loadingAnimations;
        if (b->slots.empty()) continue;
        ++s.vertexAnimations;
        s.vertexAnimationBytes += b->bytes;
    }
    s.gpuBytes += s.vertexAnimationBytes;
    s.frameBytes = stream_.bytes();
    s.peakFrameBytes = stream_.peak_bytes();
    s.reads = stream_.reads() + reads_;
    s.uploads = uploads_;
    return s;
}

}  // namespace fa::render
