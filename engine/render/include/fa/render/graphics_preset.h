// The graphics quality presets of M76 (docs/UPSCALING_PRESETS.md, "Graphics presets"): Low, Medium, High, Ultra, and "custom" for the
// game's own look.
//
// A preset is a QUALITY LAYER of the engine, not a change of the scene: every knob below is a LIMIT the renderer applies to what the
// scene, the camera's PostProcess and the lights ask for. A limit only ever lowers (a scene that asks for 2 shadow cascades under a
// limit of 4 still draws 2), and the default value of every field is "no limit", so Ultra is the game as its author made it and
// "custom" (no preset) is exactly that too. Nothing is written into the scene, its components or the project file: leaving a preset
// brings the game's own look back unchanged. The simulation never reads a limit.
//
// This header holds the names, the table of limits of each preset and their JSON; Renderer::set_quality() applies a set of limits and
// Renderer::resolve_graphics_preset() caps a preset by what the GPU can draw (render.supports), with the reason of every cap.
#pragma once

#include <array>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/render/raytracing.h"
#include "fa/render/upscaler.h"
#include "fa/scene/components.h"
#include "fa/scene/postprocess.h"

namespace fa::render {

enum class GraphicsPreset : std::int32_t { Low, Medium, High, Ultra, Custom };
inline constexpr int kGraphicsPresetCount = 5;
inline constexpr std::array<std::string_view, kGraphicsPresetCount> kGraphicsPresetNames = {"low", "medium", "high",
                                                                                            "ultra", "custom"};

constexpr std::string_view graphics_preset_name(GraphicsPreset p) {
    const int i = int(p);
    return (i >= 0 && i < kGraphicsPresetCount) ? kGraphicsPresetNames[std::size_t(i)] : std::string_view("custom");
}
// "low", "Low" or "LOW" -> Low; anything else -> nullopt (the caller teaches with did_you_mean over kGraphicsPresetNames).
std::optional<GraphicsPreset> parse_graphics_preset(std::string_view name);

// What the vegetation may cost (QualityLimits::vegetationQuality, M111.2 and M111.2b). Off: plants draw with no vegetation effect at all, no
// wind (a mesh with the wind channel and a Foliage stand still) and no light through leaves. Cheap: the wind of the trunk only (windStrength
// and sceneWind; no branch swing, no leaf flutter) and no light through leaves. Full: the three levels of wind (trunk, branches, leaves) and the
// light that passes through leaves (MeshRenderer.leafTransmission).
enum class VegetationQuality : std::int32_t { Off, Cheap, Full };

// The most the screen-probe gather of SceneSettings.globalIllumination "gather" may spend (M126.4). Off: it is not drawn (the
// renderer falls back to the screen-space GI, then to the probes). Low: a probe for each 24 x 24 pixels, 8 rays a
// frame. Medium: 16 x 16 and 8 rays, with a second probe where an edge cuts a tile. High: as Medium with 16 rays.
enum class GatherQuality : std::int32_t { Off, Low, Medium, High };

// The limits of one quality layer. Every field is a cap on what the scene asks for; the defaults are the loosest value, i.e. no limit.
// A bool is "may be drawn" (false switches the feature off whatever the scene says), a number is the most the renderer uses.
struct QualityLimits {
    // Post stack (the camera's PostProcess and its volumes, after they are blended).
    bool temporalAA = true;
    bool ssao = true;
    SsaoQuality ssaoQuality = SsaoQuality::Ultra;  // the most directions and steps of the ambient occlusion
    bool ssgi = true;                              // the screen-space global illumination
    SsgiQuality ssgiQuality = SsgiQuality::Ultra;  // its most slices and steps (ultra alone traces at full resolution)
    GatherQuality gather = GatherQuality::High;    // the screen-probe gather of SceneSettings.globalIllumination
    bool ssr =
        true;  // also the screen-space walk of the 3D water's mirror (Water.reflection): off, its mirror is the probes and the sky
    int ssrSteps =
        128;  // steps along a reflection ray (the effect's own range is 8..128; the water's walk takes at most 64 of them)
    bool sunShafts = true;
    bool depthOfField = true;
    bool depthOfFieldBokeh = true;  // false: the smooth blur, even where the scene asks for the bokeh discs
    bool motionBlur = true;
    int motionBlurSamples = 32;  // taps along the movement (the effect's own range is 4..32)
    // Shadows (SceneSettings, Light).
    int shadowCascades = 4;       // cascades of the directional light's map (1..4)
    int shadowAtlasSize = 8192;   // texels per side of the shadow atlas
    int shadowTileSize = 4096;    // texels per side of one shadow map a light asks for with Light.shadowResolution
    int shadowPageBudget = 3600;  // physical pages of the virtual shadow maps (SceneSettings.shadowPageBudget)
    bool softShadows = true;      // false: a PCSS light (Light.shadowFilter pcss) is drawn with the plain PCF filter
    bool localShadows = true;     // shadows of point and spot lights
    bool contactShadows = true;   // the screen-space contact shadows
    bool volumetricFog = true;    // SceneSettings.volumetricFog
    VolumetricQuality volumetricQuality = VolumetricQuality::High;
    // Level of detail and big worlds (M75).
    float lodDistanceScale =
        1.0f;  // >= 1: the distance a mesh or a LodGroup picks its level at is multiplied by it (levels switch sooner)
    float foliageDensity = 1.0f;   // 0..1: multiplies Foliage.density
    float foliageDistance = 1.0f;  // 0..1: multiplies Foliage.lodDistance, fadeStart and fadeEnd
    // What vegetation draws (M111.2, M111.2b): off = no vegetation effect on any mesh (no wind, no light through leaves), cheap = only the trunk
    // level of the wind of plants, full = also the branch and leaf levels and the light that passes through leaves (MeshRenderer.leafTransmission,
    // a model's `leaf` material block). A limit: a scene without such plants pays nothing under any value.
    VegetationQuality vegetationQuality = VegetationQuality::Full;
    // Layers of a Shells component (fur, grass over a surface; a later package reads it): multiplies its layer count, 0..1; 1 = every layer
    // the component asks for, the fewest layers the component allows at 0.
    float shellLayers = 1.0f;
    float terrainLodQuality =
        1.0f;  // 0..1: multiplies Terrain.lodQuality (the mesh density and the distances of the coarser rings)
    float waterDetail =
        1.0f;  // 0..1: the grid density of a 3D Water surface (vertices per wavelength) its vertex budget and how many waves its pixels sum (docs/rendering/RENDERING_3D_WATER.md)
    bool waterDepth =
        true;  // a 3D Water surface reads the scene depth (depth colour, refraction, shore foam, caustics); off = its look without depth
    // 2D lighting and global illumination.
    bool gi2d = true;  // GlobalIllumination2D
    GI2DQuality gi2dQuality = GI2DQuality::High;
    float gi2dResolutionScale = 1.0f;  // caps GlobalIllumination2D.resolutionScale (0.1..1)
    float lightScale = 1.0f;  // caps SceneSettings.lightScale, the size of the Light2D buffer as a share of the picture
    // Morph targets (M108).
    int maxActiveMorphTargets =
        64;  // morph targets blended per mesh per draw (1..64; a mesh may keep 256): the ones with the largest weights win
    // Skinning (M120.6a). A mesh whose vertices follow at most four joints is not affected.
    int maxSkinInfluences =
        8;  // joints a vertex blends: 8, or 4 (any value below 8), which keeps the heaviest four of a mesh with more
    // Animated crowds and far characters (M115.2, docs/animation/ANIMATION_3D.md, "Many characters of one model"). Distances are metres from the
    // rendering camera and the defaults are "never": 100000 m is past every world. An Animator with rateByDistance rebuilds its pose every step up to
    // animationFullRateDistance, every 2nd step up to animationBakedDistance and every 4th beyond it (time, events and the state machine always run);
    // the agents of a Crowd are skinned by their own up to animationFullRateDistance, play a baked clip up to animatedImpostorDistance and are cards
    // of the animated impostor atlas beyond it. maxCrowdAgents caps the agents one frame draws (the nearest stay) and bakedAnimationTexels the RGBA32F
    // texels (3 per bone per frame, 16 bytes each) of the baked clips of the renderer. It counts those palettes only (what a phone keeps once per
    // clip): the live copy of each frame an agent shows (about 128 bytes per joint, two 64-byte matrices, kept 8 frames after the last draw) is not in it.
    float animationFullRateDistance = 100000.0f;
    float animationBakedDistance = 100000.0f;
    float animatedImpostorDistance = 100000.0f;
    int maxCrowdAgents = 100000;
    int bakedAnimationTexels = 4 * 1024 * 1024;
    // Texture streaming (M128, docs/assets/ASSETS_STREAMING.md): caps the project's budget of render.textureStreaming, in MB.
    int textureBudgetMB = 65536;

