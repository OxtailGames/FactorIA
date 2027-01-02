// The acceleration structures of the scene (M79 P1s; docs/design/ARCHITECTURE_RT_SCENE.md): one BLAS for every submesh of every mesh
// asset the frame draws, one TLAS rebuilt every frame from the drawn mesh instances, and the buffer of per-instance records the ray query
// kernels read (rt_records.h). Written against fa::gpu only: it runs on the RecordingDevice, and on D3D12, Vulkan and Metal where their
// packages have brought the calls.
//
// A frame, in the order the renderer calls it (all on the render thread):
//   configure()      the settings or the device changed (main thread, between frames): turns the scene on or off
//   begin_frame()    the frame starts: the compaction answers of the frames before arrive, compacted BLASes replace the originals
//   collect()        the main camera's job has gathered its mesh items: the instances of the TLAS are chosen (cap, LOD, skipped kinds), the
//                    BLASes they need are made (the memory; nothing is built yet); a skinned item gets a BLAS of its own (M79 P1k)
//   record()         the frame graph pass "rt-accel": skins the skinned instances (one compute pass), builds the new BLASes, refits the
//                    skinned ones, asks for the compacted size of the static ones, copies the ones whose compacted size came back, writes
//                    the records and builds the TLAS
//   forget()         a mesh asset's buffers are about to go: its BLASes are freed, and its ray proxy
//   set_ray_detail() before collect(): a model drawn as clusters is traced as a coarse cut of them (ray_proxy.h)
//   shift()          the floating origin moved: what is kept in world space moves with it
//   release()        ray tracing was turned off, or the renderer shuts down: everything is freed
// With the scene off (never configured, or released) every call is a branch and returns: no buffer, no BLAS, no work.
#pragma once

#include <algorithm>
#include <cstdint>
#include <functional>
#include <map>
#include <span>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/math.h"
#include "gpu/device.h"
#include "ray_proxy.h"
#include "light_grid_scene.h"
#include "mesh_batch.h"
#include "morph.h"
#include "rt_records.h"
#include "rt_surfaces.h"

