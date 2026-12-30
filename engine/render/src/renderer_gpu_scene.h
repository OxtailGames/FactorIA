// The GPU-driven path (M129.1b, factoria.json "render.gpuDriven"): the static opaque MeshRenderers of the world are kept as
// records in a buffer that stays on the GPU, a compute pass (shaders/gpu_cull.glsl) picks each one's level of detail, culls
// it against the camera and every shadow map, and writes the instance rows and the instanceCount of the indirect draws that
// the prepass, main, velocity and shadow passes then use. The CPU only compares each held MeshRenderer and its matrix with
// the record. docs/design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md lists what stays on the CPU path and why.
#pragma once

#include <array>
#include <cstdint>
#include <functional>
#include <memory>
#include <span>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/scene/lod.h"
#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "gpu/device.h"
#include "mesh_batch.h"
#include "probe_select.h"
#include "renderer_clusters.h"
#include "renderer_gpu_skin.h"

namespace fa::render {

class Gpu;
class Assets;
struct SceneMesh;
struct ClusterModel;
struct GpuRayScene;

// Whether `a` and `b` draw the same but for MeshRenderer.tint, which is a value of each instance. A test walks the
// reflected fields, so a field added to MeshRenderer and not compared here fails it.
bool same_mesh_renderer(const MeshRenderer& a, const MeshRenderer& b);

// Why a mesh is drawn on the CPU path while render.gpuDriven is on: what the record does not hold (render.stats,
// gpuDriven.cpu, counts the meshes of the last build by these).
enum class GpuStay : std::uint8_t {
    None,
    Blended,
    Subsurface,
    Animated,
    Sprite,
    Voxel,
    Flash,
    Lightmap,
    BakedLight,
    VirtualTexture,
    LiveTexture,
    LodGroup,
    CaptureTags,
    Material,
    PerPart,
    Instances,
    Lods,
    VertexData,
    Streaming,
    Ground,
    ShellsOrCrowd,
    Generated,
    Full,
    Count
};
const char* gpu_stay_name(GpuStay why);

// What the rest of a frame needs of a mesh, gathered by RenderScene::build: a mesh a record cannot give it stays on the
// CPU path.
struct GpuNeeds {
    const std::vector<ProbeVolume>* probeVolumes = nullptr;  // the reflection probes a mesh picks from
    std::vector<CameraMask> captureMasks;                    // showTags / hideTags of what captures the scene
    std::string maskKey;                                     // their tags, to tell a change of them
    std::uint64_t lightmaps = 0;                             // the serial of the lightmap set asked about (0: none)
    bool bakedProbes = false;                                // it has light probes: they are read at each mesh
    bool volumesOnGpu = false;                               // ProbeVolumes light the pixels
    bool lodGroups = false;                                  // the world has LodGroups
    // The scene's wind, rounded so that a slow change of it is judged now and then, not every frame: the most it blows
    // (gusts included, m/s, rounded up), where it blows and whether gusts change it over time.
    float windSpeed = 0.0f;
    Vec3 windDir{};
    bool gusts = false;
};

// The motion history of a mesh that changes path: what Renderer::Impl::PrevModel holds of a mesh of the CPU path.
struct GpuHistory {
    Entity entity;
    Mat4 prev, cur;               // the models of the history steps `step - 1` and `step`
    std::uint64_t step = 0;       // the postSerial they are of
    std::uint32_t teleports = 0;  // World::teleport_count when `cur` was taken
};

// Counted by the GPU and read back a few frames later; what was recorded this frame otherwise.
struct GpuSceneCounts {
    std::uint32_t instances = 0;  // records held
    std::uint32_t visible = 0;    // drawn by the camera
    std::uint32_t casters = 0;    // drawn into at least one shadow map
    std::uint32_t occluded = 0;   // in the camera's frustum but hidden behind what it drew (the depth pyramid)
    std::uint64_t triangles = 0;  // of the visible ones
    // render.meshClusters: records drawn as clusters, the clusters the camera's kernel tested and drew, the lists that did
    // not fit (their instances are drawn with their coarsest clusters) and the bytes of the models and the lists.
    std::uint32_t clusterInstances = 0, clusterFallbacks = 0;
    std::uint64_t clustersTested = 0, clustersDrawn = 0, clusterTriangles = 0, clusterBytes = 0;
    std::uint32_t plants = 0;  // Foliage instances drawn by the camera
};

// A view the culling kernel fills a list for. The first one is the camera's.
struct GpuCullView {
    Mat4 viewProj;
    Vec4 sphere{0, 0, 0, -1};  // the range of a local light; w < 0: none
    float texels = 0;          // of a shadow map's side, what the error of its mesh clusters is measured in
};

// The teleports of `e` and of every parent above it: a jump of any of them moves the model, and none of them is a motion.
inline std::uint32_t teleports_of(const World& world, Entity e) {
    std::uint32_t n = 0;
    for (; !e.is_null(); e = world.transform_parent(e)) n += world.teleport_count(e);
    return n;
}

// ---- Foliage (M129.4c1b): its instances are records too ----
inline constexpr std::uint32_t kMaxPlantFields = 128, kMaxPlants = 1u << 18, kPushGroups = 4, kPushActors = 8;

// One instance of a Foliage field.
struct GpuPlant {
    Mat4 model;
    std::uint16_t mesh = 0, rank = 0;  // its place in Foliage.meshes and its thinning rank
    float calm = 1.0f;                 // the share of the wind at its place (Foliage.windMask)
    // On displaced ground (Terrain.displacement): how far `model` was moved by the whole relief, and the distance from the
    // camera where the ground's relief has ended (0: not on it). The kernel fades `lift` as the ground does.
    Vec3 lift;
    float liftEnd = 0.0f;
};
struct GpuPlantMesh {
    MeshAsset* mesh = nullptr;
    MeshAsset* lod = nullptr;          // drawn past lodDistance (null: none)
    const MeshRenderer* mr = nullptr;  // of both levels
    std::string name, lodName;
};
// What the records of a field are made from.
struct GpuPlantField {
    std::vector<GpuPlantMesh> meshes;
    std::vector<GpuPlant> plants;
    std::vector<std::pair<Vec3, Vec3>> chunks;  // the world box of the origins of each
    float radius = 0.0f;                        // from an origin to the farthest vertex of an instance, metres
    bool casts = false;
};
// What a change of does not make the records again.
struct GpuPlantParams {
    float density = 1.0f, lodDistance = 0.0f, fadeStart = 0.0f, fadeEnd = 0.0f;  // as the Foliage has them
    std::uint32_t push = 0;                                                      // its group of pushers + 1
    bool operator==(const GpuPlantParams&) const = default;
};
// What one camera draws of the fields.
struct GpuPlantView {
    std::uint32_t mask[kMaxPlantFields / 32]{};         // a bit a field
    std::array<std::uint8_t, kMaxPlantFields> steps{};  // by field: a bit a fade step (1 to 8) an instance may be in
    float distanceScale = 1.0f, density = 1.0f;         // of the graphics preset
    float push[kPushGroups * kPushActors][4]{};         // the actors of each group: x, z, radius (0: none), strength
};

struct GpuCullCamera {
    Vec3 position;
    float lodDistanceScale = 1.0f;  // what a distance is multiplied by before a level is picked
    bool perspective = true;
    float fovY = 60.0f;
    float halfHeight = 1.0f;
    bool depthZeroToOne = false;
    bool prevValid = false;   // the previous matrices of the records are good (no camera cut)
    float viewHeight = 1.0f;  // of the picture, in pixels
    float nearPlane = 0.1f;
    Vec3 forward{0.0f, 0.0f, -1.0f};       // the way the camera looks
    bool nearFirst = true;                 // the camera's lists are written near to far (96 bins of view depth)
    const GpuPlantView* plants = nullptr;  // the Foliage records it draws (null: none)
    // By GpuClusterDraw::bucket: 1 where the prepass can draw these lists with compacted indices (write them).
    std::span<const std::uint8_t> indices{};
};

// The camera whose levels of detail the structures rays walk hold.
struct GpuRayLens {
    Vec3 position;
    float lodDistanceScale = 1.0f;
    LodView view;
    // For page_changes, of an orthographic view: its axis (of length 1) and width over height.
    Vec3 forward{0.0f, 0.0f, -1.0f};
    float aspect = 1.0f;
};

// What one camera's cached shadow pages (virtual shadow maps) know of the records, between two page_changes.
struct GpuPageSync {
    bool started = false;
    std::uint64_t cursor = 0;   // in the log of the boxes that changed
    std::uint64_t content = 0;  // of the records when their levels were last picked
    GpuRayLens lens;            // ... and from where
    int pixelHeight = 0;
    bool alphaToCoverage = false;
    float pixelError = 0;
    bool sway = false;                                // the swaying records' boxes were listed
    Vec3 plantsAt;                                    // where the lens stood when Foliage was last listed by distance
    float plantDistance = 1.0f, plantDensity = 1.0f;  // GpuPlantView's, of the last one given
    struct Level {
        std::uint32_t generation = 0;
        std::int16_t level = 0;
    };
    // By record: the level its shadow is drawn at; of a clustered one, the power of two of a pixel's size at its box,
    // which says how finely its clusters are cut.
    std::vector<Level> levels;
    struct Model {
        std::uint32_t variant = 0;
        std::uint64_t serial = 0, loads = 0;
        std::size_t views =
            0;  // of a cut variant's textures (streaming swaps them in place; its shadow is their alpha)
    };
    std::vector<Model> models;  // by variant: what its shadow is drawn from
};

// What the vertex stage of a draw of mesh clusters reads (mesh_cluster.glsl); it has no vertex buffers.
struct GpuClusterDraw {
    gpu::View data{}, list{}, rows{}, ctrl{}, prevs{};  // data.id 0: this part draws nothing
    std::int32_t a[4]{}, b[4]{};                        // fa_mc_draw
    std::uint32_t base = 0;                             // the word of the pool the model's tables start at
    float perPixel = 0;                                 // the camera's pixels per unit over the error allowed
    bool perspective = true;
    std::uint32_t instances = 0;  // the most its bucket holds: an overflowing list draws the roots of each visible one
    // A skinned model's (cluster_store.h, joints): its programs blend the palettes of the records, now and the frame before.
    bool skinned = false;
    gpu::View palette{}, prevPalette{};
    // Compacted indices (cluster_cull.glsl): the cut's index buffer and where its draw's arguments are in the slice's
    // `args`. Invalid: the lists of this view have none.
    gpu::Buffer indices{};
    std::size_t indexedArgsOffset = 0;
    std::uint32_t bucket = 0;  // of its records (GpuCullCamera::indices)
};

// Where one indirect draw of a bucket reads.
struct GpuDrawSlice {
    gpu::Buffer rows{}, prevs{}, args{};
    std::size_t rowOffset = 0, prevOffset = 0, argsOffset = 0;
    bool clustered = false;  // the bucket is drawn as clusters: `args` are theirs, `rows` and `prevs` are not bound
    GpuClusterDraw cluster;
};

class GpuScene {
public:
    static constexpr std::uint32_t kMaxSlots = 1u << 18;
    static constexpr std::uint32_t kMaxVariants = 512;   // distinct MeshRenderer contents (tint aside)
    static constexpr std::uint32_t kMaxRows = 1u << 19;  // instance rows of one view, over every bucket and level
    static constexpr int kLevels = 4;
    static constexpr std::uint64_t kJobFrames = 120;  // a camera not drawn for this long gives its lists back
    static constexpr std::uint32_t kNone = ~0u;

