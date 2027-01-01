#include "renderer_gpu_scene.h"

#include <algorithm>
#include <atomic>
#include <bit>
#include <cmath>
#include <cstring>
#include <numeric>
#include <span>
#include <utility>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/scene/feel.h"
#include "fa/scene/lod.h"
#include "fa/scene/shells.h"
#include "assets_virtual.h"
#include "color_space.h"
#include "foliage_chunks.h"
#include "gpu/sokol_shaders.h"
#include "render_internal.h"
#include "render_features.h"
#include "renderer_clusters.h"
#include "render_jobs.h"
#include "render_scene.h"
#include "shader_cache.h"
#include "streaming_wants.h"
#include "shaders/gpu_cull.glsl.h"

namespace fa::render {

namespace {

// The records as gpu_cull.glsl reads them (std430).
struct GpuInstance {
    float m[12];  // the model matrix's first three rows
    float p[12];  // the previous game frame's
    float extra[4];
    std::uint32_t info[4];  // chain, flags, generation, 0
};
static_assert(sizeof(GpuInstance) == 128);
// A chain of levels or a bucket (gc_table).
struct GpuTable {
    std::uint32_t a[4], b[4], c[4];
};
static_assert(sizeof(GpuTable) == 48);
struct GpuView {
    float c[16];
    float sphere[4];
    std::uint32_t base[4];  // first row, first argument row, flags
};
static_assert(sizeof(GpuView) == 96);

constexpr std::uint32_t kRowBytes = 64, kPrevBytes = 48, kArgBytes = 20;
// gpu_cull.glsl: 96 bins of view depth and 8 fade steps of Foliage counted, then the rows taken of each and the count
// of each 8 bins of depth.
constexpr std::size_t kBins = 96, kFadeSteps = 8, kBinWords = 2 * (kBins + kFadeSteps) + kBins / 8;
// The bins are zeroed, copied and read back every frame (2.6 KB a bucket): with more buckets than this the draws go in
// their own order, since each holds few instances and the copy would cost more than the overdraw.
constexpr std::size_t kNearFirstBuckets = 2048;
constexpr std::uint32_t kStepShift = 20, kBucketMask = (1u << kStepShift) - 1;  // of MeshBatch::gpu
static_assert(kFadeSteps == std::size_t(kFoliageFadeSteps));
constexpr std::uint32_t kAlive = 1, kCasts = 2;

void rows_of(float* out, const Mat4& m) {
    for (int r = 0; r < 3; ++r)
        for (int c = 0; c < 4; ++c) out[r * 4 + c] = m.m[c * 4 + r];
}

std::size_t mix(std::size_t h, std::size_t v) { return (h ^ v) * std::size_t(0x100000001b3ull); }

// The parts of a mesh the indirect path can draw: in the shared buffers, with no skin or morph. `ownBuffers`: no mesh is
// in the shared buffers, because ray tracing is on (a build reads a part's own), and a part's own are drawn. `posed`:
// records have palettes and morph headers (renderer_gpu_skin.h), so skinned and morphed parts are drawn, from their own
// buffers.
bool mesh_ok(const MeshAsset& mesh, bool ownBuffers, bool posed) {
    if (mesh.parts.empty()) return false;
    for (const SubMesh& p : mesh.parts) {
        const bool morphs = p.morph || p.morphTargets != 0;
        if (morphs && !(posed && p.morph && p.morphView.id && p.morphTargets > 0)) return false;
        const bool deformed = p.skinVb.id || morphs;
        if ((p.skinVb.id && !posed) || (p.poolMesh == 0 && !ownBuffers && !deformed) || p.blended || !p.ib.id ||
            p.indexCount <= 0 || p.ibOffset % 4 != 0)
            return false;
    }
    return true;
}

bool deformable(const MeshAsset& mesh, bool& skinned) {
    bool morphs = false;
    for (const SubMesh& p : mesh.parts) {
        skinned = skinned || p.skinVb.id != 0;
        morphs = morphs || p.morphTargets != 0;
    }
    return skinned || morphs;
}

// The world box of the model-space box [a, b].
void world_box(const Mat4& model, const Vec3& a, const Vec3& b, Vec3& lo, Vec3& hi) {
    for (int c = 0; c < 8; ++c) {
        const Vec3 w = model.transform_point(Vec3{(c & 1) ? b.x : a.x, (c & 2) ? b.y : a.y, (c & 4) ? b.z : a.z});
        lo = min(lo, w);
        hi = max(hi, w);
    }
}

bool named_mesh_ok(const std::string& name) {
    return !Assets::is_runtime_id(name) && !Assets::is_voxel_name(name) && name.rfind("mesh:", 0) != 0;
}

gpu::View storage_view(gpu::Device& device, gpu::Buffer buffer, const char* label) {
    gpu::ViewDesc vd{};
    vd.storageBuffer.buffer = buffer;
    vd.label = label;
    return device.make_view(vd);
}

// A buffer and its storage view, grown in powers of two.
struct Store {
    gpu::Buffer buffer{};
    gpu::View view{};
    std::size_t bytes = 0;

    void destroy(gpu::Device& device) {
        if (view.id) device.destroy_view(view);
        if (buffer.id) device.destroy_buffer(buffer);
        *this = {};
    }
    // True when it was made again (its contents are gone). `zeros`: it starts zeroed and is not written by the CPU.
    bool fit(gpu::Device& device, std::size_t need, const gpu::BufferUsage& usage, const char* label, bool& failed,
             bool zeros = false) {
        if (need <= bytes) return false;
        std::size_t size = std::max<std::size_t>(std::bit_ceil(need), 1024);
        destroy(device);
        gpu::BufferDesc d{};
        d.size = size;
        d.usage = usage;
        d.label = label;
        std::vector<std::uint8_t> init;
        if (zeros) {
            init.assign(size, 0);
            d.data = gpu::Range{init.data(), init.size()};
        }
        buffer = device.make_buffer(d);
        if (buffer.id && device.state(buffer) == gpu::ResourceState::Valid) view = storage_view(device, buffer, label);
        if (!view.id || device.state(view) != gpu::ResourceState::Valid) {
            destroy(device);
            failed = true;
            return false;
        }
        bytes = size;
        return true;
    }
};

}  // namespace

struct GpuScene::Job {
    std::string name;
    Store rows, prevs, args, state, views, pyramid;
    std::uint64_t used = 0;  // frameSerial
    std::uint32_t viewCount = 0, rowsPerView = 0, argsPerView = 0;
    // With the depth pyramid `viewCount` ends in the second list and the main one (gpu_cull.glsl).
    bool occlusion = false;
    bool whole = false;    // the captures' lists: clustered meshes are drawn whole
    bool z01 = false;      // the depth of its views goes from 0
    bool pages = false;    // rectangles of shadow pages: every view is one (stage_pages)
    gpu::Buffer staged{};  // their views and then `zero`, of this frame
    std::size_t stagedZeroAt = 0;
    std::vector<std::uint64_t> seen;  // the captures' lists, by bucket: a bit a view that sees it (empty: all of them)
    // By bucket, the nearest bin the camera listed an instance in, from the latest read-back (empty: none yet).
    std::vector<std::uint8_t> nearest;
    int depthW = 0, depthH = 0, levels = 0;
    gpu_cull_gpu_cull_params_t params{};
    std::uint64_t layout = 0;  // the one `zero` was made for
    std::uint32_t zeroViews = 0;
    std::vector<std::uint32_t> zero;  // the arguments with every instanceCount at 0
    gpu::ReadTicket ticket{};
    std::uint64_t ticketLayout = 0;
    std::uint32_t ticketViews = 0, ticketMain = 0;
    bool ticketOcclusion = false;
    bool reading = false, counted = false;
    GpuSceneCounts last;
    // render.meshClusters: the cuts of this frame, the first `firstCuts` of them made after the first kernel and the others
    // after the depth pyramid.
    ClusterPasses passes;
    std::vector<ClusterCut> cuts;
    std::size_t firstCuts = 0;
    ClusterCutCamera cutCamera;
    GpuPlantView plants;  // what this camera draws of the Foliage records
};

struct GpuScene::Plants {
    Entity entity;
    std::uint64_t key = 0, seen = 0;  // of what they were made from; the last build that declared it
    GpuPlantParams params;
    bool held = false;    // false: the CPU path draws it (a mesh the GPU scene does not take, or too much of it)
    bool hidden = false;  // not declared this frame: its shadows leave the cached pages
    bool casts = false, mirrored = false;
    std::vector<GpuInstance> records;
    std::vector<std::uint32_t> variants;        // by mesh (kNone: no instance of it)
    std::vector<std::pair<Vec3, Vec3>> chunks;  // world boxes of the origins
    Vec3 lo, hi;                                // around every instance
    float radius = 0.0f, scale = 1.0f, sway = 0.0f;
    bool swaying = false;    // some variant moves from frame to frame (a lean that stands still does not)
    bool dirty = false;      // its records have to be uploaded
    std::uint32_t base = 0;  // its first record, from plantAt_
    // Refused for room (not for what it is): what it asked, to try again when that is free.
    bool limited = false;
    std::uint32_t needPlants = 0, needVariants = 0;
    std::uint64_t needRows = 0;

    // Where the shadows of a chunk can be.
    std::pair<Vec3, Vec3> reach(const std::pair<Vec3, Vec3>& chunk) const {
        const float r = radius * (params.push ? 3.0f : 1.0f) + sway;  // a pusher leans a plant at most twice its height
        return {chunk.first - Vec3{r, r, r}, chunk.second + Vec3{r, r, r}};
    }
};

struct GpuScene::Gpu_ {
    // A capture's culling, kept until the frame's graph reaches it (run_later); this frame's only.
    struct Pending {
        Job* job;
        std::vector<GpuView> items;
        std::vector<std::uint32_t> zero;
        gpu_cull_gpu_cull_params_t params;
        std::uint64_t frameSerial;
        gpu::Buffer staged{};  // the staging buffer `items` and then `zero` are in, from `at` on (run_later)
        std::size_t at = 0;
    };
    std::vector<Pending> pending;
    gpu::Device* device = nullptr;
    Gpu* owner = nullptr;
    gpu::Shader shader{}, pyramidShader{};
    bool shaderTried = false;
    bool failed = false;  // a buffer could not be made: the CPU path draws from then on
    Store instances, tables;
    ClusterStore clusters;
    ClusterShaders clusterShaders;
    std::uint32_t capacity = 0;    // records `instances` holds
    bool all = true;               // upload every record
    std::uint64_t layout = 0;      // of the tables
    std::uint32_t bucketBase = 0;  // the first bucket in them
    std::uint32_t boxBase = 0;     // the first box of a skinned or morphed record
    struct Staging {
        gpu::Buffer buffer{};
        std::size_t bytes = 0;
        std::uint64_t used = 0;
    };
    std::vector<Staging> staging;
    std::vector<std::unique_ptr<Job>> jobs;
    std::vector<GpuInstance> scratch;

    // A piece of the staged bytes and where it goes.
    using Segment = ClusterSegment;
    std::vector<Segment> segments;

    // Copies `bytes` of `data` into `dst` at `offset`, through a staging buffer of this frame. Outside passes.
    bool copy(Gpu& gpu, std::uint64_t frame, const void* data, std::size_t bytes, gpu::Buffer dst, std::size_t offset) {
        const Segment whole{0, offset, bytes};
        return copy(gpu, frame, data, bytes, dst, std::span<const Segment>(&whole, 1));
    }
    // A staging buffer of `bytes` that no other write of this frame holds; none when it cannot be made.
    gpu::Buffer stage(std::uint64_t frame, std::size_t bytes) {
        Staging* pick = nullptr;
        for (Staging& s : staging)
            if (s.used != frame && s.bytes >= bytes && (!pick || s.bytes < pick->bytes)) pick = &s;
        if (!pick) {
            for (Staging& s : staging)  // the too-small ones of earlier frames go
                if (s.used + 8 < frame && s.buffer.id) {
                    device->destroy_buffer(s.buffer);
                    s = {};
                }
            std::erase_if(staging, [](const Staging& s) { return !s.buffer.id; });
            gpu::BufferDesc d{};
            d.size = std::max<std::size_t>(std::bit_ceil(bytes), 4096);
            d.usage.stagingBuffer = true;
            d.usage.writeTransient = true;
            d.usage.copySrc = true;
            d.label = "gpu-scene-staging";
            Staging s;
            s.buffer = device->make_buffer(d);
            if (!s.buffer.id || device->state(s.buffer) != gpu::ResourceState::Valid) return {};
            s.bytes = d.size;
            staging.push_back(s);
            pick = &staging.back();
        }
        pick->used = frame;
        return pick->buffer;
    }
    // The same for the pieces of `data` named by `pieces`.
    bool copy(Gpu& gpu, std::uint64_t frame, const void* data, std::size_t bytes, gpu::Buffer dst,
              std::span<const Segment> pieces) {
        const gpu::Buffer from = stage(frame, bytes);
        if (!from.id) return false;
        gpu.begin_transient_writes();
        gpu::CommandList& cl = gpu.commands();
        gpu::BufferWrite w;
        w.data = gpu::Range{data, bytes};
        w.buffer = from;
        w.size = bytes;
        cl.write_buffer(w);
        for (const Segment& segment : pieces) {
            gpu::BufferCopy c;
            c.src = from;
            c.srcOffset = segment.src;
            c.dst = dst;
            c.dstOffset = segment.dst;
            c.size = segment.size;
            cl.copy_buffer_to_buffer(c);
        }
        gpu.note_work();
        return true;
    }
    // Destroys the staging buffers of `frame` over `most` bytes, their copies recorded: what a capture's large copies
    // took is not kept.
    void release_staging(std::uint64_t frame, std::size_t most) {
        std::erase_if(staging, [&](const Staging& s) {
            if (s.used != frame || s.bytes <= most) return false;
            device->destroy_buffer(s.buffer);
            return true;
        });
    }
    void drop(Job& j) {
        if (j.reading) device->release_buffer_read(j.ticket);
        for (Store* s : {&j.rows, &j.prevs, &j.args, &j.state, &j.views, &j.pyramid}) s->destroy(*device);
        if (owner) j.passes.destroy(*owner);
    }
    void destroy() {
        if (!device) return;
        for (auto& j : jobs) drop(*j);
        jobs.clear();
        for (Staging& s : staging)
            if (s.buffer.id) device->destroy_buffer(s.buffer);
        staging.clear();
        instances.destroy(*device);
        tables.destroy(*device);
        if (shader.id) device->destroy_shader(shader);
        if (pyramidShader.id) device->destroy_shader(pyramidShader);
        shader = pyramidShader = {};
        shaderTried = false;
        capacity = 0;
        layout = 0;
        all = true;
    }
};

GpuScene::GpuScene() : buffers_(std::make_unique<Gpu_>()) {}
GpuScene::~GpuScene() = default;

bool GpuScene::clusters_loading() const { return buffers_->clusters.loading(); }
bool GpuScene::clusters_pending(std::uint64_t frameSerial) const {
    const Gpu_& g = *buffers_;
    // A renderer that stopped drawing the scene has nothing a frame would move on.
    const bool drawing = clustersOn_ && !clustersFailed_ && g.clusters.drawn() && clusterFrame_ + 4 >= frameSerial;
    // A camera takes what its pages asked for when it draws: one that stopped drawing never does.
    const auto camera_draws = [&](const Job& pages) {
        const std::string_view of = std::string_view(pages.name).substr(0, pages.name.rfind('/'));
        return std::any_of(g.jobs.begin(), g.jobs.end(), [&](const std::unique_ptr<Job>& j) {
            return j->name == of && j->used + 4 >= clusterFrame_;
        });
    };
    const bool pending =
        drawing && (g.clusters.busy() ||
                    (clustered_ && std::any_of(g.jobs.begin(), g.jobs.end(), [&](const std::unique_ptr<Job>& j) {
                         // A still picture draws no page.
                         if (j->pages) return j->passes.wants_due() && camera_draws(*j);
                         return j->used == clusterFrame_ && !j->cuts.empty() && j->passes.unread();
                     })));
    // A loop that hears "no" stops: the frames of a camera that moved for long are not held against its next change.
    if (!pending)
        for (const std::unique_ptr<Job>& j : g.jobs) j->passes.rest();
    return pending;
}
void GpuScene::begin_cluster_capture() { buffers_->clusters.begin_capture(); }
void GpuScene::end_cluster_capture() { buffers_->clusters.end_capture(); }
ClusterStreamStats GpuScene::cluster_stream_stats() const { return buffers_->clusters.stats(); }
std::vector<std::uint8_t> GpuScene::cluster_resident(const std::string& key) const {
    return buffers_->clusters.resident(key);
}

ClusterPasses::WantSink GpuScene::cluster_wants() {
    return [this](std::uint64_t serial, std::span<const std::uint32_t> wants) {
        buffers_->clusters.take_wants(serial, wants, false);
    };
}

std::uint32_t GpuScene::complete_clusters(Gpu& gpu) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return 0;
    Gpu_& g = *buffers_;
    if (!clustered_ || !g.device) return 0;
    // The views of the newest build, each with what its cuts wrote.
    std::uint64_t latest = 0;
    for (const auto& j : g.jobs)
        if (!j->cuts.empty()) latest = std::max(latest, j->used);
    g.clusters.clear_wants();
    for (const auto& j : g.jobs)
        if (!j->cuts.empty() && j->used == latest)
            j->passes.read_wants_now(gpu, [&](std::uint64_t serial, std::span<const std::uint32_t> wants) {
                g.clusters.take_wants(serial, wants, true);
            });
    return g.clusters.complete(
        gpu, [&](const void* data, std::size_t bytes, gpu::Buffer dst, std::span<const ClusterSegment> pieces) {
            const bool ok = g.copy(gpu, clusterFrame_, data, bytes, dst, pieces);
            g.release_staging(clusterFrame_, 4 * kClusterUploadBytes);
            return ok;
        });
}
void GpuScene::wait_clusters_loaded() const { buffers_->clusters.wait_loaded(); }
std::size_t GpuScene::staging_buffers() const { return buffers_->staging.size(); }
void GpuScene::set_cluster_budget(std::size_t bytes) { buffers_->clusters.set_budget(bytes); }
std::uint64_t GpuScene::cluster_budget() const { return buffers_->clusters.budget(); }
std::size_t GpuScene::cluster_model_bytes() const { return buffers_->clusters.bytes(); }
std::uint32_t GpuScene::cluster_models() const { return buffers_->clusters.models(); }

void GpuScene::reset(Gpu& gpu) {
    buffers_->clusters.reset(&gpu);
    buffers_->clusterShaders.destroy(gpu);
    clustersFailed_ = false;
    forget(gpu);
}

void GpuScene::forget(Gpu& gpu) {
    skins_.destroy(buffers_->device);
    boxCap_ = 0;
    skinBoxesDirty_ = false;
    if (buffers_->device) {
        buffers_->owner = &gpu;
        if (buffers_->shader.id) gpu.destroy_shader(buffers_->shader);  // drops its pipeline too
        if (buffers_->pyramidShader.id) gpu.destroy_shader(buffers_->pyramidShader);
        buffers_->shader = buffers_->pyramidShader = {};
        buffers_->destroy();
        buffers_->device = nullptr;
    }
    buffers_->scratch = {};
    buffers_->pending.clear();  // they point into the jobs
    forget_log();
    unions_ = {};
    unionsVersion_ = ~0ull;
    slots_ = {};
    free_ = {};
    slotOf_ = {};
    held_ = {};
    changed_ = {};
    moved_ = {};
    dirty_ = {};
    verdict_ = {};
    variants_.clear();
    variantByHash_.clear();
    paged_.clear();
    plants_.clear();
    plantCount_ = plantAt_ = plantHigh_ = 0;
    plantHoles_.clear();
    plantsDirty_ = false;
    plantsAll_ = true;
    pushed_ = {};
    buckets_ = {};
    swayPending_ = {};
    swayCells_.clear();
    live_ = rows_ = argRows_ = 0;
    ++rayStructure_;
    clustered_ = false;
    boxesDirty_ = true;
    layoutDirty_ = false;
}

