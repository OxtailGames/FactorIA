// The 3D world of one frame, gathered once and shared by every camera job (the cameras, the render targets, the
// CameraViews): each MeshRenderer with its drawn matrix, its resolved assets, its bounds and the hashes of its
// overrides. A camera then only tests its frustum and tag mask over the list and sorts its own blended meshes
// (Renderer::Impl::gather_meshes). docs/design/ARCHITECTURE_RENDERING.md, "Rendering".
#pragma once

#include <algorithm>
#include <atomic>
#include <cstdint>
#include <deque>
#include <map>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

#include "geo_cache_draw.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/world.h"
#include "fa/render/billboard.h"
#include "mesh_batch.h"
#include "renderer_voxel.h"

namespace fa::render {

class GpuScene;
class Gpu;

// The 3D gather of a frame (the scene's matrices, boxes and hashes, a camera's frustum tests) runs as jobs from this many
// MeshRenderers on, kMeshGrain per chunk: an item costs ~1 us (a skinned one several), a chunk a few to hand out.
constexpr std::size_t kParallelMeshes = 256;
constexpr std::size_t kMeshGrain = 64;

// (palette_of, the palette of glTF skin `skin` of an animator, lives in mesh_batch.h with the rest of the skin layout.)

// The culling box of `mesh` as `mr` is drawn: the mesh's own, or, for a skinned mesh whose Animator has a pose, the box of
// every skinned part carried by the joints of its own skin, joined with the rest. `anim` is set when the mesh is drawn
// deformed by that Animator's palette (such an item shares a batch with the others of its mesh and material, unless it also blends
// morph targets).
// Morph targets (M108.1): when `morphed` is given, it is set when a part with morph targets on the GPU (SubMesh::morphView) blends one
// (a resolved weight other than 0: from `morphW`, the entity's MorphWeights, through the names, or the part's default weights when it has
// none; morph.h, morph_weight_sum): that part's box grows by the sum of the |weights| times its longest delta on every side, before the joints carry it.
void mesh_cull_bounds(const MeshAsset& mesh, const Animator* animator, Vec3& bmin, Vec3& bmax, const Animator*& anim,
                      const MorphWeights* morphW = nullptr, bool* morphed = nullptr);

// Whether `mr` draws `mesh` as a transmissive surface (glass, liquid; M73.6b): MeshRenderer.transmission above 0, or the transmission of a
// glTF part of the model (KHR_materials_transmission) when the field is 0. A material that is a full shader draws none (it has no template
// to read the picture behind it with), and neither does an unlit mesh or a material with lighting "unlit".
bool mesh_is_transmissive(const MeshRenderer& mr, const MeshAsset& mesh, const MaterialAsset* material);

// The transmission of one part as the draw uses it (M73.6b; the ray traced translucency, M79-P3b, reads the same numbers): the glTF material's
// values (KHR_materials_ior, transmission, volume), each replaced by the MeshRenderer's when that is not at its default. A MeshRenderer value
// outside its range is clamped, NaN counts as the default. The attenuation colour is in the scene's colour space (`linear`).
struct PartTransmission {
    float ior = 1.5f;                                // 1 to 3
    float transmission = 0.0f;                       // 0 to 1
    float thickness = 0.0f;                          // metres, 0 to 1000
    float attenuationDistance = 0.0f;                // metres, 0 to 100000 (0 = no tint)
    float attenuationColor[3] = {1.0f, 1.0f, 1.0f};  // 0 to 1
};
PartTransmission resolve_part_transmission(const MeshRenderer& mr, const SubMesh& part, bool linear);

// Whether `mr` is drawn with the blended meshes (far to near) rather than the opaque ones. The alphaMode of a material
// decides; without one, a translucent colour or a blended glTF part does. A transmissive mesh (mesh_is_transmissive) is always one of them:
// it is drawn after the opaque picture is finished, because it reads it.
bool mesh_is_blended(const MeshRenderer& mr, const MeshAsset& mesh, const MaterialAsset* material);

// Hashes of MeshRenderer.materialParams and materialColors: items with different overrides never share a draw. They were
// computed (dump + hash) per mesh, per camera, per frame; now a copy of each entity's JSON is kept and a hash is made again
// only when the value differs from the copy (a JSON comparison, no allocation). Nothing in the scene module counts the
// writes of a component (any code holding the MeshRenderer may assign its fields), so comparing is the one place that
// sees every write: through the reflection, a script, a command, a prefab, the inspector or an undo.
class MaterialHashCache {
public:
    struct Entry {
        Json params, colors;  // the values the hashes are of (null = no overrides)
        std::size_t paramsHash = 0, colorsHash = 0;
        std::size_t leftOutKey =
            0;                   // the instancedKey of the material the params hash was made for (names it left out)
        std::uint64_t seen = 0;  // the frame that last asked for it
    };
    // Starts a frame: the entries it does not ask for are dropped at end_frame().
    void begin_frame() {
        ++frame_;
        touched_ = 0;
    }
    // A build over a subtree (RenderScene::build with a scopeRoot) must not call begin_frame / end_frame: it asks for the
    // entries of that subtree only, and end_frame would drop the rest, which the next frame of the whole world rehashes.
    // The entry of `e` (made if missing), marked as used this frame. Pointers stay valid until end_frame().
    Entry* touch(Entity e);
    // Makes the hashes of `entry` right for these values (nullptr = none, hash 0): when they equal the kept copy, nothing is
    // computed. "Equal" is Json::operator==, which finds 1 and 1.0 equal (and 0.0 and -0.0) while dump() prints them
    // differently ("1" and "1.0"). So after an edit from 1 to 1.0 the kept hash stays the one of "1", and two entities with
    // the same overrides written differently can hash differently, or alike, depending on the history of their edits: the
    // batches then split (or merge) by edit history. The pixels are the same either way, as the shader reads the numbers,
    // not the text. Entries of different entities may be refreshed from different threads at once.
    // `leftOut` = the names of the material's instanced params (MaterialAsset::instancedNames, `leftOutKey` its
    // instancedKey): they travel in the instance buffer, so their values are not part of the params hash and entities
    // that differ only there share a draw. Overrides with nothing else hash as none (0).
    void refresh(Entry& entry, const Json* params, const Json* colors,
                 const std::vector<std::string>* leftOut = nullptr, std::size_t leftOutKey = 0);
    // Drops the entries nobody asked for this frame (entities that died, were hidden or lost their overrides), so a slot
    // that is reused starts from nothing.
    void end_frame();
    // Both hashes of `e` in one call: touch + refresh. `material` = the entity's material (null = none): its instanced
    // params are left out of the hash, as in RenderScene::build.
    void hashes(Entity e, const Json* params, const Json* colors, std::size_t& paramsHash, std::size_t& colorsHash,
                const MaterialAsset* material = nullptr);
    std::size_t size() const { return entries_.size(); }
    // Hashes computed since the cache was made (a test looks at it: no edit, no new hash).
    std::uint64_t computed() const { return computed_.load(std::memory_order_relaxed); }
    void clear() { entries_.clear(); }

private:
    std::unordered_map<std::uint64_t, Entry> entries_;  // by Entity::bits()
    std::uint64_t frame_ = 0;
    std::size_t touched_ = 0;  // DISTINCT entries asked for this frame (a second touch of one counts once)
    std::atomic<std::uint64_t> computed_{0};
};

// The sprite of a Billboard (M109) as the mesh path draws it: the quad Assets::sprite_quad makes for `region` and the flips, placed per
// camera by billboard_model.
struct BillboardDraw {
    BillboardMode mode = BillboardMode::Cylindrical;
    Vec2 size{1, 1};  // world size of the quad before the entity's scale
    Vec2 pivot{0.5f, 0.5f};
    Rect region;  // texture pixels, top-left origin; a zero size = the whole texture
    bool flipX = false, flipY = false;
    float cutoff = 0.5f;
};

// One MeshRenderer of the scene (or, with `billboard`, the sprite of a Billboard, whose `mr` is one of the scene's own).
struct SceneMesh {
    const MeshRenderer* mr = nullptr;
    Entity entity;
    Mat4 model;                   // World::drawn_matrix
    MeshAsset* mesh = nullptr;    // MeshRenderer.mesh (the nearest level: lods are chosen per camera)
    TextureAsset* tex = nullptr;  // as MeshItem
    TextureAsset* normalTex = nullptr;
    MaterialAsset* material = nullptr;
    Color flash{0, 0, 0, 0};               // feel.h flash, a = 0 when none
    const Animator* anim = nullptr;        // drawn skinned by this Animator's palette
    const MorphWeights* morphW = nullptr;  // the entity's MorphWeights (null = none: the mesh's default weights)
    bool morph = false;                 // a part blends a morph target (mesh_cull_bounds): never batched with another
    Vec3 bmin{0, 0, 0}, bmax{0, 0, 0};  // culling box of `mesh` (mesh_cull_bounds)
    std::size_t paramsHash = 0, colorsHash = 0;
    bool blended = false;
    bool noCull =
        false;  // reads compute buffers with no instanceBounds: never frustum-culled (MeshRenderer.instanceBounds)
    // SortKeyTable key of the item as the scene sees it (a camera redoes it for `special` ones).
    std::uint64_t sortKey = 0;
    bool keyed = false;
    LightmapUse lm;  // lit by a baked lightmap (SceneSettings.lightmaps, M73.4a); lm.mesh null = not
    // Baked light probes (M73.4d): what a mesh without a lightmap receives instead of the sky ambient; points into
    // a vector of the RenderScene (null = no probes reach it, or none are baked), probeKey = probe_light_key of it.
    const ProbeLight* probe = nullptr;
    std::uint64_t probeKey =
        0;           // the light probe key with the reflection pick folded in (they choose different draws too)
    ProbePick refl;  // the reflection probes that reach the mesh (probe_select.h); none without volumes
    // MeshRenderer.receiveGI is off and the ProbeVolumes are read per pixel: the draw must not read them (billboards and
    // canvases have receiveGI off only because they are never lightmapped, so they do read them).
    bool noVolumeLight = false;
    bool hasLods = false;  // MeshRenderer.lods: mesh, box and blending are chosen again per camera
    // The LodGroups above the mesh (M75.1): chain entries lodChains()[chainFirst .. + chainCount), each (group index << 4) | child
    // index of the group (15 = a child past the ninth level, never drawn). The mesh is drawn only when every group above it shows that child.
    std::uint32_t chainFirst = 0, chainCount = 0;
    // texture or normalMap is a render target ("target:<name>"): which image that is depends on the job that draws (a
    // camera's own target is the checker in its own frame), so every job resolves the texture again.
    bool liveTextures = false;
    std::vector<std::string> targets;  // the names of the render targets this mesh shows (only when asked for)
    // The HLOD proxy of a LodGroup (M75 P1d): a mesh made for the group (`mr` is one of the scene's own default MeshRenderers, `entity` the group's)
    // that stands for its whole subtree. 0 = an ordinary MeshRenderer; else 1 + the index in lod_groups() of the group it belongs to (set once the
    // groups are known). A camera draws it only where hlod_proxy_shown says so.
    std::uint32_t hlodGroup = 0;
    bool hlodProxy = false;  // the mesh is a proxy (hlodGroup is set for it by build_lod_groups)
    // The mesh is the HLOD proxy of a streamed cell that is not loaded (EntityInfo::streamedProxy, M75 P1e): an ordinary MeshRenderer that
    // renderStats.hlodProxies counts too.
    bool streamProxy = false;
    // The sprite of a Billboard: `mr` is one of the scene's own MeshRenderers (made from the Sprite and the Billboard), `mesh` its quad, `model`
    // the matrix for a camera that looks along -Z (the cameras place it again: gather_meshes).
    bool billboard = false;
    BillboardDraw bb;
    Mat4 entityModel;  // World::drawn_matrix of the entity (a Billboard's `model` is already placed)
    // The rectangle of a WorldCanvas (renderer_canvas.cpp): `mr` is one of the scene's own MeshRenderers, `canvasMesh` the
    // rectangle and `canvasTex` the image of its widgets, sampled clamped; only its front faces are drawn.
    MeshAsset* canvasMesh = nullptr;
    TextureAsset* canvasTex = nullptr;
    // One material slot of a GeometryCache (geo_cache_draw.h): `mr` is one of the scene's own MeshRenderers, made from the
    // component, and `geo` the slot's mesh. geoMoves: its vertices can differ from the frame before's.
    MeshAsset* geo = nullptr;
    bool geoMoves = false;
    GeoAnim* geoAnim = nullptr;  // the track plays from the GPU: `geo` is shared by every entity of the cache
    // A piece of a VoxelVolume chunk (M107.3e), where `model` is the matrix of the whole volume. voxelDist: the sort distance of the piece is
    // the one to voxelCentre (the middle of the chunk, in the volume's local space), not to the entity's origin, so two blended chunks of one
    // volume sort apart. The LOD level is picked by the distance to the volume's box voxelMin..voxelMax (local space; 0 inside it).
    bool voxelDist = false;
    Vec3 voxelCentre{0, 0, 0}, voxelMin{0, 0, 0}, voxelMax{0, 0, 0};
};

// The distance from `cam` to the world box of the local box lo..hi placed by `model` (0 when `cam` is inside it): the box is the one that
// bounds its 8 corners, so a turned volume is measured to a box a little larger than itself.
inline float voxel_box_distance(const Mat4& model, Vec3 lo, Vec3 hi, Vec3 cam) {
    Vec3 wlo{3.0e38f, 3.0e38f, 3.0e38f}, whi{-3.0e38f, -3.0e38f, -3.0e38f};
    for (int i = 0; i < 8; ++i) {
        const Vec3 w = model.transform_point(Vec3{(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z});
        wlo = Vec3{std::min(wlo.x, w.x), std::min(wlo.y, w.y), std::min(wlo.z, w.z)};
        whi = Vec3{std::max(whi.x, w.x), std::max(whi.y, w.y), std::max(whi.z, w.z)};
    }
    const Vec3 d{std::max({wlo.x - cam.x, 0.0f, cam.x - whi.x}), std::max({wlo.y - cam.y, 0.0f, cam.y - whi.y}),
                 std::max({wlo.z - cam.z, 0.0f, cam.z - whi.z})};
    return length(d);
}

// A LodGroup of the scene (M75.1) with the sphere that bounds the meshes of its whole subtree, in world space.
struct SceneLodGroup {
    Entity entity;
    const LodGroup* group = nullptr;
    Vec3 origin{0, 0,
                0};  // the group entity's position: the distance of a group is measured to it, as of a MeshRenderer
    float radius = 0.0f;  // of the sphere around the boxes of every mesh of the subtree; 0 = the subtree draws no mesh
    int children = 0;
    bool proxy =
        false;  // LodGroup.hlodProxy is set and its mesh was read: the proxy is a mesh of the scene (SceneMesh::hlodGroup)
};

// What a WorldCanvas is drawn with in the world (set_canvases).
struct CanvasSurface {
    TextureAsset* tex = nullptr;
    MeshAsset* mesh = nullptr;
};

class RenderScene {
public:
    // The canvases the next builds draw, by the entity's bits: those with an image that are hidden by the scene (not
    // WorldCanvas.onTop, whose rectangles are quads of each camera's frame).
    void set_canvases(const World* world, std::unordered_map<std::uint64_t, CanvasSurface> canvases) {
        canvasWorld_ = world;
        canvases_ = std::move(canvases);
    }
    // Forgets what the scene kept of the VoxelVolumes (the chunk versions the meshes in Assets were made from): called when Assets drops
    // every mesh (Renderer::clear_asset_cache), so the next frame puts them in again.
    void forget_voxels() { voxelCache_.clear(); }
    // Gathers every MeshRenderer that is active (and, with `scopeRoot`, inside that subtree: Renderer::capture_world), with
    // the asset lookups on this thread and the matrices, flashes, boxes and hashes as jobs ("render.mesh_matrices",
    // "render.mesh_cull"). The order is the world's own, whatever the job threads. `wantTargets` also lists, per mesh, the
    // render targets it shows.
    // `probeVolumes`: the boxes of this frame's reflection probes (null or empty = none: every mesh reflects the sky).
    // `gpu` (renderer_gpu_scene.h, a build of the whole world only): the MeshRenderers it holds or takes over are not in
    // meshes(), and every camera that draws from this build also culls and draws them.
    void build(World& world, Assets& assets, Entity scopeRoot, bool wantTargets,
               const std::vector<ProbeVolume>* probeVolumes = nullptr, GpuScene* gpu = nullptr, Gpu* device = nullptr,
               bool linear = false);
    GpuScene* gpu_scene() const { return gpuScene_; }
    const std::vector<SceneMesh>& meshes() const { return meshes_; }
    // The LodGroups of the scene and the chains of SceneMesh::chainFirst (M75.1); empty when the world has no LodGroup.
    const std::vector<SceneLodGroup>& lod_groups() const { return lodGroups_; }
    const std::vector<std::uint32_t>& lod_chains() const { return lodChains_; }
    // Some mesh has lods or some LodGroup exists: the cameras then pick levels. False costs a gather one check.
    bool has_lods() const { return anyLods_ || !lodGroups_.empty(); }
    Entity scope() const { return scope_; }
    bool built() const { return built_; }
    // How many times a proxy path was looked for on disk (a stat) since this scene was made: once per path until an asset reloads. A test
    // looks at it.
    std::uint64_t hlod_existence_checks() const { return hlodChecks_; }
    MaterialHashCache& hash_cache() { return hashes_; }
    // The ranks the meshes' sort keys were made with; valid() is false when a field had more values than its bits hold.
    const SortKeyTable& sort_table() const { return sortTable_; }
    // True when the scene's lightmap manifest carries baked light probes this frame.
    bool has_probes() const { return hasProbes_; }
    // True: the ProbeVolumes light the pixels (renderer_probe_volumes.cpp), so the next build reads only the LightProbeGroups
    // per mesh.
    void set_volumes_on_gpu(bool onGpu) { volumesOnGpu_ = onGpu; }
    // Sky tables of the probe volumes worked out since this scene was made: a frame with the same sky adds none. A test
    // looks at it.
    std::size_t sky_tables_computed() const { return probeSkies_.computed; }
    // Forgets the meshes (the world they point into may go away) but keeps the hash cache.
    void reset() {
        meshes_.clear();
        gpuScene_ = nullptr;
        sortTable_.clear();
        probeLights_.clear();
        hasProbes_ = false;
        built_ = false;
        lodGroups_.clear();
        lodChains_.clear();
        hlodRenderers_.clear();
        billboardRenderers_.clear();
        canvasRenderers_.clear();
        geoRenderers_.clear();
        anyLods_ = false;
    }
    // Frames (builds of the whole world or of a subtree) whose sort keys did not fit (SortKeyTable limits): their opaque
    // meshes were sorted by the comparator, slower but with the same result. Counted since the scene was made; the first one
    // also logs a warning that names the limit.
    std::uint64_t sort_key_fallbacks() const { return sortKeyFallbacks_; }

private:
    std::vector<SceneMesh> meshes_;
    MaterialHashCache hashes_;
    SortKeyTable sortTable_;
    // Work buffers of build(), kept between frames.
    std::vector<ProbeLight> probeLights_;  // SceneMesh::probe points here; sized once per build, only with baked probes
    bool hasProbes_ = false;
    bool volumesOnGpu_ = false;
    ProbeSkyCache probeSkies_;  // the sky tables of the probe volumes: a frame with the same sky works out none
    std::vector<SortFields> fields_;
    std::vector<std::string_view> lodNames_;
    std::vector<std::uint64_t> keys_;
    std::vector<MaterialHashCache::Entry*> entries_;
    std::uint64_t sortKeyFallbacks_ = 0;
    std::vector<SceneLodGroup> lodGroups_;
    std::vector<std::uint32_t> lodChains_;
    std::vector<std::uint32_t> meshOf_;  // build_lod_groups' scratch: entity index -> index in meshes_
    std::vector<std::uint32_t>
        proxyOf_;  // the same for the HLOD proxy meshes (a group entity may have its own MeshRenderer too)
    std::deque<MeshRenderer>
        hlodRenderers_;  // the MeshRenderers of the proxy meshes (SceneMesh::mr points here); pointers stay good
    std::deque<MeshRenderer> billboardRenderers_;  // the same for the sprites of the Billboards (SceneMesh::billboard)
    // The chunks of the VoxelVolumes (M107.3e): entity bits -> the MeshRenderers its chunks are drawn with (SceneMesh::mr points into them),
    // kept between frames; an entity no whole-world build found is dropped (voxelBuild_ counts those builds).
    // Keyed by the world it was found in (an address, only compared: never dereferenced) and the entity's bits: two worlds drawn by one
    // renderer have entities with the same bits.
    std::map<std::pair<const World*, std::uint64_t>, VoxelEntityCache> voxelCache_;
    std::uint64_t voxelBuild_ = 0;
    bool anyLods_ = false;
    std::unordered_set<std::string>
        hlodChecked_;  // the .glb/.gltf proxy paths looked for on disk since the last asset reload
    std::uint64_t hlodCheckedGen_ = ~std::uint64_t(0);  // Assets::reload_generation() the set was made at
    std::uint64_t hlodChecks_ = 0;
    void add_hlod_proxies(World& world, Assets& assets, Entity scopeRoot);
    void add_billboards(World& world, Assets& assets, Entity scopeRoot);
    void add_canvases(World& world, Entity scopeRoot);
    const World* canvasWorld_ = nullptr;  // whose entities canvases_ names
    std::unordered_map<std::uint64_t, CanvasSurface> canvases_;
    std::deque<MeshRenderer> canvasRenderers_;  // as billboardRenderers_, for the WorldCanvas rectangles
    void add_voxel_volumes(World& world, Assets& assets, Entity scopeRoot);
    void add_geometry_caches(World& world, Assets& assets, Entity scopeRoot);
    std::deque<MeshRenderer> geoRenderers_;  // the MeshRenderers of the GeometryCaches' slots (SceneMesh::geo)
    std::vector<GeoCacheDraw> geoDraws_;     // add_geometry_caches' scratch
    void build_lod_groups(World& world, Entity scopeRoot);
    Entity scope_;
    GpuScene* gpuScene_ = nullptr;  // of the last build
    bool built_ = false;
};

// Where a mesh without a lightmap reads the light probes (M73.4d): the MeshRenderer.probeAnchor entity when it is alive,
// else the centre of the mesh's box (`bmin`..`bmax`, model space) in the world.
Vec3 probe_point(const World& world, const MeshRenderer& mr, const Mat4& model, Vec3 bmin, Vec3 bmax);
// The lattice point near `at` that neighbouring meshes share: the node of a 0.25 m lattice; with ProbeVolumes (`volumes`),
// with the height kept to 1/32 m.
Vec3 probe_node(Vec3 at, bool volumes);
// The light a mesh at `at` is drawn with, `node` being probe_light_at(probe_node(at)). LightProbeGroups alone: `node`.
// With ProbeVolumes, which keep a wall's two sides apart, `node` only where `at` reads about the same, else what `at` reads.
ProbeLight probe_drawn_light(const ProbeSet& set, Vec3 at, const std::vector<ProbeVolumeRead>& reads,
                             const ProbeLight& node);

// `e` is drawn inside `scopeRoot` (entity_active of a Frame with that scopeRoot): with none, active in the hierarchy; with
// one, the root and the descendants whose own flag and whose ancestors' flags below the root are on.
bool entity_active_in_scope(const World& w, Entity scopeRoot, Entity e);

}  // namespace fa::render
