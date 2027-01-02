#include "material_cost.h"
#include "renderer_comfort.h"
#include "assets_virtual.h"
#include "renderer_impl.h"
#include "renderer_test_access.h"
#include "fa/render/compute.h"
#include "scene2d.h"
#include "quality.h"
#include "render_features.h"
#include "render_latency_antilag2.h"
#include "render_scene.h"
#include "render_upscale_dlss.h"
#include "render_upscale_xess.h"
#include "streamline_runtime.h"
#include "fa/core/features.h"
#include "fa/core/ktx2_file.h"
#include "fa/scene/jitter.h"
#include "fa/scene/light_advice.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/weather.h"
#include "gpu/sokol_context.h"

#include <cmath>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <map>
#include <utility>

namespace fa {

// ---------------------------------------------------------------------------
// RenderStats / DebugDraw
// ---------------------------------------------------------------------------
Json RenderStats::to_json() const {
    Json out{{"drawCalls", drawCalls},
             {"sprites", sprites},
             {"stacks", stacks},
             {"stackSlices", stackSlices},
             {"shapes", shapes},
             {"textGlyphs", textGlyphs},
             {"particles", particles},
             {"meshes", meshes},
             {"meshesCulled", meshesCulled},
             {"meshBatches", meshBatches},
             {"triangles", triangles},
             {"views", views},
             {"renderTargets", renderTargets},
             {"uniformBytes", uniformBytes},
             {"capturesDeferred", capturesDeferred},
             {"uniformDrops", uniformDrops},
             {"shadowCasters", shadowCasters},
             {"shadowPages", Json{{"resident", shadowPagesResident},
                                  {"asked", shadowPagesAsked},
                                  {"drawn", shadowPagesDrawn},
                                  {"missing", shadowPagesMissing},
                                  {"bias", std::round(double(shadowPagesBias) * 100.0) / 100.0}}},
             {"lights", lights},
             {"lightsDropped", lightsDropped},
             {"lightsCulled", lightsCulled},
             {"lightClusters", lightClusters},
             {"lightClusterEntries", lightClusterEntries},
             {"lightClusterClipped", lightClusterClipped},
             {"lightMaxPerCluster", lightMaxPerCluster},
             {"lightGridLights", lightGridLights},
             {"lightGridEmitters", lightGridEmitters},
             {"lightGridCells", lightGridCells},
             {"lightGridDropped", lightGridDropped},
             {"lightGridRefused", lightGridRefused},
             {"lightGridOverCap", lightGridOverCap},
             {"volumetricCameras", volumetricCameras},
             {"volumetricLights", volumetricLights},
             {"volumetricLightsDropped", volumetricLightsDropped},
             {"contactShadowLights", contactShadowLights},
             {"subsurfaceCameras", subsurfaceCameras},
             {"subsurfaceDraws", subsurfaceDraws},
             {"decals", decals},
             {"decalsDropped", decalsDropped},
             {"decalClusterClipped", decalClusterClipped},
             {"lights2d", lights2d},
             {"lights2dDropped", lights2dDropped},
             {"lights2dShadowed", lights2dShadowed},
             {"sceneCopies", sceneCopies},
             {"occluders", occluders},
             {"occlusionTests", occlusionTests},
             {"meshesOccluded", meshesOccluded},
             {"portalsVisited", portalsVisited},
             {"meshesCulledByArea", meshesCulledByArea},
             {"lodCrossFades", lodCrossFades},
             {"hlodProxies", hlodProxies},
             {"impostors", impostors},
             {"terrainTiles", terrainTiles},
             {"terrainTriangles", terrainTriangles},
             {"groundPages", groundPages},
             {"groundPagesComposed", groundPagesComposed},
             {"groundBytes", groundBytes},
             {"foliageInstances", foliageInstances},
             {"foliageInstancesCulled", foliageInstancesCulled},
             {"crowdFull", crowdFull},
             {"crowdBaked", crowdBaked},
             {"crowdImpostors", crowdImpostors},
             {"crowdDropped", crowdDropped},
             {"crowdDrawCalls", crowdDrawCalls},
             {"geometryCaches", geometryCaches},
             {"geometryCacheVertices", geometryCacheVertices},
             {"geometryCacheBytes", geometryCacheBytes},
             {"translucentShadowCasters", translucentShadowCasters},
             {"translucentShadowBytes", translucentShadowBytes},
             {"materials", materials},
             {"materialFallbacks", materialFallbacks},
             {"materialResolves", materialResolves},
             {"sortKeyFallbacks", sortKeyFallbacks},
             {"cpuMs", std::round(cpuMs * 1000.0) / 1000.0}};
    if (uiCanvases > 0) {  // as above: a game without a WorldCanvas answers as before
        out["uiCanvases"] = uiCanvases;
        out["uiCanvasRedraws"] = uiCanvasRedraws;
    }
    if (rtCustomMaterials > 0 || rtCustomMaterialsDropped > 0 || rtCustomMaterialsFailed > 0) {
        out["rtCustomMaterials"] = rtCustomMaterials;
        out["rtCustomMaterialsDropped"] = rtCustomMaterialsDropped;
        out["rtCustomMaterialsFailed"] = rtCustomMaterialsFailed;
    }
    if (gpuInstances > 0 || !gpuOff.empty() || !gpuStayed.empty()) {  // render.gpuDriven: else as without it
        Json& g = out["gpuDriven"];
        g = Json{{"instances", gpuInstances}, {"visible", gpuVisible}, {"occluded", gpuOccluded}, {"draws", gpuDraws}};
        if (!gpuOff.empty()) g["off"] = std::string(gpuOff);
        for (const auto& [why, n] : gpuStayed) g["cpu"][std::string(why)] = n;
    }
    if (clusterInstances > 0)  // render.meshClusters drawing
        out["meshClusters"] = Json{{"instances", clusterInstances},  {"clustersTested", clustersTested},
                                   {"clustersDrawn", clustersDrawn}, {"triangles", clusterTriangles},
                                   {"bytes", clusterBytes},          {"fallbacks", clusterFallbacks}};
    if (clusterInstances > 0) {
        Json& m = out["meshClusters"];
        m["budgetBytes"] = clusterBudgetBytes;
        m["residentBytes"] = clusterResidentBytes;
        m["pages"] = clusterPages;
        m["residentPages"] = clusterResidentPages;
        m["wantedPages"] = clusterWantedPages;
        m["missingPages"] = clusterMissingPages;
        m["refusedPages"] = clusterRefusedPages;
        m["loads"] = clusterLoads;
        m["evictions"] = clusterEvictions;
    }
    if (clusterInstances > 0 && clusterMaterialsResolved > 0)  // drawn through the visibility buffer
        out["meshClusters"]["visibility"] = Json{{"materialsResolved", clusterMaterialsResolved},
                                                 {"tiles", clusterTiles},
                                                 {"tileFallbacks", clusterTileFallbacks},
                                                 {"bytes", clusterVisibilityBytes}};
    if (!stereoPasses.empty()) {  // two eyes only: a flat frame answers as before
        out["stereoPasses"] = stereoPasses;
        out["stereoWhy"] = stereoWhy;
        out["stereoSamples"] = stereoSamples;
    }
    return out;
}

DebugDraw::DebugDraw() : impl_(std::make_unique<Impl>()) {}
DebugDraw::~DebugDraw() = default;

void DebugDraw::line(Vec3 a, Vec3 b, Color c, float thickness) { impl_->lines.push_back({a, b, c, thickness}); }
void DebugDraw::rect(Rect r, Color c, bool filled) { impl_->rects.push_back({r, c, filled}); }
void DebugDraw::circle(Vec2 center, float radius, Color c, bool filled) {
    impl_->circles.push_back({center, radius, c, filled});
}
void DebugDraw::box(Vec3 center, Vec3 size, Color c) {
    Vec3 h = size * 0.5f;
    Vec3 p[8];
    for (int i = 0; i < 8; ++i) p[i] = center + Vec3{(i & 1) ? h.x : -h.x, (i & 2) ? h.y : -h.y, (i & 4) ? h.z : -h.z};
    static const int e[12][2] = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3},
                                 {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
    for (auto& ed : e) line(p[ed[0]], p[ed[1]], c);
}
void DebugDraw::sphere(Vec3 center, float radius, Color c) {
    const int seg = 32;
    for (int axis = 0; axis < 3; ++axis) {
        for (int i = 0; i < seg; ++i) {
            float a0 = float(i) / seg * kTau, a1 = float(i + 1) / seg * kTau;
            auto pt = [&](float a) {
                float x = std::cos(a) * radius, y = std::sin(a) * radius;
                return axis == 0   ? Vec3{center.x, center.y + x, center.z + y}
                       : axis == 1 ? Vec3{center.x + x, center.y, center.z + y}
                                   : Vec3{center.x + x, center.y + y, center.z};
            };
            line(pt(a0), pt(a1), c);
        }
    }
}
void DebugDraw::text(Vec2 screenPos, std::string_view text, Color c, float size) {
    impl_->texts.push_back({screenPos, std::string(text), c, size});
}
void DebugDraw::clear() {
    impl_->lines.clear();
    impl_->rects.clear();
    impl_->circles.clear();
    impl_->texts.clear();
}

// The jitter phases of a camera (M76): 0 = the camera is not jittered. Jittered: its stack has TemporalAA on, the renderer draws that effect
// (post_drawn_mask), the camera is one of the game's frame (`mainFrameCamera`: a CameraView, a render-target camera and a capture draw
// no post stack, so nothing would resolve their jitter) and the TAA passes can run (shaders compiled, histories fit); or a test / pass
// forced it (jitterForce). Called from collect_cameras, so also by Renderer::update between two frames: `taa.ready(device)` compiles the two
// programs the first time (a sokol resource creation, valid outside a pass), but only for a camera whose stack has TemporalAA that the
// renderer draws, and on the thread that owns the GPU context (update and the frame run on it); a game without the effect never compiles them.
int Renderer::Impl::jitter_phases(const CameraInfo& ci, bool mainFrameCamera) {
    // M124: an eye that sees the real world has its coverage from the unresolved picture, so nothing of it is jittered.
    if (see_through()) return 0;
    // M76-P4: the temporal upscaler jitters the frame's one camera by the sequence render() chose for the upscale ratio, whatever its stack.
    // M89: without Upscalers no frame is planned for it (temporalPhases stays 0); without PostFx3D no temporal antialiasing resolves a
    // jitter, so a sprite is never moved by half a pixel for nothing and the TAA programs are not compiled.
    if (feature_on(player_features(), Feature::Upscalers) && temporalPhases > 0 && mainFrameCamera)
        return std::min(temporalPhases, kJitterPhasesMax);
    if (jitterForce > 0) return std::clamp(jitterForce, 1, kJitterPhasesMax);
    const bool on = feature_on(player_features(), Feature::PostFx3D) && mainFrameCamera && ci.postStack &&
                    ci.postStack->has(PostEffect::TemporalAA) &&
                    ((post_drawn_mask() >> int(PostEffect::TemporalAA)) & 1u) != 0 && gpu.has_device() &&
                    taa.ready(gpu.device()) && !taa.unavailable();
    return on ? kJitterPhasesDefault : 0;
}

// The texture LOD bias of a camera drawn with `phases` jitter phases (M76-P4b, docs/UPSCALING.md "Texture mip bias"). The temporal upscaler
// (temporalPhases) draws at the render size and accumulates into the output size, so the textures are read as finely as the output would:
// log2(render width / output width) plus the offset (the stack's temporalAAMipBias when it has the effect on, else its default). The
// temporal antialiasing alone, a picture accumulated at its own size, takes the offset. Never above 0 (no blur), never below -4. A frame that
// is not jittered, and a jitter a test forced, have none: the picture is the one of a renderer without the feature.
float Renderer::Impl::mip_bias(const CameraInfo& ci, bool mainFrameCamera, int phases) const {
    if (phases <= 0) return 0.0f;
    const bool temporalUpscale = temporalPhases > 0 && mainFrameCamera;
    if (!temporalUpscale && jitterForce > 0) return 0.0f;
    static const PostProcess kDefaults;
    const PostProcess& f = ci.postStack && ci.postStack->has(PostEffect::TemporalAA) ? ci.postStack->fx : kDefaults;
    const float rawOffset = f.temporalAAMipBias;
    const double offset = std::isfinite(rawOffset) ? std::clamp(double(rawOffset), -2.0, 0.0) : -0.5;
    double bias = offset;
    if (temporalUpscale && physW > 0 && targetW > 0) bias += std::log2(std::min(1.0, double(physW) / double(targetW)));
    return float(std::clamp(bias, -4.0, 0.0));
}

CameraInfo Renderer::Impl::build_camera(World& world, Entity best, const Vec2* viewSize, bool renderTarget,
                                        bool blended, const Mat4* place, const CameraLens* lens) {
    CameraTarget target;
    target.width = targetW;
    target.height = targetH;
    target.designWidth = desc.designWidth;
    target.designHeight = desc.designHeight;
    target.expand = scaleMode == ScaleMode::Expand;
    target.zeroToOne = gpu.depth_zero_to_one();
    CameraInfo ci;
    static_cast<CameraGeometry&>(ci) =
        camera_geometry(world, best, target, warnedViewport, viewSize, renderTarget, blended, place, lens);
    Camera cam;  // defaults when no camera exists
    if (best) {
        cam = *world.get<Camera>(best);
        ci.studio = cam.lighting == CameraLighting::Studio;
        ci.areaCulling = cam.areaCulling;
        ci.studioIntensity = std::isfinite(cam.studioIntensity) ? std::clamp(cam.studioIntensity, 0.0f, 8.0f) : 1.0f;
    }
    ci.clearColor = cam.clearColor;
    ci.clear = cam.clear || viewSize != nullptr || lens != nullptr;
    // The editor's A/B switch (set_post_bypass): the picture as the scene draws it, with no stack, to compare it with the stack on.
    if (!postBypass && world.any<PostProcess>()) {
        auto stack = std::make_shared<PostStack>(resolve_post_stack(world, ci));
        if (qualityOn)
            apply_quality_limits(
                *stack, quality);  // the graphics preset: what the cameras may draw (the components are untouched)
        for (const Error& err : stack->customErrors)
            if (warnedCustomPass.insert(err.message).second) FA_WARN("render", "{} Hint: {}", err.message, err.hint);
        ci.bloom = bloom_from_stack(*stack);
        ci.colorFilter = stack->has(PostEffect::ColorFilter) ? std::clamp(int(stack->fx.colorFilterMode), 0, 5) : 0;
        if (screenLive) std::swap(ci.colorFilter, ci.screenFilter);  // the screen pass runs it (render.screen)
        // The view under a Water (on by default) alone is no reason to keep a stack: a camera without one sees it too, with the default
        // wobble. A stack that says more is kept, however few other effects it has: renderer_underwater.h reads the switch and the wobble
        // from it (a PostProcess that switched the view off, or changed its distortion).
        const bool onlyUnderwater = (stack->mask & ~(1u << int(PostEffect::Underwater))) == 0 && !stack->has_custom();
        const bool says =
            stack->sources > 0 && (!stack->has(PostEffect::Underwater) || stack->fx.underwaterDistortion != 1.0f);
        if (!onlyUnderwater || says) ci.postStack = std::move(stack);
    }
    if (!postBypass) apply_gi_setting(world, ci);
    // A moving player's tunnel vision: comfort, not a look, so no preset and no A/B switch takes it away.
    if (!renderTarget) apply_comfort_vignette(world, best, ci.postStack, Vec2{0.5f, 0.5f});
    // The sub-pixel jitter of the temporal passes, on the DRAWN matrices only (CameraGeometry::apply_jitter): the frame index is the count of
    // the game's frames, so a run draws the same jitter on every machine. The size is the camera's image in render pixels.
    if (const int phases = jitter_phases(ci, viewSize == nullptr); phases > 0) {
        const float wPx = viewSize ? viewSize->x : float(physW) * ci.viewport.w;
        const float hPx = viewSize ? viewSize->y : float(physH) * ci.viewport.h;
        ci.apply_jitter(jitter_offset_pixels(postSerial, phases), wPx, hPx);
        ci.mipBias = mip_bias(ci, viewSize == nullptr, phases);
    }
    // The transient screen effects (shockwave, flash, fade ...) of this camera: not part of the stack, they work with the editor's A/B
    // switch on too (it compares the stack, not the game's own effects). The camera's own and those of every camera; a camera that
    // draws into a texture (a minimap, a mirror) only has the ones aimed at it, so a fade of the game does not black it out.
    for (const ScreenFx& e : world.feel().screenFx.live)
        if (best && e.camera == best)
            ci.screenFx.push_back(e);
        else if (!e.camera && !renderTarget)
            ci.screenFx.push_back(e);
    return ci;
}

// Every active camera with primary = true, ascending Camera.depth (equal depths keep the order of creation); a world without
// one gets a default camera.
std::vector<CameraInfo> Renderer::Impl::collect_cameras(World& world, bool blended) {
    if (const ViewCamera* v = blended ? drawn_view() : nullptr) return {build_view_camera(world, *v)};
    std::size_t total = 0;
    const std::vector<Entity> found = rendering_cameras(world, &total);
    if (total > found.size() && !warnedCameras) {
        warnedCameras = true;
        FA_WARN("render",
                "{} cameras are active (primary) but a frame draws at most {}: the ones with the highest depth are "
                "left out. Hint: set primary to false on the cameras you do not need, e.g. when a split screen ends",
                total, found.size());
    }
    std::vector<CameraInfo> out;
    for (const Entity e : found) out.push_back(build_camera(world, e, nullptr, false, blended));
    if (out.empty()) out.push_back(build_camera(world, kNullEntity, nullptr, false, blended));
    return out;
}

// The real-pose cameras queries use while render interpolation blends a camera; none (queries use lastCams) otherwise. A camera is
// blended when it or an ancestor has a blended pose; when none is (the poses are other entities'), lastCams already is the real
// view and a second collect_cameras would repeat it.
void Renderer::Impl::refresh_logic_cameras(World& world) {
    logicCams.clear();
    if (drawn_view()) {  // the game's cameras keep answering while another point of view is drawn
        logicCams = collect_cameras(world, false);
        return;
    }
    const InterpState& ip = world.interp();
    if (ip.poseCount == 0) return;
    bool blended = false;
    for (const CameraInfo& c : lastCams) {
        for (Entity e = c.entity; !blended && !e.is_null(); e = world.transform_parent(e))
            blended = ip.pose_of(e) != nullptr;
        if (blended) break;
    }
    if (blended) logicCams = collect_cameras(world, false);
}

// Where the first camera is for scripts: its real pose (what Parallax.offset, and so entity.bounds() of a layer, follows).
Vec2 Renderer::Impl::logic_camera_xy() const {
    return (logicCams.empty() ? lastCams : logicCams).front().position.xy();
}

// The camera a query uses: `camera` when it is a rendering camera; else (a screen point given) the topmost camera whose
// viewport contains the point; else the first. `lastCams` is never empty after the first update().
const CameraInfo& Renderer::Impl::camera_for(Entity camera, const Vec2* screenPoint) const {
    static const CameraInfo kNone{};
    // Render interpolation: queries answer from the real pose of the cameras, drawing from the blended one (logicCams is empty
    // while no camera is blended).
    const CameraInfo* c = pick_camera(logicCams.empty() ? lastCams : logicCams, camera, screenPoint,
                                      Vec2{float(targetW), float(targetH)});
    return c ? *c : kNone;
}

// ---------------------------------------------------------------------------
// Renderer
// ---------------------------------------------------------------------------
namespace {

// The records of render.gpuDriven that left it: the CPU path's history holds them as of their last step. Only a camera
// that asks for velocity sweeps the history (fill_prev_models), so the entries of older frames go here too.
template <class Models>
void keep_histories(Models& models, const std::vector<render::GpuHistory>& from, std::uint64_t postSerial) {
    if (from.empty()) return;
    for (const render::GpuHistory& h : from) models[h.entity.bits()] = {h.prev, h.cur, h.step, h.teleports};
    std::erase_if(models, [&](const auto& kv) { return kv.second.frame + 1 < postSerial; });
}

}  // namespace

namespace {

// The device backend of RendererDesc::backend (Default: the sokol backend this binary was built with).
gpu::Backend device_backend_of(GpuBackend b) {
    switch (b) {
        case GpuBackend::Default: return gpu::built_sokol_backend();
        case GpuBackend::Gl: return gpu::Backend::Gl;
        case GpuBackend::Gles3: return gpu::Backend::Gles3;
        case GpuBackend::WebGl2: return gpu::Backend::WebGl2;
        case GpuBackend::D3d11: return gpu::Backend::D3d11;
        case GpuBackend::Metal: return gpu::Backend::Metal;
        case GpuBackend::D3d12: return gpu::Backend::D3d12;
        case GpuBackend::Vulkan: return gpu::Backend::Vulkan;
        case GpuBackend::Recording: return gpu::Backend::Recording;
    }
    return gpu::built_sokol_backend();
}

GpuBackend public_backend_of(gpu::Backend b) {
    switch (b) {
        case gpu::Backend::Gl: return GpuBackend::Gl;
        case gpu::Backend::Gles3: return GpuBackend::Gles3;
        case gpu::Backend::WebGl2: return GpuBackend::WebGl2;
        case gpu::Backend::D3d11: return GpuBackend::D3d11;
        case gpu::Backend::Metal: return GpuBackend::Metal;
        case gpu::Backend::D3d12: return GpuBackend::D3d12;
        case gpu::Backend::Vulkan: return GpuBackend::Vulkan;
        case gpu::Backend::Recording: return GpuBackend::Recording;
    }
    return GpuBackend::Default;
}

// The backends that run on the sokol context (one per binary).
bool is_sokol_backend(gpu::Backend b) {
    return b == gpu::Backend::Gl || b == gpu::Backend::Gles3 || b == gpu::Backend::WebGl2 || b == gpu::Backend::D3d11 ||
           b == gpu::Backend::Metal;
}

}  // namespace

const char* gpu_backend_name(GpuBackend backend) {
    switch (backend) {
        case GpuBackend::Default: return "auto";
        case GpuBackend::Gl: return "gl";
        case GpuBackend::Gles3: return "gles3";
        case GpuBackend::WebGl2: return "webgl2";
        case GpuBackend::D3d11: return "d3d11";
        case GpuBackend::Metal: return "metal";
        case GpuBackend::D3d12: return "d3d12";
        case GpuBackend::Vulkan: return "vulkan";
        case GpuBackend::Recording: return "recording";
    }
    return "auto";
}

std::optional<GpuBackend> parse_gpu_backend_name(std::string_view name) {
    if (name == "auto") return GpuBackend::Default;
    for (GpuBackend b : {GpuBackend::Gl, GpuBackend::Gles3, GpuBackend::WebGl2, GpuBackend::D3d11, GpuBackend::Metal,
                         GpuBackend::D3d12, GpuBackend::Vulkan})
        if (name == gpu_backend_name(b)) return b;
    return std::nullopt;
}

std::vector<std::string> gpu_backend_names() {
    std::vector<std::string> out;
    for (GpuBackend b : {GpuBackend::Gl, GpuBackend::Gles3, GpuBackend::WebGl2, GpuBackend::D3d11, GpuBackend::Metal,
                         GpuBackend::D3d12, GpuBackend::Vulkan})
        out.emplace_back(gpu_backend_name(b));
    return out;
}

bool gpu_backend_available(GpuBackend backend) {
    return backend == GpuBackend::Default || gpu::device_backend_compiled(device_backend_of(backend));
}

bool gpu_backend_on_context(GpuBackend backend) {
    return backend == GpuBackend::Default || is_sokol_backend(device_backend_of(backend));
}

GpuBackend Renderer::device_backend() const {
    if (!impl_ || !impl_->gpu.has_device()) return GpuBackend::Default;
    return public_backend_of(impl_->gpu.device().backend());
}

namespace {

// The renderer that opened the sokol context, while it lives; null when the caller opened it (a player, a test).
const Renderer* gContextRenderer = nullptr;

void close_own_context() {
    gpu::close_context();
    gContextRenderer = nullptr;
}

}  // namespace

Renderer::Renderer() : compute_(std::make_unique<Compute>()) {}
Renderer::~Renderer() { shutdown(); }

bool Renderer::initialized() const { return impl_ && impl_->initialized; }

const RendererDesc& Renderer::desc() const {
    static const RendererDesc kDefault;
    return impl_ ? impl_->desc : kDefault;
}

bool Renderer::open_context(const GfxEnvironment& env, std::string* error) {
    if (gpu::context_open()) {
        if (error) *error = "a graphics context is already open";
        return false;
    }
    if (!gpu::open_context(env)) {
        if (error) *error = "sg_setup failed: the graphics device is not usable (see the 'sg' log lines).";
        return false;
    }
    return true;
}

bool Renderer::context_open() { return gpu::context_open(); }

const char* Renderer::context_refusal() {
    if (!gContextRenderer) return nullptr;
    return "another engine of this process is drawing already, and a process has one graphics context (hint: shut that "
           "one down first, or start this one with EngineConfig::graphics = false)";
}

void Renderer::close_context() { gpu::close_context(); }

bool Renderer::commit_context() { return gpu::commit_context(); }

void Renderer::begin_window_pass(const GfxSwapchain& swapchain, Color clear) {
    const gpu::Swapchain sc = gpu::swapchain_of(swapchain);
    PassDesc pass = PassDesc::for_swapchain(sc, gpu::context_defaults());
    pass.label = "window";
    pass.colorLoad = gpu::LoadAction::Clear;
    pass.clearColor = {clear.r, clear.g, clear.b, clear.a};
    pass.colorStore = gpu::StoreAction::Store;
    pass.depthLoad = gpu::LoadAction::Clear;  // what sokol did for the pass it was given (a default load action clears)
    pass.stencilLoad = gpu::LoadAction::Clear;
    // On the sokol context itself: the window pass runs without a renderer too (present_clear, before any Gpu exists).
    gpu::begin_context_pass(pass);
}

void Renderer::end_window_pass() { gpu::end_context_pass(); }

bool Renderer::present_clear(const GfxSwapchain& swapchain, Color color) {
    if (!gpu::context_open()) return false;
    begin_window_pass(swapchain, color);
    end_window_pass();
    return gpu::commit_context();
}

int Renderer::warm_step(const GfxSwapchain& swapchain, World& world) {
    if (!initialized() || impl_->desc.headless) return 0;
    Impl& im = *impl_;
    if (!im.warmBuilt) {
        im.warmBuilt = true;
        Gpu* gpu = &im.gpu;
        const gpu::Swapchain sc = gpu::swapchain_of(swapchain);
        const TargetFormat presentFormat = PassDesc::for_swapchain(sc, gpu->device().environment_defaults()).format;
        // Group order = what the first frames of a game need first. Every pipeline is keyed deterministically in Gpu, so a
        // frame that needs one before its group ran makes it itself, the same pipeline.
        im.warmGroups.push_back([gpu, presentFormat] { gpu->blit_pipeline(presentFormat); });
        // A game that asks for HDR on a backend that has it: the copy into the RGBA16F swapchain (scRGB, EDR) is made before the
        // window switches to it, not on the frame it does. D3D11 also falls back to the 10-bit swapchain (HDR10) where the driver
        // refuses scRGB: that copy is made too (without multisampling: a 10-bit swapchain has no multisampled image, so such a
        // window never takes it).
        const gpu::Device& dev = gpu->device();
        if (world.settings().hdrOutput == HdrOutput::Auto &&
            dev.swapchain_format_supported(gpu::PixelFormat::Rgba16F, nullptr)) {
            const TargetFormat hdrFormat{gpu::PixelFormat::Rgba16F, presentFormat.depth, presentFormat.samples};
            im.warmGroups.push_back([gpu, hdrFormat] { gpu->blit_pipeline(hdrFormat); });
            if (presentFormat.samples <= 1 && dev.swapchain_format_supported(gpu::PixelFormat::Rgb10A2, nullptr)) {
                const TargetFormat hdr10Format{gpu::PixelFormat::Rgb10A2, presentFormat.depth, presentFormat.samples};
                im.warmGroups.push_back([gpu, hdr10Format] { gpu->blit_pipeline(hdr10Format); });
            }
        }
        im.warmGroups.push_back([gpu] {
            gpu->quad_pipeline(false, false, BlendMode::Alpha);
            gpu->quad_pipeline(false, false, BlendMode::Alpha, true);
            gpu->quad_pipeline(false, false, BlendMode::Alpha, true, true);
        });
        im.warmGroups.push_back([gpu] {
            gpu->quad_pipeline(false, false, BlendMode::Additive);
            gpu->quad_pipeline(false, false, BlendMode::Multiply);
            gpu->quad_pipeline(false, true, BlendMode::Alpha);
        });
        // The first screenshot (a float scene is read back through blit_keep) must not build its pipeline on the main thread.
        // The format is read when the group runs: the targets may still fall back to RGBA8, which needs no such copy.
        im.warmGroups.push_back([gpu] {
            if (gpu->scene_format() != gpu::PixelFormat::Rgba8) gpu->blit_keep_pipeline();
        });
        // The shaders and pipelines of Water2D and DistortionZone2D (a sprite material that calls fa_scene_color() makes them on its first
        // draw): only where the scene has one of them, so a scene without pays no compile.
        if (world.any<Water2D>() || world.any<DistortionZone2D>()) {
            Impl* impl = &im;
            im.warmGroups.push_back([impl] {
                if (impl->game_targets_valid())
                    impl->waterFx.warm(impl->gpu, pass_into(impl->gameTarget, "warm").format);
            });
        }
        // The mesh programs only where the player has 3D meshes (M89: the slim "playable" player never makes them).
        const bool mesh3d = feature_on(player_features(), Feature::Mesh3D);
        bool meshes = false;
        if (mesh3d) world.each<MeshRenderer>([&](Entity, MeshRenderer&) { meshes = true; });
        if (mesh3d && (world.any<GeometryCache>() || world.any<WorldCanvas>())) meshes = true;
        const bool billboards =
            mesh3d &&
            world.any<Billboard>();  // M109: a sprite drawn as a mesh with an alpha cutout (the clip programs)
        if (mesh3d && (meshes || billboards)) {
            const bool shadows = gpu->shadows_supported();
            // The skinned programs (the mesh fragment shader again, ~100 KB of GLSL) only where a mesh can be drawn
            // skinned: an entity with an Animator. One added later makes them on its first draw.
            bool animated = false;
            world.each<Animator>([&](Entity, Animator&) { animated = true; });
            im.warmGroups.push_back([gpu] {
                gpu->mesh_pipeline(false, false);
                gpu->mesh_pipeline(false, true);
            });
            im.warmGroups.push_back([gpu] {
                gpu->mesh_pipeline(true, false);
                gpu->mesh_pipeline(true, true);
                gpu->mesh_pipeline(true, false, false, {}, {}, true);
                gpu->quad_pipeline(true, false, BlendMode::Alpha);
            });
            im.warmGroups.push_back([gpu, animated] {
                gpu->sky_pipeline();
                if (animated) gpu->mesh_pipeline(false, false, true);
            });
            // The programs of a material with alphaMode "clip" (renderer_clip.cpp: six more shaders): where a mesh of the world's store has a
            // clip submesh. A glTF with a MASK material makes them when it is loaded (Assets::set_clip_part_hook).
            bool clipParts = billboards;
            world.each<MeshRenderer>([&](Entity, MeshRenderer& mr) {
                if (clipParts) return;
                if (const MeshStore::Entry* e = world.meshes().find(mr.mesh))
                    for (const MeshSubmesh& s : e->data.submeshes) clipParts = clipParts || s.material.clip;
            });
            if (clipParts) {
                Impl* impl = &im;
                im.warmGroups.push_back([impl] { impl->clipMaterial.get(impl->gpu.device()); });
            }
            if (shadows) {
                im.warmGroups.push_back([gpu, animated] {
                    gpu->shadow_pipeline(false);
                    if (animated) gpu->shadow_pipeline(true);
                });
            }
            // The prepass with the velocity image (M76): its pipelines have two colour attachments, so they are not the ones of a camera
            // that only reads the depth. Only where a PostProcess asks for temporal antialiasing, the effect that reads it; the engine's
            // programs of a mesh drawn as it is (one sided and double sided, skinned where an entity has an Animator).
            bool temporal = false;
            world.each<PostProcess>([&](Entity, PostProcess& p) { temporal = temporal || p.temporalAAEnabled; });
            if (temporal) {
                im.warmGroups.push_back([gpu, animated] {
                    if (!gpu->velocity_ready()) return;
                    const TargetFormat f = gpu->prepass_target_format(true);
                    for (const bool doubleSided : {false, true}) {
                        gpu->prepass_pipeline(f, doubleSided, false, {}, {});
                        if (animated) gpu->prepass_pipeline(f, doubleSided, true, {}, {});
                    }
                });
            }
        }
        // The 2D quads' velocity and reactive passes (M76-P1d): only where a PostProcess asks for temporal antialiasing and the
        // world has 2D items to draw (a 2D scene has no mesh, so this is outside the mesh block).
        bool temporal2d = false;
        world.each<PostProcess>([&](Entity, PostProcess& p) { temporal2d = temporal2d || p.temporalAAEnabled; });
        bool quads = false;
        if (temporal2d) {
            world.each<Sprite>([&](Entity, Sprite&) { quads = true; });
            world.each<ParticleEmitter>([&](Entity, ParticleEmitter&) { quads = true; });
            world.each<Shape2D>([&](Entity, Shape2D&) { quads = true; });
            world.each<Tilemap>([&](Entity, Tilemap&) { quads = true; });
        }
        if (quads) {
            im.warmGroups.push_back([gpu] {
                if (gpu->velocity_ready()) {
                    gpu->quad_motion_pipeline(TargetFormat{Gpu::velocity_format(), gpu::PixelFormat::None, 1}, false);
                }
                if (gpu->reactive_ready()) {
                    gpu->quad_motion_pipeline(TargetFormat{Gpu::reactive_format(), gpu::PixelFormat::None, 1}, true);
                }
            });
        }
    }
    if (im.warmNext >= im.warmGroups.size()) return 0;
    // As many groups as fit in about 8 ms of this window frame (at least one): where a pipeline costs a few ms (GL, GLES, WebGL
    // link in the driver) a group per frame would add ~100 ms of black frames, where it costs microseconds (Metal) the whole
    // warm-up fits in one frame. The budget decides only HOW MANY frames the warm-up takes, never what it makes: the groups
    // run in the same order and every pipeline is keyed in Gpu, so pictures and game state do not depend on it. It is wall time
    // of the window host, outside the simulation (no game frame runs meanwhile).
    constexpr double kFrameBudgetMs = 8.0;
    const auto t0 = std::chrono::steady_clock::now();
    const std::size_t before = im.gpu.pipeline_count();
    do {
        im.gpu.set_warming(true);  // the warm-up's pipelines are never evicted (Gpu::set_warming)
        im.warmGroups[im.warmNext++]();
        im.gpu.set_warming(false);
    } while (im.warmNext < im.warmGroups.size() &&
             std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count() < kFrameBudgetMs);
    im.warmPipelines += im.gpu.pipeline_count() - before;
    im.warmMs += std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    return int(im.warmGroups.size() - im.warmNext);
}

namespace {
// The device RendererDeviceAccess::set_next_device handed in for the next init() of its backend (tests only).
std::unique_ptr<gpu::Device>& next_device() {
    static std::unique_ptr<gpu::Device> d;
    return d;
}
}  // namespace

Json Renderer::startup_report() const {
    // The cache of the device the renderer draws with (D3D12 keeps stages of its own), not of the sokol backend.
    const gpu::Backend backend =
        impl_ && impl_->gpu.has_device() ? impl_->gpu.device().backend() : gpu::built_sokol_backend();
    Json j = shader_build_stats().to_json(gpu::backend_name(backend));
    j["cache"] = shader_cache_mode(backend);
    if (impl_) {
        j["pipelinesWarmed"] = int(impl_->warmPipelines);
        j["pipelines"] = int(impl_->gpu.pipeline_count());
        j["pipelineHits"] = std::int64_t(impl_->gpu.pipeline_hits());
        j["pipelinesMade"] = std::int64_t(impl_->gpu.pipelines_made());
        j["pipelinesEvicted"] = std::int64_t(impl_->gpu.pipelines_evicted());
        j["warmMs"] = std::round(impl_->warmMs * 10.0) / 10.0;
        j["groupsLeft"] = int(impl_->warmGroups.size() - std::min(impl_->warmNext, impl_->warmGroups.size()));
        // M77-P10d: whether the frame uses the compute queue and the job threads (RendererDesc allows it and the device can).
        j["asyncCompute"] = impl_->gpu.has_device() && impl_->gpu.async_compute();
        j["multiThreadRecording"] = impl_->gpu.has_device() && impl_->gpu.parallel_recording();
    }
    return j;
}

bool Renderer::init(const RendererDesc& desc, const GfxEnvironment& env, std::string* error) {
    if (initialized()) return true;
    impl_ = std::make_unique<Impl>();
    Impl& im = *impl_;
    im.desc = desc;
    if (const char* dv = std::getenv("FA_RENDER_DEBUG_VIEW"))
        im.debugView = debug_view_from_name(dv).value_or(DebugView::None);
    // The device's backend (RendererDesc::backend). A sokol one runs on the sokol context; D3D12, Vulkan and Recording
    // make a device of their own and never touch the context.
    const gpu::Backend backend = device_backend_of(desc.backend);
    const bool onContext = is_sokol_backend(backend);
    if (onContext && backend != gpu::built_sokol_backend()) {
        if (error)
            *error =
                std::string("RendererDesc::backend asks for the ") + gpu::backend_name(backend) +
                " backend, but this binary was built with " + gpu::backend_name(gpu::built_sokol_backend()) +
                " (hint: leave it at GpuBackend::Default, the backend this build has; sokol builds one per binary)";
        impl_.reset();
        return false;
    }
    std::unique_ptr<gpu::Device> device;
    if (onContext) {
        // A context that was already open is never this renderer's to close, whether the caller said so (adoptContext)
        // or not (a player, a test or another Renderer opened it): only a context this call opens is closed by shutdown.
        im.adopted = gpu::context_open();
        if (!im.adopted && !gpu::open_context(env)) {
            if (error) *error = "sg_setup failed: the graphics device is not usable (see the 'sg' log lines).";
            impl_.reset();
            return false;
        }
        if (!im.adopted) gContextRenderer = this;
    } else {
        im.adopted = true;  // no sokol context of this renderer's: shutdown closes none
        if (next_device() && next_device()->backend() == backend) {
            device = std::move(next_device());  // a test's device (RendererDeviceAccess::set_next_device)
        } else {
            gpu::DeviceInit init;
            init.environment.defaults = gpu::environment_defaults_of(env);
            init.adapter = desc.gpuAdapter;
            // NVIDIA Streamline (DLSS) takes part in making a Direct3D 12 or Vulkan device: its hook must be registered before the device
            // exists. It does nothing where the GPU is not NVIDIA or the library is not installed (Windows only).
            // Upscalers (M89): the vendor SDKs, frame generation and low latency take part in making a device only where the player has them.
            const bool upscalers = feature_on(player_features(), Feature::Upscalers);
            if (upscalers && (backend == gpu::Backend::D3d12 || backend == gpu::Backend::Vulkan)) {
                // Streamline loads only the plugins slInit is told of: Ray Reconstruction's (sl.dlss_d) is asked when the project uses it.
                streamline_ask_upscaler_features(streamline_runtime(), desc.rayReconstruction,
                                                 desc.rayReconstructionNeedsMode);
                register_streamline_runtime();
            }
            // XeSS asks a Vulkan device for the extensions and features it runs on (nothing where it is not installed).
            if (upscalers && backend == gpu::Backend::Vulkan) render::register_xess_device_hook();
            // Anti-Lag 2 asks a Vulkan device for its extension (Windows; render_latency_antilag2.h).
            if (upscalers) render::register_latency_device_hooks();
            // Frame generation makes (or wraps) the window's swapchain: its providers' hooks go to THIS device only (M78; not registered for the
            // process, so a renderer that did not ask for frame generation makes a device none of them sees).
            if (upscalers && desc.frameGeneration && !desc.headless &&
                (backend == gpu::Backend::D3d12 || backend == gpu::Backend::Vulkan))
                for (auto& hook : render::framegen_device_hooks(desc.frameGenerationMode))
                    init.hooks.push_back(std::move(hook));
            auto made = gpu::make_device(backend, init);
            if (!made) {
                if (error) *error = "Failed to create the GPU device: " + made.error().to_string();
                impl_.reset();
                return false;
            }
            device = std::move(made.value());
        }
    }
    // The window's swapchain (gpu/device.h): the sokol devices present into sokol_app's. D3D12 and Vulkan make their
    // own on RendererDesc::nativeWindow; without one (or on a window that refuses it) they fail here and say why. A
    // failure destroys what was made, the swapchain first, so the caller can hand the window to another backend.
    auto fail = [&](const std::string& why) {
        if (error) *error = why;
        if (im.gpu.has_device()) im.gpu.device().destroy_swapchain();
        im.gpu.shutdown();
        if (!im.adopted) close_own_context();
        impl_.reset();
        return false;
    };
    // Gpu::init falls back to one sample where the device cannot multisample RGBA8.
    std::string gerr;
    if (!im.gpu.init(std::max(1, desc.sampleCount), &gerr, std::move(device))) return fail(gerr);
    im.gpu.set_queue_options(desc.asyncCompute, desc.multiThreadRecording);
    if (!desc.headless) {
        gpu::SwapchainDesc sd;
        sd.label = "window";
        sd.nativeWindow = desc.nativeWindow.window;  // read by D3D12 and Vulkan only
        sd.nativeDisplay = desc.nativeWindow.display;
        sd.width = std::max(0, desc.nativeWindow.width);
        sd.height = std::max(0, desc.nativeWindow.height);
        // The window's MSAA, as the environment says it (the platform's sample count): the present pass is made for it.
        sd.sampleCount = std::max(1, im.gpu.device().environment_defaults().sampleCount);
        sd.vsync = desc.vsync;
        if (auto made = im.gpu.device().create_swapchain(sd); !made)
            return fail("The renderer cannot draw into the window: " + made.error().to_string());
        if (sd.nativeWindow && im.gpu.device().has_swapchain() &&
            (im.gpu.device().backend() == gpu::Backend::D3d12 || im.gpu.device().backend() == gpu::Backend::Vulkan)) {
            im.windowDesc = sd;  // its label is a literal: it lives as long as the program
            im.windowManaged = true;
        }
    }
    im.assets = std::make_unique<Assets>(im.gpu);
    // ComputeShaders (M89): without it the renderer holds no compute state; a material with "buffers" is refused with the teaching
    // message of resolve_mesh_buffers (no compute support).
    if (feature_on(player_features(), Feature::ComputeShaders)) {
        compute_->attach(&im.gpu, im.assets.get());
        im.compute = compute_.get();
    }
    im.assets->set_shader_compiler(shaderCompiler_);
    Impl* impl = &im;
    im.assets->set_target_resolver([impl](const std::string& name) { return impl->resolve_target(name); });
    im.assets->set_mesh_release_hook([impl](const MeshAsset* mesh) {
        if (feature_on(player_features(), Feature::RayTracing))
            impl->rtScene.forget(mesh);  // its BLASes go with its buffers
    });
    // A mesh with a clip part: the clip programs are compiled with its upload (the first clip part only; ClipMaterial::get is idempotent).
    // Without Mesh3D no mesh is ever drawn, so the hook is not set and the clip programs are not reachable from the player.
    if (feature_on(player_features(), Feature::Mesh3D))
        im.assets->set_clip_part_hook([impl](bool wind) {
            Gpu& gpu = impl->gpu;
            if (!impl->clipMaterial.get(gpu.device()) || !wind) return;
            MaterialAsset* m = impl->clipMaterial.wind(gpu.device());
            if (!m) {
                gpu.fail_wind();
                return;
            }
            // Its pipelines too: the driver compiles them when they are made, which would be the frame the wind starts.
            const MaterialProgram* programs = m->programs;
            const MeshExtras extras = m->extras();
            for (const bool doubleSided : {false, true}) {
                gpu.mesh_pipeline(false, doubleSided, 0, programs[kProgMesh].shader, extras, false, false,
                                  gpu.scene_a2c(false));
                gpu.prepass_pipeline(doubleSided, 0, programs[kProgPrepass].shader, extras);
                if (gpu.velocity_ready())
                    gpu.prepass_pipeline(gpu.prepass_target_format(true), doubleSided, 0, programs[kProgPrepass].shader,
                                         extras);
            }
            if (gpu.shadows_supported()) gpu.shadow_pipeline(0, programs[kProgShadow].shader, true, extras);
        });
    // The programs are those of any skinned mesh; only the pipelines of the wider vertex are missing (warm_up makes the others).
    im.assets->set_wide_skin_hook([impl] {
        impl->gpu.mesh_pipeline(false, false, 2);
        if (impl->gpu.shadows_supported()) impl->gpu.shadow_pipeline(2);
    });
    im.fonts = std::make_unique<Fonts>(im.gpu, *im.assets);
    im.fonts->set_fallback_fonts(fallbackFonts_);
    im.fonts->set_rich_style(richStyle_);
    im.textScale = textScale_;
    im.fxClock = fxClock_;
    im.uiScale = uiScale_;
    im.create_targets(desc.designWidth, desc.designHeight);
    // The engine's own pacing is part of every player; only the vendor SDKs behind it need Upscalers.
    im.latency.attach(&im.gpu.device(), render::vendor_env_of(im.gpu.device()), !desc.headless,
                      feature_on(player_features(), Feature::Upscalers));
    if (feature_on(player_features(), Feature::Upscalers)) {
        render::FrameGenSwapchain fs;
        fs.backend = im.gpu.device().backend();
        fs.width = std::max(0, desc.nativeWindow.width);
        fs.height = std::max(0, desc.nativeWindow.height);
        fs.vsync = desc.vsync;
        // Hooked: the providers' hooks were registered before this device was made (a window of D3D12 or Vulkan of this renderer's own).
        im.framegen.attach(&im.gpu.device(), render::vendor_env_of(im.gpu.device()), fs,
                           desc.frameGeneration && im.windowManaged);
        im.sync_framegen_latency();
    }
    im.initialized = true;
    set_cluster_visibility("auto");
    return true;
}

void Renderer::shutdown() {
    if (!impl_) return;
    Impl& im = *impl_;
    im.unwatch_world();
    if (im.initialized) {
        if (feature_on(player_features(), Feature::ComputeShaders))
            compute_->detach();  // its storage buffers and views, while the context is open
        // Work recorded since the last frame (a dispatch, the clearing pass of a new storage image) that no frame ever
        // submitted: Metal waits for the completion of every frame it began at sg_shutdown, so an uncommitted one would
        // wait forever. Precondition: no pass is open (shutdown is never called between begin_frame and the frame's
        // end): sg_commit inside a pass is invalid in sokol.
        FA_ASSERT(!im.gpu.in_pass(), "Renderer::shutdown while a pass is open");
        if (!im.gpu.committed()) {
            im.gpu.commit_frame();
            im.gpu.note_commit();
        }
        im.fonts.reset();
        im.ssr.release();
        im.xmit.release();
        im.waterFx.release();
        im.oceanFft.release(im.gpu);
        im.skyEnv.release();
        im.probes_release();
        im.hiz_release();
        im.vsm_release();
        im.vtFeedback.release(im.gpu);
        im.release_canvases();
        if (feature_on(player_features(), Feature::RayTracing)) {
            im.rtEffects.release(
                im.gpu);  // the effects' shaders and images (the pass reads the scene's records buffer): before the scene's buffers go
            im.rtGi.release(im.gpu);  // its band image and kernel (the pass reads the scene's records buffer too)
            im.rtDenoiser.release();
            im.rtCustom.release(im.gpu);  // the hit buffer and the material passes' shaders
            im.lightGrid.release();       // its buffers, while the device is open
            im.rtScene
                .release();  // its BLASes, TLAS and buffers, while the device is open and before the assets that its BLASes read
            im.rt_release_skin_shader();
        }
        im.physSky.release();
        im.hdriSky.release();
        im.sceneFx.release();
        im.taa.release();
        im.ssgi.release();
        im.softRays.release();
        im.rtDenoiser.release();  // the software rays use it in players with no ray tracing
        im.spatial.release();
        im.latency.detach();  // the low-latency SDK's context goes before the device does
        if (feature_on(player_features(), Feature::Upscalers)) {
            im.mfxPrep.release();
            im.rrPrep.release();
            im.framegen.detach();  // the frame-generation SDK's context goes before the device and its swapchain do
            if (im.gpu
                    .has_device())  // the vendor SDKs' contexts go before the device does (the GPU is idle first, inside)
                for (int i = 0; i < render::kVendorUpscalerCount; ++i)
                    render::vendor_provider(i).release(im.gpu.device());
        }
        im.gi2d.release();
        im.fogFx.release();
        im.underwaterFx.release();
        im.volFx.release();
        im.sssFx.release();
        im.shadowTint.release();
        im.ramps.destroy();
        im.terrains.destroy();
        im.waters.destroy();
        im.impostors.destroy();
        im.shells.destroy();
        im.clipMaterial.destroy();
        im.foliage.destroy();
        im.gpuScene.reset(im.gpu);
        im.visibility.destroy(im.gpu);
        im.assets.reset();
        destroy_target(
            im.gpu.device(),
            im.velocityProbe);  // the test copy of the velocity image (RendererTestAccess::read_velocity), if a test made one
        destroy_target(im.gpu.device(), im.reactiveProbe);
        destroy_target(im.gpu.device(), im.gbufferProbe[0]);
        destroy_target(im.gpu.device(), im.gbufferProbe[1]);
        destroy_target(im.gpu.device(), im.debugViewProbe);
        im.destroy_targets();
        im.free_text_resources();  // the glyph atlas of the text screen survives destroy_targets
        im.transients.reset();     // its pool destroys the targets it still holds: the context is still open
        im.destroy_light_resources();
        im.lightAtlas.destroy(im.gpu.device());  // its images are destroyed with the context still open
        im.destroy_decal_atlas();
        im.grounds.destroy();
        destroy_target(im.gpu.device(), im.shadowTarget);
        im.free_retired_shadow_targets();
        if (im.gpu.has_device()) im.gpu.device().destroy_swapchain();
        im.gpu.shutdown();
        if (!im.adopted)
            close_own_context();  // an adopted context stays open for close_context(): the player may still present
    }
    impl_.reset();
}

void Renderer::set_target_size(int width, int height) {
    if (!initialized()) return;
    if (width == impl_->targetW && height == impl_->targetH) return;
    impl_->shadowTargetFailed = false;  // a shadow map that could not be made is tried again after a resize
    impl_->create_targets(width, height);
}
void Renderer::set_render_scale(float scale, float baseScale) {
    if (!initialized()) return;
    if (!(scale >= kMinRenderScale)) scale = 1.0f;
    scale = std::min(scale, kMaxRenderScale);
    if (!(baseScale >= kMinRenderScale)) baseScale = scale;  // 0 (and a NaN): no dynamic part
    baseScale = std::min(baseScale, kMaxRenderScale);
    impl_->requestedScale = scale;  // kept while render.lowRes is on (it wins: the scale is not read until it is off)
    impl_->requestedBase = baseScale;
    if (impl_->lowActive) return;
    const bool dynamicStep =
        baseScale == impl_->renderBaseScale;  // only the dynamic part moved: the history of the upscaler lives on
    impl_->renderBaseScale = baseScale;
    if (scale == impl_->renderScale) return;
    impl_->renderScale = scale;
    impl_->shadowTargetFailed = false;
    impl_->remake_targets(dynamicStep);
}
void Renderer::Impl::remake_targets(bool stepOnly) {
    if (resBatch > 0) {
        resPending = true;
        resStepOnly = resStepOnly && stepOnly;
        return;
    }
    scaleStepOnly = stepOnly;
    create_targets(targetW, targetH);
    scaleStepOnly = false;
}
void Renderer::begin_resolution_update() {
    if (impl_) ++impl_->resBatch;
}
void Renderer::end_resolution_update() {
    if (!impl_ || impl_->resBatch <= 0 || --impl_->resBatch > 0 || !impl_->resPending) return;
    Impl& im = *impl_;
    const bool stepOnly = im.resStepOnly;
    im.resPending = false;
    im.resStepOnly = true;
    if (!initialized() || im.targetW <= 0 || im.targetH <= 0) return;
    im.remake_targets(stepOnly);
}
void Renderer::set_gpu_frame_timing(bool on) {
    if (!initialized()) return;
    impl_->gpuFrameWanted = on;
    if (!on) impl_->gpuFrameMs.clear();
}
void Renderer::take_gpu_frame_ms(std::vector<double>& out) {
    if (!impl_ || impl_->gpuFrameMs.empty()) return;
    out.insert(out.end(), impl_->gpuFrameMs.begin(), impl_->gpuFrameMs.end());
    impl_->gpuFrameMs.clear();
}
void Renderer::set_low_res(const render::LowResSettings& settings) {
    if (!impl_) return;
    Impl& im = *impl_;
    const bool wasActive = im.lowActive;
    im.lowRes = settings;
    im.lowActive = settings.enabled;
    if (!initialized() || im.targetW <= 0 || im.targetH <= 0) return;
    // The picture is made again only when its size changes (a change of scaling, filter, pixel aspect or hud is read at draw time).
    bool remake = wasActive != im.lowActive;
    if (im.lowActive && !remake) {
        const render::LowResSize s = im.low_size();
        remake = std::max(1, s.w) != im.physW || std::max(1, s.h) != im.physH;
    }
    if (!remake) return;
    im.shadowTargetFailed = false;
    im.remake_targets(false);
}
void Renderer::set_screen(const render::ScreenSettings& settings) {
    if (!impl_) return;
    Impl& im = *impl_;
    const bool offNow = settings.mode == render::ScreenMode::None;
    // A mode that keeps no history (or none at all) frees the images it does not use; a change of mode or of what it keeps starts the history over.
    if (offNow || render::screen_persistence(settings) <= 0.0f || settings.mode != im.screen.mode)
        im.screenHistValid = false;
    if (offNow)
        im.free_screen_all();
    else if (settings.mode != render::ScreenMode::Text)
        im.free_text_resources();  // the atlas and the cells exist while the text mode is on
    im.screen = settings;
    im.screenHistFailed = false;
    im.textPalWarned = false;
    im.screenBroken = false;  // a new setting tries again (an image that could not be made is reported once)
}
const render::ScreenSettings& Renderer::screen() const {
    static const render::ScreenSettings kOff;
    return impl_ ? impl_->screen : kOff;
}
const render::LowResSettings& Renderer::low_res() const {
    static const render::LowResSettings kOff;
    return impl_ ? impl_->lowRes : kOff;
}
int Renderer::render_width() const { return impl_ ? impl_->physW : 0; }
int Renderer::render_height() const { return impl_ ? impl_->physH : 0; }
void Renderer::set_upscale_stage(bool on) {
    if (!initialized() || impl_->upscaleStage == on) return;
    impl_->upscaleStage = on;
    impl_->free_output_targets();
}
bool Renderer::upscale_stage() const { return impl_ && impl_->upscaleStage; }
void Renderer::set_upscaler(const render::UpscalerSettings& settings) { impl_->upscaler = settings; }
const render::UpscalerSettings& Renderer::upscaler() const { return impl_->upscaler; }
void Renderer::set_quality(const render::QualityLimits& limits) {
    impl_->quality = limits;
    impl_->qualityOn = limits != render::QualityLimits{};
    if (impl_->assets) impl_->assets->set_streaming_budget_cap(limits.textureBudgetMB);
    set_ray_tracing(impl_->rtRequested);  // the preset's ray tracing caps follow (M79-P6a)
}
const render::QualityLimits& Renderer::quality() const { return impl_->quality; }
ColorSpace Renderer::color_space() const { return impl_->gpu.linear() ? ColorSpace::Linear : ColorSpace::Gamma; }
render::QualityResolved Renderer::resolve_graphics_preset(render::GraphicsPreset preset) const {
    render::FeatureEnv env;  // headless (no GPU) until the renderer has one
    if (initialized()) env = render::feature_env_from_device(impl_->gpu.device());
    return render::resolve_quality(preset, env);
}
render::UpscalerCaps Renderer::upscaler_caps() const { return impl_ ? impl_->upscaler_caps() : render::UpscalerCaps{}; }
render::UpscalerMode Renderer::effective_upscaler_mode() const {
    return impl_ ? impl_->effective_upscaler_mode() : render::UpscalerMode::Stretch;
}
float Renderer::render_scale() const { return impl_ ? impl_->renderScale : 1.0f; }
const char* Renderer::backend_name() {
    // The sokol backend's name (gles3 for WebGL2 too); "dummy" is sokol's dummy backend. With no open context (before
    // open_context/init, after shutdown) it is the backend this build compiles, the one a context would open: callers that
    // ask early (the CLI's graphics.detect, a log line) get a real name, never "dummy" for a build that has a GPU backend.
    if (!gpu::context_open()) {
#if defined(SOKOL_D3D11)
        return "d3d11";
#elif defined(SOKOL_METAL)
        return "metal";
#elif defined(SOKOL_GLES3)
        return "gles3";
#elif defined(SOKOL_GLCORE)
        return "glcore";
#else
        return "dummy";
#endif
    }
    switch (gpu::context_backend()) {
        case gpu::Backend::Gl: return "glcore";
        case gpu::Backend::Gles3:
        case gpu::Backend::WebGl2: return "gles3";
        case gpu::Backend::D3d11: return "d3d11";
        case gpu::Backend::Metal: return "metal";
        case gpu::Backend::Recording: return "dummy";
        default: return "unknown";  // D3D12 / Vulkan: not sokol backends
    }
}
render::GpuInfo Renderer::gpu_info() {
    if (!impl_ || !impl_->gpu.has_device()) return {};  // no graphics device: backend "none"
    render::GpuInfo info = render::query_gpu_info(impl_->gpu.device());
    // The device's backend: a renderer on D3D12, Vulkan or Recording does not draw on the sokol context.
    switch (impl_->gpu.device().backend()) {
        case gpu::Backend::D3d12: info.backend = "d3d12"; break;
        case gpu::Backend::Vulkan: info.backend = "vulkan"; break;
        case gpu::Backend::Recording: info.backend = "dummy"; break;
        default: info.backend = backend_name(); break;
    }
    return info;
}

void RendererDeviceAccess::set_next_device(std::unique_ptr<gpu::Device> device) { next_device() = std::move(device); }

gpu::Device* RendererDeviceAccess::device(Renderer& renderer) {
    if (!renderer.initialized() || !renderer.impl_->gpu.has_device()) return nullptr;
    return &renderer.impl_->gpu.device();
}
int Renderer::target_width() const { return impl_ ? impl_->targetW : 0; }
int Renderer::target_height() const { return impl_ ? impl_->targetH : 0; }

void Renderer::begin_frame() {
    if (!initialized()) return;
    impl_->inFrame = true;
    // before sokol's frame begins: the copy of the last depth pyramid is queued after the frame that made it (Terrain: the
    // occlusion and the depth pyramid are part of the big-world feature, the slim player has none)
    if (feature_on(player_features(), Feature::Terrain)) impl_->hiz_submit();
    impl_->vsm_submit();      // the same for the marks of the shadow pages
    impl_->vt_submit(false);  // and for the pages of the virtual textures
    if (feature_on(player_features(), Feature::RayTracing))
        impl_->rt_begin_frame();  // the same: ray tracing on or off, the compaction answers of the frames before
    impl_->gpu.begin_frame();
    impl_->latency.mark(render::LatencyMarker::RenderSubmitStart);
}

void Renderer::set_uniform_budget(std::uint64_t bytes) {
    if (initialized()) impl_->gpu.device().set_uniform_budget(bytes);
}

void Renderer::note_commit() {
    if (initialized()) impl_->gpu.note_commit();
}

DebugDraw& Renderer::debug() {
    static DebugDraw dummy;
    return impl_ ? impl_->debug : dummy;
}
bool is_post_pass(std::string_view passName) {
    const std::size_t slash = passName.rfind('/');
    const std::string_view n = slash == std::string_view::npos ? passName : passName.substr(slash + 1);
    if (n == "post" || n == "post-base" || n.substr(0, 9) == "post-part")
        return true;  // a camera's final pass (or a piece of it, cut by a custom pass), and the pass under the cameras' rectangles
    // A pass is an effect's when its name is the effect's or `<effect>-<what>`; "fogbank" or "taaa" are not.
    for (std::string_view effect : {"bloom", "exposure", "ssao", "ssgi", "dof", "ssr", "motion", "fog", "shafts",
                                    "radial", "taa", "color-filter", "custom"})
        if (n == effect ||
            (n.size() > effect.size() && n.substr(0, effect.size()) == effect && n[effect.size()] == '-'))
            return true;
    return false;
}

PostPassTimes post_pass_times(const RenderStats& st) {
    PostPassTimes out;
    for (const RenderStats::PassTime& p : st.passes) {
        if (!is_post_pass(p.name)) continue;
        out.cpuMs += p.cpuMs;
        if (p.gpuMs >= 0.0) out.gpuMs = std::max(out.gpuMs, 0.0) + p.gpuMs;
        out.passes.push_back(p);
    }
    return out;
}

RenderStats Renderer::stats(bool passTimes) const {
    if (!impl_) return RenderStats{};
    RenderStats s = impl_->stats;
    if (impl_->assets) s.materialResolves = int(impl_->assets->material_resolves());
    if (passTimes && impl_->passTimesPending) impl_->pass_times(s.passes, s.jobs);
    return s;
}
render::UiTexture Renderer::game_target_texture() const {
    if (!impl_) return {};
    return render::UiTexture{impl_->display_image().id, impl_->display_view().id};
}
void Renderer::set_editor_view(bool on) {
    if (!impl_) return;
    impl_->editorView = on;
    if (!on) destroy_target(impl_->gpu.device(), impl_->editorTarget);
}
void Renderer::set_editor_hidden(std::unordered_set<std::uint64_t> entityBits) {
    if (impl_) impl_->editorHidden = std::move(entityBits);
}

const std::unordered_set<std::uint64_t>& Renderer::editor_hidden() const {
    static const std::unordered_set<std::uint64_t> none;
    return impl_ ? impl_->editorHidden : none;
}

bool Renderer::hdr_scene() const { return impl_ && impl_->gpu.scene_is_float(); }

void Renderer::reload_asset(std::string_view path) {
    if (impl_ && impl_->assets) impl_->assets->reload(std::string(path));
    if (impl_) impl_->lightAtlas.invalidate(fs::normalize(path));  // a cookie or an IES profile of the light atlas
    invalidate_sprite_outlines(path);  // a SpriteSkin outline traced from the old picture is stale
}
void Renderer::set_shader_compiler(ShaderCompiler compiler) {
    shaderCompiler_ = std::move(compiler);
    if (impl_ && impl_->assets) impl_->assets->set_shader_compiler(shaderCompiler_);
}
std::string Renderer::shader_dialect() const {
    return initialized() ? backend_dialect(impl_->gpu.device().info()) : std::string();
}
void Renderer::set_shader_compile_wait(bool wait) {
    if (impl_ && impl_->assets) impl_->assets->set_shader_compile_wait(wait);
}
bool Renderer::shader_compile_wait() const { return !impl_ || !impl_->assets || impl_->assets->shader_compile_wait(); }
void Renderer::set_geometry_cache_wait(bool wait) {
    if (impl_ && impl_->assets) impl_->assets->set_geometry_cache_wait(wait);
}
bool Renderer::geometry_cache_wait() const { return !impl_ || !impl_->assets || impl_->assets->geometry_cache_wait(); }
void Renderer::set_gpu_driven(bool on) {
    if (!impl_ || !impl_->assets || on == impl_->gpuDriven) return;
    Impl& im = *impl_;
    const gpu::Features features = im.gpu.device().features();
    im.gpuDriven = on;
    if (on && features.compute && features.drawIndirect) {
        // Indirect draws read the shared geometry buffers.
        im.gpuDrivenPool = !im.assets->geometry_pool();
        if (im.gpuDrivenPool) im.assets->set_geometry_pool(true);
    } else if (!on) {
        im.reset_render_scene();
        keep_histories(im.prevModels, im.gpuScene.hand_over(), im.postSerial);
        im.gpuScene.reset(im.gpu);
        if (im.gpuDrivenPool) im.assets->set_geometry_pool(false);
        im.gpuDrivenPool = false;
    }
}
void Renderer::set_mesh_clusters(bool on, float pixelError, float rayDetail) {
    if (!impl_ || !impl_->assets) return;
    Impl& im = *impl_;
    im.rayProxyShare = on ? rayDetail : 1.0f;
    const gpu::Features features = im.gpu.device().features();
    const bool able = im.gpuDriven && features.compute && features.drawIndirect;
    if (on && !able)
        FA_WARN("render",
                "render.meshClusters: every mesh is drawn whole: the clusters need render.gpuDriven and a backend "
                "with compute shaders and indirect draws. Set \"render\": {{\"gpuDriven\": true}} in factoria.json.");
    im.gpuScene.set_clusters(on && able, pixelError);
    if (!(on && able)) im.visibility.destroy(im.gpu);
}
void Renderer::set_mesh_cluster_budget(int megabytes) {
    if (!impl_ || !impl_->assets) return;
    impl_->gpuScene.set_cluster_budget(render::cluster_budget_bytes(megabytes));
}
void Renderer::set_cluster_visibility(std::string_view mode) {
    if (!impl_ || !impl_->assets) return;
    Impl& im = *impl_;
    std::string why;
    const bool supported = render::cluster_visibility_supported(render::feature_env_from_device(im.gpu.device()), &why);
    im.clusterVisibility =
        supported &&
        (mode == "on" || (mode == "auto" && render::cluster_visibility_measured(im.gpu.device().backend())));
    if (mode == "on" && !supported && !im.clusterVisibilityWarned) {
        im.clusterVisibilityWarned = true;  // once: every settings reload comes through here
        FA_WARN("render",
                "render.clusterVisibility \"on\": {}. \"auto\" (the default) asks for nothing where it cannot run.",
                why);
    }
    if (!im.clusterVisibility) im.visibility.destroy(im.gpu);
}
bool Renderer::gpu_driven() const { return impl_ && impl_->gpuDriven; }
void Renderer::set_geometry_pool(bool on) {
    if (impl_ && impl_->assets) impl_->assets->set_geometry_pool(on);
}
bool Renderer::geometry_pool() const { return impl_ && impl_->assets && impl_->assets->geometry_pool(); }
GeometryPoolStats Renderer::geometry_pool_stats() const {
    return impl_ && impl_->assets ? impl_->assets->geometry_pool_stats() : GeometryPoolStats{};
}
bool Renderer::geometry_caches_behind() const {
    const GeoCacheMeshes* geo = impl_ && impl_->assets ? impl_->assets->geo_caches_if_made() : nullptr;
    return geo && geo->behind();
}
void Renderer::clear_asset_cache() {
    if (!impl_ || !impl_->assets) return;
    impl_->fonts->clear();
    impl_->instanceParams.clear();       // it points at materials the cache below frees
    impl_->lightAtlas.invalidate_all();  // the project changed: cookies and profiles are read again
    impl_->assets->clear();
    impl_->gpuScene.reset(impl_->gpu);  // its records and its clusters are of the meshes that are gone
    impl_->renderScene
        .forget_voxels();  // the chunk meshes went with the assets: the cached versions must not say they are still there
}
Renderer::TerrainUploads Renderer::terrain_uploads() const {
    TerrainUploads out;
    if (impl_) {
        out.whole = impl_->terrains.uploads();
        out.rects = impl_->terrains.rect_uploads();
        out.arrays = impl_->terrains.layer_builds();
        out.splatRects = impl_->terrains.splat_rect_uploads();
        out.layerLoads = impl_->terrains.layer_loads();
        out.holesWhole = impl_->terrains.holes_uploads();
        out.holesRects = impl_->terrains.holes_rect_uploads();
    }
    return out;
}

bool Renderer::clusters_loading() const {
    return impl_ && (impl_->gpuScene.clusters_loading() || impl_->rtScene.proxies_loading());
}
bool Renderer::cluster_streaming_pending() const {
    return impl_ && (impl_->gpuScene.clusters_pending(impl_->frameSerial) || impl_->rtScene.proxies_loading());
}
void Renderer::begin_cluster_capture() {
    if (impl_) impl_->gpuScene.begin_cluster_capture();
}
int Renderer::complete_mesh_clusters() {
    return impl_ && initialized() ? int(impl_->gpuScene.complete_clusters(impl_->gpu)) : 0;
}
void Renderer::end_cluster_capture() {
    if (impl_) impl_->gpuScene.end_cluster_capture();
}
void Renderer::wait_clusters_loaded() {
    if (!impl_) return;
    impl_->gpuScene.wait_clusters_loaded();
    impl_->rtScene.wait_proxies();
}
bool Renderer::terrain_loading() const { return impl_ && impl_->terrains.loading(); }
void Renderer::wait_terrain_loaded() {
    if (impl_) impl_->terrains.wait_loaded();
}

bool Renderer::foliage_loading() const { return impl_ && impl_->foliage.loading(); }
void Renderer::wait_foliage_loaded() {
    if (impl_) impl_->foliage.wait_loaded();
}
std::uint64_t Renderer::foliage_loads() const { return impl_ ? impl_->foliage.loads() : 0; }
std::uint64_t Renderer::voxel_uploads() const { return impl_ && impl_->assets ? impl_->assets->voxel_uploads() : 0; }
std::size_t Renderer::voxel_meshes() const { return impl_ && impl_->assets ? impl_->assets->voxel_mesh_count() : 0; }

std::uint64_t Renderer::texture_bytes() const {
    return impl_ && impl_->assets ? impl_->assets->texture_bytes() + impl_->ramps.bytes() + impl_->terrains.bytes() +
                                        impl_->foliage.bytes() + impl_->waters.bytes() + impl_->decalAtlas.bytes
                                  : 0;
}

std::size_t Renderer::embedded_texture_count() const {
    return impl_ && impl_->assets ? impl_->assets->embedded_textures() : 0;
}

bool Renderer::gpu_timing_supported(std::string* reason) const {
    if (!impl_) {
        if (reason) *reason = "the renderer is not initialized";
        return false;
    }
    const bool ok = impl_->gpuTimer.supported();
    if (!ok && reason) *reason = impl_->gpuTimer.reason();
    return ok;
}

// Reads the answers the timer has now. The profiler's list (gpuFrames) and the dynamic resolution's (gpuFrameMs,
// take_gpu_frame_ms) each get every result once: whoever polls (render() or take_gpu_ms()) feeds both, so neither
// takes the other's samples.
void Renderer::Impl::poll_gpu_frames() {
    const std::size_t before = gpuFrames.size();
    gpuTimer.poll(gpuFrames);
    if (!testGpuFrames.empty()) {  // RendererTestAccess::inject_gpu_frame_ms: answers a test made up
        gpuFrames.insert(gpuFrames.end(), testGpuFrames.begin(), testGpuFrames.end());
        testGpuFrames.clear();
    }
    if (!gpuFrameWanted) return;
    constexpr std::size_t kKeepFrames = 64;
    gpuFrameMs.insert(gpuFrameMs.end(), gpuFrames.begin() + std::ptrdiff_t(std::min(before, gpuFrames.size())),
                      gpuFrames.end());
    if (gpuFrameMs.size() > kKeepFrames)
        gpuFrameMs.erase(gpuFrameMs.begin(), gpuFrameMs.end() - std::ptrdiff_t(kKeepFrames));
}

void Renderer::take_gpu_ms(std::vector<double>& out) {
    if (!impl_ || !Profiler::on()) return;
    impl_->poll_gpu_frames();  // render() polls too: what it read waits in gpuFrames for this call
    out.insert(out.end(), impl_->gpuFrames.begin(), impl_->gpuFrames.end());
    impl_->gpuFrames.clear();
}

bool Renderer::supports(std::string_view feature) const {
    if (!initialized()) return false;
    const int index = render::find_feature(feature);
    if (index < 0) return false;
    render::FeatureEnv env = render::feature_env_from_device(impl_->gpu.device());
    render::set_hdr_env(env, app_hdr_output().display);
    if (feature_on(player_features(),
                   Feature::Upscalers)) {  // without it no vendor SDK, low-latency SDK or frame generation answers
        impl_->set_vendor_env(env);
        impl_->set_latency_env(env);
        impl_->set_framegen_env(env);
    }
    return render::feature_supported(env, index);
}
std::vector<std::string> Renderer::feature_names() { return fa::render::feature_names(); }
Json Renderer::supports_report() const {
    if (!initialized()) return Json::object();
    render::FeatureEnv env = render::feature_env_from_device(impl_->gpu.device());
    render::set_hdr_env(env, app_hdr_output().display);
    if (feature_on(player_features(),
                   Feature::Upscalers)) {  // without it no vendor SDK, low-latency SDK or frame generation answers
        impl_->set_vendor_env(env);
        impl_->set_latency_env(env);
        impl_->set_framegen_env(env);
    }
    return render::feature_report(env, backend_name());
}

const ProbeSet* Renderer::light_probes(World& world) {
    if (!initialized() || !impl_->assets || world.settings().lightmaps.empty()) return nullptr;
    const LightmapSetAsset* set = impl_->assets->lightmaps(world.settings().lightmaps);
    if (!set) return nullptr;
    const ProbeSet& probes = impl_->assets->whole_probes(*set);  // a streamed world's chunks too
    return probes.any() ? &probes : nullptr;
}

namespace {
const double kRoundTo = 1000.0;
double rounded(double v) { return std::round(v * kRoundTo) / kRoundTo; }
Json vec3_json(Vec3 v) { return Json::array({rounded(v.x), rounded(v.y), rounded(v.z)}); }

// The ProbeVolumes part of render.light_probes: what the file holds of each, and whether the scene still asks for that. A scene
// without volumes adds nothing.
void report_probe_volumes(World& world, const ProbeSet* set, Json& j) {
    const auto scene = collect_probe_volumes(world);
    if (!scene) j["volumesError"] = scene.error().message + " " + scene.error().hint;
    const bool baked = set != nullptr && !set->volumes.empty();
    if (!baked && (!scene || scene->empty())) return;
    Json volumes = Json::array();
    if (baked) {
        const std::vector<ProbeVolumeRead> reads = probe_volume_reads(world, set->volumes);
        for (std::size_t n = 0; n < set->volumes.size(); ++n) {
            const ProbeVolumeData& v = set->volumes[n];
            std::vector<std::uint32_t> perLevel(std::size_t(v.maxLevel) + 1, 0);
            for (const ProbeBrick& b : v.bricks) ++perLevel[std::size_t(b.level)];
            Json levels = Json::array();
            for (std::size_t l = 0; l < perLevel.size(); ++l)
                if (perLevel[l] > 0)
                    levels.push_back(Json::object({{"spacing", rounded(v.spacing(int(l)))}, {"bricks", perLevel[l]}}));
            Json hours = Json::array();
            for (float h : v.hours) hours.push_back(rounded(h));
            Json item = Json::object(
                {{"id", v.id},
                 {"bricks", v.bricks.size()},
                 {"probes", v.probe_count()},
                 {"invalid", v.invalid_count()},
                 {"moved", v.moved_count()},
                 {"levels", levels},
                 {"hours", hours},
                 {"bytes", probe_volume_file_bytes(v.bricks.size(), v.probe_count(), v.sets(), v.skySeparate)},
                 {"enabled", reads[n].enabled}});
            if (scene) {
                bool same = false;
                for (const ProbeVolumeSpec& spec : *scene) same = same || (spec.id == v.id && spec.hash == v.hash);
                item["stale"] = !same;
            }
            volumes.push_back(std::move(item));
        }
    }
    j["volumes"] = std::move(volumes);
    if (scene) {
        Json unbaked = Json::array(), live = Json::array();
        for (const ProbeVolumeSpec& spec : *scene) {
            const Entity e = world.find_by_id(spec.id);
            const ProbeVolumeComponent* c = std::as_const(world).get<ProbeVolumeComponent>(e);
            if (c && c->mode == ProbeVolumeMode::Realtime) {
                live.push_back(spec.id);  // captured while the game runs: it needs no bake
                continue;
            }
            bool held = false;
            for (std::size_t n = 0; set && n < set->volumes.size(); ++n) held = held || set->volumes[n].id == spec.id;
            if (!held) unbaked.push_back(spec.id);
        }
        j["unbakedVolumes"] = std::move(unbaked);
        if (!live.empty()) j["realtimeVolumes"] = std::move(live);
    }
}
}  // namespace

Json Renderer::light_probes_report(World& world, Entity entity) {
    Json j = Json::object();
    j["lightmaps"] = world.settings().lightmaps;
    const ProbeSet* set = light_probes(world);
    j["baked"] = set != nullptr && set->any();
    j["probes"] = set ? int(set->size()) : 0;
    j["invalid"] = set ? int(set->invalid_count()) : 0;
    Json groups = Json::array();
    // What the scene's LightProbeGroups ask for now, to tell a baked group that was edited since (stale) from one still as baked.
    ProbeSet scene;
    const bool sceneKnown = set && static_cast<bool>(collect_probe_groups(world, scene));
    if (set)
        for (const ProbeGroup& g : set->groups) {
            int bad = 0;
            for (int i = 0; i < g.count; ++i)
                if (set->baked() && !set->valid[std::size_t(g.first + i)]) ++bad;
            Json item = Json::object({{"id", g.id},
                                      {"kind", g.kind == ProbeGroupKind::Grid ? "grid" : "points"},
                                      {"count", g.count},
                                      {"invalid", bad}});
            if (sceneKnown) item["stale"] = find_same_probe_group(scene, *set, g) == nullptr;
            groups.push_back(std::move(item));
        }
    j["groups"] = std::move(groups);
    if (sceneKnown) {
        // Groups of the scene the file does not hold (added or edited since the bake): they are not lit by probes until the next bake.
        Json unbaked = Json::array();
        for (const ProbeGroup& g : scene.groups)
            if (!find_same_probe_group(*set, scene, g)) unbaked.push_back(g.id);
        j["unbaked"] = std::move(unbaked);
    }
    report_probe_volumes(world, set, j);
    std::uint64_t mostBlocks = kProbeVolumeMostBlocks;
    // Never placed again for this report, which callers repeat until the captures settle: until the renderer has placed
    // the volumes, only those of the file count.
    std::optional<std::uint64_t> placed;
    if (impl_ && initialized()) {
        const render::PvSystem& pv = impl_->probes.pv;
        if (pv.active() && !impl_->probes.pvLive.placing()) placed = pv.counters().wanted;
        if (impl_->qualityOn) mostBlocks = std::uint64_t(std::max(impl_->quality.probeVolumeBlocks, 0));
        if (pv.active()) {
            const render::PvCounters c = pv.counters();
            const bool placing = impl_->probes.pvLive.placing();
            if (c.captureBlocks > 0 || placing)
                j["captures"] = Json::object({{"settled", c.settled && !placing},
                                              {"blocks", c.captureBlocks},
                                              {"waiting", c.captureFresh},
                                              {"unsettled", c.capturePending},
                                              {"done", c.captures}});
            const std::uint64_t captured =
                impl_->probes.pvCaptured.valid()
                    ? std::uint64_t(impl_->probes.pvCaptured.size) * std::uint64_t(impl_->probes.pvCaptured.height) * 8u
                    : 0u;
            j["pool"] = Json::object(
                {{"blocks", c.pool}, {"used", c.used}, {"wanted", c.wanted}, {"bytes", c.bytes + captured}});
        }
    }
    if (const std::vector<LightAdvice> advice =
            light_advice(world, mostBlocks, placed ? *placed : baked_probe_blocks(world));
        !advice.empty()) {
        Json list = Json::array();
        for (const LightAdvice& a : advice)
            list.push_back(Json::object({{"entity", a.entity}, {"message", a.message}, {"hint", a.hint}}));
        j["advice"] = std::move(list);
    }
    if (entity == kNullEntity) return j;
    Json e =
        Json::object({{"id", world.id_of(entity)},
                      {"name", world.get<EntityInfo>(entity) ? world.get<EntityInfo>(entity)->name : std::string()}});
    const MeshRenderer* mr = world.get<MeshRenderer>(entity);
    if (!mr) {
        e["source"] = "none";
        e["note"] = "The entity has no MeshRenderer: only meshes receive light probes.";
        j["entity"] = std::move(e);
        return j;
    }
    Assets& assets = *impl_->assets;
    MeshAsset* mesh = assets.mesh(assets.mesh_name(*mr));  // the displaced mesh, when the frame draws it
    const Animator* anim = nullptr;
    Vec3 bmin{0, 0, 0}, bmax{0, 0, 0};
    bool morphed = false;
    mesh_cull_bounds(*mesh, world.get<Animator>(entity), bmin, bmax, anim, world.get<MorphWeights>(entity), &morphed);
    const Mat4 model = world.drawn_matrix(entity);
    const Vec3 at = probe_point(world, *mr, model, bmin, bmax);
    // Groups alone are read at the lattice node; ProbeVolumes at the point itself (probe_drawn_light).
    const bool volumes = set && !set->volumes.empty();
    e["position"] = vec3_json(volumes ? at : probe_node(at, false));
    // The materials the parts are drawn with (MeshRenderer.materials), as render_scene and split_by_material pick them.
    const bool perPart = mr->materials.is_object() && !mr->materials.empty();
    MaterialAsset* material = mr->material.empty() ? nullptr : assets.material(mr->material);
    if (material && material->ok && material->kind != MaterialKind::Mesh) material = nullptr;
    const LightmapSetAsset* lightmaps =
        world.settings().lightmaps.empty() ? nullptr : assets.lightmaps(world.settings().lightmaps);
    const bool materialReads =
        !material || (material->ok && !material->full && material->buffers.empty() && material->uv1);
    LightmapUse lm;
    if (lightmaps && mr->receiveGI && mr->lightmapScale > 0.0f && materialReads && !anim && !perPart &&
        !displacement::is_name(mesh->key)) {      // as render_scene.cpp: a bake knows only the flat mesh
        static const std::string kCube = "cube";  // not a std::string made for every entity of every frame
        assets.lightmap_use(*lightmaps, world.id_of(entity), *mesh, mr->mesh.empty() ? kCube : mr->mesh, lm);
    }
    const auto reads_probes = [](const MaterialAsset* m) { return !m || (m->ok && !m->full && m->buffers.empty()); };
    bool anyReads = !perPart && reads_probes(material);
    if (perPart)  // one part that reads them is enough: the report is of the entity
        for (const SubMesh& part : mesh->parts) {
            const std::string& path = part_material_path(*mr, part);
            MaterialAsset* m = path.empty() ? nullptr : assets.material(path);
            if (m && m->ok && m->kind != MaterialKind::Mesh) m = nullptr;
            anyReads = anyReads || reads_probes(m);
        }
    const bool eligible = set && set->any() && mr->receiveGI && !mr->unlit && !lm.mesh && anyReads;
    ProbeLight light;
    if (eligible) {
        const std::vector<ProbeVolumeRead> reads = probe_volume_reads(world, set->volumes);
        light = probe_drawn_light(*set, at, reads, probe_light_at(*set, probe_node(at, volumes), &reads));
    }
    e["source"] = lm.mesh ? "lightmap" : (eligible && light.coverage > 0.0f ? "probes" : "sky");
    e["coverage"] = rounded(light.coverage);
    e["probesUsed"] = light.probesUsed;
    if (eligible && light.coverage > 0.0f) {
        Json sh = Json::array();
        for (const Vec3& c : light.sh.c) sh.push_back(vec3_json(c));
        e["sh"] = std::move(sh);
        // The diffuse light (irradiance / pi) it gets from the six axis directions: what the probes add to a surface facing that way.
        Json amb = Json::object();
        const std::pair<const char*, Vec3> dirs[] = {{"up", {0, 1, 0}},    {"down", {0, -1, 0}},  {"east", {1, 0, 0}},
                                                     {"west", {-1, 0, 0}}, {"north", {0, 0, -1}}, {"south", {0, 0, 1}}};
        for (const auto& [name, d] : dirs) amb[name] = vec3_json(sh_irradiance(light.sh, d));
        e["ambient"] = std::move(amb);
    } else if (!lm.mesh) {
        e["note"] = !mr->receiveGI
                        ? "MeshRenderer.receiveGI is false."
                        : (!set ? "The scene has no baked light probes (lightmap.bake with a LightProbeGroup)."
                                : "No probe reaches the mesh: it keeps the sky's ambient.");
    }
    j["entity"] = std::move(e);
    return j;
}

void Renderer::update_output(const SceneSettings& settings, const std::string& blocked) {
    if (!initialized()) return;
    Impl& im = *impl_;
    if (!im.backendKnown) {  // the backend never changes once the context is open: asked once, not every frame
        im.backend = render::feature_env_from_device(im.gpu.device()).backend;
        im.backendKnown = true;
    }
    // Called every frame: the request is kept and changed only where a value differs (a string is compared, never assigned, when it
    // is the same), so a game that does not want HDR (the common case) builds no string here and the platform answers "unchanged".
    const bool want = settings.hdrOutput == HdrOutput::Auto;
    HdrRequest& request = im.outputRequest;
    if (!im.outputRequestMade) {
        request = render::hdr_request(im.backend, want, settings.paperWhiteNits);
        im.outputRequestMade = true;
        // The window's switch belongs to the process, not to this renderer: a second renderer starts from what the window
        // shows, since the platform answers "unchanged" (and fills nothing) while the request is the one of its last update.
        im.outputInfo = app_hdr_output();
    }
    request.want = want;
    request.paperWhiteNits = settings.paperWhiteNits;
    if (request.blocked != blocked) request.blocked = blocked;
    // What the status adds while an HDR encoding is on and the picture still stays within paper white (the last frame's); nothing
    // is on when HDR is not wanted.
    const char* note = "";
    if (want) {
        if (!im.float_display())
            note = im.gpu.scene_format() == gpu::PixelFormat::Rg11B10F
                       ? "the scene is in R11G11B10, which holds the final picture in 8 bits, so it stays within paper "
                         "white"
                       : "this GPU draws the picture in 8 bits, so it stays within paper white";
        else if (!im.frameAboveWhite)
            note = "the picture stays within paper white: only the tonemap of a PostProcess (exposure or tonemap, "
                   "no colour filter) goes above it";
    }
    if (request.activeNote != note) request.activeNote = note;
    app_update_hdr_output(request, im.outputInfo);
}

HdrOutputInfo Renderer::output_info() const { return app_hdr_output(); }

void Renderer::set_post_bypass(bool bypass) {
    if (impl_) impl_->postBypass = bypass;
}
bool Renderer::post_bypass() const { return impl_ && impl_->postBypass; }

Json Renderer::frame_graph_report() const {
    if (!impl_ || !(impl_->anyFrameRendered || impl_->graphFromCapture)) return Json();
    Impl& I = *impl_;
    auto r3 = [](double v) { return std::round(v * 1000.0) / 1000.0; };
    std::vector<RenderStats::PassTime> passes;
    std::vector<RenderStats::JobTime> jobs;
    I.pass_times(passes, jobs);
    Json out = Json::object();
    out["source"] = I.graphFromCapture ? "capture" : "frame";
    out["backend"] = backend_name();
    out["graph"] = I.graph.to_json();
    Json passList = Json::array();
    bool anyGpu = false;
    for (const RenderStats::PassTime& p : passes) {
        anyGpu = anyGpu || p.gpuMs >= 0.0;
        passList.push_back(
            Json::object({{"name", p.name}, {"job", p.job}, {"cpuMs", r3(p.cpuMs)}, {"gpuMs", r3(p.gpuMs)}}));
    }
    out["passTimes"] = std::move(passList);
    Json jobList = Json::array();
    for (const RenderStats::JobTime& j : jobs)
        jobList.push_back(
            Json::object({{"job", j.job}, {"passes", j.passes}, {"cpuMs", r3(j.cpuMs)}, {"gpuMs", r3(j.gpuMs)}}));
    out["jobTimes"] = std::move(jobList);
    Json gpu = Json::object();
    std::string why;
    const bool supported = I.gpuTimer.supported();
    const bool measuring = supported && Profiler::on();
    if (!supported)
        why = I.gpuTimer.reason();
    else if (!measuring)
        why =
            "the profiler is off and the GPU timers only run while it is on (perf.profile, play.report's profile, the "
            "editor's Performance panel; render.frame_graph switches it on for its own call when profileFrames is "
            "above "
            "0)";
    else if (!anyGpu)
        why = "no GPU time has come back yet: timer queries are read a few frames late, so draw a few more frames with "
              "the profiler on (render.frame_graph's profileFrames: up to 60)";
    gpu["supported"] = supported;
    gpu["measuring"] = measuring;
    gpu["reason"] = why.empty() ? Json(nullptr) : Json(why);
    gpu["maxTimedPasses"] = GpuTimer::kMaxTimedPasses;
    out["gpu"] = std::move(gpu);
    // The post-processing passes on their own: each with its times and their sum. A GPU time that does not exist is null with the
    // reason ("unavailable"), never 0. The effects folded into the `post` pass share its time: they are not timed one by one.
    {
        RenderStats st;
        st.passes = passes;
        const PostPassTimes post = post_pass_times(st);
        Json pl = Json::array();
        for (const RenderStats::PassTime& p : post.passes)
            pl.push_back(Json::object({{"name", p.name},
                                       {"job", p.job},
                                       {"cpuMs", r3(p.cpuMs)},
                                       {"gpuMs", p.gpuMs >= 0.0 ? Json(r3(p.gpuMs)) : Json(nullptr)}}));
        std::size_t timed = 0;
        for (const RenderStats::PassTime& p : post.passes) timed += p.gpuMs >= 0.0 ? 1 : 0;
        Json pp = Json::object();
        pp["passes"] = std::move(pl);
        pp["gpuPassesTimed"] = timed;
        // A total over only some of the passes is a lower bound, never the whole cost: say so.
        pp["gpuPartial"] = timed > 0 && timed < post.passes.size();
        pp["cpuMs"] = r3(post.cpuMs);
        pp["gpuMs"] = post.gpuMs >= 0.0 ? Json(r3(post.gpuMs)) : Json(nullptr);
        pp["gpuStatus"] = post.gpuMs >= 0.0 ? "measured" : "unavailable";
        pp["gpuReason"] = post.gpuMs >= 0.0     ? Json(nullptr)
                          : post.passes.empty() ? Json("this frame has no post-processing pass")
                          : !why.empty()        ? Json(why)
                                                : Json("the GPU timer has no answer for these passes yet");
        pp["note"] = "The sum of the passes named bloom-*, exposure-*, post and the other effect passes (prepass and "
                     "sprite-coverage "
                     "are not counted). Effects folded into the single `post` pass (vignette, grain, grading, sharpen, "
                     "outline, ...) "
                     "have no time of their own: `post` is their total.";
        out["postProcess"] = std::move(pp);
    }
    return out;
}

Json Renderer::asset_report() const {
    if (!impl_ || !impl_->assets) return Json::object();
    Json j = impl_->assets->report();
    j["fonts"] = impl_->fonts->report();
    return j;
}

Json Renderer::material_cost(const MeshRenderer& mr) {
    if (!impl_ || !impl_->assets) return Json::object();
    render::MeshAsset* mesh = mr.mesh.empty() ? nullptr : impl_->assets->mesh(mr.mesh);
    const auto material_of = [&](const std::string& path) -> const render::MaterialAsset* {
        const render::MaterialAsset* m = path.empty() ? nullptr : impl_->assets->material(path);
        return m && m->ok ? m : nullptr;
    };
    if (!mesh || !mr.materials.is_object() || mr.materials.empty())
        return render::material_cost_report(mr, mesh, material_of(mr.material), impl_->physW, impl_->physH);
    // MeshRenderer.materials: one report per material, of the parts drawn with it, and the dearest of each feature.
    std::map<std::string, std::vector<int>> groups;
    for (std::size_t p = 0; p < mesh->parts.size(); ++p)
        groups[render::part_material_path(mr, mesh->parts[p])].push_back(int(p));
    std::vector<Json> reports;
    for (const auto& [path, parts] : groups) {
        const render::MeshAsset* drawn = groups.size() > 1 ? impl_->assets->mesh_subset(*mesh, parts) : mesh;
        reports.push_back(render::material_cost_report(mr, drawn, material_of(path), impl_->physW, impl_->physH));
    }
    return reports.empty()
               ? render::material_cost_report(mr, mesh, material_of(mr.material), impl_->physW, impl_->physH)
               : render::merge_cost_reports(reports);
}

// ---- camera helpers ----
Vec2 Renderer::world_to_screen(Vec3 p, Entity camera) const {
    if (!impl_) return {};
    return impl_->view_to_pointer(
        impl_->camera_for(camera, nullptr).world_to_screen(p, Vec2{float(impl_->targetW), float(impl_->targetH)}));
}

bool Renderer::in_front_of_camera(Vec3 p, Entity camera) const {
    return impl_ && impl_->camera_for(camera, nullptr).in_front(p);
}

void Renderer::screen_ray(Vec2 s, Vec3& origin, Vec3& dir, Entity camera) const {
    origin = {};
    dir = kForward;
    if (!impl_) return;
    s = impl_->pointer_to_view(s);
    impl_->camera_for(camera, &s).screen_ray(s, Vec2{float(impl_->targetW), float(impl_->targetH)}, origin, dir);
}

Vec3 Renderer::screen_to_world(Vec2 s, float depth, Entity camera) const {
    if (!impl_) {
        Vec3 o, d;
        screen_ray(s, o, d, camera);
        return o;
    }
    s = impl_->pointer_to_view(s);
    return impl_->camera_for(camera, &s).screen_to_world(s, Vec2{float(impl_->targetW), float(impl_->targetH)}, depth);
}

std::vector<Entity> Renderer::cameras() const {
    std::vector<Entity> out;
    if (impl_)
        for (const CameraInfo& c : impl_->logicCams.empty() ? impl_->lastCams : impl_->logicCams)
            if (c.entity) out.push_back(c.entity);
    return out;
}

Entity Renderer::camera_at(Vec2 screenPos) const {
    if (!impl_ || !impl_->over_low_picture(screenPos)) return kNullEntity;
    screenPos = impl_->pointer_to_view(screenPos);
    return impl_->camera_for(kNullEntity, &screenPos).entity;
}

std::optional<Vec2> Renderer::design_to_view(Vec2 design) const {
    if (!impl_) return design;
    if (!impl_->over_low_picture(design)) return std::nullopt;
    return impl_->pointer_to_view(design);
}

Vec2 Renderer::view_to_design(Vec2 view) const { return impl_ ? impl_->view_to_pointer(view) : view; }

std::optional<Renderer::RenderTargetView> Renderer::render_target_view(World& world, const std::string& name) const {
    if (!impl_ || name.empty()) return std::nullopt;
    Entity found;
    world.each<Camera>([&](Entity e, Camera& c) {
        if (found || c.renderTarget != name || !entity_active(world, e)) return;
        Camera probe = c;
        probe.renderTargetSize =
            Vec2{1, 1};  // a size that is off is clamped when drawn, not a reason to skip the camera
        if (camera_render_target_problem(probe).empty()) found = e;
    });
    if (!found) return std::nullopt;
    RenderTargetView v;
    v.camera = found;
    camera_render_target_pixels(*world.get<Camera>(found), v.width, v.height);
    const Vec2 size{float(v.width), float(v.height)};
    const CameraInfo ci = impl_->build_camera(world, found, &size, true);
    const Mat4 viewProj = ci.viewProj;
    v.to_pixels = [viewProj, size](Vec3 p) {
        const Vec4 c = viewProj * Vec4{p, 1.0f};
        const float w = std::fabs(c.w) > 1e-8f ? c.w : 1e-8f;
        return Vec2{(c.x / w * 0.5f + 0.5f) * size.x, (1.0f - (c.y / w * 0.5f + 0.5f)) * size.y};
    };
    return v;
}

Vec2 Renderer::framebuffer_to_design(Vec2 fb, int fbW, int fbH, ScaleMode mode) const {
    int tw = impl_ ? impl_->targetW : fbW, th = impl_ ? impl_->targetH : fbH;
    Viewport vp = impl_ ? impl_->present_viewport(mode, fbW, fbH) : compute_viewport(mode, fbW, fbH, tw, th);
    if (vp.w <= 0 || vp.h <= 0) return fb;
    return {(fb.x - vp.x) / vp.w * float(tw), (fb.y - vp.y) / vp.h * float(th)};
}

Vec2 Renderer::design_to_framebuffer(Vec2 d, int fbW, int fbH, ScaleMode mode) const {
    int tw = impl_ ? impl_->targetW : fbW, th = impl_ ? impl_->targetH : fbH;
    Viewport vp = impl_ ? impl_->present_viewport(mode, fbW, fbH) : compute_viewport(mode, fbW, fbH, tw, th);
    if (vp.w <= 0 || vp.h <= 0 || tw <= 0 || th <= 0) return d;
    return {vp.x + d.x / float(tw) * vp.w, vp.y + d.y / float(th) * vp.h};
}

// ---------------------------------------------------------------------------
// render_world
// ---------------------------------------------------------------------------
void RendererTestAccess::set_cluster_compaction(Renderer& r, bool on) {
    if (r.impl_) r.impl_->clusterCompaction = on;
}
std::uint64_t RendererTestAccess::cluster_compacted_draws(Renderer& r) {
    return r.impl_ ? r.impl_->clusterCompactedDraws : 0;
}
render::Gpu* RendererTestAccess::gpu(Renderer& r) { return r.impl_ ? &r.impl_->gpu : nullptr; }
render::GpuScene* RendererTestAccess::gpu_scene(Renderer& r) { return r.impl_ ? &r.impl_->gpuScene : nullptr; }
render::VisibilityBuffer* RendererTestAccess::visibility(Renderer& r) {
    return r.impl_ ? &r.impl_->visibility : nullptr;
}
void RendererTestAccess::deny_probe_captures(Renderer& r, bool deny) {
    if (r.impl_) r.impl_->probes.pvCapturesDenied = deny;
}
render::PvCounters RendererTestAccess::probe_volume_counters(const Renderer& r) {
    if (!r.impl_) return render::PvCounters{};
    render::PvCounters c = r.impl_->probes.pv.counters();
    c.settled = c.settled && !r.impl_->probes.pvLive.placing();
    c.frameCaptures = r.impl_->probes.pvFrameCaptures;
    return c;
}
render::AssetVirtual* RendererTestAccess::virtual_textures(Renderer& r) {
    return r.impl_ && r.impl_->assets ? &r.impl_->assets->virtual_textures() : nullptr;
}
render::Assets* RendererTestAccess::assets(Renderer& r) { return r.impl_ ? r.impl_->assets.get() : nullptr; }
bool RendererTestAccess::eye_camera(Renderer& r, int eye, Vec3& position, Vec3& forward) {
    if (!r.impl_ || !r.impl_->stereoFrame || eye < 0 || eye > 1) return false;
    const CameraInfo& c = r.impl_->stereoFrame->eyes[std::size_t(eye)];
    position = c.position;
    forward = c.forward;
    return true;
}

gpu::Device* RendererTestAccess::device(Renderer& r) {
    return r.impl_ && r.impl_->gpu.has_device() ? &r.impl_->gpu.device() : nullptr;
}
void RendererTestAccess::geo_cache_limits(Renderer& r, std::uint64_t perCache, std::uint64_t total) {
    if (!r.impl_ || !r.impl_->assets) return;
    if (auto* geo = r.impl_->assets->geo_caches()) geo->stream().set_limits(perCache, total);
}
std::uint64_t RendererTestAccess::geo_cache_reads(Renderer& r) {
    const auto* geo = r.impl_ && r.impl_->assets ? r.impl_->assets->geo_caches_if_made() : nullptr;
    return geo ? geo->stats().reads : 0;
}
std::uint64_t RendererTestAccess::geo_cache_uploads(Renderer& r) {
    const auto* geo = r.impl_ && r.impl_->assets ? r.impl_->assets->geo_caches_if_made() : nullptr;
    return geo ? geo->stats().uploads : 0;
}
std::uint64_t RendererTestAccess::geo_cache_animations(Renderer& r) {
    const auto* geo = r.impl_ && r.impl_->assets ? r.impl_->assets->geo_caches_if_made() : nullptr;
    return geo ? geo->stats().vertexAnimations : 0;
}
std::uint64_t RendererTestAccess::geo_cache_loading(Renderer& r) {
    const auto* geo = r.impl_ && r.impl_->assets ? r.impl_->assets->geo_caches_if_made() : nullptr;
    return geo ? geo->stats().loadingAnimations : 0;
}
void RendererTestAccess::geo_cache_anim_limits(Renderer& r, std::uint64_t total, std::uint64_t keepBuilds) {
    if (auto* geo = r.impl_->assets->geo_caches()) geo->set_anim_limits(total, keepBuilds);
}
bool RendererTestAccess::geo_cache_bounds(Renderer& r, const World& world, Entity e, Vec3& lo, Vec3& hi) {
    const auto* geo = r.impl_ && r.impl_->assets ? r.impl_->assets->geo_caches_if_made() : nullptr;
    return geo && geo->bounds(world, e, lo, hi);
}
render::OceanFft* RendererTestAccess::ocean_fft(Renderer& r) { return r.impl_ ? &r.impl_->oceanFft : nullptr; }
const render::FrameGraph* RendererTestAccess::frame_graph(Renderer& r) { return r.impl_ ? &r.impl_->graph : nullptr; }
const render::soft::ClipWorld* RendererTestAccess::software_world(Renderer& r) {
    return r.impl_ ? r.impl_->softRays.world() : nullptr;
}
render::TransientPoolStats RendererTestAccess::transient_stats(Renderer& r) {
    render::TransientPoolStats out;
    if (r.impl_ && r.impl_->transients) {
        const TargetPoolStats s = r.impl_->transients->pool.stats();
        out = {s.live, s.inUse, s.created, s.reused, s.destroyed};
    }
    return out;
}

void RendererTestAccess::force_output(Renderer& r, const HdrOutputInfo* info) {
    if (!r.impl_) return;
    r.impl_->outputForced = info != nullptr;
    r.impl_->forcedOutput = info ? *info : HdrOutputInfo{};
}

void RendererTestAccess::last_cluster_info(Renderer& r, float out[4]) {
    for (int c = 0; c < 4; ++c) out[c] = r.impl_ ? r.impl_->lastClusterInfo[c] : 0.0f;
}

bool RendererTestAccess::read_floats(Renderer& r, bool present, std::vector<float>& out, std::string* error) {
    if (!r.initialized()) {
        if (error) *error = "Renderer is not initialized";
        return false;
    }
    return r.impl_->read_floats(present, out, error);
}

render::ShadowRowsStats RendererTestAccess::shadow_rows_stats(Renderer& r) {
    render::ShadowRowsStats out;
    if (r.impl_)
        out = {int(r.impl_->shadowRowsRing.size()), int(r.impl_->shadowRowUploads),
               int(r.impl_->shadowCache.contours.contoursMade)};
    return out;
}

void RendererTestAccess::force_post_effects(Renderer& r, std::uint32_t effects) {
    if (r.impl_) r.impl_->forceEffects = effects;
}

namespace {
constexpr DebugViewInfo kDebugViews[] = {
    {DebugView::None, "none", "Lit"},
    {DebugView::Depth, "depth", "Depth"},
    {DebugView::Normals, "normals", "Normals"},
    {DebugView::Ao, "ao", "Ambient occlusion"},
    {DebugView::Cascades, "cascades", "Shadow cascades"},
    {DebugView::ShadowPages, "shadowPages", "Shadow pages"},
    {DebugView::Occlusion, "occlusion", "Occlusion culling"},
    {DebugView::MotionVectors, "motionVectors", "Motion vectors"},
    {DebugView::Albedo, "albedo", "Albedo"},
    {DebugView::Material, "material", "Roughness and metalness"},
    {DebugView::Overdraw, "overdraw", "Overdraw"},
    {DebugView::Cost, "cost", "Shading cost"},
    {DebugView::UvDensity, "uvDensity", "Texel density"},
    {DebugView::ProbeVolumes, "probeVolumes", "Probe volumes"},
    {DebugView::VirtualPages, "virtualPages", "Virtual texture pages"},
    {DebugView::SoftwareFields, "softwareFields", "Software rays: fields"},
    {DebugView::SoftwareClipmap, "softwareClipmap", "Software rays: clipmap"},
    {DebugView::SoftwareCache, "softwareCache", "Software rays: lit points"},
    {DebugView::Clusters, "clusters", "Mesh clusters"},
    {DebugView::ClusterLevels, "clusterLevels", "Mesh cluster levels"},
    {DebugView::ClusterTiles, "clusterTiles", "Mesh cluster material tiles"},
    {DebugView::ClusterStreaming, "clusterStreaming", "Mesh cluster streaming"},
};
}  // namespace

std::span<const DebugViewInfo> debug_view_infos() { return std::span<const DebugViewInfo>(kDebugViews); }

const char* debug_view_name(DebugView view) {
    for (const DebugViewInfo& i : kDebugViews)
        if (i.view == view) return i.name;
    return "none";
}

std::optional<DebugView> debug_view_from_name(std::string_view name) {
    for (const DebugViewInfo& i : kDebugViews)
        if (name == i.name) return i.view;
    return std::nullopt;
}

void Renderer::set_debug_view(DebugView view) {
    if (impl_) impl_->debugView = view;
}

DebugView Renderer::debug_view() const { return impl_ ? impl_->debugView : DebugView::None; }

DebugViewPrecision Renderer::debug_view_precision() const {
    DebugViewPrecision p;
    p.format = "rgba16f";
    if (impl_ && initialized() && !impl_->gpu.debug_view_float_counts()) {
        p.floatCounts = false;
        p.countCap = kDebugViewByteCap;
        p.format = "rgba8";
    }
    return p;
}

void Renderer::reset_post_history(std::uint64_t camera) {
    if (impl_) impl_->customPost.reset_history(camera);
}

std::uint64_t RendererTestAccess::decal_atlas_bytes(Renderer& r) { return r.impl_ ? r.impl_->decalAtlas.bytes : 0; }

render::SkyBuilds RendererTestAccess::sky_builds(Renderer& r) {
    if (!r.impl_) return {};
    return {r.impl_->physSky.air_builds(), r.impl_->physSky.view_builds(0), r.impl_->physSky.view_builds(1)};
}
int RendererTestAccess::hiz_reduces(Renderer& r) { return r.impl_ ? r.impl_->hizReduces : 0; }
render::WaterRenderer* RendererTestAccess::waters(Renderer& r) { return r.impl_ ? &r.impl_->waters : nullptr; }
render::ShellsRenderer* RendererTestAccess::shells(Renderer& r) { return r.impl_ ? &r.impl_->shells : nullptr; }
render::RtScene* RendererTestAccess::rt_scene(Renderer& r) { return r.impl_ ? &r.impl_->rtScene : nullptr; }
render::RtEffects* RendererTestAccess::rt_effects(Renderer& r) { return r.impl_ ? &r.impl_->rtEffects : nullptr; }
render::LightGridScene* RendererTestAccess::light_grid(Renderer& r) { return r.impl_ ? &r.impl_->lightGrid : nullptr; }
render::RtGiProbes* RendererTestAccess::rt_gi(Renderer& r) { return r.impl_ ? &r.impl_->rtGi : nullptr; }
std::vector<float> RendererTestAccess::gi_rt_bounce_flags(Renderer& r) {
    return r.impl_ ? r.impl_->probes.gi.rtBounceLog : std::vector<float>{};
}
void RendererTestAccess::gi_log_rt_bounce(Renderer& r, bool on) {
    if (r.impl_) r.impl_->probes.gi.rtLogBounce = on;
}
bool RendererTestAccess::path_trace_set_failure(Renderer& r, const std::string& job, const std::string& why) {
    if (!r.impl_) return false;
    const auto it = r.impl_->ptState.jobs.find(job);
    if (it == r.impl_->ptState.jobs.end()) return false;
    it->second.failure = why;
    return true;
}
void RendererTestAccess::gi_pixel_last_not_run(Renderer& r, bool on) {
    if (r.impl_) r.impl_->testGiPixelLastNotRun = on;
}
std::size_t RendererTestAccess::path_trace_jobs(Renderer& r) { return r.impl_ ? r.impl_->ptState.jobs.size() : 0; }
render::RtDenoiser* RendererTestAccess::rt_denoiser(Renderer& r) { return r.impl_ ? &r.impl_->rtDenoiser : nullptr; }
void RendererTestAccess::rt_many_raw(Renderer& r, bool raw) { r.impl_->rtManyRaw = raw; }

bool RendererTestAccess::rt_many_reused(Renderer& r) { return r.impl_->rtManyFrame.reused; }

RendererTestAccess::RtShadowDraws RendererTestAccess::rt_shadow_draws(Renderer& r) {
    if (!r.impl_) return {};
    return {r.impl_->rtShadowDraws.mask, r.impl_->rtShadowDraws.withCascades, r.impl_->rtShadowDraws.local,
            r.impl_->rtShadowDraws.many};
}
RendererTestAccess::GiPixelDraws RendererTestAccess::rt_gi_pixel_draws(Renderer& r) {
    if (!r.impl_) return {};
    return {r.impl_->giPixelDraws.on, r.impl_->giPixelDraws.off};
}
std::string RendererTestAccess::rt_effect_failure(Renderer& r) {
    return r.impl_ ? r.impl_->rtEffects.failure() : std::string();
}
int RendererTestAccess::hiz_cameras(Renderer& r) { return r.impl_ ? int(r.impl_->hizCams.size()) : 0; }
render::Ssgi* RendererTestAccess::ssgi(Renderer& r) { return r.impl_ ? &r.impl_->ssgi : nullptr; }
render::SoftRays* RendererTestAccess::soft_rays(Renderer& r) { return r.impl_ ? &r.impl_->softRays : nullptr; }
std::size_t RendererTestAccess::motion_histories(Renderer& r) { return r.impl_ ? r.impl_->prevModels.size() : 0; }
std::size_t RendererTestAccess::ray_records(Renderer& r) {
    return r.impl_ && r.impl_->rayRecords ? r.impl_->rayRecords->records.size() : 0;
}
std::array<std::uint64_t, 3> RendererTestAccess::ray_walks(Renderer& r) {
    if (!r.impl_) return {};
    return {r.impl_->gpuScene.ray_records_walked(), r.impl_->rtScene.records_walked(),
            r.impl_->softRays.records_walked()};
}
std::uint64_t RendererTestAccess::origin_shifts(Renderer& r) { return r.impl_ ? r.impl_->originShifts : 0; }
bool RendererTestAccess::origin_watched(Renderer& r, const World* world) {
    return r.impl_ && r.impl_->originWorld == world && r.impl_->originObserver != 0;
}
std::uint64_t RendererTestAccess::gi2d_shifts(Renderer& r) { return r.impl_ ? r.impl_->gi2d.shifts() : 0; }
bool RendererTestAccess::prev_view_proj(Renderer& r, Entity camera, Mat4& out) {
    if (!r.impl_) return false;
    const auto it = r.impl_->prevViewProj.find(camera.bits());
    if (it == r.impl_->prevViewProj.end()) return false;
    out = it->second.viewProj;
    return true;
}
bool RendererTestAccess::prev_jittered(Renderer& r, Entity camera, Mat4& jittered, Vec2& jitterPx) {
    if (!r.impl_) return false;
    const auto it = r.impl_->prevViewProj.find(camera.bits());
    if (it == r.impl_->prevViewProj.end()) return false;
    jittered = it->second.jittered;
    jitterPx = it->second.jitterPx;
    return true;
}
bool RendererTestAccess::last_job_needs_velocity(Renderer& r) { return r.impl_ && r.impl_->lastJobNeedsVelocity; }
bool RendererTestAccess::rr_guide_images(Renderer& r) {
    return r.impl_ &&
           (r.impl_->rrNormal.color.id != 0 || r.impl_->rrDiffuse.color.id != 0 || r.impl_->rrSpecular.color.id != 0 ||
            r.impl_->rrDepth.color.id != 0 || r.impl_->rrHit.color.id != 0);
}
bool RendererTestAccess::rr_hit_image(Renderer& r) { return r.impl_ && r.impl_->rrHit.color.id != 0; }
std::uint32_t RendererTestAccess::rt_gi_pixel_signal_id() { return Renderer::Impl::kRtGiPixelSignalId; }
std::uint32_t RendererTestAccess::rt_reflect_signal_id() { return Renderer::Impl::kRtReflectSignalId; }
bool RendererTestAccess::rr_signals_lost(Renderer& r) { return r.impl_ && r.impl_->rrSignalsLost; }
void RendererTestAccess::set_rr_signals_lost(Renderer& r, bool lost) {
    if (!r.impl_) return;
    r.impl_->rrSignalsLost = lost;
    r.impl_->rrAgreeFrames = 0;
}
bool RendererTestAccess::rr_failed(Renderer& r) { return r.impl_ && r.impl_->rrFailed; }
bool RendererTestAccess::rr_hit_program_failed(Renderer& r) { return r.impl_ && r.impl_->rrPrep.hit_failed(); }
void RendererTestAccess::force_velocity(Renderer& r, bool on) {
    if (!r.impl_) return;
    r.impl_->forceVelocity = on;
    if (!on) {
        render::destroy_target(r.impl_->gpu.device(), r.impl_->velocityProbe);
        render::destroy_target(r.impl_->gpu.device(), r.impl_->reactiveProbe);
    }
}
bool RendererTestAccess::rr_guide_programs(Renderer& r) {
    if (!r.impl_ || !r.impl_->gpu.has_device()) return false;
    gpu::Device& dev = r.impl_->gpu.device();
    if (!r.impl_->rrPrep.ready(dev)) return false;
    TargetFormat normal;  // colour 0 = the normal and roughness, colour 1 = the hardware depth
    normal.color = gpu::PixelFormat::Rgba16F;
    normal.color1 = gpu::PixelFormat::R32F;
    TargetFormat albedo;  // colour 0 = the diffuse albedo, colour 1 = the specular albedo
    albedo.color = albedo.color1 = gpu::PixelFormat::Rgba8;
    const bool ok = dev.state(r.impl_->rrPrep.pipeline(normal)) == gpu::ResourceState::Valid &&
                    dev.state(r.impl_->rrPrep.albedo_pipeline(albedo)) == gpu::ResourceState::Valid;
    r.impl_->rrPrep.release();
    return ok;
}
void RendererTestAccess::force_gbuffer(Renderer& r, bool on) {
    if (!r.impl_) return;
    r.impl_->forceGbuffer = on;
    if (!on) {
        render::destroy_target(r.impl_->gpu.device(), r.impl_->gbufferProbe[0]);
        render::destroy_target(r.impl_->gpu.device(), r.impl_->gbufferProbe[1]);
    }
}
bool RendererTestAccess::read_gbuffer(Renderer& r, int which, std::vector<float>& out, int& w, int& h,
                                      std::string* error) {
    if (!r.initialized()) {
        if (error) *error = "Renderer is not initialized";
        return false;
    }
    return r.impl_->read_gbuffer(which, out, w, h, error);
}
void RendererTestAccess::force_debug_probe(Renderer& r, bool on) {
    if (!r.impl_) return;
    r.impl_->forceDebugProbe = on;
    if (!on) render::destroy_target(r.impl_->gpu.device(), r.impl_->debugViewProbe);
}
void RendererTestAccess::force_debug_rgba8(Renderer& r, bool on) {
    if (r.impl_) r.impl_->gpu.set_debug_view_force_rgba8(on);
}
bool RendererTestAccess::read_debug_view(Renderer& r, std::vector<float>& out, int& w, int& h, std::string* error) {
    if (!r.initialized()) {
        if (error) *error = "Renderer is not initialized";
        return false;
    }
    return r.impl_->read_debug_view(out, w, h, error);
}
void RendererTestAccess::probe_camera(Renderer& r, Entity camera) {
    if (!r.impl_) return;
    r.impl_->probeCameraOnly = !camera.is_null();
    r.impl_->probeCamera = camera.is_null() ? 0 : camera.bits();
}
void RendererTestAccess::force_no_velocity_target(Renderer& r, bool on) {
    if (r.impl_) r.impl_->noVelocityTarget = on;
}
void RendererTestAccess::force_no_palette_sampling(Renderer& r, bool on) {
    if (r.impl_) r.impl_->noPaletteSampling = on;
}
void RendererTestAccess::submit_baked(Renderer& r, const std::vector<BakedCrowd>& crowds,
                                      const std::vector<CrowdInstance>& agents) {
    if (!r.impl_) return;
    r.impl_->bakedBindings.clear();
    for (const BakedCrowd& c : crowds) r.impl_->bakedBindings.push_back({c.crowd, c.clips});
    r.impl_->bakedRecords = agents;
}
RendererTestAccess::BakedProbe RendererTestAccess::baked_probe(const Renderer& r) {
    BakedProbe p;
    if (!r.impl_) return p;
    p.items = r.impl_->crowdLast.baked;
    p.full = r.impl_->crowdLast.full;
    p.impostors = r.impl_->crowdLast.impostors;
    p.dropped = r.impl_->crowdLast.dropped;
    p.frames = r.impl_->crowdLast.bakedFrames;
    p.proxies = int(r.impl_->bakedFrames.size());
    p.texels = r.impl_->bakedFrames.texels();
    p.models = int(r.impl_->crowdRenderer.models());
    p.bakedClips = int(r.impl_->crowdRenderer.baked_clips());
    return p;
}
void RendererTestAccess::set_palette_row_cap(Renderer& r, int rows) {
    if (r.impl_) r.impl_->paletteRowCap = rows;
}
void RendererTestAccess::reset_sprite_fx_warning(Renderer& r) {
    if (r.impl_) r.impl_->warnedSpriteFx = false;
}
void RendererTestAccess::reset_morph_warnings(Renderer& r) {
    if (r.impl_) r.impl_->warnedMorph = r.impl_->warnedMorphPrev = r.impl_->warnedMorphMaterial = false;
}
int RendererTestAccess::set_virtual_shadows_support(Renderer& r, int support) {
    const int before = r.impl_->vsmSupport;
    r.impl_->vsmSupport = support;
    r.impl_->vsmWhy = support < 0 ? "a test says so" : "";
    r.impl_->warnedVsm = false;
    return before;
}
std::uint64_t RendererTestAccess::kept_rows_written(Renderer& r) { return r.impl_->gpu.kept_rows_written(); }
bool RendererTestAccess::adopt_mesh(Renderer& r, const std::string& key, render::PreparedMesh& mesh) {
    if (!r.impl_ || !r.impl_->assets || r.impl_->assets->has_mesh(key)) return false;
    r.impl_->assets->adopt_mesh(key, mesh, {});
    return r.impl_->assets->has_mesh(key);
}
const render::MeshAsset* RendererTestAccess::find_mesh(Renderer& r, const std::string& key) {
    return r.impl_ && r.impl_->assets ? r.impl_->assets->find_mesh(key) : nullptr;
}
const float* RendererTestAccess::texture_average(Renderer& r, const std::string& path) {
    return r.impl_ && r.impl_->assets ? r.impl_->assets->texture(path)->average : nullptr;
}
const render::MeshAsset* RendererTestAccess::find_procedural(Renderer& r, const std::string& id) {
    return r.impl_ && r.impl_->assets ? r.impl_->assets->find_procedural(id) : nullptr;
}
std::size_t RendererTestAccess::material_morph_twin_bytes(Renderer& r) {
    return r.impl_ && r.impl_->assets ? r.impl_->assets->morph_twin_bytes() : 0;
}
std::size_t RendererTestAccess::palette_image_allocs(Renderer& r) {
    return r.impl_ ? r.impl_->gpu.palette_image_allocs() : 0;
}
bool RendererTestAccess::read_reactive(Renderer& r, std::vector<float>& out, int& w, int& h, std::string* error) {
    if (!r.initialized()) {
        if (error) *error = "Renderer is not initialized";
        return false;
    }
    return r.impl_->read_reactive(out, w, h, error);
}
bool RendererTestAccess::read_velocity(Renderer& r, std::vector<float>& out, int& w, int& h, std::string* error) {
    if (!r.initialized()) {
        if (error) *error = "Renderer is not initialized";
        return false;
    }
    return r.impl_->read_velocity(out, w, h, error);
}
void RendererTestAccess::force_jitter(Renderer& r, int phases) {
    if (r.impl_) r.impl_->jitterForce = std::max(phases, 0);
}
std::vector<Vec2> RendererTestAccess::last_jitter(Renderer& r) {
    std::vector<Vec2> out;
    if (r.impl_)
        for (const CameraInfo& c : r.impl_->lastCams) out.push_back(c.jitterPx);
    return out;
}
std::vector<float> RendererTestAccess::last_mip_bias(Renderer& r) {
    std::vector<float> out;
    if (r.impl_)
        for (const CameraInfo& c : r.impl_->lastCams) out.push_back(c.mipBias);
    return out;
}
int RendererTestAccess::post_history_images(Renderer& r) {
    return r.impl_ ? r.impl_->customPost.history_image_count() : 0;
}

void RendererTestAccess::set_post_history_budget(Renderer& r, std::uint64_t bytes) {
    if (r.impl_) r.impl_->customPost.set_history_budget(bytes);
}
void RendererTestAccess::refuse_post_history(Renderer& r, bool refuse) {
    if (r.impl_) r.impl_->customPost.set_history_refused(refuse);
}
void RendererTestAccess::withhold_rt_tint_kernel(Renderer& r) {
    if (r.impl_) r.impl_->rtTintWithheld = true;
}
int RendererTestAccess::post_history_attempts(Renderer& r) {
    return r.impl_ ? r.impl_->customPost.history_attempts() : 0;
}

void RendererTestAccess::inject_gpu_frame_ms(Renderer& r, double ms) {
    if (r.impl_) r.impl_->testGpuFrames.push_back(ms);
}

void RendererTestAccess::set_before_frame_graph(Renderer& r, std::function<void()> hook) {
    if (r.impl_) r.impl_->beforeFrameGraph = std::move(hook);
}

int RendererTestAccess::taa_images(Renderer& r) { return r.impl_ ? r.impl_->taa.history_image_count() : 0; }
void RendererTestAccess::set_eyes_by_half(Renderer& r, bool on) {
    if (r.impl_) r.impl_->eyesByHalf = on ? 1 : 0;
}
bool RendererTestAccess::eyes_by_half(Renderer& r) { return r.impl_ && r.impl_->eyes_by_half(); }
bool RendererTestAccess::stereo_wide(Renderer& r) { return r.impl_ && r.impl_->stereoWide.color.id != 0; }
bool RendererTestAccess::taa_used_history(Renderer& r, Entity camera) {
    return r.impl_ && r.impl_->taa.last_used_history(camera.bits());
}
int RendererTestAccess::taa_resets(Renderer& r) { return r.impl_ ? r.impl_->taa.resets() : 0; }
int RendererTestAccess::upscale_phases(Renderer& r) { return r.impl_ ? r.impl_->temporalPhases : 0; }
int RendererTestAccess::upscale_impl(Renderer& r) { return r.impl_ ? int(r.impl_->upscaleImpl) : 0; }
bool RendererTestAccess::upscale_used_history(Renderer& r) {
    return r.impl_ && r.impl_->taa.last_used_history(render::kUpscaleCamKey);
}
std::vector<std::string> RendererTestAccess::output_passes(Renderer& r) {
    std::vector<std::string> out;
    if (r.impl_)
        for (const char* name : r.impl_->outputPassLog) out.emplace_back(name);
    return out;
}
void RendererTestAccess::framegen_assume_hooked(Renderer& r) {
    if (!r.impl_ || !r.impl_->gpu.has_device()) return;
    render::FrameGenSwapchain fs;
    fs.backend = r.impl_->gpu.device().backend();
    r.impl_->framegen.attach(&r.impl_->gpu.device(), render::vendor_env_of(r.impl_->gpu.device()), fs, true);
}
bool RendererTestAccess::hudless_target_alive(Renderer& r) {
    return r.impl_ && r.impl_->gpu.has_device() && r.impl_->hudlessTarget.valid(r.impl_->gpu.device());
}
gpu::Image RendererTestAccess::filtered_output_image(Renderer& r) {
    return r.impl_ ? r.impl_->outFilterTarget.texture_image() : gpu::Image{};
}
gpu::Image RendererTestAccess::hudless_image(Renderer& r) {
    return r.impl_ ? r.impl_->hudlessTarget.texture_image() : gpu::Image{};
}
bool RendererTestAccess::read_hudless(Renderer& r, std::vector<std::uint8_t>& rgba, int& w, int& h) {
    if (!r.impl_ || !r.impl_->gpu.has_device() || !r.impl_->hudlessTarget.valid(r.impl_->gpu.device())) return false;
    const Target& t = r.impl_->hudlessTarget;
    w = t.w;
    h = t.h;
    return r.impl_->read_rgba8(t.texture_image(), t.texView, t.w, t.h, rgba, nullptr, false, true);
}
bool RendererTestAccess::mfx_failed(Renderer& r) { return r.impl_ && r.impl_->mfxFailed; }
bool RendererTestAccess::vendor_failed(Renderer& r, int index) {
    return r.impl_ && index >= 0 && index < render::kVendorUpscalerCount && r.impl_->vendorFailed[index];
}
int RendererTestAccess::mfx_encoded(Renderer& r) { return r.impl_ ? r.impl_->mfxScaler.encoded() : 0; }
int RendererTestAccess::mfx_generation(Renderer& r) { return r.impl_ ? r.impl_->mfxScaler.generation() : 0; }
bool RendererTestAccess::mfx_reset(Renderer& r) { return r.impl_ && r.impl_->mfxLastReset; }
void RendererTestAccess::mfx_force_create_failure(Renderer& r, bool fail) {
    if (r.impl_) r.impl_->mfxForceCreateFail = fail;
}
void RendererTestAccess::mfx_signs(Renderer& r, float jitterSign, float motionSign) {
    if (!r.impl_) return;
    r.impl_->mfxJitterSign = jitterSign;
    r.impl_->mfxMotionSign = motionSign;
}
void RendererTestAccess::mfx_force_support(Renderer& r, bool spatial, bool temporal) {
    if (!r.impl_) return;
    r.impl_->mfxSupport = render::metalfx::Support{};
    r.impl_->mfxSupport.spatial = spatial;
    r.impl_->mfxSupport.temporal = temporal;
    r.impl_->mfxSupportKnown = true;
}
void RendererTestAccess::mfx_prep_only(Renderer& r, bool only) {
    if (r.impl_) r.impl_->mfxPrepOnly = only;
}
bool RendererTestAccess::mfx_reactive_enabled(Renderer& r) { return r.impl_ && r.impl_->mfxScaler.reactive_mask(); }
int RendererTestAccess::mfx_reactive_frames(Renderer& r) { return r.impl_ ? r.impl_->mfxScaler.reactive_encoded() : 0; }
void RendererTestAccess::mfx_no_reactive(Renderer& r, bool none) {
    if (r.impl_) r.impl_->mfxNoReactive = none;
}
void RendererTestAccess::mfx_scaler_hooks(Renderer& r, bool emptyBuffers, bool failBuffers) {
    if (!r.impl_) return;
    render::metalfx::Scaler::TestHooks h;
    h.emptyBuffers = emptyBuffers;
    h.failBuffers = failBuffers;
    r.impl_->mfxScaler.set_test_hooks(h);
}
bool RendererTestAccess::mfx_wait_signalled(Renderer& r, int timeoutMs) {
    return r.impl_ && r.impl_->mfxScaler.test_wait_signalled(timeoutMs);
}
int RendererTestAccess::mfx_images(Renderer& r) {
    return r.impl_ ? int(r.impl_->mfxDepth.color.id != 0) + int(r.impl_->mfxMotion.color.id != 0) : 0;
}
bool RendererTestAccess::mfx_last_wrote(Renderer& r) { return r.impl_ && r.impl_->mfxLastWrote; }
bool RendererTestAccess::mfx_read_prep(Renderer& r, int x, int y, float out[3], std::string* error) {
    if (!r.impl_ || !r.impl_->mfxDepth.valid(r.impl_->gpu.device()) ||
        !r.impl_->mfxMotion.valid(r.impl_->gpu.device())) {
        if (error) *error = "the MetalFX preparation images are not alive";
        return false;
    }
    Renderer::Impl& im = *r.impl_;
    if (!im.gpu.committed()) {  // the frame's work must be submitted before a read-back waits for it
        im.gpu.commit_frame();
        im.gpu.note_commit();
    }
    std::vector<std::uint8_t> depth, motion;
    gpu::Device& device = im.gpu.device();
    if (!render::result_ok(device.read_storage_image(im.mfxDepth.color, gpu::PixelFormat::R32F, x, y, 1, 1, depth),
                           error) ||
        !render::result_ok(device.read_storage_image(im.mfxMotion.color, gpu::PixelFormat::Rg16F, x, y, 1, 1, motion),
                           error))
        return false;
    if (depth.size() < 4 || motion.size() < 4) {
        if (error) *error = "the read-back of the MetalFX preparation images came back short";
        return false;
    }
    std::memcpy(&out[0], depth.data(), 4);
    auto half_to_float =
        [](std::uint16_t h) {  // IEEE half -> float (the values here are normal numbers, zero or small)
            const int sign = (h >> 15) & 1, exp = (h >> 10) & 0x1F, man = h & 0x3FF;
            float v = exp == 0    ? std::ldexp(float(man), -24)
                      : exp == 31 ? std::numeric_limits<float>::infinity()
                                  : std::ldexp(float(man | 0x400), exp - 25);
            return sign ? -v : v;
        };
    for (int i = 0; i < 2; ++i) {
        std::uint16_t h;
        std::memcpy(&h, &motion[std::size_t(i) * 2], 2);
        out[1 + i] = half_to_float(h);
    }
    return true;
}
int RendererTestAccess::taa_format(Renderer& r) { return r.impl_ ? int(r.impl_->taa.history_format()) : 0; }
bool RendererTestAccess::taa_unavailable(Renderer& r) { return r.impl_ && r.impl_->taa.unavailable(); }
bool RendererTestAccess::taa_upscale_unavailable(Renderer& r) { return r.impl_ && r.impl_->taa.upscale_unavailable(); }
void RendererTestAccess::taa_set_budget(Renderer& r, std::uint64_t bytes) {
    if (r.impl_) r.impl_->taa.set_budget(bytes);
}
void RendererTestAccess::taa_force_rgba8(Renderer& r, bool force) {
    if (r.impl_) r.impl_->taa.force_rgba8(force);
}
render::ScreenTextInfo RendererTestAccess::screen_text(Renderer& r) {
    render::ScreenTextInfo o;
    if (!r.impl_) return o;
    const Renderer::Impl& im = *r.impl_;
    o.atlas = im.textAtlasView.id != 0;
    o.cells = im.textCells.valid(im.gpu.device());
    o.target = im.screenTarget.valid(im.gpu.device());
    o.palette = im.textPalView.id != 0;
    o.atlasW = im.textAtlas.width;
    o.atlasH = im.textAtlas.height;
    o.cellsW = im.textCells.w;
    o.cellsH = im.textCells.h;
    o.cellW = im.textAtlas.cellW;
    o.cellH = im.textAtlas.cellH;
    o.glyphs = im.textAtlas.slots;
    o.builds = im.textAtlasBuilds;
    return o;
}
void RendererTestAccess::screen_fail_images(Renderer& r, bool fail) {
    if (r.impl_) r.impl_->screenFailImages = fail;
}
void RendererTestAccess::screen_fail_prepare(Renderer& r, bool fail) {
    if (r.impl_) r.impl_->screenFailPrepare = fail;
}
int RendererTestAccess::target_builds(Renderer& r) { return r.impl_ ? r.impl_->targetBuilds : 0; }
std::uint64_t RendererTestAccess::screen_image_id(Renderer& r) {
    return r.impl_ ? std::uint64_t(r.impl_->screenTarget.color.id) : 0;
}
int RendererTestAccess::output_idle_frames() { return Renderer::Impl::kOutputIdleFrames; }
render::OutputTargetsInfo RendererTestAccess::output_targets(Renderer& r) {
    render::OutputTargetsInfo o;
    if (!r.impl_) return o;
    const Renderer::Impl& im = *r.impl_;
    o.out = im.outTarget.valid(im.gpu.device());
    o.outDepth = o.out && im.outTarget.depth.id != 0;
    o.filter = im.outFilterTarget.valid(im.gpu.device());
    o.spatial = im.spatialTarget.valid(im.gpu.device());
    o.outW = im.outTarget.w;
    o.outH = im.outTarget.h;
    o.outSamples = im.outTarget.samples;
    return o;
}

int RendererTestAccess::ldr_cut_format(Renderer& r) {
    return r.impl_ && r.impl_->ldrMid[0].valid(r.impl_->gpu.device()) ? int(r.impl_->ldrMid[0].format.color) : 0;
}

void Renderer::update(World& world) {
    if (!initialized()) return;
    Impl& im = *impl_;
    im.watch_world(world);  // before the cameras: a rebase between two frames has already moved them
    // The display screen (render.screen) of this frame: decided before the cameras are built (they hand the colour filter to it) and before the
    // picture is placed (the screen places the low-resolution picture itself).
    im.screenLive =
        !im.stereoView && im.screen.mode != render::ScreenMode::None && !im.screenBroken && im.gpu.screen_ready();
    // Its images are made now, not when the picture is drawn: the cameras hand their colour filter to the screen pass, and a screen that cannot be
    // made leaves the filter with them (the picture is drawn without the screen, the filter included).
    if (im.screenLive && !im.screen_reserve()) im.screenLive = false;
    im.screenFrame = std::uint32_t(world.frame() & 0xFFFFu);
    if (!im.screenLive) im.screenActive = false;
    // Camera queries (world_to_screen, screen_to_world, screen_ray, camera_at) must not depend on drawing: a frame the runtime
    // does not draw (OnDemand, a test that steps without drawing) still refreshes the cameras here.
    im.lastCams = im.collect_cameras(world);
    im.refresh_logic_cameras(world);
    // entity.bounds() of a parallax layer follows the camera whether or not the frame is drawn (its real pose, not the blended one).
    update_parallax(world, im.logic_camera_xy());
    im.updated = true;
}

void Renderer::set_displacement_limits(std::uint64_t maxTriangles, std::uint64_t fallbackTriangles) {
    if (impl_ && impl_->assets) impl_->assets->set_displacement_limits(maxTriangles, fallbackTriangles);
}

bool Renderer::displacements_loading() const {
    return impl_ && impl_->assets && impl_->assets->displacements_loading();
}

std::size_t Renderer::displacement_entries() const {
    return impl_ && impl_->assets ? impl_->assets->displacement_entries() : 0;
}

std::uint64_t Renderer::displacement_bakes() const {
    return impl_ && impl_->assets ? impl_->assets->displacement_bakes() : 0;
}
void Renderer::set_displacement_upload_budget(std::size_t bytes) {
    if (impl_ && impl_->assets) impl_->assets->set_displacement_upload_budget(bytes);
}

void Renderer::wait_displacements() {
    if (impl_ && impl_->assets) impl_->assets->wait_displacements();
}

void Renderer::set_import_limits(const ImportLimits& limits) {
    if (impl_ && impl_->assets) impl_->assets->set_import_limits(limits);
}

void Renderer::set_texture_streaming(const render::TextureStreamingSettings& settings, double uploadBudgetMB) {
    if (!impl_ || !impl_->assets) return;
    const double mb = std::clamp(uploadBudgetMB, 0.0, 4096.0);  // false for NaN too
    impl_->assets->set_texture_streaming(settings, std::uint64_t(mb * 1024.0 * 1024.0));
    impl_->assets->set_streaming_budget_cap(impl_->quality.textureBudgetMB);
}

render::TextureStreamingStats Renderer::texture_streaming_stats() const {
    return impl_ && impl_->assets ? impl_->assets->streaming_stats() : render::TextureStreamingStats{};
}

bool Renderer::preload_virtual_area(std::string_view path, const std::array<float, 4>& uv, int level) {
    return !impl_ || !impl_->assets || impl_->assets->virtual_textures().preload_area(std::string(path), uv, level);
}

render::SoftwareRaysStats Renderer::software_rays_stats() const {
    return impl_ ? impl_->softRays.stats() : render::SoftwareRaysStats{};
}

void Renderer::set_software_rays_exact(bool exact) {
    if (impl_) impl_->softRays.set_exact(exact);
}

bool Renderer::software_rays_loading() const { return impl_ && impl_->softRays.loading(); }

void Renderer::finish_software_rays() {
    if (impl_) impl_->softRays.finish();
}

render::VirtualTextureStats Renderer::virtual_texture_stats() const {
    render::VirtualTextureStats out;
    if (impl_ && impl_->assets) {
        out = impl_->assets->virtual_stats();
        out.feedbackReads = impl_->vtFeedback.reads();
    }
    return out;
}

int Renderer::complete_texture_streaming() { return impl_->assets ? impl_->assets->complete_streaming() : 0; }

bool Renderer::shadow_pages_cut() const {
    return impl_ && impl_->vsm && impl_->vsm->cut && impl_->vsm->frame == impl_->vsmFrame;
}

void Renderer::set_streamed_cells(World& world, const WorldCellSet* cells, bool exact) {
    if (!impl_ || !impl_->assets) return;
    Impl& im = *impl_;
    // Cell by cell only where the pixels read the volumes: the per-object fallback reads whole sets.
    const bool pixels = cells && initialized() && feature_on(player_features(), Feature::Lighting3D) &&
                        feature_on(player_features(), Feature::Mesh3D) && !im.probes.gpu.pv_unusable() &&
                        !im.probes.pv.failed();
    im.assets->set_probe_streaming(pixels);
    im.probes.pv.set_cells(cells, exact);
    im.probes.pv.stream(world);
}

int Renderer::complete_probe_volumes() {
    if (!impl_ || !initialized()) return 0;
    int missing = impl_->probes.pv.complete();
    // A realtime volume being placed is waited for: the next picture has its bricks (their light is captured over frames).
    if (impl_->probes.pvLive.placing()) {
        impl_->probes.pvLive.finish();
        ++missing;
    }
    return missing;
}

bool Renderer::probe_volumes_ready(const World& world, bool drawn) const {
    // A realtime volume being placed shows nothing yet, and a picture of it would change.
    return !impl_ || (impl_->probes.pv.ready(world, drawn) && !(drawn && impl_->probes.pvLive.placing()));
}

int Renderer::complete_shadow_pages() {
    return impl_ && initialized() && impl_->vsm ? render::vsm_complete(*impl_->vsm, impl_->gpu) : 0;
}

void Renderer::set_scale_mode(ScaleMode mode) {
    if (!impl_) return;
    const bool expandChanged = (mode == ScaleMode::Expand) != (impl_->scaleMode == ScaleMode::Expand);
    impl_->scaleMode = mode;
    // With low-resolution rendering "expand" gives the picture the window's shape (render::low_res_size): its size is made again.
    if (expandChanged && impl_->lowActive && initialized() && impl_->targetW > 0 && impl_->targetH > 0) {
        const render::LowResSize s = impl_->low_size();
        if (std::max(1, s.w) != impl_->physW || std::max(1, s.h) != impl_->physH) {
            impl_->shadowTargetFailed = false;
            impl_->create_targets(impl_->targetW, impl_->targetH);
        }
    }
}

// The measuring of a run with no renderer is the same code (fa/render/text_measure.h, font_set.h): shaping and sizes come from the
// GPU-free FontSet, so a text is the same size drawn or not. Measuring does not rasterize glyphs into the atlas.
Vec2 Renderer::measure_text(std::string_view text, float fontSize, std::string_view font, float maxWidth,
                            RenderSpace space, TextStyle style) const {
    if (!initialized()) return {0, 0};
    return render::measure_plain_text(impl_->fonts->set(), text, fontSize, font, maxWidth, space, style,
                                      impl_->textScale, impl_->uiScale);
}

Vec2 Renderer::measure_text(const Text& text) const {
    if (!initialized()) return {0, 0};
    return render::measure_text_component(impl_->fonts->set(), text, textScale_, impl_->uiScale);
}

void Renderer::set_fallback_fonts(std::vector<std::string> fonts) {
    fallbackFonts_ = std::move(fonts);
    if (impl_ && impl_->fonts) impl_->fonts->set_fallback_fonts(fallbackFonts_);
}

void Renderer::set_ui_scale(float scale) {
    uiScale_ = std::isfinite(scale) ? std::clamp(scale, kMinUiScale, kMaxUiScale) : 1.0f;
    if (impl_) impl_->uiScale = uiScale_;
}

void Renderer::set_rich_text_style(RichTextStyle style) {
    richStyle_ = std::move(style);
    if (impl_ && impl_->fonts) impl_->fonts->set_rich_style(richStyle_);
}

void Renderer::set_text_scale(float scale) {
    textScale_ = std::isfinite(scale) ? std::clamp(scale, kMinTextScale, kMaxTextScale) : 1.0f;
    if (impl_) impl_->textScale = textScale_;
}

void Renderer::set_fx_clock(double seconds) {
    fxClock_ = std::isfinite(seconds) && seconds >= 0.0 ? std::min(seconds, 1.0e9) : -1.0;
    if (impl_) impl_->fxClock = fxClock_;
}

void Renderer::render_world(World& world, float dt) {
    if (!initialized()) return;
    impl_->watch_world(world);
    if (!impl_->inFrame) begin_frame();
    if (!impl_->updated) update(world);  // backward compatible: callers that only use render_world
    impl_->updated = false;
    impl_->render(world, dt);
}

// What every gather of a frame needs from the renderer: the sizes, the caches, the warning flags.
void Renderer::Impl::setup_frame(Frame& fr, World& world, float dt) {
    fr.targetW = targetW;
    fr.targetH = targetH;
    fr.dt = dt;
    fr.time = float(world.time());
    {
        const WeatherOutput& wo = weather_output(world);
        fr.weather[0] = wo.wetness;
        fr.weather[1] = wo.snowCover;
        fr.weather[2] = wo.lightningFlash;
        fr.weather[3] = wo.puddles;
        fr.weather2[0] = wo.kind == PrecipitationKind::Rain ? wo.precipitation : 0.0f;
        fr.weather2[1] = wo.kind == PrecipitationKind::Snow ? wo.precipitation : 0.0f;
        fr.weather2[2] = wo.wind.x;
        fr.weather2[3] = wo.wind.z;
        // The roof map, only while the look has something to show (the copy is 4 KB): the shader keeps it off under a roof. Not for a map of
        // another origin: for the frame after a rebase it still holds the cells of the old one, until the runtime moves it (begin()).
        fr.coverActive = false;
        if (wo.wetness > 0.0f || wo.snowCover > 0.0f || wo.puddles > 0.0f) {
            const PrecipitationCover& cover = weather_store(std::as_const(world)).precip.cover;
            if (cover.rebase_count() == world.rebase_count())
                fr.coverActive = cover.export_window(fr.cover, fr.coverOx, fr.coverOz);
        }
        // The origin the puddles and the ripples are placed by: whole metres modulo 1280 (mesh_common.glsl fa_weather_origin).
        {
            const auto metres = [](double v) {
                if (!std::isfinite(v)) return 0.0;
                double m = std::fmod(std::round(v), 1280.0);
                return m < 0.0 ? m + 1280.0 : m;
            };
            fr.weatherOrigin[0] = float(metres(world.origin().x));
            fr.weatherOrigin[1] = float(metres(world.origin().z));
        }
    }
    fr.clock = fxClock >= 0.0
                   ? fxClock
                   : world.time();  // Renderer::set_fx_clock: the editor's edit view moves SpriteFx on its own clock
    fr.stats = &stats;
    fr.assets = assets.get();
    fr.compute = compute;
    fr.fonts = fonts.get();
    fr.textScale = textScale;
    fr.uiScale = ui_scale_clamped(world.ui_scale());
    fr.renderScale = renderScale;
    fr.screenScale =
        hudAtOutput ? 1.0f
                    : renderScale;  // 1: the screen-space items go over the upscaled picture (render_world decided)
    fr.linear = gpu.linear();
    fr.warnedLights2d = &warnedLights2d;
    fr.warnedSpriteMesh = &warnedSpriteMesh;
    fr.warnedGradientStops = &warnedGradientStops;
    fr.shadowCache = &shadowCache;
    fr.tileAnims = &tileAnimCache;
    fr.ramps = &ramps;
    fr.viewFlipV = gpu.is_gl();
    fr.viewImage = [this](std::uint64_t key, int w, int h) { return view_image(key, w, h); };
    fr.mask = CameraMask::of(world, fr.cam.entity);  // fr.cam is set before this
    fr.editorHidden = editorHidden.empty() ? nullptr : &editorHidden;
}

// One frame: the cameras drawn in depth order (each into its viewport rectangle: its own culling, 2D lights, 3D lights, clear)
// and then, when the cameras do not fill the screen together with a single full-screen camera, the screen-space items
// (Sprite/Shape2D/Text/ParticleEmitter with space "screen", UI, debug text) once over the whole screen. A game with one
// camera and no viewport is one job that draws all of it in one pass, as before. Bloom and PostProcess.colorFilter act once over
// the finished frame, with the settings of the first camera.
void Renderer::Impl::render(World& world, float dt) {
    frameDt = std::isfinite(dt) && dt > 0.0f ? dt : 0.0f;
    sync_color_space(world);  // before anything is gathered or drawn: the scene's format and the colours depend on it
    // What this frame is drawn for: the window's output as update_output() last answered (the final pass's tonemap and
    // present() read it).
    frameOutput = render::select_output(output(), float_display());
    frameAboveWhite = false;
    auto t0 = std::chrono::steady_clock::now();
    if (Profiler::on() || gpuFrameWanted) {
        // Answers of earlier frames are read now (never waited for): the passes of this frame report them as their GPU time.
        poll_gpu_frames();
        constexpr std::size_t kKeepGpuFrames = 256;  // nobody called take_gpu_ms(): keep the newest
        if (!Profiler::on())
            gpuFrames.clear();  // only the dynamic resolution asked: nobody takes these
        else if (gpuFrames.size() > kKeepGpuFrames)
            gpuFrames.erase(gpuFrames.begin(), gpuFrames.end() - std::ptrdiff_t(kKeepGpuFrames));
        gpuTimer.begin();
    } else {
        // Nothing is measured now: what an earlier run of the profiler left would show as the GPU time of this frame's
        // passes, and in take_gpu_ms(), the next time it is switched on.
        gpuTimer.forget();
        gpuFrames.clear();
    }
    stats = RenderStats{};
    stillWork = {};
    stillDenoiserPasses = rtDenoiser.passes();
    stillCustomPasses = customPost.history_passes();
    const std::uint64_t dropsBefore = gpu.has_device() ? gpu.device().uniform_drops() : 0;
    lodFades.begin_frame(&world, cut_view_histories(world));
    materialsCounted.clear();
    anyFrameRendered = true;
    transient_targets().pool.begin_frame();  // the bloom levels of the frame graphs below come from this pool

    assets->set_mesh_store(&world.meshes());  // before any camera asks for a "mesh:N" id
    // M76-P4: the temporal upscaler jitters the camera by the number of phases the upscale ratio asks for (the cameras are built with it) and
    // resolves it into the output image; it works on a frame of ONE full-viewport camera (several cameras or a split screen are drawn with
    // the spatial upscaler: each would need a history of its rectangle). The frame is decided here, before the cameras are built: the
    // cameras are collected with the jitter the last frame's count says (none after a several-camera frame), and collected again when
    // this frame's count says otherwise (a change of camera count, not every frame).
    // Two eyes (set_stereo): decided first, since a head camera that cannot be drawn so makes the targets flat again.
    const bool twoEyes = stereoView && stereo_prepare(world);
    temporalPhases = 0;
    temporalFrame = false;
    upscaleTaa = TaaPlan{};
    upscaleImpl = render::UpscaleImpl::Stretch;
    mfxFrame = false;
    vendorFrameImpl = render::UpscaleImpl::Stretch;
    outStorage = false;
    int wantedPhases = 0;
    // Upscalers (M89): the whole block is about temporal, MetalFX and vendor frames; the spatial upscaler needs none of it.
    if (feature_on(player_features(), Feature::Upscalers) && upscale_active()) {
        render::UpscalerCaps oneCamera = upscaler_caps();
        oneCamera.multiCamera = false;
        const render::UpscalerMode oneCameraMode = render::effective_upscaler_mode(upscaler, oneCamera);
        // MetalFX: its temporal scaler takes the same jittered frame (and needs the TAA resolve ready, as the fallback of a frame it cannot
        // draw); a GPU with only its spatial scaler draws an unjittered frame (run_upscale).
        mfxFrame = oneCameraMode == render::UpscalerMode::MetalFx && oneCamera.metalfxTemporal && oneCamera.temporal;
        outStorage = oneCameraMode == render::UpscalerMode::MetalFx;
        // A vendor SDK (M78) takes the same jittered frame; effective_upscaler_mode only names it on a frame that can be jittered
        // (caps.temporal), so a provider that fails for a frame has the temporal upscaler to fall to. The output image is made with
        // storage usage when the provider writes it from a compute shader.
        if (const int vendor = render::vendor_upscaler_index(oneCameraMode); vendor >= 0) {
            vendorFrameImpl = render::vendor_impl(vendor);
            // An SDK that writes the output image from a compute shader (XeSS) needs it made with storage usage.
            if (render::vendor_provider(vendor).needs_output_storage()) outStorage = true;
        }
        if (oneCameraMode == render::UpscalerMode::Temporal || mfxFrame ||
            vendorFrameImpl != render::UpscaleImpl::Stretch)
            wantedPhases = render::upscale_jitter_phases(physW, physH, targetW, targetH);
        // A dynamic resolution (renderScale is not the base scale) moves the ratio by small steps: the sequence is
        // made longer in steps of 4 phases, so it changes every few steps and the jitter of the frames before it
        // stays valid for the history (the frame index goes on).
        if (wantedPhases > 0 && renderScale != renderBaseScale)
            wantedPhases = std::min((wantedPhases + 3) / 4 * 4, kJitterPhasesMax);
    }
    temporalPhases = temporalBlocked ? 0 : wantedPhases;
    lastCams = collect_cameras(world);
    const bool oneFullCamera = lastCams.size() == 1 && lastCams.front().fullViewport();
    // The history of the output size is made before the cameras are jittered: a budget or a GPU that refuses it decides this frame (no jitter,
    // the spatial upscaler), not the frame after a jittered picture that nothing resolves.
    if (feature_on(player_features(), Feature::Upscalers) && wantedPhases > 0 && oneFullCamera &&
        !taa.reserve_upscale(gpu.device(), targetW, targetH, postSerial)) {
        wantedPhases = 0;
        mfxFrame = false;
        vendorFrameImpl = render::UpscaleImpl::Stretch;
    }
    if (temporalPhases != (oneFullCamera ? wantedPhases : 0)) {
        temporalPhases = oneFullCamera ? wantedPhases : 0;
        lastCams = collect_cameras(world);
    }
    temporalBlocked = !oneFullCamera;
    if (temporalPhases > 0) {
        temporalFrame = true;
        upscaleImpl = vendorFrameImpl != render::UpscaleImpl::Stretch ? vendorFrameImpl
                      : mfxFrame                                      ? render::UpscaleImpl::MetalFx
                                                                      : render::UpscaleImpl::Temporal;
    }
    // Frame generation (M78, render_framegen.h): this frame's inputs and its place in the base frame rate. The engine clock of the latency seam
    // (a test's fake) is the one the rate is measured with; mode off is one branch.
    if (feature_on(player_features(), Feature::Upscalers)) {
        framegen.set_inputs(upscale_active(), temporalFrame);
        framegen.begin_frame(render::latency_clock().now_ms());
        sync_framegen_latency();  // a provider that started or stopped this frame changes which low-latency SDK has to run
    }
    refresh_logic_cameras(world);
    occlusionPrev = std::move(
        occlusionShown);  // the debug view of the occlusion draws the frame before's boxes (gather_meshes fills this one)
    occlusionShown = {};
    // Occlusion, areas and the depth pyramid are the Terrain feature: the slim player runs none of them.
    const bool bigWorld = feature_on(player_features(), Feature::Terrain);
    if (bigWorld) occlusion_overlay();
    if (bigWorld && !twoEyes) {  // a depth pyramid is one eye's
        hiz_begin_frame(world);  // the mode, and the pictures of a world that is gone
    } else {
        // Terrain turned off while running (a test switching the profile): hiz_submit no longer runs, so the cameras' pictures and
        // their copies in flight go as they do when the mode is switched off, and nothing reports a pyramid that is not made.
        hizOn = false;
        hizCams.clear();
    }
    portalGather.valid = false;  // the rooms and doors are gathered again by the first camera of this frame
    hizPrev = std::move(hizShown);
    hizShown = {};
    if (bigWorld) hiz_overlay();
    assets->set_drawing(true);
    set_target_self({});
    collect_targets(
        world);          // before any gather: the textures "target:<name>" exist when a Sprite or a mesh asks for them
    ++shadowCache.tick;  // one per drawn frame, not per camera: every camera of this frame keeps the rows it reads
    tileAnimCache.begin_frame();
    assets->begin_material_frame();  // the sets of values 2D items use with a material (Assets::sprite_material)
    assets->update_streaming();      // texture streaming: what the last frame asked for becomes resident
    assets->update_displacements(world);
    ramps.begin_frame();
    if (world.scene_path() != lights2dScene) {
        lights2dScene = world.scene_path();
        warnedLights2d = false;
        warnedCookies2d = false;
        warnedLightBuffers2d = false;
        sceneCapWarned = false;  // the picture-copy warnings (water2d.h) may show again in the new scene
        sceneCopyWarned = false;
        reset_warnings(shadowCache.contours);  // the 2D shadow warnings may show again in the new scene
        warnedSpriteMesh = false;
        warnedGradientStops = false;
        warnedCameras = false;
        warnedCustomPass.clear();
    }

    struct JobSpec {
        CameraInfo cam;
        bool world = true, screen = true;
    };
    std::vector<JobSpec> specs;
    const bool split = twoEyes || !(lastCams.size() == 1 && lastCams.front().fullViewport());
    if (twoEyes) {
        // The world once, from the head with the frustum that holds both eyes; the other cameras of the scene are not on
        // the eyes. Then the screen-space items.
        specs.push_back({stereoFrame->cull, true, false});
        specs.push_back({stereoFrame->head, false, true});
    } else if (!split) {
        specs.push_back({lastCams.front(), true, true});
    } else {
        for (const CameraInfo& c : lastCams) specs.push_back({c, true, false});
        specs.push_back({lastCams.front(), false, true});
    }

    // The upscale stage (M76-P3a) draws the screen-space items over the upscaled picture, at the output size, when no pass after them in the
    // old order (renderer_draw.cpp, build_graph) would have changed their pixels. The glyphs are rasterized for the size they are drawn at,
    // so this is decided before the gather (decide_hud_at_output). The bloom is the only effect that reaches items drawn in the game image
    // (bloomScreenSpace): the effects that put them over the bloom or over the final pass leave them alone, but the scene-colour effects
    // are not known here, so a glowing HUD stays in the game image whatever the camera's other effects are.
    hudAtOutput = decide_hud_at_output(world);
    // A stage that is off keeps no output image for long: the pictures of a game that has the player's render scale back at 1 (or a window
    // that grew to the render size) are freed here, once, after kOutputIdleFrames frames in a row without the stage. A dynamic resolution
    // or a spatial/temporal switch that oscillates around the boundary reuses them instead of making them again every few frames.
    // A frame without the stage draws its picture in the scene target: the kept images hold an older one, so final_target() must not
    // point at them even when this frame has no job that would clear the flags.
    if (!upscale_active()) outActive = outFilterActive = false;
    if (upscale_active() || !(outTarget.color.id || outFilterTarget.color.id || spatialTarget.color.id)) {
        outputIdleFrames = 0;
    } else if (++outputIdleFrames >= kOutputIdleFrames) {
        free_output_targets();
        outputIdleFrames = 0;
    }

    // The WorldCanvases (renderer_canvas.cpp): their images exist before the gathers and the scene of meshes. A world without
    // any costs this one check.
    std::vector<CanvasWork> canvasWork;
    if (world.any<WorldCanvas>() || !canvases.empty()) canvasWork = prepare_canvases(world);
    std::vector<Frame> canvasFrames;  // one per canvasWork, in order: its widgets, laid out in its pixels
    std::vector<Frame> frames(specs.size());
    std::vector<Frame> targetFrames;        // one per Camera.renderTarget, in targetCams order
    std::vector<std::set<int>> targetDeps;  // targetDeps[i]: the targets that the frame of target i shows
    // The CameraViews of the frame (collected by the UI gather of the frames): each one's camera drawn into its own image first.
    std::vector<std::pair<std::uint64_t, Frame>> viewFrames;
    // The glyph atlas can be cleared halfway through a gather (it is full): the texts gathered before that hold UVs of the
    // old atlas. Gather once more then, so no text of the frame is drawn from a cleared atlas (it fits after a clear).
    for (int attempt = 0; attempt < 2; ++attempt) {
        const unsigned atlasEpoch = fonts->atlas_epoch();
        auto setup = [&](Frame& fr) { setup_frame(fr, world, dt); };
        // The camera-independent part of the 2D gather is done by the first camera that draws an entity and copied by the others
        // (scene2d.h). It keeps pointers to the quad lists of the Frames it gathered, so those vectors must not reallocate.
        Scene2D scene2d;
        // One frame, no render target, no CameraView (the UI gather would add a destination after the first gather): nothing
        // is shared, so Scene2D keeps no per-entity tables.
        scene2d.set_single_destination(specs.size() == 1 && targetCams.empty() && !world.any<CameraView>());
        targetFrames.clear();
        targetFrames.reserve(targetCams.size());
        for (std::size_t i = 0; i < specs.size(); ++i) {
            frames[i] = Frame{};
            Frame& fr = frames[i];
            fr.cam = specs[i].cam;
            fr.wantWorld = specs[i].world;
            fr.wantScreen = specs[i].screen && screenItems && (!drawn_view() || drawn_view()->hud);
            setup(fr);
            if (twoEyes && fr.wantWorld) {  // the eyes' design size is their own pixels
                fr.targetW = stereoView->width;
                fr.targetH = stereoView->height;
                fr.screenScale = renderScale;
            }
            // Once per rendered frame: it writes what each animator's `frame` says into Sprite.region, the same for every camera.
            if (attempt == 0 && i == 0) apply_sprite_frames(world, fr);
            scene2d.gather(world, fr);
            if (fr.wantScreen) gather_ui(world, fr);
            scene2d.gather_particles(world, fr);
            gather_debug(*debug.impl(), fr);
            add_on_top_canvases(world, fr, canvasWork);
        }
        canvasFrames.clear();
        canvasFrames.reserve(canvasWork.size());
        for (const CanvasWork& cw : canvasWork) {
            Frame& fr = canvasFrames.emplace_back();
            fr.cam = lastCams.front();
            fr.wantWorld = false;
            // A panel stands in the world: a capture without the screen's items (linear, .exr) keeps what it shows.
            fr.wantScreen = true;
            setup(fr);
            fr.canvas = cw.entity;
            fr.targetW = cw.image->w;
            fr.targetH = cw.image->h;
            fr.screenScale = fr.renderScale = 1.0f;
            Scene2D items;  // its own: nothing under a canvas is shared with a camera's gather
            items.set_single_destination(true);
            items.gather(world, fr);
            gather_ui_canvas(world, fr);
            items.gather_particles(world, fr);
        }
        // One job per CameraView the UI met: a world gather of its camera at the size of its rectangle.
        // One job per render target: a world gather of its camera at the size of its texture. Its own texture is the checker meanwhile.
        for (const TargetCam& tc : targetCams) {
            // Scene2D keeps pointers into fr.world: the vector must not reallocate (reserved above).
            FA_ASSERT(targetFrames.size() < targetFrames.capacity(),
                      "targetFrames would reallocate under Scene2D's donors");
            Frame& fr = targetFrames.emplace_back();
            set_target_self(tc.name);
            const Vec2 size{float(tc.w), float(tc.h)};
            fr.cam = build_camera(world, tc.entity, &size, true);
            fr.wantWorld = true;
            fr.wantScreen = false;
            setup(fr);
            fr.targetW = tc.w;
            fr.targetH = tc.h;
            fr.renderScale = fr.screenScale = 1.0f;
            scene2d.gather(world, fr);
            if (fr.cam.studio) {
                fr.lights2d.clear();
                fr.ambient2d = Color{1, 1, 1, 1};
                fr.shadowData.clear();
                fr.shadowRows = 0;
                fr.shadowKey = 0;
            }
            scene2d.gather_particles(world, fr);
            add_on_top_canvases(world, fr, canvasWork);
            set_target_self({});
        }
        viewFrames.clear();
        std::size_t viewCount = 0;
        for (const Frame& main : frames) viewCount += main.views.size();
        for (const Frame& canvas : canvasFrames) viewCount += canvas.views.size();
        viewFrames.reserve(viewCount);
        std::vector<const std::vector<ViewRequest>*> requests;
        for (const Frame& main : frames) requests.push_back(&main.views);
        for (const Frame& canvas : canvasFrames) requests.push_back(&canvas.views);
        for (const std::vector<ViewRequest>* views : requests)
            for (const ViewRequest& rq : *views) {
                bool seen = false;
                for (const auto& v : viewFrames) seen = seen || v.first == rq.key;
                if (seen) continue;
                // Scene2D keeps pointers into fr.world: the vector must not reallocate (reserved above).
                FA_ASSERT(viewFrames.size() < viewFrames.capacity(),
                          "viewFrames would reallocate under Scene2D's donors");
                Frame& fr = viewFrames.emplace_back(rq.key, Frame{}).second;
                fr.cam = build_camera(world, rq.camera, &rq.size);
                fr.wantWorld = true;
                fr.wantScreen = false;
                setup(fr);
                fr.targetW = rq.pxW;
                fr.targetH = rq.pxH;
                fr.renderScale = fr.screenScale = rq.size.x > 0.0f ? float(rq.pxW) / rq.size.x : 1.0f;
                scene2d.gather(world, fr);
                if (fr.cam
                        .studio) {  // the scene's 2D lights do not reach a studio camera: lit sprites show at full brightness
                    fr.lights2d.clear();
                    fr.ambient2d = Color{1, 1, 1, 1};
                    fr.shadowData.clear();
                    fr.shadowRows = 0;
                    fr.shadowKey = 0;
                }
                scene2d.gather_particles(world, fr);
                add_on_top_canvases(world, fr, canvasWork);
            }
        if (fonts->atlas_epoch() == atlasEpoch) break;
    }
    // gather_2d shifted the Parallax layers for each camera it drew (from the blended pose); what the world keeps is the shift for
    // the first camera's REAL pose (the one Renderer::update and a run with no renderer use, so Parallax.offset and bounds() do not
    // depend on the interpolation alpha), whatever cameras or render targets the frame had.
    update_parallax(world, logic_camera_xy());
    // After every gather: the glyph atlas may be remade by a sync, which no job of this frame has recorded a draw with yet.
    fonts->sync();
    ramps.sync(gpu.device());
    stats.glyphAtlasSize = fonts->atlas_size();
    stats.glyphAtlasResets = int(fonts->atlas_epoch());
    // The screen-space job of a split frame is dropped when it has nothing to draw (a pass less).
    if (split && frames.back().screen.empty() && frames.back().debugScreen.empty()) {
        frames.pop_back();
        specs.pop_back();
    }

    // The 3D world of the frame, gathered once for every camera, render target and CameraView (render_scene.h): after the
    // targets exist (a mesh may show one) and the 2D gathers (nothing they do changes a MeshRenderer, so the scene's pointers
    // into the world stay good), before any job. The MeshRenderers that show a render target (texture, normalMap or a texture
    // parameter of the material) are listed from it: who shows what is known from the meshes in view of each camera, below.
    // The scene lists the targets of a mesh only when some camera renders into one.
    // Reflection probes and the realtime GI are the Lighting3D feature: the slim player never builds or captures them.
    const bool lighting3d = feature_on(player_features(), Feature::Lighting3D);
    if (lighting3d)
        probes_build_volumes(
            world);  // the boxes the meshes pick their reflection probes from (the probes captured in earlier frames)
    else
        probeVolumes.clear();
    // The ProbeVolumes, before the scene's meshes are gathered: where they light the pixels, no mesh reads them for itself.
    bool volumesOnGpu = false;
    if (lighting3d && feature_on(player_features(), Feature::Mesh3D)) {
        std::vector<PvEye>& cameras = probes.pvCameras;
        cameras.clear();
        for (const Frame& f : frames)
            if (f.wantWorld) cameras.push_back({f.cam.position, f.cam.forward});
        volumesOnGpu = pv_frame(world, cameras);
    }
    renderScene.set_volumes_on_gpu(volumesOnGpu);
    // Without Mesh3D no mesh is ever drawn, so the scene of meshes is not built: it would load the mesh and texture assets of
    // every MeshRenderer of the world for nothing (its list stays empty).
    if (feature_on(player_features(), Feature::Mesh3D)) {
        // M129.1b: render.gpuDriven, where the whole frame can take it (docs/design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md):
        // every camera draws the same records; rays are given them apart (rayRecords below).
        // What a single mesh needs keeps that mesh on the CPU (GpuScene::stays); these keep the whole scene there.
        const gpu::Features features = gpu.device().features();
        bool masked = false;
        for (const Frame& f : frames) masked = masked || (f.wantWorld && (!f.mask.empty() || f.cam.studio));
        for (const Frame& f : targetFrames) masked = masked || !f.mask.empty() || f.cam.studio;
        for (const auto& v : viewFrames) masked = masked || !v.second.mask.empty() || v.second.cam.studio;
        const char* off = nullptr;
        if (!features.compute || !features.drawIndirect)
            off = "no compute shaders or indirect draws";
        else if (stereoView)
            off = "stereo";
        else if (debugView != DebugView::None && !is_cluster_view(debugView) && !is_counting_view(debugView))
            off = "render debug view";
        else if (masked)
            off = "a camera with a tag mask or a studio camera";
        if (gpuDriven && !off && !gpuScene.prepare(gpu)) off = "the culling shader or a buffer could not be made";
        const bool gpuScene3d = gpuDriven && !off;
        if (!gpuScene3d && !gpuScene.empty()) {
            keep_histories(prevModels, gpuScene.hand_over(), postSerial);
            gpuScene.reset(gpu);
        }
        if (gpuDriven && off) stats.gpuOff = off;
        // A probe or GI capture draws the levels of detail the main camera sees (CPU: its picks; the records: its lens).
        gpuCaptureLens.reset();
        for (const Frame& f : frames)
            if (f.wantWorld && !gpuCaptureLens) gpuCaptureLens = f.cam;
        // Skinned and morphed meshes are records too, but where rays walk the scene: they need the posed triangles,
        // which the CPU path's draws say (rt_skin.h).
        if (gpuScene3d)
            gpuScene.set_skinning(!noPaletteSampling && !assets->accel_input() && !soft_traces(world) &&
                                      gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba32F).sample,
                                  std::clamp(quality.maxActiveMorphTargets, 1, kMorphMaxActive),
                                  std::max(1, std::min({paletteRowCap, render::kPrevPaletteMaxRows,
                                                        gpu.device().limits().maxImageSize2d})));
        renderScene.build(world, *assets, kNullEntity, !targetCams.empty(), &probeVolumes,
                          gpuScene3d ? &gpuScene : nullptr, &gpu, gpu.linear());
        // Rays reach the whole scene whoever draws it: they take the records at the levels the culling shader picks.
        if (gpuScene3d && (assets->accel_input() || soft_traces(world))) {
            render::GpuRayLens lens;
            if (gpuCaptureLens) {
                lens.position = gpuCaptureLens->position;
                lens.lodDistanceScale = qualityOn ? std::max(quality.lodDistanceScale, 1.0f) : 1.0f;
                lens.view = {gpuCaptureLens->perspective, gpuCaptureLens->fov, gpuCaptureLens->halfH};
            }
            rayRecords = &gpuScene.ray_records(gpuCaptureLens ? &lens : nullptr);
        }
        if (gpuScene3d) {
            // A mesh that changed path keeps its motion history: the records that went back first, then the new ones.
            keep_histories(prevModels, gpuScene.left(), postSerial);
            for (const Entity e : gpuScene.joined())
                if (const auto it = prevModels.find(e.bits());
                    it != prevModels.end() && it->second.frame == postSerial)  // drawn in the frame before
                    gpuScene.inherit(e, it->second.cur);
        }
        if (gpuScene3d)
            for (std::size_t why = 1; why < gpuScene.stayed().size(); ++why)
                if (const int n = gpuScene.stayed()[why])
                    stats.gpuStayed.emplace_back(render::gpu_stay_name(render::GpuStay(why)), n);
    }
    if (lighting3d) probes_note_picks();
    struct MeshRef {
        Entity e;
        const MeshAsset* mesh = nullptr;
        Mat4 model;
        std::vector<int> targets;
    };
    std::vector<MeshRef> meshRefs;
    if (!targetCams.empty()) {
        for (const SceneMesh& sm : renderScene.meshes()) {
            MeshRef ref{sm.entity, sm.mesh, sm.model, {}};
            for (const std::string& name : sm.targets) {
                auto it = targetByName.find(name);
                if (it != targetByName.end() &&
                    std::find(ref.targets.begin(), ref.targets.end(), it->second) == ref.targets.end())
                    ref.targets.push_back(it->second);
            }
            if (!ref.targets.empty()) meshRefs.push_back(std::move(ref));
        }
    }
    // The jobs of the frame are the passes of one frame graph (frame_graph.h), declared in the order they run: the render targets,
    // each after the targets it shows (the frame's own jobs and the CameraViews sample their textures), then the CameraViews, then
    // the cameras. The jobs that show an image of another job read it in the graph (JobPlan::shows).
    // Who shows what: the Sprites, Texts and UI quads of a frame and the meshes in its view whose texture is "target:<name>".
    std::vector<std::set<int>> mainShows(frames.size()), viewShows(viewFrames.size());
    if (!targetCams.empty()) {
        const bool z01 = gpu.depth_zero_to_one();
        const int n = int(targetFrames.size());
        targetDeps.assign(std::size_t(n), {});
        // `cull`: a Sprite or Text that is not in the camera's view draws nothing, so it does not count as shown (gather_2d keeps
        // every quad: the GPU clips them). The quads of the screen-space lists are not in the camera's space: all count.
        auto scan_quads = [&](const Frame& fr, const QuadList& list, bool cull, std::set<int>& into, bool& self) {
            for (const QuadItem& it : list.items) {
                bool relevant = false;
                for (const TextureAsset* t : {it.tex, it.normal})
                    relevant = relevant || (t && (t == &selfSentinel || targetByAsset.count(t)));
                if (!relevant) continue;
                if (cull) {
                    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
                    for (std::uint32_t v = it.firstVert; v < it.firstVert + it.quadCount * 4; ++v) {
                        const Vertex2D& q = list.raw[v];
                        lo = Vec3{std::min(lo.x, q.x), std::min(lo.y, q.y), std::min(lo.z, q.z)};
                        hi = Vec3{std::max(hi.x, q.x), std::max(hi.y, q.y), std::max(hi.z, q.z)};
                    }
                    if (!box_in_frustum(fr.cam.viewProj, z01, lo, hi, Mat4::identity())) continue;
                }
                for (const TextureAsset* t : {it.tex, it.normal}) {
                    if (!t) continue;
                    if (t == &selfSentinel)
                        self = true;
                    else if (auto f = targetByAsset.find(t); f != targetByAsset.end())
                        into.insert(f->second);
                }
            }
        };
        // The targets `fr` shows, in `into` (its own target, `own`, only sets `self`: it draws the checker).
        auto scan_frame = [&](const Frame& fr, int own, std::set<int>& into) {
            bool self = false;
            if (fr.wantWorld) {
                scan_quads(fr, fr.world, true, into, self);
                for (const MeshRef& ref : meshRefs) {
                    if (!fr.mask.draws(world, ref.e)) continue;  // a mesh this camera does not draw shows nothing to it
                    if (!box_in_frustum(fr.cam.viewProj, z01, ref.mesh->bmin, ref.mesh->bmax, ref.model)) continue;
                    for (int t : ref.targets) {
                        if (t == own)
                            self = true;
                        else
                            into.insert(t);
                    }
                }
            }
            if (fr.wantScreen) scan_quads(fr, fr.screen, false, into, self);
            return self;
        };
        for (int i = 0; i < n; ++i) {
            const TargetCam& tc = targetCams[std::size_t(i)];
            if (scan_frame(targetFrames[std::size_t(i)], i, targetDeps[std::size_t(i)]))
                warn_target_once(
                    "self:" + tc.name,
                    "Camera '" + world.id_of(tc.entity) + "' renders into target '" + tc.name +
                        "' and its own view shows \"target:" + tc.name +
                        "\" (a Sprite, a Panel or a MeshRenderer in front of it): a pass cannot read the image it is "
                        "drawing into, so "
                        "that surface is drawn as the missing-texture checker",
                    "Move the entity that shows the target out of this camera's view (the camera sees everything in "
                    "its frustum), "
                    "or give the picture to another camera: two targets can show each other, each one frame late.");
        }
        for (std::size_t i = 0; i < frames.size(); ++i) scan_frame(frames[i], -1, mainShows[i]);
        for (std::size_t i = 0; i < viewFrames.size(); ++i) scan_frame(viewFrames[i].second, -1, viewShows[i]);
    }
    // The order of the render targets: one node per target in a small frame graph, after the targets it shows, declared by depth
    // (Camera.depth, then creation order); compile() runs the declared-first node among those that are ready. A loop (A shows B,
    // B shows A) does not fail: the node declared first goes first and shows the other's picture of the previous frame (one
    // frame late), the same way every frame (CyclePolicy::Break).
    std::vector<int>& targetOrder = orderScratch.order;
    targetOrder.clear();
    if (!targetFrames.empty()) {
        const int n = int(targetFrames.size());
        std::vector<int>& byDepth = orderScratch.byDepth;
        byDepth.clear();
        for (int i = 0; i < n; ++i) byDepth.push_back(i);
        std::stable_sort(byDepth.begin(), byDepth.end(), [&](int a, int b) {
            return targetCams[std::size_t(a)].depth < targetCams[std::size_t(b)].depth;
        });
        // Kept between frames (clear() keeps the capacity of its vectors): the graph's vectors are not allocated again each frame,
        // though the pass names and the `after` lists still are.
        FrameGraph& jobs = orderScratch.graph;
        jobs.clear();
        jobs.set_cycle_policy(CyclePolicy::Break);
        std::vector<std::pair<std::string, int>>& byName = orderScratch.byName;
        byName.clear();
        for (int i : byDepth) {
            GraphPass p;
            p.name = "target:" + targetCams[std::size_t(i)].name;
            for (int d : targetDeps[std::size_t(i)]) p.after.push_back("target:" + targetCams[std::size_t(d)].name);
            p.sideEffect = true;  // never culled: it has no outputs
            byName.emplace_back(p.name, i);
            jobs.add_pass(std::move(p));
        }
        auto index_of = [&](const std::string& name) {
            for (const auto& [n2, i] : byName)
                if (n2 == name) return i;
            return byDepth.front();  // cannot happen: every name of the order was declared above
        };
        if (jobs.compile().ok()) {
            for (const std::string& name : jobs.order_names()) targetOrder.push_back(index_of(name));
            for (const CycleBreak& cb : jobs.cycle_breaks()) {
                auto quote = [&](const std::string& passName) {
                    return "'" + passName.substr(std::string("target:").size()) + "'";
                };
                // "'A'", "'A' and 'B'", "'A', 'B' and 'C'"
                auto join = [](const std::vector<std::string>& names) {
                    std::string out;
                    for (std::size_t k = 0; k < names.size(); ++k)
                        out += (k == 0 ? "" : k + 1 == names.size() ? " and " : ", ") + names[k];
                    return out;
                };
                std::vector<std::string> others, all;
                for (const std::string& w : cb.waitedFor) others.push_back(quote(w));
                const std::string first = quote(cb.pass);
                all.push_back(first);
                all.insert(all.end(), others.begin(), others.end());
                const std::string waited = join(others);
                if (targetWarned.insert("cycle:" + first + "<-" + waited).second)
                    FA_WARN(
                        "render",
                        "The render targets {} show each other, so {} is drawn first and shows the picture "
                        "{} had in the previous frame (one frame late). Hint: that is fine for a mirror of a mirror; "
                        "to avoid the lag, break the loop so a target only shows targets drawn before it",
                        join(all), first, waited);
            }
        } else {
            targetOrder = byDepth;  // cannot happen (unique names, every `after` is a target): draw by depth
        }
    }