    // One camera's lists.
    struct Job;

    GpuScene();
    ~GpuScene();
    GpuScene(const GpuScene&) = delete;
    GpuScene& operator=(const GpuScene&) = delete;

    // Frees every record and buffer. Nothing is allocated until a build adopts a mesh.
    void reset(Gpu& gpu);
    // render.meshClusters and its error on screen, in pixels.
    void set_clusters(bool on, float pixelError) {
        clustersOn_ = on;
        pixelError_ = pixelError;
    }
    // Skinned and morphed meshes can be records (renderer_gpu_skin.h): `maxActive` morph targets of a mesh at once
    // and `rowCap` rows of their palette images at most. Off where rays walk the scene (they need the posed triangles).
    void set_skinning(bool on, int maxActive, int rowCap) { skins_.set(on, maxActive, rowCap); }
    // The images the records' palettes and morph headers are in (MeshItem::gpuSkin): this frame's and the one before.
    gpu::View skin_view() const { return skins_.view(); }
    gpu::View skin_previous_view() const { return skins_.previous_view(); }
    std::uint32_t skinned_records() const { return skins_.live(); }            // tests
    std::uint64_t skin_rows_written() const { return skins_.rows_written(); }  // tests
    // Whether models are still on their way to the GPU, and a wait for the jobs that read them (they still have to be
    // uploaded, a piece a frame).
    bool clusters_loading() const;
    // Cluster streaming has work that a frame would advance: pages being read or waiting to go up, a cut whose wants have
    // not been read back, pages the views ask for that can still be served. `frameSerial`: the renderer's next frame.
    bool clusters_pending(std::uint64_t frameSerial) const;
    void wait_clusters_loaded() const;
    // The staging buffers it holds (tests): what a frame's uploads go through.
    std::size_t staging_buffers() const;
    // A capture: between these two the pages of the cluster files do not stream by themselves; complete_clusters() loads
    // what the last picture asked for, waiting for the GPU and the disk, and returns how many pages that was (the picture
    // is drawn again while it is not 0). Outside frames.
    void begin_cluster_capture();
    std::uint32_t complete_clusters(Gpu& gpu);
    void end_cluster_capture();
    ClusterStreamStats cluster_stream_stats() const;
    std::vector<std::uint8_t> cluster_resident(const std::string& key) const;  // tests (ClusterStore::resident)
    // The models on the GPU. Tests: a smaller budget for them (what happens when it is short).
    std::size_t cluster_model_bytes() const;
    std::uint32_t cluster_models() const;
    void set_cluster_budget(std::size_t bytes);
    std::uint64_t cluster_budget() const;
    // Tests: a smaller cap of the lists of clusters (what happens when one does not fit).
    void set_cluster_list_cap(std::uint32_t cap) { listCap_ = cap; }
    // Triangles of compacted indices a job's cuts share (cluster_cull.glsl).
    void set_cluster_index_cap(std::uint32_t triangles) { indexCap_ = triangles; }
    // Off: as on a device that cannot read a buffer back without waiting (tests).
    void set_cluster_read_back(bool on) { clusterReadBack_ = on; }
    // Tests: the (instance row, cluster) pairs the newest cut of a main view listed, one vector for each part of each
    // clustered model, in the order of the clusters on the GPU (by level). Waits for the GPU; false without a cut.
    bool read_cluster_list(Gpu& gpu, std::vector<std::vector<std::array<std::uint32_t, 2>>>& parts) const;
    // Tests: how many draws of the newest cut the GPU gave compacted indices, and how many asked for them and got the
    // sequential ones (empty draws count in neither). Waits for the GPU; false without a cut.
    bool read_compacted_draws(Gpu& gpu, std::uint32_t& compacted, std::uint32_t& sequential) const;
    // Tests: where the instances of the newest camera list stand, one vector for each draw in the order they are drawn
    // and in the order of the rows. Waits for the GPU; false without one.
    bool read_camera_list(Gpu& gpu, std::vector<std::vector<Vec3>>& draws) const;
    // Makes the culling pipeline; false when it cannot be made or a buffer failed earlier (the CPU path then draws
    // everything). Outside passes.
    bool prepare(Gpu& gpu);
    // The floating origin moved: the records move with the world, so no motion appears out of the rebase.
    void shift(const Vec3& offset);
    bool empty() const { return live_ == 0 && plantCount_ == 0; }
    std::uint32_t instances() const { return live_; }
    // The records of the Foliage of `e`, made (make) only when `key` (what they are made from) is not what they were
    // made from. Returns the field's bit for GpuPlantView, or -1: the CPU path draws it this frame (more fields,
    // instances or rows than fit; a mesh the GPU scene does not take; a change after this frame's first culling).
    int plant_field(Entity e, std::uint64_t key, const GpuPlantParams& params, std::uint64_t frameSerial,
                    const std::function<void(GpuPlantField&)>& make);
    std::uint32_t plants() const { return plantCount_; }       // records of Foliage instances
    std::uint64_t plants_made() const { return plantsMade_; }  // by every make so far (tests)
    std::uint64_t plants_sent() const { return plantsSent_; }  // field records copied to the GPU so far (tests)

