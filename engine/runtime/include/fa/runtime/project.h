// Project file: <project>/factoria.json
//
// {
//   "format": "factoria.project/1",
//   "name": "Space Dodge",
//   "id": "com.example.spacedodge",          // reverse-DNS, used for mobile bundles
//   "version": "0.1.0",
//   "engine": "0.1",                          // engine version the game was made with
//   "mainScene": "scenes/main.scene.json",
//   "display": { "width": 1280, "height": 720, "scaleMode": "fit",   // fit | stretch | expand | pixel-perfect
//                "fullscreen": false, "vsync": true, "orientation": "landscape",
//                "pixelArt": false },
//   "physics": { "fixedHz": 60, "pixelsPerMeter": 100 },
//   "surfaces": { "tarmacRace": { "base": "asphalt", "grip": 1.1 } },   // ground surfaces: fa/scene/surface.h
//   "input": { "actions": { "jump": ["Space", "W"] }, "deadzone": 0.2 },   // deadzone: gamepad sticks and triggers; "schemes": key sets of local players
//   "platforms": ["windows", "macos", "linux", "ios", "android"],
//   "feedbackFile": "ENGINE_FEEDBACK.json",
//   "icon": "assets/icon.png",                // the game icon; export.<platform>.icon replaces it for one platform
//   "localization": { "defaultLanguage": "en", "languages": ["en", "es", "ja"],       // BCP 47 tags; locales/<language>.json
//                     "fallbackFonts": ["assets/fonts/NotoSansArabic-Regular.ttf"],   // fonts for what the main font lacks
//                     "languageFonts": { "zh-Hans": ["assets/fonts/NotoSansSC-Regular.ttf"] } },   // docs/LOCALIZATION.md
//   "text": { "colors": { "good": "#80dc80" }, "icons": { "fish": { "texture": "assets/atlas.png", "region": [0, 0, 32, 32] } },
//             "fonts": { "assets/fonts/Body.ttf": { "bold": "assets/fonts/Body-Bold.ttf" } } },   // rich text: fa/scene/rich_text.h
//   "plugins": { "example": { "path": "plugins/example", "platforms": ["windows"] } },   // native plugins: fa/runtime/plugins.h
//   "export": { ... }                         // per-platform export settings: fa/tooling/export_settings.h, docs/EXPORTING.md
// }
#pragma once

#include <map>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/build_info.h"
#include "fa/core/jobs.h"
#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/ui_tooltip.h"
#include "fa/render/texture_streaming_settings.h"
#include "fa/render/renderer.h"
#include "fa/render/graphics_preset.h"
#include "fa/render/dynamic_resolution.h"
#include "fa/render/framegen.h"
#include "fa/render/latency.h"
#include "fa/render/raytracing.h"
#include "fa/render/upscaler.h"

namespace fa {

inline constexpr const char* kProjectFileName = "factoria.json";
inline constexpr const char* kFeedbackFileName = "ENGINE_FEEDBACK.json";

// The asset type of a project file, from its name (case-insensitive): "texture" (.png .jpg .jpeg .tga .bmp), "audio" (.wav .ogg
// .mp3 .qoa), "font" (.ttf .otf), "mesh" (.obj .gltf .glb), "script" (.js), "scene" (.scene.json), "prefab" (.prefab.json),
// "material" (.material.json), "hdri" (.hdr or .exr, an equirectangular environment image: SceneSettings.environmentMap, never a texture), "geometryCache" (.fageo, an imported deforming mesh animation) or "other". The one classifier: assets.list, the Inspector's asset fields and the Project panel use it.
std::string asset_type_of(std::string_view path);

// One native plugin of "plugins" (fa/runtime/plugins.h, docs/EXTENDING.md "Native plugins").
struct PluginSettings {
    std::string name;  // the key: [a-z][a-z0-9_]*, the plugins.<name> of scripts and the prefix of its commands
    std::string path;  // its folder as written: project-relative or absolute, ${VAR} = an environment variable
    std::vector<std::string>
        platforms;  // the platforms it is built for; empty = the project's `platforms` (all five without)
    bool optional =
        false;  // the game runs without it: a missing build for this computer is a validate warning, not an error
};

// The "localization" section (docs/LOCALIZATION.md). No section = `languages` is empty = localization is off and the game behaves as
// before.
struct LocalizationSettings {
    std::string defaultLanguage;  // one of `languages`; the language of headless runs and the last fallback
    std::vector<std::string>
        languages;  // BCP 47 tags in the order language menus list them; each has locales/<tag>.json
    std::vector<std::string> fallbackFonts;  // project-relative .ttf/.otf for every language, after the main font
    std::map<std::string, std::vector<std::string>> languageFonts;  // per language: tried before fallbackFonts