void GpuScene::forget_log() {
    logBase_ += log_.size() / 2 + 1;
    log_.clear();
}

void GpuScene::log_box(const Vec3& lo, const Vec3& hi) {
    // Kept while cached pages ask for it (a camera drawn now and then is still served); at most this many boxes, the
    // older half leaving first: a reader that had not read them draws everything anew.
    constexpr std::size_t kMost = 1u << 14;
    constexpr std::uint64_t kBuilds = 64;
    if (!logAsked_ || logAsked_ + kBuilds < build_) return forget_log();
    if (log_.size() >= kMost * 2) {
        log_.erase(log_.begin(), log_.begin() + std::ptrdiff_t(kMost));
        logBase_ += kMost / 2;
    }
    log_.push_back(lo);
    log_.push_back(hi);
}

void GpuScene::set_sway(Variant& v) const {
    v.sway = 0.0f;
    v.swaying = false;
    if (!v.windy || !v.mr->material.empty()) return;  // with a material of its own nothing sways
    float f[6];  // what the shader reads: strength, frequency, stiffness, scene, branch, leaf
    unpack_instance_wind(pack_instance_wind(*v.mr), f);
    const float lean = f[3] > 0.0f ? std::min(needs_.windSpeed * f[3] * 0.04f, 3.0f) : 0.0f;
    const float amp = f[0] + lean;
    if (!(amp > 0.0f) || f[2] >= 1.0f) return;
    // fa_wind_offset (mesh_common.glsl) with every weight of a vertex at 1 and every swing at its end.
    const float trunk = f[0] + lean * (4.0f / 3.0f);
    v.sway = (1.0f - f[2]) * (trunk + amp * 0.4f * f[4] + (0.02f + 0.1f * amp) * 1.6f * f[5]);
    v.swaying = f[1] > 0.0f || (needs_.gusts && lean > 0.0f);
}

void GpuScene::queue_sway(std::uint32_t s) {
    Slot& slot = slots_[s];
    if (slot.swayQueued) return;
    slot.swayQueued = true;
    swayPending_.push_back(s);
}

void GpuScene::sync_sway() {
    constexpr float kCell = 8.0f;  // metres
    for (const std::uint32_t s : swayPending_) {
        Slot& slot = slots_[s];
        slot.swayQueued = false;
        const bool sways = !slot.entity.is_null() && slot.casts && variants_[slot.variant].swaying;
        std::uint64_t cell = 0;
        if (sways) {
            const auto at = [](float x) {
                const float c = std::floor(std::clamp(x / kCell, -1.0e8f, 1.0e8f));
                return std::uint32_t(std::isfinite(c) ? std::int32_t(c) : 0);
            };
            cell = (std::uint64_t(at((slot.lo.x + slot.hi.x) * 0.5f)) << 32) | at((slot.lo.z + slot.hi.z) * 0.5f);
        }
        if (slot.swayCounted && !(sways && cell == slot.swayCell)) {
            const auto it = swayCells_.find(slot.swayCell);
            if (it != swayCells_.end() && --it->second.count == 0) swayCells_.erase(it);
            slot.swayCounted = false;
        }
        if (!sways) continue;
        SwayCell& c = swayCells_[cell];
        const Vec3 pad{slot.pad, slot.pad, slot.pad};
        const Vec3 lo = slot.lo - pad, hi = slot.hi + pad;
        c.lo = c.count ? min(c.lo, lo) : lo;
        c.hi = c.count ? max(c.hi, hi) : hi;
        if (!slot.swayCounted) ++c.count;
        slot.swayCounted = true;
        slot.swayCell = cell;
    }
    swayPending_.clear();
}

void GpuScene::touch(std::uint32_t s) {
    ++rayContent_;
    if (slots_[s].swayCounted ||
        (!slots_[s].entity.is_null() && variants_[slots_[s].variant].swaying && slots_[s].casts))
        queue_sway(s);
    if (slots_[s].dirty) return;
    slots_[s].dirty = true;
    dirty_.push_back(s);
}

void GpuScene::drop_variant(std::uint32_t index) {
    Variant& v = variants_[index];
    auto [a, b] = variantByHash_.equal_range(v.hash);
    for (auto it = a; it != b; ++it)
        if (it->second == index) {
            variantByHash_.erase(it);
            break;
        }
    v = {};
}

void GpuScene::lift(std::uint32_t s) {
    slots_[s].lifted = true;
    slots_[s].seen = build_;
    lifted_.push_back(s);
    ++rejudged_;
}

const std::vector<GpuHistory>& GpuScene::hand_over() {
    left_.clear();
    for (const Slot& slot : slots_)
        if (!slot.entity.is_null())
            left_.push_back({slot.entity, slot.prev, slot.committed, postSerial_, slot.teleports});
    return left_;
}

void GpuScene::inherit(Entity e, const Mat4& last) {
    if (e.index >= slotOf_.size()) return;
    const std::uint32_t s = slotOf_[e.index];
    if (s == kNone || slots_[s].entity != e) return;
    // The frame's history step has not run yet: it moves the record on from where the mesh was.
    Slot& slot = slots_[s];
    slot.prev = slot.committed = last;
    if (!slot.changed) {
        slot.changed = true;
        changed_.push_back(s);
    }
    touch(s);
}

void GpuScene::release(std::uint32_t s) {
    Slot& slot = slots_[s];
    if (slot.entity.is_null()) return;
    if (slot.casts) log_shadow(slot);
    drop_skin(slot);
    Variant& v = variants_[slot.variant];
    if (--v.users[slot.mirrored ? 1 : 0] == 0 && v.users[slot.mirrored ? 0 : 1] == 0) drop_variant(slot.variant);
    if (slot.entity.index < slotOf_.size() && slotOf_[slot.entity.index] == s) slotOf_[slot.entity.index] = kNone;
    slot.entity = kNullEntity;
    slot.mr = nullptr;
    slot.lifted = false;
    free_.push_back(s);
    --live_;
    ++rayStructure_;
    touch(s);
    layoutDirty_ = boxesDirty_ = true;
}

void GpuScene::shift(const Vec3& offset) {
    const Mat4 back = Mat4::translate(Vec3{-offset.x, -offset.y, -offset.z});
    for (Vec3& v : log_) v -= offset;
    swayCells_.clear();  // the squares of the ground are of the old origin
    for (std::uint32_t s = 0; s < slots_.size(); ++s) {
        Slot& slot = slots_[s];
        slot.swayCounted = false;  // of a slot let go too: its cell went with the others
        if (slot.entity.is_null()) continue;
        slot.model = back * slot.model;
        slot.committed = back * slot.committed;
        slot.prev = back * slot.prev;
        slot.lo -= offset;  // the mesh is not read: an asset may have gone since the last build
        slot.hi -= offset;
        touch(s);
    }
    boxesDirty_ = true;
}

const char* gpu_stay_name(GpuStay why) {
    constexpr const char* kNames[] = {
        "none",       "blended",        "subsurface",  "animated", "sprite",        "voxel",     "flash",   "lightmap",
        "bakedLight", "virtualTexture", "liveTexture", "lodGroup", "captureTags",   "material",  "perPart", "instances",
        "lods",       "vertexData",     "streaming",   "ground",   "shellsOrCrowd", "generated", "full"};
    static_assert(std::size(kNames) == std::size_t(GpuStay::Count));
    return kNames[std::size_t(why) < std::size(kNames) ? std::size_t(why) : 0];
}

namespace {

// FNV-1a.
void hash_bytes(std::uint64_t& h, const void* data, std::size_t bytes) {
    const auto* p = static_cast<const unsigned char*>(data);
    for (std::size_t i = 0; i < bytes; ++i) h = (h ^ p[i]) * 1099511628211ull;
}

// Every change of what the records were judged by: they are all judged again.
std::uint64_t needs_key(const GpuNeeds& needs) {
    std::uint64_t h = 1469598103934665603ull;
    const auto add = [&h](const void* data, std::size_t bytes) { hash_bytes(h, data, bytes); };
    add(&needs.lightmaps, sizeof(needs.lightmaps));
    add(&needs.bakedProbes, sizeof(needs.bakedProbes));
    add(&needs.volumesOnGpu, sizeof(needs.volumesOnGpu));
    add(needs.maskKey.data(), needs.maskKey.size());
    return h;
}

// Every change of the reflection probes a mesh picks from: the records pick again.
std::uint64_t probes_key(const GpuNeeds& needs) {
    std::uint64_t h = 1469598103934665603ull;
    const auto add = [&h](const void* data, std::size_t bytes) { hash_bytes(h, data, bytes); };
    if (!needs.probeVolumes) return h;
    for (const ProbeVolume& v : *needs.probeVolumes) {
        add(&v.id, sizeof(v.id));
        for (const Vec3* at : {&v.position, &v.center, &v.axis[0], &v.axis[1], &v.axis[2], &v.half})
            add(at, sizeof(*at));
        add(&v.blend, sizeof(v.blend));
        add(&v.importance, sizeof(v.importance));
        add(&v.projection, sizeof(v.projection));
    }
    return h;
}

// Whether an ancestor of `e` is a LodGroup: its levels are chosen on the CPU, camera by camera.
bool in_lod_group(const World& world, Entity e) {
    for (Entity x = world.parent(e); x != kNullEntity; x = world.parent(x))
        if (world.get<LodGroup>(x)) return true;
    return false;
}

bool captured_by_all(const World& world, const std::vector<CameraMask>& masks, Entity e) {
    return std::all_of(masks.begin(), masks.end(), [&](const CameraMask& m) { return m.draws(world, e); });
}

}  // namespace

void GpuScene::begin_build(Gpu& gpu, Assets& assets, bool linear, GpuNeeds needs) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    ++build_;
    needs_ = std::move(needs);
    stayed_ = {};
    held_.clear();
    assets_ = &assets;
    const std::uint64_t generation = assets.reload_generation() + (assets.mesh_epoch() << 40);
    const bool stale = generation != assetGeneration_ || linear != linear_;
    assetGeneration_ = generation;
    linear_ = linear;
    lifted_.clear();
    left_.clear();
    joined_.clear();
    if (stale && (live_ || plantCount_)) {
        hand_over();  // the meshes are the same entities: their history goes on, through the CPU path's
        forget(gpu);
    }
    if (stale) paged_.clear();
    // Other tags, another lightmap set, probes baked: every record is judged again. A reflection probe that moved or was
    // captured: each record picks again, and only one whose pick changed is judged.
    // Records of skinned and morphed meshes go when they can no longer be had, and are judged when they can again.
    const std::uint64_t key = mix(needs_key(needs_), skins_.on() ? std::size_t(skins_.max_active()) + 1 : 0),
                        probes = probes_key(needs_);
    rejudgeAll_ = key != needsKey_;
    repick_ = probes != probesKey_;
    needsKey_ = key;
    probesKey_ = probes;
    rejudged_ = 0;
    std::uint64_t wind = needs_.gusts ? 1 : 0;
    for (const float x : {needs_.windSpeed, needs_.windDir.x, needs_.windDir.y, needs_.windDir.z})
        wind = mix(wind, std::bit_cast<std::uint32_t>(x));
    if (wind != windKey_) {
        windKey_ = wind;
        bool swayed = false;
        for (Variant& v : variants_) {
            if (!v.live || !v.windy) continue;
            const bool was = v.sway > 0.0f;
            set_sway(v);
            swayed = swayed || was || v.sway > 0.0f;
        }
        // The cells are counted anew: their unions were of the reaches of the wind before.
        swayCells_.clear();
        for (std::uint32_t s = 0; s < slots_.size(); ++s) {
            Slot& slot = slots_[s];
            slot.swayCounted = false;
            if (slot.entity.is_null() || !variants_[slot.variant].windy) continue;
            const float reach = std::max(slot.pad, variants_[slot.variant].sway);
            slot.pad = variants_[slot.variant].sway;
            queue_sway(s);
            // Only the shadows of what sways are of another shape: what did, or does now.
            if (reach > 0.0f && slot.casts)
                log_box(slot.lo - Vec3{reach, reach, reach}, slot.hi + Vec3{reach, reach, reach});
        }
        for (auto& p : plants_) {
            if (!p) continue;
            float sway = 0.0f;
            p->swaying = false;
            for (const std::uint32_t v : p->variants)
                if (v != kNone) {
                    sway = std::max(sway, variants_[v].sway);
                    p->swaying = p->swaying || variants_[v].swaying;
                }
            const float was = p->sway;
            p->sway = std::max(was, sway);  // the shadows it had, and those it has
            if (p->casts && p->sway > 0.0f)
                for (const auto& chunk : p->chunks) log_box(p->reach(chunk).first, p->reach(chunk).second);
            p->sway = sway;
            for (const auto& chunk : p->chunks) {
                p->lo = min(p->lo, p->reach(chunk).first);
                p->hi = max(p->hi, p->reach(chunk).second);
            }
            boxesDirty_ = true;
        }
        // Once per change of the wind: every swaying record's box is of another shape.
        if (swayed) {
            unionsVersion_ = ~0ull;
            ++layoutVersion_;
        }
    }
    buffers_->device = &gpu.device();
    buffers_->owner = &gpu;
    for (Variant& v : variants_) {
        if (!v.live) continue;
        for (std::uint32_t k = 0; k < v.levels && v.live; ++k) {
            MeshAsset* mesh = assets.mesh(v.meshName[k]);
            v.live = mesh == v.mesh[k] && mesh->geometryVersion == v.version[k];
        }
        const MeshRenderer& mr = *v.mr;
        if (v.live && !mr.material.empty())
            v.live = assets.material(mr.material) == v.material && v.material->generation == v.materialGeneration;
        if (v.live && !mr.texture.empty()) v.live = assets.streamed_texture(mr.texture) == v.tex;
        if (v.live && !mr.normalMap.empty()) v.live = assets.streamed_texture(mr.normalMap) == v.normalTex;
    }
    // Foliage no camera declared for a while, or one of whose meshes changed, loses its records.
    for (std::size_t f = 0; f < plants_.size(); ++f) {
        if (!plants_[f]) continue;
        bool gone = plants_[f]->seen + 8 < build_;
        for (const std::uint32_t v : plants_[f]->variants) gone = gone || (v != kNone && !variants_[v].live);
        if (gone) drop_plants(f);
    }
}

std::uint32_t GpuScene::used_variants(bool plant) const {
    std::uint32_t used = 0;
    for (const Variant& v : variants_) used += (v.users[0] || v.users[1]) && (v.field >= 0) == plant ? 1u : 0u;
    return used;
}

std::uint32_t GpuScene::free_variant(bool plant) {
    constexpr std::uint32_t kAll = kMaxVariants * 2;  // the entities' and the fields'
    if (used_variants(plant) >= kMaxVariants) return kNone;
    const auto unused = [](const Variant& x) { return !x.users[0] && !x.users[1]; };
    std::uint32_t index = 0;
    while (index < variants_.size() && (variants_[index].live || !unused(variants_[index]))) ++index;
    if (index >= kAll) {  // one a build's records have all left
        index = 0;
        while (index < variants_.size() && !unused(variants_[index])) ++index;
        if (index >= kAll) return kNone;
    }
    if (index < variants_.size() && variants_[index].mr) {
        drop_variant(index);
        layoutDirty_ = true;
    }
    return index;
}

void GpuScene::hide_undeclared() {
    for (auto& p : plants_) {
        if (!p || !p->held || p->hidden == (p->seen != build_)) continue;
        p->hidden = !p->hidden;
        if (p->casts)
            for (const auto& chunk : p->chunks) log_box(p->reach(chunk).first, p->reach(chunk).second);
    }
}

int GpuScene::plant_field(Entity e, std::uint64_t key, const GpuPlantParams& params, std::uint64_t frameSerial,
                          const std::function<void(GpuPlantField&)>& make) {
    std::size_t at = 0, spare = plants_.size();
    for (; at < plants_.size(); ++at) {
        if (!plants_[at])
            spare = std::min(spare, at);
        else if (plants_[at]->entity == e)
            break;
    }
    // Once a camera was culled this frame, its draws read the layout as it is: a change waits for the next one.
    const bool culled = culledSerial_ == frameSerial;
    if (at < plants_.size()) {
        Plants& p = *plants_[at];
        p.seen = build_;
        // A field a limit refused is made again once others left the room it asked for.
        bool retry = false;
        if (p.key == key && !p.held) {
            if (culled || !p.limited) return -1;
            if (layoutDirty_) layout();
            if (!room_for(p)) return -1;
            retry = true;
        }
        if (p.key == key && !retry) {
            if (!(p.params == params)) {
                if (culled) return -1;
                p.params = params;
                ++layoutVersion_;  // the tables hold them
                if (p.casts)
                    for (const auto& chunk : p.chunks) log_box(p.reach(chunk).first, p.reach(chunk).second);
            }
            return int(at);
        }
        if (culled) return -1;
        drop_plants(at);
    } else {
        if (culled || spare >= kMaxPlantFields) return -1;
        at = spare;
        if (at == plants_.size()) plants_.emplace_back();
    }
    if (at >= plants_.size()) plants_.resize(at + 1);
    plants_[at] = std::make_unique<Plants>();
    plants_[at]->entity = e;
    plants_[at]->key = key;
    plants_[at]->params = params;
    plants_[at]->seen = build_;
    GpuPlantField from;
    make(from);
    add_plants(at, from);
    return plants_[at]->held ? int(at) : -1;
}