    // After the build of the frame: every record, for the ray tracing instances and the software rays' world. `lens`: its
    // levels of detail, picked as the culling shader picks them; null: level 0. The list is kept: the records are walked
    // only when one came, went or changed its group, or when levels may be picked anew.
    const GpuRayScene& ray_records(const GpuRayLens* lens);
    std::uint64_t ray_records_walked() const { return rayWalked_; }  // by every walk so far (tests)

    // ---- called by RenderScene::build of the whole world, in this order ----
    // Checks the assets behind every record. `linear`: the scene's colour space (the tint of a record is in it).
    void begin_build(Gpu& gpu, Assets& assets, bool linear, GpuNeeds needs);
    // True: the entity has a record and the caller gathers no SceneMesh for it, whether it is shown or not.
    bool take(Entity e, const MeshRenderer& mr);
    // Compares the taken ones with their records: a hidden one loses its record, one that no longer fits also goes back
    // to `meshes`.
    void check(World& world, const std::vector<Entity>& hovered, std::vector<SceneMesh>& meshes);
    // Moves the eligible SceneMeshes (resolved) into records and drops the records nobody took.
    void adopt(World& world, std::vector<SceneMesh>& meshes);
    // The records that went back to the CPU path in the last build, with their history.
    const std::vector<GpuHistory>& left() const { return left_; }
    // Every record's history, for a reset() while the meshes live on.
    const std::vector<GpuHistory>& hand_over();
    // The entities the last build made a record of that had none.
    const std::vector<Entity>& joined() const { return joined_; }
    // A mesh that just became a record was drawn at `last` by the CPU path in the frame before.
    void inherit(Entity e, const Mat4& last);
    // Tests: the records the last build judged again through the scene build.
    std::uint32_t rejudged() const { return rejudged_; }
    // The serial of the lightmap set the last build asked about (0: none).
    std::uint64_t lightmaps_asked() const { return needs_.lightmaps; }
    // The meshes of the last build left on the CPU path, by why.
    const std::array<int, std::size_t(GpuStay::Count)>& stayed() const { return stayed_; }
    // The reflection probes of an entity's record (none without a record): what a mesh of the CPU path would hold.
    ProbePick record_probes(Entity e) const;

