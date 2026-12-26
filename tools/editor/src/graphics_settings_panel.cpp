// The Graphics settings window (Panels > Graphics): the project's graphics preset, upscaler, dynamic resolution, low latency, frame
// generation, ray tracing, path tracer, low resolution and display screen, the keys `render.graphicsPreset`, `render.upscaler` {mode, quality, sharpness}, `render.dynamicResolution` {enabled, targetMs,
// minScale, maxScale} (M76, docs/UPSCALING.md), `render.latency` {mode, boost} (M78, docs/LATENCY.md) and `render.frameGeneration` {mode,
// minBaseFps} (M78, docs/FRAME_GENERATION.md), `render.rayTracing` and `render.pathTracer` (M79, docs/RAY_TRACING.md), `render.lowRes` and `render.screen` (M80,
// docs/rendering/RENDERING_SCREENS.md) of factoria.json. It
// edits a working copy: Save writes only those nine keys (fa/tooling/graphics_settings.h, validated by the engine's own parsers),
// Revert reads the file again. It does not preview: the editor has no render-settings preview toggle, and what a mode or a
// preset looks like is seen by playing the project (Play) after Save, or by the player's own menu.
#include <algorithm>
#include <cmath>
#include <functional>

#include "editor_internal.h"
#include "fa/tooling/graphics_settings.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace {

// How often the window asks the renderer's render.supports table again while it is open.
constexpr double kGraphicsSupportRefreshS = 10.0;

void gfx_tip(const char* text) {
    if (!ImGui::BeginItemTooltip()) return;
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.0f);
    ImGui::TextUnformatted(text);
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

// The tooltip of a widget that may be disabled (BeginItemTooltip stays silent on a disabled item).
void gfx_tip_always(const char* text) {
    if (!ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip) ||
        !ImGui::BeginTooltip())
        return;
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.0f);
    ImGui::TextUnformatted(text);
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

// A combo over `values`; true when the choice changed.
bool gfx_combo(const char* label, std::string& value, const std::vector<std::string>& values, const char* tip,
               const std::string& trackId, const std::function<void(const std::string&)>& track) {
    bool changed = false;
    const bool open = ImGui::BeginCombo(label, value.c_str());
    track(trackId);
    if (open) {
        for (const std::string& v : values) {
            if (ImGui::Selectable(v.c_str(), v == value)) {
                value = v;
                changed = true;
            }
            track(trackId + ":" + v);
        }
        ImGui::EndCombo();
    }
    gfx_tip(tip);
    return changed;
}

// What the renderer says of one low-latency mode (the rows reflex, antilag2 and xell of render.supports): usable here, or the reason
// it is not. off and auto are always usable (auto falls back to the engine's own pacing). Without a report (no renderer to ask) the
// SDK modes are not usable, with that as the reason; a report without the row (an older engine) leaves the mode usable.
struct LatencyRow {
    bool usable = true;
    std::string why;
};

LatencyRow latency_row(const Json& report, const std::string& mode) {
    LatencyRow r;
    if (mode == "off" || mode == "auto") return r;
    const auto features = report.is_object() ? report.find("features") : report.end();
    if (features == report.end() || !features->is_array()) {
        r.usable = false;
        r.why = "The editor has no GPU to ask whether this mode can run here.";
        return r;
    }
    for (const Json& f : *features) {
        if (!f.is_object() || f.value("name", std::string()) != mode) continue;
        r.usable = f.value("supported", false);
        if (!r.usable) r.why = f.value("status", std::string("not available here"));
        return r;
    }
    return r;
}

// The line under the latency mode: what the chosen mode does on this machine (from the renderer's own table).
std::string latency_line(const std::string& mode, const Json& report) {
    if (mode == "off") return "Off: the loop is the one of a game without this setting; nothing is paced.";
    if (mode == "auto") {
        std::string usable;
        for (const char* sdk : {"reflex", "antilag2", "xell"})
            if (latency_row(report, sdk).usable) usable += (usable.empty() ? "" : ", ") + std::string(sdk);
        if (usable.empty())
            return "Auto: no vendor SDK can run on this machine, so a run uses the engine's own pacing (a game window, "
                   "vsync on).";
        return "Auto: the SDK of the GPU's maker when it can run (usable on this machine: " + usable +
               "), else the engine's own pacing.";
    }
    const LatencyRow row = latency_row(report, mode);
    if (row.usable) return "Usable on this machine: a run of the game uses " + mode + ".";
    return "Not usable on this machine: " + row.why + " A run of the game uses the engine's own pacing instead.";
}