void GpuScene::add_plants(std::size_t field, const GpuPlantField& from) {
    Plants& p = *plants_[field];
    plantsMade_ += from.plants.size();
    if (layoutDirty_) layout();
    if (from.plants.size() > std::size_t(kMaxPlants)) return;  // never fits
    std::vector<std::uint32_t> users(from.meshes.size(), 0);
    for (const GpuPlant& plant : from.plants)
        if (plant.mesh < users.size()) ++users[plant.mesh];
    const auto takes = [&](const MeshRenderer& mr, const MeshAsset* mesh) {
        if (!mesh || !mesh_ok(*mesh, assets_->accel_input(), false) || mesh_is_blended(mr, *mesh, nullptr))
            return false;
        if (assets_->virtual_textures().any())
            for (const SubMesh& part : mesh->parts)
                for (const TextureAsset* map :
                     {part.texture, part.normalTex, part.mrTex, part.occlusionTex, part.emissiveTex})
                    if (paged(map)) return false;
        return true;
    };
    std::uint64_t rows = 0;
    std::uint32_t variants = 0;
    for (std::size_t i = 0; i < users.size(); ++i) {
        if (!users[i]) continue;
        const GpuPlantMesh& m = from.meshes[i];
        if (!m.mr || !takes(*m.mr, m.mesh) || (m.lod && !takes(*m.mr, m.lod))) return;
        rows += std::uint64_t((users[i] + 255u) & ~255u) * (m.lod ? 2u : 1u);
        ++variants;
    }
    p.needPlants = std::uint32_t(from.plants.size());
    p.needRows = rows;
    p.needVariants = variants;
    p.limited = !room_for(p);
    if (p.limited) return;
    if (!from.plants.empty()) {
        const float* m = from.plants.front().model.m;
        p.mirrored = dot(cross(Vec3{m[0], m[1], m[2]}, Vec3{m[4], m[5], m[6]}), Vec3{m[8], m[9], m[10]}) < 0.0f;
    }
    const std::size_t winding = p.mirrored ? 1 : 0;
    p.variants.assign(from.meshes.size(), kNone);
    for (std::size_t i = 0; i < users.size(); ++i) {
        if (!users[i]) continue;
        const std::uint32_t index = free_variant(true);
        if (index == kNone) {
            for (const std::uint32_t v : p.variants)
                if (v != kNone) drop_variant(v);
            p.variants.clear();
            return;
        }
        const GpuPlantMesh& m = from.meshes[i];
        Variant v;
        v.field = std::int32_t(field);
        v.levels = m.lod ? 2 : 1;
        v.mesh[0] = m.mesh;
        v.meshName[0] = m.name;
        v.mesh[1] = m.lod;
        v.meshName[1] = m.lodName;
        for (std::uint32_t k = 0; k < v.levels; ++k) {
            v.version[k] = v.mesh[k]->geometryVersion;
            v.windy = v.windy || v.mesh[k]->hasWind;
        }
        v.live = true;
        v.serial = ++variantSerial_;
        v.mr = std::make_unique<MeshRenderer>(*m.mr);
        v.users[winding] = users[i];
        set_sway(v);
        p.sway = std::max(p.sway, v.sway);
        p.swaying = p.swaying || v.swaying;
        if (index == variants_.size())
            variants_.push_back(std::move(v));
        else
            variants_[index] = std::move(v);
        p.variants[i] = index;
    }
    p.held = true;
    p.casts = from.casts;
    p.radius = from.radius;
    p.chunks = from.chunks;
    p.lo = Vec3{1e30f, 1e30f, 1e30f};
    p.hi = Vec3{-1e30f, -1e30f, -1e30f};
    for (const auto& chunk : p.chunks) {
        const auto box = p.reach(chunk);
        p.lo = min(p.lo, box.first);
        p.hi = max(p.hi, box.second);
        if (p.casts) log_box(box.first, box.second);
    }
    const std::uint32_t generation = ++plantSerial_ & 0x3fffffu;
    p.base = plant_range(std::uint32_t(from.plants.size()));  // before it has records of its own
    p.records.assign(from.plants.size(), GpuInstance{});
    float scale = 0.0f;
    for (std::size_t k = 0; k < from.plants.size(); ++k) {
        const GpuPlant& plant = from.plants[k];
        if (plant.mesh >= p.variants.size() || p.variants[plant.mesh] == kNone) continue;
        const std::uint32_t variant = p.variants[plant.mesh];
        const Variant& of = variants_[variant];
        GpuInstance& r = p.records[k];
        rows_of(r.m, plant.model);
        std::memcpy(r.p, r.m, sizeof(r.p));
        // (a plant is still: the kernel writes its previous matrix from m, so the first previous row carries the relief)
        r.p[0] = plant.lift.x;
        r.p[1] = plant.lift.y;
        r.p[2] = plant.lift.z;
        r.p[3] = plant.liftEnd;
        const InstanceWind wind = of.windy ? pack_instance_wind(*of.mr, plant.calm) : InstanceWind{};
        r.extra[0] = wind.a;
        r.extra[1] = wind.b;
        r.extra[3] = 1.0f;
        r.info[0] = variant * 2 + std::uint32_t(winding);
        r.info[1] = kAlive | (p.casts ? kCasts : 0);
        r.info[2] = generation;
        r.info[3] = plant.rank;
        scale = std::max(scale, length(Vec3{plant.model.m[0], plant.model.m[1], plant.model.m[2]}));
    }
    p.scale = scale;
    p.dirty = true;
    plantCount_ += std::uint32_t(p.records.size());
    find_plant_high();
    ++layoutVersion_;
    layoutDirty_ = plantsDirty_ = boxesDirty_ = true;
    unionsVersion_ = ~0ull;
}

bool GpuScene::room_for(const Plants& p) const {
    return p.needPlants <= kMaxPlants - plantCount_ && rows_ + p.needRows <= kMaxRows &&
           used_variants(true) + p.needVariants <= kMaxVariants;
}

std::uint32_t GpuScene::plant_range(std::uint32_t count) {
    Plants* held[kMaxPlantFields];
    std::size_t n = 0;
    for (const auto& p : plants_)
        if (p && p->held && !p->records.empty()) held[n++] = p.get();
    std::sort(held, held + n, [](const Plants* a, const Plants* b) { return a->base < b->base; });
    std::uint32_t at = 0;  // the first gap that holds them
    for (std::size_t i = 0; i < n && held[i]->base - at < count; ++i)
        at = held[i]->base + std::uint32_t(held[i]->records.size());
    if (at + count <= kMaxPlants) return at;
    // No gap does: every field moves down, and they are all uploaded again.
    at = 0;
    for (std::size_t i = 0; i < n; ++i) {
        held[i]->base = at;
        at += std::uint32_t(held[i]->records.size());
    }
    plantHoles_.clear();
    plantsAll_ = true;
    return at;
}

void GpuScene::find_plant_high() {
    plantHigh_ = 0;
    for (const auto& p : plants_)
        if (p && p->held) plantHigh_ = std::max(plantHigh_, p->base + std::uint32_t(p->records.size()));
}

void GpuScene::drop_plants(std::size_t field) {
    Plants& p = *plants_[field];
    if (p.held) {
        if (p.casts)
            for (const auto& chunk : p.chunks) log_box(p.reach(chunk).first, p.reach(chunk).second);
        for (const std::uint32_t v : p.variants)
            if (v != kNone && v < variants_.size() && variants_[v].field == std::int32_t(field)) drop_variant(v);
        plantCount_ -= std::uint32_t(p.records.size());
        if (!p.records.empty()) plantHoles_.emplace_back(p.base, p.base + std::uint32_t(p.records.size()));
        layoutDirty_ = plantsDirty_ = boxesDirty_ = true;
        unionsVersion_ = ~0ull;
        ++layoutVersion_;
    }
    plants_[field].reset();
    find_plant_high();
}

bool GpuScene::take(Entity e, const MeshRenderer& mr) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return false;
    if (e.index >= slotOf_.size()) return false;
    const std::uint32_t s = slotOf_[e.index];
    if (s == kNone || slots_[s].entity != e) return false;
    Slot& slot = slots_[s];
    if (!variants_[slot.variant].live) {  // an asset of it changed
        lift(s);
        return false;
    }
    if (slot.mr != &mr) ++rayStructure_;  // the components moved: the list names the old place
    slot.mr = &mr;
    slot.seen = build_;
    held_.push_back(s);
    return true;
}

void GpuScene::place(Slot& slot, const Mat4& model) {
    slot.model = model;
    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    const GpuSkinRecord* posed = slot.skin != kNone ? &skins_.records()[slot.skin] : nullptr;
    if (posed && posed->boxed)  // the box of its pose, never the rest pose's
        world_box(model, posed->lo, posed->hi, lo, hi);
    else
        for (const SubMesh& p : variants_[slot.variant].mesh[0]->parts) world_box(model, p.bmin, p.bmax, lo, hi);
    slot.lo = lo;
    slot.hi = hi;
    slot.pad = variants_[slot.variant].sway;
}

void GpuScene::check(World& world, const std::vector<Entity>& hovered, std::vector<SceneMesh>& meshes) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    const bool anyFlash = world.feel().any_flash();
    const bool drawnApart = world.any<Shells>() || world.any<Crowd>();
    const World& read = world;
    const bool probes = needs_.probeVolumes && !needs_.probeVolumes->empty();
    verdict_.assign(held_.size(), 0);
    models_.resize(held_.size());
    // Comparing a record is a few tens of nanoseconds: chunks well above the gather's keep the jobs' own cost out of sight.
    const rjobs::Split split = rjobs::split(held_.size(), kMeshGrain * 8, kParallelMeshes * 4);
    rjobs::run("render.gpu_scene", split, [&](const jobs::Chunk& c) {
        // CameraMask::draws remembers what it found, so each chunk asks copies of its own.
        const std::vector<CameraMask> masks = needs_.captureMasks;
        for (std::size_t i = c.begin; i < c.end; ++i) {
            const Slot& slot = slots_[held_[i]];
            if (!world.active_in_hierarchy(slot.entity) || world.pending_destroy(slot.entity)) {
                verdict_[i] = 3;
                continue;
            }
            if (rejudgeAll_ || std::as_const(world).info(slot.entity).streamedProxy ||
                !same_mesh_renderer(*slot.mr, *variants_[slot.variant].mr) ||
                (drawnApart && (world.get<Shells>(slot.entity) || world.get<Crowd>(slot.entity))) ||
                (needs_.lodGroups && in_lod_group(read, slot.entity)) || !captured_by_all(read, masks, slot.entity)) {
                verdict_[i] = 2;
                continue;
            }
            // Its animator went, or its palettes are of other sizes: the record was laid out for those it had.
            if (const GpuSkinDraw* skin = variants_[slot.variant].skin.get()) {
                const Animator* a = read.get<Animator>(slot.entity);
                // The same write of the palettes as the record holds fits: their sizes need no look.
                GpuSkinRecord* record = slot.skin != kNone ? &skins_.records()[slot.skin] : nullptr;
                const bool held = a && record && a->rt.poseSerial != 0 && a->rt.poseSerial == record->serial;
                // Its own slot's alone: no other chunk writes it. A morph's weights have no serial to go by.
                if (record) record->still = held && record->boxed && !record->fresh && skin->morphs.empty();
                if (!held && !skin->fits(a)) {
                    verdict_[i] = 2;
                    continue;
                }
            }
            if (anyFlash || !hovered.empty())
                for (Entity x = slot.entity; x != kNullEntity; x = world.parent(x))
                    if (world.feel().flash_of(x) || std::find(hovered.begin(), hovered.end(), x) != hovered.end()) {
                        verdict_[i] = 2;
                        break;
                    }
            if (verdict_[i]) continue;
            Mat4& model = models_[i];
            model = world.drawn_matrix(slot.entity);
            const Color t = slot.mr->tint;
            const bool moved = std::memcmp(model.m, slot.model.m, sizeof(slot.model.m)) != 0;
            // Where it went it may read other light: baked probes are read at the mesh (by the scene build), and other
            // reflection probes are another variant.
            if ((moved || repick_) && !slot.mr->unlit) {
                const Variant& v = variants_[slot.variant];
                const MeshAsset& mesh = *v.mesh[0];
                const std::uint32_t pick =
                    probes
                        ? pick_probes(*needs_.probeVolumes, model.transform_point((mesh.bmin + mesh.bmax) * 0.5f)).key()
                        : 0u;
                if ((moved && needs_.bakedProbes && slot.mr->receiveGI) || pick != v.refl.key()) {
                    verdict_[i] = 2;
                    continue;
                }
            }
            if (moved || pack_instance_tint(to_scene(Color{t.r, t.g, t.b, 1.0f}, linear_)) != slot.tint)
                verdict_[i] = 1;
        }
    });
    for (std::size_t i = 0; i < held_.size(); ++i) {
        if (!verdict_[i]) continue;
        const std::uint32_t s = held_[i];
        Slot& slot = slots_[s];
        if (verdict_[i] == 3) {
            release(s);
            continue;
        }
        if (verdict_[i] == 2) {
            SceneMesh& sm = meshes.emplace_back();
            sm.mr = slot.mr;
            sm.entity = slot.entity;
            sm.streamProxy = std::as_const(world).info(slot.entity).streamedProxy;
            lift(s);
            continue;
        }
        const Color t = slot.mr->tint;
        slot.tint = pack_instance_tint(to_scene(Color{t.r, t.g, t.b, 1.0f}, linear_));
        const Mat4& model = models_[i];
        if (std::memcmp(model.m, slot.model.m, sizeof(slot.model.m)) != 0) {
            const bool mirrored = mirrors(model);
            if (mirrored != slot.mirrored) {
                Variant& v = variants_[slot.variant];
                --v.users[slot.mirrored ? 1 : 0];
                ++v.users[mirrored ? 1 : 0];
                slot.mirrored = mirrored;
                layoutDirty_ = true;
            }
            if (slot.casts) log_shadow(slot);
            place(slot, model);
            if (slot.casts) log_shadow(slot);
            // A teleport is no motion: where it was is nothing to blur from.
            if (const std::uint32_t jumps = teleports_of(world, slot.entity); jumps != slot.teleports) {
                slot.teleports = jumps;
                slot.committed = slot.prev = model;
            }
            if (!slot.changed) {
                slot.changed = true;
                changed_.push_back(s);
            }
            boxesDirty_ = true;
        }
        touch(s);
    }
}

void GpuScene::drop_skin(Slot& slot) {
    if (slot.skin == kNone) return;
    skins_.remove(slot.skin);
    slot.skin = kNone;
    skinBoxesDirty_ = true;
}

void GpuScene::update_skins(World& world) {
    if (!skins_.live()) return;
    skins_.reserve();
    std::vector<GpuSkinRecord>& records = skins_.records();
    const World& read = world;
    const rjobs::Split split = rjobs::split(records.size(), kMeshGrain, kParallelMeshes);
    rjobs::run("render.gpu_skin", split, [&](const jobs::Chunk& c) {
        GpuSkinScratch scratch;
        for (std::size_t i = c.begin; i < c.end; ++i) {
            GpuSkinRecord& r = records[i];
            if (r.slot == GpuSkinRecord::kNone) continue;
            if (r.still) {  // found by check(): a character that stands still costs nothing here
                r.still = false;
                continue;
            }
            const Slot& slot = slots_[r.slot];
            const Variant& v = variants_[slot.variant];
            skins_.pack(r, *v.skin, v.mesh, v.levels, v.skin->jointed ? read.get<Animator>(slot.entity) : nullptr,
                        v.skin->morphs.empty() ? nullptr : read.get<MorphWeights>(slot.entity), scratch);
        }
    });
    for (GpuSkinRecord& r : records) {
        if (r.slot == GpuSkinRecord::kNone || !r.changed) continue;
        r.changed = false;
        skins_.mark(r);
        Slot& slot = slots_[r.slot];
        const Vec3 lo = slot.lo, hi = slot.hi;
        place(slot, slot.model);
        // Its shadow is another one: where it was and where it is, in one box (one entry for each animated caster).
        const Vec3 pad{slot.pad, slot.pad, slot.pad};
        if (slot.casts) log_box(min(lo, slot.lo) - pad, max(hi, slot.hi) + pad);
        skinBoxesDirty_ = boxesDirty_ = true;
    }
}

bool GpuScene::paged(const TextureAsset* texture) {
    if (!texture) return false;
    const auto [it, added] = paged_.try_emplace(texture, false);
    if (added) it->second = assets_->virtual_textures().claims(texture->path);
    return it->second;
}

GpuStay GpuScene::stays(const World& world, const SceneMesh& sm) {
    if (!sm.mesh) return GpuStay::Generated;
    if (sm.blended) return GpuStay::Blended;
    if (sm.flash.a > 0.0f) return GpuStay::Flash;
    if (sm.geo || sm.geoAnim || ((sm.anim || sm.morph) && !skins_.on())) return GpuStay::Animated;
    if (sm.billboard || sm.canvasMesh || sm.canvasTex) return GpuStay::Sprite;
    if (sm.voxelDist) return GpuStay::Voxel;
    if (sm.lm.mesh) return GpuStay::Lightmap;
    if (sm.probe || sm.noVolumeLight) return GpuStay::BakedLight;
    if (sm.liveTextures || !sm.targets.empty()) return GpuStay::LiveTexture;
    if (sm.chainCount != 0 || sm.hlodGroup != 0 || sm.hlodProxy || (needs_.lodGroups && in_lod_group(world, sm.entity)))
        return GpuStay::LodGroup;
    if (sm.streamProxy) return GpuStay::Streaming;
    if (!captured_by_all(world, needs_.captureMasks, sm.entity)) return GpuStay::CaptureTags;
    const MeshRenderer& mr = *sm.mr;
    if (mr.materials.is_object() && !mr.materials.empty()) return GpuStay::PerPart;
    if (mr.instances > 0 || (!mr.impostor.empty() && mr.impostorDistance > 0.0f)) return GpuStay::Instances;
    if ((sm.hasLods && mr.lodCrossFade > 0.0f) || (mr.lods.is_array() && mr.lods.size() >= std::size_t(kLevels)))
        return GpuStay::Lods;
    if (subsurface_of(mr)[0] > 0.0f) return GpuStay::Subsurface;
    if (mr.inGroundTexture || mr.groundBlend > 0.0f) return GpuStay::Ground;
    if (!named_mesh_ok(mr.mesh)) return GpuStay::Generated;
    if (Assets::is_compute_id(mr.texture) || Assets::is_compute_id(mr.normalMap)) return GpuStay::LiveTexture;
    if (const MaterialAsset* m = sm.material) {
        // A shadow program of its own means vertex() or alphaMode "clip": the vertices may leave the mesh's box.
        if (!m->ok || m->full || !m->buffers.empty() || m->instanceVec4 != 0 || m->uv1 || m->color1 ||
            m->programs[kProgShadow].shader.id)
            return GpuStay::Material;
    } else if (!mr.material.empty()) {
        return GpuStay::Material;
    }
    if (sm.noCull) return GpuStay::Material;
    // A virtual texture is drawn from its pages, which only the CPU path's draws are bound to.
    for (const std::string* path : {&mr.texture, &mr.normalMap})
        if (!path->empty() && assets_->virtual_textures().claims(*path)) return GpuStay::VirtualTexture;
    if (assets_->virtual_textures().any())
        for (const SubMesh& part : sm.mesh->parts)
            for (const TextureAsset* map :
                 {part.texture, part.normalTex, part.mrTex, part.occlusionTex, part.emissiveTex})
                if (paged(map)) return GpuStay::VirtualTexture;
    bool skinned = false;
    if (skins_.on() && deformable(*sm.mesh, skinned)) {
        // A skinned model with no pose is drawn at rest, by the CPU path. A record's row holds where its palettes are
        // and has no place for the values of the wind.
        if (skinned && !sm.anim) return GpuStay::VertexData;
        if (sm.mesh->hasWind) return GpuStay::Animated;
        if (sm.material && sm.material->programs[kProgShadowSkin].shader.id) return GpuStay::Material;
    }
    return mesh_ok(*sm.mesh, assets_->accel_input(), skins_.on()) ? GpuStay::None : GpuStay::VertexData;
}