    // ---- cached shadow pages (virtual shadow maps) ----
    // How far from the camera (an orthographic one: from its axis, and no farther than its view reaches) the shadow of a
    // swaying record is drawn again every frame; farther ones keep the shape they were last drawn with until something
    // else redraws their pages.
    static constexpr float kSwayRedrawDistance = 100.0f;
    // Appends to `boxes` (pairs of minimum and maximum) where the shadows of the records changed since `sync` last asked:
    // records that came, went, moved or changed, that took another level of detail from `lens`, whose mesh clusters
    // arrived or changed, or that `lens` (in a picture `pixelHeight` high) now sees about twice as near or as far, where
    // their clusters are cut otherwise. False: more than is kept, every page has to be drawn again.
    // `sway`: the graphics settings move the plants, so where records sway near `lens` is listed too. `plants`: what
    // this camera draws of the Foliage (null: none this time); another density or distance of it redraws the fields.
    bool page_changes(GpuPageSync& sync, const GpuRayLens& lens, int pixelHeight, bool alphaToCoverage,
                      std::vector<Vec3>& boxes, bool sway = true, const GpuPlantView* plants = nullptr);
    // Whether a record of the bucket of MeshBatch::gpu = `batchGpu` can be in `view`.
    // `batchGpu` 0: any bucket that casts.
    bool page_reaches(std::uint32_t batchGpu, const GpuCullView& view, bool depthZeroToOne);
    // Rectangles of pages that one dispatch lists (the rows of each are as many as the camera's).
    std::size_t page_batch() const;
    // The lists of the rectangles of pages of the camera of `of`, made by its cull() of this frame: `views`, one a
    // rectangle, in batches of page_batch() (the caller pads the last one of each run). Uploads them; cull_pages(first)
    // then dispatches the batch that begins at view `first`. In a pass of the frame's graph, outside render passes. Null
    // when a buffer cannot be made.
    Job* stage_pages(Gpu& gpu, const Job& of, const std::vector<GpuCullView>& views, std::uint64_t frameSerial);
    void cull_pages(Gpu& gpu, Job& pages, const Job& of, const std::vector<GpuCullView>& views, std::size_t first,
                    std::uint64_t frameSerial);