    bool enabled() const { return !languages.empty(); }
    // The fonts a Text in `language` falls back to when its own font lacks a glyph: languageFonts[language] (else of its base
    // language: zh-Hans-CN -> zh-Hans -> zh), then fallbackFonts, without repeats. Parsed and stored here; fa_render uses it.
    std::vector<std::string> fallback_fonts_for(std::string_view language) const;
};

// One problem of the "localization" section, with the JSON pointer it is at ("/localization/languages/1").
struct LocalizationIssue {
    std::string pointer, message, hint;
};
struct LocalizationParse {
    LocalizationSettings settings;
    std::vector<LocalizationIssue> issues;    // every problem found; `settings` is only usable without any
    std::vector<LocalizationIssue> warnings;  // keys the engine does not know (a typo), with "did you mean"
    bool ok() const { return issues.empty(); }
};
// Reads the value of "localization" (null = the section is absent = off). Reports every mistake with its pointer, a fix and a
// "did you mean".
LocalizationParse parse_localization(const Json& section);

// "world": {"floatingOrigin": {...}} (docs/BIG_WORLDS_STREAMING.md, "Floating origin"): when the anchor (the camera or a named entity) is
// farther than `threshold` metres from the world origin, the engine moves the origin to the anchor, rounded to a multiple of
// `step`, and shifts every Transform by the opposite so nothing moves on screen, which keeps float precision at 100 km and more.
// Engine::Impl::auto_rebase_origin applies it after each fixed tick and `world.rebase` does the same on demand (engine_origin.cpp).
struct FloatingOriginSettings {
    bool enabled = false;
    double threshold = 2048.0;  // metres from the origin where a rebase happens; 16 .. 1e7
    // metres: the origin only moves in multiples of this, an integer power of two from 1 to 2^20 (a shift by one is exact in a float
    // at any distance, any other step would round), at most threshold. When the file leaves it out it is the largest power of two that
    // is at most min(256, threshold).
    double step = 256.0;
    std::string anchor = "camera";  // "camera" or "entity:<id of an entity>": what is measured from the origin
    bool operator==(const FloatingOriginSettings&) const = default;
};

struct ProjectSettings {
    std::string name = "Untitled";
    std::string id = "com.example.game";
    std::string version = "0.1.0";
    std::string engineVersion = engine_version();
    std::string mainScene = "scenes/main.scene.json";
    int width = 1280;
    int height = 720;
    ScaleMode scaleMode = ScaleMode::Fit;
    bool fullscreen = false;
    bool vsync = true;
    std::string orientation = "landscape";  // "landscape" | "portrait" | "any" (mobile)
    bool pixelArt = false;
    bool pauseOnSuspend =
        true;  // "pauseOnSuspend": freeze the game and the music while the app is in the background (docs/MOBILE.md, "Lifecycle")
    double fixedHz = 60.0;
    float pixelsPerMeter = 100.0f;
    // "render": {"interpolation", "interpolationSnapDistance"}: draw the pose between the last two fixed steps (docs/RENDERING.md,
    // "Render interpolation"); the Interpolation component overrides it per entity. Snap distance 0 = no limit.
    bool renderInterpolation = false;
    float renderInterpolationSnapDistance = 0.0f;
    // "render": {"upscaler": {"mode", "quality", "sharpness", "rayReconstruction"}} (M76, docs/UPSCALING.md): the upscaler a run starts with; scripts change it with
    // window.upscaler. The renderer draws "stretch", "spatial", "temporal" and "metalfx" (Apple, Metal only), and (M78) "dlss", "xess" and "fsr" (the vendor SDKs, Windows only, installed by `factoria setup`): where a mode is not available the next best draws and effectiveMode says which.
    render::UpscalerSettings upscaler;
    // "render": {"latency": {"mode", "boost"}} (M78, docs/LATENCY.md): the low-latency path a run starts with (off, auto, reflex, antilag2, xell);
    // the command render.latency changes it at run time. Off (the default) is the loop of every earlier version.
    render::LatencySettings latency;
    // "render": {"frameGeneration": {"mode", "minBaseFps"}} (M78, docs/FRAME_GENERATION.md): the frame generation a run starts with (off, auto, dlss,
    // fsr, xess); the command render.frame_generation changes it at run time (a provider needs the start of the run: the swapchain is made then).
    // Off (the default) is the swapchain of every earlier version.
    render::FrameGenSettings frameGeneration;
    // "render": {"rayTracing": {"enabled", "shadows", "ao", "reflections", "translucency", "gi", "raysPerPixel", "maxInstances", "lightRays",
    // "maxCustomMaterials", "glassLayers",
    // "localShadows"}} (M79, docs/RAY_TRACING.md): the ray traced effects a run asks for. Off (the default) is the renderer of every earlier version and costs
    // nothing. The renderer reads them where the GPU can trace rays (the command render.ray_tracing changes them at run time).
    render::RayTracingSettings rayTracing;
    // "render": {"pathTracer": {"enabled", "maxBounces", "samplesPerFrame", "maxSamples", "fireflyClamp", "lights", "seed"}} (M79,
    // docs/design/ARCHITECTURE_RT_PATHTRACER.md): the path-traced reference picture that replaces the lit colour of the main camera.
    // Off (the default) costs nothing; the command render.path_tracer changes it at run time, render.pathtrace writes a converged image.
    render::PathTracerSettings pathTracer;
    // "render": {"dynamicResolution": {"enabled", "targetMs", "minScale", "maxScale"}} (M76-P6c, docs/UPSCALING.md, "Dynamic resolution"): the render
    // scale follows the frame time. Off (the default) draws at the fixed render scale.
    render::DynamicResolutionSettings dynamicResolution;
    // "render": {"lowRes": {"enabled", "width", "height", "scaling", "filter", "pixelAspect", "hud"}} (M80.1, docs/UPSCALING.md, "Low-resolution
    // rendering"): draw the game at a fixed console-like size and scale it to the window by whole pixels. Off (the default) draws as before and
    // allocates nothing; scripts change it with window.lowRes.
    render::LowResSettings lowRes;
    // "render": {"screen": {"mode": "none"|"crt"|"lcd"|"composite"|"vhs"|"text", "crt": {...}, "lcd": {...}, "composite": {...}, "vhs": {...}, "text": {...}}} (M80.3,
    // docs/rendering/RENDERING_SCREENS.md): show the picture the way an old display would, in one output-size pass at the end of the frame. "none"
    // (the default) adds no pass and allocates nothing; scripts change it with window.screen.
    render::ScreenSettings screen;
    // "render": {"textureStreaming": {"enabled", "budgetMB", "mobileBudgetMB", "webBudgetMB"}} (M128,
    // docs/assets/ASSETS_STREAMING.md): textures keep on the GPU the mip levels the picture needs, within a budget. Off
    // (the default) loads every texture whole, as every earlier version.
    render::TextureStreamingSettings textureStreaming;
    // "render": {"graphicsPreset": "high"} (M76-P6a, docs/UPSCALING_PRESETS.md "Graphics presets"): the preset a run starts with. custom (default) = none.
    render::GraphicsPreset graphicsPreset = render::GraphicsPreset::Custom;
    // "render": {"backend": "vulkan"} (M77-P9a, docs/RENDERING.md, "Choosing the GPU backend"): the GPU backend the
    // game asks for, as a gpu_backend_name: "auto" (default) or "gl", "gles3", "webgl2", "d3d11", "metal", "d3d12",
    // "vulkan". load_project checks the spelling only; whether this binary has it is decided at start
    // (choose_gpu_backend, fa/runtime/gpu_backend_choice.h).
    std::string renderBackend = "auto";
    // "render": {"asyncCompute": false} / {"multiThreadRecording": false} (M77-P10d, docs/RENDERING.md, "Async compute
    // and multi-thread recording"): turn off the HiZ reduce on the compute queue or the shadow recording on job threads
    // of D3D12 and Vulkan (render::RendererDesc). Both on by default; other backends ignore them. The image is the
    // same.
    bool renderAsyncCompute = true;
    bool renderMultiThreadRecording = true;
    // "render": {"meshClusters": true} (M129.2 and M129.3, docs/assets/ASSETS_MESH_CLUSTERS.md): export and import make
    // the cluster files of dense static models, and with gpuDriven the GPU chooses and draws their clusters. Off by
    // default. meshClusterError: how far from the whole mesh the chosen clusters may be on screen, in pixels.
    bool renderMeshClusters = false;
    float renderMeshClusterError = 1.0f;
    // "render": {"meshClusterRayDetail": 0.05} (M129.4b2): under meshClusters, the share of a clustered model's triangles
    // that ray tracing traces at most (0.001 to 1: the whole mesh).
    float renderMeshClusterRayDetail = 0.05f;
    // "render": {"displacementTriangles", "displacementFallbackTriangles"} (M129.5a,
    // docs/assets/ASSETS_DISPLACEMENT.md): the most triangles a displaced mesh is subdivided to, and the most it is drawn
    // with without clusters.
    int renderDisplacementTriangles = 4'000'000;
    int renderDisplacementFallbackTriangles = 200'000;
    // "render": {"terrainDisplacementTriangles": 500000} (docs/BIG_WORLDS_RELIEF.md): the most triangles the
    // finer grids of a Terrain with displacement draw; 0 = no terrain relief.
    int renderTerrainDisplacementTriangles = 500'000;
    // "render": {"meshClusterBudget": 512} (M129.4a): the GPU memory the clusters share, in MB, 16 to 2047; 0 (unwritten)
    // is the platform's: 512, and 256 on Android and iOS.
    int renderMeshClusterBudget = 0;
    // "render": {"clusterVisibility": "auto"} (M129.3): whether the clusters of an opaque mesh are drawn as ids first and
    // their materials evaluated once per pixel after. "auto" (the default) does it where it was measured to be faster,
    // "on" asks for it (the same places: elsewhere the clusters are drawn forward), "off" never.
    std::string renderClusterVisibility = "auto";
    // "render": {"gpuDriven": true} (M129.1b, docs/design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md): the static opaque meshes
    // are culled and drawn by the GPU. Off by default; where the backend cannot, the CPU path draws.
    bool renderGpuDriven = false;
    // "importLimits": {"maxImagePixels", "maxLayers", ...} (docs/assets/ASSETS_IMPORT.md, "Import limits"): the size limits the importers and decoders check
    // before they allocate. The defaults are the ImportLimits defaults; the tools pass these to the importers.
    ImportLimits importLimits;
    FloatingOriginSettings floatingOrigin;  // "world": {"floatingOrigin": {"enabled", "threshold", "step", "anchor"}}
    // "surfaces": the ground surfaces the game changes or adds, checked by load_project; surface_table() of
    // fa/scene/surface.h gives the table.
    Json surfaces = Json::object();
    Json inputActions = Json::object();
    Json inputSchemes = Json::
        object();  // "input.schemes": the key sets local players can use (Input::set_key_schemes checks them at start)
    bool uiMirrorRtl =
        true;  // "ui": {"mirrorRtl"}: mirror the screen-space UI in a right-to-left language (ui.mirrorRtl)
    std::string uiVirtualKeyboard = "headset";  // "ui": {"virtualKeyboard"}: headset | gamepad | always | off
    float uiScale = 1.0f;  // "ui": {"scale"}: the interface scale a run starts with (ui.scale, 0.5 .. 3; ui_rect.h)
    UiTooltipSettings
        uiTooltip;  // "ui": {"tooltipDelay", "tooltipOnTouch", "tooltip"}: when a tooltip shows and how it looks (ui_tooltip.h)
    double inputDeadzone =
        0.2;  // gamepad sticks (radial) and triggers; 0 <= value < 1 (see Input::set_gamepad_deadzone)
    std::vector<std::string> platforms;
    std::string feedbackFile = kFeedbackFileName;
    std::string icon;  // "icon": project-relative path of the game icon (a square PNG/JPG); "" = none
    std::vector<PluginSettings> plugins;  // "plugins", sorted by name
    LocalizationSettings localization;    // "localization": languages and fonts; off when the section is absent
    // "runtime": {"jobThreads"}: worker threads of the job system (fa/core/jobs.h). Unset = "auto"; the FA_JOB_THREADS
    // environment variable and EngineConfig::jobThreads override it.
    jobs::Settings jobThreads;
    bool jobThreadsSet = false;
    // "runtime": {"loadBudgetMs", "uploadBudgetMB"}: what a frame of a game with a window may spend on background loading
    // (the main thread's share: taking finished files and uploading them; docs/PERFORMANCE.md, "Background loading").
    double loadBudgetMs = 4.0;
    double uploadBudgetMB = 16.0;
    // "runtime": {"rewind": {"seconds", "every", "memoryMB"}} (docs/REWIND.md): the past a running game keeps to go back
    // to. `present` also asks the web and phones for script memory that snapshots can copy.
    struct RewindSettings {
        bool present = false;
        double seconds = 0.0;     // 0: no ring, and then nothing is captured unless play.snapshot asks
        int every = 30;           // fixed steps between two captures of the ring
        double memoryMB = 128.0;  // what the ring may hold; the oldest goes first
    };
    RewindSettings rewind;
    // "xr": the headset (docs/XR.md).
    struct XrSettings {
        std::string start = "off";   // "off", "auto" (when a runtime with a headset answers) or "required"
        bool pauseUnfocused = true;  // the game clock stands still while a headset is on and the game is not focused
        bool handsAsControllers = true;  // a tracked hand's pinch is the trigger and its fist the grip
        bool eyeGaze = false;            // ask the headset where the eyes look (the player is asked for permission)
        bool room = false;            // the game uses the player's room: what it needs for that is asked and declared
        bool anchors = false;         // the game keeps anchors (game.xr.anchors): asked and declared like the room
        bool depth = false;           // real things hide virtual ones: their depth is asked and declared likewise
        bool light = false;           // the room's light lights the scene: a browser is asked for its estimate
        std::string stereo = "auto";  // "auto", "onePass" or "twoPass": how the two eyes are drawn (docs/design/XR.md)
        int msaa = 1;                 // 1, 2 or 4: samples per pixel of the eyes' images
        double renderScale = 1.0;     // 0.5 to 1.5: the eyes' images, against the size the headset recommends
        std::string foveation = "off";    // "off", "low", "medium", "high" or "dynamic" (follows the GPU's load)
        std::string depthLayer = "auto";  // "auto", "off" or "prepass": the depth handed to the headset (docs/XR.md)
        double refreshRate = 0.0;         // display refreshes per second asked of the headset; 0 leaves its own
        std::string cpuLevel;             // "powerSavings", "sustainedLow", "sustainedHigh" or "boost"; "" leaves the
        std::string gpuLevel;             // headset's own choice
    };
    XrSettings xr;
    // "net": {"server": {...}} (docs/EXPORTING.md, "A server of its own"): what a player started as a server hosts
    // with. The keys are net.host's, plus "scene" (the scene the server runs). Null without the section.
    Json netServer;
    // "runtime": {"scriptClock": "frame" | "fixed"}: when script timers and tweens advance.
    bool scriptClockFixed = false;
    // "runtime": {"scriptMemoryMB", "scriptFrameBudgetMs"}: each a number or {"default": n, "<platform>": n}. load_project only
    // checks them; the script system resolves the value for its platform from `raw` (fa/script/script_budget.h).
    // "budgets": {"textureMemoryMB", ...} (project_budget_keys()): each a number or {"default": n, "<platform>": n}. load_project
    // only checks them; assets.optimize_report resolves them per platform from `raw` (resolve_per_platform_number).
    Json raw;  // the whole file, for fields the engine does not model yet