std::uint32_t GpuScene::variant_for(const SceneMesh& sm) {
    const MeshRenderer& mr = *sm.mr;
    const std::hash<std::string> text;
    std::size_t h = mix(mix(mix(text(mr.mesh), text(mr.material)), text(mr.texture)), text(mr.normalMap));
    for (const float c : {mr.color.r, mr.color.g, mr.color.b, mr.color.a, mr.metallic, mr.roughness})
        h = mix(h, std::hash<float>{}(c));
    h = mix(mix(mix(h, sm.paramsHash), sm.colorsHash), sm.refl.key());
    if (sm.anim)  // the records of one variant have palettes of the same sizes
        for (const std::vector<Mat4>& palette : sm.anim->skinPalettes) h = mix(h, palette.size() + 1);
    const auto [a, b] = variantByHash_.equal_range(h);
    for (auto it = a; it != b; ++it) {
        const Variant& v = variants_[it->second];
        if (v.live && v.mesh[0] == sm.mesh && v.tex == sm.tex && v.normalTex == sm.normalTex &&
            v.material == sm.material && v.refl.key() == sm.refl.key() && same_mesh_renderer(mr, *v.mr) &&
            (!v.skin || (v.skin->maxActive == skins_.max_active() && v.skin->fits(sm.anim))))
            return it->second;
    }
    Variant v;
    v.levels = sm.hasLods && mr.lods.is_array() ? std::uint32_t(mr.lods.size()) + 1 : 1;
    v.mesh[0] = sm.mesh;
    v.meshName[0] = assets_->mesh_name(mr);  // revalidated by name: the displaced mesh takes the flat one's place
    const bool bySize = mr.lodMode == LodMode::ScreenSize;
    for (std::uint32_t k = 1; k < v.levels; ++k) {
        const std::string& name = lod_level_mesh(mr, int(k));
        if (!named_mesh_ok(name)) return kNone;
        // A level that draws the renderer's own mesh goes by the first level's name (the displaced surface's, if any).
        v.meshName[k] = name == mr.mesh ? v.meshName[0] : name;
        v.mesh[k] = name == mr.mesh ? sm.mesh : assets_->mesh(name);
        if (!mesh_ok(*v.mesh[k], assets_->accel_input(), skins_.on()) || mesh_is_blended(mr, *v.mesh[k], sm.material))
            return kNone;
        // An entry with no mesh or no threshold is never picked (lod_level_of).
        v.threshold[k] = bySize ? -1.0f : 3.0e38f;
        const Json& entry = mr.lods[std::size_t(k) - 1];
        if (!entry.is_object()) continue;
        const auto named = entry.find("mesh");
        const auto at = entry.find(bySize ? "screenSize" : "distance");
        if (named != entry.end() && named->is_string() && !named->get_ref<const std::string&>().empty() &&
            at != entry.end() && at->is_number())
            v.threshold[k] = at->get<float>();
    }
    for (std::uint32_t k = 0; k < v.levels; ++k) v.version[k] = v.mesh[k]->geometryVersion;
    bool skinned = false, posed = false, wind = false;
    for (std::uint32_t k = 0; k < v.levels; ++k) {
        posed = deformable(*v.mesh[k], skinned) || posed;
        wind = wind || v.mesh[k]->hasWind;
    }
    if (posed) {
        if (wind || (skinned && !sm.anim)) return kNone;  // as stays() says of the first level
        v.skin = std::make_unique<GpuSkinDraw>();
        if (!gpu_skin_layout(*v.skin, v.mesh, v.levels, sm.anim, skins_.max_active())) return kNone;
    }
    const std::uint32_t index = free_variant(false);
    if (index == kNone) return kNone;
    v.clusterCapable = !sm.material && mr.material.empty() && (!v.skin || v.skin->morphs.empty());
    for (std::uint32_t k = 0; k < v.levels; ++k) v.windy = v.windy || v.mesh[k]->hasWind;
    v.live = true;
    v.serial = ++variantSerial_;
    v.hash = h;
    v.mr = std::make_unique<MeshRenderer>(mr);
    v.tex = sm.tex;
    v.normalTex = sm.normalTex;
    v.material = sm.material;
    v.materialGeneration = sm.material ? sm.material->generation : 0;
    v.paramsHash = sm.paramsHash;
    v.colorsHash = sm.colorsHash;
    v.refl = sm.refl;
    v.probeKey = sm.probeKey;
    set_sway(v);
    if (index == variants_.size())
        variants_.push_back(std::move(v));
    else
        variants_[index] = std::move(v);
    variantByHash_.emplace(h, index);
    // A reused index can leave the buckets' shape as it was: the tables and the arguments are of another mesh all the same.
    ++layoutVersion_;
    return index;
}

void GpuScene::adopt(World& world, std::vector<SceneMesh>& meshes) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    limits_ = world.import_limits();
    // What nobody took this build (destroyed, hidden, its MeshRenderer removed) leaves first, so its slot can be used again.
    if (held_.size() != live_ || live_ != 0)
        for (std::uint32_t s = 0; s < slots_.size(); ++s)
            if (!slots_[s].entity.is_null() && slots_[s].seen != build_) release(s);
    const bool drawnApart = world.any<Shells>() || world.any<Crowd>();
    bool adopted = false;
    const auto stay = [this](GpuStay why) { ++stayed_[std::size_t(why)]; };
    for (SceneMesh& sm : meshes) {
        // Only an entity's own MeshRenderer: take() finds the record again by it.
        if (std::as_const(world).get<MeshRenderer>(sm.entity) != sm.mr) {
            stay(GpuStay::Generated);
            continue;
        }
        // The record it had when this build began, judged again: it keeps its history whatever changes.
        std::uint32_t s = kNone;
        if (sm.entity.index < slotOf_.size())
            if (const std::uint32_t had = slotOf_[sm.entity.index];
                had != kNone && slots_[had].entity == sm.entity && slots_[had].lifted)
                s = had;
        const bool kept = s != kNone;
        GpuStay why = stays(world, sm);
        if (why == GpuStay::None && drawnApart && (world.get<Shells>(sm.entity) || world.get<Crowd>(sm.entity)))
            why = GpuStay::ShellsOrCrowd;
        std::uint32_t variant = kNone;
        if (why == GpuStay::None) {
            // Cheap bound of the rows of a view: a bucket holds up to twice its records, one bucket a level.
            const std::uint64_t levels = sm.hasLods && sm.mr->lods.is_array() ? sm.mr->lods.size() + 1 : 1;
            const std::uint64_t with = std::uint64_t(live_) + (kept ? 0 : 1);
            std::uint32_t* old = kept ? &variants_[slots_[s].variant].users[slots_[s].mirrored ? 1 : 0] : nullptr;
            if (old) --*old;  // its own variant is one to reuse when this was its last record
            if (with <= kMaxSlots && with * 2 * levels + 4096 <= kMaxRows) variant = variant_for(sm);
            if (variant == kNone) {
                why = GpuStay::Full;  // or a level it names cannot be drawn
                if (kept) ++variants_[slots_[s].variant].users[slots_[s].mirrored ? 1 : 0];
            }
        }
        // Its palettes and morph headers: the ones it had when it is still the same content.
        std::uint32_t skin = kNone;
        if (why == GpuStay::None && variants_[variant].skin) {
            if (kept && slots_[s].variantSerial == variants_[variant].serial) skin = slots_[s].skin;
            if (skin == kNone) skin = skins_.add(0, *variants_[variant].skin);
            if (skin == kNone) {
                why = GpuStay::Full;
                if (kept) ++variants_[slots_[s].variant].users[slots_[s].mirrored ? 1 : 0];
                if (!variants_[variant].users[0] && !variants_[variant].users[1]) drop_variant(variant);
            }
        }
        if (why != GpuStay::None) {
            stay(why);
            if (kept) {
                left_.push_back({sm.entity, slots_[s].prev, slots_[s].committed, postSerial_, slots_[s].teleports});
                release(s);
            }
            continue;
        }
        const bool mirrored = mirrors(sm.model);
        if (kept) {
            Slot& slot = slots_[s];
            if (variant != slot.variant || mirrored != slot.mirrored) layoutDirty_ = true;
            if (std::memcmp(sm.model.m, slot.model.m, sizeof(sm.model.m)) != 0 && !slot.changed) {
                slot.changed = true;
                changed_.push_back(s);
            }
        } else {
            if (!free_.empty()) {
                s = free_.back();
                free_.pop_back();
            } else {
                s = std::uint32_t(slots_.size());
                slots_.emplace_back();
            }
            Slot& slot = slots_[s];
            const bool wasDirty = slot.dirty, wasChanged = slot.changed;
            const std::uint32_t generation = slot.generation + 1;
            const bool wasCounted = slot.swayCounted, wasQueued = slot.swayQueued;
            const std::uint64_t cell = slot.swayCell;
            slot = {};
            slot.swayCounted = wasCounted;
            slot.swayQueued = wasQueued;
            slot.swayCell = cell;
            slot.dirty = wasDirty;
            slot.changed = wasChanged;
            slot.generation = generation;
            slot.entity = sm.entity;
            slot.committed = slot.prev = sm.model;
            slot.teleports = teleports_of(world, sm.entity);
            if (sm.entity.index >= slotOf_.size()) slotOf_.resize(std::size_t(sm.entity.index) + 1, kNone);
            slotOf_[sm.entity.index] = s;
            ++live_;
            joined_.push_back(sm.entity);
            layoutDirty_ = boxesDirty_ = true;
        }
        Slot& slot = slots_[s];
        const Vec3 lo = slot.lo, hi = slot.hi;
        const float pad = slot.pad;
        const bool cast = slot.casts, received = slot.receives;
        // Another mesh or material, another place, another winding: its shadow is another one.
        const bool reshaped = !kept || slot.variantSerial != variants_[variant].serial || slot.mirrored != mirrored ||
                              std::memcmp(sm.model.m, slot.model.m, sizeof(sm.model.m)) != 0;
        slot.variantSerial = variants_[variant].serial;
        slot.variant = variant;
        if (slot.skin != skin) {
            drop_skin(slot);
            slot.skin = skin;
            skinBoxesDirty_ = true;
        }
        if (skin != kNone) skins_.records()[skin].slot = s;
        slot.seen = build_;
        slot.lifted = false;
        slot.mr = sm.mr;
        slot.mirrored = mirrored;
        slot.casts = sm.mr->castShadows;
        slot.receives = sm.mr->receiveShadows;
        const Color t = sm.mr->tint;
        slot.tint = pack_instance_tint(to_scene(Color{t.r, t.g, t.b, 1.0f}, linear_));
        place(slot, sm.model);
        if (const std::uint32_t jumps = teleports_of(world, sm.entity); jumps != slot.teleports) {  // as above
            slot.teleports = jumps;
            slot.committed = slot.prev = sm.model;
        }
        // The boxes of the casters and the receivers are kept: a mesh, a matrix or a shadow switch changes them.
        if (std::memcmp(&lo, &slot.lo, sizeof(lo)) != 0 || std::memcmp(&hi, &slot.hi, sizeof(hi)) != 0 ||
            cast != slot.casts || received != slot.receives)
            boxesDirty_ = true;
        if (reshaped || cast != slot.casts) {
            if (cast) log_box(lo - Vec3{pad, pad, pad}, hi + Vec3{pad, pad, pad});  // false for a new record
            if (slot.casts) log_shadow(slot);
        }
        ++variants_[variant].users[mirrored ? 1 : 0];
        touch(s);
        ++rayStructure_;
        sm.mr = nullptr;  // taken
        adopted = true;
    }
    // A record whose entity gave no SceneMesh (hidden), and a variant that lost its last record to another.
    for (const std::uint32_t s : lifted_)
        if (!slots_[s].entity.is_null() && slots_[s].lifted) release(s);
    if (!lifted_.empty())
        for (std::uint32_t i = 0; i < variants_.size(); ++i)
            if (variants_[i].mr && !variants_[i].users[0] && !variants_[i].users[1]) drop_variant(i);
    if (adopted) std::erase_if(meshes, [](const SceneMesh& sm) { return sm.mr == nullptr; });
    update_skins(world);
    if (layoutDirty_) layout();
    if (clustersOn_) {
        // The models some instance of this build draws: what nobody draws for a while leaves the store.
        std::vector<std::string_view> used;
        for (const Variant& v : variants_)
            if (v.live && v.clusterCapable && v.users[0] + v.users[1] > 0) used.push_back(v.mesh[0]->key);
        buffers_->clusters.sweep(*buffers_->owner, used);
    }
}

void GpuScene::layout() {
    layoutDirty_ = false;
    std::vector<Bucket> next(variants_.size() * 8);
    std::uint32_t rows = 0, args = 0;
    for (std::size_t i = 0; i < variants_.size(); ++i) {
        const Variant& v = variants_[i];
        for (std::size_t m = 0; m < 2; ++m) {
            if (!v.users[m]) continue;
            for (std::uint32_t k = 0; k < v.levels; ++k) {
                Bucket& b = next[i * 8 + m * 4 + k];
                // Foliage fields are large and do not grow one by one: no power of two.
                b.capacity = v.field < 0 ? std::bit_ceil(std::max(v.users[m], 4u)) : (v.users[m] + 255u) & ~255u;
                b.firstRow = rows;
                b.firstArg = args;
                b.parts = std::uint32_t(v.mesh[k]->parts.size());
                b.groups = v.field < 0 ? 1 : 1 + std::uint32_t(kFadeSteps);
                rows += b.capacity;
                args += b.parts * b.groups;
            }
        }
    }
    const bool same = next.size() == buckets_.size() && rows == rows_ && args == argRows_ &&
                      std::equal(next.begin(), next.end(), buckets_.begin(), [](const Bucket& a, const Bucket& b) {
                          return a.firstRow == b.firstRow && a.firstArg == b.firstArg && a.parts == b.parts &&
                                 a.capacity == b.capacity && a.groups == b.groups;
                      });
    if (same) return;
    buckets_ = std::move(next);
    rows_ = rows;
    argRows_ = args;
    ++layoutVersion_;
}

void GpuScene::step_history(std::uint64_t postSerial) {
    if (postSerial == postSerial_) return;
    postSerial_ = postSerial;
    std::vector<std::uint32_t> moving;
    for (const std::uint32_t s : changed_) {
        Slot& slot = slots_[s];
        slot.changed = false;
        if (slot.entity.is_null()) continue;
        if (std::memcmp(slot.model.m, slot.committed.m, sizeof(slot.model.m)) == 0) continue;
        slot.prev = slot.committed;
        slot.committed = slot.model;
        slot.movedAt = postSerial;
        moving.push_back(s);
        touch(s);
    }
    changed_.clear();
    for (const std::uint32_t s : moved_) {  // moved in the step before and not since: at rest now
        Slot& slot = slots_[s];
        if (slot.entity.is_null() || slot.movedAt == postSerial) continue;
        slot.prev = slot.committed;
        touch(s);
    }
    moved_ = std::move(moving);
}

// Whether this backend can cull and draw clusters; a warning says why not.
bool GpuScene::clusters_able(Gpu& gpu) {
    const gpu::Device& device = gpu.device();
    const int bindings = device.limits().maxStorageBufferBindingsPerStage;
    const int needed = cluster_storage_bindings(feature_backend_of(device.backend()));
    if (bindings < needed) {
        FA_WARN("render",
                "render.meshClusters: this GPU driver binds {} storage buffers in a shader stage and the clusters need "
                "{}, so every mesh is drawn whole",
                bindings, needed);
        return false;
    }
    if (ClusterPasses::prepare(gpu, buffers_->clusterShaders) && gpu.cluster_program(ClusterProgram::Main, false) &&
        gpu.cluster_program(ClusterProgram::Shadow, false) && gpu.cluster_program(ClusterProgram::Prepass, false))
        return true;
    FA_WARN("render",
            "render.meshClusters: this graphics backend cannot cull or draw clusters (see the log lines above), so "
            "every mesh is drawn whole");
    return false;
}

// Gives every variant the clusters of its mesh that are on the GPU now.
void GpuScene::refresh_clusters(Gpu& gpu) {
    Gpu_& g = *buffers_;
    bool on = clustersOn_ && !clustersFailed_, asked = false;
    clustered_ = false;
    for (Variant& v : variants_) {
        if (!v.live || !v.clusterCapable) continue;
        // Asked before any model is read: a backend that cannot draw them spends nothing on them.
        if (on && !asked) {
            asked = true;
            if (!clusters_able(gpu)) {
                clustersFailed_ = true;
                on = false;
            }
        }
        std::shared_ptr<const ClusterModel> model = on ? g.clusters.find(gpu, *v.mesh[0], limits_) : nullptr;
        // The clusters of a skinned model are drawn by the records that hold palettes for its joints, and only so.
        std::size_t joints = 0;
        if (v.skin)
            for (const std::vector<Mat4>& skin : v.skin->shape.skinPalettes) joints += skin.size();
        if (model && model->joints != joints) model = nullptr;
        // Their programs are made as soon as there is such a model, not at the first frame that moves it.
        if (model && model->joints != 0 &&
            !(gpu.cluster_program(ClusterProgram::Main, true) && gpu.cluster_program(ClusterProgram::Shadow, true) &&
              gpu.cluster_program(ClusterProgram::Prepass, true)))
            model = nullptr;
        if (model != v.clusters) {
            ++rayStructure_;  // clusters pick no level of `lods`
            v.clusters = model;
            v.clusterParts.clear();
            v.twoSided = 0;
            if (model) {
                std::uint32_t taken = 0;
                for (const SubMesh& part : v.mesh[0]->parts) {
                    int of = -1;
                    for (std::size_t k = 0; k < model->parts.size(); ++k)
                        if (model->parts[k].material == part.gltfMaterial && !(taken & (1u << k))) {
                            of = int(k);
                            taken |= 1u << k;
                            if (part.doubleSided) v.twoSided |= 1u << k;
                            break;
                        }
                    v.clusterParts.push_back(of);
                }
            }
            ++layoutVersion_;
        }
        clustered_ = clustered_ || v.clusters != nullptr;
    }
}

// The cuts of this frame's lists: one for each clustered bucket and each view that draws it.
bool GpuScene::plan_cuts(Gpu& gpu, Job& job, const std::vector<GpuCullView>& views, const GpuCullCamera& camera,
                         std::uint64_t frameSerial) {
    job.cuts.clear();
    job.firstCuts = 0;
    if (!clustered_) return true;
    const auto length = [](const Mat4& m, int row) {
        return std::sqrt(m.m[row] * m.m[row] + m.m[4 + row] * m.m[4 + row] + m.m[8 + row] * m.m[8 + row]);
    };
    ClusterCutCamera& cut = job.cutCamera;
    if (!job.pages) {  // a page job has its camera's
        cut.eye = camera.position;
        cut.perspective = camera.perspective;
        cut.depthZeroToOne = camera.depthZeroToOne;
        cut.pixelsPerUnit = length(views[0].viewProj, 1) * camera.viewHeight * 0.5f;
        cut.nearDistance = std::max(camera.nearPlane, 1.0e-4f);
        cut.pixelError = pixelError_;
    }
    const std::uint32_t culled = std::uint32_t(views.size());
    const auto add = [&](std::uint32_t view) {
        const GpuCullView& of = views[view < culled ? view : 0];
        const bool shadow = job.pages || (view > 0 && view < culled);
        const bool late = job.occlusion && view == late_view(job);
        for (std::size_t i = 0; i < buckets_.size(); ++i) {
            const Bucket& b = buckets_[i];
            const Variant& v = variants_[i / 8];
            if (!b.parts || i % 4 != 0 || !v.clusters || (shadow && !v.mr->castShadows)) continue;
            ClusterCut c;
            c.model = v.clusters.get();
            c.bucket = std::uint32_t(i);
            c.view = view;
            c.instances = b.capacity;
            c.rowBase = view * rows_ + b.firstRow;
            c.prevBase = (late ? rows_ : 0u) + b.firstRow;
            c.countWord = (view * argRows_ + b.firstArg) * 5 + 1;
            c.twoSided = v.twoSided;
            c.sway = v.sway;
            c.viewProj = of.viewProj;
            c.shadow = shadow;
            // The lists the depth prepass draws: the camera's, and with a pyramid the late half's too.
            c.indices = i < camera.indices.size() && camera.indices[i] && !shadow && (view == 0 || late);
            c.occlude = job.occlusion && !shadow && view != 0;
            c.pixelsPerUnit = cut.pixelsPerUnit;
            c.eye = {camera.position.x, camera.position.y, camera.position.z, camera.perspective ? 1.0f : 0.0f};
            if (shadow) {
                const Mat4& m = of.viewProj;
                const bool perspective = std::abs(m.m[3]) + std::abs(m.m[7]) + std::abs(m.m[11]) > 1.0e-6f;
                c.sphere = {of.sphere.x, of.sphere.y, of.sphere.z, of.sphere.w};
                c.eye = {of.sphere.x, of.sphere.y, of.sphere.z, perspective && of.sphere.w >= 0 ? 1.0f : 0.0f};
                c.pixelsPerUnit = length(m, 0) * of.texels * 0.5f;
            }
            job.cuts.push_back(c);
        }
    };
    add(0);
    for (std::uint32_t view = 1; view < culled; ++view) add(view);
    job.firstCuts = job.cuts.size();
    if (job.occlusion) {
        add(late_view(job));
        add(main_view(job));
    }
    return lay_out_cuts(gpu, job, frameSerial);
}