    // ---- called by a camera's job ----
    // Writes the changed records (once a frame) and dispatches the culling for `views`; null when there is nothing to
    // draw or a buffer cannot be made.
    // With `depthW` and `depthH` (the camera's depth prepass, in pixels) the camera is also culled by what it draws: this
    // lists what it saw the frame before, and occlude() makes the other two lists once that is in the depth image.
    // `later` (a probe's or a GI's capture: hundreds a frame may draw): the captures of one number of views share their
    // lists, so nothing is dispatched here; run_later(*later), in the frame's graph before the capture draws, does it.
    // Clustered meshes are drawn whole there.
    Job* cull(Gpu& gpu, const std::string& job, const std::vector<GpuCullView>& views, const GpuCullCamera& camera,
              std::uint64_t frameSerial, std::uint64_t postSerial, bool gameFrame, int depthW = 0, int depthH = 0,
              std::size_t* later = nullptr);
    void run_later(Gpu& gpu, std::size_t ticket);
    bool occluding(const Job& job) const;
    // The culling view of what the main pass draws, and of what the prepass draws after occlude(). 0 without the pyramid.
    std::uint32_t main_view(const Job& job) const;
    std::uint32_t late_view(const Job& job) const;
    // Makes the depth pyramid from `depth` (the prepass image holding the first list and the CPU's meshes; `bottomUp`: its
    // row 0 is the bottom of the picture) and culls the camera against it. Outside passes.
    void occlude(Gpu& gpu, Job& job, gpu::View depth, bool bottomUp);
    // The frame has no depth prepass after all: culls again as without the pyramid. Outside passes.
    bool without_occlusion(Gpu& gpu, Job& job, std::uint64_t frameSerial);
    // Appends one representative item and one batch per bucket to the camera's opaque lists. `shadowViews`: for each
    // view of GpuCullView after the camera, the index of the job's shadow view. `calm` = the scene has no wind (wind_moves,
    // for MeshBatch::sways).
    void append(const Job& job, const std::vector<std::uint32_t>& shadowViews, bool calm, std::vector<MeshItem>& items,
                std::vector<MeshBatch>& batches, std::vector<ShadowRun>& runs) const;
    // The draw of part `part` of the batch with MeshBatch::gpu = `batchGpu`, for culling view `view` (0 = camera).
    GpuDrawSlice slice(const Job& job, std::uint32_t batchGpu, std::uint32_t view, std::size_t part) const;