    begin_frame_graph();
    auto keys_of = [&](const std::set<int>& targets) {
        std::vector<std::uint64_t> keys;
        for (int t : targets) keys.push_back(targetCams[std::size_t(t)].key);
        return keys;
    };
    for (int i : targetOrder) {
        const TargetCam& tc = targetCams[std::size_t(i)];
        auto it = viewTargets.find(tc.key);
        if (it == viewTargets.end() || !it->second->main.color.id) continue;
        JobPlan plan;
        plan.name = "target:" + tc.name;
        plan.shows = keys_of(targetDeps[std::size_t(i)]);
        set_target_self(tc.name);
        plan_view_job(world, targetFrames[std::size_t(i)], *it->second, tc.key, plan);
        set_target_self({});
        ++stats.renderTargets;
    }

    // The CameraViews next: the frame's own jobs sample their images.
    for (std::size_t i = 0; i < viewFrames.size(); ++i) {
        auto& [key, vf] = viewFrames[i];
        auto it = viewTargets.find(key);
        if (it == viewTargets.end() || !it->second->main.color.id) continue;
        JobPlan plan;
        plan.name = "view:" + std::to_string(i);
        plan.shows = keys_of(viewShows[i]);
        plan_view_job(world, vf, *it->second, key, plan);
    }
    stats.views = int(viewFrames.size());