// The "Low latency" group (render.latency, docs/LATENCY.md): the mode combo with each mode the renderer cannot run greyed out and its
// reason as the tooltip, the boost checkbox for the modes that have one, and the line that says what the mode does here. It edits `g`
// only; `support` is the renderer's render.supports report. Returns that line (the autotest reads it).
std::string draw_latency_group(GraphicsSettings& g, const Json& support,
                               const std::function<void(const std::string&, bool)>& track,
                               const std::function<void(const char*)>& show_problem) {
    ImGui::SeparatorText("Low latency");
    const bool open = ImGui::BeginCombo("Mode##latency", g.latencyMode.c_str());
    track("gfx:latMode", true);
    if (open) {
        for (const std::string& m : latency_modes()) {
            const LatencyRow row = latency_row(support, m);
            ImGui::BeginDisabled(!row.usable);
            if (ImGui::Selectable(m.c_str(), m == g.latencyMode)) {
                g.latencyMode = m;
                if (!latency_mode_has_boost(m)) g.latencyBoost = false;  // a switch the mode does not have is not kept
            }
            ImGui::EndDisabled();
            track("gfx:latMode:" + m, row.usable);
            if (!row.usable) gfx_tip_always(row.why.c_str());
        }
        ImGui::EndCombo();
    }
    gfx_tip(
        "render.latency.mode. off (the default) paces nothing. auto takes the SDK of the GPU's maker when it can run "
        "(AMD Anti-Lag 2, Intel XeLL, NVIDIA Reflex), else the engine's own pacing. reflex, antilag2 and xell name "
        "one SDK; a mode this machine cannot run is greyed out (hover it for the reason) and a run falls back to "
        "the engine's own pacing. Only a run of the game paces: the editor's own viewport never does.");
    show_problem("/render/latency/mode");
    const bool hasBoost = latency_mode_has_boost(g.latencyMode);
    ImGui::BeginDisabled(!hasBoost);
    ImGui::Checkbox("Boost", &g.latencyBoost);
    track("gfx:latBoost", hasBoost);
    ImGui::EndDisabled();
    gfx_tip("render.latency.boost. Keeps the GPU clocks up while the game waits, for less latency at more power "
            "(Reflex and "
            "XeLL). Anti-Lag 2, the engine's own pacing and off have no such switch, so it is greyed out for them.");
    show_problem("/render/latency/boost");
    const std::string line = latency_line(g.latencyMode, support);
    const bool warn = g.latencyMode != "off" && g.latencyMode != "auto" && !latency_row(support, g.latencyMode).usable;
    ImGui::PushStyleColor(ImGuiCol_Text, warn ? kStatusWarn : ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
    ImGui::TextWrapped("%s", line.c_str());
    ImGui::PopStyleColor();
    return line;
}

// What the "Frame generation" group shows, for the autotest: the sentence under the mode, the latency advice (empty when none) and the
// line of the engine's own readout.
struct FrameGenLines {
    std::string describe, hint, state;
};

// The "Frame generation" group (render.frameGeneration, docs/FRAME_GENERATION.md): the mode combo with each SDK mode the renderer cannot
// run greyed out and its reason as the tooltip, the minimum base frame rate, the sentence that says what the mode does here, the advice for
// a low-latency mode when it is missing, and the one-line state of the engine's readout (`readout`: Engine::profile_frame_generation()). It
// edits `g` only; `support` is the renderer's render.supports report.
FrameGenLines draw_frame_gen_group(GraphicsSettings& g, const Json& support, const Json& readout,
                                   const std::function<void(const std::string&, bool)>& track,
                                   const std::function<void(const char*)>& show_problem) {
    FrameGenLines out;
    ImGui::SeparatorText("Frame generation");
    const bool open = ImGui::BeginCombo("Mode##framegen", g.frameGenMode.c_str());
    track("gfx:fgMode", true);
    if (open) {
        for (const std::string& m : frame_gen_modes()) {
            const FrameGenModeSupport row = frame_gen_mode_support(support, m);
            ImGui::BeginDisabled(!row.usable);
            if (ImGui::Selectable(m.c_str(), m == g.frameGenMode)) g.frameGenMode = m;
            ImGui::EndDisabled();
            track("gfx:fgMode:" + m, row.usable);
            if (!row.usable) gfx_tip_always(row.why.c_str());
        }
        ImGui::EndCombo();
    }
    gfx_tip(
        "render.frameGeneration.mode. off (the default) loads no SDK. auto takes the SDK of the GPU's maker when it "
        "can run "
        "(NVIDIA DLSS, AMD FSR 3, Intel XeSS). dlss, fsr and xess name one SDK; a mode this machine cannot run is "
        "greyed "
        "out (hover it for the reason) and a run shows the rendered frames only. A generated frame sits between two "
        "rendered "
        "ones, so the display shows more frames than the game renders. It runs only in a game window on Direct3D 12 or "
        "Vulkan with the temporal upscaler (a render scale below 1), and a provider takes part in making the window, "
        "so "
        "it is chosen when the game starts. The editor's own viewport never generates.");
    show_problem("/render/frameGeneration/mode");
    const bool on = g.frameGenMode != "off";
    ImGui::BeginDisabled(!on);
    int minFps = g.frameGenMinBaseFps;
    if (ImGui::SliderInt("Minimum base fps##framegen", &minFps, 0, 240, minFps == 0 ? "never switch off" : "%d fps"))
        g.frameGenMinBaseFps = minFps;
    track("gfx:fgMinFps", on);
    ImGui::EndDisabled();
    gfx_tip(
        "render.frameGeneration.minBaseFps (0 to 1000; Ctrl+click types a number). The frame rate the game renders at, "
        "generated frames not counted, below which generation switches off: a generated frame between two slow ones "
        "adds delay and shows artefacts. It comes back at 10% above. 0 never switches off.");
    show_problem("/render/frameGeneration/minBaseFps");
    out.describe = frame_gen_describe(g, support);
    const bool warn = on && g.frameGenMode != "auto" && !frame_gen_mode_support(support, g.frameGenMode).usable;
    ImGui::PushStyleColor(ImGuiCol_Text, warn ? kStatusWarn : ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
    ImGui::TextWrapped("%s", out.describe.c_str());
    ImGui::PopStyleColor();
    out.hint = frame_gen_latency_hint(g);
    if (!out.hint.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kStatusWarn);
        ImGui::TextWrapped("%s", out.hint.c_str());
        ImGui::PopStyleColor();
    }
    out.state = frame_gen_state_line(readout, g.frameGenMinBaseFps);
    ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
    ImGui::TextWrapped("Now, in the editor: %s", out.state.c_str());
    ImGui::PopStyleColor();
    gfx_tip(
        "The engine's own readout (the Profiler window shows the same line): base frame rate, presented frame rate and "
        "generated frames while a provider runs, or why none does. The editor's own loop never generates, so a game "
        "window (factoria run, an export) is where it shows numbers.");
    return out;
}

// The doc string of one key of a command's input schema: the documentation of the field, which is the tooltip of its widget (the
// settings of render.ray_tracing and render.path_tracer are documented once, in those commands).
std::string command_field_doc(const CommandRegistry& commands, const char* command, const char* key) {
    const CommandInfo* info = commands.info(command);
    if (info && info->inputSchema.is_object()) {
        const auto props = info->inputSchema.find("properties");
        if (props != info->inputSchema.end() && props->is_object()) {
            const auto field = props->find(key);
            if (field != props->end() && field->is_object())
                if (const auto d = field->find("description"); d != field->end() && d->is_string())
                    return d->get<std::string>();
        }
    }
    return std::string(command) + " `" + key + "`.";
}

// What the "Ray tracing" group shows, for the autotest: the line about this machine, the note that this window cannot show the effect (empty
// when the device traces) and the line about the graphics preset's caps (empty when none).
struct RayTracingLines {
    std::string device, cannotShow, presetNote;
};

// The "Ray tracing" and "Path tracer" groups (render.rayTracing and render.pathTracer, docs/RAY_TRACING.md): whether this machine's
// renderer traces rays, with the reason when it does not (the row `raytracing` of render.supports), and the settings themselves. The
// controls are editable on every device: a project is written for the players' machines, and which backend a player runs is the player's
// choice (graphics.backend, FA_GPU_BACKEND), so the project file cannot say whether its game will trace (the editor on Windows draws with
// Direct3D 11 while the game may ship d3d12 or vulkan). A device that cannot trace only adds a note: the change is saved, this window
// cannot show it. Every tooltip is the doc string of the field in render.ray_tracing or render.path_tracer. It edits `g` only; `support`
// is the renderer's render.supports report.
RayTracingLines draw_ray_tracing_groups(GraphicsSettings& g, const Json& support, const CommandRegistry& commands,
                                        const std::function<void(const std::string&, bool)>& track,
                                        const std::function<void(const char*)>& show_problem) {
    RayTracingLines out;
    const RayTracingSupport device = ray_tracing_support(support);
    const auto rt_doc = [&](const char* key) { return command_field_doc(commands, "render.ray_tracing", key); };
    const auto pt_doc = [&](const char* key) { return command_field_doc(commands, "render.path_tracer", key); };
    render::RayTracingSettings& rt = g.rayTracing;
    ImGui::SeparatorText("Ray tracing");
    out.device = device.usable ? std::string("This machine can trace rays (render.supports raytracing).")
                               : "This machine cannot trace rays: " + device.why;
    ImGui::PushStyleColor(ImGuiCol_Text, device.usable ? ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled) : kStatusWarn);
    ImGui::TextWrapped("%s", out.device.c_str());
    ImGui::PopStyleColor();
    if (!device.usable) {
        out.cannotShow =
            "This window cannot show the effect, but the settings below are saved in factoria.json: a run on a machine "
            "that traces uses them.";
        ImGui::TextWrapped("%s", out.cannotShow.c_str());
    }
    ImGui::Checkbox("Enabled##rt", &rt.enabled);
    track("gfx:rtEnabled", true);
    gfx_tip_always(rt_doc("enabled").c_str());
    show_problem("/render/rayTracing/enabled");
    ImGui::BeginDisabled(!rt.enabled);
    {
        const bool open = ImGui::BeginCombo("Shadows##rt", std::string(render::rt_shadows_name(rt.shadows)).c_str());
        track("gfx:rtShadows", rt.enabled);
        if (open) {
            for (int i = 0; i < render::kRtShadowsCount; ++i) {
                const std::string name(render::kRtShadowsNames[std::size_t(i)]);
                if (ImGui::Selectable(name.c_str(), int(rt.shadows) == i)) rt.shadows = render::RtShadows(i);
                track("gfx:rtShadows:" + name, true);
            }
            ImGui::EndCombo();
        }
        gfx_tip_always(rt_doc("shadows").c_str());
        show_problem("/render/rayTracing/shadows");
    }
    ImGui::Checkbox("Ambient occlusion##rt", &rt.ao);
    track("gfx:rtAo", rt.enabled);
    gfx_tip_always(rt_doc("ao").c_str());
    ImGui::Checkbox("Reflections##rt", &rt.reflections);
    track("gfx:rtReflections", rt.enabled);
    gfx_tip_always(rt_doc("reflections").c_str());
    ImGui::Checkbox("Translucency##rt", &rt.translucency);
    track("gfx:rtTranslucency", rt.enabled);
    gfx_tip_always(rt_doc("translucency").c_str());
    {
        const bool open = ImGui::BeginCombo("Global illumination##rt", std::string(render::rt_gi_name(rt.gi)).c_str());
        track("gfx:rtGi", rt.enabled);
        if (open) {
            for (int i = 0; i < render::kRtGiCount; ++i) {
                const std::string name(render::kRtGiNames[std::size_t(i)]);
                if (ImGui::Selectable(name.c_str(), int(rt.gi) == i)) rt.gi = render::RtGi(i);
                track("gfx:rtGi:" + name, true);
            }
            ImGui::EndCombo();
        }
        gfx_tip_always(rt_doc("gi").c_str());
        show_problem("/render/rayTracing/gi");
    }
    int rays = rt.raysPerPixel;
    if (ImGui::SliderInt("Rays per pixel##rt", &rays, render::kRtMinRaysPerPixel, render::kRtMaxRaysPerPixel))
        rt.raysPerPixel = rays;
    track("gfx:rtRays", rt.enabled);
    gfx_tip_always(rt_doc("raysPerPixel").c_str());
    show_problem("/render/rayTracing/raysPerPixel");
    ImGui::EndDisabled();
    out.presetNote = ray_tracing_preset_note(g);
    if (!out.presetNote.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kStatusWarn);
        ImGui::TextWrapped("%s", out.presetNote.c_str());
        ImGui::PopStyleColor();
    }

    ImGui::SeparatorText("Path tracer");
    render::PathTracerSettings& pt = g.pathTracer;
    ImGui::Checkbox("Enabled##pt", &pt.enabled);
    track("gfx:ptEnabled", true);
    gfx_tip_always(pt_doc("enabled").c_str());
    show_problem("/render/pathTracer/enabled");
    ImGui::BeginDisabled(!pt.enabled);
    int perFrame = pt.samplesPerFrame;
    if (ImGui::SliderInt("Samples per frame##pt", &perFrame, render::kPtMinSamplesPerFrame,
                         render::kPtMaxSamplesPerFrame))
        pt.samplesPerFrame = perFrame;
    track("gfx:ptSamplesPerFrame", pt.enabled);
    gfx_tip_always(pt_doc("samplesPerFrame").c_str());
    show_problem("/render/pathTracer/samplesPerFrame");
    int maxSamples = pt.maxSamples;
    if (ImGui::InputInt("Samples to accumulate##pt", &maxSamples, 16, 256))
        pt.maxSamples = std::max(0, std::min(maxSamples, render::kPtMaxMaxSamples));
    track("gfx:ptMaxSamples", pt.enabled);
    gfx_tip_always(pt_doc("maxSamples").c_str());
    show_problem("/render/pathTracer/maxSamples");
    ImGui::EndDisabled();
    ImGui::TextDisabled("A reference picture, not a game mode. 0 samples to accumulate: it never stops.");
    return out;
}