namespace fa::render {

struct MeshAsset;

struct MaterialAsset;
// A traced item whose material has a surface() a ray hit could run (rt_custom_passes.h). The pointers are valid during
// the planCustom call only.
struct RtCustomUse {
    MaterialAsset* material = nullptr;
    const Json* overrides = nullptr;  // MeshRenderer.materialParams
    std::size_t paramsHash = 0;       // of the overrides, the instanced params left out (MeshItem::paramsHash)
    float dist = 0.0f;                // to the main camera
    int slot = -1;                    // out: the material pass of this item (-1: none, its hits keep the constants)
    std::uint32_t firstRow = 0;       // out: the first row of its values
};

// What the last collect() / record() did, in units of counts (never of time).
struct RtSceneStats {
    std::uint32_t candidates = 0;      // mesh items the main camera's job offered
    std::uint32_t instances = 0;       // instances of the TLAS (records written)
    std::uint32_t droppedOverCap = 0;  // the farthest items left out because the scene holds more than `cap`
    std::uint32_t skippedSkinned =
        0;  // skinned instances left out: over the skinned budget (kMaxSkinnedVertices, kRtSkinMaxPartVertices) or no skinning program
    std::uint32_t skippedImpostor = 0;  // cards of an impostor: the entity is not traced while it is one
    std::uint32_t skippedBaked = 0;     // agents of a crowd drawn with a baked clip (M115.2): not traced, one warning
    std::uint32_t skippedTerrain = 0;   // nodes of a Terrain
    std::uint32_t skippedFading = 0;    // the level fading out of a LOD cross-fade (the level fading in is traced)
    std::uint32_t skippedGpuDriven =
        0;  // a mesh drawn from compute buffers: the instances are where the buffer puts them, unknown here
    std::uint32_t skippedUntraceable =
        0;  // a mesh with no vertex buffer a build can read (a placeholder), or with no triangle
    std::uint32_t skippedNoBlas = 0;  // instances whose BLAS failed or waits for a later frame's build budget
    // M79-P2a-2: the parts that cast a shadow (MeshRenderer.castShadows) in the scene's candidates that the ray traced sun shadow does NOT see this
    // frame: terrain nodes, impostor cards, GPU-driven meshes, untraceable parts, skinned parts over the budget, the farthest over the cap, parts
    // whose BLAS fails or waits for its build, and the cutout (alpha-tested) parts, which are in the TLAS but never commit a hit (the kernel has no
    // alpha texture). A count of parts, but only whether it is zero matters: the lit pass then takes the cascades' shadow too (min), so none of
    // them loses its shadow (docs/design/ARCHITECTURE_RT_EFFECTS.md, "No caster loses its shadow").
    std::uint32_t untracedCasters = 0;
    std::uint32_t tintCasters =
        0;  // parts that cast a tinted shadow (kRtMaskTint): 0 without glass, or while set_tint_shadows is off
    std::uint32_t tintVolumes = 0;    // those that are volumes (a thickness above 0): a shadow ray may start inside one
    std::uint32_t solidGlass = 0;     // parts that would be tintCasters but for set_tint_shadows(false)
    std::uint32_t blasLive = 0;       // BLASes alive
    std::uint32_t blasBuilt = 0;      // BLASes built by the last record()
    std::uint32_t blasCompacted = 0;  // compaction copies the last record() made
    std::uint64_t blasBytes = 0;      // acceleration structure memory of the BLASes
    std::uint64_t tlasBytes = 0;      // acceleration structure memory of the TLAS
    std::uint32_t cap = 0;            // instances the scene may hold
    // The models traced as a coarse cut of their clusters (ray_proxy.h): instances that do, the largest error of their
    // cuts in world units, and the triangles of the proxies held against those of the models they stand for.
    std::uint32_t proxyInstances = 0;
    float proxyError = 0.0f;
    std::uint64_t proxyTriangles = 0;
    std::uint64_t proxySourceTriangles = 0;
    // The skinned meshes (rt_scene_skin.cpp):
    std::uint32_t skinnedInstances = 0;
    std::uint32_t skinnedDispatches = 0;  // skinning dispatches the last record() made (one per skinned BLAS)
    std::uint32_t skinnedBuilds =
        0;  // skinned BLASes built from scratch by the last record() (first, periodic or extent rebuild)
    std::uint32_t skinnedRefits = 0;    // skinned BLASes refitted by the last record()
    std::uint64_t skinnedVertices = 0;  // vertices the last record() skinned
    // Morph targets (M108.1): the skinned path also carries parts blended by MorphWeights (a morph-only part has no joints).
    std::uint32_t morphedInstances =
        0;  // BLASes of the last record() that blend morph targets (counted after every budget, plan_skin)
    std::uint64_t morphBytes = 0;  // memory of the morph delta buffers alive (kMaxMorphBytes at most)
    // What hits can read (M125, set_surfaces; 0 while it is off):
    std::uint32_t surfaceInstances = 0;  // surface records written
    std::uint64_t surfaceBytes = 0;      // the geometry buffer
    std::uint64_t surfaceUsedBytes = 0;  // of it, up to the last word in use
};

class RtScene {
public:
    // The most BLAS builds one frame records (a deterministic work count: a scene with more waits for the next frames).
    static constexpr std::uint32_t kMaxBuildsPerFrame = 256;
    // The compacted sizes in flight at once (8 bytes each in one buffer); a BLAS with no free slot is simply not compacted.
    static constexpr std::uint32_t kSizeSlots = 4096;
    // The skinned meshes (docs/design/ARCHITECTURE_RT_SCENE.md, "Skinned meshes"): the vertices skinned in one frame, a deterministic work count (the
    // nearest instances to the main camera stay; the rest are not traced, with one warning).
    static constexpr std::uint64_t kMaxSkinnedVertices = 1ull << 22;
    static constexpr std::uint32_t kMaxSkinnedInstances = 4096;  // and the instances (a palette each: 48 bytes a joint)
    // A skinned BLAS is refitted every frame and built from scratch again every this many frames (a refit keeps the tree of the first pose, which
    // gets worse the more the mesh moves from it), and when the extent of its bones jumps by more than kSkinExtentJump of the largest side of
    // the box it was built for (a teleport of a bone, a new animation: the refit alone would trace a wrong tree).
    static constexpr std::uint32_t kSkinRebuildFrames = 60;
    static constexpr std::uint32_t kSkinRebuildSpread =
        16;  // the rebuilds due are spread over this many frames (by BLAS id)
    static constexpr float kSkinExtentJump = 0.35f;
    // The scratch memory the builds of the skinned BLASes of one frame get side by side (builds past it share the start, which the backend
    // serializes): 64 MiB.
    static constexpr std::uint64_t kSkinScratchBytes = 64ull << 20;
    // The memory of the morph delta buffers (the position deltas of the targets a part holds, 12 bytes per target and vertex, one buffer per
    // part of a mesh asset that was traced morphed): 256 MiB. A part whose buffer would go past it is traced without its morph blend, with one
    // warning (a deterministic count: a morph-only part makes its buffer in collect, in item order; a part with joints in
    // plan_skin, in BLAS id order; a buffer made this frame for an item the skinned budgets then cut is released in the same frame, so
    // it holds no memory, but while it lived it counted against the budget of the items after it).
    static constexpr std::uint64_t kMaxMorphBytes = 256ull << 20;
    // The frames a part's delta buffer lives with no morphed instance asking for it (the weights went back to 0, the entity left): then it is
    // released and its memory leaves morphBytes (a deterministic frame count, not time).
    static constexpr std::uint64_t kMorphIdleFrames = 600;
    static constexpr std::size_t kMorphNameCacheMax =
        4096;  // cached name mappings (past it the ones not used in the last two frames go, like the renderer's)