    // The world boxes of the casters and of the receivers, joined into the given ones; false when there are none.
    void shadow_boxes(Vec3& bmin, Vec3& bmax, bool& any, Vec3& dmin, Vec3& dmax);
    void want_textures(Assets& assets, const CameraInfo& camera, int viewHeightPx);
    // The counts of `job`: of the last frame whose read-back arrived.
    GpuSceneCounts counts(const Job& job) const;

private:
    bool stage_pending(Gpu& gpu, std::size_t first);
    std::uint32_t listCap_ = 0;  // 0: the passes' own
    std::uint32_t indexCap_ = 0;
    struct Variant {
        bool live = false;
        std::size_t hash = 0;
        std::unique_ptr<MeshRenderer> mr;  // what the items of its buckets are drawn with
        MeshAsset* mesh[kLevels]{};
        std::uint64_t version[kLevels]{};
        std::string meshName[kLevels];
        float threshold[kLevels]{};
        std::uint32_t levels = 1;
        std::uint32_t serial = 0;  // of this content: its place in variants_ is used again
        TextureAsset* tex = nullptr;
        TextureAsset* normalTex = nullptr;
        MaterialAsset* material = nullptr;
        int materialGeneration = 0;
        std::size_t paramsHash = 0, colorsHash = 0;
        ProbePick refl;  // every record of a variant picks the same reflection probes
        std::uint64_t probeKey = 0;
        std::uint32_t users[2]{};  // records, by winding (1 = mirrored)
        std::int32_t field = -1;   // of Foliage records: their field
        // render.meshClusters: drawn as clusters when set (only the level 0 mesh is then used, whatever its lods say).
        bool clusterCapable = false;
        std::shared_ptr<const ClusterModel> clusters;
        std::vector<int> clusterParts;  // the part of the clusters each submesh draws, -1 none
        std::uint32_t twoSided = 0;     // a bit a cluster part
        // Of skinned and morphed records: what their draws need. Its address is the items' until the variant goes.
        std::unique_ptr<GpuSkinDraw> skin;
        // The wind (M111.2b): a mesh with the wind channel carries its wind values in the records; `sway` is the most it
        // moves a vertex, in metres (its culling boxes are grown by it); `swaying`: that changes with time.
        bool windy = false, swaying = false;
        float sway = 0.0f;
    };
    struct Slot {
        Entity entity;                     // null: free
        const MeshRenderer* mr = nullptr;  // of this build
        std::uint32_t variant = 0;
        std::uint32_t variantSerial = 0;  // Variant::serial
        std::uint32_t generation = 0;
        std::uint8_t rayLevel = 0;  // of ray_records, for its hysteresis
        std::uint64_t seen = 0;
        std::uint64_t movedAt = 0;    // the history step in which it last moved
        std::uint32_t teleports = 0;  // World::teleport_count of the model it holds
        Mat4 model, committed, prev;
        std::uint32_t tint = 0;  // pack_instance_tint
        Vec3 lo, hi;             // the world box of the nearest level
        bool mirrored = false;
        bool casts = false, receives = false;
        bool changed = false;  // in changed_
        bool dirty = false;    // in dirty_
        // Of this build: its mesh is among the SceneMeshes again, and adopt() keeps the record or lets it go.
        bool lifted = false;
        float pad = 0.0f;  // Variant::sway when it was placed: what its shadow reaches beyond lo and hi
        // Where it is counted among the swaying ones (swayCells_).
        bool swayCounted = false, swayQueued = false;
        std::uint64_t swayCell = 0;
        std::uint32_t skin = kNone;  // its record among skins_ (variant with a GpuSkinDraw)
    };
    // The swaying casters whose centre is in one square of the ground plane: how many, and the box of their shadows.
    struct Plants;  // the records of one Foliage
    void drop_plants(std::size_t field);
    // Fields no camera declared since the last build keep their records but not their cached shadows.
    void hide_undeclared();
    void add_plants(std::size_t field, const GpuPlantField& from);
    // Fields and entities have kMaxVariants each: neither can push the other to the CPU. kNone: every one has records.
    std::uint32_t free_variant(bool plant);
    std::uint32_t used_variants(bool plant) const;
    bool room_for(const Plants& p) const;            // whether what a field asked for fits now
    std::uint32_t plant_range(std::uint32_t count);  // where `count` records go, from plantAt_
    void find_plant_high();
    struct SwayCell {
        std::uint32_t count = 0;
        Vec3 lo, hi;
    };
    struct Bucket {  // one level of one variant and winding, at variant * 8 + mirrored * 4 + level
        std::uint32_t firstRow = 0, firstArg = 0, parts = 0, capacity = 0;
        std::uint32_t groups = 1;  // of `parts` argument rows: Foliage has one more for each fade step
    };