    // The icon file the window of THIS platform shows: `export.<platform>.icon` of the file (windows | macos | linux |
    // android | ios, the platform the engine was built for), else `icon`. "" = none. Lenient: a value of the wrong type
    // counts as unset (`factoria validate` reports it).
    std::string window_icon() const;
    // The platforms `plugin` is built for: its own `platforms`, else the project's, else all five.
    std::vector<std::string> plugin_platforms(const PluginSettings& plugin) const;

    Json to_json() const;
    // to_json() with storage.encryptionSecret replaced by "(hidden)": what project.info and `game.project` show, so the secret never
    // reaches a log, an AI client or a script that prints the settings. The running engine reads the secret itself.
    Json to_json_redacted() const;
};

// Loads <dir>/factoria.json (lenient, with defaults). Errors name the field.
Result<ProjectSettings> load_project(std::string_view projectDir);
Result<void> save_project(std::string_view projectDir, const ProjectSettings& settings);
// Walks up from `startDir` looking for factoria.json ("" if none).
std::string find_project_root(std::string_view startDir);
Json project_json_schema();

// The platform this engine was built for: "windows", "macos", "linux", "android", "ios" or "web".
const char* runtime_platform();
// The platform names (windows, macos, linux, ios, android, web), in that order.
const std::vector<std::string>& platform_names();

// One key of the "budgets" object of factoria.json: a number, or {"default": n, "<platform>": n} (docs/performance/PERFORMANCE_BUDGETS.md).
struct BudgetKey {
    const char* name;
    double lo, hi;  // the accepted range
    double example;
    const char* unit;
    const char* doc;
};
const std::vector<BudgetKey>& project_budget_keys();

// scaleMode spellings: "fit" | "stretch" | "expand" | "pixel-perfect" (parsing is case-insensitive and also
// accepts "pixelPerfect" / "pixel_perfect"). scale_mode_name returns the canonical spelling.
const char* scale_mode_name(ScaleMode mode);
bool parse_scale_mode(std::string_view text, ScaleMode& out);

}  // namespace fa