    RtScene() = default;
    ~RtScene();
    RtScene(const RtScene&) = delete;
    RtScene& operator=(const RtScene&) = delete;

    // The scene works on `device` with at most `maxInstances` instances (the setting; the device's own limit lowers it). `on` false
    // frees everything. Calling it again with what it has is free. A device that cannot trace leaves the scene off (the renderer says why).
    // Returns whether the scene is on afterwards.
    bool configure(gpu::Device* device, bool on, std::uint32_t maxInstances);
    bool active() const { return device_ != nullptr; }
    std::uint32_t cap() const { return cap_; }

    // See the header comment. `commit` makes the work recorded so far reach the GPU before a read-back (Gpu::commit_frame + note_commit);
    // it is called only when a read is about to be asked for. `headless`: a read-back is waited for (the result never depends on the GPU's speed).
    void begin_frame(bool headless, const std::function<void()>& commit);
    // The items of the main camera's job (every item: the ones outside the view count, a ray may hit them). `camera` is where the nearest-first
    // cap measures from; `linear` the scene's colour space (to_scene).
    // A new frame graph starts (Renderer::begin_frame_graph): nothing is collected for it yet.
    void begin_graph() { collected_ = false; }
    // `gpu`: the meshes the GPU scene holds instead of a list, opaque all of them; the instances of a group are made once
    // and copied for each of its records. A frame whose records and items say what the last one's did reads no record:
    // its instances and its TLAS stay (not while something is skinned, a custom material is traced, or over the cap,
    // which the camera decides). When only the lists change (a skinned character among still meshes) the records' items
    // and their instances are kept too, and the lists' alone are made again, unless a record is skinned or has a custom
    // material, or the whole does not fit the cap.
    void collect(const std::vector<MeshItem>& opaque, const std::vector<MeshItem>& blended, const Vec3& camera,
                 bool linear, const GpuRayScene* gpu = nullptr);
    std::uint64_t records_walked() const { return walked_; }  // by every collect() so far (tests)
    bool still() const { return still_; }                     // the last collect() found the frame before's (tests)
    // Whether `p` (world) is in the box of a closed glass volume of the last collect(): the kernels then have to find out which
    // volumes hold the camera before their rays start. A box is larger than its mesh, so true only says "perhaps".
    bool inside_volume(const Vec3& p) const;
    // Writes into the records of the items that glow which lights of the grid they are (emissive w: the first + 1,
    // attenuation w: how many; kRtFlagGridEmitter). An item left as 0 is never taken as a light of the grid by a ray, so what
    // the grid cannot sample whole is only found by the path. After collect() and the grid's submit(), before record().
    void mark_grid_emitters(const std::vector<render::GridGlow>& glows);
    // Whether collect() ran since begin_frame().
    bool collected() const { return collected_; }
    // The items of the last collect() that can be in the TLAS (the kinds the scene leaves out, a mesh with no triangle and the ones over the cap are
    // not counted). Known at plan time, while the TLAS is built later in the graph: 0 means this frame's TLAS will have no instance.
    // A job planned before the main camera's collect() of this frame gets the last collect()'s count (the scene of the frame before), never 0.
    std::uint32_t traceable_items() const {
        return collected_ ? std::uint32_t(items_.size() + recordItems_.size()) : lastTraceable_;
    }
    // The frame graph pass: records on `list` (outside any pass). Does nothing without instances.
    void record(gpu::CommandList& list);
    void forget(const MeshAsset* mesh);
    void shift(const Vec3& offset);
    void release();