    // Realtime global illumination (M73).
    int realtimeGiProbesPerFrame =
        32;                        // caps RealtimeGI/ProbeVolume.probesPerFrame (1..32): how fast the probes update
    int probeVolumeBlocks = 8192;  // ProbeVolume probes held on the GPU at once, at most (2048 on mobile and web)
    // Ray tracing (M79, docs/RAY_TRACING.md): what render.rayTracing may ask for. A preset only CAPS the project's setting, never turns it on:
    // a game whose `render.rayTracing.enabled` is false traces nothing under any preset, and an effect the game left off stays off. The
    // defaults are the loosest value, so `custom` and ultra leave the game's own setting as it is. A device that cannot trace rays is not
    // changed by any of these (nothing traces there).
    RtShadows rtShadows = RtShadows::Soft;  // the most the shadows may be traced: off, hard or soft
    bool rtAo = true;            // false: ray traced ambient occlusion is not drawn (the screen-space one stays)
    bool rtReflections = true;   // false: ray traced reflections are not drawn
    bool rtTranslucency = true;  // false: ray traced refraction through glass is not drawn
    RtGi rtGi = RtGi::PerPixel;  // the most global illumination may be traced: off, probes or perPixel
    int rtRaysPerPixel = kRtMaxRaysPerPixel;  // caps RayTracingSettings.raysPerPixel (1..16)