    const CameraInfo post = specs.front().cam;
    // The canvases whose pictures changed, after the images they show and before the cameras that see them.
    stats.uiCanvases = int(canvasFrames.size());
    stats.uiCanvasRedraws = 0;
    for (std::size_t i = 0; i < canvasFrames.size(); ++i) {
        CanvasImage& ci = *canvasWork[i].image;
        bool always = false;
        const std::uint64_t hash = canvas_hash(canvasFrames[i], fonts->atlas_epoch(), always);
        if (ci.drawn && !always && hash == ci.hash) continue;
        ci.hash = hash;
        std::vector<std::uint64_t> shows;
        for (const ViewRequest& rq : canvasFrames[i].views) shows.push_back(rq.key);
        for (const TargetCam& tc : targetCams) shows.push_back(tc.key);
        plan_canvas(world, canvasFrames[i], ci, post, std::move(shows), int(i));
        ++stats.uiCanvasRedraws;
    }
    Frame eyeLeft, eyeRight;  // the gathered world, seen by each eye; they live until the graph has run
    if (twoEyes) {
        eyeLeft = frames[0];
        eyeLeft.cam = stereoFrame->eyes[0];
        eyeRight = std::move(frames[0]);
        eyeRight.cam = stereoFrame->eyes[1];
        std::vector<std::uint64_t> shows = keys_of(mainShows[0]);
        for (const ViewRequest& rq : eyeLeft.views) shows.push_back(rq.key);
        plan_stereo(world, eyeLeft, eyeRight, frames.size() > 1 ? &frames[1] : nullptr, shows);
    }
    for (std::size_t i = twoEyes ? frames.size() : 0; i < frames.size(); ++i) {
        JobPlan plan;
        plan.name = frames[i].wantWorld ? "camera:" + std::to_string(i) : "screen";
        plan.first = i == 0;
        plan.last = i + 1 == frames.size();
        plan.post = &post;
        plan.shows = keys_of(mainShows[i]);
        for (const ViewRequest& rq : frames[i].views) plan.shows.push_back(rq.key);
        plan_job(world, frames[i], plan);
    }
    if (lighting3d)
        probes_plan(
            world);  // after the cameras: a probe's faces do not take the sky's bake pass from the picture being drawn
    run_frame_graph();
    if (feature_on(player_features(), Feature::RayTracing)) rt_gi_pixel_finish();
    if (lighting3d) probes_finish();  // before release_unused_views(): the faces' images are read here
    update_editor_copy();
    graphFromCapture = false;
    passTimesPending = true;  // stats() and the frame graph report build them from the graph when asked for
    stats.sortKeyFallbacks = int(std::min<std::uint64_t>(renderScene.sort_key_fallbacks(), 0x7fffffffu));