    // What the effects of later packages read: the TLAS (invalid until the first frame with an instance), the record buffer (the instance
    // with customIndex i is record i), the number of instances of the last collect().
    gpu::AccelStructure tlas() const { return tlasBuilt_ ? tlas_ : gpu::AccelStructure{}; }
    gpu::Buffer records_buffer() const { return tlasBuilt_ ? recordsBuffer_ : gpu::Buffer{}; }
    std::uint32_t instance_count() const { return tlasBuilt_ ? tlasInstances_ : 0; }
    const RtSceneStats& stats() const { return stats_; }
    // The share of a clustered model's triangles its ray proxy holds at most; 1 or more: every mesh is traced whole. A
    // change drops the proxies made so far. `wholeNow` (the path tracer, the reference) traces whole meshes while it
    // lasts and keeps the proxies.
    void set_ray_detail(float share, bool wholeNow, const ImportLimits& limits);
    // Proxies the last frame asked for that jobs are still making (or that wait for their upload): the picture is not
    // still. wait_proxies() blocks until the jobs are done; the next collect() uploads what they made.
    bool proxies_loading() const { return proxiesPending_ > 0; }
    void wait_proxies() const { proxies_.wait(); }
    // M79-P5a: what the path tracer asks to know whether the picture it accumulates is still the scene's: a hash of the instances of the last
    // record() (their transforms, masks, BLAS ids and records; a frame with a skinned instance never repeats). It is only computed while
    // `set_track_changes(true)` (the cost is one pass over the frame's instances, so the scene is free of it otherwise); 0 without instances.
    // QualityLimits::maxActiveMorphTargets: the targets one part blends in the BLAS, like the main pass (the renderer sets it every frame).
    void set_max_morph_targets(int n) { maxMorphTargets_ = std::clamp(n, 1, kMorphMaxActive); }
    // QualityLimits::maxSkinInfluences: the influences a SkinVertexWide part blends, like the main pass (4 or 8).
    void set_max_skin_influences(int n) { maxSkinInfluences_ = skin_influence_limit(n); }
    // Tests: a smaller budget for the morph delta buffers (kMaxMorphBytes by default).
    void set_morph_budget_for_test(std::uint64_t bytes) { morphBudget_ = bytes; }
    // Tests: the frames an idle delta buffer lives (kMorphIdleFrames by default), and a storage buffer range limit instead of the device's.
    void set_morph_idle_frames_for_test(std::uint64_t frames) { morphIdleFrames_ = frames; }
    void set_storage_range_for_test(std::uint64_t bytes) { storageRangeTest_ = bytes; }
    void set_track_changes(bool on) { trackChanges_ = on; }
    // M125: what hits can read (rt_surfaces.h): the surface records and the geometry buffer beside the records above, for a
    // kernel that shades with the surface's own data. Off by default; while off there is no buffer and no copy.
    void set_surfaces(bool on) {
        if (on != wantSurfaces_) settled_ = false, front_ = 0;
        wantSurfaces_ = on;
        surfaces_.configure(device_, on);
    }
    const RtSurfaces& surfaces() const { return surfaces_; }
    // M125: transmissive casters take kRtMaskTint (the shadow kernels walk through them) instead of casting solid shadows.
    // Off by default: the renderer turns it on where rt_shadow_tint has code for the backend.
    void set_tint_shadows(bool on) { tintShadows_ = on; }
    // M125: after collect(), on the lists it was given and before anything moves or drops an item: sets MeshItem::rtGlass on
    // the parts whose coloured shadow the rays make this frame (transmissive casters the structure holds).
    void mark_glass(std::vector<MeshItem>& opaque, std::vector<MeshItem>& blended) const;
    RtSurfaces& surfaces() { return surfaces_; }  // RtSurfaces::bind makes its views on first use
    void set_surface_look(const Retro3dLook& scene) { surfaces_.set_look(scene); }
    void set_surface_budget_for_test(std::uint64_t bytes) {
        surfaces_.set_budget_for_test(bytes);
        settled_ = false;
        front_ = 0;
    }
    std::uint64_t content_hash() const { return contentHash_; }

    // The custom materials whose surface() runs at the hits: fills slot and firstRow of each use and appends the values its
    // pass reads (4 floats a row). Set by the renderer; asked for at the end of collect() while the surfaces are on.
    std::function<void(std::vector<RtCustomUse>&, std::vector<float>& values)> planCustom;
    // The material passes the last collect() planned, 0 before the collect() of this frame.
    int custom_passes() const { return collected_ ? customPasses_ : 0; }
    // The rows the `_custom` kernels read (rt_custom.hlsli): invalid until a record() of a frame with passes wrote them.
    gpu::View custom_rows_view() const { return customRowsReady_ ? customRowsView_ : gpu::View{}; }

    // The compute pipeline of the skinning kernel (rt_skin.glsl: slots in rt_skin.h), asked for in every frame that skins (the handle is never
    // kept: the renderer's pipeline cache destroys an idle one). The renderer makes it on first use; without it (or without compute shaders) the skinned instances are not traced.
    std::function<gpu::Pipeline()> skinKernel;

