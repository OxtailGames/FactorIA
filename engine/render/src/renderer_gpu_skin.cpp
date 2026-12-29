#include "renderer_gpu_skin.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>

#include "mesh_batch.h"
#include "render_internal.h"

namespace fa::render {

namespace {

constexpr std::size_t kWidth = std::size_t(kPrevPaletteWidth), kRowFloats = kWidth * 4;
constexpr std::size_t kRowBytes = kRowFloats * sizeof(float);
static_assert(kPrevPaletteWidth == 1024);  // Gpu::write_kept_light_image writes rows of this width too

// Adds to [lo, hi] the box [bmin, bmax] moved by every joint of `palette`: the box of a transformed box is its
// transformed centre and the absolute values of the matrix times its half size.
void grow_by_joints(const std::vector<Mat4>& palette, const Vec3& bmin, const Vec3& bmax, Vec3& lo, Vec3& hi) {
    const Vec3 c = (bmin + bmax) * 0.5f, e = (bmax - bmin) * 0.5f;
    for (const Mat4& joint : palette) {
        const Vec3 at = joint.transform_point(c);
        const float* m = joint.m;
        const Vec3 half{std::abs(m[0]) * e.x + std::abs(m[4]) * e.y + std::abs(m[8]) * e.z,
                        std::abs(m[1]) * e.x + std::abs(m[5]) * e.y + std::abs(m[9]) * e.z,
                        std::abs(m[2]) * e.x + std::abs(m[6]) * e.y + std::abs(m[10]) * e.z};
        lo = min(lo, at - half);
        hi = max(hi, at + half);
    }
}

// The most `m` stretches a length (never less than that).
float stretch_of(const Mat4& m) {
    const Vec3 a{m.m[0], m.m[1], m.m[2]}, b{m.m[4], m.m[5], m.m[6]}, c{m.m[8], m.m[9], m.m[10]};
    const float ab = std::abs(dot(a, b)), ac = std::abs(dot(a, c)), bc = std::abs(dot(b, c));
    return std::sqrt(std::max({dot(a, a) + ab + ac, dot(b, b) + ab + bc, dot(c, c) + ac + bc}));
}

}  // namespace

bool GpuSkinDraw::fits(const Animator* a) const {
    const bool posed = a && !a->palette.empty();
    if (!jointed) return true;
    if (!posed || std::max<std::size_t>(1, a->skinPalettes.size()) != shape.skinPalettes.size()) return false;
    for (std::size_t s = 0; s < shape.skinPalettes.size(); ++s)
        if (skin_palette_texels(palette_of(*a, int(s)).size()) != skin_palette_texels(shape.skinPalettes[s].size()))
            return false;
    return true;
}

bool gpu_skin_layout(GpuSkinDraw& out, MeshAsset* const* levels, std::uint32_t count, const Animator* a,
                     int maxActive) {
    out.jointed = false;
    out.maxActive = maxActive;
    out.morphs.clear();
    out.texels = 0;
    for (std::uint32_t k = 0; k < count; ++k)
        for (const SubMesh& p : levels[k]->parts)
            out.jointed = out.jointed || (p.skinVb.id && a && !a->palette.empty());
    out.shape.palette.clear();
    out.shape.skinPalettes.clear();
    if (out.jointed) {
        for (int s = 0, skins = int(std::max<std::size_t>(1, a->skinPalettes.size())); s < skins; ++s) {
            const std::size_t joints = std::size_t(skin_palette_texels(palette_of(*a, s).size()) / 3);
            out.shape.skinPalettes.emplace_back(joints, Mat4::identity());
            out.texels += std::uint32_t(joints) * 3u;
        }
        out.texels += kSkinBoundTexels;
        out.shape.palette = out.shape.skinPalettes.front();
    }
    for (std::uint32_t k = 0; k < count; ++k)
        for (const SubMesh& p : levels[k]->parts) {
            if (!p.morphView.id || !p.morph || p.morphTargets <= 0 || out.morph(&p)) continue;
            GpuSkinDraw::Morph m;
            m.part = &p;
            m.targets = std::min({p.morphTargets, std::max(maxActive, 1), kMorphMaxActive});
            const std::uint32_t header = std::uint32_t(morph_header_texels(m.targets));
            m.cur = out.texels;
            m.prev = out.texels + header;
            out.texels += header * 2;
            out.morphs.push_back(m);
        }
    return out.texels != 0;
}

std::uint32_t GpuSkins::add(std::uint32_t slot, const GpuSkinDraw& layout) {
    std::uint32_t first = 0;
    if (auto it = ranges_.find(layout.texels); it != ranges_.end() && !it->second.empty()) {
        first = it->second.back();
        it->second.pop_back();
    } else {
        // Ranges of one size come back to records of that size; a scene that changed its sizes and filled the image
        // starts over when its last record goes.
        if (std::size_t(high_) + layout.texels > kWidth * std::size_t(rowCap_)) return GpuSkinRecord::kNone;
        first = high_;
        high_ += layout.texels;
    }
    std::uint32_t id = 0;
    if (!free_.empty()) {
        id = free_.back();
        free_.pop_back();
    } else {
        id = std::uint32_t(records_.size());
        records_.emplace_back();
    }
    GpuSkinRecord& r = records_[id];
    r = {};
    r.slot = slot;
    r.first = first;
    r.texels = layout.texels;
    r.names.resize(layout.morphs.size());
    for (const GpuSkinDraw::Morph& m : layout.morphs) {
        r.morphCur.push_back(first + m.cur);
        r.morphPrev.push_back(first + m.prev);
    }
    ++live_;
    return id;
}

void GpuSkins::remove(std::uint32_t id) {
    GpuSkinRecord& r = records_[id];
    if (r.slot == GpuSkinRecord::kNone) return;
    ranges_[r.texels].push_back(r.first);
    r = {};
    free_.push_back(id);
    if (--live_ == 0) {
        records_.clear();
        free_.clear();
        ranges_.clear();
        high_ = 0;
    }
}

void GpuSkins::reserve() {
    // Past the last range: a joint index past its palette (an animator that lags behind its model) reads zeros.
    const std::size_t texels = std::size_t(high_) + 3u * std::size_t(kMaxSkinJoints);
    const std::size_t rows =
        std::min(std::size_t(rowCap_), std::bit_ceil(std::max((texels + kWidth - 1) / kWidth, std::size_t(16))));
    if (content_.size() < rows * kRowFloats) {
        content_.resize(rows * kRowFloats, 0.0f);
        todo_.resize(rows, 0);
    }
}

void GpuSkins::mark(const GpuSkinRecord& r) {
    touch(r.first, r.texels);
    pending_ = true;
}

void GpuSkins::touch(std::size_t first, std::size_t texels) {
    for (std::size_t y = first / kWidth, end = (first + texels + kWidth - 1) / kWidth; y < end; ++y) todo_[y] = 3;
}

void GpuSkins::pack(GpuSkinRecord& r, const GpuSkinDraw& layout, MeshAsset* const* levels, std::uint32_t count,
                    const Animator* animator, const MorphWeights* weights, GpuSkinScratch& scratch) {
    // The same write of the palettes as last time: nothing of them to pack or compare (a character that stands still
    // and has no morph costs this much).
    const std::uint64_t serial = layout.jointed && animator ? animator->rt.poseSerial : 0;
    const bool posed = !r.fresh && r.boxed && serial != 0 && serial == r.serial;
    r.serial = serial;
    if (posed && layout.morphs.empty()) {
        r.changed = false;
        return;
    }
    scratch.texels.assign(std::size_t(r.texels) * 4, 0.0f);
    if (!posed && layout.jointed && animator) {
        float* out = scratch.texels.data();
        for (int s = 0; s < int(layout.shape.skinPalettes.size()); ++s) {
            pack_palette_texels(palette_of(*animator, s), out);
            out += std::size_t(skin_palette_texels(palette_of(*animator, s).size())) * 4;
        }
    }
    for (std::size_t i = 0; i < layout.morphs.size(); ++i) {
        const GpuSkinDraw::Morph& m = layout.morphs[i];
        const SubMesh& part = *m.part;
        const Json* names = nullptr;
        for (std::uint32_t k = 0; k < count && !names; ++k)
            for (const SubMesh& p : levels[k]->parts)
                if (&p == m.part) names = &levels[k]->morphNames;
        if (!names) continue;
        morph_pick_part(weights, *names, *part.morph, part.morphTargets, m.targets, weights ? &r.names[i] : nullptr,
                        scratch.weights, scratch.active);
        morph_pack_header(scratch.active, part.vertexCount, part.morphTexWidth, part.morphFlags,
                          scratch.texels.data() + std::size_t(m.cur) * 4);
    }
    // Weights that no header carries (beyond the most a part blends at once) still widen the box.
    std::uint64_t grown = 0;
    if (!layout.morphs.empty())
        for (std::uint32_t k = 0; k < count; ++k)
            for (const SubMesh& p : levels[k]->parts) {
                float sum = 0.0f;
                if (p.morphView.id && p.morph && p.morphTargets > 0 &&
                    morph_weight_sum(weights, levels[k]->morphNames, *p.morph, p.morphTargets, sum))
                    grown = grown * 1099511628211ull + std::bit_cast<std::uint32_t>(sum);
            }

    // What this frame says against what the images hold (the headers of the frame before are upload()'s). Nothing new:
    // the box and the stretch of the pose are the ones held.
    float* held = content_.data() + std::size_t(r.first) * 4;
    const auto differs = [&](std::size_t from, std::size_t texels) {
        return std::memcmp(held + from * 4, scratch.texels.data() + from * 4, texels * 4 * sizeof(float)) != 0;
    };
    const auto keep = [&](std::size_t from, std::size_t texels) {
        std::memcpy(held + from * 4, scratch.texels.data() + from * 4, texels * 4 * sizeof(float));
    };
    std::size_t joints = 0;  // the texels of the palettes
    if (layout.jointed)
        for (int s = 0; s < int(layout.shape.skinPalettes.size()); ++s)
            joints += std::size_t(skin_palette_texels(palette_of(layout.shape, s).size()));
    const bool moved = !posed && joints > 0 && (r.fresh || differs(0, joints));
    bool morphed = false;
    for (const GpuSkinDraw::Morph& m : layout.morphs) morphed = morphed || r.fresh || differs(m.cur, m.prev - m.cur);
    if (r.boxed && !r.fresh && !moved && !morphed && grown == r.grown) {
        r.changed = false;
        return;
    }
    r.grown = grown;

    // The box, as mesh_cull_bounds finds it for a drawn Animator, over every level.
    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    for (std::uint32_t k = 0; k < count; ++k)
        for (const SubMesh& p : levels[k]->parts) {
            Vec3 a = p.bmin, b = p.bmax;
            float sum = 0.0f;
            if (p.morphView.id && p.morph && p.morphTargets > 0 &&
                morph_weight_sum(weights, levels[k]->morphNames, *p.morph, p.morphTargets, sum)) {
                const float grow = std::min(sum * p.morphMaxDelta, 1.0e6f);
                a = a - Vec3{grow, grow, grow};
                b = b + Vec3{grow, grow, grow};
            }
            if (layout.jointed && animator && p.skinVb.id) {
                grow_by_joints(palette_of(*animator, p.skin), a, b, lo, hi);
            } else {
                lo = min(lo, a);
                hi = max(hi, b);
            }
        }
    // After the palettes, what the cuts of its clusters read (cluster_cull.glsl): the sphere of the box in model space,
    // and the most a joint stretches a length (the largest row sum of the Gram matrix of its axes, as mc_scale).
    bool changed = !r.boxed || moved || morphed || std::memcmp(&lo, &r.lo, sizeof(lo)) != 0 ||
                   std::memcmp(&hi, &r.hi, sizeof(hi)) != 0;
    if (layout.jointed && animator) {
        float stretch = 1.0f;
        for (int s = 0; s < int(layout.shape.skinPalettes.size()); ++s)
            for (const Mat4& joint : palette_of(*animator, s)) stretch = std::max(stretch, stretch_of(joint));
        const Vec3 centre = (lo + hi) * 0.5f, half = (hi - lo) * 0.5f;
        float* at = scratch.texels.data() + joints * 4;
        at[0] = centre.x;
        at[1] = centre.y;
        at[2] = centre.z;
        at[3] = std::sqrt(half.x * half.x + half.y * half.y + half.z * half.z);
        at[4] = stretch;
        if (r.fresh || differs(joints, kSkinBoundTexels)) {
            keep(joints, kSkinBoundTexels);
            changed = true;
        }
    }
    if (moved) keep(0, joints);
    for (const GpuSkinDraw::Morph& m : layout.morphs) keep(m.cur, m.prev - m.cur);
    r.lo = lo;
    r.hi = hi;
    r.boxed = true;
    r.changed = changed;
}

bool GpuSkins::flush(Gpu& gpu, std::uint64_t frameSerial, Image& image) {
    packed_.clear();
    std::vector<std::pair<int, int>> runs;
    for (int y = 0; y < rows_; ++y) {
        if (!image.dirty[std::size_t(y)]) continue;
        const float* from = image.holds.data() + std::size_t(y) * kRowFloats;
        packed_.insert(packed_.end(), from, from + kRowFloats);
        if (!runs.empty() && runs.back().first + runs.back().second == y)
            ++runs.back().second;
        else
            runs.emplace_back(y, 1);
    }
    if (runs.empty()) return true;
    const std::size_t bytes = packed_.size() * sizeof(float);
    gpu::Device& device = gpu.device();
    Staging* pick = nullptr;
    for (Staging& s : staging_)
        if (s.used != frameSerial && (!pick || (pick->bytes < bytes && s.bytes > pick->bytes))) pick = &s;
    if (!pick) pick = &staging_.emplace_back();
    if (pick->bytes < bytes) {
        if (pick->buffer.id) device.destroy_buffer(pick->buffer);
        pick->bytes = std::bit_ceil(bytes);
        gpu::BufferDesc bd{};
        bd.size = pick->bytes;
        bd.usage.stagingBuffer = true;
        bd.usage.writeTransient = true;
        bd.usage.copySrc = true;
        bd.label = "gpu-skin-staging";
        pick->buffer = device.make_buffer(bd);
        if (!pick->buffer.id) {
            pick->bytes = 0;
            return false;
        }
    }
    pick->used = frameSerial;
    gpu.begin_transient_writes();
    gpu::CommandList& cl = gpu.commands();
    gpu::BufferWrite w;
    w.data = gpu::Range{packed_.data(), bytes};
    w.buffer = pick->buffer;
    w.size = bytes;
    cl.write_buffer(w);
    std::size_t offset = 0;
    for (const auto& [first, count] : runs) {
        gpu::BufferImageCopy c;
        c.src = pick->buffer;
        c.srcOffset = offset;
        c.bytesPerRow = int(kRowBytes);
        c.bytesPerSlice = int(kRowBytes) * count;
        c.dst.image = image.image;
        c.dst.y = first;
        c.size.width = int(kWidth);
        c.size.height = count;
        c.size.numSlices = 1;
        cl.copy_buffer_to_image(c);
        offset += std::size_t(count) * kRowBytes;
        rowsWritten_ += std::uint64_t(count);
    }
    gpu.note_work();
    std::fill(image.dirty.begin(), image.dirty.end(), std::uint8_t(0));
    return true;
}

void GpuSkins::step(std::uint64_t postSerial) {
    if (postSerial == serial_) return;
    if (postSerial == serial_ + 1)
        cur_ ^= 1;
    else
        stale_ = true;
    serial_ = postSerial;
    pending_ = true;  // the image that is now this frame's holds another one
}

bool GpuSkins::upload(Gpu& gpu, std::uint64_t frameSerial) {
    if (!live_ || (!pending_ && !stale_)) return true;
    reserve();
    gpu::Device& device = gpu.device();
    const int rows = int(content_.size() / kRowFloats);
    if (rows != rows_) {
        // Grown: the new images get what the old ones held, so no record loses the pose of the frame before.
        stale_ = stale_ || rows_ == 0;
        for (Image& i : images_) {
            if (i.view.id) device.destroy_view(i.view);
            if (i.image.id) device.destroy_image(i.image);
            gpu::ImageDesc d{};
            d.usage.copyDst = true;
            d.width = int(kWidth);
            d.height = rows;
            d.pixelFormat = gpu::PixelFormat::Rgba32F;
            d.label = "gpu-skin-palettes";
            i.image = device.make_image(d);
            gpu::ViewDesc vd{};
            vd.texture.image = i.image;
            vd.label = "gpu-skin-palettes";
            if (i.image.id) i.view = device.make_view(vd);
            i.holds.resize(content_.size(), 0.0f);
            i.dirty.assign(std::size_t(rows), 1);
            if (!i.image.id || !i.view.id) {
                rows_ = 0;
                return false;
            }
        }
        rows_ = rows;
    }
    Image& now = images_[cur_];
    Image& before = images_[cur_ ^ 1];
    // The morph headers of the frame before: what the other image says is now.
    for (const GpuSkinRecord& r : records_) {
        if (r.slot == GpuSkinRecord::kNone) continue;
        for (std::size_t i = 0; i < r.morphCur.size(); ++i) {
            const std::size_t cur = std::size_t(r.morphCur[i]) * 4, prev = std::size_t(r.morphPrev[i]) * 4;
            const std::size_t bytes = (prev - cur) * sizeof(float);
            const float* from = stale_ || r.fresh ? content_.data() + cur : before.holds.data() + cur;
            if (std::memcmp(content_.data() + prev, from, bytes) == 0) continue;
            std::memcpy(content_.data() + prev, from, bytes);
            touch(r.morphPrev[i], (prev - cur) / 4);
        }
    }
    const auto mark_rows = [](Image& image, std::size_t from, std::size_t floats) {
        for (std::size_t y = from / kRowFloats, end = (from + floats + kRowFloats - 1) / kRowFloats; y < end; ++y)
            image.dirty[y] = 1;
    };
    // The rows written since this image was last this frame's: nothing else of it can differ.
    const std::uint8_t mine = std::uint8_t(1u << cur_);
    for (int y = 0; y < rows; ++y) {
        std::uint8_t& todo = todo_[std::size_t(y)];
        if (!stale_ && !(todo & mine)) continue;
        todo = stale_ ? std::uint8_t(0) : std::uint8_t(todo & ~mine);
        const std::size_t at = std::size_t(y) * kRowFloats;
        if (!stale_ && std::memcmp(now.holds.data() + at, content_.data() + at, kRowBytes) == 0) continue;
        std::memcpy(now.holds.data() + at, content_.data() + at, kRowBytes);
        now.dirty[std::size_t(y)] = 1;
        if (stale_) {
            std::memcpy(before.holds.data() + at, content_.data() + at, kRowBytes);
            before.dirty[std::size_t(y)] = 1;
        }
    }
    // A record that is new has no frame before: both images say this one.
    for (GpuSkinRecord& r : records_) {
        if (r.slot == GpuSkinRecord::kNone || !r.fresh) continue;
        const std::size_t from = std::size_t(r.first) * 4, floats = std::size_t(r.texels) * 4;
        std::memcpy(before.holds.data() + from, content_.data() + from, floats * sizeof(float));
        mark_rows(before, from, floats);
        r.fresh = false;
    }
    stale_ = pending_ = false;
    if (!flush(gpu, frameSerial, now) || !flush(gpu, frameSerial, before)) {
        stale_ = true;
        return false;
    }
    return true;
}

void GpuSkins::destroy(gpu::Device* device) {
    if (device) {
        for (Image& i : images_) {
            if (i.view.id) device->destroy_view(i.view);
            if (i.image.id) device->destroy_image(i.image);
        }
        for (Staging& s : staging_)
            if (s.buffer.id) device->destroy_buffer(s.buffer);
    }
    for (Image& i : images_) i = {};
    staging_.clear();
    records_.clear();
    free_.clear();
    ranges_.clear();
    content_.clear();
    live_ = high_ = 0;
    rows_ = cur_ = 0;
    serial_ = 0;
    stale_ = true;
    pending_ = false;
}

}  // namespace fa::render