    if (const GeoCacheMeshes* geo = assets->geo_caches_if_made()) {
        const GeoCacheStats g = geo->stats();
        stats.geometryCaches = int(g.instances);
        stats.geometryCacheVertices = int(std::min<std::uint64_t>(g.vertices, 0x7fffffffu));
        stats.geometryCacheBytes = g.gpuBytes + g.frameBytes;
    }
    reset_render_scene();  // it points into the world, which the game may change before the next frame
    lodFades.end_frame();
    release_unused_views();
    assets->set_drawing(false);
    debug.clear();
    gpuTimer.end();  // closes the query begun above even if the profiler was switched off meanwhile
    if (gpu.has_device()) {
        stats.uniformBytes = gpu.device().uniform_bytes();
        stats.uniformDrops = int(std::min<std::uint64_t>(gpu.device().uniform_drops() - dropsBefore, 0x7fffffffu));
        if (stats.uniformDrops > 0 && !uniformsWarned) {
            uniformsWarned = true;
            FA_ERROR("render",
                     "A frame needs more uniform memory than the GPU backend holds for one: {} blocks were refused and "
                     "their draws were left out. Hint: fewer draws a frame (cameras, shadow casters, material "
                     "overrides; render.gpuDriven draws static meshes with far fewer)",
                     stats.uniformDrops);
        }
    }
    auto t1 = std::chrono::steady_clock::now();
    stats.cpuMs = std::chrono::duration<double, std::milli>(t1 - t0).count();
}