    const std::vector<std::uint32_t>& draw_order(const Job& job) const;  // the buckets, as append() adds their draws
    void find_seen(Job& job, const std::vector<GpuCullView>& views, bool depthZeroToOne);
    void release(std::uint32_t s);
    void drop_variant(std::uint32_t index);  // no record uses it
    void lift(std::uint32_t s);
    void touch(std::uint32_t s);  // dirty
    void queue_sway(std::uint32_t s);
    void sync_sway();                 // counts the queued records in their cells
    void set_sway(Variant& v) const;  // from its MeshRenderer and the wind of needs_
    void log_shadow(const Slot& slot) {
        log_box(slot.lo - Vec3{slot.pad, slot.pad, slot.pad}, slot.hi + Vec3{slot.pad, slot.pad, slot.pad});
    }
    // Asks for what the cuts of `job` wrote and takes what an earlier frame's did.
    void read_cuts(Gpu& gpu, Job& job, std::uint32_t mainView);
    void place(Slot& slot, const Mat4& model);
    void drop_skin(Slot& slot);
    void update_skins(World& world);  // the poses of this frame
    // The level the culling kernel draws (gpu_cull.glsl, gc_pick and its hysteresis); `before`: the one it drew.
    static std::uint32_t level_of(const Variant& v, const Mat4& model, const GpuRayLens& lens, std::uint32_t before);
    void log_box(const Vec3& lo, const Vec3& hi);  // where a shadow changed
    void forget_log();                             // every reader draws everything anew
    void update_unions();
    bool in_view(const std::pair<Vec3, Vec3>& box, const GpuCullView& view, bool depthZeroToOne) const;
    void zero_args(Job& job, std::uint32_t viewCount, std::size_t argWords);
    std::uint32_t variant_for(const SceneMesh& sm);
    GpuStay stays(const World& world, const SceneMesh& sm);
    bool paged(const TextureAsset* texture);  // a virtual texture
    void layout();
    void step_history(std::uint64_t postSerial);
    void give_up();  // a buffer failed: warns once
    bool upload(Gpu& gpu, std::uint64_t frameSerial);
    bool upload_boxes(Gpu& gpu, std::uint64_t frameSerial);
    bool dispatch(Gpu& gpu, Job& job, std::uint64_t frameSerial);
    void run_kernel(Gpu& gpu, Job& job, const Job& stateOf);
    void forget(Gpu& gpu);  // reset() but for the clusters' models
    void refresh_clusters(Gpu& gpu);
    bool clusters_able(Gpu& gpu);
    bool plan_cuts(Gpu& gpu, Job& job, const std::vector<GpuCullView>& views, const GpuCullCamera& camera,
                   std::uint64_t frameSerial);
    void run_cuts(Gpu& gpu, Job& job, std::size_t first, std::size_t end);
    bool lay_out_cuts(Gpu& gpu, Job& job, std::uint64_t frameSerial);
    void read_counts(Job& job);

