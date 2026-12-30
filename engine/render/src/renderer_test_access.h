// Test accessors of the renderer (never a public header: engine code and games do not call them). A test that has to
// look inside the renderer (its GPU objects, the frame graph of the last frame, the counts of its pools, the history
// images of the custom post passes) includes this header and calls the free functions below; they go through
// RendererTestAccess, the one friend of Renderer, so Impl stays closed. RendererTestAccess is defined in renderer.cpp.
#pragma once

#include <array>
#include <cstdint>
#include <functional>
#include <string>
#include <vector>

#include "fa/platform/hdr_output.h"
#include "fa/render/probe.h"
#include "fa/render/renderer.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/crowd_render.h"
#include "gpu/types.h"

namespace fa {
namespace gpu {
class Device;
}
namespace render {

class Gpu;
class FrameGraph;
struct PreparedMesh;
struct MeshAsset;
class RtScene;
class RtEffects;
struct PvCounters;
class LightGridScene;
class RtGiProbes;
class RtDenoiser;
class WaterRenderer;
class ShellsRenderer;
class OceanFft;
class GpuScene;
class VisibilityBuffer;
class Ssgi;
class SoftRays;
class AssetVirtual;
class Assets;
namespace soft {
class ClipWorld;
}

// The targets the frame graph's transients are made of (target_pool.h's TargetPoolStats).
struct TransientPoolStats {
    int live = 0, inUse = 0, created = 0, reused = 0, destroyed = 0;
};
// The ring of images that hold the shadow rows of the 2D lights: how many it holds now and how many images were made
// since the renderer was, and how many sprite contours of ShadowCaster2D were extracted from alpha (shadow2d.h).
struct ShadowRowsStats {
    int slots = 0, uploads = 0, contours = 0;
};

// How many times the physical sky drew its tables (renderer_sky_phys.h): the air's, the picture's view and the
// environment's.
struct SkyBuilds {
    int air = 0, view = 0, envView = 0;
};

// What the decal atlas holds (renderer_decals.cpp): how many times it was built, the paths it was asked for, and the
// "keeps no CPU copy" warnings given (once per texture).
struct DecalAtlasProbe {
    std::uint64_t builds = 0;
    std::vector<std::string> known;
    int noCopyWarnings = 0;
};

// One slot of the 2D GI field (gi2d.h) as the last frame left it.
struct Gi2dFieldInfo {
    bool exists = false, ready = false;
    int width = 0, height = 0, passes = 0, emitters = 0, occluders = 0;
    double texel = 0.0, originX = 0.0, originY = 0.0;
    // The cascades (M74-P3b): their count, cascade 0's probe spacing, the irradiance image's size, whether it holds a
    // finished frame (the next frame's history) and whether the last frame ran the priming chain (the bounce had no
    // history).
    int cascades = 0, probeSpacing = 0, irradianceWidth = 0, irradianceHeight = 0;
    bool irradianceReady = false, history = false, primed = false;
};

// The images of the upscale stage that live at the output size (M76 POL-UPSCALE): outTarget (the picture the
// screen-space items are drawn over), its depth image, outFilterTarget (the colour filter after the items) and the
// spatial upscaler's target.
// The images of the text screen (render.screen.mode "text"): the glyph atlas, the picture of one texel per cell and the screen's own image; all
// false / zero while the mode is not on.
struct ScreenTextInfo {
    bool atlas = false, cells = false, target = false, palette = false;
    int atlasW = 0, atlasH = 0, cellsW = 0, cellsH = 0, cellW = 0, cellH = 0, glyphs = 0,
        builds = 0;  // builds: atlases drawn so far
};
struct OutputTargetsInfo {
    bool out = false, outDepth = false, filter = false, spatial = false;
    int outW = 0, outH = 0, outSamples = 0;
};

}  // namespace render

struct RendererTestAccess {
    // GeometryCache: the limits on decoded frames, the frames asked from files and the track uploads so far, and the box
    // of what is on screen for an entity (false when nothing is).
    static void geo_cache_limits(Renderer& r, std::uint64_t perCache, std::uint64_t total);
    // Mesh clusters: draw the depth prepass with compacted indices (the default) or not, and how many draws have so far.
    static void set_cluster_compaction(Renderer& r, bool on);
    static std::uint64_t cluster_compacted_draws(Renderer& r);
    static std::uint64_t geo_cache_reads(Renderer& r);
    static std::uint64_t geo_cache_uploads(Renderer& r);
    static std::uint64_t geo_cache_animations(Renderer& r);  // tracks with every frame on the GPU
    static std::uint64_t geo_cache_loading(Renderer& r);     // ... and on their way there
    // The most bytes they may take together, and the builds one nobody plays is kept for.
    static void geo_cache_anim_limits(Renderer& r, std::uint64_t total, std::uint64_t keepBuilds);
    static bool geo_cache_bounds(Renderer& r, const World& world, Entity e, Vec3& lo, Vec3& hi);
    static render::Gpu* gpu(Renderer& r);
    // M129.3a: the records of render.gpuDriven and their cuts of mesh clusters (renderer_gpu_scene.h); null before init.
    static render::GpuScene* gpu_scene(Renderer& r);
    static render::VisibilityBuffer* visibility(Renderer& r);
    // M126.2b: the pool of the ProbeVolumes after the last frame (renderer_probe_volumes.h).
    static render::PvCounters probe_volume_counters(const Renderer& r);
    // M128.2: the virtual textures of the asset cache; null before init.
    static render::AssetVirtual* virtual_textures(Renderer& r);
    static render::Assets* assets(Renderer& r);  // the asset cache; null before init
    // M126.2c: makes the frames behave as on a GPU that cannot capture probes (mode realtime).
    static void deny_probe_captures(Renderer& r, bool deny);
    static gpu::Device* device(Renderer& r);  // null before init
    // Where eye `eye` of the last frame drawn in two eyes was: position and view direction in the world. False without one.
    static bool eye_camera(Renderer& r, int eye, Vec3& position, Vec3& forward);
    // M109-W4b: the ocean's FFT detail (renderer_ocean_fft.h): its state, and the switch that makes the frames behave as on a GPU without compute shaders.
    static render::OceanFft* ocean_fft(Renderer& r);
    static const render::FrameGraph* frame_graph(Renderer& r);
    static render::TransientPoolStats transient_stats(Renderer& r);
    static render::ShadowRowsStats shadow_rows_stats(Renderer& r);
    static int post_history_images(Renderer& r);
    // M126.1: the screen-space global illumination (renderer_ssgi.h: its histories); null before init.
    static render::Ssgi* ssgi(Renderer& r);
    // M126.4: the software rays (soft_rays.h); null before init.
    static render::SoftRays* soft_rays(Renderer& r);
    // M129.4b2: the records of the GPU scene the rays of the frame being drawn are given (renderer_gpu_scene.h); how
    // many are held now, which between frames is none.
    static std::size_t ray_records(Renderer& r);
    // Records read so far to make the list of them, the ray tracing scene and the software rays' world, one by one.
    static std::array<std::uint64_t, 3> ray_walks(Renderer& r);
    // The entities whose matrix of the frame before is kept for motion vectors.
    static std::size_t motion_histories(Renderer& r);
    // M75.4b: the rebases the renderer followed, whether it is registered as an origin observer of `world`, and the
    // rebases its 2D GI fields followed.
    static std::uint64_t origin_shifts(Renderer& r);
    static bool origin_watched(Renderer& r, const World* world);
    static std::uint64_t gi2d_shifts(Renderer& r);
    // M75.2b: the depth reduce passes run so far, and the cameras that keep a depth pyramid.
    static int hiz_reduces(Renderer& r);
    // M79 P1s: the ray tracing scene (rt_scene.h); null before init.
    static render::RtScene* rt_scene(Renderer& r);
    // M109 W1: the 3D water renderer (renderer_water.h: the ribbons it built, the memory it holds); null before init.
    static render::WaterRenderer* waters(Renderer& r);
    // M111.5: the layers of the Shells components (renderer_shells.h: the layer items the last view made); null before init.
    static render::ShellsRenderer* shells(Renderer& r);
    // M79-P2a-1: the shaders and images of the ray traced effects (rt_effect.h); null before init.
    static render::RtEffects* rt_effects(Renderer& r);
    // M125: the grid of lights (light_grid_scene.h); null before init.
    static render::LightGridScene* light_grid(Renderer& r);
    // M79-P4a: the GI probes updated by rays (rt_gi.h); null before init.
    static render::RtGiProbes* rt_gi(Renderer& r);
    // M79 POLISH-RA: the "the kernel reads the atlas" flag (RtGiParams::grid3[2]) of each dispatch the last frame
    // planned for the probes.
    static std::vector<float>
    gi_rt_bounce_flags(Renderer& r);  // empty until gi_log_rt_bounce(r, true) was called before the frame
    static void gi_log_rt_bounce(Renderer& r, bool on);
    // M79 POLISH-RA: the cameras the path tracer keeps an accumulation state for (PathTraceState::jobs).
    static std::size_t path_trace_jobs(Renderer& r);
    // M79 POLISH-last-A: sets the refusal the next frame's plan reads for one camera's path tracer pass
    // (PathTraceJobState::failure; the frame's own declaration of a pass that is accepted clears it again). False when
    // the camera has no accumulation state.
    static bool path_trace_set_failure(Renderer& r, const std::string& job, const std::string& why);
    // M79 POLISH-last-F: adds a later camera's per-pixel GI image that did not run (ran=false) to each frame's, so the
    // one that ran is not the last: tells the status's OR from "the last camera" (only the main camera traces, so no
    // scene makes two).
    static void gi_pixel_last_not_run(Renderer& r, bool on);
    // M79-P2a-2: the draws of the last frame that read the sun's shadow from the ray traced image, and those that took
    // min(image, cascades).
    struct RtShadowDraws {
        int mask = 0, withCascades = 0, local = 0,
            many = 0;  // M125.3b: the draws lit by the reservoirs' image
    };
    static RtShadowDraws rt_shadow_draws(Renderer& r);
    // Whether the last frame's reservoirs of rayTracing.localShadows "many" joined those of the frame before.
    static bool rt_many_reused(Renderer& r);
    // The light of "many" without the denoiser, so that a test sees what the reservoirs themselves give.
    static void rt_many_raw(Renderer& r, bool raw);
    // M79-P4b-1: the opaque draws of the last frame that read the per-pixel GI image (`on`) and those drawn with it
    // bound that kept the probes (`off`).
    struct GiPixelDraws {
        int on = 0, off = 0;
    };
    static GiPixelDraws rt_gi_pixel_draws(Renderer& r);
    static render::RtDenoiser* rt_denoiser(Renderer& r);  // the soft sun shadow's denoiser; null before init
    static std::string rt_effect_failure(Renderer& r);    // RtEffects::failure()
    static int hiz_cameras(Renderer& r);
    // The view-projection the renderer keeps of `camera`'s last frame (what motion blur reprojects from); false when it
    // keeps none.
    static bool prev_view_proj(Renderer& r, Entity camera, Mat4& out);
    // M76: the jittered view-projection and the jitter in render pixels the renderer keeps of `camera`'s last frame
    // (what the temporal passes resolve their history with); false when it keeps none.
    static bool prev_jittered(Renderer& r, Entity camera, Mat4& jittered, Vec2& jitterPx);
    // M76: jitter every camera with `phases` (0 = back to the rule: only a stack with TemporalAA on that the renderer
    // draws), so a test or the pass that turns TemporalAA on can run the jitter before the effect is drawn.
    static void force_jitter(Renderer& r, int phases);
    // M76: every camera asks for the velocity image (as the effects that read it will), and the frame keeps a copy of
    // the last camera's. read_velocity gives that copy after a frame: `out` = w * h * 4 floats (RGBA, top row first),
    // rg = uvPrev - uvCurr or 1024. False + `error` when no frame drew one (the GPU makes no RG16F image, or no opaque
    // mesh was drawn).
    static void force_velocity(Renderer& r, bool on);
    // Whether the last job the renderer planned (a frame's camera or a capture) asked for the velocity image
    // (PostPlan::needsVelocity).
    static bool last_job_needs_velocity(Renderer& r);
    // M78: whether the images of the DLSS Ray Reconstruction guides (the normal and roughness, the albedos, the depth)
    // exist now.
    static bool rr_guide_images(Renderer& r);
    // M79-P4b-2: whether the hit distance guide of the ray traced reflections (the R32F image made while they go to Ray
    // Reconstruction) exists now, and the DenoiseSignal ids the engine's denoiser gives the per-pixel GI and the
    // reflections (RtDenoiser::last_reset asks by camera and signal).
    static bool rr_hit_image(Renderer& r);
    static std::uint32_t rt_gi_pixel_signal_id();
    static std::uint32_t rt_reflect_signal_id();
    // M79 POLISH-RB: whether the engine's denoiser keeps the ray traced signals because a frame left to Ray
    // Reconstruction was drawn without it (Impl::rrSignalsLost), and a way to set it (a transient disagreement has no
    // other natural cause: every refusal of the provider sets rrFailed).
    static bool rr_signals_lost(Renderer& r);
    static void set_rr_signals_lost(Renderer& r, bool lost);
    // Whether DLSS Ray Reconstruction was refused for the run (rrFailed) and the reason it says.
    static bool rr_failed(Renderer& r);
    // Whether the program of the hit distance guide was made (RrGuidesPrep) and whether it failed.
    static bool rr_hit_program_failed(Renderer& r);
    // M79-P0c: makes the programs of the Ray Reconstruction guides (the normal and depth pass and the albedo pass that
    // reads the thin G-buffer) on this GPU and says whether both pipelines are valid, with the formats the renderer
    // draws them with. No NVIDIA GPU or DLSS needed.
    static bool rr_guide_programs(Renderer& r);
    // M79-P0c, the thin G-buffer: every camera asks for it (as DLSS Ray Reconstruction and the debug views albedo and
    // material do), and the frame keeps a copy of the last camera's two images. read_gbuffer(0 = albedo, 1 = material)
    // gives that copy after a frame: `out` = w * h * 4 floats (RGBA, top row first, the RGBA8 values as 0..1). False +
    // `error` when no frame drew one (the GPU makes no such image, or no opaque mesh).
    static void force_gbuffer(Renderer& r, bool on);
    static bool read_gbuffer(Renderer& r, int which, std::vector<float>& out, int& w, int& h, std::string* error);
    // M88, the counting debug views: with the probe on, every frame drawn with set_debug_view Overdraw, Cost or UvDensity keeps a copy
    // of the last camera's image of counts. read_debug_view gives it after the frame: `out` = w * h * 4 floats (RGBA, top row first),
    // red decoded to the count (or the texels per pixel) whatever the image's format; for uvDensity g = 1 where the mesh has no texture
    // coordinates, b = 1 where it has no texture, a = 1 where a mesh was drawn. False + `error` when no frame drew one.
    // force_debug_rgba8 makes the views use the RGBA8 image of a GPU that cannot blend half floats (the capped counts).
    static void force_debug_probe(Renderer& r, bool on);
    static void force_debug_rgba8(Renderer& r, bool on);
    static bool read_debug_view(Renderer& r, std::vector<float>& out, int& w, int& h, std::string* error);
    // With several cameras in a frame the probe holds the last one's images; this names the only camera whose images it
    // copies (a null entity: every camera again).
    static void probe_camera(Renderer& r, Entity camera);
    // M76-P1c: behave as a GPU that cannot render to RG16F (Gpu::velocity_ready() false): no velocity image, no
    // previous-model work, one warning.
    static void force_no_velocity_target(Renderer& r, bool on);
    // M76-P1d: behave as a GPU that cannot sample RGBA32F in the vertex stage (the previous joint palettes cannot be
    // read: skinned draws write the sentinel, one warning), and as one whose palette image holds only `rows` rows of
    // 1024 texels (a skinned draw takes 3 texels a joint). The skinned draws that get no palette are drawn in
    // their bind pose (the current palettes) and write the sentinel vector (the previous ones), with one warning each.
    static void force_no_palette_sampling(Renderer& r, bool on);
    static void set_palette_row_cap(Renderer& r, int rows);
    // M115.2 (baked_animation.h): hands the renderer the agents of crowds for the frames that follow (until the next call; empty = none): for each
    // Crowd entity (one with a MeshRenderer, which is then not drawn itself) its baked clips by CrowdInstance::clipIndex, and the agents.
    struct BakedCrowd {
        Entity crowd;
        std::vector<std::shared_ptr<const BakedClip>> clips;
    };
    static void submit_baked(Renderer& r, const std::vector<BakedCrowd>& crowds,
                             const std::vector<CrowdInstance>& agents);
    struct BakedProbe {
        int items = 0;             // agents the last camera job drew from baked frames
        int full = 0;              // agents with a live pose
        int impostors = 0;         // agents drawn as cards
        int dropped = 0;           // agents left out
        int frames = 0;            // distinct baked frames they showed
        int proxies = 0;           // frames the renderer keeps (alive across frames)
        std::uint64_t texels = 0;  // palette texels of the proxies kept
        int models = 0;            // Crowd entities whose skeleton and clips the renderer keeps
        int bakedClips = 0;        // baked clips its cache holds
    };
    static BakedProbe baked_probe(const Renderer& r);
    // M105: the renderer says once that a camera's SpriteFx rows passed the table's cap (the cap is the palette image's, so
    // set_palette_row_cap lowers it); a test that counts that warning on the shared renderer makes it say it again.
    static void reset_sprite_fx_warning(Renderer& r);
    // M108.1: the renderer says each morph warning once (a flag per renderer, not per process); a test that counts one on the renderer
    // the whole suite shares makes it say it again.
    static void reset_morph_warnings(Renderer& r);
    // M108.1: puts a hand-built mesh into the asset cache under `key` (a MeshRenderer.mesh), uploaded like a loaded glTF: what the morph
    // target tests draw before the glTF importer fills MorphData. False when the key is taken already.
    static bool adopt_mesh(Renderer& r, const std::string& key, render::PreparedMesh& mesh);
    // M108.1: the uploaded mesh `key` (null when not loaded): its parts' morph images (SubMesh::morphTargets / morphMaxDelta).
    static const render::MeshAsset* find_mesh(Renderer& r, const std::string& key);
    // Virtual shadow maps: what the renderer found out about the GPU (0 not asked, 1 it can, -1 it cannot), set to another
    // value and the old one returned (the warning is due again); and the rows of the page table uploaded so far.
    static int set_virtual_shadows_support(Renderer& r, int support);
    static std::uint64_t kept_rows_written(Renderer& r);
    // Loads the texture and gives its average colour (three floats; null before init).
    static const float* texture_average(Renderer& r, const std::string& path);
    // The same for a mesh made at run time ("mesh:N"; null when it was not drawn).
    static const render::MeshAsset* find_procedural(Renderer& r, const std::string& id);
    // M108.1: the bytes of twin data the custom materials hold for their morph variants (a few words each: the twin text is read again at
    // the first morphed draw, never kept).
    static std::size_t material_morph_twin_bytes(Renderer& r);
    // How many palette images the renderer has made (or made again, bigger) so far: a scene whose skin count changes from frame to frame makes
    // none after its biggest frame.
    static std::size_t palette_image_allocs(Renderer& r);
    static bool read_velocity(Renderer& r, std::vector<float>& out, int& w, int& h, std::string* error);
    // M76-P1d: the same for the reactive mask of the last camera (the first channel of each texel holds the mask,
    // 0..1).
    static bool read_reactive(Renderer& r, std::vector<float>& out, int& w, int& h, std::string* error);
    // M76: what the cameras of the last frame were jittered by, in render pixels (CameraInfo::jitterPx), in draw order.
    static std::vector<Vec2> last_jitter(Renderer& r);
    // M76-P4b: the texture LOD bias of the cameras of the last frame (CameraInfo::mipBias), in draw order.
    static std::vector<float> last_mip_bias(Renderer& r);
    static int ldr_cut_format(Renderer& r);
    // M76-P2: the temporal antialiasing (renderer_taa.h): the history images alive, whether `camera`'s last resolve
    // blended with its history, how often a history was started, the format of the histories (sg_pixel_format as an
    // int), whether the renderer gave the effect up, and 8-bit histories as a GPU without half-float targets has.
    static int taa_images(Renderer& r);
    // M124: whether the image of both eyes side by side (one pass) is held now.
    static bool stereo_wide(Renderer& r);
    // One pass draws each mesh once over each half (true), as Direct3D does, or twice the instances (false).
    static void set_eyes_by_half(Renderer& r, bool on);
    static bool eyes_by_half(Renderer& r);
    static bool taa_used_history(Renderer& r, Entity camera);
    static int taa_resets(Renderer& r);
    static int taa_format(Renderer& r);
    static bool taa_unavailable(Renderer& r);
    static bool
    taa_upscale_unavailable(Renderer& r);  // the upscaler's history was refused (the cameras' flag is taa_unavailable)
    static void taa_set_budget(Renderer& r,
                               std::uint64_t bytes);  // the bytes the TAA histories may take together (0: the default)
    static void taa_force_rgba8(Renderer& r, bool force);
    // M76 POL-LAST-B: the frames in a row without the stage after which its images are freed.
    static int output_idle_frames();
    // M76 POL-UPSCALE: which of the output-size images the renderer holds now (valid, with their depth).
    static render::OutputTargetsInfo output_targets(Renderer& r);
    // M80-P3b: the images the text screen holds now, and a switch that makes the next frame's screen images fail (as a GPU that cannot make them):
    // the frame then shows the picture without the screen, the colour filter included.
    static render::ScreenTextInfo screen_text(Renderer& r);
    static void screen_fail_images(Renderer& r, bool fail);
    // POLISH 2a: the next frame's screen_reserve works and its screen_prepare fails (a resize between update and the render that the GPU
    // cannot make the images for); how many times create_targets ran; the id of the screen's image (0: none), to tell a kept image from a new one.
    static void screen_fail_prepare(Renderer& r, bool fail);
    static int target_builds(Renderer& r);
    static std::uint64_t screen_image_id(Renderer& r);
    // M76-P4: the temporal upscaler: the jitter phases the last frame asked of its camera (0: the frame was not
    // jittered for it), the implementation the last frame's upscale stage used (render::UpscaleImpl as an int), and
    // whether its last resolve blended with the history.
    static int upscale_phases(Renderer& r);
    static int upscale_impl(Renderer& r);
    static bool upscale_used_history(Renderer& r);
    // M78-P1: the vendor upscalers: vendor_failed: provider `index` (0 dlss, 1 xess, 2 fsr) refused a frame and is off
    // for the run.
    static bool vendor_failed(Renderer& r, int index);
    // M78-P5a: frame generation. output_passes: the passes of the output stage the last frame ran, in order (upscale,
    // framegen-hudless, hud-over-upscale, framegen); hudless_target_alive: the picture-before-the-items copy exists.
    static std::vector<std::string> output_passes(Renderer& r);
    static bool hudless_target_alive(Renderer& r);
    // The images the provider is handed with the colour filter on: the filtered picture the swapchain shows (the output
    // of "output-color-filter") and the copy before the items; read_hudless reads the copy back as RGBA8 display values
    // (false when there is none).
    static gpu::Image filtered_output_image(Renderer& r);
    static gpu::Image hudless_image(Renderer& r);
    static bool read_hudless(Renderer& r, std::vector<std::uint8_t>& rgba, int& w, int& h);
    // A headless test renderer has no window swapchain for a provider's hook: this tells the controller the device was
    // made with the hooks (what a windowed renderer with RendererDesc::frameGeneration is told), so a fake provider can
    // start. Call it before set_frame_generation.
    static void framegen_assume_hooked(Renderer& r);
    // M76-P5b: MetalFX. mfx_failed: the renderer gave it up (creation or a frame failed); mfx_encoded: frames the
    // scaler encoded since it was made; mfx_generation: scalers made; mfx_reset: the last MetalFX temporal frame reset
    // the scaler's history. Hooks: the next scaler creation fails, and the sign of the jitter and of the motion handed
    // to MetalFX (-1 flips it, to show the sign matters).
    static bool mfx_failed(Renderer& r);
    static int mfx_encoded(Renderer& r);
    static int mfx_generation(Renderer& r);
    static bool mfx_reset(Renderer& r);
    static void mfx_force_create_failure(Renderer& r, bool fail);
    static void mfx_signs(Renderer& r, float jitterSign, float motionSign);
    // M76-P5c: mfx_force_support: what the renderer believes the GPU's MetalFX can do (spatial, temporal), whatever it
    // really can, so the fallback runs on a Metal GPU that has no MetalFX; mfx_prep_only: a MetalFX frame draws its
    // preparation pass and then the temporal upscaler, without asking MetalFX anything; mfx_images: how many of the
    // preparation images (depth, motion) are alive; mfx_last_wrote: the last frame's MetalFX temporal scaler drew;
    // mfx_read_prep: the preparation pass at pixel (x, y) of the render picture, read back as out = {depth, motion x,
    // motion y} (false + error when the images are not there).
    static void mfx_force_support(Renderer& r, bool spatial, bool temporal);
    static void mfx_prep_only(Renderer& r, bool only);
    // M76 POL-METALFX: the reactive mask of MetalFX. mfx_reactive_enabled: the scaler was made with the mask input
    // (false before the first MetalFX frame, and on an OS older than macOS 14.4 / iOS 17.4); mfx_reactive_frames: the
    // frames that handed it a mask; mfx_no_reactive: hand none (the contrast of a test). mfx_scaler_hooks: the scaler's
    // test hooks (metalfx.h, Scaler::TestHooks: the frames are encoded without any MetalFX work, and/or their command
    // buffers end as failed ones); mfx_wait_signalled: the GPU raised the event of the last MetalFX frame within
    // `timeoutMs` (false: a buffer that never released the passes after it).
    static bool mfx_reactive_enabled(Renderer& r);
    static int mfx_reactive_frames(Renderer& r);
    static void mfx_no_reactive(Renderer& r, bool none);
    static void mfx_scaler_hooks(Renderer& r, bool emptyBuffers, bool failBuffers);
    static bool mfx_wait_signalled(Renderer& r, int timeoutMs);
    static int mfx_images(Renderer& r);
    static bool mfx_last_wrote(Renderer& r);
    static bool mfx_read_prep(Renderer& r, int x, int y, float out[3], std::string* error);
    static void set_post_history_budget(Renderer& r, std::uint64_t bytes);
    static void refuse_post_history(Renderer& r, bool refuse);
    static void withhold_rt_tint_kernel(Renderer& r);  // the frames after it run as with no code for rt_shadow_tint
    static int post_history_attempts(Renderer& r);
    static void force_post_effects(Renderer& r, std::uint32_t effects);
    static void force_output(Renderer& r, const HdrOutputInfo* info);
    static void last_cluster_info(Renderer& r, float out[4]);
    static bool read_floats(Renderer& r, bool present, std::vector<float>& out, std::string* error);
    static void set_before_frame_graph(Renderer& r, std::function<void()> hook);
    static void inject_gpu_frame_ms(Renderer& r, double ms);
    static render::SkyBuilds sky_builds(Renderer& r);
    static std::uint64_t decal_atlas_bytes(Renderer& r);
    static render::DecalAtlasProbe decal_atlas_probe(Renderer& r);
    static bool read_probe_atlas(Renderer& r, int x, int y, int w, int h, std::vector<float>& out, std::string* error);
    static bool probe_tile(Renderer& r, std::uint64_t id, render::ProbeTile& out);
    static void probe_force_rgba8(bool force);
    static bool probe_tile_valid(Renderer& r, std::uint64_t id);
    static int probe_volume_count(Renderer& r);
    // The 2D GI field (gi2d.h): image `which` (0 emission, 1 occluders, 2 distance, 3 irradiance) of slot `slot` as
    // floats, RGBA, row 0 = the smallest world y; what the slot holds; how many slots keep images.
    static bool gi2d_read(Renderer& r, int slot, int which, std::vector<float>& out, std::string* error);
    static render::Gi2dFieldInfo gi2d_info(Renderer& r, int slot);
    static int gi2d_slots_in_use(Renderer& r);
    static const render::soft::ClipWorld* software_world(Renderer& r);
};

namespace render {

// The renderer's GPU objects (engine/render/src/render_internal.h); null before init.
inline Gpu* renderer_gpu(Renderer& r) { return RendererTestAccess::gpu(r); }
// The frame graph of the last frame the renderer drew (frame_graph.h; every job of the frame is in it, its passes named
// "<job>/<pass>"); null before init.
inline const FrameGraph* renderer_frame_graph(Renderer& r) { return RendererTestAccess::frame_graph(r); }
// The CPU side of the software rays' world; null while nothing of it is made.
inline const soft::ClipWorld* renderer_software_world(Renderer& r) { return RendererTestAccess::software_world(r); }
inline TransientPoolStats renderer_transient_stats(Renderer& r) { return RendererTestAccess::transient_stats(r); }
inline ShadowRowsStats renderer_shadow_rows_stats(Renderer& r) { return RendererTestAccess::shadow_rows_stats(r); }
inline SkyBuilds renderer_sky_builds(Renderer& r) { return RendererTestAccess::sky_builds(r); }
// The bytes of the decal atlas alone (texture_bytes() adds them to the textures and the ramps).
inline std::uint64_t renderer_decal_atlas_bytes(Renderer& r) { return RendererTestAccess::decal_atlas_bytes(r); }
inline DecalAtlasProbe renderer_decal_atlas_probe(Renderer& r) { return RendererTestAccess::decal_atlas_probe(r); }
// The images the post passes that read their own output of the frame before (fa_history) hold now.
inline int renderer_post_history_images(Renderer& r) { return RendererTestAccess::post_history_images(r); }
// The pixel format (sg_pixel_format as an int) of the images the final pass goes through when display-referred custom
// passes cut it, or 0 while none exists.
inline int renderer_ldr_cut_format(Renderer& r) { return RendererTestAccess::ldr_cut_format(r); }
// Tests of the history images (renderer_custom_post.h): the budget in bytes (0 = the default); the GPU refusing them (a
// slot it refused is not asked again every frame); and how many slots were asked of the GPU since the renderer was
// made.
inline void renderer_set_post_history_budget(Renderer& r, std::uint64_t bytes) {
    RendererTestAccess::set_post_history_budget(r, bytes);
}
inline void renderer_refuse_post_history(Renderer& r, bool refuse) {
    RendererTestAccess::refuse_post_history(r, refuse);
}
inline int renderer_post_history_attempts(Renderer& r) { return RendererTestAccess::post_history_attempts(r); }
// Draws the depth and normal prepass as if the camera's stack switched on the effects of `effects` (a mask like
// PostStack::mask, bit i = PostEffect(i); 0 = as the stack says).
inline void renderer_force_post_effects(Renderer& r, std::uint32_t effects) {
    RendererTestAccess::force_post_effects(r, effects);
}
// The HDR output: the next frames are drawn and presented as if update_output() had answered `info` (null: back to what
// it answers), for the render tests of the encodes without an HDR display.
// fa_cl_info of the last job the renderer drew: x is the first texel of the cluster table or -1 when the view has no
// clusters, y the depth slices, z the directional lights, w the clusters.
inline void renderer_last_cluster_info(Renderer& r, float out[4]) { RendererTestAccess::last_cluster_info(r, out); }
inline void renderer_force_output(Renderer& r, const HdrOutputInfo* info) { RendererTestAccess::force_output(r, info); }
// The last frame's finished picture as floats (RGBA, top row first): as the final target holds it (`present` false), or
// through present()'s encode for the output (scRGB, PQ, EDR or sRGB values). False with `error` where the GPU cannot
// draw or read back an RGBA16F image.
inline bool renderer_gi2d_read(Renderer& r, int slot, int which, std::vector<float>& out, std::string* error) {
    return RendererTestAccess::gi2d_read(r, slot, which, out, error);
}
inline Gi2dFieldInfo renderer_gi2d_info(Renderer& r, int slot) { return RendererTestAccess::gi2d_info(r, slot); }
inline int renderer_gi2d_slots_in_use(Renderer& r) { return RendererTestAccess::gi2d_slots_in_use(r); }
inline bool renderer_read_floats(Renderer& r, bool present, std::vector<float>& out, std::string* error) {
    return RendererTestAccess::read_floats(r, present, out, error);
}
// `hook` runs once per frame after everything is gathered and before the passes run (empty = none): the place to
// destroy a resource the gathered frame refers to. Clear it before the Renderer is used by another test.
inline void renderer_set_before_frame_graph(Renderer& r, std::function<void()> hook) {
    RendererTestAccess::set_before_frame_graph(r, std::move(hook));
}

// A GPU frame time the next poll of the timer answers as if the timer had resolved it (the profiler's
// take_gpu_ms() and the dynamic resolution's take_gpu_frame_ms() each get it once).
inline void renderer_inject_gpu_frame_ms(Renderer& r, double ms) { RendererTestAccess::inject_gpu_frame_ms(r, ms); }

// The probe atlas (renderer_probes.h): a rectangle of its texels as RGBA floats, top row first (RGBA8 atlas: bytes /
// 255); the tile of a probe (`id`: the entity's bits; render::kProbeSkyId for the sky's entry); and the next probe GPU
// objects as an RGBA8 GPU would make them (call before the first probe is drawn, undo with false).
inline bool renderer_read_probe_atlas(Renderer& r, int x, int y, int w, int h, std::vector<float>& out,
                                      std::string* error) {
    return RendererTestAccess::read_probe_atlas(r, x, y, w, h, out, error);
}
inline bool renderer_probe_tile(Renderer& r, std::uint64_t id, ProbeTile& out) {
    return RendererTestAccess::probe_tile(r, id, out);
}
inline void renderer_probe_force_rgba8(bool force) { RendererTestAccess::probe_force_rgba8(force); }
// Whether the tile of probe `id` holds its picture (false while it is empty: moved, evicted, the atlas made again), and
// how many probe boxes the last frame built for the meshes.
inline bool renderer_probe_tile_valid(Renderer& r, std::uint64_t id) {
    return RendererTestAccess::probe_tile_valid(r, id);
}
inline int renderer_probe_volume_count(Renderer& r) { return RendererTestAccess::probe_volume_count(r); }

}  // namespace render
}  // namespace fa