void Renderer::set_window_vsync(bool on) {
    if (!initialized() || !impl_->windowManaged || impl_->windowDesc.vsync == on) return;
    Impl& im = *impl_;
    if (feature_on(player_features(), Feature::Upscalers))
        im.framegen.set_swapchain(render::FrameGenSwapchain{im.gpu.device().backend(), 0, 0, on});
    im.gpu.device().destroy_swapchain();
    im.windowDesc.vsync = on;
    im.windowRemakeFailed = false;  // present() makes the swapchain again
}

void Renderer::set_window_held(bool held) {
    if (initialized()) impl_->windowHeld = held;
}

void Renderer::set_native_window(const void* window) {
    if (!initialized() || !impl_->windowManaged) return;
    Impl& im = *impl_;
    if (!window) {
        // The window is going: its swapchain goes now, while the window still exists (the device waits for its images). The frame generation
        // provider is told first, so it lets go of what it holds of the swapchain (and generation is off) before the swapchain is destroyed.
        if (feature_on(player_features(), Feature::Upscalers))
            im.framegen.set_swapchain(render::FrameGenSwapchain{im.gpu.device().backend(), 0, 0, im.windowDesc.vsync});
        im.gpu.device().destroy_swapchain();
        im.windowDesc.nativeWindow = nullptr;
        FA_INFO("render", "Renderer: the window went; its swapchain is destroyed until the next one");
        return;
    }
    if (window != im.windowDesc.nativeWindow) {
        if (feature_on(player_features(), Feature::Upscalers))
            im.framegen.set_swapchain(render::FrameGenSwapchain{im.gpu.device().backend(), 0, 0, im.windowDesc.vsync});
        im.gpu.device().destroy_swapchain();  // none on a new window yet
    }
    im.windowDesc.nativeWindow = window;
    im.windowRemakeFailed = false;  // present() makes the swapchain on it
}