// What the renderer says of one display screen mode (the row `screen.<mode>` of render.supports). A report with no such row (an older engine,
// or no renderer to ask) says nothing against the mode: the editor never refuses a project setting, it only notes what this machine does.
std::string screen_support_note(const Json& report, const std::string& mode) {
    if (mode == "none") return {};
    const auto features = report.is_object() ? report.find("features") : report.end();
    if (features == report.end() || !features->is_array()) return {};
    for (const Json& f : *features) {
        if (!f.is_object() || f.value("name", std::string()) != "screen." + mode) continue;
        if (f.value("supported", false)) return {};
        return "This machine's renderer cannot draw the " + mode +
               " screen: " + f.value("status", std::string("not available here")) +
               " The setting is saved; a run on a machine that can draw it uses it.";
    }
    return {};
}

// The names of the screen modes the combo offers: the engine's own list (fa/render/screen.h), so a mode the engine gains shows up here.
std::vector<std::string> screen_mode_list() {
    std::vector<std::string> out;
    for (const std::string_view m : render::kScreenModeNames) out.emplace_back(m);
    return out;
}

// The "Low resolution" and "Display screen" groups (render.lowRes and render.screen, docs/UPSCALING.md "Low-resolution rendering" and
// docs/rendering/RENDERING_SCREENS.md): the fixed console-like size the game is drawn at and how it is scaled, then the display it is shown on
// (a CRT, an LCD, a composite signal, a VHS tape) with the settings of the chosen mode only. Like the ray tracing groups they stay editable on
// every machine and add a note when this renderer cannot draw a mode. It edits `g` only; returns the note about the chosen screen mode (the
// autotest reads it).
std::string draw_retro_groups(GraphicsSettings& g, const Json& support,
                              const std::function<void(const std::string&, bool)>& track,
                              const std::function<void(const char*)>& show_problem) {
    render::LowResSettings& lr = g.lowRes;
    ImGui::SeparatorText("Low resolution");
    ImGui::Checkbox("Enabled##lowres", &lr.enabled);
    track("gfx:lrEnabled", true);
    gfx_tip_always("render.lowRes.enabled. Draws the game at the fixed size below (a console-like 320x240, say) "
                   "whatever the window is, then "
                   "scales it to the window. Off (the default) draws at the window's size.");
    show_problem("/render/lowRes/enabled");
    ImGui::BeginDisabled(!lr.enabled);
    int width = lr.width, height = lr.height;
    if (ImGui::InputInt("Width##lowres", &width, 8, 64))
        lr.width = std::max(render::kLowResMinSize, std::min(width, render::kLowResMaxSize));
    track("gfx:lrWidth", lr.enabled);
    gfx_tip_always("render.lowRes.width, 8 to 4096. The picture's width in pixels.");
    show_problem("/render/lowRes/width");
    if (ImGui::InputInt("Height##lowres", &height, 8, 64))
        lr.height = std::max(render::kLowResMinSize, std::min(height, render::kLowResMaxSize));
    track("gfx:lrHeight", lr.enabled);
    gfx_tip_always("render.lowRes.height, 8 to 4096. The picture's height in pixels.");
    show_problem("/render/lowRes/height");
    {
        std::string scaling(render::low_res_scaling_name(lr.scaling));
        std::vector<std::string> names;
        for (const std::string_view n : render::kLowResScalingNames) names.emplace_back(n);
        if (gfx_combo("Scaling##lowres", scaling, names,
                      "render.lowRes.scaling. integer scales by whole multiples (every pixel the same size, the rest "
                      "black), fit as large as "
                      "fits with the right aspect (uneven pixels), stretch fills the window.",
                      "gfx:lrScaling", [&](const std::string& id) { track(id, lr.enabled); })) {
            for (int i = 0; i < render::kLowResScalingCount; ++i)
                if (render::kLowResScalingNames[std::size_t(i)] == scaling) lr.scaling = render::LowResScaling(i);
        }
        show_problem("/render/lowRes/scaling");
    }
    {
        std::string filter(render::low_res_filter_name(lr.filter));
        std::vector<std::string> names;
        for (const std::string_view n : render::kLowResFilterNames) names.emplace_back(n);
        if (gfx_combo("Filter##lowres", filter, names,
                      "render.lowRes.filter. How a pixel is sampled when scaled up: nearest (hard edges), "
                      "sharpBilinear (hard with a smooth "
                      "one-pixel edge, no shimmer at a fractional scale) or linear (soft).",
                      "gfx:lrFilter", [&](const std::string& id) { track(id, lr.enabled); })) {
            for (int i = 0; i < render::kLowResFilterCount; ++i)
                if (render::kLowResFilterNames[std::size_t(i)] == filter) lr.filter = render::LowResFilter(i);
        }
        show_problem("/render/lowRes/filter");
    }
    float aspect = lr.pixelAspect;
    if (ImGui::DragFloat("Pixel aspect##lowres", &aspect, 0.01f, 0.0f, render::kLowResMaxPixelAspect,
                         aspect == 0.0f ? "square" : "%.3f"))
        lr.pixelAspect = std::round(aspect * 1000.0f) / 1000.0f;
    track("gfx:lrPixelAspect", lr.enabled);
    gfx_tip_always("render.lowRes.pixelAspect, 0 or 0.25 to 4. The shape of one pixel on the screen, width over "
                   "height: 0 is square; 1.1428 "
                   "shows 256x224 as the nearly 4:3 picture a TV made of it.");
    show_problem("/render/lowRes/pixelAspect");
    {
        std::string hud(render::low_res_hud_name(lr.hud));
        std::vector<std::string> names;
        for (const std::string_view n : render::kLowResHudNames) names.emplace_back(n);
        if (gfx_combo("HUD##lowres", hud, names,
                      "render.lowRes.hud. low draws the HUD and the UI into the low picture (as pixelated as the "
                      "game); native draws them at "
                      "the design size over it (sharp text).",
                      "gfx:lrHud", [&](const std::string& id) { track(id, lr.enabled); })) {
            for (int i = 0; i < render::kLowResHudCount; ++i)
                if (render::kLowResHudNames[std::size_t(i)] == hud) lr.hud = render::LowResHud(i);
        }
        show_problem("/render/lowRes/hud");
    }
    ImGui::EndDisabled();

    render::ScreenSettings& sc = g.screen;
    const auto track_on = [&](const std::string& id) { track(id, true); };
    ImGui::SeparatorText("Display screen");
    std::string mode(render::screen_mode_name(sc.mode));
    const std::vector<std::string> modes = screen_mode_list();
    if (gfx_combo("Mode##screen", mode, modes,
                  "render.screen.mode. The way the finished picture is shown: none (no pass, the default), crt "
                  "(scanlines, phosphor mask, "
                  "curvature, glow), lcd (pixel grid, ghosting, tint), composite (NTSC or PAL colour bleed) or vhs "
                  "(tracking, noise, "
                  "chroma shift). It covers the HUD and the UI too. With render.lowRes on, a scanline is one row of "
                  "the low picture.",
                  "gfx:scMode", track_on)) {
        for (int i = 0; i < render::kScreenModeCount; ++i)
            if (render::kScreenModeNames[std::size_t(i)] == mode) sc.mode = render::ScreenMode(i);
    }
    show_problem("/render/screen/mode");
    // A slider 0 to 1 over one key of a mode, rounded to two decimals; `key` is its name under render.screen.<object>.
    const auto unit = [&](const char* label, float& value, const char* id, const char* object, const char* key,
                          const char* tip) {
        float v = value;
        if (ImGui::SliderFloat(label, &v, 0.0f, 1.0f, "%.2f")) value = std::round(v * 100.0f) / 100.0f;
        track(id, true);
        gfx_tip_always(tip);
        show_problem((std::string("/render/screen/") + object + "/" + key).c_str());
    };
    if (sc.mode == render::ScreenMode::Crt) {
        render::CrtSettings& c = sc.crt;
        unit("Scanlines##crt", c.scanlines, "gfx:scCrtScanlines", "crt", "scanlines",
             "render.screen.crt.scanlines, 0 to 1. How dark the gap between two scanlines is.");
        std::string mask(render::crt_mask_name(c.mask));
        std::vector<std::string> names;
        for (const std::string_view n : render::kCrtMaskNames) names.emplace_back(n);
        if (gfx_combo("Mask##crt", mask, names,
                      "render.screen.crt.mask. The phosphor mask: aperture (vertical RGB stripes), slot (stripes "
                      "broken into slots) or shadow "
                      "(RGB dots); none draws no mask.",
                      "gfx:scCrtMask", track_on)) {
            for (int i = 0; i < render::kCrtMaskCount; ++i)
                if (render::kCrtMaskNames[std::size_t(i)] == mask) c.mask = render::CrtMask(i);
        }
        show_problem("/render/screen/crt/mask");
        unit("Mask strength##crt", c.maskStrength, "gfx:scCrtMaskStrength", "crt", "maskStrength",
             "render.screen.crt.maskStrength, 0 to 1. How much the mask tints the pixels.");
        unit("Curvature##crt", c.curvature, "gfx:scCrtCurvature", "crt", "curvature",
             "render.screen.crt.curvature, 0 to 1. How much the tube bulges (black outside it).");
        unit("Bloom##crt", c.bloom, "gfx:scCrtBloom", "crt", "bloom",
             "render.screen.crt.bloom, 0 to 1. The glow of bright pixels.");
        unit("Persistence##crt", c.persistence, "gfx:scCrtPersistence", "crt", "persistence",
             "render.screen.crt.persistence, 0 to 1. How much of the last frame's light is still there (phosphor "
             "afterglow).");
        unit("Vignette##crt", c.vignette, "gfx:scCrtVignette", "crt", "vignette",
             "render.screen.crt.vignette, 0 to 1. Darkening of the corners.");
    } else if (sc.mode == render::ScreenMode::Lcd) {
        render::LcdSettings& l = sc.lcd;
        unit("Grid strength##lcd", l.gridStrength, "gfx:scLcdGrid", "lcd", "gridStrength",
             "render.screen.lcd.gridStrength, 0 to 1. How dark the gaps between the pixels are.");
        unit("Ghosting##lcd", l.ghosting, "gfx:scLcdGhosting", "lcd", "ghosting",
             "render.screen.lcd.ghosting, 0 to 1. How much of the last frame's picture is still there (a slow pixel "
             "response).");
        float tint[3] = {l.tint[0], l.tint[1], l.tint[2]};
        if (ImGui::ColorEdit3("Tint##lcd", tint, ImGuiColorEditFlags_Float)) {
            for (int i = 0; i < 3; ++i) l.tint[std::size_t(i)] = std::round(tint[i] * 100.0f) / 100.0f;
        }
        track("gfx:scLcdTint", true);
        gfx_tip_always("render.screen.lcd.tint, [r, g, b] each 0 to 1. The colour of the backlight (a green-grey for a "
                       "handheld).");
        show_problem("/render/screen/lcd/tint");
    } else if (sc.mode == render::ScreenMode::Composite) {
        render::CompositeSettings& c = sc.composite;
        std::string standard(render::composite_standard_name(c.standard));
        std::vector<std::string> names;
        for (const std::string_view n : render::kCompositeStandardNames) names.emplace_back(n);
        if (gfx_combo("Standard##composite", standard, names,
                      "render.screen.composite.standard. ntsc: the colour carrier's phase moves every frame (dot "
                      "crawl); pal: it flips on every line, "
                      "which cancels most of the crawl and averages the colour of two lines.",
                      "gfx:scCompStandard", track_on)) {
            for (int i = 0; i < render::kCompositeStandardCount; ++i)
                if (render::kCompositeStandardNames[std::size_t(i)] == standard)
                    c.standard = render::CompositeStandard(i);
        }
        show_problem("/render/screen/composite/standard");
        unit("Artefacts##composite", c.artefacts, "gfx:scCompArtefacts", "composite", "artefacts",
             "render.screen.composite.artefacts, 0 to 1. Chroma bleed, dot crawl and colour fringing.");
    } else if (sc.mode == render::ScreenMode::Vhs) {
        render::VhsSettings& v = sc.vhs;
        unit("Tracking##vhs", v.tracking, "gfx:scVhsTracking", "vhs", "tracking",
             "render.screen.vhs.tracking, 0 to 1. The tracking bands that roll up the picture.");
        unit("Noise##vhs", v.noise, "gfx:scVhsNoise", "vhs", "noise", "render.screen.vhs.noise, 0 to 1. Tape noise.");
        unit("Chroma shift##vhs", v.chromaShift, "gfx:scVhsChroma", "vhs", "chromaShift",
             "render.screen.vhs.chromaShift, 0 to 1. How far the colour is shifted off the picture.");
        unit("Wobble##vhs", v.wobble, "gfx:scVhsWobble", "vhs", "wobble",
             "render.screen.vhs.wobble, 0 to 1. The horizontal jitter of the lines.");
    }
    const std::string note = screen_support_note(support, mode);
    if (!note.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kStatusWarn);
        ImGui::TextWrapped("%s", note.c_str());
        ImGui::PopStyleColor();
    }
    return note;
}

}  // namespace