    // For the tests: the instances and records of the last collect() (after the cap and the filter of record()), and the records of the
    // frame before (the world-space cache shift() moves).
    struct FrameInstance {
        gpu::AccelInstance instance;
        RtInstanceRecord record;
        RtSurfaceRecord surface{};  // with set_surfaces
        std::uint32_t blasId = 0;
        std::uint32_t entityId = 0;  // Entity::bits() truncated, for a test to find its entity
    };
    const std::vector<FrameInstance>& frame_instances() const { return frame_; }
    const std::vector<RtInstanceRecord>& previous_records() const { return previous_; }
    // Live BLAS ids of a mesh asset, in part order (0 = a part with none), and the state names ("pending", "built", "queried", "reading",
    // "compact-pending", "swap", "compacted", "failed") of every BLAS, for a test.
    std::vector<std::uint32_t> blas_ids_of(const MeshAsset* mesh) const;
    std::string blas_state(std::uint32_t id) const;
    // The buffer the skinning kernel writes the positions of a skinned instance's BLAS into (invalid for a static one or a BLAS that is gone).
    gpu::Buffer skinned_positions_of(std::uint32_t id) const {
        auto it = blas_.find(id);
        return it == blas_.end() ? gpu::Buffer{} : it->second.positions;
    }
    bool blas_has_asset(const MeshAsset* mesh) const { return meshes_.count(mesh) != 0; }
    // The structure of a live BLAS (invalid for one that is gone), and how many are waiting to be destroyed, for a test.
    gpu::AccelStructure blas_structure(std::uint32_t id) const {
        const auto it = blas_.find(id);
        return it == blas_.end() ? gpu::AccelStructure{} : it->second.structure;
    }
    std::size_t retired_count() const { return graveyard_.size(); }
    // Tests: lower the builds of a frame (kMaxBuildsPerFrame by default) to see a scene whose rebuilds outnumber the budget without
    // thousands of instances; the frame count and the frame of a BLAS's last full build.
    void set_builds_per_frame(std::uint32_t n) { buildsPerFrame_ = std::min(n, kMaxBuildsPerFrame); }
    std::uint64_t frame_counter() const { return frameCounter_; }
    std::uint64_t blas_built_frame(std::uint32_t id) const {
        const auto it = blas_.find(id);
        return it == blas_.end() ? 0 : it->second.builtFrame;
    }

private:
    enum class State : std::uint8_t { Pending, Built, Queried, Reading, CopyPending, Swap, Compacted, Failed };
    struct Blas {
        std::uint32_t id = 0;
        State state = State::Pending;
        gpu::AccelStructure structure{};
        gpu::AccelStructure compact{};  // CopyPending / Swap: the smaller one the original is copied into
        std::uint64_t size = 0;
        std::uint64_t buildScratch = 0;
        std::uint64_t compactedSize = 0;
        std::int32_t slot = -1;
        gpu::AccelTriangles triangles{};
        std::string label;
        // A skinned instance's own BLAS (never compacted, built with allowUpdate): refitted every frame from `positions`, which the skinning
        // kernel writes. `skinned` covers a part blended by morph targets too (with or without joints).
        bool skinned = false;
        std::uint32_t outStride = 3;  // skinned: the floats per vertex of `positions` (rt_skin.h)
        std::uint64_t entity = 0;
        const MeshAsset* mesh = nullptr;
        std::uint32_t part = 0;
        std::uint64_t signature = 0;  // the mesh's signature and version when it was made
        std::uint32_t vertexCount = 0;
        gpu::Buffer positions{};
        gpu::View outView{};
        std::uint64_t updateScratch = 0;
        std::uint64_t seen = 0;        // the frameCounter_ of the last collect() that kept an instance of it
        std::uint64_t builtFrame = 0;  // the frameCounter_ of the last full build
        Vec3 builtMin{0, 0, 0}, builtMax{0, 0, 0};      // the bone extent at that build
        std::vector<std::pair<int, float>> builtMorph;  // the (target, weight) list at that build
    };
    // The storage views of a skinned part's source buffers (made on first use, freed with the mesh entry). A part with morph targets also has
    // the buffer of their position deltas (`deltas`, made from `morph` when a morphed instance is first traced).
    struct SkinSource {
        gpu::Buffer vb{}, skinVb{};
        gpu::View vbView{}, skinView{};
        const MorphData* morph = nullptr;
        int morphTargets = 0;
        gpu::Buffer deltas{};
        gpu::View deltaView{};
        std::uint64_t deltaBytes = 0;
        int deltaFlags = 0;  // kRtSkinFlagDelta* the buffer holds beside the positions
        int askedFlags = 0;  // ... and the ones asked for when it was made (a budget may leave them out)
        std::uint64_t madeFrame =
            0;  // the frameCounter_ that made `deltas` (prepare_skinned returns it when the item is cut)
        std::uint64_t lastMorphFrame = 0;  // the frameCounter_ of the last morph_source() that answered true for it
    };
    struct SkinKey {
        std::uint64_t entity = 0;
        const MeshAsset* mesh = nullptr;
        std::uint32_t part = 0;
        bool operator<(const SkinKey& o) const {
            if (entity != o.entity) return entity < o.entity;
            if (mesh != o.mesh) return std::less<const MeshAsset*>()(mesh, o.mesh);
            return part < o.part;
        }
    };
    struct MeshEntry {
        std::uint64_t version = 0;
        std::uint64_t signature = 0;      // the buffers of the parts (their ids): a change of any rebuilds the BLASes
        std::vector<std::uint32_t> blas;  // per part; 0 = none
        std::vector<std::uint8_t> untraceable;  // per part: 1 = nothing a build can read
        std::vector<SkinSource> sources;        // per part, once a skinned instance of it was traced
        std::uint64_t checkedFrame = 0;         // the frameCounter_ of the last signature check (once per frame)
    };
    struct Item {
        const MeshAsset* mesh = nullptr;
        std::uint32_t part = 0;
        std::uint32_t blasId = 0;
        std::uint32_t entityId = 0;
        float dist = 0.0f;
        bool skinned = false;     // the animated path: an Animator palette and/or morph targets
        bool joints = false;      // skinned: the palette deforms it (false: a morph-only part)
        bool wide = false;        // skinned: its influences are SkinVertexWide
        std::int32_t morph = -1;  // skinned: the targets it blends, an index of morphLists_ (-1 = none)
        float morphGrow = 0.0f;   // sum(|weight|) * the longest delta: how far a vertex may be from the base shape
        float morphMaxDelta = 0.0f;
        std::uint64_t entity = 0;
        std::uint32_t source = 0;  // its MeshItem: the index in the list collect() was given (mark_glass)
        float cutError = 0.0f;     // of its ray proxy, in model units (0: the whole mesh)
        bool sourceBlended = false;
        bool fromRecord = false;  // of a record of the GPU scene: these come after every item of the lists
        const std::vector<Mat4>* palette =
            nullptr;  // skinned: the Animator's palette of the part's skin (valid during collect() only)
        std::uint32_t vertexCount = 0;
        std::uint32_t paletteRow = 0;             // skinned: the first vec4 row of its palette in paletteRows_
        std::uint32_t paletteJoints = 0;          // skinned: the joints of that palette
        Vec3 boneMin{0, 0, 0}, boneMax{0, 0, 0};  // skinned: the extent of the bones' boxes of the part
        gpu::AccelInstance instance;
        RtInstanceRecord record;
        RtSurfaceRecord surface{};  // with set_surfaces
        // planCustom: the candidate (valid during collect() only) and its answer.
        MaterialAsset* customMaterial = nullptr;
        const Json* overrides = nullptr;
        std::size_t paramsHash = 0;
        int customSlot = -1;
        std::uint32_t customRow = 0;
    };