void Renderer::end_frame() {
    if (!initialized()) return;
    if (impl_->desc.headless) {
        impl_->gpu.commit_frame();
        impl_->gpu.note_commit();
    }
    impl_->inFrame = false;
    impl_->visibility.end_frame(impl_->gpu);
}

std::string Renderer::create_runtime_texture(const Image& img, std::string* error, bool keepCpuCopy) {
    if (!initialized() || !impl_->assets) {
        if (error) *error = "Renderer is not initialized";
        return {};
    }
    constexpr int kMaxSide = 4096;
    if (img.empty() || img.width > kMaxSide || img.height > kMaxSide ||
        img.rgba.size() != std::size_t(img.width) * std::size_t(img.height) * 4) {
        if (error) *error = "a run-time texture must be between 1 x 1 and 4096 x 4096 pixels";
        return {};
    }
    return impl_->assets->make_runtime_texture(img, keepCpuCopy);
}

bool Renderer::destroy_runtime_texture(const std::string& id) {
    return impl_ && impl_->assets && impl_->assets->destroy_runtime_texture(id);
}

// ---------------------------------------------------------------------------
// Background loading (renderer.h, "Background loading")
// ---------------------------------------------------------------------------
namespace {

bool is_background_texture_ext(const std::string& ext) {
    static const char* const kExt[] = {".png", ".jpg", ".jpeg", ".bmp", ".tga", ".gif", ".ktx2"};
    for (const char* e : kExt)
        if (ext == e) return true;
    return false;
}

IoResult background_failure(std::string message, std::string hint = {}) {
    IoResult r;
    r.error = std::move(message);
    r.hint = std::move(hint);
    return r;
}

// The file is made warm first (fs::warm): when its decode fails, the load on first use reads the same bytes from memory
// (and reports the same error) instead of the disk; the background loader drops it again once the asset is adopted.
Result<IoFile> background_read(const std::string& path) {
    if (auto w = fs::warm(path); !w) return w.error();
    auto view = fs::read_view(path);
    if (!view) return view.error();
    return IoFile{path, std::move(*view)};
}

}  // namespace