    std::vector<Slot> slots_;
    std::vector<std::uint32_t> free_, slotOf_, held_, changed_, moved_, dirty_;
    std::vector<std::uint32_t> lifted_;
    std::vector<std::uint32_t> swayPending_;
    std::unordered_map<std::uint64_t, SwayCell> swayCells_;
    std::uint64_t windKey_ = 0;
    std::vector<std::uint8_t> verdict_;
    std::vector<GpuHistory> left_;
    std::vector<Entity> joined_;
    GpuNeeds needs_;
    std::uint64_t needsKey_ = 0, probesKey_ = 0;
    bool rejudgeAll_ = false;  // of this build: what the records were judged by changed
    bool repick_ = false;      // of this build: the reflection probes changed
    std::uint32_t rejudged_ = 0;
    std::array<int, std::size_t(GpuStay::Count)> stayed_{};
    std::unordered_map<const TextureAsset*, bool> paged_;  // of the current assets
    std::vector<Mat4> models_;                             // of check(): kept, so a still scene allocates nothing
    std::vector<Variant> variants_;
    std::unordered_multimap<std::size_t, std::uint32_t> variantByHash_;
    std::vector<Bucket> buckets_;
    Assets* assets_ = nullptr;
    std::uint64_t build_ = 0;
    std::uint64_t assetGeneration_ = 0;
    std::uint64_t postSerial_ = 0;
    std::uint64_t layoutVersion_ = 1;
    GpuSkins skins_;
    std::uint32_t boxCap_ = 0;  // boxes the tables have room for, after the buckets
    bool skinBoxesDirty_ = false;
    // ray_records: what a record says (rayContent_), and which records there are and the group of each (rayStructure_).
    std::uint64_t rayContent_ = 1, rayStructure_ = 1;
    std::uint64_t listContent_ = 0, listStructure_ = 0, rayWalked_ = 0;
    std::unique_ptr<GpuRayScene> rayList_;
    GpuRayLens rayLens_;
    bool rayLensed_ = false, rayLods_ = false;  // the list was picked with a lens; some record of it has levels
    bool clustersOn_ = false, clustersFailed_ = false;
    bool clustered_ = false;          // some variant is drawn as clusters
    std::uint64_t clusterFrame_ = 0;  // the frame of the last build with clusters: of the staging buffers of a capture
    std::uint64_t contentVersion_ = 0;  // of the instance records on the GPU: what the cuts are made from
    std::vector<Vec3> log_;             // pairs: the boxes where shadows changed (page_changes)
    std::uint64_t logBase_ = 1;         // the boxes that left the front of log_
    std::uint64_t logAsked_ = 0;        // the build of the last page_changes
    std::uint32_t variantSerial_ = 0;
    bool clusterReadBack_ = true, canReadClusters_ = false;
    ClusterPasses::WantSink cluster_wants();
    float pixelError_ = 1.0f;
    ImportLimits limits_;
    std::uint32_t live_ = 0;
    std::uint32_t rows_ = 0, argRows_ = 0;         // of one view
    std::vector<std::unique_ptr<Plants>> plants_;  // by field (null: free)
    std::uint32_t plantCount_ = 0;                 // records of every field
    std::uint32_t plantAt_ = 0;                    // the first of them, past the entities' slots
    // A field keeps its range while it lives: up to plantHigh_ (from plantAt_) is a field's records or zeros.
    std::uint32_t plantHigh_ = 0;
    std::vector<std::pair<std::uint32_t, std::uint32_t>> plantHoles_;  // ranges to zero: what dropped fields left
    bool plantsDirty_ = false;                                         // some field or hole has to be uploaded
    bool plantsAll_ = true;                                            // ... and every one of them
    std::uint64_t plantsMade_ = 0, plantsSent_ = 0, culledSerial_ = 0;
    std::uint32_t plantSerial_ = 0;                              // the generation of the records of a field
    std::array<float, kPushGroups * kPushActors * 4> pushed_{};  // of the last culling: where shadows moved
    bool linear_ = false;
    bool layoutDirty_ = false;
    bool boxesDirty_ = true;
    std::vector<std::pair<Vec3, Vec3>> unions_;  // the world box of each variant and winding (find_seen)
    mutable std::vector<std::uint32_t> drawn_;   // of draw_order(): kept, so a frame allocates nothing
    std::uint64_t unionsVersion_ = ~0ull;
    Vec3 casterMin_, casterMax_, receiverMin_, receiverMax_;
    bool anyCaster_ = false, anyReceiver_ = false;

    struct Gpu_;  // the buffers, the shader and the jobs
    std::unique_ptr<Gpu_> buffers_;
};

}  // namespace fa::render
