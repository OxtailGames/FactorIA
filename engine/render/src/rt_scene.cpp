// The acceleration structures of the scene (M79 P1s). See rt_scene.h and docs/design/ARCHITECTURE_RT_SCENE.md.
#include "rt_scene.h"

#include <algorithm>
#include <utility>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <limits>
#include <tuple>

#include "color_space.h"
#include "fa/core/log.h"
#include "render_internal.h"
#include "render_jobs.h"
#include "render_scene.h"
#include "rt_skin.h"

namespace fa::render {

namespace {

constexpr std::uint32_t kMinRecordCapacity = 256;  // records the buffer holds at least (24 KB)
constexpr std::uint32_t kMinTlasCapacity = 256;
// A retired BLAS is destroyed this many frames after the frame it was retired in: the TLAS of every frame the GPU may still be executing
// names it (a TLAS does not keep its BLASes alive), and the CPU runs kInflightFrames ahead.
constexpr std::uint64_t kRetireFrames = std::uint64_t(gpu::kInflightFrames) + 1;

// Whether a part has anything a build can read.
bool traceable_part(const SubMesh& sm) {
    return sm.vb.id && sm.ib.id && sm.vertexCount >= 3 && sm.indexCount - sm.indexCount % 3 >= 3;
}

float saturate01(float v) { return v > 0.0f ? (v < 1.0f ? v : 1.0f) : 0.0f; }  // NaN gives 0

// Whether an instance placed by `m` keeps a cut `error` model units from its mesh within what a ray may be lifted: the
// longest of its axes is what the error grows by.
bool cut_fits(const Mat4& m, float error) {
    float scale = 0.0f;
    for (int c = 0; c < 3; ++c)
        scale = std::max(scale, std::sqrt(m.at(c, 0) * m.at(c, 0) + m.at(c, 1) * m.at(c, 1) + m.at(c, 2) * m.at(c, 2)));
    return !(error * scale > kRayProxyMaxWorldError);
}

// Which mesh of a clustered model an item is traced as: its coarse cut where its scale lets it, or one of the two
// whatever its place (the items the records are copied from).
enum class Detail : std::uint8_t { ByScale, Cut, Whole };

std::uint32_t next_pow2(std::uint32_t v) {
    std::uint32_t p = 1;
    while (p < v && p < (1u << 31)) p <<= 1;
    return p;
}

std::uint64_t round_up_u64(std::uint64_t v, std::uint64_t unit) { return (v + unit - 1) / unit * unit; }

gpu::AccelBuildFlags blas_flags() {
    gpu::AccelBuildFlags f;
    f.preferFastTrace = true;  // built once, traced every frame
    f.allowCompaction = true;  // query_compacted_size + copy (Compact) after the first build
    return f;
}

gpu::AccelBuildFlags tlas_flags() {
    gpu::AccelBuildFlags f;
    f.preferFastBuild = true;  // rebuilt every frame
    f.preferFastTrace = false;
    return f;
}

// A signature of what a build reads of a mesh: the buffers and ranges of every part.
std::uint64_t mesh_signature(const MeshAsset& m) {
    std::uint64_t h = 1469598103934665603ull;
    const auto mix = [&h](std::uint64_t v) {
        h ^= v + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
        h *= 1099511628211ull;
    };
    mix(m.parts.size());
    for (const SubMesh& p : m.parts) {
        mix(p.vb.id);
        mix(p.skinVb.id);
        mix(p.ib.id);
        mix(std::uint64_t(std::uint32_t(p.ibOffset)));
        mix(std::uint64_t(std::uint32_t(p.vertexCount)));
        mix(std::uint64_t(std::uint32_t(p.indexCount)));
    }
    return h;
}

}  // namespace

RtScene::~RtScene() { release(); }

bool RtScene::configure(gpu::Device* device, bool on, std::uint32_t maxInstances) {
    if (!on || !device || !device->features().accelerationStructure) {
        release();
        return false;
    }
    if (device_ != device) release();
    device_ = device;
    surfaces_.configure(device_, wantSurfaces_);
    maxInstances_ = maxInstances;
    std::uint32_t cap = std::max<std::uint32_t>(1, maxInstances);
    const std::uint32_t limit = device->limits().maxAccelInstances;
    if (limit > 0) cap = std::min(cap, limit);
    cap = std::min(cap, kRtMaxInstanceIndex + 1);  // customIndex is 24 bits
    if (cap != cap_) warnedCap_ = false;
    cap_ = cap;
    stats_.cap = cap_;
    return true;
}

void RtScene::warn_once(bool& flag, const char* what, const std::string& message) {
    if (flag) return;
    flag = true;
    FA_WARN("render", "Ray tracing scene: {}: {}", what, message);
}

std::int32_t RtScene::take_slot() {
    if (!freeSlots_.empty()) {
        const std::int32_t s = freeSlots_.back();
        freeSlots_.pop_back();
        return s;
    }
    if (slotHigh_ >= std::int32_t(kSizeSlots)) return -1;
    if (!sizeBuffer_.id) {
        gpu::BufferDesc bd;
        bd.size = std::size_t(kSizeSlots) * 8;
        bd.usage.storageBuffer = true;
        bd.usage.copyDst = true;
        bd.label = "rt compacted sizes";
        sizeBuffer_ = device_->make_buffer(bd);
        if (device_->state(sizeBuffer_) != gpu::ResourceState::Valid) {
            if (sizeBuffer_.id) device_->destroy_buffer(sizeBuffer_);
            sizeBuffer_ = {};
            slotHigh_ = std::int32_t(kSizeSlots);  // no buffer: no BLAS is compacted
            return -1;
        }
    }
    return slotHigh_++;
}

void RtScene::retire_blas(gpu::AccelStructure structure) {
    if (device_ && structure.id) graveyard_.push_back({structure, frameCounter_});
}

void RtScene::drain_graveyard(bool all) {
    std::size_t n = 0;
    while (n < graveyard_.size() && (all || graveyard_[n].frame + kRetireFrames <= frameCounter_)) {
        device_->destroy_accel_structure(graveyard_[n].structure);
        ++n;
    }
    graveyard_.erase(graveyard_.begin(), graveyard_.begin() + std::ptrdiff_t(n));
}

void RtScene::free_blas(std::uint32_t id) {
    auto it = blas_.find(id);
    if (it == blas_.end()) return;
    surfaces_.forget_blas(id);
    Blas& b = it->second;
    if (b.skinned) {  // its own buffer and view go with it; the structure waits for the frames in flight
        skinned_.erase(SkinKey{b.entity, b.mesh, b.part});
        if (b.outView.id) device_->destroy_view(b.outView);
        if (b.positions.id) device_->destroy_buffer(b.positions);
        if (b.structure.id) retire_blas(b.structure);
        blas_.erase(it);
        return;
    }
    front_ = 0;  // the instances kept may name it
    recordsKey_ = 0;
    if (b.slot >= 0 && b.state == State::Queried)
        freeSlots_.push_back(b.slot);  // a Reading one frees its slot when the answer comes
    retire_blas(b.structure);
    retire_blas(b.compact);
    const auto drop = [id](std::vector<std::uint32_t>& v) { v.erase(std::remove(v.begin(), v.end(), id), v.end()); };
    drop(pending_);
    drop(queried_);
    drop(copyPending_);
    drop(swap_);
    blas_.erase(it);
}

void RtScene::free_mesh_entry(MeshEntry& e) {
    for (std::uint32_t id : e.blas)
        if (id) free_blas(id);
    e.blas.clear();
    for (SkinSource& s : e.sources) destroy_source(s);
    e.sources.clear();
}

const MeshAsset* RtScene::traced(const MeshAsset& mesh, float& error) {
    error = 0.0f;
    if (wholeNow_ || proxies_.share() >= 1.0f) return &mesh;
    const RayProxies::Proxy* p = proxies_.held(mesh);
    if (!p) {
        drop_proxy(&mesh);  // one of an older version of its geometry
        p = &proxies_.ask(mesh, rayLimits_);
    }
    if (p->pending()) {
        ++proxiesPending_;
        // Traced whole only if that costs nothing: its BLASes are there from before.
        const auto it = meshes_.find(&mesh);
        const bool built =
            it != meshes_.end() && it->second.version == mesh.geometryVersion &&
            std::any_of(it->second.blas.begin(), it->second.blas.end(), [](std::uint32_t id) { return id != 0; });
        return built ? &mesh : nullptr;
    }
    if (!p->mesh) return &mesh;
    error = p->error;
    return p->mesh.get();
}

void RtScene::drop_proxy(const MeshAsset* source) {
    settled_ = still_ = false;
    if (const std::unique_ptr<MeshAsset> proxy = proxies_.take(source)) {
        forget(proxy.get());  // its BLASes go with its buffers
        RayProxies::destroy(*device_, *proxy);
    }
}

void RtScene::set_ray_detail(float share, bool wholeNow, const ImportLimits& limits) {
    rayLimits_ = limits;
    wholeNow_ = wholeNow;
    share = std::isfinite(share) ? std::clamp(share, 0.001f, 1.0f) : 1.0f;
    if (share == proxies_.share()) return;
    if (device_)
        for (const MeshAsset* source : proxies_.sources()) drop_proxy(source);
    proxies_.set_share(share);
}

void RtScene::forget(const MeshAsset* mesh) {
    settled_ = still_ = false;
    invalidate_records();  // they point at meshes
    if (!device_) return;
    drop_proxy(mesh);
    std::vector<std::uint32_t>
        mine;  // the skinned instances of the asset (their entities may live on: they are made again if it comes back)
    for (const auto& [id, b] : blas_)
        if (b.skinned && b.mesh == mesh) mine.push_back(id);
    for (std::uint32_t id : mine) free_blas(id);
    auto it = meshes_.find(mesh);
    if (it == meshes_.end()) return;
    free_mesh_entry(it->second);
    meshes_.erase(it);
}

void RtScene::release() {
    settled_ = still_ = false;
    // Anything the GPU may still read or write: the TLAS, a BLAS, a retired object, one of the buffers and views, a read in flight, a
    // source view of a skinned mesh. A scene that never built anything (ray tracing turned on and off before a frame, a device
    // that failed to make its objects) has nothing to wait for.
    bool anyAlive = tlas_.id || !blas_.empty() || !graveyard_.empty() || recordsBuffer_.id || scratch_.id ||
                    sizeBuffer_.id || paletteBuffer_.id || paletteView_.id || readTicket_.valid() ||
                    surfaces_.alive() || customRows_.id;
    for (const auto& [mesh, e] : meshes_) anyAlive = anyAlive || !e.sources.empty();
    if (device_ && anyAlive) {
        // The frames in flight may still trace the TLAS and the BLASes: wait for the GPU once (turning ray tracing off, a new device, the
        // renderer's shutdown; never per frame) so everything can go now. A device that orders its work itself does nothing here.
        if (const Result<void> idle = device_->wait_idle(); !idle)
            FA_WARN(
                "render",
                "Ray tracing scene: the GPU could not be waited for before the acceleration structures are freed: {}",
                idle.error().message);
        release_skin();
        if (readTicket_.valid()) device_->release_buffer_read(readTicket_);
        for (auto& [id, b] : blas_) {
            if (b.structure.id) device_->destroy_accel_structure(b.structure);
            if (b.compact.id) device_->destroy_accel_structure(b.compact);
        }
        drain_graveyard(true);
        if (tlas_.id) device_->destroy_accel_structure(tlas_);
        for (gpu::Buffer* b : {&recordsBuffer_, &recordsStaging_, &scratch_, &sizeBuffer_})
            if (b->id) device_->destroy_buffer(*b);
    }
    surfaces_.configure(nullptr, false);
    release_custom_rows();
    if (device_) proxies_.destroy_all(*device_);
    proxiesPending_ = 0;
    customPasses_ = 0;
    blas_.clear();
    meshes_.clear();
    pending_.clear();
    queried_.clear();
    copyPending_.clear();
    swap_.clear();
    freeSlots_.clear();
    reading_.clear();
    items_.clear();
    invalidate_records();
    instances_.clear();
    lastTraceable_ = 0;
    frame_.clear();
    previous_.clear();
    readTicket_ = {};
    tlas_ = {};
    recordsBuffer_ = {};
    recordsStaging_ = {};
    scratch_ = {};
    sizeBuffer_ = {};
    slotHigh_ = 0;
    tlasCapacity_ = 0;
    recordsCapacity_ = 0;
    scratchSize_ = 0;
    tlasBuilt_ = false;
    tlasInstances_ = 0;
    collected_ = false;
    device_ = nullptr;
    cap_ = 0;
    maxInstances_ = 0;
    stats_ = {};
    warnedCap_ = warnedSkinned_ = warnedBlasMake_ = warnedBlasBuild_ = warnedTlasMake_ = warnedTlasBuild_ =
        warnedBuffers_ = warnedRead_ = warnedSkinKernel_ = warnedGeoCache_ = false;
    graveyard_.clear();
}

void RtScene::shift(const Vec3& offset) {
    settled_ = still_ = false;
    invalidate_records();
    // The records of the frame before are world positions (the temporal effects of later packages reproject from them): the entity moved
    // with the world, so each is `offset` closer to the origin.
    for (RtInstanceRecord& r : previous_) {
        r.objectToWorld[3] -= offset.x;
        r.objectToWorld[7] -= offset.y;
        r.objectToWorld[11] -= offset.z;
    }
}

std::vector<std::uint32_t> RtScene::blas_ids_of(const MeshAsset* mesh) const {
    auto it = meshes_.find(mesh);
    return it == meshes_.end() ? std::vector<std::uint32_t>{} : it->second.blas;
}

std::string RtScene::blas_state(std::uint32_t id) const {
    auto it = blas_.find(id);
    if (it == blas_.end()) return "gone";
    switch (it->second.state) {
        case State::Pending: return "pending";
        case State::Built: return it->second.compactedSize ? "compacted" : "built";
        case State::Queried: return "queried";
        case State::Reading: return "reading";
        case State::CopyPending: return "compact-pending";
        case State::Swap: return "swap";
        case State::Compacted: return "compacted";
        case State::Failed: return "failed";
    }
    return "?";
}

// ---- compaction ------------------------------------------------------------------------------------------------------------------

void RtScene::apply_compacted(std::uint32_t id, std::uint64_t size) {
    auto it = blas_.find(id);
    if (it == blas_.end() || it->second.state != State::Reading) return;
    Blas& b = it->second;
    b.state = State::Built;
    if (size == 0 || size >= b.size) return;  // not smaller: the original stays
    gpu::AccelStructureDesc d;
    d.kind = gpu::AccelKind::Blas;
    d.size = size;
    const std::string label = b.label + " (compacted)";
    d.label = label.c_str();
    const Result<gpu::AccelStructure> made = device_->make_accel_structure(d);
    if (!made) return;  // keep the original; the device reported why
    b.compact = made.value();
    b.compactedSize = size;
    b.state = State::CopyPending;
    copyPending_.push_back(id);
}

void RtScene::poll_compaction(bool headless, const std::function<void()>& commit) {
    const auto apply = [&](const std::vector<std::uint8_t>& bytes) {
        for (const Reading& r : reading_) {
            std::uint64_t value = 0;
            const std::size_t at = std::size_t(r.slot) * 8;
            if (at + 8 <= bytes.size())
                for (int i = 0; i < 8; ++i) value |= std::uint64_t(bytes[at + std::size_t(i)]) << (8 * i);
            freeSlots_.push_back(r.slot);
            apply_compacted(r.id, value);
        }
        reading_.clear();
    };
    const auto give_up = [&](const std::string& why) {
        // The originals stay as they are (no compaction): the scene works, it only keeps a bigger BLAS.
        for (const Reading& r : reading_) {
            freeSlots_.push_back(r.slot);
            auto it = blas_.find(r.id);
            if (it != blas_.end() && it->second.state == State::Reading) it->second.state = State::Built;
        }
        reading_.clear();
        warn_once(warnedRead_, "the compacted size of a BLAS could not be read back",
                  why + " The acceleration structures stay at their built size (more memory, the same picture).");
    };
    std::vector<std::uint8_t> bytes;
    if (readTicket_.valid()) {
        if (device_->poll_buffer_read(readTicket_, bytes, headless)) {
            readTicket_ = {};
            readPolls_ = 0;
            readLost_ = false;
            apply(bytes);
        } else {
            // A copy that failed on the GPU answers false like one that is still on its way. A wait that brings nothing, or
            // this many frames without an answer, is a lost read: the sizes are still in the buffer, so they are asked for
            // once more, and a second loss in a row leaves these structures at their built size.
            if (!headless && ++readPolls_ < kReadPollsLost) return;  // not there yet: the next frame asks again
            device_->release_buffer_read(readTicket_);
            readTicket_ = {};
            readPolls_ = 0;
            if (readLost_) {
                readLost_ = false;
                give_up("The GPU never finished the copy of the sizes, twice in a row.");
            } else {
                readLost_ = true;
                for (const Reading& r : reading_) {
                    auto it = blas_.find(r.id);
                    if (it == blas_.end() || it->second.state != State::Reading) {
                        freeSlots_.push_back(r.slot);
                        continue;
                    }
                    it->second.state = State::Queried;
                    queried_.push_back(r.id);
                }
                reading_.clear();
            }
        }
    }
    if (queried_.empty()) return;
    if (commit) commit();  // the queries are recorded in a frame that must reach the GPU before they are read
    for (std::uint32_t id : queried_) {
        Blas& b = blas_.at(id);
        b.state = State::Reading;
        reading_.push_back({id, b.slot});
    }
    queried_.clear();
    const std::size_t bytesToRead = std::size_t(slotHigh_) * 8;
    if (device_->async_read_supported()) {
        const Result<gpu::ReadTicket> asked = device_->request_buffer_read(sizeBuffer_, 0, bytesToRead);
        if (asked && asked.value().valid()) {
            readTicket_ = asked.value();
            return;  // polled by a later frame
        }
        if (asked) {  // every slot is in flight: ask again next frame
            for (const Reading& r : reading_) blas_.at(r.id).state = State::Queried, queried_.push_back(r.id);
            reading_.clear();
            return;
        }
        give_up(asked.error().message);
        return;
    }
    // The synchronous read BLOCKS the render thread until the GPU has finished the frames before (the commit above sent them). It is
    // only reached where the device cannot read asynchronously (the RecordingDevice, a headless run, a backend with no ticket
    // support), where the wait is what makes a result independent of the GPU's speed; on a window the asynchronous read above is used.
    const Result<void> got = device_->read_buffer(sizeBuffer_, 0, bytesToRead, bytes);
    if (!got) {
        give_up(got.error().message);
        return;
    }
    apply(bytes);
}

// ---- frame -----------------------------------------------------------------------------------------------------------------------

void RtScene::begin_frame(bool headless, const std::function<void()>& commit) {
    collected_ = false;
    proxiesPending_ = 0;
    if (!device_) return;
    ++frameCounter_;
    drain_graveyard(false);
    // The compacted copies the frame before recorded are done: the compact BLAS takes the place of the original. The TLAS of the frames
    // in flight still names the original, so it is retired (destroyed kRetireFrames frames from now), not destroyed.
    for (std::uint32_t id : swap_) {
        auto it = blas_.find(id);
        if (it == blas_.end()) continue;
        Blas& b = it->second;
        retire_blas(b.structure);
        b.structure = b.compact;
        front_ = 0;  // the instances kept name the one retired
        b.compact = {};
        b.size = b.compactedSize;
        b.state = State::Built;
    }
    swap_.clear();
    poll_compaction(headless, commit);
}

std::uint32_t RtScene::blas_for(const MeshAsset& mesh, std::size_t part, const std::string& key, bool& untraceable) {
    untraceable = false;
    const SubMesh& sm = mesh.parts[part];
    const int indices = sm.indexCount - sm.indexCount % 3;
    if (!traceable_part(sm)) {
        untraceable = true;
        return 0;
    }
    Blas b;
    b.id = nextId_++;
    b.label = std::format("blas:{}#{}", key, part);
    b.triangles.vertexBuffer = sm.vb;
    b.triangles.vertexOffset = 0;  // MeshVertex starts with the position
    b.triangles.vertexStride = sizeof(MeshVertex);
    b.triangles.vertexCount = std::uint32_t(sm.vertexCount);
    b.triangles.vertexFormat = gpu::VertexFormat::Float3;
    b.triangles.indexBuffer = sm.ib;
    b.triangles.indexOffset = std::size_t(std::max(sm.ibOffset, 0));
    b.triangles.indexType = gpu::IndexType::Uint32;
    b.triangles.indexCount = std::uint32_t(indices);
    // Not opaque: the BLAS is the geometry only and is shared by every material; the instance forces it opaque (AccelInstance::opaque)
    // wherever the material has no alpha test.
    b.triangles.opaque = false;
    const std::array<gpu::AccelTriangles, 1> geometry{b.triangles};
    const Result<gpu::AccelSizes> sizes = device_->blas_sizes(geometry, blas_flags());
    if (!sizes) {
        b.state = State::Failed;
        warn_once(warnedBlasMake_, "a mesh could not get an acceleration structure",
                  std::format("'{}' part {}: {} Its instances are not traced.", key, part, sizes.error().message));
    } else {
        gpu::AccelStructureDesc d;
        d.kind = gpu::AccelKind::Blas;
        d.size = sizes.value().structure;
        d.label = b.label.c_str();
        const Result<gpu::AccelStructure> made = device_->make_accel_structure(d);
        if (!made) {
            b.state = State::Failed;
            warn_once(warnedBlasMake_, "a mesh could not get an acceleration structure",
                      std::format("'{}' part {}: {} Its instances are not traced.", key, part, made.error().message));
        } else {
            b.structure = made.value();
            b.size = sizes.value().structure;
            b.buildScratch = sizes.value().buildScratch;
            pending_.push_back(b.id);
        }
    }
    const std::uint32_t id = b.id;
    blas_.emplace(id, std::move(b));
    return id;
}

bool RtScene::inside_volume(const Vec3& p) const {
    for (const VolumeBox& v : volumes_) {
        const Vec3 q = v.toLocal.transform_point(p);
        if (q.x >= v.lo.x && q.y >= v.lo.y && q.z >= v.lo.z && q.x <= v.hi.x && q.y <= v.hi.y && q.z <= v.hi.z)
            return true;
    }
    return false;
}

// The BLASes of the instances that stay (an item the cap left out makes none): made on first sight, made again when the
// geometry of the asset changed (the old ones are retired, not destroyed: a TLAS of a frame in flight names them).
void RtScene::resolve_blas(std::vector<Item>& items) {
    std::size_t out = 0;
    for (std::size_t i = 0; i < items.size(); ++i) {
        Item& it = items[i];
        const MeshAsset& mesh = *it.mesh;
        MeshEntry& e = meshes_[it.mesh];
        if (e.checkedFrame != frameCounter_ || e.blas.size() != mesh.parts.size()) {
            e.checkedFrame = frameCounter_;
            const std::uint64_t sig = mesh_signature(mesh);
            if (e.blas.size() != mesh.parts.size() || e.version != mesh.geometryVersion || e.signature != sig) {
                free_mesh_entry(e);
                e.version = mesh.geometryVersion;
                e.signature = sig;
                e.blas.assign(mesh.parts.size(), 0);
                e.untraceable.assign(mesh.parts.size(), 0);
            }
        }
        const SubMesh& part = mesh.parts[it.part];
        if (it.skinned && !it.joints && it.morph >= 0) {
            // A morph-only part whose delta buffer cannot be had (the budget, the GPU's storage range, a failed buffer) would be skinned every
            // frame into a copy of the base shape: it takes the static BLAS instead.
            // (A part whose source views cannot be made is left to plan_skin, which says so.)
            if (skin_sources(e, mesh, it.part) && !morph_source(e, mesh, it.part)) {
                it.skinned = false;
                it.morph = -1;
                it.morphGrow = 0.0f;
                it.record.flags &= ~kRtFlagSkinned;
            }
        }
        if (it.skinned) {  // its BLAS is the instance's own (prepare_skinned); a static one only if an item draws the part unskinned
            if (out != i) items[out] = std::move(items[i]);
            ++out;
            continue;
        }
        std::uint32_t& id = e.blas[it.part];
        if (!id && !e.untraceable[it.part]) {
            bool bad = false;
            id = blas_for(mesh, it.part, mesh.key, bad);
            e.untraceable[it.part] = bad ? 1 : 0;
        }
        // The weights went back to 0 and the static BLAS is not built yet: the part keeps its own BLAS (skinned to the base shape) for the
        // frames until it is, instead of leaving the TLAS.
        if (id && part.morph && !skinned_.empty() && std::uint32_t(part.vertexCount) <= kRtSkinMaxPartVertices) {
            const auto own = skinned_.find(SkinKey{it.entity, &mesh, it.part});
            const auto st = blas_.find(id);
            if (own != skinned_.end() && st != blas_.end() && st->second.state == State::Pending) {
                it.skinned = true;
                it.joints = false;
                it.morph = -1;
                it.morphGrow = 0.0f;
                it.morphMaxDelta = part.morphMaxDelta;
                it.vertexCount = std::uint32_t(part.vertexCount);
                it.record.flags |= kRtFlagSkinned;
                if (out != i) items[out] = std::move(items[i]);
                ++out;
                continue;
            }
        }
        if (!id) {
            ++stats_.skippedUntraceable;
            if (it.instance.mask & kRtMaskAnyCaster) ++stats_.untracedCasters;
            continue;
        }
        it.blasId = id;
        it.record.blasId = id;
        if (out != i) items[out] = std::move(items[i]);
        ++out;
    }
    items.resize(out);
}

void RtScene::proxy_stats(const std::vector<Item>& items, std::uint32_t& instances, float& error) {
    for (const Item& it : items) {
        if (!(it.cutError > 0.0f)) continue;
        ++instances;
        const float* t = it.instance.transform;  // row-major 3x4: its columns are the scaled axes
        float scale = 0.0f;
        for (int c = 0; c < 3; ++c)
            scale = std::max(scale, std::sqrt(t[c] * t[c] + t[4 + c] * t[4 + c] + t[8 + c] * t[8 + c]));
        error = std::max(error, it.cutError * scale);
    }
}

void RtScene::invalidate_records() {
    recordItems_.clear();
    recordsKey_ = recordsGlowKey_ = 0;
    front_ = 0;
}

void RtScene::collect(const std::vector<MeshItem>& opaque, const std::vector<MeshItem>& blended, const Vec3& camera,
                      bool linear, const GpuRayScene* gpu) {
    static const std::vector<MeshItem> noGroups;
    static const std::vector<GpuRayRecord> noRecords;
    const std::vector<MeshItem>& groups = gpu ? gpu->groups : noGroups;
    const std::vector<GpuRayRecord>& records = gpu ? gpu->records : noRecords;
    still_ = false;
    glowsSeen_ = false;
    fresh_.clear();
    volumes_.clear();
    collected_ = true;
    customPasses_ = 0;
    customValues_.clear();
    stats_.candidates = stats_.instances = stats_.droppedOverCap = 0;
    stats_.skippedSkinned = stats_.skippedImpostor = stats_.skippedTerrain = stats_.skippedFading =
        stats_.skippedBaked = 0;
    stats_.skippedGpuDriven = stats_.skippedUntraceable = stats_.skippedNoBlas = 0;
    stats_.untracedCasters = stats_.tintCasters = stats_.tintVolumes = stats_.solidGlass = 0;
    stats_.skinnedInstances = stats_.morphedInstances = 0;
    stats_.cap = cap_;
    if (!device_) return;
    surfaces_.begin_frame();
    paletteRows_.clear();
    morphLists_.clear();
    morph_evict_names(morphNames_, frameCounter_, kMorphNameCacheMax);
    proxies_.update(*device_);
    fresh_.reserve(opaque.size() + blended.size());
    // The instances of one mesh item, appended to `out`. `source` is its place in the list mark_glass() is given.
    const auto add = [&](const MeshItem& mi, bool isBlended, std::uint32_t source, const Color& tintColor,
                         std::vector<Item>& out, Detail detail) {
        ++stats_.candidates;
        if (!mi.mesh || !mi.mr) return;
        const bool casts = mi.mr->castShadows;
        if (mi.water) {  // a moving surface the ray tracing scene does not hold (renderer_water.h)
            if (casts) ++stats_.untracedCasters;
            return;
        }
        if (mi.terrain) {
            ++stats_.skippedTerrain;
            if (casts) ++stats_.untracedCasters;
            return;
        }
        if (mi.shell) {
            if (casts) ++stats_.untracedCasters;
            return;  // a layer of a Shells: the ray tracing scene holds the mesh itself, not its strands (docs/OUTDOORS.md)
        }
        if (mi.baked) {  // a crowd agent with a baked or a live pose (renderer_crowd.h): thousands of them, drawn in the raster only
            ++stats_.skippedBaked;
            if (casts) ++stats_.untracedCasters;
            if (!warnedBaked_) {
                warnedBaked_ = true;
                FA_WARN("render", "Ray tracing scene: the agents of a Crowd (the ones with a pose of their own, "
                                  "the ones that play a baked "
                                  "animation and the far ones, drawn as impostor cards) are left out of the "
                                  "acceleration structure, so they "
                                  "cast no ray-traced shadow and appear in no reflection. Hint: nothing to fix for "
                                  "a crowd; a character that "
                                  "must appear in ray-traced reflections is an entity with its own Animator.");
            }
            return;
        }
        if (mi.geoCache) {  // new vertices every frame: a BLAS would be built again for each (docs/assets)
            if (casts) ++stats_.untracedCasters;
            if (!warnedGeoCache_) {
                warnedGeoCache_ = true;
                FA_WARN("render", "Ray tracing scene: the meshes of GeometryCache components are left out of the "
                                  "acceleration structure, so they cast no ray-traced shadow and appear in no "
                                  "ray-traced reflection (shadow maps and screen-space effects still see them). Hint: "
                                  "nothing to fix in the project.");
            }
            return;
        }
        if (mi.impostor) {
            ++stats_.skippedImpostor;
            if (casts) ++stats_.untracedCasters;
            return;
        }
        if (mi.lodFade < 0.0f && !mi.foliage) {  // the level fading out: the level fading in (or settled) is the pick
            ++stats_.skippedFading;
            return;
        }
        if (mi.material && !mi.material->buffers.empty()) {
            ++stats_.skippedGpuDriven;
            if (casts) ++stats_.untracedCasters;
            return;
        }
        const MeshAsset& asset = *mi.mesh;
        if (asset.placeholder || asset.parts.empty()) {
            ++stats_.skippedUntraceable;
            if (casts) ++stats_.untracedCasters;
            return;
        }
        // A clustered model is traced as a coarse cut of itself (ray_proxy.h). A lightmapped instance keeps the whole
        // mesh: a proxy has no second UVs for a hit to read the baked light with. So does one scaled until the cut
        // would be too far from what is drawn.
        float cutError = 0.0f;
        const MeshAsset* cut = mi.lm.mesh || detail == Detail::Whole ? &asset : traced(asset, cutError);
        if (!cut) {
            ++stats_.skippedUntraceable;
            if (casts) ++stats_.untracedCasters;
            return;
        }
        if (detail == Detail::ByScale && !cut_fits(mi.model, cutError)) cut = &asset, cutError = 0.0f;
        const MeshAsset& mesh = *cut;
        const bool proxy = &mesh != &asset;
        const MeshRenderer& mr = *mi.mr;
        const MaterialAsset* mat = mi.material;
        const bool matOk = mat && mat->ok;
        const bool matError = mat && !mat->ok;
        const bool cutoutMat = matOk && mat->alphaMode == "clip";
        const bool unlit = mr.unlit || matError || (matOk && mat->lighting == "unlit");
        const float strength = mr.emissiveStrength > 0.0f ? std::min(mr.emissiveStrength, 1000.0f) : 0.0f;
        const Color emissive = to_scene(mr.emissive, linear);
        const float dist = length(mi.model.translation() - camera);
        for (std::size_t p = 0; p < mesh.parts.size(); ++p) {
            const SubMesh& part = mesh.parts[p];
            if (proxy && !part.vb.id) continue;  // its triangles went to another part of the same material
            // A part the Animator's palette deforms (the draw's own test), or one blended by morph targets (the main pass's own choice:
            // morph_pick_part, with no lightmap and a delta image the GPU could make): traced from its own BLAS, made after the cap
            // (prepare_skinned). A part whose weights are all 0 stays on the static BLAS.
            const bool joints = mi.anim && part.skinVb.id;
            std::int32_t morphList = -1;
            float morphGrow = 0.0f;
            // The main pass keeps the base shape of a part drawn with a material of mode "full" (it has no morph twin): so does the BLAS.
            if (mi.morph && !mi.lm.mesh && !(matOk && mat->full) && part.morph && part.morphView.id &&
                part.morphTargets > 0 && part.morph->vertices == part.vertexCount) {
                MorphNameMap* map = mi.morphW ? &morphNames_[{mi.entity.bits(), part.morph.get()}] : nullptr;
                if (map) map->stamp = frameCounter_;
                MorphActive picked;
                morph_pick_part(mi.morphW, mesh.morphNames, *part.morph, part.morphTargets, maxMorphTargets_, map,
                                morphScratch_, picked);
                if (picked.count > 0) {
                    float sum = 0.0f;
                    for (int k = 0; k < picked.count; ++k) sum += std::fabs(picked.weight[std::size_t(k)]);
                    morphGrow = std::min(sum * part.morphMaxDelta, 1.0e6f);
                    morphList = std::int32_t(morphLists_.size());
                    morphLists_.push_back(picked);
                }
            }
            const bool skinnedPart = joints || morphList >= 0;
            // Alpha-tested: a custom material with alphaMode "clip", or a part of a standard material with alphaMode "clip" (glTF
            // MASK, drawn with the engine's clip programs when the MeshRenderer has no material of its own).
            const bool cutout = cutoutMat || (!mat && part.alphaClip);
            if (!traceable_part(part)) {
                ++stats_.skippedUntraceable;
                if (casts) ++stats_.untracedCasters;
                continue;
            }
            if (skinnedPart && std::uint32_t(part.vertexCount) > kRtSkinMaxPartVertices) {
                ++stats_.skippedSkinned;
                if (casts) ++stats_.untracedCasters;
                warn_skin_budget(mesh.key, std::uint32_t(part.vertexCount));
                continue;
            }
            Item it{};
            it.mesh = &mesh;
            it.cutError = cutError;
            it.part = std::uint32_t(p);
            it.entity = mi.entity.bits();
            it.source = source;
            it.sourceBlended = isBlended;
            if (skinnedPart) {
                it.skinned = true;
                it.joints = joints;
                it.wide = joints && part.skinWide;
                it.morph = morphList;
                it.morphGrow = morphGrow;
                it.morphMaxDelta = part.morphMaxDelta;
                it.palette = joints ? &palette_of(*mi.anim, part.skin) : nullptr;
                it.vertexCount = std::uint32_t(part.vertexCount);
            }
            it.entityId = std::uint32_t(mi.entity.bits());
            it.dist = dist;
            // The transform: row-major 3x4 from the column-major matrix.
            for (int r = 0; r < 3; ++r)
                for (int c = 0; c < 4; ++c) it.instance.transform[r * 4 + c] = mi.model.at(c, r);
            const bool twoSided = part.doubleSided || (matOk && mat->doubleSided);
            bool authored = false;
            const Color pc = matError ? Color{1, 0, 1, 1} : part_base_color(mr, part, &authored);
            const Color base = matError ? pc
                                        : to_scene(mr.color, linear) *
                                              to_scene(Color{tintColor.r, tintColor.g, tintColor.b, 1.0f}, linear) *
                                              (authored ? to_scene(pc, linear) : pc);
            RtInstanceRecord& rec = it.record;
            std::memcpy(rec.objectToWorld, it.instance.transform, sizeof(rec.objectToWorld));
            rec.albedo[0] = base.r;
            rec.albedo[1] = base.g;
            rec.albedo[2] = base.b;
            rec.albedo[3] = base.a;
            float em[3] = {0, 0, 0};
            if (!matError) {
                em[0] = (emissive.r + part.emissiveFactor.r) * strength;
                em[1] = (emissive.g + part.emissiveFactor.g) * strength;
                em[2] = (emissive.b + part.emissiveFactor.b) * strength;
            }
            rec.emissive[0] = em[0];
            rec.emissive[1] = em[1];
            rec.emissive[2] = em[2];
            rec.emissive[3] = 0.0f;
            rec.metalness = part.hasPbr ? saturate01(part.metallic) : saturate01(mr.metallic);
            rec.roughness = part.hasPbr ? saturate01(part.roughness) : saturate01(mr.roughness);
            std::uint32_t flags = 0;
            if (!cutout) flags |= kRtFlagOpaque;
            if (cutout) flags |= kRtFlagCutout;
            if (twoSided) flags |= kRtFlagTwoSided;
            if (isBlended) flags |= kRtFlagBlended;
            if (unlit) flags |= kRtFlagUnlit;
            if (mi.foliage) flags |= kRtFlagFoliage;
            if (mr.castShadows) flags |= kRtFlagCastsShadow;
            if (matOk) flags |= kRtFlagCustomMaterial;
            if (skinnedPart) flags |= kRtFlagSkinned;
            // Transmission (M79-P3b): the part the mesh pass draws with the refraction (the draw's own test, fill_fs:
            // not unlit, not a full shader, a transmission above 0, and a metalness below 1: the shader lets through
            // `transmission * (1 - metallic)`, so a full metal bends nothing) is a surface the translucency kernel
            // bends rays at. It is traced from both sides (a closed glass has to be left through its far wall), which
            // makes the shadow and reflection rays hit its back faces too.
            const PartTransmission pt = resolve_part_transmission(mr, part, linear);
            const bool refractive =
                isBlended && !unlit && !(matOk && mat->full) && pt.transmission > 0.0f && rec.metalness < 1.0f;
            rec.volume[0] = pt.ior;
            rec.volume[1] = refractive ? pt.thickness : 0.0f;
            rec.volume[2] = refractive ? pt.attenuationDistance : 0.0f;
            rec.volume[3] = refractive ? pt.transmission : 0.0f;
            for (int c = 0; c < 3; ++c) rec.attenuation[c] = refractive ? pt.attenuationColor[c] : 1.0f;
            rec.attenuation[3] = 0.0f;
            if (refractive) flags |= kRtFlagRefractive;
            flags |= std::uint32_t(std::clamp(mr.volumePriority, 0, 255)) << kRtPriorityShift;
            rec.flags = flags;
            // A closed volume: the camera may be inside it (inside_volume).
            if (refractive && pt.thickness > 0.0f) volumes_.push_back({mi.model.inverse(), mi.bmin, mi.bmax});
            std::uint8_t mask = isBlended ? kRtMaskBlended : (cutout ? kRtMaskCutout : kRtMaskOpaque);
            if (mr.castShadows) {
                const bool tinted = refractive && !mr.solidShadow && tintShadows_;
                mask |= tinted ? kRtMaskTint : kRtMaskCastsShadow;
                if (tinted) ++stats_.tintCasters;
                if (refractive && !mr.solidShadow && !tintShadows_) ++stats_.solidGlass;
                if (tinted && pt.thickness > 0.0f) ++stats_.tintVolumes;
            }
            if (mi.foliage) mask |= kRtMaskFoliage;
            if (em[0] > 0.0f || em[1] > 0.0f || em[2] > 0.0f) mask |= kRtMaskEmissive;
            if (refractive) mask |= kRtMaskRefractive;
            it.instance.mask = mask;
            it.instance.opaque = !cutout;
            it.instance.cullDisable = twoSided || refractive;
            if (surfaces_.enabled()) it.surface = surfaces_.describe(mi, part, linear);
            if (surfaces_.enabled() && matOk && !mat->full && mi.material->kind == MaterialKind::Mesh) {
                it.customMaterial = mi.material;
                it.overrides = &mr.materialParams;
                it.paramsHash = mi.paramsHash;
            }
            // A cutout's shadow stays with the cascades unless the shadow rays can test its alpha (M125 surfaces; the
            // last record() says whether the geometry fitted).
            if (cutout && mr.castShadows &&
                !(surfaces_.readable() && !surfaces_.over_budget() && it.surface.alphaCutoff <= 1.0f))
                ++stats_.untracedCasters;
            out.push_back(std::move(it));
        }
    };
    for (int list = 0; list < 2; ++list) {
        const std::vector<MeshItem>& from = list == 1 ? blended : opaque;
        for (std::size_t i = 0; i < from.size(); ++i)
            add(from[i], list == 1, std::uint32_t(i), from[i].mr ? from[i].mr->tint : Color{1, 1, 1, 1}, fresh_,
                Detail::ByScale);
    }
    // The records of the GPU scene (opaque, and none of them asks mark_glass for anything): the instances of a group are
    // made once, without a place, and copied for each of its records with the record's own transform and tint.
    struct Stamp {
        std::size_t first = 0, count = 0;
        std::uint32_t untraced = 0, untraceable = 0;  // what add() counts of each mesh
        float error = 0.0f;                           // of the cut it was made from; 0: the whole mesh
        bool made = false;
    };
    struct Group {
        Stamp cut, whole;
    };
    std::vector<Group> made(records.empty() ? 0 : groups.size());
    std::vector<Item> stamps;
    const auto stamp = [&](Stamp& s, const MeshItem& group, Detail detail) {
        const std::uint32_t candidates = stats_.candidates, untraced = stats_.untracedCasters,
                            untraceable = stats_.skippedUntraceable;
        s.first = stamps.size();
        add(group, false, 0, Color{1, 1, 1, 1}, stamps, detail);
        s.count = stamps.size() - s.first;
        s.untraced = stats_.untracedCasters - untraced;
        s.untraceable = stats_.skippedUntraceable - untraceable;
        s.error = s.count ? stamps[s.first].cutError : 0.0f;
        s.made = true;
        stats_.candidates = candidates;  // counted below, once for each record
        stats_.untracedCasters = untraced;
        stats_.skippedUntraceable = untraceable;
    };
    // What the frame is made of, without reading a record: the items of the lists, what each group is stamped as (the
    // version of the list speaks for the records) and the settings.
    std::uint64_t key = 0, recordsKey = 0, counts = 0;
    const auto mix = [](std::uint64_t& h, const void* data, std::size_t size) {
        const auto* p = static_cast<const unsigned char*>(data);
        for (std::size_t i = 0; i < size; ++i) h = (h ^ p[i]) * 0x100000001B3ull;
    };
    const auto mix_of = [&]<class T>(std::uint64_t& h, const T& value) { mix(h, &value, sizeof(T)); };
    const auto mix_item = [&](std::uint64_t& h, const Item& it) {
        mix_of(h, it.mesh);
        mix_of(h, it.mesh->geometryVersion);
        mix_of(h, mesh_signature(*it.mesh));
        mix_of(h, it.part);
        mix_of(h, it.entity);
        mix_of(h, it.source);
        mix_of(h, it.cutError);
        mix_of(h, it.customMaterial);
        mix_of(h, std::uint32_t(it.sourceBlended) | std::uint32_t(it.skinned) << 1);
        mix_of(h, it.instance.transform);
        mix_of(h, it.instance.mask);
        mix_of(h, std::uint32_t(it.instance.opaque) | std::uint32_t(it.instance.cullDisable) << 1);
        mix_of(h, it.record);
        mix_of(h, it.surface);
    };
    const std::size_t listed = fresh_.size();  // the items of the lists
    const auto records_key = [&] {
        std::uint64_t h = 0xCBF29CE484222325ull;
        mix_of(h, gpu->version);
        mix_of(h, std::uint32_t(linear) | std::uint32_t(tintShadows_) << 1 | std::uint32_t(surfaces_.enabled()) << 2 |
                      std::uint32_t(trackChanges_) << 3);
        mix_of(h, cap_);
        const auto stamped = [&](const Stamp& s) {
            mix_of(h, s.untraced);
            mix_of(h, s.untraceable);
            mix_of(h, s.count);
            for (std::size_t i = s.first; i < s.first + s.count; ++i) mix_item(h, stamps[i]);
        };
        for (const std::uint32_t g : gpu->used) stamped(made[g].cut);
        for (const std::uint32_t g : wholeGroups_) stamped(made[g].whole);
        return h ? h : 1;
    };
    const auto frame_key = [&] {
        std::uint64_t h = counts;
        mix_of(h, recordsKey);
        for (std::size_t i = 0; i < listed; ++i) mix_item(h, fresh_[i]);
        return h ? h : 1;
    };
    if (!records.empty()) {
        for (const std::uint32_t g : gpu->used) stamp(made[g].cut, groups[g], Detail::Cut);
        std::erase_if(wholeGroups_,
                      [&](std::uint32_t g) { return !std::binary_search(gpu->used.begin(), gpu->used.end(), g); });
        for (const std::uint32_t g : wholeGroups_) stamp(made[g].whole, groups[g], Detail::Whole);
        counts = 0xCBF29CE484222325ull;
        for (const std::uint32_t v :
             {stats_.candidates, stats_.skippedSkinned, stats_.skippedImpostor, stats_.skippedTerrain,
              stats_.skippedFading, stats_.skippedBaked, stats_.skippedGpuDriven, stats_.skippedUntraceable,
              stats_.untracedCasters, stats_.tintCasters, stats_.tintVolumes, stats_.solidGlass})
            mix_of(counts, v);
        recordsKey = records_key();
        key = frame_key();
        if (settled_ && key == stillKey_) {
            // The frame before's instances, TLAS and counts stay.
            still_ = true;
            stats_ = stillStats_;
            stats_.blasBuilt = stats_.blasCompacted = 0;
            release_idle_morph();
            if (planCustom) {
                std::vector<RtCustomUse> none;
                planCustom(none, customValues_);
            }
            return;
        }
    }
    settled_ = false;
    // The records' items are kept apart from the lists' while none of them changes by itself, and then they are read
    // again only when the records say something else.
    bool apart = !records.empty() && std::none_of(stamps.begin(), stamps.end(),
                                                  [](const Item& it) { return it.skinned || it.customMaterial; });
    const bool reuse = apart && recordsKey == recordsKey_ && listed + recordItems_.size() <= cap_;
    if (!reuse) invalidate_records();
    RecordStats added;  // what reading the records adds to the counts
    std::vector<std::uint32_t> whole;
    if (!reuse) {
        std::vector<Item>& out = apart ? recordItems_ : fresh_;
        out.reserve(out.size() + records.size());
        const std::uint32_t candidates = stats_.candidates, untraced = stats_.untracedCasters,
                            untraceable = stats_.skippedUntraceable;
        for (const GpuRayRecord& r : records) {
            ++walked_;
            Group& both = made[r.group];
            const bool fits = cut_fits(*r.model, both.cut.error);
            if (!fits && !both.whole.made) stamp(both.whole, groups[r.group], Detail::Whole);
            if (!fits) whole.push_back(r.group);
            const Stamp& g = fits ? both.cut : both.whole;
            ++stats_.candidates;
            stats_.untracedCasters += g.untraced;
            stats_.skippedUntraceable += g.untraceable;
            const Mat4& model = *r.model;
            const float dist = length(model.translation() - camera);
            const Color tint = to_scene(Color{r.mr->tint.r, r.mr->tint.g, r.mr->tint.b, 1.0f}, linear);
            for (std::size_t i = g.first; i < g.first + g.count; ++i) {
                Item& it = out.emplace_back(stamps[i]);
                it.fromRecord = true;
                it.entity = r.entity.bits();
                it.entityId = std::uint32_t(r.entity.bits());
                it.dist = dist;
                for (int row = 0; row < 3; ++row)
                    for (int c = 0; c < 4; ++c) it.instance.transform[row * 4 + c] = model.at(c, row);
                std::memcpy(it.record.objectToWorld, it.instance.transform, sizeof(it.record.objectToWorld));
                it.record.albedo[0] *= tint.r;
                it.record.albedo[1] *= tint.g;
                it.record.albedo[2] *= tint.b;
            }
        }
        added.candidates = stats_.candidates - candidates;
        added.untracedCasters = stats_.untracedCasters - untraced;
        added.skippedUntraceable = stats_.skippedUntraceable - untraceable;
        if (!records.empty()) {
            std::sort(whole.begin(), whole.end());
            whole.erase(std::unique(whole.begin(), whole.end()), whole.end());
            // The next frame stamps these as it starts: the keys it compares are made of the same stamps.
            if (whole != wholeGroups_) {
                wholeGroups_ = std::move(whole);
                recordsKey = records_key();
                key = frame_key();
            }
        }
        // Over the cap, the camera decides which of all of them stay.
        if (apart && listed + recordItems_.size() > cap_) {
            fresh_.insert(fresh_.end(), recordItems_.begin(), recordItems_.end());
            recordItems_.clear();
            apart = false;
        }
    }
    if (!records.empty()) stillKey_ = key;
    items_.swap(fresh_);
    // More than the scene may hold: the nearest to the main camera stay (a stable order: ties and NaN go by position in the list).
    if (items_.size() > cap_) {
        stats_.droppedOverCap = std::uint32_t(items_.size() - cap_);
        std::vector<std::uint32_t> order(items_.size());
        for (std::size_t i = 0; i < order.size(); ++i) order[i] = std::uint32_t(i);
        std::stable_sort(order.begin(), order.end(), [&](std::uint32_t a, std::uint32_t b) {
            return rjobs::order_float(items_[a].dist) < rjobs::order_float(items_[b].dist);
        });
        std::vector<char> keep(items_.size(), 0);
        for (std::uint32_t i = 0; i < cap_; ++i) keep[order[i]] = 1;
        for (std::size_t i = cap_; i < order.size();
             ++i)  // the farthest leave: those that cast keep their cascade shadow
            if (items_[order[i]].instance.mask & kRtMaskAnyCaster) ++stats_.untracedCasters;
        std::size_t out = 0;
        for (std::size_t i = 0; i < items_.size(); ++i)
            if (keep[i]) {
                if (out != i) items_[out] = std::move(items_[i]);
                ++out;
            }
        const std::size_t total = items_.size();
        items_.resize(out);
        if (!warnedCap_) {
            warnedCap_ = true;
            FA_WARN("render",
                    "Ray tracing scene: the scene has {} instances but the acceleration structure holds {} "
                    "(render.rayTracing.maxInstances "
                    "is {}{}): the {} farthest from the main camera are not traced, so they cast no ray-traced shadow "
                    "and appear in no "
                    "reflection. Hint: raise render.rayTracing.maxInstances (up to {}), or draw fewer objects.",
                    total, cap_, maxInstances_,
                    cap_ < maxInstances_ ? std::format("; this GPU allows {}", device_->limits().maxAccelInstances)
                                         : std::string(),
                    stats_.droppedOverCap,
                    std::uint64_t(
                        device_->limits().maxAccelInstances
                            ? std::min<std::uint32_t>(device_->limits().maxAccelInstances, kRtMaxInstanceIndex + 1)
                            : kRtMaxInstanceIndex + 1));
        }
    }
    resolve_blas(items_);
    if (!reuse && apart) {
        const std::size_t read = recordItems_.size();
        const std::uint32_t untraced = stats_.untracedCasters, untraceable = stats_.skippedUntraceable;
        resolve_blas(recordItems_);
        added.untracedCasters += stats_.untracedCasters - untraced;
        added.skippedUntraceable += stats_.skippedUntraceable - untraceable;
        if (std::any_of(recordItems_.begin(), recordItems_.end(), [](const Item& it) { return it.skinned; })) {
            items_.insert(items_.end(), recordItems_.begin(), recordItems_.end());
            recordItems_.clear();
            apart = false;
        } else {
            proxy_stats(recordItems_, added.proxyInstances, added.proxyError);
            recordStats_ = added;
            recordsKey_ = recordItems_.size() == read ? recordsKey : 0;  // one left out is asked for again
        }
    }
    if (reuse) {
        stats_.candidates += recordStats_.candidates;
        stats_.untracedCasters += recordStats_.untracedCasters;
        stats_.skippedUntraceable += recordStats_.skippedUntraceable;
    }
    // How far the coarse geometry may be from what the raster draws: the rays start that much off the surface.
    stats_.proxyInstances = apart ? recordStats_.proxyInstances : 0;
    stats_.proxyError = apart ? recordStats_.proxyError : 0.0f;
    proxy_stats(items_, stats_.proxyInstances, stats_.proxyError);
    stats_.proxyTriangles = stats_.proxySourceTriangles = 0;
    if (!wholeNow_) proxies_.totals(stats_.proxyTriangles, stats_.proxySourceTriangles);
    prepare_skinned(camera);
    release_idle_morph();
    plan_custom();
    lastTraceable_ = std::uint32_t(items_.size() + recordItems_.size());  // final for the frame (the skin trim ran)
    untracedCollected_ = stats_.untracedCasters;  // record_frame adds the instances whose BLAS is not ready
    stats_.blasLive = std::uint32_t(blas_.size());
}

void RtScene::mark_glass(std::vector<MeshItem>& opaque, std::vector<MeshItem>& blended) const {
    if (stats_.tintCasters == 0) return;
    // record_frame() builds the first of pending_ (in id order); an instance of a BLAS that waits longer is not traced yet.
    const auto now = pending_.begin() + std::ptrdiff_t(std::min<std::size_t>(pending_.size(), buildsPerFrame_));
    for (const Item& it : items_) {
        if (it.fromRecord) break;  // opaque, all of them
        if (!(it.instance.mask & kRtMaskTint) || it.part >= 64) continue;
        const auto b = blas_.find(it.blasId);
        if (b == blas_.end() || b->second.state == State::Failed) continue;
        // A skinned BLAS that waits is built by its own plan: the maps keep the part for that frame.
        if (b->second.state == State::Pending && (it.skinned || !std::binary_search(pending_.begin(), now, it.blasId)))
            continue;
        (it.sourceBlended ? blended : opaque)[it.source].rtGlass |= std::uint64_t(1) << it.part;
    }
}

// ---- the custom materials (rt_custom_passes.h) -------------------------------------------------------------------------------

void RtScene::plan_custom() {
    if (!planCustom) return;
    std::vector<RtCustomUse> uses;
    std::vector<std::size_t> owner;
    for (std::size_t i = 0; i < items_.size(); ++i) {
        const Item& it = items_[i];
        if (!it.customMaterial) continue;
        uses.push_back({it.customMaterial, it.overrides, it.paramsHash, it.dist});
        owner.push_back(i);
    }
    planCustom(uses, customValues_);  // with none too: its counts are this frame's
    for (std::size_t u = 0; u < uses.size(); ++u) {
        if (uses[u].slot < 0) continue;
        Item& it = items_[owner[u]];
        it.customSlot = uses[u].slot;
        it.customRow = uses[u].firstRow;
        it.record.flags |= kRtFlagCustomPass;
        customPasses_ = std::max(customPasses_, uses[u].slot + 1);
    }
}

// One header row per instance record {x: its pass + 1 (0: none), y: the first row of its values}, then the values.
void RtScene::write_custom_rows(gpu::CommandList& list, const std::vector<const Item*>& kept, std::uint32_t first) {
    if (customPasses_ <= 0) return;
    // `first`: the instances before `kept`, none of them with a custom material.
    const std::uint32_t count = first + std::uint32_t(kept.size());
    const std::uint32_t total = count + std::uint32_t(customValues_.size() / 4);
    std::vector<float> rows(std::size_t(count) * 4, 0.0f);
    for (std::uint32_t i = first; i < count; ++i) {
        const Item& it = *kept[i - first];
        if (it.customSlot < 0) continue;
        rows[i * 4 + 0] = float(it.customSlot + 1);
        rows[i * 4 + 1] = float(count + it.customRow);
    }
    rows.insert(rows.end(), customValues_.begin(), customValues_.end());
    if (total > customRowsCapacity_ || !customRows_.id || device_->state(customRows_) != gpu::ResourceState::Valid) {
        release_custom_rows();
        const std::uint32_t capacity = std::max(kMinRecordCapacity, next_pow2(total));
        gpu::BufferDesc bd;
        bd.size = std::size_t(capacity) * 16;
        bd.usage.storageBuffer = true;
        bd.usage.writeTransient = true;
        bd.label = "rt custom material rows";
        customRows_ = device_->make_buffer(bd);
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = customRows_;
        vd.storageBuffer.structureStride = 16;
        vd.label = "rt custom material rows view";
        if (device_->state(customRows_) == gpu::ResourceState::Valid) customRowsView_ = device_->make_view(vd);
        if (!customRowsView_.id || device_->state(customRowsView_) != gpu::ResourceState::Valid) {
            release_custom_rows();
            warn_once(
                warnedBuffers_, "a buffer of the scene could not be made",
                std::format("the rows of the custom materials ({} bytes): their hits keep the constants.", bd.size));
            return;
        }
        customRowsCapacity_ = capacity;
    }
    gpu::BufferWrite w;
    w.data = gpu::Range{rows.data(), rows.size() * sizeof(float)};
    w.buffer = customRows_;
    w.dstOffset = 0;
    w.size = rows.size() * sizeof(float);
    list.write_buffer(w);
    customRowsReady_ = true;
}

void RtScene::release_custom_rows() {
    if (device_ && customRowsView_.id) device_->destroy_view(customRowsView_);
    if (device_ && customRows_.id) device_->destroy_buffer(customRows_);
    customRowsView_ = {};
    customRows_ = {};
    customRowsCapacity_ = 0;
    customRowsReady_ = false;
}

// ---- the pass --------------------------------------------------------------------------------------------------------------------

bool RtScene::ensure_buffers(std::uint64_t scratchNeed, std::uint32_t instances) {
    // A buffer the device could not make is destroyed and left empty (the next frame tries again), and the frame builds nothing.
    const auto make = [&](gpu::Buffer& buffer, const gpu::BufferDesc& desc) {
        buffer = device_->make_buffer(desc);
        if (device_->state(buffer) == gpu::ResourceState::Valid) return true;
        if (buffer.id) device_->destroy_buffer(buffer);
        buffer = {};
        warn_once(
            warnedBuffers_, "a buffer of the scene could not be made",
            std::format(
                "'{}' of {} bytes. Nothing is built or traced until it can be made (the picture is the one without "
                "ray tracing); the device's own message is in its log.",
                desc.label ? desc.label : "", desc.size));
        return false;
    };
    if (scratchNeed > scratchSize_ || !scratch_.id || device_->state(scratch_) != gpu::ResourceState::Valid) {
        if (scratch_.id) device_->destroy_buffer(scratch_);
        scratch_ = {};
        scratchSize_ = round_up_u64(std::max<std::uint64_t>(scratchNeed, 1), 1u << 20);
        gpu::BufferDesc bd;
        bd.size = std::size_t(scratchSize_);
        bd.usage.accelScratch = true;
        bd.label = "rt scratch";
        if (!make(scratch_, bd)) {
            scratchSize_ = 0;
            return false;
        }
    }
    if (instances > recordsCapacity_ || !recordsBuffer_.id ||
        device_->state(recordsBuffer_) != gpu::ResourceState::Valid) {
        if (recordsBuffer_.id) device_->destroy_buffer(recordsBuffer_);
        recordsBuffer_ = {};
        const std::uint32_t capacity = std::max(kMinRecordCapacity, next_pow2(instances));
        gpu::BufferDesc bd;
        bd.size = std::size_t(capacity) * sizeof(RtInstanceRecord);
        bd.usage.storageBuffer = true;
        bd.usage.copyDst = true;  // not transient: a still frame reads the records written before it
        bd.label = "rt instance records";
        gpu::BufferDesc staging = bd;
        staging.usage = {};
        staging.usage.stagingBuffer = true;
        staging.usage.writeTransient = true;
        staging.usage.copySrc = true;
        staging.label = "rt instance records staging";
        if (recordsStaging_.id) device_->destroy_buffer(recordsStaging_);
        recordsStaging_ = {};
        if (!make(recordsBuffer_, bd) || !make(recordsStaging_, staging)) {
            recordsCapacity_ = 0;
            return false;
        }
        recordsCapacity_ = capacity;
    }
    return true;
}

void RtScene::record(gpu::CommandList& list) {
    record_frame(list);
    // The memory the structures hold, whether or not this frame built anything.
    std::uint64_t bytes = 0;
    for (const auto& [id, b] : blas_) bytes += b.state == State::Failed ? 0 : b.size;
    stats_.blasBytes = bytes;
    stats_.blasLive = std::uint32_t(blas_.size());
    stats_.surfaceBytes = surfaces_.geometry_bytes();
    stats_.surfaceUsedBytes = surfaces_.used_bytes();
    if (!tlas_.id) stats_.tlasBytes = 0;
    if (!still_) stillStats_ = stats_;
}

static void unmark(std::vector<RtInstanceRecord*>& records) {
    for (RtInstanceRecord* r : records) {
        r->flags &= ~kRtFlagGridEmitter;
        r->emissive[3] = 0.0f;
        r->attenuation[3] = 0.0f;
    }
}

void RtScene::unmark_grid_emitters() {
    std::vector<RtInstanceRecord*> all;
    for (std::vector<Item>* items : {&items_, &recordItems_})
        for (Item& it : *items) all.push_back(&it.record);
    unmark(all);
    glowKey_ = recordsGlowKey_ = 0;
    front_ = 0;
    still_ = settled_ = false;  // the records of the TLAS are written again
}

void RtScene::mark_grid_emitters(const std::vector<render::GridGlow>& glows) {
    glowsSeen_ = true;
    std::vector<std::uint64_t> listedEntities;  // whose glows say nothing about the records kept apart
    if (!recordItems_.empty()) {
        for (const Item& it : items_) listedEntities.push_back(it.entity);
        std::sort(listedEntities.begin(), listedEntities.end());
    }
    std::uint64_t glowKey = glows.empty() ? 0 : 0xCBF29CE484222325ull, recordKey = 0;
    for (const render::GridGlow& g : glows) {
        const bool ofRecords =
            !recordItems_.empty() && !std::binary_search(listedEntities.begin(), listedEntities.end(), g.entity);
        if (ofRecords && !recordKey) recordKey = 0xCBF29CE484222325ull;
        const auto mix = [&]<class T>(const T& value) {
            const auto* p = reinterpret_cast<const unsigned char*>(&value);
            constexpr std::size_t kBytes = sizeof(T);
            for (std::size_t i = 0; i < kBytes; ++i) {
                glowKey = (glowKey ^ p[i]) * 0x100000001B3ull;
                if (ofRecords) recordKey = (recordKey ^ p[i]) * 0x100000001B3ull;
            }
        };
        mix(g.entity);
        mix(g.part);
        mix(g.mesh);
        mix(g.model.m);
        mix(g.light);
        mix(g.geometry->serial);
        mix(g.made);
    }
    // A still frame's records are marked already.
    if (still_) {
        if (glowKey == glowKey_) return;
        unmark_grid_emitters();
    }
    glowKey_ = glowKey;
    // The records kept apart carry the marks of the frame that made them: written again only when their glows change.
    const bool markRecords = !recordItems_.empty() && recordKey != recordsGlowKey_;
    if (markRecords) {
        std::vector<RtInstanceRecord*> held;
        for (Item& it : recordItems_) held.push_back(&it.record);
        unmark(held);
        recordsGlowKey_ = recordKey;
        front_ = 0;
    }
    if (glows.empty() || (items_.empty() && !markRecords)) return;
    // The glows by the instance they are of: what a ray that hits it can be told by.
    using Key = std::tuple<std::uint64_t, std::uint32_t, const void*, std::array<std::uint32_t, 12>>;
    struct Glow {
        Key key;
        std::int32_t light;
        std::uint64_t serial;
        std::uint32_t made;
    };
    const auto key_of = [](std::uint64_t entity, std::uint32_t part, const void* mesh, const float* rows) {
        std::array<std::uint32_t, 12> bits{};
        std::memcpy(bits.data(), rows, sizeof bits);
        return Key{entity, part, mesh, bits};
    };
    std::vector<Glow> marks;
    marks.reserve(glows.size());
    for (const render::GridGlow& g : glows) {
        float rows[12];
        for (int r = 0; r < 3; ++r)
            for (int c = 0; c < 4; ++c) rows[r * 4 + c] = g.model.at(c, r);
        marks.push_back({key_of(g.entity, g.part, g.mesh, rows), g.light, g.geometry->serial, g.made});
    }
    std::sort(marks.begin(), marks.end(),
              [](const Glow& a, const Glow& b) { return a.key < b.key || (a.key == b.key && a.light < b.light); });
    const auto apply = [&](Item& it) {
        // Deformed instances are not the shape the grid holds, and a ray adds nothing at a surface it bends through.
        if (it.skinned || (it.record.flags & kRtFlagRefractive) != 0u) return;
        const Key key = key_of(it.entity, it.part, it.mesh, it.instance.transform);
        const auto from =
            std::lower_bound(marks.begin(), marks.end(), key, [](const Glow& g, const Key& k) { return g.key < k; });
        auto to = from;
        // Its lights have to be all the instance made (the caps may leave one out before the grid sees it), a run of the grid,
        // each of other triangles (one left out, or one surface twice: not marked).
        bool whole = true;
        for (; to != marks.end() && to->key == key; ++to) {
            whole = whole && to->light >= 0 && to->light == from->light + std::int32_t(to - from);
            for (auto other = from; other != to; ++other) whole = whole && other->serial != to->serial;
        }
        if (to == from || std::uint32_t(to - from) != from->made || !whole) return;
        it.record.flags |= kRtFlagGridEmitter;
        it.record.emissive[3] = float(from->light + 1);
        it.record.attenuation[3] = float(to - from);
    };
    for (Item& it : items_) apply(it);
    if (markRecords)
        for (Item& it : recordItems_) apply(it);
}

void RtScene::record_frame(gpu::CommandList& list) {
    // Nothing gathered the glows of a still frame whose records are marked: the marks of the last one go.
    if (still_ && !glowsSeen_ && glowKey_ != 0) unmark_grid_emitters();
    if (!glowsSeen_ && recordsGlowKey_ != 0) {
        std::vector<RtInstanceRecord*> held;
        for (Item& it : recordItems_) held.push_back(&it.record);
        unmark(held);
        recordsGlowKey_ = 0;
        front_ = 0;
    }
    if (still_ && collected_) return;  // the TLAS, the buffers and the counts of the frame before
    // The records' instances the last frame left at the front of the buffers stay when the lists' still fit behind them.
    std::size_t front = std::exchange(front_, 0);
    std::vector<FrameInstance> before = std::move(frame_);
    tlasBuilt_ = false;
    tlasInstances_ = 0;
    frame_.clear();
    customRowsReady_ = false;
    contentHash_ = 0;
    stats_.instances = stats_.blasBuilt = stats_.blasCompacted = 0;
    stats_.surfaceInstances = 0;
    if (!device_ || !collected_) return;
    if (front != recordItems_.size() || before.size() < front || front + items_.size() > recordsCapacity_ ||
        !recordsBuffer_.id || device_->state(recordsBuffer_) != gpu::ResourceState::Valid)
        front = 0;
    // The builds of the frame: the first kMaxBuildsPerFrame BLASes waiting (creation order). An instance of one that waits joins the TLAS
    // when it is built, a frame or more later.
    std::vector<std::uint32_t> building;
    for (std::uint32_t id : pending_) {
        if (building.size() >= buildsPerFrame_) break;
        building.push_back(id);
    }
    const auto is_building = [&](std::uint32_t id) { return std::binary_search(building.begin(), building.end(), id); };
    // pending_ is in creation order = increasing id, so `building` is sorted.
    // The skinned BLASes this frame builds or refits (the skinning dispatches come first), in id order.
    std::vector<SkinWork> skinWork;
    std::uint64_t skinScratch = 0;
    plan_skin(skinWork, std::uint32_t(buildsPerFrame_ - building.size()), skinScratch);
    const auto skin_ready = [&](std::uint32_t id) {
        const auto at = std::lower_bound(skinWork.begin(), skinWork.end(), id,
                                         [](const SkinWork& w, std::uint32_t v) { return w.id < v; });
        return at != skinWork.end() && at->id == id;
    };
    std::vector<const Item*> kept;  // the instances written this frame, behind the `front` ones that stay
    kept.reserve((front ? 0 : recordItems_.size()) + items_.size());
    std::uint32_t waiting = 0, waitingCasters = 0;
    stats_.skinnedInstances = 0;
    const auto take = [&](const std::vector<Item>& from) {
        for (const Item& it : from) {
            if (it.skinned) {
                if (skin_ready(it.blasId)) {
                    kept.push_back(&it);
                    ++stats_.skinnedInstances;
                } else {
                    ++waiting;
                    waitingCasters += (it.instance.mask & kRtMaskAnyCaster) ? 1 : 0;
                }
                continue;
            }
            auto b = blas_.find(it.blasId);
            if (b == blas_.end() || b->second.state == State::Failed ||
                (b->second.state == State::Pending && !is_building(it.blasId))) {
                ++waiting;
                waitingCasters += (it.instance.mask & kRtMaskAnyCaster) ? 1 : 0;
                continue;
            }
            kept.push_back(&it);
        }
    };
    if (!front) take(recordItems_);
    bool recordsWhole = front || kept.size() == recordItems_.size();
    take(items_);
    stats_.skippedNoBlas = waiting;
    stats_.untracedCasters = untracedCollected_ + waitingCasters;
    const std::uint32_t n = std::uint32_t(front + kept.size());
    // Memory first (it may make buffers), then the work.
    std::uint64_t scratchNeed = skinScratch;
    for (std::uint32_t id : building) scratchNeed = std::max(scratchNeed, blas_.at(id).buildScratch);
    std::uint32_t capacity = tlasCapacity_;
    if (n > 0 && (n > tlasCapacity_ || !tlas_.id))
        capacity = std::min(std::max(kMinTlasCapacity, next_pow2(n)), std::max(cap_, n));
    gpu::AccelSizes tsizes;
    if (n > 0) {
        const Result<gpu::AccelSizes> ts = device_->tlas_sizes(capacity, tlas_flags());
        if (!ts) {
            warn_once(warnedTlasMake_, "the top level structure could not be sized", ts.error().message);
            return;
        }
        tsizes = ts.value();
        scratchNeed = std::max(scratchNeed, tsizes.buildScratch);
    }
    if (n == 0) surfaces_.record(list, {});  // nothing in the TLAS: a hit has nothing to read
    if (building.empty() && n == 0) return;
    if (!ensure_buffers(scratchNeed, n)) return;
    if (n > 0 && (capacity != tlasCapacity_ || !tlas_.id)) {
        if (tlas_.id) device_->destroy_accel_structure(tlas_);
        tlas_ = {};
        gpu::AccelStructureDesc d;
        d.kind = gpu::AccelKind::Tlas;
        d.size = tsizes.structure;
        d.label = "rt tlas";
        const Result<gpu::AccelStructure> made = device_->make_accel_structure(d);
        if (!made) {
            warn_once(warnedTlasMake_, "the top level structure could not be made", made.error().message);
            tlasCapacity_ = 0;
            return;
        }
        tlas_ = made.value();
        tlasCapacity_ = capacity;
        stats_.tlasBytes = tsizes.structure;
    }
    record_skin_dispatches(list, skinWork);
    // Build the new BLASes, ask for their compacted size.
    std::uint32_t built = 0;
    for (std::uint32_t id : building) {
        Blas& b = blas_.at(id);
        pending_.erase(std::remove(pending_.begin(), pending_.end(), id), pending_.end());
        gpu::BlasBuild bb;
        bb.dst = b.structure;
        bb.geometries = std::span<const gpu::AccelTriangles>(&b.triangles, 1);
        bb.flags = blas_flags();
        bb.scratch = scratch_;
        bb.scratchOffset = 0;
        if (const Result<void> r = list.build_blas(bb); !r) {
            b.state = State::Failed;
            warn_once(warnedBlasBuild_, "a BLAS could not be built", b.label + ": " + r.error().message);
            continue;
        }
        b.state = State::Built;
        ++built;
        const std::int32_t slot = take_slot();
        if (slot >= 0) {
            if (const Result<void> q = list.query_compacted_size(b.structure, sizeBuffer_, std::size_t(slot) * 8); q) {
                b.slot = slot;
                b.state = State::Queried;
                queried_.push_back(id);
            } else {
                freeSlots_.push_back(slot);
            }
        }
    }
    record_skin_builds(list, skinWork);
    // Copy the BLASes whose compacted size came back: the TLAS built below still names the original, the next frame swaps.
    std::uint32_t compacted = 0;
    for (std::uint32_t id : copyPending_) {
        Blas& b = blas_.at(id);
        if (const Result<void> r = list.copy_accel_structure(b.structure, b.compact, gpu::AccelCopyMode::Compact); !r) {
            device_->destroy_accel_structure(b.compact);
            b.compact = {};
            b.compactedSize = 0;
            b.state = State::Built;
            continue;
        }
        b.state = State::Swap;
        swap_.push_back(id);
        ++compacted;
    }
    copyPending_.clear();
    stats_.blasBuilt = built;
    stats_.blasCompacted = compacted;
    // The records and the TLAS. A BLAS whose build failed just now stays out of it (its instances would name a structure that was never
    // built): `kept` was chosen before the builds, so it is filtered again.
    kept.erase(std::remove_if(kept.begin(), kept.end(),
                              [&](const Item* it) {
                                  const auto b = blas_.find(it->blasId);
                                  const bool failed = b == blas_.end() || b->second.state == State::Failed;
                                  recordsWhole = recordsWhole && !failed;
                                  waiting += failed ? 1 : 0;
                                  waitingCasters += (failed && (it->instance.mask & kRtMaskAnyCaster)) ? 1 : 0;
                                  return failed;
                              }),
               kept.end());
    stats_.skippedNoBlas = waiting;
    stats_.untracedCasters = untracedCollected_ + waitingCasters;
    stats_.skinnedInstances =
        std::uint32_t(std::count_if(kept.begin(), kept.end(), [](const Item* it) { return it->skinned; }));
    const std::uint32_t first = std::uint32_t(front);
    const std::uint32_t count = first + std::uint32_t(kept.size());
    if (count == 0) {
        surfaces_.record(list, {});
        previous_.clear();
        return;
    }
    instances_.resize(count);
    previous_.resize(count);
    if (first) frame_ = std::move(before);
    frame_.resize(count);
    for (std::uint32_t i = first; i < count; ++i) {
        const Item& it = *kept[i - first];
        instances_[i] = it.instance;
        instances_[i].customIndex = i;
        instances_[i].blas = blas_.at(it.blasId).structure;
        previous_[i] = it.record;
        FrameInstance f;
        f.instance = instances_[i];
        f.record = previous_[i];
        f.blasId = it.blasId;
        f.entityId = it.entityId;
        frame_[i] = f;
    }
    write_custom_rows(list, kept, first);
    if (count > first) {
        gpu::BufferWrite w;
        w.data = gpu::Range{previous_.data() + first, std::size_t(count - first) * sizeof(RtInstanceRecord)};
        w.buffer = recordsStaging_;
        w.dstOffset = 0;
        w.size = std::size_t(count - first) * sizeof(RtInstanceRecord);
        list.write_buffer(w);
        gpu::BufferCopy written;
        written.src = recordsStaging_;
        written.dst = recordsBuffer_;
        written.dstOffset = std::size_t(first) * sizeof(RtInstanceRecord);
        written.size = w.size;
        list.copy_buffer_to_buffer(written);
    }
    bool surfacesKept = first > 0;  // the surface records of the ones that stay
    if (surfaces_.enabled()) {
        std::vector<RtSurfaceRecord> surfaces;
        std::vector<RtSurfaces::Source> sources;
        const auto gather = [&](std::uint32_t from) {
            surfaces.assign(count - from, {});
            sources.assign(count - from, {});
            for (std::uint32_t i = from; i < count; ++i) {
                const Item& it = i < first ? recordItems_[i] : *kept[i - first];
                const Blas& b = blas_.at(it.blasId);
                surfaces[i - from] = it.surface;
                sources[i - from] = {it.blasId, &it.mesh->parts[it.part], b.skinned ? b.positions : gpu::Buffer{},
                                     b.outStride, &surfaces[i - from]};
            }
        };
        gather(first);
        if (!first || !surfaces_.record_behind(list, first, frontBlas_, sources)) {
            surfacesKept = false;
            if (first) gather(0);
            surfaces_.record(list, sources);
        }
        for (std::size_t i = 0; i < surfaces.size(); ++i) frame_[count - surfaces.size() + i].surface = surfaces[i];
        stats_.surfaceInstances = count;
    }
    gpu::TlasBuild tb;
    tb.dst = tlas_;
    tb.instances = std::span<const gpu::AccelInstance>(instances_.data(), instances_.size());
    tb.flags = tlas_flags();
    tb.scratch = scratch_;
    tb.scratchOffset = 0;
    if (const Result<void> r = list.build_tlas(tb); !r) {
        warn_once(warnedTlasBuild_, "the top level structure could not be built", r.error().message);
        frame_.clear();
        return;
    }
    tlasBuilt_ = true;
    tlasInstances_ = count;
    stats_.instances = count;
    const std::size_t head = recordsWhole ? recordItems_.size() : 0;
    if (trackChanges_) {
        auto mix = [](std::uint64_t& h, const void* data, std::size_t size) {
            const auto* p = static_cast<const unsigned char*>(data);
            for (std::size_t i = 0; i < size; ++i) h = (h ^ p[i]) * 0x100000001B3ull;
        };
        const auto mix_instances = [&](std::uint64_t h, std::size_t from, std::size_t to) {
            for (std::size_t i = from; i < to; ++i) {
                const FrameInstance& f = frame_[i];
                mix(h, f.instance.transform, sizeof f.instance.transform);
                mix(h, &f.instance.mask, sizeof f.instance.mask);
                mix(h, &f.blasId, sizeof f.blasId);
                mix(h, &f.record, sizeof f.record);
                if (surfaces_.enabled()) mix(h, &f.surface, sizeof f.surface);
            }
            return h;
        };
        // FNV-1a over the bytes the rays see; the part of the ones that stay is kept, not walked again.
        if (!surfacesKept) frontHash_ = mix_instances(0xCBF29CE484222325ull, 0, head);
        std::uint64_t h = mix_instances(frontHash_, head, count);
        mix(h, &count, sizeof count);
        if (stats_.skinnedInstances > 0) {
            ++skinSerial_;  // a skinned mesh moves its vertices: the frame is never the one before
            mix(h, &skinSerial_, sizeof skinSerial_);
        }
        contentHash_ = h ? h : 1;
    }
    if (head && !first) {
        frontBlas_.clear();
        for (const Item& it : recordItems_) frontBlas_.push_back(it.blasId);
        std::sort(frontBlas_.begin(), frontBlas_.end());
        frontBlas_.erase(std::unique(frontBlas_.begin(), frontBlas_.end()), frontBlas_.end());
    }
    front_ = head;
    // Nothing is left that changes by itself: the next frame may keep all this.
    settled_ =
        pending_.empty() && queried_.empty() && copyPending_.empty() && swap_.empty() && skinWork.empty() &&
        customPasses_ <= 0 && stats_.droppedOverCap == 0 &&
        std::none_of(items_.begin(), items_.end(), [](const Item& it) { return it.skinned || it.customMaterial; });
}

}  // namespace fa::render