bool GpuScene::lay_out_cuts(Gpu& gpu, Job& job, std::uint64_t frameSerial) {
    Gpu_& g = *buffers_;
    if (job.cuts.empty()) return true;
    if (listCap_) job.passes.set_list_cap(listCap_);
    if (indexCap_) job.passes.set_index_cap(indexCap_);
    const ClusterCopy copy = [&](const void* data, std::size_t bytes, gpu::Buffer dst,
                                 std::span<const ClusterSegment> pieces) {
        return g.copy(gpu, frameSerial, data, bytes, dst, pieces);
    };
    return job.passes.lay_out(gpu, job.cuts, copy);
}

void GpuScene::read_cuts(Gpu& gpu, Job& job, std::uint32_t mainView) {
    // FNV-1a of everything the wants depend on: the instances, what is resident, the views and the camera of the cuts.
    std::uint64_t stamp = 0xcbf29ce484222325ull;
    const auto mix = [&stamp](const auto& value) {
        std::array<unsigned char, sizeof(value)> bytes{};
        std::memcpy(bytes.data(), &value, sizeof(value));
        for (const unsigned char b : bytes) stamp = (stamp ^ b) * 0x100000001b3ull;
    };
    mix(buffers_->clusters.changes());
    mix(contentVersion_);
    mix(layoutVersion_);
    mix(job.cutCamera.pixelError);
    mix(job.cutCamera.nearDistance);
    for (const ClusterCut& cut : job.cuts) {
        mix(cut.model->serial);
        mix(cut.bucket);
        mix(cut.view);
        mix(cut.instances);
        mix(cut.viewProj);
        mix(cut.eye);
        mix(cut.sphere);
        mix(cut.pixelsPerUnit);
        mix(cut.sway);
        mix(cut.occlude);
    }
    if (stamp != job.passes.stamp() && !job.passes.restless()) buffers_->clusters.stir();
    job.passes.read_back(gpu, job.cuts, mainView, cluster_wants(), stamp, canReadClusters_);
}

void GpuScene::run_cuts(Gpu& gpu, Job& job, std::size_t first, std::size_t end) {
    ClusterPasses::Input in;
    in.rows = job.rows.view;
    in.counts = job.args.view;
    in.palette = skins_.view();
    in.pyramid = job.pyramid.view;
    in.pyramidSize[0] = (job.depthW + 1) / 2;
    in.pyramidSize[1] = (job.depthH + 1) / 2;
    in.pyramidSize[2] = job.levels;
    in.depthSize[0] = float(job.depthW);
    in.depthSize[1] = float(job.depthH);
    job.passes.run(gpu, buffers_->clusterShaders, job.cuts, first, std::min(end, job.cuts.size()), job.cutCamera, in);
}

bool GpuScene::prepare(Gpu& gpu) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return false;
    Gpu_& g = *buffers_;
    g.device = &gpu.device();
    gpu::Device& device = *g.device;
    if (!g.shaderTried) {
        g.shaderTried = true;
        g.shader =
            make_shader(device, gpu::generated_shader_desc(device, gpu_cull_gpu_cull_shader_desc), "gpu_cull_gpu_cull");
        g.pyramidShader = make_shader(device, gpu::generated_shader_desc(device, gpu_cull_gpu_pyramid_shader_desc),
                                      "gpu_cull_gpu_pyramid");
    }
    for (const gpu::Shader shader : {g.shader, g.pyramidShader})
        if (!shader.id || device.state(shader) != gpu::ResourceState::Valid || !gpu.compute_pipeline(shader).id)
            return false;
    return !g.failed;
}

void GpuScene::give_up() {
    if (!buffers_->failed)
        FA_WARN("render",
                "render.gpuDriven: a buffer of the GPU scene could not be made (out of GPU memory, or larger than the "
                "device allows), so from the next frame the CPU draws the static meshes, until the game is started "
                "again. If it happens every time, turn render.gpuDriven off in factoria.json");
    buffers_->failed = true;
}

bool GpuScene::upload(Gpu& gpu, std::uint64_t frameSerial) {
    Gpu_& g = *buffers_;
    gpu::Device& device = *g.device;
    gpu::BufferUsage usage{};
    usage.storageBuffer = true;
    usage.copyDst = true;
    bool failed = false;
    // Past the entities' slots, rounded up so that they can grow, the records of the Foliage fields.
    if (plantCount_ && (slots_.size() > plantAt_ || !plantAt_)) {
        plantAt_ = std::uint32_t(std::bit_ceil(std::max<std::size_t>(slots_.size(), 64)));
        plantsAll_ = plantsDirty_ = true;
    }
    const std::size_t records = plantCount_ ? std::size_t(plantAt_) + plantHigh_ : slots_.size();
    if (g.instances.fit(device, std::max<std::size_t>(records, 1) * sizeof(GpuInstance), usage, "gpu-scene-instances",
                        failed))
        g.all = true;
    if (failed) return false;
    plantsAll_ = plantsAll_ || g.all;
    if (plantCount_ && (plantsAll_ || plantsDirty_)) {
        ++contentVersion_;
        const auto zero = [&](std::size_t from, std::size_t to) {  // records, from the buffer's first
            if (from >= to) return true;
            g.scratch.assign(to - from, GpuInstance{});
            return g.copy(gpu, frameSerial, g.scratch.data(), g.scratch.size() * sizeof(GpuInstance),
                          g.instances.buffer, from * sizeof(GpuInstance));
        };
        // What no field covers of [a, b) is zeroed: a record there is not alive.
        std::pair<std::uint32_t, std::uint32_t> held[kMaxPlantFields];
        std::size_t n = 0;
        for (const auto& p : plants_)
            if (p && p->held && !p->records.empty()) held[n++] = {p->base, p->base + std::uint32_t(p->records.size())};
        std::sort(held, held + n);
        const auto zero_gaps = [&](std::uint32_t a, std::uint32_t b) {
            b = std::min(b, plantHigh_);
            for (std::size_t i = 0; i < n && held[i].first < b; ++i) {
                if (held[i].first > a && !zero(std::size_t(plantAt_) + a, std::size_t(plantAt_) + held[i].first))
                    return false;
                a = std::max(a, held[i].second);
            }
            return a >= b || zero(std::size_t(plantAt_) + a, std::size_t(plantAt_) + b);
        };
        if (plantsAll_) {
            // Zeros from the last slot on, which may hold what a field had before.
            if (!zero(slots_.size(), plantAt_) || !zero_gaps(0, plantHigh_)) return false;
        } else {
            for (const auto& [a, b] : plantHoles_)
                if (!zero_gaps(a, b)) return false;
        }
        for (auto& p : plants_) {
            if (!p || p->records.empty() || !(plantsAll_ || p->dirty)) continue;
            if (!g.copy(gpu, frameSerial, p->records.data(), p->records.size() * sizeof(GpuInstance),
                        g.instances.buffer, (std::size_t(plantAt_) + p->base) * sizeof(GpuInstance)))
                return false;
            plantsSent_ += p->records.size();
            p->dirty = false;
        }
        plantHoles_.clear();
        plantsAll_ = plantsDirty_ = false;
    }

    const auto record = [&](std::uint32_t s) {
        const Slot& slot = slots_[s];
        GpuInstance r{};
        if (slot.entity.is_null()) return r;
        rows_of(r.m, slot.model);
        rows_of(r.p, slot.prev);
        // As set_instance_extra writes the 4th row of a mesh with no palette, or of a plant in the wind.
        const Variant& of = variants_[slot.variant];
        const InstanceWind wind = of.windy ? pack_instance_wind(*of.mr) : InstanceWind{};
        r.extra[0] = wind.a;
        r.extra[1] = wind.b;
        r.extra[2] = float(kInstTintWhite - (slot.tint & kInstTintWhite));
        r.extra[3] = 1.0f;
        r.info[0] = slot.variant * 2 + (slot.mirrored ? 1 : 0);
        r.info[1] = kAlive | (slot.casts ? kCasts : 0);
        r.info[2] = slot.generation & 0xffffffu;
        if (slot.skin != kNone) {  // where its palettes are, now and the frame before, and which box is its own
            r.extra[0] = r.extra[1] = float(skins_.records()[slot.skin].first);
            r.info[3] = slot.skin;
        }
        return r;
    };
    if (g.all || !dirty_.empty()) {
        ++contentVersion_;
        const std::uint32_t count = std::uint32_t(slots_.size());
        bool ok = true;
        if (g.all || dirty_.size() * 2 > count) {
            g.scratch.resize(count);
            for (std::uint32_t i = 0; i < count; ++i) g.scratch[i] = record(i);
            if (count)
                ok = g.copy(gpu, frameSerial, g.scratch.data(), count * sizeof(GpuInstance), g.instances.buffer, 0);
        } else {
            // Packed one after another, one copy for each run of neighbouring slots.
            std::sort(dirty_.begin(), dirty_.end());
            g.scratch.resize(dirty_.size());
            g.segments.clear();
            for (std::size_t i = 0; i < dirty_.size(); ++i) {
                g.scratch[i] = record(dirty_[i]);
                if (i && dirty_[i] == dirty_[i - 1] + 1)
                    g.segments.back().size += sizeof(GpuInstance);
                else
                    g.segments.push_back(
                        {i * sizeof(GpuInstance), std::size_t(dirty_[i]) * sizeof(GpuInstance), sizeof(GpuInstance)});
            }
            ok = g.copy(gpu, frameSerial, g.scratch.data(), g.scratch.size() * sizeof(GpuInstance), g.instances.buffer,
                        g.segments);
        }
        if (!ok) return false;
        for (const std::uint32_t s : dirty_) slots_[s].dirty = false;
        dirty_.clear();
        g.all = false;
    }

    if (skins_.live() && skins_.records().size() > boxCap_) {
        boxCap_ = std::uint32_t(std::bit_ceil(std::max<std::size_t>(skins_.records().size(), 16)));
        ++layoutVersion_;
    }
    if (g.layout != layoutVersion_) {
        // The chains (variant * 2 + winding), then the buckets (variant * 8 + winding * 4 + level).
        const std::size_t chainCount = std::max<std::size_t>(variants_.size() * 2, 1);
        const std::size_t boxBase = chainCount + std::max<std::size_t>(variants_.size() * 8, 1);
        std::vector<GpuTable> tables(boxBase + boxCap_);
        for (std::size_t i = 0; i < variants_.size(); ++i) {
            const Variant& v = variants_[i];
            for (std::size_t m = 0; m < 2; ++m) {
                if (!v.users[m]) continue;
                GpuTable& c = tables[i * 2 + m];
                c.c[0] = v.mr->lodMode == LodMode::ScreenSize ? 1 : 0;
                // Clusters win over `lods`: every instance goes to the list of level 0, whose cut picks its detail.
                c.c[1] = v.clusters ? 1 : v.levels;
                c.c[3] = v.skin ? std::uint32_t(boxBase) : 0;
                for (std::uint32_t k = 0; k < v.levels; ++k) {
                    c.a[k] = std::uint32_t(i * 8 + m * 4 + k);
                    c.b[k] = std::bit_cast<std::uint32_t>(v.threshold[k]);
                    const Bucket& from = buckets_[i * 8 + m * 4 + k];
                    GpuTable& b = tables[chainCount + i * 8 + m * 4 + k];
                    const MeshAsset& mesh = *v.mesh[k];
                    std::memcpy(b.a, &mesh.bmin, sizeof(Vec3));
                    std::memcpy(b.b, &mesh.bmax, sizeof(Vec3));
                    b.a[3] = std::bit_cast<std::uint32_t>(v.sway);
                    b.c[0] = from.firstRow;
                    b.c[1] = from.firstArg;
                    b.c[2] = from.parts;
                    b.c[3] = from.capacity;
                }
                if (v.field < 0) continue;
                const GpuPlantParams& params = plants_[std::size_t(v.field)]->params;
                c.b[0] = std::uint32_t(v.field);
                c.b[1] = std::bit_cast<std::uint32_t>(params.lodDistance);
                c.b[2] = std::bit_cast<std::uint32_t>(params.fadeStart);
                c.b[3] = std::bit_cast<std::uint32_t>(params.fadeEnd);
                c.c[0] = 2;
                c.c[2] = std::bit_cast<std::uint32_t>(params.density);
                c.c[3] = params.push;
            }
        }
        g.tables.fit(device, tables.size() * sizeof(GpuTable), usage, "gpu-scene-tables", failed);
        if (failed || !g.copy(gpu, frameSerial, tables.data(), tables.size() * sizeof(GpuTable), g.tables.buffer, 0))
            return false;
        g.layout = layoutVersion_;
        g.bucketBase = std::uint32_t(chainCount);
        g.boxBase = std::uint32_t(boxBase);
        skinBoxesDirty_ = true;  // the tables are written whole, without them
    }
    if (skins_.live() && (!upload_boxes(gpu, frameSerial) || !skins_.upload(gpu, frameSerial))) return false;
    return true;
}

bool GpuScene::upload_boxes(Gpu& gpu, std::uint64_t frameSerial) {
    if (!skinBoxesDirty_) return true;
    Gpu_& g = *buffers_;
    const std::vector<GpuSkinRecord>& records = skins_.records();
    std::vector<GpuTable> boxes(records.size());
    for (std::size_t i = 0; i < records.size(); ++i) {
        std::memcpy(boxes[i].a, &records[i].lo, sizeof(Vec3));
        std::memcpy(boxes[i].b, &records[i].hi, sizeof(Vec3));
    }
    if (!boxes.empty() && !g.copy(gpu, frameSerial, boxes.data(), boxes.size() * sizeof(GpuTable), g.tables.buffer,
                                  std::size_t(g.boxBase) * sizeof(GpuTable)))
        return false;
    skinBoxesDirty_ = false;
    return true;
}