    void plan_custom();
    void write_custom_rows(gpu::CommandList& list, const std::vector<const Item*>& kept, std::uint32_t first);
    void resolve_blas(std::vector<Item>& items);
    static void proxy_stats(const std::vector<Item>& items, std::uint32_t& instances, float& error);
    void invalidate_records();
    void release_custom_rows();
    std::uint32_t blas_for(const MeshAsset& mesh, std::size_t part, const std::string& key, bool& failed);
    // The skinned instances (rt_scene_skin.cpp).
    void prepare_skinned(const Vec3& camera);
    std::uint32_t skinned_blas(MeshEntry& entry, const MeshAsset& mesh, std::uint32_t part, std::uint64_t entity);
    void free_unseen_skinned();
    bool skin_sources(MeshEntry& entry, const MeshAsset& mesh, std::uint32_t part);
    // The delta buffer of a part's morph targets (false: it could not be made or the budget is spent; the part is then traced unmorphed).
    bool morph_source(MeshEntry& entry, const MeshAsset& mesh, std::uint32_t part);
    void destroy_source(SkinSource& s);
    std::uint32_t skin_stride(std::uint32_t vertices) const;  // floats per vertex of a skinned part's output
    void release_deltas(SkinSource& s);  // the delta buffer of a source alone (its morphBytes_ go back)
    void release_idle_morph();           // the delta buffers no morphed instance asked for in kMorphIdleFrames frames
    bool ensure_palette_buffer();
    // What record() does for the skinned BLASes of the frame (one entry per BLAS, in id order).
    struct SkinWork {
        std::uint32_t id = 0;
        bool full = false;  // build from scratch (first build, periodic or extent rebuild); false = refit in place
        Vec3 boneMin{0, 0, 0}, boneMax{0, 0, 0};
        std::size_t scratchOffset = 0;
        std::uint32_t paletteRow = 0;     // the first vec4 row of its palette in paletteRows_
        std::uint32_t paletteJoints = 0;  // the joints of that palette
        bool joints = false;              // the Animator's palette deforms it (false: a morph-only part)
        bool wide = false;                // its influences are SkinVertexWide
        std::int32_t morph = -1;          // the targets it blends (an index of morphLists_; -1 = none)
        float morphMaxDelta = 0.0f;
    };
    void plan_skin(std::vector<SkinWork>& work, std::uint32_t buildBudget, std::uint64_t& scratchNeed);
    void record_skin_dispatches(gpu::CommandList& list, const std::vector<SkinWork>& work);
    std::uint32_t record_skin_builds(gpu::CommandList& list, const std::vector<SkinWork>& work);
    void release_skin();
    gpu::Pipeline skin_kernel() const;
    void warn_skin_budget(const std::string& key, std::uint32_t vertices);
    // A BLAS that is no longer wanted. A TLAS does not keep its BLASes alive, so the structure of a BLAS the frames in flight may still trace
    // goes to the graveyard and is destroyed kRetireFrames frames later (begin_frame); never destroy a BLAS with destroy_accel_structure.
    void retire_blas(gpu::AccelStructure structure);
    void drain_graveyard(bool all);
    void free_blas(std::uint32_t id);
    void record_frame(gpu::CommandList& list);
    void free_mesh_entry(MeshEntry& e);
    void poll_compaction(bool headless, const std::function<void()>& commit);
    void apply_compacted(std::uint32_t id, std::uint64_t size);
    bool ensure_buffers(std::uint64_t scratch,
                        std::uint32_t instances);  // false: a buffer could not be made, the frame builds nothing
    void warn_once(bool& flag, const char* what, const std::string& message);
    std::int32_t take_slot();

