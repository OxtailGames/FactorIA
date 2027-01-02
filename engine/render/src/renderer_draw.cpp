// Renderer::Impl, part 3: draw_view_job and draw_job, the passes of one frame's jobs.
#include "fa/render/billboard.h"
#include "color_space.h"
#include "light_clusters.h"
#include "light_layers.h"
#include "material_cost.h"
#include "physical_sky.h"
#include "mesh_buffer_draw.h"
#include "renderer_clusters.h"
#include "renderer_impl.h"
#include "fa/scene/ground_fx.h"
#include "fa/scene/jitter.h"
#include "fa/scene/real_world.h"
#include "fa/scene/retro3d.h"
#include "fa/scene/shells.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/weather.h"
#include "fa/scene/wind.h"
#include "shadow_cascades.h"
#include "sprite_buffer_draw.h"
#include "sprite_fx.h"
#include "streaming_wants.h"
#include "water2d.h"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <functional>
#include <iterator>
#include <limits>
#include <map>
#include <memory>
#include <optional>
#include <span>
#include <string>

#include "fa/core/features.h"
#include "fa/core/jobs.h"
#include "shaders/debug_quads.glsl.h"
#include "shaders/prepass_view.glsl.h"
#include "shaders/quad_motion.glsl.h"

namespace fa {

using render::part_base_color;  // mesh_batch.h
using render::to_scene;

// The roof map the frame holds is the one the light data texture packs (pack_light_texture reads kCoverCells floats from Frame::cover).
static_assert(sizeof(Frame::cover) == sizeof(float) * render::kCoverCells, "Frame::cover is kCoverCells floats");

// The 3D pipeline decisions of the frame (M89): the features of the slim "playable" player cut the 3D renderer out. Every cut
// is `<feature>_on() && <the decision as it was>`, so the full player behaves as before; in a build that fixes its profile
// (FA_FEATURES_FIXED) the call is a constant and the compiler drops the code behind a false one. A run-time flag (ctx.doShadows,
// ctx.doPrepass...) does not fold, so the guard sits on the branch that holds the call, not on the flag.
namespace {
// Mesh3D: meshes, their culling and batching, skinning, decals, the prepass and G-buffer, shadow maps, the mesh pipelines.
inline bool mesh3d_on() { return feature_on(player_features(), Feature::Mesh3D); }
// Lighting3D: 3D lights, clusters, reflection probes and GI, the sky environment, the physical sky.
inline bool lighting3d_on() { return feature_on(player_features(), Feature::Lighting3D); }
// Terrain: terrains, foliage, impostors, areas and portals, occlusion and the depth pyramid.
inline bool terrain_on() { return feature_on(player_features(), Feature::Terrain); }
// PostFx3D: SSAO, SSR, depth of field, motion blur, TAA, volumetric fog, contact shadows, subsurface scattering.
inline bool postfx3d_on() { return feature_on(player_features(), Feature::PostFx3D); }
// RayTracing: the ray tracing scene, the traced shadows, reflections, AO, GI and translucency and the path tracer.
inline bool raytracing_on() { return feature_on(player_features(), Feature::RayTracing); }
// Upscalers: the temporal upscaler, MetalFX, the vendor SDKs (and Ray Reconstruction), frame generation. The spatial upscaler stays.
inline bool upscalers_on() { return feature_on(player_features(), Feature::Upscalers); }
// CustomShaders: the materials of sprites, sky and post passes written by the game.
inline bool customshaders_on() { return feature_on(player_features(), Feature::CustomShaders); }
}  // namespace

// ---------------------------------------------------------------------------
// The state of one draw_job, shared by its phases: what the lambdas of the former single function captured. Every phase
// says what it reads and what it writes (the declared reads and writes of a future frame-graph pass).
// ---------------------------------------------------------------------------

struct Renderer::Impl::Px {
    int x = 0, y = 0, w = 0, h = 0;
};

// What one part of an item is drawn with. A material that built uses its own programs; one that failed uses the engine's
// programs as the error material (unlit magenta, white textures, no emission).
struct Renderer::Impl::PartDraw {
    MaterialAsset* mat = nullptr;
    bool error = false;
    TextureAsset *tex = nullptr, *normal = nullptr, *mr = nullptr, *occlusion = nullptr, *emissive = nullptr;
    gpu::View
        lightmap{};  // the lightmap page of the entity (view 26 of the engine's program); id 0 = none, a white texel is bound
    bool nearest = false;  // M80.4: the textures of the surface are sampled without filtering (the entity's retro look)
    bool clamp = false;    // a WorldCanvas's image: clamped to its edges instead of repeated
    bool clip = false;     // `mat` is the engine's clip material (renderer_clip.h): the part's own alphaMode "clip"
    // MeshRenderer.groundBlend: the ground's atlas goes in the place of the (absent) emissive map.
    bool groundBlend = false;
    // The virtual textures this draw reads from their pages (vt_bind; null = the whole copy), in the order of fa_vt.
    const render::VtUse* vt[render::kVtMaps]{};
};

// The packed params and textures of a custom material for one batch (its overrides are the same for every item).
struct Renderer::Impl::MaterialInputs {
    float params[kMaterialBlockRows][4];
    TextureAsset* textures[kMaxMaterialTextures]{};
    // A texture for the VERTEX stage's copy of a slot, where it differs from the fragment stage's (null = the same one). The terrain binds
    // its splat array to the fragment stage and the holes texture to the vertex stage of the same slot.
    TextureAsset* vsTextures[kMaxMaterialTextures]{};
    bool ground =
        false;  // a terrain node that reads its ground texture: bind_textures puts the atlases at the maps' slots
    bool water =
        false;  // the draw of a Water surface (M109): bind_textures puts the scene depth at its first material texture
};

// What draws the sky: the engine's own program (mat null) or a sky material (SceneSettings.skyMaterial) with its
// params, textures and the numbers of its uniform block. The main pass draws it into the picture and the environment
// bake (renderer_env.h) into the faces of a cube.
struct SkyDraw {
    MaterialAsset* mat = nullptr;
    const MaterialProgram* prog = nullptr;  // mat's program (null for the engine's)
    Renderer::Impl::MaterialInputs in{};
    float skyColor[3]{}, horizonColor[3]{}, sun[3]{0.0f, 1.0f, 0.0f};
    float time = 0.0f;
    float weather[4] = {
        0.0f, 0.0f, 0.0f,
        0.0f};  // fa_weather of the sky: the main pass sets it, the environment bake leaves 0 (the meshes' shader applies the flash to the baked sky)
    float weather2[4] = {0.0f, 0.0f, 0.0f, 0.0f};  // fa_weather2 of the sky, set and left like weather
    bool linear = false;
    // The physical sky (SceneSettings.skyModel): the engine's own program for it, with its state; `slot` is the table it reads
    // (0 the picture's, 1 the environment's).
    bool physical = false, sunDisc = false, nightSky = false;  // nightSky: the moon and the stars (the picture only)
    int slot = 0;
    PhysicalSkyState phys;
    // An HDRI (SceneSettings.environmentMap, renderer_hdri.h) instead of any of the above: its own program draws it.
    const HdriAsset* hdri = nullptr;
    float hdriRotation = 0.0f,
          hdriGain = 1.0f;  // degrees; the brightness (1 while the bake draws it: the bake's gain applies later)
};

// Holds references to the job's world and frame and a copy of its plan. It lives (Impl::jobContexts) from plan_job until the
// frame graph has run, because the callbacks of the job's passes use it; the world, the frame and the camera `plan.post`
// points to belong to the caller of plan_job, which keeps them until run_frame_graph().
// The sokol-shdc uniform blocks it holds are alignas(16): MSVC warns (C4324, an error under /WX) that the struct is padded.
#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4324)
#endif
struct Renderer::Impl::DrawContext {
    DrawContext(World& w, Frame& f, const JobPlan& p) : world(w), fr(f), plan(p), post(*p.post) {}
    World& world;
    Frame& fr;
    const JobPlan plan;
    const CameraInfo& post;
    JobEnv env;  // the sizes and images the job's passes draw with (a view job's are not the game target's)
    // plan_job: the viewports and clears of this job
    // hudAfterBloom: the screen-space items are drawn over the glowing game target (PostProcess.bloomScreenSpace false, no final pass).
    // hudAfterPost: the final passes of the frame write hudTarget and the screen-space items are drawn over it, in display space.
    bool hudAfterBloom = false, hudAfterPost = false, msaa = false, z01 = false;
    // M76-P3a: the upscale stage draws the screen-space items after it, at the output size (hud-over-upscale), not into the game image.
    // hudDisplay: the final pass ran, so the picture holds display values and the items are drawn as in hudAfterPost.
    bool hudOut = false, hudDisplay = false;
    bool noClip = false;  // draw_group: the items are on a panel in the world, which has no clip rectangles
    PostPlan
        postPlan;  // the post-processing stack of this job's camera (empty for the screen-only job and the view jobs)
    // Does this job begin the main pass? The screen-space job of a frame whose HUD goes over the bloom draws it after instead.
    bool doMainPass = false;
    Px fullPx, camPx;
    Gi2dJobPlan gi2d;  // gi2d_plan: the field this job's passes fill (inactive without an enabled GlobalIllumination2D)
    bool partial = false, clearByQuad = false, clearByLoad = false;
    int skinInfluences = 8;  // the influences a SkinVertexWide part blends (QualityLimits::maxSkinInfluences)
    bool rtCollected =
        false;  // gather_meshes: this job's meshes are the ray tracing scene's (it builds the BLASes and the TLAS)
    // gather_meshes, collect_lights, shadow_bounds, cull_and_batch
    std::vector<MeshItem> opaque, blended;
    ImpostorDraws impostorDraws;           // gather_meshes: what the MeshItems of the impostor cards point at
    std::deque<TerrainDraw> terrainDraws;  // gather_meshes: what the MeshItems of the terrains' nodes point at
    std::deque<WaterDraw> waterDraws;      // gather_meshes: what the MeshItems of the Water surfaces point at
    std::vector<LightData> lights;
    // collect_decals: the decals of the view in drawing order, and every texture path the Decals of the world name (sorted, normalised).
    std::vector<DecalItem> decals;
    std::vector<std::string> decalPaths;
    int shadowLight = -1;
    Vec3 lightDirForShadow{0, -1, 0};
    bool haveShadowCaster = false;
    bool doShadows = false;
    // Whether the sun has a shadow map in this job: cascades, or pages of its own.
    bool sun_shadowed() const;
    // The sun's shadow (collect_lights, shadow_bounds): the light's own settings, the cascades planned for this job (their maps, where each
    // sits in the atlas and where each ends), the atlas this job draws into (a copy of the target: a later job may replace the renderer's
    // when it needs more room) and the block the mesh fragment shaders read (fill_shadow_block).
    struct SunShadow {
        int resolution = 0;
        float bias = 0.0f, normalBias = 0.0f, softness = 1.0f, distance = 0.0f;
        ShadowFilter filter = ShadowFilter::Pcf;
    } sun;
    int cascades = 0;
    std::array<render::CascadeFit, render::kMaxShadowCascades> fits;
    std::array<float, render::kMaxShadowCascades + 1> splits{};
    render::ShadowAtlasLayout atlas;
    // The shadows of the point and spot lights (shadow_bounds): the lights that got maps, and per tile of the atlas layout (view) the
    // matrix of its shadow pass. The views are the tiles of the layout in order: the cascades the sun asked for (sunViews of them, the
    // first `cascades` placed), then the tiles of localPlan.lights. A view with no map has an identity matrix and is never drawn.
    render::LocalShadowPlan localPlan;
    std::vector<render::LocalShadowInput>
        localInputs;                              // what each wanted (indices of the plan's `light` are table indexes)
    std::vector<render::LocalTileFit> localFits;  // per local tile, in the order of the layout from sunViews on
    std::vector<Mat4> viewProj;                   // per view
    int sunViews = 0;
    std::vector<render::ShadowRun> shadowRuns;  // the runs of every batch (MeshBatch::runFirst)
    long long localShadowBase = -1;             // upload_lights: the shadow region in the light data texture
    long long pageTableBase = -1;               // upload_lights: the first texel of the sun's page table there
    std::span<render::VtUse> vtUse;             // upload_lights: the virtual textures the job draws (Impl::vtLists)
    bool ground = false;  // gather_meshes: the job draws a terrain with a ground texture (renderer_ground.h)
    std::vector<std::uint64_t> composedDecals;  // gather_meshes: the decals that are in it, sorted
    std::uint64_t vtSignature = 0;              // ... and a hash of where it draws them
    Target shadowTgt;
    mesh_fa_shadows_t shadowU{};
    // The sun in pages (SceneSettings.shadowMethod "virtual"; shadow_bounds): no cascades, its maps are vsmJob->atlas.
    // shadowSample is the image the lit passes read: the pages' atlas for such a job, else shadowTgt. noVsm: the pages could
    // not be planned, the job takes cascades.
    bool vsm = false, noVsm = false;
    render::VsmJob* vsmJob = nullptr;
    Target shadowSample;
    // plan_prepass: this job declares the prepass (its image is a transient of the graph, PostPlan::prepass) and, with a debug view on,
    // the pass that paints it over the game image.
    bool doPrepass = false, debugPrepass = false;
    // M79-P0c, the thin G-buffer: plan_prepass decided the job draws it (PostPlan::needsGbuffer, the GPU made the images); build_graph declares the
    // "gbuffer" pass and the images (PostPlan::gbufferAlbedo / gbufferMaterial).
    bool doGbuffer = false;
    // M88, the counting debug views (overdraw, cost, uvDensity): plan_debug_view decided the job draws the "debug-view" pass and paints it.
    // debugUnit: what one count adds to the image's red channel (1 in RGBA16F; 8/255 in RGBA8, 1/8 for the texel density there).
    bool doDebugView = false;
    // What the job's visibility buffer resolves, for the cost view (draw_visibility).
    std::vector<VisDraw> countResolved;
    float debugUnit = 1.0f;
    // The G-buffer programs of the terrain and of the impostor cards exist (plan_prepass makes them when the job's opaque batches hold such a draw, so
    // that none is made while the frame graph runs); gbuffer_pass draws their batches only when set.
    bool gbufferTerrainOk = false, gbufferImpostorOk = false;
    // M76 motion vectors: cull_and_batch keeps the previous model of every drawn instance (`prevMats`, uploaded to `prevInst`) when the camera
    // asks for the velocity image (collectPrev); plan_prepass decides whether the prepass writes it (doVelocity, build_graph makes the image).
    bool collectPrev = false, doVelocity = false;
    // cull_and_batch: the camera the pictures are seen through when fr.cam is the culling volume of two eyes.
    const CameraInfo* seenBy = nullptr;
    std::vector<PrevModelRows>
        prevRows;  // fill_prev_models: the previous model of every opaque item (MeshItem::prevIdx)
    std::vector<PrevModelRows> prevMats;  // build_batches: the same, one per drawn instance, in the order of mainMats
    gpu::Buffer prevInst{};
    // plan_quad_motion (M76-P1d): the job draws the quads of the world into the velocity image (doQuadVel) and into the reactive mask
    // (doQuadReact); `ownVelocity`: the job has no prepass, so the velocity image is a transient of its own (cleared to the sentinel);
    // `depthTest`: the quads are tested against the prepass. `vmotion` is the per-vertex motion of the quad stream (build_quad_stream).
    bool doQuadVel = false, doQuadReact = false, ownVelocity = false, quadDepthTest = false;
    gpu::Buffer vmotion{};
    // upload_prev_palettes (M76-P1c): the previous joint palettes of the skinned draws of the prepass in one RGBA32F image (`prevPalView`, empty = none);
    // `prevPalBase` has the first texel of the palettes of the item at that index of `opaque` (its skin 0's; the others follow, each as long as
    // its skin needs: skin_texel_offset), key `prev_palette_key`. The CPU copy is Impl::prevPalTexels (a
    // DrawContext is made again every frame, so a vector here would not keep its capacity).
    gpu::View prevPalView{};
    std::unordered_map<std::uint64_t, int> prevPalBase;
    // upload_skin_palettes: the CURRENT joint palettes of the skinned items of the job in one RGBA32F image (`skinPalView`, empty = none) that every
    // pass of the job reads; `skinPalBase` has the first texel of the palette of (animator, skin), key `skin_palette_key`. The palettes of all the
    // skins of an animator are one after the other (skin s is skin_texel_offset after skin 0), or none of them is there.
    gpu::View skinPalView{};
    // The images of the skinned and morphed records of the GPU scene (renderer_gpu_skin.h), this frame's and the one
    // before: what their items (MeshItem::gpuSkin) read instead of skinPalView and prevPalView.
    gpu::View gpuSkinView{}, gpuPrevSkinView{};
    // After GpuScene::append: the items of skinned records, from `first`, find their palettes in those images.
    void place_gpu_skins(const render::GpuScene& scene, const std::vector<MeshItem>& items, std::size_t first);
    // upload_water_ripples (M109 W2d): the height field of the ripples (water_ripples.h) as an RGBA32F image the water's shader reads at the third
    // material texture (empty = none: the white texture is bound and the draws' fa_w14.w is 0).
    gpu::View rippleView{};
    // build_quad_stream: the SpriteFx rows of the job's quads in one RGBA32F image (sprite_fx.h; empty = none, the white texture is bound).
    gpu::View fxView{};
    std::unordered_map<std::uint64_t, int> skinPalBase;
    // The first texel of the palette of skin `skin` of `a` in the image, -1 when it has none (the draw is in bind pose).
    int skin_base(const Animator& a, int skin) const;
    // upload_instances: the 4th row of every instance matrix (render_internal.h, set_instance_extra), once the palettes have their place.
    void write_instance_rows();
    // upload_skin_palettes (M108.1): the texel of the morph header (morph.h) of each part an item draws blended, by (entity bits, part), in
    // the same image; morph_base answers -1 for a part that blends nothing (the plain program draws it).
    std::map<std::pair<std::uint64_t, const SubMesh*>, int> morphBase;
    int morph_base(const MeshItem& mi, const SubMesh& part) const;
    // The same for the header of the weights the part blended in the frame before (Impl::prevMorphs), only where they differ from this
    // frame's and the history counts (prevHistory): the prepass with motion vectors reads it (fa_skin_info.z); -1 = the same weights.
    std::map<std::pair<std::uint64_t, const SubMesh*>, int> morphPrevBase;
    int morph_prev_base(const MeshItem& mi, const SubMesh& part) const;
    // The headers of the geometry caches that play from the GPU: one per entity and track (GeoAnim), which each instance
    // carries (write_instance_rows), so the entities of a cache draw together; -1 = none (the frame before: same pose).
    std::map<const GeoAnim*, std::pair<int, int>> geoBase;
    // fill_prev_models: whether the entities' histories count this frame (false after a cut: no motion of their own), and the game time of
    // the frame before in seconds, what a material's vertex() reads as fa_time.x in the prepass's second run (the time now after a cut).
    bool prevHistory = false;
    float prevTime = 0.0f;
    // M75.2b: the camera is culled with its depth pyramid (gather_meshes): plan_prepass draws the prepass for it and build_graph reduces it.
    HizCamera* hiz = nullptr;
    // M73.2c: a light has a contact shadow and the job has its prepass (plan_job), so the main pass binds the prepass at the screen slot
    // (view 28) of the opaque meshes; screenView is that image, set by main_pass (the transient exists from the graph's execution on).
    bool contactOn = false;
    gpu::View screenView{};
    // M127.2, shadows of what is not solid (shadow_tint.h). tint_mark: the job can write the image (`candidate`) and the translucent casters it saw;
    // tint_plan: the views, the lights and the draws (`plan.on`). shadow_bounds keeps the box of the casters for the sun's own maps of a paged sun.
    struct {
        bool candidate = false;
        bool meshes = false;    // one of the casters is a mesh (tint_mark)
        bool glassOut = false;  // the pages of the virtual shadow maps leave those meshes out (tint_plan)
        std::vector<render::TintCaster> casters;
        render::ShadowTintPlan plan;
        Vec3 boxMin{}, boxMax{};
        ResourceId res;    // the image's transient (build_graph)
        gpu::View view{};  // the image, set by main_pass when its pass is in the graph: view 28 of the opaque meshes
    } tint;
    // M79-P2a-1: ray traced hard shadows. plan_job sets `want` (the sun's shadow is asked of the kernel: ray tracing on, the scene collected by this
    // job, a sun that casts, the prepass); build_graph declares the pass and sets `img` (rt_effect.h: valid until the next sweep). The lit pass
    // reads the mask only while `img->ran` is true when it draws (the scene had a TLAS this frame), else the cascades answer.
    // M79-P2a-3: `img` is the image view 28 holds in the main pass: the sun's (or the prepass, when the sun is not traced) with the local lights' visibility
    // packed in b when rtLocal.traced; `sunTraced`: the sun's visibility in its g is the kernel's.
    struct {
        bool want = false, sunTraced = false;
        bool tinted = false;  // M125: img is twice as wide, with what the glass lets through in its right half
        const RtEffectImage* img = nullptr;
        std::vector<char> glassOut;  // per shadow view, set by shadow_pass: drawn without the glass the rays colour
        const RtEffectImage* plain = nullptr;  // while tinted: the image the tint pass reads, without the colour
        // M125.3b: the image of the many-lights pack pass while it is `img`, and what was `img` before it.
        const RtEffectImage *many = nullptr, *unpacked = nullptr;
        // A driver may refuse a kernel only when its pass runs: the frame then keeps what it had (the lights' raster loop,
        // the traced shadows with solid glass).
        void settle() {
            if (many && img == many && !many->ran) img = unpacked;
            if (tinted && img && !img->ran && plain && plain->ran) {
                img = plain;
                tinted = false;
            }
        }
    } rtShadow;
    // M79-P2a-3: ray traced shadows of point, spot and area lights (rt_local_shadows.h, ARCHITECTURE_RT_SHADOWS.md). plan_job sets `want` and picks the lights
    // (`pick`, their LightData::rtSlot, `params` for the kernel); build_graph declares the passes and sets `traced`; shadow_pass leaves the maps of
    // the traced lights undrawn (`skipView`, per view) when every receiver takes the mask.
    struct {
        bool want = false, traced = false;
        render::RtLocalPick pick;
        RtLocalParams params{};
        std::vector<char> skipView;
    } rtLocal;
    // M125.3b: shadows from every light (rayTracing.localShadows "many", ARCHITECTURE_RT_MANY_LIGHTS.md). plan_job sets `want`; build_graph
    // declares the passes (rt_many_passes), whose image then stands in rtShadow.img.
    struct {
        bool want = false;
        bool noBakedLocal =
            false;  // no point, spot or area light is baked: the lit pass's loop ends at the directional ones
    } rtMany;
    // M79-P3a: ray traced reflections (sharp and glossy). plan_job sets `want` (the setting is on, the scene is this job's, the prepass and the G-buffer are
    // made); build_graph declares the pass, sets `img` and the PostPlan's rtReflectImg for the screen-space reflections' composite.
    struct {
        bool want = false;
    } rtReflect;
    // M79-P4b-2: which of this camera's ray traced signals DLSS Ray Reconstruction takes (Renderer::Impl::rr_signals, decided in plan_job before any RT pass is
    // declared): the reflections' and the per-pixel GI's denoiser passes are then not declared, their noisy images are what the picture composites.
    Renderer::Impl::RrSignals rr;
    // M79-P2b: ray traced ambient occlusion (rt_ao, ARCHITECTURE_RT_EFFECTS.md "The second effect: ambient occlusion (M79-P2b)"). plan_job sets `want` (rayTracing.ao on, the scene
    // collected by this job, the prepass with its normals); build_graph declares the kernel, the denoiser and sets `img` and `on` (the SSAO passes are
    // then not declared). The main pass applies the result only while `img->ran` is true when it draws, else the picture is not darkened.
    struct {
        bool want = false, on = false;
        const RtEffectImage* img = nullptr;
    } rtAo;
    // M79-P4b-1: ray traced per-pixel global illumination (rt_gi_pixel, ARCHITECTURE_RT_GI.md "Per pixel"). plan_job sets `want` (render.rayTracing.gi is
    // "perPixel", the scene collected by this job, the prepass with its normals, no fallback running); build_graph declares the kernel and the denoiser
    // and sets `img`, `res` (the image the main pass reads: the denoised one, else the kernel's) and `denoised`. main_pass sets `view` (the image, from
    // the graph's execution on) only while `img->ran` is true when it draws: the opaque meshes with no baked light then read it at the pixel in place of
    // the probe and ambient term (fill_fs sets fa_gi_px, bind_textures binds it at the lightmap slot).
    struct {
        bool want = false, on = false, denoised = false;
        const RtEffectImage* img = nullptr;
        ResourceId res;
        gpu::View view{};
    } giPixel;
    // M79-P3b: ray traced translucency (rt_refract, ARCHITECTURE_RT_TRANSLUCENCY.md). plan_job sets `want` (rayTracing.translucency on, the scene
    // collected by this job, a transmissive draw whose refraction image can be made, the prepass); build_graph declares the kernel and sets `img`;
    // main_pass hands the image to the refraction copy (Xmit::build) only while `img->ran` is true when it draws, else the glass keeps its
    // screen-space refraction.
    struct {
        bool want = false;
        const RtEffectImage* img = nullptr;
        ResourceId res;
    } rtTranslucency;
    // M79-P5a: the path traced reference mode (rt_pathtrace.hlsl, ARCHITECTURE_RT_PATHTRACER.md). plan_job sets `want` (render.pathTracer on, the scene
    // collected by this job, the prepass); build_graph declares the kernel and sets `img` and `res`; main_pass draws the image over the opaque
    // picture only while `img->ran` is true when it draws (the scene had a TLAS this frame), else the raster picture stays.
    struct {
        bool want = false;
        bool expected =
            false;  // `want`, the pass was not refused and a mesh can be traced: its own occlusion replaces the ambient occlusion
        bool retry =
            false;  // `want` and a mesh can be traced, but this camera's last frame was refused: the pass is tried again, and if
        // build_graph accepts it the frame is the path traced one (no ambient occlusion passes: one decision a frame)
        const RtEffectImage* img = nullptr;
        ResourceId res;
    } pathTrace;
    // M73-P6b: a visible blended draw is transmissive. plan_job sets `want` when the copy can be made (renderer_xmit.h); main_pass splits the pass
    // after the opaque phase, makes the atlas and sets `on` (the blended draws bind `atlasView` at view 28 and refract) and `levels`. `want`
    // without `on` (the copy failed at run time) draws the plain blend.
    struct {
        bool want = false, on = false;
        int levels = 0;
        int maxLevels = kXmitMaxLevels;  // plan_transmission: 1 while only a Water reads the atlas
        bool traced = false;             // level 0 of the atlas holds the ray traced translucency (M79-P3b)
        bool coverage =
            false;  // M124: the eye sees the real world, so the atlas's alpha says where the scene is behind
        gpu::View atlasView{};
    } xmit;
    // M109-W2a: a visible Water surface reads the scene depth and the opaque picture behind it (shaders/water3d.glsl). plan_water3d sets `want`
    // (the job has such a surface, the quality allows it): the job asks for the prepass and `copy` (a surface that bends or tints what is under
    // it) asks for the transmission copy. `on` (the prepass was planned): bind_textures binds the prepass at the first material texture of the
    // water's blended draws (main_pass sets ctx.screenView) and fill_fs tells the shader (fa_tr_b.w); without it the surface draws as before.
    struct {
        bool want = false, copy = false, on = false;
    } water3d;
    // M109-W2e: the ray traced mirror of the water. plan_job sets `want` (render.rayTracing.reflections on, the scene collected by this job,
    // water3d.on, a visible surface with a mirror, the water's prepass program built); build_graph declares the "water-prepass" pass, the
    // material it reads and the rt_reflect kernel over them, and sets `img` and `res`. main_pass sets `view` only while `img->ran` is true when it
    // draws (the scene had a TLAS this frame): bind_textures binds it at the fourth material texture of the water's blended draws and fa_w12.y
    // tells the shader; without it the surface keeps the screen-space walk, the probes and the sky.
    struct {
        bool want = false;
        const RtEffectImage* img = nullptr;
        ResourceId res;
        gpu::View view{};
    } waterRt;
    // M109-W4b: the ocean's FFT detail. plan_ocean_fft sets `on` (a visible ocean carries the tile's rows and the tile exists) and `record` (this
    // job is the first of the frame to plan it: its graph declares the "ocean-fft" pass). `view` is the tile bind_textures hands to the water.
    struct {
        bool on = false, record = false;
        gpu::View view{};
    } oceanFft;
    // M74.4: the picture drawn so far, which Water2D, DistortionZone2D and the sprite materials that call fa_scene_color() read (water2d.h).
    // main_pass plans the copies before the pass begins (`copyAt`: the batches of the world group a copy is made before); draw_group makes
    // them, and `view` is the latest copy while the world group is drawn (`live`). Nothing is planned, copied or held without such a batch.
    struct {
        bool live = false;
        std::vector<std::uint32_t> copyAt;
        std::size_t next = 0;
        std::uint64_t handle = 0;  // the pooled image of the latest copy (0 = none)
        gpu::View view{};
        SceneMap map;
        gpu::StoreAction finalStore = gpu::StoreAction::Store;
        TargetFormat format;
    } sceneCopy;
    // Foveation: the shading rate image of this eye job's scene passes (none: every pixel).
    gpu::View shadingRate{};
    // M73.5: a mesh of this camera scatters light (MeshRenderer.subsurface) and the camera can draw it (plan_job): the job declares the "sss-draw" pass
    // (sss_draw_pass), the stack the blur and add passes (SssFx), and the scene uniforms carry the camera's view for the shader's visibility test.
    bool sssOn = false;
    // M127.3: a light of the view is off channel 0, so every mesh draw tests the channels (fill_fs).
    bool lightChannelsInUse = false;
    // plan_outline: this job declares the sprite-coverage pass (PostPlan::coverage) for a sprite outline.
    bool doCoverage = false;
    std::vector<MeshBatch> opaqueBatches, blendedBatches;
    // render.gpuDriven: the culled lists of this camera (renderer_gpu_scene.h), set by cull_and_batch; the batches with
    // MeshBatch::gpu are drawn from them. Null: no such batch.
    render::GpuScene::Job* gpuJob = nullptr;
    // The culling view of the camera's list: what the prepass and the main pass draw differ with the depth pyramid.
    std::uint32_t gpuView = 0;
    // The Foliage the GPU scene draws for this camera (renderer_foliage.h), and the instances its density keeps.
    render::GpuPlantView plants;
    int plantsKept = 0;
    std::vector<Mat4> mainMats, shadowMats;
    std::vector<float> mainExtraData,
        shadowExtraData;  // the per-instance params of the batches that have them (MeshBatch::mainExtra)
    // build_quad_stream
    struct Group {
        std::vector<QuadBatch> batches;
    };
    Group gClear, gWorld, gDebugWorld, gScreen, gDebugScreen;
    std::size_t lineFirst = 0;
    gpu::Buffer vbuf{};
    gpu::Buffer
        vinst{};  // the instanced params of the sprite-material batches, per vertex (vertex buffer 1 of their pipelines)
    Mat4 screenProj;
    // upload_instances
    gpu::Buffer mainInst{}, shadowInst{};
    gpu::Buffer mainExtra{},
        shadowExtra{};  // the per-instance params of mainExtraData / shadowExtraData (vertex buffer 3)
    // The left edge of the half the 2D items are drawn into (the right eye of one pass), else 0.
    float targetX = 0.0f;
    // upload_stereo_instances (one pass for both eyes): mainInst and mainExtra with every instance twice in a row.
    gpu::Buffer stereoInst{}, stereoExtra{};
    // scene_uniforms
    SceneSettings ss;
    TextureAsset* white = nullptr;
    // The light data texture of the job's view (scene_uniforms): bound at view 24 of the mesh programs; the white image while the job
    // has no lights or draws no mesh.
    gpu::View lightView{};
    // The light atlas image the lights of this job's view were laid out in (collect_lights); empty = none (view 25 binds the white image).
    gpu::View lightAtlasView{};
    // The atlas of the decal textures (view 27 of the mesh programs): the renderer's, once this job has decals to draw; else the white image.
    gpu::View decalView{};
    mesh_fa_mesh_vs_params_t vuScene{};
    mesh_fa_mesh_fs_params_t fuScene{};
    // M80.4: the scene's retro 3D defaults (SceneSettings.retro3d*); a mesh's own look is resolve_retro3d over them (mesh_retro).
    Retro3dLook retroScene{};
    float retroAspect = 1.0f;  // the camera picture's width / height (the vertex snap's grid is square in pixels)
    // fuScene with the camera's stack fog (PostProcess.fog*): the blended meshes fog themselves with it, while the opaque meshes and the sky
    // are fogged by the full-screen draw (fuScene has no fog then). Equal to fuScene when the camera has no stack fog.
    mesh_fa_mesh_fs_params_t fuBlend{};
    // plan_env: the meshes of this job take the baked sky (SceneSettings.skyMaterial): the "sky-env" pass is declared
    // when envBake, and envSky is what it draws (the time quantized, see plan_env).
    bool envActive = false, envBake = false;
    // The physical sky: envSliced = this frame runs a slice of a bake (renderer_env.h, bake_slice), not a whole one; envStatic and
    // envSun are what a bake started from this job is tagged with (plan_env); physMainOn = the main pass draws the physical sky
    // with the state physMain (exact sun and clock, the picture's table), physSunDir / physSunColor = the sun as collect_lights
    // found it, before the sky tinted its light.
    bool envSliced = false, physMainOn = false;
    bool physSunOn =
        false;  // a directional light is the sun of this view (physSunDir / physSunColor are its): else no sun disc
    std::uint64_t envStatic = 0;
    float envSun[3]{0.0f, 1.0f, 0.0f};
    PhysicalSkyState physMain;
    float physSunDir[3]{0.0f, 1.0f, 0.0f}, physSunColor[3]{1.0f, 1.0f, 1.0f};
    std::uint64_t envKey = 0;
    SkyDraw envSky;
    // What the next bake of this job does with the sky (Environment::set_look): SceneSettings.environmentIntensity, and the limit
    // of one sample of the convolutions (an HDRI's, 0 for any other sky).
    float envGain = 1.0f, envTap = 0.0f;
    float envRotation = 0.0f;  // degrees, finite and inside (-360, 360): what the key and both draws of the HDRI use
    // plan_env: the HDRI the main pass draws as the background (SceneSettings.environmentMap with environmentBackground, no sky material),
    // null when it draws anything else.
    const HdriAsset* hdriMain = nullptr;
    // The textures plan_env resolved for the sky of the job, while the job's own render target was the checker: the sky
    // of the main pass draws with them (resolving them again when the pass runs would bind the target the pass writes).
    // Valid for skyPlannedMat.
    TextureAsset* skyPlanned[kMaxMaterialTextures]{};
    MaterialAsset* skyPlannedMat = nullptr;
    // build_graph: the occlusion image the main pass applies after the opaque meshes (valid when the "ssao-*" passes were declared).
    SsaoApply ssaoApply;
    // build_graph: what the bounced light changes in the picture (valid when the "ssgi-*" passes were declared) and the scene's
    // ambient light its upsample reads, filled by the first half of the main pass.
    SsgiApply ssgiApply;
    SsgiAmbient ssgiAmbient;
    // The software rays of this job (soft_plan): -1 none, 0 the diffuse gather, 1 .. 3 one of their debug views.
    int softDebug = -1;
    int softGather = 0;  // the quality of the screen-probe gather (GatherQuality), 0 = not drawn
    render::SoftApply softApply;
    // light_pass
    int litMode = 0;
    gpu::View shadowRowsTex{};
    // light_plan (M74): the light buffer each layer mask of the flat lit visuals reads, and the cookies of the frame's lights (the
    // textures by atlas cell, and the atlas image while there are any).
    LightLayerPlan layerPlan;
    std::vector<TextureAsset*> cookieCells;
    gpu::View cookieView{};
};

bool Renderer::Impl::DrawContext::sun_shadowed() const { return cascades > 0 || (vsm && vsmJob->sun); }
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

namespace {

void copy_mat(float* dst, const Mat4& m) { std::memcpy(dst, m.m, sizeof(float) * 16); }

// Does this opaque mesh scatter light (MeshRenderer.subsurface above 0)? Only a mesh drawn by the engine's own program does: a material brings
// its own lighting, and the sss variant of the shader (mesh_common.glsl, fs_sss) is of the engine's template.
bool sss_scatters(const MeshItem& mi) { return mesh_scatters(*mi.mr, mi.material, false); }

// The block the mesh fragment shaders read the sun's cascaded shadow from (fa_shadows of shadow_common.glsl): where each cascade's map is in
// the atlas image this job draws into (the matrix that takes a world position to the atlas's u, v and a 0..1 depth, the tile's rectangle
// a texel smaller, the map's size), where the cascades end along the camera's forward axis, the filter and the biases. Empty (zero
// cascades: the shader returns light) when the job draws no shadow. `debug`: the cascade debug view tints the picture.
// The part of the shadow block that finds a position's page (shadow_common.glsl, fa_vsm_*): the levels' windows, the light's
// axes, the choice of a level and the atlas.
void fill_page_block(const render::VsmJob& job, mesh_fa_shadows_t& u) {
    render::page_window_header(job.basis, job.origin, job.windows, &u.fa_vsm_win[0][0]);
    const Vec3 r = job.basis.right, up = job.basis.up, f = job.basis.forward;
    const double along = job.origin.x * double(f.x) + job.origin.y * double(f.y) + job.origin.z * double(f.z);
    const double range = std::max(job.depthFar - job.depthNear, 1e-3);
    const float rows[5][4] = {
        {r.x, r.y, r.z, float(job.depthNear - along)},
        {up.x, up.y, up.z, float(1.0 / range)},
        {f.x, f.y, f.z, float(job.perRow)},
        {job.footprint, job.footprintBase, job.bias, float(job.coarsest)},
        {float(job.atlas.w), float(job.atlas.h), float(range), 0.0f},
    };
    std::memcpy(u.fa_vsm_ax, rows[0], sizeof u.fa_vsm_ax);
    std::memcpy(u.fa_vsm_ay, rows[1], sizeof u.fa_vsm_ay);
    std::memcpy(u.fa_vsm_az, rows[2], sizeof u.fa_vsm_az);
    std::memcpy(u.fa_vsm_sel, rows[3], sizeof u.fa_vsm_sel);
    std::memcpy(u.fa_vsm_atlas, rows[4], sizeof u.fa_vsm_atlas);
}

void fill_shadow_block(const Renderer::Impl::DrawContext& ctx, bool isGl, bool debug, mesh_fa_shadows_t& u) {
    u = mesh_fa_shadows_t{};
    const CameraInfo& cam = ctx.fr.cam;
    u.fa_shadow_eye[0] = cam.position.x;
    u.fa_shadow_eye[1] = cam.position.y;
    u.fa_shadow_eye[2] = cam.position.z;
    u.fa_shadow_eye[3] = debug ? 1.0f : 0.0f;
    if (!ctx.doShadows || !ctx.shadowSample.color.id) return;
    const int count = ctx.cascades;
    const int w = ctx.shadowSample.w, h = ctx.shadowSample.h;
    // The texel size of the atlas: the filters of the sun and of the local lights both read it.
    u.fa_shadow_bias[2] = 1.0f / float(w);
    u.fa_shadow_bias[3] = 1.0f / float(h);
    if (count <= 0 && !ctx.vsm)
        return;  // no sun cascade (fa_shadow_cfg.x = 0: the sun is lit); the local lights' base is set with the light texture
    for (int c = 0; c < render::kMaxShadowCascades; ++c) {
        const std::size_t i = std::size_t(c);
        u.fa_shadow_split[c] =
            ctx.splits[std::size_t(std::min(c + 1, count))];  // an unused cascade ends where the last does
        if (c >= count) continue;
        const render::ShadowTile& tile = ctx.atlas.tiles[i];
        copy_mat(u.fa_shadow_mat[c], render::shadow_sample_matrix(ctx.fits[i], tile, w, h, ctx.z01, isGl));
        const Vec4 r = render::shadow_tile_rect(tile, w, h, isGl);
        const float tu = 1.0f / float(w), tv = 1.0f / float(h);
        u.fa_shadow_rect[c][0] = r.x + tu;
        u.fa_shadow_rect[c][1] = r.y + tv;
        u.fa_shadow_rect[c][2] = r.z - tu;
        u.fa_shadow_rect[c][3] = r.w - tv;
        u.fa_shadow_info[c][0] = ctx.fits[i].texel;
        u.fa_shadow_info[c][1] = ctx.fits[i].depthRange;
    }
    const float soft = std::clamp(ctx.sun.softness, 0.0f, 10.0f);
    // With pages cfg.x counts the clipmap levels and split.x says how far the sun casts; the levels' places are in the light
    // data texture (upload_lights).
    u.fa_shadow_cfg[0] = float(ctx.vsm ? ctx.vsmJob->coarsest + 1 : count);
    if (ctx.vsm) {
        u.fa_shadow_split[0] = ctx.vsmJob->distance;
        fill_page_block(*ctx.vsmJob, u);
    }
    u.fa_shadow_cfg[1] = std::clamp(ctx.ss.shadowCascadeBlend, 0.0f, 0.5f);
    u.fa_shadow_cfg[2] = ctx.sun.filter == ShadowFilter::Hard   ? 1.0f
                         : ctx.sun.filter == ShadowFilter::Pcss ? 2.0f
                                                                : 0.0f;
    u.fa_shadow_cfg[3] = std::tan(0.05f * soft);
    u.fa_shadow_bias[0] = std::clamp(ctx.sun.bias, 0.0f, 1.0f);
    u.fa_shadow_bias[1] = std::clamp(ctx.sun.normalBias, 0.0f, 1.0f);
    u.fa_shadow_fwd[0] = cam.forward.x;
    u.fa_shadow_fwd[1] = cam.forward.y;
    u.fa_shadow_fwd[2] = cam.forward.z;
    u.fa_shadow_fwd[3] = ctx.vsm ? 0.0f : ctx.splits[0];
}

// The sun in pages: the page table, as rows after the light texture's own. What finds a position's page is in the shadow block
// (fill_page_block).
long long append_page_table(const render::VsmState& state, const render::VsmJob& job, bool debug,
                            render::LightTexture& tex) {
    const std::size_t base = std::size_t(tex.height) * render::kLightTextureWidth;
    tex.texels.resize((base + std::size_t(render::kShadowPageTableTexels)) * 4);
    float* table = tex.texels.data() + base * 4;
    render::write_page_table(state.pool, job.windows, table, job.viewId, job.coarsest);
    if (debug)  // the pages drawn by this picture stand out
        for (std::size_t i = 0; i < std::size_t(render::kShadowPageTableTexels) * 4; ++i)
            if (table[i] > 0.0f) {
                const std::size_t slot = std::size_t(int(table[i]) % render::kShadowPageEntryLevel) - 1;
                if (slot < job.drawnNow.size() && job.drawnNow[slot])
                    table[i] += float(render::kShadowPageEntryLevel * 16);
            }
    tex.height += render::kShadowPageTableRows;
    return static_cast<long long>(base);
}

// The key of the palette of skin `skin` of `a` (its slot, skin_slot in mesh_batch.h) in DrawContext::skinPalBase.
std::uint64_t skin_palette_key(const Animator& a, int skin) {
    return (std::uint64_t(std::uintptr_t(&a)) << 16) | std::uint64_t(std::min(skin_slot(a, skin), 65535));
}

static_assert(VIEW_mesh_fa_morph_tex == kMorphView,
              "morph.h names the view of the delta image: keep it with mesh_common.glsl");

// DrawContext::morph_base of a geometry cache that plays from the GPU: the header is in the instance data, not in the
// draw's block (mesh_common.glsl, fa_morph_header).
constexpr int kMorphPerInstance = std::numeric_limits<int>::max();
// ... and of a record of the GPU scene: kMorphRelative + the texels from the record's first, which the instance data
// holds (fa_morph_at: -3 and below).
constexpr int kMorphRelative = 1 << 28;

// A part of such a cache: it has a delta image and no morph targets of its own (a LOD or an impostor card drawn in its
// place has neither).
bool plays_from_image(const MeshItem& mi, const SubMesh& part) {
    return mi.geoAnim && part.morphView.id && !part.morph;
}

// The uniform block fa_skin of a skinned or morphed draw (mesh_common.glsl): x = the texels from the palette of skin 0 of the animator (the
// first texel of it is in the INSTANCE data, write_instance_rows) to the palette of the part's skin `skin` (0 for `a` null = not skinned);
// w = the first texel of skin 0's palette (-1 for none), which only a draw from buffers (FA_BUFFER_INST, whose instances carry no data) reads;
// for one that may also blend morph targets (M108.1) y = `morphBase`, the texel
// of the part's morph header (DrawContext::morph_base; -1 = none), and z = `prevMorphBase` = the header of its weights of the frame before, which only the
// prepass with motion vectors reads (DrawContext::morph_prev_base; -1 = the same weights as now, mesh_morph.glsl fa_morph_prev_shift).
// fa_skin_layout.x says which vertex buffer 2 the part has: 0 = SkinVertex; else SkinVertexWide, of which the shader blends that many
// influences (8, or 4 under QualityLimits::maxSkinInfluences).
mesh_fa_skin_t pack_skin_morph(const Renderer::Impl::DrawContext& ctx, const Animator* a, const SubMesh& part,
                               int morphBase, int prevMorphBase = -1) {
    mesh_fa_skin_t u{};
    const int skin = part.skin;
    u.fa_skin_layout[0] = part.skinWide ? float(ctx.skinInfluences) : 0.0f;
    // The offset from skin 0's palette to this skin's, read from the bases placed once per frame (upload_skin_palettes) instead of summing
    // the palettes before it on every draw; an animator drawn in bind pose (no base) reads nothing, so its offset is 0.
    const int base0 = a ? ctx.skin_base(*a, 0) : -1, baseSkin = a ? ctx.skin_base(*a, skin) : -1;
    u.fa_skin_info[0] = base0 >= 0 && baseSkin >= 0 ? float(baseSkin - base0) : 0.0f;
    const auto texel = [](int base) {
        if (base == kMorphPerInstance) return -2.0f;
        return base >= kMorphRelative ? float(-3 - (base - kMorphRelative)) : float(base);
    };
    u.fa_skin_info[1] = texel(morphBase);
    u.fa_skin_info[2] = morphBase >= 0 ? texel(prevMorphBase) : -1.0f;
    u.fa_skin_info[3] = a ? float(ctx.skin_base(*a, 0)) : -1.0f;
    return u;
}

// Binds the palette image to a skinned program (vertex view 30, nearest sampler 11) when it declares them. `prog` null is the engine's own
// skinned shadow program, which always does. Without an image the white one stands in (never read: the block says -1).
void bind_skin_palette(const Renderer::Impl::DrawContext& ctx, Gpu& gpu, gpu::Bindings& b, const MaterialProgram* prog,
                       const MeshItem& mi) {
    if (prog && !((prog->viewMask >> VIEW_mesh_fa_pal_tex) & 1u)) return;
    const gpu::View palettes = mi.gpuSkin ? ctx.gpuSkinView : ctx.skinPalView;
    b.views[VIEW_mesh_fa_pal_tex] = palettes.id ? palettes : ctx.white->view;
    b.samplers[SMP_mesh_fa_pal_smp] = gpu.sampler(SamplerKind::Nearest);
}

// The most rows a palette image gets: kPrevPaletteMaxRows, the test cap `capSet` (Impl::paletteRowCap) when lower, and never more than the device's
// largest 2D texture side `maxSide` (0 = unknown). The width, kPrevPaletteWidth, is 1024: the smallest maximum of any backend (GLES3, WebGL2: 2048).
int palette_row_cap(int capSet, int maxSide) {
    int rows = std::clamp(capSet, 1, kPrevPaletteMaxRows);
    if (maxSide > 0) rows = std::min(rows, maxSide);
    return rows;
}

// The rows of a palette image that holds `texels` RGBA32F texels: whole rows, `padTexels` more than the last palette ends (3 per joint of the
// largest skin drawn, at least kMinPalettePadTexels: a joint index past its palette, of an animator that lags behind its model, reads zeros
// after the last palette and the next palette's first texels before it), rounded up to 16 rows so that the pooled image is not made again for every skinned draw that comes or goes, at
// most `rowCap` (an image full to its cap has less pad: only the last palette is affected).
int palette_rows(std::size_t texels, int rowCap, int padTexels = kMinPalettePadTexels) {
    const std::size_t padded = texels + std::size_t(std::clamp(padTexels, kMinPalettePadTexels, kPrevPaletteTexels));
    return std::min(
        rowCap, int(((padded + std::size_t(kPrevPaletteWidth) - 1) / std::size_t(kPrevPaletteWidth) + 15) / 16 * 16));
}

// The key of the previous palettes of the item at `item` (an index into DrawContext::opaque) in DrawContext::prevPalBase.
std::uint64_t prev_palette_key(std::size_t item) { return std::uint64_t(item); }

using MaterialInputs = Renderer::Impl::MaterialInputs;
using Px = Renderer::Impl::Px;

// How an imported target shows in the graph's dumps.
TransientDesc import_desc(int w, int h, const TargetFormat& format, const char* label) {
    TransientDesc d;
    d.width = w;
    d.height = h;
    d.format = format;
    d.label = label;
    return d;
}

// Puts a job's JobEnv in place while one of its passes runs, and the previous one back after (also when the pass throws).
struct EnvScope {
    Renderer::Impl& im;
    Renderer::Impl::JobEnv saved;
    EnvScope(Renderer::Impl& i, const Renderer::Impl::JobEnv& env) : im(i), saved(i.job_env()) { im.set_job_env(env); }
    ~EnvScope() { im.set_job_env(saved); }
    EnvScope(const EnvScope&) = delete;
    EnvScope& operator=(const EnvScope&) = delete;
};

// The rectangle of a fraction of the target (see Px).
Px px_rect(const Rect& v, int W, int H) {
    const int x0 = std::clamp(int(std::lround(double(v.x) * W)), 0, W),
              y0 = std::clamp(int(std::lround(double(v.y) * H)), 0, H);
    const int x1 = std::clamp(int(std::lround(double(v.x + v.w) * W)), x0, W),
              y1 = std::clamp(int(std::lround(double(v.y + v.h) * H)), y0, H);
    return Px{x0, y0, x1 - x0, y1 - y0};
}

void apply_view(gpu::CommandList& list, const Px& r) {
    list.set_viewport(r.x, r.y, r.w, r.h, true);
    list.set_scissor(r.x, r.y, r.w, r.h, true);
}

// The material's params (fa_material_vs, fa_material), when the program declares them.
void apply_material_params(gpu::CommandList& list, const MaterialProgram& prog, const MaterialInputs& in) {
    for (int slot : {kMaterialUbVertex, kMaterialUbFragment}) {
        if (!prog.has_ub(slot)) continue;
        list.set_uniforms(slot, gpu::Range{in.params, std::min<std::size_t>(prog.ubSize[slot], sizeof(in.params))});
    }
}
// What draws the sky of the job (its ss is in scene space): `mat` is the sky material sky_material accepted, or nullptr
// for the engine's gradient. The sun is the directional light of slot 0, up when the scene has none; the time is the
// job's (fuScene.fa_time).
void fill_sky(Renderer::Impl& im, const Renderer::Impl::DrawContext& ctx, MaterialAsset* mat, SkyDraw& d) {
    const SceneSettings& ss = ctx.ss;
    d = SkyDraw{};
    d.mat = mat;
    d.prog = mat ? &mat->programs[0] : nullptr;  // sky_material checked it has a shader
    if (d.prog) {
        pack_material_params(*mat, ss.skyMaterialParams, d.in.params, "skyMaterialParams", "SceneSettings");
        for (std::size_t i = 0; i < mat->textures.size(); ++i) {
            const int view = kMaterialSkyFirstView + int(i), smp = kMaterialSkyFirstSampler + int(i);
            if (!((d.prog->viewMask >> view) & 1u) || !((d.prog->samplerMask >> smp) & 1u)) continue;
            d.in.textures[i] =
                material_texture(*mat, int(i), ss.skyMaterialParams, *im.assets, "skyMaterialParams", "SceneSettings");
        }
    }
    d.skyColor[0] = ss.skyColor.r;
    d.skyColor[1] = ss.skyColor.g;
    d.skyColor[2] = ss.skyColor.b;
    d.horizonColor[0] = ss.horizonColor.r;
    d.horizonColor[1] = ss.horizonColor.g;
    d.horizonColor[2] = ss.horizonColor.b;
    if (!ctx.fr.cam.studio && !ctx.lights.empty()) {
        const LightData& l = ctx.lights[0];
        if (l.color.w == 0.0f && l.pos.w == 0.0f) {
            d.sun[0] = l.pos.x;
            d.sun[1] = l.pos.y;
            d.sun[2] = l.pos.z;
        }
    }
    d.time = d.prog ? ctx.fuScene.fa_time[0] : 0.0f;
    d.linear = ctx.fr.linear;
}

// Draws the sky as a full-screen triangle into the open pass: `invViewProj` (column-major) and `camPos` place the rays;
// `format`, when given, is the format of the pass's colour image (the environment bake's cube faces), else the scene's.
void draw_sky(Renderer::Impl& im, const SkyDraw& d, const float* invViewProj, const Vec3& camPos,
              const TargetFormat* format) {
    Gpu& gpu = im.gpu;
    if (d.hdri) {
        const float cam[3] = {camPos.x, camPos.y, camPos.z};
        im.hdriSky.draw(gpu, *d.hdri, d.hdriRotation, d.hdriGain, !d.linear, invViewProj, cam, format);
        return;
    }
    if (d.physical) {
        const float cam[3] = {camPos.x, camPos.y, camPos.z};
        im.physSky.draw(gpu, d.slot, d.phys, d.sunDisc, d.nightSky, invViewProj, cam, format);
        return;
    }
    gpu::CommandList& list = gpu.commands();
    const gpu::Shader shader = d.prog ? d.prog->shader : gpu::Shader{};
    list.set_pipeline(format ? gpu.sky_pipeline(*format, shader) : gpu.sky_pipeline(shader));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    if (d.prog)
        for (std::size_t i = 0; i < d.mat->textures.size(); ++i) {
            if (!d.in.textures[i]) continue;
            b.views[kMaterialSkyFirstView + int(i)] = d.in.textures[i]->gpu_view();
            b.samplers[kMaterialSkyFirstSampler + int(i)] = gpu.sampler(d.mat->textures[i].sampler);
        }
    list.set_bindings(b);
    sky_sky_vs_params_t vu{};
    std::memcpy(vu.inv_view_proj, invViewProj, sizeof(float) * 16);
    vu.cam_pos[0] = camPos.x;
    vu.cam_pos[1] = camPos.y;
    vu.cam_pos[2] = camPos.z;
    apply_uniforms(list, UB_sky_sky_vs_params, vu);
    sky_sky_fs_params_t fu{};
    for (int c = 0; c < 3; ++c) {
        fu.sky_color[c] = d.skyColor[c];
        fu.horizon_color[c] = d.horizonColor[c];
        fu.fa_sun[c] = d.sun[c];
    }
    fu.sky_color[3] = 1;
    fu.horizon_color[3] = 1;
    fu.fa_time[0] = d.time;
    std::memcpy(fu.fa_weather, d.weather, sizeof(fu.fa_weather));
    std::memcpy(fu.fa_weather2, d.weather2, sizeof(fu.fa_weather2));
    fu.fa_cspace[0] = d.linear ? 1.0f : 0.0f;
    apply_uniforms(list, UB_sky_sky_fs_params, fu);
    if (d.prog) apply_material_params(list, *d.prog, d.in);
    list.draw(0, 3, 1);
}

// The same for the block a 2D item's MaterialUse holds.
void apply_use_params(gpu::CommandList& list, const MaterialProgram& prog, const MaterialUse& use) {
    for (int slot : {kMaterialUbVertex, kMaterialUbFragment}) {
        if (!prog.has_ub(slot)) continue;
        list.set_uniforms(slot, gpu::Range{use.params, std::min<std::size_t>(prog.ubSize[slot], sizeof(use.params))});
    }
}
bool declares(const MaterialProgram* prog, int ub) { return !prog || prog->has_ub(ub); }

// Whether a light is a sun that shines, and the direction toward it.
bool sun_of(const LightData& l, Vec3& toward) {
    if (l.color.w != 0.0f || l.pos.w != 0.0f || !(l.color.x + l.color.y + l.color.z > 0.0f)) return false;
    toward = Vec3{l.pos.x, l.pos.y, l.pos.z};  // of a directional light, pos = the direction toward it
    return true;
}

// Morph targets in a pass (M108.1): the texel of the header part `part` of `mi` blends by (DrawContext::morph_base), or -1 for its base shape:
// a lightmapped item (render_scene drops the lightmap of a morphed entity, so only a frame's leftovers). The caller still needs the program
// of the pass: the engine's morph variant (Gpu::*_morph_ready) or the material's (material_morph_program).
int part_morph_base(const Renderer::Impl::DrawContext& ctx, const MeshItem& mi, const SubMesh& part) {
    if (mi.lm.mesh) return -1;
    return ctx.morph_base(mi, part);
}

// The morph variant of the material's program `slot` (kProgMesh .. kProgPrepassSkin) for a part drawn with a material (the engine's clip
// material or one of the tooling), made on first use; null when the part has no material or the material has none (mode "full", a twin from
// before the variants, a driver that rejected it): the part keeps its base shape in that pass.
const MaterialProgram* material_morph_program(Assets& assets, const Renderer::Impl::PartDraw& pd, int slot) {
    return pd.mat ? assets.morph_program(*pd.mat, morph_program_slot(slot)) : nullptr;
}

}  // namespace

Renderer::Impl::JobEnv Renderer::Impl::job_env() const {
    JobEnv e;
    e.targetW = targetW;
    e.targetH = targetH;
    e.physW = physW;
    e.physH = physH;
    e.colorAtt = gameTarget.colorAtt;
    e.resolveAtt = gameTarget.resolveAtt;
    e.depthAtt = gameTarget.depthAtt;
    e.samples = gameTarget.samples;
    return e;
}

void Renderer::Impl::set_job_env(const JobEnv& e) {
    targetW = e.targetW;
    targetH = e.targetH;
    physW = e.physW;
    physH = e.physH;
    gameTarget.colorAtt = e.colorAtt;
    gameTarget.resolveAtt = e.resolveAtt;
    gameTarget.depthAtt = e.depthAtt;
    gameTarget.samples = gameTarget.format.samples = e.samples;
    gpu.set_scene_samples(e.samples);
}

// Declares a CameraView's (or a render target's) camera in the frame graph, drawing into the view's image: the pass(es) of
// plan_job with the image in the place of the game target. The image is an imported resource that later jobs read
// (jobImages). No post effects (the frame's are those of the cameras on the screen), no 2D light buffer. While the job is planned and
// while its passes run, the renderer's sizes and game images are the view's (the job's JobEnv).
void Renderer::Impl::plan_view_job(World& world, Frame& fr, ViewTarget& target, std::uint64_t key, JobPlan plan) {
    static const CameraInfo noPost;  // bloom off, no colour filter
    const JobEnv saved = job_env();
    JobEnv env = saved;
    env.targetW = env.physW = target.w;
    env.targetH = env.physH = target.h;
    env.colorAtt = target.main.colorAtt;
    env.resolveAtt = target.main.resolveAtt;
    env.depthAtt = target.main.depthAtt;
    env.samples = target.main.samples;
    set_job_env(env);
    JobImage image;
    image.drawn = graph.import_target(plan.name, target.main.colorAtt.id,
                                      import_desc(target.w, target.h, target.main.format, "view"));
    image.shown = image.drawn;
    // "flipped:" + the job's name: no job name starts that way, so no render target's name can clash.
    if (target.flipCopy)
        image.shown = graph.import_target("flipped:" + plan.name, target.flip.color.id,
                                          import_desc(target.w, target.h, target.flip.format, "target-flipped"));
    jobImages[key] = image;
    plan.first = true;
    plan.last = false;
    plan.view = true;
    plan.post = &noPost;
    plan.image = image.drawn;
    if (plan.customPost) plan.target = &target.main;
    plan_job(world, fr, plan);
    set_job_env(saved);
    if (target.flipCopy) {
        // GL stores a render target bottom-up: the picture is copied the right way up into the image the texture samples.
        GraphPass p;
        p.name = plan.name + "/flip";
        p.reads = {image.drawn};
        p.writes = {image.shown};
        ViewTarget* t = &target;
        p.execute = [this, t](const PassContext&) { flip_copy(*t); };
        graph.add_pass(std::move(p));
    }
}

// The passes of a probe's, a GI probe's or a probe volume's face.
static bool is_capture_job(const std::string& pass) {
    return pass.starts_with("probe:") || pass.starts_with("gi:") || pass.starts_with("pv:");
}

// ... whose draws may wait for another frame when the uniform memory runs short: not the passes whose picture is kept for
// later frames, which a job that waits would leave half drawn for good.
static bool is_capture_pass(const std::string& pass) {
    if (!is_capture_job(pass)) return false;
    const std::string_view name = std::string_view(pass).substr(pass.rfind('/') + 1);
    return name != "sky-env" && name != "sky-view" && name != "light-cookies" && name != "light-functions" &&
           name != "shadow-pages";
}

// Starts the frame graph of a frame: nothing declared, no job yet.
void Renderer::Impl::begin_frame_graph(bool countPost) {
    deferredCaptures.clear();
    if (!passHooksSet) {
        passHooksSet = true;
        // Every pass is a GPU timestamp pair while the GPU timer measures the frame (the profiler is on) and a zone of the
        // profiler named `<job>/<pass>`. begin_pass and end_pass do nothing outside a measured frame.
        PassHooks hooks;
        hooks.begin = [this](const std::string& pass) {
            if (Profiler::on()) gpuTimer.begin_pass(pass);
            if (gpu.has_device() && is_capture_pass(pass)) gpu.device().set_capture_uniforms(true);
        };
        hooks.end = [this](const std::string& pass, double cpuMs) {
            gpuTimer.end_pass();
            if (Profiler::on()) Profiler::get().add_zone(pass, cpuMs);
            if (!gpu.has_device()) return;
            gpu.device().set_capture_uniforms(false);
            // Refused once, refused for the rest of the frame: this job and every capture after it wait.
            if (gpu.device().capture_uniforms_ran_out() && is_capture_job(pass))
                deferredCaptures.insert(pass.substr(0, pass.rfind('/')));
        };
        // Async compute (M77-P10d): a pass that declares a target the compute queue still holds (the prepass the depth pyramid
        // reads) makes the graphics queue wait for that work first. Without async compute nothing is ever pending: no hook.
        if (gpu.has_device() && gpu.async_compute())
            hooks.before = [this](const std::vector<std::uint64_t>& handles) { gpu.wait_compute_for(handles); };
        graph.set_pass_hooks(std::move(hooks));
    }
    graph.clear();
    if (raytracing_on()) rtScene.begin_graph();
    jobContexts.clear();
    postCams.clear();
    frameJobs.clear();
    jobImages.clear();
    release_idle_ldr_targets();
    if (customshaders_on()) customPost.sweep_history(frameSerial);
    // The FFT tile of the frame that ended: freed after a while with no ocean in view, and at once when the quality tier asks for none.
    oceanFft.end_frame(gpu, oceanFftFrame == frameSerial,
                       render::ocean_fft_size(qualityOn ? quality.waterDetail : 1.0f) > 0);
    bakedFrames.end_frame(frameSerial);    // the proxies of baked frames that no recent frame drew
    crowdRenderer.end_frame(frameSerial);  // and the live poses of agents
    ++frameSerial;
    ++vsmFrame;
    // No camera has drawn pages for a while (another scene, or cascades again): their images go.
    if (vsm && vsm->atlas.color.id && vsmFrame > vsm->frame + render::kVsmViewLife) {
        render::vsm_trim(*vsm, gpu);
        gpu.release_kept_light_images();
    }
    framePost = countPost;
    if (countPost) ++postSerial;
    trim_shadow_rows();
    free_retired_shadow_targets();  // the frame before has run its graph
    lightAtlas.free_retired(gpu.device());
    free_retired_decal_atlases();
    sharedGame = sharedLight = sharedShadow = sharedShadowPages = sharedEnv = sharedSkyLut = sharedCookie =
        ResourceId{};
    gi2d.begin_frame(!countPost);
}

// Orders, culls and runs every pass of the frame (frame_graph.h), then drops what the pass callbacks captured: the job contexts
// and the references they hold are gone with the frame. A graph that cannot be compiled or run is logged once and draws
// nothing.
void Renderer::Impl::run_frame_graph() {
    // The first error of a graph is logged (the rest of the run, nothing), and it names the frame and its jobs: the message
    // of the graph names the pass (`<job>/<pass>`), and the jobs say what else was in the frame.
    auto report = [&](const Error& e, bool running) {
        if (warnedGraph) return;
        warnedGraph = true;
        std::string jobs;
        for (const std::string& j : frameJobs) jobs += (jobs.empty() ? "" : ", ") + j;
        // A graph that does not compile draws nothing; one that fails while it runs has drawn the passes before the failure.
        FA_ERROR("render", "Frame {} (jobs: {}) {}: {} {}", frameSerial, jobs.empty() ? "none" : jobs,
                 running ? "cannot be drawn completely" : "draws nothing", e.message, e.hint);
    };
    gi2d.free_unused();  // a frame without GlobalIllumination2D keeps no image of the field
    if (beforeFrameGraph) beforeFrameGraph();
    if (Result<void> r = graph.compile(); !r)
        report(r.error(), false);
    else if (Result<void> e =
                 graph.execute_on(transient_targets().pool, gpu.has_device() ? gpu.commands_slot() : nullptr);
             !e)
        report(e.error(), true);
    graph.release_callbacks();
    jobContexts.clear();
    postCams.clear();
}

void Renderer::Impl::pass_times(std::vector<RenderStats::PassTime>& passes,
                                std::vector<RenderStats::JobTime>& jobs) const {
    passes.clear();
    jobs.clear();
    const bool gpuOn = Profiler::on();
    const std::vector<GpuTimer::PassTime>& gpuPasses = gpuTimer.last_passes();
    for (const PassStats& st : graph.stats()) {
        if (st.culled) continue;
        RenderStats::PassTime pt;
        pt.name = st.name;
        // A pass is `<job>/<pass>` and the pass part never has a '/', while a render target's name may.
        const std::size_t slash = st.name.rfind('/');
        pt.job = slash == std::string::npos ? std::string() : st.name.substr(0, slash);
        pt.cpuMs = st.cpuMs;
        if (gpuOn) {
            for (const GpuTimer::PassTime& g : gpuPasses) {
                if (g.name == st.name) {
                    pt.gpuMs = g.ms;
                    break;
                }
            }
        }
        RenderStats::JobTime* job = nullptr;
        for (RenderStats::JobTime& j : jobs) {
            if (j.job == pt.job) {
                job = &j;
                break;
            }
        }
        if (!job) {
            jobs.emplace_back();
            job = &jobs.back();
            job->job = pt.job;
        }
        ++job->passes;
        job->cpuMs += pt.cpuMs;
        if (pt.gpuMs >= 0.0) job->gpuMs = std::max(job->gpuMs, 0.0) + pt.gpuMs;
        passes.push_back(std::move(pt));
    }
}

// Whether this frame's screen-space items are drawn over the upscaled picture, at the output size (M76-P3a). render_world asks it before
// the gather, because the glyphs are rasterized for the size they are drawn at, and plan_job decides again with what it then knows (the
// items it gathered, the custom passes). The two see the same cameras: those whose rectangle has a pixel, the first of which gives the
// frame's bloom and colour filter. A frame that runs no final pass (its program did not compile) has no final pass here either. What
// plan_job knows and this does not (a custom pass after the tonemap) can only turn its answer to "no": the glyphs are then drawn at the
// output scale into the game image, sharper than needed and still right (the geometry is in design units).
bool Renderer::Impl::decide_hud_at_output(World& world) {
    if (!upscale_active()) return false;
    const bool linearScene = world.settings().colorSpace == ColorSpace::Linear;
    const CameraInfo* fc = nullptr;
    bool anyFinal = false;
    bool filter = false;
    for (const CameraInfo& cam : lastCams) {
        const Px r = px_rect(cam.viewport, physW, physH);
        if (r.w < 1 || r.h < 1) continue;
        if (!fc) fc = &cam;
        const PostPlan pp = make_post_plan(cam, linearScene, forceEffects, world.frame(), renderScale, fc);
        const bool runs = (pp.final_pass() || pp.colorFilter != 0) && gpu.post_ready();
        anyFinal = anyFinal || (runs && pp.final_pass());
        if (&cam == fc) filter = runs && pp.colorFilter != 0;
    }
    if (!fc) return false;  // no camera draws a pixel: the items are drawn where they always were
    const bool glows = fc->bloom.enabled && fc->bloom.intensity > 0.0f && fc->bloom.screenSpace && !anyFinal;
    return !glows && ensure_hud_output(anyFinal, filter, false);
}

// CustomShaders (M89): a player without it draws no custom post pass; each material is named once (Assets::note_failure keeps
// one error per path), and the picture is drawn without the pass.
static void note_custom_post_cut(Assets& assets, const PostStack& stack) {
    for (const CustomPostPass& p : stack.custom) {
        if (!p.enabled || p.material.empty()) continue;
        static const std::string kKind = "material-feature";
        if (assets.failure_logged(kKind, p.material)) continue;  // every frame: the Error is built once
        const Error why = feature_unavailable_error("Custom post pass material '" + p.material + "'",
                                                    Feature::CustomShaders, "the entry from PostProcess.customPasses");
        assets.note_failure("material-feature", p.material, why.message, why.hint);
    }
}

// The constants of the kernels that shade what a ray hits (rt_hit.hlsli): the sun the lit pass shadows, else the brightest directional light (rank 0
// or 1; pick_rt_sun), the scene's ambient and sky colours and the shadow rays' limits. Fills req.hit and, with a sun, req.lightDir.
// What the `_full` kernels read at a hit besides (rt_scene_light.h): the grid of lights, the light atlas, the sky's entry of the probe
// atlas, the camera's fog and, with `probeTail`, the realtime GI grids. The grid's buffers are asked for when the pass runs.
static std::function<void(RtSceneLightFrame&)>
rt_scene_light_of(Renderer::Impl& r, const Renderer::Impl::DrawContext& ctx, bool probeTail) {
    RtSceneLightParams p{};
    p.cfg[0] = std::uint32_t(std::clamp(r.rtSettings.lightRays, render::kRtMinLightRays, render::kRtMaxLightRays));
    p.cfg[2] = rt_effect_seed(r.frameSerial);
    if (r.ptSettings.lights) p.cfg[1] |= kRtSceneLights;
    const Vec3 camera = ctx.fr.cam.position;
    p.camera[0] = camera.x;
    p.camera[1] = camera.y;
    p.camera[2] = camera.z;
    // The fog the camera's picture has (DrawContext::fuBlend: the stack's, else the scene's).
    const mesh_fa_mesh_fs_params_t& fog = ctx.fuBlend;
    for (int i = 0; i < 4; ++i) {
        p.fog[i] = fog.fa_fog[i];
        p.fogHeight[i] = fog.fa_fog_b[i];
        p.forward[i] = fog.fa_fog_c[i];
    }
    p.fogLinear[0] = fog.fa_retro_b[0];
    p.fogLinear[1] = fog.fa_retro_b[1];
    if (fog.fa_retro[3] > 0.5f)
        p.cfg[1] |= kRtSceneFog | kRtSceneFogLinear;
    else if (fog.fa_fog[3] > 0.0f || fog.fa_fog_b[1] > 0.0f)
        p.cfg[1] |= kRtSceneFog;
    if (fog.fa_fog_c[3] > 0.5f) p.cfg[1] |= kRtSceneFogOrtho;
    const ProbeSystem& ps = r.probes;
    const bool envActive = ctx.envActive;
    const float skyGain = 1.0f + kWeatherFlashGain * std::clamp(ctx.fr.weather[2], 0.0f, 1.0f);
    if (probeTail) {
        const GiSystem& gis = ps.gi;
        const int giCount = std::min(int(gis.records.size() / std::size_t(kGiRecordFloats)), kRtGiPixelMaxGrids);
        p.gi[0] = std::uint32_t(giCount);
        for (int k = 0; k < giCount; ++k) {
            const float* row = gis.records.data() + std::size_t(k) * std::size_t(kGiRecordFloats);
            std::memcpy(p.grid0[k], row, 4 * sizeof(float));
            std::memcpy(p.grid1[k], row + 4, 4 * sizeof(float));
            std::memcpy(p.grid2[k], row + 8, 4 * sizeof(float));
            std::memcpy(p.grid3[k], row + 12, 4 * sizeof(float));
        }
        if (giCount > 0 && ps.gpu.rgba8()) p.cfg[1] |= kRtSceneAtlasRgba8;
    }
    const LightData* sun = pick_rt_sun(ctx.lights);
    const bool haveSun = sun != nullptr;
    const std::uint32_t sunId = haveSun ? std::uint32_t(sun->id) : 0;
    const gpu::View lightAtlas = ctx.lightAtlasView;
    Renderer::Impl* impl = &r;
    return [impl, p, lightAtlas, haveSun, sunId, envActive, skyGain](RtSceneLightFrame& frame) {
        frame.params = p;
        const render::LightGridScene& grid = impl->lightGrid;
        frame.params.grid = grid.params();
        frame.lights = grid.lights_buffer();
        frame.triangles = grid.triangles_buffer();
        frame.cells = grid.cells_buffer();
        frame.entries = grid.entries_buffer();
        // The sun's place among the grid's directional lights, so it takes its cookie and is not counted twice.
        const std::span<const render::RtGridLight> lights = grid.grid.lights();
        const std::size_t directional = std::min(std::size_t(grid.params().directionalCount), lights.size());
        for (std::size_t i = 0; haveSun && i < directional; ++i)
            if (lights[i].id == sunId) {
                frame.params.cfg[3] = std::uint32_t(i + 1);
                break;
            }
        if (lightAtlas.id) {
            frame.lightAtlas = lightAtlas;
            frame.params.cfg[1] |= kRtSceneLightAtlas;
        }
        const ProbeSystem& probes = impl->probes;
        if (!probes.atlas.valid()) {
            frame.params.gi[0] = 0;
            return;
        }
        frame.probes = probes.atlas.tex;
        // The sky's entry is read now, not when the frame is planned: its first write is an earlier pass of this frame.
        if (envActive && probes.skyPlaced && probes.skyWrittenFrame != 0) {
            frame.params.sky[0] = float(probes.skyTile.x);
            frame.params.sky[1] = float(probes.skyTile.y);
            frame.params.sky[2] = float(probes.skyTile.resolution);
            frame.params.sky[3] = skyGain;
            frame.params.cfg[1] |= kRtSceneSkyTile;
            if (probes.gpu.rgba8()) frame.params.cfg[1] |= kRtSceneAtlasRgba8;
        }
    };
}

static void fill_rt_hit_request(Renderer::Impl& r, const Renderer::Impl::DrawContext& ctx, RtEffectRequest& req) {
    req.sceneLight = rt_scene_light_of(r, ctx, req.kernel != "rt_gi_pixel");
    const LightData* sunLight = pick_rt_sun(ctx.lights);
    RtHitParams& hp = req.hit;
    if (sunLight) {
        const Vec3 toSun = normalize(Vec3{sunLight->pos.x, sunLight->pos.y, sunLight->pos.z});
        hp.sunDir[0] = toSun.x;
        hp.sunDir[1] = toSun.y;
        hp.sunDir[2] = toSun.z;
        hp.sunColor[0] = sunLight->color.x;
        hp.sunColor[1] = sunLight->color.y;
        hp.sunColor[2] = sunLight->color.z;
        for (int i = 0; i < 3; ++i) req.lightDir[i] = hp.sunDir[i];
    } else {
        hp.sunDir[1] = 1.0f;
    }
    // The kernels with FA_RT_TINT walk the glass (1), from the volumes that hold the ray's origin where there are any (2).
    hp.sunDir[3] = r.rtScene.stats().tintVolumes > 0 ? 2.0f : (r.rtScene.stats().tintCasters > 0 ? 1.0f : 0.0f);
    hp.ambient[0] = ctx.ss.ambientLight.r;
    hp.ambient[1] = ctx.ss.ambientLight.g;
    hp.ambient[2] = ctx.ss.ambientLight.b;
    hp.sky[0] = ctx.ss.skyColor.r;
    hp.sky[1] = ctx.ss.skyColor.g;
    hp.sky[2] = ctx.ss.skyColor.b;
    hp.sky[3] = ctx.fuScene.fa_env_sky[3] > 0.5f ? 1.0f : 0.0f;
    hp.horizon[0] = ctx.ss.horizonColor.r;
    hp.horizon[1] = ctx.ss.horizonColor.g;
    hp.horizon[2] = ctx.ss.horizonColor.b;
    hp.limits[0] = 0.02f;
    hp.limits[1] = 0.002f;
    hp.limits[2] = 10000.0f;
    hp.limits[3] = 0.002f;
}

// The meshes of the job's blended batches that refract (MeshRenderer.transmission, KHR_materials_transmission): the draws the refraction image
// (plan_transmission) and the ray traced translucency (plan_job) are made for. Reads: ctx.blendedBatches, ctx.blended.
static int transmissive_mesh_count(const Renderer::Impl::DrawContext& ctx) {
    int meshes = 0;
    for (const MeshBatch& b : ctx.blendedBatches) {
        if (b.mainCount == 0) continue;
        const MeshItem& mi = ctx.blended[b.rep];
        if (mesh_is_transmissive(*mi.mr, *mi.mesh, mi.material)) meshes += int(b.mainCount);
    }
    return meshes;
}

// Declares one job of the frame in the frame graph: the pass(es) of one camera's world (and, for the single full-screen
// camera, the screen-space items too), or the screen-space pass of a split frame. The last job also gets the post effects.
// The CPU phases below (gather, cull, batch, upload, uniforms) run now, in the order the jobs are declared; what they decided
// stays in the job's DrawContext, which the pass callbacks use when run_frame_graph() runs the graph.
void Renderer::Impl::plan_job(World& world, Frame& fr, const JobPlan& plan) {
    frameJobs.push_back(plan.name);
    std::shared_ptr<DrawContext> owner = std::make_shared<DrawContext>(world, fr, plan);
    jobContexts.push_back(owner);  // a shared_ptr<void> keeps the type incomplete outside this file
    DrawContext& ctx = *owner;
    ctx.skinInfluences = qualityOn ? skin_influence_limit(quality.maxSkinInfluences) : 8;
    ctx.env = job_env();
    ctx.fullPx = Px{0, 0, physW, physH};
    ctx.camPx = fr.wantWorld ? px_rect(fr.cam.viewport, physW, physH) : ctx.fullPx;
    const bool draws = !plan.view && fr.wantWorld && ctx.camPx.w > 0 && ctx.camPx.h > 0;
    // The frame's bloom and colour filter are those of the camera that draws first (a camera whose rectangle has no pixel does not count);
    // a job before any camera drew, or a view job, uses the plan's.
    const CameraInfo& frameCam = plan.view || postCams.empty() ? (draws ? fr.cam : ctx.post) : postCams.front()->fr.cam;
    ctx.hudAfterBloom = frameCam.bloom.enabled && frameCam.bloom.intensity > 0.0f && !frameCam.bloom.screenSpace;
    ctx.partial = fr.wantWorld && !fr.cam.fullViewport();
    // A camera that clears and is not the first one (or the only one) cannot use a load action (it clears the whole target,
    // not its rectangle): a colour quad over its viewport does it.
    ctx.clearByQuad = fr.wantWorld && fr.cam.clear && ctx.partial && !plan.first;
    ctx.clearByLoad = fr.wantWorld && fr.cam.clear && (plan.first || !ctx.partial);
    ctx.z01 = gpu.depth_zero_to_one();
    ctx.msaa = gameTarget.samples > 1;
    ctx.doMainPass = fr.wantWorld || !ctx.hudAfterBloom;
    // Every camera that draws the world has its own plan (its stack, its rectangle of the picture); a rectangle with no pixel draws
    // nothing and has none. Bloom and the colour filter are the frame's, from the camera that draws first (ctx.post).
    if (draws) {
        PostPlan& pp = ctx.postPlan;
        pp = make_post_plan(fr.cam, world.settings().colorSpace == ColorSpace::Linear, forceEffects, world.frame(),
                            renderScale, &frameCam);
        if (!(ctx.camPx.x == 0 && ctx.camPx.y == 0 && ctx.camPx.w == physW && ctx.camPx.h == physH))
            pp.rect = PostRect{ctx.camPx.x, ctx.camPx.y, ctx.camPx.w, ctx.camPx.h};
        if (debugView ==
            DebugView::
                Ao) {  // the occlusion alone: the camera's own settings or the defaults, and the prepass it reads
            pp.ssao = ssao_debug_settings(pp.ssao);
            pp.needsDepth = pp.needsNormals = true;
        }
        if (debugView == DebugView::MotionVectors || forceVelocity)
            pp.request_velocity();  // the debug view and the test hook
        // The thin G-buffer (M79-P0c): only what asks for it pays for it. The debug views and the test hook; DLSS Ray Reconstruction below
        // (upscaleTaa is known only there).
        if (debugView == DebugView::Albedo || debugView == DebugView::Material || forceGbuffer) pp.request_gbuffer();
        if (pp.fx.grain)
            pp.fx.grainSeed =
                grain_seed_for_camera(pp.fx.grainSeed, int(postCams.size()));  // not the same grain per half
        postCams.push_back(&ctx);
        // The camera's view-projection of the frame before, for the effects that reproject (motion blur); one entry per camera, and the
        // cameras that were not drawn last frame are forgotten.
        const std::uint64_t camKey = history_key(fr, plan.eye);
        int histJob = 0;  // which job of this camera in this frame (the custom passes' histories are one per job)
        // Counted in the frames of the game (postSerial): a capture_world between two of them neither reads nor writes the matrices,
        // so the next frame still reprojects from the one before the capture.
        // A second job of the same camera in the same frame (entry.frame == postSerial) takes what the first one took. A world frame
        // that went back, or more than 8 simulation ticks ahead, is a cut (a scene loaded, a seek): no blur across it.
        const auto prev = prevViewProj.find(camKey);
        if (prev != prevViewProj.end() && framePost) {
            const PrevCamera& e = prev->second;
            if (e.frame == postSerial) {
                if (e.hadBefore) {
                    pp.prevViewProj = e.before;
                    pp.prevJitteredViewProj = e.beforeJittered;
                    pp.prevJitterPx = e.beforeJitterPx;
                    pp.prevValid = true;
                }
            } else if (e.frame + 1 == postSerial && world.frame() >= e.worldFrame &&
                       world.frame() - e.worldFrame <= 8) {
                pp.prevViewProj = e.viewProj;
                pp.prevJitteredViewProj = e.jittered;
                pp.prevJitterPx = e.jitterPx;
                pp.prevValid = true;
            }
        }
        // The jitter this camera drew with (zero while it does not jitter) and, in NDC, of the frame before.
        {
            const Vec2 sizePx{float(std::max(ctx.camPx.w, 1)), float(std::max(ctx.camPx.h, 1))};
            pp.jitterPx = fr.cam.jitterPx;
            pp.jitterNdc = fr.cam.jitterNdc;
            pp.prevJitterNdc = jitter_pixels_to_ndc(pp.prevJitterPx, sizePx.x, sizePx.y);
        }
        if (postfx3d_on() && fr.cam.postStack)
            pp.ssr = make_ssr_plan(fr.cam, *fr.cam.postStack);  // screen-space reflections (renderer_ssr.h)
        if (framePost) {
            PrevCamera& now = prevViewProj[camKey];
            if (now.frame != postSerial) {  // the first job of the camera this frame
                now.before = pp.prevViewProj;
                now.beforeJittered = pp.prevJitteredViewProj;
                now.beforeJitterPx = pp.prevJitterPx;
                now.hadBefore = pp.prevValid;
                now.viewProj = fr.cam.viewProj;
                now.jittered = fr.cam.drawViewProj;
                now.jitterPx = fr.cam.jitterPx;
                now.frame = postSerial;
                now.worldFrame = world.frame();
                now.jobs = 0;
            } else {
                ++now.jobs;
            }
            histJob = now.jobs;
            for (auto it = prevViewProj.begin(); it != prevViewProj.end();)
                it = it->second.frame + 1 < postSerial ? prevViewProj.erase(it) : std::next(it);
        }
        // Depth of field and motion blur (renderer_dof.h): the focus of this camera for the frame, the matrices of its movement.
        if (postfx3d_on() && fr.cam.postStack)
            pp.sceneFx = sceneFx.plan(world, fr.cam, *fr.cam.postStack, camKey, postSerial, fr.dt, renderScale,
                                      pp.prevViewProj, pp.prevValid);
        // Temporal antialiasing (renderer_taa.h): the matrices that reproject the history and what decides whether it still holds. The scene's
        // identity (a load or a reload drops the history) is hashed only for a camera that asks for the effect.
        if (postfx3d_on() && fr.cam.postStack) {
            const bool wantsTaa = fr.cam.postStack->has(PostEffect::TemporalAA);
            const std::uint64_t taaScene =
                wantsTaa ? std::hash<std::string>{}(world.scene_path()) * 1099511628211ull + world.scene_generation()
                         : 0;
            pp.taa = make_taa_plan(fr.cam, *fr.cam.postStack, framePost, !taa.unavailable(), camKey, postSerial,
                                   taaScene, originShifts, pp.prevViewProj, pp.prevValid);
        }
        // M76-P4: the temporal upscaler resolves this camera's jittered picture into the output image (renderer_taa.h, TaaFx::upscale), so the
        // camera's own TemporalAA is not drawn (its fields still tune the upscaler). One history, one resolve: the camera is the frame's only one.
        if (upscalers_on() && temporalFrame && !plan.view && framePost) {
            const std::uint64_t scene =
                std::hash<std::string>{}(world.scene_path()) * 1099511628211ull + world.scene_generation();
            upscaleTaa = make_upscale_taa_plan(fr.cam, fr.cam.postStack.get(), framePost, !taa.upscale_unavailable(),
                                               upscaler.sharpness, postSerial, scene, originShifts, pp.prevViewProj,
                                               pp.prevValid);
            if (upscaleTaa.on) {
                pp.taa = TaaPlan{};
                // What frame generation tells its provider about the camera (renderer_framegen.cpp, framegen_pass).
                fgCamera = FrameGenCamera{};
                fgCamera.perspective = fr.cam.perspective;
                if (fr.cam.perspective) {
                    const Camera* cc = fr.cam.entity != kNullEntity ? world.get<Camera>(fr.cam.entity) : nullptr;
                    const float n =
                        cc ? std::max(1e-3f, cc->nearPlane) : 0.1f;  // as camera_geometry.cpp builds the projection
                    fgCamera.nearPlane = n;
                    fgCamera.farPlane = cc ? std::max(cc->farPlane, cc->nearPlane + 0.01f) : 1000.0f;
                }
                fgCamera.position = fr.cam.position;
                fgCamera.right = fr.cam.right;
                fgCamera.up = fr.cam.up;
                fgCamera.forward = fr.cam.forward;
                fgCamera.view = fr.cam.view;
            }
        }
        // The custom post passes (renderer_custom_post.h): the materials of PostProcess.customPasses that built. One
        // that did not is left out here, named in stats.materialFallbacks and logged once.
        if (fr.cam.postStack && fr.cam.postStack->has_custom()) {
            if (customshaders_on())
                pp.custom =
                    make_custom_post_plan(*fr.cam.postStack, *assets, stats.materialFallbacks, warnedCustomPass);
            else
                note_custom_post_cut(*assets, *fr.cam.postStack);
        }
        // What the passes that read their own output of the frame before need to know (renderer_custom_post.h,
        // CustomHistoryFrame). The scene's hash only matters to a pass that keeps a history: a frame without one does
        // not hash the path.
        const std::uint64_t sceneKey =
            pp.custom.any_history()
                ? std::hash<std::string>{}(world.scene_path()) * 1099511628211ull + world.scene_generation()
                : 0;
        pp.custom.history = {camKey, histJob, postSerial, frameSerial, sceneKey, pp.prevValid, framePost};
        // The passes after the tonemap cut the final pass in pieces, which go through two images of their own; without
        // those the passes are not drawn (logged once) and the final pass stays whole.
        if (pp.custom.any()) pp.settle_custom();
        if (pp.customLdr) {
            // One cut needs one image, two or more need both (the pieces alternate); none (nothing is drawn before the
            // places) needs none.
            const int cuts = std::popcount(pp.ldr_cuts());
            if (!ensure_ldr_targets(cuts >= 2 ? 2 : cuts)) pp.drop_custom_ldr();
        }
        // A depth of field with no blur, and a motion blur with nothing to smear (the first frame, a cut, a still camera's null
        // intensity), draw nothing: they must not ask for a prepass. A forced effect (tests) and the AO debug view keep theirs.
        if (debugView != DebugView::Ao) {
            std::uint32_t drop = 0;
            if (!pp.sceneFx.dof) drop |= 1u << int(PostEffect::DepthOfField);
            if (!pp.sceneFx.motion) drop |= 1u << int(PostEffect::MotionBlur);
            if (!pp.taa.on) {
                drop |=
                    1u << int(PostEffect::TemporalAA);  // a frame that cannot resolve (a capture) needs no depth for it
                pp.needsReactive = false;               // nor a mask (the temporal upscaler asks again in plan_job)
            }
            drop &= ~forceEffects;
            if ((pp.readMask & drop) != 0) {
                pp.readMask &= ~drop;
                pp.needsDepth = post_mask_needs_depth(pp.readMask);
                pp.needsNormals = post_mask_needs_normals(pp.readMask);
                // Nor the velocity (and so no prepass, no quad-velocity pass, no per-vertex motion) when only that effect asked for it.
                if (!pp.velocityPinned && !post_mask_needs_velocity(pp.readMask)) pp.needsVelocity = false;
            }
        }
        // The program is made only for a frame that runs it (a conversion or a colour filter): a game without a stack never compiles it.
        if ((pp.final_pass() || pp.colorFilter != 0) &&
            !gpu.post_ready()) {  // logged once; the frame is drawn without the final pass
            pp.exposure = pp.tonemap = pp.linear = false;
            pp.fx = PostFx{};
            pp.colorFilter = 0;
            pp.custom.drop_ldr();
            pp.customLdr = false;
        }
        if (pp.fx.lut) {
            // The .cube table of the grade: loaded (once) into a strip image; a file that cannot be read or parsed is logged once by
            // the asset cache and the table is skipped, the rest of the grade is drawn.
            const LutAsset* lut = assets->lut(pp.lut);
            if (lut && lut->view.id != 0) {
                pp.lutInfo = LutInfo{lut->view, lut->size, lut->cols, lut->rows};
            } else {
                pp.fx.lut = false;
                pp.lut.clear();
                // A LUT alone was the only reason to convert a linear scene: without it the present copy encodes it, as without a stack.
                // A custom pass at a display-referred place keeps the conversion (its pieces encode the picture).
                pp.settle_custom();
            }
        }
        if (pp.fx.palette) {
            // The nearest-colour table of the palette and, for an ordered dither, its matrix: made once and cached; a palette that
            // cannot be loaded is logged once by the asset cache and the effect is skipped, the rest of the stack is drawn.
            const PaletteAsset* pal = assets->palette(pp.palette);
            if (pal && pal->view.id != 0) {
                pp.paletteInfo.lut = pal->view;
                pp.paletteInfo.size = pal->size;
                pp.paletteInfo.cols = pal->cols;
                pp.paletteInfo.colors = pal->colors;
                if (pp.fx.palette_dithered()) {
                    const DitherAsset* dm = assets->dither_matrix(pp.fx.paletteDither);
                    if (dm && dm->view.id != 0) {
                        pp.paletteInfo.dither = dm->view;
                        pp.paletteInfo.ditherSize = dm->size;
                    }
                }
            } else {
                pp.fx.palette = false;
                pp.palette.clear();
                pp.settle_custom();
            }
        }
    }

    // A capture through a camera (Renderer::capture_camera): the custom passes of the camera's stack over the picture,
    // and nothing else of the stack. Their history is the capture's own (plan.history), their prepass the camera's
    // (plan_prepass).
    if (customshaders_on() && plan.view && plan.customPost && fr.wantWorld && fr.cam.postStack &&
        fr.cam.postStack->has_custom()) {
        PostPlan& pp = ctx.postPlan;
        pp = PostPlan{};
        pp.sceneLinear = fr.linear;
        pp.custom = make_custom_post_plan(*fr.cam.postStack, *assets, stats.materialFallbacks, warnedCustomPass);
        pp.custom.history = plan.history;
    }

    // The temporal upscalers also reproject with the motion of the objects (M76-P1a), where the GPU can make the image: asked before
    // cull_and_batch, which decides whether the draws collect their previous models.
    if (draws && upscaleTaa.on && !plan.view) ctx.postPlan.request_velocity();
    // Shadows from every light (M125.3b) find a moved surface's reservoir with the motion vectors.
    const bool manyLights = draws && raytracing_on() && plan.eye < 0 && !plan.view && !fr.cam.studio &&
                            render::rt_many_lights_wanted(rtSettings);
    if (manyLights) ctx.postPlan.request_velocity();
    soft_plan(ctx, plan, draws);
    // DLSS Ray Reconstruction (M78-P4c) is told the albedo, the roughness and the normal of every pixel: this frame has them from the G-buffer when
    // the setting is on and the machine and the frame can run it (run_rr_guides decides again, with the frame's size and format).
    if (upscalers_on() && draws && upscaleTaa.on && !plan.view && upscaler.rayReconstruction && !rrFailed &&
        render::vendor_impl_index(upscaleImpl) == 0 && gpu.has_device() && rr_probe().available)
        ctx.postPlan.request_gbuffer();
    lastJobNeedsVelocity = ctx.postPlan.needsVelocity;
    // The 3D phases (M89): a player without Mesh3D gathers, lights, shadows, culls and batches no mesh (the frame has only the
    // feel's flash to carry). Without Lighting3D the world has no 3D light (the meshes are lit by the ambient term only).
    // Both eyes in one pass: the first eye's job draws the meshes of both, the second only takes its half of that picture.
    const bool drawnByFirstEye = plan.eye == 1 && one_pass_frame();
    if (mesh3d_on() && !drawnByFirstEye) {
        // Two eyes: what is drawn is chosen from the head (one culling volume, one set of levels of detail and cascades).
        std::optional<CameraInfo> eye;
        if (plan.eye >= 0) {
            eye = fr.cam;
            fr.cam = stereoFrame->cull;
            ctx.seenBy = &*eye;  // texture streaming reads the eye's lens, not the wider culling volume's
        }
        gather_meshes(ctx);
        if (lighting3d_on()) collect_lights(ctx);
        if (ctx.rtCollected) submit_light_grid();
        collect_decals(ctx);
        shadow_bounds(ctx);
        cull_and_batch(ctx);
        ctx.seenBy = nullptr;
        if (eye) fr.cam = *eye;
    } else {
        fr.anyFlash = world.feel().any_flash();
    }
    // Fog and sun shafts (renderer_fog.h), planned before the prepass: the sun is known once the lights are, and shafts alone with no sun in
    // view must not ask for a prepass. The sun is the light of slot 0 when it is a directional one (the shadow caster, otherwise the
    // brightest directional light) and it shines (select_lights); the studio rig is not a sun.
    if (draws && fr.cam.postStack) {
        Vec3 sun;
        bool haveSun = false;
        if (!fr.cam.studio && !ctx.lights.empty()) haveSun = sun_of(ctx.lights[0], sun);
        PostPlan& pp = ctx.postPlan;
        pp.fogFx = make_fog_plan(fr.cam, *fr.cam.postStack, fr.linear, haveSun ? &sun : nullptr);
        // fogHeightBase is an absolute height (the +-1e6 cap of make_fog_plan is on that authored value, before this): in local
        // coordinates it moves down as the floating origin moves up (M75.4b). Subtracted in double, rounded to a float once.
        pp.fogFx.heightBase = float(double(pp.fogFx.heightBase) - world.origin().y);
        const std::uint32_t shaftsBit = 1u << int(PostEffect::SunShafts);
        if ((pp.readMask & shaftsBit) != 0 && !pp.fogFx.shafts && debugView != DebugView::Ao) {
            pp.readMask &= ~shaftsBit;  // no sun in view: the shafts draw nothing, so they need no depth
            pp.needsDepth = post_mask_needs_depth(pp.readMask);
            pp.needsNormals = post_mask_needs_normals(pp.readMask);
        }
    }
    // A custom post pass whose snippet calls fa_depth or fa_normal asks for the prepass; one that does not never makes
    // it.
    if ((draws || (plan.view && plan.customPost)) && ctx.postPlan.custom.reads_prepass())
        ctx.postPlan.needsDepth = ctx.postPlan.needsNormals = true;
    // The volumetric fog (renderer_volumetric.h): planned here, from the lights and the shadows of this job, so that it asks for the prepass it marches
    // to. It replaces the analytic fog of its camera (below), so a camera that cannot draw it keeps that.
    if (postfx3d_on() && draws && !fr.cam.studio) {
        SceneSettings vss = world.settings();
        if (qualityOn) {  // the graphics preset: no fog, or at most its quality
            if (!quality.volumetricFog) vss.volumetricFog = false;
            vss.volumetricQuality = std::min(vss.volumetricQuality, quality.volumetricQuality);
        }
        ctx.postPlan.vol = make_vol_plan(vss, fr.cam, ctx.lights, fr.linear, ctx.camPx.w, ctx.camPx.h, ctx.doShadows,
                                         ctx.doShadows && ctx.sun_shadowed() && ctx.haveShadowCaster);
        // An absolute height like the fog's (its +-10000 range is on the authored value); subtracted in double (M75.4b).
        ctx.postPlan.vol.heightBase = float(double(ctx.postPlan.vol.heightBase) - world.origin().y);
        // Only a camera that can draw it asks for the prepass: on a GPU without RGBA16F, or after a shader failure, no prepass is made for it.
        if (ctx.postPlan.vol.on) {
            if (volFx.can_draw(transient_targets(), gpu, ctx.postPlan.vol))
                ctx.postPlan.needsDepth = true;
            else
                ctx.postPlan.vol = VolPlan{};
        }
    }
    // Contact shadows (M73.2c) read the prepass depth: a camera with a light that has one asks for it (the volumetric fog's prepass is the
    // same image). A job that cannot make the prepass draws none: the lengths are cleared before the lights are packed (upload_lights).
    bool wantContact = false;
    if (postfx3d_on() && draws && !fr.cam.studio)
        for (const LightData& l : ctx.lights) wantContact = wantContact || l.contactLength > 0.0f;
    if (wantContact) ctx.postPlan.needsDepth = true;
    // The Water surfaces' depth colour, refraction, shore foam and caustics read the prepass depth too.
    plan_water3d(ctx, draws);
    if (ctx.water3d.want) ctx.postPlan.needsDepth = true;
    plan_ocean_fft(ctx);
    // The underwater view (renderer_underwater.h): a camera that is in a Water (or whose near plane dips through the surface) asks for the prepass
    // whatever its stack says; the quality that turns the water's depth effects off turns it off too. The heights come from the same query as
    // water.sample, with the bounds of a Water's model read from the assets.
    ctx.postPlan.underwater = {};
    if (draws && postfx3d_on() && !fr.cam.studio && (!qualityOn || quality.waterDepth)) {
        if (!waterCache.meshBounds)
            waterCache.meshBounds = [this](const std::string& path, Vec3& lo, Vec3& hi) {
                if (path.empty() || !assets) return false;
                const MeshAsset* a = assets->mesh(path);
                if (!a || a->placeholder || a->parts.empty()) return false;
                lo = a->bmin;
                hi = a->bmax;
                return true;
            };
        ctx.postPlan.underwater =
            make_underwater_plan(world, fr.cam, fr.cam.postStack.get(), fr.linear, true, &waterCache);
        if (ctx.postPlan.underwater.any()) ctx.postPlan.needsDepth = true;
    }
    const bool rtView = raytracing_on() && plan.eye < 0;  // no traced effect on the eyes (docs/design/XR.md)
    // Ray traced hard shadows (M79-P2a-1) read the prepass too: the camera whose meshes are the ray tracing scene's, with a sun that casts.
    // A camera that cannot make the prepass keeps the cascades.
    // A frame without shadows or without cascades takes no mask (the lit pass ignores it), so it asks for no rays either.
    const bool wantRtShadow = rtView && draws && !fr.cam.studio && ctx.rtCollected && ctx.haveShadowCaster &&
                              ctx.doShadows && ctx.sun_shadowed() && rtSettings.shadows != render::RtShadows::Off;
    if (wantRtShadow) ctx.postPlan.needsDepth = true;
    // Ray traced shadows of point, spot and area lights (M79-P2a-3) read the prepass too. They need no sun: the lights the maps were planned for (shadow_bounds)
    // are the candidates, and a frame whose shadows are off (no map placed: nothing receives) traces none.
    const bool wantRtLocal = rtView && draws && !fr.cam.studio && ctx.rtCollected && ctx.doShadows &&
                             !ctx.localInputs.empty() && rtSettings.shadows != render::RtShadows::Off;
    if (wantRtLocal) ctx.postPlan.needsDepth = true;
    // Shadows from every light (M125.3b): the camera that has the scene's meshes, on a backend that has the kernels.
    const bool wantRtMany = manyLights && ctx.rtCollected && fr.wantWorld && rt_many_ready();
    if (wantRtMany) {
        ctx.postPlan.needsDepth = ctx.postPlan.needsNormals = true;
        ctx.postPlan.request_gbuffer();
    }
    // Ray traced reflections (M79-P3a-1) read the prepass and the thin G-buffer's roughness, metalness and albedo.
    const bool wantRtReflect = rtView && draws && !fr.cam.studio && ctx.rtCollected && rtSettings.reflections;
    if (wantRtReflect) {
        ctx.postPlan.needsDepth = true;
        ctx.postPlan.request_gbuffer();
    }
    // Ray traced ambient occlusion (M79-P2b) reads the prepass with its normals, from the camera that has the scene's meshes. It draws in place of the
    // camera's SSAO (the radius and the intensity of the SSAO stay), so it is asked for by the setting alone; a camera that cannot make the prepass
    // keeps whatever the stack has.
    const bool wantRtAo = rtView && draws && !fr.cam.studio && ctx.rtCollected && fr.wantWorld && rtSettings.ao;
    if (wantRtAo) ctx.postPlan.needsDepth = ctx.postPlan.needsNormals = true;
    // Per-pixel ray traced GI (M79-P4b-1) reads the prepass with its normals, from the camera that has the scene's meshes.
    const bool wantRtGiPixel = rtView && draws && !fr.cam.studio && ctx.rtCollected && fr.wantWorld &&
                               rtSettings.enabled && rtSettings.gi == render::RtGi::PerPixel;
    if (wantRtGiPixel) ctx.postPlan.needsDepth = ctx.postPlan.needsNormals = true;
    // Ray traced translucency (M79-P3b) reads the prepass: the glass in view (a transmissive mesh) is what it traces. A job with none asks for nothing.
    const bool wantRtTranslucency = rtView && draws && !fr.cam.studio && ctx.rtCollected && fr.wantWorld &&
                                    rtSettings.translucency && transmissive_mesh_count(ctx) > 0;
    if (wantRtTranslucency) ctx.postPlan.needsDepth = true;
    // The path tracer (M79-P5a) reads the prepass: the surface the raster hides is not drawn over.
    const bool wantPathTrace =
        rtView && draws && !fr.cam.studio && ctx.rtCollected && fr.wantWorld && ptSettings.enabled;
    if (wantPathTrace) ctx.postPlan.needsDepth = true;
    // Subsurface scattering (M73.5): a camera with an opaque mesh that scatters asks for the prepass (the shader keeps only the surface the camera sees)
    // and for the images and programs of the passes. A camera that cannot make them draws the meshes as they are.
    bool wantSss = false;
    if (postfx3d_on() && draws && !fr.cam.studio)
        for (const MeshBatch& b : ctx.opaqueBatches)
            wantSss = wantSss || (b.mainCount > 0 && sss_scatters(ctx.opaque[b.rep]));
    if (wantSss) {
        ctx.postPlan.sss = make_sss_plan(fr.cam, ctx.camPx.w, ctx.camPx.h);
        if (ctx.postPlan.sss.on && sssFx.can_draw(transient_targets(), gpu, ctx.postPlan.sss))
            ctx.postPlan.needsDepth = true;
        else
            ctx.postPlan.sss = SssPlan{};
    }
    if (draws && upscaleTaa.on && !plan.view) {
        ctx.postPlan.needsDepth = true;  // the temporal upscaler reprojects its history with the depth
        // the velocity is asked before the cull (M76-P5b); the reactive mask of the particles here (M76-P1d)
        ctx.postPlan.request_reactive();
    }
    if (mesh3d_on()) {
        plan_prepass(ctx);
        // The prepass of this frame says again (prepass_pass).
        std::vector<std::uint8_t>& compacted = compactionJobs[ctx.plan.name];
        std::fill(compacted.begin(), compacted.end(), std::uint8_t(0));
    }
    // The pyramid needs the prepass: a frame that has none culls the records by the frustum alone.
    if (ctx.gpuJob && !ctx.doPrepass && renderScene.gpu_scene()->occluding(*ctx.gpuJob)) {
        if (!renderScene.gpu_scene()->without_occlusion(gpu, *ctx.gpuJob, frameSerial)) ctx.gpuJob = nullptr;
        ctx.gpuView = 0;
    }
    plan_quad_motion(ctx);
    plan_debug_view(ctx);
    ctx.contactOn = wantContact && ctx.doPrepass;
    ctx.water3d.on = ctx.water3d.want && ctx.doPrepass;
    if (!ctx.water3d.on) ctx.water3d.copy = false;  // no depth: no effect, so no copy of the picture for it either
    ctx.rtShadow = {};
    ctx.rtShadow.want = wantRtShadow && ctx.doPrepass;
    ctx.rtMany = {};
    ctx.rtMany.want = wantRtMany && ctx.doPrepass && ctx.doGbuffer && rtScene.active();
    if (wantRtMany && !ctx.rtMany.want)
        rtManyFrame.why = !rtScene.active()
                              ? "this device cannot trace rays here (render.supports raytracing says why)"
                              : "this camera has no prepass or G-buffer (the GPU cannot make their images)";
    ctx.rtLocal = {};
    ctx.rtLocal.want = wantRtLocal && ctx.doPrepass && rtScene.active() && !ctx.rtMany.want;
    if (ctx.rtLocal.want) {
        // The lights that asked for a map are the candidates; the best of them (by brightness, range and distance, the order the maps' budget uses) up to
        // the cap are traced, and a light keeps its slot from frame to frame (the denoiser's history is the slot's).
        std::vector<render::RtLocalCandidate> candidates;
        candidates.reserve(ctx.localInputs.size());
        for (const render::LocalShadowInput& in : ctx.localInputs) {
            const LightData& ld = ctx.lights[std::size_t(in.light)];
            candidates.push_back(
                {ld.id, in.light,
                 render::local_shadow_importance(in.brightness, in.range, length(in.position - fr.cam.position))});
        }
        render::RtLocalSlots& slots = rtLocalSlots[fr.cam.entity.bits()];
        slots.lastUsed = frameSerial;
        ctx.rtLocal.pick = render::pick_rt_local_lights(slots, candidates);
        ctx.rtLocal.params = render::make_rt_local_params(ctx.lights, ctx.rtLocal.pick);
        for (int s = 0; s < kRtLocalMaxLights; ++s)
            if (ctx.rtLocal.pick.light[std::size_t(s)] >= 0)
                ctx.lights[std::size_t(ctx.rtLocal.pick.light[std::size_t(s)])].rtSlot = s + 1;
        rtLocalFrame.candidates = std::max(rtLocalFrame.candidates, ctx.rtLocal.pick.candidates);
    }
    tint_plan(ctx);  // before upload_lights: it gives the tinted lights their slots
    ctx.rtReflect = {};
    ctx.rtReflect.want = wantRtReflect && ctx.doPrepass && ctx.doGbuffer && rtScene.active();
    if (wantRtReflect && ctx.doPrepass && !ctx.doGbuffer && rtScene.active() && !rtWarnedReflectGbuffer) {
        rtWarnedReflectGbuffer = true;
        FA_WARN("render", "render.rayTracing.reflections is on but this camera has no thin G-buffer (the GPU cannot "
                          "make its images, or the frame draws "
                          "none). The reflections stay the screen-space ones and the probes. Hint: set "
                          "render.rayTracing.reflections to false to silence "
                          "this.");
    }
    if (ctx.rtReflect.want) {
        // The reflections' composite is the screen-space reflections' trace pass: a camera whose stack has none gets the plan with intensity 0 (only
        // the traced pixels change). It is decided here because the HUD ordering below asks the plan.
        if (!ctx.postPlan.ssr.any()) ctx.postPlan.ssr = make_ssr_rt_plan(fr.cam);
        ctx.postPlan.ssr.rt = ctx.postPlan.ssr.any();
    }
    // M109-W2e: the water's mirror is traced too, from an image of the surfaces of its own (a blended mesh is in neither the prepass nor the
    // G-buffer). Only a visible surface whose mirror is on asks for it, and the water's prepass program is built the first time one does. A camera
    // under the surface asks for none: the fragment stage reads the mirror only on the face seen from above, so its rays would be read by nobody
    // (a camera whose near plane crosses the surface still sees the surface from above, with the rest of its pixels).
    ctx.waterRt = {};
    if (wantRtReflect && ctx.water3d.on && ctx.postPlan.underwater.mode != UnderwaterMode::Under && ctx.doGbuffer &&
        rtScene.active() && gpu.has_device()) {
        bool mirror = false;
        for (const MeshBatch& b : ctx.blendedBatches) {
            const MeshItem& mi = ctx.blended[b.rep];
            if (b.mainCount > 0 && mi.water && mi.water->params[kWaterPackMaxVec4 + 1][2] >= 0.01f) mirror = true;
        }
        ctx.waterRt.want = mirror && waters.prepass_ready(gpu.device());
    }
    ctx.rtAo = {};
    // The path tracer's picture replaces the lit colour of the opaque meshes and has its own occlusion: a frame it draws traces no ambient
    // occlusion (its kernel and denoiser) for nothing. It is known only a frame late whether the path tracer works on this device, so the
    // occlusion comes back the frame after a refusal (this camera's PathTraceJobState::failure, not another camera's). The same goes for a
    // frame whose pass is declared but cannot run because no mesh of the scene can be in the TLAS (terrain, impostors and GPU-driven meshes
    // are left out; known here, the TLAS is built later in the graph, but a BLAS that is only pending is built first): that frame keeps its
    // occlusion too. A mesh whose BLAS build fails leaves one frame without it.
    const auto ptJob = ptState.jobs.find(plan.name);
    const bool ptRefused = ptJob != ptState.jobs.end() && !ptJob->second.failure.empty();
    const bool ptExpected =
        wantPathTrace && ctx.doPrepass && rtScene.active() && !ptRefused && rtScene.traceable_items() > 0;
    // The frame that tries the pass again after a refusal (`retry`) keeps the ray traced occlusion: the decision is late (build_graph), so no
    // frame can know the retry is accepted, and dropping the occlusion for it would make the technique flicker (ray traced, screen space, ray traced)
    // every few frames while the pass stays refused. A retry that is accepted pays for the occlusion and the path tracer for that one frame.
    const bool ptRetry =
        wantPathTrace && ctx.doPrepass && rtScene.active() && ptRefused && rtScene.traceable_items() > 0;
    ctx.rtAo.want = wantRtAo && ctx.doPrepass && !ptExpected;
    ctx.giPixel = {};
    if (wantRtGiPixel) {
        // A fallback is running (the kernel was refused, or did not run for a few frames): the probe and ambient term lights the surfaces until the retry.
        const bool inFallback = frameSerial < rtGiPixelFallbackUntil;
        if (inFallback)
            rtGiPixelFrame.why = rtGiPixelFallbackReason;
        else if (!ctx.doPrepass)
            rtGiPixelFrame.why = "this camera has no prepass (the GPU cannot make its images, or the frame draws none)";
        else if (!rtScene.active())
            rtGiPixelFrame.why = "this device cannot trace rays here (render.supports raytracing says why)";
        ctx.giPixel.want = !inFallback && ctx.doPrepass && rtScene.active();
    }
    // The signals Ray Reconstruction denoises (M79-P4b-2). Asked once, here, before the kernels and the denoisers are declared. The camera the upscaler
    // resolves is the one with a jittered temporal plan (`upscaleTaa.on`, the frame's only one); another camera keeps its denoisers.
    // Without Upscalers there is no Ray Reconstruction (and without RayTracing no signal to take): ctx.rr stays empty.
    if (upscalers_on() && raytracing_on()) {
        const bool upscaleCamera = draws && upscaleTaa.on && !plan.view;
        RrSignals r = rr_signals(upscaleCamera, ctx.postPlan.final_pass(), ctx.rtReflect.want, ctx.giPixel.want,
                                 ctx.rtMany.want, ctx.softGather > 0 && ctx.softDebug == 0);
        if (r.asked && (upscaleCamera || !rrSignalsDeclared)) {
            ctx.rr = r;
            rrSignalsFrame = r;
            rrSignalsDeclared = true;
            // The hit distance guide's program is made now, before the frame graph: a failure is known here and only leaves that guide out.
            if (r.reflections && gpu.has_device() && rrPrep.ready(gpu.device())) rrPrep.prepare_hit();
        } else if (upscaleCamera) {
            ctx.rr = r;
        }
    }
    ctx.sssOn = ctx.postPlan.sss.on && ctx.doPrepass;
    if (ctx.sssOn)
        ++stats.subsurfaceCameras;
    else
        ctx.postPlan.sss = SssPlan{};
    if (ctx.contactOn) {
        for (const LightData& l : ctx.lights) stats.contactShadowLights += l.contactLength > 0.0f ? 1 : 0;
    } else {
        for (LightData& l : ctx.lights) l.contactLength = 0.0f;
    }
    plan_outline(ctx);
    if (mesh3d_on()) plan_transmission(ctx);
    // The traced image replaces the refraction copy's level 0, so it needs the copy (ctx.xmit.want) as well as the prepass.
    ctx.rtTranslucency = {};
    ctx.rtTranslucency.want = wantRtTranslucency && ctx.doPrepass && ctx.xmit.want && rtScene.active();
    ctx.pathTrace = {};
    ctx.pathTrace.want = wantPathTrace && ctx.doPrepass && rtScene.active();
    ctx.pathTrace.expected = ptExpected;
    ctx.pathTrace.retry = ptRetry;
    // The volumetric fog needs the prepass (its shaders and its image were checked above). A camera that draws it draws no analytic fog: neither the scene's
    // (ss.fogDensity, scene_uniforms) nor the stack's (fogFx.fog), the two would fog twice; the sun shafts of the stack stay.
    if (ctx.postPlan.vol.on) {
        if (ctx.doPrepass) {
            ctx.postPlan.fogFx.fog = false;
            ++stats.volumetricCameras;
            stats.volumetricLights += ctx.postPlan.vol.lightsUsed;
            stats.volumetricLightsDropped += ctx.postPlan.vol.lightsDropped;
        } else {
            ctx.postPlan.vol = VolPlan{};
        }
    }
    // The passes need the prepass and their shaders: a camera that cannot draw them keeps the scene's own fog (ss.fogDensity, below).
    if (ctx.postPlan.fogFx.any()) {
        FogFxPlan& ff = ctx.postPlan.fogFx;
        if (!ctx.doPrepass) {
            ff = FogFxPlan{};
        } else {
            if (ff.fog && !fogFx.ready(gpu, FogFx::Prog::Fog)) ff.fog = false;
            if (ff.shafts && !(fogFx.ready(gpu, FogFx::Prog::Rays) && fogFx.ready(gpu, FogFx::Prog::Add)))
                ff.shafts = false;
        }
    }
    // The underwater view needs the prepass and its shaders: a camera that cannot draw it sees the plain picture.
    if (ctx.postPlan.underwater.any() && (!ctx.doPrepass || !underwaterFx.ready(gpu)))
        ctx.postPlan.underwater = UnderwaterPlan{};
    // Reflections, sun shafts, depth of field and motion blur work on the scene colour, so the screen-space items are drawn after them
    // (as they are over the bloom).
    if (plan.last && !plan.view) {
        bool sceneColorFx = false;
        for (const DrawContext* c : postCams)
            sceneColorFx =
                sceneColorFx ||
                ((c->postPlan.ssr.any() || c->postPlan.fogFx.shafts || c->postPlan.sceneFx.any() ||
                  c->postPlan.underwater.any() || c->postPlan.vol.on || c->postPlan.sss.on) &&
                 c->doPrepass) ||
                (c->postPlan.sceneFx.dof && c->postPlan.sceneFx.tilt) ||  // the tiltShift blur needs no prepass
                c->postPlan.taa
                    .on ||  // the antialiasing works on the scene colour: the HUD goes over it, never through it
                c->postPlan.custom.any_hdr();
        if (sceneColorFx) {
            ctx.hudAfterBloom = true;
            ctx.doMainPass = fr.wantWorld || !ctx.hudAfterBloom;
        }
    }
    bool frameFinal = false;  // some camera of the frame runs a final pass
    for (const DrawContext* c : postCams) frameFinal = frameFinal || c->postPlan.final_pass();
    // With the upscale stage (M76-P3a) the screen-space items are drawn over the upscaled picture at the output size, so the glyphs and the
    // edges stay sharp when the game is drawn below that size. Only when no pass after them in the old order would have changed their
    // pixels: hudAfterBloom (they are drawn over the bloom) and the final pass (they are drawn over its result) already keep them out of
    // every effect; with neither, the bloom is the only effect left, and a HUD that glows (bloomScreenSpace) stays in the game image at
    // the render resolution, as it always was. render_world decided it (hudAtOutput) before the glyphs were rasterized, for the size they are
    // drawn at; this is the same decision with what the job knows, and the output images are made only once there are items to draw.
    bool hudOutOk = false;
    if (plan.last && !plan.view && fr.wantScreen && hudAtOutput && upscale_active())
        hudOutOk = ctx.hudAfterBloom || frameFinal || !frameCam.bloom.enabled || !(frameCam.bloom.intensity > 0.0f);
    build_quad_stream(ctx);
    if (hudOutOk && (!ctx.gScreen.batches.empty() || !ctx.gDebugScreen.batches.empty())) {
        // The format the picture has when it reaches the stage: display values after the final pass (its destination is filterTarget when the
        // items are not drawn into it), the scene format otherwise. When an image cannot be made the picture stays at the render resolution
        // and the items stay in it (one logged error, ensure_output_target).
        const bool filter = !postCams.empty() && postCams.front()->postPlan.colorFilter != 0;
        if (ensure_hud_output(frameFinal, filter, true)) {
            ctx.hudOut = true;
            ctx.hudDisplay = frameFinal;  // the picture holds display values: the items are drawn as in hudAfterPost
            // The items are not drawn in the game image: a job with no world (the screen job of a split frame) has no main pass to declare.
            ctx.doMainPass = fr.wantWorld;
        }
    }
    // The final pass converts the picture (exposure, tonemap, the encode of a linear scene): the screen-space items go over its result, in
    // display space, and are drawn after it instead of in the main pass. Only when there is something to draw, and the image for it exists.
    if (plan.last && !plan.view && frameFinal && fr.wantScreen && !ctx.hudOut &&
        (!ctx.gScreen.batches.empty() || !ctx.gDebugScreen.batches.empty()) && ensure_hud_target()) {
        ctx.hudAfterPost = true;
        ctx.hudAfterBloom =
            false;  // the glow goes into the resolved image: the multisampled one is not drawn over again
        ctx.doMainPass = fr.wantWorld;
    }
    if (player_features().has(Feature::XR) && plan.eye == 0 && stereoFrame) {
        const std::string why = one_pass_block(ctx, world);
        stereoFrame->onePass = why.empty();
        // The wide image (two eyes, with its depth and samples) goes after a second or so without one pass, not at the first
        // frame of two: water at the edge of the view would make it again and again.
        if (stereoFrame->onePass)
            stereoWideIdle = 0;
        else if (stereoWide.color.id && ++stereoWideIdle >= kStereoWideIdleFrames)
            destroy_target(gpu.device(), stereoWide);
        stats.stereoPasses = stereoFrame->onePass ? "onePass" : "twoPass";
        stats.stereoWhy = stereoFrame->onePass ? "both eyes share one pass over the meshes, sky and 2D items" : why;
        stats.stereoSamples = gameTarget.samples;
    }
    upload_instances(ctx);
    if (plan.eye == 0 && one_pass_frame() && !eyes_by_half()) upload_stereo_instances(ctx);
    scene_uniforms(ctx);
    light_plan(ctx);
    gi2d_plan(ctx);
    if (plan.hudOnly) {  // two eyes: the items are drawn by plan_stereo's passes
        hudJob = &ctx;
        return;
    }
    // The passes of the job join the frame graph (frame_graph.h), declared from what the phases above decided.
    build_graph(ctx);
}

// ---- 3D gather ----
// Reads: renderScene (the MeshRenderers of the frame, gathered once: matrices, assets, boxes, hashes, flashes; built here only
// when the job's scope is not the one it was built for), fr (camera, tag mask), ctx.z01. Calls assets->mesh / texture on this
// thread for the items whose answer depends on the camera (lods, render-target textures). Writes: ctx.opaque, ctx.blended
// (blended far to near) with every MeshItem field (model, dist, flash, mesh, tex, material, normalTex, hashes, bounds, anim,
// visible), fr.anyFlash. The camera's own work is the tag mask, the distance, the frustum test and the sort.
void Renderer::Impl::gather_meshes(DrawContext& ctx) {
    World& world = ctx.world;
    Frame& fr = ctx.fr;
    const bool z01 = ctx.z01;

    auto& opaque = ctx.opaque;
    auto& blended = ctx.blended;
    fr.anyFlash = world.feel().any_flash();
    if (!fr.wantWorld) return;
    if (mesh3d_on() && (!renderScene.built() || renderScene.scope() != fr.scopeRoot)) {
        if (lighting3d_on())
            probes_build_volumes(
                world);  // the boxes the meshes pick their reflection probes from (fill_probe_fs reads the same list)
        // A camera that gathers for itself (a capture, a probe's face): it reads the pool the picture's cameras planned.
        renderScene.set_volumes_on_gpu(lighting3d_on() && pv_frame(world, {{fr.cam.position, fr.cam.forward}}, true));
        renderScene.build(world, *assets, fr.scopeRoot, false, &probeVolumes);
    }
    const std::vector<SceneMesh>& shared = renderScene.meshes();
    // The items this camera draws, in the scene's (the world's) order; `special` are those whose mesh or textures depend on the
    // camera.
    std::vector<MeshItem> meshes;
    std::vector<char> meshBlended;
    std::vector<std::pair<std::size_t, const SceneMesh*>> special;
    meshes.reserve(shared.size());
    meshBlended.reserve(shared.size());
    const bool masked = !fr.mask.empty();
    for (const SceneMesh& sm : shared) {
        if (masked && !fr.mask.draws(world, sm.entity)) continue;  // Camera.showTags / hideTags
        if (sm.hlodProxy && sm.hlodGroup == 0)
            continue;  // a proxy no group claimed would draw all the time, whatever the distance
        if (sm.hasLods || sm.liveTextures || sm.chainCount != 0 || sm.hlodGroup != 0)
            special.emplace_back(meshes.size(), &sm);
        MeshItem& mi = meshes.emplace_back();
        mi.hlod = sm.hlodGroup != 0 || sm.streamProxy;
        mi.mr = sm.mr;
        mi.entity = sm.entity;
        mi.model = sm.billboard ? billboard_model(sm.bb.mode, sm.entityModel, sm.bb.size, sm.bb.pivot,
                                                  BillboardView{fr.cam.position, fr.cam.right, fr.cam.up})
                                : sm.model;  // a Billboard faces THIS camera
        mi.mesh = sm.mesh;
        mi.tex = sm.tex;
        mi.canvas = sm.canvasTex != nullptr;
        mi.normalTex = sm.normalTex;
        mi.material = sm.material;
        mi.flash = sm.flash;
        // MeshRenderer.tint (RGB; the alpha is ignored) in the scene's colour space, like `color` (the base colour of the part is multiplied by
        // both, as rt_scene.cpp does for its albedo). A value per instance (write_instance_rows), not part of the batch key.
        if (sm.mr) mi.tint = to_scene(Color{sm.mr->tint.r, sm.mr->tint.g, sm.mr->tint.b, 1.0f}, fr.linear);
        mi.anim = sm.anim;
        mi.skinLayout =
            skin_layout_key(sm.anim);  // once here: the sort comparators read it (O(skins) each call otherwise)
        mi.morphW = sm.morphW;
        mi.morph = sm.morph;
        mi.geoCache = sm.geo != nullptr;
        mi.geoAnim = sm.geoAnim;
        mi.bmin = sm.bmin;
        mi.bmax = sm.bmax;
        mi.paramsHash = sm.paramsHash;
        mi.noCull = sm.noCull;
        mi.colorsHash = sm.colorsHash;
        mi.sortKey = sm.sortKey;
        mi.keyed = sm.keyed;
        mi.lm = sm.lm;
        mi.probe = sm.probe;
        mi.probeKey = sm.probeKey;
        mi.refl = sm.refl;
        mi.noVolumeLight = sm.noVolumeLight;
        mi.dist = sm.voxelDist ? length(mi.model.transform_point(sm.voxelCentre) - fr.cam.position)
                               : length(mi.model.translation() - fr.cam.position);
        meshBlended.push_back(sm.blended ? 1 : 0);
    }
    // Levels of detail (M75.1). Each job picks with its own camera (a split-screen camera, a render target, a CameraView); a probe or GI
    // capture follows the first main camera of the frame. The shadow passes of a job draw the items of the job, so they cast the level
    // of their camera. LodFades keeps the cross-fades per camera and entity.
    const bool lodsOn = renderScene.has_lods();
    const bool lodFollow = fr.lodFollowMain;
    const bool lodMainJob = !lodFollow && ctx.plan.name.compare(0, 7, "camera:") == 0;
    // Both eyes hold one set of levels: the second asks with the first's name and lets no time pass.
    const std::uint64_t lodCam = std::hash<std::string>{}(ctx.plan.eye == 1 ? std::string("camera:0") : ctx.plan.name);
    const float lodDt = ctx.plan.eye == 1 ? 0.0f : fr.dt;
    // The main camera's picks are kept for the captures only where a capture will ask: a world with a ReflectionProbe or a RealtimeGI.
    const bool lodRemember = lodMainJob && lodsOn && (world.any<ReflectionProbe>() || world.any<RealtimeGI>());
    const LodView lodView{fr.cam.perspective, fr.cam.fov, fr.cam.halfH};
    const auto lod_pick = [&](LodKind kind, std::uint64_t bits, int target, float crossFade, int farTarget) {
        if (lodFollow) {
            LodPick p;
            p.level = target;
            if (const LodPick* m = lodFades.main_pick(bits, kind))
                p.level = m->level;  // settled: a capture never fades
            return p;
        }
        const LodPick p = lodFades.step(lodCam, bits, kind, target, crossFade, lodDt, farTarget);
        if (lodRemember && !lodFades.main_set()) lodFades.remember(bits, kind, p);
        return p;
    };
    std::vector<LodPick>
        groupPick;  // per LodGroup of the scene: the child this camera shows (level -1 = a group that draws nothing)
    if (lodsOn) {
        const auto& groups = renderScene.lod_groups();
        groupPick.resize(groups.size());
        for (std::size_t g = 0; g < groups.size(); ++g) {
            const SceneLodGroup& sg = groups[g];
            groupPick[g].level = -1;
            if (sg.children <= 0 || !(sg.radius > 0.0f)) continue;
            float distance = length(sg.origin - fr.cam.position);
            if (qualityOn)
                distance *= std::max(quality.lodDistanceScale, 1.0f);  // the graphics preset: levels switch sooner
            const float value =
                sg.group->mode == LodMode::ScreenSize ? lod_screen_size(2.0f * sg.radius, distance, lodView) : distance;
            // Past hlodThreshold the group is its proxy mesh (M75 P1d): one more level, past every child.
            const auto level_at = [&](float v) {
                return sg.proxy && lod_hlod_reached(*sg.group, v) ? kHlodLevel
                                                                  : lod_group_level(*sg.group, sg.children, v);
            };
            const bool screenMode = sg.group->mode == LodMode::ScreenSize;
            const int farLevel =
                level_at(screenMode ? value * (1.0f - kLodHysteresis) : value * (1.0f + kLodHysteresis));
            groupPick[g] = lod_pick(LodKind::Group, sg.entity.bits(), level_at(value), sg.group->crossFade, farLevel);
        }
    }
    std::vector<char> lodDropped;  // an item whose LodGroup child is not shown
    std::vector<std::pair<MeshItem, char>>
        lodOutgoing;  // the level fading out of an entity in a cross-fade, and whether it is blended
    std::vector<const SceneMesh*> lodOutgoingMesh;
    for (const auto& [i, sm] : special) {
        MeshItem& mi = meshes[i];
        const MeshRenderer& mr = *mi.mr;
        if (sm->liveTextures) {  // "target:<name>": the image depends on the job (a camera's own target is the checker)
            mi.tex = mr.texture.empty() ? nullptr : assets->texture(mr.texture);
            mi.normalTex = mr.normalMap.empty() ? nullptr : assets->texture(mr.normalMap);
        }
        // The levels switch at once (no dither) where the draw has no program with it: a full-shader material, a custom material
        // that is not alphaMode "clip" (its programs have no discard) and a mesh with subsurface scattering (its extra pass).
        // The engine's own program fades through its mesh_lod variant, a clip material through the discard it has.
        const bool customMat = mi.material && mi.material->ok;
        const bool canFade =
            customMat ? !mi.material->full && mi.material->alphaMode == "clip" : !(subsurface_of(mr)[0] > 0.0f);
        float groupFade = 0.0f;
        if (sm->hlodGroup !=
            0) {  // the proxy of a group: drawn only at the group's proxy level (or while it fades out)
            if (!hlod_proxy_shown(groupPick[sm->hlodGroup - 1], canFade, groupFade)) {
                if (lodDropped.empty()) lodDropped.assign(meshes.size(), 0);
                lodDropped[i] = 1;
                continue;
            }
            mi.lodFade = groupFade;
        }
        mi.lodChild = sm->chainCount != 0;
        if (sm->chainCount != 0 && lodsOn) {
            const std::vector<std::uint32_t>& chains = renderScene.lod_chains();
            bool drop = false;
            for (std::uint32_t k = 0; k < sm->chainCount; ++k) {
                const std::uint32_t entry = chains[sm->chainFirst + k];
                const LodPick& r = groupPick[entry >> 4];
                const int child = int(entry & 15u);
                if (r.level < 0) continue;
                if (child == r.level) {
                    if (r.fading() && canFade && groupFade == 0.0f) groupFade = r.amount;
                } else if (r.fading() && child == r.from && canFade) {
                    if (groupFade == 0.0f) groupFade = -r.amount;
                } else {
                    drop = true;
                }
            }
            if (drop) {
                if (lodDropped.empty()) lodDropped.assign(meshes.size(), 0);
                lodDropped[i] = 1;
                continue;
            }
            mi.lodFade = groupFade;
        }
        if (!sm->hasLods) continue;
        float screenSize = 0.0f;
        // A volume's chunks all pick the level of the whole volume: by the distance to its box, so a camera inside it sees the fine one.
        const float lodBase =
            sm->voxelDist ? voxel_box_distance(mi.model, sm->voxelMin, sm->voxelMax, fr.cam.position) : mi.dist;
        const float lodDist = qualityOn ? lodBase * std::max(quality.lodDistanceScale, 1.0f) : lodBase;
        if (mr.lodMode ==
            LodMode::ScreenSize) {  // the box of the nearest level, so the size does not change with the level
            const float scale = std::max({length(Vec3{mi.model.at(0, 0), mi.model.at(0, 1), mi.model.at(0, 2)}),
                                          length(Vec3{mi.model.at(1, 0), mi.model.at(1, 1), mi.model.at(1, 2)}),
                                          length(Vec3{mi.model.at(2, 0), mi.model.at(2, 1), mi.model.at(2, 2)})});
            screenSize = lod_screen_size(length(sm->bmax - sm->bmin) * scale, lodDist, lodView);
        }
        // The impostor (M75-P1c) is one more level, past the last one: the sentinel level of LodFades, so its cross-fade with the last level is the
        // ordinary one. An atlas that cannot be used (a warning was given) leaves the last level drawn.
        const bool hasImpostor = terrain_on() && !mr.impostor.empty() && mr.impostorDistance > 0.0f;
        const int lastLevel = hasImpostor ? lod_level_of(mr, 3.0e38f, 0.0f) : 0;
        ImpostorUse impostorUse;
        bool impostorReady = false;
        const auto level_at = [&](float dist, float scr) {
            if (hasImpostor && impostor_active(mr, dist, scr)) {
                if (!impostorReady)
                    impostorReady = impostors.resolve(gpu.device(), *assets, frameSerial, mr, mi.entity, impostorUse);
                return impostorReady ? kImpostorLevel : lastLevel;
            }
            return lod_level_of(mr, dist, scr);
        };
        const int target = level_at(lodDist, screenSize);
        // The hysteresis: the pick again with the metric pushed farther (the distance up, the screen size down).
        const int farTarget = level_at(lodDist * (1.0f + kLodHysteresis), screenSize * (1.0f - kLodHysteresis));
        const LodPick pick = lod_pick(LodKind::Mesh, mi.entity.bits(), target,
                                      canFade && groupFade == 0.0f ? mr.lodCrossFade : 0.0f, farTarget);
        // Puts the level `level` of the entity into `item` (the nearest level is what the scene gathered).
        const auto set_level = [&](MeshItem& item, int level) {
            const std::string& name = lod_level_mesh(mr, level);
            if (name == mr.mesh) return false;
            item.mesh = assets->mesh(name);
            item.lm = {};  // another mesh: the entity was baked for the one the manifest names
            mesh_cull_bounds(*item.mesh, world.get<Animator>(item.entity), item.bmin, item.bmax, item.anim, item.morphW,
                             &item.morph);
            item.skinLayout =
                skin_layout_key(item.anim);  // anim may have just been cleared: keep the cached key in step
            return true;
        };
        // Puts the level `level` (or the impostor's card, kImpostorLevel) into `item` and says whether the result is blended.
        const ImpostorCamera impostorCam{fr.cam.position, fr.cam.right, fr.cam.up, fr.linear};
        const auto place = [&](MeshItem& item, int level, char& isBlended) {
            if (level == kImpostorLevel) {
                if (!impostorReady)
                    impostorReady = impostors.resolve(gpu.device(), *assets, frameSerial, mr, item.entity, impostorUse);
                if (impostorReady) {
                    impostors.make_item(item, ctx.impostorDraws, impostorUse, impostorCam,
                                        impostor_playback(world, item.entity, *impostorUse.atlas, fr.time));
                    isBlended = 0;  // a card is alpha-cut, never blended
                    return;
                }
                level = lastLevel;
            }
            if (set_level(item, level)) isBlended = mesh_is_blended(mr, *item.mesh, item.material) ? 1 : 0;
        };
        if (pick.fading()) {
            MeshItem out = mi;
            char outBlended = sm->blended ? 1 : 0;
            out.lodFade = -pick.amount;
            mi.lodFade = pick.amount;
            place(out, pick.from, outBlended);
            lodOutgoing.emplace_back(std::move(out), outBlended);
            lodOutgoingMesh.push_back(sm);
        }
        place(mi, pick.level, meshBlended[i]);
    }
    if (lodMainJob && lodsOn) lodFades.set_main();
    for (std::size_t k = 0; k < lodOutgoing.size(); ++k) {  // after the loop: it holds references into `meshes`
        special.emplace_back(meshes.size(), lodOutgoingMesh[k]);
        meshes.push_back(std::move(lodOutgoing[k].first));
        meshBlended.push_back(lodOutgoing[k].second);
    }
    for (const auto& entry : special) {  // what the camera changed is ranked again; a value the table lacks: comparator
        MeshItem& mi = meshes[entry.first];
        if (mi.impostor) continue;  // a card keeps its own key (kImpostorSortKey)
        mi.keyed = mi.keyed && renderScene.sort_table().key_of(fields_of(mi), mi.sortKey);
    }
    if (!lodDropped.empty()) {  // the children of a LodGroup this camera does not show
        lodDropped.resize(meshes.size(), 0);
        std::size_t kept = 0;
        for (std::size_t i = 0; i < meshes.size(); ++i) {
            if (lodDropped[i]) continue;
            if (kept != i) {
                meshes[kept] = std::move(meshes[i]);
                meshBlended[kept] = meshBlended[i];
            }
            ++kept;
        }
        meshes.resize(kept);
        meshBlended.resize(kept);
    }
    // The Terrains: one MeshItem per node of the quadtree the camera selects (renderer_terrain.h), opaque, ahead of the frustum job
    // like every other item.
    if (terrain_on()) {
        TerrainRenderer::View tv;
        tv.world = &world;
        tv.scopeRoot = fr.scopeRoot;
        if (masked) tv.drawn = [&](Entity e) { return fr.mask.draws(world, e); };
        tv.assets = assets.get();
        tv.viewProj = fr.cam.viewProj;
        tv.z01 = z01;
        tv.camera = fr.cam.position;
        tv.linear = fr.linear;
        tv.serial = frameSerial;
        if (qualityOn) tv.lodQuality = quality.terrainLodQuality;
        tv.gpu = &gpu;
        tv.albedoFormat = gpu.texture_format(gpu::PixelFormat::Rgba8);
        const std::size_t ownMeshes = meshes.size();
        terrains.gather(tv, ctx.terrainDraws, meshes);
        meshBlended.resize(meshes.size(), 0);
        // The ground textures (M128.3): a capture for a probe or the GI keeps the layers and draws everything.
        if (lighting3d_on() && !fr.noProbes && !fr.giCapture) {
            GroundGather gg;
            gg.textures = &grounds;
            gg.gpu = &gpu;
            gg.world = &world;
            gg.scopeRoot = fr.scopeRoot;
            gg.drawn = tv.drawn;
            if (masked)
                for (const auto* tags : {&fr.mask.show(), &fr.mask.hide()}) {
                    gg.cameraTags = gg.cameraTags * 1099511628211ull + tags->size() + 1;
                    for (const std::string& tag : *tags)
                        gg.cameraTags = gg.cameraTags * 1099511628211ull + std::hash<std::string>{}(tag);
                }
            gg.assets = assets.get();
            gg.view.viewProj = fr.cam.viewProj;
            gg.view.z01 = z01;
            gg.view.camera = fr.cam.position;
            gg.view.ortho = !fr.cam.perspective;
            gg.view.pixel = 2.0f / (std::max(std::fabs(fr.cam.proj.at(1, 1)), 1e-6f) * float(std::max(ctx.camPx.h, 1)));
            gg.linear = fr.linear;
            gg.serial = frameSerial;
            gg.complete = completeGrounds;
            ctx.ground = gather_ground(gg, ctx.terrainDraws, meshes, meshBlended, ownMeshes, ctx.composedDecals);
            if (ctx.ground) {
                const GroundStats gs = grounds.stats();
                stats.groundPages = gs.residentPages;
                stats.groundPagesComposed = gs.composedFrame;
                stats.groundBytes = gs.bytes;
            }
        }
    }
    // The Water surfaces (plane, spline and mesh shapes; renderer_water.h): blended items, sorted far to near with the other blended meshes.
    if (mesh3d_on()) {
        WaterRenderer::View wv;
        wv.world = &world;
        wv.scopeRoot = fr.scopeRoot;
        if (masked) wv.drawn = [&](Entity e) { return fr.mask.draws(world, e); };
        wv.assets = assets.get();
        wv.camera = fr.cam.position;
        wv.linear = fr.linear;
        wv.serial = frameSerial;
        wv.device = &gpu.device();
        if (qualityOn) wv.detail = quality.waterDetail;
        if (oceanFft.available(gpu)) wv.fftSize = render::ocean_fft_size(qualityOn ? quality.waterDetail : 1.0f);
        // the cheap tiers draw no ripples (nor the water's depth look), and a GPU that cannot sample RGBA32F has no image to put them in
        const bool rippleFormat =
            !noPaletteSampling && gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba32F).sample;
        wv.ripples = (!qualityOn || quality.waterDepth) && rippleFormat;
        if (!rippleFormat && !noPaletteSampling && !warnedRippleFormat && (!qualityOn || quality.waterDepth)) {
            // say it once, and only when a Water of the scene asks for ripples: this GPU cannot sample RGBA32F, the image the field is uploaded as
            bool asked = false;
            world.each<Water>([&](Entity, Water& w) { asked = asked || w.ripples; });
            if (asked) {
                warnedRippleFormat = true;
                FA_WARN("render", "This GPU cannot sample RGBA32F textures: the ripples of the 3D water "
                                  "(Water.ripples) are not drawn. "
                                  "Hint: nothing to fix in the scene; set Water.ripples false to stop the engine from "
                                  "asking for them.");
            }
        }
        wv.viewProj = fr.cam.viewProj;
        wv.z01 = z01;
        wv.hasFrustum = true;
        {
            // The ocean reaches the far plane: the distance to its farthest corner, found by unprojecting the corners of the far face,
            // and its view depth (along the camera's axis: where the far plane clips), which the shader's haze is measured in, so the
            // water is gone where the plane cuts it whatever the height of the camera (the distance of the corner is larger than that
            // of the middle of the far face).
            float farDistance = 0.0f, farDepth = 0.0f;
            for (const Vec2 c : {Vec2{-1, -1}, Vec2{1, -1}, Vec2{-1, 1}, Vec2{1, 1}}) {
                const Vec4 f = fr.cam.queryInvViewProj * Vec4{c.x, c.y, 1, 1};
                if (std::fabs(f.w) > 1e-12f) {
                    const Vec3 corner = Vec3{f.x / f.w, f.y / f.w, f.z / f.w} - fr.cam.position;
                    farDistance = std::max(farDistance, length(corner));
                    farDepth = std::max(farDepth, dot(fr.cam.forward, corner));
                }
            }
            if (farDistance > 1.0f) wv.farDistance = farDistance;
            if (farDepth > 1.0f) wv.farDepth = farDepth;
            wv.forward = fr.cam.forward;
        }
        const std::size_t waterFrom = meshes.size();
        waters.gather(wv, ctx.waterDraws, meshes);
        meshBlended.resize(meshes.size(), 1);  // every item the call appended is blended
        // The reflection probes of a surface (W2b): one pick per Water, at the point of its surface under the camera (the camera's x and z at the
        // level of the water; where the surface does not reach under the camera, the nearest point of the nearest item), a pure function of the
        // scene and the camera, so its chunks or nodes stay one batch. The point moves with the camera, not from node to node of the ocean (the
        // probe jumped whenever the nearest node's centre changed). The scene's own meshes pick theirs in RenderScene::build.
        if (!probeVolumes.empty() && !fr.noProbes) {
            std::unordered_map<const WaterDraw*, std::pair<float, Vec3>> nearest;
            for (std::size_t i = waterFrom; i < meshes.size(); ++i) {
                const MeshItem& mi = meshes[i];
                if (!mi.water) continue;
                Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};  // the item's box in the world
                for (int c = 0; c < 8; ++c) {
                    const Vec3 p =
                        mi.model.transform_point({(c & 1) ? mi.bmax.x : mi.bmin.x, (c & 2) ? mi.bmax.y : mi.bmin.y,
                                                  (c & 4) ? mi.bmax.z : mi.bmin.z});
                    lo = {std::min(lo.x, p.x), std::min(lo.y, p.y), std::min(lo.z, p.z)};
                    hi = {std::max(hi.x, p.x), std::max(hi.y, p.y), std::max(hi.z, p.z)};
                }
                const Vec3 at{std::clamp(fr.cam.position.x, lo.x, hi.x), 0.5f * (lo.y + hi.y),
                              std::clamp(fr.cam.position.z, lo.z, hi.z)};
                const float dx = at.x - fr.cam.position.x, dz = at.z - fr.cam.position.z;
                const float d = dx * dx + dz * dz;  // along the surface: how far it is from under the camera
                auto [it, fresh] = nearest.try_emplace(mi.water, d, at);
                if (!fresh && d < it->second.first) it->second = {d, at};
            }
            for (std::size_t i = waterFrom; i < meshes.size(); ++i) {
                MeshItem& mi = meshes[i];
                const auto it = mi.water ? nearest.find(mi.water) : nearest.end();
                if (it == nearest.end()) continue;
                mi.refl = pick_probes(probeVolumes, it->second.second);
                if (mi.refl.any()) {
                    std::uint64_t k = std::uint64_t(mi.refl.key()) * 0x9e3779b97f4a7c15ull;
                    k ^= k >> 31;
                    mi.probeKey = (mi.probeKey ^ k) * 0xff51afd7ed558ccdull + mi.refl.key();
                    if (mi.probeKey == 0) mi.probeKey = 1;
                }
            }
        }
    }
    const rjobs::Split meshSplit = rjobs::split(meshes.size(), kMeshGrain, kParallelMeshes);
    rjobs::run("render.mesh_frustum", meshSplit, [&](const jobs::Chunk& c) {
        for (std::size_t i = c.begin; i < c.end; ++i) {
            MeshItem& mi = meshes[i];
            mi.visible = mi.noCull || box_in_frustum(fr.cam.viewProj, z01, mi.bmin, mi.bmax, mi.model);
        }
    });
    // The surfaces of the player's room (RealSurface.onlyInPassthrough) are there only over the real world, which only the
    // eyes see: another camera of the same frame draws none.
    if (world.any<RealSurface>() && !(ctx.plan.eye >= 0 && see_through() && stereoView->seeThrough.background))
        for (MeshItem& mi : meshes) {
            if (!mi.visible || mi.entity.is_null()) continue;
            const RealSurface* surface = std::as_const(world).get<RealSurface>(mi.entity);
            if (surface && surface->onlyInPassthrough) mi.visible = false;
        }
    // Occlusion culling (M75.2): with no enabled Occluder in the world this is the one branch; a reflection probe's or a GI capture's pictures
    // are not culled (they show the scene from a point the Occluders were not placed for).
    // Areas and portals (M75.2) come first (a mesh in a room the portals do not show needs no depth test); the same single branch.
    if (terrain_on() && !fr.noProbes && !fr.giCapture && fr.cam.areaCulling && world.any<OcclusionArea>())
        portal_cull_meshes(world, fr, meshes);
    // The GPU culling of the depth pyramid (M75.2b, SceneSettings.occlusionMode) is exclusive: a camera that uses it is not culled by the Occluders.
    const bool cullable = terrain_on() && !fr.noProbes && !fr.giCapture;
    // A view job (a capture, a CameraView, a render target) never uses it: its pyramid could never be ready inside the capture
    // (hiz_submit runs when a frame begins), so the Occluders cull it and no reduce pass or buffer is made for it.
    if (cullable && hizOn && !ctx.plan.gi && !ctx.plan.view) ctx.hiz = hiz_cull(world, fr, meshes);
    const bool occluded =
        cullable && !ctx.hiz && ctx.plan.eye < 0 && world.any<Occluder>() && occlude_meshes(world, fr, z01, meshes);
    // The Foliage instances (renderer_foliage.h): after the culling, because the foliage culls its own chunks (with the buffer the
    // Occluders just filled) and its items are made visible or not by it.
    if (terrain_on() && (world.any<Foliage>() || foliage.size() != 0)) {
        FoliageRenderer::View fv;
        fv.world = &world;
        fv.scopeRoot = fr.scopeRoot;
        if (masked) fv.drawn = [&](Entity e) { return fr.mask.draws(world, e); };
        fv.assets = assets.get();
        fv.viewProj = fr.cam.viewProj;
        fv.z01 = z01;
        fv.camera = fr.cam.position;
        fv.time = fr.time;
        fv.serial = frameSerial;
        fv.occlusion = occluded ? &occlusion : nullptr;
        if (qualityOn) {
            fv.density = quality.foliageDensity;
            fv.distance = quality.foliageDistance;
            fv.vegetation = quality.vegetationQuality;
        }
        if (terrain_on()) fv.reliefGrounds = &terrains.relief_grounds();
        fv.impostors = &impostors;  // Foliage.impostorDistance: the cards of the instances far away
        fv.device = &gpu.device();
        fv.impostorDraws = &ctx.impostorDraws;
        fv.impostorCamera = ImpostorCamera{fr.cam.position, fr.cam.right, fr.cam.up, fr.linear};
        // Records of the GPU scene, where it draws this camera: no capture (its lists are shared), no rays (they would not reach the
        // plants), and a device whose indirect draws can start at any row (the fade steps).
        if (render::GpuScene* records = renderScene.gpu_scene(); records && fr.wantWorld && !fr.lodFollowMain &&
                                                                 !assets->accel_input() && !soft_traces(world) &&
                                                                 gpu.device().features().drawIndirectFirstInstance) {
            fv.records = records;
            fv.plants = &ctx.plants;
        }
        const FoliageRenderer::Counts fc = foliage.gather(fv, meshes, meshBlended);
        stats.foliageInstancesCulled += fc.culled;
        ctx.plantsKept = fc.records;
    }
    // The layers of the Shells components (renderer_shells.h): copies of the entities' items, after the culling that decided what is visible.
    if (world.any<Shells>() || shells.size() != 0) {
        ShellsRenderer::View sv;
        sv.world = &world;
        sv.device = &gpu.device();
        sv.viewProj = fr.cam.viewProj;
        sv.z01 = z01;
        sv.linear = fr.linear;
        sv.time = double(fr.time);
        sv.serial = frameSerial;
        if (qualityOn) {  // the graphics preset: the share of the layers and what the wind does to them (Off = no layers)
            sv.layerScale = quality.shellLayers;
            sv.vegetation = quality.vegetationQuality;
        }
        shells.gather(sv, meshes, meshBlended);
    }
    // The agents of the Crowd components (renderer_crowd.h): items that need no entity, after the culling (they cull themselves). The model of
    // each Crowd is the item of its entity's MeshRenderer, which leaves the frame. Counted once per frame, by the main camera's job.
    crowdLast = {};
    if (world.any<Crowd>() || !bakedBindings.empty()) {
        CrowdRenderer::View cv;
        cv.world = &world;
        cv.assets = assets.get();
        cv.device = &gpu.device();
        cv.impostors = &impostors;
        cv.impostorDraws = &ctx.impostorDraws;
        cv.frames = &bakedFrames;
        cv.camera = fr.cam.position;
        cv.right = fr.cam.right;
        cv.up = fr.cam.up;
        cv.viewProj = fr.cam.viewProj;
        cv.z01 = z01;
        cv.linear = fr.linear;
        cv.dt = fr.dt;
        cv.serial = frameSerial;
        if (qualityOn) {
            cv.maxAgents = quality.maxCrowdAgents;
            cv.bakeTexels = std::uint64_t(std::max(quality.bakedAnimationTexels, 0));
        }
        cv.injected = &bakedBindings;
        cv.injectedRecords = &bakedRecords;
        crowdLast = crowdRenderer.gather(cv, meshes, meshBlended);
        if (lodMainJob) {
            stats.crowdFull += crowdLast.full;
            stats.crowdBaked += crowdLast.baked;
            stats.crowdImpostors += crowdLast.impostors;
            stats.crowdDropped += crowdLast.dropped;
        }
    } else if (crowdRenderer.live_proxies() != 0 || crowdRenderer.models() != 0) {
        crowdRenderer.clear();
    }
    // The vehicles' skid marks (ground_fx.h): blended strips that are no entity's component and cast no shadow.
    if (mesh3d_on())
        for (const auto& mark : world.ground_fx().marks) {
            const Entity owner = mark->owner;
            if (mark->mesh.empty() || !world.alive(owner) || !entity_active_in_scope(world, fr.scopeRoot, owner) ||
                (masked && !fr.mask.draws(world, owner)))
                continue;
            MeshAsset* a = assets->mesh(mark->mesh);
            if (!a) continue;
            static const MeshRenderer kMarkRenderer = [] {
                MeshRenderer mr;
                mr.castShadows = false;
                return mr;
            }();
            MeshItem item;
            item.mesh = a;
            item.model = Mat4::translate(mark->origin);
            item.mr = &kMarkRenderer;
            item.bmin = a->bmin;
            item.bmax = a->bmax;
            item.dist = length(mark->origin + (a->bmin + a->bmax) * 0.5f - fr.cam.position);
            meshes.push_back(std::move(item));
            meshBlended.push_back(1);
        }
    // The tracks of tracked vehicles (ground_fx.h): a band, or a link mesh drawn once per link (they batch).
    if (mesh3d_on())
        for (const auto& belt : world.ground_fx().belts) {
            const Entity owner = belt->owner;
            if (!world.alive(owner) || !entity_active_in_scope(world, fr.scopeRoot, owner) ||
                (masked && !fr.mask.draws(world, owner)))
                continue;
            const bool band = !belt->mesh.empty();
            MeshAsset* a = assets->mesh(band ? belt->mesh : belt->linkMesh);
            if (!a) continue;
            const Mat4 at = world.drawn_matrix(owner);
            const std::size_t count = band ? 1 : belt->links.size();
            for (std::size_t i = 0; i < count; ++i) {
                const Mat4 link = band ? Mat4{} : belt->links[i];
                MeshItem item;
                item.mesh = a;
                item.model = at * link;
                item.hasPrevModel = true;
                item.prevModel = belt->before * link;
                item.mr = &belt->look;
                item.bmin = a->bmin;
                item.bmax = a->bmax;
                item.dist = length(item.model.translation() - fr.cam.position);
                meshes.push_back(std::move(item));
                meshBlended.push_back(0);
            }
        }
    split_by_material(meshes, meshBlended);
    for (std::size_t i = 0; i < meshes.size(); ++i)
        (meshBlended[i] ? blended : opaque).push_back(std::move(meshes[i]));  // the last use
    // Far to near; a NaN distance (a NaN transform) counts as the farthest (order_float), so the order stays total.
    const auto farther = [](const MeshItem& a, const MeshItem& b) {
        return rjobs::order_float(a.dist) > rjobs::order_float(b.dist);
    };
    rjobs::stable_sort("render.sort_blended", blended, farther, kParallelMeshes * 4, kMeshGrain * 4);
    // The ray tracing scene (rt_scene.h): the main camera's items, every one of them (the ones outside the view too: a ray may hit them).
    if (raytracing_on() && lodMainJob && rtScene.active() && !rtScene.collected()) {
        rtScene.set_surface_look(ctx.retroScene);
        RtCustomFrame frame;
        frame.time = fr.time;
        for (int c = 0; c < 4; ++c) {
            frame.weather[c] = fr.weather[c];
            frame.weather2[c] = fr.weather2[c];
        }
        frame.linear = fr.linear;
        rtCustom.set_frame(frame);
        // The path tracer is the reference: it traces the whole mesh.
        rtScene.set_ray_detail(rayProxyShare, ptSettings.enabled, assets->import_limits());
        rtScene.collect(opaque, blended, fr.cam.position, fr.linear, rayRecords);
        rtScene.mark_glass(opaque, blended);
        stats.rtCustomMaterials = rtScene.custom_passes();
        stats.rtCustomMaterialsDropped = rtScene.planCustom ? rtCustom.dropped() : 0;
        stats.rtCustomMaterialsFailed = rtScene.planCustom ? rtCustom.failed() : 0;
        collect_light_grid(world, fr, opaque, blended);
        ctx.rtCollected = true;
    }
}

void Renderer::Impl::split_by_material(std::vector<MeshItem>& meshes, std::vector<char>& meshBlended) {
    const std::size_t count = meshes.size();
    for (std::size_t i = 0; i < count; ++i) {
        MeshItem& item = meshes[i];
        if (!item.mr || !item.mr->materials.is_object() || item.mr->materials.empty()) continue;
        // render_scene gave the baked probes to the whole mesh: a surface whose shader does not read them draws without.
        const auto reads_probes = [](const MaterialAsset* m) {
            return !m || (m->ok && !m->full && m->buffers.empty());
        };
        const ProbeLight* probe = item.probe;
        if (!reads_probes(item.material)) item.probe = nullptr;
        // Items that are not the MeshRenderer's own surface keep the material they were made with, and one drawn from
        // compute buffers is a batch of the whole mesh.
        if (item.shell || item.foliage || item.terrain || item.water || item.impostor || !item.mesh) continue;
        if (item.material && item.material->ok && !item.material->buffers.empty()) continue;
        const MeshRenderer& mr = *item.mr;
        std::size_t used = 0;
        for (std::size_t p = 0; p < item.mesh->parts.size(); ++p) {
            const std::string* path = &part_material_path(mr, item.mesh->parts[p]);
            std::size_t g = 0;
            while (g < used && *materialGroups[g].first != *path) ++g;
            if (g == used) {
                if (used == materialGroups.size()) materialGroups.emplace_back();
                materialGroups[used].first = path;
                materialGroups[used].second.clear();
                ++used;
            }
            materialGroups[g].second.push_back(int(p));
        }
        if (used == 0 || (used == 1 && *materialGroups[0].first == mr.material)) continue;

        const MeshItem base = item;  // a copy: the pushes below move `meshes`
        for (std::size_t g = 0; g < used; ++g) {
            const std::string& path = *materialGroups[g].first;
            MaterialAsset* material = path.empty() ? nullptr : assets->material(path);
            if (material && material->ok && (material->kind != MaterialKind::Mesh || !material->buffers.empty())) {
                if (material->warned.insert("\x01part").second)
                    FA_WARN("render",
                            "MeshRenderer.materials: '{}' is not a mesh material without buffers, so those parts are "
                            "drawn with the engine's own shader",
                            path);
                material = nullptr;
            }
            MeshItem part = base;
            if (used > 1) part.mesh = assets->mesh_subset(*base.mesh, materialGroups[g].second);
            part.material = material;
            part.lm = {};  // the lightmap's parts follow the whole mesh
            part.probe = reads_probes(material) ? probe : nullptr;
            part.keyed = part.keyed && renderScene.sort_table().key_of(fields_of(part), part.sortKey);
            const char blend = mesh_is_blended(mr, *part.mesh, material) ? 1 : 0;
            if (g == 0) {
                meshes[i] = std::move(part);
                meshBlended[i] = blend;
            } else {
                meshes.push_back(std::move(part));
                meshBlended.push_back(blend);
            }
        }
    }
}

// ---- lights and studio rig ----
// Reads: world (Light), fr.cam (position, studio rig), ctx.opaque and plan.view (the no-light
// warning is not given for a view). Writes: ctx.lights (sorted,
// capped), ctx.shadowLight, ctx.lightDirForShadow, ctx.haveShadowCaster, stats.lights / lightsDropped, warnedNoLight.
void Renderer::Impl::collect_lights(DrawContext& ctx) {
    World& world = ctx.world;
    Frame& fr = ctx.fr;
    const JobPlan& plan = ctx.plan;
    auto& opaque = ctx.opaque;
    auto& lights = ctx.lights;
    auto& shadowLight = ctx.shadowLight;
    auto& lightDirForShadow = ctx.lightDirForShadow;
    int culledLocal = 0;
    // The lights that use the light atlas (M73.1b): an area light (the LTC tables), a cookie, an IES profile. Their data texels are
    // filled once the atlas has been made (below), when the rects of the tiles are known.
    struct PendingAtlas {
        std::size_t index;
        std::string cookie, ies;
        bool area;
        bool cube = false;  // the cookie is a point light's (six faces)
    };
    std::vector<PendingAtlas> pendingAtlas;
    std::vector<LightFunctionUse> functions;  // the lights with a Light.function (M127.3)
    if (fr.wantWorld && !fr.cam.studio)
        world.each<Light>([&](Entity e, Light& l) {
            if (!entity_active(world, e)) return;
            Mat4 m = world.world_matrix(e);
            LightData ld;
            ld.id = e.bits();
            const Color lc = to_scene(l.color, fr.linear);  // picked as sRGB; the light adds up in linear light
            Vec3 col{lc.r * l.intensity, lc.g * l.intensity, lc.b * l.intensity};
            const float brightness = std::max({col.x, col.y, col.z});
            // Light.function takes the place of the cookie; without a usable material the light keeps its cookie.
            MaterialAsset* function = nullptr;
            if (!l.function.empty()) {
                if (l.type != LightType::Area) {
                    function = light_function_material(fs::normalize(l.function));
                    if (function && !l.cookie.empty() && !warnedFunctionCookie) {
                        warnedFunctionCookie = true;
                        FA_WARN(
                            "render",
                            "a light has both Light.cookie ('{}') and Light.function ('{}'): the function takes the "
                            "cookie's place. Hint: give the picture to the function as a texture param, or clear "
                            "one of the two.",
                            l.cookie, l.function);
                    }
                } else if (!warnedAreaFunction) {
                    warnedAreaFunction = true;
                    FA_WARN("render",
                            "Light.function is set on an area light ('{}'): a function shapes spot, directional and "
                            "point lights, not area lights, so it is ignored. Hint: clear it or change Light.type.",
                            l.function);
                }
            }
            if (l.type == LightType::Directional) {
                Vec3 d = normalize(m.transform_dir(kForward));
                ld.pos = Vec4{-d, 0.0f};
                ld.color = Vec4{col, 0.0f};
                ld.dir = Vec4{d, 1.0f};
                ld.rank = 1;
                ld.score = brightness;
                if (shadowLight < 0 && l.castShadows) {
                    lightDirForShadow = d;
                    shadowLight = 0;
                    ld.rank = 0;
                    // A preset without soft shadows draws a PCSS sun with the plain PCF filter (the limit of the local lights too).
                    const ShadowFilter sunFilter =
                        (qualityOn && !quality.softShadows && l.shadowFilter == ShadowFilter::Pcss) ? ShadowFilter::Pcf
                                                                                                    : l.shadowFilter;
                    ctx.sun = {l.shadowResolution, l.shadowBias,     l.shadowNormalBias,
                               l.shadowSoftness,   l.shadowDistance, sunFilter};
                }
                if (!l.ies.empty() && !warnedDirectionalIes) {
                    warnedDirectionalIes = true;
                    FA_WARN("render",
                            "Light.ies is set on a directional light ('{}'): an IES profile describes a lamp's "
                            "distribution "
                            "around a point, so it only shapes point and spot lights. Hint: clear Light.ies, or make "
                            "the light a "
                            "point or spot light.",
                            l.ies);
                }
                // A cookie tiled over the world (an orthographic projection along the light): Light.size is the size of one tile.
                if (!l.cookie.empty() || function) {
                    const Vec3 ax = normalize(m.transform_dir(Vec3{1, 0, 0})),
                               ay = normalize(m.transform_dir(Vec3{0, 1, 0}));
                    ld.ext[0] = Vec4{ax, 1.0f / std::max(l.size.x, 0.001f)};
                    ld.ext[1] = Vec4{ay, 1.0f / std::max(l.size.y, 0.001f)};
                    if (function)
                        functions.push_back(
                            {lights.size(), function, &l.functionParams, LightFunctionShape::Directional, 0.0f, -1});
                    else
                        pendingAtlas.push_back({lights.size(), fs::normalize(l.cookie), {}, false});
                }
            } else {
                Vec3 d = normalize(m.transform_dir(kForward));
                ld.pos = Vec4{m.translation(), l.range};
                ld.color = Vec4{col, l.type == LightType::Spot ? 2.0f : (l.type == LightType::Area ? 3.0f : 1.0f)};
                ld.dir = Vec4{d, std::cos(radians(l.spotAngle))};
                const Vec3 ax = normalize(m.transform_dir(Vec3{1, 0, 0})),
                           ay = normalize(m.transform_dir(Vec3{0, 1, 0}));
                PendingAtlas pend{lights.size(), {}, {}, l.type == LightType::Area};
                if (l.type == LightType::Area) {
                    // The emitter's two half sizes (rectangle: half width and height; disc: the radius twice; tube: half length and
                    // half thickness) and the radius of the sphere around it, which the range is measured from.
                    const float hx = std::max(l.size.x, 0.001f) * 0.5f, hy = std::max(l.size.y, 0.001f) * 0.5f;
                    const float h2 = l.shape == LightShape::Disc ? hx : hy;
                    ld.ext[0] = Vec4{ax, hx};
                    ld.ext[1] = Vec4{ay, h2};
                    ld.ext[2].w = float(int(l.shape));
                    ld.extent = l.shape == LightShape::Disc ? hx * 1.06f : std::sqrt(hx * hx + h2 * h2);
                    ld.ext[3].w = ld.extent;
                    if (!l.cookie.empty() && !warnedAreaCookie) {
                        warnedAreaCookie = true;
                        FA_WARN(
                            "render",
                            "Light.cookie is set on an area light ('{}'): a cookie shapes spot, directional and point "
                            "lights, not area lights, so it is ignored. Hint: clear it or change Light.type.",
                            l.cookie);
                    }
                    if (!l.ies.empty() && !warnedAreaIes) {
                        warnedAreaIes = true;
                        FA_WARN(
                            "render",
                            "Light.ies is set on an area light ('{}'): an IES profile shapes point and spot lights, "
                            "not area lights, so it is ignored. Hint: clear it or change Light.type.",
                            l.ies);
                    }
                } else {
                    if (function) {
                        const float c = std::clamp(ld.dir.w, -1.0f, 1.0f);
                        functions.push_back(
                            {lights.size(), function, &l.functionParams,
                             l.type == LightType::Point ? LightFunctionShape::Point : LightFunctionShape::Spot,
                             std::sqrt(1.0f - c * c) / std::max(c, 1e-3f), -1});
                    } else if (!l.cookie.empty()) {
                        // A spot's cookie is one perspective tile; a point light's is a cube of six face tiles baked from an
                        // equirectangular picture (light_atlas.h), picked by the same face selection as its shadow's cube.
                        pend.cookie = fs::normalize(l.cookie);
                        pend.cube = l.type == LightType::Point;
                    }
                    if (!l.ies.empty()) {
                        pend.ies = fs::normalize(l.ies);
                    }
                    ld.ext[0] = Vec4{ax, 0.0f};
                    ld.ext[1] = Vec4{ay, 0.0f};
                }
                if (pend.area || !pend.cookie.empty() || !pend.ies.empty()) pendingAtlas.push_back(std::move(pend));
                // The graphics preset (quality.localShadows): the point, spot and area lights cast no shadow when it is off.
                if (l.castShadows && !(qualityOn && !quality.localShadows && l.type != LightType::Directional)) {
                    ld.shadow.casts = true;
                    ld.shadow.resolution = qualityOn && l.shadowResolution > 0
                                               ? std::min(l.shadowResolution, quality.shadowTileSize)
                                               : l.shadowResolution;
                    ld.shadow.bias = l.shadowBias;
                    ld.shadow.normalBias = l.shadowNormalBias;
                    ld.shadow.softness = l.shadowSoftness;
                    ld.shadow.distance = l.shadowDistance > 0.0f ? l.shadowDistance : world.settings().shadowDistance;
                    ld.shadow.filter =
                        l.shadowFilter == ShadowFilter::Hard
                            ? 1
                            : (l.shadowFilter == ShadowFilter::Pcss && !(qualityOn && !quality.softShadows) ? 2 : 0);
                    ld.shadow.spotAngle = l.type == LightType::Spot ? l.spotAngle : 0.0f;
                    // An area light's PCSS light size: the emitter's mean full size (a rectangle's width and height, a disc's
                    // diameter, a tube's length and thickness); the penumbra then follows the emitter, scaled by shadowSoftness.
                    if (l.type == LightType::Area)
                        ld.shadow.emitter =
                            std::max(l.size.x, 0.001f) * 0.5f +
                            (l.shape == LightShape::Disc ? std::max(l.size.x, 0.001f) : std::max(l.size.y, 0.001f)) *
                                0.5f;
                }
                // Light.innerAngle: the cone at full strength (0 = the default fade of the outer quarter, light_data.glsl). The inner
                // cosine stays above the outer one, so the smoothstep has two different edges.
                if (l.type == LightType::Spot && l.innerAngle > 0.0f)
                    ld.cosInner = std::min(
                        std::max(std::cos(radians(std::min(l.innerAngle, l.spotAngle))), ld.dir.w + 1e-3f), 1.0f);
                // Relevance to the camera: bright and close first (the light's own range scales the fall-off).
                const float r2 = std::max(l.range * l.range, 1e-4f);
                ld.score = brightness * r2 / (r2 + length_sq(m.translation() - fr.cam.position));
                // A local light whose sphere is outside the view lights nothing that is drawn: it takes no place in the table (and no
                // part of the kMaxLights of the view).
                const float rg = std::max(l.range, 0.0f) + ld.extent;
                const Vec3 c = m.translation();
                if (rg > 0.0f && !box_in_frustum(fr.cam.viewProj, ctx.z01, Vec3{c.x - rg, c.y - rg, c.z - rg},
                                                 Vec3{c.x + rg, c.y + rg, c.z + rg}, Mat4::identity())) {
                    ++culledLocal;
                    if (!pendingAtlas.empty() && pendingAtlas.back().index == lights.size()) pendingAtlas.pop_back();
                    if (!functions.empty() && functions.back().light == lights.size()) functions.pop_back();
                    return;
                }
            }
            ld.baked = l.mode == LightMode::Baked;
            ld.looped = light_in_loop(l);
            ld.channels = int(l.lightChannels & 255);
            ld.volumetric = std::isfinite(l.volumetric) ? std::clamp(l.volumetric, 0.0f, 10.0f) : 0.0f;
            // Light.contactShadowLength counts only with the scene's master switch; plan_job drops it again when the frame has no prepass.
            if (world.settings().contactShadows && !(qualityOn && !quality.contactShadows) &&
                std::isfinite(l.contactShadowLength))
                ld.contactLength = std::clamp(l.contactShadowLength, 0.0f, 10.0f);
            lights.push_back(ld);
        });
    // The light atlas for the lights that use it: made (or made again) when a light asked for something it does not hold yet; each
    // light then gets the rects of its tiles. Without the atlas (a GPU that cannot filter RGBA16F) an area light shines like a point
    // light and a cookie or profile is not drawn.
    // (The tiles are asked for only now, so a light the frustum cull dropped does not make its cookie or profile bake.)
    for (const PendingAtlas& pa : pendingAtlas) {
        if (pa.area) lightAtlas.request_ltc();
        if (!pa.cookie.empty())
            lightAtlas.request(pa.cube ? LightAtlasKind::CookieCube : LightAtlasKind::Cookie, pa.cookie);
        if (!pa.ies.empty()) lightAtlas.request(LightAtlasKind::Ies, pa.ies);
    }
    request_light_functions(functions, fr.linear);
    // The cookies and profiles of the grid's lights, on screen or not: a ray hit is lit by them too. They take what the
    // lights on screen leave of the atlas.
    const bool gridTiles = ctx.rtCollected && !gridAtlas.empty();
    if (gridTiles)
        for (const GridAtlasUse& u : gridAtlas) {
            if (!u.cookie.empty())
                lightAtlas.request(u.cube ? LightAtlasKind::CookieCube : LightAtlasKind::Cookie, u.cookie, false);
            if (!u.ies.empty()) lightAtlas.request(LightAtlasKind::Ies, u.ies, false);
        }
    lightAtlas.end_requests();
    if (!pendingAtlas.empty() || !functions.empty() || gridTiles) {
        const bool atlasOk = lightAtlas.sync(
            gpu.device(),
            [limits = assets->import_limits()](const LightAtlasKey& k) { return load_light_atlas_source(k, limits); },
            [](const LightAtlasKey&, const std::string& message, const std::string& hint) {
                FA_WARN("render", "{}. Hint: {}", message, hint);
            });
        for (const PendingAtlas& pa : pendingAtlas) {
            LightData& ld = lights[pa.index];
            const LightAtlasRect* cr =
                atlasOk && !pa.cookie.empty()
                    ? lightAtlas.rect(pa.cube ? LightAtlasKind::CookieCube : LightAtlasKind::Cookie, pa.cookie)
                    : nullptr;
            const LightAtlasRect* ir =
                atlasOk && !pa.ies.empty() ? lightAtlas.rect(LightAtlasKind::Ies, pa.ies) : nullptr;
            if (pa.area && !atlasOk) {  // the point-light fallback
                ld.color.w = 1.0f;
                ld.extent = 0.0f;
                ld.shadow.emitter = 0.0f;  // a point light now: its shadow has no emitter size
                ld.ext[2] = ld.ext[3] = Vec4{};
                continue;
            }
            if (!pa.area && !cr && !ir) continue;
            ld.hasExt = true;
            if (cr) ld.ext[2] = Vec4{float(cr->x), float(cr->y), 1.0f, ld.ext[2].w};
            if (ir) ld.ext[3] = Vec4{float(ir->x), float(ir->y), 1.0f, ld.ext[3].w};
        }
        // A function's tile is read as a cookie. (Without a render target the atlas has no picture to read.)
        for (const LightFunctionUse& use : functions) {
            if (!atlasOk || use.slot < 0 || !lightAtlas.drawable()) continue;
            const LightAtlasRect* r = lightAtlas.rect(
                use.shape == LightFunctionShape::Point ? LightAtlasKind::FunctionCube : LightAtlasKind::Function,
                LightFunctionSlots::key(use.slot));
            if (!r) continue;
            LightData& ld = lights[use.light];
            ld.hasExt = true;
            ld.ext[2] = Vec4{float(r->x), float(r->y), 1.0f, ld.ext[2].w};
        }
        if (gridTiles && atlasOk)
            for (const GridAtlasUse& u : gridAtlas) {
                render::GridLight& g = lightGrid.input.lights[u.light];
                const auto origin = [](const LightAtlasRect& r) {
                    return std::uint32_t(r.x) | (std::uint32_t(r.y) << 16);
                };
                if (!u.cookie.empty())
                    if (const LightAtlasRect* cr =
                            lightAtlas.rect(u.cube ? LightAtlasKind::CookieCube : LightAtlasKind::Cookie, u.cookie)) {
                        g.cookie = origin(*cr);
                        g.flags |= render::kGridLightCookie;
                    }
                if (!u.ies.empty())
                    if (const LightAtlasRect* ir = lightAtlas.rect(LightAtlasKind::Ies, u.ies)) {
                        g.ies = origin(*ir);
                        g.flags |= render::kGridLightIes;
                    }
            }
        if (atlasOk) {
            ctx.lightAtlasView = lightAtlas.view();
            draw_light_functions(functions, plan.name + "/light-functions", float(world.time()), fr.linear);
        }
    }
    // Camera.lighting = studio: the rig of the camera takes the place of the scene's lights. Directions are relative to the camera
    // (right, up, forward), so an item looks the same wherever its stage is: a warm key from the upper left in front, a cool fill
    // from the right, a rim from behind and above.
    if (fr.wantWorld && fr.cam.studio) {
        auto directional = [&](float toRight, float toUp, float toCamera, Vec3 color, float intensity) {
            const Vec3 toward = normalize(fr.cam.right * toRight + fr.cam.up * toUp - fr.cam.forward * toCamera);
            LightData ld;
            ld.pos = Vec4{toward, 0.0f};
            const Color lc = to_scene(Color{color.x, color.y, color.z, 1.0f}, fr.linear);
            ld.color = Vec4{Vec3{lc.r, lc.g, lc.b} * (intensity * fr.cam.studioIntensity), 0.0f};
            ld.dir = Vec4{-toward, 1.0f};
            ld.rank = 1;
            ld.score = intensity;
            lights.push_back(ld);
        };
        directional(-0.55f, 0.65f, 0.55f, Vec3{1.0f, 0.96f, 0.9f}, 0.9f);  // key
        directional(0.8f, 0.1f, 0.45f, Vec3{0.7f, 0.8f, 1.0f}, 0.32f);     // fill
        directional(0.3f, 0.55f, -0.8f, Vec3{1.0f, 1.0f, 1.0f}, 0.5f);     // rim
    }
    const float room = room_light_weight(plan.eye);
    if (room > 0.0f) room_sun(lights, lightDirForShadow, room, fr.linear);
    // The shadow caster in slot 0, then the other directional lights, then point and spot lights by relevance; what the
    // shader's arrays cannot hold is left out.
    const int droppedNow = select_lights(lights, size_t(kMaxLights));
    ctx.lightChannelsInUse =
        std::any_of(lights.begin(), lights.end(), [](const LightData& l) { return (l.channels & 1) == 0; });
    stats.lightsDropped += droppedNow;
    if (droppedNow > 0 && !warnedLightsDropped) {
        warnedLightsDropped = true;
        FA_WARN("render",
                "{} lights were left out: a view lights at most {} lights at once, {} of them directional (the most "
                "relevant "
                "ones are kept). Hint: use fewer lights, or turn some Lights off; stats.lightsDropped counts them.",
                droppedNow, kMaxLights, kMaxDirectionalLights);
    }
    stats.lightsCulled += culledLocal;
    stats.lights += int(lights.size());
    // The physical sky (SceneSettings.skyModel): the sun is the light of slot 0 when it is a directional one. The sky is drawn with
    // the colour the author chose (physSunColor); when skyTintsSun is on, the light itself is what the air and the clouds let
    // through of it, relative to a noon sun. Never for a studio rig, never when a sky material draws the sky, never when this GPU
    // cannot make the sky's tables (the gradient is drawn then).
    {
        const SceneSettings& wss = world.settings();
        ctx.physSunOn = false;
        if (fr.wantWorld && !fr.cam.studio && !lights.empty() && lights[0].color.w == 0.0f && lights[0].pos.w == 0.0f) {
            LightData& sun = lights[0];
            ctx.physSunOn = true;
            ctx.physSunDir[0] = sun.pos.x;
            ctx.physSunDir[1] = sun.pos.y;
            ctx.physSunDir[2] = sun.pos.z;
            ctx.physSunColor[0] = sun.color.x;
            ctx.physSunColor[1] = sun.color.y;
            ctx.physSunColor[2] = sun.color.z;
            // A sun that is the room's light is not dimmed by a sky nobody sees.
            if (wss.skyModel == SkyModel::Physical && wss.skyTintsSun && wss.skyMaterial.empty() && room == 0.0f &&
                physSky.ready(gpu)) {  // the gradient is not tinted
                float f[3];
                sky_sun_light_factor(physical_sky_settings(wss), sun.pos.y, f);
                sun.color.x *= f[0];
                sun.color.y *= f[1];
                sun.color.z *= f[2];
            }
        }
    }
    // A sun that gives no light (below the horizon of the physical sky, or an intensity of 0) has no shadow to draw.
    ctx.haveShadowCaster = shadowLight >= 0 && !lights.empty() && lights[0].rank == 0 &&
                           std::max({lights[0].color.x, lights[0].color.y, lights[0].color.z}) > 0.0f;
    if ((!opaque.empty() || gpu_meshes()) && lights.empty() && culledLocal == 0 && !warnedNoLight && !plan.view) {
        warnedNoLight = true;
        FA_WARN("render", "the scene has MeshRenderer entities but no Light entity: meshes only receive ambient light "
                          "(SceneSettings.ambientLight). Add an entity with a Light component (type Directional) or "
                          "set MeshRenderer.unlit.");
    }
}

// ---- shadow bounds ----
// Reads: ctx.haveShadowCaster, ctx.lightDirForShadow, ctx.sun, ctx.lights (the shadow settings of the point and spot lights), ctx.opaque /
// ctx.blended (castShadows, mesh part boxes, matrices), the scene settings (cascades, split, blend, distance, atlas size), fr.cam, gpu
// (shadows_supported, depth range). Writes: ctx.doShadows, ctx.cascades, ctx.fits, ctx.splits, ctx.atlas, ctx.localPlan, ctx.localFits,
// ctx.viewProj, ctx.sunViews, ctx.shadowTgt; creates (or grows) the shadow atlas.
// The sun's shadow is cut into cascades (shadow_cascades.h): the camera's view between its near plane and the shadow distance is split
// into 1..4 slices, each fitted by a sphere and drawn into its own tile of the atlas. Everything depends on the camera only through its
// position, its forward axis and its frustum, and the maps move in whole texels, so a still shadow does not shimmer. The point and spot
// lights that cast shadows (Light.castShadows) share the same atlas through the budget of plan_local_shadows (local_shadows.h): one
// perspective tile for a spot, six for a point light, ranked by importance for the camera.
void Renderer::Impl::shadow_bounds(DrawContext& ctx) {
    const bool haveSun = ctx.haveShadowCaster;
    auto& opaque = ctx.opaque;
    auto& blended = ctx.blended;
    auto& doShadows = ctx.doShadows;
    ctx.cascades = 0;
    ctx.sunViews = 0;
    ctx.localPlan = render::LocalShadowPlan{};
    ctx.localInputs.clear();
    ctx.localFits.clear();
    ctx.viewProj.clear();
    ctx.shadowSample = Target{};
    ctx.vsm = false;
    ctx.vsmJob = nullptr;
    ctx.tint.casters.clear();
    bool anyLocal = false;
    for (const LightData& ld : ctx.lights) anyLocal = anyLocal || (ld.rank == 2 && ld.shadow.casts);
    if (!haveSun && !anyLocal) return;
    // M127.2: the particles that cast a shadow. They are in the maps of the coloured shadows alone, but their box counts for
    // the lights that take a map and for the fit of the sun's.
    if (tint_wanted(ctx)) render::gather_tint_particles(ctx.world, ctx.fr, ctx.tint.casters);
    if (!ctx.tint.casters.empty() && (!gpu.prepass_ready() || !shadowTint.ready(gpu.device())))
        ctx.tint.casters.clear();
    // The world box of each caster's parts as jobs, joined here in the order of the items.
    Vec3 bmin{1e30f, 1e30f, 1e30f}, bmax{-1e30f, -1e30f, -1e30f};
    bool any = false;
    // The box of the meshes that are not lit by a lightmap and receive shadows: the receivers a baked light still lights in real time.
    Vec3 dmin{1e30f, 1e30f, 1e30f}, dmax{-1e30f, -1e30f, -1e30f};
    for (auto* list : {&opaque, &blended}) {
        struct Box {
            Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
            Vec3 dlo{1e30f, 1e30f, 1e30f}, dhi{-1e30f, -1e30f, -1e30f};
            bool any = false, dynamic = false;
        };
        std::vector<Box> boxes(list->size());
        rjobs::run("render.shadow_bounds", rjobs::split(list->size(), kMeshGrain, kParallelMeshes),
                   [&](const jobs::Chunk& ch) {
                       for (std::size_t i = ch.begin; i < ch.end; ++i) {
                           const MeshItem& mi = (*list)[i];
                           const bool casts = mi.mr->castShadows;
                           // A receiver the light probes fully cover holds the baked lights in its probes: they do not light it in real time.
                           const bool dynamic =
                               mi.mr->receiveShadows && !mi.lm.mesh && !(mi.probe && mi.probe->coverage >= 1.0f);
                           if (!casts && !dynamic) continue;
                           Box& b = boxes[i];
                           for (auto& p : mi.mesh->parts) {
                               for (int c = 0; c < 8; ++c) {
                                   Vec3 corner{(c & 1) ? p.bmax.x : p.bmin.x, (c & 2) ? p.bmax.y : p.bmin.y,
                                               (c & 4) ? p.bmax.z : p.bmin.z};
                                   Vec3 w = mi.model.transform_point(corner);
                                   if (casts) {
                                       b.lo = min(b.lo, w);
                                       b.hi = max(b.hi, w);
                                       b.any = true;
                                   }
                                   if (dynamic) {
                                       b.dlo = min(b.dlo, w);
                                       b.dhi = max(b.dhi, w);
                                       b.dynamic = true;
                                   }
                               }
                           }
                       }
                   });
        for (const Box& b : boxes) {
            if (b.dynamic) {
                dmin = min(dmin, b.dlo);
                dmax = max(dmax, b.dhi);
            }
            if (!b.any) continue;
            bmin = min(bmin, b.lo);
            bmax = max(bmax, b.hi);
            any = true;
        }
    }
    if (render::GpuScene* records = renderScene.gpu_scene()) records->shadow_boxes(bmin, bmax, any, dmin, dmax);
    // The box of the solid casters (the pages keep to it: particles that move would draw them all again), then with the
    // particles'.
    const Vec3 solidMin = bmin, solidMax = bmax;
    const bool solid = any;
    for (const render::TintCaster& c : ctx.tint.casters) {
        bmin = min(bmin, c.bmin);
        bmax = max(bmax, c.bmax);
        any = true;
    }
    if (!any) return;
    const Frame& fr = ctx.fr;
    const SceneSettings& settings = ctx.world.settings();
    // How far the sun's shadows reach: the light's distance, else the scene's, else what the solid casters need (0: what all of
    // them need, see plan_cascades). Smoke that spreads must not move the solid shadows' cascades.
    float shadowDist = ctx.sun.distance > 0.0f ? ctx.sun.distance : settings.shadowDistance;
    if (shadowDist <= 0.0f && solid && !ctx.tint.casters.empty())
        shadowDist = render::auto_shadow_far(fr.cam.position, solidMin, solidMax);
    // The sun's tiles: texels per side of a cascade's map: the light's shadowResolution, else 2048 for one cascade and 1024 for several
    // (the atlas stays 2048 x 2048 for four).
    // Pages (SceneSettings.shadowMethod "virtual"): the sun has no cascades and the point, spot and area lights no tiles; all
    // their shadows are pages of one atlas. A graphics preset without cascades has no sun shadow with either method.
    const bool sunAllowed = haveSun && !(qualityOn && quality.shadowCascades <= 0);
    bool paged = (sunAllowed || anyLocal) && vsm_wanted(ctx);
    const bool sunPaged = paged && sunAllowed;
    int want = haveSun && !paged ? std::clamp(int(settings.shadowCascades), 1, render::kMaxShadowCascades) : 0;
    if (qualityOn)
        want = std::min(want, std::max(quality.shadowCascades, 0));  // the graphics preset's cap on the cascades
    int tile = ctx.sun.resolution > 0 ? std::clamp(render::pow2_floor(std::max(ctx.sun.resolution, 128)), 128, 4096)
                                      : (want == 1 ? 2048 : 1024);
    if (qualityOn) tile = std::max(128, std::min(tile, render::pow2_floor(std::max(quality.shadowTileSize, 128))));
    std::vector<render::ShadowTileRequest> requests;
    for (int c = 0; c < want; ++c) requests.push_back({tile, 128, c});
    // The point and spot lights that want a shadow: only those a caster can reach (the casters' box meets the light's sphere) and that
    // are not farther from the camera than their shadow distance.
    for (std::size_t i = 0; i < ctx.lights.size(); ++i) {
        const LightData& ld = ctx.lights[i];
        if (ld.rank != 2 || !ld.shadow.casts) continue;
        const Vec3 pos{ld.pos.x, ld.pos.y, ld.pos.z};
        const float range = ld.pos.w + ld.extent;  // an area light's range is measured from its emitter's surface
        const Vec3 nearest = min(max(pos, bmin), bmax);
        if (!(range > 0.0f) || length_sq(nearest - pos) > range * range) continue;
        // A baked light's shadows are in the lightmaps and a lightmapped surface skips the light, so it takes a map only for the
        // receivers it still lights in real time (meshes with no lightmap): none within its range, no map.
        if (ld.baked) {
            const Vec3 near2 = min(max(pos, dmin), dmax);
            if (dmin.x > dmax.x || length_sq(near2 - pos) > range * range) continue;
        }
        if (ld.shadow.distance > 0.0f && length(pos - fr.cam.position) - range > ld.shadow.distance) continue;
        render::LocalShadowInput in;
        in.light = int(i);
        in.position = pos;
        in.range = range;
        in.spotAngle = ld.shadow.spotAngle;
        in.brightness = std::max({ld.color.x, ld.color.y, ld.color.z});
        in.resolution = ld.shadow.resolution;
        // An area light's PCSS penumbra is as wide as its emitter, and the filter reads at most 16 texels around a pixel: with no
        // Light.shadowResolution of its own the tile is as coarse as the emitter allows (512 texels per face for 0.5 m, 256 for 1 m,
        // down to 64), so the widest penumbra the filter reaches grows with the emitter, and the six faces cost little.
        if (ld.shadow.emitter > 0.0f && in.resolution <= 0 && ld.shadow.filter == 2) {
            int px = 512;
            while (px > 64 && float(px) * ld.shadow.emitter > 256.0f) px /= 2;
            // ... and, like any other light, smaller the farther the camera is (the size the light would get with resolution 0).
            in.resolution = std::min(px, render::local_shadow_wanted_tile(in, length(pos - fr.cam.position)));
        }
        // The graphics preset's shadowTileSize also caps a light with no Light.shadowResolution (its own size is up to 1024 per spot map,
        // 512 per point face): a cap under that size asks for the cap, never for more than the light would have had.
        if (qualityOn && in.resolution <= 0) {
            const int own = render::local_shadow_wanted_tile(in, length(pos - fr.cam.position));
            if (own > quality.shadowTileSize)
                in.resolution =
                    std::max(render::kLocalShadowMinTile, render::pow2_floor(std::max(quality.shadowTileSize, 64)));
        }
        in.shadowDistance = ld.shadow.distance;
        ctx.localInputs.push_back(in);
    }
    if (!sunPaged && ctx.localInputs.empty()) paged = false;
    if (want == 0 && ctx.localInputs.empty() && !paged) return;
    int atlasMax = std::min(std::clamp(int(settings.shadowAtlasSize), 512, 8192),
                            std::max(64, gpu.device().limits().maxImageSize2d));
    if (qualityOn) atlasMax = std::max(64, std::min(atlasMax, quality.shadowAtlasSize));
    static const std::vector<render::LocalShadowInput> kInPages;  // the lights in pages take no tile
    ctx.localPlan = render::plan_local_shadows(atlasMax, requests, paged ? kInPages : ctx.localInputs, fr.cam.position);
    ctx.atlas = ctx.localPlan.atlas;
    if (!ctx.localPlan.lost.empty() && !warnedShadowBudget) {
        warnedShadowBudget = true;
        FA_WARN(
            "render",
            "{0} point or spot light(s) lost their shadow this frame: the shadow atlas ({1}x{1} texels, "
            "SceneSettings.shadowAtlasSize) or the {2} shadow maps of a frame are full, and the least important lights "
            "(by brightness, range and distance to the camera) give theirs up first. Hint: raise "
            "SceneSettings.shadowAtlasSize, lower Light.shadowResolution, set Light.shadowDistance, or turn "
            "castShadows "
            "off on lights that matter less.",
            ctx.localPlan.lost.size(), atlasMax, render::kMaxShadowViews);
    }
    const render::ShadowAtlasLayout& atlas = ctx.atlas;
    std::vector<int> tileSizes;
    while (int(tileSizes.size()) < want && atlas.tiles[tileSizes.size()].placed())
        tileSizes.push_back(atlas.tiles[tileSizes.size()].size);
    const int count = int(tileSizes.size());
    if (count > 0) {
        // The camera's slice of the world: from its near plane to the shadow distance.
        const render::CameraFrustum cf =
            render::camera_frustum(fr.cam.invViewProj, ctx.z01, fr.cam.position, normalize(fr.cam.forward));
        const render::CascadePlan plan = render::plan_cascades(
            cf, bmin, bmax, normalize(ctx.lightDirForShadow), shadowDist, settings.shadowCascadeSplit,
            settings.shadowCascadeBlend, tileSizes, ctx.z01, ctx.world.origin());
        if (plan.ok) {
            ctx.splits = plan.splits;
            ctx.fits = plan.fits;
            ctx.cascades = count;
        }
    }
    const bool tiles = ctx.cascades > 0 || !ctx.localPlan.lights.empty();
    if (!tiles && !paged) return;
    // The atlas is the used part of the layout; a placed tile is inside it by construction.
    if (tiles && create_shadow_targets(atlas.width, atlas.height)) {
        ctx.shadowTgt = shadowTarget;
    } else {
        ctx.cascades = 0;
        ctx.localPlan = render::LocalShadowPlan{};
        ctx.atlas = render::ShadowAtlasLayout{};
        if (!paged) return;
    }
    // One matrix per view: the cascades, then the tile of every local light (spots look along their axis, a point light's faces
    // along the six axes).
    ctx.sunViews = want;
    ctx.viewProj.assign(atlas.tiles.size(), Mat4::identity());
    for (int c = 0; c < ctx.cascades; ++c) ctx.viewProj[std::size_t(c)] = ctx.fits[std::size_t(c)].viewProj;
    ctx.localFits.assign(atlas.tiles.size() - std::size_t(want), render::LocalTileFit{});
    for (const render::LocalShadowLight& l : ctx.localPlan.lights) {
        const LightData& ld = ctx.lights[std::size_t(l.light)];
        const Vec3 pos{ld.pos.x, ld.pos.y, ld.pos.z};
        for (int f = 0; f < l.tiles; ++f) {
            const std::size_t view = std::size_t(l.firstTile + f);
            Vec3 fwd, up;
            float tanHalf = 1.0f;
            if (l.cube) {
                const render::CubeFace face = render::cube_face_basis(f);
                fwd = face.forward;
                up = face.up;
            } else {
                render::spot_tile_basis(Vec3{ld.dir.x, ld.dir.y, ld.dir.z}, fwd, up);
                tanHalf = std::tan(radians(ld.shadow.spotAngle));
            }
            render::LocalTileFit fit =
                render::fit_local_tile(pos, fwd, up, tanHalf, atlas.tiles[view].size, ld.pos.w + ld.extent, ctx.z01);
            ctx.localFits[view - std::size_t(want)] = fit;
            ctx.viewProj[view] = fit.viewProj;
        }
    }
    doShadows = true;
    ctx.shadowSample = ctx.shadowTgt;
    if (!paged) return;
    render::VsmPlanIn in;
    in.camera = &fr.cam;
    in.pixelsHigh = float(ctx.camPx.h);
    in.lightDir = ctx.lightDirForShadow;
    in.distance = ctx.sun.distance > 0.0f ? ctx.sun.distance : settings.shadowDistance;
    in.boxMin = solid ? solidMin : bmin;
    in.boxMax = solid ? solidMax : bmax;
    in.sun = sunPaged;
    ctx.tint.boxMin = bmin;
    ctx.tint.boxMax = bmax;
    // The lights in pages, the most important first (the order the atlas gives its tiles in): the last to lose detail.
    std::vector<render::VsmLightIn>& pagedLights = vsm->lightIn;
    pagedLights.clear();
    for (const render::LocalShadowInput& input : ctx.localInputs) {
        const LightData& ld = ctx.lights[std::size_t(input.light)];
        render::VsmLightIn l;
        l.id = ld.id;
        l.index = input.light;
        l.position = input.position;
        l.direction = Vec3{ld.dir.x, ld.dir.y, ld.dir.z};
        l.range = input.range;
        l.spotAngle = input.spotAngle;
        l.cube = render::local_light_is_cube(input);
        l.importance =
            render::local_shadow_importance(input.brightness, input.range, length(input.position - fr.cam.position));
        l.resolution = input.resolution;
        l.fog = ld.volumetric > 0.0f;
        pagedLights.push_back(l);
    }
    std::sort(pagedLights.begin(), pagedLights.end(), [](const render::VsmLightIn& a, const render::VsmLightIn& b) {
        return a.importance != b.importance ? a.importance > b.importance : a.id < b.id;
    });
    in.lights = pagedLights;
    if (pagedLights.size() > std::size_t(render::kShadowPagedLights) && !warnedPagedLights) {
        warnedPagedLights = true;
        FA_WARN(
            "render",
            "{} point, spot or area lights ask for a shadow and at most {} have one in virtual shadow maps: the least "
            "important ones (by brightness, range and distance to the camera) go without. Hint: set "
            "Light.shadowDistance, or turn castShadows off on lights that matter less.",
            pagedLights.size(), render::kShadowPagedLights);
    }
    in.budget = settings.shadowPageBudget;
    if (qualityOn) in.budget = std::min(in.budget, quality.shadowPageBudget);
    in.bias = settings.shadowPageBias;
    render::vsm_new_frame(*vsm, gpu, &ctx.world, ctx.world.scene_generation(), vsmFrame);
    std::string why;
    render::VsmJob* job = render::vsm_plan(*vsm, gpu, ctx.plan.name, vsmFrame, ctx.world.origin(), in, why);
    if (!job) {
        if (!warnedVsmViews) {
            warnedVsmViews = true;
            FA_WARN(
                "render",
                "SceneSettings.shadowMethod \"virtual\": {} draws the sun with cascades and the point and spot lights "
                "with the atlas: {}. Hint: lower SceneSettings.shadowPageBudget, or set shadowMethod to "
                "\"cascades\".",
                ctx.plan.name, why);
        }
        doShadows = false;
        ctx.noVsm = true;
        shadow_bounds(ctx);
        return;
    }
    ctx.vsm = true;
    ctx.vsmJob = job;
    ctx.shadowSample = job->atlas;
}

bool Renderer::Impl::vsm_wanted(DrawContext& ctx) {
    if (ctx.noVsm || !mesh3d_on() || ctx.world.settings().shadowMethod != ShadowMethod::Virtual) return false;
    // Every camera that draws the scene asks for its own pages, render textures, CameraViews and camera.capture included.
    // Cascades stay for the captures of probes (a face must not depend on what was asked for before), for a picture of one
    // entity (its casters are not the scene's), for a headset's eyes and for a frame that only draws the HUD.
    if (ctx.plan.gi || ctx.plan.hudOnly || ctx.plan.eye >= 0 || !ctx.fr.wantWorld || ctx.fr.scopeRoot != kNullEntity ||
        ctx.plan.name.compare(0, 5, "probe") == 0)
        return false;
    if (vsmSupport == 0) {
        std::string why;
        const gpu::Backend gpuBackend = gpu.device().backend();
        bool ok = false;
        if (gpuBackend == gpu::Backend::D3d12 || gpuBackend == gpu::Backend::Vulkan) {
            ok = gpu.device().features().compute;
            if (!ok) why = "this device has no compute shaders";
        } else {
            const render::FeatureEnv env = render::feature_env_from_device(gpu.device());
            ok = render::feature_supported(env, render::find_feature("virtualShadows"), &why);
        }
        if (ok && !gpu.device().async_read_supported()) {
            ok = false;
            why = "this backend cannot read a storage buffer back without waiting";
        }
        if (ok) {
            vsm = std::make_unique<render::VsmState>();
            ok = render::vsm_shaders(*vsm, gpu, why);
        }
        vsmSupport = ok ? 1 : -1;
        vsmWhy = why;
    }
    if (vsmSupport > 0) return true;
    if (!warnedVsm) {
        warnedVsm = true;
        FA_WARN("render",
                "SceneSettings.shadowMethod \"virtual\" is not available here ({}): the sun is drawn with cascades and "
                "the point and spot lights with the atlas. Hint: render.supports {{\"feature\": \"virtualShadows\"}} "
                "says what it needs.",
                vsmWhy);
    }
    return false;
}

void Renderer::Impl::vsm_receiver_pages(DrawContext& ctx) {
    std::vector<Vec3>& boxes = vsm->receiverBoxes;
    boxes.clear();
    for (const MeshItem& mi : ctx.blended) {
        if (!mi.mr->receiveShadows || mi.mr->unlit) continue;
        Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
        for (int c = 0; c < 8; ++c) {
            const Vec3 corner{(c & 1) ? mi.bmax.x : mi.bmin.x, (c & 2) ? mi.bmax.y : mi.bmin.y,
                              (c & 4) ? mi.bmax.z : mi.bmin.z};
            const Vec3 w = mi.model.transform_point(corner);
            lo = min(lo, w);
            hi = max(hi, w);
        }
        boxes.push_back(lo);
        boxes.push_back(hi);
    }
    // The fog of this camera, as make_vol_plan reads the settings (it is planned after the casters are).
    const SceneSettings& ss = ctx.world.settings();
    const float focal = std::max(std::fabs(ctx.fr.cam.proj.at(1, 1)), 1e-6f);
    float reach = 0.0f, pixel = 0.0f;
    if (postfx3d_on() && !ctx.fr.cam.studio && ctx.haveShadowCaster && ss.volumetricFog &&
        ss.volumetricDensity > 0.0f && (!qualityOn || quality.volumetricFog) && std::isfinite(ss.volumetricDistance)) {
        const auto wanted =
            qualityOn ? std::min(ss.volumetricQuality, quality.volumetricQuality) : ss.volumetricQuality;
        int width = 0, height = 0;
        render::vol_grid_size(ctx.camPx.w, ctx.camPx.h, render::vol_quality(wanted).divisor, &width, &height);
        reach = std::clamp(ss.volumetricDistance, 1.0f, 10000.0f);
        pixel = 2.0f / (focal * float(std::max(height, 1)));
    }
    render::vsm_receivers(*vsm, *ctx.vsmJob, ctx.fr.cam, boxes, reach, pixel, ctx.sun.filter == ShadowFilter::Pcss,
                          std::clamp(ctx.ss.shadowCascadeBlend, 0.0f, 0.5f), vsmFrame);
}

void Renderer::Impl::vsm_submit() {
    if (vsm && vsmSupport > 0) render::vsm_submit(*vsm, gpu, desc.headless || vsm->exact);
}

void Renderer::Impl::vsm_release() {
    if (vsm) {
        render::vsm_release(*vsm, gpu);
        gpu.release_kept_light_images();
    }
    vsm.reset();
    vsmSupport = 0;
}

// The dirty pages of a job are drawn as rectangles into the scratch target, round after round, and copied to their slots of the
// atlas; the first round also brings the tiles of the point and spot lights (the "shadow" pass drew them into shadowTgt).
void Renderer::Impl::vsm_pages_pass(DrawContext& ctx) {
    render::VsmJob& job = *ctx.vsmJob;
    const int rounds = job.rects.rounds;
    if (job.rects.rects.empty() && !job.clearAtlas) return;
    gpu::CommandList& cl = gpu.commands();
    mesh_fa_mesh_vs_params_t u = ctx.vuScene;
    const auto into = [&](const render::PageRect& rect, std::size_t r) {
        cl.set_viewport(rect.sx, rect.sy, rect.texels_w(), rect.texels_h(), true);
        cl.set_scissor(rect.sx, rect.sy, rect.texels_w(), rect.texels_h(), true);
        copy_mat(u.fa_light_vp, render::vsm_page_matrix(job, r, ctx.z01, gpu.is_gl()));
    };

    // The GPU scene's records, drawn after the CPU's casters: a view of the culling kernel for each rectangle they may
    // reach, those of a round together and filled up to whole batches (GpuScene::page_batch).
    render::GpuScene* scene = ctx.gpuJob ? renderScene.gpu_scene() : nullptr;
    render::GpuScene::Job* pages = nullptr;
    std::vector<render::GpuCullView> views;
    std::vector<int> viewRects;  // of each view; -1: one that fills a batch
    std::vector<MeshItem> records;
    std::vector<render::MeshBatch> recordBatches;
    std::size_t batch = 1;
    if (scene) {
        batch = scene->page_batch();
        render::GpuCullView outside{};  // nothing is inside it
        for (float& f : outside.viewProj.m) f = 0.0f;
        outside.viewProj.m[12] = 2.0f;
        outside.viewProj.m[15] = 1.0f;
        for (int round = 0; round < rounds; ++round) {
            for (std::size_t r = 0; r < job.rects.rects.size(); ++r) {
                const render::PageRect& rect = job.rects.rects[r];
                if (rect.round != round) continue;
                render::GpuCullView view{
                    render::vsm_page_matrix(job, r, ctx.z01, gpu.is_gl()), {0, 0, 0, -1}, float(rect.texels_w())};
                if (rect.light) {
                    const render::LightFace& face = job.rectFaces[r];
                    view.sphere = {face.position.x, face.position.y, face.position.z, face.farPlane};
                }
                if (!scene->page_reaches(0, view, ctx.z01)) continue;
                views.push_back(view);
                viewRects.push_back(int(r));
            }
            while (views.size() % batch) {
                views.push_back(outside);
                viewRects.push_back(-1);
            }
        }
        if (!views.empty()) pages = scene->stage_pages(gpu, *ctx.gpuJob, views, frameSerial);
        if (pages) {
            std::vector<render::ShadowRun> runs;  // unused: a rectangle is a view of its batch
            const bool calm = scene_wind_field(ctx.world.settings(), double(ctx.world.time())).calm();
            scene->append(*pages, {0u}, calm, records, recordBatches, runs);
            ctx.place_gpu_skins(*scene, records, 0);
        }
    }

    for (int round = 0; round < std::max(rounds, 1); ++round) {
        if (round < rounds) {
            PassDesc sp = pass_into(job.scratch, "shadow-pages-draw");
            if (pages) sp.depthStore = gpu::StoreAction::Store;  // the records' passes go on with it
            sp.colorLoad = gpu::LoadAction::Clear;
            sp.clearColor = {1, 1, 1, 1};
            sp.colorStore = gpu::StoreAction::Store;
            sp.depthLoad = gpu::LoadAction::Clear;
            sp.clearDepth = 1.0f;
            cl.begin_pass(sp);
            for (std::size_t r = 0; r < job.rects.rects.size(); ++r) {
                const render::PageRect& rect = job.rects.rects[r];
                if (rect.round != round) continue;
                into(rect, r);
                // M127.2: the pages of a light with a coloured shadow hold only its solid casters.
                bool tinted = ctx.tint.glassOut && rect.light == 0;
                for (const render::VsmJobLight& l : job.lights)
                    if (ctx.tint.glassOut && rect.light == l.number)
                        tinted = ctx.lights[std::size_t(l.index)].rtSlot > 0;
                for (const render::VsmRun& run : job.runs) {
                    if (run.rect != int(r)) continue;
                    const bool blend = run.list != 0;
                    draw_shadow_run(ctx, cl, u, blend ? ctx.blended : ctx.opaque,
                                    (blend ? ctx.blendedBatches : ctx.opaqueBatches)[run.batch], run.first, run.count,
                                    run.extra, job.inst, job.extraBuf, tinted ? run.glass : 0, run.glassParts);
                }
            }
            cl.end_pass();
            for (std::size_t first = 0; pages && first < views.size(); first += batch) {
                if (job.rects.rects[std::size_t(viewRects[first])].round != round) continue;
                scene->cull_pages(gpu, *pages, *ctx.gpuJob, views, first, frameSerial);
                PassDesc gp = pass_into(job.scratch, "shadow-pages-gpu");
                gp.colorLoad = gp.depthLoad = gpu::LoadAction::Load;
                gp.colorStore = gp.depthStore = gpu::StoreAction::Store;
                cl.begin_pass(gp);
                for (std::size_t v = first; v < first + batch; ++v) {
                    if (viewRects[v] < 0) continue;
                    const std::size_t r = std::size_t(viewRects[v]);
                    into(job.rects.rects[r], r);
                    for (const render::MeshBatch& b : recordBatches)
                        if (b.runCount && scene->page_reaches(b.gpu, views[v], ctx.z01))
                            draw_shadow_run(ctx, cl, u, records, b, std::uint32_t(v - first), 1, 0, {}, ctx.shadowExtra,
                                            0, 0, pages);
                }
                cl.end_pass();
            }
        }
        render::vsm_copy(*vsm, gpu, job, round);
    }
}

// ---- cull, then group into instanced batches ----
// Reads: ctx.doShadows, ctx.cascades, ctx.fits, ctx.z01, items' visible flags. Writes: ctx.opaque / ctx.blended (culled), item `casts` and
// `castMask` (the cascades whose map holds the item), ctx.opaqueBatches / ctx.blendedBatches, ctx.mainMats / ctx.shadowMats (instance
// matrices), stats.meshesCulled / shadowCasters.
// M127.2, shadows of what is not solid without rays (shadow_tint.h).
bool Renderer::Impl::tint_wanted(const DrawContext& ctx) const {
    const Frame& fr = ctx.fr;
    // Where the rays trace the shadows they write the image themselves (and mark their own glass, gather_meshes).
    const bool traced = raytracing_on() && ctx.rtCollected && rtScene.active() &&
                        (rtSettings.shadows != render::RtShadows::Off || render::rt_many_lights_wanted(rtSettings));
    return !traced && !ctx.plan.gi && !ctx.plan.view && ctx.plan.eye < 0 && fr.wantWorld && !fr.cam.studio;
}

// The particle casters are in ctx.tint.casters already (shadow_bounds): the meshes join them here.
void Renderer::Impl::tint_mark(DrawContext& ctx) {
    ctx.tint.candidate = false;
    if (!ctx.doShadows || !tint_wanted(ctx)) return;
    const Frame& fr = ctx.fr;
    TextureAsset* white = assets->white();  // (ctx.white is set later)
    for (MeshItem& mi : ctx.blended) {
        const std::uint64_t mask = render::gather_tint_casters(mi, fr.linear, white, ctx.tint.casters);
        if (!mask) continue;
        mi.rtGlass = mask;  // last in its shadow runs, which the solid maps leave out
        ctx.tint.meshes = true;
    }
    if (ctx.tint.casters.empty() || !gpu.prepass_ready() || !shadowTint.ready(gpu.device())) return;
    ctx.tint.candidate = true;
    ctx.postPlan.needsDepth = true;
}

// Virtual shadow maps keep pages from frame to frame: the pages of a light are drawn again when its casters of a coloured
// shadow move in or out of them (the next frame: this one's pages were chosen before). Particles are in no page, and whether
// a mesh is in view this frame does not count: neither a puff of smoke nor a turn of the camera draws the pages again.
void Renderer::Impl::tint_pages(DrawContext& ctx) {
    if (!ctx.vsm || !ctx.vsmJob) return;
    render::VsmView& view = vsm->views[std::size_t(ctx.vsmJob->view)];
    const bool sun = ctx.tint.glassOut;
    if (view.sunTinted != sun) {
        vsm->pool.dirty_light(0, view.id, false);
        view.sunTinted = sun;
    }
    for (const render::VsmJobLight& l : ctx.vsmJob->lights) {
        const bool tinted = ctx.tint.glassOut && ctx.lights[std::size_t(l.index)].rtSlot > 0;
        for (render::VsmViewLight& drawn : view.lights)
            if (drawn.number == l.number && drawn.tinted != tinted) {
                vsm->pool.dirty_light(l.number, view.id, false);
                drawn.tinted = tinted;
            }
    }
}

void Renderer::Impl::tint_plan(DrawContext& ctx) {
    ctx.tint.plan = render::ShadowTintPlan{};
    ctx.tint.glassOut = ctx.tint.candidate && ctx.tint.meshes && ctx.doPrepass && ctx.doShadows;
    if (!ctx.tint.candidate || !ctx.doPrepass || !ctx.doShadows) return tint_pages(ctx);
    const Frame& fr = ctx.fr;
    render::TintViewsIn in;
    in.eye = fr.cam.position;
    in.forward = fr.cam.forward;
    in.zeroToOne = ctx.z01;
    in.isGl = gpu.is_gl();
    in.width = ctx.camPx.w;
    in.height = ctx.camPx.h;
    // The sun's maps are its cascades; a paged sun has none, so two are fitted here for its translucent casters.
    render::CascadePlan paged;
    std::array<Mat4, 2> pagedViews;
    if (ctx.sun_shadowed()) {
        in.sunDirection = normalize(ctx.lightDirForShadow) * -1.0f;
        if (ctx.cascades > 0) {
            in.sunCascades = ctx.cascades;
            in.sunViewProj = ctx.viewProj.data();
            in.sunSplits = ctx.splits.data() + 1;
            in.sunTile = std::min(ctx.atlas.tiles[0].size, 1024);
        } else {
            const render::CameraFrustum cf =
                render::camera_frustum(fr.cam.invViewProj, ctx.z01, fr.cam.position, normalize(fr.cam.forward));
            const SceneSettings& settings = ctx.world.settings();
            paged = render::plan_cascades(cf, ctx.tint.boxMin, ctx.tint.boxMax, normalize(ctx.lightDirForShadow),
                                          ctx.sun.distance > 0.0f ? ctx.sun.distance : settings.shadowDistance,
                                          settings.shadowCascadeSplit, settings.shadowCascadeBlend, {1024, 1024},
                                          ctx.z01, ctx.world.origin());
            if (paged.ok) {
                for (std::size_t c = 0; c < pagedViews.size(); ++c) pagedViews[c] = paged.fits[c].viewProj;
                in.sunCascades = int(pagedViews.size());
                in.sunViewProj = pagedViews.data();
                in.sunSplits = paged.splits.data() + 1;
            }
        }
    }
    for (const render::LocalShadowInput& input : ctx.localInputs) {
        bool mapped = ctx.vsm;  // in pages: every light that asked
        for (const render::LocalShadowLight& l : ctx.localPlan.lights) mapped = mapped || l.light == input.light;
        if (!mapped) continue;
        const LightData& ld = ctx.lights[std::size_t(input.light)];
        render::TintLight t;
        t.light = input.light;
        t.position = input.position;
        t.direction = Vec3{ld.dir.x, ld.dir.y, ld.dir.z};
        t.range = ld.pos.w + ld.extent;
        t.spotAngle = ld.shadow.spotAngle;
        t.cube = render::local_light_is_cube(input);
        t.importance =
            render::local_shadow_importance(input.brightness, input.range, length(input.position - fr.cam.position));
        in.lights.push_back(t);
    }
    render::plan_tint_views(ctx.tint.plan, in, ctx.tint.casters);
    for (int i = 0; i < ctx.tint.plan.locals; ++i)
        ctx.lights[std::size_t(ctx.tint.plan.localLight[std::size_t(i)])].rtSlot = i + 1;
    tint_pages(ctx);
}

void Renderer::Impl::cull_and_batch(DrawContext& ctx) {
    const bool z01 = ctx.z01;
    auto& opaque = ctx.opaque;
    auto& blended = ctx.blended;
    auto& doShadows = ctx.doShadows;
    auto& opaqueBatches = ctx.opaqueBatches;
    auto& blendedBatches = ctx.blendedBatches;
    auto& mainMats = ctx.mainMats;
    auto& shadowMats = ctx.shadowMats;
    // The views of the shadow pass: the sun's cascades (views 0..sunViews-1, those placed are 0..cascades-1) and the tiles of the local
    // lights (views sunViews.. of the atlas). A caster is drawn into every view whose volume holds it.
    const int views = doShadows ? int(ctx.viewProj.size()) : 0;
    const int cascades = doShadows ? ctx.cascades : 0;
    // The local views: the light that owns each tile (the sphere of its range), for the cheap test before the frustum's.
    struct LocalView {
        Vec3 centre;
        float range = 0;
    };
    std::vector<LocalView> localViews(std::size_t(std::max(views, 0)));
    std::vector<char> active(std::size_t(std::max(views, 0)), 0);
    for (int c = 0; c < cascades; ++c) active[std::size_t(c)] = 1;
    if (doShadows) {
        for (const render::LocalShadowLight& l : ctx.localPlan.lights) {
            const LightData& ld = ctx.lights[std::size_t(l.light)];
            for (int f = 0; f < l.tiles; ++f) {
                const std::size_t v = std::size_t(l.firstTile + f);
                if (v >= active.size()) continue;
                active[v] = 1;
                localViews[v] = {Vec3{ld.pos.x, ld.pos.y, ld.pos.z}, ld.pos.w + ld.extent};
            }
        }
    }
    tint_mark(ctx);
    ctx.shadowRuns.clear();
    // M76: the previous model of every drawn instance, for the motion vectors of a camera that asks for them (a GI capture face never does).
    const bool askVelocity = !ctx.plan.gi && ctx.fr.wantWorld &&
                             (ctx.postPlan.needsVelocity || debugView == DebugView::MotionVectors || forceVelocity);
    // A GPU that cannot render to the velocity format (RG16F) gets no attachment, no history and no work of its own: the temporal passes
    // read the camera alone, as they do for a draw the velocity cannot describe.
    ctx.collectPrev = askVelocity && gpu.velocity_ready() && !noVelocityTarget;
    if (askVelocity && !ctx.collectPrev && !warnedNoVelocity && gpu.prepass_ready()) {
        warnedNoVelocity = true;
        FA_WARN("render", "The motion vectors need a render target of the format RG16F and this GPU cannot make one: "
                          "temporal antialiasing, the "
                          "upscalers and the other effects that read them reproject with the camera alone, so a moving "
                          "object smears. Hint: "
                          "nothing to fix in the project; update the graphics driver.");
    }
    ctx.prevMats.clear();
    // Pages: what the blended receivers and the fog look up is asked for, then which casters changed since the last frame,
    // which pages are drawn now and which casters reach them.
    if (ctx.vsm) {
        vsm_receiver_pages(ctx);
        // The GPU scene's records are not among the items: it says where the ones that changed are, or were.
        std::vector<Vec3> gpuBoxes;
        bool gpuAll = false;
        if (render::GpuScene* records = renderScene.gpu_scene(); records && ctx.fr.wantWorld) {
            const render::GpuRayLens lens{ctx.fr.cam.position,
                                          qualityOn ? std::max(quality.lodDistanceScale, 1.0f) : 1.0f,
                                          {ctx.fr.cam.perspective, ctx.fr.cam.fov, ctx.fr.cam.halfH},
                                          ctx.fr.cam.forward,
                                          float(ctx.camPx.w) / float(std::max(ctx.camPx.h, 1))};
            gpuAll = !records->page_changes(
                vsm->views[std::size_t(ctx.vsmJob->view)].gpuSync, lens, ctx.camPx.h, gpu.scene_a2c(false), gpuBoxes,
                quality.vegetationQuality != VegetationQuality::Off, ctx.plantsKept ? &ctx.plants : nullptr);
        }
        render::vsm_casters(*vsm, *ctx.vsmJob, opaque, blended, quality.vegetationQuality != VegetationQuality::Off,
                            gpu.scene_a2c(false), gpuBoxes, gpuAll, vsmFrame);
    }
    for (auto* list : {&opaque, &blended}) {
        if (doShadows)
            rjobs::run("render.shadow_cull", rjobs::split(list->size(), kMeshGrain, kParallelMeshes),
                       [&](const jobs::Chunk& ch) {
                           for (std::size_t i = ch.begin; i < ch.end; ++i) {
                               MeshItem& mi = (*list)[i];
                               mi.castMask = 0;
                               // The shadow draws the level that fades IN only (solid), never the one fading out: no dither in a shadow map.
                               if (mi.mr->castShadows && !(mi.lodFade < 0.0f)) {
                                   // A conservative world sphere of the item for the local lights' ranges.
                                   const Vec3 centre = mi.model.transform_point((mi.bmin + mi.bmax) * 0.5f);
                                   const float scale = std::max(
                                       {length(Vec3{mi.model.at(0, 0), mi.model.at(0, 1), mi.model.at(0, 2)}),
                                        length(Vec3{mi.model.at(1, 0), mi.model.at(1, 1), mi.model.at(1, 2)}),
                                        length(Vec3{mi.model.at(2, 0), mi.model.at(2, 1), mi.model.at(2, 2)})});
                                   const float radius = 0.5f * length(mi.bmax - mi.bmin) * scale;
                                   for (int v = 0; v < views; ++v) {
                                       if (!active[std::size_t(v)]) continue;
                                       if (v >= ctx.sunViews) {
                                           const LocalView& lv = localViews[std::size_t(v)];
                                           if (!mi.noCull && length(centre - lv.centre) > lv.range + radius) continue;
                                       }
                                       if (mi.noCull || box_in_frustum(ctx.viewProj[std::size_t(v)], z01, mi.bmin,
                                                                       mi.bmax, mi.model))
                                           mi.castMask |= std::uint64_t(1) << v;
                                   }
                               }
                               mi.casts = mi.castMask != 0 || (ctx.vsm && render::vsm_caster_drawn(*ctx.vsmJob, mi));
                           }
                       });
        for (auto& mi : *list) {
            if (!mi.visible && !mi.foliage)
                ++stats.meshesCulled;  // a foliage instance kept for the shadows counts in foliageInstancesCulled
            if (mi.visible && mi.lodFade != 0.0f && !mi.foliage && !ctx.fr.lodFollowMain) ++stats.lodCrossFades;
            if (mi.visible && mi.hlod && !ctx.fr.lodFollowMain) ++stats.hlodProxies;
            if (!doShadows) mi.casts = false;
            if (mi.casts) ++stats.shadowCasters;
        }
        if (assets->texture_streaming()) {
            // What is drawn says what its textures are wanted at: seen by the camera, by a ray, or cut out in a shadow.
            const CameraInfo& seenBy = ctx.seenBy ? *ctx.seenBy : ctx.fr.cam;
            const bool traced = rtScene.active();
            for (const MeshItem& mi : *list) want_mesh_textures(*assets, seenBy, ctx.camPx.h, mi, mi.visible || traced);
        }
        list->erase(
            std::remove_if(list->begin(), list->end(), [](const MeshItem& m) { return !m.visible && !m.casts; }),
            list->end());
    }
    if (ctx.collectPrev) fill_prev_models(ctx);
    // Near to far only reorders what is drawn; a retro look or pixel art keeps the order it had.
    const bool nearToFar = !ctx.retroScene.any() && scaleMode != ScaleMode::PixelPerfect;
    const render::NearFirst nearFirst{ctx.fr.cam.position, ctx.fr.cam.forward};
    build_batches(opaque, true, opaqueBatches, mainMats, shadowMats, &ctx.shadowRuns,
                  ctx.collectPrev ? &ctx.prevMats : nullptr, &ctx.prevRows, nearToFar ? &nearFirst : nullptr);
    build_batches(blended, false, blendedBatches, mainMats, shadowMats, &ctx.shadowRuns);
    ctx.mainExtraData.clear();
    ctx.shadowExtraData.clear();
    instanceParams.begin_frame(frameSerial);
    pack_instance_extras(opaque, opaqueBatches, ctx.mainExtraData, ctx.shadowExtraData, &instanceParams,
                         &ctx.shadowRuns);
    pack_instance_extras(blended, blendedBatches, ctx.mainExtraData, ctx.shadowExtraData, &instanceParams,
                         &ctx.shadowRuns);
    if (ctx.vsm)
        render::vsm_gather(*ctx.vsmJob, opaque, blended, opaqueBatches, blendedBatches, &instanceParams, gpu.is_gl());
    if (ctx.vsm) {
        stats.shadowPagesResident = vsm->pool.resident();
        stats.shadowPagesAsked = vsm->asked;
        stats.shadowPagesDrawn = vsm->drawn;
        stats.shadowPagesMissing = vsm->missing;
        // The most detail any of them gave up: the sun or a light.
        stats.shadowPagesBias = vsm->demand.bias;
        for (const render::VsmLight& l : vsm->lights)
            if (l.lastUsed == vsm->frame) stats.shadowPagesBias = std::max(stats.shadowPagesBias, l.demand.bias);
    }
    // M129.1b: the records of render.gpuDriven are culled by a compute pass against the camera and every shadow view; one
    // batch per bucket joins the opaque lists, after the CPU's (which have their places in the instance streams by now).
    ctx.gpuJob = nullptr;
    ctx.gpuView = 0;
    render::GpuScene* gpuRecords = renderScene.gpu_scene();
    if (!gpuRecords || gpuRecords->empty() || !ctx.fr.wantWorld) return;
    std::vector<render::GpuCullView> cullViews{{ctx.fr.cam.viewProj, {0, 0, 0, -1}}};
    std::vector<std::uint32_t> shadowViews;
    for (int v = 0; v < views; ++v) {
        if (!active[std::size_t(v)]) continue;
        render::GpuCullView cv{ctx.viewProj[std::size_t(v)], {0, 0, 0, -1}};
        if (v >= ctx.sunViews) {
            const LocalView& lv = localViews[std::size_t(v)];
            cv.sphere = Vec4{lv.centre.x, lv.centre.y, lv.centre.z, lv.range};
        }
        cv.texels = float(ctx.atlas.tiles[std::size_t(v)].size);
        cullViews.push_back(cv);
        shadowViews.push_back(std::uint32_t(v));
    }
    render::GpuCullCamera cc;
    cc.position = ctx.fr.cam.position;
    cc.lodDistanceScale = qualityOn ? std::max(quality.lodDistanceScale, 1.0f) : 1.0f;
    cc.perspective = ctx.fr.cam.perspective;
    cc.fovY = ctx.fr.cam.fov;
    cc.halfHeight = ctx.fr.cam.halfH;
    cc.depthZeroToOne = z01;
    cc.prevValid = ctx.postPlan.prevValid;
    cc.viewHeight = float(ctx.camPx.h);
    if (ctx.fr.lodFollowMain && gpuCaptureLens) {
        cc.position = gpuCaptureLens->position;
        cc.perspective = gpuCaptureLens->perspective;
        cc.fovY = gpuCaptureLens->fov;
        cc.halfHeight = gpuCaptureLens->halfH;
    }
    const Camera* camera = ctx.fr.cam.entity != kNullEntity ? ctx.world.get<Camera>(ctx.fr.cam.entity) : nullptr;
    cc.nearPlane = camera ? std::max(1e-3f, camera->nearPlane) : 0.1f;  // as camera_geometry.cpp builds the projection
    cc.forward = ctx.fr.cam.forward;
    cc.nearFirst = nearToFar;
    // The models this job's prepass drew a part of with compacted indices last frame: a wrong guess (the buckets are
    // numbered again when the scene changes) costs the indices or their gain, never the picture.
    const auto compaction = compactionJobs.find(ctx.plan.name);
    if (clusterCompaction && compaction != compactionJobs.end()) cc.indices = compaction->second;
    if (ctx.plantsKept) cc.plants = &ctx.plants;
    // A camera the depth pyramid culls (ctx.hiz) culls the records against this frame's own depth, between two halves of
    // its prepass.
    const bool pyramid = ctx.hiz != nullptr;
    // A probe's or a GI's capture (hundreds of them a frame may draw): culled by a pass of the frame's graph, in lists
    // the captures share.
    const bool capture = ctx.fr.lodFollowMain;
    std::size_t later = 0;
    ctx.gpuJob = gpuRecords->cull(gpu, ctx.plan.name, cullViews, cc, frameSerial, postSerial, framePost,
                                  pyramid ? ctx.camPx.w : 0, pyramid ? ctx.camPx.h : 0, capture ? &later : nullptr);
    if (!ctx.gpuJob) return;
    ctx.gpuView = gpuRecords->main_view(*ctx.gpuJob);
    const bool calm = scene_wind_field(ctx.world.settings(), double(ctx.world.time())).calm();
    const std::size_t cpuItems = opaque.size();
    gpuRecords->append(*ctx.gpuJob, shadowViews, calm, opaque, opaqueBatches, ctx.shadowRuns);
    ctx.place_gpu_skins(*gpuRecords, opaque, cpuItems);
    if (capture) {
        GraphPass p;
        p.name = ctx.plan.name + "/gpu-cull";
        p.sideEffect = true;
        p.execute = [this, &ctx, gpuRecords, later](const PassContext&) {
            EnvScope env(*this, ctx.env);
            gpuRecords->run_later(gpu, later);
        };
        graph.add_pass(std::move(p));
        stats.gpuInstances = int(gpuRecords->counts(*ctx.gpuJob).instances);  // their other counts are not read back
        if (assets->texture_streaming())
            gpuRecords->want_textures(*assets, ctx.seenBy ? *ctx.seenBy : ctx.fr.cam, ctx.camPx.h);
        return;
    }
    // The counts are the GPU's of a few frames ago (before the first ones arrive: every record).
    const render::GpuSceneCounts counted = gpuRecords->counts(*ctx.gpuJob);
    stats.gpuInstances = int(counted.instances);
    stats.gpuVisible += int(counted.visible);
    stats.meshesCulled += int(counted.instances - counted.visible);
    stats.gpuOccluded += int(counted.occluded);
    stats.shadowCasters += int(counted.casters);
    stats.meshes += int(counted.visible);
    stats.triangles += int(std::min<std::uint64_t>(counted.triangles, std::uint64_t(1) << 30));
    if (ctx.plantsKept) {  // the Foliage drawn from records
        const int drawn = std::min(int(counted.plants), ctx.plantsKept);
        stats.foliageInstances += drawn;
        stats.foliageInstancesCulled += ctx.plantsKept - drawn;
    }
    stats.clusterInstances = int(counted.clusterInstances);
    stats.clusterFallbacks = int(counted.clusterFallbacks);
    stats.clustersTested = static_cast<long long>(counted.clustersTested);
    stats.clustersDrawn = static_cast<long long>(counted.clustersDrawn);
    stats.clusterTriangles = static_cast<long long>(counted.clusterTriangles);
    stats.clusterBytes = static_cast<long long>(counted.clusterBytes);
    if (counted.clusterInstances) {
        const render::ClusterStreamStats streamed = gpuRecords->cluster_stream_stats();
        stats.clusterPages = int(streamed.pages);
        stats.clusterResidentPages = int(streamed.residentPages);
        stats.clusterWantedPages = int(streamed.wantedPages);
        stats.clusterMissingPages = int(streamed.missingPages);
        stats.clusterRefusedPages = int(streamed.refusedPages);
        stats.clusterLoads = int(streamed.loads);
        stats.clusterEvictions = int(streamed.evictions);
        stats.clusterResidentBytes = static_cast<long long>(streamed.bytes);
        stats.clusterBudgetBytes = static_cast<long long>(gpuRecords->cluster_budget());
    }
    if (assets->texture_streaming())
        gpuRecords->want_textures(*assets, ctx.seenBy ? *ctx.seenBy : ctx.fr.cam, ctx.camPx.h);
}

// ---- the previous model matrices (M76 motion vectors) ----
// Gives every visible opaque item the model matrix its entity had the game frame before (ctx.prevRows[item.prevIdx]), from what the renderer
// keeps in `prevModels`; the item's own model (no motion of its own) when the entity is new, was not drawn in the frame before, the camera was cut
// (PostPlan::prevValid false) or the frame is not one of the game's (capture_world). Terrain nodes, impostor cards and foliage instances keep
// their model: a node or a card is not an entity of its own and the instances of a foliage share one, and they are static. A skinned item also
// has its joint palette kept (`prevPalettes`, same rules). Every camera of the frame sees the same previous matrix (the first one to ask moves
// the history on). Reads: ctx.opaque, ctx.postPlan.prevValid, ctx.fr.time, postSerial, framePost. Writes: ctx.prevRows, ctx.prevHistory,
// ctx.prevTime, item prevIdx, prevModels, prevPalettes, the game clock of the history.
void Renderer::Impl::fill_prev_models(DrawContext& ctx) {
    const bool kept = framePost;
    if (kept && prevModelsPruned != postSerial) {  // an entity not drawn in the frame before is forgotten
        prevModelsPruned = postSerial;
        std::erase_if(prevModels, [&](const auto& kv) { return kv.second.frame + 1 < postSerial; });
        std::erase_if(prevPalettes, [&](const auto& kv) { return kv.second.frame + 1 < postSerial; });
        std::erase_if(prevMorphs, [&](const auto& kv) { return kv.second.frame + 1 < postSerial; });
    }
    const bool useHistory = kept && ctx.postPlan.prevValid;
    const float now = ctx.fr.time;
    if (kept &&
        clockFrame !=
            postSerial) {  // the game time of the frame before, as the models: the first camera of the frame moves it on
        clockPrev = clockFrame + 1 == postSerial ? clockCur : now;
        clockCur = now;
        clockFrame = postSerial;
    }
    ctx.prevHistory = useHistory;
    ctx.prevTime = useHistory ? clockPrev : now;
    ctx.prevRows.clear();
    ctx.prevRows.reserve(ctx.opaque.size());
    for (MeshItem& mi : ctx.opaque) {
        Mat4 prev = mi.model;
        if (useHistory && mi.hasPrevModel) prev = mi.prevModel;  // a crowd agent: where it was a simulation step ago
        if (kept && mi.visible && !mi.foliage && !mi.terrain && !mi.impostor && !mi.entity.is_null()) {
            auto [it, fresh] = prevModels.try_emplace(mi.entity.bits());
            PrevModel& e = it->second;
            const std::uint32_t teleports = teleports_of(ctx.world, mi.entity);
            // New, not drawn in the frame before, or teleported: no motion of its own.
            if (fresh || e.frame + 1 < postSerial || e.teleports != teleports) {
                e.prev = e.cur = mi.model;
                e.teleports = teleports;
            } else if (e.frame + 1 ==
                       postSerial) {  // the first time this frame: last frame's model is the previous one
                e.prev = e.cur;
                e.cur = mi.model;
            }  // e.frame == postSerial: another item or camera of this frame, same history
            e.frame = postSerial;
            if (useHistory) prev = e.prev;
            if (mi.anim) keep_prev_palette(mi);
            // An entity whose parts blended morph targets in the frame before but none now (every weight back to 0) is still drawn with
            // the morph programs this frame, so the prepass reads the shape it had (upload_skin_palettes gives it an empty header and the
            // one of the frame before). Before build_batches: a morphed item is a batch of its own.
            // Not for a lightmapped item: it has no history to read (upload_skin_palettes skips it) and its programs have no morph twins; the
            // one frame of motion a weight going back to 0 leaves is dropped for it (a lightmapped entity that blends loses its lightmap in
            // render_scene, so it is the frame it gets its bake back).
            if (useHistory && !mi.morph && !mi.lm.mesh && mi.mesh && !prevMorphs.empty()) {
                const std::uint64_t bits = mi.entity.bits();
                for (auto pm = prevMorphs.lower_bound({bits, std::uintptr_t(0)});
                     pm != prevMorphs.end() && pm->first.first == bits && !mi.morph; ++pm) {
                    const PrevMorph& h = pm->second;
                    mi.morph =
                        (h.frame + 1 == postSerial && h.cur.count > 0) || (h.frame == postSerial && h.prev.count > 0);
                }
            }
        }
        mi.prevIdx = std::uint32_t(ctx.prevRows.size());
        ctx.prevRows.push_back(prev_model_rows(prev));
    }
}

// The motion of the 2D items of the world for the velocity image (M76-P1d): how far each vertex moved since the frame before, what the quad
// motion passes subtract from the vertices to know where they were. From the matrix each item says it was placed with (QuadItem::xform, set
// by QuadList::set_motion_source) and what the renderer keeps of it in `prevQuadOrigins`, with the rules of fill_prev_models: nothing for an
// owner that is new or was not drawn in the frame before, after a cut (PostPlan::prevValid false), or in a frame that is not one of the
// game's. A vertex `p` of the item was at `Mprev * Mnow^-1 * p`: with R the rotation and scale between the two frames that is
// `R * (p - o) + oPrev` (o, oPrev: the origin now and before), so its motion is `(oNow - oPrev) + (I - R) * (p - o)` (QuadItem::motion and
// ::turn; `turned` false when R is the identity, as for every item that only translates). A matrix that cannot be inverted (a scale of 0 on
// either frame) counts as a translation. Items with no owner (text) do not move by themselves. Every camera of the frame sees the same
// history (the first one to ask moves it on). Reads: ctx.fr.world, ctx.postPlan.prevValid, postSerial, framePost. Writes: QuadItem::motion,
// ::turn, ::turned, prevQuadOrigins.
void Renderer::Impl::fill_quad_motion(DrawContext& ctx) {
    const bool kept = framePost;
    if (kept && prevQuadsPruned != postSerial) {  // an owner not drawn in the frame before is forgotten
        prevQuadsPruned = postSerial;
        std::erase_if(prevQuadOrigins, [&](const auto& kv) { return kv.second.frame + 1 < postSerial; });
    }
    const bool useHistory = kept && ctx.postPlan.prevValid;
    for (QuadItem& it : ctx.fr.world.items) {
        it.motion = Vec3{};
        it.turned = false;
        if (!kept || it.motionKey == 0) continue;
        auto [entry, fresh] = prevQuadOrigins.try_emplace(it.motionKey);
        PrevQuadOrigin& q = entry->second;
        if (fresh || q.frame + 1 < postSerial) {  // new, or not drawn in the frame before: no motion of its own
            q.prev = q.cur = it.xform;
        } else if (q.frame + 1 == postSerial) {  // the first time this frame: last frame's matrix is the previous one
            q.prev = q.cur;
            q.cur = it.xform;
        }  // q.frame == postSerial: another item or camera of this frame, same history
        q.frame = postSerial;
        if (!useHistory) continue;
        it.motion = q.cur.translation() - q.prev.translation();
        // R = Lprev * Lcur^-1 on the 3x3 parts; skipped (a translation) when the two have the same 3x3 or either has no inverse.
        float lc[9], lp[9];
        float diff = 0.0f;
        for (int c = 0; c < 3; ++c)
            for (int r = 0; r < 3; ++r) {
                lc[c * 3 + r] = q.cur.at(c, r);
                lp[c * 3 + r] = q.prev.at(c, r);
                diff = std::max(diff, std::fabs(lc[c * 3 + r] - lp[c * 3 + r]));
            }
        if (diff <= 1.0e-6f) continue;
        // inverse of lc by cofactors (column-major: lc[c * 3 + r])
        auto m = [&](int r, int c) { return lc[c * 3 + r]; };
        const float c00 = m(1, 1) * m(2, 2) - m(1, 2) * m(2, 1), c01 = m(1, 2) * m(2, 0) - m(1, 0) * m(2, 2),
                    c02 = m(1, 0) * m(2, 1) - m(1, 1) * m(2, 0);
        const float det = m(0, 0) * c00 + m(0, 1) * c01 + m(0, 2) * c02;
        if (!(std::fabs(det) > 1.0e-12f)) continue;
        // The frame before's 3x3 with no inverse (a scale of 0 then) is a translation too: a vertex does not grow out of a point.
        const float detPrev = lp[0] * (lp[4] * lp[8] - lp[7] * lp[5]) - lp[3] * (lp[1] * lp[8] - lp[7] * lp[2]) +
                              lp[6] * (lp[1] * lp[5] - lp[4] * lp[2]);
        if (!(std::fabs(detPrev) > 1.0e-12f)) continue;
        const float id = 1.0f / det;
        float inv[3][3];  // [row][col]
        inv[0][0] = c00 * id;
        inv[0][1] = (m(0, 2) * m(2, 1) - m(0, 1) * m(2, 2)) * id;
        inv[0][2] = (m(0, 1) * m(1, 2) - m(0, 2) * m(1, 1)) * id;
        inv[1][0] = c01 * id;
        inv[1][1] = (m(0, 0) * m(2, 2) - m(0, 2) * m(2, 0)) * id;
        inv[1][2] = (m(0, 2) * m(1, 0) - m(0, 0) * m(1, 2)) * id;
        inv[2][0] = c02 * id;
        inv[2][1] = (m(0, 1) * m(2, 0) - m(0, 0) * m(2, 1)) * id;
        inv[2][2] = (m(0, 0) * m(1, 1) - m(0, 1) * m(1, 0)) * id;
        for (int c = 0; c < 3; ++c)
            for (int r = 0; r < 3; ++r) {
                float rot = 0.0f;  // (Lprev * inv)(r, c)
                for (int k = 0; k < 3; ++k) rot += lp[k * 3 + r] * inv[k][c];
                it.turn[c * 3 + r] = (r == c ? 1.0f : 0.0f) - rot;
            }
        it.turned = true;
    }
}

// The joint palettes of a skinned item for the motion vectors: the current frame's and the one before, one per skin of its Animator (at most
// kMaxSkinJoints joints each, as the palette the draw uploads). Same life rules as prevModels. The vectors keep their capacity from frame to
// frame: the palette of the frame before is the one the frame before last wrote over.
void Renderer::Impl::keep_prev_palette(const MeshItem& mi) {
    auto [it, fresh] = prevPalettes.try_emplace(mi.entity.bits());
    PrevPalette& p = it->second;
    auto snapshot = [&](std::vector<std::vector<Mat4>>& out) {
        out.resize(std::max<std::size_t>(1, mi.anim->skinPalettes.size()));
        for (std::size_t skin = 0; skin < out.size(); ++skin) {
            const std::vector<Mat4>& pal = palette_of(*mi.anim, int(skin));
            out[skin].assign(pal.begin(),
                             pal.begin() + std::ptrdiff_t(std::min<std::size_t>(pal.size(), kMaxSkinJoints)));
        }
    };
    if (fresh || p.frame + 1 < postSerial) {
        snapshot(p.cur);
        p.prev = p.cur;
    } else if (p.frame + 1 == postSerial) {
        std::swap(p.prev, p.cur);
        snapshot(p.cur);
    }
    p.frame = postSerial;
}

// The palette of skin `skin` as it was the frame before for a draw of `mi` (the current one when there is no history, after a cut or when the
// skin changed size). Only the first kMaxSkinJoints joints count, as in the palette the draw uploads.
const std::vector<Mat4>& Renderer::Impl::prev_palette(const DrawContext& ctx, const MeshItem& mi, int skin) const {
    const std::vector<Mat4>& cur = palette_of(*mi.anim, skin);
    if (mi.baked && mi.prevAnim)
        return palette_of(*mi.prevAnim, skin);  // a baked frame: the frame before is a table lookup, no history
    if (!ctx.prevHistory) return cur;
    const auto it = prevPalettes.find(mi.entity.bits());
    if (it == prevPalettes.end() || std::size_t(skin) >= it->second.prev.size()) return cur;
    const std::vector<Mat4>& prev = it->second.prev[std::size_t(skin)];
    return prev.size() == std::min<std::size_t>(cur.size(), kMaxSkinJoints) ? prev : cur;
}

// The previous joint palettes of the skinned draws the prepass makes with motion vectors, in one RGBA32F image (kPrevPaletteWidth texels a row;
// a palette is 3 texels a joint from `ctx.prevPalBase`, laid out like the current ones up to the last skin a part of the mesh uses). Done before the first pass of the
// frame, next to the instance buffers: an image cannot be written inside a pass. A GPU that cannot sample RGBA32F, and the draws past
// kPrevPaletteMaxRows rows, get no palette and their fragments write the sentinel (one warning). Reads: ctx.collectPrev, ctx.opaque,
// the histories. Writes: ctx.prevPalView, ctx.prevPalBase, Impl::prevPalTexels, warnedPrevPalette.
void Renderer::Impl::upload_prev_palettes(DrawContext& ctx) {
    static_assert(kPrevPaletteWidth == kLightTextureWidth, "the palette image has the light image's width and format");
    ctx.prevPalView = {};
    ctx.prevPalBase.clear();
    if (!ctx.collectPrev || !ctx.prevInst.id) return;
    const bool canSample = !noPaletteSampling && gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba32F).sample;
    const int rowCap = palette_row_cap(paletteRowCap, gpu.device().limits().maxImageSize2d);
    const std::size_t maxTexels = std::size_t(kPrevPaletteWidth) * std::size_t(rowCap);
    std::vector<float>& texels = prevPalTexels;
    texels.clear();
    bool clipped = false;
    // One run of palettes per visible skinned item, the skins of its Animator one after the other (skin s at skin_texel_offset from the first:
    // the instance carries the first, the part adds its skin's offset, fa_skin_info.x), all of them or none.
    // The layers of a Shells component (M111.5b) are copies of their entity's item with the same Animator: they read the run the first of them
    // wrote (an entity's items share its palettes), so 64 layers do not copy the palette 64 times.
    std::unordered_map<std::uint64_t, int> runOfEntity;
    // The agents of a crowd that show the same baked frame (MeshItem::baked) share the palettes of the frame before, written once per frame. The
    // run holds the skins up to `lastSlot`: an agent whose mesh uses a later skin (another model of the same skeleton) cannot read it.
    struct BakedRun {
        int first;
        int lastSlot;
    };
    std::unordered_map<const Animator*, BakedRun> runOfBaked;
    int padJoints = 0;  // the joints of the largest skin drawn (palette_rows)
    for (std::size_t i = 0; i < ctx.opaque.size(); ++i) {
        const MeshItem& mi = ctx.opaque[i];
        if (!mi.visible || !mi.anim) continue;
        bool skinned = false;
        for (const SubMesh& part : mi.mesh->parts) {
            skinned = skinned || part.skinVb.id;
            padJoints = std::max(padJoints, part.skinJoints);
        }
        if (!skinned) continue;
        if (mi.shell) {
            const auto shared = runOfEntity.find(std::uint64_t(mi.entity.bits()));
            if (shared != runOfEntity.end()) {
                ctx.prevPalBase[prev_palette_key(i)] = shared->second;
                continue;
            }
        }
        // Only the skins up to the last one a part of the mesh uses (the importer can add tens of rigid skins to a character: the ones past
        // it take no texels). The palettes keep the offsets of the current image (skin_texel_offset), so an unused skin before a used one still
        // has its place.
        int lastSlot = 0;
        for (const SubMesh& part : mi.mesh->parts)
            if (part.skinVb.id) lastSlot = std::max(lastSlot, skin_slot(*mi.anim, part.skin));
        if (mi.baked && mi.prevAnim) {
            const auto shared = runOfBaked.find(mi.prevAnim);
            if (shared != runOfBaked.end() && shared->second.lastSlot >= lastSlot) {
                ctx.prevPalBase[prev_palette_key(i)] = shared->second.first;
                continue;
            }
        }
        const int skins = lastSlot + 1;
        int lastOffset = 0;  // skin_texel_offset(lastSlot), summed once
        for (int sk = 0; sk < lastSlot; ++sk) lastOffset += skin_palette_texels(palette_of(*mi.anim, sk).size());
        const std::size_t first = texels.size() / 4,
                          total = std::size_t(lastOffset + skin_palette_texels(palette_of(*mi.anim, lastSlot).size()));
        if (!canSample || first + total > maxTexels) {
            clipped = true;
            continue;
        }
        texels.resize(texels.size() + total * 4);
        int offset = 0;
        for (int skin = 0; skin < skins; ++skin) {
            pack_palette_texels(prev_palette(ctx, mi, skin), texels.data() + (first + std::size_t(offset)) * 4);
            offset += skin_palette_texels(palette_of(*mi.anim, skin).size());
        }
        ctx.prevPalBase[prev_palette_key(i)] = int(first);
        if (mi.baked && mi.prevAnim)
            runOfBaked.insert_or_assign(mi.prevAnim,
                                        BakedRun{int(first), lastSlot});  // a longer run replaces a shorter one
        else
            runOfEntity.emplace(std::uint64_t(mi.entity.bits()), int(first));
    }
    if (clipped && !warnedPrevPalette) {
        warnedPrevPalette = true;
        if (canSample)
            FA_WARN("render",
                    "More than {} joints of skinned draws in one camera's frame: the motion vectors of the draws past "
                    "that count carry the "
                    "camera's motion only (temporal antialiasing and the upscalers reproject them from the depth, so a "
                    "moving "
                    "character smears). Hint: draw fewer skinned meshes per camera, or use models with fewer joints.",
                    rowCap * kPrevPaletteWidth / 3);
        else
            FA_WARN("render",
                    "This GPU cannot sample 32-bit float textures in the vertex stage, which the motion vectors of "
                    "skinned meshes need: they carry the camera's motion only (temporal antialiasing and the upscalers "
                    "reproject them from the depth, so a moving character smears). Hint: nothing to fix in the "
                    "project; update the graphics driver.");
    }
    if (texels.empty()) return;
    const int rows = palette_rows(texels.size() / 4, rowCap, 3 * padJoints);
    texels.resize(std::size_t(rows) * std::size_t(kPrevPaletteWidth) * 4, 0.0f);
    ctx.prevPalView = gpu.write_palette_image(rows, texels.data()).view;
}

int Renderer::Impl::DrawContext::skin_base(const Animator& a, int skin) const {
    const auto it = skinPalBase.find(skin_palette_key(a, skin));
    return it == skinPalBase.end() ? -1 : it->second;
}

void Renderer::Impl::DrawContext::place_gpu_skins(const render::GpuScene& scene, const std::vector<MeshItem>& items,
                                                  std::size_t first) {
    for (std::size_t i = first; i < items.size(); ++i) {
        const render::GpuSkinDraw* skin = items[i].gpuSkin;
        if (!skin) continue;
        gpuSkinView = scene.skin_view();
        gpuPrevSkinView = scene.skin_previous_view();
        // From the record's first texel, which its instance rows carry: the palettes of its skins one after another.
        for (int s = 0, offset = 0; skin->jointed && s < int(skin->shape.skinPalettes.size()); ++s) {
            skinPalBase[skin_palette_key(skin->shape, s)] = offset;
            offset += render::skin_palette_texels(render::palette_of(skin->shape, s).size());
        }
    }
}

int Renderer::Impl::DrawContext::morph_base(const MeshItem& mi, const SubMesh& part) const {
    if (mi.geoAnim) return plays_from_image(mi, part) ? kMorphPerInstance : -1;
    if (mi.gpuSkin) {
        const render::GpuSkinDraw::Morph* m = mi.gpuSkin->morph(&part);
        return m ? kMorphRelative + int(m->cur) : -1;
    }
    if (!mi.morph || morphBase.empty()) return -1;
    const auto it = morphBase.find({mi.entity.bits(), &part});
    return it == morphBase.end() ? -1 : it->second;
}

int Renderer::Impl::DrawContext::morph_prev_base(const MeshItem& mi, const SubMesh& part) const {
    if (mi.geoAnim) return plays_from_image(mi, part) ? kMorphPerInstance : -1;
    if (mi.gpuSkin) {
        const render::GpuSkinDraw::Morph* m = mi.gpuSkin->morph(&part);
        return m && prevHistory ? kMorphRelative + int(m->prev) : -1;
    }
    if (!mi.morph || morphPrevBase.empty()) return -1;
    const auto it = morphPrevBase.find({mi.entity.bits(), &part});
    return it == morphPrevBase.end() ? -1 : it->second;
}

namespace {
// Whether two picks blend the same targets by the same weights (the prepass then needs no header of the frame before).
bool same_morph(const render::MorphActive& a, const render::MorphActive& b) {
    if (a.count != b.count) return false;
    for (int i = 0; i < a.count; ++i)
        if (a.target[std::size_t(i)] != b.target[std::size_t(i)] ||
            a.weight[std::size_t(i)] != b.weight[std::size_t(i)])
            return false;
    return true;
}
}  // namespace

// The CURRENT joint palettes of every skinned item the job draws (opaque and blended, which the shadow passes read too), in one RGBA32F image:
// one palette of 3 texels per joint for each skin of each animator, from `ctx.skinPalBase`, the skins of an animator one after the other. Every pass
// of the job reads it (block fa_skin_common: view 30, sampler 11), so a skin of up to kMaxSkinJoints joints needs no vertex uniforms. Done
// before the first pass of the frame, next to the instance buffers: an image cannot be written inside a pass. A GPU that cannot sample RGBA32F
// in the vertex stage, and the palettes past kPrevPaletteMaxRows rows, get none: their draws are in bind pose (one warning). Reads: ctx.opaque,
// ctx.blended, the animators. Writes: ctx.skinPalView, ctx.skinPalBase, Impl::skinPalTexels, warnedSkinPalette.
// Morph targets (M108.1, morph.h): after the palettes, the header of every part an item draws blended (the targets it keeps of its weights,
// at most QualityLimits::maxActiveMorphTargets); ctx.morphBase has where. For a camera with motion vectors (ctx.collectPrev, a frame of the
// game) the weights of every visible opaque entity's parts go into prevMorphs too (the rules of prevModels), and where the history counts and
// they differ from the frame before's, that frame's header follows (ctx.morphPrevBase; a part that blends nothing now gets an empty header
// for it). Reads MeshItem::morphW and the parts' MorphData; writes morphNames, prevMorphs, warnedMorph, warnedMorphPrev.
void Renderer::Impl::upload_skin_palettes(DrawContext& ctx) {
    ctx.skinPalView = {};
    ctx.skinPalBase.clear();
    ctx.morphBase.clear();
    ctx.morphPrevBase.clear();
    ctx.geoBase.clear();
    const bool canSample = !noPaletteSampling && gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba32F).sample;
    const int rowCap = palette_row_cap(paletteRowCap, gpu.device().limits().maxImageSize2d);
    const std::size_t maxTexels = std::size_t(kPrevPaletteWidth) * std::size_t(rowCap);
    std::vector<float>& texels = skinPalTexels;
    texels.clear();
    bool clipped = false, any = false;
    int padJoints = 0;  // the joints of the largest skin drawn (palette_rows)
    for (const std::vector<MeshItem>* items : {&ctx.opaque, &ctx.blended}) {
        for (const MeshItem& mi : *items) {
            if (!mi.anim) continue;
            bool skinned = false;
            auto look = [&](const std::vector<SubMesh>& parts) {
                for (const SubMesh& part : parts) {
                    skinned = skinned || part.skinVb.id;
                    padJoints = std::max(padJoints, part.skinJoints);
                }
            };
            look(mi.mesh->parts);
            if (mi.lm.mesh) look(mi.lm.mesh->parts);
            if (!skinned) continue;
            any = true;
            // All the skins of the animator one after the other (the instance carries the first texel of skin 0's palette, the part adds
            // skin_texel_offset), all of them or none: an animator that does not fit is drawn in bind pose, whatever its skin.
            const int skins = int(std::max<std::size_t>(1, mi.anim->skinPalettes.size()));
            if (ctx.skinPalBase.count(skin_palette_key(*mi.anim, 0))) continue;
            const std::size_t first = texels.size() / 4, total = std::size_t(animator_palette_texels(*mi.anim));
            if (!canSample || first + total > maxTexels) {
                clipped = true;
                continue;
            }
            texels.resize(texels.size() + total * 4);
            std::size_t at = first;
            for (int skin = 0; skin < skins; ++skin) {
                pack_palette_texels(palette_of(*mi.anim, skin), texels.data() + at * 4);
                ctx.skinPalBase[skin_palette_key(*mi.anim, skin)] = int(at);
                at += std::size_t(skin_palette_texels(palette_of(*mi.anim, skin).size()));
            }
        }
    }
    // The morph headers, by (entity, part): the weights by the component's names (or the mesh's defaults), the largest ones kept.
    bool morphClipped = false, morphPrevClipped = false;
    render::morph_evict_names(morphNames, frameSerial, kMorphNameCacheMax);
    const int maxActive = std::clamp(quality.maxActiveMorphTargets, 1, kMorphMaxActive);
    const bool keepMorphs = ctx.collectPrev && framePost;
    // prevModels' rules: new, or not drawn in the frame before: the same weights before (no motion of their own); the first time this
    // frame: last frame's are the previous ones; again this frame (another camera or item): as it is.
    auto keep_morph = [&](PrevMorph& e, bool fresh, const render::MorphActive& now) {
        if (fresh || e.frame + 1 < postSerial) {
            e.prev = e.cur = now;
        } else if (e.frame + 1 == postSerial) {
            e.prev = e.cur;
            e.cur = now;
        }
        e.frame = postSerial;
    };
    // The header of a geometry cache that plays from the GPU: its two frames as two morph targets, and for the motion
    // vectors those of the game frame before.
    auto geo_header = [&](GeoAnim& a, bool opaque) {
        const bool keep = keepMorphs && opaque;
        if (keep && a.serial != postSerial) {
            a.before = a.serial != 0 && a.serial + 1 == postSerial ? a.shown : a.now;
            a.shown = a.now;
            a.serial = postSerial;
        }
        if (ctx.geoBase.count(&a)) return;
        const auto active = [](const GeoAnim::Pose& p) {
            render::MorphActive m;
            const bool two = p.a != p.b && p.alpha > 0.0f;
            m.count = two ? 2 : 1;
            m.target[0] = p.a;
            m.weight[0] = two ? 1.0f - p.alpha : 1.0f;
            m.target[1] = p.b;
            m.weight[1] = p.alpha;
            return m;
        };
        const bool moved = keep && ctx.prevHistory && !(a.before == a.now);
        const std::size_t own = std::size_t(morph_header_texels(2));
        const std::size_t first = texels.size() / 4, count = moved ? own * 2 : own;
        if (!canSample || first + count > maxTexels) {
            morphClipped = true;
            return;
        }
        texels.resize(texels.size() + count * 4);
        render::morph_pack_header(active(a.now), a.vertices, a.width, a.flags, texels.data() + first * 4);
        if (moved)
            render::morph_pack_header(active(a.before), a.vertices, a.width, a.flags,
                                      texels.data() + (first + own) * 4);
        ctx.geoBase[&a] = {int(first), moved ? int(first + own) : -1};
        any = true;
    };
    for (const std::vector<MeshItem>* items : {&ctx.opaque, &ctx.blended}) {
        for (const MeshItem& mi : *items) {
            if (mi.lm.mesh || !mi.mesh) continue;
            if (mi.geoAnim) {
                geo_header(*mi.geoAnim, items == &ctx.opaque);
                continue;
            }
            // The entities fill_prev_models keeps a model of (and only those): their weights for the motion vectors.
            const bool keep = keepMorphs && items == &ctx.opaque && mi.visible && !mi.foliage && !mi.terrain &&
                              !mi.impostor && !mi.entity.is_null();
            if (!mi.morph && !keep) continue;
            for (const SubMesh& part : mi.mesh->parts) {
                if (part.geoMotion) {
                    // A GeometryCache's moving part: its vertices are in place, so it blends nothing now and, in the frame
                    // before, one target of weight 1 that holds the way back (GeoCacheMeshes::motion).
                    GeoCacheMeshes* geo = assets->geo_caches_if_made();
                    if (!geo || !keep || !mi.morph || ctx.morphBase.count({mi.entity.bits(), &part})) continue;
                    if (!canSample || !geo->motion(part, postSerial, ctx.prevHistory)) continue;
                    render::MorphActive now, back;
                    back.count = 1;
                    back.weight[0] = 1.0f;
                    const std::size_t first = texels.size() / 4;
                    const std::size_t own = std::size_t(morph_header_texels(0));
                    const std::size_t count = own + std::size_t(morph_header_texels(1));
                    if (first + count > maxTexels) {
                        morphPrevClipped = true;
                        continue;
                    }
                    texels.resize(texels.size() + count * 4);
                    render::morph_pack_header(now, part.vertexCount, part.morphTexWidth, 0, texels.data() + first * 4);
                    render::morph_pack_header(back, part.vertexCount, part.morphTexWidth, 0,
                                              texels.data() + (first + own) * 4);
                    ctx.morphBase[{mi.entity.bits(), &part}] = int(first);
                    ctx.morphPrevBase[{mi.entity.bits(), &part}] = int(first + own);
                    any = true;
                    continue;
                }
                if (!part.morphView.id || !part.morph || part.morphTargets <= 0) continue;
                if (ctx.morphBase.count({mi.entity.bits(), &part})) continue;
                PrevMorph* hist = nullptr;
                bool fresh = false;
                if (keep) {
                    auto [it, added] =
                        prevMorphs.try_emplace({mi.entity.bits(), reinterpret_cast<std::uintptr_t>(&part)});
                    hist = &it->second;
                    fresh = added;
                }
                if (!mi.morph) {  // blends nothing (every weight 0) and is drawn with the plain programs: only the history
                    if (hist) {
                        morphActive.count = 0;
                        keep_morph(*hist, fresh, morphActive);
                    }
                    continue;
                }
                const MorphData& md = *part.morph;
                // The component's names, or the model's own order while they are empty (the weights follow MeshAsset::morphNames); the
                // choice is morph_pick_part's, the one the ray tracing scene makes too.
                render::MorphNameMap* map = mi.morphW ? &morphNames[{mi.entity.bits(), &md}] : nullptr;
                if (map) map->stamp = frameSerial;
                render::morph_pick_part(mi.morphW, mi.mesh->morphNames, md, part.morphTargets, maxActive, map,
                                        morphWeights, morphActive);
                // The weights of the frame before, where they differ (a weight that went back to 0 too: fill_prev_models drew the item
                // with the morph programs for it).
                const render::MorphActive* before = nullptr;
                if (hist) {
                    keep_morph(*hist, fresh, morphActive);
                    if (ctx.prevHistory && !same_morph(hist->prev, morphActive)) before = &hist->prev;
                }
                if (morphActive.count == 0 && !before) continue;
                any = true;
                const std::size_t first = texels.size() / 4;
                const std::size_t own = std::size_t(morph_header_texels(morphActive.count));
                if (!canSample || first + own > maxTexels) {
                    morphClipped = true;
                    continue;
                }
                if (before && first + own + std::size_t(morph_header_texels(before->count)) > maxTexels) {
                    // The shape fits but the header of the frame before does not: drawn with its own weights and no morph motion.
                    before = nullptr;
                    morphPrevClipped = true;
                }
                const std::size_t count = own + (before ? std::size_t(morph_header_texels(before->count)) : 0u);
                texels.resize(texels.size() + count * 4);
                render::morph_pack_header(morphActive, part.vertexCount, part.morphTexWidth, part.morphFlags,
                                          texels.data() + first * 4);
                ctx.morphBase[{mi.entity.bits(), &part}] = int(first);
                if (before) {
                    const std::size_t prevFirst = first + std::size_t(morph_header_texels(morphActive.count));
                    render::morph_pack_header(*before, part.vertexCount, part.morphTexWidth, part.morphFlags,
                                              texels.data() + prevFirst * 4);
                    ctx.morphPrevBase[{mi.entity.bits(), &part}] = int(prevFirst);
                }
            }
        }
    }
    if (morphClipped && !warnedMorph) {
        warnedMorph = true;
        if (canSample)
            FA_WARN(
                "render",
                "Too many skinned and morphed meshes in one camera's frame: the morph targets (and the frames of the "
                "geometry caches on the GPU) of the ones past what the palette image holds ({} texels, shared with the "
                "joint palettes; a morph header takes 1 + "
                "ceil(count "
                "/ 2) of them) are not blended (drawn in their base shape). Hint: draw fewer of them per camera, or "
                "lower "
                "QualityLimits.maxActiveMorphTargets.",
                maxTexels);
        else
            FA_WARN(
                "render",
                "This GPU cannot sample 32-bit float textures in the vertex stage, which morph targets need: meshes "
                "with morph targets are drawn in their base shape. Hint: nothing to fix in the project; update the "
                "graphics driver.");
    }
    if (morphPrevClipped && !warnedMorphPrev && canSample) {
        warnedMorphPrev = true;
        FA_WARN(
            "render",
            "The palette image of a camera ({} texels, shared by the skinned and the morphed meshes) holds the morph "
            "headers of this frame but not those of the frame before for every morphed mesh: the ones past it are "
            "blended, but their morph motion is missing from the motion vectors (temporal AA, motion blur). Hint: "
            "draw fewer skinned and morphed meshes per camera, or lower QualityLimits.maxActiveMorphTargets (a "
            "header takes 1 + ceil(count / 2) texels).",
            maxTexels);
    }
    if (clipped && !warnedSkinPalette) {
        warnedSkinPalette = true;
        if (canSample)
            FA_WARN("render",
                    "More than {} joints of skinned animators in one camera's frame: the animators past that count are "
                    "drawn in their bind pose. Hint: draw fewer skinned meshes per camera, or use models with fewer "
                    "joints.",
                    rowCap * kPrevPaletteWidth / 3);
        else
            FA_WARN("render",
                    "This GPU cannot sample 32-bit float textures in the vertex stage, which skinned meshes need: they "
                    "are drawn in their bind pose. Hint: nothing to fix in the project; update the graphics driver.");
    }
    if (!any || texels.empty()) return;
    const int rows = palette_rows(texels.size() / 4, rowCap, 3 * padJoints);
    texels.resize(std::size_t(rows) * std::size_t(kPrevPaletteWidth) * 4, 0.0f);
    ctx.skinPalView = gpu.write_palette_image(rows, texels.data()).view;
}

// The ripples of the water (M109 W2d, water_ripples.h) as one RGBA32F image (a texel per cell of the field, 16 rows of kLightTextureWidth), bound as the
// third material texture of the Water draws. Only when a Water of the job is drawn and the field holds waves; otherwise the draws' fa_w14.w is 0 and the
// white image is bound. Reads: waters (the field), ctx.waterDraws. Writes: ctx.rippleView, Impl::rippleTexels.
void Renderer::Impl::upload_water_ripples(DrawContext& ctx) {
    static_assert(kRippleCells * kRippleCells == kRippleTexelRows * kLightTextureWidth,
                  "the field fills whole rows of the palette image");
    ctx.rippleView = {};
    if (ctx.waterDraws.empty() || !waters.ripples_active()) return;
    if (noPaletteSampling || !gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba32F).sample) return;
    // The field is stepped once a frame (WaterRenderer::step_ripples) and every camera of the frame sees the same one: pack it for the first camera
    // that needs it. Impl::rippleTexels keeps the texels for the others (the image itself is one per camera: write_palette_image).
    if (rippleTexelsFrame != frameSerial || rippleTexels.empty()) {
        waters.ripple_field().pack(rippleTexels);
        rippleTexelsFrame = frameSerial;
    }
    ctx.rippleView = gpu.write_palette_image(kRippleTexelRows, rippleTexels.data()).view;
}

// ---- flatten quads into one vertex stream ----
// Reads: fr (world, debugWorld, screen, debugScreen quad lists, debugLines, camera clear colour), ctx.clearByQuad, targetW/H.
// Writes: `stream`, `instStream`, ctx.gClear / gWorld / gDebugWorld / gScreen / gDebugScreen, ctx.lineFirst, ctx.vbuf,
// ctx.vinst, ctx.vmotion (transient buffers), ctx.screenProj. With ctx.doQuadVel or doQuadReact the motion stream (quadMotionStream) has
// 4 floats per vertex of `stream`, and the quad items of the world have their motion (fill_quad_motion).
void Renderer::Impl::build_quad_stream(DrawContext& ctx) {
    Frame& fr = ctx.fr;
    const bool z01 = ctx.z01;
    const bool clearByQuad = ctx.clearByQuad;
    auto& gClear = ctx.gClear;
    auto& gWorld = ctx.gWorld;
    auto& gDebugWorld = ctx.gDebugWorld;
    auto& gScreen = ctx.gScreen;
    auto& gDebugScreen = ctx.gDebugScreen;
    auto& lineFirst = ctx.lineFirst;
    auto& vbuf = ctx.vbuf;
    stream.clear();
    instStream.clear();
    ctx.fxView = {};
    // The SpriteFx rows of every list, one table for the job (the flatten of each list writes the index of its items' rows into their vertices).
    SpriteFxStream fxStream;
    fxStream.capTexels = std::min(kSpriteFxMaxTexelCount,
                                  std::size_t(palette_row_cap(paletteRowCap, gpu.device().limits().maxImageSize2d)) *
                                      std::size_t(kSpriteFxWidth));
    // The per-vertex motion of the quad stream (M76-P1d): every flatten() of the stream appends to it, so it stays vertex for vertex with it.
    std::vector<float>* motion = ctx.doQuadVel || ctx.doQuadReact ? &quadMotionStream : nullptr;
    if (motion) {
        quadMotionStream.clear();
        fill_quad_motion(ctx);
    }
    if (clearByQuad) {
        // The camera's clear colour over its viewport: one opaque quad over the unit square, which the viewport maps to the
        // camera's rectangle (see main_pass).
        QuadList clearList;
        clearList.begin_item(0, 0, assets->white(), SamplerKind::Nearest);
        clearList.set_opaque();
        QuadEmitter em{clearList, Mat4::identity(), false, pack_color(fr.cam.clearColor), kModeTextured, 0};
        em.rect(0, 0, 1, 1, 0, 0, 1, 1);
        clearList.end_item();
        clearList.flatten(stream, gClear.batches, &instStream, motion, &fxStream);
    }
    if (assets->texture_streaming()) want_quad_textures(*assets, fr.cam, ctx.camPx.h, fr.world, fr.screen);
    fr.world.flatten(stream, gWorld.batches, &instStream, motion, &fxStream);
    fr.debugWorld.flatten(stream, gDebugWorld.batches, &instStream, motion, &fxStream);
    fr.screen.flatten(stream, gScreen.batches, &instStream, motion, &fxStream);
    fr.debugScreen.flatten(stream, gDebugScreen.batches, &instStream, motion, &fxStream);
    if (fxStream.clipped && !warnedSpriteFx) {
        warnedSpriteFx = true;
        FA_WARN(
            "render",
            "Too many things with SpriteFx effects in one camera's frame (sprites, Texts and UI widgets: more than {} "
            "texels "
            "of effect data). A Text takes 2 texels per glyph (twice that with an outline, glow or shadow, which draw "
            "each glyph in two passes), so long texts fill it fast. An item past that count is drawn with no effects "
            "at all. Hint: give fewer entities an active SpriteFx at once (an effect with amount 0 costs nothing), use "
            "fewer effects per entity, or put the effects on short Texts only.",
            fxStream.capTexels);
    }
    if (fxStream.texels.size() > 4) {
        const int rows =
            palette_rows(fxStream.texels.size() / 4, int(fxStream.capTexels / std::size_t(kSpriteFxWidth)));
        fxStream.texels.resize(std::size_t(rows) * std::size_t(kSpriteFxWidth) * 4, 0.0f);
        ctx.fxView = gpu.write_palette_image(rows, fxStream.texels.data()).view;
    }
    lineFirst = stream.size();
    stream.insert(stream.end(), fr.debugLines.begin(), fr.debugLines.end());

    if (!stream.empty()) {
        vbuf = gpu.acquire_transient(stream.size() * sizeof(Vertex2D));
        gpu::BufferWrite wd;
        wd.data = gpu::Range{stream.data(), stream.size() * sizeof(Vertex2D)};
        wd.buffer = vbuf;
        gpu.commands().write_buffer(wd);
    }
    if (!instStream.empty()) {
        ctx.vinst = gpu.acquire_transient(instStream.size() * sizeof(float));
        gpu::BufferWrite wd;
        wd.data = gpu::Range{instStream.data(), instStream.size() * sizeof(float)};
        wd.buffer = ctx.vinst;
        gpu.commands().write_buffer(wd);
    }
    if (motion && !quadMotionStream.empty()) {
        ctx.vmotion = gpu.acquire_transient(quadMotionStream.size() * sizeof(float));
        gpu::BufferWrite wd;
        wd.data = gpu::Range{quadMotionStream.data(), quadMotionStream.size() * sizeof(float)};
        wd.buffer = ctx.vmotion;
        gpu.commands().write_buffer(wd);
    }

    ctx.screenProj = Mat4::ortho(0, float(targetW), float(targetH), 0, -1000.0f, 1000.0f, z01);
}

// The 4th row of every instance matrix (render_internal.h, set_instance_extra): the first texel of the palette of its Animator's skin 0 in the
// image of upload_skin_palettes, the first texel of its previous palettes (the opaque items only, upload_prev_palettes) and its tint. Done after
// build_batches wrote the matrices and after both palette images gave their places, so it walks the items the way build_batches did: the
// visible items of each batch fill mainMats[mainFirst ..), the casters of each shadow view of a group fill shadowMats[run.first ..).
void Renderer::Impl::DrawContext::write_instance_rows() {
    const bool calm = scene_wind_field(world.settings(), double(world.time())).calm();
    auto fill = [&](Mat4& m, const std::vector<MeshItem>& items, std::size_t i, bool opaqueItems) {
        const MeshItem& mi = items[i];
        int prev = -1;
        if (opaqueItems && mi.anim) {
            const auto it = prevPalBase.find(prev_palette_key(i));
            if (it != prevPalBase.end()) prev = it->second;
        }
        if (mi.geoAnim) {  // the header of its own frames, where a skinned instance carries its palettes
            const auto it = geoBase.find(mi.geoAnim);
            if (it != geoBase.end()) {
                set_instance_extra(m, it->second.first, opaqueItems ? it->second.second : -1,
                                   pack_instance_tint(mi.tint));
                return;
            }
            set_instance_extra(m, -1, -1, pack_instance_tint(mi.tint));  // not placed: its first frame
            return;
        }
        // A plant with the wind channel (M111.2b) carries its wind values where a skinned instance carries its palettes: the programs that
        // move it (wind_level) read them, and no other program of such an instance reads those two places.
        if (!mi.anim && !mi.lm.mesh && mi.mesh && mi.mesh->hasWind && mi.mr)
            set_instance_extra(m, pack_instance_wind(*mi.mr, mi.windScale), pack_instance_tint(mi.tint));
        else
            set_instance_extra(m, mi.anim ? skin_base(*mi.anim, 0) : -1, prev, pack_instance_tint(mi.tint));
    };
    auto walk = [&](const std::vector<MeshItem>& items, std::vector<MeshBatch>& batches, bool opaqueItems) {
        // From the last batch back: the first batch of a shadow group casts for the whole group (its shadowEnd reaches past the next
        // batch), so it takes what the later ones found and no item is looked at twice.
        for (std::size_t bi = batches.size(); bi-- > 0;) {
            MeshBatch& b = batches[bi];
            const bool more = bi + 1 < batches.size();
            const std::size_t end = more ? batches[bi + 1].rep : items.size();
            if (more && end < b.shadowEnd) b.sways = b.sways || batches[bi + 1].sways;
            for (std::size_t i = b.rep; i < end && !b.sways; ++i) b.sways = wind_moves(items[i], calm);
        }
        for (std::size_t bi = 0; bi < batches.size(); ++bi) {
            const MeshBatch& b = batches[bi];
            const std::size_t end = bi + 1 < batches.size() ? batches[bi + 1].rep : items.size();
            if (b.gpu) continue;  // its rows are the culling kernel's: mainFirst and its runs name the rows of others
            std::size_t k = b.mainFirst;
            for (std::size_t i = b.rep; i < end; ++i)
                if (items[i].visible && k < mainMats.size()) fill(mainMats[k++], items, i, opaqueItems);
            for (std::uint32_t ri = 0; ri < b.runCount; ++ri) {
                const ShadowRun& r = shadowRuns[b.runFirst + ri];
                std::size_t s = r.first;
                for (std::size_t i = b.rep; i < b.shadowEnd; ++i)
                    if (items[i].casts && ((items[i].castMask >> r.view) & 1u) && s < shadowMats.size())
                        fill(shadowMats[s++], items, i, opaqueItems);
            }
        }
    };
    walk(opaque, opaqueBatches, true);
    walk(blended, blendedBatches, false);
    if (!vsm) return;
    for (std::size_t k = 0; k < vsmJob->refs.size() && k < vsmJob->mats.size(); ++k) {
        const render::VsmRef& ref = vsmJob->refs[k];
        fill(vsmJob->mats[k], ref.list == 0 ? opaque : blended, ref.item, ref.list == 0);
    }
}

// ---- instance data: one model matrix per drawn mesh, written before any pass binds the buffers ----
// The matrices come from build_batches; the palettes (the previous ones, then the current ones) get their places in their images, then every
// instance's 4th row is written (DrawContext::write_instance_rows), and only then are the buffers uploaded.
// Reads: ctx.mainMats, ctx.shadowMats, ctx.mainExtraData, ctx.shadowExtraData. Writes: ctx.mainMats and shadowMats (the 4th rows), ctx.mainInst,
// ctx.shadowInst, ctx.mainExtra, ctx.shadowExtra (transient GPU buffers).
void Renderer::Impl::upload_instances(DrawContext& ctx) {
    static_assert(sizeof(Mat4) == kMeshInstanceBytes, "an instance is one Mat4");
    auto upload = [&](const void* data, std::size_t bytes) {
        if (bytes == 0) return gpu::Buffer{};
        gpu::Buffer buf = gpu.acquire_transient(bytes);
        gpu::BufferWrite wd;
        wd.data = gpu::Range{data, bytes};
        wd.buffer = buf;
        gpu.commands().write_buffer(wd);
        return buf;
    };
    ctx.prevInst = upload(ctx.prevMats.data(), ctx.prevMats.size() * kPrevModelBytes);
    if (mesh3d_on()) {
        upload_prev_palettes(ctx);
        upload_skin_palettes(ctx);
        upload_water_ripples(ctx);
    }
    ctx.write_instance_rows();
    ctx.mainInst = upload(ctx.mainMats.data(), ctx.mainMats.size() * kMeshInstanceBytes);
    ctx.shadowInst = upload(ctx.shadowMats.data(), ctx.shadowMats.size() * kMeshInstanceBytes);
    ctx.mainExtra = upload(ctx.mainExtraData.data(), ctx.mainExtraData.size() * sizeof(float));
    ctx.shadowExtra = upload(ctx.shadowExtraData.data(), ctx.shadowExtraData.size() * sizeof(float));
    if (ctx.tint.plan.on)
        ctx.tint.plan.instances =
            upload(ctx.tint.plan.instanceData.data(), ctx.tint.plan.instanceData.size() * kMeshInstanceBytes);
    if (ctx.vsm) {
        render::VsmJob& job = *ctx.vsmJob;
        job.inst = upload(job.mats.data(), job.mats.size() * kMeshInstanceBytes);
        job.extraBuf = upload(job.extra.data(), job.extra.size() * sizeof(float));
        job.quadBuf = upload(job.quads.data(), job.quads.size() * sizeof(float));
    }
}

// ---- both eyes in one pass (M124, docs/design/XR.md) ----
std::string Renderer::Impl::one_pass_block(const DrawContext& ctx, const World& world) {
    if (stereoView->passes == render::StereoPasses::Two) return "xr.stereo is \"twoPass\"";
    if (!gpu.device().features().clipDistance)
        return "this graphics backend has no one-pass path (OpenGL, GLES3, WebGL2 and a Vulkan GPU "
               "without shaderClipDistance draw two passes)";
    if (!ctx.fr.wantWorld || !ctx.doMainPass) return "the camera draws no world";
    if (ctx.partial || !ctx.clearByLoad) return "the camera does not clear the whole picture";
    if (stereoView->depth == render::EyeDepth::Prepass) return "xr.depthLayer \"prepass\" draws the depth of each eye";
    if (ctx.doPrepass) return "an effect reads the depth of the scene (a depth prepass is drawn)";
    // The first eye's plans answer for both, except what is each camera's own: one eye can be under water and the other not.
    if (postfx3d_on() && (!qualityOn || quality.waterDepth) &&
        make_underwater_plan(world, stereoFrame->eyes[1], ctx.fr.cam.postStack.get(), ctx.fr.linear, true, &waterCache)
            .any())
        return "an eye is under water (the underwater view reads the depth of the scene)";
    // The sun can be in the margin of the right eye alone (each eye sees further to its own side), and the job of that eye
    // gathers no lights in one pass.
    if (const auto& stack = ctx.fr.cam.postStack; stack && !ctx.fr.cam.studio && !ctx.lights.empty()) {
        Vec3 sun;
        if (sun_of(ctx.lights[0], sun) && make_fog_plan(stereoFrame->eyes[1], *stack, ctx.fr.linear, &sun).shafts)
            return "the sun shafts of an eye read the depth of the scene";
    }
    if (ctx.xmit.want) return "a glass or water material reads the picture behind it";
    if (count_scene_readers(ctx.gWorld.batches) > 0) return "2D draws read the picture drawn so far (fa_scene_color)";
    if (ctx.doCoverage) return "a sprite outline needs a coverage pass";
    if (debugView != DebugView::None) return "a render debug view is on";
    const int w = gameTarget.w, h = gameTarget.h;
    if (w < 1 || h < 1) return "there is no game image";
    if (2 * w > gpu.device().limits().maxImageSize2d)
        return "the two eyes side by side are wider than the largest texture of this GPU";
    const bool fits = stereoWide.color.id && stereoWide.w == 2 * w && stereoWide.h == h &&
                      stereoWide.samples == gameTarget.samples && stereoWide.format.color == gameTarget.format.color;
    if (!fits) {
        destroy_target(gpu.device(), stereoWide);
        TargetDesc d;
        d.label = "eyes-wide";
        d.width = 2 * w;
        d.height = h;
        d.colorFormat = gameTarget.format.color;
        d.samples = gameTarget.samples;
        d.resolveAsColor = true;
        d.depthFormat = kSceneDepthFormat;
        stereoWide = make_target(gpu.device(), d);
        if (!stereoWide.valid(gpu.device())) {
            destroy_target(gpu.device(), stereoWide);
            return "the image of both eyes side by side could not be made";
        }
    }
    return {};
}

void Renderer::Impl::upload_stereo_instances(DrawContext& ctx) {
    const auto upload = [&](const void* data, std::size_t bytes) {
        if (bytes == 0) return gpu::Buffer{};
        gpu::Buffer buf = gpu.acquire_transient(bytes);
        gpu::BufferWrite wd;
        wd.data = gpu::Range{data, bytes};
        wd.buffer = buf;
        gpu.commands().write_buffer(wd);
        return buf;
    };
    std::vector<Mat4> mats;
    mats.reserve(ctx.mainMats.size() * 2);
    for (const Mat4& m : ctx.mainMats) mats.insert(mats.end(), 2, m);
    ctx.stereoInst = upload(mats.data(), mats.size() * kMeshInstanceBytes);
    // The material params of the instances: each batch's block at twice its offset.
    std::vector<float> extra(ctx.mainExtraData.size() * 2, 0.0f);
    for (const std::vector<MeshBatch>* list : {&ctx.opaqueBatches, &ctx.blendedBatches}) {
        for (const MeshBatch& b : *list) {
            const std::size_t n = std::size_t(b.instanceVec4) * 4;
            for (std::size_t i = 0; n > 0 && i < b.mainCount; ++i) {
                const std::size_t from = b.mainExtra + i * n, to = 2 * std::size_t(b.mainExtra) + 2 * i * n;
                if (from + n > ctx.mainExtraData.size() || to + 2 * n > extra.size()) break;
                std::copy_n(ctx.mainExtraData.data() + from, n, extra.data() + to);
                std::copy_n(ctx.mainExtraData.data() + from, n, extra.data() + to + n);
            }
        }
    }
    ctx.stereoExtra = upload(extra.data(), extra.size() * sizeof(float));
}

// ---- the projected decals of the view (M73.5b) ----
// The Decals of the world that can touch this view: active, their box inside the camera frustum, in drawing order (SortOrder, then the
// world's order), at most kMaxDecals (the first in the world's order; the rest counts in stats.decalsDropped and is warned once). Also the
// paths of every texture the active Decals name, for the atlas (a decal turning into view must not rebuild it). Nothing for a job that draws
// no mesh, a studio camera or a view that does not draw the world.
// Reads: world, ctx.fr, ctx.opaque / ctx.blended. Writes: ctx.decals, ctx.decalPaths, stats.decalsDropped, warnedDecalCap.
void Renderer::Impl::collect_decals(DrawContext& ctx) {
    ctx.decals.clear();
    ctx.decalPaths.clear();
    const Frame& fr = ctx.fr;
    if (!fr.wantWorld || fr.cam.studio || (ctx.opaque.empty() && ctx.blended.empty() && !gpu_meshes())) return;
    World& world = ctx.world;
    std::set<std::string> paths;
    int dropped = 0;
    static const Vec3 kLo{-0.5f, -0.5f, -0.5f}, kHi{0.5f, 0.5f, 0.5f};
    world.each<Decal>([&](Entity e, Decal& d) {
        if (!entity_active(world, e)) return;
        for (const std::string* p : {&d.albedo, &d.normal}) {
            if (p->empty()) continue;
            if (paths.size() < render::kMaxDecalTextures) {
                paths.insert(decal_path_key(*p));
            } else if (!warnedDecalPaths && !paths.count(decal_path_key(*p))) {
                warnedDecalPaths = true;
                FA_WARN("render",
                        "The Decals of the world name more than {} different textures: the ones past that are not in "
                        "the atlas and "
                        "their decals are not drawn. Hint: share textures between decals or use fewer of them.",
                        render::kMaxDecalTextures);
            }
        }
        if (std::binary_search(ctx.composedDecals.begin(), ctx.composedDecals.end(), e.bits()))
            return;  // it is in a terrain's ground texture
        const Mat4 m = world.world_matrix(e);
        if (!box_in_frustum(fr.cam.viewProj, ctx.z01, kLo, kHi, m)) return;
        if (ctx.decals.size() >= std::size_t(render::kMaxDecals)) {
            ++dropped;
            return;
        }
        ctx.decals.push_back(DecalItem{m, &d});
    });
    std::stable_sort(ctx.decals.begin(), ctx.decals.end(),
                     [](const DecalItem& a, const DecalItem& b) { return a.decal->sortOrder < b.decal->sortOrder; });
    ctx.decalPaths.assign(paths.begin(), paths.end());
    stats.decalsDropped += dropped;
    if (dropped > 0 && !warnedDecalCap) {
        warnedDecalCap = true;
        FA_WARN("render",
                "More than {} Decals are in view: the first {} (in the order of the world) are drawn and the rest are "
                "left out. Hint: remove "
                "decals that have faded, or give them a Lifetime; stats.decalsDropped counts them.",
                render::kMaxDecals, render::kMaxDecals);
    }
}

// ---- the lights of the view: the light table and the clusters, in the data texture ----
// Clustered forward lighting (light_clusters.h): the table of ctx.lights (directional first, then the local lights by relevance) and,
// when there are local lights, the clusters of the view with each one's list of lights, are packed into one RGBA32F image that the
// mesh fragment shader reads (shaders/light_data.glsl). The build is a deterministic job (the same lists for any number of threads).
// Reads: ctx.lights, ctx.fr.cam, ctx.camPx, ctx.opaque / ctx.blended (nothing is built for a job that draws no mesh), gpu. Writes:
// ctx.lightView, the fa_cl_* fields of ctx.fuScene, stats.lightClusters / lightClusterEntries / lightClusterClipped / lightMaxPerCluster.
void Renderer::Impl::upload_lights(DrawContext& ctx) {
    const std::vector<LightData>& lights = ctx.lights;
    const Frame& fr = ctx.fr;
    // The "no clusters" value first, so every early return leaves a valid one (fuScene starts zeroed, which is not: the shader would
    // look up a cluster of a grid with no tiles). A view with no local lights keeps it too.
    ctx.fuScene.fa_cl_info[0] = -1.0f;
    ctx.fuScene.fa_cl_info[1] = ctx.fuScene.fa_cl_info[2] = ctx.fuScene.fa_cl_info[3] = 0.0f;
    ctx.fuScene.fa_counts[1] = 0.0f;
    ctx.fuScene.fa_ambient[3] = 0.0f;  // the light table's stride: 0 = 4 texels per light
    for (int c = 0; c < 4; ++c) {
        ctx.fuScene.fa_gi[c] = 0.0f;  // no realtime GI grid (its records come with the table, below)
        ctx.fuScene.fa_pv[c] = 0.0f;  // no ProbeVolume (likewise)
    }
    // The records of the ready realtime GI grids (renderer_gi.cpp): packed after everything else, so a frame without one is unchanged.
    const GiSystem& gis = probes.gi;
    const int giCount = int(gis.records.size() / std::size_t(kGiRecordFloats));
    // The roof map of the weather look rides in the same texture (fa_weather3), so a frame with one goes on even with no light.
    const bool haveCover = fr.coverActive;
    // The page tables of the virtual textures the job draws ride in it too.
    vt_plan_job(ctx);
    if ((lights.empty() && ctx.decals.empty() && giCount == 0 && !haveCover && ctx.vtUse.empty() &&
         !probes.pv.active() && !ctx.ground) ||
        (ctx.opaque.empty() && ctx.blended.empty() && !gpu_meshes()) || ctx.camPx.w < 1 || ctx.camPx.h < 1)
        return;
    int directional = 0;
    while (directional < int(lights.size()) && lights[std::size_t(directional)].rank < 2) ++directional;
    // Both eyes in one pass read one set of clusters: those of the frustum that holds what both see.
    const bool shared = ctx.plan.eye >= 0 && one_pass_frame();
    const CameraInfo& view = shared ? stereoFrame->cull : fr.cam;
    ClusterCamera cam;
    cam.viewProj = view.viewProj;
    cam.position = view.position;
    cam.forward = view.forward;
    cam.widthPx = ctx.camPx.w;
    cam.heightPx = ctx.camPx.h;
    // The depth range of the view along its forward axis: the camera's near and far planes, found by unprojecting the middle of the
    // screen (an orthographic camera's range starts behind it; the clusters start a centimetre in front).
    {
        const Vec4 n = view.queryInvViewProj * Vec4{0, 0, -1, 1}, f = view.queryInvViewProj * Vec4{0, 0, 1, 1};
        auto depth_of = [&](const Vec4& p) {
            if (!(std::fabs(p.w) > 1e-12f)) return -1.0f;
            const Vec3 w{p.x / p.w, p.y / p.w, p.z / p.w};
            return dot(view.forward, w - view.position);
        };
        cam.nearDepth = std::max(depth_of(n), 0.01f);
        cam.farDepth = depth_of(f);
        if (!(cam.farDepth > cam.nearDepth)) cam.farDepth = cam.nearDepth * 10000.0f;
    }
    ClusterLists lists;
    // The decals of the view: their textures in the atlas, their records and boxes (nothing when none can be drawn).
    DecalPack decalPack;
    if (!ctx.decals.empty()) {
        // No atlas (every texture failed, or the GPU could not make it) is not "no decals": the atlas then holds no tile, a decal with an
        // albedo is skipped (counted in decalsDropped) and a decal with only a tint is still drawn.
        if (!ctx.decalPaths.empty()) ensure_decal_atlas(ctx.decalPaths, fr.linear);
        std::vector<DecalBox> boxes;
        int skipped = 0;
        make_decal_records(ctx.decals, fr.linear, decalPack, boxes, skipped);
        stats.decalsDropped += skipped;
        if (!decalPack.records.empty())
            build_decal_clusters(cam, make_cluster_grid(cam.widthPx, cam.heightPx, cam.nearDepth, cam.farDepth), boxes,
                                 decalPack.lists);
    }
    const bool haveDecals = !decalPack.records.empty();
    const bool clustered = int(lights.size()) > directional || haveDecals;
    if (clustered) {
        std::vector<LightSphere> spheres(lights.size());
        for (std::size_t i = std::size_t(directional); i < lights.size(); ++i)
            spheres[i] =
                LightSphere{lights[i].pos.x, lights[i].pos.y, lights[i].pos.z,
                            lights[i].pos.w + lights[i].extent};  // an area light's range counts from its surface
        build_light_clusters(cam, make_cluster_grid(cam.widthPx, cam.heightPx, cam.nearDepth, cam.farDepth), spheres,
                             lists);
        stats.lightClusters += lists.grid.clusters();
        stats.lightClusterEntries += int(lists.indices.size());
        stats.lightClusterClipped += int(lists.clippedEntries);
        stats.lightMaxPerCluster = std::max(stats.lightMaxPerCluster, int(lists.maxPerCluster));
        if (lists.clippedEntries > 0 && !warnedClusterClipped) {
            warnedClusterClipped = true;
            FA_WARN(
                "render",
                "{} light-list entries were left out: a cluster of the view holds at most {} lights and a view at most "
                "{} entries in all, so some pixels miss lights. Hint: give the lights a smaller range or use fewer "
                "lights "
                "that overlap; stats.lightClusterClipped counts them.",
                lists.clippedEntries, kMaxLightsPerCluster, kMaxClusterIndices);
        }
    }
    if (haveDecals) {
        stats.decals += int(decalPack.records.size());
        stats.decalClusterClipped += int(decalPack.lists.clippedEntries);
        if (decalPack.lists.clippedEntries > 0 && !warnedDecalClipped) {
            warnedDecalClipped = true;
            FA_WARN("render",
                    "{} decal-list entries were left out: a cluster of the view holds at most {} decals and a view at "
                    "most {} entries in all, "
                    "so some pixels miss decals. Hint: use fewer decals that overlap, or make them smaller; "
                    "stats.decalClusterClipped counts "
                    "them.",
                    decalPack.lists.clippedEntries, kMaxDecalsPerCluster, kMaxDecalIndices);
        }
        ctx.decalView = decal_view_or(ctx.white->view);
    }
    // The shadow records of the point and spot lights that got maps this frame (local_shadows.h): where each tile is in the atlas, its
    // matrix and its depth convention.
    std::vector<LocalShadowRecord> records;
    // What a record says of its light, whether its shadow is in tiles or in pages.
    const auto record_of = [](const LightData& ld, int index) {
        LocalShadowRecord rec;
        rec.light = index;
        rec.fade = std::max(ld.shadow.distance, 0.0f);
        rec.filter = ld.shadow.filter;
        // A negative softness is an area light's emitter size in metres (fa_shadow_filter: PCSS sizes the penumbra by the
        // emitter over the distance to the blocker); otherwise the tangent of the light's angular size.
        rec.softness = ld.shadow.emitter > 0.0f
                           ? -ld.shadow.emitter * std::clamp(ld.shadow.softness, 0.0f, 10.0f) - 1e-4f
                           : std::tan(0.05f * std::clamp(ld.shadow.softness, 0.0f, 10.0f));
        rec.bias = std::clamp(ld.shadow.bias, 0.0f, 1.0f);
        rec.normalBias = std::clamp(ld.shadow.normalBias, 0.0f, 1.0f);
        return rec;
    };
    if (ctx.vsm) {
        // The lights in pages: their place in the marks is their place in the job.
        render::vsm_light_tables(*vsm, *ctx.vsmJob, debugView == DebugView::ShadowPages);
        const render::VsmJob& job = *ctx.vsmJob;
        for (std::size_t i = 0; i < job.lights.size(); ++i) {
            const render::VsmJobLight& l = job.lights[i];
            LocalShadowRecord rec = record_of(lights[std::size_t(l.index)], l.index);
            rec.kind = l.cube ? 4 : 3;
            render::PagedShadow& p = rec.paged;
            p.levelBias = l.bias;
            p.markSlot = int(i);
            p.nearPlane = l.faces[0].nearPlane;
            p.farPlane = l.faces[0].farPlane;
            p.tanHalf = l.faces[0].tanHalf;
            p.right = l.faces[0].right;
            p.up = l.faces[0].up;
            p.forward = l.faces[0].forward;
            for (int f = 0; f < l.faceCount; ++f) {
                const std::size_t at = std::size_t(f);
                p.faces[at] = {l.finest[at], l.finestCap,
                               l.finest[at] >= 0 ? job.tables.data() + l.tableAt[at] : nullptr, l.tableCount[at]};
            }
            records.push_back(std::move(rec));
        }
    } else if (ctx.doShadows && ctx.shadowSample.color.id) {
        const int aw = ctx.shadowSample.w, ah = ctx.shadowSample.h;
        const float tu = 1.0f / float(aw), tv = 1.0f / float(ah);
        for (const render::LocalShadowLight& l : ctx.localPlan.lights) {
            const LightData& ld = lights[std::size_t(l.light)];
            LocalShadowRecord rec = record_of(ld, l.light);
            rec.kind = l.cube ? 2 : 1;
            for (int f = 0; f < l.tiles; ++f) {
                const std::size_t slot = std::size_t(l.firstTile + f);
                const render::ShadowTile& tile = ctx.atlas.tiles[slot];
                const render::LocalTileFit& fit = ctx.localFits[slot - std::size_t(ctx.sunViews)];
                LocalShadowTileRecord t;
                t.sample = render::local_sample_matrix(fit, tile, aw, ah, gpu.is_gl());
                const Vec4 r = render::shadow_tile_rect(tile, aw, ah, gpu.is_gl());
                t.rect = Vec4{r.x + tu, r.y + tv, r.z - tu, r.w - tv};
                t.nearPlane = fit.nearPlane;
                t.farPlane = fit.farPlane;
                t.texelCoef = fit.texelCoef;
                rec.tiles.push_back(t);
            }
            records.push_back(std::move(rec));
        }
    }
    LightTexture& tex = lightScratch;  // its texels are kept: nothing is allocated for them in a still frame
    pack_light_texture(lights, directional, cam, clustered ? &lists : nullptr, tex,
                       records.empty() ? nullptr : &records, haveDecals ? &decalPack : nullptr,
                       giCount > 0 ? gis.records.data() : nullptr, giCount, haveCover ? fr.cover : nullptr);
    ctx.localShadowBase = tex.shadowBase;
    ctx.pageTableBase = ctx.vsm && ctx.vsmJob->sun
                            ? append_page_table(*vsm, *ctx.vsmJob, debugView == DebugView::ShadowPages, tex)
                            : -1;
    // The ProbeVolumes of the view, after everything else (mesh_common.glsl: fa_pv).
    volumeRegion_.clear();
    const DVec3& origin = ctx.world.origin();
    const int volumes = probes.pv.view_region(view.position, origin.x, origin.y, origin.z, fr.giCapture, volumeRegion_);
    const std::size_t volumeBase = volumes > 0 ? append_light_region(tex, volumeRegion_) : 0;
    // Last: the page tables of the virtual textures start on a row of their own.
    render::append_vt_tables(ctx.vtUse, assets->virtual_textures().cache(), tex);
    if (ctx.ground) grounds.append(tex.texels, tex.height);
    // A view with pages, volumes or virtual textures keeps its image from frame to frame, so a still one uploads nothing (the
    // page table alone is 200 KB, the tables of a big ProbeVolume more).
    const bool kept = ctx.vsm || volumes > 0 || !ctx.vtUse.empty() || ctx.ground;
    ctx.lightView = (kept ? gpu.write_kept_light_image(tex.height, tex.texels.data())
                          : gpu.write_light_image(tex.height, tex.texels.data()))
                        .view;
    ctx.fuScene.fa_counts[1] = tex.uniforms.decalBase;
    mesh_fa_mesh_fs_params_t& fu = ctx.fuScene;
    fu.fa_ambient[3] =
        float(tex.stride);  // texels per light (light_data.glsl: fa_light_base); fa_counts.y is the decal region
    if (tex.giBase >= 0) {
        // The grids' records (mesh_common.glsl fa_gi): a face of a grid's own capture (Frame::giCapture) sees the grid's light times its bounce.
        fu.fa_gi[0] = float(tex.giBase);
        fu.fa_gi[1] = float(giCount);
        fu.fa_gi[2] = fr.giCapture ? 1.0f : 0.0f;
    }
    if (volumes > 0) {
        fu.fa_pv[0] = float(volumeBase);
        fu.fa_pv[1] = float(volumes);
        fu.fa_pv[2] = debugView == DebugView::ProbeVolumes ? 1.0f : 0.0f;
    }
    if (tex.coverBase >= 0) {
        // The roof map (mesh_common.glsl fa_shelter): the first texel of the region and the window's lowest cell.
        fu.fa_weather3[0] = float(tex.coverBase);
        fu.fa_weather3[1] = float(fr.coverOx);
        fu.fa_weather3[2] = float(fr.coverOz);
    }
    const ClusterUniforms& u = tex.uniforms;
    for (int c = 0; c < 4; ++c) {
        fu.fa_cl_vpx[c] = u.vpx[c];
        fu.fa_cl_vpy[c] = u.vpy[c];
        fu.fa_cl_vpw[c] = u.vpw[c];
        fu.fa_cl_fwd[c] = u.fwd[c];
        fu.fa_cl_grid[c] = u.grid[c];
        fu.fa_cl_info[c] = u.info[c];
    }
}

// ---- shadows from every light (M125.3b, rayTracing.localShadows "many", docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md) ----

bool Renderer::Impl::rt_many_ready() {
    if (!gpu.has_device()) return false;
    for (const char* kernel : {"rt_many_gather", "rt_many_shade", "rt_many_pack"}) {
        if (render::rt_effect_kernel_ready(gpu.device().backend(), kernel)) continue;
        rtManyFrame.why = std::string("this graphics backend has no code for the kernel ") + kernel;
        if (!rtWarnedMany) {
            rtWarnedMany = true;
            FA_WARN(
                "render",
                "rayTracing.localShadows is \"many\" but {}: the lights keep their shadow maps and the other traced "
                "shadows. Hint: set rayTracing.localShadows to \"traced\" to silence this.",
                rtManyFrame.why);
        }
        return false;
    }
    return true;
}

// The maps of the local lights the reservoirs light are drawn only for a receiver that keeps the raster loop: a blended
// mesh, the transmissive and subsurface draws, a part rt_many_takes refuses. The volumetric fog's march reads them too.
// A caster the rays do not see casts no shadow from these lights.
void Renderer::Impl::rt_many_skip_maps(DrawContext& ctx) {
    if (!ctx.rtShadow.many->ran || !rtScene.tlas().valid() || !rtEffects.failure().empty() || !ctx.blended.empty() ||
        ctx.xmit.want || ctx.sssOn)
        return;
    for (const MeshItem& it : ctx.opaque) {
        if (!it.visible || !it.mr->receiveShadows || !it.mesh) continue;
        for (const SubMesh& part : it.lm.mesh ? it.lm.mesh->parts : it.mesh->parts)
            if (!rt_many_takes(it, part, false, ctx.fr.linear)) return;
    }
    ctx.rtLocal.skipView.assign(ctx.viewProj.size(), 0);
    for (const render::LocalShadowLight& l : ctx.localPlan.lights) {
        const LightData& ld = ctx.lights[std::size_t(l.light)];
        if (!ld.looped && !(ctx.postPlan.vol.on && ld.volumetric > 0.0f))
            for (int f = 0; f < l.tiles; ++f) ctx.rtLocal.skipView[std::size_t(l.firstTile + f)] = 1;
    }
}

// The reservoir passes of the camera that has the scene's meshes: gather (candidates from the world grid and the
// reservoir of the frame before), shade (neighbours, the shadow rays), the denoiser on the diffuse and the specular
// light, and the pack pass whose image takes ctx.rtShadow.img's place. A pass the device refuses leaves what was there.
void Renderer::Impl::rt_many_passes(DrawContext& ctx, ResourceId& shadowRes, ResourceId& unpackedRes) {
    Frame& fr = ctx.fr;
    const std::string& job = ctx.plan.name;
    PostPlan& pp = ctx.postPlan;
    const std::uint64_t camKey = fr.cam.entity.bits();
    const std::uint64_t sceneKey =
        std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
    const int width = ctx.camPx.w, height = ctx.camPx.h;
    // A camera's history is the reservoir image of the frame just before, of the same job, scene and origin. It may be of
    // another size (a step of dynamic resolution): the gather reprojects into it with its own.
    RtManyHistory& hist = rtManyHistory[camKey];
    const RtEffectImage* before = nullptr;
    if (pp.prevValid && hist.postSerial + 1 == postSerial && hist.job == job && hist.sceneKey == sceneKey &&
        hist.originShifts == originShifts)
        before = rtEffects.find_image(job, hist.second ? "many-res-b" : "many-res-a");
    if (before && !(before->ran && before->width == 2 * hist.width && before->height == hist.height)) before = nullptr;
    const int beforeWidth = hist.width, beforeHeight = hist.height;
    rtManyFrame.reused = before != nullptr;
    ctx.rtMany.noBakedLocal =
        std::none_of(ctx.lights.begin(), ctx.lights.end(), [](const LightData& l) { return l.rank > 1 && l.looped; });
    const std::uint64_t madeWith = hist.gridSerial;  // the lights the reservoirs of `before` name by their index
    const bool second = !hist.second;
    hist.second = second;
    hist.postSerial = postSerial;
    hist.lastUsed = frameSerial;
    hist.width = width;
    hist.height = height;
    hist.job = job;
    hist.sceneKey = sceneKey;
    hist.originShifts = originShifts;

    RtEffectRequest req;
    req.kernel = "rt_many_gather";
    req.effect = second ? "many-res-b" : "many-res-a";
    req.job = job;
    req.after = job + "/rt-accel";
    req.width = width;
    req.height = height;
    req.camera = &fr.cam;
    req.zeroToOne = ctx.z01;
    req.frameSerial = frameSerial;
    req.raysPerPixel = std::clamp(rtSettings.raysPerPixel, 1, 2);
    fill_rt_hit_request(*this, ctx, req);  // the lights of the grid and what reads them, the sun and the rays' limits
    req.prepass = pp.prepass;
    req.gbufferAlbedo = pp.gbufferAlbedo;
    req.gbufferMaterial = pp.gbufferMaterial;
    req.user0[0] =
        ray_offset(0.02f);  // the shadow ray's offset along the normal, in metres and per metre of view depth
    req.user0[1] = 0.002f;
    req.user0[2] = 0.03f;  // it stops this short of the light (metres), at most this share of the way
    req.user0[3] = 0.25f;
    std::uint32_t flags = 0;
    // With "gi" on, the probes or the per-pixel image carry what emissive meshes give.
    if (rtSettings.gi == render::RtGi::Off) flags |= kRtManyEmitters;
    if (rtSettings.shadows == render::RtShadows::Soft) flags |= kRtManySoft;
    if (req.raysPerPixel >= 2) flags |= kRtManyTwoRays;
    if (before) {
        flags |= kRtManyHistory;
        req.auxImage = before;
        for (int r = 0; r < 4; ++r)
            for (int c = 0; c < 4; ++c) req.many.prevViewProj[r][c] = pp.prevViewProj.at(c, r);
    } else {
        req.aux = pp.prepass;  // not read without the history flag
    }
    if (before && pp.velocity.valid()) {
        flags |= kRtManyVelocity;
        req.aux2 = PrepassRef{pp.velocity.res, pp.velocity.targets};
    } else {
        req.aux2 = pp.prepass;  // not read without the velocity flag
    }
    req.many.cfg[0] = kRtManyCandidates;
    req.many.cfg[1] = flags;
    req.many.cfg[2] = kRtManyHistoryCap;
    req.many.cfg[3] = kRtManyNeighbours;
    req.many.reuse[0] = std::max(8.0f, 30.0f * float(height) / 1080.0f);  // the neighbours' radius in pixels
    req.many.reuse[1] = 0.05f;   // the depth two surfaces may differ by, of the depth
    req.many.reuse[2] = 0.906f;  // the least cosine between their normals (25 degrees)
    req.many.reuse[3] = 0.04f;   // the specular light is divided by the surface's f0, at least this
    req.scene = &rtScene;
    req.drawCalls = &stats.drawCalls;

    auto failed = [&](const std::string& why) {
        rtManyFrame.why = why;
        if (rtWarnedMany) return;
        rtWarnedMany = true;
        FA_WARN(
            "render",
            "rayTracing.localShadows is \"many\" but its passes cannot run on this device ({}): the lights keep the "
            "raster loop and their shadow maps. Hint: set rayTracing.localShadows to \"traced\" to silence this.",
            why);
    };
    RtEffectRequest shade = req;
    req.auxOwnSize = true;  // the history may be of another size than this frame
    req.user1[2] = float(beforeWidth);
    req.user1[3] = float(beforeHeight);
    // Asked when the pass runs: the grid's buffers are those of this frame's upload only then.
    req.prepare = [this, camKey, madeWith](RtEffectParams& params, const RtEffectImage&) {
        const std::uint64_t now = lightGrid.serial();
        const bool same = madeWith == now, moved = madeWith + 1 == now;
        params.user1[0] = float(same ? lightGrid.params().lightCount : moved ? lightGrid.remap_count() : 0u);
        params.user1[1] = moved ? float(lightGrid.remap_offset()) : -1.0f;
        rtManyHistory[camKey].gridSerial = now;
        return RtPrepare::Dispatch;
    };
    const RtEffectOutput gathered = rtEffects.add_pass(graph, gpu, req);
    if (!gathered.valid) return failed(gathered.why);

    shade.kernel = "rt_many_shade";
    shade.effect = "many-shade";
    shade.after.clear();
    shade.aux = PrepassRef{};
    shade.aux2 = PrepassRef{};
    shade.auxImage = gathered.out;
    shade.auxRes = gathered.res;
    const RtEffectOutput lit = rtEffects.add_pass(graph, gpu, shade);
    if (!lit.valid) return failed(lit.why);

    RtEffectRequest pack;
    pack.kernel = "rt_many_pack";
    pack.effect = "many-pack";
    pack.job = job;
    pack.width = width;
    pack.height = height;
    pack.camera = &fr.cam;
    pack.zeroToOne = ctx.z01;
    pack.frameSerial = frameSerial;
    pack.scene = &rtScene;
    pack.drawCalls = &stats.drawCalls;
    // Who denoises: DLSS Ray Reconstruction takes the raw light with the frame, else the engine's denoiser.
    const bool denoise = !ctx.rr.many && !rtManyRaw;
    const DenoiseCamera dcam =
        make_denoise_camera(fr.cam, camKey, postSerial, sceneKey, originShifts, pp.prevViewProj, pp.prevValid);
    DenoiseInputs din;
    din.prepass.res = pp.prepass.res;
    din.prepass.targets = pp.prepass.targets;
    if (pp.velocity.valid()) {
        din.velocity.res = pp.velocity.res;
        din.velocity.targets = pp.velocity.targets;
    }
    din.roughness.res = pp.gbufferMaterial.res;
    din.roughness.targets = pp.gbufferMaterial.targets;
    din.width = width;
    din.height = height;
    const RtEffectImage* images[2] = {lit.out, lit.out2};
    const ResourceId raw[2] = {lit.res, lit.res2};
    for (int k = 0; k < 2; ++k) {
        DenoiseSignal sig;
        sig.kind = k == 0 ? DenoiseKind::Diffuse : DenoiseKind::Specular;
        sig.id = k == 0 ? kRtManyDiffuseSignalId : kRtManySpecularSignalId;
        sig.name = k == 0 ? "many-diffuse" : "many-specular";
        sig.enabled = denoise;  // false: the signal's history is freed
        sig.settings.antiLag = kRtManyAntiLag;
        // The diffuse light changes slowly over a surface: its history and filter run at half the size (a quarter of
        // the pixels), upsampled along the surfaces. The reflections are too sharp for that.
        sig.halfRes = k == 0;
        din.noisy.res = raw[k];
        din.noisy.view = images[k]->texture;
        const DenoiseOutput den =
            rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, sig, din, &stats.drawCalls, job);
        PrepassRef& into = k == 0 ? pack.aux : pack.aux2;
        if (den.valid) {
            into = PrepassRef{den.res, &transient_targets()};
        } else {
            if (denoise) return failed("the denoiser could not be used: " + den.why);
            if (k == 0) {
                pack.auxImage = lit.out;
                pack.auxRes = lit.res;
            } else {
                pack.aux2Image = lit.out2;
                pack.aux2Res = lit.res2;
            }
        }
    }
    if (ctx.rtShadow.img && shadowRes.valid()) {
        pack.srcImage = ctx.rtShadow.img;  // the sun's image: its depth, visibility and glass tint are kept
        pack.srcRes = shadowRes;
        pack.user1[0] = ctx.rtShadow.sunTraced ? 1.0f : 0.0f;
        pack.user1[1] = ctx.rtShadow.tinted ? 1.0f : 0.0f;
    } else {
        pack.prepass = pp.prepass;
    }
    const RtEffectOutput packed = rtEffects.add_pass(graph, gpu, pack);
    if (!packed.valid) return failed(packed.why);
    ctx.rtShadow.unpacked = ctx.rtShadow.img;
    unpackedRes = shadowRes;
    ctx.rtShadow.img = ctx.rtShadow.many = packed.out;
    shadowRes = packed.res;
    graph.add_after(job + "/shadow", job + "/rt-many-pack");  // it asks whether this ran
    rtManyFrame.imgs.push_back(packed.out);
    rtManyFrame.raysPerPixel = req.raysPerPixel;
    rtManyFrame.denoiser = denoise ? "engine" : "rayReconstruction";
}

// ---- the scene's uniforms: shared by the main pass and the shadow pass of alphaMode "clip" materials ----
// Reads: world (settings, time), fr.cam, ctx.lights, the shadow plan (ctx.cascades, fits, atlas, shadowTgt), gpu. Writes: ctx.ss, ctx.white,
// ctx.lightView, ctx.shadowU, ctx.vuScene, ctx.fuScene.
void Renderer::Impl::scene_uniforms(DrawContext& ctx) {
    World& world = ctx.world;
    Frame& fr = ctx.fr;
    const std::vector<LightData>& lights = ctx.lights;
    SceneSettings& ss = ctx.ss;
    mesh_fa_mesh_vs_params_t& vuScene = ctx.vuScene;
    mesh_fa_mesh_fs_params_t& fuScene = ctx.fuScene;
    ss = world.settings();
    if (fr.cam.studio) {  // a neutral room: no scene ambient, sky or fog reaches the camera
        const float k = fr.cam.studioIntensity;
        ss.ambientLight = Color{0.2f * k, 0.2f * k, 0.22f * k, 1.0f};
        ss.skyColor = Color{0.55f * k, 0.58f * k, 0.65f * k, 1.0f};
        ss.horizonColor = Color{0.4f * k, 0.4f * k, 0.42f * k, 1.0f};
        ss.fogDensity = 0.0f;
        ss.fogEnd = ss.fogStart;  // no linear fog either
    }
    // The camera's own fog (PostProcess.fog*, drawn from the depth inside the main pass) replaces the scene's: the two never add up. It is
    // only planned (fogFx.fog) when its prepass and shader exist, so a frame that cannot draw it keeps the scene's fog. The volumetric fog
    // (vol.on, planned the same way) replaces both.
    if (ctx.postPlan.fogFx.fog || ctx.postPlan.vol.on) {
        ss.fogDensity = 0.0f;
        ss.fogEnd = ss.fogStart;
    }
    // The linear draw-distance fog (SceneSettings.fogMode, M80.4) replaces the exponential one of fogDensity; fa_fog.w is its on-marker.
    const bool linearFog = ss.fogMode == FogMode::Linear && std::isfinite(ss.fogStart) && std::isfinite(ss.fogEnd) &&
                           ss.fogEnd > ss.fogStart;
    ctx.retroScene = scene_retro3d(ss);
    ctx.retroAspect = ctx.camPx.h > 0 ? float(ctx.camPx.w) / float(ctx.camPx.h) : 1.0f;
    // Colours the author picked are sRGB values; a linear scene computes with linear light (sky, fog and ambient, below, and the
    // main pass's sky and clear colour read these).
    ss.ambientLight = to_scene(ss.ambientLight, fr.linear);
    if (const float room = room_light_weight(ctx.plan.eye); room > 0.0f)
        ss.ambientLight = room_ambient(ss.ambientLight, room, fr.linear);
    ss.fogColor = to_scene(ss.fogColor, fr.linear);
    ss.skyColor = to_scene(ss.skyColor, fr.linear);
    ss.horizonColor = to_scene(ss.horizonColor, fr.linear);
    ctx.white = assets->white();
    ctx.lightView = ctx.white->view;
    // (ctx.lightAtlasView is set by collect_lights, with the rects of the lights.)
    ctx.decalView = ctx.white->view;
    copy_mat(vuScene.fa_view_proj, fr.cam.drawViewProj);
    copy_mat(vuScene.fa_light_vp, ctx.doShadows && ctx.cascades > 0 ? ctx.fits[0].viewProj : Mat4::identity());
    if (mesh3d_on()) {
        fill_shadow_block(ctx, gpu.is_gl(), debugView == DebugView::Cascades, ctx.shadowU);
        if (ctx.vsm && debugView == DebugView::ShadowPages) ctx.shadowU.fa_shadow_eye[3] = 2.0f;
    }
    if (mesh3d_on() && ctx.plan.eye >= 0) {  // both eyes pick a point's cascade from the head
        const CameraInfo& head = stereoFrame->cull;
        ctx.shadowU.fa_shadow_eye[0] = head.position.x;
        ctx.shadowU.fa_shadow_eye[1] = head.position.y;
        ctx.shadowU.fa_shadow_eye[2] = head.position.z;
        ctx.shadowU.fa_shadow_fwd[0] = head.forward.x;
        ctx.shadowU.fa_shadow_fwd[1] = head.forward.y;
        ctx.shadowU.fa_shadow_fwd[2] = head.forward.z;
    }
    vuScene.fa_time[0] = float(world.time());
    {  // the wind of the plants with the wind channel (mesh_common.glsl fa_wind_offset): the scene's wind and its gusts; w, the level, is set per draw
        const WindField wf = scene_wind_field(ss, double(world.time()));
        vuScene.fa_wind_a[0] = wf.wind.x;
        vuScene.fa_wind_a[1] = wf.wind.y;
        vuScene.fa_wind_a[2] = wf.wind.z;
        vuScene.fa_wind_a[3] = 0.0f;
        vuScene.fa_wind_b[0] = wf.gust;
        vuScene.fa_wind_b[1] = wf.gustFrequency;
        vuScene.fa_wind_b[2] = 0.0f;
        vuScene.fa_wind_b[3] = 0.0f;
    }
    vuScene.fa_time[1] = fr.cam.position.x;  // yzw: the camera position, for the vertex stage of a full-shader material
    vuScene.fa_time[2] = fr.cam.position.y;
    vuScene.fa_time[3] = fr.cam.position.z;
    fuScene.fa_camera_pos[0] = fr.cam.position.x;
    fuScene.fa_camera_pos[1] = fr.cam.position.y;
    fuScene.fa_camera_pos[2] = fr.cam.position.z;
    fuScene.fa_ambient[0] = ss.ambientLight.r;
    fuScene.fa_ambient[1] = ss.ambientLight.g;
    fuScene.fa_ambient[2] = ss.ambientLight.b;
    fuScene.fa_fog[0] = ss.fogColor.r;
    fuScene.fa_fog[1] = ss.fogColor.g;
    fuScene.fa_fog[2] = ss.fogColor.b;
    fuScene.fa_fog[3] = linearFog ? 1.0f : (ss.fogMode == FogMode::Linear ? 0.0f : ss.fogDensity);
    fuScene.fa_retro[2] =
        fr.linear ? 1.0f : 0.0f;  // the colour depth is quantised on the sRGB-encoded colour (fa_retro_depth)
    fuScene.fa_retro[3] = linearFog ? 1.0f : 0.0f;
    fuScene.fa_retro_b[0] = linearFog ? ss.fogStart : 0.0f;
    fuScene.fa_retro_b[1] = linearFog ? ss.fogEnd : 0.0f;
    // The lights of the view: the light table and the clusters in the data texture (light_clusters.h); fa_counts.x is how many of the
    // first lights the full-shader API fa_light_count() hands over.
    fuScene.fa_counts[0] = float(std::min<std::size_t>(lights.size(), 32));
    fuScene.fa_weather4[0] =
        fr.weatherOrigin[0];  // the world origin of the puddles and the ripples (fa_weather_origin)
    fuScene.fa_weather4[1] = fr.weatherOrigin[1];
    fuScene.fa_weather3[0] =
        -1.0f;  // no roof map: the weather look is not kept off under a roof (upload_lights sets it, 3D lighting only)
    if (lighting3d_on())
        upload_lights(ctx);
    else
        ctx.fuScene.fa_cl_info[0] = -1.0f;  // "no clusters": the value upload_lights starts from
    for (int c = 0; c < 4; ++c) lastClusterInfo[c] = fuScene.fa_cl_info[c];
    // The point and spot lights' shadow records are in the light texture (upload_lights): the shadows block says where (0 = none).
    if (ctx.localShadowBase >= 0) ctx.shadowU.fa_shadow_lcfg[0] = float(ctx.localShadowBase + 1);
    if (ctx.pageTableBase >= 0) ctx.shadowU.fa_shadow_lcfg[1] = float(ctx.pageTableBase + 1);
    fuScene.fa_counts[2] = gpu.is_gl() ? 1.0f : 0.0f;
    // The contact shadows' view of the camera (M73.2c; shaders/light_loop.glsl, fa_contact): three rows of the view-projection matrix and the
    // forward axis, the prepass's size and the distance where the shadows are gone. fa_ct_a.x, which turns them on, is set per draw (fill_fs). The
    // subsurface draw reads the same view for its visibility test against the prepass.
    if (ctx.contactOn || ctx.sssOn || ctx.xmit.want || ctx.water3d.on || ctx.rtShadow.want || ctx.rtLocal.want ||
        ctx.rtMany.want || ctx.giPixel.want || ctx.tint.plan.on) {
        const Mat4& vp = fr.cam.drawViewProj;
        const Vec3& fwd = fr.cam.forward;
        for (int c = 0; c < 4; ++c) {
            fuScene.fa_ct_vpx[c] = vp.at(c, 0);
            fuScene.fa_ct_vpy[c] = vp.at(c, 1);
            fuScene.fa_ct_vpw[c] = vp.at(c, 3);
        }
        fuScene.fa_ct_fwd[0] = fwd.x;
        fuScene.fa_ct_fwd[1] = fwd.y;
        fuScene.fa_ct_fwd[2] = fwd.z;
        fuScene.fa_ct_fwd[3] = -dot(fwd, fr.cam.position);
        fuScene.fa_ct_a[1] = gpu.is_gl() ? 1.0f : 0.0f;
        fuScene.fa_ct_a[2] = float(ctx.camPx.w);
        fuScene.fa_ct_a[3] = float(ctx.camPx.h);
        fuScene.fa_ct_b[0] = kContactShadowFadeEnd;  // (the atlas of a transmissive draw reads the same rows and size)
    }
    fuScene.fa_env_sky[0] = ss.skyColor.r;
    fuScene.fa_env_sky[1] = ss.skyColor.g;
    fuScene.fa_env_sky[2] = ss.skyColor.b;
    fuScene.fa_env_horizon[0] = ss.horizonColor.r;
    fuScene.fa_env_horizon[1] = ss.horizonColor.g;
    fuScene.fa_env_horizon[2] = ss.horizonColor.b;
    fuScene.fa_env_horizon[3] =
        fr.cam.mipBias;  // the texture LOD bias of the frame (fa_mip_bias): 0 unless the camera is jittered
    fuScene.fa_pbr[3] = 0.0015f;
    fuScene.fa_time[0] = float(world.time());
    // The weather (fa_weather; Frame::weather): the vertex stage gets the values as they are, the fragment stage's wetness, snow cover and puddles are
    // scaled per draw by weatherResponse (fill_fs); the lightning flash is the same for every draw.
    for (int c = 0; c < 4; ++c) {
        vuScene.fa_weather[c] = fr.weather[c];
        fuScene.fa_weather[c] = fr.weather[c];
        vuScene.fa_weather2[c] = fr.weather2[c];
        fuScene.fa_weather2[c] = fr.weather2[c];
    }
    if (lighting3d_on()) plan_env(ctx);  // before fuBlend is copied: it sets the environment flag of fuScene
    // The blended meshes fog themselves with the stack's fog (the same numbers as the full-screen draw, the same formula): by their own
    // distance, not by the opaque mesh behind them, and over the sky too.
    ctx.fuBlend = fuScene;
    const FogFxPlan& ff = ctx.postPlan.fogFx;
    if (ff.fog) {
        mesh_fa_mesh_fs_params_t& fb = ctx.fuBlend;
        fb.fa_fog[0] = ff.color[0];
        fb.fa_fog[1] = ff.color[1];
        fb.fa_fog[2] = ff.color[2];
        fb.fa_fog[3] = ff.density;
        fb.fa_retro[3] = 0.0f;  // the stack's exponential fog replaces the linear one
        fb.fa_fog_b[0] = ff.start;
        fb.fa_fog_b[1] = ff.heightDensity;
        fb.fa_fog_b[2] = ff.heightBase;
        fb.fa_fog_b[3] = ff.heightFalloff;
        fb.fa_fog_c[0] = ff.forward.x;
        fb.fa_fog_c[1] = ff.forward.y;
        fb.fa_fog_c[2] = ff.forward.z;
        fb.fa_fog_c[3] = ff.ortho ? 1.0f : 0.0f;
    }
}

static_assert(
    kMaterialEnvView == VIEW_mesh_fa_probe_atlas && kMaterialEnvSampler == SMP_mesh_fa_env_smp,
    "the probe atlas slots of mesh_common.glsl and render_internal.h (and tools/common/shaders.h) must agree");

// The night of the physical sky for this frame (physical_sky.h, SkyNight): the moon and the stars from the settings, then how the sky
// turns. With a TimeOfDay (the first one that is active, as the system that drives the world takes it) the stars turn about the pole
// of its latitude and north with its clock, and the moon's lit side faces the real sun of its hour (the sun Light may be the one that
// gives no light at night, or not the sun of the frame at all). Without one the stars stand still and the moon is lit from the sun
// of the frame (the directional light the sky follows); where that is the moon itself the disc is lit from above.
static void fill_sky_night(PhysicalSkyState& st, const World& world, const SceneSettings& ss) {
    st.night = sky_night(ss);
    for (int i = 0; i < 3; ++i) st.night.litFrom[i] = st.sunDir[i];
    const TypeInfo* type = World::type_of_or_null<TimeOfDay>();
    if (!type || world.count(type) == 0) return;
    for (Entity e : world.entities_with(type)) {
        const TimeOfDay* tod = world.get<TimeOfDay>(e);
        if (!tod || !world.active_in_hierarchy(e) || world.pending_destroy(e)) continue;
        sky_star_frame(double(tod->latitude), double(tod->north), double(tod->time), double(tod->dayOfYear),
                       st.night.starAxis, &st.night.starAngle);
        SkyInput in;
        in.hour = double(tod->time);
        in.latitude = double(tod->latitude);
        in.dayOfYear = double(tod->dayOfYear);
        in.northDeg = double(tod->north);
        const Vec3 sun = evaluate_sky_bodies(in).sunDir;
        st.night.litFrom[0] = sun.x;
        st.night.litFrom[1] = sun.y;
        st.night.litFrom[2] = sun.z;
        return;
    }
}

// The sky environment (renderer_env.h) of a job: with SceneSettings.skyMaterial, the meshes light and reflect the sky
// that is seen, baked into two cubes. Reads: ctx.ss, ctx.lights, ctx.fuScene.fa_time (all set), the job's frame.
// Writes: ctx.envActive (the meshes of this job sample the cubes), ctx.envBake (this job declares the "sky-env" pass,
// which bakes them), ctx.envKey, ctx.envSky (what the pass draws). The meshes read the sky from its entry of the probe atlas
// (the bake pass writes it, probes_write_sky), not from the cubes. The cubes are baked again when their key changes: everything the sky depends on (the material and
// its build, its params and textures, the colours, the sun when the snippet reads it, the colour space) and, for an
// animated sky (its snippet reads the time), the game time in steps of kEnvTimeStep seconds (the sky is drawn at the
// step's start, so a run draws the same images at any frame rate). The first job of a frame that wants an environment
// decides it for the frame; a later job whose sky differs draws its meshes with the gradient (they share the cubes).
void Renderer::Impl::plan_env(DrawContext& ctx) {
    ctx.envActive = ctx.envBake = ctx.envSliced = ctx.physMainOn = false;
    ctx.skyPlannedMat = nullptr;
    ctx.hdriMain = nullptr;
    ctx.envTap = 0.0f;
    // environmentIntensity multiplies the background of an HDRI and the lighting of any sky (a value that is not a number is 1).
    ctx.envGain =
        std::isfinite(ctx.ss.environmentIntensity) ? std::clamp(ctx.ss.environmentIntensity, 0.0f, 100.0f) : 1.0f;
    // The rotation is made safe once: a script can write any number (NaN, 1e30), and the key and the drawing must agree.
    ctx.envRotation = std::isfinite(ctx.ss.environmentRotation) ? std::fmod(ctx.ss.environmentRotation, 360.0f) : 0.0f;
    const Frame& fr = ctx.fr;
    if (!ctx.doMainPass || !fr.wantWorld || fr.cam.studio) return;
    // The eye that the first eye's job draws plans no environment: it draws no mesh and no sky, and it gathered no lights,
    // so the sun it would key by is not the frame's.
    if (ctx.plan.eye == 1 && one_pass_frame()) return;
    // The environment map (renderer_hdri.h says who decides what): an HDRI that loaded lights the meshes whatever the background is.
    const HdriAsset* hdri = nullptr;
    if (!ctx.ss.environmentMap.empty() && hdriSky.ready(gpu)) hdri = assets->hdri(ctx.ss.environmentMap);
    // It is also the background unless a sky material is set (even one that failed: the gradient shows, as without an HDRI) or
    // environmentBackground is off.
    if (hdri && ctx.ss.environmentBackground && ctx.ss.skyMaterial.empty()) ctx.hdriMain = hdri;
    // The physical sky (SceneSettings.skyModel) takes the place of the gradient, never of a sky material.
    const bool phys = ctx.ss.skyModel == SkyModel::Physical && ctx.ss.skyMaterial.empty() && physSky.ready(gpu);
    MaterialAsset* mat = (phys || hdri) ? nullptr : sky_material(ctx.ss);
    if (!mat && !phys && !hdri) return;
    SkyDraw sky;
    std::uint64_t h = 0xcbf29ce484222325ull;
    auto mix = [&h](std::uint64_t v) {
        h = (h ^ v) * 0x100000001b3ull;
        h ^= h >> 29;
    };
    auto mixf = [&mix](float f) {
        std::uint32_t u;
        std::memcpy(&u, &f, sizeof(u));
        mix(u);
    };
    std::uint64_t staticKey = 0;
    if (hdri) {
        // The cube starts as the picture itself (rotated, in the scene's colour space, brightness 1): the bake's gain applies it later.
        sky.hdri = hdri;
        sky.hdriRotation = ctx.envRotation;
        sky.linear = fr.linear;
        ctx.envTap = kHdriTapLimit;
        mix(std::hash<std::string>{}(hdri->path));
        mix(hdri->serial);
        mix(hdri->image.id);
        mixf(sky.hdriRotation);
        mix(sky.linear ? 1 : 0);
        if (phys) {  // the main pass may still draw the physical sky (environmentBackground off): its state is the frame's
            PhysicalSkyState st;
            st.s = physical_sky_settings(ctx.ss);
            for (int i = 0; i < 3; ++i) {
                st.sunDir[i] = ctx.physSunDir[i];
                st.sunColor[i] = ctx.physSunColor[i];
            }
            st.linear = fr.linear;
            const double t = ctx.world.time();
            st.time = std::isfinite(t) && t > 0.0 ? std::min(t, 1.0e9) : 0.0;
            fill_sky_night(st, ctx.world, ctx.ss);
            ctx.physMain = st;
            ctx.physMainOn = fr.cam.perspective && fr.cam.clear && !fr.cam.noSky && !ctx.hdriMain;
        }
    } else if (phys) {
        // The picture draws the exact sun and clock; the environment the quantised ones (physical_sky.h), so a run bakes the same
        // images at any frame rate.
        PhysicalSkyState st;
        st.s = physical_sky_settings(ctx.ss);
        for (int i = 0; i < 3; ++i) {
            st.sunDir[i] = ctx.physSunDir[i];
            st.sunColor[i] = ctx.physSunColor[i];
        }
        st.linear = fr.linear;
        const double t = ctx.world.time();
        st.time = std::isfinite(t) && t > 0.0 ? std::min(t, 1.0e9) : 0.0;
        fill_sky_night(st, ctx.world, ctx.ss);
        ctx.physMain = st;
        ctx.physMainOn = fr.cam.perspective && fr.cam.clear && !fr.cam.noSky;
        const PhysicalSkyState q = sky_quantised(st);
        sky.physical = true;
        sky.sunDisc = false;  // the light is the sun in the environment
        sky.slot = 1;
        sky.phys = q;
        staticKey = sky_env_static_key(q);
        h = sky_env_key(q) ^ 0x9e3779b97f4a7c15ull;
        for (int i = 0; i < 3; ++i) ctx.envSun[i] = q.sunDir[i];
        ctx.envStatic = staticKey;
    } else {
        fill_sky(*this, ctx, mat, sky);
        ctx.skyPlannedMat = mat;
        std::copy(std::begin(sky.in.textures), std::end(sky.in.textures), ctx.skyPlanned);
        sky.time = 0.0f;  // only an animated sky sees the time, quantized below
        std::int64_t step = 0;
        if (mat->animated) {
            const double t = ctx.world.time();
            step = std::isfinite(t) && t > 0.0 ? std::int64_t(std::min(t, 1.0e9) / kEnvTimeStep) : 0;
            sky.time = float(double(step) * kEnvTimeStep);
        }
        mix(std::hash<std::string>{}(mat->path));
        mix(std::uint64_t(mat->generation));
        mix(mat->programs[0].shader.id);
        mix(std::uint64_t(step));
        for (const auto& p : sky.in.params)
            for (float c : p) mixf(c);
        for (const TextureAsset* t : sky.in.textures) mix(t ? t->gpu_view().id : 0);
        for (float c : sky.skyColor) mixf(c);
        for (float c : sky.horizonColor) mixf(c);
        if (mat->usesSun)  // a sky that never reads the sun is not baked again when the sun turns
            for (float c : sky.sun) mixf(c);
        mix(sky.linear ? 1 : 0);
    }
    mixf(ctx.envGain);
    // Whether (and how) this job bakes the cubes for the key h. A sky material is baked whole when its key changes. The physical
    // sky is baked whole the first time, when anything but the sun's direction and the clouds' clock changed, and when the sun
    // moved a degree or more since the last bake started; else it follows the sun in slices, one per frame (renderer_env.h): a
    // sequence that is running goes on whatever the sky has become meanwhile, and a new one starts when the key differs.
    auto decide = [&](DrawContext& c) {
        c.envBake = c.envSliced = false;
        if (!skyEnv.baked()) {
            c.envBake = true;
            return;
        }
        if (!phys || hdri) {
            c.envBake = skyEnv.key() != h;
            return;
        }
        const float* ts = skyEnv.tag_sun();
        const float dx = c.envSun[0] - ts[0], dy = c.envSun[1] - ts[1], dz = c.envSun[2] - ts[2];
        const bool whole = skyEnv.tag_key() != c.envStatic || dx * dx + dy * dy + dz * dz > kSkyBakeJump * kSkyBakeJump;
        if (whole) {
            c.envBake = true;
        } else if (skyEnv.busy() || skyEnv.key() != h) {
            c.envBake = c.envSliced = true;
        }
    };
    const bool pictureJob = !ctx.plan.view;
    if (envFrame != frameSerial) {
        envFrame = frameSerial;
        envFrameOk = skyEnv.ready(gpu);
        envFrameKey = h;
        envFrameView = !pictureJob;
        envJobs.clear();
        if (envFrameOk) decide(ctx);
    } else if (envFrameKey != h) {
        // Jobs of the picture (a camera of the game's frame) are planned after the render targets and views, which
        // would otherwise fix the key with a sky of their own (a material texture "target:<own>" is the checker for the
        // camera that renders into it, so their key differs) and leave the main camera with the gradient. The picture
        // wins: the jobs that took the first key lose the environment (their passes read the job's fields when they
        // run), and this job bakes its own.
        if (!pictureJob || !envFrameView) return;
        for (DrawContext* other : envJobs) {
            other->envActive = other->envBake = other->envSliced = false;
            other->fuScene.fa_env_sky[3] = 0.0f;
            other->fuBlend.fa_env_sky[3] = 0.0f;
        }
        envJobs.clear();
        envFrameKey = h;
        envFrameView = false;
        if (envFrameOk) decide(ctx);
    }
    if (!envFrameOk) return;
    envJobs.push_back(&ctx);
    ctx.envActive = true;
    ctx.envKey = h;
    ctx.envSky = sky;
    // fa_env_sky.w (the sky's entry of the probe atlas is written) is set per draw by fill_probe_fs.
}

// Binds the vertex buffers of a custom material's extras (MeshExtras): its per-instance params from `data` (the floats
// of this batch start at `floatOffset`) and the part's uv1 and color1 channels, as the pipeline made with m.extras()
// reads them.
static void bind_extras(gpu::Bindings& b, const MaterialAsset& m, const SubMesh& part, gpu::Buffer data,
                        std::uint32_t floatOffset) {
    if (m.instanceVec4 > 0) {
        b.vertexBuffers[kInstanceDataBuffer] = data;
        b.vertexBufferOffsets[kInstanceDataBuffer] = int(floatOffset * sizeof(float));
    }
    if (m.uv1) {
        b.vertexBuffers[kUv1Buffer] = part.uv1Vb;
        b.vertexBufferOffsets[kUv1Buffer] = part.uv1At;
    }
    if (m.color1) {
        b.vertexBuffers[kColor1Buffer] = part.color1Vb;
        b.vertexBufferOffsets[kColor1Buffer] = part.color1At;
    }
}

// The part's wind channel where the wind programs read it, in the place of uv1.
static void bind_wind_stream(gpu::Bindings& b, const SubMesh& part) {
    b.vertexBuffers[kUv1Buffer] = part.windVb;
    b.vertexBufferOffsets[kUv1Buffer] = part.windAt;
}

// What one part of an item is drawn with (reads ctx.white).
// The retro 3D look of one mesh (M80.4): the scene's defaults under the MeshRenderer's own values. A probe or realtime GI capture is never
// retro (its faces are lighting data, not a picture).
static Retro3dLook mesh_retro(const Frame& fr, const Retro3dLook& scene, const MeshRenderer& mr) {
    if (fr.noProbes || fr.giCapture) return {};
    return resolve_retro3d(mr, scene);
}

// The vertex stage's share of the retro look (fa_retro of fa_mesh_vs_params): the grid, the picture's aspect and the affine mapping.
// The shadow passes never call it, so the shadow maps are not snapped.
static void fill_retro_vs(mesh_fa_mesh_vs_params_t& vu, float aspect, const Retro3dLook& look) {
    vu.fa_retro[0] = float(look.snap);
    vu.fa_retro[1] = aspect;
    vu.fa_retro[2] = look.affine ? 1.0f : 0.0f;
    vu.fa_retro[3] = 0.0f;
}

Renderer::Impl::PartDraw Renderer::Impl::part_draw(DrawContext& ctx, const MeshItem& mi, const SubMesh& part) {
    TextureAsset* white = ctx.white;
    PartDraw d;
    d.nearest = mesh_retro(ctx.fr, ctx.retroScene, *mi.mr).nearest;
    d.clamp = mi.canvas;
    // A material that built but declares a channel this part lacks (vertexAttributes) is drawn as the error material
    // too.
    const char* lacks = mi.material && mi.material->ok ? missing_channel(*mi.material, part) : nullptr;
    if (lacks) note_missing_channel(mi, part, lacks);
    d.error = mi.material && (!mi.material->ok || lacks);
    d.mat = mi.material && mi.material->ok && !lacks ? mi.material : nullptr;
    // A part whose standard material has alphaMode "clip" (glTF MASK) is drawn with the engine's clip programs; a material of the
    // MeshRenderer takes precedence (its own alphaMode decides). null when the GPU rejected them: the part is drawn opaque.
    if (mesh3d_on() && !d.mat && !d.error && part.alphaClip) {
        d.mat = clipMaterial.get(gpu.device());
        d.clip = d.mat != nullptr;
    }
    d.tex = d.error ? white : mi.tex ? mi.tex : (part.texture ? part.texture : white);
    d.normal = d.error ? nullptr : (mi.normalTex ? mi.normalTex : part.normalTex);
    if (d.normal && d.normal->pending) d.normal = nullptr;  // the flat grey that stands in for it is no normal map
    d.mr = d.error || !part.mrTex ? white : part.mrTex;
    d.occlusion = d.error || !part.occlusionTex ? white : part.occlusionTex;
    d.emissive = d.error || !part.emissiveTex ? white : part.emissiveTex;
    d.groundBlend =
        !d.error && (!d.mat || d.clip) && mi.groundUnder && mi.groundUnder->groundRecord >= 0 && d.emissive == white;
    if (mi.lm.mesh && mi.lm.page) d.lightmap = mi.lm.page->view;
    return d;
}

bool Renderer::Impl::vt_maps(const PartDraw& d, std::array<const render::VtView*, render::kVtMaps>& out) {
    out = {};
    // A material whose code reads a map itself would read the atlas of pages: it keeps the whole copies.
    if (d.error || (d.mat && !d.clip && d.mat->readsMaps)) return false;
    TextureAsset* const maps[render::kVtMaps] = {d.tex, d.normal, d.mr, d.occlusion, d.emissive};
    bool any = false;
    for (int k = 0; k < render::kVtMaps; ++k) {
        if (maps[k]) out[std::size_t(k)] = assets->virtual_textures().view(*maps[k]);
        any = any || out[std::size_t(k)];
    }
    return any;
}

void Renderer::Impl::vt_plan_job(DrawContext& ctx) {
    ctx.vtUse = {};
    const render::AssetVirtual& virtuals = assets->virtual_textures();
    if (!virtuals.any() || !virtuals.paging() || ctx.plan.coarseTextures || !mesh3d_on()) return;
    // The job's list is one of the renderer's, kept from frame to frame so that a still one allocates nothing.
    if (vtListsFrame != frameSerial) {
        vtListsFrame = frameSerial;
        vtListsUsed = 0;
    }
    if (vtListsUsed == vtLists.size()) vtLists.emplace_back();
    std::vector<render::VtUse>& uses = vtLists[vtListsUsed++];
    uses.clear();
    std::array<const render::VtView*, render::kVtMaps> views;
    std::uint64_t hash = 0xcbf29ce484222325ull;  // FNV-1a over words
    const auto mix = [&hash](const void* data, std::size_t bytes) {
        for (std::size_t at = 0; at + sizeof(std::uint64_t) <= bytes; at += sizeof(std::uint64_t)) {
            std::uint64_t word;
            std::memcpy(&word, static_cast<const char*>(data) + at, sizeof(word));
            hash = (hash ^ word) * 0x100000001b3ull;
        }
    };
    for (int phase = 0; phase < 2; ++phase) {
        const std::vector<MeshBatch>& batches = phase == 0 ? ctx.opaqueBatches : ctx.blendedBatches;
        const std::vector<MeshItem>& items = phase == 0 ? ctx.opaque : ctx.blended;
        for (const MeshBatch& batch : batches) {
            if (batch.mainCount == 0) continue;
            const MeshItem& mi = items[batch.rep];
            if (mi.terrain || mi.impostor || mi.water || mi.shell || !mi.mesh) continue;
            bool virtualBatch = false;
            for (const SubMesh& part : mi.mesh->parts) {
                if (!vt_maps(part_draw(ctx, mi, part), views)) continue;
                virtualBatch = true;
                for (const render::VtView* v : views)
                    if (v && std::none_of(uses.begin(), uses.end(),
                                          [v](const render::VtUse& u) { return u.view.id == v->id; }))
                        uses.push_back({*v, -1});
            }
            if (!virtualBatch) continue;
            const float uv[2] = {mi.mr->uvScale.x, mi.mr->uvScale.y};
            mix(uv, sizeof(uv));
            const std::size_t end =
                std::min<std::size_t>(std::size_t(batch.mainFirst) + batch.mainCount, ctx.mainMats.size());
            for (std::size_t i = batch.mainFirst; i < end; ++i) {
                // The 3 x 4 of the transform: the fourth row carries what else an instance needs.
                const Mat4& m = ctx.mainMats[i];
                for (int column = 0; column < 4; ++column) mix(&m.m[column * 4], 2 * sizeof(float));
                const float z[2] = {m.m[2], m.m[6]}, w[2] = {m.m[10], m.m[14]};
                mix(z, sizeof(z));
                mix(w, sizeof(w));
            }
        }
    }
    if (uses.empty()) return;
    ctx.vtUse = uses;
    mix(&ctx.fr.cam.viewProj, sizeof(ctx.fr.cam.viewProj));
    const int size[2] = {ctx.camPx.w, ctx.camPx.h};
    mix(size, sizeof(size));
    for (const render::VtUse& u : ctx.vtUse) hash = (hash ^ u.view.id) * 0x100000001b3ull;
    ctx.vtSignature = hash;
}

void Renderer::Impl::vt_bind(const DrawContext& ctx, PartDraw& d) {
    std::array<const render::VtView*, render::kVtMaps> views;
    if (ctx.vtUse.empty() || !vt_maps(d, views)) return;
    for (int k = 0; k < render::kVtMaps; ++k)
        for (const render::VtUse& u : ctx.vtUse)
            if (views[std::size_t(k)] && u.view.id == views[std::size_t(k)]->id && u.base >= 0) d.vt[k] = &u;
}

void Renderer::Impl::note_missing_channel(const MeshItem& mi, const SubMesh& part, const char* what) {
    MaterialAsset& mat = *mi.material;
    const bool uv = std::string(what) == "uv1";
    // Already logged? One hash lookup, no string: this runs for every part of every batch of every pass of every frame.
    // The part's index: it is one of the mesh's parts, or of the parts of its lightmap geometry (the same order).
    const SubMesh* first =
        mi.lm.mesh && !mi.lm.mesh->parts.empty() &&
                std::less_equal<const SubMesh*>()(mi.lm.mesh->parts.data(), &part) &&
                std::less<const SubMesh*>()(&part, mi.lm.mesh->parts.data() + mi.lm.mesh->parts.size())
            ? mi.lm.mesh->parts.data()
            : mi.mesh->parts.data();
    const std::uint64_t key =
        (std::uint64_t(reinterpret_cast<std::uintptr_t>(mi.mesh)) * 1000003u + std::uint64_t(&part - first)) * 2u +
        (uv ? 0u : 1u);
    if (!mat.missingNoted.insert(key).second) return;
    const std::string mesh = mi.mesh->key;
    const std::string channel = uv ? "TEXCOORD_1" : "COLOR_1";
    const bool primitive = MeshStore::is_id(mesh);
    assets->note_failure(
        "material-mesh", mat.path + " on " + mesh,
        "material '" + mat.path + "' lists \"" + what + "\" in vertexAttributes, but " +
            (primitive ? "'" + mesh +
                             "' is a built-in primitive (cube, plane, ...), which has only position, normal and uv, "
                             "no TEXCOORD_1 or COLOR_1"
                       : "part " + std::to_string(&part - first) + " of mesh '" + mesh + "' has no " + channel +
                             " attribute") +
            ". The meshes using both are drawn magenta.",
        primitive
            ? "Use a glTF model that has " + channel + " (the built-in primitives never do), or remove \"" + what +
                  "\" from the material's vertexAttributes."
            : "Export the model with a second " + std::string(uv ? "UV set" : "vertex colour set") + " (glTF " +
                  channel + "), remove \"" + what + "\" from the material's vertexAttributes, or use another mesh.");
}

// The level of the wind of a part (mesh_common.glsl fa_wind_a.w, M111.2b): 0 = still, 1 = the trunk only (vegetationQuality cheap), 2 = the
// trunk, the branches and the leaves. Only a part with the wind channel moves, and only when an engine program draws it: not skinned or
// morphed, not lightmapped (its parts are the lightmap's, which have no channel), not drawn with a material of its own (`hasMaterial`; an
// alphaMode "clip" part is not one, its leaf cards sway with their trunk), and not one of an Animator's meshes. Every pass takes the level
// from here, so the shadow, the depth and the colour agree.
static int wind_level(render::VegetationQuality vq, const MeshItem& mi, const SubMesh& part, bool hasMaterial,
                      bool skinned, bool morphed) {
    if (!part.windVb.id || hasMaterial || skinned || morphed || mi.anim || mi.lm.mesh) return 0;
    switch (vq) {
        case render::VegetationQuality::Off: return 0;
        case render::VegetationQuality::Cheap: return 1;
        case render::VegetationQuality::Full: break;
    }
    return 2;
}

// The level of a part drawn as mesh clusters, by the same rules. Their programs always have the wind (M129.4c1c), so no variant
// has to be ready; where a wind variant of the other programs did not build, the clusters stand still as the plain mesh does.
static float cluster_wind_level(const render::Gpu& gpu, render::VegetationQuality vq, const MeshItem& mi,
                                const SubMesh& part, bool hasMaterial) {
    if (gpu.wind_failed()) return 0.0f;
    // Clusters have one part a material: it sways if any primitive of that material has the channel (those without stand
    // still, their weights are 0).
    const SubMesh* with = &part;
    for (const SubMesh& other : mi.mesh->parts)
        if (other.gltfMaterial == part.gltfMaterial && other.windVb.id) {
            with = &other;
            break;
        }
    return float(wind_level(vq, mi, *with, hasMaterial, false, false));
}

int Renderer::Impl::part_wind(PartDraw& d, const MeshItem& mi, const SubMesh& part, bool sways, bool skinned,
                              bool morphed) {
    if (gpu.wind_failed()) return 0;
    const int level = wind_level(quality.vegetationQuality, mi, part, d.mat && !d.clip, skinned, morphed);
    if (level == 0 || !d.clip) return level;
    // Where nothing moves the leaf cards keep their programs without wind: a still scene costs what it did.
    if (!sways) return 0;
    MaterialAsset* windy = clipMaterial.wind(gpu.device());
    if (!windy) {
        gpu.fail_wind();  // trunk and leaves stay joined: neither moves
        return 0;
    }
    d.mat = windy;
    return level;
}

// The material layers of one part (fa_layers_a..d): the glTF material's factors, replaced field by field by the MeshRenderer's
// when that is not at its default (a MeshRenderer field at its default leaves the model's value). Colours: the glTF ones are
// linear values, the MeshRenderer's go through to_scene like its other colours. A MeshRenderer value outside its range is
// clamped by the shader's own limits (the doc strings give the ranges); NaN counts as the default.
// `leafLight` is whether the graphics preset lets a leaf transmit light (vegetationQuality full).
static void fill_layers(mesh_fa_mesh_fs_params_t& fu, const MeshRenderer& mr, const SubMesh& part, bool error,
                        bool linear, bool leafLight) {
    auto num = [](float v, float fallback) { return std::isfinite(v) ? v : fallback; };
    const MaterialLayers& g = part.layers;
    static const MeshRenderer defaults;
    float coat = 0, coatRough = 0, sheenRough = 0, aniso = 0, rotation = 0, spec = 1, ior = 1.5f;
    float sheen[3] = {0, 0, 0}, specColor[3] = {1, 1, 1};
    float transmission = 0, thickness = 0, attDistance = 0, attColor[3] = {1, 1, 1};
    // The hair shading (M82): its factors, clamped like the shader does; off (hair 0) on a material in error.
    float hair = 0, hairShift = defaults.hairShift, hairShift2 = defaults.hairSecondaryShift,
          hairWrap = defaults.hairWrap;
    float hairColor[3] = {1, 1, 1};
    bool hairFlow = false;
    // The light through leaves (M111.2): off (0) on a material in error, under a lower vegetationQuality and on a mesh that has none.
    float leafT = 0, leafFalloff = defaults.leafBacklightFalloff;
    float leafColor[3] = {1, 1, 1};
    if (!error) {
        auto pick = [&](float m, float def, float fromModel) { return (num(m, def) != def) ? num(m, def) : fromModel; };
        coat = std::clamp(pick(mr.clearcoat, defaults.clearcoat, g.clearcoat), 0.0f, 1.0f);
        coatRough = std::clamp(pick(mr.clearcoatRoughness, defaults.clearcoatRoughness,
                                    g.clearcoat > 0.0f ? g.clearcoatRoughness : defaults.clearcoatRoughness),
                               0.0f, 1.0f);
        const Color sc = to_scene(mr.sheenColor, linear);
        const bool mrSheen = mr.sheenColor.r > 0.0f || mr.sheenColor.g > 0.0f || mr.sheenColor.b > 0.0f;
        const bool modelSheen = g.sheenColor != MaterialLayers{}.sheenColor;
        sheen[0] = mrSheen ? sc.r : g.sheenColor[0];
        sheen[1] = mrSheen ? sc.g : g.sheenColor[1];
        sheen[2] = mrSheen ? sc.b : g.sheenColor[2];
        sheenRough = std::clamp(
            pick(mr.sheenRoughness, defaults.sheenRoughness, modelSheen ? g.sheenRoughness : defaults.sheenRoughness),
            0.0f, 1.0f);
        aniso = std::clamp(pick(mr.anisotropy, 0.0f, g.anisotropy), -1.0f, 1.0f);
        rotation = num(mr.anisotropyRotation, 0.0f) != 0.0f ? num(mr.anisotropyRotation, 0.0f) * (3.14159265f / 180.0f)
                                                            : g.anisotropyRotation;
        spec = std::clamp(pick(mr.specular, 1.0f, g.specular), 0.0f, 1.0f);
        for (int i = 0; i < 3; ++i) specColor[i] = g.specularColor[std::size_t(i)];
        hair = std::clamp(pick(mr.hair, defaults.hair, g.hair), 0.0f, 1.0f);
        hairShift = std::clamp(pick(mr.hairShift, defaults.hairShift, g.hairShift), -1.0f, 1.0f);
        hairShift2 =
            std::clamp(pick(mr.hairSecondaryShift, defaults.hairSecondaryShift, g.hairSecondaryShift), -1.0f, 1.0f);
        hairWrap = std::clamp(pick(mr.hairWrap, defaults.hairWrap, g.hairWrap), 0.0f, 1.0f);
        const bool mrHairColor = mr.hairSecondaryColor.r != defaults.hairSecondaryColor.r ||
                                 mr.hairSecondaryColor.g != defaults.hairSecondaryColor.g ||
                                 mr.hairSecondaryColor.b != defaults.hairSecondaryColor.b;
        const Color hc = to_scene(mr.hairSecondaryColor, linear);
        hairColor[0] = mrHairColor ? hc.r : g.hairSecondaryColor[0];
        hairColor[1] = mrHairColor ? hc.g : g.hairSecondaryColor[1];
        hairColor[2] = mrHairColor ? hc.b : g.hairSecondaryColor[2];
        for (float& c : hairColor) c = std::isfinite(c) ? std::clamp(c, 0.0f, 4.0f) : 1.0f;
        hairFlow = mr.hairFlowMap || g.hairFlowMap;
        if (leafLight) {
            leafT = std::clamp(pick(mr.leafTransmission, defaults.leafTransmission, g.leafTransmission), 0.0f, 1.0f);
            leafFalloff = std::clamp(
                pick(mr.leafBacklightFalloff, defaults.leafBacklightFalloff, g.leafBacklightFalloff), 0.0f, 16.0f);
            const bool mrLeafColor = mr.leafTransmissionColor.r != defaults.leafTransmissionColor.r ||
                                     mr.leafTransmissionColor.g != defaults.leafTransmissionColor.g ||
                                     mr.leafTransmissionColor.b != defaults.leafTransmissionColor.b;
            const Color lc = to_scene(mr.leafTransmissionColor, linear);
            leafColor[0] = mrLeafColor ? lc.r : g.leafTransmissionColor[0];
            leafColor[1] = mrLeafColor ? lc.g : g.leafTransmissionColor[1];
            leafColor[2] = mrLeafColor ? lc.b : g.leafTransmissionColor[2];
            for (float& c : leafColor) c = std::isfinite(c) ? std::clamp(c, 0.0f, 4.0f) : 1.0f;
        }
        // Transmission and volume (M73.6b): a MeshRenderer field that is not at its default replaces the model's value, as above.
        const PartTransmission pt = resolve_part_transmission(mr, part, linear);
        ior = pt.ior;
        transmission = pt.transmission;
        thickness = pt.thickness;
        attDistance = pt.attenuationDistance;
        for (int i = 0; i < 3; ++i) attColor[i] = pt.attenuationColor[i];
    }
    fu.fa_layers_a[0] = coat;
    fu.fa_layers_a[1] = coatRough;
    fu.fa_layers_a[2] = aniso;
    fu.fa_layers_a[3] = rotation;
    fu.fa_layers_b[0] = sheen[0];
    fu.fa_layers_b[1] = sheen[1];
    fu.fa_layers_b[2] = sheen[2];
    fu.fa_layers_b[3] = sheenRough;
    fu.fa_layers_c[0] = spec;
    fu.fa_layers_c[1] = ior;
    fu.fa_layers_c[2] = error ? 0.0f : float(part.layersPacked);
    fu.fa_layers_c[3] = 0.0f;  // 1 = alpha to coverage on (the main pass sets it, see draw_meshes)
    for (int i = 0; i < 3; ++i) fu.fa_layers_d[i] = specColor[i];
    // The alphaCutoff of a part with alphaMode "clip" (read by the clip programs of mesh_clip.glsl only).
    fu.fa_layers_d[3] =
        !error && part.alphaClip && std::isfinite(part.alphaCutoff) ? std::clamp(part.alphaCutoff, 0.0f, 1.0f) : 0.0f;
    fu.fa_tr_a[0] = transmission;
    fu.fa_tr_a[1] = thickness;
    fu.fa_tr_a[2] = attDistance;
    for (int i = 0; i < 3; ++i) fu.fa_tr_b[i] = attColor[i];
    fu.fa_layers_e[0] = hair;
    fu.fa_layers_e[1] = hairShift;
    fu.fa_layers_e[2] = hairShift2;
    fu.fa_layers_e[3] = hairWrap;
    for (int i = 0; i < 3; ++i) fu.fa_layers_f[i] = hairColor[i];
    fu.fa_layers_f[3] = hairFlow ? 1.0f : 0.0f;
    fu.fa_leaf_a[0] = leafT;
    fu.fa_leaf_a[1] = leafFalloff;
    fu.fa_leaf_a[2] = 0.0f;
    fu.fa_leaf_a[3] = 0.0f;
    for (int i = 0; i < 3; ++i) fu.fa_leaf_b[i] = leafColor[i];
    fu.fa_leaf_b[3] = 0.0f;
}

// The reflection part of the fragment parameters (mesh_common.glsl fa_atlas, fa_rpa_*, fa_rpb_*; docs/design/ARCHITECTURE_PROBES.md,
// "What the meshes read"): where the atlas and the sky's entry are, and the tile, capture position and box of each probe the mesh picked
// (render_scene.cpp; at most two). A probe that is not in the atlas any more (evicted, its capture not done) is left out and the sky takes
// its share. A capture face (Frame::noProbes) and an unlit mesh read the sky only.
void Renderer::Impl::fill_probe_fs(const DrawContext& ctx, const MeshItem& mi, bool lit, mesh_fa_mesh_fs_params_t& fu) {
    const ProbeSystem& ps = probes;
    const bool atlas = ps.atlas.valid();
    fu.fa_atlas[0] = atlas ? float(ps.atlas.size) : 1.0f;
    fu.fa_atlas[1] = ps.gpu.rgba8() ? 1.0f : 0.0f;
    const bool sky = atlas && ctx.envActive && ps.skyPlaced && ps.skyWrittenFrame != 0;
    fu.fa_atlas[2] = sky ? float(ps.skyTile.x) : 0.0f;
    fu.fa_atlas[3] = sky ? float(ps.skyTile.y) : 0.0f;
    fu.fa_env_sky[3] = sky ? 1.0f : 0.0f;
    float* tile[2] = {fu.fa_rpa_tile, fu.fa_rpb_tile};
    float* pos[2] = {fu.fa_rpa_pos, fu.fa_rpb_pos};
    float* box[2][3] = {{fu.fa_rpa_bx, fu.fa_rpa_by, fu.fa_rpa_bz}, {fu.fa_rpb_bx, fu.fa_rpb_by, fu.fa_rpb_bz}};
    for (int k = 0; k < 2; ++k) {
        for (int c = 0; c < 4; ++c) {
            tile[k][c] = 0.0f;
            pos[k][c] = 0.0f;
            for (int r = 0; r < 3; ++r) box[k][r][c] = 0.0f;
        }
    }
    if (!atlas || !lit || ctx.fr.noProbes || !mi.refl.any()) return;
    float shares[2];
    mi.refl.shares(shares);
    for (int k = 0; k < 2; ++k) {
        const std::uint16_t idx = mi.refl.index[k];
        if (!idx || idx > probeVolumes.size() || !(shares[k] > 0.0f)) continue;
        const ProbeVolume& v = probeVolumes[std::size_t(idx) - 1];
        const auto it = ps.entries.find(v.id);
        if (it == ps.entries.end() || !it->second.placed || !it->second.tileValid) continue;
        const ProbeTile& t = it->second.tile;
        tile[k][0] = float(t.x);
        tile[k][1] = float(t.y);
        tile[k][2] = float(t.resolution);
        tile[k][3] = shares[k];
        pos[k][0] = v.position.x;
        pos[k][1] = v.position.y;
        pos[k][2] = v.position.z;
        pos[k][3] = v.projection ? 1.0f : 0.0f;
        for (int r = 0; r < 3; ++r)
            for (int c = 0; c < 4; ++c) box[k][r][c] = v.rows[r][c];
    }
}

// The standard shading of a surface the prepass and the G-buffer hold: what the kernels light the same way the lit pass
// does. A part with a layer (coat, sheen, anisotropy, hair, leaf light, a changed specular term), with a material of its
// own, with subsurface scattering, an impostor card or water keeps the raster's lights and their maps.
bool Renderer::Impl::rt_many_takes(const MeshItem& mi, const SubMesh& part, bool sssOn, bool linear) const {
    if (mi.impostor || mi.water || mi.shell || (mi.material && mi.material->ok) || (sssOn && sss_scatters(mi)))
        return false;
    if (light_channels_of(*mi.mr) != 1) return false;  // the reservoirs hold the lights of channel 0
    mesh_fa_mesh_fs_params_t fu{};
    fill_layers(fu, *mi.mr, part, mi.material != nullptr, linear,
                !qualityOn || quality.vegetationQuality == render::VegetationQuality::Full);
    const bool sheen = fu.fa_layers_b[0] > 0.0f || fu.fa_layers_b[1] > 0.0f || fu.fa_layers_b[2] > 0.0f;
    const bool specular = fu.fa_layers_c[0] != 1.0f || fu.fa_layers_c[1] != 1.5f || fu.fa_layers_d[0] != 1.0f ||
                          fu.fa_layers_d[1] != 1.0f || fu.fa_layers_d[2] != 1.0f;
    return fu.fa_layers_a[0] <= 0.0f && fu.fa_layers_a[2] == 0.0f && !sheen && !specular && fu.fa_layers_e[0] <= 0.0f &&
           fu.fa_leaf_a[0] <= 0.0f;
}

// Whether the prepass draws this part (prepass_pass and gi_pixel_receiver ask it, so the two never differ): a full shader that keeps out of the
// depth and normal image, a mesh whose buffers failed, and a draw from GPU buffers with no prepass program of the material (the engine's program
// cannot place what the buffers place) are not in the image. `mbu` is resolve_mesh_buffers of the mesh.
static bool prepass_draws_part(const MeshItem& mi, const SubMesh& part, const Renderer::Impl::PartDraw& pd0,
                               const MeshBufferUse& mbu) {
    const MaterialAsset* mat = mi.material && mi.material->ok ? mi.material : nullptr;
    const bool skinned = mi.anim && part.skinVb.id;
    const MaterialProgram* custom = pd0.mat ? &pd0.mat->programs[skinned ? kProgPrepassSkin : kProgPrepass] : nullptr;
    return prepass_draws(mat && mat->full && !mat->prepass, mbu,
                         custom && custom->shader.id);  // no program: a twin made before the prepass
}

// Whether the per-pixel GI image holds this part's surface at its pixels (M79-P4b-1): the prepass drew it, and it is not a terrain node or an
// impostor card (their programs and the rays' scene do not agree on the surface, so they keep the probes and the ambient light), and no mesh the
// subsurface pass scatters (`sssOn`): that pass runs before the main pass and lights its image with the probes, and its delta
// strength * (blur(A) - A) must be added over that same light.
static bool gi_pixel_receiver_for(const MeshItem& mi, const SubMesh& part, const Renderer::Impl::PartDraw& pd0,
                                  const MeshBufferUse& mbu, bool sssOn) {
    return !mi.terrain && !mi.impostor && !(sssOn && sss_scatters(mi)) && prepass_draws_part(mi, part, pd0, mbu);
}

// The fragment parameters (fa_mesh_fs_params) of one part (reads ctx.fuScene, or ctx.fuBlend for a blended part, ctx.doShadows).
mesh_fa_mesh_fs_params_t Renderer::Impl::fill_fs(DrawContext& ctx, const MeshItem& mi, const SubMesh& part,
                                                 const PartDraw& d, const MeshBufferUse& mbu, bool blended) {
    const mesh_fa_mesh_fs_params_t& fuScene = blended ? ctx.fuBlend : ctx.fuScene;
    const bool doShadows = ctx.doShadows;
    const MeshRenderer& mr = *mi.mr;
    mesh_fa_mesh_fs_params_t fu = fuScene;
    for (int k = 0; k < render::kVtMaps; ++k)
        if (const render::VtUse* use = d.vt[k]) {
            // A negative start asks the shader to colour what it reads by level and page (the virtualPages view).
            const bool shown = k == 0 && debugView == DebugView::VirtualPages;
            fu.fa_vt[k][0] = shown ? -float(use->base) - 1.0f : float(use->base);
            fu.fa_vt[k][1] = float(use->view.width);
            fu.fa_vt[k][2] = float(use->view.height);
            fu.fa_vt[k][3] = float(use->view.atlasTexels);
        }
    fu.fa_counts[3] = float(
        decal_recv(mr));  // 0 = receives no decal, else 1 + MeshRenderer.decalLayer (the view's decals: fa_counts.y)
    fu.fa_gi[3] = mi.lodFade;  // the dithered LOD cross-fade (mesh_common.glsl fa_lod_dither); 0 = none
    {
        // The wet and snowy look of this mesh (mesh_common.glsl fa_apply_weather): MeshRenderer.weatherResponse scales the wetness, the snow cover and
        // the puddles; the lightning flash (fa_weather.z) is not scaled.
        const float response = weather_response_of(mr);
        fu.fa_weather[0] *= response;
        fu.fa_weather[1] *= response;
        fu.fa_weather[3] *= response;
    }
    fu.fa_gi_px[0] = 0.0f;  // set at the end of the probe block below: it depends on the draw's baked light
    // M127.3 (light_data.glsl fa_light_reaches): 1 + the mesh's channels, or 0 while every light of the view reaches it: the
    // mesh and the lights are on channel 0 and nothing has to be tested.
    const int channels = light_channels_of(mr);
    fu.fa_gi_px[1] = (ctx.lightChannelsInUse || channels != 1) ? float(channels + 1) : 0.0f;
    const Retro3dLook retro = mesh_retro(
        ctx.fr, ctx.retroScene, *mi.mr);  // M80.4: the colour depth, its dither and the affine mapping of this mesh
    fu.fa_retro[0] = float(retro.depth);
    fu.fa_retro[1] = retro.dither ? 1.0f : 0.0f;
    fu.fa_retro_b[2] = retro.affine ? 1.0f : 0.0f;
    const bool unlit = mr.unlit || d.error || (d.mat && d.mat->lighting == "unlit");
    fill_probe_fs(ctx, mi, !unlit, fu);
    // MeshRenderer.emissiveStrength scales both the component's colour and the model's own emission; a NaN or negative
    // value (a script wrote it) counts as 0, no glow.
    const float strength = mr.emissiveStrength > 0.0f ? std::min(mr.emissiveStrength, 1000.0f) : 0.0f;
    const bool linear = ctx.fr.linear;
    if (!d.error) {
        const Color emissive = to_scene(mr.emissive, linear);
        fu.fa_emissive[0] = emissive.r * strength;
        fu.fa_emissive[1] = emissive.g * strength;
        fu.fa_emissive[2] = emissive.b * strength;
    }
    fu.fa_emissive[3] = unlit ? 1.0f : 0.0f;
    fu.fa_pbr[2] = (doShadows && mr.receiveShadows) ? 1.0f : 0.0f;
    // Contact shadows: an opaque mesh that receives shadows with a program of the engine's template (a full shader has none; a blended or
    // transmissive draw has no prepass at the screen slot). The shadow and prepass passes run before the main pass sets ctx.screenView, so
    // they (and a main pass whose prepass image is missing) draw with it off: the slot there holds the white image, not a prepass.
    fu.fa_ct_a[0] =
        (ctx.contactOn && ctx.screenView.id && !blended && mr.receiveShadows && !(d.mat && d.mat->full)) ? 1.0f : 0.0f;
    // The sun's shadow from the ray traced mask (view 28 holds the kernel's image, set by main_pass when it ran): the same draws take it.
    const bool rtImageOk = ctx.rtShadow.img && ctx.rtShadow.img->ran &&
                           ctx.screenView.id == ctx.rtShadow.img->texture.id && !blended && mr.receiveShadows &&
                           !(d.mat && d.mat->full);
    // 2: the image also holds the colour the glass lets through (rt_shadow_tint).
    const float traced = ctx.rtShadow.tinted ? 2.0f : 1.0f;
    fu.fa_ct_b[1] = rtImageOk && ctx.rtShadow.sunTraced ? traced : 0.0f;
    // M79-P2a-3: the point, spot and area lights of the image's slots take their shadow from it too (fa_shadow_local_rt).
    fu.fa_ct_b[3] = rtImageOk && ctx.rtLocal.traced ? traced : 0.0f;
    // When the scene has casters the rays do not see (terrain, impostors, GPU-driven meshes, cutouts, instances over the cap, BLASes not built yet) the
    // lit pass takes the darker of the mask and the cascades, so those casters keep their shadow (mesh_common.glsl fa_shadow_factor).
    // Glass the rays do not walk (no coloured image this frame) is such a caster too.
    const bool unseen =
        rtScene.stats().untracedCasters > 0 || (rtScene.stats().tintCasters > 0 && !ctx.rtShadow.tinted);
    fu.fa_ct_b[2] = ((fu.fa_ct_b[1] > 0.5f || fu.fa_ct_b[3] > 0.5f) && unseen) ? 1.0f : 0.0f;
    rtShadowDraws.mask += fu.fa_ct_b[1] > 0.5f ? 1 : 0;
    rtShadowDraws.withCascades += fu.fa_ct_b[2] > 0.5f ? 1 : 0;
    rtShadowDraws.local += fu.fa_ct_b[3] > 0.5f ? 1 : 0;
    // M127.2: without rays, the image made from the shadow maps of the translucent casters (shadow_tint.h): the same draws take
    // it, always on top of the maps (which leave those casters out).
    if (ctx.tint.view.id && ctx.screenView.id == ctx.tint.view.id && !blended && mr.receiveShadows &&
        !(d.mat && d.mat->full)) {
        fu.fa_ct_b[1] = ctx.tint.plan.sun ? 2.0f : 0.0f;
        fu.fa_ct_b[3] = ctx.tint.plan.locals > 0 ? 2.0f : 0.0f;
        fu.fa_ct_b[2] = 1.0f;
    }
    bool authoredPart = false;
    const Color partColor = d.error ? Color{} : part_base_color(mr, part, &authoredPart);
    const Color base = d.error ? Color{1, 0, 1, 1}
                               : to_scene(mr.color, linear) * (authoredPart ? to_scene(partColor, linear) : partColor);
    fu.fa_base_color[0] = base.r;
    fu.fa_base_color[1] = base.g;
    fu.fa_base_color[2] = base.b;
    fu.fa_base_color[3] = base.a;
    // glTF materials bring their own metallic/roughness; primitives use the MeshRenderer's.
    fu.fa_pbr[0] = part.hasPbr ? saturate(part.metallic) : saturate(mr.metallic);
    fu.fa_pbr[1] = part.hasPbr ? saturate(part.roughness) : saturate(mr.roughness);
    if (!d.error) {
        fu.fa_model_emissive[0] = part.emissiveFactor.r * strength;
        fu.fa_model_emissive[1] = part.emissiveFactor.g * strength;
        fu.fa_model_emissive[2] = part.emissiveFactor.b * strength;
    }
    fu.fa_maps[0] = mi.normalTex ? mr.normalScale : part.normalScale;
    fu.fa_maps[1] = part.occlusionStrength;
    fu.fa_maps[2] = d.normal ? 1.0f : 0.0f;
    // How the shader reads each texture (mesh_common.glsl fa_tex_fix): the colour ones as linear light in a linear scene, the data
    // ones (normal, metallic-roughness, occlusion) as the file's values, whichever format the images were made in.
    fu.fa_maps[3] = float(d.tex->tex_fix(linear, true) + 4 * d.emissive->tex_fix(linear, true) +
                          16 * (d.normal ? d.normal->tex_fix(linear, false) : 0) + 64 * d.mr->tex_fix(linear, false) +
                          256 * d.occlusion->tex_fix(linear, false));
    fill_layers(fu, mr, part, d.error, linear,
                !qualityOn || quality.vegetationQuality == render::VegetationQuality::Full);
    // A transmissive draw (M73.6b) reads the refraction atlas at the screen slot, or, with no atlas this frame, is a plain blend (the
    // shader tells them by fa_tr_a.w). An unlit surface or one that draws a full shader transmits nothing.
    if (unlit || (d.mat && d.mat->full) || fu.fa_tr_a[0] <= 0.0f) {
        fu.fa_tr_a[0] = 0.0f;
        fu.fa_tr_a[3] = 0.0f;
    } else {
        fu.fa_tr_a[3] = (blended && ctx.xmit.on) ? (ctx.xmit.traced ? 3.0f : ctx.xmit.coverage ? 1.25f : 1.0f) : 2.0f;
        fu.fa_tr_b[3] = float(ctx.xmit.levels);
    }
    // A Water surface (M109-W2a) transmits nothing of its own: fa_tr_a.w = 1 when the atlas of the opaque picture is bound at view 28 (the
    // refraction and the colour of what is under the water), fa_tr_b.w = 1 when the prepass is bound at the first material texture (the depth).
    if (mi.water) {
        fu.fa_tr_a[3] = (blended && ctx.xmit.on && ctx.xmit.atlasView.id) ? (ctx.xmit.coverage ? 1.25f : 1.0f) : 0.0f;
        fu.fa_tr_b[3] = (blended && ctx.water3d.on && ctx.screenView.id) ? 1.0f : 0.0f;
    }
    // Baked light probes (M73.4d): the SH the mesh receives (coverage 0 = none: the shader keeps the sky's ambient).
    for (int k = 0; k < 9; ++k)
        for (int c = 0; c < 4; ++c) fu.fa_probe_sh[k][c] = 0.0f;
    if (mi.probe && !unlit && !mi.lm.mesh && !d.error) {
        for (int k = 0; k < 9; ++k) {
            fu.fa_probe_sh[k][0] = mi.probe->sh.c[k].x;
            fu.fa_probe_sh[k][1] = mi.probe->sh.c[k].y;
            fu.fa_probe_sh[k][2] = mi.probe->sh.c[k].z;
        }
        fu.fa_probe_sh[0][3] = std::clamp(mi.probe->coverage, 0.0f, 1.0f);
    }
    // The per-pixel ray traced GI replaces the probe and ambient term of the opaque draws of the main pass that have no baked light (bind_textures puts
    // the image at the lightmap slot of the same draws); the shader reads it where fa_lm.z is 0 and the draw has no baked light probes (the baked
    // light keeps its priority, docs/RAY_TRACING.md). Only a draw the prepass drew is a receiver: the image holds the surface of the prepass at each
    // pixel, and a draw it skipped would read the one behind it (or the sky).
    fu.fa_gi_px[0] = (ctx.giPixel.view.id && !blended && !d.lightmap.id && !(fu.fa_probe_sh[0][3] > 0.0f) &&
                      gi_pixel_receiver_for(mi, part, d, mbu, ctx.sssOn))
                         ? 1.0f
                         : 0.0f;
    if (mi.noVolumeLight) fu.fa_pv[1] = 0.0f;  // MeshRenderer.receiveGI off: no ProbeVolume lights it
    if (ctx.giPixel.view.id && !blended) {
        if (fu.fa_gi_px[0] > 0.5f)
            ++giPixelDraws.on;
        else
            ++giPixelDraws.off;
    }
    // Shadows from every light (M125.3b): the image holds what the local lights give the surface at each pixel, so the
    // lit pass leaves them out of its loop.
    // "gather" (globalIllumination): where a surface's light is baked (a lightmap, light probes, a ProbeVolume) that light
    // stays and the gather adds nothing to it (the G-buffer says which: fa_gi_px.w); where the gather does light it, the
    // RealtimeGI grids are left out, or the bounced light would be counted twice. Blended surfaces keep them.
    fu.fa_gi_px[3] = 0.0f;
    if (ctx.softGather > 0 && !unlit) {
        const bool baked = mi.lm.mesh || fu.fa_probe_sh[0][3] > 0.0f || fu.fa_pv[1] > 0.5f;
        fu.fa_gi_px[3] = baked ? 1.0f : 0.0f;
        if (!baked && !blended && !mi.shell && prepass_draws_part(mi, part, d, mbu)) fu.fa_gi[1] = 0.0f;
    }
    fu.fa_gi_px[2] = rtImageOk && ctx.rtShadow.img == ctx.rtShadow.many && lightGrid.params().lightCount > 0 &&
                             rt_many_takes(mi, part, ctx.sssOn, linear) && prepass_draws_part(mi, part, d, mbu)
                         ? (ctx.rtMany.noBakedLocal ? 2.0f : 1.0f)
                         : 0.0f;
    rtShadowDraws.many += fu.fa_gi_px[2] > 0.5f ? 1 : 0;
    if (mi.flash.a > 0.0f && !d.error) {
        // A flash (feel.h) needs no shader change: the surface colour fades to nothing and the emission, which both the lit
        // and the unlit path add at the end (fog comes after), carries the flash colour. Lit meshes keep a little
        // specular and image-based reflection of their own.
        const float k = 1.0f - std::min(mi.flash.a, 1.0f), a = 1.0f - k;
        const Color flashColor = to_scene(mi.flash, linear);
        const float flash[3] = {flashColor.r, flashColor.g, flashColor.b};
        for (int i = 0; i < 3; ++i) {
            fu.fa_base_color[i] *= k;
            fu.fa_emissive[i] = fu.fa_emissive[i] * k + flash[i] * a;
            fu.fa_model_emissive[i] *= k;
        }
    }
    // MeshRenderer.groundBlend (fa_ground_blend): the record of the terrain under the mesh and the metres of the fade.
    fu.fa_retro_b[3] = d.groundBlend ? float(mi.groundUnder->groundRecord + 1) : 0.0f;
    fu.fa_leaf_b[3] = d.groundBlend ? mi.mr->groundBlend : 0.0f;
    return fu;
}

// The material that draws the sky (SceneSettings.skyMaterial), or nullptr: the engine's gradient. A material that did
// not build (its own error was logged when it failed, and the previous good build, when there is one, stays in use) or
// that is not of kind "sky" draws the gradient, and the frame's materialFallbacks names it; a material of the wrong
// kind is reported once.
MaterialAsset* Renderer::Impl::sky_material(const SceneSettings& ss) {
    if (ss.skyMaterial.empty()) {
        warnedSkyMaterial.clear();
        return nullptr;
    }
    // CustomShaders (M89): the slim player has no material programs; the gradient is drawn, and the material is named once.
    if (!customshaders_on()) {
        static const std::string kKind = "material-feature";
        if (assets->failure_logged(kKind, ss.skyMaterial)) return nullptr;  // every frame: the Error is built once
        const Error why = feature_unavailable_error("SceneSettings.skyMaterial '" + ss.skyMaterial + "'",
                                                    Feature::CustomShaders, "skyMaterial from the scene settings");
        assets->note_failure("material-feature", ss.skyMaterial, why.message, why.hint);
        return nullptr;
    }
    MaterialAsset* m = assets->material(ss.skyMaterial);
    const bool sky = m && m->ok && m->kind == MaterialKind::Sky;
    const bool hasProgram = sky && m->programs[0].shader.id != 0;
    if (hasProgram) {
        warnedSkyMaterial.clear();  // a good one is back: the next bad one is reported again
        return m;
    }
    if (std::find(stats.materialFallbacks.begin(), stats.materialFallbacks.end(), ss.skyMaterial) ==
        stats.materialFallbacks.end())
        stats.materialFallbacks.push_back(ss.skyMaterial);
    // Built but unusable: another kind, or a sky with no GPU program (the build error of a broken one is logged by
    // Assets).
    if (m && m->ok && warnedSkyMaterial != m->path) {
        warnedSkyMaterial = m->path;
        if (sky)
            FA_ERROR("render",
                     "SceneSettings.skyMaterial '{}' built but has no GPU program, so the built-in sky is drawn. Hint: "
                     "run `factoria validate` and check the graphics driver log lines above.",
                     m->path);
        else
            FA_ERROR(
                "render",
                "SceneSettings.skyMaterial '{}' is a \"{}\" material, not a \"sky\" one, so the built-in sky is "
                "drawn. Hint: set \"kind\": \"sky\" in the material (docs/SHADERS.md, \"Sky materials\"), or point "
                "skyMaterial at a sky material.",
                m->path, material_kind_name(m->kind));
    }
    return nullptr;
}

void Renderer::Impl::material_inputs(const MeshItem& mi, MaterialAsset* mat, MaterialInputs& in) {
    if (mi.impostor) {  // a card of an impostor: the draw's block and its two atlases (renderer_impostor.h)
        std::memset(in.params, 0, sizeof(in.params));
        std::memcpy(in.params, mi.impostor->params, std::min(sizeof(in.params), sizeof(mi.impostor->params)));
        for (int i = 0; i < 2; ++i) in.textures[i] = mi.impostor->textures[i];
        return;
    }
    if (mi.water) {  // a surface of a Water: the draw's block (renderer_water.h)
        std::memset(in.params, 0, sizeof(in.params));
        std::memcpy(in.params, mi.water->params, std::min(sizeof(in.params), sizeof(mi.water->params)));
        in.water = true;
        return;
    }
    if (mi.terrain) {  // a node of a terrain: the draw's block and textures (renderer_terrain.h)
        std::memset(in.params, 0, sizeof(in.params));
        std::memcpy(in.params, mi.terrain->params, std::min(sizeof(in.params), sizeof(mi.terrain->params)));
        for (int i = 0; i < 4; ++i) in.textures[i] = mi.terrain->textures[i];
        // The ground texture's rows follow the terrain's own (terrain.glsl); -1 in the first says there is none.
        constexpr std::size_t kOwnRows = sizeof(mi.terrain->params) / sizeof(mi.terrain->params[0]);
        std::memcpy(in.params[kOwnRows], mi.terrain->ground, sizeof(mi.terrain->ground));
        in.ground = mi.terrain->ground[0][0] >= 0.0f;
        // The virtualPages debug view colours the ground by the level of the page each pixel reads.
        in.params[kOwnRows + 3][0] = debugView == DebugView::VirtualPages ? 1.0f : 0.0f;
        // Then the relief's rows (terrain.glsl).
        std::memcpy(in.params[kOwnRows + 4], mi.terrain->relief, sizeof(mi.terrain->relief));
        // The vertex stage's copies of the slots (renderer_terrain.cpp, material()): the splat maps in the albedo's, the layers'
        // height maps in the normal maps' and the holes in the control's.
        in.vsTextures[1] = mi.terrain->textures[3];
        in.vsTextures[2] = mi.terrain->reliefMaps;
        in.vsTextures[3] = mi.terrain->holes;
        return;
    }
    pack_material_params(*mat, mi.mr->materialParams, in.params);
    for (std::size_t i = 0; i < mat->textures.size(); ++i)
        in.textures[i] = material_texture(*mat, int(i), mi.mr->materialParams, *assets);
}

// Bindings of a custom program: the engine's textures and the material's, only the slots the program declares (sokol
// rejects a binding the shader does not have). `shadowPass`: the shadow map is being drawn, so it is not sampled.
void Renderer::Impl::bind_textures(DrawContext& ctx, gpu::Bindings& b, const PartDraw& d, const MaterialProgram* prog,
                                   const MaterialInputs& in, bool shadowPass, bool opaquePhase) {
    TextureAsset* white = ctx.white;
    const bool doShadows = ctx.doShadows;
    b.views[VIEW_mesh_fa_tex] = d.tex->gpu_view();
    b.views[VIEW_mesh_fa_shadow_tex] = (doShadows && !shadowPass) ? ctx.shadowSample.texView : white->view;
    b.views[VIEW_mesh_fa_normal_tex] = (d.normal ? d.normal : white)->gpu_view();
    b.views[VIEW_mesh_fa_mr_tex] = d.mr->gpu_view();
    b.views[VIEW_mesh_fa_occlusion_tex] = d.occlusion->gpu_view();
    b.views[VIEW_mesh_fa_emissive_tex] = d.emissive->gpu_view();
    // A virtual map is read from the atlas of its pages (vt_bind set it for this draw).
    constexpr int kVtViews[render::kVtMaps] = {VIEW_mesh_fa_tex, VIEW_mesh_fa_normal_tex, VIEW_mesh_fa_mr_tex,
                                               VIEW_mesh_fa_occlusion_tex, VIEW_mesh_fa_emissive_tex};
    for (int k = 0; k < render::kVtMaps; ++k)
        if (d.vt[k]) b.views[kVtViews[k]] = d.vt[k]->view.atlas;
    if (d.groundBlend && !shadowPass) b.views[VIEW_mesh_fa_emissive_tex] = grounds.colour_atlas();
    b.views[VIEW_mesh_fa_lightmap] = d.lightmap.id ? d.lightmap : white->view;
    // M79-P4b-1: the per-pixel GI image takes the lightmap slot of an opaque draw that has no lightmap (fill_fs sets fa_gi_px for the same draws).
    if (!shadowPass && opaquePhase && !d.lightmap.id && ctx.giPixel.view.id)
        b.views[VIEW_mesh_fa_lightmap] = ctx.giPixel.view;
    b.samplers[SMP_mesh_fa_smp] = gpu.sampler(d.nearest ? SamplerKind::NearestRepeat
                                              : d.clamp ? SamplerKind::Linear  // trilinear, clamped: a canvas's edges
                                                        : SamplerKind::LinearRepeat);
    b.samplers[SMP_mesh_fa_shadow_smp] = gpu.sampler(SamplerKind::Nearest);
    // The light data of the view (the shadow pass has no lights: any image does for a program that declares the slot).
    b.views[VIEW_mesh_fa_light_tex] = shadowPass ? white->view : ctx.lightView;
    // The light atlas (LTC tables, cookies, IES profiles): the image the view's lights were laid out in, else the white image (nothing
    // reads it while no light has the data texture's extension texels).
    b.views[VIEW_mesh_fa_light_atlas] = (!shadowPass && ctx.lightAtlasView.id) ? ctx.lightAtlasView : white->view;
    b.views[VIEW_mesh_fa_decal_tex] = shadowPass ? white->view : ctx.decalView;
    // The screen slot (view 28): the prepass in the opaque phase of a frame with contact shadows; in the blended phase of a frame with a
    // transmissive draw, the refraction atlas (renderer_xmit.h); a white image otherwise (no fragment reads it).
    gpu::View screenSlot = white->view;
    if (!shadowPass) {
        if (opaquePhase && (ctx.contactOn || ctx.rtShadow.img || ctx.tint.view.id) && ctx.screenView.id)
            screenSlot = ctx.screenView;
        else if (!opaquePhase && ctx.xmit.on && ctx.xmit.atlasView.id)
            screenSlot = ctx.xmit.atlasView;
    }
    b.views[VIEW_mesh_fa_screen_tex] = screenSlot;
    // The sky environment (renderer_env.h): the baked cube (the reflection and the SH of the ambient), or a black one while the meshes use the gradient (every
    // mesh program of the main pass declares the slots; a custom program that does not has them dropped below).
    b.views[kMaterialEnvView] = probes.atlas.valid() ? probes.atlas.tex : white->view;
    b.samplers[kMaterialEnvSampler] = gpu.sampler(SamplerKind::LinearClamp);
    if (!prog) return;
    // A Water surface (M109-W2a) reads the scene depth in its blended draw: the prepass image at the first material texture, the white image
    // (that fill_fs does not announce: fa_tr_b.w = 0) where there is none.
    if (in.water) {
        b.views[kMaterialFirstView] =
            (!shadowPass && !opaquePhase && ctx.water3d.on && ctx.screenView.id) ? ctx.screenView : white->view;
        // The ocean's FFT tile (the second material texture, read by the fragment and, at the vertex copy of the slot, the vertex stage: in the
        // shadow pass too, the casters move with it); a frame without one binds the white image, which a draw with fa_w13 = 0 never reads.
        const gpu::View fft = ctx.oceanFft.on && ctx.oceanFft.view.id ? ctx.oceanFft.view : white->view;
        b.views[kMaterialFirstView + 1] = fft;
        b.views[kMaterialVsFirstView + 1] = fft;
        b.samplers[kMaterialVsFirstSampler + 1] = gpu.sampler(SamplerKind::Nearest);
        // The traced mirror (M109-W2e, the fourth material texture) in the blended draw of a frame whose kernel ran; the white image (that
        // fa_w12.y = 0 tells the shader not to read) otherwise.
        b.views[kMaterialFirstView + 3] =
            (!shadowPass && !opaquePhase && ctx.waterRt.view.id) ? ctx.waterRt.view : white->view;
    }
    // ... and the ripples at the third (the second is the ocean's FFT tile): the white image where the job made none.
    if (in.water) b.views[kMaterialFirstView + 2] = ctx.rippleView.id ? ctx.rippleView : white->view;
    if (d.mat)
        for (std::size_t i = 0; i < d.mat->textures.size(); ++i) {
            b.views[kMaterialFirstView + int(i)] = in.textures[i]->gpu_view();
            b.samplers[kMaterialFirstSampler + int(i)] = gpu.sampler(d.mat->textures[i].sampler);
            // The same texture for vertex(): the vertex stage's copy of the slot (dropped below when the program has
            // none).
            b.views[kMaterialVsFirstView + int(i)] = b.views[kMaterialFirstView + int(i)];
            b.samplers[kMaterialVsFirstSampler + int(i)] = b.samplers[kMaterialFirstSampler + int(i)];
            if (in.vsTextures[i]) b.views[kMaterialVsFirstView + int(i)] = in.vsTextures[i]->gpu_view();
        }
    if (in.ground) {  // the terrain's maps are white: the ground's atlases and the light data (their page table) instead
        b.views[VIEW_mesh_fa_tex] = grounds.colour_atlas();
        b.views[VIEW_mesh_fa_mr_tex] = grounds.surface_atlas();
        b.views[VIEW_mesh_fa_light_tex] = ctx.lightView;
    }
    for (int i = 0; i < gpu::kMaxViews; ++i)
        if (!((prog->viewMask >> i) & 1u)) b.views[i] = {};
    for (int i = 0; i < gpu::kMaxSamplers; ++i)
        if (!((prog->samplerMask >> i) & 1u)) b.samplers[i] = {};
}

// ---- 2D light buffer ----
// Lit visuals without a normal map read the point lights added up in a light buffer instead of looping over them per
// pixel, so the number of lights costs only the pixels the lights cover. The pass runs when the world group has such
// a visual, a point light exists and the camera is orthographic (a perspective camera has no screen-space map of the
// 2D plane); else flat visuals use the loop over the first kDirectLights2D lights (litMode 0) or, with no point light,
// just the ambient and directional lights (litMode 2). Visuals with a normal map always use the loop (the direction of
// each light matters), and the screen-space groups too.
// Reads: fr (lights2d, shadowRows, camera, viewport), ctx.gWorld, ctx.ss.lightScale, ctx.partial, plan.view (no light buffer
// for a view), gpu light state. Writes: ctx.litMode, ctx.shadowRowsTex (uploads the shadow-rows texture), lightW / lightH and
// the light target (ensure_light_target). It draws nothing: litMode 1 is the graph's "light-buffer" pass (light_pass).
void Renderer::Impl::light_plan(DrawContext& ctx) {
    Frame& fr = ctx.fr;
    const JobPlan& plan = ctx.plan;
    const SceneSettings& ss = ctx.ss;
    const DrawContext::Group& gWorld = ctx.gWorld;
    int& litMode = ctx.litMode;
    gpu::View& shadowRowsTex = ctx.shadowRowsTex;
    bool anyFlatLit = false, anyLit = false;
    std::vector<std::int32_t>
        flatMasks;  // the layer masks of the flat lit batches (the receivers of the light buffers)
    for (const QuadBatch& qb : gWorld.batches) {
        anyLit = anyLit || qb.lit;
        if (qb.lit && !qb.normal) {
            anyFlatLit = true;
            if (std::find(flatMasks.begin(), flatMasks.end(), qb.fx.layers) == flatMasks.end())
                flatMasks.push_back(qb.fx.layers);
        }
    }
    for (const QuadBatch& qb : ctx.gScreen.batches) anyLit = anyLit || qb.lit;
    // The cookies of the lights (Light2D.cookie): one cell of the atlas each, copied by the "light-cookies" pass.
    ctx.cookieCells = anyLit ? plan_cookies(fr) : std::vector<TextureAsset*>{};
    ctx.cookieView = ctx.cookieCells.empty() ? gpu::View{} : cookieTarget.texView;
    int points = 0;
    for (const Light2DData& l : fr.lights2d) points += l.pos[3] >= 0.0f ? 1 : 0;
    shadowRowsTex = upload_shadow_rows(fr);
    float lightScale = ss.lightScale;
    lightScale = std::isfinite(lightScale) ? std::clamp(lightScale, 0.25f, 1.0f) : 1.0f;
    if (qualityOn) lightScale = std::max(0.25f, std::min(lightScale, quality.lightScale));  // the graphics preset's cap
    if (anyFlatLit && !fr.cam.perspective && gpu.light_format() != gpu::PixelFormat::None) {
        if (points == 0) {
            litMode = 2;
        } else if (!plan.view && gpu.light_ready()) {
            // M74 light layers: one buffer per distinct set of point lights the receivers in view reach (light_layers.h); one for
            // the default scene, whose every light is on every layer.
            ctx.layerPlan = plan_light_layers(fr.lights2d, flatMasks, true);
            if (ctx.layerPlan.overflowed && !warnedLightBuffers2d) {
                warnedLightBuffers2d = true;
                FA_WARN("render",
                        "The lit sprites, shapes and tilemaps in view reach more different sets of Light2D than the {} "
                        "light "
                        "buffers a frame has. Those past the first {} sets are shaded per pixel by the first {} lights "
                        "only, so "
                        "the other lights do not light them. Hint: use fewer distinct lightLayers masks on the visuals "
                        "in view, "
                        "or give the lights that must stay apart distinct bits.",
                        kMaxLightBuffers2D, kMaxLightBuffers2D, kDirectLights2D);
            }
            if (ctx.layerPlan.buffers.empty()) {
                litMode = 2;  // no mask reaches a point light: ambient and directional lights only
            } else if (ensure_light_target(lightScale, int(ctx.layerPlan.buffers.size()))) {
                litMode = 1;  // the buffers are the game target's size
            }
        }
    }
}

// ---- 2D global illumination ----
// The field of a 2D camera job (gi2d.h): when the scene has an enabled GlobalIllumination2D and the GPU has RGBA16F targets, the job gets a
// slot of images sized from its view and the settings, and the CPU gathers what glows and what blocks light into it; build_graph declares
// the passes that draw them. Without the component nothing is made. Reads: world (GlobalIllumination2D), fr (camera, mask), ctx.camPx,
// plan.view. Writes: ctx.gi2d, gi2d (slots, lastSettings).
void Renderer::Impl::gi2d_plan(DrawContext& ctx) {
    Frame& fr = ctx.fr;
    ctx.gi2d = Gi2dJobPlan{};
    if (ctx.plan.view || !fr.wantWorld || fr.cam.perspective || ctx.camPx.w <= 0 || ctx.camPx.h <= 0) return;
    Gi2dSettings s = gi2d_settings(ctx.world);
    gi2d.lastSettings = s;
    if (qualityOn) {  // the graphics preset's caps (the report above keeps what the scene asks for)
        if (!quality.gi2d) s.on = false;
        s.quality = std::min(s.quality, quality.gi2dQuality);
        s.resolutionScale = std::max(0.1f, std::min(s.resolutionScale, quality.gi2dResolutionScale));
    }
    if (!s.on) return;
    if (framePost)
        gi2d.note_gi_asked();  // only the game's frames count (an offscreen shot or probe keeps the warnings)
    if (!Gi2dSystem::float_targets_ok(gpu.device())) {
        if (!gi2d.warned_unsupported) {
            gi2d.warned_unsupported = true;
            FA_WARN("render", "{}", Gi2dSystem::unsupported_message(Renderer::backend_name()));
        }
        return;
    }
    const Rect& vis = fr.cam.visible;
    const float ppu = vis.w > 0.0f ? float(double(ctx.camPx.w) / double(vis.w)) : 0.0f;
    const Gi2dGeometry geom = gi2d_geometry(vis, ppu, s, ctx.world.origin().x, ctx.world.origin().y);
    if (!geom.valid) return;
    // The cascades' counts for the quality, against the platform's budget (a phone or a browser has the smaller one): over it, no field at all.
    const gpu::DeviceInfo& gfx = gpu.device().info();
    const bool mobile = gfx.backend == gpu::Backend::Gles3 || gfx.backend == gpu::Backend::WebGl2 ||
                        (gfx.backend == gpu::Backend::Metal && gfx.metalTarget == gpu::MetalTarget::Ios);
    const Gi2dCascadePlan cascadePlan = gi2d_cascade_plan(s.quality, geom, mobile);
    // The fields the earlier jobs of this frame already planned, in slots and in bytes (the whole frame has one budget).
    int slot = 0;
    std::uint64_t usedBytes = 0;
    for (const auto& c : jobContexts) {
        const DrawContext* other = static_cast<const DrawContext*>(c.get());
        if (c.get() == &ctx || !other->gi2d.active || !other->gi2d.field) continue;
        ++slot;
        usedBytes += other->gi2d.field->cascade.totalBytes;  // at most 4 fields of at most 2^32 bytes each: no overflow
    }
    const std::string why = cascadePlan.ok ? gi2d_total_budget_why(usedBytes, cascadePlan, mobile) : cascadePlan.why;
    if (!why.empty()) {
        // Once per reason: another quality, range or size says so again.
        if (gi2d.budget_warn_once(why)) {
            FA_WARN("render", "2D global illumination is off: {} The scene is drawn without it.{}", why,
                    gi2d.lastWasLimit ? Gi2dSystem::budget_limit_note() : "");
        }
        return;
    }
    Gi2dField* field = gi2d.acquire(gpu.device(), slot, geom, cascadePlan);
    if (!field) return;
    field->settings = s;
    field->job = ctx.plan.name;
    field->camera = history_key(fr, ctx.plan.eye);
    auto gather = std::make_shared<Gi2dGather>();
    gi2d_gather(ctx.world, fr, geom, *gather);
    field->stats = *gather;
    if (gather->dropped > 0 && !gi2d.warned_dropped) {
        gi2d.warned_dropped = true;
        FA_WARN("render",
                "2D global illumination: {} emitting or occluding quads are over the {} a field draws and were left "
                "out of the field. "
                "Hint: GlobalIllumination2D.range limits what the field covers; lower it, or merge tiles into fewer "
                "Tilemap cells.",
                gather->dropped, kGi2dMaxQuads);
    }
    ctx.gi2d.active = true;
    ctx.gi2d.field = field;
    ctx.gi2d.gather = std::move(gather);
    if (assets && assets->white()) ctx.gi2d.white = assets->white()->gpu_view();
}

// The light buffer's pass (light_plan chose litMode 1): every point light of the camera is a quad added into the buffer.
// Reads: fr (lights2d, shadowRows, camera, viewport), ctx.partial, ctx.shadowRowsTex, lightW / lightH, the light target.
// Writes: the light target; stats.drawCalls.
void Renderer::Impl::light_pass(DrawContext& ctx) {
    Frame& fr = ctx.fr;
    const bool partial = ctx.partial;
    const gpu::View shadowRowsTex = ctx.shadowRowsTex;
    static const float kCorner[4][2] = {{-1, -1}, {1, -1}, {1, 1}, {-1, 1}};
    static_assert(kMaxLights2D <= kMaxQuadsPerDraw, "every light of a buffer is drawn by one draw call");
    // One buffer per set of lights the layer plan made (light_layers.h); the default scene has one, holding every point light.
    const std::size_t buffers = std::max<std::size_t>(1, ctx.layerPlan.buffers.size());
    for (std::size_t bi = 0; bi < buffers; ++bi) {
        std::vector<LightVertex> lv;
        auto add_light = [&](const Light2DData& l) {
            const CookieShaderData cd = cookie_shader_data(l, gpu.is_gl());
            for (const auto& c : kCorner) {
                LightVertex v{};
                v.corner[0] = c[0];
                v.corner[1] = c[1];
                std::memcpy(v.pos, l.pos, sizeof(float) * 4);
                std::memcpy(v.color, l.color, sizeof(float) * 4);
                v.shadow[0] =
                    l.extra[0] >= 0.0f && fr.shadowRows > 0 ? (l.extra[0] + 0.5f) / float(fr.shadowRows) : -1.0f;
                v.shadow[1] = l.shadowSize;
                std::memcpy(v.cookie, cd.cell, sizeof(float) * 4);
                std::memcpy(v.cookieXf, cd.xf, sizeof(float) * 4);
                lv.push_back(v);
            }
        };
        if (ctx.layerPlan.buffers.empty()) {
            for (const Light2DData& l : fr.lights2d)
                if (l.pos[3] >= 0.0f) add_light(l);
        } else {
            for (int li : ctx.layerPlan.buffers[bi]) add_light(fr.lights2d[std::size_t(li)]);
        }
        gpu::CommandList& cl = gpu.commands();
        const gpu::Buffer lb = gpu.acquire_transient(lv.size() * sizeof(LightVertex));
        gpu::BufferWrite wd;
        wd.data = gpu::Range{lv.data(), lv.size() * sizeof(LightVertex)};
        wd.buffer = lb;
        cl.write_buffer(wd);

        PassDesc lp = pass_into(light_buffer(int(bi)), "light-buffer");
        lp.colorLoad = gpu::LoadAction::Clear;
        lp.clearColor = {0, 0, 0, 0};
        lp.colorStore = gpu::StoreAction::Store;
        cl.begin_pass(lp);
        // The lights of this camera go to its rectangle of the buffer; the lit visuals of the camera read nothing else.
        if (partial) apply_view(cl, px_rect(fr.cam.viewport, lightW, lightH));
        cl.set_pipeline(gpu.light_pipeline());
        gpu::Bindings b;
        b.vertexBuffers[0] = lb;
        b.indexBuffer = gpu.quad_index_buffer();
        b.views[VIEW_light_shadow_tex] = shadowRowsTex.id ? shadowRowsTex : assets->white()->view;
        b.views[VIEW_light_cookie_tex] = ctx.cookieView.id ? ctx.cookieView : assets->white()->view;
        b.samplers[SMP_light_shadow_smp] = gpu.sampler(SamplerKind::Nearest);
        b.samplers[SMP_light_cookie_smp] = gpu.sampler(SamplerKind::LinearClamp);
        cl.set_bindings(b);
        light_light_vs_params_t vu{};
        copy_mat(vu.view_proj, fr.cam.drawViewProj);
        apply_uniforms(cl, UB_light_light_vs_params, vu);
        light_light_fs_params_t fu{};
        fu.range[0] = 1.0f / gpu.light_range();
        apply_uniforms(cl, UB_light_light_fs_params, fu);
        cl.draw(0, int(lv.size() / 4) * 6, 1);
        cl.end_pass();
        ++stats.drawCalls;
    }
}

// ---- shadow pass ----
// Meshes cast with the engine's depth-only programs, except materials with their own shadow programs (vertex() moves the
// shadow, alphaMode "clip" cuts holes into it).
// Reads: ctx.doShadows, ctx.opaque / ctx.blended and their batches, ctx.shadowInst, ctx.vuScene,
// ctx.white and ctx.fuScene (part_draw, bind_textures, fill_fs), the shadow targets.
// Writes: the shadow atlas (ctx.shadowTgt); stats.drawCalls.
//
// Parallel recording (M77-P10d, Gpu::parallel_recording(): D3D12 and Vulkan): the views are split into at most
// kShadowRecordGroups groups of consecutive views (the split depends on the number of views only, never on the threads), each
// group is captured on this thread (the draw loop makes pipelines and reads the caches: render-thread work) and replayed into a
// list of its own on the job threads, and the lists are submitted after the frame's list in group order. Every view draws only
// into its own tile, so the first group's pass clears the atlas and the later ones load the colour (their tiles' depth is
// cleared again, which is what the first clear left there): the atlas is the one a single pass draws.
namespace {
constexpr int kShadowRecordGroups = 4;
}  // namespace

void Renderer::Impl::shadow_pass(DrawContext& ctx) {
    ctx.rtShadow.settle();
    auto pass_desc = [&](bool first) {
        PassDesc sp = pass_into(ctx.shadowTgt, "shadow");
        sp.colorLoad = first ? gpu::LoadAction::Clear : gpu::LoadAction::Load;
        sp.clearColor = {1, 1, 1, 1};
        sp.colorStore = gpu::StoreAction::Store;
        sp.depthLoad = gpu::LoadAction::Clear;
        sp.clearDepth = 1.0f;
        return sp;
    };
    // M79-P2a-3: the maps of the lights whose shadow the rays make are not drawn when nothing would read them: the passes of the traced image are declared,
    // the pack pass ran before this one (build_graph orders the shadow pass after it: `img->ran`), the scene's TLAS is built (it is, by
    // rt-accel, the first pass of the job), every caster of the frame is in it, the effects have not failed, and every
    // receiver of the job takes its shadow from the image (no blended mesh, decal, terrain, full-shader material, transmissive or subsurface draw: those
    // draws read the map). The atlas is still allocated and cleared (the sun's cascades and the lights beyond the cap use it).
    ctx.rtLocal.skipView.clear();
    if (ctx.rtShadow.many && ctx.rtShadow.img == ctx.rtShadow.many) rt_many_skip_maps(ctx);
    if (ctx.rtLocal.traced && ctx.rtShadow.img && ctx.rtShadow.img->ran && rtScene.tlas().valid() &&
        rtScene.stats().untracedCasters == 0 && (rtScene.stats().tintCasters == 0 || ctx.rtShadow.tinted) &&
        rtEffects.failure().empty() && ctx.blended.empty() && ctx.decals.empty() && ctx.terrainDraws.empty() &&
        !ctx.xmit.want && !ctx.sssOn) {
        bool onlyEngineMaterials = true;
        for (const MeshItem& it : ctx.opaque)
            onlyEngineMaterials = onlyEngineMaterials && !(it.material && it.material->ok && it.material->full);
        if (onlyEngineMaterials) {
            ctx.rtLocal.skipView.assign(ctx.viewProj.size(), 0);
            // The volumetric fog's march reads the local maps too (vol_shadow_local): the map of a traced light that the march lights (the fog is on for this
            // camera and the light's `volumetric` is above 0, the test renderer_volumetric.cpp's usable-light check makes) is drawn, or its shafts would go
            // through the casters. A traced light with no volumetric share skips its map as before.
            for (const render::LocalShadowLight& l : ctx.localPlan.lights) {
                const LightData& ld = ctx.lights[std::size_t(l.light)];
                if (ld.rtSlot > 0 && !(ctx.postPlan.vol.on && ld.volumetric > 0.0f))
                    for (int f = 0; f < l.tiles; ++f) ctx.rtLocal.skipView[std::size_t(l.firstTile + f)] = 1;
            }
        }
    }
    // M125: while the coloured shadows run, the glass the rays colour is not drawn into the maps of the lights whose shadow
    // they make. A receiver takes the darker of its rays and its map, times the glass's colour (mesh_common.glsl), and one
    // that reads no colour is lit as if the glass were not there. A view without the image (another camera's job, a pass
    // that did not run) draws the glass as ever.
    ctx.rtShadow.glassOut.clear();
    if (ctx.tint.plan.on) {
        // M127.2: the same for the casters that are in the maps of the translucent ones.
        ctx.rtShadow.glassOut.assign(ctx.viewProj.size(), 0);
        if (ctx.tint.plan.sun)
            for (int view = 0; view < ctx.sunViews && view < int(ctx.viewProj.size()); ++view)
                ctx.rtShadow.glassOut[std::size_t(view)] = 1;
        for (const render::LocalShadowLight& l : ctx.localPlan.lights)
            if (ctx.lights[std::size_t(l.light)].rtSlot > 0)
                for (int f = 0; f < l.tiles; ++f) ctx.rtShadow.glassOut[std::size_t(l.firstTile + f)] = 1;
    }
    if (ctx.rtShadow.tinted && ctx.rtShadow.img && ctx.rtShadow.img->ran) {
        ctx.rtShadow.glassOut.assign(ctx.viewProj.size(), 0);
        if (ctx.rtShadow.sunTraced)
            for (int view = 0; view < ctx.sunViews && view < int(ctx.viewProj.size()); ++view)
                ctx.rtShadow.glassOut[std::size_t(view)] = 1;
        if (ctx.rtLocal.traced)
            for (const render::LocalShadowLight& l : ctx.localPlan.lights)
                if (ctx.lights[std::size_t(l.light)].rtSlot > 0)
                    for (int f = 0; f < l.tiles; ++f) ctx.rtShadow.glassOut[std::size_t(l.firstTile + f)] = 1;
    }
    std::vector<int> placed;  // the views shadow_views draws
    for (int view = 0; view < int(ctx.viewProj.size()); ++view) {
        const render::ShadowTile& tile = ctx.atlas.tiles[std::size_t(view)];
        if (tile.placed() && !(view >= ctx.cascades && view < ctx.sunViews) &&
            !(std::size_t(view) < ctx.rtLocal.skipView.size() && ctx.rtLocal.skipView[std::size_t(view)]))
            placed.push_back(view);
    }
    if (!gpu.parallel_recording() || placed.size() < 2) {
        gpu::CommandList& cl = gpu.commands();
        cl.begin_pass(pass_desc(true));
        shadow_views(ctx, cl, 0, int(ctx.viewProj.size()));
        cl.end_pass();
        return;
    }
    // min(views, 4) groups of consecutive views, as even as the count allows (5 views: 1, 1, 1, 2).
    const std::size_t views = placed.size();
    const std::size_t groups = std::min<std::size_t>(views, kShadowRecordGroups);
    while (shadowCaptures.size() < groups) shadowCaptures.push_back(std::make_unique<render::CommandCapture>());
    for (std::size_t g = 0; g < groups; ++g) {
        render::CommandCapture& cap = *shadowCaptures[g];
        cap.clear();
        const std::size_t first = g * views / groups, last = (g + 1) * views / groups;
        cap.begin_pass(pass_desc(g == 0));
        shadow_views(ctx, cap, placed[first], placed[last - 1] + 1);
        cap.end_pass();
    }
    // Every list is begun here, so a job that fails leaves an empty pass at worst, never a list that is not there.
    gpu::Device& device = gpu.device();
    std::array<gpu::CommandList*, kShadowRecordGroups> lists{};
    for (std::size_t g = 0; g < groups; ++g) lists[g] = &device.begin_commands("shadow", gpu::QueueKind::Graphics);
    const Result<void> recorded = jobs::parallel_for("render.shadow_record", groups, 1, [&](const jobs::Chunk& c) {
        for (std::size_t g = c.begin; g < c.end; ++g) shadowCaptures[g]->replay(*lists[g]);
    });
    if (!recorded) {
        // A chunk that failed may have left its list inside the pass: close every list, so the device finds none open at
        // submit. Warned once: a failure that repeats would fill the log at the frame rate.
        // Passes do not nest, so one end_pass closes it (a loop could spin on a list the device refuses to touch).
        for (std::size_t g = 0; g < groups; ++g)
            if (lists[g]->pass_state() != gpu::PassState::None) lists[g]->end_pass();
        if (!warnedShadowRecord) {
            warnedShadowRecord = true;
            FA_ERROR("render", "The shadow views could not be recorded (this message is shown once): {}",
                     recorded.error().message);
        }
    }
    gpu.submit_in_order(std::span<gpu::CommandList* const>(lists.data(), groups));
}

void Renderer::Impl::shadow_views(DrawContext& ctx, gpu::CommandList& cl, int viewFirst, int viewEnd) {
    const std::vector<MeshBatch>& opaqueBatches = ctx.opaqueBatches;
    const std::vector<MeshBatch>& blendedBatches = ctx.blendedBatches;
    const std::vector<MeshItem>& opaque = ctx.opaque;
    const std::vector<MeshItem>& blended = ctx.blended;
    const gpu::Buffer shadowInst = ctx.shadowInst;
    const mesh_fa_mesh_vs_params_t& vuScene = ctx.vuScene;
    mesh_fa_mesh_vs_params_t u = vuScene;  // the shadow programs read fa_light_vp (fa_view_proj is unused)
    // One draw per batch and view (a cascade of the sun, a tile of a local light), each into its own tile of the atlas: the viewport and
    // the scissor are the tile (y from the top). A batch's runs are in ascending view order, so each batch keeps a cursor (which skips
    // the runs of the views before viewFirst).
    const std::vector<ShadowRun>& runs = ctx.shadowRuns;
    std::array<std::vector<std::uint32_t>, 2> cursors;
    cursors[0].assign(opaqueBatches.size(), 0);
    cursors[1].assign(blendedBatches.size(), 0);
    for (int view = viewFirst; view < viewEnd && view < int(ctx.viewProj.size()); ++view) {
        const render::ShadowTile& tile = ctx.atlas.tiles[std::size_t(view)];
        if (!tile.placed() || (view >= ctx.cascades && view < ctx.sunViews)) continue;
        if (std::size_t(view) < ctx.rtLocal.skipView.size() && ctx.rtLocal.skipView[std::size_t(view)])
            continue;  // M79-P2a-3: traced
        cl.set_viewport(tile.x, tile.y, tile.size, tile.size, true);
        cl.set_scissor(tile.x, tile.y, tile.size, tile.size, true);
        copy_mat(u.fa_light_vp, ctx.viewProj[std::size_t(view)]);
        for (int pass = 0; pass < 2; ++pass) {
            const std::vector<MeshBatch>& batches = pass == 0 ? opaqueBatches : blendedBatches;
            const std::vector<MeshItem>& items = pass == 0 ? opaque : blended;
            for (std::size_t bi = 0; bi < batches.size(); ++bi) {
                const MeshBatch& batch = batches[bi];
                std::uint32_t& cur = cursors[std::size_t(pass)][bi];
                while (cur < batch.runCount && runs[batch.runFirst + cur].view < std::uint32_t(view)) ++cur;
                if (cur >= batch.runCount || runs[batch.runFirst + cur].view != std::uint32_t(view)) continue;
                const ShadowRun& run = runs[batch.runFirst + cur];
                const bool glass = run.glass > 0 && std::size_t(view) < ctx.rtShadow.glassOut.size() &&
                                   ctx.rtShadow.glassOut[std::size_t(view)];
                draw_shadow_run(ctx, cl, u, items, batch, run.first, run.count, run.extra, shadowInst, ctx.shadowExtra,
                                glass ? run.glass : 0, run.glassParts);
            }
        }
    }
}

void Renderer::Impl::draw_shadow_run(DrawContext& ctx, gpu::CommandList& cl, mesh_fa_mesh_vs_params_t& u,
                                     const std::vector<MeshItem>& items, const MeshBatch& batch, std::uint32_t first,
                                     std::uint32_t count, std::uint32_t extra, gpu::Buffer inst, gpu::Buffer extraBuf,
                                     std::uint32_t glass, std::uint64_t glassParts,
                                     const render::GpuScene::Job* gpuJob) {
    if (count == 0) return;
    const MeshItem& rep = items[batch.rep];
    u.fa_uv_scale[0] = rep.mr->uvScale.x;
    u.fa_uv_scale[1] = rep.mr->uvScale.y;
    MaterialAsset* mat = rep.material && rep.material->ok ? rep.material : nullptr;
    MaterialInputs inputs{};
    if (mat && (mat->programs[kProgShadow].shader.id || mat->programs[kProgShadowSkin].shader.id))
        material_inputs(rep, mat, inputs);
    if (mat && mat->full && mat->shadow == FullShadow::None) return;        // casts no shadow
    const MeshBufferUse mbu = resolve_mesh_buffers(*assets, compute, rep);  // mesh_buffer_draw.h
    if (mbu.skip) return;
    for (auto& p : rep.mesh->parts) {
        // M125: the run's last `glass` casters cast this part's shadow through the rays (shadow_pass).
        const std::size_t index = std::size_t(&p - rep.mesh->parts.data());
        int casters = mbu.active ? mbu.instances : int(count);
        if (glass > 0 && index < 64 && (glassParts >> index & 1u)) casters -= int(glass);
        if (casters <= 0) continue;
        const bool skinned = rep.anim && p.skinVb.id;
        PartDraw pd = part_draw(ctx, rep, p);
        const auto shadow_params = [&](const MaterialProgram& of) {
            if (of.has_ub(UB_mesh_fa_mesh_fs_params)) {
                mesh_fa_mesh_fs_params_t fu = fill_fs(ctx, rep, p, pd, mbu);
                fu.fa_env_horizon[3] = 0.0f;  // a shadow map is not the jittered picture: no texture LOD bias
                // MeshRenderer.cutoutShadow (M127.2): 2 tells shadow_fs to vary the cut over the surface.
                const CutoutShadow cutout = rep.mr->cutoutShadow;
                if (cutout == CutoutShadow::Soft || (cutout == CutoutShadow::Auto && pd.clip && gpu.scene_a2c(false)))
                    fu.fa_layers_c[3] = 2.0f;
                apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fu);
            }
            if (of.has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
        };
        // A bucket of the GPU scene: `first` is the culling view, the rows and the instance count are the compute pass's.
        render::GpuDrawSlice culled;
        if (batch.gpu) {
            const render::GpuScene::Job* job = gpuJob ? gpuJob : ctx.gpuJob;
            culled = renderScene.gpu_scene()->slice(*job, batch.gpu, first, index);
        }
        // Mesh clusters: the engine takes no other material than its own there, so the programs are its own or the clip ones.
        if (culled.clustered) {
            const render::ClusterProgram which =
                pd.clip ? render::ClusterProgram::ShadowClip : render::ClusterProgram::Shadow;
            const MaterialProgram* of =
                gpu.cluster_program(which, culled.cluster.skinned, &render::ClipMaterial::fragment_desc);
            if (!of || !culled.cluster.data.id) continue;
            u.fa_wind_a[3] =
                cluster_wind_level(gpu, quality.vegetationQuality, rep, p, pd.mat && !(pd.clip && batch.sways));
            cl.set_pipeline(
                gpu.cluster_pipeline(gpu.shadow_target_format(), which, culled.cluster.skinned, true, false));
            gpu::Bindings b;
            if (pd.clip) bind_textures(ctx, b, pd, of, inputs, true);
            render::bind_cluster(gpu, b, culled.cluster, false);
            cl.set_bindings(b);
            if (of->has_ub(UB_mesh_fa_mesh_vs_params)) apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, u);
            shadow_params(*of);
            render::apply_cluster(cl, culled.cluster, 0);
            draw_culled(cl, culled);
            ++stats.drawCalls;
            continue;
        }
        const int slot = skinned ? kProgShadowSkin : kProgShadow;
        const MaterialProgram* prog = pd.mat ? &pd.mat->programs[slot] : nullptr;
        if (prog && !prog->shader.id) prog = nullptr;
        if (mbu.active && !prog) continue;  // the engine's shadow program cannot place what the buffers place
        // Morph targets (M108.1): the shadow of the shape the main pass draws: the material's own shadow program's variant, or
        // the engine's (a material without a shadow program of its own is cast by the engine's).
        int morphBase = part_morph_base(ctx, rep, p);
        if (morphBase >= 0) {
            const MaterialProgram* mp = prog ? material_morph_program(*assets, pd, slot) : nullptr;
            if (mp)
                prog = mp;
            else if (prog || !gpu.shadow_morph_ready(skinned))
                morphBase = -1;
        }
        const bool morphed = morphBase >= 0;
        // The wind (M111.2b): the plant's shadow moves with the plant; its wind program needs the part's channel.
        const int windLvl = mbu.active ? 0 : part_wind(pd, rep, p, batch.sways, skinned, morphed);
        const bool wind = windLvl > 0 && gpu.shadow_wind_ready() && !gpu.wind_failed();
        if (pd.clip && windLvl > 0) prog = &pd.mat->programs[slot];  // the leaf cards' wind program
        u.fa_wind_a[3] = wind ? float(windLvl) : 0.0f;
        // A light's view never mirrors. The engine's shadow program culls nothing and does not ask which side it
        // draws; a material's own may (gl_FrontFacing).
        const render::Gpu::MirroredDraw winding(gpu, prog && rep.mirrored);
        cl.set_pipeline(prog ? gpu.shadow_pipeline(skin_kind(p, skinned), prog->shader, true, pd.mat->extras())
                             : gpu.shadow_pipeline(skin_kind(p, skinned), {}, false, {}, morphed, wind));
        gpu::Bindings b;
        b.vertexBuffers[0] = p.vb;
        b.vertexBufferOffsets[0] = p.vertex_offset();
        b.vertexBuffers[1] = batch.gpu ? culled.rows : inst;
        b.vertexBufferOffsets[1] = int(batch.gpu ? culled.rowOffset : first * kMeshInstanceBytes);
        if (skinned) b.vertexBuffers[2] = p.skinVb;
        if (prog) bind_extras(b, *pd.mat, p, extraBuf, extra);
        if (wind) bind_wind_stream(b, p);  // after the extras: the channel takes the uv1 slot
        b.indexBuffer = p.ib;
        b.indexBufferOffset = batch.gpu ? 0 : p.ibOffset;
        if (skinned || morphed) bind_skin_palette(ctx, gpu, b, prog, rep);
        if (morphed) b.views[kMorphView] = p.morphView;
        if (prog) bind_textures(ctx, b, pd, prog, inputs, true);
        if (mbu.active) bind_mesh_buffers(b, mbu, *prog);
        cl.set_bindings(b);
        if (mbu.active) apply_mesh_base_model(cl, *prog, rep.model);
        if (declares(prog, UB_mesh_fa_mesh_vs_params)) apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, u);
        if ((skinned || morphed) && declares(prog, UB_mesh_fa_skin))
            apply_uniforms(cl, UB_mesh_fa_skin, pack_skin_morph(ctx, skinned ? rep.anim : nullptr, p, morphBase));
        if (prog) {
            shadow_params(*prog);
            apply_material_params(cl, *prog, inputs);
        }
        if (batch.gpu)
            draw_culled(cl, culled);
        else
            cl.draw(0, p.indexCount, casters);
        ++stats.drawCalls;
    }
}

// ---- depth and normal prepass ----
// For the effects that read the scene's depth and normals (ambient occlusion, reflections, fog, sun shafts, depth of field, motion blur,
// outline): the opaque meshes of a camera drawn again into one float image (Gpu::prepass_color_format; r = linear view
// depth, gb = octahedral view-space normal, a = 1 on a mesh) with a depth buffer of its own, never multisampled (a multisampled depth
// cannot be sampled). Blended meshes, the sky, sprites, particles, shapes, text, debug lines and the HUD are not in it, and a CameraView or
// render target never has one. Meshes of a material with alphaMode "clip" cut the same holes as in the main pass (the prepass program runs
// its surface()), and a material's vertex() moves them the same way.

// Does this job draw the prepass? Every camera job that draws the world and has a stack with an effect that reads the depth or the
// normals (or a debug view, or a test that forces an effect) gets its own, when it draws opaque meshes and the GPU can make the image:
// a frame without any of that costs nothing (no pass, no image, no shader). The image has the size of the camera's rectangle of the
// picture (ctx.camPx), so a camera of a split screen reads depth at its own pixels. Reads: ctx.plan, ctx.postPlan, ctx.camPx,
// ctx.opaqueBatches, debugView. Writes: ctx.doPrepass, ctx.debugPrepass.
bool Renderer::Impl::plan_prepass(DrawContext& ctx) {
    const PostPlan& pp = ctx.postPlan;
    ctx.doPrepass = ctx.debugPrepass = ctx.doVelocity = ctx.doGbuffer = false;
    ctx.gbufferTerrainOk = ctx.gbufferImpostorOk = false;
    if ((ctx.plan.view && !ctx.plan.customPost && !ctx.plan.gi && !ctx.vsm) || !ctx.fr.wantWorld || ctx.camPx.w < 1 ||
        ctx.camPx.h < 1)
        return false;
    // A face of a realtime GI capture always has it: the distance of what the probe sees is made from it (renderer_gi.cpp).
    // The velocity alone (or its debug view) is worth a prepass only where collectPrev says the GPU can make the image.
    // The counting views (M88: overdraw, cost, uvDensity) draw an image of their own (plan_debug_view), never the prepass.
    const bool debugPass = debugView != DebugView::None && debugView != DebugView::Cascades &&
                           debugView != DebugView::Occlusion && debugView != DebugView::ShadowPages &&
                           debugView != DebugView::VirtualPages && !is_counting_view(debugView) &&
                           !is_cluster_view(debugView) && (debugView != DebugView::MotionVectors || ctx.collectPrev);
    // An eye whose depth a headset's runtime was promised (xr.depthLayer "prepass").
    const bool eyeDepthAsked = ctx.plan.eye >= 0 && stereoView && stereoView->depth == render::EyeDepth::Prepass;
    if (!(ctx.plan.gi || ctx.hiz || ctx.vsm || pp.needsDepth || pp.needsNormals ||
          (pp.needsVelocity && ctx.collectPrev) || pp.needsGbuffer || debugPass || eyeDepthAsked))
        return false;
    bool anyMesh = false;
    for (const MeshBatch& b : ctx.opaqueBatches) anyMesh = anyMesh || b.mainCount > 0;
    // A custom post pass that reads the depth gets the prepass of a camera with no opaque mesh too: it is cleared to
    // "nothing drawn".
    if (!(anyMesh || pp.custom.reads_prepass() || eyeDepthAsked) || !gpu.prepass_ready())
        return false;  // prepass_ready logs once why it is not
    // Made now (and given back to the pool) so that a GPU that refuses the image is one warning here, not a failed pass.
    TransientDesc d;
    d.width = ctx.camPx.w;
    d.height = ctx.camPx.h;
    d.format = gpu.prepass_target_format();
    d.label = "prepass";
    const std::uint64_t h = transient_targets().pool.acquire(d);
    if (h == 0) {
        if (!prepassWarned) {
            prepassWarned = true;
            FA_ERROR("render",
                     "The depth and normal prepass image ({}x{}) could not be made: the effects that read the depth "
                     "are skipped. "
                     "Hint: lower the window size or the render scale.",
                     ctx.camPx.w, ctx.camPx.h);
        }
        return false;
    }
    transient_targets().pool.release(h);
    ctx.doPrepass = true;
    // M76: the motion vectors go into a second attachment of the same pass when the camera asks and the GPU can make the image. A GPU that
    // cannot (or refuses the image) leaves the velocity out: PostPlan::velocity stays invalid and whoever asked reads the camera alone.
    if (pp.needsVelocity && !ctx.plan.gi && ctx.collectPrev) {
        TransientDesc vd = d;
        vd.format = TargetFormat{Gpu::velocity_format(), gpu::PixelFormat::None, 1};
        vd.label = "velocity";
        if (const std::uint64_t vh = transient_targets().pool.acquire(vd)) {
            transient_targets().pool.release(vh);
            ctx.doVelocity = true;
        }
    }
    // M79-P0c: the thin G-buffer, two RGBA8 images of the prepass's size drawn after it. A GPU that cannot make them (or their shaders) leaves
    // PostPlan::gbufferAlbedo invalid and whoever asked reads its constants.
    if (pp.needsGbuffer && !ctx.plan.gi && gpu.gbuffer_ready()) {
        TransientDesc ad = d;
        ad.format = TargetFormat{Gpu::gbuffer_format(), gpu::PixelFormat::Depth, 1};
        ad.label = "gbuffer-albedo";
        TransientDesc md = d;
        md.format = TargetFormat{Gpu::gbuffer_format(), gpu::PixelFormat::None, 1};
        md.label = "gbuffer-material";
        const std::uint64_t ha = transient_targets().pool.acquire(ad);
        const std::uint64_t hb = ha ? transient_targets().pool.acquire(md) : 0;
        if (hb) transient_targets().pool.release(hb);
        if (ha) transient_targets().pool.release(ha);
        if (ha && hb) {
            ctx.doGbuffer = true;
            // The programs of the terrain and the impostor cards are made now (a frame graph pass makes nothing): one that does not build leaves
            // its draws out of the images, with one logged error.
            bool anyTerrain = false, anyImpostor = false;
            for (const MeshBatch& batch : ctx.opaqueBatches) {
                if (batch.mainCount == 0) continue;
                const MeshItem& mi = ctx.opaque[batch.rep];
                anyTerrain = anyTerrain || mi.terrain;
                anyImpostor = anyImpostor || mi.impostor;
            }
            ctx.gbufferTerrainOk = terrain_on() && anyTerrain && terrains.ensure_gbuffer(gpu.device());
            ctx.gbufferImpostorOk = terrain_on() && anyImpostor && impostors.ensure_gbuffer(gpu.device());
        } else if (!gbufferWarned) {
            gbufferWarned = true;
            FA_ERROR("render",
                     "The thin G-buffer images ({}x{}) could not be made: what asked for the albedo and the roughness "
                     "(DLSS Ray "
                     "Reconstruction, the debug views albedo and material) reads constants instead. Hint: lower the "
                     "window size or "
                     "the render scale.",
                     ctx.camPx.w, ctx.camPx.h);
        }
    }
    ctx.debugPrepass = !ctx.plan.gi &&
                       (debugView == DebugView::Depth || debugView == DebugView::Normals ||
                        (debugView == DebugView::MotionVectors && ctx.doVelocity) ||
                        ((debugView == DebugView::Albedo || debugView == DebugView::Material) && ctx.doGbuffer)) &&
                       gpu.prepass_view_ready();
    return true;
}

// The motion vectors and the reactive mask of the 2D quads of the world (M76-P1d, shaders/quad_motion.glsl). Two passes, each into an
// image of its own, over the batches of ctx.gWorld:
//   "quad-velocity"  writes the velocity of the quads whose coverage is at least one half (a sprite, a tile, a glyph: an alpha-tested
//                    cutout) over what the prepass wrote, where they are in front of it. Blended and additive quads never overwrite it.
//   "quad-reactive"  writes the reactive mask (R8, the MAX of the reactive values), for the quads that are reactive: a blended particle, an
//                    additive quad, what QuadList::set_reactive marked.
// The velocity goes into the prepass's image when the job has one (ctx.doVelocity); a job with no mesh (a 2D scene with temporal antialiasing)
// has an image of its own, cleared to the sentinel, which the resolve reads as "the camera's own motion". Both need the temporal passes to
// ask (PostPlan::needsVelocity / needsReactive), a GPU that can make the images and a quad that writes them: a frame with none of that is the
// frame without this. Reads: ctx.fr (the world's quads, camera), ctx.postPlan, ctx.collectPrev, ctx.doPrepass, ctx.doVelocity.
// Writes: ctx.doQuadVel, ctx.doQuadReact, ctx.ownVelocity, ctx.quadDepthTest, ctx.debugPrepass (the motion vectors view of an own image).
void Renderer::Impl::plan_quad_motion(DrawContext& ctx) {
    ctx.doQuadVel = ctx.doQuadReact = ctx.ownVelocity = ctx.quadDepthTest = false;
    const Frame& fr = ctx.fr;
    const PostPlan& pp = ctx.postPlan;
    if (ctx.plan.gi || ctx.plan.view || !fr.wantWorld || ctx.camPx.w < 1 || ctx.camPx.h < 1 || fr.world.items.empty())
        return;
    bool anyVel = false, anyReact = false;
    for (const QuadItem& it : fr.world.items) {
        if (it.effect || it.instances > 0 || it.quadCount == 0 || it.clip.w > 0) continue;
        if (it.reactive_value() > 0.0f)
            anyReact = true;
        else if (it.blend == BlendMode::Alpha &&
                 !it.use)  // an item with a material of its own writes no velocity (see quad_motion_pass)
            anyVel = true;
    }
    const bool ownVel = anyVel && !ctx.doPrepass && ctx.collectPrev && pp.needsVelocity;
    const bool prepassVel = anyVel && ctx.doVelocity;
    const bool react = anyReact && pp.needsReactive && gpu.reactive_ready();
    if (!(ownVel || prepassVel || react) || !gpu.quad_motion_ready()) return;
    auto can_make = [&](gpu::PixelFormat format, const char* label) {
        TransientDesc d;
        d.width = ctx.camPx.w;
        d.height = ctx.camPx.h;
        d.format = TargetFormat{format, gpu::PixelFormat::None, 1};
        d.label = label;
        const std::uint64_t h = transient_targets().pool.acquire(d);
        if (h == 0) return false;
        transient_targets().pool.release(h);
        return true;
    };
    if (ownVel && can_make(Gpu::velocity_format(), "velocity")) {
        ctx.ownVelocity = ctx.doQuadVel = true;
    } else if (prepassVel) {
        ctx.doQuadVel = true;
    }
    ctx.doQuadReact = react && can_make(Gpu::reactive_format(), "reactive");
    // The quads are tested against the prepass's depth where it is a view depth: a perspective camera. An orthographic one (2D) orders them by
    // the draw order only, as the main pass does.
    ctx.quadDepthTest = ctx.doPrepass && fr.cam.perspective;
    if (ctx.ownVelocity && !ctx.plan.gi && debugView == DebugView::MotionVectors && gpu.prepass_view_ready())
        ctx.debugPrepass = true;
}

// Draws the quads of the world that write the velocity (`reactive` false) or the mask (true) into `t`: the same vertices as the main pass, the
// camera's matrices without the jitter (a motion has none), the per-vertex motion of ctx.vmotion. `depth` is the prepass the quads in front
// of which a mesh stands are tested against (null: no test). `clear`: the image is made here (the sentinel, or 0 for the mask); false: it
// holds the prepass's velocity and the quads are written over it. Reads: ctx.gWorld, ctx.vbuf, ctx.vmotion, ctx.fr.cam, ctx.postPlan.
// Writes: `t`; stats.drawCalls.
void Renderer::Impl::quad_motion_pass(DrawContext& ctx, const Target& t, bool reactive, const Target* depth,
                                      bool clear) {
    PassDesc pd = pass_into(t, reactive ? "quad-reactive" : "quad-velocity");
    pd.colorLoad = clear ? gpu::LoadAction::Clear : gpu::LoadAction::Load;
    pd.clearColor =
        reactive ? gpu::Color{0.0f, 0.0f, 0.0f, 0.0f} : gpu::Color{VelocityRef::kNone, VelocityRef::kNone, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pd);
    const gpu::Pipeline pip = gpu.quad_motion_pipeline(pd.format, reactive);
    if (!pip.id || !ctx.vbuf.id || !ctx.vmotion.id) {
        cl.end_pass();
        return;
    }
    const Frame& fr = ctx.fr;
    quad_motion_quad_motion_vs_params_t vu{};
    copy_mat(vu.draw_vp,
             fr.cam.drawViewProj);  // the matrix the colour and the prepass raster with (the jitter included)
    copy_mat(vu.cur_vp, fr.cam.viewProj);
    copy_mat(vu.prev_vp, ctx.postPlan.prevValid ? ctx.postPlan.prevViewProj : fr.cam.viewProj);
    for (int c = 0; c < 4; ++c)
        vu.depth_row[c] = -fr.cam.view.at(c, 2);  // the view depth of a world point, what the prepass stores
    quad_motion_quad_motion_fs_params_t fu{};
    fu.fcfg[0] = depth && depth->texView.id ? 1.0f : 0.0f;
    const gpu::View preView = depth && depth->texView.id ? depth->texView : assets->white()->view;
    for (const QuadBatch& qb : ctx.gWorld.batches) {
        if (qb.effect || qb.instances > 0 || qb.quadCount == 0) continue;
        // A scissor (a clipped item: only the screen-space quads of a ScrollList have one, and they are not in the world's list) and a
        // material (its `discard`, its vertex()) change which pixels the quads cover, and this pass applies neither. The velocity then writes
        // nothing for such a batch (the camera's motion): a vector over a footprint that is not the colour's would overwrite the surface behind.
        // The mask does write it, over the footprint the quad has with the built-in coverage (its shape, the texture's alpha times the tint's):
        // a mask that is larger than what the material shows only costs a little history there, one that is missing leaves a trail.
        if (qb.clip.w > 0 || (qb.use && !reactive)) continue;
        if (reactive ? !qb.reactive : qb.blend != BlendMode::Alpha) continue;
        cl.set_pipeline(pip);
        apply_uniforms(cl, UB_quad_motion_quad_motion_vs_params, vu);
        apply_uniforms(cl, UB_quad_motion_quad_motion_fs_params, fu);
        std::uint32_t done = 0;
        while (done < qb.quadCount) {
            const std::uint32_t n = std::min<std::uint32_t>(qb.quadCount - done, kMaxQuadsPerDraw);
            gpu::Bindings b;
            b.vertexBuffers[0] = ctx.vbuf;
            b.vertexBufferOffsets[0] = int((qb.firstQuad + done) * 4 * sizeof(Vertex2D));
            b.vertexBuffers[kQuadMotionBuffer] = ctx.vmotion;
            b.vertexBufferOffsets[kQuadMotionBuffer] = int((qb.firstQuad + done) * 4 * kQuadMotionStride);
            b.indexBuffer = gpu.quad_index_buffer();
            b.views[VIEW_quad_motion_tex] = qb.tex->gpu_view();
            b.views[VIEW_quad_motion_pre_tex] = preView;
            b.samplers[SMP_quad_motion_smp] = gpu.sampler(qb.smp);
            b.samplers[SMP_quad_motion_pre_smp] = gpu.sampler(SamplerKind::Nearest);
            cl.set_bindings(b);
            cl.draw(0, int(n * 6), 1);
            ++stats.drawCalls;
            done += n;
        }
    }
    cl.end_pass();
}

// Transmission (M73-P6b, renderer_xmit.h): counts the visible transmissive meshes of the blended phase; when there is one and the copy of the
// opaque picture can be made (the shader compiled, the pool makes the atlas and its level images), the main pass splits after the opaque phase
// (ctx.xmit.want). Without it the draws are blended plainly, with no refraction (the shader's mode 2). A job with no transmissive draw and no Water that
// reads the picture (ctx.water3d.copy) does nothing here, so its frame is the frame without the feature; with only such a Water the copy is level 0 alone. Reads: ctx.blendedBatches, ctx.blended, ctx.camPx, ctx.fr, ctx.plan.
// Writes: ctx.xmit.want, stats.transmissiveMeshes, stats.transmissionPlain.
void Renderer::Impl::plan_transmission(DrawContext& ctx) {
    ctx.xmit = {};
    if (!ctx.fr.wantWorld || !ctx.doMainPass || ctx.camPx.w < 1 || ctx.camPx.h < 1) return;
    const int meshes = transmissive_mesh_count(ctx);
    if (meshes == 0 && !ctx.water3d.copy) return;
    stats.transmissiveMeshes += meshes;
    // A Water reads level 0 of the atlas alone: with no transmissive mesh the pyramid of reductions (and its images) is not made.
    ctx.xmit.maxLevels = meshes > 0 ? kXmitMaxLevels : 1;
    if (xmit.can_make(transient_targets(), gpu, ctx.camPx.w, ctx.camPx.h, ctx.xmit.maxLevels))
        ctx.xmit.want = true;
    else if (meshes > 0)
        ++stats.transmissionPlain;
}

// Water surfaces (M109-W2a, shaders/water3d.glsl): when the job draws one and the quality allows the depth effects (QualityLimits.waterDepth),
// the prepass is asked for (ctx.water3d.want; plan_job turns it into needsDepth before plan_prepass) and, when a visible surface bends or tints
// what is under it (refraction, absorption or caustics above 0), so is the transmission copy of the opaque picture (ctx.water3d.copy, read by
// plan_transmission). It also writes the sun into the rows of every surface (kWaterRowSunDir, kWaterRowSunColor): the caustics follow it, and the
// steps of the reflection walk (kWaterRowReflect; a surface with `reflection` above 0 and steps asks for the copy too: the mirror shows that picture).
// Reads: ctx.blendedBatches, ctx.blended, ctx.lights, ctx.waterDraws. Writes: ctx.water3d, ctx.waterDraws' sun rows.
void Renderer::Impl::plan_water3d(DrawContext& ctx, bool draws) {
    ctx.water3d = {};
    if (!mesh3d_on() || !draws || ctx.fr.cam.studio || !postfx3d_on() || (qualityOn && !quality.waterDepth)) return;
    // The steps of the reflection walk: the quality's ssr (off on low and medium: the probes and the sky only), at most what the shader's loop holds.
    const int reflectSteps = quality.ssr ? std::clamp(quality.ssrSteps, 0, 64) : 0;
    for (const MeshBatch& b : ctx.blendedBatches) {
        if (b.mainCount == 0) continue;
        const MeshItem& mi = ctx.blended[b.rep];
        if (!mi.water) continue;
        ctx.water3d.want = true;
        const float* a = mi.water->params[kWaterRowAbsorption];
        const float* s = mi.water->params[kWaterRowShore];
        if (s[1] > 0.0f || s[2] > 0.0f || a[0] > 0.0f || a[1] > 0.0f || a[2] > 0.0f) ctx.water3d.copy = true;
        if (reflectSteps > 0 && mi.water->params[kWaterPackMaxVec4 + 1][2] >= 0.01f)
            ctx.water3d.copy = true;  // the picture the mirror shows
    }
    if (!ctx.water3d.want) return;
    Vec3 sun{0.0f, 1.0f, 0.0f}, colour{0.0f, 0.0f, 0.0f};
    if (!ctx.lights.empty()) {
        const LightData& l = ctx.lights[0];
        // Water is on light channel 0: a sun off it neither lights it nor makes caustics.
        if ((l.channels & 1) != 0 && l.color.w == 0.0f && l.pos.w == 0.0f && l.color.x + l.color.y + l.color.z > 0.0f) {
            sun = Vec3{l.pos.x, l.pos.y, l.pos.z};  // pos = the direction toward the light
            colour = Vec3{l.color.x, l.color.y, l.color.z};
        }
    }
    for (WaterDraw& d : ctx.waterDraws) {
        d.params[kWaterRowSunDir][0] = sun.x;
        d.params[kWaterRowSunDir][1] = sun.y;
        d.params[kWaterRowSunDir][2] = sun.z;
        d.params[kWaterRowSunColor][0] = std::clamp(colour.x, 0.0f, 16.0f);
        d.params[kWaterRowSunColor][1] = std::clamp(colour.y, 0.0f, 16.0f);
        d.params[kWaterRowSunColor][2] = std::clamp(colour.z, 0.0f, 16.0f);
        d.params[kWaterRowReflect][0] = float(reflectSteps);
        // The ray traced mirror: main_pass sets it once the image exists (M109-W2e).
        d.params[kWaterRowReflect][1] = 0.0f;
    }
}

// M109-W4b: the ocean's FFT detail (renderer_ocean_fft.h). gather_meshes gave every ocean of the job the rows of the tile (kWaterRowOceanFft: all zero
// where the frame makes none: no compute shaders, a quality tier under the smallest tile, no ocean in view), so this only has to make the tile exist and
// say who records it: the first job of the frame that comes here (its spectrum, the water clock) declares the "ocean-fft" pass, the later ones read
// the same image. A job that wants another size than the one recorded (another quality tier in the same frame) or a tile the driver refuses gets its
// rows cleared and draws the Gerstner sum alone.
// Reads: ctx.waterDraws. Writes: ctx.oceanFft, the FFT rows of ctx.waterDraws (cleared on failure), oceanFft, oceanFftFrame, oceanFftPlan.
void Renderer::Impl::plan_ocean_fft(DrawContext& ctx) {
    ctx.oceanFft = {};
    WaterDraw* first = nullptr;
    for (WaterDraw& d : ctx.waterDraws)
        if (d.params[kWaterRowOceanFft][0] > 0.0f) {
            first = &d;
            break;
        }
    if (!first) return;
    const int n = int(first->params[kWaterRowOceanFft][1] + 0.5f);
    auto clear_rows = [&]() {
        for (WaterDraw& d : ctx.waterDraws)
            for (float& f : d.params[kWaterRowOceanFft]) f = 0.0f;
    };
    const bool claimed = oceanFftFrame == frameSerial;
    if ((claimed && oceanFftPlan.n != n) || !oceanFft.prepare(gpu, n)) {
        clear_rows();
        return;
    }
    if (!claimed) {
        const render::OceanFftSpectrum spectrum = render::ocean_fft_spectrum(first->spectrum);
        oceanFftFrame = frameSerial;
        oceanFftPlan.n = n;
        oceanFftPlan.spectrum = spectrum;
        oceanFftPlan.seconds = double(first->params[kWaterPackMaxVec4][0]);
        oceanFftPlan.scale = render::ocean_fft_amp_scale(render::ocean_fft_height_sigma(spectrum));
        ctx.oceanFft.record = true;
    }
    ctx.oceanFft.on = true;
    ctx.oceanFft.view = oceanFft.view();
}

// The image the outline reads. Depth mode needs the prepass (plan_prepass made it or said why not, once); sprite mode needs a coverage
// image of the camera's rectangle, made when the pool can make an RGBA8 image. Each camera of a split screen has its own.
// An outline without its image is dropped from the plan (PostPlan::skip_outline), so the camera is drawn as if the effect were off.
// Reads: ctx.plan, ctx.fr, ctx.camPx, ctx.doPrepass. Writes: ctx.postPlan, ctx.doCoverage, coverageWarned.
void Renderer::Impl::plan_outline(DrawContext& ctx) {
    PostPlan& pp = ctx.postPlan;
    ctx.doCoverage = false;
    if (ctx.plan.view || !ctx.fr.wantWorld || ctx.camPx.w < 1 || ctx.camPx.h < 1) return;
    if (pp.fx.outline_depth()) {
        if (!ctx.doPrepass) pp.skip_outline();
        return;
    }
    if (!pp.fx.outline_sprite()) return;
    auto skip = [&](const char* why) {
        if (!coverageWarned) {
            coverageWarned = true;
            FA_WARN("render", "The sprite outline is skipped: {}. Hint: lower the window size or the render scale.",
                    why);
        }
        pp.skip_outline();
    };
    TransientDesc d;
    d.width = ctx.camPx.w;
    d.height = ctx.camPx.h;
    d.format = TargetFormat{gpu::PixelFormat::Rgba8, gpu::PixelFormat::None, 1};
    d.label = "sprite-coverage";
    const std::uint64_t h = transient_targets().pool.acquire(d);
    if (h == 0) {
        skip("the coverage image could not be made (out of GPU memory? lower the window size or the render scale)");
        return;
    }
    transient_targets().pool.release(h);
    ctx.doCoverage = true;
}

// Draws the 2D world of the job into `t` as coverage: only the alpha channel matters (alpha blending accumulates how much of a pixel
// the sprites, tiles, shapes, text and particles cover; additive and multiply quads leave it alone). Cleared to 0 first. Reads:
// ctx.gWorld, ctx.fr.cam, ctx.camPx, the quad stream of the job. Writes: `t`; stats.drawCalls.
void Renderer::Impl::coverage_pass(DrawContext& ctx, const Target& t) {
    PassDesc pd = pass_into(t, "sprite-coverage");
    pd.colorLoad = gpu::LoadAction::Clear;
    pd.clearColor = {0.0f, 0.0f, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pd);
    // The image has the size of the camera's rectangle and the camera's matrix maps the world onto that rectangle: the whole image.
    draw_group(ctx, ctx.gWorld.batches, ctx.fr.cam.drawViewProj, false, Px{0, 0, t.w, t.h}, 0, &pd.format, nullptr, t.w,
               t.h);
    cl.end_pass();
}

// Draws the opaque meshes of the job into `t` (with `water`, the Water surfaces of the blended meshes alone: their material's prepass program,
// WaterRenderer::prepass_ready). Reads: ctx.opaque / opaqueBatches (ctx.blended / blendedBatches), ctx.mainInst, ctx.vuScene, ctx.fuScene,
// ctx.fr.cam, the custom prepass programs of the materials. Writes: `t`; stats.drawCalls.
void Renderer::Impl::prepass_pass(DrawContext& ctx, const Target& t, bool backFaces, const Target* velocity, bool water,
                                  bool late) {
    const std::vector<MeshBatch>& batches = water ? ctx.blendedBatches : ctx.opaqueBatches;
    const std::vector<MeshItem>& items = water ? ctx.blended : ctx.opaque;
    PassDesc pd = pass_into(t, late        ? "prepass-late"
                               : water     ? "water-prepass"
                               : backFaces ? "prepass-back"
                                           : "prepass");
    // M76: the motion vectors are the second attachment, cleared to the sentinel ("no object wrote here"). The programs write it only for
    // an instance that has a previous model (fa_vel_on), and a pass without it uses pipelines with one attachment: the output is dropped.
    const bool vel = velocity && velocity->colorAtt.id && (ctx.prevInst.id || ctx.gpuJob) && !backFaces && !water;
    if (vel) {
        pd.format = gpu.prepass_target_format(true);
        pd.color1 = velocity->colorAtt;
        pd.clearColor1 = {VelocityRef::kNone, VelocityRef::kNone, 0.0f, 0.0f};
    }
    pd.colorLoad = gpu::LoadAction::Clear;  // nothing drawn: far depth, no normal, coverage 0
    pd.clearColor = {PrepassRef::kFarDepth, 0.0f, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    pd.depthLoad = gpu::LoadAction::Clear;
    pd.clearDepth = 1.0f;
    // M129.1b, the depth pyramid: the second half of the camera's prepass draws what the first one did not, on top of it.
    if (late) pd.colorLoad = pd.depthLoad = gpu::LoadAction::Load;
    if (!water && !backFaces && ctx.gpuJob && renderScene.gpu_scene()->occluding(*ctx.gpuJob))
        pd.depthStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pd);
    mesh_fa_mesh_vs_params_t vu = ctx.vuScene;
    copy_mat(vu.fa_light_vp,
             ctx.fr.cam.view);  // the prepass programs read the view matrix where the shadow programs read the light's
    // The two view-projections of the motion vectors, both without the jitter (it is not part of a motion): this frame's and the previous
    // one's (the same one when the camera was cut, so a cut has no motion of the objects either).
    // Without the image the block stays zero (the programs that declare it read fa_vel_on.x = 0 and skip the work).
    mesh_fa_vel_params_t velU{};
    if (vel) {
        copy_mat(velU.fa_vel_vp, ctx.fr.cam.viewProj);
        copy_mat(velU.fa_vel_prev_vp, ctx.postPlan.prevValid ? ctx.postPlan.prevViewProj : ctx.fr.cam.viewProj);
        velU.fa_vel_on[0] = 1.0f;
        velU.fa_vel_on[1] = ctx.prevTime;
    }
    for (const MeshBatch& batch : batches) {
        if (batch.mainCount == 0 || (late && !batch.gpu)) continue;
        const MeshItem& mi = items[batch.rep];
        if (water != (mi.water != nullptr))
            continue;  // the camera's prepass has no Water (it is blended); the water's has nothing else
        if (water && mi.water->params[kWaterPackMaxVec4 + 1][2] < 0.01f)
            continue;  // a surface without a mirror: no ray for it
        vu.fa_uv_scale[0] = mi.mr->uvScale.x;
        vu.fa_uv_scale[1] = mi.mr->uvScale.y;
        fill_retro_vs(
            vu, ctx.retroAspect,
            mesh_retro(ctx.fr, ctx.retroScene, *mi.mr));  // the depth must match the colour pass: the same snap
        MaterialAsset* mat = mi.material && mi.material->ok ? mi.material : nullptr;
        MaterialInputs inputs{};
        if (mat && (mat->programs[kProgPrepass].shader.id || mat->programs[kProgPrepassSkin].shader.id))
            material_inputs(mi, mat, inputs);
        if (water && !mat) continue;
        const MeshBufferUse mbu = resolve_mesh_buffers(*assets, compute, mi);
        if (mbu.skip) continue;
        for (const SubMesh& part : mi.mesh->parts) {
            const bool skinned = mi.anim && part.skinVb.id;
            PartDraw pd0 = part_draw(ctx, mi, part);
            // A full shader that keeps out of the image, a draw from buffers the engine's program cannot place: not drawn (the per-pixel GI of
            // such a part is off, gi_pixel_receiver_for asks the same question).
            if (!prepass_draws_part(mi, part, pd0, mbu)) continue;
            const int slot = skinned ? kProgPrepassSkin : kProgPrepass;
            const MaterialProgram* custom = pd0.mat ? &pd0.mat->programs[slot] : nullptr;
            if (custom && !custom->shader.id) custom = nullptr;  // a twin made before the prepass: the engine's program
            if (water && !custom) continue;  // the engine's program would draw the flat grid, without the waves
            // Morph targets (M108.1): the depth and normals of the shape the main pass draws; with motion vectors, the previous position
            // also blends the weights of the frame before (fa_skin_info.z, mesh_morph.glsl fa_morph_prev_shift).
            int morphBase = part_morph_base(ctx, mi, part);
            if (morphBase >= 0) {
                const MaterialProgram* mp = custom ? material_morph_program(*assets, pd0, slot) : nullptr;
                if (mp)
                    custom = mp;
                else if (custom || !gpu.prepass_morph_ready(skinned, mi.lodFade != 0.0f))
                    morphBase = -1;
            }
            const bool morphed = morphBase >= 0;
            // The wind (M111.2b): the same level as the main pass; the wind program moves the vertex at this frame's time and, for the
            // motion vectors, at the previous one. A part drawn whole takes its level here (part_wind), before its program is picked; one
            // drawn as clusters takes it below.
            const bool clustered = batch.gpu && renderScene.gpu_scene()
                                                    ->slice(*ctx.gpuJob, batch.gpu,
                                                            late ? renderScene.gpu_scene()->late_view(*ctx.gpuJob) : 0,
                                                            std::size_t(&part - mi.mesh->parts.data()))
                                                    .clustered;
            const int windLvl = clustered || mbu.active ? 0 : part_wind(pd0, mi, part, batch.sways, skinned, morphed);
            if (windLvl > 0 && pd0.clip) custom = &pd0.mat->programs[slot];  // the leaf cards' wind program
            const MaterialProgram* prog = custom ? custom : &gpu.prepass_program(skinned, morphed);
            PartDraw bind = pd0;
            if (!custom) bind.mat = nullptr;  // the engine's program has no material textures
            const bool wind = windLvl > 0 && gpu.prepass_wind_ready(mi.lodFade != 0.0f) && !gpu.wind_failed();
            vu.fa_wind_a[3] = wind ? float(windLvl) : 0.0f;
            // A material with "outline": the hull of the main pass is here too, or fog, depth of field, SSAO and TAA would give its
            // pixels the depth and the motion of what is behind.
            const bool outlined = !backFaces && !water && custom && pd0.mat->outline;
            const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
            for (int pass = 0; pass < (outlined ? 2 : 1); ++pass) {
                const bool hull = pass == 1;
                vu.fa_wind_b[2] = hull ? 1.0f : 0.0f;
                const bool doubleSided = !hull && (part.doubleSided || (pd0.mat && pd0.mat->doubleSided));
                render::GpuDrawSlice culled;
                if (batch.gpu)
                    culled = renderScene.gpu_scene()->slice(*ctx.gpuJob, batch.gpu,
                                                            late ? renderScene.gpu_scene()->late_view(*ctx.gpuJob) : 0,
                                                            std::size_t(&part - mi.mesh->parts.data()));
                if (culled.clustered) {
                    const render::ClusterProgram which =
                        pd0.clip ? render::ClusterProgram::PrepassClip : render::ClusterProgram::Prepass;
                    const MaterialProgram* of =
                        gpu.cluster_program(which, culled.cluster.skinned, &render::ClipMaterial::fragment_desc);
                    if (!of || !culled.cluster.data.id) continue;
                    // With no frame before to go by, the pose of the frame before is this one (as bind_skin_palette's).
                    if (!ctx.prevHistory) culled.cluster.prevPalette = culled.cluster.palette;
                    vu.fa_wind_a[3] = cluster_wind_level(gpu, quality.vegetationQuality, mi, part,
                                                         pd0.mat && !(pd0.clip && batch.sways));
                    cl.set_pipeline(gpu.cluster_pipeline(pd.format, which, culled.cluster.skinned, doubleSided, false));
                    PartDraw own = pd0;
                    if (!pd0.clip) own.mat = nullptr;
                    gpu::Bindings b;
                    bind_textures(ctx, b, own, of, inputs, true);
                    // Compacted indices shade a vertex once (cluster_cull.glsl). Only where the prepass samples no
                    // texture: Apple GPUs take the derivatives of shared vertices a little differently, so a clip mask,
                    // a normal map or the ground's atlas would not give the pixels of the sequential draw.
                    const bool shares = !pd0.clip && !pd0.normal && !pd0.groundBlend;
                    if (shares) {
                        std::vector<std::uint8_t>& share = compactionJobs[ctx.plan.name];
                        const std::size_t at = culled.cluster.bucket;
                        if (share.size() <= at) share.resize(at + 1);
                        share[at] = 1;
                    }
                    const bool compacted = shares && culled.cluster.indices.valid();
                    if (compacted) {
                        culled.argsOffset = culled.cluster.indexedArgsOffset;
                        ++clusterCompactedDraws;
                    }
                    render::bind_cluster(gpu, b, culled.cluster, true, compacted);
                    cl.set_bindings(b);
                    apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
                    if (of->has_ub(UB_mesh_fa_vel_params)) apply_uniforms(cl, UB_mesh_fa_vel_params, velU);
                    if (of->has_ub(UB_mesh_fa_mesh_fs_params))
                        apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, pd0, mbu));
                    if (of->has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
                    render::apply_cluster(cl, culled.cluster, 0);
                    draw_culled(cl, culled);
                    ++stats.drawCalls;
                    continue;
                }
                cl.set_pipeline(gpu.prepass_pipeline(
                    pd.format, doubleSided, skin_kind(part, skinned), custom ? custom->shader : gpu::Shader{},
                    custom ? pd0.mat->extras() : MeshExtras{}, hull || backFaces, mi.lodFade != 0.0f, false, morphed,
                    wind));  // the engine's program of a fading draw: with the dither
                gpu::Bindings b;
                b.vertexBuffers[0] = part.vb;
                b.vertexBufferOffsets[0] = part.vertex_offset();
                b.vertexBuffers[1] = batch.gpu ? culled.rows : ctx.mainInst;
                b.vertexBufferOffsets[1] = int(batch.gpu ? culled.rowOffset : batch.mainFirst * kMeshInstanceBytes);
                if (skinned) b.vertexBuffers[2] = part.skinVb;
                if (custom) bind_extras(b, *pd0.mat, part, ctx.mainExtra, batch.mainExtra);
                if (wind) bind_wind_stream(b, part);
                // The previous model of each instance (vertex buffer 6) when the program reads it; with no velocity image the pipeline still
                // has the attributes, so the instance buffer stands in for it (never read: fa_vel_on is 0).
                MeshExtras windExtras;
                windExtras.uv1 = true;
                if (prepass_prev_attr(skinned, custom != nullptr || wind,
                                      custom ? pd0.mat->extras()
                                      : wind ? windExtras
                                             : MeshExtras{}) >= 0) {
                    if (batch.gpu) {
                        b.vertexBuffers[kPrevModelBuffer] = vel ? culled.prevs : culled.rows;
                        b.vertexBufferOffsets[kPrevModelBuffer] = int(vel ? culled.prevOffset : culled.rowOffset);
                    } else {
                        b.vertexBuffers[kPrevModelBuffer] = vel ? ctx.prevInst : ctx.mainInst;
                        b.vertexBufferOffsets[kPrevModelBuffer] =
                            int(batch.mainFirst * (vel ? kPrevModelBytes : kMeshInstanceBytes));
                    }
                }
                b.indexBuffer = part.ib;
                b.indexBufferOffset = batch.gpu ? 0 : part.ibOffset;  // indirect: firstIndex is in the arguments
                bind_textures(ctx, b, bind, prog, inputs, true);
                // The previous palettes of the skinned programs (vertex stage). The slot is declared by every skinned prepass program, so a
                // pass without velocity binds the white image (never read: fa_vel_on.x is 0).
                if (skinned && ((prog->viewMask >> VIEW_mesh_fa_prev_pal_tex) & 1u)) {
                    // After a cut a record's pose of the frame before does not count: it reads this frame's.
                    const gpu::View before =
                        mi.gpuSkin ? (ctx.prevHistory ? ctx.gpuPrevSkinView : ctx.gpuSkinView) : ctx.prevPalView;
                    b.views[VIEW_mesh_fa_prev_pal_tex] = vel && before.id ? before : ctx.white->view;
                }
                if (skinned || morphed) bind_skin_palette(ctx, gpu, b, prog, mi);  // the sampler 11 of every image
                if (morphed) b.views[kMorphView] = part.morphView;
                if (mbu.active) bind_mesh_buffers(b, mbu, *prog);
                cl.set_bindings(b);
                if (mbu.active) apply_mesh_base_model(cl, *prog, mi.model);
                apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
                // A skinned draw reads the previous palette from the image of upload_prev_palettes at the texel its INSTANCE carries (the 4th row
                // of the instance matrix, write_instance_rows; -1 = the palette got no place in the image, or the program has no previous model):
                // then its fragments write the sentinel. fa_vel_on.z and .w are not used.
                if (prog->has_ub(UB_mesh_fa_vel_params)) apply_uniforms(cl, UB_mesh_fa_vel_params, velU);
                if ((skinned || morphed) && prog->has_ub(UB_mesh_fa_skin))
                    apply_uniforms(cl, UB_mesh_fa_skin,
                                   pack_skin_morph(ctx, skinned ? mi.anim : nullptr, part, morphBase,
                                                   vel ? ctx.morph_prev_base(mi, part) : -1));
                if (prog->has_ub(UB_mesh_fa_mesh_fs_params))
                    apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, pd0, mbu));
                if (prog->has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
                apply_material_params(cl, *prog, inputs);
                if (batch.gpu)
                    draw_culled(cl, culled);
                else
                    cl.draw(0, part.indexCount, mbu.active ? mbu.instances : int(batch.mainCount));
                ++stats.drawCalls;
            }
        }
    }
    cl.end_pass();
}

// The thin G-buffer (M79-P0c, docs/design/ARCHITECTURE_RENDERING_GBUFFER.md): the opaque meshes of the job drawn again into two RGBA8 images, `albedo`
// (rgb = the albedo, a = 1 where a mesh was drawn) and `material` (r = roughness, g = metalness, b = 0, a = 1), cleared to zero (a = 0: nothing was
// drawn, whoever reads it uses its constants). Same batches, instances, skins and uniforms as the prepass, with the "gbuffer" programs (the prepass's
// vertex stage, the surface of the main pass in the fragment stage); a fragment the prepass did not keep (an alpha-tested hole, a cross-fading level of
// detail) is dropped by the program's visibility test against `pre`. A mesh with a custom (M72) or layered (M73) material is drawn with the engine's
// program, so it writes the mesh renderer's own base colour, roughness and metalness (and the textures of its glTF parts); terrain nodes and impostor
// cards have a gbuffer program of their own. A mesh the engine's program cannot place (GPU-placed buffers) and a full-shader material that keeps out
// of the prepass keep the clear value. Reads: ctx.opaque / opaqueBatches, ctx.mainInst, ctx.vuScene, ctx.fr.cam. Writes: the targets; stats.drawCalls.
void Renderer::Impl::gbuffer_pass(DrawContext& ctx, const Target& albedo, const Target& material, const Target& pre) {
    if (!albedo.colorAtt.id || !material.colorAtt.id || !pre.texView.id) return;
    PassDesc pd = pass_into(albedo, "gbuffer");
    pd.format = Gpu::gbuffer_target_format();
    pd.color1 = material.colorAtt;
    pd.colorLoad = gpu::LoadAction::Clear;
    pd.clearColor = {0.0f, 0.0f, 0.0f, 0.0f};
    pd.clearColor1 = {0.0f, 0.0f, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    pd.depthLoad = gpu::LoadAction::Clear;
    pd.clearDepth = 1.0f;
    // The programs of the terrain and the impostor cards were made by plan_prepass (ctx.gbufferTerrainOk, ctx.gbufferImpostorOk).
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pd);
    mesh_fa_mesh_vs_params_t vu = ctx.vuScene;
    copy_mat(vu.fa_light_vp,
             ctx.fr.cam.view);  // the prepass programs read the view matrix where the shadow programs read the light's
    mesh_fa_vel_params_t velU{};  // fa_vel_on.x = 0: the vertex stage skips the motion work
    for (const MeshBatch& batch : ctx.opaqueBatches) {
        if (batch.mainCount == 0) continue;
        const MeshItem& mi = ctx.opaque[batch.rep];
        if (mi.shell)
            continue;  // a layer of a Shells: the engine's program cannot place it and the mesh itself is in the image
        const bool own = mi.terrain || mi.impostor;  // a program of its own, or nothing: the engine's cannot place it
        if (own && !(mi.terrain ? ctx.gbufferTerrainOk : ctx.gbufferImpostorOk)) continue;
        vu.fa_uv_scale[0] = mi.mr->uvScale.x;
        vu.fa_uv_scale[1] = mi.mr->uvScale.y;
        fill_retro_vs(vu, ctx.retroAspect, mesh_retro(ctx.fr, ctx.retroScene, *mi.mr));
        MaterialAsset* mat = mi.material && mi.material->ok ? mi.material : nullptr;
        MaterialInputs inputs{};
        if (mat && own && mat->programs[kProgGbuffer].shader.id) material_inputs(mi, mat, inputs);
        if (mat && mat->full && !mat->prepass) continue;  // a full shader that keeps out of the depth and normal image
        const MeshBufferUse mbu = resolve_mesh_buffers(*assets, compute, mi);
        if (mbu.skip) continue;
        for (const SubMesh& part : mi.mesh->parts) {
            const bool skinned = mi.anim && part.skinVb.id;
            const PartDraw pd0 = part_draw(ctx, mi, part);
            const MaterialProgram* custom = own && pd0.mat ? &mat->programs[kProgGbuffer] : nullptr;
            if (custom && !custom->shader.id) custom = nullptr;
            if (own && !custom) continue;
            if (mbu.active) continue;  // the engine's program cannot place what the buffers place
            // Morph targets (M108.1): the engine's program has a variant (a part of a material is drawn with it too); a terrain's or an
            // impostor's own G-buffer program has none.
            int morphBase = custom ? -1 : part_morph_base(ctx, mi, part);
            if (morphBase >= 0 && !gpu.gbuffer_morph_ready(skinned)) morphBase = -1;
            const bool morphed = morphBase >= 0;
            const MaterialProgram* prog = custom ? custom : &gpu.gbuffer_program(skinned, morphed);
            PartDraw bind = pd0;
            if (!custom) bind.mat = nullptr;  // the engine's program has no material textures
            // The wind (M111.2b): the plant is where the depth image has it.
            const int windLvl = custom ? 0
                                       : wind_level(quality.vegetationQuality, mi, part,
                                                    pd0.mat && !(pd0.clip && batch.sways), skinned, morphed);
            const bool wind = windLvl > 0 && gpu.gbuffer_wind_ready() && !gpu.wind_failed();
            vu.fa_wind_a[3] = wind ? float(windLvl) : 0.0f;
            const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
            render::GpuDrawSlice culled;
            if (batch.gpu)
                culled = renderScene.gpu_scene()->slice(*ctx.gpuJob, batch.gpu, ctx.gpuView,
                                                        std::size_t(&part - mi.mesh->parts.data()));
            if (culled.clustered) {
                const MaterialProgram* of =
                    gpu.cluster_program(render::ClusterProgram::Gbuffer, culled.cluster.skinned);
                if (!of || !culled.cluster.data.id) continue;
                if (!ctx.prevHistory) culled.cluster.prevPalette = culled.cluster.palette;
                vu.fa_wind_a[3] =
                    cluster_wind_level(gpu, quality.vegetationQuality, mi, part, pd0.mat && !(pd0.clip && batch.sways));
                cl.set_pipeline(gpu.cluster_pipeline(pd.format, render::ClusterProgram::Gbuffer, culled.cluster.skinned,
                                                     part.doubleSided || (pd0.mat && pd0.mat->doubleSided), false));
                gpu::Bindings b;
                bind_textures(ctx, b, bind, of, inputs, true);
                if ((of->viewMask >> VIEW_mesh_fa_screen_tex) & 1u) b.views[VIEW_mesh_fa_screen_tex] = pre.texView;
                render::bind_cluster(gpu, b, culled.cluster, true);
                cl.set_bindings(b);
                apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
                if (of->has_ub(UB_mesh_fa_vel_params)) apply_uniforms(cl, UB_mesh_fa_vel_params, velU);
                if (of->has_ub(UB_mesh_fa_mesh_fs_params))
                    apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, pd0, mbu));
                if (of->has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
                render::apply_cluster(cl, culled.cluster, 0);
                draw_culled(cl, culled);
                ++stats.drawCalls;
                continue;
            }
            const gpu::Pipeline pipe =
                gpu.prepass_pipeline(pd.format, part.doubleSided || (pd0.mat && pd0.mat->doubleSided),
                                     skin_kind(part, skinned), custom ? custom->shader : gpu::Shader{},
                                     custom ? mat->extras() : MeshExtras{}, false, false, true, morphed, wind);
            if (!pipe.id) continue;
            cl.set_pipeline(pipe);
            gpu::Bindings b;
            b.vertexBuffers[0] = part.vb;
            b.vertexBufferOffsets[0] = part.vertex_offset();
            b.vertexBuffers[1] = batch.gpu ? culled.rows : ctx.mainInst;
            b.vertexBufferOffsets[1] = int(batch.gpu ? culled.rowOffset : batch.mainFirst * kMeshInstanceBytes);
            if (skinned) b.vertexBuffers[2] = part.skinVb;
            if (custom) bind_extras(b, *mat, part, ctx.mainExtra, batch.mainExtra);
            if (wind) bind_wind_stream(b, part);
            // The previous model of each instance (vertex buffer 6) is in the vertex layout of the prepass's programs: the instance buffer stands
            // in for it (never read: fa_vel_on.x is 0).
            MeshExtras windExtras;
            windExtras.uv1 = true;
            if (prepass_prev_attr(skinned, custom != nullptr || wind,
                                  custom ? mat->extras()
                                  : wind ? windExtras
                                         : MeshExtras{}) >= 0) {
                b.vertexBuffers[kPrevModelBuffer] = batch.gpu ? culled.rows : ctx.mainInst;
                b.vertexBufferOffsets[kPrevModelBuffer] =
                    int(batch.gpu ? culled.rowOffset : batch.mainFirst * kMeshInstanceBytes);
            }
            b.indexBuffer = part.ib;
            b.indexBufferOffset = batch.gpu ? 0 : part.ibOffset;
            bind_textures(ctx, b, bind, prog, inputs, true);
            // The visibility test of the fragment stage reads the prepass through the screen slot (the shadow pass binds a white image there).
            if ((prog->viewMask >> VIEW_mesh_fa_screen_tex) & 1u) b.views[VIEW_mesh_fa_screen_tex] = pre.texView;
            if (skinned && ((prog->viewMask >> VIEW_mesh_fa_prev_pal_tex) & 1u))
                b.views[VIEW_mesh_fa_prev_pal_tex] = ctx.white->view;
            if (skinned || morphed) bind_skin_palette(ctx, gpu, b, prog, mi);  // the sampler 11 of every image
            if (morphed) b.views[kMorphView] = part.morphView;
            cl.set_bindings(b);
            apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
            if (prog->has_ub(UB_mesh_fa_vel_params)) apply_uniforms(cl, UB_mesh_fa_vel_params, velU);
            if ((skinned || morphed) && prog->has_ub(UB_mesh_fa_skin))
                apply_uniforms(cl, UB_mesh_fa_skin, pack_skin_morph(ctx, skinned ? mi.anim : nullptr, part, morphBase));
            if (prog->has_ub(UB_mesh_fa_mesh_fs_params))
                apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, pd0, mbu));
            if (prog->has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
            apply_material_params(cl, *prog, inputs);
            if (batch.gpu)
                draw_culled(cl, culled);
            else
                cl.draw(0, part.indexCount, int(batch.mainCount));
            ++stats.drawCalls;
        }
    }
    cl.end_pass();
}

// M88, the counting debug views (Renderer::set_debug_view Overdraw, Cost, UvDensity; docs/rendering/RENDERING_PASSES.md, "Overdraw, cost
// and texel density"): a job that draws the world through a camera (never an editor view or a realtime GI capture) draws the "debug-view" pass into
// an image of its own, which "prepass-view" paints over the camera's rectangle. The image is Gpu::debug_view_target_format(): RGBA16F
// when the GPU blends half floats, else RGBA8, where one count is 8/255 (kDebugViewByteCap counts at most) and the texel density 1/8 (8
// texels per pixel at most). Reads: debugView, ctx.plan, ctx.fr, ctx.camPx. Writes: ctx.doDebugView, ctx.debugUnit.
void Renderer::Impl::plan_debug_view(DrawContext& ctx) {
    ctx.doDebugView = false;
    ctx.debugUnit = 1.0f;
    ctx.countResolved.clear();
    if (!mesh3d_on() || !is_counting_view(debugView) || ctx.plan.view || ctx.plan.gi || !ctx.fr.wantWorld ||
        ctx.camPx.w < 1 || ctx.camPx.h < 1 || !gpu.prepass_view_ready())
        return;
    const bool floats = gpu.debug_view_float_counts();
    ctx.debugUnit = floats ? 1.0f : (debugView == DebugView::UvDensity ? 1.0f / 8.0f : 8.0f / 255.0f);
    // The programs are made now (a frame graph pass makes nothing); one that does not compile leaves its draws out, with one logged error.
    gpu.debug_view_ready();
    if (debugView != DebugView::UvDensity) gpu.debug_quads_ready();
    // Mesh clusters (only the GPU scene draws them).
    const render::GpuScene* records = renderScene.gpu_scene();
    if (records && !records->empty()) {
        gpu.cluster_program(render::ClusterProgram::Counting, false);
        gpu.cluster_program(render::ClusterProgram::Counting, true);
    }
    ctx.doDebugView = true;
}

// Draws the camera's meshes again into `t` (cleared to zero) with the "debugview" programs of mesh.glsl: the same batches, instances,
// skins and uniforms as the prepass, opaque and blended ones. The batches of the GPU scene are drawn from the lists its cull left for
// the camera (indirect draws), mesh clusters with their vertex-pulling stage. Overdraw and cost add every fragment (One/One, no depth
// test) and then the world's quads (debug_quads.glsl); uvDensity keeps the nearest surface (depth test). In the cost view a part the
// visibility buffer draws is added once per pixel, where it is the nearest of those parts (its depth goes in first). Left out, as the
// engine's program cannot draw them: terrain nodes, impostor cards, meshes placed from GPU buffers; a custom material is drawn with
// the engine's vertex stage (no vertex()), and nothing sways.
// Reads: ctx.opaque / opaqueBatches, ctx.blended / blendedBatches, ctx.mainInst, ctx.vuScene, ctx.gWorld, ctx.vbuf, ctx.debugUnit,
// ctx.gpuJob, ctx.gpuView, ctx.countResolved. Writes: `t`; stats.drawCalls.
void Renderer::Impl::debug_view_pass(DrawContext& ctx, const Target& t) {
    PassDesc pd = pass_into(t, "debug-view");
    pd.colorLoad = gpu::LoadAction::Clear;
    pd.clearColor = {0.0f, 0.0f, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    pd.depthLoad = gpu::LoadAction::Clear;
    pd.clearDepth = 1.0f;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pd);
    const bool additive = debugView != DebugView::UvDensity;
    const float view = debugView == DebugView::Overdraw ? 1.0f : debugView == DebugView::Cost ? 2.0f : 3.0f;
    mesh_fa_mesh_vs_params_t vu = ctx.vuScene;
    copy_mat(vu.fa_light_vp, ctx.fr.cam.view);  // the prepass's vertex stage reads the view matrix there
    mesh_fa_vel_params_t velU{};                // fa_vel_on.x = 0: the vertex stage skips the motion work
    vu.fa_wind_a[3] = 0.0f;
    const bool meshesOk = gpu.debug_view_ready();
    const auto part_slice = [&](const MeshBatch& batch, const MeshItem& mi, const SubMesh& part) {
        return renderScene.gpu_scene()->slice(*ctx.gpuJob, batch.gpu, ctx.gpuView,
                                              std::size_t(&part - mi.mesh->parts.data()));
    };
    // Mesh clusters: the prepass's pulling stage with debug_fs.
    const auto draw_clusters = [&](const MeshItem& mi, const SubMesh& part, const PartDraw& pd0,
                                   const MeshBufferUse& mbu, const render::GpuDrawSlice& culled, bool doubleSided,
                                   render::CountDraw how, const mesh_fa_debug_params_t& du) {
        const MaterialProgram* of = gpu.cluster_program(render::ClusterProgram::Counting, culled.cluster.skinned);
        if (!of || !culled.cluster.data.id) return;
        const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
        cl.set_pipeline(gpu.cluster_count_pipeline(pd.format, culled.cluster.skinned, doubleSided, how));
        PartDraw bind = pd0;
        bind.mat = nullptr;
        gpu::Bindings b;
        bind_textures(ctx, b, bind, of, MaterialInputs{}, false, false);
        if ((of->viewMask >> VIEW_mesh_fa_shadow_tex) & 1u) b.views[VIEW_mesh_fa_shadow_tex] = ctx.white->view;
        if ((of->viewMask >> VIEW_mesh_fa_screen_tex) & 1u) b.views[VIEW_mesh_fa_screen_tex] = ctx.white->view;
        if ((of->viewMask >> VIEW_mesh_fa_lightmap) & 1u) b.views[VIEW_mesh_fa_lightmap] = ctx.white->view;
        render::bind_cluster(gpu, b, culled.cluster, true);
        cl.set_bindings(b);
        apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
        if (of->has_ub(UB_mesh_fa_vel_params)) apply_uniforms(cl, UB_mesh_fa_vel_params, velU);
        if (of->has_ub(UB_mesh_fa_mesh_fs_params))
            apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, pd0, mbu));
        if (of->has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
        if (of->has_ub(UB_mesh_fa_debug_params)) apply_uniforms(cl, UB_mesh_fa_debug_params, du);
        render::apply_cluster(cl, culled.cluster, 0);
        draw_culled(cl, culled);
        ++stats.drawCalls;
    };
    // The depth of what the visibility buffer resolves, before anything counts.
    for (const VisDraw& d : ctx.countResolved) {
        if (!meshesOk) break;
        const MeshItem& mi = ctx.opaque[d.batch->rep];
        vu.fa_uv_scale[0] = mi.mr->uvScale.x;
        vu.fa_uv_scale[1] = mi.mr->uvScale.y;
        fill_retro_vs(vu, ctx.retroAspect, mesh_retro(ctx.fr, ctx.retroScene, *mi.mr));
        draw_clusters(mi, *d.part, part_draw(ctx, mi, *d.part), MeshBufferUse{}, d.slice, d.doubleSided,
                      render::CountDraw::DepthOnly, mesh_fa_debug_params_t{});
    }
    for (int phase = 0; phase < 2 && meshesOk; ++phase) {
        const std::vector<MeshBatch>& batches = phase == 0 ? ctx.opaqueBatches : ctx.blendedBatches;
        const std::vector<MeshItem>& items = phase == 0 ? ctx.opaque : ctx.blended;
        for (const MeshBatch& batch : batches) {
            if (batch.mainCount == 0) continue;
            const MeshItem& mi = items[batch.rep];
            if (mi.terrain || mi.impostor || mi.water || mi.shell || !mi.mesh) continue;
            const MeshBufferUse mbu = resolve_mesh_buffers(*assets, compute, mi);
            if (mbu.skip || mbu.active) continue;  // the engine's program cannot place what the buffers place
            vu.fa_uv_scale[0] = mi.mr->uvScale.x;
            vu.fa_uv_scale[1] = mi.mr->uvScale.y;
            fill_retro_vs(vu, ctx.retroAspect, mesh_retro(ctx.fr, ctx.retroScene, *mi.mr));
            mesh_fa_debug_params_t du{};
            du.fa_dbg[0] = view;
            du.fa_dbg[1] = ctx.debugUnit;
            if (debugView == DebugView::Cost) {
                MaterialAsset* mat = mi.material && mi.material->ok ? mi.material : nullptr;
                Json report = material_cost_report(*mi.mr, mi.mesh, mat, physW, physH);
                du.fa_dbg[2] = float(std::max(0, report["extraPasses"].get<int>()));
            }
            MaterialInputs inputs{};
            for (const SubMesh& part : mi.mesh->parts) {
                const bool skinned = mi.anim && part.skinVb.id;
                const PartDraw pd0 = part_draw(ctx, mi, part);
                // Morph targets (M108.1): the shape the main pass draws.
                int morphBase = part_morph_base(ctx, mi, part);
                if (morphBase >= 0 && !gpu.debug_view_morph_ready(skinned)) morphBase = -1;
                const bool morphed = morphBase >= 0;
                const bool doubleSided = part.doubleSided || (pd0.mat && pd0.mat->doubleSided);
                render::GpuDrawSlice culled;
                if (batch.gpu) culled = part_slice(batch, mi, part);
                du.fa_dbg[3] = part.hasUv ? 1.0f : 0.0f;
                if (culled.clustered) {
                    bool once = false;  // resolved by the visibility buffer: the cost of one fragment a pixel
                    for (const VisDraw& v : ctx.countResolved) once = once || (v.batch == &batch && v.part == &part);
                    draw_clusters(mi, part, pd0, mbu, culled, doubleSided,
                                  !additive ? render::CountDraw::Nearest
                                  : once    ? render::CountDraw::AddVisible
                                            : render::CountDraw::Add,
                                  du);
                    continue;
                }
                const MaterialProgram* prog = &gpu.debug_view_program(skinned, morphed);
                PartDraw bind = pd0;
                bind.mat = nullptr;  // the engine's program has no material textures
                const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
                const gpu::Pipeline pipe =
                    gpu.debug_view_pipeline(pd.format, doubleSided, skin_kind(part, skinned), additive, morphed);
                if (!pipe.id) continue;
                cl.set_pipeline(pipe);
                gpu::Bindings b;
                b.vertexBuffers[0] = part.vb;
                b.vertexBufferOffsets[0] = part.vertex_offset();
                b.vertexBuffers[1] = batch.gpu ? culled.rows : ctx.mainInst;
                b.vertexBufferOffsets[1] = int(batch.gpu ? culled.rowOffset : batch.mainFirst * kMeshInstanceBytes);
                if (skinned) b.vertexBuffers[2] = part.skinVb;
                // The previous model of each instance is in the vertex layout: the instance buffer stands in (fa_vel_on.x is 0).
                b.vertexBuffers[kPrevModelBuffer] = b.vertexBuffers[1];
                b.vertexBufferOffsets[kPrevModelBuffer] = b.vertexBufferOffsets[1];
                b.indexBuffer = part.ib;
                b.indexBufferOffset = batch.gpu ? 0 : part.ibOffset;
                bind_textures(ctx, b, bind, prog, inputs, false, false);
                // The light data (the clusters) is read; the images of the frame graph (the shadow map, the prepass, the refraction atlas) are
                // not, so the pass declares no read of them: the white image takes their slots.
                if ((prog->viewMask >> VIEW_mesh_fa_shadow_tex) & 1u)
                    b.views[VIEW_mesh_fa_shadow_tex] = ctx.white->view;
                if ((prog->viewMask >> VIEW_mesh_fa_screen_tex) & 1u)
                    b.views[VIEW_mesh_fa_screen_tex] = ctx.white->view;
                if ((prog->viewMask >> VIEW_mesh_fa_lightmap) & 1u) b.views[VIEW_mesh_fa_lightmap] = ctx.white->view;
                if (skinned && ((prog->viewMask >> VIEW_mesh_fa_prev_pal_tex) & 1u))
                    b.views[VIEW_mesh_fa_prev_pal_tex] = ctx.white->view;
                if (skinned || morphed) bind_skin_palette(ctx, gpu, b, prog, mi);
                if (morphed) b.views[kMorphView] = part.morphView;
                cl.set_bindings(b);
                apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
                if (prog->has_ub(UB_mesh_fa_vel_params)) apply_uniforms(cl, UB_mesh_fa_vel_params, velU);
                if ((skinned || morphed) && prog->has_ub(UB_mesh_fa_skin))
                    apply_uniforms(cl, UB_mesh_fa_skin,
                                   pack_skin_morph(ctx, skinned ? mi.anim : nullptr, part, morphBase));
                if (prog->has_ub(UB_mesh_fa_mesh_fs_params))
                    apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, pd0, mbu));
                if (prog->has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
                if (prog->has_ub(UB_mesh_fa_debug_params)) apply_uniforms(cl, UB_mesh_fa_debug_params, du);
                if (batch.gpu)
                    draw_culled(cl, culled);
                else
                    cl.draw(0, part.indexCount, int(batch.mainCount));
                ++stats.drawCalls;
            }
        }
    }
    // The world's quads (sprites, particles, tile maps): every fragment they rasterise, one unit each in both views (a quad's shading
    // does not loop over lights). A built-in 2D effect, a batch from instance buffers and a clipped batch are left out.
    const gpu::Pipeline qpipe = additive && ctx.vbuf.id ? gpu.debug_quads_pipeline(pd.format) : gpu::Pipeline{};
    if (qpipe.id) {
        debug_quads_debug_quads_vs_params_t qv{};
        copy_mat(qv.view_proj, ctx.fr.cam.drawViewProj);
        debug_quads_debug_quads_fs_params_t qf{};
        qf.unit[0] = ctx.debugUnit;
        for (const QuadBatch& qb : ctx.gWorld.batches) {
            if (qb.effect || qb.instances > 0 || qb.quadCount == 0 || qb.clip.w > 0) continue;
            cl.set_pipeline(qpipe);
            apply_uniforms(cl, UB_debug_quads_debug_quads_vs_params, qv);
            apply_uniforms(cl, UB_debug_quads_debug_quads_fs_params, qf);
            std::uint32_t done = 0;
            while (done < qb.quadCount) {
                const std::uint32_t n = std::min<std::uint32_t>(qb.quadCount - done, kMaxQuadsPerDraw);
                gpu::Bindings b;
                b.vertexBuffers[0] = ctx.vbuf;
                b.vertexBufferOffsets[0] = int((qb.firstQuad + done) * 4 * sizeof(Vertex2D));
                b.indexBuffer = gpu.quad_index_buffer();
                cl.set_bindings(b);
                cl.draw(0, int(n * 6), 1);
                ++stats.drawCalls;
                done += n;
            }
        }
    }
    cl.end_pass();
}

// The camera's meshes that draw a virtual texture, drawn again with view 4 of mesh.glsl's debug_fs: a texel says which
// uv, level and set of maps it shows. The image is small and, outside captures, jittered so that eight frames see every
// pixel of an 8 x 8 block's neighbourhood. Other meshes are left out: a hidden page is asked for now and then, never
// missed.
void Renderer::Impl::vt_feedback_pass(DrawContext& ctx, const Target& t, render::VtFeedback::Copy& copy) {
    PassDesc pd = pass_into(t, "vt-feedback");
    pd.colorLoad = gpu::LoadAction::Clear;
    pd.clearColor = {0.0f, 0.0f, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    pd.depthLoad = gpu::LoadAction::Clear;
    pd.clearDepth = 1.0f;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pd);
    mesh_fa_mesh_vs_params_t vu = ctx.vuScene;
    copy_mat(vu.fa_light_vp, ctx.fr.cam.view);
    // Halton (2, 3): where in its texel the sample of this frame is.
    constexpr float kJitter[8][2] = {{0.0f, -0.167f},  {-0.25f, 0.167f},   {0.25f, -0.389f}, {-0.375f, -0.056f},
                                     {0.125f, 0.278f}, {-0.125f, -0.278f}, {0.375f, 0.056f}, {-0.438f, 0.389f}};
    if (!vtExact) {
        const auto& j = kJitter[copy.phase % 8];
        const float dx = 2.0f * j[0] / float(t.w), dy = 2.0f * j[1] / float(t.h);
        for (int c = 0; c < 4; ++c) {
            (&vu.fa_view_proj[0])[c * 4 + 0] += dx * (&vu.fa_view_proj[0])[c * 4 + 3];
            (&vu.fa_view_proj[0])[c * 4 + 1] += dy * (&vu.fa_view_proj[0])[c * 4 + 3];
        }
    }
    const mesh_fa_vel_params_t velU{};
    std::array<const render::VtView*, render::kVtMaps> views;
    // Of the next one: two layers of glass do not take the same half. It changes sides with every picture, and once more each
    // time the eight jitters start again, so that each of them sees both halves.
    int seeThrough = copy.phase + copy.phase / int(std::size(kJitter));
    for (int phase = 0; phase < 2; ++phase) {
        const std::vector<MeshBatch>& batches = phase == 0 ? ctx.opaqueBatches : ctx.blendedBatches;
        const std::vector<MeshItem>& items = phase == 0 ? ctx.opaque : ctx.blended;
        for (const MeshBatch& batch : batches) {
            if (batch.mainCount == 0) continue;
            const MeshItem& mi = items[batch.rep];
            if (mi.terrain || mi.impostor || mi.water || mi.shell || !mi.mesh || batch.gpu) continue;
            const MeshBufferUse mbu = resolve_mesh_buffers(*assets, compute, mi);
            if (mbu.skip || mbu.active) continue;  // the engine's program cannot place what the buffers place
            vu.fa_uv_scale[0] = mi.mr->uvScale.x;
            vu.fa_uv_scale[1] = mi.mr->uvScale.y;
            fill_retro_vs(vu, ctx.retroAspect, mesh_retro(ctx.fr, ctx.retroScene, *mi.mr));
            for (const SubMesh& part : mi.mesh->parts) {
                if (!part.hasUv) continue;
                const PartDraw pd0 = part_draw(ctx, mi, part);
                if (!vt_maps(pd0, views)) continue;
                render::VtSet set;
                const render::VtView* first = nullptr;
                for (std::size_t k = 0; k < std::size_t(render::kVtMaps); ++k) {
                    if (!views[k]) continue;
                    if (!first) first = views[k];
                    set.ids[k] = views[k]->id;
                    set.side[k] = float(std::max(views[k]->width, views[k]->height));
                }
                std::size_t index = std::size_t(std::find(copy.sets.begin(), copy.sets.end(), set) - copy.sets.begin());
                if (index == copy.sets.size()) {
                    if (index >= std::size_t(render::kVtMaxSets)) continue;
                    copy.sets.push_back(set);
                }
                const bool skinned = mi.anim && part.skinVb.id;
                int morphBase = part_morph_base(ctx, mi, part);
                if (morphBase >= 0 && !gpu.debug_view_morph_ready(skinned)) morphBase = -1;
                const bool morphed = morphBase >= 0;
                const MaterialProgram* prog = &gpu.debug_view_program(skinned, morphed);
                PartDraw bind = pd0;
                bind.mat = nullptr;  // the engine's program has no material textures
                const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
                const gpu::Pipeline pipe =
                    gpu.debug_view_pipeline(pd.format, part.doubleSided || (pd0.mat && pd0.mat->doubleSided),
                                            skin_kind(part, skinned), false, morphed);
                if (!pipe.id) continue;
                cl.set_pipeline(pipe);
                gpu::Bindings b;
                b.vertexBuffers[0] = part.vb;
                b.vertexBufferOffsets[0] = part.vertex_offset();
                b.vertexBuffers[1] = ctx.mainInst;
                b.vertexBufferOffsets[1] = int(batch.mainFirst * kMeshInstanceBytes);
                if (skinned) b.vertexBuffers[2] = part.skinVb;
                b.vertexBuffers[kPrevModelBuffer] = ctx.mainInst;
                b.vertexBufferOffsets[kPrevModelBuffer] = int(batch.mainFirst * kMeshInstanceBytes);
                b.indexBuffer = part.ib;
                b.indexBufferOffset = part.ibOffset;
                bind_textures(ctx, b, bind, prog, MaterialInputs{}, false, false);
                for (const int slot : {VIEW_mesh_fa_shadow_tex, VIEW_mesh_fa_screen_tex, VIEW_mesh_fa_lightmap})
                    if ((prog->viewMask >> slot) & 1u) b.views[slot] = ctx.white->view;
                if (skinned && ((prog->viewMask >> VIEW_mesh_fa_prev_pal_tex) & 1u))
                    b.views[VIEW_mesh_fa_prev_pal_tex] = ctx.white->view;
                if (skinned || morphed) bind_skin_palette(ctx, gpu, b, prog, mi);
                if (morphed) b.views[kMorphView] = part.morphView;
                cl.set_bindings(b);
                apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
                if (prog->has_ub(UB_mesh_fa_vel_params)) apply_uniforms(cl, UB_mesh_fa_vel_params, velU);
                if ((skinned || morphed) && prog->has_ub(UB_mesh_fa_skin))
                    apply_uniforms(cl, UB_mesh_fa_skin,
                                   pack_skin_morph(ctx, skinned ? mi.anim : nullptr, part, morphBase));
                if (prog->has_ub(UB_mesh_fa_mesh_fs_params))
                    apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, pd0, mbu));
                if (prog->has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
                mesh_fa_debug_params_t du{};
                // The bits of view 4 (mesh.glsl debug_fs): a cut of the engine's own is made again; what blends, or a
                // material of its own that cuts by what only its code knows, lets half the pixels through.
                const bool cut = pd0.clip;
                const bool through = phase == 1 || (pd0.mat && !pd0.clip && pd0.mat->alphaMode == "clip");
                du.fa_dbg[0] = 4.0f + (cut ? 1.0f : 0.0f) + (through ? 2.0f + float((seeThrough++ & 1) * 4) : 0.0f);
                du.fa_dbg[1] = float(first->width) / float(std::max(first->width, first->height));
                du.fa_dbg[2] = float(first->height) / float(std::max(first->width, first->height));
                du.fa_dbg[3] = float(index + 1);
                if (prog->has_ub(UB_mesh_fa_debug_params)) apply_uniforms(cl, UB_mesh_fa_debug_params, du);
                cl.draw(0, part.indexCount, int(batch.mainCount));
                ++stats.drawCalls;
            }
        }
    }
    cl.end_pass();
}

void Renderer::Impl::vt_submit(bool wait) {
    // A headless frame waits: what it shows must not depend on the GPU's speed.
    if (assets) vtFeedback.submit(gpu, assets->virtual_textures().cache(), wait || desc.headless);
}

bool Renderer::Impl::read_debug_view(std::vector<float>& out, int& w, int& h, std::string* error) {
    if (!debugViewProbe.valid(gpu.device())) {
        if (error)
            *error = "no counting debug view was drawn (set_debug_view is not overdraw, cost or uvDensity, or no "
                     "camera draws the world)";
        return false;
    }
    w = debugViewProbe.w;
    h = debugViewProbe.h;
    if (!render::result_ok(gpu.device().read_image_rgba16f(debugViewProbe.color, w, h, out), error)) return false;
    // The counts (or the texel density) in red as numbers, whatever the image's format.
    const float decode = debugViewProbeUnit > 0.0f ? 1.0f / debugViewProbeUnit : 1.0f;
    // A saturated byte (255) decodes to 31.9: the count is "the cap or more", read as the cap.
    for (std::size_t i = 0; i + 3 < out.size(); i += 4) {
        out[i] *= decode;
        if (debugViewProbeCap > 0.0f) out[i] = std::min(out[i], debugViewProbeCap);
    }
    return true;
}

// The subsurface draw (M73.5, docs/design/ARCHITECTURE_SUBSURFACE.md): the opaque meshes that scatter, drawn again with the sss program of the mesh
// shader into two images of the camera's size: `a` = the diffuse light the surface sends to the camera and its linear depth, `b` = the scatter radius
// per colour channel and the strength. The geometry, the instances, the skin, the lightmap and every uniform are the main pass's; only the surface the
// camera sees counts (the shader tests its depth against `pre`). Reads: ctx.opaque / opaqueBatches, ctx.mainInst, ctx.vuScene, ctx.fuScene,
// ctx.shadowU. Writes: stats.subsurfaceDraws.
void Renderer::Impl::sss_draw_pass(DrawContext& ctx, const Target& a, const Target& b, const Target& pre) {
    if (!a.colorAtt.id || !b.colorAtt.id || !pre.texView.id) return;
    PassDesc pd = pass_into(a, "sss-draw");
    pd.format = Gpu::sss_target_format();
    pd.color1 = b.colorAtt;
    pd.colorLoad = gpu::LoadAction::Clear;  // nothing scatters: no light, depth 0, no strength
    pd.clearColor = {0.0f, 0.0f, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    pd.depthLoad = gpu::LoadAction::Clear;
    pd.clearDepth = 1.0f;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pd);
    mesh_fa_mesh_vs_params_t vu = ctx.vuScene;
    for (const MeshBatch& batch : ctx.opaqueBatches) {
        if (batch.mainCount == 0) continue;
        const MeshItem& mi = ctx.opaque[batch.rep];
        if (!sss_scatters(mi)) continue;
        const MeshBufferUse mbu = resolve_mesh_buffers(*assets, compute, mi);
        if (mbu.skip || mbu.active) continue;  // a mesh placed by GPU buffers has its own program
        const std::array<float, 5> sss = subsurface_of(*mi.mr);
        mesh_fa_sss_params_t su{};
        su.fa_sss[0] = sss[1] * sss[2];
        su.fa_sss[1] = sss[1] * sss[3];
        su.fa_sss[2] = sss[1] * sss[4];
        su.fa_sss[3] = sss[0];
        vu.fa_uv_scale[0] = mi.mr->uvScale.x;
        vu.fa_uv_scale[1] = mi.mr->uvScale.y;
        fill_retro_vs(vu, ctx.retroAspect, mesh_retro(ctx.fr, ctx.retroScene, *mi.mr));
        for (int k = 0; k < 4; ++k) vu.fa_lm_so[k] = mi.lm.mesh ? mi.lm.scaleOffset[k] : 0.0f;
        const std::vector<SubMesh>& drawParts = mi.lm.mesh ? mi.lm.mesh->parts : mi.mesh->parts;
        for (const SubMesh& part : drawParts) {
            const bool skinned = mi.anim && part.skinVb.id;
            PartDraw d = part_draw(ctx, mi, part);
            vt_bind(ctx, d);
            if (d.error || d.mat) continue;
            // Morph targets (M108.1): the same shape as the main pass draws (mesh_morph_sss / mesh_skin_morph_sss).
            const int morphBase = mi.lm.mesh ? -1 : ctx.morph_base(mi, part);
            const bool morphed = morphBase >= 0 && gpu.sss_morph_ready(skinned);
            const MaterialProgram& prog = gpu.sss_program(skinned, morphed);
            const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
            const gpu::Pipeline pipe = gpu.sss_pipeline(part.doubleSided, skin_kind(part, skinned), morphed);
            if (!pipe.id) continue;
            cl.set_pipeline(pipe);
            gpu::Bindings bind;
            bind.vertexBuffers[0] = part.vb;
            bind.vertexBufferOffsets[0] = part.vertex_offset();
            bind.vertexBuffers[1] = ctx.mainInst;
            bind.vertexBufferOffsets[1] = int(batch.mainFirst * kMeshInstanceBytes);
            if (skinned)
                bind.vertexBuffers[2] = part.skinVb;
            else if (part.uv1Vb.id && mi.lm.mesh) {  // like the main pass: the lightmap UV, or zeros
                bind.vertexBuffers[kUv1Buffer] = part.uv1Vb;
                bind.vertexBufferOffsets[kUv1Buffer] = part.uv1At;
            } else {
                bind.vertexBuffers[kUv1Buffer] = assets->zero_uv1(std::size_t(part.vertexCount));
            }
            bind.indexBuffer = part.ib;
            bind.indexBufferOffset = part.ibOffset;
            bind_textures(ctx, bind, d, &prog, MaterialInputs{}, false, true);
            if (skinned || morphed) bind_skin_palette(ctx, gpu, bind, &prog, mi);
            if (morphed) bind.views[kMorphView] = part.morphView;
            bind.views[VIEW_mesh_fa_screen_tex] =
                pre.texView;  // the shader's visibility test, always (contact shadows read it too)
            cl.set_bindings(bind);
            apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, vu);
            if ((skinned || morphed) && prog.has_ub(UB_mesh_fa_skin))
                apply_uniforms(cl, UB_mesh_fa_skin,
                               pack_skin_morph(ctx, skinned ? mi.anim : nullptr, part, morphed ? morphBase : -1));
            if (prog.has_ub(UB_mesh_fa_mesh_fs_params))
                apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, part, d, mbu));
            if (prog.has_ub(UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
            if (prog.has_ub(UB_mesh_fa_sss_params)) apply_uniforms(cl, UB_mesh_fa_sss_params, su);
            cl.draw(0, part.indexCount, int(batch.mainCount));
            ++stats.subsurfaceDraws;
        }
    }
    cl.end_pass();
}

// Paints the prepass (depth or normals, Renderer::set_debug_view) over the game image the main pass drew.
void Renderer::Impl::prepass_view_pass(DrawContext& ctx, const Target& t) {
    PassDesc dp = pass_into(gameTarget, "prepass-view");
    dp.colorLoad = gpu::LoadAction::Load;
    // Like the main pass: only the last job may drop its multisampled colour (a camera after it loads the picture).
    dp.colorStore =
        (ctx.msaa && ctx.plan.last && !ctx.hudAfterBloom) ? gpu::StoreAction::DontCare : gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(dp);
    cl.set_pipeline(gpu.prepass_view_pipeline(dp.format));
    if (!ctx.postPlan.rect.whole(physW, physH)) apply_view(cl, ctx.camPx);  // the camera's rectangle of the game image
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_prepass_view_tex] = t.texView;
    b.samplers[SMP_prepass_view_smp] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    prepass_view_prepass_view_vs_params_t vu{};
    vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    apply_uniforms(cl, UB_prepass_view_prepass_view_vs_params, vu);
    prepass_view_prepass_view_fs_params_t fu{};
    fu.mode[0] = debugView == DebugView::Normals         ? 2.0f
                 : debugView == DebugView::MotionVectors ? 3.0f
                 : debugView == DebugView::Albedo        ? 5.0f
                 : debugView == DebugView::Material      ? 6.0f
                 : debugView == DebugView::Overdraw      ? 8.0f
                 : debugView == DebugView::Cost          ? 9.0f
                 : debugView == DebugView::UvDensity     ? 10.0f
                                                         : 1.0f;
    // The counting views (M88): what one stored unit counts for, and the row order of the image for the legend.
    fu.mode[1] = ctx.debugUnit > 0.0f ? 1.0f / ctx.debugUnit : 1.0f;
    fu.mode[2] = gpu.is_gl() ? 1.0f : 0.0f;
    apply_uniforms(cl, UB_prepass_view_prepass_view_fs_params, fu);
    cl.draw(0, 3, 1);
    ++stats.drawCalls;
    cl.end_pass();
}

// The test copy of the velocity image (RendererTestAccess::read_velocity): the vectors as floats in an RGBA16F image of the camera's size.
// prepass_view.glsl mode 4, which only this pass uses (no game draws it). On GL the pass flips like the debug view does (vu.flip = 1 there:
// the image is sampled row for row, so the copy keeps the texture's own row order, bottom row first); read_image_rgba16f turns the rows over on
// GL as read_image_rgba8 does, so on every backend the vector of the pixel (x, y) is out[(y * w + x) * 4], the top row first. (Reasoned from
// those two, as the GL backend is not run by this host's tests.)
constexpr float kPrepassViewRaw4 =
    7.0f;  // the four channels as they are (the thin G-buffer's images, RendererTestAccess::read_gbuffer)
void Renderer::Impl::velocity_probe_pass(DrawContext& ctx, const Target& velocity, Target& probe, const char* label,
                                         float mode) {
    const int w = ctx.camPx.w, h = ctx.camPx.h;
    if (!velocity.texView.id || w < 1 || h < 1) return;
    if (!probe.valid(gpu.device()) || probe.w != w || probe.h != h) {
        destroy_target(gpu.device(), probe);
        TargetDesc td;
        td.label = label;
        td.width = w;
        td.height = h;
        td.colorFormat = gpu::PixelFormat::Rgba16F;
        probe = make_target(gpu.device(), td);
        if (!probe.valid(gpu.device())) return;
    }
    PassDesc dp = pass_into(probe, label);
    dp.colorLoad = gpu::LoadAction::DontCare;  // every pixel is drawn
    dp.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(dp);
    cl.set_pipeline(gpu.prepass_view_pipeline(dp.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_prepass_view_tex] = velocity.texView;
    b.samplers[SMP_prepass_view_smp] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    prepass_view_prepass_view_vs_params_t vu{};
    vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    apply_uniforms(cl, UB_prepass_view_prepass_view_vs_params, vu);
    prepass_view_prepass_view_fs_params_t fu{};
    fu.mode[0] = mode;
    apply_uniforms(cl, UB_prepass_view_prepass_view_fs_params, fu);
    cl.draw(0, 3, 1);
    cl.end_pass();
}

bool Renderer::Impl::read_reactive(std::vector<float>& out, int& w, int& h, std::string* error) {
    if (!reactiveProbe.valid(gpu.device())) {
        if (error) *error = "no reactive mask was drawn (force_velocity is off, or the frame drew no reactive quad)";
        return false;
    }
    w = reactiveProbe.w;
    h = reactiveProbe.h;
    return render::result_ok(gpu.device().read_image_rgba16f(reactiveProbe.color, w, h, out), error);
}

bool Renderer::Impl::read_gbuffer(int which, std::vector<float>& out, int& w, int& h, std::string* error) {
    const Target& t = gbufferProbe[which == 0 ? 0 : 1];
    if (!t.valid(gpu.device())) {
        if (error)
            *error = "no G-buffer was drawn (force_gbuffer is off, or the frame drew no prepass, or the GPU makes no "
                     "such image)";
        return false;
    }
    w = t.w;
    h = t.h;
    return render::result_ok(gpu.device().read_image_rgba16f(t.color, w, h, out), error);
}

bool Renderer::Impl::read_velocity(std::vector<float>& out, int& w, int& h, std::string* error) {
    if (!velocityProbe.valid(gpu.device())) {
        if (error)
            *error =
                "no velocity image was drawn (force_velocity is off, or the frame drew no prepass with motion vectors)";
        return false;
    }
    w = velocityProbe.w;
    h = velocityProbe.h;
    return render::result_ok(gpu.device().read_image_rgba16f(velocityProbe.color, w, h, out), error);
}

// Draws the batches of a quad group. Reads: ctx.vbuf, ctx.shadowRowsTex, fr (lights2d, shadowRows, ambient2d), renderScale,
// physW / physH, gpu.light_range(), lightTarget.texView (`flatMode` 1 reads the light buffer). Writes: stats
// (drawCalls, materials, materialFallbacks).
void Renderer::Impl::draw_group(DrawContext& ctx, const std::vector<QuadBatch>& batches, const Mat4& vp, bool depthTest,
                                const Px& base, int flatMode, const TargetFormat* format, const FogFxPlan* fog,
                                int passW, int passH) {
    Frame& fr = ctx.fr;
    const gpu::Buffer vbuf = ctx.vbuf;
    const gpu::View shadowRowsTex = ctx.shadowRowsTex;
    if (batches.empty()) return;
    gpu::CommandList& cl = gpu.commands();  // no frame commit happens inside a draw group
    quad_vs_params_t u{};
    copy_mat(u.view_proj, vp);
    u.cspace[0] = fr.linear ? 1.0f : 0.0f;  // vertex colours are sRGB values: decoded in the vertex shader
    Rect
        scissor;  // the clip applied now (w <= 0: `base`, the whole target or the camera's viewport); a ScrollList's content is cut at its rectangle
    auto apply_clip = [&](const Rect& c) {
        if (ctx.noClip || c == scissor) return;
        scissor = c;
        if (c.w <= 0) {
            cl.set_scissor(base.x, base.y, base.w, base.h, true);
            return;
        }
        Rect r = c;
        const float k = renderScale;
        const int x0 = std::clamp(int(std::lround(r.x * k)), 0, physW),
                  y0 = std::clamp(int(std::lround(r.y * k)), 0, physH);
        const int x1 = std::clamp(int(std::lround((r.x + r.w) * k)), x0, physW),
                  y1 = std::clamp(int(std::lround((r.y + r.h) * k)), y0, physH);
        cl.set_scissor(x0, y0, x1 - x0, y1 - y0, true);
    };
    // fragment uniforms of the 2D lights: the same for every lit batch except the normal map's uv transform
    quad_quad_fs_params_t unlit{};
    quad_quad_fs_params_t litUniforms{};
    litUniforms.lit[0] = float(std::min<std::size_t>(fr.lights2d.size(), std::size_t(kDirectLights2D)));
    litUniforms.lit[2] = float(flatMode);
    litUniforms.ambient[0] = fr.ambient2d.r;
    litUniforms.ambient[1] = fr.ambient2d.g;
    litUniforms.ambient[2] = fr.ambient2d.b;
    // A flat visual gets every directional light in full (it faces them head on): they join the ambient light.
    litUniforms.flat_ambient[0] = fr.ambient2d.r;
    litUniforms.flat_ambient[1] = fr.ambient2d.g;
    litUniforms.flat_ambient[2] = fr.ambient2d.b;
    for (const Light2DData& l : fr.lights2d) {
        if (l.pos[3] >= 0.0f) continue;
        for (int c = 0; c < 3; ++c) litUniforms.flat_ambient[c] += l.color[c];
    }
    litUniforms.light_map[0] = 1.0f / float(std::max(1, physW));
    litUniforms.light_map[1] = 1.0f / float(std::max(1, physH));
    litUniforms.light_map[2] = gpu.light_range();
    for (std::size_t i = 0; i < fr.lights2d.size() && i < std::size_t(kDirectLights2D); ++i) {
        std::memcpy(litUniforms.light_pos[i], fr.lights2d[i].pos, sizeof(float) * 4);
        std::memcpy(litUniforms.light_color[i], fr.lights2d[i].color, sizeof(float) * 4);
        const float row = fr.lights2d[i].extra[0];
        litUniforms.light_shadow_v[i][0] =
            row >= 0.0f && fr.shadowRows > 0 ? (row + 0.5f) / float(fr.shadowRows) : -1.0f;
        litUniforms.light_shadow_v[i][1] = fr.lights2d[i].shadowSize;
    }
    // M74: the cookies of those lights (light_cookie.glsl), the same for every lit batch.
    for (std::size_t i = 0; i < fr.lights2d.size() && i < std::size_t(kDirectLights2D); ++i) {
        const CookieShaderData cd = cookie_shader_data(fr.lights2d[i], gpu.is_gl());
        std::memcpy(litUniforms.light_cookie[i], cd.cell, sizeof(float) * 4);
        std::memcpy(litUniforms.light_cookie_xf[i], cd.xf, sizeof(float) * 4);
    }
    // M74 light layers: a lit batch is lit by the lights whose lightLayers share a bit with its own mask. litUniforms starts with every
    // light; a batch with another mask zeroes the colour of the lights that do not reach it (and takes the directional lights that do
    // not out of the flat ambient light). With every light on every layer (the default) nothing is ever rewritten.
    bool everyLightEverywhere = true;
    for (const Light2DData& l : fr.lights2d) everyLightEverywhere = everyLightEverywhere && l.layers == -1;
    bool layersFull = true;      // litUniforms holds every light (as filled above)
    std::int32_t layersFor = 0;  // otherwise the mask it was filled for
    const auto lit_layers = [&](std::int32_t mask) {
        const bool wantFull = everyLightEverywhere && mask != 0;
        if (wantFull ? layersFull : (!layersFull && layersFor == mask)) return;
        layersFull = wantFull;
        layersFor = mask;
        for (std::size_t i = 0; i < fr.lights2d.size() && i < std::size_t(kDirectLights2D); ++i) {
            const bool reach = wantFull || light_reaches(fr.lights2d[i].layers, mask);
            for (int c = 0; c < 3; ++c) litUniforms.light_color[i][c] = reach ? fr.lights2d[i].color[c] : 0.0f;
        }
        litUniforms.flat_ambient[0] = fr.ambient2d.r;
        litUniforms.flat_ambient[1] = fr.ambient2d.g;
        litUniforms.flat_ambient[2] = fr.ambient2d.b;
        for (const Light2DData& l : fr.lights2d) {
            if (l.pos[3] >= 0.0f || !(wantFull || light_reaches(l.layers, mask))) continue;
            for (int c = 0; c < 3; ++c) litUniforms.flat_ambient[c] += l.color[c];
        }
    };
    // M74: what a batch adds to the plain picture (QuadFx): emission and rim light, in the fragment uniforms of the batch.
    const auto fill_fx = [&](quad_quad_fs_params_t& s, const QuadBatch& qb) {
        std::memset(s.fx_emit, 0, sizeof s.fx_emit);
        std::memset(s.fx_emit_uv, 0, sizeof s.fx_emit_uv);
        std::memset(s.fx_rim, 0, sizeof s.fx_rim);
        std::memset(s.fx_rim_uv, 0, sizeof s.fx_rim_uv);
        s.fa_target[3] =
            ctx.targetX;  // the eye's half in one pass: the engine's gradient grain reads it too (FA_FRAG_XY)
        const QuadFx& f = qb.fx;
        if (f.has_emissive()) {
            for (int c = 0; c < 3; ++c) s.fx_emit[c] = f.emissive[c];
            s.fx_emit[3] = 1.0f;
            if (f.emissiveMap) {
                s.fx_emit[3] = 2.0f + float(f.emissiveMap->tex_fix(fr.linear, true, fr.displayOverLinear));
                normal_uv_transform(*qb.tex, *f.emissiveMap, s.fx_emit_uv);
            }
        }
        if (f.has_rim() && qb.lit) {
            for (int c = 0; c < 3; ++c) s.fx_rim[c] = f.rim[c];
            s.fx_rim[3] = 1.0f;
            s.fx_rim_uv[0] = f.rimUv[0];
            s.fx_rim_uv[1] = f.rimUv[1];
        }
    };
    // The camera's stack fog on the world's quads (shaders/quad.glsl): each batch fades to the fog colour, an additive one to nothing and a
    // multiplying one to 1 (the colour that changes nothing), by the quad's own distance. Only the full program reads it.
    quad_quad_fs_params_t fogged{};
    if (fog && fog->fog) {
        fogged.fog_b[0] = fog->start;
        fogged.fog_b[1] = fog->heightDensity;
        fogged.fog_b[2] = fog->heightBase;
        fogged.fog_b[3] = fog->heightFalloff;
        fogged.fog_c[0] = fog->forward.x;
        fogged.fog_c[1] = fog->forward.y;
        fogged.fog_c[2] = fog->forward.z;
        fogged.fog_c[3] = fog->ortho ? 1.0f : 0.0f;
        fogged.fog_eye[0] = fog->eye.x;
        fogged.fog_eye[1] = fog->eye.y;
        fogged.fog_eye[2] = fog->eye.z;
        std::memcpy(litUniforms.fog_b, fogged.fog_b, sizeof(fogged.fog_b));
        std::memcpy(litUniforms.fog_c, fogged.fog_c, sizeof(fogged.fog_c));
        std::memcpy(litUniforms.fog_eye, fogged.fog_eye, sizeof(fogged.fog_eye));
        fogged.fog_col[3] = litUniforms.fog_col[3] = fog->density;
    }
    const bool fogOn = fog && fog->fog;
    const gpu::View lightTexBound = flatMode == 1 ? lightTarget.texView : assets->white()->view;
    const gpu::View shadowTexBound = shadowRowsTex.id ? shadowRowsTex : assets->white()->view;
    const gpu::View cookieTexBound = ctx.cookieView.id ? ctx.cookieView : assets->white()->view;
    // M74-P3b: the irradiance of the 2D GI cascades, added to the lit quads of the camera's own world group (not the coverage image's).
    // The screen and debug groups draw in screen pixels (their world_xy is not a world position) and the clear group in 0..1: the field
    // does not apply to them, they bind the white image and gi_p.x = 0.
    const bool giOn = ctx.gi2d.active && ctx.gi2d.cascadePasses > 0 && ctx.gi2d.irradianceView.id && !format &&
                      ctx.gi2d.intensity > 0.0f && &batches == &ctx.gWorld.batches;
    const gpu::View giTexBound = giOn ? ctx.gi2d.irradianceView : assets->white()->view;
    if (giOn) {
        std::memcpy(litUniforms.gi_xf, ctx.gi2d.xf, sizeof(litUniforms.gi_xf));
        litUniforms.gi_p[0] = ctx.gi2d.intensity;
    }
    // The material draws: fa_time and fa_target.xyz are filled for them only (the engine's own programs never read them).
    // (the size of the image the pass draws into: the game target's, or `passW` x `passH` for a smaller one)
    const float targetInv[2] = {1.0f / float(std::max(1, passW > 0 ? passW : physW)),
                                1.0f / float(std::max(1, passH > 0 ? passH : physH))};
    // The world group of the main pass may read the picture drawn so far (water2d.h): before the first batch of a run of such batches the pass
    // ends, the camera's rectangle is copied and the pass goes on from what it stored (the way the transmission copy splits it).
    auto& sc = ctx.sceneCopy;
    const bool sceneGroup = sc.live && &batches == &ctx.gWorld.batches;
    auto split_for_scene = [&]() {
        cl.end_pass();
        if (sc.handle) transient_targets().pool.release(sc.handle);
        sc.handle = 0;
        sc.view = {};
        const int row = gpu.is_gl() ? gameTarget.h - base.y - base.h : base.y;  // image rows
        if (waterFx.copy(transient_targets(), gpu, gameTarget, base.x, row, base.w, base.h, sc.handle, sc.view)) {
            sc.map = scene_map(vp, base.x, base.y, base.w, base.h, gameTarget.w, gameTarget.h);
            ++stats.sceneCopies;
        } else if (!sceneCopyWarned) {
            sceneCopyWarned = true;
            if (base.w < 1 || base.h < 1)
                FA_ERROR(
                    "render",
                    "The picture drawn so far could not be copied for Water2D, DistortionZone2D or a sprite material "
                    "that calls fa_scene_color(): the camera's rectangle is {}x{} pixels, so there is nothing to copy; "
                    "those items are not drawn and the materials read transparent black. Hint: give the Camera a "
                    "viewport (or the CameraView a size) of at least one pixel each way.",
                    base.w, base.h);
            else
                FA_ERROR(
                    "render",
                    "The picture drawn so far could not be copied for Water2D, DistortionZone2D or a sprite material "
                    "that calls fa_scene_color(): the water and the zones are not drawn and those materials read "
                    "transparent black. Hint: lower the render scale or the window size, and see the log lines above.");
        }
        const bool last = sc.next + 1 >= sc.copyAt.size();
        PassDesc cp = pass_into(gameTarget, "game-scene");
        cp.shadingRate = ctx.shadingRate;
        cp.colorLoad = gpu::LoadAction::Load;
        cp.depthLoad = gpu::LoadAction::Load;
        cp.stencilLoad = gpu::LoadAction::Load;
        cp.colorStore = last ? sc.finalStore : gpu::StoreAction::Store;
        if (!last) {
            cp.depthStore = gpu::StoreAction::Store;
            cp.stencilStore = gpu::StoreAction::Store;
        }
        cl.begin_pass(cp);
        if (ctx.partial) apply_view(cl, ctx.camPx);
        ++sc.next;
        scissor = Rect{-1, -1, -1,
                       -1};  // the new pass starts with the base viewport: the next apply_clip sets the clip again
    };
    // What view 15 of a material shows (kMaterialSpriteSceneView).
    gpu::View sceneBound = sceneGroup && sc.view.id ? sc.view : assets->white()->view;
    for (const QuadBatch& qb : batches) {
        if (sceneGroup && sc.next < sc.copyAt.size() && sc.copyAt[sc.next] == std::uint32_t(&qb - batches.data())) {
            split_for_scene();
            sceneBound = sc.view.id ? sc.view : assets->white()->view;
        }
        apply_clip(qb.clip);
        if (qb.effect) {
            // Water2D / DistortionZone2D with the built-in look: one quad drawn from the copy. Outside the world group of the main pass (the
            // sprite-outline coverage image) or without a copy there is nothing to read: not drawn.
            if (!sceneGroup || !sc.view.id || qb.effect > fr.world.effects.size()) continue;
            WaterFx::DrawEnv env;
            env.vertices = vbuf;
            env.viewProj = &vp;
            env.map = &sc.map;
            env.scene = sc.view;
            env.time = fr.time;
            env.targetInv[0] = targetInv[0];
            env.targetInv[1] = targetInv[1];
            env.gl = gpu.is_gl();
            env.depthTest = depthTest;
            env.format = sc.format;
            if (waterFx.draw(gpu, fr.world.effects[qb.effect - 1], qb.firstQuad, env)) ++stats.drawCalls;
            continue;
        }
        const bool plain = qb.plain && !fogOn;  // the lean program has no fog
        // A sprite material that built draws with its own programs (quad, quad_plain: the ones of its twin); one that
        // did not (the error material) draws with the built-in programs, its quads already tinted magenta by flatten().
        const MaterialUse* use = customshaders_on() && qb.use && !qb.use->error ? qb.use : nullptr;
        // A material that built has both programs (the build fails otherwise): quad_plain for a plain batch.
        const MaterialProgram* prog = use ? &use->material->programs[plain ? 1 : 0] : nullptr;
        // The instanced params of the material travel in vertex buffer 1, one value per vertex, written by flatten()
        // for exactly the batches of such a use. A use made before a hot reload that changed them has no matching data:
        // skipped for this frame (before it is counted as drawn), and reported once.
        const int instVec4 = prog ? use->instVec4 : 0;
        if (prog && instVec4 != use->material->instanceVec4) {
            if (warnedSpriteInstLayout.insert(use->material->path).second)
                FA_WARN("render",
                        "The sprite material {} is not drawn: its instanced params changed after it was reloaded, so "
                        "the batch built "
                        "before no longer matches. Hint: recompile the material (shader.compile) and reopen the scene.",
                        use->material->path);
            continue;
        }
        if (instVec4 > 0 && !ctx.vinst.id) continue;
        // A material with "buffers" is drawn from them (M72.4, sprite_buffer_draw.h): only a Sprite makes such a batch
        // (one quad, QuadBatch::instances times). The other 2D items (Shape2D, Tilemap, Text, ParticleEmitter, UiBox)
        // have no buffers to give it, so an item of that kind with the material is not drawn (and the log says so
        // once); a batch that cannot bind its buffers any more is not drawn either.
        MeshBufferUse sbu;
        if (prog && (!use->material->buffers.empty() || qb.instances > 0)) {
            if (qb.instances <= 0 || use->material->buffers.empty()) {
                // Every frame this branch is reached again: the key is cheap to build and look up, the message is built
                // once.
                const std::string key = use->material->path + " on a 2D item that is not a Sprite";
                if (!assets->failure_logged("material-sprite", key))
                    assets->note_failure(
                        "material-sprite", key,
                        "the material '" + use->material->path +
                            "' declares \"buffers\" (it is drawn from compute buffers), but a Shape2D, Tilemap, Text, "
                            "ParticleEmitter or UiBox uses it: only a Sprite can draw from buffers, so that item is "
                            "not drawn",
                        "Use a material without \"buffers\" for this item, or draw it with a Sprite whose instances is "
                        "set (docs/shaders/SHADERS_COMPUTE.md, \"Sprites from a compute buffer\").");
                continue;
            }
            if (!bind_sprite_buffer_views(*assets, compute, *use, qb.instances, sbu)) continue;
        }
        if (qb.use && !prog) {
            const std::string& path = qb.use->material->path;
            if (std::find(stats.materialFallbacks.begin(), stats.materialFallbacks.end(), path) ==
                stats.materialFallbacks.end())
                stats.materialFallbacks.push_back(path);
        } else if (prog) {
            count_material(use->material);
        }
        const gpu::Shader programShader = prog ? prog->shader : gpu::Shader{};
        cl.set_pipeline(
            format ? gpu.quad_pipeline(*format, depthTest, false, qb.blend, plain, qb.opaque, programShader, instVec4)
                   : gpu.quad_pipeline(depthTest, false, qb.blend, plain, qb.opaque, programShader, instVec4));
        if (fogOn) {
            const float to = qb.blend == BlendMode::Multiply ? 1.0f : qb.blend == BlendMode::Additive ? 0.0f : -1.0f;
            for (int c = 0; c < 3; ++c) {
                const float v = to < 0.0f ? fog->color[c] : to;
                fogged.fog_col[c] = litUniforms.fog_col[c] = v;
            }
        }
        u.cspace[1] = float(qb.tex->tex_fix(fr.linear, true, fr.displayOverLinear));
        u.cspace[2] = qb.lit && qb.normal ? float(qb.normal->tex_fix(fr.linear, false)) : 0.0f;
        u.fa_time[0] = prog ? fr.time : 0.0f;
        if (prog) {  // (0 for the engine's own programs, like fa_time)
            std::memcpy(u.fa_weather, fr.weather, sizeof(u.fa_weather));
            std::memcpy(u.fa_weather2, fr.weather2, sizeof(u.fa_weather2));
        }
        apply_uniforms(cl, UB_quad_vs_params, u);
        gpu::View batchLightTex = lightTexBound;
        if (qb.lit) {
            litUniforms.lit[1] = qb.normal ? 1.0f : 0.0f;
            if (qb.normal) normal_uv_transform(*qb.tex, *qb.normal, litUniforms.normal_uv);
            lit_layers(qb.fx.layers);
            litUniforms.lit[2] = float(flatMode);
            if (flatMode == 1 && !qb.normal) {
                // The light buffer of this batch's layer mask (light_layers.h): none when no point light reaches it, or the loop
                // over the first lights when the frame ran out of buffers.
                const int buffer = ctx.layerPlan.buffer_of(qb.fx.layers);
                if (buffer >= 0) batchLightTex = light_buffer(buffer).texView;
                litUniforms.lit[2] = buffer >= 0 ? 1.0f : buffer == LightLayerPlan::kNoPoint ? 2.0f : 0.0f;
            }
        }
        if (prog) {
            // The lean program of a material declares the block too (its snippet may read fa_time and fa_target).
            if (prog->has_ub(UB_quad_quad_fs_params)) {
                quad_quad_fs_params_t fu = qb.lit ? litUniforms : fogOn ? fogged : unlit;
                fill_fx(fu, qb);
                fu.fa_time[0] = fr.time;
                std::memcpy(fu.fa_weather, fr.weather, sizeof(fu.fa_weather));
                std::memcpy(fu.fa_weather2, fr.weather2, sizeof(fu.fa_weather2));
                fu.fa_target[0] = targetInv[0];
                fu.fa_target[1] = targetInv[1];
                fu.fa_target[2] = gpu.is_gl() ? 1.0f : 0.0f;
                if (sceneGroup &&
                    sc.view
                        .id) {  // fa_scene_color(): where the copy is (zero = no picture: it reads transparent black)
                    std::memcpy(fu.fa_scene, sc.map.scene, sizeof(fu.fa_scene));
                    std::memcpy(fu.fa_world_uv, sc.map.worldUv, sizeof(fu.fa_world_uv));
                }
                cl.set_uniforms(
                    UB_quad_quad_fs_params,
                    gpu::Range{&fu, std::min<std::size_t>(prog->ubSize[UB_quad_quad_fs_params], sizeof(fu))});
            }
            apply_use_params(cl, *prog, *use);
        } else if (qb.lit) {
            fill_fx(litUniforms, qb);
            apply_uniforms(cl, UB_quad_quad_fs_params, litUniforms);
        } else if (!plain) {  // quad_plain declares no fragment uniforms
            quad_quad_fs_params_t& fs = fogOn ? fogged : unlit;
            fill_fx(fs, qb);
            apply_uniforms(cl, UB_quad_quad_fs_params, fs);
        }
        // A batch from buffers is ONE quad drawn `instances` times (emit_sprite). Should another item ever make one
        // with more quads, instancing them all would repeat the whole list: draw it once, without the buffers, and say
        // so.
        int instanceCount = sbu.active ? sbu.instances : 1;
        if (sbu.active && qb.quadCount != 1) {
            instanceCount = 1;
            assets->note_failure("material-sprite", use->material->path + " batch with several quads",
                                 "a batch drawn from the buffers of '" + use->material->path + "' has " +
                                     std::to_string(qb.quadCount) +
                                     " quads, not one, so it is drawn once and not instanced",
                                 "Report this: only a Sprite with instances > 0 should make such a batch.");
        }
        std::uint32_t done = 0;
        while (done < qb.quadCount) {
            std::uint32_t n = std::min<std::uint32_t>(qb.quadCount - done, kMaxQuadsPerDraw);
            gpu::Bindings b;
            b.vertexBuffers[0] = vbuf;
            b.vertexBufferOffsets[0] = int((qb.firstQuad + done) * 4 * sizeof(Vertex2D));
            if (instVec4 > 0) {
                b.vertexBuffers[kQuadInstBuffer] = ctx.vinst;
                b.vertexBufferOffsets[kQuadInstBuffer] =
                    int((qb.instFirst + std::size_t(done) * 4 * std::size_t(instVec4) * 4) * sizeof(float));
            }
            b.indexBuffer = gpu.quad_index_buffer();
            b.views[VIEW_quad_tex] = qb.tex->gpu_view();
            b.views[VIEW_quad_normal_tex] = (qb.lit && qb.normal ? qb.normal : assets->white())->gpu_view();
            b.views[VIEW_quad_light_tex] = batchLightTex;
            b.views[VIEW_quad_shadow_tex] = shadowTexBound;
            b.views[VIEW_quad_fx_emissive_tex] = (qb.fx.emissiveMap ? qb.fx.emissiveMap : assets->white())->gpu_view();
            b.views[VIEW_quad_fx_cookie_tex] = cookieTexBound;
            b.views[VIEW_quad_fx_gi_tex] = giTexBound;
            b.views[VIEW_quad_fa_fx_tex] = ctx.fxView.id ? ctx.fxView : assets->white()->view;
            b.samplers[SMP_quad_fa_fx_smp] = gpu.sampler(SamplerKind::Nearest);
            b.samplers[SMP_quad_smp] = gpu.sampler(qb.smp);
            b.samplers[SMP_quad_light_smp] = gpu.sampler(SamplerKind::LinearClamp);
            b.samplers[SMP_quad_shadow_smp] = gpu.sampler(SamplerKind::Nearest);
            if (prog) {  // the material's textures follow the engine's views and samplers; only what the program declares
                const MaterialAsset& mat = *use->material;
                for (std::size_t i = 0; i < mat.textures.size() && i < std::size_t(kMaxMaterialTextures); ++i) {
                    // Bound for both stages; the program takes the slots it declares (vertex() may sample the texture
                    // too).
                    b.views[kMaterialSpriteFirstView + int(i)] = use->textures[i]->gpu_view();
                    b.samplers[kMaterialSpriteFirstSampler + int(i)] = gpu.sampler(mat.textures[i].sampler);
                    b.views[kMaterialSpriteVsFirstView + int(i)] = use->textures[i]->gpu_view();
                    b.samplers[kMaterialSpriteVsFirstSampler + int(i)] = gpu.sampler(mat.textures[i].sampler);
                }
                b.views[kMaterialSpriteSceneView] = sceneBound;  // its sampler is the engine's light_smp (slot 1)
                for (int i = 0; i < gpu::kMaxViews; ++i)
                    if (!((prog->viewMask >> i) & 1u)) b.views[i] = {};
                for (int i = 0; i < gpu::kMaxSamplers; ++i)
                    if (!((prog->samplerMask >> i) & 1u)) b.samplers[i] = {};
            } else if (plain) {
                // The built-in lean program declares only the texture and its sampler: the other slots stay empty, as
                // a device that checks the bindings against the shader (Vulkan, D3D12, the recording device) asks.
                for (int i = 0; i < gpu::kMaxViews; ++i)
                    if (i != VIEW_quad_tex) b.views[i] = {};
                for (int i = 0; i < gpu::kMaxSamplers; ++i)
                    if (i != SMP_quad_smp) b.samplers[i] = {};
            }
            if (sbu.active) bind_mesh_buffers(b, sbu, *prog);
            cl.set_bindings(b);
            cl.draw(0, int(n * 6), instanceCount);
            ++stats.drawCalls;
            done += n;
        }
    }
    apply_clip(Rect{});
}

// ---- main pass ----
// PostProcess.bloomScreenSpace = false: the frame is split in two passes. This one draws the world, the bloom then
// glows it, and a second pass (hud_pass) draws the screen-space groups (HUD) on top, so the HUD never glows.
// With MSAA the multisampled image must survive every pass but the last one (STORE): the next pass loads it, and with
// the HUD over the bloom the bloom adds its glow to it, the HUD pass loads it again, so the HUD is multisampled too and
// the final resolve contains everything.
// Reads: plan (first / last / view), fr (camera, wantWorld, wantScreen, debugLines), ctx.z01, msaa, hudAfterBloom,
// clearByQuad, clearByLoad, partial, camPx, fullPx, ctx.white, ss, fuScene, vuScene, lightView, shadowRowsTex, litMode,
// opaque / blended with their batches, mainInst, the quad groups (gClear, gWorld, gDebugWorld, gScreen, gDebugScreen), vbuf,
// lineFirst, screenProj, ctx.shadowTgt.texView (doShadows) and lightTarget.texView (litMode 1), the game target images.
// Writes: the game target (gameTarget.colorAtt / resolveAtt / depthAtt); stats (drawCalls, triangles, meshes, meshBatches, materials,
// materialFallbacks).
// The scene's ambient light as the lit shader reads it (fa_ambient, the sky's spherical harmonics), for the bounced light's upsample: it
// takes out the share the surfaces around a pixel cover. Probes, RealtimeGI and lightmaps light some pixels otherwise (the doc page says so).
void Renderer::Impl::fill_ssgi_ambient(DrawContext& ctx) {
    SsgiAmbient& a = ctx.ssgiAmbient;
    a = SsgiAmbient{};
    for (int i = 0; i < 3; ++i) a.color[i] = ctx.fuScene.fa_ambient[i];
    a.flash = 1.0f + kWeatherFlashGain * std::clamp(ctx.fr.weather[2], 0.0f, 1.0f);
    a.fog[0] = ctx.fuScene.fa_fog[3];  // the scene's own fog, as the lit shader of an opaque mesh mixes it in
    a.fog[1] = ctx.fuScene.fa_retro_b[0];
    a.fog[2] = ctx.fuScene.fa_retro_b[1];
    a.fog[3] = ctx.fuScene.fa_retro[3];
    const ProbeSystem& ps = probes;
    a.sky = ps.atlas.valid() && ctx.envActive && ps.skyPlaced && ps.skyWrittenFrame != 0;
    if (a.sky) {
        a.atlas = ps.atlas.tex;
        a.atlasSize = float(ps.atlas.size);
        a.skyTileX = float(ps.skyTile.x);
        a.skyTileY = float(ps.skyTile.y);
        a.rgba8 = ps.gpu.rgba8();
        a.skyBake = ps.skyKey;
    }
    // The ray traced occlusion is drawn only when its kernel ran this frame.
    a.occluded = postfx3d_on() && ctx.ssaoApply.valid && !ctx.ssaoApply.view &&
                 (!ctx.rtAo.on || (ctx.rtAo.img && ctx.rtAo.img->ran));
}

render::GiChoice Renderer::Impl::gi_choice(const World& world) {
    const GlobalIllumination asked = world.settings().globalIllumination;
    if (asked == GlobalIllumination::None) return {};
    render::GiSupport support;
    if (gpu.has_device()) {
        // The probes are made for the flat cameras only (soft_plan): a headset's eyes take the next technique down.
        support.gather = !stereoView && mesh3d_on() && lighting3d_on() && !softRays.gather_failed() &&
                         render::SoftRays::supported(gpu.device());
        const gpu::PixelFormatCaps caps = gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba16F);
        support.screen = postfx3d_on() && caps.render && caps.blend;
    }
    return render::choose_global_illumination(asked, quality.gather, quality.ssgi, support);
}

bool Renderer::Impl::soft_traces(const World& world) {
    const GlobalIllumination asked = world.settings().globalIllumination;
    if (asked == GlobalIllumination::Gather) return gi_choice(world).technique == GlobalIllumination::Gather;
    return asked == GlobalIllumination::None && world.settings().softwareRays != SoftwareRays::Off;
}

void Renderer::Impl::apply_gi_setting(const World& world, CameraInfo& ci) {
    if (world.settings().globalIllumination == GlobalIllumination::None || ci.studio) return;
    // Rays the hardware traces for every pixel win: the stack stays as the scene wrote it.
    if (raytracing_on() && rtScene.active() && rtSettings.enabled && rtSettings.gi == render::RtGi::PerPixel) return;
    const bool on = gi_choice(world).technique == GlobalIllumination::Screen;
    const bool has = ci.postStack && ci.postStack->has(PostEffect::Ssgi) && ci.postStack->fx.ssgiEnabled;
    if (on == has) return;
    auto stack = ci.postStack ? std::make_shared<PostStack>(*ci.postStack) : std::make_shared<PostStack>();
    if (!ci.postStack) {  // a camera without a stack sees the view under a Water as the engine draws it by itself
        stack->fx.underwaterEnabled = true;
        stack->fx.underwaterDistortion = PostProcess{}.underwaterDistortion;
        stack->mask |= 1u << int(PostEffect::Underwater);
    }
    stack->fx.ssgiEnabled = on;
    if (on) {
        // A stack carries only the numbers of what its components switch on: these come from the camera's own PostProcess,
        // or are the defaults.
        const PostProcess* own = ci.entity ? world.get<PostProcess>(ci.entity) : nullptr;
        const PostProcess fallback;
        const PostProcess& from = own && own->enabled ? *own : fallback;
        stack->fx.ssgiIntensity = from.ssgiIntensity;
        stack->fx.ssgiRadius = from.ssgiRadius;
        stack->fx.ssgiThickness = from.ssgiThickness;
        stack->fx.ssgiQuality = SsgiQuality(std::min(int(from.ssgiQuality), int(quality.ssgiQuality)));
        stack->mask |= 1u << int(PostEffect::Ssgi);
    } else {
        stack->mask &= ~(1u << int(PostEffect::Ssgi));
    }
    ci.postStack = std::move(stack);
}

void Renderer::Impl::soft_plan(DrawContext& ctx, const JobPlan& plan, bool draws) {
    const Frame& fr = ctx.fr;
    ctx.softDebug = -1;
    const int view = debugView == DebugView::SoftwareFields    ? 1
                     : debugView == DebugView::SoftwareClipmap ? 2
                     : debugView == DebugView::SoftwareCache   ? 3
                                                               : 0;
    ctx.softGather = 0;
    const GlobalIllumination asked = ctx.world.settings().globalIllumination;
    // "gather" where it is not drawn still comes this far: the warning below says what draws instead.
    if (!soft_traces(ctx.world) && asked != GlobalIllumination::Gather && view == 0) return;
    if (!draws || !mesh3d_on() || !lighting3d_on() || plan.view || plan.gi || plan.eye >= 0 || fr.cam.studio ||
        !fr.wantWorld || !gpu.has_device())
        return;
    // Rays the hardware traces for every pixel already bring the bounced light.
    if (view == 0 && raytracing_on() && rtScene.active() && rtSettings.enabled &&
        rtSettings.gi == render::RtGi::PerPixel)
        return;
    int gather = 0;
    if (asked == GlobalIllumination::Gather && view == 0) {
        const render::GiChoice c = gi_choice(ctx.world);
        if (c.technique != GlobalIllumination::Gather) {
            if (!giWarned)
                FA_WARN(
                    "render",
                    "globalIllumination \"gather\": this machine or graphics preset does not draw it; \"{}\" instead. "
                    "Hint: render.supports {{\"feature\": \"giGather\"}}",
                    c.technique == GlobalIllumination::Screen ? "screen" : "probes");
            giWarned = true;
            return;
        }
        gather = int(c.quality);
    }
    std::string why;
    if (!render::SoftRays::supported(gpu.device(), &why)) {
        if (!softWarned)
            FA_WARN("render",
                    "softwareRays: this GPU lacks {}; the ambient light stays. Hint: render.supports "
                    "{{\"feature\": \"softwareRays\"}} says which can",
                    why);
        softWarned = true;
        return;
    }
    ctx.softDebug = view;
    ctx.softGather = gather;
    PostPlan& pp = ctx.postPlan;
    pp.needsDepth = pp.needsNormals = true;
    pp.request_gbuffer();
    // The marched gather's denoiser finds a moved surface's history with it; the probes of "gather" are not denoised.
    if (gather == 0 && view == 0) pp.request_velocity();
}

void Renderer::Impl::soft_declare(DrawContext& ctx, FrameGraph& frameGraph, std::vector<ResourceId>& reads,
                                  ResourceId envRes) {
    const Frame& fr = ctx.fr;
    const JobPlan& plan = ctx.plan;
    if (ctx.softDebug < 0 || !ctx.doPrepass || !ctx.postPlan.prepass.valid()) return;
    if (ctx.softDebug == 0 && ctx.pathTrace.res.valid() && (ctx.pathTrace.expected || ctx.pathTrace.retry)) return;
    const std::uint64_t sceneKey =
        std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
    softLastUsed = frameSerial;
    softRays.update_world(ctx.world, renderScene, fr.cam.position, fr.linear, sceneKey, frameSerial, ctx.softGather > 0,
                          rayRecords);
    render::SoftFrame f;
    f.camera = ssao_camera(fr.cam);
    f.view = fr.cam.view;
    f.prepass = ctx.postPlan.prepass;
    f.velocity = ctx.postPlan.velocity;
    f.albedo = ctx.postPlan.gbufferAlbedo;
    f.material = ctx.postPlan.gbufferMaterial;
    f.width = ctx.camPx.w;
    f.height = ctx.camPx.h;
    f.camKey = history_key(fr, plan.eye);
    f.frame = frameSerial;
    f.fine = ctx.softGather == 0 && ctx.world.settings().softwareRays == SoftwareRays::High;
    f.gather = ctx.softGather;
    f.raw = ctx.rr.gather;
    // Rough surfaces take their reflection from the gather, unless a ReflectionProbe gives them a local one.
    f.glossy = ctx.softGather > 0 && !ctx.world.any<ReflectionProbe>();
    const Color top = ctx.ss.skyColor, horizon = ctx.ss.horizonColor;  // as the lit shader has them (linear, dusk)
    for (int i = 0; i < 3; ++i) {
        f.skyTop[i] = i == 0 ? top.r : i == 1 ? top.g : top.b;
        f.skyHorizon[i] = i == 0 ? horizon.r : i == 1 ? horizon.g : horizon.b;
    }
    f.denoise = render::make_denoise_camera(fr.cam, f.camKey, postSerial, sceneKey, originShifts,
                                            ctx.postPlan.prevViewProj, ctx.postPlan.prevValid);
    f.ambient = &ctx.ssgiAmbient;
    f.prepare = [this, &ctx] { fill_ssgi_ambient(ctx); };
    if (ctx.envActive) f.reads.push_back(envRes);
    f.debug = ctx.softDebug;
    if (!softRays.add_passes(frameGraph, transient_targets(), gpu, rtDenoiser, f, &stats.drawCalls, plan.name,
                             &ctx.softApply))
        return;
    reads.push_back(ctx.softApply.signal);
    reads.push_back(ctx.postPlan.prepass.res);
    if (ctx.postPlan.gbufferAlbedo.valid()) reads.push_back(ctx.postPlan.gbufferAlbedo.res);
    if (ctx.postPlan.gbufferMaterial.valid()) reads.push_back(ctx.postPlan.gbufferMaterial.res);
}

// The traced world goes a second after the last camera that used it: a scene that turned it off gives its memory back.
void Renderer::Impl::soft_end_frame() {
    if (!softRays.active()) return;
    if (frameSerial > softLastUsed) softRays.idle();
    if (frameSerial > softLastUsed + 60) {
        softRays.release();
        if (!raytracing_on()) rtDenoiser.release();
        return;
    }
    softRays.sweep(frameSerial);
    if (framePost && !raytracing_on()) rtDenoiser.sweep(postSerial);
}

SsgiFrame Renderer::Impl::ssgi_frame(const DrawContext& ctx, const JobPlan& plan, ResourceId game) {
    const Frame& fr = ctx.fr;
    SsgiFrame f;
    f.camera = ssao_camera(fr.cam);
    f.view = fr.cam.view;
    f.prepass = ctx.postPlan.prepass;
    f.velocity = ctx.postPlan.velocity;
    f.albedo = ctx.postPlan.gbufferAlbedo;
    f.material = ctx.postPlan.gbufferMaterial;
    f.game = game;
    f.scene = gameTarget.texView;
    f.rect = ctx.postPlan.rect;
    f.picW = physW;
    f.picH = physH;
    f.camKey = history_key(fr, plan.eye);
    f.serial = postSerial;
    f.sceneKey = std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
    f.originShifts = originShifts;
    f.prevValid = ctx.postPlan.prevValid;
    f.keep = framePost;
    f.ambient = &ctx.ssgiAmbient;
    return f;
}

// ---------------------------------------------------------------- the visibility buffer of the mesh clusters

void Renderer::Impl::draw_visibility(DrawContext& ctx, gpu::PassDesc& mp, const mesh_fa_mesh_vs_params_t& vs) {
    if (!ctx.gpuJob || mp.format.samples > 1 ||
        (debugView != DebugView::None && debugView != DebugView::ClusterTiles && !is_counting_view(debugView)) ||
        ctx.fr.noProbes || ctx.fr.giCapture)
        return;
    for (const MeshBatch& batch : ctx.opaqueBatches) {
        if (batch.mainCount == 0 || !batch.gpu) continue;
        const MeshItem& mi = ctx.opaque[batch.rep];
        if (mi.material || mi.lm.mesh) continue;
        // The retro vertex snap and affine mapping move what the resolve rebuilds from the triangle.
        const Retro3dLook retro = mesh_retro(ctx.fr, ctx.retroScene, *mi.mr);
        if (retro.snap > 0 || retro.affine) continue;
        for (const SubMesh& part : mi.mesh->parts) {
            if (visDraws.size() >= render::kVisSlots) break;
            const render::GpuDrawSlice slice = renderScene.gpu_scene()->slice(
                *ctx.gpuJob, batch.gpu, ctx.gpuView, std::size_t(&part - mi.mesh->parts.data()));
            // A skinned model's clusters are drawn forward: the resolve rebuilds a triangle from its vertices at rest.
            if (!slice.clustered || !slice.cluster.data.id || slice.cluster.skinned || part.alphaClip) continue;
            // An id has 19 bits for the draw: what the list holds, or every root of every instance when it did not fit
            // (as many instances as the bucket can hold: how many are visible is known on the GPU only). More goes forward.
            const std::uint64_t most = std::max<std::uint64_t>(std::uint64_t(std::max(slice.cluster.a[2], 0)),
                                                               std::uint64_t(std::max(slice.cluster.b[2], 0)) *
                                                                   std::uint64_t(slice.cluster.instances));
            if (most > visibility.draw_cap()) continue;
            const PartDraw pd = part_draw(ctx, mi, part);
            std::array<const render::VtView*, render::kVtMaps> pages;
            if (pd.mat || pd.error || pd.groundBlend || vt_maps(pd, pages)) continue;
            visDraws.push_back({&batch, &part, slice, part.doubleSided});
        }
    }
    if (visDraws.empty()) return;
    bool built = gpu.cluster_program(render::ClusterProgram::Vis, false) &&
                 gpu.cluster_program(render::ClusterProgram::Resolve, false);
    // A backend can take a shader and refuse the pipeline made of it (Metal's compiler on the resolve as MoltenVK
    // writes it): the clusters are then drawn forward, not lost. The failure stays cached, so it is tried once.
    built = built && gpu.device().state(gpu.cluster_pipeline(gpu.scene_target_format(), render::ClusterProgram::Resolve,
                                                             false, false, false)) == gpu::ResourceState::Valid;
    // The job's size: a view's image is not the game target's.
    built = built && visibility.prepare(gpu, physW, physH);
    gpu::PassDesc vp;
    if (built) {
        vp = visibility.pass(mp.depth, mp.format.depth);
        for (const VisDraw& d : visDraws)
            built =
                built && gpu.device().state(gpu.cluster_pipeline(vp.format, render::ClusterProgram::Vis, false,
                                                                 d.doubleSided, false)) == gpu::ResourceState::Valid;
    }
    if (!built) {
        if (!clusterVisibilityWarned)
            FA_WARN("render", "render.clusterVisibility: this graphics backend could not build its shaders or images; "
                              "the clusters draw forward");
        clusterVisibilityWarned = true;
        visDraws.clear();
        return;
    }
    gpu::CommandList& cl = gpu.commands();
    mesh_visbuf_fa_vis_camera_t camera{};
    std::memcpy(camera.fa_vis_view_proj, vs.fa_view_proj, sizeof camera.fa_vis_view_proj);
    camera.fa_vis_time[0] = vs.fa_time[0];
    std::memcpy(camera.fa_vis_wind_a, vs.fa_wind_a, sizeof camera.fa_vis_wind_a);
    std::memcpy(camera.fa_vis_wind_b, vs.fa_wind_b, sizeof camera.fa_vis_wind_b);
    cl.begin_pass(vp);
    for (std::size_t slot = 0; slot < visDraws.size(); ++slot) {
        const VisDraw& d = visDraws[slot];
        const MeshItem& mi = ctx.opaque[d.batch->rep];
        const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
        cl.set_pipeline(gpu.cluster_pipeline(vp.format, render::ClusterProgram::Vis, false, d.doubleSided, false));
        gpu::Bindings b;
        render::bind_cluster(gpu, b, d.slice.cluster, false);
        cl.set_bindings(b);
        render::apply_cluster(cl, d.slice.cluster, int(slot) + 1);
        camera.fa_vis_wind_a[3] =
            cluster_wind_level(gpu, quality.vegetationQuality, mi, *d.part, part_draw(ctx, mi, *d.part).mat != nullptr);
        apply_uniforms(cl, UB_mesh_visbuf_fa_vis_camera, camera);
        draw_culled(cl, d.slice);
        ++stats.drawCalls;
    }
    cl.end_pass();
    if (ctx.doDebugView && debugView == DebugView::Cost) ctx.countResolved = visDraws;
    visibility.classify(gpu, std::uint32_t(visDraws.size()));
    visibility.read_back(gpu);
    mp.depthLoad = gpu::LoadAction::Load;
    stats.clusterMaterialsResolved += int(visDraws.size());
    stats.clusterTiles = static_cast<long long>(visibility.counts().tiles);
    stats.clusterTileFallbacks = int(visibility.counts().fallbacks);
    stats.clusterVisibilityBytes = static_cast<long long>(visibility.bytes());
}

void Renderer::Impl::resolve_visibility(DrawContext& ctx, const mesh_fa_mesh_vs_params_t& vs) {
    const MaterialProgram* prog = gpu.cluster_program(render::ClusterProgram::Resolve, false);
    gpu::CommandList& cl = gpu.commands();
    const float width = float(physW), height = float(physH);
    const bool bottomUp = !gpu.device().features().originTopLeft;  // row 0 of the image is NDC -1 (OpenGL)
    for (std::size_t slot = 0; slot < visDraws.size(); ++slot) {
        const VisDraw& d = visDraws[slot];
        const MeshItem& mi = ctx.opaque[d.batch->rep];
        const PartDraw pd = part_draw(ctx, mi, *d.part);
        cl.set_pipeline(
            gpu.cluster_pipeline(gpu.scene_target_format(), render::ClusterProgram::Resolve, false, false, false));
        gpu::Bindings b;
        // The material's textures first: bind_textures drops every slot the fragment program has no texture at.
        bind_textures(ctx, b, pd, prog, MaterialInputs{}, false, true);
        render::bind_cluster(gpu, b, d.slice.cluster, false);  // the indices 0 .. 5 are the quad of a tile
        b.views[VIEW_mesh_visbuf_fa_vr_ids] = visibility.ids();
        b.samplers[SMP_mesh_visbuf_fa_vr_smp] = gpu.sampler(SamplerKind::Nearest);
        b.views[VIEW_mesh_visbuf_fa_vr_tiles_buf] = visibility.tiles();
        cl.set_bindings(b);
        render::apply_cluster(cl, d.slice.cluster, 0);
        mesh_visbuf_fa_vr_view_t view{};
        std::memcpy(view.fa_vr_view_proj, vs.fa_view_proj, sizeof view.fa_vr_view_proj);
        view.fa_vr_size[0] = width;
        view.fa_vr_size[1] = height;
        view.fa_vr_size[2] = mi.mr->uvScale.x;
        view.fa_vr_size[3] = mi.mr->uvScale.y;
        view.fa_vr_s[0] = int(slot) + 1;
        view.fa_vr_s[1] = debugView == DebugView::ClusterTiles ? 1 : 0;
        view.fa_vr_s[2] = render::winds_backwards(mi, ctx.fr.cam.view) ? 1 : 0;
        view.fa_vr_s[3] = bottomUp ? 1 : 0;
        // The sway the ids were rasterized with (the engine's fragment uniforms carry no time).
        std::memcpy(view.fa_vr_wind_a, vs.fa_wind_a, sizeof view.fa_vr_wind_a);
        std::memcpy(view.fa_vr_wind_b, vs.fa_wind_b, sizeof view.fa_vr_wind_b);
        view.fa_vr_wind_a[3] = cluster_wind_level(gpu, quality.vegetationQuality, mi, *d.part, pd.mat != nullptr);
        view.fa_vr_time[0] = vs.fa_time[0];
        apply_uniforms(cl, UB_mesh_visbuf_fa_vr_view, view);
        mesh_visbuf_fa_vr_grid_t grid{};
        grid.fa_vr_t[0] = int(std::uint32_t(slot) * visibility.capacity());
        grid.fa_vr_t[1] = visibility.across();
        grid.fa_vr_screen[0] = width;
        grid.fa_vr_screen[1] = height;
        grid.fa_vr_screen[2] = bottomUp ? 1.0f : 0.0f;
        apply_uniforms(cl, UB_mesh_visbuf_fa_vr_grid, grid);
        if (declares(prog, UB_mesh_fa_mesh_fs_params))
            apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, fill_fs(ctx, mi, *d.part, pd, MeshBufferUse{}, false));
        if (declares(prog, UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
        cl.draw_indexed_indirect(visibility.args(), slot * render::kVisArgsBytes, 1);
        ++stats.drawCalls;
    }
}

void Renderer::Impl::main_pass(DrawContext& ctx, const PassContext& pc, int phase) {
    Frame& fr = ctx.fr;
    const JobPlan& plan = ctx.plan;
    const bool z01 = ctx.z01, msaa = ctx.msaa, hudAfterBloom = ctx.hudAfterBloom;
    const bool clearByQuad = ctx.clearByQuad, clearByLoad = ctx.clearByLoad, partial = ctx.partial;
    const Px& camPx = ctx.camPx;
    const Px& fullPx = ctx.fullPx;
    const SceneSettings& ss = ctx.ss;
    const Mat4& screenProj = ctx.screenProj;
    const std::size_t lineFirst = ctx.lineFirst;
    const gpu::Buffer vbuf = ctx.vbuf;
    const int litMode = ctx.litMode;
    const DrawContext::Group& gClear = ctx.gClear;
    const DrawContext::Group& gWorld = ctx.gWorld;
    const DrawContext::Group& gDebugWorld = ctx.gDebugWorld;
    const DrawContext::Group& gScreen = ctx.gScreen;
    const DrawContext::Group& gDebugScreen = ctx.gDebugScreen;
    const std::vector<MeshBatch>& opaqueBatches = ctx.opaqueBatches;
    const std::vector<MeshBatch>& blendedBatches = ctx.blendedBatches;
    const std::vector<MeshItem>& opaque = ctx.opaque;
    const std::vector<MeshItem>& blended = ctx.blended;
    const gpu::Buffer mainInst = ctx.mainInst;
    const mesh_fa_mesh_vs_params_t& vuScene = ctx.vuScene;
    const bool drawHudInPass = fr.wantScreen && !hudAfterBloom && !ctx.hudAfterPost && !ctx.hudOut;
    if (ctx.envActive && !skyEnv.baked()) {  // the bake did not complete: the meshes keep the gradient
        ctx.envActive = false;
        ctx.fuScene.fa_env_sky[3] = 0.0f;
        ctx.fuBlend.fa_env_sky[3] = 0.0f;
    }
    const bool opaqueOnly = phase == 1,
               goesOn = phase == 2;  // the two halves around the bounced light (renderer_ssgi.h)
    if (opaqueOnly) fill_ssgi_ambient(ctx);
    // Both eyes in one pass (M124): the first eye's job draws the two side by side into stereoWide, the second takes its half.
    const bool shared = plan.eye >= 0 && one_pass_frame();
    if (shared && plan.eye == 1) {
        split_eye(1);
        if (see_through()) see_through_cover(1);
        return;
    }
    // An eye that sees the real world through (renderer_see_through.h).
    const bool seeEye = plan.eye >= 0 && see_through();
    const bool seeBehind = seeEye && stereoView->seeThrough.background;
    if (seeBehind) see_through_unpack();
    const int eyeW = gameTarget.w, eyeH = gameTarget.h;
    const Px halfPx[2] = {Px{0, 0, eyeW, eyeH}, Px{eyeW, 0, eyeW, eyeH}};
    const Px widePx{0, 0, 2 * eyeW, eyeH};
    // Draws `f(eye)` once over each half, with the half's viewport and scissor (the 2D items, the sky, the debug lines).
    const auto per_eye = [&](auto&& f) {
        for (int e = 0; e < 2; ++e) {
            apply_view(gpu.commands(), halfPx[e]);
            ctx.targetX = float(halfPx[e].x);
            f(stereoFrame->eyes[std::size_t(e)], halfPx[e]);
        }
        ctx.targetX = 0.0f;
    };
    if (ctx.doMainPass) {
        // The prepass image (M73.2c): bound at the screen slot of the opaque meshes (bind_textures) while a light has a contact shadow, and
        // read by the effects after them (below).
        const Target* preT = ctx.postPlan.prepass.target(pc);
        ctx.screenView = preT ? preT->texView : gpu::View{};
        // The ray traced shadow image has the prepass's depth in r and its mesh flag in a: it stands in for the prepass at the screen slot
        // (the contact shadows read the same two), and holds the sun's visibility in g.
        ctx.rtShadow.settle();
        if (ctx.rtShadow.img && ctx.rtShadow.img->ran && ctx.rtShadow.img->texture.id)
            ctx.screenView = ctx.rtShadow.img->texture;
        ctx.tint.view = gpu::View{};
        if (ctx.tint.res.valid())
            if (const Target* tt = transient_targets().get(pc.handle(ctx.tint.res)))
                ctx.screenView = ctx.tint.view = tt->texView;
        // The per-pixel GI image (M79-P4b-1), only when its kernel ran this frame (it had a TLAS): the denoised transient, else the kernel's own image.
        ctx.giPixel.view = gpu::View{};
        if (ctx.giPixel.on && ctx.giPixel.img && ctx.giPixel.img->ran) {
            if (ctx.giPixel.denoised) {
                if (const Target* gt = transient_targets().get(pc.handle(ctx.giPixel.res)))
                    ctx.giPixel.view = gt->texView;
            } else if (gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba32F).filter) {
                // The kernel's own image is RGBA32F and the lit shader reads it through the lightmap slot's filtering sampler (a texel fetch, but a
                // 32-bit float image bound to a filtering sampler is invalid on a device that cannot filter it: Vulkan validation, WebGPU, GLES): so
                // without the denoiser's RGBA16F image such a device keeps the probes and the ambient light.
                ctx.giPixel.view = ctx.giPixel.img->texture;
            }
        }
        if (ctx.giPixel.view.id) rtGiPixelFrame.bound = true;
        // The water's traced mirror (M109-W2e), only when its kernel ran this frame (it had a TLAS): the water's blended draws read it through
        // a texel fetch with the nearest sampler (an RGBA32F image needs no filtering), and fa_w12.y says it is there.
        ctx.waterRt.view = gpu::View{};
        if (ctx.waterRt.img && ctx.waterRt.img->ran && ctx.waterRt.img->texture.id)
            ctx.waterRt.view = ctx.waterRt.img->texture;
        for (WaterDraw& d : ctx.waterDraws) d.params[kWaterRowReflect][1] = ctx.waterRt.view.id ? 1.0f : 0.0f;
        PassDesc mp = shared ? pass_into(stereoWide, "eyes")
                             : pass_into(gameTarget, plan.view      ? "view"
                                                     : opaqueOnly   ? "game-opaque"
                                                     : fr.wantWorld ? "game"
                                                                    : "game-hud");
        mp.colorLoad = clearByLoad ? gpu::LoadAction::Clear : gpu::LoadAction::Load;
        const Color clearScene = to_scene(fr.cam.clearColor, fr.linear);
        mp.clearColor = {clearScene.r, clearScene.g, clearScene.b, clearScene.a};
        if (seeEye)  // behind the scene: nothing, or the camera's colour that covers all of the real world
            mp.clearColor = seeBehind ? gpu::Color{0.0f, 0.0f, 0.0f, 0.0f}
                                      : gpu::Color{clearScene.r, clearScene.g, clearScene.b, 1.0f};
        // The debug view of the prepass draws over the multisampled image next, so it must be kept.
        // (the wide image of both eyes is read through its resolve: its samples are not kept)
        mp.colorStore = (msaa && (shared || ((plan.last || plan.view) && !hudAfterBloom && !ctx.debugPrepass)))
                            ? gpu::StoreAction::DontCare
                            : gpu::StoreAction::Store;
        const gpu::StoreAction finalStore = mp.colorStore;
        // A transmissive draw splits the pass after the opaque phase (below): the first half keeps the picture, the depth and the stencil for the
        // second.
        // The same for a world group that reads the picture drawn so far (Water2D, fa_scene_color; planned just below).
        ctx.sceneCopy = {};
        ctx.sceneCopy.finalStore = finalStore;
        ctx.sceneCopy.format = mp.format;
        if (fr.wantWorld && count_scene_readers(gWorld.batches) > 0 && waterFx.ready(gpu)) {
            const int runs = plan_scene_copies(gWorld.batches, ctx.sceneCopy.copyAt);
            if (runs > kMaxSceneCopies && !sceneCapWarned) {
                sceneCapWarned = true;
                FA_WARN("render",
                        "A camera has {} separate runs of 2D draws that read the picture drawn so far (Water2D, "
                        "DistortionZone2D, sprite "
                        "materials that call fa_scene_color()): the picture is copied for the first {} only and the "
                        "later runs read the "
                        "last copy, so they do not see what is drawn between. Hint: give those items neighbouring "
                        "layers so that they "
                        "share a copy, or use fewer of them.",
                        runs, kMaxSceneCopies);
            }
        }
        const bool sceneSplits = !ctx.sceneCopy.copyAt.empty();
        if (ctx.xmit.want || sceneSplits) {
            mp.colorStore = gpu::StoreAction::Store;
            mp.depthStore = gpu::StoreAction::Store;
            mp.stencilStore = gpu::StoreAction::Store;
        }
        mp.depthLoad = gpu::LoadAction::Clear;
        mp.clearDepth = 1.0f;
        mp.stencilLoad = gpu::LoadAction::Clear;
        if (opaqueOnly) {  // the second half goes on from this one
            mp.colorStore = gpu::StoreAction::Store;
            mp.depthStore = gpu::StoreAction::Store;
            mp.stencilStore = gpu::StoreAction::Store;
        } else if (goesOn) {
            mp.colorLoad = gpu::LoadAction::Load;
            mp.depthLoad = gpu::LoadAction::Load;
            mp.stencilLoad = gpu::LoadAction::Load;
        }
        gpu::CommandList& cl = gpu.commands();
        ctx.shadingRate = foveation_view(cl, plan.eye, shared, shared ? stereoWide.w : gameTarget.w,
                                         shared ? stereoWide.h : gameTarget.h);
        mp.shadingRate = ctx.shadingRate;
        if (ctx.shadingRate.id) stats.foveation = std::min(stereoView->foveation, 3);
        // Mesh clusters through the visibility buffer: their ids are drawn first and the pass goes on from that depth. A
        // picture over the whole of a single-sampled target of one eye at the full shading rate; any other draws them forward.
        visDraws.clear();
        if (clusterVisibility && !goesOn && mesh3d_on() && !shared && !partial && !ctx.shadingRate.id)
            draw_visibility(ctx, mp, vuScene);
        cl.begin_pass(mp);
        if (partial) apply_view(cl, camPx);

        // clear of a camera that shares the target with others
        if (clearByQuad && !goesOn)
            draw_group(ctx, gClear.batches, Mat4::ortho(0, 1, 1, 0, -1.0f, 1.0f, z01), false, camPx);

        // sky. Not for a studio camera (Camera.lighting = studio paints its clearColor). The editor's Viewport has no
        // camera of its own: it shows what the scene's cameras draw, so it draws the sky exactly when the game does.
        if (!goesOn && fr.wantWorld && fr.cam.perspective && fr.cam.clear && !fr.cam.studio && !fr.cam.noSky &&
            !seeBehind) {
            // SceneSettings.skyMaterial draws the sky through its own program (same vertex stage, same uniform blocks,
            // plus the material's block and textures); anything wrong with it keeps the gradient. The meshes'
            // reflections and ambient light follow the sky that is drawn here when it is a material (plan_env bakes
            // it), else skyColor and horizonColor.
            SkyDraw sky;
            // The lightning flash brightens the visible sky by kWeatherFlashGain (mesh_common.glsl fa_flash_gain: the meshes' ambient light and
            // reflections follow it in their shader); the gradient and a sky material do it in sky_common.glsl from fa_weather.z.
            const float flashGain = 1.0f + kWeatherFlashGain * std::clamp(fr.weather[2], 0.0f, 1.0f);
            if (lighting3d_on() && ctx.hdriMain) {
                sky.hdri = ctx.hdriMain;
                sky.hdriRotation = ctx.envRotation;
                sky.hdriGain = ctx.envGain * flashGain;
                sky.linear = fr.linear;
            } else if (lighting3d_on() && ctx.physMainOn) {
                sky.physical = true;
                sky.sunDisc = ctx.physSunOn;  // no directional light: the gradient of the air, without a disc
                sky.nightSky = true;          // the moon and the stars are the sky's own: a light is not needed
                sky.slot = 0;
                sky.phys = ctx.physMain;
                sky.phys.s.exposure *= flashGain;
            } else {
                fill_sky(*this, ctx, sky_material(ss), sky);
                if (sky.mat && sky.mat == ctx.skyPlannedMat)
                    std::copy(std::begin(ctx.skyPlanned), std::end(ctx.skyPlanned), sky.in.textures);
            }
            std::memcpy(sky.weather, fr.weather, sizeof(sky.weather));
            std::memcpy(sky.weather2, fr.weather2, sizeof(sky.weather2));
            // The sky and the panorama are drawn with the jitter of the meshes (the temporal antialiasing resolves them like everything else);
            // the environment bake and everything that asks where a pixel is in the world keep the unjittered matrices.
            if (shared) {
                per_eye([&](const CameraInfo& eye, const Px&) {
                    draw_sky(*this, sky, eye.drawInvViewProj.m, eye.position, nullptr);
                    ++stats.drawCalls;
                });
            } else {
                draw_sky(*this, sky, fr.cam.drawInvViewProj.m, fr.cam.position, nullptr);
                ++stats.drawCalls;
            }
        }

        // meshes: one instanced draw per part of every batch
        auto draw_meshes = [&](const std::vector<MeshBatch>& batches, const std::vector<MeshItem>& items,
                               bool isBlend) {
            mesh_fa_mesh_vs_params_t vu = vuScene;
            Vec3 between{};  // one pass: the position between the two eyes, for what a vertex stage asks of the camera
            if (shared) between = (stereoFrame->eyes[0].position + stereoFrame->eyes[1].position) * 0.5f;
            const bool halves = shared && eyes_by_half();
            for (const MeshBatch& batch : batches) {
                if (batch.mainCount == 0) continue;
                const MeshItem& mi = items[batch.rep];
                const MeshRenderer& mr = *mi.mr;
                vu.fa_uv_scale[0] = mr.uvScale.x;
                vu.fa_uv_scale[1] = mr.uvScale.y;
                fill_retro_vs(vu, ctx.retroAspect,
                              mesh_retro(ctx.fr, ctx.retroScene,
                                         *mi.mr));  // M80.4: the vertex snap and the affine mapping of this batch
                // A lightmapped entity: the rectangle of its page (fa_lm_so.x > 0 switches the lightmap on), its own geometry and no baked lights.
                for (int k = 0; k < 4; ++k) vu.fa_lm_so[k] = mi.lm.mesh ? mi.lm.scaleOffset[k] : 0.0f;
                const std::vector<SubMesh>& drawParts = mi.lm.mesh ? mi.lm.mesh->parts : mi.mesh->parts;
                MaterialInputs inputs{};
                if (mi.material && mi.material->ok) {
                    material_inputs(mi, mi.material, inputs);
                    if (!mi.terrain && !mi.impostor && !mi.water && !mi.shell) count_material(mi.material);
                } else if (mi.material && std::find(stats.materialFallbacks.begin(), stats.materialFallbacks.end(),
                                                    mi.material->path) == stats.materialFallbacks.end()) {
                    stats.materialFallbacks.push_back(mi.material->path);
                }
                const MeshBufferUse mbu = resolve_mesh_buffers(*assets, compute, mi);  // mesh_buffer_draw.h
                if (mbu.skip) continue;
                const render::Gpu::MirroredDraw winding(gpu, render::winds_backwards(mi, ctx.fr.cam.view));
                bool anyDrawn = false;  // a material with buffers that has no program for this mesh draws nothing
                for (const SubMesh& part : drawParts) {
                    const bool skinned = mi.anim && part.skinVb.id;
                    PartDraw pd = part_draw(ctx, mi, part);
                    // The feedback pass cannot place what GPU buffers place: it asks for no page of theirs.
                    if (!mbu.active) vt_bind(ctx, pd);
                    // Morph targets (M108.1): a part with a header in the palette image is drawn with the morph variant of the engine's
                    // program, or of its material's (the clip material for alphaMode "clip", glTF MASK; a material of the tooling, mesh
                    // buffers included). A material without the variant (mode "full", a twin without it) keeps the base shape.
                    int morphBase = part_morph_base(ctx, mi, part);
                    const MaterialProgram* matMorph = nullptr;
                    if (morphBase >= 0) {
                        if (pd.mat) matMorph = material_morph_program(*assets, pd, skinned ? kProgMeshSkin : kProgMesh);
                        if (pd.mat ? !matMorph : !gpu.morph_ready(skinned, mi.lodFade != 0.0f)) {
                            morphBase = -1;
                            if (pd.mat && !pd.clip && mi.geoAnim && !warnedMorphMaterial) {
                                warnedMorphMaterial = true;
                                FA_WARN(
                                    "render",
                                    "A GeometryCache plays from the GPU, but the program its material '{}' needs for "
                                    "that did not build, so it stays in its first frame. Hint: set its `playback` to "
                                    "\"stream\"; the log above says what the graphics driver rejected.",
                                    pd.mat->path);
                            } else if (pd.mat && !pd.clip && !warnedMorphMaterial) {
                                warnedMorphMaterial = true;
                                FA_WARN("render",
                                        "Mesh '{}' blends morph targets (MorphWeights), but the material '{}' has no "
                                        "morph target "
                                        "variant, so the part keeps its base shape in every pass. Hint: {}",
                                        mi.mr->mesh, pd.mat->path,
                                        pd.mat->full
                                            ? "a material in mode \"full\" has none; use a snippet material, or the "
                                              "mesh's own glTF "
                                              "materials"
                                            : "make the shader again (factoria call shader.compile) so it has the "
                                              "morph programs, "
                                              "or see the log lines above if the graphics driver rejected one");
                            }
                        }
                    }
                    const bool morphed = morphBase >= 0;
                    if (pd.error && mi.material && mi.material->ok &&
                        std::find(stats.materialFallbacks.begin(), stats.materialFallbacks.end(), mi.material->path) ==
                            stats.materialFallbacks.end())
                        stats.materialFallbacks.push_back(
                            mi.material->path);  // built, but this mesh lacks a declared channel
                    // A full-shader material draws the part once per pass, in order, each with its own program and
                    // state.
                    // A material with "outline" draws the part once more, after it: the inverted hull. Not in a blended draw (alphaMode
                    // "blend", transmission), where an opaque hull would show through; in a LOD cross-fade the hull is dithered with the part.
                    const bool outlined = pd.mat && pd.mat->outline && !isBlend;
                    const int passCount = pd.mat && pd.mat->full  ? int(pd.mat->passes.size())
                                          : mbu.active && !pd.mat ? 0
                                                                  : (outlined ? 2 : 1);
                    if (passCount == 0) continue;  // nothing is drawn for this part: it is not in the stats either
                    anyDrawn = true;
                    // The palette block and the fragment parameters belong to the part, not to the pass: made by the first
                    // pass that declares the block, reused by the others.
                    bool paletteMade = false, fragmentMade = false;
                    mesh_fa_skin_t palette{};
                    mesh_fa_mesh_fs_params_t fragmentParams{};
                    // One pass for both eyes: every instance is drawn twice, the eye its parity, clipped at the middle. A shader of
                    // mode "full" has a vertex stage of its own and a draw from mesh buffers takes its instances from them: those are
                    // drawn once over each half instead.
                    const bool perEye = shared && (halves || mbu.active || (pd.mat && pd.mat->full));
                    const bool doubled = shared && !perEye;
                    if (perEye && pd.mat && pd.mat->full && !warnedStereoPerEye) {
                        warnedStereoPerEye = true;
                        FA_INFO(
                            "render",
                            "The material {} draws with its own vertex stage (mode \"full\"), so one-pass stereo draws "
                            "it once for each eye.",
                            pd.mat->path);
                    }
                    render::GpuDrawSlice culled;
                    if (batch.gpu)
                        culled = renderScene.gpu_scene()->slice(*ctx.gpuJob, batch.gpu, ctx.gpuView,
                                                                std::size_t(&part - drawParts.data()));
                    // Mesh clusters: a program that pulls its vertices, with the engine's fragment stage, the clip one or
                    // the colours of the debug views. Such a part has one pass.
                    const bool colouredView = debugView == DebugView::Clusters ||
                                              debugView == DebugView::ClusterLevels ||
                                              debugView == DebugView::ClusterStreaming;
                    const render::ClusterProgram clusterKind = colouredView ? render::ClusterProgram::Debug
                                                               : pd.clip    ? render::ClusterProgram::MainClip
                                                                            : render::ClusterProgram::Main;
                    const MaterialProgram* clusterProg = nullptr;
                    if (culled.clustered && !isBlend && resolved(batch, part)) continue;  // drawn by its tiles
                    if (culled.clustered) {
                        clusterProg = gpu.cluster_program(clusterKind, culled.cluster.skinned,
                                                          &render::ClipMaterial::fragment_desc);
                        if (!clusterProg || !culled.cluster.data.id) continue;
                    }
                    // The wind of a plant with the channel (M111.2b): the part's channel goes where uv1 goes, and the level into the uniforms.
                    // The same readiness as the shadow, depth and G-buffer passes (Gpu::wind_failed: one of their wind variants did not build):
                    // then no pass moves the plant, so it never moves in the colour and holds still in the depth image or the shadow. A part
                    // drawn as clusters sways by the material's parts together.
                    int windLvl = 0;
                    if (culled.clustered)
                        vu.fa_wind_a[3] = cluster_wind_level(gpu, quality.vegetationQuality, mi, part,
                                                             pd.mat && !(pd.clip && batch.sways));
                    else {
                        windLvl = mbu.active ? 0 : part_wind(pd, mi, part, batch.sways, skinned, morphed);
                        vu.fa_wind_a[3] = float(windLvl);
                    }
                    for (int pass = 0; pass < passCount; ++pass) {
                        const bool hull = outlined && pass == 1;
                        const MaterialProgram* prog =
                            clusterProg ? clusterProg
                            : matMorph  ? matMorph
                            : pd.mat    ? &pd.mat->programs[pass_program_slot(hull ? 0 : pass, skinned)]
                                        : nullptr;
                        vu.fa_wind_b[2] = hull ? 1.0f : 0.0f;  // the vertex stage pushes this draw out (FA_OUTLINE)
                        if (clusterProg)
                            cl.set_pipeline(gpu.cluster_pipeline(gpu.scene_target_format(), clusterKind,
                                                                 culled.cluster.skinned,
                                                                 part.doubleSided || (pd.mat && pd.mat->doubleSided),
                                                                 pd.clip && gpu.scene_a2c(isBlend)));
                        else if (pd.mat && pd.mat->full)
                            cl.set_pipeline(gpu.full_pipeline(pd.mat->passes[pass], skin_kind(part, skinned),
                                                              prog->shader, pd.mat->extras()));
                        else
                            // The hull culls the near side (`winding` turns it over for a mirrored model).
                            cl.set_pipeline(gpu.mesh_pipeline(
                                isBlend, !hull && (part.doubleSided || (pd.mat && pd.mat->doubleSided)),
                                skin_kind(part, skinned), prog ? prog->shader : gpu::Shader{},
                                pd.mat ? pd.mat->extras() : MeshExtras{},
                                isBlend && (mi.canvas || mesh_is_transmissive(mr, *mi.mesh, mi.material)),
                                mi.lodFade != 0.0f,
                                // the engine's program of a fading draw: the one with the dither; a clip part: alpha to coverage on a
                                // multisampled target
                                pd.clip && gpu.scene_a2c(isBlend), morphed, hull));
                        gpu::Bindings b;
                        b.vertexBuffers[0] = part.vb;
                        b.vertexBufferOffsets[0] = part.vertex_offset();
                        b.vertexBuffers[1] = batch.gpu ? culled.rows : doubled ? ctx.stereoInst : mainInst;
                        b.vertexBufferOffsets[1] = batch.gpu
                                                       ? int(culled.rowOffset)
                                                       : int(batch.mainFirst * kMeshInstanceBytes) * (doubled ? 2 : 1);
                        if (skinned) b.vertexBuffers[2] = part.skinVb;
                        if (pd.mat) {
                            bind_extras(b, *pd.mat, part, doubled ? ctx.stereoExtra : ctx.mainExtra,
                                        batch.mainExtra * (doubled ? 2 : 1));
                            if (windLvl > 0) bind_wind_stream(b, part);  // the leaf cards' wind program
                        } else if (!skinned) {                           // the engine's program always reads uv1
                            if (windLvl > 0) {
                                bind_wind_stream(b, part);
                            } else if (part.uv1Vb.id && mi.lm.mesh) {  // the lightmap UV
                                b.vertexBuffers[kUv1Buffer] = part.uv1Vb;
                                b.vertexBufferOffsets[kUv1Buffer] = part.uv1At;
                            } else {
                                b.vertexBuffers[kUv1Buffer] = assets->zero_uv1(std::size_t(part.vertexCount));
                            }
                        }
                        b.indexBuffer = part.ib;
                        b.indexBufferOffset = batch.gpu ? 0 : part.ibOffset;
                        bind_textures(ctx, b, pd, prog, inputs, false, !isBlend);
                        if (skinned || morphed) bind_skin_palette(ctx, gpu, b, prog, mi);
                        if (morphed) b.views[kMorphView] = part.morphView;
                        if (mbu.active && prog) bind_mesh_buffers(b, mbu, *prog);
                        if (clusterProg) render::bind_cluster(gpu, b, culled.cluster, false);
                        cl.set_bindings(b);
                        if (clusterProg)
                            render::apply_cluster(cl, culled.cluster,
                                                  debugView == DebugView::Clusters           ? 1
                                                  : debugView == DebugView::ClusterLevels    ? 2
                                                  : debugView == DebugView::ClusterStreaming ? 3
                                                                                             : 0);
                        if (mbu.active && prog) apply_mesh_base_model(cl, *prog, mi.model);
                        if ((skinned || morphed) && declares(prog, UB_mesh_fa_skin)) {
                            if (!paletteMade) {
                                palette =
                                    pack_skin_morph(ctx, skinned ? mi.anim : nullptr, part, morphed ? morphBase : -1);
                                paletteMade = true;
                            }
                            apply_uniforms(cl, UB_mesh_fa_skin, palette);
                        }
                        const bool wantsFragment = declares(prog, UB_mesh_fa_mesh_fs_params);
                        if (wantsFragment && !fragmentMade) {
                            fragmentParams = fill_fs(ctx, mi, part, pd, mbu, isBlend);
                            // The clip programs read it: the pipeline has alpha to coverage on (mesh_pipeline), they write the coverage.
                            if (pd.clip && gpu.scene_a2c(isBlend)) fragmentParams.fa_layers_c[3] = 1.0f;
                            fragmentMade = true;
                        }
                        if (declares(prog, UB_mesh_fa_shadows)) apply_uniforms(cl, UB_mesh_fa_shadows, ctx.shadowU);
                        // A cluster program has no material's blocks: the slot of one is fa_mc_draw.
                        if (prog && !clusterProg) apply_material_params(cl, *prog, inputs);
                        const int count = mbu.active ? mbu.instances : int(batch.mainCount);
                        // Draws with the eye's camera (-1 the job's own, 2 both in one draw), the vertex and fragment blocks made
                        // for it.
                        const auto draw = [&](int eye, int instances) {
                            // A full shader declares only the blocks it reads (the compiler drops an unused one).
                            if (declares(prog, UB_mesh_fa_mesh_vs_params)) {
                                mesh_fa_mesh_vs_params_t eyed = vu;
                                if (eye >= 0) {
                                    const CameraInfo& c = stereoFrame->eyes[std::size_t(eye == 1 ? 1 : 0)];
                                    const Vec3 at = eye == 2 ? between : c.position;
                                    copy_mat(eyed.fa_view_proj, c.drawViewProj);
                                    copy_mat(eyed.fa_view_proj_r, stereoFrame->eyes[1].drawViewProj);
                                    eyed.fa_time[1] = at.x;
                                    eyed.fa_time[2] = at.y;
                                    eyed.fa_time[3] = at.z;
                                    eyed.fa_stereo[0] = eye == 2 ? 1.0f : 0.0f;
                                }
                                apply_uniforms(cl, UB_mesh_fa_mesh_vs_params, eyed);
                            }
                            if (wantsFragment) {
                                mesh_fa_mesh_fs_params_t seen = fragmentParams;
                                if (eye >= 0) {
                                    const Vec3 left = stereoFrame->eyes[std::size_t(eye == 1 ? 1 : 0)].position;
                                    const Vec3 right = stereoFrame->eyes[std::size_t(eye == 0 ? 0 : 1)].position;
                                    seen.fa_camera_pos[0] = left.x;
                                    seen.fa_camera_pos[1] = left.y;
                                    seen.fa_camera_pos[2] = left.z;
                                    seen.fa_camera_pos_r[0] = right.x;
                                    seen.fa_camera_pos_r[1] = right.y;
                                    seen.fa_camera_pos_r[2] = right.z;
                                    // where the right eye's half starts: 0 with only the left eye's half drawn
                                    seen.fa_stereo_px[0] = eye == 0 ? 0.0f : float(eyeW);
                                }
                                apply_uniforms(cl, UB_mesh_fa_mesh_fs_params, seen);
                            }
                            if (batch.gpu)
                                draw_culled(cl, culled);
                            else
                                cl.draw(0, part.indexCount, instances);
                            ++stats.drawCalls;
                            if (mi.crowd) ++stats.crowdDrawCalls;  // the batch's first item is an agent of a Crowd
                            // Per pass drawn, like drawCalls: a part a full shader draws in 3 passes is 3 times its
                            // triangles. Those of a GPU bucket are counted by the GPU (cull_and_batch).
                            if (!batch.gpu) stats.triangles += part.indexCount / 3 * instances;
                        };
                        if (perEye) {
                            for (int e = 0; e < 2; ++e) {
                                apply_view(cl, halfPx[e]);
                                draw(e, count);
                            }
                            apply_view(cl, widePx);
                        } else {
                            draw(doubled ? 2 : -1, doubled ? count * 2 : count);
                        }
                    }
                }
                if (mi.impostor) {  // its cards are not meshes: renderStats.impostors counts them
                    stats.impostors += int(batch.mainCount);
                    ++stats.meshBatches;
                } else if (mi.terrain) {  // its nodes are tiles, not meshes
                    stats.terrainTiles += int(batch.mainCount);
                    stats.terrainTriangles += kTerrainTrianglesPerNode * int(batch.mainCount);
                    ++stats.meshBatches;
                } else if (mi.foliage && !batch.gpu) {  // its instances are not meshes of the scene
                    stats.foliageInstances += int(batch.mainCount);
                    ++stats.meshBatches;
                } else if (mi.shell) {  // its layers are not meshes of the scene either (renderer_shells.h)
                    ++stats.meshBatches;
                } else if (batch.gpu) {  // its meshes are counted by the GPU (cull_and_batch)
                    ++stats.meshBatches;
                } else if (anyDrawn || !mbu.active) {
                    stats.meshes += int(batch.mainCount);
                    ++stats.meshBatches;
                }
            }
        };
        if (shared) apply_view(cl, widePx);
        if (!visDraws.empty()) resolve_visibility(ctx, vuScene);  // first: other meshes draw over by depth
        if (!goesOn && mesh3d_on()) draw_meshes(opaqueBatches, opaque, false);
        if (opaqueOnly) {
            cl.end_pass();
            return;
        }

        // The effects that work on the opaque picture (the sky and the opaque meshes) and nothing else: the ambient occlusion and the
        // camera's fog, as full-screen draws over the camera's rectangle, reading the prepass. What is drawn after them (blended meshes,
        // sprites, particles, 3D text, the HUD) is not darkened, and fogs itself by its own distance (mesh_common.glsl, quad.glsl).
        bool fogDrawn = false;
        // The path tracer's picture over the opaque one (premultiplied: where its primary rays missed or the raster has something nearer, the
        // raster stays). It has its own occlusion, so the ambient occlusion below is not applied over it; the fog is.
        // These cover what is already drawn, edges of meshes included: in a pass drawn at a shading rate (foveation) they
        // are shaded at every pixel, or blocks of them would leave stair-stepped halos round silhouettes.
        const bool rated = ctx.shadingRate.id != 0;
        if (rated) cl.set_full_rate(true);
        bool pathTraceDrawn = false;
        const gpu::Pipeline keepOver = ctx.pathTrace.img && ctx.pathTrace.img->ran && ctx.pathTrace.img->texture.id
                                           ? gpu.blit_keep_over_pipeline(mp.format)
                                           : gpu::Pipeline{};
        if (keepOver.id) {
            if (partial) apply_view(cl, camPx);
            cl.set_pipeline(keepOver);
            gpu::Bindings b;
            b.vertexBuffers[0] = gpu.fullscreen_triangle();
            b.views[VIEW_blit_tex] = ctx.pathTrace.img->texture;
            b.samplers[SMP_blit_smp] = gpu.sampler(SamplerKind::Nearest);
            cl.set_bindings(b);
            blit_blit_vs_params_t vu{};
            apply_uniforms(cl, UB_blit_blit_vs_params, vu);
            blit_blit_fs_params_t fu{};  // encode 0: the image holds the scene's own values
            apply_uniforms(cl, UB_blit_blit_fs_params, fu);
            cl.draw(0, 3, 1);
            ++stats.drawCalls;
            pathTraceDrawn = true;
        }
        if (preT && preT->texView.id) {
            if (partial) apply_view(cl, camPx);
            // The bounced light first: the ambient occlusion and the fog then darken and cover it with everything else.
            if (ctx.ssgiApply.valid && !pathTraceDrawn) {
                if (const Target* delta = transient_targets().get(pc.handle(ctx.ssgiApply.delta)))
                    ssgi.draw_apply(cl, gpu, ctx.ssgiApply, delta->texView, gpu.is_gl() ? 1.0f : 0.0f, mp.format,
                                    &stats.drawCalls);
            }
            if (ctx.softApply.valid && ctx.softDebug == 0 && !pathTraceDrawn)
                softRays.draw_apply(cl, gpu, ctx.softApply, pc, transient_targets(), mp.format, &stats.drawCalls);
            if (postfx3d_on() && ctx.ssaoApply.valid && !pathTraceDrawn &&
                (!ctx.rtAo.on || (ctx.rtAo.img && ctx.rtAo.img->ran))) {
                // The ray traced occlusion is applied only when its kernel ran this frame (it has a TLAS); the SSAO's image is a transient.
                const Target* aoT =
                    ctx.ssaoApply.aoView.id ? nullptr : transient_targets().get(pc.handle(ctx.ssaoApply.ao));
                const gpu::View aoView =
                    ctx.ssaoApply.aoView.id ? ctx.ssaoApply.aoView : (aoT ? aoT->texView : gpu::View{});
                if (aoView.id) {
                    Ssao::draw_apply(cl, gpu, ctx.ssaoApply, aoView, preT->texView, mp.format);
                    ++stats.drawCalls;
                }
            }
            if (ctx.postPlan.fogFx.fog && fogFx.draw_fog(gpu, ctx.postPlan.fogFx, preT->texView, mp.format)) {
                ++stats.drawCalls;
                fogDrawn = true;
            }
        }
        // A debug view of the software rays takes the place of the opaque picture.
        if (ctx.softApply.valid && ctx.softDebug > 0)
            softRays.draw_apply(cl, gpu, ctx.softApply, pc, transient_targets(), mp.format, &stats.drawCalls);
        if (rated) cl.set_full_rate(false);
        // Planned with its prepass, but the prepass image or the draw failed: the scene's own fog was already switched off for this
        // camera, so the opaque meshes show none. Said once (a frame later the plan is made again and may succeed).
        if (ctx.postPlan.fogFx.fog && !fogDrawn && !fogMissingWarned) {
            fogMissingWarned = true;
            FA_ERROR("render",
                     "The camera's fog could not be drawn this frame (its depth image is missing): the opaque meshes "
                     "show no fog. "
                     "Hint: turn PostProcess.fogEnabled off, or lower the render scale if the GPU is out of memory.");
        }

        // Seeing through: the opaque picture covers the real world whatever alpha its materials left, and the
        // RealSurfaces open it up again, before anything blended is drawn over them.
        if (seeEye) {
            if (partial) apply_view(cl, camPx);
            seeThroughFx.cover(gpu, mp.format);
            ++stats.drawCalls;
            SeeThroughShadows sun{&ctx.shadowU, sizeof(ctx.shadowU)};
            sun.atlas = ctx.doShadows && ctx.shadowTgt.color.id ? ctx.shadowTgt.texView : ctx.white->view;
            sun.toSun = -ctx.lightDirForShadow;
            sun.sun = ctx.shadowLight >= 0;
            const auto surfaces = [&](const CameraInfo& eye) {
                see_through_surfaces(ctx.world, ctx.opaque, sun, mp.format, eye);
                see_through_surfaces(ctx.world, ctx.blended, sun, mp.format, eye);
            };
            if (shared) {
                for (int e = 0; e < 2; ++e) {
                    apply_view(cl, halfPx[e]);
                    surfaces(stereoFrame->eyes[std::size_t(e)]);
                    if (seeBehind) see_through_depth(mp.format, e, stereoFrame->eyes[std::size_t(e)]);
                }
                apply_view(cl, widePx);
            } else {
                surfaces(fr.cam);
                if (seeBehind) see_through_depth(mp.format, plan.eye, fr.cam);
            }
        }

        // Transmission (renderer_xmit.h): the opaque picture is finished here. The pass ends (the multisampled picture is resolved), the picture is
        // copied into the refraction atlas, and the pass goes on from what it stored (colour, depth, stencil LOAD): the blended meshes, which see
        // the atlas at view 28, then everything drawn after them. A copy that cannot be made leaves ctx.xmit.on off: the plain blend.
        // What the water does to what is under it (depth colour, absorption, refraction, shore foam, caustics): the Water surfaces
        // (MeshItem::water, renderer_water.h) are blended items drawn after this point, so the opaque picture and its depth are finished here.
        // They read the picture from the atlas below (plan_transmission asks for it when plan_water3d set ctx.water3d.copy) and the depth prepass at the
        // material view (bind_textures). The underwater view is no part of this pass: it is a post pass over the finished picture (Underwater::add_passes).
        XmitImages xmitImages;
        if (mesh3d_on() && ctx.xmit.want) {
            cl.end_pass();
            const int row = gpu.is_gl() ? gameTarget.h - camPx.y - camPx.h : camPx.y;  // image rows (xmit.h)
            // The ray traced translucency's image, when the kernel ran this frame (a device or a scene without a TLAS leaves `ran` false). Not
            // for an eye that sees the real world: it has no coverage, so those eyes refract on screen.
            gpu::View traced{};
            ctx.xmit.coverage = seeEye;
            if (!seeEye && ctx.rtTranslucency.img && ctx.rtTranslucency.img->ran && ctx.rtTranslucency.img->texture.id)
                traced = ctx.rtTranslucency.img->texture;
            if (xmit.build(transient_targets(), gpu, gameTarget, camPx.x, row, camPx.w, camPx.h, xmitImages, traced,
                           ctx.xmit.maxLevels)) {
                ctx.xmit.on = true;
                ctx.xmit.traced = xmitImages.traced;
                ctx.xmit.levels = xmitImages.levels;
                ctx.xmit.atlasView = xmitImages.atlasView;
                ++stats.transmissionCopies;
            } else {
                ++stats.transmissionPlain;
            }
            PassDesc cp = pass_into(gameTarget, plan.view ? "view-glass" : fr.wantWorld ? "game-glass" : "game-hud");
            cp.colorLoad = gpu::LoadAction::Load;
            cp.colorStore = sceneSplits ? gpu::StoreAction::Store : finalStore;
            cp.depthLoad = gpu::LoadAction::Load;
            cp.stencilLoad = gpu::LoadAction::Load;
            if (sceneSplits) {
                cp.depthStore = gpu::StoreAction::Store;
                cp.stencilStore = gpu::StoreAction::Store;
            }
            cp.shadingRate = ctx.shadingRate;
            cl.begin_pass(cp);
            if (partial) apply_view(cl, camPx);
        }

        if (mesh3d_on()) draw_meshes(blendedBatches, blended, true);

        // quad groups: the world's, the debug items and the HUD of a camera (drawn once over each half in one pass)
        const auto draw_quads = [&](const CameraInfo& cam, const Px& px) {
            ctx.sceneCopy.live = sceneSplits;
            draw_group(ctx, gWorld.batches, cam.drawViewProj, cam.perspective, px, litMode, nullptr,
                       ctx.postPlan.fogFx.fog ? &ctx.postPlan.fogFx : nullptr);
            ctx.sceneCopy.live = false;
            draw_group(ctx, gDebugWorld.batches, cam.drawViewProj, false, px);
            if (!fr.debugLines.empty()) {
                cl.set_pipeline(gpu.quad_pipeline(false, true));
                quad_vs_params_t u{};
                copy_mat(u.view_proj, cam.drawViewProj);
                u.cspace[0] = fr.linear ? 1.0f : 0.0f;
                apply_uniforms(cl, UB_quad_vs_params, u);
                quad_quad_fs_params_t unlit{};
                apply_uniforms(cl, UB_quad_quad_fs_params, unlit);
                gpu::Bindings b;
                const gpu::View white = assets->white()->view;
                b.vertexBuffers[0] = vbuf;
                b.vertexBufferOffsets[0] = int(lineFirst * sizeof(Vertex2D));
                b.views[VIEW_quad_tex] = white;
                b.views[VIEW_quad_normal_tex] = white;
                b.views[VIEW_quad_light_tex] = white;
                b.views[VIEW_quad_shadow_tex] = white;
                b.views[VIEW_quad_fx_emissive_tex] =
                    white;  // the quad program declares them all: every view needs a handle
                b.views[VIEW_quad_fx_cookie_tex] = white;
                b.views[VIEW_quad_fx_gi_tex] = white;
                b.views[VIEW_quad_fa_fx_tex] = white;
                b.samplers[SMP_quad_fa_fx_smp] = gpu.sampler(SamplerKind::Nearest);
                b.samplers[SMP_quad_smp] = gpu.sampler(SamplerKind::Nearest);
                b.samplers[SMP_quad_light_smp] = gpu.sampler(SamplerKind::LinearClamp);
                b.samplers[SMP_quad_shadow_smp] = gpu.sampler(SamplerKind::Nearest);
                cl.set_bindings(b);
                cl.draw(0, int(fr.debugLines.size()), 1);
                ++stats.drawCalls;
            }
            if (drawHudInPass) {
                draw_group(ctx, gScreen.batches, screenProj, false, shared ? px : fullPx, 0);
                draw_group(ctx, gDebugScreen.batches, screenProj, false, shared ? px : fullPx, 0);
            }
        };
        if (shared)
            per_eye(draw_quads);
        else
            draw_quads(fr.cam, camPx);

        cl.end_pass();
        if (xmitImages.atlas) xmit.finish(transient_targets(), xmitImages);
        if (ctx.sceneCopy.handle) transient_targets().pool.release(ctx.sceneCopy.handle);
        ctx.sceneCopy.handle = 0;
        ctx.sceneCopy.view = {};
        if (shared) split_eye(0);
        if (seeEye) see_through_cover(plan.eye);
    }  // doMainPass
}

// ---- HUD pass: screen-space groups over the finished frame ----
// PostProcess.bloomScreenSpace = false draws them over the glowing game target ("hud-over-bloom"); a final pass that converts the picture
// (exposure, tonemap, linear colour) draws them over its result in hudTarget, in display space ("hud-over-post"). Either way they are
// never glowed, tonemapped or exposed.
// Reads: ctx.gScreen, ctx.gDebugScreen, ctx.screenProj, ctx.vbuf, ctx.msaa, `into` (LOAD). Writes: `into`; stats.drawCalls. Declared by
// build_graph when there is something to draw.
void Renderer::Impl::hud_pass(DrawContext& ctx, const Target& into, const char* label) {
    const bool msaa = into.samples > 1;
    // At the output size (the upscale stage, M76-P3a) the items are clipped and rasterized at scale 1 over a picture of the design size.
    const bool atOutput = ctx.hudOut;
    struct SizeScope {
        Impl& im;
        int w, h;
        float scale;
        ~SizeScope() {
            im.physW = w;
            im.physH = h;
            im.renderScale = scale;
        }
    } sizes{*this, physW, physH, renderScale};
    if (atOutput) {
        physW = into.w;
        physH = into.h;
        renderScale = 1.0f;
    }
    const Px fullPx = atOutput ? Px{0, 0, into.w, into.h} : ctx.fullPx;
    const Mat4& screenProj = ctx.screenProj;
    const DrawContext::Group& gScreen = ctx.gScreen;
    const DrawContext::Group& gDebugScreen = ctx.gDebugScreen;
    // The items go over the final picture, which holds display (sRGB) values: they are drawn as in a gamma scene, whatever the colour space.
    const bool saveLinear = ctx.fr.linear;
    const bool saveOver = ctx.fr.displayOverLinear;
    if (ctx.hudAfterPost || ctx.hudDisplay) {
        ctx.fr.displayOverLinear = saveLinear;
        ctx.fr.linear = false;
    }
    PassDesc hp = pass_into(into, label);
    hp.colorLoad = gpu::LoadAction::Load;  // keep the world and its glow
    hp.colorStore = msaa ? gpu::StoreAction::DontCare : gpu::StoreAction::Store;
    hp.depthLoad = gpu::LoadAction::Clear;
    hp.clearDepth = 1.0f;
    hp.stencilLoad = gpu::LoadAction::Clear;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(hp);
    const TargetFormat* format =
        atOutput ? &into.format : nullptr;  // the output image is not multisampled: its own pipelines
    draw_group(ctx, gScreen.batches, screenProj, false, fullPx, 0, format);
    draw_group(ctx, gDebugScreen.batches, screenProj, false, fullPx, 0, format);
    cl.end_pass();
    ctx.fr.linear = saveLinear;
    ctx.fr.displayOverLinear = saveOver;
}

Renderer::Impl::HudFacts Renderer::Impl::hud_facts(const DrawContext& ctx) const {
    HudFacts out;
    out.width = std::max(1, ctx.env.targetW);
    out.height = std::max(1, ctx.env.targetH);
    for (const std::vector<QuadBatch>* list : {&ctx.gScreen.batches, &ctx.gDebugScreen.batches}) {
        for (const QuadBatch& b : *list) {
            out.any = true;
            if (b.blend == BlendMode::Multiply)
                out.readsBehind =
                    "a screen-space item multiplies what is behind it (blend multiply): a layer has nothing behind it";
            else if (b.effect != 0)
                out.readsBehind = "a screen-space item is a 2D effect, which reads what is behind it";
        }
    }
    return out;
}

void Renderer::Impl::hud_picture(DrawContext& ctx, const Target& into) {
    hud_into(ctx, into, nullptr, "ui-panel-layer", true);
}

void Renderer::Impl::hud_into(DrawContext& ctx, const Target& into, const Mat4* panel, const char* label, bool clear) {
    const JobEnv saved = job_env();
    set_job_env(ctx.env);
    const bool linear = ctx.fr.linear, over = ctx.fr.displayOverLinear;
    // A clip rectangle (a ScrollList) is in the pixels the items were laid out in: those of a WorldCanvas's own image, or
    // the design size for the window's picture of a headset and for its panel layer. `into` may be larger or smaller than that.
    const int savedW = physW, savedH = physH;
    const float savedScale = renderScale;
    if (!panel) {
        physW = into.w;
        physH = into.h;
        renderScale = float(into.w) / float(std::max(1, targetW));
    }
    ctx.fr.displayOverLinear = linear;  // `into` holds display values, as in hud_pass after a final pass
    ctx.fr.linear = false;
    PassDesc p = pass_into(into, label);
    p.colorLoad = clear ? gpu::LoadAction::Clear : gpu::LoadAction::Load;
    p.clearColor = gpu::Color{0, 0, 0, 0};
    p.colorStore = gpu::StoreAction::Store;
    p.depthLoad = gpu::LoadAction::Clear;
    p.clearDepth = 1.0f;
    p.stencilLoad = gpu::LoadAction::Clear;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(p);
    const Px all{0, 0, into.w, into.h};
    const Mat4 vp = panel ? *panel * Mat4::scale(Vec3{1, 1, 0}) * ctx.screenProj : ctx.screenProj;
    ctx.noClip = panel != nullptr;
    draw_group(ctx, ctx.gScreen.batches, vp, false, all, 0, &into.format);
    draw_group(ctx, ctx.gDebugScreen.batches, vp, false, all, 0, &into.format);
    ctx.noClip = false;
    cl.end_pass();
    ctx.fr.linear = linear;
    ctx.fr.displayOverLinear = over;
    physW = savedW;
    physH = savedH;
    renderScale = savedScale;
    set_job_env(saved);
}

// Declares the passes of the job in `graph` (the frame's), named "<job>/<pass>", in the order they always ran: the light buffer,
// the shadow map, the main pass, and in the last job of the frame the post-processing stack of the frame (the postCams' plans, postprocess.h): bloom (its
// stages), the HUD over the bloom (PostProcess.bloomScreenSpace false), the automatic exposure of each camera, the final pass `post` of each camera over its rectangle (exposure, tonemap, the
// output encode), the HUD over it (`hud-over-post`) and the colour filter. A frame without a stack declares none of them. The targets
// that outlive the frame (the game target or the view's image, the light buffer, the shadow map, the final images: present() and
// capture() sample them after the graph ran) are imported; the bloom levels and the exposure measure are transients of the pool. The game target, the light buffer and the shadow map
// are one resource each for the whole frame (the jobs that use them are declared in the order they run, so each one sees what
// the one before wrote); a view job's image is its own resource, which the jobs that show it read (`plan.shows`).
// Every callback puts the job's JobEnv in place while it runs (a view job draws with the view's size and images).
// Reads: what the phases decided (litMode, doShadows, doMainPass, clearByLoad, hudAfterBloom, the screen groups), plan,
// post, the game, light, shadow and filter targets, jobImages. Writes: graph, filterActive (false for the frame; the filter
// pass sets it), the shared resources.
void Renderer::Impl::build_graph(DrawContext& ctx) {
    Frame& fr = ctx.fr;
    const JobPlan& plan = ctx.plan;
    // `fn` keeps its own type instead of becoming a std::function first: the pass's callback wraps it once, not twice.
    auto add_job = [&](const std::string& jobName, const std::string& name, std::vector<ResourceId> reads,
                       std::vector<ResourceId> writes, auto&& fn, bool sideEffect = false) {
        GraphPass p;
        p.name = jobName + "/" + name;
        p.sideEffect = sideEffect;
        p.reads = std::move(reads);
        p.writes = std::move(writes);
        p.execute = [this, &ctx, body = std::forward<decltype(fn)>(fn)](const PassContext& c) {
            EnvScope env(*this, ctx.env);
            body(c);
        };
        graph.add_pass(std::move(p));
    };
    auto add = [&](const std::string& name, std::vector<ResourceId> reads, std::vector<ResourceId> writes, auto&& fn,
                   bool sideEffect = false) {
        add_job(plan.name, name, std::move(reads), std::move(writes), std::forward<decltype(fn)>(fn), sideEffect);
    };
    // The ray tracing scene's acceleration structures (rt_scene.h): built before any pass of the job, so what a later package's effect reads
    // (the TLAS, the record buffer) is there. A side effect: nothing in this graph reads what it makes yet.
    if (raytracing_on() && ctx.rtCollected)
        add(
            "rt-accel", {}, {},
            [this](const PassContext& c) {
                if (gpu::CommandList* list = c.commands()) {
                    rtScene.record(*list);
                    gpu.begin_transient_writes();  // before the first write of the frame (render_internal.h)
                    lightGrid.record(gpu.device(), *list, gpu.frame());
                }
            },
            true);
    // The ocean's FFT tile (M109-W4b): made before any pass that draws the water (the shadow map's casters read it in the vertex stage too). Only the
    // first job of the frame that planned one declares the pass; the later ones read the same image.
    if (ctx.oceanFft.record)
        add(
            "ocean-fft", {}, {},
            [this](const PassContext& c) {
                if (gpu::CommandList* list = c.commands())
                    oceanFft.record(gpu, *list, oceanFftPlan.spectrum, oceanFftPlan.seconds, oceanFftPlan.scale);
            },
            true);
    // The GI probes updated by rays (renderer_gi.cpp, gi_plan, after the jobs) order their pass after this one and shade a hit with this job's sun.
    // Only the job that collected the scene (the main camera's: rtScene.collect runs once a frame) names the pass and the sun; a later job
    // with rtCollected set (there is none today) must not replace them.
    if (raytracing_on() && ctx.rtCollected && rtSettings.gi == render::RtGi::Probes && !rtGiHitValid) {
        RtEffectRequest hitOnly;
        fill_rt_hit_request(*this, ctx, hitOnly);
        rtGiHit = hitOnly.hit;
        rtGiSceneLight = hitOnly.sceneLight;
        rtGiHitValid = true;
        rtAccelPass = plan.name + "/rt-accel";
    }
    // One imported resource per frame for a target the jobs share; its handle and size follow the latest job.
    auto shared = [&](ResourceId& slot, const char* name, std::uint64_t handle, const TransientDesc& imageDesc) {
        if (slot.valid())
            graph.set_import_handle(slot, handle, &imageDesc);
        else
            slot = graph.import_target(name, handle, imageDesc);
        return slot;
    };
    const ResourceId game = plan.view ? plan.image
                                      : shared(sharedGame, "game", gameTarget.colorAtt.id,
                                               import_desc(physW, physH, gameTarget.format, "game"));
    std::vector<ResourceId> shown;  // the images of other jobs this job samples (the ones drawn before it)
    for (std::uint64_t key : plan.shows) {
        auto it = jobImages.find(key);
        if (it != jobImages.end() && std::find(shown.begin(), shown.end(), it->second.shown) == shown.end())
            shown.push_back(it->second.shown);
    }
    ResourceId lightRes, shadowRes, cookieRes;
    if (!ctx.cookieCells
             .empty()) {  // M74: the cookies of the lights, copied into the atlas the lit visuals and the light buffers read
        cookieRes = shared(sharedCookie, "light-cookies", cookieTarget.color.id,
                           import_desc(cookieTarget.w, cookieTarget.h, cookieTarget.format, "light-cookies"));
        if (ctx.plan.eye != 1)
            add("light-cookies", {}, {cookieRes}, [this, &ctx](const PassContext&) { cookie_pass(ctx.cookieCells); });
    }
    if (ctx.litMode == 1) {
        lightRes = shared(sharedLight, "light-buffer", lightTarget.color.id,
                          import_desc(lightW, lightH, lightTarget.format, "light-buffer"));
        std::vector<ResourceId> lightReads;
        if (cookieRes.valid()) lightReads.push_back(cookieRes);
        add("light-buffer", std::move(lightReads), {lightRes}, [this, &ctx](const PassContext&) { light_pass(ctx); });
    }
    if (mesh3d_on() && ctx.doShadows) {  // no shadow caster, no pass
        if (ctx.shadowTgt.color.id && !ctx.vsm) {
            shadowRes = shared(sharedShadow, "shadow-map", ctx.shadowTgt.color.id,
                               import_desc(ctx.shadowTgt.w, ctx.shadowTgt.h, ctx.shadowTgt.format, "shadow-map"));
            if (ctx.plan.eye != 1)  // the first eye's map holds what both see
                add("shadow", {}, {shadowRes}, [this, &ctx](const PassContext&) { shadow_pass(ctx); });
        }
        if (ctx.vsm) {
            const Target& pages = ctx.shadowSample;
            shadowRes = shared(sharedShadowPages, "shadow-pages", pages.color.id,
                               import_desc(pages.w, pages.h, pages.format, "shadow-pages"));
            add("shadow-pages", {}, {shadowRes}, [this, &ctx](const PassContext&) { vsm_pages_pass(ctx); }, true);
        }
    }
    // The 2D GI field (gi2d_plan): its passes run before the camera's main pass, which P3b's cascades will read it in.
    if (ctx.gi2d.active) {
        if (gi2d.add_passes(graph, transient_targets(), gpu, ctx.gi2d, plan.name, &stats.drawCalls) == 0)
            ctx.gi2d.active = false;
        else
            stillWork.gi2d = std::max(stillWork.gi2d, render::still_frames(double(ctx.gi2d.historyKeep)) + 1);
    }
    // The sky environment (plan_env): the first job that wants it declares the bake, every job that uses it reads it
    // before its main pass.
    ResourceId envRes;
    if (lighting3d_on() && ctx.envActive) {
        TransientDesc envDesc =
            import_desc(kEnvSize, kEnvSize, TargetFormat{skyEnv.format(), gpu::PixelFormat::None, 1}, "sky-env");
        envRes = shared(sharedEnv, "sky-env", skyEnv.image_id(), envDesc);
        if (ctx.envBake)
            add("sky-env", {}, {envRes}, [this, &ctx](const PassContext&) {
                if (!ctx.envBake) return;  // the job lost the environment to a camera of the picture (plan_env)
                const std::uint64_t key = ctx.envKey;
                const SkyDraw& sky = ctx.envSky;
                // A bake that starts (a whole one, or the first slice of a sequence) draws the sky of this frame, and the physical
                // sky needs its environment table for it; the next slices finish the images from the first's.
                const bool starts = !ctx.envSliced || !skyEnv.busy();
                if (starts) {
                    skyEnv.set_look(ctx.envGain, ctx.envTap);
                    if (sky.physical) physSky.update(gpu, sky.slot, sky.phys, &stats.drawCalls);
                    skyEnv.set_tag(sky.physical ? ctx.envStatic : 0,
                                   ctx.envSun);  // a sky of another kind: the next physical bake is whole
                }
                const auto draw = [this, &sky](const float* invViewProj, const TargetFormat& format) {
                    draw_sky(*this, sky, invViewProj, Vec3{0.0f, 0.0f, 0.0f}, &format);
                };
                if (ctx.envSliced)
                    skyEnv.bake_slice(gpu, key, draw, &stats.drawCalls);
                else
                    skyEnv.bake(gpu, key, draw, &stats.drawCalls);
                probes_write_sky();  // the meshes read the sky from its entry of the probe atlas
            });
    }
    // The physical sky's table of the picture: the first job that shows the sky draws it, the others read it.
    ResourceId skyLutRes;
    if (lighting3d_on() && ctx.physMainOn) {
        const TransientDesc lutDesc =
            import_desc(kSkyViewW, kSkyViewH, TargetFormat{physSky.format(), gpu::PixelFormat::None, 1}, "sky-view");
        skyLutRes = shared(sharedSkyLut, "sky-view", physSky.image_id(), lutDesc);
        if (skyLutFrame != frameSerial) {
            skyLutFrame = frameSerial;
            add("sky-view", {}, {skyLutRes},
                [this, &ctx](const PassContext&) { physSky.update(gpu, 0, ctx.physMain, &stats.drawCalls); });
        }
    }
    ResourceId prepassRes, velRes;
    if (mesh3d_on() && ctx.doPrepass) {  // the image is a transient: the effects that read it list it in their reads
        TransientDesc pdsc;
        pdsc.width = ctx.camPx.w;  // the camera's rectangle of the picture
        pdsc.height = ctx.camPx.h;
        pdsc.format = gpu.prepass_target_format();
        pdsc.label = plan.name + "/prepass";  // resource names are unique in a graph, and every camera has its own
        prepassRes = graph.create_transient(pdsc);
        jobPrepass = prepassRes;
        ctx.postPlan.prepass = PrepassRef{prepassRes, &transient_targets()};
        // M76: the motion vectors, a second attachment of the same pass (RG16F, the size of the prepass). The pass writes both, so whoever
        // reads one lists the pass before it in the graph; PostPlan::velocity is valid from here on only when the GPU made the image.
        std::vector<ResourceId> prepassOut{prepassRes};
        if (ctx.doVelocity) {
            TransientDesc vdsc = pdsc;
            vdsc.format = TargetFormat{Gpu::velocity_format(), gpu::PixelFormat::None, 1};
            vdsc.label = plan.name + "/velocity";
            velRes = graph.create_transient(vdsc);
            prepassOut.push_back(velRes);
            ctx.postPlan.velocity = VelocityRef{PrepassRef{velRes, &transient_targets()}};
        }
        // Never culled: nothing reads the image until an effect or the debug view does, and the passes that need it are declared after.
        add(
            "prepass", {}, prepassOut,
            [this, &ctx, prepassRes, velRes](const PassContext& c) {
                const Target* t = transient_targets().get(c.handle(prepassRes));
                const Target* v = velRes.valid() ? transient_targets().get(c.handle(velRes)) : nullptr;
                if (!t) return;
                prepass_pass(ctx, *t, false, v);
                // M129.1b: what the camera drew makes the depth pyramid, the records are tested against it, and those
                // that turn out to be in view and were not in that list are drawn on top.
                if (ctx.gpuJob && renderScene.gpu_scene()->occluding(*ctx.gpuJob)) {
                    renderScene.gpu_scene()->occlude(gpu, *ctx.gpuJob, t->texView, gpu.is_gl());
                    prepass_pass(ctx, *t, false, v, false, true);
                }
            },
            true);
        // The pages the pixels of this picture need (renderer_vsm.cpp): a compute pass marks them, the CPU reads them later.
        if (ctx.vsm) {
            add(
                // A short name and a small capture: neither allocates with any standard library, in every frame.
                "shadow-mark", {prepassRes}, {},
                [this, &ctx](const PassContext& c) {
                    const Target* t = ctx.postPlan.prepass.target(c);
                    if (t) {
                        const mesh_fa_mesh_fs_params_t& fu = ctx.fuScene;
                        render::VsmMarkLights lamps;
                        lamps.table = ctx.lightView;
                        lamps.vpx = fu.fa_cl_vpx;
                        lamps.vpy = fu.fa_cl_vpy;
                        lamps.vpw = fu.fa_cl_vpw;
                        lamps.fwd = fu.fa_cl_fwd;
                        lamps.grid = fu.fa_cl_grid;
                        lamps.info = fu.fa_cl_info;
                        lamps.shadowBase = int(ctx.localShadowBase);
                        lamps.stride = fu.fa_ambient[3] > 4.5f ? 8 : 4;
                        render::vsm_mark(*vsm, gpu, *ctx.vsmJob, t->texView, t->w, t->h, ctx.fr.cam,
                                         ctx.sun.filter == ShadowFilter::Pcss,
                                         std::clamp(ctx.ss.shadowCascadeBlend, 0.0f, 0.5f), lamps);
                    }
                },
                true);
        }
        // The depth pyramid of the camera (renderer_hiz.cpp): a compute pass reduces the image to a small grid the CPU reads back a frame later.
        if (terrain_on() && ctx.hiz) {
            HizCamera* hc = ctx.hiz;
            add(
                "hiz-reduce", {prepassRes}, {},
                [this, &ctx, hc, prepassRes](const PassContext& c) {
                    const Target* t = transient_targets().get(c.handle(prepassRes));
                    if (t && c.commands())
                        hiz_reduce_pass(*c.commands(), *hc, *t, hiz_pose_of(ctx.fr.cam), ctx.world.frame(),
                                        c.handle(prepassRes));
                },
                true);
        }
        // A face of a realtime GI capture: the same prepass with the back faces only, and the pass that turns the two into the face's
        // distance picture (renderer_gi.cpp). A probe whose first hit is a back face is inside geometry.
        if (plan.gi) {
            pdsc.label = plan.name + "/prepass-back";
            const ResourceId backRes = graph.create_transient(pdsc);
            add(
                "prepass-back", {}, {backRes},
                [this, &ctx, backRes](const PassContext& c) {
                    const Target* t = transient_targets().get(c.handle(backRes));
                    if (t) prepass_pass(ctx, *t, true);
                },
                true);
            GiFacePlan* gi = plan.gi;
            gi->drawn = true;
            add(
                "gi-distance", {prepassRes, backRes}, {},
                [this, prepassRes, backRes, gi](const PassContext& c) {
                    const Target* front = transient_targets().get(c.handle(prepassRes));
                    const Target* back = transient_targets().get(c.handle(backRes));
                    if (front && back && front->texView.id && back->texView.id)
                        probes.gpu.gi_dist(gpu, gi->distIndex, front->texView, back->texView, gi->maxDistance,
                                           &probes.gi.drawCalls);
                },
                true);
        }
    }
    // M76-P1d: the 2D quads of the world write the velocity image (the prepass's, or one of their own in a job with no prepass) and the reactive
    // mask. The velocity pass reads the prepass (the quads behind a mesh write nothing) and writes the image again, so the passes that read the
    // velocity are declared after it.
    if (ctx.doQuadVel) {
        const bool own = ctx.ownVelocity;
        if (own) {
            TransientDesc vdsc;
            vdsc.width = ctx.camPx.w;
            vdsc.height = ctx.camPx.h;
            vdsc.format = TargetFormat{Gpu::velocity_format(), gpu::PixelFormat::None, 1};
            vdsc.label = plan.name + "/velocity";
            velRes = graph.create_transient(vdsc);
            ctx.postPlan.velocity = VelocityRef{PrepassRef{velRes, &transient_targets()}};
        }
        std::vector<ResourceId> reads;
        if (!own && ctx.quadDepthTest) reads.push_back(prepassRes);
        if (!own) reads.push_back(velRes);
        add("quad-velocity", std::move(reads), {velRes}, [this, &ctx, velRes, prepassRes, own](const PassContext& c) {
            const Target* v = transient_targets().get(c.handle(velRes));
            const Target* p = !own && ctx.quadDepthTest ? transient_targets().get(c.handle(prepassRes)) : nullptr;
            if (v) quad_motion_pass(ctx, *v, false, p, own);
        });
    }
    if (ctx.doQuadReact) {
        TransientDesc rdsc;
        rdsc.width = ctx.camPx.w;
        rdsc.height = ctx.camPx.h;
        rdsc.format = TargetFormat{Gpu::reactive_format(), gpu::PixelFormat::None, 1};
        rdsc.label = plan.name + "/reactive";
        const ResourceId reactRes = graph.create_transient(rdsc);
        ctx.postPlan.reactive = PrepassRef{reactRes, &transient_targets()};
        std::vector<ResourceId> reads;
        if (ctx.quadDepthTest) reads.push_back(prepassRes);
        add("quad-reactive", std::move(reads), {reactRes}, [this, &ctx, reactRes, prepassRes](const PassContext& c) {
            const Target* r = transient_targets().get(c.handle(reactRes));
            const Target* p = ctx.quadDepthTest ? transient_targets().get(c.handle(prepassRes)) : nullptr;
            if (r) quad_motion_pass(ctx, *r, true, p, true);
        });
    }
    // The march of the volumetric fog (renderer_volumetric.h): in this camera's own job, after its shadow and prepass passes, because it reads the
    // shadow atlas this job drew (a later job may draw into the shared atlas again). The pass that blends it over the picture is declared with the
    // post stack, in the last job.
    if (postfx3d_on() && ctx.postPlan.vol.on && ctx.postPlan.prepass.valid()) {
        const ResourceId volRes = graph.create_transient(VolumetricFx::image_desc(ctx.postPlan.vol, plan.name));
        ctx.postPlan.volImage = volRes;
        std::vector<ResourceId> reads{prepassRes};
        if (ctx.doShadows) reads.push_back(shadowRes);
        add("vol-march", std::move(reads), {volRes}, [this, &ctx, volRes, prepassRes](const PassContext& c) {
            const Target* vt = transient_targets().get(c.handle(volRes));
            const Target* pt = transient_targets().get(c.handle(prepassRes));
            if (!vt || !pt) return;
            const gpu::View shadowTex =
                ctx.doShadows && ctx.shadowSample.texView.id ? ctx.shadowSample.texView : ctx.white->view;
            mesh_fa_shadows_t shadows = ctx.shadowU;
            if (ctx.vsm && ctx.vsmJob->fogLevel >= 0) {
                // Pages: the whole fog reads one level (vsm_receivers asked for it).
                shadows.fa_vsm_sel[0] = 0.0f;
                shadows.fa_vsm_sel[1] = std::exp2(float(ctx.vsmJob->fogLevel) + 0.25f) / 1024.0f;
                shadows.fa_vsm_sel[2] = 0.0f;
                shadows.fa_shadow_cfg[1] = 0.0f;  // no blend towards a second level
            }
            const gpu::View cookies = ctx.lightAtlasView.id ? ctx.lightAtlasView : ctx.white->view;
            VolVolumes volumes{ctx.white->view};
            if (ctx.fuScene.fa_pv[1] > 0.5f && probes.atlas.valid())
                volumes = {probes.atlas.tex, int(ctx.fuScene.fa_pv[0]), int(ctx.fuScene.fa_pv[1])};
            volFx.march(gpu, ctx.postPlan.vol, *vt, pt->texView, shadowTex, ctx.lightView, cookies, volumes, shadows,
                        &stats.drawCalls);
        });
    }
    // The subsurface draw (M73.5): in this camera's own job, after its shadow and prepass passes (it reads this job's shadow atlas); the blur and the pass that
    // adds the change to the picture are declared with the post stack, in the last job.
    // The thin G-buffer (M79-P0c): only a job whose plan_prepass said so (something asked and the GPU made the images) has the pass and the images.
    ResourceId gbAlbedoRes, gbMaterialRes;
    if (mesh3d_on() && ctx.doGbuffer && ctx.doPrepass) {
        TransientDesc ad;
        ad.width = ctx.camPx.w;
        ad.height = ctx.camPx.h;
        ad.format = TargetFormat{Gpu::gbuffer_format(), gpu::PixelFormat::Depth, 1};
        ad.label = plan.name + "/gbuffer-albedo";
        TransientDesc md = ad;
        md.format = TargetFormat{Gpu::gbuffer_format(), gpu::PixelFormat::None, 1};
        md.label = plan.name + "/gbuffer-material";
        gbAlbedoRes = graph.create_transient(ad);
        gbMaterialRes = graph.create_transient(md);
        ctx.postPlan.gbufferAlbedo = PrepassRef{gbAlbedoRes, &transient_targets()};
        ctx.postPlan.gbufferMaterial = PrepassRef{gbMaterialRes, &transient_targets()};
        // Never culled: the effects that read the images list the pass before them through the resources; the debug view and the test probe are
        // declared below.
        add(
            "gbuffer", {prepassRes}, {gbAlbedoRes, gbMaterialRes},
            [this, &ctx, gbAlbedoRes, gbMaterialRes, prepassRes](const PassContext& c) {
                const Target* a = transient_targets().get(c.handle(gbAlbedoRes));
                const Target* m = transient_targets().get(c.handle(gbMaterialRes));
                const Target* p = transient_targets().get(c.handle(prepassRes));
                if (a && m && p) gbuffer_pass(ctx, *a, *m, *p);
            },
            true);
    }
    if (postfx3d_on() && ctx.sssOn && ctx.postPlan.prepass.valid()) {
        const ResourceId lightRes_ = graph.create_transient(SssFx::light_desc(ctx.postPlan.sss, plan.name));
        const ResourceId paramRes = graph.create_transient(SssFx::params_desc(ctx.postPlan.sss, plan.name + "/b"));
        ctx.postPlan.sssLight = lightRes_;
        ctx.postPlan.sssParams = paramRes;
        std::vector<ResourceId> reads{prepassRes};
        if (ctx.doShadows) reads.push_back(shadowRes);
        if (ctx.envActive) reads.push_back(envRes);
        reads.insert(reads.end(), shown.begin(), shown.end());
        add("sss-draw", std::move(reads), {lightRes_, paramRes},
            [this, &ctx, lightRes_, paramRes, prepassRes](const PassContext& c) {
                const Target* at = transient_targets().get(c.handle(lightRes_));
                const Target* bt = transient_targets().get(c.handle(paramRes));
                const Target* pt = transient_targets().get(c.handle(prepassRes));
                if (at && bt && pt) sss_draw_pass(ctx, *at, *bt, *pt);
            });
    }
    // Ray traced sun shadows (rt_effect.h, ARCHITECTURE_RT_EFFECTS.md "Soft shadows"). Hard: one compute pass after the scene's TLAS and the prepass,
    // before the main pass, which reads the image it writes. Soft: the same kernel with raysPerPixel rays over the sun's disc into a noisy image, the
    // RtDenoiser's passes (Visibility) and a pack pass that puts the denoised visibility in the layout the lit pass reads. A kernel, an image or a
    // denoiser the device refuses is said once and leaves the cascades in place.
    ctx.rtShadow.img = nullptr;
    ResourceId rtShadowRes, rtShadowUnpackedRes;
    if (raytracing_on() && ctx.rtShadow.want && ctx.postPlan.prepass.valid() && rtScene.active()) {
        const bool soft = rtSettings.shadows == render::RtShadows::Soft;
        RtEffectRequest req;
        req.kernel = "rt_shadow";
        req.effect = soft ? "shadows-trace" : "shadows";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = ctx.postPlan.prepass;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        req.raysPerPixel = soft ? std::clamp(rtSettings.raysPerPixel, 1, 16) : 1;
        const Vec3 toLight = normalize(-ctx.lightDirForShadow);
        req.lightDir[0] = toLight.x;
        req.lightDir[1] = toLight.y;
        req.lightDir[2] = toLight.z;
        for (int i = 0; i < 4; ++i) req.user0[i] = kRtShadowUser0[i];
        req.user0[0] = ray_offset(req.user0[0]);
        // user1: the tangent of the sun's angular radius (SceneSettings.skySunSize is its diameter in degrees) and the layout of the image.
        const float sunDeg = ctx.world.settings().skySunSize;
        const float sunDiameter = std::isfinite(sunDeg) ? std::clamp(sunDeg, 0.1f, 10.0f) : 0.53f;
        req.user1[0] = std::tan(0.5f * sunDiameter * 3.14159265f / 180.0f);
        req.user1[1] = soft ? kRtShadowLayoutSoft : kRtShadowLayoutHard;
        req.scene = &rtScene;
        req.drawCalls = &stats.drawCalls;
        RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        std::string why = out.why;
        if (out.valid && soft) {
            // The denoiser reads the visibility in r of the trace image (a persistent image: its resource orders the passes) and the prepass.
            DenoiseSignal sig;
            sig.kind = DenoiseKind::Visibility;
            sig.id = kRtShadowSignalId;
            sig.name = "sun-shadow";
            DenoiseInputs din;
            din.noisy.res = out.res;
            din.noisy.view = out.out->texture;
            din.prepass.res = ctx.postPlan.prepass.res;
            din.prepass.targets = ctx.postPlan.prepass.targets;
            if (ctx.postPlan.velocity.valid()) {
                din.velocity.res = ctx.postPlan.velocity.res;
                din.velocity.targets = ctx.postPlan.velocity.targets;
            }
            din.width = ctx.camPx.w;
            din.height = ctx.camPx.h;
            const std::uint64_t sceneKey =
                std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
            const DenoiseCamera dcam =
                make_denoise_camera(fr.cam, fr.cam.entity.bits(), postSerial, sceneKey, originShifts,
                                    ctx.postPlan.prevViewProj, ctx.postPlan.prevValid);
            const DenoiseOutput den =
                rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, sig, din, &stats.drawCalls, plan.name);
            out.valid = false;
            if (den.valid) {
                RtEffectRequest pack = req;
                pack.kernel = "rt_shadow_pack";
                pack.effect = "shadows";
                pack.prepass = PrepassRef{};
                pack.srcImage = out.out;
                pack.srcRes = out.res;
                pack.aux = PrepassRef{den.res, &transient_targets()};
                pack.after.clear();
                out = rtEffects.add_pass(graph, gpu, pack);
                why = out.why;
            } else {
                why = "the denoiser could not be used: " + den.why;
            }
        }
        if (out.valid) {
            ctx.rtShadow.img = out.out;
            ctx.rtShadow.sunTraced = true;
            rtShadowRes = out.res;
        } else if (!rtWarnedEffect) {
            rtWarnedEffect = true;
            FA_WARN("render",
                    "render.rayTracing.shadows is on but the ray traced shadows cannot run on this device ({}). The "
                    "sun keeps its shadow "
                    "maps. Hint: set render.rayTracing.shadows to \"off\" to silence this.",
                    why);
        }
    }
    // Ray traced shadows of point, spot and area lights (M79-P2a-3, rt_shadow_local.hlsl, docs/design/ARCHITECTURE_RT_SHADOWS.md): the trace of up to
    // kRtLocalMaxLights lights into one image (r, g, b), the denoiser when a traced light is soft (one Diffuse signal for the three, the luminance
    // edge-stop keeps the edges of each), and the pack pass that writes the image the lit pass reads: the sun's final image (or the prepass when the
    // sun is not traced) with the three visibilities in b. That image replaces the sun's at the screen slot. A kernel, an image or a denoiser the
    // device refuses is said once and leaves the shadow maps in place (the lights keep their maps; shadow_pass leaves them undrawn only when the
    // passes are valid).
    ctx.rtLocal.traced = false;
    if (raytracing_on() && ctx.rtLocal.want && ctx.postPlan.prepass.valid() && rtScene.active()) {
        const bool anySoft = [&] {
            for (int s = 0; s < ctx.rtLocal.pick.count; ++s) {
                const render::RtLocalLight& l = ctx.rtLocal.params.lights[s];
                if (l.posReach[3] > 0.0f && (l.kind[0] > 2.5f ? l.kind[2] > 0.0f : l.kind[1] > 0.0f)) return true;
            }
            return false;
        }();
        const bool soft = rtSettings.shadows == render::RtShadows::Soft && anySoft;
        RtEffectRequest req;
        req.kernel = "rt_shadow_local";
        req.effect = "shadows-local-trace";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = ctx.postPlan.prepass;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        req.raysPerPixel = soft ? std::clamp(rtSettings.raysPerPixel, 1, 16) : 1;
        for (int i = 0; i < 4; ++i) req.user0[i] = kRtShadowUser0[i];
        req.user0[0] = ray_offset(req.user0[0]);
        req.user1[1] = soft ? 1.0f : 0.0f;
        req.local = ctx.rtLocal.params;
        req.scene = &rtScene;
        req.drawCalls = &stats.drawCalls;
        RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        std::string why = out.why;
        const std::uint64_t camKey = fr.cam.entity.bits();
        ResourceId visRes = out.res;  // what the pack pass reads as its aux image
        PrepassRef visAux;
        const RtEffectImage* visImage = out.out;
        // A light that took another slot, or left it, starts the signal again: its history is another light's. (Where the signal is new there is
        // nothing to drop.) The lights hold their slots while they stay among the best (rt_local_shadows.h), so this is rare. Also in a frame that
        // is not soft and so declares no denoiser pass: the history it leaves would be the old light's when the next soft frame reads it.
        if (ctx.rtLocal.pick.changed) rtDenoiser.drop_signal(camKey, kRtLocalSignalId);
        if (out.valid && soft) {
            DenoiseSignal sig;
            sig.kind = DenoiseKind::Diffuse;
            sig.id = kRtLocalSignalId;
            sig.name = "local-shadows";
            sig.settings.fireflyClamp = 0.0f;  // visibilities are in 0 .. 1: nothing to clamp
            DenoiseInputs din;
            din.noisy.res = out.res;
            din.noisy.view = out.out->texture;
            din.prepass.res = ctx.postPlan.prepass.res;
            din.prepass.targets = ctx.postPlan.prepass.targets;
            if (ctx.postPlan.velocity.valid()) {
                din.velocity.res = ctx.postPlan.velocity.res;
                din.velocity.targets = ctx.postPlan.velocity.targets;
            }
            din.width = ctx.camPx.w;
            din.height = ctx.camPx.h;
            const std::uint64_t sceneKey =
                std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
            const DenoiseCamera dcam = make_denoise_camera(fr.cam, camKey, postSerial, sceneKey, originShifts,
                                                           ctx.postPlan.prevViewProj, ctx.postPlan.prevValid);
            const DenoiseOutput den =
                rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, sig, din, &stats.drawCalls, plan.name);
            out.valid = den.valid;
            if (den.valid) {
                visAux = PrepassRef{den.res, &transient_targets()};
                visImage = nullptr;
            } else {
                why = "the denoiser could not be used: " + den.why;
            }
        }
        if (out.valid) {
            RtEffectRequest pack = req;
            pack.kernel = "rt_shadow_local_pack";
            pack.effect = "shadows-local";
            pack.after.clear();
            pack.prepass = PrepassRef{};
            if (ctx.rtShadow.img && ctx.rtShadow.sunTraced && rtShadowRes.valid()) {
                pack.srcImage =
                    ctx.rtShadow.img;  // the sun's final image: its depth, visibility and mesh flag are kept
                pack.srcRes = rtShadowRes;
                pack.user1[0] = 1.0f;
            } else {
                pack.prepass = ctx.postPlan.prepass;  // the sun is not traced: the prepass's depth and mesh flag
                pack.user1[0] = 0.0f;
            }
            pack.user1[1] = float(ctx.rtLocal.pick.count);
            if (visAux.valid()) {
                pack.aux = visAux;
            } else {
                pack.auxImage = visImage;
                pack.auxRes = visRes;
            }
            out = rtEffects.add_pass(graph, gpu, pack);
            why = out.why;
        }
        if (out.valid) {
            ctx.rtShadow.img = out.out;
            rtShadowRes = out.res;
            ctx.rtLocal.traced = true;
            rtLocalFrame.traced = std::max(rtLocalFrame.traced, ctx.rtLocal.pick.traced);
            // The shadow pass was declared before this one: it runs after the pack pass, so it leaves a traced light's maps undrawn only when the
            // image really was made this frame (`ran`), else those lights would have neither their rays nor their maps for a frame.
            graph.add_after(plan.name + "/shadow", plan.name + "/rt-shadows-local");
        } else if (!rtWarnedLocal) {
            rtWarnedLocal = true;
            FA_WARN(
                "render",
                "render.rayTracing.shadows is on but the ray traced shadows of point, spot and area lights cannot run "
                "on this device ({}). "
                "Those lights keep their shadow maps. Hint: set render.rayTracing.shadows to \"off\" to silence this.",
                why);
        }
    }
    // Coloured shadows through glass (M125, rt_shadow_tint.hlsl): the kernels above do not see the casters that transmit, so a
    // frame with some walks them toward the same lights and writes what they let through beside the shadow image, which grows
    // to twice the width. A scene without glass declares nothing and keeps the image as it is.
    ctx.rtShadow.tinted = false;
    ctx.rtShadow.plain = nullptr;
    ResourceId rtShadowPlainRes;
    if (ctx.rtShadow.img && rtShadowRes.valid() && rtScene.stats().tintCasters > 0) {
        RtEffectRequest req;
        req.kernel = "rt_shadow_tint";
        req.effect = "shadows-tint";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.srcImage = ctx.rtShadow.img;
        req.srcRes = rtShadowRes;
        req.aux = ctx.postPlan.prepass;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        const Vec3 toLight = normalize(-ctx.lightDirForShadow);
        req.lightDir[0] = toLight.x;
        req.lightDir[1] = toLight.y;
        req.lightDir[2] = toLight.z;
        for (int i = 0; i < 4; ++i) req.user0[i] = kRtShadowUser0[i];
        req.user0[0] = ray_offset(req.user0[0]);
        req.user1[0] = ctx.rtShadow.sunTraced ? 1.0f : 0.0f;
        req.user1[2] = rtScene.stats().tintVolumes > 0 ? 1.0f : 0.0f;  // rays may start inside one
        if (ctx.rtLocal.traced) {
            req.user1[1] = float(ctx.rtLocal.pick.count);
            req.local = ctx.rtLocal.params;
        }
        req.scene = &rtScene;
        req.drawCalls = &stats.drawCalls;
        const RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        if (out.valid) {
            ctx.rtShadow.plain = ctx.rtShadow.img;
            rtShadowPlainRes = rtShadowRes;
            ctx.rtShadow.img = out.out;
            rtShadowRes = out.res;
            ctx.rtShadow.tinted = true;
            graph.add_after(plan.name + "/shadow", plan.name + "/rt-shadows-tint");  // it asks whether this ran
        } else if (!rtWarnedTint) {
            rtWarnedTint = true;
            FA_WARN("render",
                    "the ray traced shadows cannot take the colour of the glass on this device ({}): glass keeps the "
                    "shadow of the shadow maps.",
                    out.why);
        }
    } else if (ctx.rtShadow.img && rtScene.stats().solidGlass > 0 && !rtWarnedTint) {
        rtWarnedTint = true;
        FA_WARN(
            "render",
            "the ray traced shadows cannot take the colour of the glass on this graphics backend (it has no code for "
            "the kernel rt_shadow_tint): glass keeps a solid shadow.");
    }
    if (ctx.rtMany.want && ctx.postPlan.prepass.valid() && ctx.postPlan.gbufferAlbedo.valid() &&
        ctx.postPlan.gbufferMaterial.valid() && rtScene.active())
        rt_many_passes(ctx, rtShadowRes, rtShadowUnpackedRes);
    // M127.2: without rays, the image of the coloured shadows is made from the prepass and the maps of the translucent casters
    // (shadow_tint.h).
    ctx.tint.res = ResourceId{};
    ctx.tint.view = gpu::View{};
    if (ctx.tint.plan.on && ctx.postPlan.prepass.valid() && ctx.doMainPass) {
        render::ShadowTintPlan& tint = ctx.tint.plan;
        const Mat4 unproject = fr.cam.drawViewProj.inverse();
        std::memcpy(tint.screen.invViewProj, unproject.m, sizeof tint.screen.invViewProj);
        TransientDesc md;
        md.width = tint.width;
        md.height = tint.height;
        md.format = render::ShadowTint::maps_format();
        md.label = plan.name + "/shadow-tint-maps";
        const ResourceId mapsRes = graph.create_transient(md);
        TransientDesc sd;
        sd.width = ctx.camPx.w * 2;
        sd.height = ctx.camPx.h;
        sd.format = render::ShadowTint::screen_format();
        sd.label = plan.name + "/shadow-tint";
        const ResourceId tintRes = ctx.tint.res = graph.create_transient(sd);
        for (const render::TintDraw& d : tint.draws) stats.translucentShadowCasters += d.instances;
        stats.translucentShadowBytes += std::uint64_t(md.width) * std::uint64_t(md.height) * 8u +
                                        std::uint64_t(sd.width) * std::uint64_t(sd.height) * 16u;
        add("shadow-tint-maps", {}, {mapsRes}, [this, &ctx, mapsRes](const PassContext& c) {
            const Target* maps = transient_targets().get(c.handle(mapsRes));
            if (!maps) return;
            gpu::CommandList& cl = gpu.commands();
            auto pass = render::pass_into(*maps, "shadow-tint-maps");
            pass.colorLoad = gpu::LoadAction::Clear;
            cl.begin_pass(pass);
            shadowTint.draw_maps(cl, ctx.tint.plan, gpu.sampler(SamplerKind::LinearRepeat), stats.drawCalls);
            cl.end_pass();
        });
        add("shadow-tint", {mapsRes, ctx.postPlan.prepass.res}, {tintRes},
            [this, &ctx, mapsRes, tintRes](const PassContext& c) {
                const Target* maps = transient_targets().get(c.handle(mapsRes));
                const Target* image = transient_targets().get(c.handle(tintRes));
                const Target* pre = ctx.postPlan.prepass.target(c);
                if (!maps || !image || !pre) return;
                gpu::CommandList& cl = gpu.commands();
                cl.begin_pass(render::pass_into(*image, "shadow-tint"));
                shadowTint.draw_screen(cl, ctx.tint.plan, gpu.fullscreen_triangle(), pre->texView, maps->texView,
                                       gpu.sampler(SamplerKind::Nearest), stats.drawCalls);
                cl.end_pass();
            });
    }
    // Ray traced reflections (M79-P3a-1/2, rt_reflect.hlsl): one compute pass after the TLAS, the prepass and the G-buffer (a mirror ray under the sharp
    // cutoff, raysPerPixel glossy rays up to the limit, then the denoiser); the screen-space
    // reflections' trace pass (planned in plan_job, declared with the post stack) composites the images. A device that refuses the kernel or the
    // image keeps the screen-space reflections and the probes, said once.
    ctx.postPlan.rtReflectImg = nullptr;
    ctx.postPlan.rtReflectRes = ResourceId{};
    if (raytracing_on() && ctx.rtReflect.want && ctx.postPlan.prepass.valid() && ctx.postPlan.gbufferAlbedo.valid() &&
        ctx.postPlan.gbufferMaterial.valid() && rtScene.active()) {
        RtEffectRequest req;
        req.kernel = "rt_reflect";
        req.effect = "reflections";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = ctx.postPlan.prepass;
        req.gbufferAlbedo = ctx.postPlan.gbufferAlbedo;
        req.gbufferMaterial = ctx.postPlan.gbufferMaterial;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        // Sharp pixels take one mirror ray; the glossy ones take raysPerPixel (1 to 16), as the occlusion does.
        req.raysPerPixel = std::clamp(rtSettings.raysPerPixel, 1, 16);
        fill_rt_hit_request(*this, ctx, req);  // the sun, the ambient and sky colours and the shadow rays' limits
        // user0: the mirror ray's offset along the normal in metres and per metre of view depth, the roughness cutoff, TMax.
        req.user0[0] = ray_offset(0.02f);
        req.user0[1] = 0.002f;
        req.user0[2] = kRtReflectSharp;
        req.user0[3] = 10000.0f;
        req.user1[0] =
            kRtReflectLimit;  // the roughest pixel that is traced (above it: the screen-space march and the probes)
        req.scene = &rtScene;
        req.custom = &rtCustom;
        req.drawCalls = &stats.drawCalls;
        const RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        if (out.valid) {
            ctx.postPlan.rtReflectImg = out.out;
            ctx.postPlan.rtReflectRes = out.res;
            rtReflectFrameImgs.push_back(out.out);
            // The glossy pixels (roughness from the sharp cutoff up) are denoised: the radiance (with the hit distance, which steers the virtual-motion
            // reprojection) and, as a second signal, where the rays ended on a surface, so the hand-off to the screen-space march and the probes has
            // no seam. The sharp pixels read the raw image. A denoiser that cannot run leaves both invalid: the composite reads the raw image.
            ctx.postPlan.rtGlossy = SsrRtGlossy{};
            ctx.postPlan.rtGlossy.material = ctx.postPlan.gbufferMaterial.res;
            ctx.postPlan.rtGlossy.targets = ctx.postPlan.gbufferMaterial.targets;
            const std::uint64_t camKey = fr.cam.entity.bits();
            const std::uint64_t sceneKey =
                std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
            const DenoiseCamera dcam = make_denoise_camera(fr.cam, camKey, postSerial, sceneKey, originShifts,
                                                           ctx.postPlan.prevViewProj, ctx.postPlan.prevValid);
            DenoiseInputs din;
            din.noisy.res = out.res;
            din.noisy.view = out.out->texture;
            din.prepass.res = ctx.postPlan.prepass.res;
            din.prepass.targets = ctx.postPlan.prepass.targets;
            din.roughness.res = ctx.postPlan.gbufferMaterial.res;
            din.roughness.targets = ctx.postPlan.gbufferMaterial.targets;
            din.width = ctx.camPx.w;
            din.height = ctx.camPx.h;
            DenoiseSignal color;
            color.kind = DenoiseKind::Specular;
            color.id = kRtReflectSignalId;
            color.name = "reflections";
            // DLSS Ray Reconstruction takes both signals (rr_signals): nothing of the engine's denoiser is declared (it drops their histories) and the
            // composite reads the noisy image as it is (rtGlossy stays empty). The kernel's image also gives Ray Reconstruction its hit distance.
            color.enabled = !ctx.rr.reflections;
            // The composite reads the denoised image only where the roughness is in this window (the sharp pixels read the raw image, the
            // rougher ones are not traced): the denoiser does not spend a pixel on the rest. (Pixels the kernel did not trace are skipped too.)
            color.roughMin = kRtReflectSharp;
            color.roughMax = kRtReflectLimit;
            DenoiseSignal cover = color;
            cover.kind = DenoiseKind::Coverage;
            cover.id = kRtReflectCoverageSignalId;
            cover.name = "reflections-coverage";
            // The share of the rays that hit is a smooth one-channel signal (the lobe limit keeps it as narrow as the image): three iterations
            // give the same picture where the five of the image's filter are what its noise needs.
            cover.settings.iterations = std::min(cover.settings.iterations, 3);
            const DenoiseOutput dc =
                rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, color, din, &stats.drawCalls, plan.name);
            if (ctx.rr.reflections) {
                rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, cover, din, &stats.drawCalls, plan.name);
                upscaleReflectImg = out.out;
                upscaleReflectRes = out.res;
            } else if (dc.valid) {
                const DenoiseOutput dk = rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, cover, din,
                                                               &stats.drawCalls, plan.name);
                if (dk.valid) {
                    ctx.postPlan.rtGlossy.color = dc.res;
                    ctx.postPlan.rtGlossy.coverage = dk.res;
                }
            }
        } else if (!rtWarnedReflect) {
            rtWarnedReflect = true;
            FA_WARN("render",
                    "render.rayTracing.reflections is on but the ray traced reflections cannot run on this device "
                    "({}). The "
                    "reflections stay the screen-space ones and the probes. Hint: set render.rayTracing.reflections to "
                    "false to silence "
                    "this.",
                    out.why);
        }
    }
    if (ctx.rr.reflections &&
        !upscaleReflectImg) {  // the kernel was not declared after all: nothing was left to Ray Reconstruction
        ctx.rr.reflections = false;
        rrSignalsFrame.reflections = false;
    }
    // M109-W2e: the water's mirror, traced by the same rt_reflect kernel over an image of the visible surfaces alone ("water-prepass": their depth
    // and their waves' normals, in the prepass's format) and a material image of one texel value (roughness under the sharp cutoff, no metalness,
    // "drawn"): one mirror ray a water pixel, no denoiser (a mirror ray has no noise). The water's blended draws read the image (main_pass). A
    // device that refuses it keeps the screen-space walk, the probes and the sky, said once.
    ctx.waterRt.img = nullptr;
    ctx.waterRt.res = ResourceId{};
    if (raytracing_on() && ctx.waterRt.want && mesh3d_on() && rtScene.active()) {
        TransientDesc wd;
        wd.width = ctx.camPx.w;
        wd.height = ctx.camPx.h;
        wd.format = gpu.prepass_target_format();
        wd.label = plan.name + "/water-prepass";
        TransientDesc wm = wd;
        wm.format = TargetFormat{Gpu::gbuffer_format(), gpu::PixelFormat::None, 1};
        wm.label = plan.name + "/water-rt-material";
        const ResourceId wpRes = graph.create_transient(wd);
        const ResourceId wmRes = graph.create_transient(wm);
        add("water-prepass", {}, {wpRes, wmRes}, [this, &ctx, wpRes, wmRes](const PassContext& c) {
            const Target* p = transient_targets().get(c.handle(wpRes));
            const Target* m = transient_targets().get(c.handle(wmRes));
            if (!p || !m) return;
            prepass_pass(ctx, *p, false, nullptr, true);
            PassDesc md = pass_into(*m, "water-rt-material");
            md.colorLoad = gpu::LoadAction::Clear;
            // The roughness of a mirror, no metalness (the hit's colour untinted), drawn.
            md.clearColor = {0.05f, 0.0f, 0.0f, 1.0f};
            md.colorStore = gpu::StoreAction::Store;
            gpu::CommandList& cl = gpu.commands();
            cl.begin_pass(md);
            cl.end_pass();
        });
        RtEffectRequest req;
        req.kernel = "rt_reflect";
        req.effect = "water-reflections";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = PrepassRef{wpRes, &transient_targets()};
        req.gbufferAlbedo = PrepassRef{wmRes, &transient_targets()};  // never read: no metalness, so no tint
        req.gbufferMaterial = PrepassRef{wmRes, &transient_targets()};
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        req.raysPerPixel = 1;
        fill_rt_hit_request(*this, ctx, req);
        req.user0[0] = ray_offset(0.02f);
        req.user0[1] = 0.002f;
        req.user0[2] = kRtReflectSharp;
        req.user0[3] = 10000.0f;
        req.user1[0] = kRtReflectSharp;  // every pixel is a mirror: no glossy rays
        req.scene = &rtScene;
        req.custom = &rtCustom;
        req.drawCalls = &stats.drawCalls;
        const RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        if (out.valid) {
            ctx.waterRt.img = out.out;
            ctx.waterRt.res = out.res;
        } else if (!rtWarnedWaterReflect) {
            rtWarnedWaterReflect = true;
            FA_WARN("render",
                    "render.rayTracing.reflections is on but the water's ray traced mirror cannot run on this device "
                    "({}). Water surfaces keep the screen-space reflections, the probes and the sky. Hint: set "
                    "render.rayTracing.reflections to false to silence this.",
                    out.why);
        }
    }
    // Ray traced ambient occlusion (M79-P2b, rt_effect.h): the kernel after the scene's TLAS and the prepass, then the denoiser (Occlusion), whose result
    // the main pass applies in place of the SSAO's (the same apply, the same radius and intensity). A kernel the device refuses is said once and leaves
    // the camera's SSAO in place; so does a device that cannot trace (the scene is not active).
    ctx.rtAo.img = nullptr;
    ctx.rtAo.on = false;
    ctx.ssaoApply = SsaoApply{};
    ctx.ssgiApply = SsgiApply{};
    ctx.softApply = render::SoftApply{};
    // The apply is the screen-space occlusion's: a GPU that cannot draw it (no RGBA16F targets that blend, or its shaders failed) keeps neither.
    if (raytracing_on() && ctx.rtAo.want && ctx.doMainPass && ctx.postPlan.prepass.valid() && rtScene.active() &&
        !Ssao::apply_available(gpu)) {
        if (!rtWarnedAo) {
            rtWarnedAo = true;
            FA_WARN(
                "render",
                "render.rayTracing.ao is on but this GPU cannot draw the occlusion's apply (it needs RGBA16F render "
                "targets that blend, and the occlusion shaders): no ambient occlusion is drawn. Hint: set "
                "render.rayTracing.ao to false to silence this.");
        }
    } else if (raytracing_on() && ctx.rtAo.want && ctx.doMainPass && ctx.postPlan.prepass.valid() && rtScene.active()) {
        const SsaoSettings aoS = ssao_rt_settings(ctx.postPlan.ssao);
        RtEffectRequest req;
        req.kernel = "rt_ao";
        req.effect = "ao";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = ctx.postPlan.prepass;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        req.raysPerPixel = std::clamp(rtSettings.raysPerPixel, 1, 16);
        // user0: the ray's reach (the SSAO's radius, in metres), the normal offset in metres and per metre of view depth, TMin.
        req.user0[0] = aoS.radius;
        req.user0[1] = ray_offset(0.02f);
        req.user0[2] = 0.002f;
        req.user0[3] = 0.0f;
        req.scene = &rtScene;
        req.drawCalls = &stats.drawCalls;
        const RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        if (out.valid) {
            ctx.rtAo.img = out.out;
            ctx.rtAo.on = true;
            const std::uint64_t camKey = fr.cam.entity.bits();
            const std::uint64_t sceneKey =
                std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
            const DenoiseCamera dcam = make_denoise_camera(fr.cam, camKey, postSerial, sceneKey, originShifts,
                                                           ctx.postPlan.prevViewProj, ctx.postPlan.prevValid);
            DenoiseSignal sig;
            sig.kind = DenoiseKind::Occlusion;
            sig.id = kRtAoSignalId;
            sig.name = "ao";
            // The occlusion of a hemisphere is smooth: half size, then a depth and normal guided upsample.
            sig.halfRes = true;
            DenoiseInputs din;
            din.noisy.res = out.res;  // the imported image: the denoiser's passes read it after the kernel wrote it
            din.noisy.view = out.out->texture;
            din.prepass.res = ctx.postPlan.prepass.res;
            din.prepass.targets = ctx.postPlan.prepass.targets;
            din.width = ctx.camPx.w;
            din.height = ctx.camPx.h;
            const DenoiseOutput den =
                rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, sig, din, &stats.drawCalls, plan.name);
            const SsaoCamera sc = ssao_camera(fr.cam);
            if (den.valid)
                ctx.ssaoApply = ssao_apply_for_image(aoS, sc, ctx.postPlan.sceneLinear, gpu.is_gl(), den.res,
                                                     gpu::View{}, ctx.postPlan.prepass.res, ctx.camPx.w, ctx.camPx.h);
            else  // the denoiser cannot run: the noisy image is applied as it is (still the traced occlusion)
                ctx.ssaoApply =
                    ssao_apply_for_image(aoS, sc, ctx.postPlan.sceneLinear, gpu.is_gl(), out.res, out.out->texture,
                                         ctx.postPlan.prepass.res, ctx.camPx.w, ctx.camPx.h);
        } else if (!rtWarnedAo) {
            rtWarnedAo = true;
            FA_WARN(
                "render",
                "render.rayTracing.ao is on but the ray traced ambient occlusion cannot run on this device ({}). The "
                "camera keeps its screen-space occlusion (PostProcess.ssaoEnabled), if it has one (a camera with no "
                "PostProcess has none; the traced occlusion, where it runs, takes the PostProcess "
                "defaults for radius and intensity then). Hint: set "
                "render.rayTracing.ao to false to silence this.",
                out.why);
        }
    }
    // Per-pixel ray traced global illumination (M79-P4b-1, rt_gi_pixel.hlsl): `raysPerPixel` cosine rays from each pixel's surface, the closest hit shaded
    // with rt_hit plus the grids' light at it (one traced bounce and a cached tail), then the denoiser (Diffuse). The main pass reads the result in place of
    // the probe and ambient term, only while the kernel ran. A kernel or image the device refuses falls back at once for kGiRtRetryFrames frames (said once).
    ctx.giPixel.img = nullptr;
    ctx.giPixel.on = ctx.giPixel.denoised = false;
    ctx.giPixel.res = ResourceId{};
    if (raytracing_on() && ctx.giPixel.want && !(ctx.doMainPass && ctx.postPlan.prepass.valid()))
        rtGiPixelFrame.why = !ctx.doMainPass
                                 ? "this camera does not draw the main pass this frame, so there is no picture to light"
                                 : "the prepass of this camera was not made this frame (its depth and normals are what "
                                   "the rays start from)";
    if (raytracing_on() && ctx.giPixel.want && ctx.doMainPass && ctx.postPlan.prepass.valid()) {
        RtEffectRequest req;
        req.kernel = "rt_gi_pixel";
        req.effect = "gipixel";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = ctx.postPlan.prepass;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        req.raysPerPixel = std::clamp(rtSettings.raysPerPixel, 1, 16);
        fill_rt_hit_request(*this, ctx, req);
        // user0: the rays' reach in metres, the normal offset in metres and per metre of view depth, TMin.
        req.user0[0] = 1000.0f;
        req.user0[1] = ray_offset(0.02f);
        req.user0[2] = 0.002f;
        req.user0[3] = 0.0f;
        // The tail of a hit: the ready realtime GI grids the lit pass reads (their records are the kernel's rows), and the atlas they live in. The atlas is asked
        // when the pass runs (it is made again when the probes change size); with no grid the white image stands in (the kernel never samples it).
        {
            const GiSystem& gis = probes.gi;
            const int giCount = std::min(int(gis.records.size() / std::size_t(kGiRecordFloats)), kRtGiPixelMaxGrids);
            req.giTail.count[0] = std::uint32_t(giCount);
            for (int k = 0; k < giCount; ++k) {
                const float* r = gis.records.data() + std::size_t(k) * std::size_t(kGiRecordFloats);
                std::memcpy(req.giTail.grid0[k], r, 4 * sizeof(float));
                std::memcpy(req.giTail.grid1[k], r + 4, 4 * sizeof(float));
                std::memcpy(req.giTail.grid2[k], r + 8, 4 * sizeof(float));
                std::memcpy(req.giTail.grid3[k], r + 12, 4 * sizeof(float));
            }
            TextureAsset* white = ctx.white;
            req.atlas = [this, giCount, white] {
                if (giCount > 0 && probes.atlas.valid()) return probes.atlas.tex;
                return white->view;
            };
        }
        req.scene = &rtScene;
        req.custom = &rtCustom;
        req.drawCalls = &stats.drawCalls;
        const RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        if (out.valid) {
            ctx.giPixel.img = out.out;
            ctx.giPixel.res = out.res;
            ctx.giPixel.on = true;
            rtGiPixelFrame.declared = true;
            rtGiPixelFrame.imgs.push_back(out.out);
            // The denoiser call is this one function: DenoiseSignal::enabled false (a vendor denoiser takes the signal) draws nothing of it and the
            // kernel's image is read as it is. The kernel's output is the irradiance / pi, not multiplied by an albedo, so what the denoiser filters
            // is already demodulated: the main pass multiplies it by the surface's own albedo, so textures stay sharp.
            const auto denoise = [&](const RtEffectOutput& noisy) {
                const std::uint64_t camKey = fr.cam.entity.bits();
                const std::uint64_t sceneKey =
                    std::hash<std::string>{}(ctx.world.scene_path()) * 1099511628211ull + ctx.world.scene_generation();
                const DenoiseCamera dcam = make_denoise_camera(fr.cam, camKey, postSerial, sceneKey, originShifts,
                                                               ctx.postPlan.prevViewProj, ctx.postPlan.prevValid);
                DenoiseSignal sig;
                // Ray Reconstruction takes the signal (rr_signals): nothing is declared, the history is dropped.
                const bool rrTakesGi = ctx.rr.gi;
                sig.enabled = !rrTakesGi;
                sig.kind = DenoiseKind::Diffuse;
                sig.id = kRtGiPixelSignalId;
                sig.name = "gipixel";
                // The indirect light is smooth (and multiplied by the albedo after): half size, guided upsample.
                sig.halfRes = true;
                DenoiseInputs din;
                din.noisy.res =
                    noisy.res;  // the imported image: the denoiser's passes read it after the kernel wrote it
                din.noisy.view = noisy.out->texture;
                din.prepass.res = ctx.postPlan.prepass.res;
                din.prepass.targets = ctx.postPlan.prepass.targets;
                din.width = ctx.camPx.w;
                din.height = ctx.camPx.h;
                return rtDenoiser.add_passes(graph, transient_targets(), gpu, dcam, sig, din, &stats.drawCalls,
                                             plan.name);
            };
            const DenoiseOutput den = denoise(out);
            if (den.valid) {
                ctx.giPixel.res = den.res;
                ctx.giPixel.denoised = true;
            }
        } else {
            ctx.rr.gi = false;
            rrSignalsFrame.gi = false;
            rtGiPixelFrame.why = out.why;
            rtGiPixelFallbackReason = out.why + " (the probe and ambient light is used; the rays are tried again in " +
                                      std::to_string(kGiRtRetryFrames) + " frames)";
            rtGiPixelFallbackUntil = frameSerial + std::uint64_t(kGiRtRetryFrames);
            if (!rtWarnedGiPixel) {
                rtWarnedGiPixel = true;
                FA_WARN("render",
                        "render.rayTracing.gi is \"perPixel\" but the ray traced per-pixel global illumination cannot "
                        "run on this device ({}). The surfaces keep the probe and ambient light. Hint: set "
                        "render.rayTracing.gi to \"off\" or \"probes\" to silence this.",
                        out.why);
            }
        }
    }
    // Ray traced translucency (M79-P3b, rt_refract.hlsl): one compute pass after the TLAS and the prepass; the main pass hands its image to the
    // refraction copy. A device that refuses the kernel or the image leaves the screen-space refraction, said once.
    ctx.rtTranslucency.img = nullptr;
    ctx.rtTranslucency.res = ResourceId{};
    if (raytracing_on() && ctx.rtTranslucency.want && ctx.doMainPass && ctx.postPlan.prepass.valid() &&
        rtScene.active()) {
        RtEffectRequest req;
        req.kernel = "rt_refract";
        req.effect = "translucency";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = ctx.postPlan.prepass;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        req.raysPerPixel = 1;
        fill_rt_hit_request(*this, ctx, req);
        // user0: the offset after an interface in metres and per metre of the segment (small: the walls of nested volumes
        // are millimetres apart), the widest cone's tangent, the rays' TMax. user1: MeshRenderer glass the ray goes into,
        // one behind another, and whether the camera may be inside a volume.
        req.user0[0] = 0.001f;
        req.user0[1] = 0.0001f;
        req.user0[2] = 0.35f;
        req.user0[3] = 10000.0f;
        req.user1[0] = float(rtSettings.glassLayers);
        req.user1[1] = rtScene.inside_volume(fr.cam.position) ? 1.0f : 0.0f;
        req.scene = &rtScene;
        req.drawCalls = &stats.drawCalls;
        const RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        if (out.valid) {
            ctx.rtTranslucency.img = out.out;
            ctx.rtTranslucency.res = out.res;
        } else if (!rtWarnedTranslucency) {
            rtWarnedTranslucency = true;
            FA_WARN(
                "render",
                "render.rayTracing.translucency is on but the ray traced translucency cannot run on this device ({}). "
                "Glass and liquids keep the screen-space refraction. Hint: set render.rayTracing.translucency to false "
                "to silence this.",
                out.why);
        }
    }
    // The path tracer (M79-P5a, rt_pathtrace.hlsl): one compute pass after the TLAS and the prepass accumulates the samples; the main pass draws the
    // image over the opaque picture. A device that refuses the kernel or the image keeps the raster picture, said once.
    ctx.pathTrace.img = nullptr;
    ctx.pathTrace.res = ResourceId{};
    if (raytracing_on() && ptSettings.enabled) {
        ptState.status.active = false;
        ptState.status.failure
            .clear();  // the last camera's refusal of this frame (render.pathtrace); plan_job reads each camera's own
    }
    if (raytracing_on() && ctx.pathTrace.want && ctx.doMainPass && ctx.postPlan.prepass.valid() && rtScene.active()) {
        RtEffectRequest req;
        req.kernel = "rt_pathtrace";
        req.effect = "pathtrace";
        req.job = plan.name;
        req.after = plan.name + "/rt-accel";
        req.width = ctx.camPx.w;
        req.height = ctx.camPx.h;
        req.prepass = ctx.postPlan.prepass;
        req.camera = &fr.cam;
        req.zeroToOne = ctx.z01;
        req.frameSerial = frameSerial;
        req.raysPerPixel = 1;
        fill_rt_hit_request(*this, ctx, req);
        fill_path_trace_lights(req.lights, ctx.lights);
        req.scene = &rtScene;
        req.drawCalls = &stats.drawCalls;
        req.user1[1] = rtScene.inside_volume(fr.cam.position) ? 1.0f : 0.0f;  // the camera may be inside a glass volume
        const render::PathTracerSettings cfg = ptSettings;
        const bool lightsUsed = cfg.lights && req.lights.count[0] > 0;
        const std::uint64_t settingsHash = path_trace_settings_hash(cfg, req.hit, req.lights);
        PathTraceJobState* job =
            &ptState.jobs[plan.name];  // std::map: the node stays until rt_begin_frame purges it or clears the state
        job->lastFrame = frameSerial;
        render::PathTracerStatus* status = &ptState.status;
        RtScene* scene = &rtScene;
        // The full kernel also reads the grid's lights, the sky's entry and the fog: what changes them starts the image
        // again. Read when the pass runs, as the kernel's own values are.
        std::function<void(RtSceneLightFrame&)> sceneLight;
        if (rtSettings.surfaces == render::RtSurfaceDetail::Full) sceneLight = req.sceneLight;
        req.prepare = [this, cfg, lightsUsed, settingsHash, sceneLight, job, status,
                       scene](RtEffectParams& params, const RtEffectImage& image) {
            std::uint64_t hash = settingsHash;
            if (sceneLight) {
                RtSceneLightFrame lit{};
                sceneLight(lit);
                hash = path_trace_scene_light_hash(hash, lit.params, lightGrid.fills(), probes.skyKey);
            }
            const PathTraceStep step = path_trace_step(*job, cfg, path_trace_camera_hash(params), scene->content_hash(),
                                                       hash, image.serial, image.width, image.height);
            path_trace_fill_params(params, cfg, step, lightsUsed);
            status->active = true;
            status->samples = job->samples;
            status->width = image.width;
            status->height = image.height;
            if (!step.reset.empty()) {
                status->lastReset = step.reset;
                if (step.reset != "start") ++status->resets;
            }
            return step.what;
        };
        const RtEffectOutput out = rtEffects.add_pass(graph, gpu, req);
        if (out.valid) {
            ctx.pathTrace.img = out.out;
            ctx.pathTrace.res = out.res;
            job->failure.clear();
        } else {
            ptState.status.failure = out.why;  // the kernel or the image could not be made: render.pathtrace says why
            job->failure = out.why;
        }
        if (!out.valid && !rtWarnedPathTrace) {
            rtWarnedPathTrace = true;
            FA_WARN("render",
                    "render.pathTracer is on but the path tracer cannot run on this device ({}). The frame is the "
                    "raster one. Hint: set "
                    "render.pathTracer.enabled to false to silence this.",
                    out.why);
        }
    }
    // The screen-space ambient occlusion (renderer_ssao.h): its images are made from the prepass before the main pass,
    // which applies them after the opaque meshes (main_pass). Only a job that draws the world and has the prepass
    // declares them. A frame the path tracer draws (its pass is declared and expected to run: its image is drawn over
    // the opaque picture, which has its own occlusion) makes no SSAO passes, and neither does the frame that tries the
    // pass again after a refusal and has it accepted (`retry`: one decision a frame). The retry frame keeps the ray
    // traced occlusion (rt-ao) all the same, so a retry that is refused again does not swap the occlusion technique for
    // one frame. A declared pass that cannot run (the scene offers no mesh) leaves this one.
    if (postfx3d_on() && !ctx.rtAo.on &&
        !(ctx.pathTrace.res.valid() && (ctx.pathTrace.expected || ctx.pathTrace.retry)) && ctx.doMainPass &&
        ctx.doPrepass && fr.wantWorld && ctx.postPlan.ssao.enabled && ctx.postPlan.prepass.valid())
        ssao.add_passes(graph, transient_targets(), gpu, ctx.postPlan.ssao, ssao_camera(fr.cam), ctx.postPlan.prepass,
                        ctx.postPlan.rect, physW, physH, ctx.postPlan.sceneLinear, &stats.drawCalls, plan.name,
                        &ctx.ssaoApply);
    if (ctx.doMainPass) {
        std::vector<ResourceId> reads;
        if (ctx.postPlan.prepass.valid()) reads.push_back(ctx.postPlan.prepass.res);
        if (rtShadowRes.valid()) reads.push_back(rtShadowRes);
        if (ctx.tint.res.valid()) reads.push_back(ctx.tint.res);
        if (rtShadowPlainRes.valid()) reads.push_back(rtShadowPlainRes);
        if (rtShadowUnpackedRes.valid()) reads.push_back(rtShadowUnpackedRes);
        if (ctx.rtTranslucency.res.valid()) reads.push_back(ctx.rtTranslucency.res);
        if (ctx.waterRt.res.valid()) reads.push_back(ctx.waterRt.res);  // M109-W2e: the water's traced mirror
        if (ctx.pathTrace.res.valid()) reads.push_back(ctx.pathTrace.res);
        if (ctx.giPixel.res.valid()) reads.push_back(ctx.giPixel.res);
        if (ctx.ssaoApply.valid) reads.push_back(ctx.ssaoApply.ao);
        if (ctx.litMode == 1) reads.push_back(lightRes);
        if (cookieRes.valid()) reads.push_back(cookieRes);
        if (ctx.gi2d.active && ctx.gi2d.cascadePasses > 0) reads.push_back(ctx.gi2d.irradiance);
        if (ctx.doShadows) reads.push_back(shadowRes);
        if (ctx.envActive) reads.push_back(envRes);
        if (ctx.physMainOn) reads.push_back(skyLutRes);
        if (!ctx.clearByLoad) reads.push_back(game);  // LOAD: a second camera or the HUD job continues the picture
        reads.insert(reads.end(), shown.begin(), shown.end());
        // Screen-space global illumination (renderer_ssgi.h) reads this frame's opaque picture: the main pass is split around its
        // passes. A job that does not run it keeps the one pass it had.
        int mainPhase = 0;
        soft_declare(ctx, graph, reads, envRes);  // they stand in for the screen-space bounce where they run
        if (postfx3d_on() && !plan.view && fr.wantWorld && ctx.doPrepass && ctx.postPlan.ssgi.enabled &&
            !ctx.softApply.valid && !(ctx.pathTrace.res.valid() && (ctx.pathTrace.expected || ctx.pathTrace.retry))) {
            SsgiFrame sf = ssgi_frame(ctx, plan, game);
            ssgi.add_passes(graph, transient_targets(), gpu, ctx.postPlan.ssgi, sf, &stats.drawCalls, plan.name,
                            &ctx.ssgiApply, [&] {
                                add("game-opaque", reads, {game},
                                    [this, &ctx](const PassContext& c) { main_pass(ctx, c, 1); });
                                mainPhase = 2;
                            });
            if (ctx.ssgiApply.valid) {
                reads.push_back(ctx.ssgiApply.delta);
                if (ctx.clearByLoad) reads.push_back(game);  // the second half loads what the first stored
            }
        }
        add(plan.view      ? "view"
            : fr.wantWorld ? "game"
                           : "game-hud",
            std::move(reads), {game}, [this, &ctx, mainPhase](const PassContext& c) { main_pass(ctx, c, mainPhase); });
        const bool probed = forceVelocity && (!probeCameraOnly || probeCamera == fr.cam.entity.bits());
        if (probed && velRes.valid())
            add(
                "velocity-probe", {velRes}, {},
                [this, &ctx, velRes](const PassContext& c) {
                    if (const Target* v = transient_targets().get(c.handle(velRes)))
                        velocity_probe_pass(ctx, *v, velocityProbe, "velocity-probe");
                },
                true);
        // The test copies of the G-buffer's images (RendererTestAccess::read_gbuffer).
        if (forceGbuffer && ctx.doGbuffer && (!probeCameraOnly || probeCamera == fr.cam.entity.bits())) {
            for (int k = 0; k < 2; ++k) {
                const ResourceId src = k == 0 ? gbAlbedoRes : gbMaterialRes;
                add(
                    k == 0 ? "gbuffer-albedo-probe" : "gbuffer-material-probe", {src}, {},
                    [this, &ctx, src, k](const PassContext& c) {
                        if (const Target* g = transient_targets().get(c.handle(src)))
                            velocity_probe_pass(ctx, *g, gbufferProbe[k],
                                                k == 0 ? "gbuffer-albedo-probe" : "gbuffer-material-probe",
                                                kPrepassViewRaw4);
                    },
                    true);
            }
        }
        if (probed && ctx.postPlan.reactive.valid())
            add(
                "reactive-probe", {ctx.postPlan.reactive.res}, {},
                [this, &ctx](const PassContext& c) {
                    if (const Target* v = transient_targets().get(c.handle(ctx.postPlan.reactive.res)))
                        velocity_probe_pass(ctx, *v, reactiveProbe, "reactive-probe");
                },
                true);
        if (mesh3d_on() && ctx.debugPrepass) {
            // The debug view "motionVectors" paints the velocity image (the prepass's depth and normals are not part of it).
            const bool vv = debugView == DebugView::MotionVectors && velRes.valid();
            // The debug views "albedo" and "material" paint the thin G-buffer's images (M79-P0c).
            const ResourceId viewRes = debugView == DebugView::Albedo     ? gbAlbedoRes
                                       : debugView == DebugView::Material ? gbMaterialRes
                                       : vv                               ? velRes
                                                                          : prepassRes;
            add("prepass-view", {viewRes, game}, {game}, [this, &ctx, viewRes](const PassContext& c) {
                const Target* t = transient_targets().get(c.handle(viewRes));
                if (t) prepass_view_pass(ctx, *t);
            });
        }
        // Virtual textures: which pages the view needs, a small image copied into a buffer the CPU reads a frame later.
        int vtPhase = 0;
        if (!ctx.vtUse.empty() && ctx.camPx.w > 0 && ctx.camPx.h > 0 && gpu.debug_view_float_counts() &&
            gpu.debug_view_ready() &&
            (vtExact || vtFeedback.due(ctx.vtSignature, frameSerial, assets->virtual_textures().idle(), vtPhase))) {
            const int longest = std::max(ctx.camPx.w, ctx.camPx.h);
            const int div =
                vtExact ? (longest + render::kVtFeedbackExact - 1) / render::kVtFeedbackExact : render::kVtFeedbackDiv;
            TransientDesc dd;
            dd.width = std::max(ctx.camPx.w / div, 1);
            dd.height = std::max(ctx.camPx.h / div, 1);
            dd.format = gpu.debug_view_target_format();
            dd.label = plan.name + "/vt-feedback";
            if (render::VtFeedback::Copy* copy = vtFeedback.begin(gpu.device(), dd.width, dd.height)) {
                copy->phase = vtPhase;
                copy->bias = ctx.fuScene.fa_env_horizon[3] - std::log2(float(ctx.camPx.w) / float(dd.width));
                const ResourceId vtRes = graph.create_transient(dd);
                add("vt-feedback", {}, {vtRes}, [this, &ctx, vtRes, copy](const PassContext& c) {
                    if (const Target* t = transient_targets().get(c.handle(vtRes))) vt_feedback_pass(ctx, *t, *copy);
                });
                add(
                    "vt-feedback-copy", {vtRes}, {},
                    [this, vtRes, copy](const PassContext& c) {
                        if (const Target* t = transient_targets().get(c.handle(vtRes)))
                            vtFeedback.copy(gpu, gpu.commands(), *copy, t->texView);
                    },
                    true);
            }
        }
        // M88, the counting debug views (plan_debug_view): the camera's meshes and quads again into an image of their own, painted over
        // the camera's rectangle by "prepass-view".
        if (mesh3d_on() && ctx.doDebugView) {
            TransientDesc dd;
            dd.width = ctx.camPx.w;
            dd.height = ctx.camPx.h;
            dd.format = gpu.debug_view_target_format();
            dd.label = plan.name + "/debug-view";
            const ResourceId dvRes = graph.create_transient(dd);
            add("debug-view", {}, {dvRes}, [this, &ctx, dvRes](const PassContext& c) {
                if (const Target* t = transient_targets().get(c.handle(dvRes))) debug_view_pass(ctx, *t);
            });
            if (forceDebugProbe && (!probeCameraOnly || probeCamera == fr.cam.entity.bits()))
                add(
                    "debug-view-probe", {dvRes}, {},
                    [this, &ctx, dvRes](const PassContext& c) {
                        if (const Target* t = transient_targets().get(c.handle(dvRes))) {
                            velocity_probe_pass(ctx, *t, debugViewProbe, "debug-view-probe", kPrepassViewRaw4);
                            debugViewProbeUnit = ctx.debugUnit;
                            debugViewProbeCap = ctx.debugUnit < 1.0f && debugView != DebugView::UvDensity
                                                    ? float(kDebugViewByteCap)
                                                    : 0.0f;
                        }
                    },
                    true);
            add("prepass-view", {dvRes, game}, {game}, [this, &ctx, dvRes](const PassContext& c) {
                if (const Target* t = transient_targets().get(c.handle(dvRes))) prepass_view_pass(ctx, *t);
            });
        }
    }
    ResourceId coverageRes;
    if (ctx.doCoverage) {  // a sprite outline: the 2D world's alpha in an RGBA8 transient, read by the final pass
        TransientDesc cdsc;
        cdsc.width = ctx.camPx.w;
        cdsc.height = ctx.camPx.h;
        cdsc.format = TargetFormat{gpu::PixelFormat::Rgba8, gpu::PixelFormat::None, 1};
        cdsc.label = plan.name + "/sprite-coverage";
        coverageRes = graph.create_transient(cdsc);
        ctx.postPlan.coverage = PrepassRef{coverageRes, &transient_targets()};
        add("sprite-coverage", {}, {coverageRes}, [this, &ctx, coverageRes](const PassContext& c) {
            const Target* t = transient_targets().get(c.handle(coverageRes));
            if (t) coverage_pass(ctx, *t);
        });
    }
    // A capture through a camera: its custom passes run over the picture the main pass drew, in the order of their
    // places, as one chain (a view job has no final pass to cut). The picture is the view's resolved image, as the
    // game's is for the bloom.
    if (customshaders_on() && plan.customPost && plan.target && ctx.postPlan.custom.any()) {
        const BloomTarget dst{ctx.msaa ? plan.target->resolveColorAtt : plan.target->colorAtt, gpu::View{}, 1};
        customPost.add_passes(graph, transient_targets(), gpu, sceneFx, ctx.postPlan.custom,
                              (1u << kPostSlotCount) - 1u, ctx.postPlan.rect, physW, physH, game, plan.target->texView,
                              dst, gpu.scene_format(), ctx.postPlan.prepass, fr.linear, fr.time, fr.weather,
                              fr.weather2, &stats.drawCalls, stats.materialFallbacks, plan.name);
    }
    if (!plan.last) return;

    // ---- the post-processing stack of the frame (postprocess.h): bloom -> the final pass of every camera -> the HUD -> the colour filter ----
    filterActive = false;
    hudActive = false;
    outActive = false;
    outFilterActive = false;
    screenActive = false;
    finalEncoded = false;
    // The picture the frame shows when finish_output is done (the display screen, render.screen, reads it): the last pass that wrote it.
    ResourceId shownRes;
    const Target* shownTarget = nullptr;
    // The upscale stage (M76-P3a, render_upscale.h): the finished picture of the render resolution (`srcRes`, held by `srcTarget`) is
    // brought to the output size, the screen-space items are drawn over it there (hud-over-upscale), and the colour filter, which
    // must reach them, runs after. Nothing is declared (and no image made) unless Renderer::set_upscale_stage is on and the game
    // is drawn below the output size.
    auto finish_output_core = [&](ResourceId srcRes, const Target* srcTarget, const PostPlan* filterPlan) {
        outputPassLog.clear();
        if (!upscale_active() || plan.view) return;
        // With the items for it (hudOut) the image was made, with its depth, by plan_job for the format the picture has here; else it is made now.
        // When it cannot be made the picture stays at the render resolution and the items stay in it, where plan_job (hudOut false) left them.
        if (!ensure_output_target(outTarget, "output", ctx.hudOut ? outTarget.format.color : srcTarget->format.color,
                                  false))
            return;
        const ResourceId outRes = graph.import_target("output", outTarget.colorAtt.id,
                                                      import_desc(targetW, targetH, outTarget.format, "output"));
        // The temporal upscalers (the TAA resolve, MetalFX and the vendor SDKs) also read the camera's prepass (depth) and the velocity, when they exist.
        std::vector<ResourceId> upReads{srcRes};
        upscalePrepass = PrepassRef{};
        upscaleVelocity = VelocityRef{};
        upscaleReactive = PrepassRef{};
        upscaleGbufAlbedo = upscaleGbufMaterial = PrepassRef{};
        if (upscalers_on() &&
            (upscaleImpl == render::UpscaleImpl::Temporal || upscaleImpl == render::UpscaleImpl::MetalFx ||
             render::vendor_impl_index(upscaleImpl) >= 0) &&
            upscaleTaa.on && !postCams.empty()) {
            const PostPlan& cam0 = postCams.front()->postPlan;
            upscalePrepass = cam0.prepass;
            upscaleVelocity = cam0.velocity;
            upscaleReactive = cam0.reactive;
            if (upscalePrepass.valid()) upReads.push_back(upscalePrepass.res);
            if (upscaleVelocity.valid()) upReads.push_back(upscaleVelocity.res);
            if (upscaleReactive.valid()) upReads.push_back(upscaleReactive.res);
            // The thin G-buffer, only a camera that made it for Ray Reconstruction (plan_job asked) has one.
            upscaleGbufAlbedo = cam0.gbufferAlbedo;
            upscaleGbufMaterial = cam0.gbufferMaterial;
            if (upscaleGbufAlbedo.valid() && upscaleGbufMaterial.valid()) {
                upReads.push_back(upscaleGbufAlbedo.res);
                upReads.push_back(upscaleGbufMaterial.res);
            } else {
                upscaleGbufAlbedo = upscaleGbufMaterial = PrepassRef{};
            }
            // The reflections Ray Reconstruction denoises: their image is read for the hit distance guide, after the kernel wrote it.
            if (upscaleReflectImg && upscaleReflectRes.valid()) upReads.push_back(upscaleReflectRes);
        }
        add(render::kPassUpscale, std::move(upReads), {outRes}, [this](const PassContext& c) {
            outputPassLog.push_back(render::kPassUpscale);
            run_upscale(outTarget, c);
        });
        shownRes = outRes;  // the items drawn over it (hud-over-upscale) and the generated frame write the same image
        shownTarget = &outTarget;
        // The colour filter (a screen-space item needs it too: it runs after them). Decided here because frame generation must see what it shows.
        const bool filterOn = ctx.hudOut && filterPlan && filterPlan->colorFilter != 0 &&
                              ensure_output_target(outFilterTarget, "output-filtered", gpu.display_format(), false);
        // Frame generation (M78, render_framegen.h): the provider is handed the picture BEFORE the screen-space items, which are drawn into the
        // same image, so it is copied first; the dispatch comes after them. Only a temporal frame has the jitter, the depth and the motion.
        // With the colour filter on, the swapchain shows the filtered picture, so the copy is made through the same filter (it is graded exactly
        // as the picture is: a generated frame between two graded ones is graded too) and the dispatch comes after the filter, with the
        // filtered image as the picture shown.
        const render::FrameGenPassPlan fgPlan = render::plan_framegen_passes(
            upscalers_on() && framegen.wants_dispatch() && temporalFrame && upscaleTaa.on && !postCams.empty(),
            ctx.hudOut);
        ResourceId hudlessRes;
        if (!fgPlan.copyHudless && hudlessTarget.color.id && ++hudlessIdleFrames >= kOutputIdleFrames)
            destroy_target(gpu.device(), hudlessTarget);  // the copy has not been needed for a while
        if (upscalers_on() && fgPlan.copyHudless) {
            hudlessIdleFrames = 0;
            if (ensure_output_target(hudlessTarget, "output-hudless",
                                     filterOn ? gpu.display_format() : outTarget.format.color, false)) {
                hudlessRes = graph.import_target("output-hudless", hudlessTarget.colorAtt.id,
                                                 import_desc(targetW, targetH, hudlessTarget.format, "output-hudless"));
                add(render::kPassFrameGenHudless, {outRes}, {hudlessRes},
                    [this, grade = filterOn ? *filterPlan : PostPlan{}, filterOn](const PassContext& c) {
                        framegen_hudless_copy(c, filterOn ? &grade : nullptr);
                    });
            }
        }
        // A frame without the copy it needs is not handed over (the hudless image is not the picture with the items).
        const bool dispatchFrame = upscalers_on() && fgPlan.dispatch && (!fgPlan.copyHudless || hudlessRes.valid());
        auto add_framegen = [&](ResourceId shownRes) {
            if (!dispatchFrame) return;
            std::vector<ResourceId> reads{shownRes};
            if (hudlessRes.valid()) reads.push_back(hudlessRes);
            if (upscalePrepass.valid()) reads.push_back(upscalePrepass.res);
            if (upscaleVelocity.valid()) reads.push_back(upscaleVelocity.res);
            add(render::kPassFrameGen, std::move(reads), {shownRes},
                [this, fgPlan, filterOn](const PassContext& c) { framegen_pass(fgPlan, filterOn, c); });
        };
        if (!ctx.hudOut) {
            add_framegen(outRes);
            return;
        }
        std::vector<ResourceId> reads{outRes};
        reads.insert(reads.end(), shown.begin(), shown.end());
        add(render::kPassHudOverUpscale, std::move(reads), {outRes}, [this, &ctx](const PassContext&) {
            outputPassLog.push_back(render::kPassHudOverUpscale);
            hud_pass(ctx, outTarget, "output-hud");
        });
        if (filterOn) {
            const ResourceId filtered =
                graph.import_target("output-filtered", outFilterTarget.color.id,
                                    import_desc(targetW, targetH, outFilterTarget.format, "output-filtered"));
            add(render::kPassOutputColorFilter, {outRes}, {filtered}, [this, pp = *filterPlan](const PassContext&) {
                outputPassLog.push_back(render::kPassOutputColorFilter);
                post_pass(pp, false, pp.colorFilter, false, outTarget.texView, assets->white()->view, gpu::View{},
                          outFilterTarget, "color-filter", false);
                outFilterActive = true;
            });
            add_framegen(filtered);
        } else {
            add_framegen(outRes);
        }
    };
    // The display screen (render.screen, renderer_screen.cpp): one pass over the finished picture, after the screen-space items and the generated
    // frame, with the colour filter at its end (the cameras handed it over: PostPlan::screenFilter). Declared only while the mode is not "none":
    // a frame without it has no pass and no image. The pattern follows the pixels of the low-resolution picture when it is on, so a picture the
    // upscale stage already placed in the design-size image (hud "native") is read as placed.
    auto finish_output = [&](ResourceId srcRes, const Target* srcTarget, const PostPlan* filterPlan) {
        shownRes = srcRes;
        shownTarget = srcTarget;
        finish_output_core(srcRes, srcTarget, filterPlan);
        // A set_screen between update() and the render may have turned the mode off (and freed the images): no screen then.
        if (!screenLive || screen.mode == render::ScreenMode::None || plan.view || !shownTarget || !shownRes.valid())
            return;
        const bool placed = lowActive && shownTarget == &outTarget;
        if (!screen_prepare(*shownTarget, placed)) {
            // The images could not be made now (a resize since update() reserved them): the picture is shown without the screen, but the cameras
            // handed the colour filter over to the screen pass, so it is drawn here as the frame without a screen would have drawn it.
            if (!filterPlan || filterPlan->screenFilter == 0) return;
            PostPlan fp = *filterPlan;
            fp.colorFilter = fp.screenFilter;
            fp.screenFilter = 0;
            const Target* src = shownTarget;
            Target* dst = nullptr;
            bool toOutput = false, toHud = false;
            if (src == &outTarget) {
                // At the output size: the image the output filter of the upscale stage would have written.
                if (ensure_output_target(outFilterTarget, "output-filtered", gpu.display_format(), false)) {
                    dst = &outFilterTarget;
                    toOutput = true;
                }
            } else if (src == &filterTarget) {
                // The final pass already wrote the filter image: the filter goes to the image the HUD pass uses, whichever of the two the frame shows.
                if (ensure_hud_target()) {
                    dst = &hudTarget;
                    toHud = true;
                }
            } else if (ensure_filter_target()) {
                dst = &filterTarget;
            }
            if (!dst) return;  // the error of the image is logged: the filter is lost this frame
            const ResourceId filtered = graph.import_target("screen-fallback-filtered", dst->color.id,
                                                            import_desc(dst->w, dst->h, dst->format, "color-filter"));
            add("color-filter", {shownRes}, {filtered}, [this, fp, src, dst, toOutput, toHud](const PassContext&) {
                post_pass(fp, false, fp.colorFilter, false, src->texView, assets->white()->view, gpu::View{}, *dst,
                          "color-filter", toHud);
                if (toOutput) {
                    outFilterActive = true;
                } else if (toHud) {
                    hudActive = true;
                    filterActive = false;
                } else {
                    filterActive = true;
                }
            });
            return;
        }
        const Target* from = shownTarget;
        ResourceId fromRes = shownRes;
        if (screen.mode == render::ScreenMode::Text) {
            // The picture reduced to one texel per cell; the screen pass draws the glyphs from that.
            const ResourceId cellsRes =
                graph.import_target("screen-cells", textCells.colorAtt.id,
                                    import_desc(textCells.w, textCells.h, textCells.format, "screen-cells"));
            add(render::kPassScreenCells, {fromRes}, {cellsRes}, [this, src = shownTarget](const PassContext& c) {
                outputPassLog.push_back(render::kPassScreenCells);
                screen_cells_pass(*src, c);
            });
            fromRes = cellsRes;
        }
        if (render::screen_persistence(screen) > 0.0f && screenHist[0].color.id && screenHist[1].color.id) {
            stillWork.history =
                std::max(stillWork.history, render::still_frames(render::screen_persistence(screen)) + 1);
            const int now = screenHistNow;
            screenHistNow ^= 1;
            Target& hist = screenHist[now];
            const ResourceId histRes = graph.import_target("screen-history", hist.colorAtt.id,
                                                           import_desc(hist.w, hist.h, hist.format, "screen-history"));
            add(render::kPassScreenHistory, {fromRes}, {histRes}, [this, src = shownTarget, now](const PassContext& c) {
                outputPassLog.push_back(render::kPassScreenHistory);
                screen_history_pass(*src, now, c);
            });
            from = &hist;
            fromRes = histRes;
        }
        const ResourceId screenRes =
            graph.import_target("screen", screenTarget.colorAtt.id,
                                import_desc(screenTarget.w, screenTarget.h, screenTarget.format, "screen"));
        const int filter = filterPlan ? filterPlan->screenFilter : 0;
        add(render::kPassScreen, {fromRes}, {screenRes}, [this, from, filter](const PassContext& c) {
            outputPassLog.push_back(render::kPassScreen);
            screen_pass(*from, filter, c);
        });
    };
    for (auto it = autoExposures.begin(); it != autoExposures.end();) {
        if (it->second.frame + 1 < postSerial) {  // its camera has not asked for two frames
            if (it->second.exposure) it->second.exposure->release();
            it = autoExposures.erase(it);
        } else {
            ++it;
        }
    }
    if (postCams.empty()) {  // no camera drew a pixel
        finish_output(game, &gameTarget, nullptr);
        frameShown = shownRes;
        return;
    }
    for (DrawContext* c : postCams)
        if (c->postPlan.fx.outline && !c->postPlan.outline_source().valid())
            c->postPlan.skip_outline();  // no image to read
    // The frame's bloom and colour filter are the first camera's (the one that draws first); everything else is the camera's own.
    const PostPlan& pp = postCams.front()->postPlan;
    // The final pass reads the outline's image, and hands its view to post.glsl (a pass that is not the final one has none).
    auto outline_view = [](const PostPlan& plan_, const PassContext& c, PostPlan& use) {
        use = plan_;
        const Target* t = use.fx.outline ? use.outline_source().target(c) : nullptr;
        if (use.fx.outline && !(t && t->texView.id))
            use.skip_outline();  // the pass did not get the image: drawn without
        return t && use.fx.outline ? t->texView : gpu::View{};
    };
    // The custom post passes of PostProcess.customPasses (renderer_custom_post.h) at one place of the stack: every
    // camera's own, over its rectangle of the picture, where the built-in passes of the camera before and after leave
    // it. Where a pass that works on the game picture in place writes: the multisampled image (resolved at the end of
    // the pass) when the screen-space items are drawn into it after, else the resolved image.
    auto game_dst = [&]() {
        return ctx.hudAfterBloom && ctx.msaa
                   ? BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples}
                   : BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
    };
    auto custom_slot = [&](PostSlot slot) {
        for (DrawContext* c : postCams) {
            if (!customshaders_on() || !c->postPlan.custom.any_in(slot)) continue;
            customPost.add_passes(graph, transient_targets(), gpu, sceneFx, c->postPlan.custom, 1u << int(slot),
                                  c->postPlan.rect, physW, physH, game, gameTarget.texView, game_dst(),
                                  gpu.scene_format(), c->postPlan.prepass, c->postPlan.sceneLinear, fr.time, fr.weather,
                                  fr.weather2, &stats.drawCalls, stats.materialFallbacks, c->plan.name);
        }
    };
    custom_slot(PostSlot::Main);
    // The subsurface scattering of every camera (renderer_subsurface.h): the blur of the light the sss-draw pass left in its images, and the change it makes
    // added to the camera's rectangle of the picture the main pass drew (the blended meshes are in it, as the fog sees them).
    for (DrawContext* c : postCams) {
        if (!postfx3d_on() || !c->postPlan.sss.on || !c->postPlan.sssLight.valid() || !c->postPlan.sssParams.valid())
            continue;
        sssFx.add_passes(graph, transient_targets(), gpu, c->postPlan.sss, c->postPlan.sssLight, c->postPlan.sssParams,
                         c->postPlan.rect, physW, physH, game, game_dst(), &stats.drawCalls, c->plan.name);
    }
    // The volumetric fog of every camera (renderer_volumetric.h): its march image blended over the camera's rectangle of the picture the main pass drew (the
    // blended meshes are in it), before the reflections, the sun shafts and the rest of the stack.
    for (DrawContext* c : postCams) {
        if (!postfx3d_on() || !c->postPlan.vol.on || !c->postPlan.prepass.valid() || !c->postPlan.volImage.valid())
            continue;
        const BloomTarget volDst =
            ctx.hudAfterBloom && ctx.msaa
                ? BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples}
                : BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
        volFx.add_apply(graph, transient_targets(), gpu, c->postPlan.vol, c->postPlan.volImage, c->postPlan.rect, physW,
                        physH, game, volDst, c->postPlan.prepass, &stats.drawCalls, c->plan.name);
    }
    // Screen-space reflections of every camera (renderer_ssr.h), over its rectangle of the scene colour, on the picture the main pass drew (the ambient occlusion
    // and the fog are already in it), before the sun shafts, the depth of field and the rest of the stack.
    for (DrawContext* c : postCams) {
        if (!postfx3d_on() || !c->postPlan.ssr.any() || !c->postPlan.prepass.valid()) continue;
        if (c->postPlan.ssr.intensity <= 0.0f && !c->postPlan.rtReflectImg)
            continue;  // the ray traced reflections' own plan, and none were traced
        const BloomTarget ssrDst =
            ctx.hudAfterBloom && ctx.msaa
                ? BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples}
                : BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
        ssr.add_passes(graph, transient_targets(), gpu, c->postPlan.ssr, c->postPlan.rect, physW, physH, game,
                       gameTarget.texView, ssrDst, c->postPlan.prepass, &stats.drawCalls, c->plan.name,
                       c->postPlan.rtReflectImg, c->postPlan.rtReflectRes, &c->postPlan.rtGlossy);
    }
    custom_slot(PostSlot::AfterSsr);
    // The sun shafts of every camera (renderer_fog.h), over its rectangle of the scene colour, before the depth of field. (The fog is
    // drawn in the main pass.)
    for (DrawContext* c : postCams) {
        if (!c->postPlan.fogFx.shafts || !c->postPlan.prepass.valid()) continue;
        const BloomTarget fogDst =
            ctx.hudAfterBloom && ctx.msaa
                ? BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples}
                : BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
        fogFx.add_passes(graph, transient_targets(), gpu, c->postPlan.fogFx, c->postPlan.rect, physW, physH, game,
                         gameTarget.texView, fogDst, c->postPlan.prepass, &stats.drawCalls, c->plan.name);
    }
    // The underwater view of every camera that is in a Water (renderer_underwater.h), over its rectangle of the scene colour, after the sun shafts
    // and before the temporal antialiasing.
    for (DrawContext* c : postCams) {
        if (!postfx3d_on() || !c->postPlan.underwater.any() || !c->postPlan.prepass.valid()) continue;
        const BloomTarget uwDst =
            ctx.hudAfterBloom && ctx.msaa
                ? BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples}
                : BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
        underwaterFx.add_passes(graph, transient_targets(), gpu, c->postPlan.underwater, c->postPlan.rect, physW, physH,
                                game, gameTarget.texView, uwDst, c->postPlan.prepass, &stats.drawCalls, c->plan.name);
    }
    // Temporal antialiasing of every camera (renderer_taa.h): the jittered picture resolved with its history, over the camera's rectangle of
    // the scene colour, after the sun shafts (and the custom passes "after:ssr", which are in it) and before the depth of field. The camera's
    // history lives in the TaaFx: a camera that is not planned a frame loses it.
    if (framePost) taa.sweep(postSerial);
    if (framePost) ssgi.sweep(postSerial);
    soft_end_frame();
    for (DrawContext* c : postCams) {
        if (!postfx3d_on() || !c->postPlan.taa.on) continue;
        stillWork.antialiasing =
            std::max(stillWork.antialiasing, render::still_frames(double(c->postPlan.taa.feedback)));
        const BloomTarget taaDst =
            ctx.hudAfterBloom && ctx.msaa
                ? BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples}
                : BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
        taa.add_passes(graph, gpu, c->postPlan.taa, c->postPlan.rect, physW, physH, game, gameTarget.texView, taaDst,
                       c->postPlan.prepass, c->postPlan.velocity, c->postPlan.reactive, assets->white()->view,
                       &stats.drawCalls, c->plan.name);
    }
    custom_slot(PostSlot::AfterShafts);
    // Depth of field and motion blur of every camera (renderer_dof.h), over its rectangle of the scene colour and before the bloom.
    for (DrawContext* c : postCams) {
        // The tiltShift depth of field reads no prepass: a camera without one still draws it.
        if (!postfx3d_on() || !c->postPlan.sceneFx.any() ||
            !(c->postPlan.prepass.valid() || (c->postPlan.sceneFx.dof && c->postPlan.sceneFx.tilt)))
            continue;
        const BloomTarget fxDst =
            ctx.hudAfterBloom && ctx.msaa
                ? BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples}
                : BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
        sceneFx.add_passes(graph, transient_targets(), gpu, c->postPlan.sceneFx, c->postPlan.rect, physW, physH, game,
                           gameTarget.texView, fxDst, c->postPlan.prepass, c->postPlan.velocity, assets->white()->view,
                           &stats.drawCalls, c->plan.name);
    }
    custom_slot(PostSlot::AfterDof);
    if (pp.bloom.enabled) {
        BloomTarget dst;
        if (ctx.hudAfterBloom && ctx.msaa) {
            // Glow into the multisampled image (resolved again at the end of the composite pass) so the HUD pass below
            // can load it. Reads the already resolved image of the main pass.
            dst = BloomTarget{gameTarget.colorAtt, gameTarget.resolveAtt, gameTarget.samples};
        } else {
            // The finished frame: the resolved image when MSAA is on (the main pass already resolved into it).
            dst = BloomTarget{ctx.msaa ? gameTarget.resolveColorAtt : gameTarget.colorAtt, gpu::View{}, 1};
        }
        // The lens dirt: its texture, or a white one the composite ignores (intensity 0) when there is none.
        const gpu::View dirt = pp.bloom.dirt.empty() ? assets->white()->view : assets->texture(pp.bloom.dirt)->view;
        bloom.add_passes(graph, transient_targets(), gpu, pp.bloom, physW, physH, game, gameTarget.texView, dst, dirt,
                         &stats.drawCalls, plan.name);
    }
    custom_slot(PostSlot::AfterBloom);
    const bool hudItems = fr.wantScreen && (!ctx.gScreen.batches.empty() || !ctx.gDebugScreen.batches.empty());
    if (ctx.hudAfterBloom && hudItems && !ctx.hudOut) {
        std::vector<ResourceId> reads{game};
        reads.insert(reads.end(), shown.begin(), shown.end());
        add("hud-over-bloom", std::move(reads), {game},
            [this, &ctx](const PassContext&) { hud_pass(ctx, gameTarget, "game-hud"); });
    }
    // The final pass of every camera that has one: exposure, tonemap and the output encode (and the colour filter, when nothing is drawn
    // in between) in one pass over the camera's rectangle.
    bool anyFinal = false;
    for (const DrawContext* c : postCams) anyFinal = anyFinal || c->postPlan.final_pass();
    ResourceId finishRes = game;  // the picture the upscale stage reads: the last pass below that wrote it
    const Target* finishTarget = &gameTarget;
    if (anyFinal && (ctx.hudAfterPost || ensure_filter_target())) {
        const bool hud = ctx.hudAfterPost;
        const ResourceId dest =
            hud ? graph.import_target("game-post", hudTarget.colorAtt.id,
                                      import_desc(physW, physH, gameTarget.format, "game-post"))
                : graph.import_target("game-filtered", filterTarget.color.id,
                                      import_desc(physW, physH, filterTarget.format, "game-filtered"));
        // The colour filter works on what the screen shows, the interface included: with the interface over the picture it is a pass of
        // its own after it, else it is part of each final pass.
        const int filter =
            hud || ctx.hudOut ? 0 : pp.colorFilter;  // with hudOut the filter runs after the items, at the output size
        finishRes = dest;
        finishTarget = hud ? &hudTarget : &filterTarget;
        // The rectangles of the cameras with a final pass. When they tile the picture every pixel is written by one of them; else a first
        // pass with the plan of an empty stack (the encode of a linear scene, a copy of a gamma one, the colour filter) fills the picture and
        // the cameras draw over it. A camera without a stack that draws over one with a stack gets that plain pass over its own rectangle
        // too (the stack of the camera below must not reach its pixels).
        struct Rc {
            int x0, y0, x1, y1;
        };
        auto rect_of = [&](const PostPlan& p) {
            return p.rect.whole(physW, physH) ? Rc{0, 0, physW, physH}
                                              : Rc{p.rect.x, p.rect.y, p.rect.x + p.rect.w, p.rect.y + p.rect.h};
        };
        auto overlap = [](const Rc& a, const Rc& b) {
            return a.x0 < b.x1 && b.x0 < a.x1 && a.y0 < b.y1 && b.y0 < a.y1;
        };
        std::vector<Rc> stacked;
        std::int64_t area = 0;
        bool disjoint = true;
        for (const DrawContext* c : postCams) {
            if (!c->postPlan.final_pass()) continue;
            const Rc r = rect_of(c->postPlan);
            for (const Rc& o : stacked) disjoint = disjoint && !overlap(r, o);
            stacked.push_back(r);
            area += std::int64_t(r.x1 - r.x0) * std::int64_t(r.y1 - r.y0);
        }
        // Not needed when the first camera has a stack and covers the whole picture: its pass draws every pixel.
        const bool firstCoversAll =
            postCams.front()->postPlan.final_pass() && postCams.front()->postPlan.rect.whole(physW, physH);
        const bool needBase = !firstCoversAll && !(disjoint && area == std::int64_t(physW) * std::int64_t(physH));
        PostPlan basePlan;
        basePlan.sceneLinear = pp.sceneLinear;
        basePlan.linear = pp.sceneLinear;
        basePlan.colorFilter = pp.colorFilter;
        bool first =
            true;  // the first pass that writes the destination draws every pixel it covers; the others keep what the passes before them drew
        // The picture between two pieces of a final pass cut by custom passes: the game target (mid -1) or one of the
        // images of ldrMid.
        struct Where {
            ResourceId res;
            int mid = -1;
        };
        ResourceId midRes[2];
        bool anyLdr = false;
        for (const DrawContext* c : postCams) anyLdr = anyLdr || c->postPlan.customLdr;
        if (anyLdr)
            for (int i = 0; i < 2; ++i)
                if (ldrMid[i].valid(gpu.device()))
                    midRes[i] = graph.import_target(i == 0 ? "post-mid-0" : "post-mid-1", ldrMid[i].colorAtt.id,
                                                    import_desc(physW, physH, ldrMid[i].format, "post-mid"));
        // One piece of a camera's final pass (all of it when no custom pass cuts it): the stages of `slice` over the
        // camera's rectangle, from `from` into the image `toMid` of ldrMid or, -1, into the destination.
        auto piece = [&](const std::string& job, const std::string& name, const PostPlan& use, AutoExposure* exposure,
                         ResourceId evRes, const PostRect& rect, const PostSlice& slice, const Where& from,
                         int toMid) -> Where {
            const bool autoExp = evRes.valid() && slice.has(kStageScene);
            const bool toDest = toMid < 0;
            const bool outline = use.fx.outline && slice.has(kStageOutline);
            std::vector<ResourceId> reads{from.res};
            if (autoExp) reads.push_back(evRes);
            if (outline) reads.push_back(use.outline_source().res);
            if (toDest && !first) reads.push_back(dest);
            const bool load = toDest && !first;
            if (toDest) first = false;
            add_job(job, name, std::move(reads), {toDest ? dest : midRes[toMid]},
                    [this, use, autoExp, exposure, outline_view, filter, rect, load, hud, slice, outline,
                     fromMid = from.mid, toMid](const PassContext& c) {
                        PostPlan drawn;
                        gpu::View aux{};
                        if (outline)
                            aux = outline_view(use, c, drawn);
                        else
                            drawn = use;
                        const gpu::View src = fromMid < 0 ? gameTarget.texView : ldrMid[fromMid].texView;
                        const bool lastPiece = toMid < 0;
                        Target& out = lastPiece ? (hud ? hudTarget : filterTarget) : ldrMid[toMid];
                        post_pass(drawn, true, filter, autoExp, src,
                                  autoExp ? exposure->ev_view() : assets->white()->view, aux, out, "post",
                                  lastPiece && hud, rect, load, slice);
                        if (!lastPiece) return;
                        if (hud)
                            hudActive = true;
                        else
                            filterActive = true;
                        finalEncoded = true;
                    });
            return Where{toDest ? dest : midRes[toMid], toMid};
        };
        // The custom passes of the display-referred places in `slots`, on the picture `at` (where the pieces before
        // them left it).
        auto custom_here = [&](const DrawContext* c, std::uint32_t slots, const Where& at) {
            if (!customshaders_on() || slots == 0) return;
            const bool onMid = at.mid >= 0;
            const Target& pic = onMid ? ldrMid[at.mid] : gameTarget;
            const BloomTarget to = onMid ? BloomTarget{pic.colorAtt, gpu::View{}, 1} : game_dst();
            customPost.add_passes(graph, transient_targets(), gpu, sceneFx, c->postPlan.custom, slots, c->postPlan.rect,
                                  physW, physH, at.res, pic.texView, to, onMid ? pic.format.color : gpu.scene_format(),
                                  c->postPlan.prepass, false, fr.time, fr.weather, fr.weather2, &stats.drawCalls,
                                  stats.materialFallbacks, c->plan.name);
        };
        auto declare = [&](const DrawContext* c, const std::string& job, const char* name, const PostPlan& use,
                           AutoExposure* exposure, ResourceId evRes, const PostRect& rect) {
            Where cur{game, -1};
            if (use.customLdr) {
                // Cut the final pass after every stage that has a custom pass at its place and something to do before
                // it, and at no other: places with nothing drawn between them share one cut, and a custom pass before
                // any stage that does something works on the picture as it is.
                const std::uint32_t cuts = use.ldr_cuts();
                std::uint32_t pending = 0;  // the places whose passes run before the next piece
                int from = kStageScene, part = 0;
                for (int i = kStageScene; i < kStageTail; ++i) {
                    const PostSlot slot = PostSlot(int(PostSlot::AfterTonemap) + i);
                    if (!use.custom.any_in(slot)) continue;
                    if ((cuts >> i) & 1u) {
                        custom_here(c, pending, cur);
                        pending = 0;
                        cur = piece(job, "post-part" + std::to_string(part++), use, exposure, evRes, rect,
                                    PostSlice{from, i}, cur, cur.mid == 0 ? 1 : 0);
                        from = i + 1;
                    }
                    pending |= 1u << int(slot);
                }
                custom_here(c, pending, cur);
                piece(job, name, use, exposure, evRes, rect, PostSlice{from, kStageTail}, cur, -1);
                return;
            }
            piece(job, name, use, exposure, evRes, rect, PostSlice{}, cur, -1);
        };
        if (needBase) declare(nullptr, plan.name, "post-base", basePlan, nullptr, ResourceId{}, PostRect{});
        for (std::size_t i = 0; i < postCams.size(); ++i) {
            DrawContext* c = postCams[i];
            const PostPlan& cp = c->postPlan;
            if (cp.final_pass()) {
                ResourceId evRes;
                AutoExposure* exposure = nullptr;
                if (cp.autoExposure && c->plan.eye == 1 && stereoExposure.exposure) {
                    exposure = stereoExposure.exposure;  // the first eye metered and adapted for both
                    evRes = stereoExposure.ev;
                } else if (cp.autoExposure) {
                    ExposureSlot& slot = autoExposures[c->fr.cam.entity.bits()];
                    if (!slot.exposure) slot.exposure = std::make_unique<AutoExposure>();
                    slot.frame = postSerial;
                    exposure = slot.exposure.get();
                    evRes = exposure->add_passes(graph, transient_targets(), gpu, cp, game, gameTarget.texView, fr.dt,
                                                 postSerial, &stats.drawCalls, c->plan.name, physW, physH);
                    if (evRes.valid() && fr.dt > 0.0f && cp.adaptationSpeed > 0.0f) {
                        // The frames to come are short ones, however long the pause before this one was.
                        const double kept = std::exp(-double(cp.adaptationSpeed) * std::min(double(fr.dt), 1.0 / 60.0));
                        stillWork.exposure = std::max(stillWork.exposure, render::still_frames(kept));
                    }
                    if (c->plan.eye == 0) stereoExposure = {exposure, evRes};
                }
                declare(c, c->plan.name, "post", cp, exposure, evRes, cp.rect);
                continue;
            }
            // No stack: the plain pass, only where a stack drawn before it reaches its pixels.
            bool covered = false;
            const Rc mine = rect_of(cp);
            for (std::size_t j = 0; j < i && !covered; ++j)
                covered = postCams[j]->postPlan.final_pass() && overlap(mine, rect_of(postCams[j]->postPlan));
            if (covered) declare(c, c->plan.name, "post", basePlan, nullptr, ResourceId{}, cp.rect);
        }
        if (hud) {
            // The picture went into hudTarget (its multisampled image kept), the screen-space items are drawn over it, and the colour
            // filter (it works on what the screen shows, the items included) copies it into filterTarget.
            std::vector<ResourceId> hudReads{dest};
            hudReads.insert(hudReads.end(), shown.begin(), shown.end());
            add("hud-over-post", std::move(hudReads), {dest},
                [this, &ctx](const PassContext&) { hud_pass(ctx, hudTarget, "game-post-hud"); });
            if (pp.colorFilter != 0 && ensure_filter_target()) {
                const ResourceId filtered =
                    graph.import_target("game-filtered", filterTarget.color.id,
                                        import_desc(physW, physH, filterTarget.format, "game-filtered"));
                add("color-filter", {dest}, {filtered}, [this, pp](const PassContext&) {
                    post_pass(pp, false, pp.colorFilter, false, hudTarget.texView, assets->white()->view, gpu::View{},
                              filterTarget, "color-filter", false);
                    filterActive = true;
                });
                finishRes = filtered;
                finishTarget = &filterTarget;
            }
        }
    } else if (pp.colorFilter != 0 && !ctx.hudOut && ensure_filter_target()) {
        // Only the colour filter (PostProcess.colorFilterEnabled / colorFilterMode): a copy of the game target through the filter.
        const ResourceId filtered = graph.import_target(
            "game-filtered", filterTarget.color.id, import_desc(physW, physH, filterTarget.format, "game-filtered"));
        add("color-filter", {game}, {filtered}, [this, pp](const PassContext&) {
            post_pass(pp, false, pp.colorFilter, false, gameTarget.texView, assets->white()->view, gpu::View{},
                      filterTarget, "color-filter", false);
            filterActive = true;
        });
        finishRes = filtered;
        finishTarget = &filterTarget;
    }
    finish_output(finishRes, finishTarget, &pp);
    frameShown = shownRes;
}

}  // namespace fa