GpuScene::Job* GpuScene::cull(Gpu& gpu, const std::string& name, const std::vector<GpuCullView>& views,
                              const GpuCullCamera& camera, std::uint64_t frameSerial, std::uint64_t postSerial,
                              bool gameFrame, int depthW, int depthH, std::size_t* later) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return nullptr;
    Gpu_& g = *buffers_;
    if (layoutDirty_) layout();  // fields of Foliage came or went after the build
    if ((!live_ && !plantCount_) || !rows_ || views.empty() || !prepare(gpu)) return nullptr;
    gpu::Device& device = *g.device;
    if (!later) {
        culledSerial_ = frameSerial;
        hide_undeclared();
    }
    // Plants that step aside: their shadows move with the actors, where one stood and where it stands.
    if (!later && camera.plants && std::memcmp(pushed_.data(), camera.plants->push, sizeof(camera.plants->push)) != 0) {
        float bottom = 1e30f, top = -1e30f, reach = 0.0f;
        for (const auto& p : plants_)
            if (p && p->held && p->params.push) {
                bottom = std::min(bottom, p->lo.y);
                top = std::max(top, p->hi.y);
                reach = std::max(reach, 3.0f * p->radius);
            }
        const auto log_around = [&](const float* a) {
            const float r = a[2] + reach;
            if (a[2] > 0.0f && bottom < top) log_box({a[0] - r, bottom, a[1] - r}, {a[0] + r, top, a[1] + r});
        };
        for (std::size_t i = 0; i < kPushGroups * kPushActors; ++i) {
            const float* now = camera.plants->push[i];
            if (std::memcmp(&pushed_[i * 4], now, sizeof(float) * 4) == 0) continue;
            log_around(&pushed_[i * 4]);
            log_around(now);
        }
        std::memcpy(pushed_.data(), camera.plants->push, sizeof(camera.plants->push));
    }
    g.owner = &gpu;
    if (gameFrame) {
        step_history(postSerial);
        skins_.step(postSerial);
    }
    // Off, nothing of the clusters is looked at; turned off, what they held goes.
    if (clustersOn_) {
        canReadClusters_ = clusterReadBack_ && device.async_read_supported();
        g.clusters.set_streaming(canReadClusters_);
        clusterFrame_ = frameSerial;
        g.clusters.update(
            gpu, frameSerial,
            [&](const void* data, std::size_t bytes, gpu::Buffer dst, std::span<const ClusterSegment> pieces) {
                return g.copy(gpu, frameSerial, data, bytes, dst, pieces);
            });
        refresh_clusters(gpu);
    } else if (clustered_ || g.clusters.bytes()) {
        refresh_clusters(gpu);
        g.clusters.reset(&gpu);
        for (auto& j : g.jobs) j->passes.destroy(gpu);
    }
    if (!upload(gpu, frameSerial)) {
        give_up();
        return nullptr;
    }

    // The captures of one number of views share one set of lists, as large for each of them.
    const std::string shared = later ? "capture/" + std::to_string(views.size()) : std::string();
    const std::string& jobName = later ? shared : name;
    Job* job = nullptr;
    for (auto& j : g.jobs)
        if (j->name == jobName) job = j.get();
    if (!job) {
        // The lists of a camera that stopped drawing go.
        std::erase_if(g.jobs, [&](const std::unique_ptr<Job>& j) {
            if (j->used + kJobFrames >= frameSerial) return false;
            g.drop(*j);
            return true;
        });
        job = g.jobs.emplace_back(std::make_unique<Job>()).get();
        job->name = jobName;
    }
    job->used = frameSerial;
    job->whole = later != nullptr;
    job->z01 = camera.depthZeroToOne;
    if (!g.pending.empty() && g.pending.front().frameSerial != frameSerial) g.pending.clear();
    // What the cuts of this camera's shadow pages want, gathered in earlier frames.
    for (const auto& j : g.jobs)
        if (j->pages && j->passes.wants_due() && j->name == jobName + "/pages")
            j->passes.later_wants(gpu, cluster_wants(), canReadClusters_);

    // The counts of an earlier frame, when its read-back is in.
    std::vector<std::uint8_t> bytes;
    if (job->reading && device.poll_buffer_read(job->ticket, bytes, false)) {
        device.release_buffer_read(job->ticket);
        job->reading = false;
        const std::size_t words = bytes.size() / 4;
        if (job->ticketLayout == layoutVersion_ && words > std::size_t(argRows_) * 5 * job->ticketViews + 1) {
            std::vector<std::uint32_t> a(words);
            std::memcpy(a.data(), bytes.data(), words * 4);
            GpuSceneCounts c;
            for (std::size_t i = 0; i < buckets_.size(); ++i) {
                const Bucket& b = buckets_[i];
                for (std::uint32_t k = 0; k < b.groups * b.parts; ++k) {
                    const std::size_t at = std::size_t(job->ticketMain * argRows_ + b.firstArg + k) * 5;
                    const Variant& v = variants_[i / 8];
                    if (k % b.parts == 0) (v.field >= 0 ? c.plants : c.visible) += a[at + 1];
                    // A clustered bucket draws what its cut chose, not these.
                    if (!v.clusters) c.triangles += std::uint64_t(a[at] / 3) * a[at + 1];
                }
            }
            const std::size_t tail = std::size_t(argRows_) * 5 * job->ticketViews;
            // The words of the bins (gpu_cull.glsl): the nearest one with an instance orders the draws.
            const std::size_t list = (job->ticketOcclusion ? buckets_.size() : 0) * kBinWords;
            if (words >= tail + 2 + buckets_.size() * 3 * kBinWords) {
                job->nearest.assign(buckets_.size(), std::uint8_t(kBins));
                for (std::size_t i = 0; i < buckets_.size(); ++i)
                    for (std::size_t k = 0; k < kBins && job->nearest[i] == kBins; ++k)
                        if (a[tail + 2 + list + i * kBinWords + k]) job->nearest[i] = std::uint8_t(k);
            } else {
                job->nearest.clear();
            }
            c.casters = a[tail];
            if (job->ticketOcclusion && a[tail + 1] > c.visible + c.plants)
                c.occluded = a[tail + 1] - c.visible - c.plants;
            job->last = c;
            job->counted = true;
        }
    }

    const std::uint32_t culled = std::uint32_t(views.size());
    job->occlusion = depthW > 0 && depthH > 0;
    const std::uint32_t viewCount = culled + (job->occlusion ? 2 : 0);
    // The draws' arguments, two counters, and the words of the bins of both of the camera's lists.
    const std::size_t tailAt = std::size_t(argRows_) * 5 * viewCount;
    // Foliage takes the second pass whatever the order: the fade steps are placed behind the rest.
    const bool fading = !later && plantCount_ && camera.plants;
    const int order = camera.nearFirst && buckets_.size() <= kNearFirstBuckets ? 1 : fading ? 2 : 0;
    const std::size_t argWords = tailAt + 2 + (order ? buckets_.size() * 3 * kBinWords : 0);
    const std::size_t recordCount = plantCount_ ? std::size_t(plantAt_) + plantHigh_ : slots_.size();
    job->plants = !later && camera.plants ? *camera.plants : GpuPlantView{};
    // The pyramid: level 0 is half the depth image, each level half the one above, down to one texel.
    job->depthW = job->occlusion ? depthW : 0;
    job->depthH = job->occlusion ? depthH : 0;
    job->levels = 0;
    std::size_t texels = 0;
    for (int w = (job->depthW + 1) / 2, h = (job->depthH + 1) / 2; w > 0 && h > 0; w = (w + 1) / 2, h = (h + 1) / 2) {
        texels += std::size_t(w) * std::size_t(h);
        ++job->levels;
        if (w == 1 && h == 1) break;
    }
    gpu::BufferUsage rowUsage{};
    rowUsage.storageBuffer = true;
    rowUsage.vertexBuffer = true;
    rowUsage.copySrc = true;  // read_camera_list
    gpu::BufferUsage argUsage{};
    argUsage.storageBuffer = true;
    argUsage.indirect = true;
    argUsage.copyDst = true;
    argUsage.copySrc = true;
    gpu::BufferUsage viewUsage{};
    viewUsage.storageBuffer = true;
    viewUsage.copyDst = true;
    gpu::BufferUsage stateUsage{};
    stateUsage.storageBuffer = true;
    bool failed = false;
    job->rows.fit(device, std::size_t(rows_) * viewCount * kRowBytes, rowUsage, "gpu-scene-rows", failed, true);
    job->prevs.fit(device, std::size_t(rows_) * (job->occlusion ? 2 : 1) * kPrevBytes, rowUsage, "gpu-scene-prevs",
                   failed, true);
    job->args.fit(device, argWords * 4, argUsage, "gpu-scene-args", failed);
    job->views.fit(device, viewCount * sizeof(GpuView), viewUsage, "gpu-scene-views", failed);
    job->state.fit(device, recordCount * 4, stateUsage, "gpu-scene-state", failed, true);
    job->pyramid.fit(device, std::max<std::size_t>(texels, 4) * 4, stateUsage, "gpu-scene-pyramid", failed, true);
    if (failed) {
        give_up();
        return nullptr;
    }

    std::vector<GpuView> items(viewCount);
    for (std::uint32_t v = 0; v < viewCount; ++v) {
        GpuView& out = items[v];
        const GpuCullView& view = views[v < culled ? v : 0];  // the pyramid's two lists are the camera's
        std::memcpy(out.c, view.viewProj.m, sizeof(out.c));
        std::memcpy(out.sphere, &view.sphere, sizeof(out.sphere));
        out.base[0] = v * rows_;
        out.base[1] = v * argRows_;
        out.base[2] = (v == 0 ? 1u : 0u) | (camera.depthZeroToOne ? 2u : 0u);
    }
    zero_args(*job, viewCount, argWords);
    job->viewCount = viewCount;
    job->rowsPerView = rows_;
    job->argsPerView = argRows_;
    if (!later && !g.copy(gpu, frameSerial, items.data(), items.size() * sizeof(GpuView), job->views.buffer, 0)) {
        give_up();
        return nullptr;
    }

    gpu_cull_gpu_cull_params_t& params = job->params;
    params = {};
    params.counts[0] = int(recordCount);
    params.counts[1] = int(culled);
    params.counts[2] = camera.prevValid ? 1 : 0;
    params.counts[3] = int(tailAt);
    params.ahead[0] = camera.forward.x;
    params.ahead[1] = camera.forward.y;
    params.ahead[2] = camera.forward.z;
    params.order[0] = int(tailAt + 2);
    params.order[1] = order;
    params.order[3] = int(buckets_.size());
    static_assert(sizeof(params.foliage_mask) == sizeof(job->plants.mask));
    static_assert(sizeof(params.push) == sizeof(job->plants.push));
    std::memcpy(params.foliage_mask, job->plants.mask, sizeof(params.foliage_mask));
    params.foliage[0] = job->plants.distanceScale;
    params.foliage[1] = job->plants.density;
    std::memcpy(params.push, job->plants.push, sizeof(params.push));
    params.camera[0] = camera.position.x;
    params.camera[1] = camera.position.y;
    params.camera[2] = camera.position.z;
    params.camera[3] = camera.lodDistanceScale;
    params.lod_view[0] = camera.perspective ? 1.0f : 0.0f;
    params.lod_view[1] = std::tan(radians(camera.fovY) * 0.5f);
    params.lod_view[2] = camera.halfHeight;
    params.occlusion[0] = job->occlusion ? 1 : 0;
    params.occlusion[1] = int(culled);
    params.occlusion[2] = int(culled + 1);
    params.occlusion[3] = int(g.bucketBase);
    params.pyramid[0] = (job->depthW + 1) / 2;
    params.pyramid[1] = (job->depthH + 1) / 2;
    params.pyramid[2] = job->levels;
    params.pyramid[3] = int(rows_);
    params.depth_size[0] = float(job->depthW);
    params.depth_size[1] = float(job->depthH);

    job->seen.clear();
    if (later) {
        find_seen(*job, views, camera.depthZeroToOne);
        job->cuts.clear();
        job->firstCuts = 0;
        *later = g.pending.size();
        g.pending.push_back({job, std::move(items), job->zero, params, frameSerial});
        return job;
    }
    if (!plan_cuts(gpu, *job, views, camera, frameSerial)) {
        FA_WARN(
            "render",
            "render.meshClusters: the lists of the clusters could not be made (out of GPU memory), so every mesh is "
            "drawn whole");
        clustersFailed_ = true;
        refresh_clusters(gpu);
        job->cuts.clear();
        job->firstCuts = 0;
        if (!upload(gpu, frameSerial)) {
            give_up();
            return nullptr;
        }
    }
    if (!dispatch(gpu, *job, frameSerial)) return nullptr;
    run_cuts(gpu, *job, 0, job->firstCuts);
    if (!job->occlusion) {  // with the pyramid the lists are done after occlude()
        read_counts(*job);
        read_cuts(gpu, *job, 0);
    }
    return job;
}

// Which views of `job` can see each bucket (a capture looks one way, and a shadow view covers a part of it): a view that
// cannot is not drawn at all, so that hundreds of capture faces a frame do not each draw every bucket in every view. A
// bucket with levels of detail, and a view past the 64th, are always drawn.
void GpuScene::update_unions() {
    if (unionsVersion_ == contentVersion_ && unions_.size() == variants_.size() * 2) return;
    unionsVersion_ = contentVersion_;
    unions_.assign(variants_.size() * 2, {Vec3{1e30f, 1e30f, 1e30f}, Vec3{-1e30f, -1e30f, -1e30f}});
    for (const Slot& s : slots_) {
        if (s.entity.is_null()) continue;
        auto& [lo, hi] = unions_[std::size_t(s.variant) * 2 + (s.mirrored ? 1 : 0)];
        lo = min(lo, s.lo - Vec3{s.pad, s.pad, s.pad});
        hi = max(hi, s.hi + Vec3{s.pad, s.pad, s.pad});
    }
    for (const auto& p : plants_) {
        if (!p || !p->held) continue;
        for (const std::uint32_t v : p->variants)
            if (v != kNone) unions_[std::size_t(v) * 2 + (p->mirrored ? 1 : 0)] = {p->lo, p->hi};
    }
}

bool GpuScene::in_view(const std::pair<Vec3, Vec3>& box, const GpuCullView& view, bool depthZeroToOne) const {
    const auto& [lo, hi] = box;
    if (view.sphere.w >= 0.0f) {
        const Vec3 centre{view.sphere.x, view.sphere.y, view.sphere.z};
        if (!(length(max(lo, min(hi, centre)) - centre) <= view.sphere.w)) return false;
    }
    unsigned outside = 63u;
    for (int c = 0; c < 8 && outside; ++c) {
        const Vec4 p = view.viewProj * Vec4{(c & 1) ? hi.x : lo.x, (c & 2) ? hi.y : lo.y, (c & 4) ? hi.z : lo.z, 1.0f};
        unsigned bits = 0u;
        if (p.x < -p.w) bits |= 1u;
        if (p.x > p.w) bits |= 2u;
        if (p.y < -p.w) bits |= 4u;
        if (p.y > p.w) bits |= 8u;
        if (p.z < (depthZeroToOne ? 0.0f : -p.w)) bits |= 16u;
        if (p.z > p.w) bits |= 32u;
        outside &= bits;
    }
    return outside == 0u;
}

bool GpuScene::page_reaches(std::uint32_t batchGpu, const GpuCullView& view, bool depthZeroToOne) {
    update_unions();
    const auto reaches = [&](std::size_t i) {
        return in_view(unions_[(i / 8) * 2 + (i / 4) % 2], view, depthZeroToOne);
    };
    if (batchGpu) return reaches((batchGpu & kBucketMask) - 1);
    for (std::size_t i = 0; i < buckets_.size(); ++i)
        if (buckets_[i].parts && variants_[i / 8].mr->castShadows && reaches(i)) return true;
    return false;
}

void GpuScene::find_seen(Job& job, const std::vector<GpuCullView>& views, bool depthZeroToOne) {
    update_unions();
    job.seen.assign(buckets_.size(), ~0ull);
    for (std::size_t i = 0; i < buckets_.size(); ++i) {
        const Bucket& b = buckets_[i];
        if (!b.parts || variants_[i / 8].levels > 1) continue;
        const auto& box = unions_[(i / 8) * 2 + (i / 4) % 2];
        for (std::size_t k = 0; k < views.size() && k < 64; ++k)
            if (!in_view(box, views[k], depthZeroToOne)) job.seen[i] &= ~(1ull << k);
    }
}

void GpuScene::run_later(Gpu& gpu, std::size_t ticket) {
    Gpu_& g = *buffers_;
    if (ticket >= g.pending.size()) return;
    // The lists of every capture of the frame go up in one buffer: a buffer each would be hundreds of them with many
    // faces a frame. It takes no write once it was copied from, so all are written at the first of them.
    if (!g.pending[ticket].staged.id && !stage_pending(gpu, ticket)) {
        give_up();
        return;
    }
    const Gpu_::Pending& p = g.pending[ticket];
    const std::size_t items = p.items.size() * sizeof(GpuView);
    gpu::BufferCopy c;
    c.src = p.staged;
    c.srcOffset = p.at;
    c.dst = p.job->views.buffer;
    c.size = items;
    gpu.commands().copy_buffer_to_buffer(c);
    c.srcOffset = p.at + items;
    c.dst = p.job->args.buffer;
    c.size = p.zero.size() * 4;
    gpu.commands().copy_buffer_to_buffer(c);
    gpu.note_work();
    p.job->params = p.params;
    run_kernel(gpu, *p.job, *p.job);
}

// Writes the views and the zeroed arguments of the pending captures from `first` on into one staging buffer.
bool GpuScene::stage_pending(Gpu& gpu, std::size_t first) {
    Gpu_& g = *buffers_;
    std::size_t bytes = 0;
    for (std::size_t i = first; i < g.pending.size(); ++i) {
        g.pending[i].at = bytes;
        bytes += g.pending[i].items.size() * sizeof(GpuView) + g.pending[i].zero.size() * 4;
    }
    const gpu::Buffer to = g.stage(g.pending[first].frameSerial, bytes);
    if (!to.id) return false;
    gpu.begin_transient_writes();
    for (std::size_t i = first; i < g.pending.size(); ++i) {
        Gpu_::Pending& p = g.pending[i];
        p.staged = to;
        gpu::BufferWrite w;
        w.buffer = to;
        w.data = gpu::Range{p.items.data(), p.items.size() * sizeof(GpuView)};
        w.size = w.data.size;
        w.dstOffset = p.at;
        gpu.commands().write_buffer(w);
        w.dstOffset += w.size;
        w.data = gpu::Range{p.zero.data(), p.zero.size() * 4};
        w.size = w.data.size;
        gpu.commands().write_buffer(w);
    }
    return true;
}

// job.zero: the draw arguments of `viewCount` views with every instanceCount at 0.
void GpuScene::zero_args(Job& job, std::uint32_t viewCount, std::size_t argWords) {
    if (job.layout == layoutVersion_ && job.zeroViews == viewCount && job.zero.size() == argWords) return;
    job.zero.assign(argWords, 0);
    for (std::size_t i = 0; i < buckets_.size(); ++i) {
        const Bucket& b = buckets_[i];
        if (!b.parts) continue;
        const MeshAsset& mesh = *variants_[i / 8].mesh[i % 4];
        for (std::uint32_t k = 0; k < b.groups * b.parts; ++k)
            for (std::uint32_t v = 0; v < viewCount; ++v) {
                std::uint32_t* a = &job.zero[std::size_t(v * argRows_ + b.firstArg + k) * 5];
                a[0] = std::uint32_t(mesh.parts[k % b.parts].indexCount);
                a[2] = std::uint32_t(mesh.parts[k % b.parts].ibOffset / 4);
            }
    }
    job.zeroViews = viewCount;
}

std::size_t GpuScene::page_batch() const {
    constexpr std::size_t kBytes = 48u << 20, kMost = 32;  // of the rows of a batch, and of its views
    std::size_t batch =
        std::clamp<std::size_t>(kBytes / std::max<std::size_t>(std::size_t(rows_) * kRowBytes, 1), 1, kMost);
    // A page is cached: the lists of the cuts of a batch must not be cut short, so the views of one batch are no more
    // than the lists hold whole.
    std::uint64_t entries = 0;  // of one view
    for (std::size_t i = 0; clustered_ && i < buckets_.size(); i += 4) {
        const Bucket& b = buckets_[i];
        const Variant& v = variants_[i / 8];
        if (!b.parts || !v.clusters || !v.mr->castShadows) continue;
        std::uint64_t leaves = 1;
        for (const ClusterPart& p : v.clusters->parts) leaves = std::max<std::uint64_t>(leaves, p.leafClusters);
        entries += std::min<std::uint64_t>(leaves * b.capacity, kClusterListCap) * v.clusters->parts.size();
    }
    if (entries) batch = std::clamp<std::size_t>(std::size_t(kClusterListEntries / entries), 1, batch);
    return batch;
}

GpuScene::Job* GpuScene::stage_pages(Gpu& gpu, const Job& of, const std::vector<GpuCullView>& views,
                                     std::uint64_t frameSerial) {
    Gpu_& g = *buffers_;
    const std::size_t batch = page_batch();
    if ((!live_ && !plantCount_) || !rows_ || views.empty() || views.size() % batch != 0 || g.failed) return nullptr;
    gpu::Device& device = *g.device;
    const std::string name = of.name + "/pages";
    Job* job = nullptr;
    for (auto& j : g.jobs)
        if (j->name == name) job = j.get();
    if (!job) {
        job = g.jobs.emplace_back(std::make_unique<Job>()).get();
        job->name = name;
        job->passes.set_wants_later();
    }
    job->used = frameSerial;
    job->pages = true;
    const std::uint32_t viewCount = std::uint32_t(batch);
    const std::size_t argWords = std::size_t(argRows_) * 5 * viewCount + 2;
    gpu::BufferUsage rowUsage{};
    rowUsage.storageBuffer = true;
    rowUsage.vertexBuffer = true;
    gpu::BufferUsage argUsage{};
    argUsage.storageBuffer = true;
    argUsage.indirect = true;
    argUsage.copyDst = true;
    argUsage.copySrc = true;
    gpu::BufferUsage viewUsage{};
    viewUsage.storageBuffer = true;
    viewUsage.copyDst = true;
    gpu::BufferUsage plain{};
    plain.storageBuffer = true;
    bool failed = false;
    job->rows.fit(device, std::size_t(rows_) * viewCount * kRowBytes, rowUsage, "gpu-scene-page-rows", failed, true);
    job->prevs.fit(device, kPrevBytes, rowUsage, "gpu-scene-page-prevs", failed, true);  // no page has previous models
    job->args.fit(device, argWords * 4, argUsage, "gpu-scene-page-args", failed);
    job->views.fit(device, viewCount * sizeof(GpuView), viewUsage, "gpu-scene-page-views", failed);
    job->pyramid.fit(device, 16, plain, "gpu-scene-page-pyramid", failed, true);
    if (failed) {
        give_up();
        return nullptr;
    }
    zero_args(*job, viewCount, argWords);
    job->layout = layoutVersion_;
    job->viewCount = viewCount;
    job->rowsPerView = rows_;
    job->argsPerView = argRows_;
    job->occlusion = false;
    job->levels = 0;
    job->depthW = job->depthH = 0;
    job->cutCamera = of.cutCamera;

    // The views of every batch and the zeroed arguments, in one buffer: it takes no write once it was copied from.
    std::vector<GpuView> items(views.size());
    for (std::size_t v = 0; v < views.size(); ++v) {
        GpuView& out = items[v];
        std::memcpy(out.c, views[v].viewProj.m, sizeof(out.c));
        std::memcpy(out.sphere, &views[v].sphere, sizeof(out.sphere));
        out.base[0] = std::uint32_t(v % batch) * rows_;
        out.base[1] = std::uint32_t(v % batch) * argRows_;
        out.base[2] = of.z01 ? 2u : 0u;
    }
    const std::size_t itemBytes = items.size() * sizeof(GpuView);
    job->staged = g.stage(frameSerial, itemBytes + job->zero.size() * 4);
    if (!job->staged.id) {
        give_up();
        return nullptr;
    }
    job->stagedZeroAt = itemBytes;
    gpu.begin_transient_writes();
    gpu::BufferWrite w;
    w.buffer = job->staged;
    w.data = gpu::Range{items.data(), itemBytes};
    w.size = itemBytes;
    gpu.commands().write_buffer(w);
    w.data = gpu::Range{job->zero.data(), job->zero.size() * 4};
    w.size = w.data.size;
    w.dstOffset = itemBytes;
    gpu.commands().write_buffer(w);

    job->params = of.params;
    job->plants = of.plants;
    job->plants.steps.fill(0);  // a page takes its plants solid: no fade steps in a depth picture
    job->params.counts[1] = int(viewCount);
    job->params.counts[2] = 0;
    job->params.counts[3] = int(argWords - 2);
    job->params.order[1] = 0;  // shadow pages only
    job->params.occlusion[0] = job->params.occlusion[1] = job->params.occlusion[2] = 0;
    job->params.pyramid[0] = job->params.pyramid[1] = job->params.pyramid[2] = 0;
    job->params.pyramid[3] = int(rows_);
    job->params.depth_size[0] = job->params.depth_size[1] = 0.0f;
    return job;
}