void Editor::graphics_settings_reload() {
    graphicsDir_ = projectDir_;
    graphicsLoadError_.clear();
    graphicsMessage_.clear();
    graphicsSupportStale_ =
        true;  // opening and Revert ask the renderer again (what a vendor probe may touch is read once, not every few seconds)
    if (projectDir_.empty()) return;
    auto s = read_graphics_settings(projectDir_);
    if (s.ok()) {
        graphicsSaved_ = *s;
        graphicsWork_ = *s;
    } else {
        graphicsSaved_ = graphicsWork_ = GraphicsSettings{};
        graphicsLoadError_ = s.error().message + " " + s.error().hint;
    }
}

bool Editor::graphics_settings_save(std::string* error) {
    auto r = write_graphics_settings(projectDir_, graphicsWork_);
    if (!r.ok()) {
        graphicsMessage_ = r.error().message + " " + r.error().hint;
        if (error) *error = graphicsMessage_;
        return false;
    }
    graphicsSaved_ = graphicsWork_;
    graphicsMessage_.clear();
    project_files_changed();
    notify("Graphics settings saved.", 0);
    return true;
}

void Editor::draw_graphics_settings_panel() {
    first_floating_window(ImVec2(200, 80), ImVec2(520, 500));
    if (!begin_panel("graphics", "Graphics")) {
        ImGui::End();
        return;
    }
    if (projectDir_.empty() || !engine_) {
        ImGui::TextDisabled("Open a project to edit its graphics settings.");
        ImGui::End();
        return;
    }
    if (graphicsDir_ != projectDir_) graphics_settings_reload();
    draw_play_banner(*this);
    if (!graphicsLoadError_.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kStatusFailed);
        ImGui::TextWrapped("factoria.json: %s", graphicsLoadError_.c_str());
        ImGui::PopStyleColor();
    }
    const auto track = [this](const std::string& id) { at_track(id); };
    GraphicsSettings& g = graphicsWork_;
    const std::vector<GraphicsSettingsProblem> problems = check_graphics_settings(g);
    auto problem_of = [&](const char* pointer) -> const GraphicsSettingsProblem* {
        for (const auto& p : problems)
            if (p.pointer == pointer) return &p;
        return nullptr;
    };
    auto show_problem = [&](const char* pointer) {
        if (const auto* p = problem_of(pointer)) {
            ImGui::PushStyleColor(ImGuiCol_Text, kStatusFailed);
            ImGui::TextWrapped("%s", p->message.c_str());
            ImGui::PopStyleColor();
        }
    };

    // The settings scroll in their own region, so a small window (or a few lines of problems under the fields) never pushes Save and
    // Revert out of reach: they stay in a footer under it. The long introduction scrolls with them: above the region, a
    // narrow and low panel would give it the whole height.
    const float footer = ImGui::GetTextLineHeightWithSpacing() + ImGui::GetFrameHeightWithSpacing() +
                         ImGui::GetStyle().ItemSpacing.y * 3.0f;
    ImGui::BeginChild("##gfx_body", ImVec2(0.0f, -footer));
    ImGui::TextWrapped(
        "The preset, the upscaler, the dynamic resolution, the low-latency mode, the frame generation, the ray "
        "tracing, "
        "the path tracer, the low resolution and the display screen a run of this "
        "game starts with (factoria.json: render.graphicsPreset, render.upscaler, render.dynamicResolution, "
        "render.latency, render.frameGeneration, render.rayTracing, "
        "render.pathTracer, render.lowRes and render.screen). A game "
        "can let the player change them at run time (the menu kit's Graphics tab).");
    ImGui::SeparatorText("Graphics preset");
    gfx_combo("Preset", g.preset, graphics_presets(),
              "render.graphicsPreset. low, medium, high and ultra lower what the scenes ask for (shadows, ambient "
              "occlusion, reflections, level-of-detail distances...), never raise it; custom, the default, is no "
              "layer: the game looks as its author made it.",
              "gfx:preset", track);
    show_problem("/render/graphicsPreset");

    ImGui::SeparatorText("Upscaler");
    gfx_combo("Mode", g.mode, upscaler_modes(),
              "render.upscaler.mode. stretch is the plain blit (the default); spatial is our edge-adaptive upscale "
              "plus sharpen; temporal accumulates jittered frames; metalfx is Apple's MetalFX (Metal only); dlss, "
              "xess and fsr are NVIDIA DLSS, Intel XeSS and AMD FSR 3.1 (Windows, each needs its SDK: `factoria setup "
              "streamline`, `xess` or `fidelityfx`); auto takes the GPU maker's own SDK when it is installed, else "
              "the best this GPU draws. A mode the GPU cannot draw draws as the next best one; read "
              "window.upscaler.effectiveMode in a script for what draws.",
              "gfx:mode", track);
    show_problem("/render/upscaler/mode");
    gfx_combo("Quality", g.quality, upscaler_qualities(),
              "render.upscaler.quality. How much smaller than the window the frame is drawn: native 1, quality 1/1.5, "
              "balanced 1/1.7, performance 1/2, ultraPerformance 1/3 of its width and height.",
              "gfx:quality", track);
    show_problem("/render/upscaler/quality");
    ImGui::BeginDisabled(g.mode == "stretch");
    float sharp = float(g.sharpness);
    if (ImGui::SliderFloat("Sharpness", &sharp, 0.0f, 1.0f, "%.2f"))
        g.sharpness = double(std::round(sharp * 100.0f)) / 100.0;
    at_track("gfx:sharpness", g.mode != "stretch");
    ImGui::EndDisabled();
    gfx_tip("render.upscaler.sharpness, 0 to 1. The contrast-adaptive sharpen of the spatial and temporal modes; the "
            "plain stretch has none.");
    show_problem("/render/upscaler/sharpness");

    ImGui::SeparatorText("Dynamic resolution");
    ImGui::Checkbox("Enabled", &g.dynamic.enabled);
    at_track("gfx:dynEnabled");
    gfx_tip(
        "render.dynamicResolution.enabled. The render scale follows the frame time so the game holds the target: it "
        "multiplies into the render scale and the upscaler's quality, between the two scales below, in steps and at "
        "most twice a second. Off (the default) draws at the fixed render scale. It runs in the player, not in the "
        "editor's own viewport.");
    ImGui::BeginDisabled(!g.dynamic.enabled);
    float target = float(g.dynamic.targetMs);
    if (ImGui::DragFloat("Target (ms)", &target, 0.1f, 0.0f, 100.0f, target == 0.0f ? "display refresh" : "%.1f ms"))
        g.dynamic.targetMs = double(std::round(target * 10.0f)) / 10.0;
    at_track("gfx:dynTarget", g.dynamic.enabled);
    gfx_tip("render.dynamicResolution.targetMs. The frame time to hold: 33.3 is 30 fps, 16.7 is 60 fps, 8.3 is 120 fps "
            "(4 to 100). 0, the default, follows one refresh of the display (the OS's rate, else an estimate from the "
            "frame times, else 60 Hz).");
    show_problem("/render/dynamicResolution/targetMs");
    float lo = g.dynamic.minScale, hi = g.dynamic.maxScale;
    if (ImGui::SliderFloat("Min scale", &lo, render::kDynamicScaleFloor, render::kDynamicScaleCeiling, "%.2f"))
        g.dynamic.minScale = std::round(lo * 100.0f) / 100.0f;
    at_track("gfx:dynMin", g.dynamic.enabled);
    gfx_tip(
        "render.dynamicResolution.minScale, 0.25 to 1. The smallest share of the render size's width and height the "
        "controller may use; 0.5 is a quarter of the pixels.");
    show_problem("/render/dynamicResolution/minScale");
    if (ImGui::SliderFloat("Max scale", &hi, render::kDynamicScaleFloor, render::kDynamicScaleCeiling, "%.2f"))
        g.dynamic.maxScale = std::round(hi * 100.0f) / 100.0f;
    at_track("gfx:dynMax", g.dynamic.enabled);
    gfx_tip("render.dynamicResolution.maxScale, 0.25 to 1. The largest share, and where the controller starts.");
    show_problem("/render/dynamicResolution/maxScale");
    ImGui::EndDisabled();

    if (!graphicsSupportPinned_ && (graphicsSupport_.is_null() || graphicsSupportStale_ ||
                                    time_ - graphicsSupportAt_ > kGraphicsSupportRefreshS)) {
        // The renderer's own table (what render.supports answers), not a command call: nothing is logged. A vendor probe behind it may touch
        // the disk, so it is asked when the window opens, on Revert and at most every kGraphicsSupportRefreshS seconds (an SDK installed
        // meanwhile shows up then), never on every frame.
        const Renderer* r = engine_->renderer();
        graphicsSupport_ = r ? r->supports_report() : Json::object();
        graphicsSupportAt_ = time_;
        graphicsSupportStale_ = false;
    }
    graphicsLatencyLine_ = draw_latency_group(
        g, graphicsSupport_, [this](const std::string& id, bool enabled) { at_track(id, enabled); }, show_problem);
    const FrameGenLines fg = draw_frame_gen_group(
        g, graphicsSupport_, engine_->profile_frame_generation(),
        [this](const std::string& id, bool enabled) { at_track(id, enabled); }, show_problem);
    graphicsFrameGenLine_ = fg.describe;
    graphicsFrameGenHint_ = fg.hint;
    graphicsFrameGenState_ = fg.state;
    const RayTracingLines rtLines = draw_ray_tracing_groups(
        g, graphicsSupport_, engine_->commands(),
        [this](const std::string& id, bool enabled) { at_track(id, enabled); }, show_problem);
    graphicsRayTracingLine_ = rtLines.device;
    graphicsRayTracingCannotShow_ = rtLines.cannotShow;
    graphicsRayTracingPresetNote_ = rtLines.presetNote;
    graphicsScreenNote_ = draw_retro_groups(
        g, graphicsSupport_, [this](const std::string& id, bool enabled) { at_track(id, enabled); }, show_problem);
    ImGui::EndChild();

    ImGui::Separator();
    const bool dirty = !(g == graphicsSaved_);
    const bool bad = !problems.empty();
    if (!graphicsMessage_.empty())
        ImGui::TextColored(kStatusFailed, "%s", graphicsMessage_.c_str());
    else if (dirty)
        ImGui::TextColored(kStatusWarn, "Unsaved changes");
    else
        ImGui::TextDisabled("Everything is saved.");
    const bool canSave = dirty && !bad && graphicsLoadError_.empty();
    ImGui::BeginDisabled(!canSave);
    if (ImGui::Button("Save", ImVec2(110, 0))) graphics_settings_save();
    ImGui::EndDisabled();
    at_track("gfx:save", canSave);
    gfx_tip("Writes render.graphicsPreset, render.upscaler, render.dynamicResolution, render.latency, "
            "render.frameGeneration, render.rayTracing, render.pathTracer, render.lowRes and render.screen of "
            "factoria.json; nothing else "
            "in the file changes. "
            "Settings at their default are removed from the file.");
    ImGui::SameLine();
    ImGui::BeginDisabled(!dirty);
    if (ImGui::Button("Revert", ImVec2(110, 0))) graphics_settings_reload();
    ImGui::EndDisabled();
    at_track("gfx:revert", dirty);
    ImGui::End();
}

}  // namespace fa::editor