    gpu::Device* device_ = nullptr;
    std::uint32_t maxInstances_ = 0;
    std::uint32_t cap_ = 0;
    bool collected_ = false;
    // A still frame (collect): what the last one that was read says of the frame, the groups it traced whole, and whether
    // record() left nothing to do (no build, compaction or anything that moves by itself).
    std::uint64_t stillKey_ = 0, glowKey_ = 0, walked_ = 0;
    bool still_ = false, settled_ = false, glowsSeen_ = false;
    std::vector<std::uint32_t> wholeGroups_;
    std::vector<Item> fresh_;  // the items of the lists, before it is known whether the frame is still
    RtSceneStats stillStats_;
    void unmark_grid_emitters();
    std::uint32_t lastTraceable_ =
        0;                  // items_.size() of the last collect(), kept while the next frame has not collected yet
    int customPasses_ = 0;  // the material passes of the last collect()
    std::vector<float> customValues_;  // and the values they read
    gpu::Buffer customRows_{};
    gpu::View customRowsView_{};
    std::uint32_t customRowsCapacity_ = 0;  // vec4 rows the buffer holds
    bool customRowsReady_ = false;
    std::uint32_t nextId_ = 1;
    std::map<std::uint32_t, Blas> blas_;  // by id: ordered, so every walk (builds, frees) is the same on every run
    std::unordered_map<const MeshAsset*, MeshEntry> meshes_;  // only looked up, never walked in order
    std::vector<std::uint32_t> pending_;                      // ids waiting for their build, in creation order
    std::vector<std::uint32_t> queried_;  // built, their compacted size asked: the next begin_frame commits and reads
    std::vector<std::uint32_t> copyPending_;  // their compacted size came back: record() copies them
    std::vector<std::uint32_t> swap_;         // copied last frame: begin_frame() swaps the compact one in
    std::uint64_t frameCounter_ = 0;
    std::uint32_t buildsPerFrame_ = kMaxBuildsPerFrame;  // set_builds_per_frame
    // The skinned instances: BLAS id by (entity, mesh, part) (only looked up, never walked in order), the palettes of the frame (collect() copies
    // each distinct one, 12 floats a joint, one after the other), and the buffer record() writes them to.
    std::map<SkinKey, std::uint32_t> skinned_;
    std::vector<float> paletteRows_;
    // Morph targets: the lists of the frame's morphed items (collect() fills them), the cached name mappings by (entity, part data), the
    // targets one part may blend, and the memory of the delta buffers.
    std::vector<MorphActive> morphLists_;
    std::map<std::pair<std::uint64_t, const MorphData*>, MorphNameMap> morphNames_;
    std::vector<float> morphScratch_;
    int maxMorphTargets_ = kMorphMaxActive;
    int maxSkinInfluences_ = 8;
    std::uint64_t morphBytes_ = 0;
    std::uint64_t morphBudget_ = kMaxMorphBytes;
    std::uint64_t morphIdleFrames_ = kMorphIdleFrames;
    std::uint64_t storageRangeTest_ = 0;
    gpu::Buffer paletteBuffer_{};
    gpu::View paletteView_{};
    std::uint32_t paletteCapacity_ = 0;  // vec4 rows the buffer holds
    // The compacted-size answers.
    gpu::Buffer sizeBuffer_{};
    std::vector<std::int32_t> freeSlots_;
    std::int32_t slotHigh_ = 0;  // slots 0 .. slotHigh_ - 1 have been handed out
    gpu::ReadTicket readTicket_{};
    static constexpr int kReadPollsLost = 600;  // frames without an answer after which a background read counts as lost
    int readPolls_ = 0;
    bool readLost_ = false;  // the last read was lost: the next loss gives up
    struct Reading {
        std::uint32_t id = 0;
        std::int32_t slot = 0;
    };
    std::vector<Reading> reading_;  // the BLASes the ticket (or the next synchronous read) answers
    // The frame.
    std::vector<Item> items_;
    // The items of the GPU scene's records while they are kept apart (collect): items_ then holds the lists' alone.
    // record_frame() keeps their instances at the front of the TLAS and of the record buffers, whatever the lists do.
    std::vector<Item> recordItems_;
    struct RecordStats {  // what reading them added to the counts of the frame
        std::uint32_t candidates = 0, untracedCasters = 0, skippedUntraceable = 0, proxyInstances = 0;
        float proxyError = 0.0f;
    } recordStats_;
    std::uint64_t recordsKey_ = 0, recordsGlowKey_ = 0, frontHash_ = 0;
    std::size_t front_ = 0;  // recordItems_.size() when the last record_frame() left every one of them written, else 0
    std::vector<std::uint32_t> frontBlas_;  // their BLAS ids, sorted and unique
    std::vector<gpu::AccelInstance> instances_;
    struct VolumeBox {
        Mat4 toLocal;
        Vec3 lo, hi;  // the mesh's box, in its own space
    };
    std::vector<VolumeBox> volumes_;
    std::vector<FrameInstance> frame_;
    std::vector<RtInstanceRecord> previous_;
    bool trackChanges_ = false;
    std::uint64_t contentHash_ = 0;
    std::uint64_t skinSerial_ = 0;
    gpu::AccelStructure tlas_{};
    std::uint32_t tlasCapacity_ = 0;  // instances the TLAS memory was sized for
    bool tlasBuilt_ = false;
    std::uint32_t tlasInstances_ = 0;
    gpu::Buffer recordsBuffer_{}, recordsStaging_{};
    std::uint32_t recordsCapacity_ = 0;
    gpu::Buffer scratch_{};
    std::uint64_t scratchSize_ = 0;
    RtSceneStats stats_;
    // The mesh rays trace for `mesh`: its ray proxy, or `mesh` itself; `error` gets the proxy's, in model units. Null
    // while the proxy is being made and `mesh` has no BLAS yet: the instance waits for it, as for a mesh that loads.
    const MeshAsset* traced(const MeshAsset& mesh, float& error);
    void drop_proxy(const MeshAsset* source);
    RayProxies proxies_;
    ImportLimits rayLimits_;
    bool wholeNow_ = false;
    std::uint32_t proxiesPending_ = 0;  // items of this frame whose proxy was not there yet
    bool tintShadows_ = false;
    RtSurfaces surfaces_;
    bool wantSurfaces_ = false;
    struct Retired {
        gpu::AccelStructure structure{};
        std::uint64_t frame = 0;  // frameCounter_ when it was retired
    };
    std::vector<Retired> graveyard_;  // in retirement order
    // One flag per cause of a warning: each says itself once.
    std::uint32_t untracedCollected_ = 0;  // RtSceneStats::untracedCasters as collect() left it
    bool warnedCap_ = false, warnedSkinned_ = false, warnedBlasMake_ = false, warnedBlasBuild_ = false,
         warnedTlasMake_ = false, warnedTlasBuild_ = false, warnedBuffers_ = false, warnedRead_ = false,
         warnedSkinKernel_ = false, warnedMorph_ = false, warnedMorphRange_ = false, warnedBaked_ = false,
         warnedGeoCache_ = false;
};

}  // namespace fa::render