Renderer::BackgroundKind Renderer::background_kind(std::string_view path) {
    const std::string ext = to_lower(fs::extension(path));
    if (is_background_texture_ext(ext)) return BackgroundKind::Texture;
    if (ext == ".gltf" || ext == ".glb") return BackgroundKind::Model;
    if (ext == ".ttf" || ext == ".otf") return BackgroundKind::Font;
    return BackgroundKind::None;
}

bool Renderer::background_cached(std::string_view pathIn, BackgroundKind kind) const {
    if (!impl_ || !impl_->assets) return true;  // nothing to prepare for: no renderer
    const std::string path(pathIn);
    switch (kind) {
        case BackgroundKind::Texture: {
            const assets::PackedTexture packed = assets::packed_texture(path);
            return impl_->assets->has_texture(packed.atlas.empty() ? path : packed.atlas);
        }
        case BackgroundKind::DataTexture: {
            const assets::PackedTexture packed = assets::packed_texture(path);
            return impl_->assets->has_data_texture(packed.atlas.empty() ? path : packed.atlas);
        }
        case BackgroundKind::Model:
            // Without Mesh3D no mesh is ever drawn (load_mesh answers the placeholder): a preload has nothing to prepare, so it
            // does not decode the file, make a mesh nobody draws or keep the glTF decoder in the player.
            return !feature_on(player_features(), Feature::Mesh3D) || impl_->assets->has_mesh(path);
        case BackgroundKind::Font: return impl_->fonts->has_face(path);
        case BackgroundKind::None: return true;
    }
    return true;
}