void GpuScene::cull_pages(Gpu& gpu, Job& pages, const Job& of, const std::vector<GpuCullView>& views, std::size_t first,
                          std::uint64_t frameSerial) {
    gpu::BufferCopy c;
    c.src = pages.staged;
    c.srcOffset = first * sizeof(GpuView);
    c.dst = pages.views.buffer;
    c.size = std::size_t(pages.viewCount) * sizeof(GpuView);
    gpu.commands().copy_buffer_to_buffer(c);
    c.srcOffset = pages.stagedZeroAt;
    c.dst = pages.args.buffer;
    c.size = pages.zero.size() * 4;
    gpu.commands().copy_buffer_to_buffer(c);
    gpu.note_work();
    const std::vector<GpuCullView> batch(views.begin() + std::ptrdiff_t(first),
                                         views.begin() + std::ptrdiff_t(first + pages.viewCount));
    if (!plan_cuts(gpu, pages, batch, GpuCullCamera{}, frameSerial)) {
        pages.cuts.clear();  // their clustered buckets are drawn whole (slice)
        pages.firstCuts = 0;
    }
    run_kernel(gpu, pages, of);
    run_cuts(gpu, pages, 0, pages.cuts.size());
}

// Zeroes the draw arguments and runs the culling kernel for the first phase (or the only one).
bool GpuScene::dispatch(Gpu& gpu, Job& job, std::uint64_t frameSerial) {
    Gpu_& g = *buffers_;
    if (!g.copy(gpu, frameSerial, job.zero.data(), job.zero.size() * 4, job.args.buffer, 0)) {
        give_up();
        return false;
    }
    run_kernel(gpu, job, job);
    return true;
}

void GpuScene::run_kernel(Gpu& gpu, Job& job, const Job& stateOf) {
    Gpu_& g = *buffers_;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_compute_pass("gpu-cull");
    cl.set_pipeline(gpu.compute_pipeline(g.shader));
    gpu::Bindings b{};
    b.views[VIEW_gpu_cull_gc_instances_buf] = g.instances.view;
    b.views[VIEW_gpu_cull_gc_tables_buf] = g.tables.view;
    b.views[VIEW_gpu_cull_gc_views_buf] = job.views.view;
    b.views[VIEW_gpu_cull_gc_pyramid_buf] = job.pyramid.view;
    b.views[VIEW_gpu_cull_gc_rows_buf] = job.rows.view;
    b.views[VIEW_gpu_cull_gc_prevs_buf] = job.prevs.view;
    b.views[VIEW_gpu_cull_gc_args_buf] = job.args.view;
    b.views[VIEW_gpu_cull_gc_state_buf] = stateOf.state.view;  // the levels of the records (a page job: its camera's)
    gpu_cull_gpu_cull_params_t params = job.params;
    // Near to far takes a second pass, which writes the rows the first one counted (bound again: the barrier).
    for (int pass = 0; pass < (params.order[1] ? 2 : 1); ++pass) {
        params.order[2] = pass;
        cl.set_bindings(b);
        cl.set_uniforms(UB_gpu_cull_gpu_cull_params, gpu::Range{&params, sizeof(params)});
        cl.dispatch(int((std::size_t(params.counts[0]) + 63) / 64), 1, 1);
    }
    cl.end_pass();
    gpu.note_work();
}

void GpuScene::read_counts(Job& job) {
    gpu::Device& device = *buffers_->device;
    if (job.reading || !device.async_read_supported()) return;
    if (auto ticket = device.request_buffer_read(job.args.buffer, 0, job.zero.size() * 4)) {
        job.ticket = ticket.value();
        job.ticketLayout = layoutVersion_;
        job.ticketViews = job.viewCount;
        job.ticketMain = main_view(job);
        job.ticketOcclusion = job.occlusion;
        job.reading = true;
    }
}

bool GpuScene::occluding(const Job& job) const { return job.occlusion; }
std::uint32_t GpuScene::main_view(const Job& job) const { return job.occlusion ? job.viewCount - 1 : 0; }
std::uint32_t GpuScene::late_view(const Job& job) const { return job.occlusion ? job.viewCount - 2 : 0; }

void GpuScene::occlude(Gpu& gpu, Job& job, gpu::View depth, bool bottomUp) {
    Gpu_& g = *buffers_;
    if (!job.occlusion) return;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_compute_pass("gpu-pyramid");
    cl.set_pipeline(gpu.compute_pipeline(g.pyramidShader));
    gpu::Bindings b{};
    b.views[VIEW_gpu_cull_gp_pyramid_buf] = job.pyramid.view;
    b.views[VIEW_gpu_cull_gp_prepass_tex] = depth;
    b.samplers[SMP_gpu_cull_gp_prepass_smp] = gpu.sampler(render::SamplerKind::Nearest);
    gpu_cull_gpu_pyramid_params_t params{};
    params.source[1] = job.depthW;
    params.source[2] = job.depthH;
    params.source[3] = 1;
    params.target[1] = (job.depthW + 1) / 2;
    params.target[2] = (job.depthH + 1) / 2;
    params.target[3] = bottomUp ? 1 : 0;
    for (int level = 0; level < job.levels; ++level) {
        // Bound again for each level: that is where the backends put the barrier after the level it reads.
        cl.set_bindings(b);
        cl.set_uniforms(UB_gpu_cull_gpu_pyramid_params, gpu::Range{&params, sizeof(params)});
        cl.dispatch((params.target[1] + 7) / 8, (params.target[2] + 7) / 8, 1);
        params.source[0] = params.target[0];
        params.source[1] = params.target[1];
        params.source[2] = params.target[2];
        params.source[3] = 0;
        params.target[0] += params.target[1] * params.target[2];
        params.target[1] = (params.target[1] + 1) / 2;
        params.target[2] = (params.target[2] + 1) / 2;
    }
    cl.end_pass();
    job.params.occlusion[0] = 2;
    run_kernel(gpu, job, job);
    read_counts(job);
    run_cuts(gpu, job, job.firstCuts, job.cuts.size());
    read_cuts(gpu, job, main_view(job));
}

bool GpuScene::without_occlusion(Gpu& gpu, Job& job, std::uint64_t frameSerial) {
    if (!job.occlusion) return true;
    // The two extra lists stay allocated and empty.
    job.occlusion = false;
    job.params.occlusion[0] = 0;
    // The cuts of the pyramid's lists are not drawn: the first ones are made again.
    job.cuts.resize(job.firstCuts);
    if (!lay_out_cuts(gpu, job, frameSerial) || !dispatch(gpu, job, frameSerial)) return false;
    run_cuts(gpu, job, 0, job.cuts.size());
    read_counts(job);
    read_cuts(gpu, job, 0);
    return true;
}

GpuSceneCounts GpuScene::counts(const Job& job) const {
    GpuSceneCounts c = job.last;
    if (!job.counted) {  // no read-back yet: what was asked of the GPU
        c = {};
        c.visible = live_;
        c.plants = plantCount_;
    }
    c.instances = live_;
    if (clustered_ || buffers_->clusters.bytes()) {
        const ClusterCounts& cut = job.passes.counts();
        c.clustersTested = cut.tested;
        c.clustersDrawn = cut.drawn;
        c.clusterTriangles = cut.triangles;
        c.clusterFallbacks = cut.fallbacks;
        c.triangles += cut.triangles;
        c.clusterBytes = buffers_->clusters.capacity() + job.passes.bytes();
        for (const Variant& v : variants_)
            if (v.live && v.clusters) c.clusterInstances += v.users[0] + v.users[1];
    }
    c.visible = std::min(c.visible, live_);
    c.plants = std::min(c.plants, plantCount_);
    c.casters = std::min(c.casters, live_);
    return c;
}

void GpuScene::append(const Job& job, const std::vector<std::uint32_t>& shadowViews, bool calm,
                      std::vector<MeshItem>& items, std::vector<MeshBatch>& batches,
                      std::vector<ShadowRun>& runs) const {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    for (const std::uint32_t i : draw_order(job)) {
        const Bucket& bucket = buckets_[i];
        if (!bucket.parts) continue;
        const Variant& v = variants_[i / 8];
        const std::uint64_t seen = i < job.seen.size() ? job.seen[i] : ~0ull;
        const bool mirrored = (i / 4) % 2 != 0;
        const bool plant = v.field >= 0;
        if (plant && !(job.plants.mask[v.field / 32] >> (v.field % 32) & 1u)) continue;  // not of this camera
        MeshBatch batch{};
        batch.rep = items.size();
        batch.mainCount = static_cast<std::uint32_t>(seen & 1u);  // view 0 is the camera
        batch.shadowEnd = std::uint32_t(items.size()) + 1;
        batch.gpu = std::uint32_t(i) + 1;
        batch.runFirst = std::uint32_t(runs.size());
        if (v.mr->castShadows)
            for (std::size_t k = 0; k < shadowViews.size(); ++k) {
                if (k + 1 < 64 && !(seen >> (k + 1) & 1u)) continue;
                ShadowRun run{};
                run.view = shadowViews[k];
                run.first = std::uint32_t(k) + 1;  // the culling view slice() is asked for
                run.count = 1;
                runs.push_back(run);
            }
        batch.runCount = std::uint32_t(runs.size()) - batch.runFirst;
        if (batch.mainCount == 0 && batch.runCount == 0) continue;
        batches.push_back(batch);
        MeshItem& mi = items.emplace_back();
        mi.mr = v.mr.get();
        mi.mesh = v.mesh[i % 4];
        mi.tex = v.tex;
        mi.normalTex = v.normalTex;
        mi.material = v.material;
        mi.paramsHash = v.paramsHash;
        mi.colorsHash = v.colorsHash;
        mi.refl = v.refl;
        mi.probeKey = v.probeKey;
        mi.bmin = mi.mesh->bmin;
        mi.bmax = mi.mesh->bmax;
        if (const GpuSkinDraw* skin = v.skin.get()) {
            mi.gpuSkin = skin;
            if (skin->jointed) {
                mi.anim = &skin->shape;
                mi.skinLayout = skin_layout_key(&skin->shape);
            }
            mi.morph = !skin->morphs.empty();
        }
        if (mirrored) mi.model.m[0] = -1.0f;
        mi.mirrored = mirrored;
        mi.casts = batch.runCount != 0;
        // Said here, where a batch of records is born: not every caller writes instance rows (the virtual shadow pages do not). The
        // records of a variant share every wind value of its renderer.
        batch.sways = wind_moves(mi, calm);
        batches.back().sways = batch.sways;
        if (!plant) continue;
        mi.foliage = true;
        if (!(seen & 1u)) continue;
        // The fade steps: the same instances' draws with their share of dithered-out pixels; their shadows are solid
        // and already in the runs above.
        const MeshItem solid = mi;
        for (std::uint32_t step = 1; step <= kFadeSteps; ++step) {
            if (!(job.plants.steps[std::size_t(v.field)] >> (step - 1) & 1u)) continue;
            MeshBatch fade = batch;
            fade.rep = items.size();
            fade.shadowEnd = std::uint32_t(items.size()) + 1;
            fade.gpu |= step << kStepShift;
            fade.runCount = 0;
            batches.push_back(fade);
            MeshItem& faded = items.emplace_back(solid);
            faded.casts = false;
            faded.lodFade = foliage_fade_amount(int(step));
        }
    }
}

const std::vector<std::uint32_t>& GpuScene::draw_order(const Job& job) const {
    // By the nearest instance of each bucket (of an earlier frame), buckets of one bin in their own order.
    drawn_.resize(buckets_.size());
    std::iota(drawn_.begin(), drawn_.end(), 0u);
    if (job.params.order[1] && job.nearest.size() == buckets_.size())
        std::sort(drawn_.begin(), drawn_.end(), [&](std::uint32_t x, std::uint32_t y) {
            return job.nearest[x] != job.nearest[y] ? job.nearest[x] < job.nearest[y] : x < y;
        });
    return drawn_;
}

bool GpuScene::read_camera_list(Gpu& gpu, std::vector<std::vector<Vec3>>& draws) const {
    const Job* job = nullptr;
    for (const auto& j : buffers_->jobs)
        if (!j->pages && !j->whole && (!job || j->used > job->used)) job = j.get();
    if (!job) return false;
    gpu::Device& device = gpu.device();
    std::vector<std::uint8_t> args, rows;
    if (!device.read_buffer(job->args.buffer, 0, job->zero.size() * 4, args).ok()) return false;
    const std::uint32_t view = main_view(*job);
    draws.clear();
    for (const std::uint32_t i : draw_order(*job)) {
        const Bucket& b = buckets_[i];
        if (!b.parts) continue;
        std::uint32_t count = 0;
        std::memcpy(&count, args.data() + (std::size_t(view * argRows_ + b.firstArg) * 5 + 1) * 4, 4);
        count = std::min(count, b.capacity);
        if (!count) continue;
        if (!device
                 .read_buffer(job->rows.buffer, (std::size_t(view) * rows_ + b.firstRow) * kRowBytes,
                              std::size_t(count) * kRowBytes, rows)
                 .ok())
            return false;
        auto& out = draws.emplace_back(count);
        for (std::uint32_t k = 0; k < count; ++k)  // the 4th column of the row: the model's translation
            std::memcpy(&out[k], rows.data() + std::size_t(k) * kRowBytes + 48, sizeof(Vec3));
    }
    return true;
}

ProbePick GpuScene::record_probes(Entity e) const {
    if (e.index >= slotOf_.size() || slotOf_[e.index] == kNone || slots_[slotOf_[e.index]].entity != e) return {};
    return variants_[slots_[slotOf_[e.index]].variant].refl;
}

bool GpuScene::read_cluster_list(Gpu& gpu, std::vector<std::vector<std::array<std::uint32_t, 2>>>& parts) const {
    const Job* job = nullptr;
    for (const auto& j : buffers_->jobs)
        if (!j->cuts.empty() && (!job || j->used > job->used)) job = j.get();
    if (!job) return false;
    parts.clear();
    gpu::Device& device = gpu.device();
    for (const ClusterCut& cut : job->cuts) {
        if (cut.view != main_view(*job)) continue;
        for (std::size_t p = 0; p < cut.model->parts.size(); ++p) {
            std::vector<std::uint8_t> bytes;
            if (!device.read_buffer(job->passes.ctrl_buffer(), (std::size_t(cut.ctrlBase) + 4 + p) * 4, 4, bytes).ok())
                return false;
            std::uint32_t count = 0;
            std::memcpy(&count, bytes.data(), 4);
            auto& out = parts.emplace_back(std::min(count, cut.listCapacity));
            if (out.empty()) continue;
            const std::size_t at = (std::size_t(cut.listBase) + p * cut.listCapacity) * 8;
            if (!device.read_buffer(job->passes.list_buffer(), at, out.size() * 8, bytes).ok()) return false;
            std::memcpy(out.data(), bytes.data(), out.size() * 8);
        }
    }
    return !parts.empty();
}

bool GpuScene::read_compacted_draws(Gpu& gpu, std::uint32_t& compacted, std::uint32_t& sequential) const {
    compacted = sequential = 0;
    const Job* job = nullptr;
    for (const auto& j : buffers_->jobs)
        if (!j->cuts.empty() && (!job || j->used > job->used)) job = j.get();
    if (!job) return false;
    for (const ClusterCut& cut : job->cuts) {
        if (!cut.triCapacity) continue;
        for (std::size_t p = 0; p < cut.model->parts.size(); ++p) {
            std::vector<std::uint8_t> bytes;
            const std::size_t at = (std::size_t(cut.drawsBase) + p * 10 + 5) * 4;
            if (!gpu.device().read_buffer(job->passes.draws(), at, 12, bytes).ok()) return false;
            std::uint32_t args[3];  // indices, instances, first index
            std::memcpy(args, bytes.data(), sizeof(args));
            if (!args[0] || !args[1]) continue;
            ++(args[2] >= kClusterSequential ? compacted : sequential);
        }
    }
    return true;
}

GpuDrawSlice GpuScene::slice(const Job& job, std::uint32_t batchGpu, std::uint32_t view, std::size_t part) const {
    const std::uint32_t step = batchGpu >> kStepShift;
    batchGpu &= kBucketMask;
    const Bucket& b = buckets_[batchGpu - 1];
    GpuDrawSlice s;
    s.rows = job.rows.buffer;
    s.prevs = job.prevs.buffer;
    s.args = job.args.buffer;
    s.rowOffset = (std::size_t(view) * job.rowsPerView + b.firstRow) * kRowBytes;
    // Only the lists a prepass draws have previous models: the first (or only) one and, after it, the pyramid's second.
    const bool late = job.occlusion && view == late_view(job);
    s.prevOffset = (std::size_t(late ? job.rowsPerView : 0) + b.firstRow) * kPrevBytes;
    s.argsOffset = (std::size_t(view) * job.argsPerView + b.firstArg + step * b.parts + part) * kArgBytes;
    const Variant& v = variants_[(batchGpu - 1) / 8];
    if (!v.clusters || job.whole) return s;
    s.clustered = true;
    const int of = part < v.clusterParts.size() ? v.clusterParts[part] : -1;
    // plan_cuts makes them view by view, and within a view bucket by bucket.
    const std::pair<std::uint32_t, std::uint32_t> wanted{view, batchGpu - 1};
    const auto found = std::lower_bound(job.cuts.begin(), job.cuts.end(), wanted, [](const ClusterCut& c, auto key) {
        return std::pair{c.view, c.bucket} < key;
    });
    if (of >= 0 && found != job.cuts.end() && std::pair{found->view, found->bucket} == wanted) {
        const ClusterCut& cut = *found;
        const ClusterPart& cp = cut.model->parts[std::size_t(of)];
        GpuClusterDraw& d = s.cluster;
        d.data = cut.model->view;
        d.base = cut.model->base;
        d.perPixel = job.cutCamera.pixelsPerUnit / std::max(job.cutCamera.pixelError, 1e-3f);
        d.perspective = job.cutCamera.perspective;
        d.list = job.passes.list();
        d.ctrl = job.passes.ctrl();
        d.rows = job.rows.view;
        d.prevs = job.prevs.view;
        d.instances = cut.instances;
        d.skinned = cut.model->joints != 0;
        if (d.skinned) {
            d.palette = skins_.view();
            d.prevPalette = skins_.previous_view();
        }
        d.a[0] = int(cut.listBase + std::uint32_t(of) * cut.listCapacity);
        d.a[1] = int(cut.ctrlBase + 4 + std::uint32_t(of));
        d.a[2] = int(cut.listCapacity);
        d.a[3] = int(cut.rowBase);
        d.b[0] = int(cut.prevBase);
        d.b[1] = int(cut.model->base + cp.rootsOffset);
        d.b[2] = int(cp.rootsCount);
        s.args = job.passes.draws();
        s.argsOffset = (std::size_t(cut.drawsBase) + std::size_t(of) * 10) * 4;
        d.bucket = cut.bucket;
        if (cut.triCapacity) {
            d.indices = job.passes.index_buffer();
            d.indexedArgsOffset = s.argsOffset + 5 * 4;
        }
    }
    return s;
}

