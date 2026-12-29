// The geometry and the surface records a ray hit reads (rt_surfaces.h; docs/design/ARCHITECTURE_RT_SURFACE.md).
#include "rt_surfaces.h"

#include <algorithm>
#include <cmath>
#include <set>

#include "fa/core/log.h"
#include "mesh_batch.h"
#include "render_internal.h"

namespace fa::render {

namespace {

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

}  // namespace

// ---- the free list ------------------------------------------------------------------------------------------------

void RtWordAllocator::reset(std::uint64_t limit) {
    free_.clear();
    end_ = kFirstWord;
    limit_ = limit;
}

std::uint64_t RtWordAllocator::alloc(std::uint64_t words) {
    if (words == 0) return 0;
    for (auto it = free_.begin(); it != free_.end(); ++it) {
        if (it->second < words) continue;
        const std::uint64_t at = it->first, rest = it->second - words;
        free_.erase(it);
        if (rest) free_.emplace(at + words, rest);
        return at;
    }
    if (words > limit_ || end_ > limit_ - words) return 0;
    const std::uint64_t at = end_;
    end_ += words;
    return at;
}

void RtWordAllocator::free(std::uint64_t at, std::uint64_t words) {
    if (at == 0 || words == 0) return;
    auto next = free_.lower_bound(at);
    if (next != free_.end() && at + words == next->first) {
        words += next->second;
        next = free_.erase(next);
    }
    if (next != free_.begin()) {
        auto before = std::prev(next);
        if (before->first + before->second == at) {
            at = before->first;
            words += before->second;
            free_.erase(before);
        }
    }
    if (at + words == end_)
        end_ = at;
    else
        free_.emplace(at, words);
}

// ---- the records -------------------------------------------------------------------------------------------------

void RtSurfaces::configure(gpu::Device* device, bool on) {
    gpu::Device* wanted = on ? device : nullptr;
    if (wanted == device_) return;
    release();
    device_ = wanted;
    std::string why;
    if (device_ && !device_->texture_table_supported(&why))
        FA_WARN("render",
                "A ray hit has the flat colour of its material, no textures: {}. Hint: `render.supports` "
                "raytracingTextures says whether this device can.",
                why);
}

RtSurfaceRecord RtSurfaces::describe(const MeshItem& mi, const SubMesh& part, bool linear) {
    RtSurfaceRecord r{};
    if (!device_) return r;
    const MeshRenderer& mr = *mi.mr;
    const MaterialAsset* mat = mi.material;
    r.uvTransform[0] = finite_or(mr.uvScale.x, 1.0f);
    r.uvTransform[1] = finite_or(mr.uvScale.y, 1.0f);
    if (mat && !mat->ok) return r;  // the error material: flat magenta, as the first record says
    if (resolve_retro3d(mr, look_).nearest) r.texInfo |= kRtTexNearest;
    if (mi.canvas) r.texInfo |= kRtTexClamp;
    // The factors, as fill_fs gives them to the mesh shader.
    r.normalScale = finite_or(mi.normalTex ? mr.normalScale : part.normalScale, 1.0f);
    r.occlusionStrength = finite_or(part.occlusionStrength, 1.0f);
    const float strength = mr.emissiveStrength > 0.0f ? std::min(mr.emissiveStrength, 1000.0f) : 0.0f;
    r.modelEmissive[0] = finite_or(part.emissiveFactor.r * strength, 0.0f);
    r.modelEmissive[1] = finite_or(part.emissiveFactor.g * strength, 0.0f);
    r.modelEmissive[2] = finite_or(part.emissiveFactor.b * strength, 0.0f);
    // A custom material with alphaMode "clip" tests an alpha of its own, unknown here: half of its base colour texture's
    // is the usual one. Without a texture there is nothing to test.
    if (mat && mat->alphaMode == "clip")
        r.alphaCutoff = (mi.tex || part.texture) ? 0.5f : kRtAlphaNever;
    else if (!mat && part.alphaClip)
        r.alphaCutoff = std::clamp(finite_or(part.alphaCutoff, 0.5f), 0.0f, 1.0f);
    if (!device_->texture_table_supported()) return r;  // flat colour: no kernel could sample them
    // The textures, as part_draw picks them.
    const auto slot = [&](const TextureAsset* texture, bool colour, std::uint32_t shift) -> std::uint32_t {
        if (!texture) return 0;
        const gpu::View view = texture->gpu_view();
        const std::uint32_t index = view.id ? device_->texture_table_index(view) : gpu::kNoBindlessIndex;
        if (index == gpu::kNoBindlessIndex) {  // no image, or the table is full: the factor alone
            if (view.id && !warnedTable_) {
                warnedTable_ = true;
                FA_WARN("render",
                        "The texture table has no slot for more textures ({} slots): a ray hit shows the rest with "
                        "their factors alone. Hint: use fewer distinct textures, or texture atlases.",
                        gpu::kMaxTextureTableSlots);
            }
            return 0;
        }
        views_.push_back(view);
        r.texInfo |= std::uint32_t(texture->tex_fix(linear, colour)) << shift;
        return index + 1;
    };
    r.baseColorTex = slot(mi.tex ? mi.tex : part.texture, true, kRtTexBaseFixShift);
    r.normalTex = slot(mi.normalTex ? mi.normalTex : part.normalTex, false, kRtTexNormalFixShift);
    r.metalRoughTex = slot(part.mrTex, false, kRtTexMetalRoughFixShift);
    r.occlusionTex = slot(part.occlusionTex, false, kRtTexOcclusionFixShift);
    if (r.modelEmissive[0] > 0.0f || r.modelEmissive[1] > 0.0f || r.modelEmissive[2] > 0.0f)
        r.emissiveTex = slot(part.emissiveTex, true, kRtTexEmissiveFixShift);
    return r;
}

// ---- the geometry ------------------------------------------------------------------------------------------------

bool RtSurfaces::keys_of(const Source& s, Use& out) {
    const SubMesh& part = *s.part;
    const std::uint64_t vertices = std::uint64_t(std::max(part.vertexCount, 0));
    const std::uint64_t indices = std::uint64_t(std::max(part.indexCount - part.indexCount % 3, 0));
    if (!part.vb.id || !part.ib.id || vertices == 0 || indices == 0) return false;
    out = Use{};
    out.vertex = {part.vb.id, 0, vertices * kRtVertexWords * 4};
    out.index = {part.ib.id, std::uint64_t(std::max(part.ibOffset, 0)), indices * 4};
    if (part.uv1Vb.id) out.uv1 = {part.uv1Vb.id, std::uint64_t(std::max(part.uv1At, 0)), vertices * 8};
    if (s.positions.id) {
        out.positionStride = s.positionStride;
        out.positionWords = vertices * s.positionStride;
    }
    return true;
}

std::uint64_t RtSurfaces::words_needed(std::span<const Source> sources) const {
    std::set<Key> seen;
    std::uint64_t words = RtWordAllocator::kFirstWord;
    for (const Source& s : sources) {
        Use u;
        if (!keys_of(s, u)) continue;
        for (const Key& k : {u.vertex, u.index, u.uv1})
            if (k.buffer && seen.insert(k).second) words += k.bytes / 4;
        words += u.positionWords;
    }
    return words;
}

std::uint64_t RtSurfaces::take(const Key& key, gpu::Buffer source, std::vector<Copy>& copies) {
    if (auto f = shared_.find(key); f != shared_.end()) {
        ++f->second.users;
        return f->second.at;
    }
    const std::uint64_t at = words_.alloc(key.bytes / 4);
    if (!at) return 0;
    shared_.emplace(key, Shared{at, 1});
    copies.push_back({source, key.offset, at, key.bytes});
    return at;
}

void RtSurfaces::give_back(const Key& key) {
    const auto f = shared_.find(key);
    if (f == shared_.end() || --f->second.users > 0) return;
    words_.free(f->second.at, key.bytes / 4);
    shared_.erase(f);
}

bool RtSurfaces::acquire(const Source& s, std::vector<Copy>& copies) {
    Use u;
    if (!keys_of(s, u)) return true;  // nothing to hold: flat
    if (const auto f = uses_.find(s.blasId); f != uses_.end()) {
        const Use& old = f->second;
        if (old.vertex == u.vertex && old.index == u.index && old.uv1 == u.uv1 && old.positionWords == u.positionWords)
            return true;
        forget_blas(s.blasId);
    }
    u.vertexAt = take(u.vertex, s.part->vb, copies);
    u.indexAt = u.vertexAt ? take(u.index, s.part->ib, copies) : 0;
    u.uv1At = u.indexAt && u.uv1.buffer ? take(u.uv1, s.part->uv1Vb, copies) : 0;
    u.positionsAt = u.indexAt && u.positionWords ? words_.alloc(u.positionWords) : 0;
    const bool whole = u.indexAt && (!u.uv1.buffer || u.uv1At) && (!u.positionWords || u.positionsAt);
    if (!whole) {
        if (u.vertexAt) give_back(u.vertex);
        if (u.indexAt) give_back(u.index);
        if (u.uv1At) give_back(u.uv1);
        words_.free(u.positionsAt, u.positionWords);
        // The copies into blocks just given back must not run: another part may get that room.
        std::erase_if(copies, [&](const Copy& c) {
            return std::none_of(shared_.begin(), shared_.end(), [&](const auto& e) { return e.second.at == c.at; });
        });
        return false;
    }
    uses_.emplace(s.blasId, u);
    return true;
}

void RtSurfaces::forget_blas(std::uint32_t id) {
    const auto f = uses_.find(id);
    if (f == uses_.end()) return;
    const Use& u = f->second;
    give_back(u.vertex);
    give_back(u.index);
    if (u.uv1.buffer) give_back(u.uv1);
    words_.free(u.positionsAt, u.positionWords);
    uses_.erase(f);
}

void RtSurfaces::drop_regions() {
    shared_.clear();
    uses_.clear();
    words_.reset(capacity_);
}

void RtSurfaces::no_memory(std::uint64_t bytes) {
    noMemory_ = true;
    overBudget_ = true;
    if (warnedBuffer_) return;
    warnedBuffer_ = true;
    FA_WARN(
        "render",
        "Ray tracing scene: the {} KiB buffer of what a ray hit reads could not be made; hits are shaded with flat "
        "colours. Hint: free graphics memory (smaller textures, fewer meshes), then switch `rayTracing.surfaces` to "
        "`flat` and back to `full`.",
        (bytes + 1023) >> 10);
}

bool RtSurfaces::make_geometry(std::uint64_t words) {
    if (geometryView_.id) device_->destroy_view(geometryView_);
    geometryView_ = {};
    if (geometry_.id) device_->destroy_buffer(geometry_);
    geometry_ = {};
    capacity_ = 0;
    gpu::BufferDesc bd;
    bd.size = std::size_t(words * 4);
    bd.usage.storageBuffer = true;
    bd.usage.copyDst = true;
    bd.label = "rt surface geometry";
    geometry_ = device_->make_buffer(bd);
    if (device_->state(geometry_) == gpu::ResourceState::Valid)
        capacity_ = words;
    else {
        if (geometry_.id) device_->destroy_buffer(geometry_);
        geometry_ = {};
        no_memory(words * 4);
    }
    drop_regions();
    return capacity_ != 0;
}

bool RtSurfaces::ensure_records(std::uint32_t count) {
    if (records_.id && count <= recordsCapacity_) return true;
    if (recordsView_.id) device_->destroy_view(recordsView_);
    recordsView_ = {};
    if (records_.id) device_->destroy_buffer(records_);
    records_ = {};
    recordsCapacity_ = 0;
    std::uint32_t capacity = kMinRecords;
    while (capacity < count && capacity < (1u << 31)) capacity <<= 1;
    gpu::BufferDesc bd;
    bd.size = std::size_t(capacity) * sizeof(RtSurfaceRecord);
    bd.usage.storageBuffer = true;
    bd.usage.copyDst = true;  // not transient: a still frame reads the records written before it (RtScene)
    bd.label = "rt surface records";
    records_ = device_->make_buffer(bd);
    if (staging_.id) device_->destroy_buffer(staging_);
    staging_ = {};
    if (device_->state(records_) == gpu::ResourceState::Valid) {
        bd.usage = {};
        bd.usage.stagingBuffer = true;
        bd.usage.writeTransient = true;
        bd.usage.copySrc = true;
        bd.label = "rt surface records staging";
        staging_ = device_->make_buffer(bd);
    }
    if (!staging_.id || device_->state(staging_) != gpu::ResourceState::Valid) {
        if (records_.id) device_->destroy_buffer(records_);
        records_ = {};
        if (staging_.id) device_->destroy_buffer(staging_);
        staging_ = {};
        no_memory(std::uint64_t(bd.size));
        return false;
    }
    recordsCapacity_ = capacity;
    return true;
}

void RtSurfaces::record(gpu::CommandList& list, std::span<const Source> sources) {
    if (!device_) return;
    // Only what is in this frame's TLAS keeps its geometry here: the rest gives its room back.
    std::set<std::uint32_t> named;
    for (const Source& s : sources) named.insert(s.blasId);
    std::vector<std::uint32_t> gone;
    for (const auto& [id, use] : uses_)
        if (!named.contains(id)) gone.push_back(id);
    std::sort(gone.begin(), gone.end());
    for (std::uint32_t id : gone) forget_blas(id);
    if (sources.empty() || noMemory_) return;  // not asked again every frame: the flat kernels run (readable())
    if (!ensure_records(std::uint32_t(sources.size()))) return;
    const std::uint64_t range = device_->limits().maxStorageBufferRange;
    const std::uint64_t most = (range ? std::min(range, budget_) : budget_) / 4;
    const std::uint64_t need = words_needed(sources);
    if (!geometry_.id || (need > capacity_ && capacity_ < most)) {
        std::uint64_t words = kMinGeometryBytes / 4;
        while (words < need + need / 4 && words < most) words *= 2;
        if (!make_geometry(std::min(words, most))) return;
    }
    std::vector<Copy> copies;
    overBudget_ = false;
    bool fit = true;
    for (const Source& s : sources) fit = fit && acquire(s, copies);
    if (!fit) {
        // The free room is in pieces too small: start over.
        if (need <= capacity_) {
            drop_regions();
            copies.clear();
        }
        bool all = true;
        for (const Source& s : sources) all = acquire(s, copies) && all;
        overBudget_ = !all;
        if (!all && !warnedBudget_) {
            warnedBudget_ = true;
            FA_WARN(
                "render",
                "Ray tracing scene: the geometry of the traced meshes needs {} KiB and a ray hit can read {} KiB of "
                "it; the rest is shaded with flat colours. Hint: fewer or lighter meshes in view.",
                (need * 4 + 1023) >> 10, (most * 4) >> 10);
        }
    }
    copy_geometry(list, copies);
    write_records(list, sources, 0);
}

bool RtSurfaces::record_behind(gpu::CommandList& list, std::uint32_t front, std::span<const std::uint32_t> kept,
                               std::span<const Source> sources) {
    if (!device_ || noMemory_) return true;  // record() writes no record then either
    if (overBudget_ || !records_.id || front + sources.size() > recordsCapacity_) return false;
    std::set<std::uint32_t> named;
    for (const Source& s : sources) named.insert(s.blasId);
    std::vector<std::uint32_t> gone;
    for (const auto& [id, use] : uses_)
        if (!named.contains(id) && !std::binary_search(kept.begin(), kept.end(), id)) gone.push_back(id);
    std::sort(gone.begin(), gone.end());
    for (std::uint32_t id : gone) forget_blas(id);
    if (sources.empty()) return true;
    if (!geometry_.id) return false;
    std::vector<Copy> copies;
    bool fit = true;
    for (const Source& s : sources) fit = fit && acquire(s, copies);
    copy_geometry(list, copies);  // also when the rest did not fit: record() takes what is held as copied
    if (!fit) return false;
    write_records(list, sources, front);
    return true;
}

void RtSurfaces::copy_geometry(gpu::CommandList& list, const std::vector<Copy>& copies) {
    for (const Copy& c : copies) {
        gpu::BufferCopy copy;
        copy.src = c.source;
        copy.srcOffset = std::size_t(c.sourceOffset);
        copy.dst = geometry_;
        copy.dstOffset = std::size_t(c.at * 4);
        copy.size = std::size_t(c.bytes);
        list.copy_buffer_to_buffer(copy);
    }
}

void RtSurfaces::write_records(gpu::CommandList& list, std::span<const Source> sources, std::uint32_t front) {
    std::vector<RtSurfaceRecord> out;
    out.reserve(sources.size());
    std::set<std::uint64_t> posed;  // a skinned BLAS several instances name is copied once
    for (const Source& s : sources) {
        RtSurfaceRecord& r = *s.record;
        if (const auto f = uses_.find(s.blasId); f != uses_.end()) {
            const Use& u = f->second;
            r.vertexOffset = std::uint32_t(u.vertexAt);
            r.indexOffset = std::uint32_t(u.indexAt);
            r.uv1Offset = std::uint32_t(u.uv1At);
            r.vertexCount = std::uint32_t(u.vertex.bytes / (kRtVertexWords * 4));
            r.triangleCount = std::uint32_t(u.index.bytes / 12);
            r.positionOffset = std::uint32_t(u.positionsAt ? u.positionsAt : u.vertexAt);
            r.positionStride = u.positionsAt ? u.positionStride : kRtVertexWords;
            if (u.positionsAt && posed.insert(u.positionsAt).second) {
                gpu::BufferCopy copy;
                copy.src = s.positions;
                copy.dst = geometry_;
                copy.dstOffset = std::size_t(u.positionsAt * 4);
                copy.size = std::size_t(u.positionWords * 4);
                list.copy_buffer_to_buffer(copy);
            }
        }
        out.push_back(r);
    }
    gpu::BufferWrite w;
    w.data = gpu::Range{out.data(), out.size() * sizeof(RtSurfaceRecord)};
    w.buffer = staging_;
    w.size = out.size() * sizeof(RtSurfaceRecord);
    list.write_buffer(w);
    gpu::BufferCopy written;
    written.src = staging_;
    written.dst = records_;
    written.dstOffset = std::size_t(front) * sizeof(RtSurfaceRecord);
    written.size = w.size;
    list.copy_buffer_to_buffer(written);
}

std::uint64_t RtSurfaces::used_bytes() const { return geometry_.id ? words_.end() * 4 : 0; }

gpu::View RtSurfaces::buffer_view(gpu::Buffer buffer, int stride, const char* label) {
    gpu::ViewDesc vd{};
    vd.storageBuffer.buffer = buffer;
    // A StructuredBuffer of D3D12 needs the element's size: without it the view is raw and a kernel reads zeros.
    vd.storageBuffer.structureStride = stride;
    vd.label = label;
    const gpu::View view = device_->make_view(vd);
    if (view.id && device_->state(view) != gpu::ResourceState::Valid) {
        device_->destroy_view(view);
        return {};
    }
    return view;
}

void RtSurfaces::declare(gpu::ShaderDesc& d, gpu::Backend backend, int geometrySlot, int surfacesSlot) {
    const auto buffer = [&](int slot, int reg, int msl, int vk) {
        gpu::ShaderStorageBufferView& b = d.views[slot].storageBuffer;
        b.stage = gpu::ShaderStage::Compute;
        b.readonly = true;
        b.binding.hlslRegister = std::uint8_t(reg);
        b.binding.mslIndex = std::uint8_t(msl);
        b.binding.spirvSet = 0;
        b.binding.spirvBinding = std::uint8_t(vk);
    };
    buffer(geometrySlot, 6, 12, 10);
    buffer(surfacesSlot, 7, 13, 11);
    d.usesTextureTable = true;
    if (backend != gpu::Backend::D3d12 && backend != gpu::Backend::Vulkan) return;  // the MSL has them as constants
    for (int i = 0; i < 4; ++i) {
        d.samplers[i].stage = gpu::ShaderStage::Compute;
        d.samplers[i].samplerType = gpu::SamplerType::Filtering;
        d.samplers[i].binding.hlslRegister = std::uint8_t(i);
        d.samplers[i].binding.spirvSet = 0;
        d.samplers[i].binding.spirvBinding = std::uint8_t(12 + i);
    }
}

bool RtSurfaces::bind(gpu::Bindings& b, int geometrySlot, int surfacesSlot) {
    if (!readable() || !geometry_.id || !records_.id) return false;
    if (!geometryView_.id) geometryView_ = buffer_view(geometry_, 4, "rt surface geometry view");
    if (!recordsView_.id) recordsView_ = buffer_view(records_, int(sizeof(RtSurfaceRecord)), "rt surface records view");
    if (!geometryView_.id || !recordsView_.id) return false;
    b.views[geometrySlot] = geometryView_;
    b.views[surfacesSlot] = recordsView_;
    const gpu::Backend backend = device_->backend();
    if (backend != gpu::Backend::D3d12 && backend != gpu::Backend::Vulkan) return true;
    for (int i = 0; i < 4; ++i) {  // linear repeat, nearest repeat, linear clamp, nearest clamp
        if (!samplers_[std::size_t(i)].id) {
            const gpu::Filter filter = (i & 1) ? gpu::Filter::Nearest : gpu::Filter::Linear;
            const gpu::Wrap wrap = i < 2 ? gpu::Wrap::Repeat : gpu::Wrap::ClampToEdge;
            gpu::SamplerDesc sd{};
            sd.minFilter = sd.magFilter = sd.mipmapFilter = filter;
            sd.wrapU = sd.wrapV = sd.wrapW = wrap;
            sd.label = "rt surface sampler";
            samplers_[std::size_t(i)] = device_->make_sampler(sd);
        }
        if (!samplers_[std::size_t(i)].id) return false;
        b.samplers[i] = samplers_[std::size_t(i)];
    }
    return true;
}

void RtSurfaces::release() {
    if (device_) {
        if (geometryView_.id) device_->destroy_view(geometryView_);
        if (recordsView_.id) device_->destroy_view(recordsView_);
        for (const gpu::Sampler sampler : samplers_)
            if (sampler.id) device_->destroy_sampler(sampler);
        if (geometry_.id) device_->destroy_buffer(geometry_);
        if (staging_.id) device_->destroy_buffer(staging_);
        if (records_.id) device_->destroy_buffer(records_);
    }
    geometry_ = {};
    staging_ = {};
    records_ = {};
    geometryView_ = {};
    recordsView_ = {};
    samplers_ = {};
    overBudget_ = false;
    noMemory_ = false;
    capacity_ = 0;
    recordsCapacity_ = 0;
    drop_regions();
    views_.clear();
}

}  // namespace fa::render
