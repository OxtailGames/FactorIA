#include "render_features.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#include <cstring>
#include <functional>
#include <string_view>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/scene/postprocess.h"

#include "metalfx.h"
#include "render_framegen.h"
#include "render_latency.h"

namespace fa::render {

namespace {

constexpr unsigned bit(FeatureBackend b) { return 1u << unsigned(b); }
constexpr unsigned kEveryGpu = bit(FeatureBackend::Gl) | bit(FeatureBackend::Gles3) | bit(FeatureBackend::WebGl2) |
                               bit(FeatureBackend::D3d11) | bit(FeatureBackend::Metal);

struct EffectRow {
    std::string_view name;  // the effect's name in kPostEffectOrder: a row out of order fails the static_assert below
    const char* needs;
    const char* doc;
};

// One row per effect, in the order of kPostEffectOrder (checked below).
constexpr EffectRow kEffectRows[kPostEffectCount] = {
    {"ssao", "half+depth",
     "Screen-space ambient occlusion (GTAO) from the depth buffer: creases and contacts of 3D models darken (needs the "
     "depth prepass; drawn before the bloom, per camera)."},
    {"ssgi", "half+depth",
     "Screen-space global illumination: one diffuse bounce of light taken from what the camera shows (depth, normals "
     "and colour), accumulated over frames (needs the depth prepass and the thin G-buffer; no compute, no ray "
     "tracing)."},
    {"ssr", "half+depth",
     "Screen-space reflections: opaque 3D surfaces reflect what the camera shows (ray march in the depth prepass; "
     "the reflectivity is a fresnel term, there is no roughness image)."},
    {"fog", "depth", "Distance and height fog drawn from the depth of the opaque 3D meshes (the sky is not fogged)."},
    {"sunShafts", "half+depth",
     "Sun shafts: the bright sky scattered toward the sun (perspective cameras, half resolution)."},
    {"underwater", "depth",
     "The view from under a Water: the picture seen through the water (fog of underwaterColor and "
     "underwaterFogDensity, "
     "the absorption of each colour with distance, the light thinning with depth, a slight wobble), drawn on its own "
     "whenever a perspective 3D camera is under a Water or the waterline crosses its screen. On by default, with or "
     "without a PostProcess: PostProcess.underwaterEnabled = false turns it off for that camera, underwaterDistortion "
     "tunes the wobble. Two fragment passes, none while no camera is in the water; asks for the depth prepass."},
    {"exposure", "", "Exposure, manual or automatic with an adaptation speed."},
    {"temporalAA", "",
     "Temporal antialiasing (M76): the camera is jittered by a sub-pixel amount and the frames are blended with the "
     "history, clipped to the neighbours and reprojected with the motion vectors (or the camera's own motion where "
     "there are none), then sharpened. Two fragment passes at the render resolution on every backend, after the sun "
     "shafts and before the depth of field; asks for the depth prepass. Where the GPU cannot render to half-float "
     "images the history is 8 bits per channel (no depth to reject uncovered surfaces, colours above 1 clipped in the "
     "history), with a note in the log. Not drawn for the cameras of a CameraView, a render target or a capture."},
    {"depthOfField", "half+depth", "Depth of field with near and far blur, bokeh and autofocus."},
    {"motionBlur", "depth",
     "Motion blur: per object from the velocity image, or the camera's own from the depth buffer."},
    {"radialBlur", "",
     "Radial blur from a point of the picture (final pass; camera.radialBlur starts a pulse of it, drawn the same "
     "way)."},
    {"lensDistortion", "",
     "Barrel and pincushion lens distortion (drawn in the final pass, after the bloom; outside the picture is black)."},
    {"chromaticAberration", "", "Chromatic aberration: colour fringes toward the edges (drawn in the final pass)."},
    {"bloom", "", "Bloom with a soft knee and a lens dirt texture."},
    {"tonemap", "", "Tonemap: none, neutral, ACES, AgX or Reinhard."},
    {"colorGrading", "",
     "Colour grading on the display picture: white balance, lift/gamma/gain, contrast, saturation, hue shift and a "
     ".cube LUT."},
    {"vignette", "", "Vignette: the edges of the picture darken toward a colour."},
    {"sharpen", "", "Sharpening: contrast-adaptive, on the finished picture."},
    {"outline", "depth",
     "Outline (final pass): depth and normal edges of the opaque meshes (3D, one full-screen camera; needs "
     "the depth prepass) or "
     "the border outside 2D sprites (sprite mode: draws the 2D world once more into a coverage image; one "
     "full-screen camera)."},
    {"pixelate", "", "Pixelation (final pass): the picture drawn in big square pixels, block size in design pixels."},
    {"posterize", "", "Posterization (final pass): the display colours reduced to a few levels per channel."},
    {"filmGrain", "", "Film grain: noise over the picture, from the frame number (the same on every run)."},
    {"palette", "",
     "Palette (final pass): the picture's colours replaced by the nearest of a small palette (a built-in one such as "
     "handheld4 or "
     "1bit, or a .pal, .gpl, .hex or .png file), with an ordered dither (bayer, clustered dot or blue noise). A table "
     "lookup "
     "in the fused pass: the 2D strip image works on every GPU, GLES3 and WebGL2 included."},
    {"colorFilter", "", "The accessibility colour filter, the last pass of the frame."},
};
constexpr bool effect_rows_in_order() {
    for (int i = 0; i < kPostEffectCount; ++i)
        if (kEffectRows[i].name != kPostEffectOrder[std::size_t(i)]) return false;
    return true;
}
static_assert(effect_rows_in_order(),
              "kEffectRows: one row per effect, in the order (and with the name) of kPostEffectOrder");

// The effects the renderer draws (postprocess.cpp, bloom.cpp, post.glsl, renderer_ssao/ssr/fog/dof/taa): every effect of kPostEffectOrder.
// An effect added to the order without a drawing pass is left out here and is listed as
// planned (effect_planned_in) until it is drawn.
constexpr bool effect_drawn(PostEffect e) {
    return e == PostEffect::Ssao || e == PostEffect::Ssgi || e == PostEffect::Exposure || e == PostEffect::Bloom ||
           e == PostEffect::Tonemap || e == PostEffect::ColorFilter || e == PostEffect::LensDistortion ||
           e == PostEffect::ChromaticAberration || e == PostEffect::ColorGrading || e == PostEffect::Vignette ||
           e == PostEffect::Sharpen || e == PostEffect::RadialBlur || e == PostEffect::Outline ||
           e == PostEffect::Pixelate || e == PostEffect::Posterize || e == PostEffect::FilmGrain ||
           e == PostEffect::Palette || e == PostEffect::DepthOfField || e == PostEffect::MotionBlur ||
           e == PostEffect::Ssr || e == PostEffect::Fog || e == PostEffect::SunShafts || e == PostEffect::TemporalAA ||
           e == PostEffect::Underwater;
}

// The milestone an effect that is not drawn yet is planned for.
constexpr const char* effect_planned_in(PostEffect) { return "M71"; }

}  // namespace

std::uint32_t post_drawn_mask() {
    std::uint32_t m = 0;
    for (int i = 0; i < kPostEffectCount; ++i)
        if (effect_drawn(PostEffect(i))) m |= 1u << i;
    return m;
}

namespace {

// 0 dlssFrameGen, 1 fsrFrameGen, 2 xessFrameGen: the frame-generation rows (slot = index + 1); -1 any other.
int framegen_row_index(std::string_view name) {
    return name == "dlssFrameGen" ? 0 : name == "fsrFrameGen" ? 1 : name == "xessFrameGen" ? 2 : -1;
}

std::vector<FeatureDef> build_table() {
    std::vector<FeatureDef> t;
    // The capabilities: facts about the GPU, answered from what it reports.
    t.push_back(
        {"floatTargets", FeatureKind::Capability, kEveryGpu, "half", nullptr,
         "Render targets of 16-bit float colour (RGBA16F) that blend and filter: the frame keeps colours above white. "
         "Without them the frame is RGBA8 and clips at white."});
    t.push_back(
        {"r11g11b10", FeatureKind::Capability, kEveryGpu, "r11g11b10", nullptr,
         "The packed float render target R11G11B10 (half the memory of RGBA16F, no alpha), for HDR frames on phones."});
    t.push_back(
        {"sampledDepth", FeatureKind::Capability, kEveryGpu, "depth", nullptr,
         "The scene's depth and normals as images that a later pass can sample (the depth and normal prepass, drawn "
         "only "
         "for a frame with an effect that reads them): what ambient occlusion, depth of field, fog, reflections and "
         "motion blur read."});
    t.push_back({"computeShaders", FeatureKind::Capability,
                 bit(FeatureBackend::Gl) | bit(FeatureBackend::D3d11) | bit(FeatureBackend::Metal), "compute", nullptr,
                 "Compute shaders and storage buffers (D3D11, Metal, OpenGL 4.3; never GLES3 or WebGL2)."});
    t.push_back(
        {"indirectDraws", FeatureKind::Capability,
         bit(FeatureBackend::Gl) | bit(FeatureBackend::D3d11) | bit(FeatureBackend::Metal), "", nullptr,
         "Draws whose arguments are in a buffer a compute shader can write (the GPU layer's draw_indexed_indirect and "
         "dispatch_indirect): Direct3D 11 and 12, Vulkan, Metal and OpenGL 4.3; never GLES3 or WebGL2."});
    t.push_back(
        {"gpuDriven", FeatureKind::Capability,
         bit(FeatureBackend::Gl) | bit(FeatureBackend::D3d11) | bit(FeatureBackend::Metal), "", nullptr,
         "factoria.json render.gpuDriven: the static opaque 3D meshes are culled and given their level of detail by a "
         "compute shader and drawn indirectly. Needs what indirectDraws needs; elsewhere the renderer draws as without "
         "it. What a mesh needs that the GPU path does not have keeps that mesh on the CPU (game.render_stats "
         "gpuDriven.cpu), and ray tracing, virtual shadow maps and the like keep the whole scene there "
         "(gpuDriven.off)."});
    t.push_back(
        {"meshClusters", FeatureKind::Capability,
         bit(FeatureBackend::Gl) | bit(FeatureBackend::D3d11) | bit(FeatureBackend::Metal), "", nullptr,
         "factoria.json render.meshClusters (with render.gpuDriven): a model with a cluster file is drawn as small "
         "clusters chosen by their error on screen, and the pages of its file stream within render.meshClusterBudget. "
         "Needs what gpuDriven needs; elsewhere the whole mesh is drawn."});
    t.push_back(
        {"clusterVisibility", FeatureKind::Capability,
         bit(FeatureBackend::Gl) | bit(FeatureBackend::D3d11) | bit(FeatureBackend::Metal), "", nullptr,
         "factoria.json render.clusterVisibility: the clusters of opaque meshes are drawn as ids first and each "
         "material is evaluated once a pixel. Needs what meshClusters needs, read in the fragment stage too. \"auto\" "
         "turns it on where it was measured to be faster (Metal on a Mac); \"on\" wherever it is supported."});
    t.push_back(
        {"float32Targets", FeatureKind::Capability, kEveryGpu, "float32", nullptr,
         "Render targets of 32-bit float (R32F and RGBA32F) that can be sampled: what the shadow atlas of the "
         "lighting of M73 is drawn into (one depth value per texel): without them there is no cascaded shadow."});
    // Ray tracing (M79, docs/RAY_TRACING.md): the answer is the device's (Features::rayQuery and accelerationStructure), not a column; the
    // columns say where it can ever run (Metal here, D3D12 and Vulkan by the keys feature_report adds).
    t.push_back(
        {"raytracing", FeatureKind::Capability, bit(FeatureBackend::Metal), "", nullptr,
         "Ray tracing with inline ray queries (render.rayTracing; docs/RAY_TRACING.md): the device builds acceleration "
         "structures (a BLAS per mesh, a TLAS of instances) and a compute shader traces rays against them. Direct3D 12 "
         "(DXR 1.1), Vulkan (VK_KHR_ray_query) and Metal on a GPU that has them; never OpenGL, GLES3, WebGL2 or D3D11. "
         "The row is false where it cannot run, with the reason in render.supports. Today Direct3D 12 builds them "
         "on a device with DXR tier 1.1 and shader model 6.5, Vulkan on one with VK_KHR_acceleration_structure "
         "and VK_KHR_ray_query, and Metal on a GPU and OS with ray tracing. With render.rayTracing on, the engine "
         "traces shadows, ambient occlusion, reflections, translucency and global illumination with them "
         "(docs/RAY_TRACING.md)."});
    t.push_back(
        {"raytracingPipeline", FeatureKind::Capability, bit(FeatureBackend::Metal), "", nullptr,
         "The GPU has ray tracing pipelines and shader binding tables (DXR 1.0 and VK_KHR_ray_tracing_pipeline). "
         "Reported only: the engine traces with inline ray queries in compute shaders and never uses them."});
    t.push_back(
        {"raytracingTextures", FeatureKind::Capability, bit(FeatureBackend::Metal), "", nullptr,
         "A ray tracing kernel can sample the textures of what a ray hits: the device traces rays and has a texture "
         "table (bindless descriptors on Direct3D 12 and Vulkan, argument buffers tier 2 on Metal). Without it a hit "
         "has the flat colour and the factors of its material."});
    // Two eyes in one pass (M124): the device's answer (Features::clipDistance), like ray tracing's rows.
    t.push_back(
        {"singlePassStereo", FeatureKind::Capability, bit(FeatureBackend::Metal) | bit(FeatureBackend::D3d11), "",
         nullptr,
         "A headset's two eyes drawn in one pass (instanced double-wide, docs/design/XR.md): Metal, Direct3D 11 and "
         "12, "
         "and Vulkan with shaderClipDistance. OpenGL, GLES3 and WebGL2 draw the eyes in two passes. Which one a frame "
         "used, and why, is in render stats and xr.info; factoria.json \"xr\": {\"stereo\"} chooses."});
    // Foveation (M124): the device's answer too (Features::shadingRateImage).
    t.push_back(
        {"xrFoveation", FeatureKind::Capability, 0u, "", nullptr,
         "A headset's eyes shaded more coarsely towards their edges (factoria.json \"xr\": {\"foveation\"}; "
         "docs/XR.md): "
         "variable rate shading with a rate image, on a Vulkan or Direct3D 12 GPU that has it. No other backend of the "
         "engine has a way. xr.info says whether it is on."});
    // The engine features built on them.
    t.push_back(
        {"linearColor", FeatureKind::Engine, kEveryGpu, "", nullptr,
         "Lighting and blending in linear light (SceneSettings.colorSpace linear). The frame is RGBA16F where the GPU "
         "has it, else R11G11B10 (no alpha), else 8 bits that hold linear light (SRGB8A8), else plain RGBA8 with "
         "banding in the darks, so every GPU can."});
    t.push_back(
        {"hdrOutput", FeatureKind::Engine, bit(FeatureBackend::D3d11) | bit(FeatureBackend::Metal), "", nullptr,
         "Showing the picture on a high dynamic range display (SceneSettings.hdrOutput auto): EDR on macOS and iOS, "
         "scRGB or HDR10 on Windows; the display and the OS must allow it. Values above paper white come from the "
         "tonemap of a PostProcess. render.output says what the window shows."});
    t.push_back(
        {"postMaterials", FeatureKind::Engine, kEveryGpu, "", nullptr,
         "Custom post-process passes: kind \"post\" materials drawn as full-screen passes of the stack, before the "
         "tonemap and between the display effects after it (PostProcess.customPasses, docs/shaders/SHADERS_POST.md). "
         "The feature needs nothing of the GPU (it is on wherever the engine draws); only a pass whose material reads "
         "the depth or the normals (fa_depth, fa_normal) needs the sampledDepth feature, and that pass alone is "
         "skipped without it."});
    t.push_back(
        {"lightmaps", FeatureKind::Engine, kEveryGpu, "", nullptr,
         "Baked lightmaps (M73.4a): the bake's light of a scene (SceneSettings.lightmaps, the lightmap.bake command) "
         "is read from "
         "the lightmap UV of each entity with MeshRenderer.receiveGI and replaces the ambient light on its diffuse "
         "surface; "
         "lights with mode baked are left out of those entities. The feature needs nothing of the GPU. A custom "
         "material "
         "gets the lightmap only when it declares \"uv1\" in vertexAttributes "
         "(docs/rendering/RENDERING_LIGHTMAPS.md)."});
    t.push_back(
        {"physicalSky", FeatureKind::Engine, kEveryGpu, "half", nullptr,
         "A physically based sky (SceneSettings.skyModel \"physical\"): a sun with a disc, an atmosphere (Rayleigh, "
         "Mie, ozone) and procedural clouds, drawn as the background and baked into the image-based lighting, so "
         "the reflections and the ambient light follow the sun. It needs RGBA16F render targets that filter (its "
         "look-up tables); without them the gradient sky is drawn."});
    t.push_back(
        {"environmentMap", FeatureKind::Engine, kEveryGpu, "half", nullptr,
         "An HDR environment image (SceneSettings.environmentMap, an equirectangular .hdr or .exr file) as the "
         "background and "
         "the "
         "image-based lighting of the scene, with intensity and rotation (docs/rendering/RENDERING_LIGHTING.md, "
         "\"The environment map\"). It needs RGBA16F render targets that filter (the environment bake) and RGBA16F "
         "textures that filter; without them the sky material, the physical sky or the gradient is used."});
    // The material layers of M73.6: drawn by the standard mesh shading on every backend (docs/rendering/RENDERING_LIGHTING.md).
    t.push_back({"clearCoat", FeatureKind::Engine, kEveryGpu, "", nullptr,
                 "The clear coat layer of a material: car paint, lacquer (MeshRenderer.clearcoat, glTF "
                 "KHR_materials_clearcoat): a second specular lobe over the surface that also dims what is under it."});
    t.push_back({"sheen", FeatureKind::Engine, kEveryGpu, "", nullptr,
                 "The sheen layer of a material: cloth and velvet (MeshRenderer.sheenColor, glTF "
                 "KHR_materials_sheen): a soft lobe at grazing angles on a Charlie distribution."});
    t.push_back({"anisotropy", FeatureKind::Engine, kEveryGpu, "", nullptr,
                 "Anisotropic highlights: brushed metal, hair (MeshRenderer.anisotropy, glTF "
                 "KHR_materials_anisotropy), stretched along the mesh's tangent."});
    t.push_back({"hair", FeatureKind::Engine, kEveryGpu, "", nullptr,
                 "The hair shading model of the standard material (MeshRenderer.hair, glTF extras.factoriaHair): two "
                 "shifted highlights along the strands, a tinted second one and a wrap of the diffuse light "
                 "(docs/rendering/RENDERING_LIGHTING.md, \"Hair\")."});
    t.push_back(
        {"transmission", FeatureKind::Engine, kEveryGpu, "", nullptr,
         "Transmission and volume: glass and liquids that refract what is behind them "
         "(MeshRenderer.transmission, thickness, "
         "attenuationColor, attenuationDistance, glTF KHR_materials_transmission and KHR_materials_volume). A "
         "frame with a "
         "visible transmissive mesh copies the opaque picture (with a chain of blurred halves for rough glass) "
         "and the mesh "
         "looks through it; a frame with none copies nothing, except that a 3D Water that bends or tints what is under "
         "it (or mirrors it) asks for the copy of level 0 alone. When the copy cannot be made (its shader or an "
         "image fails), "
         "the mesh is a plain blend that darkens and tints what is behind it, with no refraction "
         "(docs/rendering/RENDERING_TRANSMISSION.md)."});
    // The lighting of M73 (docs/rendering/RENDERING_LIGHTING.md): every row of the table below answers false with "planned (M73)" until
    // its package lands, then moves up to a row of its own. `needs` is what its pass asks of the GPU once built.
    t.push_back(
        {"clusteredLights", FeatureKind::Engine, kEveryGpu, "", nullptr,
         "Clustered forward lighting: up to 1024 lights in view at once (32 of them directional), each fragment "
         "reading only the lights of its cluster (docs/rendering/RENDERING_LIGHTING.md, \"Many lights\")."});
    // The light atlas of M73.1b (docs/design/ARCHITECTURE_RENDERING_LIGHTING.md, "The light atlas"): one RGBA16F image that filters holds the
    // LTC tables, the cookies and the IES profiles. Without such images the lights are drawn as point and spot lights, without them.
    t.push_back({"areaLights", FeatureKind::Engine, kEveryGpu, "half", nullptr,
                 "Rectangle, disc and tube area lights (Light.type area) with soft highlights, shaded with linearly "
                 "transformed cosines; a rectangle and a disc emit from their front, a tube from all around. Without "
                 "RGBA16F images that filter, an area light is drawn as a point light of the same energy."});
    t.push_back({"lightCookies", FeatureKind::Engine, kEveryGpu, "half", nullptr,
                 "Light cookies (Light.cookie): a texture projected by a spot light (perspective), along a "
                 "directional light (orthographic, tiled over Light.size metres) or all around a point light (an "
                 "equirectangular panorama, baked into a cube of six faces). An area light ignores its cookie."});
    t.push_back(
        {"lightFunctions", FeatureKind::Engine, kEveryGpu, "half", nullptr,
         "Light functions (Light.function): a material of kind \"light\" (a node graph or a .shader) draws the "
         "picture a point, spot or directional light projects, again each frame when it reads the time "
         "(caustics, a projector, passing clouds, a flickering lamp). It takes the place of the cookie. Without "
         "RGBA16F render targets that filter, the light shines without it "
         "(docs/rendering/RENDERING_LIGHT_FUNCTIONS.md)."});
    t.push_back({"iesProfiles", FeatureKind::Engine, kEveryGpu, "half", nullptr,
                 "IES profiles (Light.ies, an .ies file of the project): the measured light distribution of a real "
                 "lamp on a point or spot light, normalised to its peak so Light.intensity stays the brightness."});
    t.push_back(
        {"lightProbes", FeatureKind::Engine, kEveryGpu, "", nullptr,
         "Light probes (M73.4d): the LightProbeGroup components baked by lightmap.bake hold spherical-harmonics "
         "lighting that a mesh without a lightmap (a moving object, lightmapScale 0, a skinned mesh) receives "
         "in place of the sky's ambient, interpolated on the CPU at the centre of its bounds (or at "
         "MeshRenderer.probeAnchor); lights with mode baked light those meshes only through the probes. The "
         "feature needs nothing of the GPU (docs/rendering/RENDERING_LIGHT_PROBES.md)."});
    struct Planned {
        const char* name;
        const char* needs;
        const char* doc;
        const char* planned = "M73";  // nullptr once the package that draws it has landed
    };
    static const Planned kLighting[] = {
        {"cascadedShadows", "float32",
         "Cascaded shadow maps for the directional light (1 to 4 cascades fitted to the camera, stable, blended at the "
         "seams, with PCF or PCSS soft edges), drawn into one shadow atlas of 32-bit float (M73.2a).",
         nullptr},
        {"pointShadows", "float32",
         "Shadows of point lights: six face tiles in the shadow atlas, ranked by importance with a budget per frame, "
         "PCF, PCSS or hard, faded out by distance (M73.2b).",
         nullptr},
        {"spotShadows", "float32",
         "Shadows of spot lights: one perspective tile in the shadow atlas, with the same budget and filters "
         "(M73.2b).",
         nullptr},
        {"softwareRays", "compute+depth+half",
         "Software rays (SceneSettings.softwareRays, M126.3): distance fields of the scene traced in compute shaders "
         "for bounced diffuse light without ray tracing hardware. Needs compute shaders and RGBA16F images that "
         "they write (computeShaders: D3D11, D3D12, Vulkan, Metal, OpenGL 4.3).",
         nullptr},
        {"giGather", "compute+depth+half",
         "The screen-probe gather of SceneSettings.globalIllumination \"gather\" (M126.4): probes on the screen that "
         "trace the screen, then the distance fields of softwareRays, then the sky. Needs compute shaders (D3D11, "
         "D3D12, Vulkan, Metal, OpenGL 4.3). Without them, or under the low graphics preset, \"gather\" draws as "
         "\"screen\" (the ssgi row), and without that as \"probes\".",
         nullptr},
        {"virtualShadows", "float32+compute",
         "Virtual shadow maps (SceneSettings.shadowMethod \"virtual\", M127): the maps of the sun and of the point, "
         "spot and area lights in pages of 128 texels; only the pages the screen's depth asks for exist, and they "
         "are kept until something in them changes. Needs compute shaders (computeShaders: D3D11, D3D12, Vulkan, "
         "Metal, "
         "OpenGL 4.3) and read back; GLES3 and WebGL2 draw the cascades and the atlas.",
         nullptr},
        {"virtualTextures", "compute",
         "Virtual textures (M128, import option \"virtual\"): a picture cut in pages of 128 texels of which only those "
         "the view shows are in memory, with a fixed atlas. Needs compute shaders (computeShaders: D3D11, D3D12, "
         "Vulkan, Metal, OpenGL 4.3) and read back. GLES3 and WebGL2 draw the whole copy of the texture, at most 4096 "
         "texels a side, whose levels texture streaming (factoria.json render.textureStreaming) takes in and out.",
         nullptr},
        {"translucentShadows", "half+float32+depth",
         "Coloured shadows from shadow maps (M127.2): glass, and blended meshes with MeshRenderer.translucentShadow, "
         "throw the shadow of the sun and of 3 local lights in their own colour, without ray tracing. Where it is "
         "missing they cast a solid shadow (docs/rendering/RENDERING_TINTED_SHADOWS.md).",
         nullptr},
        {"contactShadows", "depth",
         "Contact shadows: a short screen-space ray toward the light, marched against the depth prepass, adds fine "
         "shadows "
         "where objects touch (Light.contactShadowLength, SceneSettings.contactShadows; M73.2c).",
         nullptr},
        {"reflectionProbes", "",
         "Reflection probes: local environment captures, baked or realtime, that the lit meshes reflect (M73.3, "
         "M73-P3c): every ReflectionProbe holds an octahedral map with a roughness chain and spherical-harmonics "
         "diffuse in the probe atlas, a mesh inside its box reflects it (box projection, blended with the next "
         "probe and the sky), a mesh outside every box reflects the sky. Every GPU draws it: the atlas is RGBA16F, "
         "or RGBA8 (coarser, no values above 4) where the GPU cannot render to half floats; render.probes says "
         "which.",
         nullptr},
        {"volumetricFog", "half+depth",
         "Volumetric fog and light shafts: a medium the sun and the point and spot lights (Light.volumetric) shine "
         "through, raymarched at half or quarter resolution and joined to the picture with a depth-aware upsample "
         "(SceneSettings.volumetricFog; M73.5).",
         nullptr},
        {"decals", "",
         "Projected decals: a Decal box paints albedo, tint and normal relief on the meshes it touches, found through "
         "the light "
         "clusters and applied in the mesh shader (M73.5b).",
         nullptr},
        {"subsurface", "half+depth",
         "Screen-space subsurface scattering for skin and wax: the diffuse light of a mesh with "
         "MeshRenderer.subsurface "
         "is blurred across the surface with a depth-aware separable profile (radius in metres, per colour channel), "
         "never the specular light (M73.5).",
         nullptr},
        {"realtimeGI", "half",
         "Realtime global illumination from a probe grid updated over a few frames, no ray tracing: a RealtimeGI "
         "component is captured into the probe atlas a few probes a frame and the lit meshes inside its box are "
         "shaded with it (the light of the eight probes around each pixel, with a visibility test so light does not "
         "leak through walls), bouncing between captures; it fills the diffuse light where no lightmap and no baked "
         "light probe reaches. It needs RGBA16F render targets that blend; render.gi_grid says which grids the "
         "meshes read (docs/rendering/RENDERING_LIGHT_PROBES.md, \"Realtime global illumination\").",
         nullptr},
        // The 2D lighting and effects of M74: planned "M74" until each package draws its row.
        {"2dSoftShadows", "",
         "Soft 2D shadows: the shadows of Light2D with castShadows get a penumbra that widens with the distance from "
         "the occluder, set by Light2D.size (0 = hard edges), and every shadow-casting light in view (up to the 256 a "
         "frame shades) gets a row of the shadow atlas, an RGBA8 image that every backend has "
         "(docs/rendering/RENDERING_2D_SHADOWS.md; M74.1).",
         nullptr},
        {"2dShadowCasters", "",
         "ShadowCaster2D: sprites (the contour of their alpha), polygons and boxes block the light of Light2D with "
         "castShadows like the solid tiles of a Tilemap with occludesLight, with self-shadowing on or off and "
         "light layers; the CPU makes the rows, so every backend draws it (docs/rendering/RENDERING_2D_SHADOWS.md; "
         "M74.1).",
         nullptr},
        {"2dEmission", "",
         "Emission of 2D visuals: Sprite.emissive, emissiveMap and Tilemap.emissive glow after the lighting and feed "
         "the HDR bloom, on lit and unlit visuals alike. Every backend; the bloom needs RGBA16F targets as usual.",
         nullptr},
        {"2dLightLayers", "",
         "Light layers of 2D lighting: a Light2D lights only the Sprite, Shape2D and Tilemap whose lightLayers share a "
         "bit with its own, in the light buffer and in the per-pixel path (one light buffer per distinct set of lights "
         "in "
         "view, at most 4). Every backend.",
         nullptr},
        {"2dLightCookies", "",
         "Light2D.cookie: a texture the light shines through, turned by cookieRotationDeg and sized by cookieScale; "
         "several lights have one at once, up to 16 distinct textures per frame. Every backend.",
         nullptr},
        {"2dRimLight", "",
         "Sprite rim light (rimColor, rimIntensity, rimWidth): a bright edge on the side of a lit sprite that faces a "
         "light. Every backend.",
         nullptr},
        {"2dGeneratedNormals", "",
         "Normal maps generated for lit sprites: Sprite.normalFrom sprite (from the sprite's alpha and luminance) or "
         "height (from Sprite.heightMap), with normalStrength, made once when the sprite loads. Every backend.",
         nullptr},
        {"2dGlobalIllumination", "half",
         "2D global illumination by radiance cascades (GlobalIllumination2D): light bounces off coloured surfaces and "
         "emissive visuals light the scene (M74). It needs RGBA16F render targets that blend and filter: GL, GLES3 "
         "and WebGL2 without them draw the scene without it and log a message that says how to turn it off. The "
         "quality "
         "high needs more cascade passes than a phone or a browser budgets (4), and the field's memory has a smaller "
         "budget there too (96 MiB): the defaults (range 512, resolutionScale 0.5) need about 103 MiB on a view of "
         "1920 x 1080 pixels, so a landscape phone with them draws the scene without it, with a warning in the log. "
         "On a phone or a browser set range 128 (or resolutionScale 0.25) and use quality medium or low.",
         nullptr},
        {"2dWater", "",
         "Water2D and DistortionZone2D: a reflective, refractive water area with waves and a rectangle that distorts "
         "what is behind it, drawn from the picture drawn so far in the camera (a copy of it, made only when one of "
         "them is in view). Every backend.",
         nullptr},
        {"spriteSceneColor", "",
         "fa_scene_color(uv) in a sprite material: the colour of the picture drawn so far in the camera (the "
         "renderer copies the camera's rectangle before the first such draw and again only where needed, at most 8 "
         "times per camera). Every backend.",
         nullptr},
        // The big worlds of M75 (docs/BIG_WORLDS.md): planned "M75" until each package draws its row.
        {"lodCrossFade", "",
         "Level of detail by distance or screen size (MeshRenderer.lods with lodMode, LodGroup) and the dithered "
         "cross-fade between two levels (MeshRenderer.lodCrossFade, LodGroup.crossFade): both levels are drawn for "
         "the fade's duration, each on the pixels the other leaves (a screen-space dither, no texture), so a change "
         "of level does not pop. Every backend (M75.1); a mesh with a full-shader material switches at once.",
         nullptr},
        {"hlod", "",
         "The HLOD proxy of a LodGroup (LodGroup.hlodProxy, hlodThreshold; world.bake_hlod makes the mesh): past the "
         "threshold the group draws that one mesh instead of every child under it, with the same dithered cross-fade "
         "as a level switch, and the proxy casts the shadow. The proxy of a streamed cell that is not loaded is not "
         "drawn (a later package). Every backend (M75 P1d).",
         nullptr},
        {"impostors", "",
         "Impostors: a mesh far away (MeshRenderer.impostor beyond impostorDistance) is drawn as one camera-facing "
         "card that shows a baked atlas of the model (model.bake_impostor), blending the nearest three of its views "
         "and lit with the atlas's normals, with the dithered cross-fade of the last level. Every backend (M75-P1c); "
         "a mesh that casts shadows casts a shadow shaped like the card (turned to the camera), not like the model. "
         "Foliage.impostorDistance draws the instances of a Foliage as cards the same way (the atlas next to each "
         "model). An atlas baked from a clip (model.bake_impostor clip, frames) is animated: the card shows the frame "
         "of its Animator's clip time, else of the engine clock, blending the two nearest frames (M115.2).",
         nullptr},
        {"occlusionCpu", "",
         "Occlusion culling on the CPU: the Occluder entities are rasterised into a small depth buffer "
         "(256 cells across) and the meshes it proves hidden are not drawn in the camera's pictures (they still cast "
         "shadows). Needs no GPU feature, so every backend draws it (M75.2).",
         nullptr},
        {"occlusionPortals", "",
         "Area and portal culling: the OcclusionArea entities are rooms and the open OcclusionPortal entities the "
         "doors "
         "between them; the meshes of a room that no chain of open portals in view leads to are not drawn in the "
         "camera's pictures (they still cast shadows). Needs no GPU feature, so every backend draws it (M75.2).",
         nullptr},
        {"occlusionGpu", "compute",
         "Occlusion culling on the GPU (SceneSettings.occlusionMode \"gpu\" or \"auto\"): the camera's depth and "
         "normal prepass is "
         "reduced by a compute pass to a 256-cell-wide grid of nearest and farthest depths, read back without waiting "
         "(one frame "
         "late), and the boxes of the meshes are tested against its mip chain; a mesh behind a fully covered area is "
         "left out of the "
         "main pass (shadows still use it). Needs compute shaders (computeShaders: D3D11, Metal, OpenGL 4.3; never "
         "GLES3 or "
         "WebGL2, where occlusionMode \"auto\" uses the CPU Occluders). Perspective cameras only (M75).",
         nullptr},
        {"terrain", "",
         "Terrain: a heightmap drawn as a quadtree of tiles that coarsen with distance (the Terrain component, M75): "
         "one 33 x 33 patch instanced per tile, the heights read in the vertex shader, morphed between levels, lit and "
         "shadowed like a mesh, with up to 8 layers (albedo and normal texture arrays, roughness, metallic) blended by "
         "two RGBA splat maps, holes cut in the geometry, and an optional height collider. Every backend whose "
         "textures reach the sizes the report's `limits` give: maxTextureSize (the heightmap's side), and "
         "maxArrayLayers and maxArrayTextureSize for the layer textures (up to 8 layers) and the splat maps (up to 2 "
         "layers), and maxTextureSize again for the holes (one texture a cell); a terrain beyond them is not drawn "
         "(the "
         "heightmap, the holes) or is drawn with neutral grey layers (the layers, the splat maps), and the log says "
         "which.",
         nullptr},
        {"groundTexture", "",
         "Ground texture (M128.3, Terrain.groundTexture): the terrain's layers, the roads and the ground decals "
         "composed "
         "once into pages that the terrain reads with one lookup, and MeshRenderer.groundBlend. The pages are drawn "
         "(no "
         "compute) and chosen on the CPU, so every backend with textures of at least 1088 pixels a side has it; "
         "elsewhere the terrain blends its layers per pixel and the log says so "
         "(docs/rendering/RENDERING_GROUND.md).",
         nullptr},
        {"foliage", "",
         "Foliage: thousands of instances of a mesh drawn with instancing from a data file, with wind, LODs and a "
         "fade-out distance (the Foliage component, M75.6). Every backend.",
         nullptr},
        {"water3d", "",
         "The 3D water surface (the Water component; M109, "
         "docs/rendering/RENDERING_3D_WATER.md): a grid, a ribbon along a Spline or a model, displaced in the vertex "
         "shader by the Gerstner waves of the CPU model, shaded with the colour from the view angle, the sky and "
         "probe reflection, the sun glint and foam, blended in the transparent phase of the mesh pass, and lit, "
         "fogged and shadowed like a mesh. The shape ocean is a level of detail of squares from under the camera to "
         "its far plane, with the short waves fading by distance, whitecaps and a horizon that melts into the sky. "
         "With the scene depth and the copy of the opaque picture every shape also shades what is under the surface: "
         "the depth colour and absorption, refraction, shore foam and caustics, and (where the quality's ssr is on) "
         "the scene's meshes in the mirror, a screen-space walk in its own shader (with "
         "render.rayTracing.reflections on a device that traces rays, a mirror ray per pixel finds what is off the "
         "picture or hidden too); the quality's waterDepth turns "
         "that off (the plain blended look), and waterDetail sets the grid density. Every backend (plain vertex and "
         "fragment shader maths: no compute). The view from under the surface is not drawn yet.",
         nullptr},
        {"billboards", "",
         "Sprites in a 3D scene (Billboard on the entity of a Sprite; M109): the sprite is a quad with an alpha cutout "
         "drawn through the mesh pipeline, so the 3D Lights light it, the meshes hide it by depth and its alpha shape "
         "casts a shadow, facing the camera (spherical, cylindrical) or the Transform's plane (none). The quad is a "
         "mesh with a clip material, so every backend draws it with the programs of the meshes and no shader of "
         "its own.",
         nullptr},
        {"retro3d", "",
         "The retro 3D look of the meshes (docs/rendering/RENDERING_RETRO3D.md; M80.4): vertex snapping to a pixel "
         "grid, "
         "affine texture mapping, nearest texture filtering, a low colour depth with an ordered dither, and the linear "
         "draw-distance fog (SceneSettings.fogMode), set per MeshRenderer or for the whole scene "
         "(SceneSettings.retro3d*). "
         "Uniforms of the engine's mesh programs and of custom mesh materials, so every backend draws it and a scene "
         "that sets none pays nothing; a full-shader material is not affected, and a reflection probe's or realtime GI "
         "capture never is.",
         nullptr},
        // Temporal antialiasing and upscalers of M76 (docs/UPSCALING.md): planned "M76" until each package draws its row. The
        // temporalAA effect has its own row below (the effects).
        {"motionVectors", "half",
         "A per-pixel motion image (RG16F at the render resolution: where each pixel was in the previous frame, from "
         "unjittered matrices) written by the opaque meshes, the terrain, the foliage and the impostors, and read by "
         "the temporal antialiasing and the temporal upscaler; where nothing wrote it the camera's own motion is "
         "rebuilt from the depth. Needs the depth prepass and an RG16F render target (Gpu::velocity_ready; without "
         "it the temporal passes read the camera alone, with one log line). Written in the prepass as a second "
         "attachment only when something reads it (temporal antialiasing, the debug view render.debug_view "
         "\"motionVectors\"); skinned meshes of up to 512 joints (the engine's maximum) and the vertex() of a material "
         "move their pixels "
         "too, and the 2D sprites, shapes, tiles and quads write their own per-corner motion; particles write none "
         "(they mark the reactive mask instead).",
         nullptr},
        {"spatialUpscaler", "",
         "The spatial upscaler (render.upscaler mode \"spatial\"): the picture drawn at a lower resolution is "
         "scaled up with an edge-adaptive filter and a contrast-adaptive sharpen (fragment passes, never compute), "
         "the HUD drawn at the output resolution. Needs no float targets, every GPU backend. Pixel-perfect games "
         "keep the plain nearest scaling.",
         nullptr},
        {"lowRes", "",
         "Low-resolution rendering (render.lowRes, M80.1): the game is drawn at a fixed console-like size (320x240, "
         "256x224...) and scaled to the window by whole pixels (integer), by aspect (fit) or to fill (stretch), with "
         "a nearest, sharp-bilinear or linear filter; the HUD is drawn into the low picture or over it at the design "
         "size. One fragment pass and plain texture reads, so every backend has it, the sharp-bilinear filter "
         "included (no separate row). While it is on the render scale and the upscalers are ignored. Off allocates "
         "nothing.",
         nullptr},
        // The display screens of M80.3 (render.screen, docs/rendering/RENDERING_SCREENS.md): one fragment pass of one program, so every backend runs all four
        // or none (the program is compiled on first use; if the driver refuses it the picture is shown without the screen, with one log line).
        {"screen.crt", "",
         "The CRT screen (render.screen mode \"crt\"): scanlines, phosphor mask (aperture, slot, shadow), curvature, "
         "bloom, "
         "vignette and, with persistence above 0, afterglow. One output-size pass (9 texture reads per pixel "
         "with "
         "bloom, 1 without) and, with persistence, one more at the size of the picture plus two kept images. Off "
         "allocates "
         "nothing.",
         nullptr},
        {"screen.lcd", "",
         "The LCD screen (render.screen mode \"lcd\"): a pixel grid, the backlight tint and, with ghosting above 0, "
         "the "
         "slow pixel response. One output-size pass (one texture read per pixel) and, with ghosting, one more plus two "
         "kept images.",
         nullptr},
        {"screen.composite", "",
         "The composite video screen (render.screen mode \"composite\"): NTSC or PAL colour bleed, dot crawl and "
         "fringing, "
         "from a luma/chroma signal rebuilt per line. One output-size pass (10 texture reads per pixel for NTSC: 3 for "
         "the "
         "luma and 7 for the colour; 17 for PAL, which averages the colour of two lines).",
         nullptr},
        {"screen.vhs", "",
         "The VHS tape screen (render.screen mode \"vhs\"): tracking bands, tape noise, chroma shift and line wobble. "
         "One "
         "output-size pass (17 texture reads per pixel: 7 for the colour, 7 for the shifted colour and 3 for the "
         "luma).",
         nullptr},
        {"screen.text", "",
         "The text screen (render.screen mode \"text\"): the picture drawn as a grid of glyphs of a font, picked by "
         "the "
         "brightness (and, with edges, the edges) of the picture under each cell, in the colour of the cell, one "
         "colour or the nearest of a palette. Two passes: the picture reduced to one texel per cell (64 texture reads "
         "per "
         "cell: about one per output pixel for 8 x 8 cells) and the glyphs (2 texel fetches per pixel, 10 with "
         "edges). A glyph atlas of at most 2048 texels across and the cells image are made while the mode is on.",
         nullptr},
        {"temporalUpscaler", "",
         "The temporal upscaler (render.upscaler mode \"temporal\", also picked by \"auto\"): while the game is drawn "
         "below the output size the camera is jittered at the render resolution and the frames are accumulated into a "
         "history of the output resolution (the temporal antialiasing's resolve), then sharpened; the HUD and the UI "
         "are drawn over it at the output resolution. Two fragment passes on every backend, no compute. Without "
         "half-float targets the history is 8 bits per channel (no depth, colours above 1 clipped), with a note in the "
         "log. One full-screen camera; a frame of several cameras or a split screen, and a history the GPU cannot "
         "make, are drawn with the spatial upscaler; pixel art (PixelPerfect) always stretches (M76-P4).",
         nullptr},
        {"metalfx", "metalfx",
         "MetalFX (render.upscaler mode \"metalfx\", also picked by \"auto\"): Apple's own temporal upscaler (the "
         "jittered picture, the "
         "depth and the motion of the prepass) and spatial upscaler (a frame of one image), on Metal with macOS 13 or "
         "iOS 16 or later and "
         "a GPU that supports it. It splits the frame once (one more command buffer). Where it is missing the mode "
         "draws as "
         "\"temporal\" or \"spatial\"; the reason is in render.supports and in the log (M76-P5b).",
         nullptr},
        // The vendor upscalers of M78 (docs/UPSCALING.md): the answer is the provider's (render_upscale_vendor.h), asked of the device and the
        // installed library; the table's backend columns hold no D3D12 or Vulkan (feature_backend_of: dlss and fsr have none), and the
        // report adds the "D3D12" and "Vulkan" keys of these rows from the provider's own backends (feature_report).
        {"dlss", "",
         "NVIDIA DLSS Super Resolution through Streamline (render.upscaler mode \"dlss\", also picked by \"auto\" on "
         "an NVIDIA GPU): "
         "the jittered picture, the depth and the motion of the prepass, upscaled by NVIDIA's network. Windows with an "
         "NVIDIA RTX GPU on "
         "D3D12 or Vulkan, and the Streamline SDK installed (`factoria setup streamline`; the game developer "
         "accepts NVIDIA's "
         "terms there). Where it is missing the mode draws as \"temporal\" or \"spatial\"; the reason is in "
         "render.supports and in the "
         "log (M78).",
         nullptr},
        {"dlssRayReconstruction", "",
         "NVIDIA DLSS Ray Reconstruction through Streamline (render.upscaler rayReconstruction, with mode \"dlss\" or "
         "\"auto\" where it picks DLSS): "
         "the "
         "denoiser-upscaler of DLSS 3.5 in place of Super Resolution, fed by the guides the renderer makes (normal, "
         "roughness, albedo) "
         "next to the jittered picture, the depth and the motion. The same machine as \"dlss\" plus the Ray "
         "Reconstruction plugin of the "
         "Streamline SDK (`factoria setup streamline` installs it). Today it is an opt-in preview: the renderer has no "
         "ray-traced signals "
         "to denoise yet (M79) and its guides are approximations. Where it is missing or refused the mode draws as "
         "Super Resolution; the "
         "reason is in render.supports and in the log (M78).",
         nullptr},
        {"xess", "",
         "Intel XeSS Super Resolution (render.upscaler mode \"xess\", also picked by \"auto\" on an Intel GPU): the "
         "jittered picture, "
         "the depth and the motion of the prepass, upscaled by Intel's network (XMX on Intel Arc, a DP4a fallback on "
         "other GPUs). Windows "
         "on D3D12 and Vulkan (any GPU) or D3D11 (Intel Arc only), and the XeSS 3.x SDK installed (`factoria setup "
         "xess`). Where it is missing the mode "
         "draws as "
         "\"temporal\" or \"spatial\"; the reason is in render.supports and in the log (M78).",
         nullptr},
        {"fsr", "",
         "AMD FidelityFX Super Resolution 3.1 (render.upscaler mode \"fsr\", also picked by \"auto\" on an AMD GPU): "
         "the jittered "
         "picture, the depth and the motion of the prepass, upscaled by AMD's temporal upscaler on any GPU. Windows on "
         "D3D12 or Vulkan (never D3D11), and the FidelityFX SDK installed (`factoria setup fidelityfx`). "
         "Where it is missing "
         "the mode draws as \"temporal\" or \"spatial\"; the reason is in render.supports and in the log (M78).",
         nullptr},
        // The low-latency modes of M78 (docs/LATENCY.md; render.latency): the answer is the provider's (render_latency.h), like the vendor
        // upscalers'. The renderer's own pacing needs no row: it runs wherever a window is presented to.
        {"reflex", "",
         "NVIDIA Reflex low latency (render.latency mode \"reflex\", also picked by \"auto\" on an NVIDIA GPU): the "
         "loop sleeps before the "
         "input is read so the frame the player sees is as new as possible. Windows with an NVIDIA GeForce GTX 900 "
         "series or newer on "
         "D3D12 or Vulkan, and the Streamline SDK installed (`factoria setup streamline`). Where it is missing the "
         "mode "
         "runs the engine's own pacing; the reason is in render.supports and in the log (M78).",
         nullptr},
        {"antilag2", "",
         "AMD Anti-Lag 2 low latency (render.latency mode \"antilag2\", also picked by \"auto\" on an AMD GPU): the "
         "driver's own delay "
         "before the input is read. Windows with a recent Radeon driver on D3D12 or Vulkan (the driver has it; nothing "
         "to install). Where "
         "it is missing the mode runs the engine's own pacing; the reason is in render.supports and in the log (M78).",
         nullptr},
        {"xell", "",
         "Intel XeSS Low Latency (render.latency mode \"xell\", also picked by \"auto\" on an Intel GPU): XeLL's sleep "
         "before the input is "
         "read, with the frame markers. Windows on D3D12, and the XeSS SDK installed (`factoria setup xess`). Where it "
         "is missing the mode "
         "runs the engine's own pacing; the reason is in render.supports and in the log (M78).",
         nullptr},
        // The frame-generation providers of M78 (docs/FRAME_GENERATION.md; render.frameGeneration): the answer is the provider's (render_framegen.h).
        // The three providers are in the build (render_framegen_{dlss,fsr,xess}.h); a row is false where its provider cannot run.
        {"dlssFrameGen", "",
         "NVIDIA DLSS frame generation (render.frameGeneration mode \"dlss\", also picked by \"auto\" on an NVIDIA "
         "GPU): a generated "
         "frame between two rendered ones, made from the picture before the HUD, the depth and the motion of the "
         "temporal upscaler. "
         "Windows on D3D12 or Vulkan with an RTX GPU, through Streamline (`factoria setup streamline`); it cannot run "
         "without NVIDIA Reflex, so Reflex runs with it whatever render.latency says. The row is false where it cannot "
         "run, with the reason in render.supports.",
         nullptr},
        {"fsrFrameGen", "",
         "AMD FSR 3 frame generation (render.frameGeneration mode \"fsr\", also picked by \"auto\" on an AMD GPU): a "
         "generated frame "
         "between two rendered ones, from the picture before the HUD, the depth and the motion of the temporal "
         "upscaler, on any GPU. "
         "Windows on D3D12 or Vulkan with the FidelityFX SDK installed (`factoria setup fidelityfx`); the row is false "
         "where it cannot run, with the reason in render.supports.",
         nullptr},
        {"xessFrameGen", "",
         "Intel XeSS frame generation (render.frameGeneration mode \"xess\", also picked by \"auto\" on an Intel GPU): "
         "a generated frame "
         "between two rendered ones, from the picture before the HUD, the depth and the motion of the temporal "
         "upscaler. Windows on "
         "D3D12 with an Intel Arc GPU and the XeSS SDK installed (`factoria setup xess`: libxess_fg.dll and "
         "libxell.dll). "
         "XeSS frame generation cannot run without Intel XeLL, so XeLL runs with it whatever render.latency says. The "
         "game must start with the mode set (the XeSS swapchain is made when the window opens). render.supports "
         "gives the reason when it is false: the SDK is not installed, the backend or GPU does not suit it, XeLL is "
         "missing, or it failed earlier in this run (it then stays off until the game restarts). Not tested on "
         "hardware in this build.",
         nullptr},
        {"dynamicResolution", "",
         "Dynamic resolution (render.dynamic_resolution, factoria.json render.dynamicResolution, "
         "window.dynamicResolution): "
         "the render scale follows the frame time so the game holds a target (a frame time in ms, or the display's "
         "refresh "
         "rate), between a minimum and a maximum scale, brought up to the output size by the chosen upscaler. The "
         "frame "
         "time is the GPU time where the backend has timer queries (D3D11, OpenGL) and the time between frames "
         "elsewhere "
         "(Metal, GLES3, WebGL2). The render targets are made again at a step of the scale (at most twice a second "
         "while it "
         "moves, never while it holds), and the temporal upscaler keeps its history across the steps. Off by default; "
         "every "
         "GPU backend (M76-P6c).",
         nullptr},
        {"xrEyes", "",
         "The two eyes of an XR view (docs/XR.md): with a headset on and an XROrigin over a perspective camera the 3D "
         "scene is drawn once per eye, with its own asymmetric projection, into images of the eye's size; the window "
         "shows the left one cropped, with the HUD, and game.screenshot {\"eye\"} captures them. Shadow maps, probes "
         "and the 2D gather are done once for both. Two passes, or one where singlePassStereo says so. "
         "Tested with the simulated headset (xr.simulate).",
         nullptr},
        // Headsets (M124). The row's answer is the backend's (feature_supported), not a headset's being there.
        {"xr", "",
         "Showing the game in a headset through the OpenXR runtime of the machine or of the headset (docs/XR.md): the "
         "engine finds it, runs a session and hands it the pictures of the two eyes (xrEyes) on Direct3D 11, Direct3D "
         "12, Vulkan, OpenGL and, on Android, OpenGL ES; never Metal or the web. Supported means this backend can; "
         "xr.info says whether a headset is there. Not yet verified on a headset: every test runs against the "
         "engine's simulated runtime, so send what you see on a real one with `factoria feedback`.",
         nullptr},
        {"xrQuadLayer", "",
         "The XROrigin.uiDistance panel of screen-space items as a quad layer of the OpenXR runtime's own, which the "
         "headset samples once instead of twice (XROrigin.uiLayer; docs/XR.md, \"The panel\"). Supported where xr is. "
         "xr.info uiLayer says where the panel is and why. Not yet verified on a headset.",
         nullptr},
        {"xrDepthLayer", "",
         "The depth of each eye handed to the OpenXR runtime with the picture (XR_KHR_composition_layer_depth), which "
         "corrects the picture for the head's movement with it (factoria.json xr.depthLayer; docs/XR.md, \"Depth\"). "
         "Supported where xr is, with a runtime that takes it; xr.info depthLayer says whether it is sent and why "
         "not. Not yet verified on a headset.",
         nullptr},
        // What a headset or a browser measures of the room in mixed reality (docs/XR_MIXED_REALITY.md).
        {"environmentDepth", "",
         "Real things in front of virtual ones: in mixed reality the eyes lose what is behind the depth measured of "
         "the "
         "surroundings (XROrigin.realOcclusion). A browser's depth and the simulated headset's are drawn on every GPU "
         "backend; a headset's own (XR_META_environment_depth) on OpenGL, OpenGL ES and Vulkan, not on Direct3D. "
         "xr.info environmentDepth says whether there is a depth now. Tested only with the simulated runtime.",
         nullptr},
        {"lightEstimation", "",
         "The room's light on virtual things: in mixed reality the estimated ambient colour and main light replace "
         "the scene's in the eyes' pictures (XROrigin.lightEstimation). Every GPU backend draws it; the estimate comes "
         "from a browser (WebXR light estimation) or the simulated headset, never from an OpenXR headset. xr.info "
         "lightEstimation says whether there is one now. Tested only with the simulated runtime and a fake browser.",
         nullptr}};
    for (const Planned& p : kLighting) {
        const std::string_view row = p.name;
        // metalfx: Metal only. xess: D3D11 is the one backend of this table it runs on (its D3D12 and Vulkan runs are not a column of it
        // yet; XeSS on D3D11 needs an Intel GPU, which only the probe knows); dlss, fsr and the latency SDKs (reflex, antilag2, xell) run on
        // D3D12 and Vulkan only, so no column is set. The row's answer always comes from the provider's probe, whatever this column says.
        const unsigned backends =
            row == "metalfx" ? bit(FeatureBackend::Metal)
            : row == "xr" || row == "xrQuadLayer" || row == "xrDepthLayer"
                ? bit(FeatureBackend::Gl) | bit(FeatureBackend::Gles3) | bit(FeatureBackend::D3d11)
            : row == "xess" ? bit(FeatureBackend::D3d11)
            : row == "dlss" || row == "dlssRayReconstruction" || row == "fsr" || row == "reflex" || row == "antilag2" ||
                    row == "xell" || framegen_row_index(row) >= 0
                ? 0u
                : kEveryGpu;
        t.push_back({p.name, FeatureKind::Engine, backends, p.needs, p.planned, p.doc});
    }
    for (int i = 0; i < kPostEffectCount; ++i)
        t.push_back({kPostEffectOrder[std::size_t(i)].data(), FeatureKind::Effect, kEveryGpu, kEffectRows[i].needs,
                     effect_drawn(PostEffect(i)) ? nullptr : effect_planned_in(PostEffect(i)), kEffectRows[i].doc});
    return t;
}

// 0 dlss, 1 xess, 2 fsr: the vendor rows; -1 any other.
int vendor_row_index(std::string_view name) {
    return name == "dlss" || name == "dlssRayReconstruction" ? 0 : name == "xess" ? 1 : name == "fsr" ? 2 : -1;
}

// 0 reflex, 1 antilag2, 2 xell: the low-latency rows; -1 any other.
int latency_row_index(std::string_view name) {
    return name == "reflex" ? 0 : name == "antilag2" ? 1 : name == "xell" ? 2 : -1;
}

// The ray tracing rows: 0 raytracing, 1 raytracingPipeline, 2 raytracingTextures; -1 any other.
int raytracing_row_index(std::string_view name) {
    return name == "raytracing" ? 0 : name == "raytracingPipeline" ? 1 : name == "raytracingTextures" ? 2 : -1;
}

// The rows of the table that a feature profile can leave out (M89): the feature that carries each. A row not listed here is in every
// profile (the 2D rows, the bloom and colour filters, the capabilities of the GPU, the engine's own spatial upscaler).
struct RowFeature {
    std::string_view row;
    Feature feature;
};
constexpr RowFeature kRowFeatures[] = {
    {"raytracing", Feature::RayTracing},
    {"raytracingPipeline", Feature::RayTracing},
    {"raytracingTextures", Feature::RayTracing},
    {"computeShaders", Feature::ComputeShaders},
    {"indirectDraws", Feature::ComputeShaders},
    {"gpuDriven", Feature::ComputeShaders},
    {"meshClusters", Feature::ComputeShaders},
    {"clusterVisibility", Feature::ComputeShaders},
    {"postMaterials", Feature::CustomShaders},
    {"motionVectors", Feature::PostFx3D},
    {"temporalUpscaler", Feature::Upscalers},
    {"lightmaps", Feature::Mesh3D},
    {"clearCoat", Feature::Mesh3D},
    {"sheen", Feature::Mesh3D},
    {"anisotropy", Feature::Mesh3D},
    {"hair", Feature::Mesh3D},
    {"transmission", Feature::Mesh3D},
    {"decals", Feature::Mesh3D},
    {"lodCrossFade", Feature::Mesh3D},
    {"hlod", Feature::Mesh3D},
    {"billboards", Feature::Mesh3D},
    {"retro3d", Feature::Mesh3D},
    {"physicalSky", Feature::Lighting3D},
    {"environmentMap", Feature::Lighting3D},
    {"clusteredLights", Feature::Lighting3D},
    {"areaLights", Feature::Lighting3D},
    {"lightCookies", Feature::Lighting3D},
    {"lightFunctions", Feature::Lighting3D},
    {"iesProfiles", Feature::Lighting3D},
    {"lightProbes", Feature::Lighting3D},
    {"cascadedShadows", Feature::Lighting3D},
    {"softwareRays", Feature::Lighting3D},
    {"giGather", Feature::Lighting3D},
    {"virtualShadows", Feature::Lighting3D},
    {"virtualTextures", Feature::Mesh3D},
    {"translucentShadows", Feature::Lighting3D},
    {"pointShadows", Feature::Lighting3D},
    {"spotShadows", Feature::Lighting3D},
    {"reflectionProbes", Feature::Lighting3D},
    {"realtimeGI", Feature::Lighting3D},
    {"impostors", Feature::Terrain},
    {"occlusionCpu", Feature::Terrain},
    {"occlusionPortals", Feature::Terrain},
    {"occlusionGpu", Feature::Terrain},
    {"terrain", Feature::Terrain},
    {"groundTexture", Feature::Terrain},
    {"foliage", Feature::Terrain},
    {"water3d", Feature::Mesh3D},
    {"ssao", Feature::PostFx3D},
    {"ssgi", Feature::PostFx3D},
    {"ssr", Feature::PostFx3D},
    {"temporalAA", Feature::PostFx3D},
    {"depthOfField", Feature::PostFx3D},
    {"motionBlur", Feature::PostFx3D},
    {"contactShadows", Feature::PostFx3D},
    {"volumetricFog", Feature::PostFx3D},
    {"subsurface", Feature::PostFx3D},
    {"metalfx", Feature::Upscalers},
    {"dlss", Feature::Upscalers},
    {"dlssRayReconstruction", Feature::Upscalers},
    {"xess", Feature::Upscalers},
    {"fsr", Feature::Upscalers},
    {"reflex", Feature::Upscalers},
    {"antilag2", Feature::Upscalers},
    {"xell", Feature::Upscalers},
    {"dlssFrameGen", Feature::Upscalers},
    {"fsrFrameGen", Feature::Upscalers},
    {"xessFrameGen", Feature::Upscalers},
    {"xr", Feature::XR},
    {"xrDepthLayer", Feature::XR},
    {"xrQuadLayer", Feature::XR},
    {"environmentDepth", Feature::XR},
    {"lightEstimation", Feature::XR},
};

// The feature of the profile that carries a row, when the profile does not have it (the row then says "not in this player").
const Feature* row_cut_by_profile(std::string_view row) {
    for (const RowFeature& r : kRowFeatures)
        if (r.row == row) return feature_on(player_features(), r.feature) ? nullptr : &r.feature;
    return nullptr;
}

bool needs_met(const FeatureEnv& env, const char* needs, std::string* missing) {
    auto need = [&](const char* word, bool have, const char* what) {
        if (std::strstr(needs, word) && !have) {
            if (missing && missing->empty()) *missing = what;
            return false;
        }
        return true;
    };
    bool ok = true;
    ok &= need("half", env.halfTargets, "RGBA16F render targets that blend and filter");
    ok &= need("r11g11b10", env.r11g11b10, "the R11G11B10 float render target");
    ok &= need("depth", env.sampledDepth,
               "sampling the depth of the scene in a shader (a float render target for the depth prepass)");
    ok &= need("compute", env.compute, "compute shaders");
    ok &= need("float32", env.float32, "R32F and RGBA32F render targets that can be sampled");
    // The reason is the one metalfx::support() gave (why MetalFX is missing here), else a generic sentence for an env made by hand.
    if (std::strstr(needs, "metalfx") && !env.metalfx) {
        if (missing && missing->empty())
            *missing = env.metalfxWhy.empty() ? "MetalFX (macOS 13 or iOS 16 or later, a GPU that supports it)"
                                              : env.metalfxWhy;
        ok = false;
    }
    return ok;
}

}  // namespace

const char* feature_backend_label(FeatureBackend b) {
    switch (b) {
        case FeatureBackend::Gl: return "GL";
        case FeatureBackend::Gles3: return "GLES3";
        case FeatureBackend::WebGl2: return "WebGL2";
        case FeatureBackend::D3d11: return "D3D11";
        case FeatureBackend::Metal: return "Metal";
        case FeatureBackend::Headless: return "Headless";
    }
    return "?";
}

const std::vector<FeatureDef>& feature_table() {
    static const std::vector<FeatureDef> table = build_table();
    return table;
}

std::vector<std::string> feature_names() {
    std::vector<std::string> out;
    for (const FeatureDef& f : feature_table()) out.push_back(f.name);
    return out;
}

int find_feature(std::string_view name) {
    const std::vector<FeatureDef>& t = feature_table();
    for (std::size_t i = 0; i < t.size(); ++i)
        if (name == t[i].name) return int(i);
    return -1;
}

bool feature_supported(const FeatureEnv& env, int index, std::string* why) {
    const std::vector<FeatureDef>& t = feature_table();
    if (index < 0 || std::size_t(index) >= t.size()) {
        if (why) *why = "unknown feature";
        return false;
    }
    const FeatureDef& f = t[std::size_t(index)];
    // A feature the player's profile leaves out (M89) is not there, whatever the GPU says: the answer names the profile, not the GPU.
    if (const Feature* cut = row_cut_by_profile(f.name)) {
        if (why) *why = feature_unavailable_error(f.name, *cut, "the use of it").message;
        return false;
    }
    // The vendor upscalers are the providers' answer (their backends, GPU maker and installed library), not the table's columns.
    if (const int vendor = vendor_row_index(f.name); vendor >= 0) {
        if (!env.vendorAsked) {
            if (why)
                *why = "the vendor upscalers are asked of the open GPU (Renderer::supports), and no GPU has been asked "
                       "here";
            return false;
        }
        const VendorProbe& p = f.name == std::string_view("dlssRayReconstruction")
                                   ? env.dlssRayReconstruction
                                   : env.vendorUpscalers[std::size_t(vendor)];
        if (!p.available && why)
            *why = p.reason.empty() ? std::string("this upscaler is not available here") : p.reason;
        return p.available;
    }
    if (const int fg = framegen_row_index(f.name); fg >= 0) {
        if (!env.framegenAsked) {
            if (why)
                *why = "the frame generation providers are asked of the open GPU (Renderer::supports), and no GPU has "
                       "been "
                       "asked here";
            return false;
        }
        const VendorProbe& p = env.framegen[std::size_t(fg)];
        if (!p.available && why)
            *why = p.reason.empty() ? std::string("this frame generation provider is not available here") : p.reason;
        return p.available;
    }
    if (const int lat = latency_row_index(f.name); lat >= 0) {
        if (!env.latencyAsked) {
            if (why)
                *why = "the low-latency modes are asked of the open GPU (Renderer::supports), and no GPU has been "
                       "asked here";
            return false;
        }
        const VendorProbe& p = env.latency[std::size_t(lat)];
        if (!p.available && why)
            *why = p.reason.empty() ? std::string("this latency mode is not available here") : p.reason;
        return p.available;
    }
    if (const int rt = raytracing_row_index(f.name); rt >= 0) {
        // Before the Headless check: D3D12 and Vulkan are Headless in the table's columns and are the backends that trace.
        if (rt == 2 && env.rayTracing) {
            if (!env.textureTable && why)
                *why = env.textureTableWhy.empty() ? "this device has no texture table a kernel can sample"
                                                   : env.textureTableWhy;
            return env.textureTable;
        }
        const bool yes = rt == 1 ? env.rayTracingPipeline : env.rayTracing;
        if (!yes && why) {
            if (rt == 1 && env.rayTracing)
                *why =
                    "this GPU has ray queries but no ray tracing pipelines (reported only: the engine never uses them)";
            else if (!env.rayTracingWhy.empty())
                *why = env.rayTracingWhy;
            else if (env.backend == FeatureBackend::Headless && env.gpuBackend == gpu::Backend::Recording)
                *why = "there is no GPU (the headless backend draws nothing)";
            else
                *why = gpu::accel_unavailable_reason(env.gpuBackend);
        }
        return yes;
    }
    if (std::strcmp(f.name, "xr") == 0 || std::strcmp(f.name, "xrQuadLayer") == 0 ||
        std::strcmp(f.name, "xrDepthLayer") == 0) {
        // The APIs a headset takes images from (xr_api_for, xr_graphics.cpp). Before the Headless check, as above:
        // D3D12 and Vulkan are Headless in the table's columns.
        bool yes = env.backend == FeatureBackend::Gl || env.backend == FeatureBackend::D3d11 ||
                   env.gpuBackend == gpu::Backend::D3d12 || env.gpuBackend == gpu::Backend::Vulkan;
#if defined(__ANDROID__)
        yes = yes || env.backend == FeatureBackend::Gles3;
#endif
        if (!yes && why)
            *why = env.backend == FeatureBackend::Headless
                       ? "there is no GPU (the headless backend draws nothing)"
                       : "a headset takes no images from this graphics backend (it takes them from Direct3D, Vulkan, "
                         "OpenGL and OpenGL ES on Android)";
        return yes;
    }
    if (std::strcmp(f.name, "xrFoveation") == 0) {
        // Before the Headless check, as above.
        if (!env.shadingRateImage && why)
            *why =
                env.backend == FeatureBackend::Headless && env.gpuBackend == gpu::Backend::Recording
                    ? "there is no GPU (the headless backend draws nothing)"
                    : "this GPU layer shades every pixel (foveation needs a Vulkan or Direct3D 12 GPU with a shading "
                      "rate image)";
        return env.shadingRateImage;
    }
    if (std::strcmp(f.name, "environmentDepth") == 0 || std::strcmp(f.name, "lightEstimation") == 0) {
        // Any GPU draws them. Before the Headless check, as above.
        const bool yes = env.backend != FeatureBackend::Headless || env.gpuBackend == gpu::Backend::D3d12 ||
                         env.gpuBackend == gpu::Backend::Vulkan;
        if (!yes && why) *why = "there is no GPU (the headless backend draws nothing)";
        return yes;
    }
    if (std::strcmp(f.name, "clusterVisibility") == 0) {
        std::string reason;
        const bool yes = cluster_visibility_supported(env, &reason);
        if (!yes && why) *why = reason;
        return yes;
    }
    if (std::strcmp(f.name, "indirectDraws") == 0 || std::strcmp(f.name, "gpuDriven") == 0 ||
        std::strcmp(f.name, "meshClusters") == 0) {
        // Before the Headless check, as ray tracing: D3D12 and Vulkan are Headless in the table's columns.
        const bool noGpu = env.gpuBackend == gpu::Backend::Recording;
        const bool yes = env.drawIndirect && (env.compute || std::strcmp(f.name, "indirectDraws") == 0) && !noGpu;
        if (!yes && why)
            *why = noGpu ? "there is no GPU (the headless backend draws nothing)"
                         : "this graphics backend or GPU cannot draw from arguments in a buffer (it needs compute "
                           "shaders: never GLES3 or WebGL2)";
        const int needed = cluster_storage_bindings(env.backend);
        if (yes && std::strcmp(f.name, "meshClusters") == 0 && env.storageBuffers > 0 && env.storageBuffers < needed) {
            if (why)
                *why = "this GPU driver binds " + std::to_string(env.storageBuffers) +
                       " storage buffers in a shader stage and the clusters need " + std::to_string(needed);
            return false;
        }
        return yes;
    }
    if (std::strcmp(f.name, "singlePassStereo") == 0) {
        // Before the Headless check, as ray tracing: D3D12 and Vulkan are Headless in the table's columns.
        if (!env.clipDistance && why)
            *why = env.backend == FeatureBackend::Headless && env.gpuBackend == gpu::Backend::Recording
                       ? "there is no GPU (the headless backend draws nothing)"
                       : "this graphics backend draws the two eyes in two passes (one pass needs Direct3D, Metal or "
                         "Vulkan with shaderClipDistance)";
        return env.clipDistance;
    }
    if (env.backend == FeatureBackend::Headless) {
        if (why) *why = "there is no GPU (the headless backend draws nothing)";
        return false;
    }
    if (!(f.backends & bit(env.backend))) {
        if (why)
            *why = std::string("the ") + feature_backend_label(env.backend) + " backend cannot do this (" +
                   (std::strcmp(f.name, "hdrOutput") == 0        ? "it has no HDR output here"
                    : std::strcmp(f.name, "computeShaders") == 0 ? "it has no compute shaders"
                                                                 : "it is not available there") +
                   ")";
        return false;
    }
    std::string missing;
    if (!needs_met(env, f.needs, &missing)) {
        if (why) *why = std::string("this GPU lacks ") + missing;
        return false;
    }
    if (f.planned) {
        if (why) *why = std::string("planned (") + f.planned + ")";
        return false;
    }
    if (std::strcmp(f.name, "hdrOutput") == 0 && !env.hdrOutput) {
        if (why)
            *why = env.hdrWhy.empty() ? "the display has not been asked yet (no frame shown in a window)" : env.hdrWhy;
        return false;
    }
    return true;
}

unsigned hdr_encodable(FeatureBackend b) {
    if (b == FeatureBackend::Metal) return hdr_encoding_bit(HdrEncoding::Edr);
    if (b == FeatureBackend::D3d11) return hdr_encoding_bit(HdrEncoding::ScRgb) | hdr_encoding_bit(HdrEncoding::Hdr10);
    return 0u;
}

HdrRequest hdr_request(FeatureBackend b, bool want, float paperWhiteNits) {
    HdrRequest r;
    r.want = want;
    r.paperWhiteNits = paperWhiteNits;
    r.encodable = hdr_encodable(b);
    r.edrLinear = true;  // the present pass writes linear light for EDR (blit.glsl): extended linear sRGB
    return r;
}

void set_hdr_env(FeatureEnv& env, const HdrDisplay& display) {
    const HdrRequest request = hdr_request(env.backend, true, 200.0f);
    const HdrDecision d = decide_hdr_output(request, display);
    env.hdrOutput = d.encoding != HdrEncoding::Sdr;
    env.hdrWhy = d.why;
}

FeatureBackend feature_backend_of(gpu::Backend backend) {
    switch (backend) {
        case gpu::Backend::Gl: return FeatureBackend::Gl;
        case gpu::Backend::Gles3: return FeatureBackend::Gles3;
        case gpu::Backend::WebGl2: return FeatureBackend::WebGl2;
        case gpu::Backend::D3d11: return FeatureBackend::D3d11;
        case gpu::Backend::Metal: return FeatureBackend::Metal;
        // D3D12 and Vulkan get their own rows with their backends (M77.2, M77.3); Recording draws nothing.
        case gpu::Backend::D3d12:
        case gpu::Backend::Vulkan:
        case gpu::Backend::Recording: return FeatureBackend::Headless;
    }
    return FeatureBackend::Headless;
}

FeatureEnv feature_env_from_queries(gpu::Backend backend, const gpu::Limits& limits, bool compute,
                                    const std::function<gpu::PixelFormatCaps(gpu::PixelFormat)>& caps,
                                    const void* metalDevice) {
    using gpu::PixelFormat;
    FeatureEnv env;
    env.backend = feature_backend_of(backend);
    env.gpuBackend = backend;
    env.maxTextureSize = limits.maxImageSize2d;
    env.maxArrayLayers = limits.maxImageArrayLayers;
    env.maxArrayTextureSize = limits.maxImageSizeArray;
    env.storageBuffers = limits.maxStorageBufferBindingsPerStage;
    env.fragmentStorageBuffers = limits.maxStorageBuffersFragment;
    const gpu::PixelFormatCaps half = caps(PixelFormat::Rgba16F);
    env.halfTargets = half.render && half.blend && half.filter;
    const gpu::PixelFormatCaps packed = caps(PixelFormat::Rg11B10F);
    // The rule of Gpu::init: sokol-gfx reports no blend flag for RG11B10F on GL, where the format blends when it renders at all.
    env.r11g11b10 = packed.render && packed.filter && (packed.blend || env.backend == FeatureBackend::Gl);
    // sampledDepth: the renderer's prepass (Gpu::prepass_color_format) writes the depth into a float colour image, because a depth buffer
    // cannot be sampled when it is multisampled and its range differs per backend; so the answer follows that image's format.
    const gpu::PixelFormatCaps depth = caps(PixelFormat::Depth);
    const gpu::PixelFormatCaps f32 = caps(PixelFormat::Rgba32F);
    env.sampledDepth = depth.render && ((f32.render && f32.sample) || (half.render && half.sample));
    const gpu::PixelFormatCaps r32 = caps(PixelFormat::R32F);
    env.float32 = r32.render && r32.sample && f32.render && f32.sample;
    env.compute = compute;
    if (env.backend == FeatureBackend::Metal && metalDevice) {
        const metalfx::Support s = metalfx::support(metalDevice);
        env.metalfx = s.spatial || s.temporal;
        env.metalfxWhy = s.reason;
    }
    return env;
}

bool cluster_visibility_supported(const FeatureEnv& env, std::string* why) {
    const auto no = [&](std::string reason) {
        if (why) *why = std::move(reason);
        return false;
    };
    if (env.gpuBackend == gpu::Backend::Recording) return no("there is no GPU (the headless backend draws nothing)");
    if (!env.drawIndirect || !env.compute)
        return no(
            "this graphics backend or GPU cannot draw mesh clusters (it needs compute shaders and indirect draws: "
            "never GLES3 or WebGL2)");
    const int needed = cluster_storage_bindings(env.backend);
    if (env.storageBuffers > 0 && env.storageBuffers < needed)
        return no("this GPU driver binds " + std::to_string(env.storageBuffers) +
                  " storage buffers in a shader stage and the clusters need " + std::to_string(needed));
    if (env.fragmentStorageBuffers >= 0 && env.fragmentStorageBuffers < kClusterResolveStorageBuffers)
        return no("this GPU driver reads " + std::to_string(env.fragmentStorageBuffers) +
                  " storage buffers in the fragment stage and the visibility buffer needs " +
                  std::to_string(kClusterResolveStorageBuffers) + ": the clusters are drawn forward");
    return true;
}

bool cluster_visibility_measured(gpu::Backend backend) {
#if defined(__APPLE__) && TARGET_OS_OSX
    return backend == gpu::Backend::Metal;
#else
    (void)backend;
    return false;
#endif
}

void set_ray_tracing_env(FeatureEnv& env, const gpu::Features& features, const std::string& why) {
    env.rayTracing = features.rayQuery && features.accelerationStructure;
    env.rayTracingPipeline = features.rayTracingPipeline;
    env.rayTracingWhy = env.rayTracing ? std::string() : why;
}

void set_latency_env(FeatureEnv& env, const std::array<VendorProbe, 3>& answers) {
    env.latency = answers;
    env.latencyAsked = true;
}

void set_framegen_env(FeatureEnv& env, const std::array<VendorProbe, 3>& answers) {
    env.framegen = answers;
    env.framegenAsked = true;
}

void set_vendor_upscalers_env(FeatureEnv& env, const std::array<VendorProbe, kVendorUpscalerCount>& answers,
                              const VendorProbe& rayReconstruction) {
    env.vendorUpscalers = answers;
    env.dlssRayReconstruction = rayReconstruction;
    env.vendorAsked = true;
}

FeatureEnv feature_env_from_device(const gpu::Device& device) {
    FeatureEnv env = feature_env_from_queries(
        device.backend(), device.limits(), device.features().compute,
        [&](gpu::PixelFormat f) { return device.pixel_format_caps(f); }, device.native().device);
    std::string why;
    device.ray_tracing_status(&why);
    set_ray_tracing_env(env, device.features(), why);
    env.textureTable = device.texture_table_supported(&env.textureTableWhy);
    env.clipDistance = device.features().clipDistance;
    env.shadingRateImage = device.features().shadingRateImage;
    env.drawIndirect = device.features().drawIndirect;
    return env;
}

Json feature_report(const FeatureEnv& env, const char* backendName) {
    Json out = Json::object();
    out["backend"] = backendName;
    out["backendLabel"] = feature_backend_label(env.backend);
    Json list = Json::array();
    const std::vector<FeatureDef>& t = feature_table();
    for (std::size_t i = 0; i < t.size(); ++i) {
        const FeatureDef& f = t[i];
        std::string why;
        const bool ok = feature_supported(env, int(i), &why);
        Json row = Json::object();
        row["name"] = f.name;
        row["kind"] = f.kind == FeatureKind::Capability ? "capability"
                      : f.kind == FeatureKind::Engine   ? "engine"
                                                        : "effect";
        row["supported"] = ok;
        row["status"] = ok ? std::string("supported") : why;
        if (ok && std::strcmp(f.name, "clusterVisibility") == 0 && !cluster_visibility_measured(env.gpuBackend))
            row["status"] = "supported; not measured here: \"auto\" leaves it off, \"on\" uses it";
        row["doc"] = f.doc;
        Json backends = Json::object();
        for (int b = 0; b < kFeatureBackendCount; ++b)
            backends[feature_backend_label(FeatureBackend(b))] = (f.backends & bit(FeatureBackend(b))) != 0;
        // D3D12 and Vulkan are no column of the table, and every row says what it does there (a game or an AI reads one shape): the
        // engine's own rows are offered on neither yet (feature_backend_of answers Headless for them), the SDK rows say it by their
        // provider's backends.
        unsigned sdkRuns = 0;
        // The providers are the vendor upscalers' own code: a profile without Upscalers asks none of them (they stay out of that player).
        const bool upscalers = feature_on(player_features(), Feature::Upscalers);
        if (const int vendor = vendor_row_index(f.name); upscalers && vendor >= 0) {
            sdkRuns = vendor_provider(vendor).backends();
        } else if (const int fg = framegen_row_index(f.name); upscalers && fg >= 0) {
            // XeSS frame generation: D3D12 only; whatever provider is registered, the slot's SDK says.
            sdkRuns = framegen_slot_backends(FrameGenSlot(fg + 1));
        } else if (std::strcmp(f.name, "singlePassStereo") == 0 || std::strcmp(f.name, "xr") == 0 ||
                   std::strcmp(f.name, "xrFoveation") == 0 || std::strcmp(f.name, "environmentDepth") == 0 ||
                   std::strcmp(f.name, "lightEstimation") == 0 || std::strcmp(f.name, "indirectDraws") == 0 ||
                   std::strcmp(f.name, "gpuDriven") == 0 || std::strcmp(f.name, "meshClusters") == 0 ||
                   std::strcmp(f.name, "clusterVisibility") == 0) {
            sdkRuns = (1u << unsigned(gpu::Backend::D3d12)) | (1u << unsigned(gpu::Backend::Vulkan));
        } else if (raytracing_row_index(f.name) >= 0) {
            // Ray tracing runs on D3D12 and Vulkan (and Metal, the table's column) once their packages land (M79).
            sdkRuns = (1u << unsigned(gpu::Backend::D3d12)) | (1u << unsigned(gpu::Backend::Vulkan));
        } else if (const int lat = latency_row_index(f.name); upscalers && lat >= 0) {
            const LatencyProvider* provider = latency_provider(LatencyDriver(int(LatencyDriver::Reflex) + lat));
            sdkRuns = provider ? provider->backends() : 0u;
        }
        backends["D3D12"] = (sdkRuns & (1u << unsigned(gpu::Backend::D3d12))) != 0;
        backends["Vulkan"] = (sdkRuns & (1u << unsigned(gpu::Backend::Vulkan))) != 0;
        row["backends"] = backends;
        list.push_back(row);
    }
    out["features"] = list;
    out["limits"] = Json::object({{"maxTextureSize", env.maxTextureSize},
                                  {"maxArrayLayers", env.maxArrayLayers},
                                  {"maxArrayTextureSize", env.maxArrayTextureSize}});
    return out;
}

}  // namespace fa::render