void GpuScene::shadow_boxes(Vec3& bmin, Vec3& bmax, bool& any, Vec3& dmin, Vec3& dmax) {
    if (boxesDirty_) {
        boxesDirty_ = false;
        casterMin_ = receiverMin_ = Vec3{1e30f, 1e30f, 1e30f};
        casterMax_ = receiverMax_ = Vec3{-1e30f, -1e30f, -1e30f};
        anyCaster_ = anyReceiver_ = false;
        for (const Slot& s : slots_) {
            if (s.entity.is_null()) continue;
            if (s.casts) {
                casterMin_ = min(casterMin_, s.lo);
                casterMax_ = max(casterMax_, s.hi);
                anyCaster_ = true;
            }
            if (s.receives) {
                receiverMin_ = min(receiverMin_, s.lo);
                receiverMax_ = max(receiverMax_, s.hi);
                anyReceiver_ = true;
            }
        }
        for (const auto& p : plants_) {
            if (!p || !p->held || p->records.empty()) continue;
            if (p->casts) {
                casterMin_ = min(casterMin_, p->lo);
                casterMax_ = max(casterMax_, p->hi);
                anyCaster_ = true;
            }
            receiverMin_ = min(receiverMin_, p->lo);
            receiverMax_ = max(receiverMax_, p->hi);
            anyReceiver_ = true;
        }
    }
    if (anyCaster_) {
        bmin = min(bmin, casterMin_);
        bmax = max(bmax, casterMax_);
        any = true;
    }
    if (anyReceiver_) {
        dmin = min(dmin, receiverMin_);
        dmax = max(dmax, receiverMax_);
    }
}

void GpuScene::want_textures(Assets& assets, const CameraInfo& camera, int viewHeightPx) {
    // One item a variant, as wide as its records are apart and as big as the biggest: the sharpest mip any of them may ask.
    struct Span {
        Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
        float scale = 0.0f;
    };
    std::vector<Span> spans(variants_.size());
    for (const Slot& s : slots_) {
        if (s.entity.is_null()) continue;
        Span& span = spans[s.variant];
        span.lo = min(span.lo, s.lo);
        span.hi = max(span.hi, s.hi);
        for (int c = 0; c < 3; ++c)
            span.scale =
                std::max(span.scale, length(Vec3{s.model.m[c * 4], s.model.m[c * 4 + 1], s.model.m[c * 4 + 2]}));
    }
    for (const auto& p : plants_) {
        if (!p || !p->held) continue;
        for (const std::uint32_t v : p->variants)
            if (v != kNone) spans[v] = {p->lo, p->hi, p->scale};
    }
    for (std::size_t i = 0; i < variants_.size(); ++i) {
        const Span& span = spans[i];
        if (!(span.scale > 0.0f)) continue;
        const Variant& v = variants_[i];
        const Vec3 centre = (span.lo + span.hi) * 0.5f, half = (span.hi - span.lo) * (0.5f / span.scale);
        MeshItem mi;
        mi.mr = v.mr.get();
        mi.mesh = v.mesh[0];
        mi.tex = v.tex;
        mi.normalTex = v.normalTex;
        mi.material = v.material;
        mi.model.m[0] = mi.model.m[5] = mi.model.m[10] = span.scale;
        mi.model.m[12] = centre.x;
        mi.model.m[13] = centre.y;
        mi.model.m[14] = centre.z;
        mi.bmin = half * -1.0f;
        mi.bmax = half;
        want_mesh_textures(assets, camera, viewHeightPx, mi, true);
    }
}

// Of every scene of the process: who kept something of one list takes no other scene's for it.
static std::uint64_t next_list_version() {
    static std::atomic<std::uint64_t> serial{0};
    return serial.fetch_add(1, std::memory_order_relaxed) + 1;
}

std::uint32_t GpuScene::level_of(const Variant& v, const Mat4& model, const GpuRayLens& lens, std::uint32_t before) {
    const bool bySize = v.mr->lodMode == LodMode::ScreenSize;
    const float dist = length(model.translation() - lens.position) * lens.lodDistanceScale;
    float screen = 0.0f;
    if (bySize) {
        const float scale = std::max({length(Vec3{model.m[0], model.m[1], model.m[2]}),
                                      length(Vec3{model.m[4], model.m[5], model.m[6]}),
                                      length(Vec3{model.m[8], model.m[9], model.m[10]})});
        screen = lod_screen_size(length(v.mesh[0]->bmax - v.mesh[0]->bmin) * scale, dist, lens.view);
    }
    const auto pick = [&](float d, float size) {
        std::uint32_t at = 0;
        float best = bySize ? 3.0e38f : -1.0f;
        for (std::uint32_t k = 1; k < v.levels; ++k) {
            const float t = v.threshold[k];
            if (bySize ? size < t && t <= best : t <= d && t >= best) {
                best = t;
                at = k;
            }
        }
        return at;
    };
    return std::max(pick(dist, screen), std::min(before, pick(dist * 1.05f, screen * 0.95f)));
}

bool GpuScene::page_changes(GpuPageSync& sync, const GpuRayLens& lens, int pixelHeight, bool alphaToCoverage,
                            std::vector<Vec3>& boxes, bool sway, const GpuPlantView* plants) {
    sync_sway();
    logAsked_ = build_;
    hide_undeclared();
    const std::uint64_t end = logBase_ + log_.size() / 2;
    const bool all = sync.started && (sync.cursor < logBase_ || sync.cursor > end ||
                                      sync.alphaToCoverage != alphaToCoverage || sync.pixelError != pixelError_);
    const bool fresh = !sync.started || all;  // nothing of `sync` says what the pages hold
    if (fresh) {
        sync.levels.clear();
        sync.models.clear();
    } else {
        boxes.insert(boxes.end(), log_.begin() + std::ptrdiff_t((sync.cursor - logBase_) * 2), log_.end());
    }
    // What the log does not say: the clusters and textures the shadows are drawn from, and the levels the camera picks.
    std::vector<char> arrived(variants_.size(), 0);
    bool any = false, pickable = false;
    sync.models.resize(variants_.size());
    for (std::size_t i = 0; i < variants_.size(); ++i) {
        const Variant& v = variants_[i];
        GpuPageSync::Model now{};
        if (v.live) {
            now = {v.serial, v.clusters ? v.clusters->serial : 0, v.clusters ? v.clusters->loads : 0};
            // By variant, not by record: there are few of them.
            // Only a cut part's shadow samples its textures (the engine's clip program; a custom material with a
            // shadow program of its own stays on the CPU path): another mip of an opaque one changes no page.
            bool cut = false;
            for (std::uint32_t k = 0; k < v.levels && !v.material; ++k)
                for (const SubMesh& p : v.mesh[k]->parts) cut = cut || p.alphaClip;
            if (cut) {
                now.views = v.tex ? v.tex->view.id : 0u;
                for (std::uint32_t k = 0; k < v.levels; ++k)
                    for (const SubMesh& p : v.mesh[k]->parts)
                        now.views = mix(now.views, p.texture ? p.texture->view.id : 0u);
            }
        }
        GpuPageSync::Model& was = sync.models[i];
        if (!fresh && was.variant == now.variant &&
            (was.serial != now.serial || was.loads != now.loads || was.views != now.views))
            arrived[i] = 1, any = true;
        was = now;
        pickable = pickable || (v.live && (v.levels > 1 || v.clusters));
    }
    const bool lensMoved =
        lens.position.x != sync.lens.position.x || lens.position.y != sync.lens.position.y ||
        lens.position.z != sync.lens.position.z || lens.lodDistanceScale != sync.lens.lodDistanceScale ||
        lens.view.perspective != sync.lens.view.perspective || lens.view.fovY != sync.lens.view.fovY ||
        lens.view.halfHeight != sync.lens.view.halfHeight || pixelHeight != sync.pixelHeight;
    const bool pick = pickable && (fresh || lensMoved || sync.content != rayContent_);
    if (pick || any) {
        sync.levels.resize(slots_.size());
        for (std::size_t s = 0; s < slots_.size(); ++s) {
            const Slot& slot = slots_[s];
            if (slot.entity.is_null()) continue;
            const Variant& v = variants_[slot.variant];
            bool changed = arrived[slot.variant] != 0;
            if (pick) {
                GpuPageSync::Level& was = sync.levels[s];
                const bool same = was.generation == slot.generation;
                int level = 0;
                if (v.clusters) {
                    const Vec3& p = lens.position;
                    const Vec3 closest{std::clamp(p.x, slot.lo.x, slot.hi.x), std::clamp(p.y, slot.lo.y, slot.hi.y),
                                       std::clamp(p.z, slot.lo.z, slot.hi.z)};
                    const float pixel =
                        lod_view_height(lens.view, length(p - closest)) / float(std::max(pixelHeight, 1));
                    const float fine = std::log2(std::clamp(pixel, 1.0e-6f, 1.0e9f));
                    level = int(std::floor(fine));
                    // Kept a quarter past its range: a camera that trembles on the boundary redraws nothing.
                    if (same && fine > float(was.level) - 0.25f && fine < float(was.level) + 1.25f) level = was.level;
                } else if (v.levels > 1) {
                    level = int(level_of(v, slot.model, lens, same ? std::uint32_t(was.level) : 0u));
                }
                changed = changed || (!fresh && same && level != was.level);
                was = {slot.generation, std::int16_t(level)};
            }
            if (changed && slot.casts) {
                boxes.push_back(slot.lo - Vec3{slot.pad, slot.pad, slot.pad});
                boxes.push_back(slot.hi + Vec3{slot.pad, slot.pad, slot.pad});
            }
        }
    }
    // Once more after sway is switched off, so those pages lose the shape they had.
    if (sway || (!fresh && sync.sway)) {
        for (const auto& [key, c] : swayCells_) {
            const Vec3& p = lens.position;
            if (lens.view.perspective) {
                const Vec3 closest{std::clamp(p.x, c.lo.x, c.hi.x), std::clamp(p.y, c.lo.y, c.hi.y),
                                   std::clamp(p.z, c.lo.z, c.hi.z)};
                if (length(p - closest) > kSwayRedrawDistance) continue;
            } else {
                // How far the camera stands says nothing of what it shows: the cells within the view's half diagonal of
                // its axis, at most the same distance.
                const Vec3 from = (c.lo + c.hi) * 0.5f - p;
                const float off = length(from - lens.forward * dot(from, lens.forward)) - length(c.hi - c.lo) * 0.5f;
                const float covered = lens.view.halfHeight * std::sqrt(1.0f + lens.aspect * lens.aspect);
                if (off > std::min(covered, kSwayRedrawDistance)) continue;
            }
            boxes.push_back(c.lo);
            boxes.push_back(c.hi);
        }
    }
    // Foliage: its sway near the lens, and the chunks where a distance it draws by (the next level, the end of the
    // fade) passed as the lens moved. Its records are not walked.
    const bool stepped = fresh || length(lens.position - sync.plantsAt) >= 1.0f;
    const float scale = plants ? plants->distanceScale : sync.plantDistance;
    const float density = plants ? plants->density : sync.plantDensity;
    // Other plants are in the pages with another density or other distances: every field's chunks are drawn again.
    const bool thinned = !fresh && (scale != sync.plantDistance || density != sync.plantDensity);
    sync.plantDistance = scale;
    sync.plantDensity = density;
    for (const auto& p : plants_) {
        if (!p || !p->held || !p->casts) continue;
        for (const auto& chunk : p->chunks) {
            const auto box = p->reach(chunk);
            const Vec3 closest{std::clamp(lens.position.x, box.first.x, box.second.x),
                               std::clamp(lens.position.y, box.first.y, box.second.y),
                               std::clamp(lens.position.z, box.first.z, box.second.z)};
            const bool swaying =
                p->swaying && (sway || (!fresh && sync.sway)) && length(lens.position - closest) <= kSwayRedrawDistance;
            bool crossed = false;
            if (stepped && !fresh) {
                const auto passes = [&](const Vec3& from) {
                    const Vec3 centre = (chunk.first + chunk.second) * 0.5f;
                    const float half = length(chunk.second - chunk.first) * 0.5f, d = length(centre - from);
                    for (const float ring : {p->params.lodDistance * scale, p->params.fadeEnd * scale})
                        if (ring >= d - half && ring <= d + half) return true;
                    return false;
                };
                crossed = passes(lens.position) || passes(sync.plantsAt);
            }
            if (swaying || crossed || thinned) {
                boxes.push_back(box.first);
                boxes.push_back(box.second);
            }
        }
    }
    if (stepped) sync.plantsAt = lens.position;
    sync.sway = sway;
    sync.started = true;
    sync.cursor = end;
    sync.content = rayContent_;
    sync.lens = lens;
    sync.pixelHeight = pixelHeight;
    sync.alphaToCoverage = alphaToCoverage;
    sync.pixelError = pixelError_;
    return !all;
}

const GpuRayScene& GpuScene::ray_records(const GpuRayLens* lens) {
    static_assert(GpuRayScene::kRayLevels == kLevels);
    if (!rayList_) rayList_ = std::make_unique<GpuRayScene>();
    GpuRayScene& out = *rayList_;
    const bool lensed = lens != nullptr;
    const bool structure = listStructure_ != rayStructure_ || lensed != rayLensed_;
    const bool content = listContent_ != rayContent_;
    bool lensMoved = false;
    if (lensed && rayLensed_)
        lensMoved = lens->position.x != rayLens_.position.x || lens->position.y != rayLens_.position.y ||
                    lens->position.z != rayLens_.position.z || lens->lodDistanceScale != rayLens_.lodDistanceScale ||
                    lens->view.perspective != rayLens_.view.perspective || lens->view.fovY != rayLens_.view.fovY ||
                    lens->view.halfHeight != rayLens_.view.halfHeight;
    listStructure_ = rayStructure_;
    listContent_ = rayContent_;
    rayLensed_ = lensed;
    if (lensed) rayLens_ = *lens;
    // The records point into the slots: a place or a tint that changed is read from there, without another walk.
    if (!structure && !(rayLods_ && (content || lensMoved))) {
        if (content) out.version = next_list_version();
        return out;
    }

    std::vector<MeshItem>& groups = out.groups;
    std::vector<GpuRayRecord>& records = out.records;
    groups.assign(variants_.size() * kLevels, {});
    records.clear();
    records.reserve(live_);
    out.used.clear();
    rayLods_ = false;
    bool levels = false;
    std::vector<char> named(groups.size(), 0);
    const auto fill = [&](std::uint32_t variant, std::uint32_t level) {
        MeshItem& mi = groups[variant * kLevels + level];
        if (mi.mesh) return;
        const Variant& v = variants_[variant];
        mi.mr = v.mr.get();
        mi.mesh = v.mesh[level];
        mi.tex = v.tex;
        mi.normalTex = v.normalTex;
        mi.material = v.material;
        mi.paramsHash = v.paramsHash;
    };
    for (Slot& slot : slots_) {
        if (slot.entity.is_null()) continue;
        ++rayWalked_;
        const Variant& v = variants_[slot.variant];
        std::uint32_t level = 0;
        // Clusters win over `lods`.
        if (lens && v.levels > 1 && !v.clusters) {
            rayLods_ = true;
            level = level_of(v, slot.model, *lens, slot.rayLevel);
        }
        levels = levels || level != slot.rayLevel;
        slot.rayLevel = std::uint8_t(level);
        fill(slot.variant, 0);
        fill(slot.variant, level);
        const std::uint32_t group = slot.variant * kLevels + level;
        named[group] = 1;
        records.push_back({&slot.model, slot.mr, slot.entity, group});
    }
    for (std::uint32_t g = 0; g < named.size(); ++g)
        if (named[g]) out.used.push_back(g);
    // The camera alone moved and no record took another level: the list says what it said.
    if (structure || content || levels) out.version = next_list_version();
    return out;
}

bool same_mesh_renderer(const MeshRenderer& a, const MeshRenderer& b) {
    // tint is left out on purpose.
    return a.mesh == b.mesh && a.displacementMap == b.displacementMap &&
           a.displacementChannel == b.displacementChannel && a.displacementScale == b.displacementScale &&
           a.displacementMiddle == b.displacementMiddle && a.displacementError == b.displacementError &&
           a.texture == b.texture && a.normalMap == b.normalMap && a.normalScale == b.normalScale &&
           a.color == b.color && a.metallic == b.metallic && a.roughness == b.roughness && a.emissive == b.emissive &&
           a.emissiveStrength == b.emissiveStrength && a.unlit == b.unlit && a.castShadows == b.castShadows &&
           a.receiveShadows == b.receiveShadows && a.uvScale == b.uvScale && a.material == b.material &&
           a.materialParams == b.materialParams && a.materialColors == b.materialColors && a.materials == b.materials &&
           a.lods == b.lods && a.instances == b.instances && a.instanceBounds == b.instanceBounds &&
           a.lightmapScale == b.lightmapScale && a.contributeGI == b.contributeGI && a.receiveGI == b.receiveGI &&
           a.probeAnchor == b.probeAnchor && a.clearcoat == b.clearcoat &&
           a.clearcoatRoughness == b.clearcoatRoughness && a.sheenColor == b.sheenColor &&
           a.sheenRoughness == b.sheenRoughness && a.anisotropy == b.anisotropy &&
           a.anisotropyRotation == b.anisotropyRotation && a.hair == b.hair && a.hairShift == b.hairShift &&
           a.hairSecondaryShift == b.hairSecondaryShift && a.hairSecondaryColor == b.hairSecondaryColor &&
           a.hairWrap == b.hairWrap && a.hairFlowMap == b.hairFlowMap && a.leafTransmission == b.leafTransmission &&
           a.leafTransmissionColor == b.leafTransmissionColor && a.leafBacklightFalloff == b.leafBacklightFalloff &&
           a.specular == b.specular && a.ior == b.ior && a.transmission == b.transmission &&
           a.thickness == b.thickness && a.attenuationColor == b.attenuationColor &&
           a.attenuationDistance == b.attenuationDistance && a.volumePriority == b.volumePriority &&
           a.solidShadow == b.solidShadow && a.translucentShadow == b.translucentShadow &&
           a.cutoutShadow == b.cutoutShadow && a.subsurface == b.subsurface &&
           a.subsurfaceRadius == b.subsurfaceRadius && a.subsurfaceColor == b.subsurfaceColor &&
           a.receiveDecals == b.receiveDecals && a.decalLayer == b.decalLayer && a.lightChannels == b.lightChannels &&
           a.weatherResponse == b.weatherResponse && a.windStrength == b.windStrength &&
           a.windFrequency == b.windFrequency && a.sceneWind == b.sceneWind && a.branchWind == b.branchWind &&
           a.leafWind == b.leafWind && a.windStiffness == b.windStiffness && a.lodMode == b.lodMode &&
           a.lodCrossFade == b.lodCrossFade && a.impostor == b.impostor && a.impostorDistance == b.impostorDistance &&
           a.vertexSnap == b.vertexSnap && a.affine == b.affine && a.filter == b.filter &&
           a.colorDepth == b.colorDepth && a.colorDither == b.colorDither && a.inGroundTexture == b.inGroundTexture &&
           a.groundBlend == b.groundBlend;
}

}  // namespace fa::render