    bool operator==(const QualityLimits&) const = default;
};

// What a preset sets: the limits above and the upscaler setting (mode, quality, sharpness). "ultra" and "custom" are unlimited and set
// no upscaler: the game keeps its own, so their picture is the same bit for bit.
struct GraphicsPresetTable {
    QualityLimits limits;
    std::optional<UpscalerSettings> upscaler;
};
// The table of one preset (Custom: no limit, no upscaler). It never changes at run time; every limit is the value the preset wants,
// before the GPU's own caps (Renderer::resolve_graphics_preset).
const GraphicsPresetTable& graphics_preset_table(GraphicsPreset p);

// {knob: value}: every field of QualityLimits by its name, bools as booleans, the quality enums as their names ("low" .. "ultra"),
// numbers rounded to 3 decimals.
Json quality_limits_to_json(const QualityLimits& q);
// The knob names of quality_limits_to_json, in its order.
const std::vector<std::string>& quality_knob_names();
// The same knobs as numbers where a higher number is a higher quality (a bool is 0 or 1, an enum its index, lodDistanceScale is
// 1 / scale): what the monotony of the presets is checked with. Same order as quality_knob_names().
std::vector<double> quality_knob_levels(const QualityLimits& q);

// `s` as a graphics preset lets it be drawn: shadows, gi and raysPerPixel at most the limit's, an effect the limit switches off turned off.
// `enabled` and `maxInstances` are never touched, and nothing is turned on that `s` has off. With the default limits it returns `s`.
RayTracingSettings apply_quality_to_ray_tracing(const RayTracingSettings& s, const QualityLimits& q);

// One knob the GPU capped below what the preset wants.
struct QualityCap {
    std::string knob;    // a name of quality_knob_names()
    Json wanted;         // what the preset's table says
    Json effective;      // what the renderer uses on this GPU
    std::string reason;  // one sentence naming the backend or the missing capability (the status render.supports gives)
};

// A preset as the renderer applies it on this GPU.
struct QualityResolved {
    GraphicsPreset preset = GraphicsPreset::Custom;
    QualityLimits limits;  // the table's limits after the GPU's caps
    std::optional<UpscalerSettings> upscaler;
    std::vector<QualityCap> capped;
    bool gpu = true;  // false: no GPU (the headless backend): nothing is capped, and nothing is drawn
};

// `preset` with no GPU to cap it (the engine runs without graphics): the table as it is, `gpu` false.
QualityResolved resolve_graphics_preset_uncapped(GraphicsPreset preset);

}  // namespace fa::render