Renderer::BackgroundWork Renderer::background_work(std::string_view pathIn, BackgroundKind kind) const {
    const std::string path(pathIn);
    BackgroundWork w;
    switch (kind) {
        case BackgroundKind::Texture:
        case BackgroundKind::DataTexture: {
            const bool data = kind == BackgroundKind::DataTexture;
            const gpu::PixelFormat format =
                impl_ ? render::ktx2_target_format(impl_->gpu.device()) : gpu::PixelFormat::Rgba8;
            // The colour space the texture will be made for (asked here, on the calling thread, not in the worker).
            const bool srgbMips =
                !data && impl_ && impl_->gpu.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
            const bool ktx2 = feature_on(player_features(), Feature::KTX2);  // read here, not on the IO thread
            // A virtual texture reads nothing ahead: its pages are read as the picture wants them.
            if (impl_ && assets::packed_texture(path).atlas.empty() && impl_->assets->virtual_textures().claims(path)) {
                w.read = [path]() -> Result<IoFile> { return IoFile{path, {}}; };
                w.decode = [path, data](IoFile&) {
                    auto p = std::make_shared<PreparedTexture>();
                    p->key = path;
                    p->data = data;
                    p->virtualTexture = true;
                    IoResult r;
                    r.ok = true;
                    r.value = std::move(p);
                    return r;
                };
                break;
            }
            w.read = [path, useKtx2 = ktx2]() -> Result<IoFile> {
                // As Assets::load_texture: an export packed it into an atlas (read the atlas), or made a KTX2 twin.
                const assets::PackedTexture packed = assets::packed_texture(path);
                const std::string key = packed.atlas.empty() ? path : packed.atlas;
                const std::string twin =
                    fs::extension(key) == kTextureTwinExtension ? key : key + kTextureTwinExtension;
                // Without KTX2 the player has no twin decoder: the key itself is read (a PNG with a twin is no failure).
                return background_read((useKtx2 ? fs::exists(twin) : usable_texture_twin(twin)) ? twin : key);
            };
            w.decode = [path, data, format, srgbMips, limits = impl_->assets->import_limits()](IoFile& f) {
                const assets::PackedTexture packed = assets::packed_texture(path);
                const std::string key = packed.atlas.empty() ? path : packed.atlas;
                auto p =
                    render::decode_texture_file(key, f.path, f.view.data(), f.view.size(), format, srgbMips, limits);
                if (!p) return background_failure(p.error().message, p.error().hint);
                p->data = data;
                IoResult r;
                r.ok = true;
                r.value = std::make_shared<PreparedTexture>(std::move(*p));
                return r;
            };
            break;
        }
        case BackgroundKind::Model:
            // background_cached says "nothing to do" without Mesh3D, so the loader never asks; a caller that does is told why.
            if (!feature_on(player_features(), Feature::Mesh3D)) {
                w.read = [path]() -> Result<IoFile> {
                    return feature_unavailable_error("Preloading the model '" + path + "'", Feature::Mesh3D,
                                                     "the model from the preload list");
                };
                break;
            }
            w.read = [path] { return background_read(path); };
            w.decode = [path, limits = impl_->assets->import_limits()](IoFile& f) {
                AssetLoadScope trace("mesh",
                                     path);  // the decode time (the read was the IO thread's); free without a trace
                trace.set_bytes(f.view.size());
                auto p = std::make_shared<PreparedMesh>();
                std::string error;
                if (!render::decode_gltf(path, f.view.data(), f.view.size(), *p, error, limits))
                    return background_failure("mesh " + error);
                IoResult r;
                r.ok = true;
                r.value = std::move(p);
                return r;
            };
            break;
        case BackgroundKind::Font:
            w.read = [path]() -> Result<IoFile> { return IoFile{path, {}}; };  // the face reads its file itself
            w.decode = [path](IoFile&) {
                auto face = std::make_shared<std::unique_ptr<render::FontFace>>(render::load_font_face(path));
                IoResult r;
                r.ok =
                    true;  // a face that failed is kept as one: a load on first use keeps it too (and reports it once)
                r.bytes = (*face)->size;
                r.value = std::move(face);
                return r;
            };
            break;
        case BackgroundKind::None: break;
    }
    return w;
}

void Renderer::request_full_texture(std::string_view path) {
    if (!impl_ || !impl_->assets) return;
    const assets::PackedTexture packed = assets::packed_texture(std::string(path));
    if (packed.atlas.empty()) impl_->assets->want_loaded_texture(std::string(path));
}

std::uint64_t Renderer::adopt_background(std::string_view pathIn, BackgroundKind kind, IoResult& result,
                                         bool fullTexture) {
    if (!impl_ || !impl_->assets || !result.ok || !result.value) return 0;
    const std::string path(pathIn);
    switch (kind) {
        case BackgroundKind::Texture:
        case BackgroundKind::DataTexture:
            return impl_->assets->adopt_texture(*std::static_pointer_cast<PreparedTexture>(result.value),
                                                std::move(result.files), fullTexture);
        case BackgroundKind::Model:
            return impl_->assets->adopt_mesh(path, *std::static_pointer_cast<PreparedMesh>(result.value),
                                             std::move(result.files));
        case BackgroundKind::Font: {  // the face moves into the cache (a FontFace is not copyable)
            auto holder = std::static_pointer_cast<std::unique_ptr<render::FontFace>>(result.value);
            impl_->fonts->adopt(std::move(*holder), std::move(result.files));
            return 0;
        }
        case BackgroundKind::None: break;
    }
    return 0;
}

}  // namespace fa
