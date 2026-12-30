#include "settings_graphics_page.h"

#include <algorithm>
#include <cmath>
#include <span>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/pickers.h"

namespace fa::editor {

using namespace toolui;

namespace {

// What the renderer says of one low-latency mode (the rows reflex, antilag2 and xell of render.supports): usable here,
// or the reason it is not. off and auto are always usable (auto falls back to the engine's own pacing). Without a report
// (no renderer to ask) the SDK modes are not usable, with that as the reason; a report without the row (an older engine)
// leaves the mode usable.
struct LatencyRow {
    bool usable = true;
    Text why;  // the editor's words, or the renderer's
};

LatencyRow latency_row(const Json& report, const std::string& mode) {
    LatencyRow r;
    if (mode == "off" || mode == "auto") return r;
    const auto features = report.is_object() ? report.find("features") : report.end();
    if (features == report.end() || !features->is_array()) {
        r.usable = false;
        r.why = "editor.settings_graphics.say.noGpuToAsk"_k;
        return r;
    }
    for (const Json& f : *features) {
        if (!f.is_object() || f.value("name", std::string()) != mode) continue;
        r.usable = f.value("supported", false);
        if (!r.usable) {
            const std::string status = f.value("status", std::string());
            r.why = status.empty() ? Text("editor.settings_graphics.say.notAvailable"_k) : literal_text(status);
        }
        return r;
    }
    return r;
}

// The line under the latency mode: what the chosen mode does on this machine (from the renderer's own table).
Text latency_line(const std::string& mode, const Json& report) {
    if (mode == "off") return "editor.settings_graphics.say.latencyOff"_k;
    if (mode == "auto") {
        std::string usable;
        for (const char* sdk : {"reflex", "antilag2", "xell"})
            if (latency_row(report, sdk).usable) {
                if (!usable.empty()) usable += ", ";
                usable += sdk;
            }
        if (usable.empty()) return "editor.settings_graphics.say.latencyAutoNone"_k;
        return Text("editor.settings_graphics.say.latencyAuto"_k, Json{{"usable", usable}});
    }
    const LatencyRow row = latency_row(report, mode);
    if (row.usable) return Text("editor.settings_graphics.say.latencyUsable"_k, Json{{"mode", mode}});
    return Text("editor.settings_graphics.say.latencyNotUsable"_k, Json{{"why", row.why}});
}

// What the renderer says of one display screen mode (the row screen.<mode> of render.supports). A report with no such row
// says nothing against the mode: the editor never refuses a project setting, it only notes what this machine does.
Text screen_support_note(const Json& report, const std::string& mode) {
    if (mode == "none") return {};
    const auto features = report.is_object() ? report.find("features") : report.end();
    if (features == report.end() || !features->is_array()) return {};
    for (const Json& f : *features) {
        if (!f.is_object() || f.value("name", std::string()) != "screen." + mode) continue;
        if (f.value("supported", false)) return {};
        const std::string status = f.value("status", std::string());
        const Text why = status.empty() ? Text("editor.settings_graphics.say.notAvailable"_k) : literal_text(status);
        return Text("editor.settings_graphics.say.screenNote"_k, Json{{"mode", mode}, {"why", why}});
    }
    return {};
}

double rounded(double value, double per) { return std::round(value * per) / per; }

std::vector<DropOption> options_of(const std::vector<std::string>& values) {
    std::vector<DropOption> options;
    options.reserve(values.size());
    for (const std::string& value : values) options.push_back({.key = value, .name = literal_text(value)});
    return options;
}

template <class Names>
std::vector<std::string> names_of(const Names& names) {
    std::vector<std::string> out;
    for (const std::string_view name : names) out.emplace_back(name);
    return out;
}

// The settings of the page, in the order of the file.
struct Rows {
    SettingsForm& form;
    GraphicsPage& page;
    std::vector<GraphicsSettingsProblem> problems;

    void bad(std::string_view pointer) {
        for (const GraphicsSettingsProblem& p : problems)
            if (p.pointer == pointer) form.note(p.pointer, literal_text(p.message), true);
    }
    bool pick(std::string_view row, const char* mark, const std::vector<std::string>& values, std::string& value,
              bool enabled = true, const Text& reason = {}) {
        const std::vector<DropOption> options = options_of(values);
        return form.choice(row, mark, options, value, enabled, reason);
    }
    // A value of a list of the engine's, held by its position in it.
    template <class Enum, class Names>
    void pick_of(std::string_view row, const char* mark, const Names& names, Enum& value, bool enabled,
                 const Text& reason) {
        const std::vector<std::string> values = names_of(names);
        std::string shown = values.at(static_cast<std::size_t>(value));
        if (!pick(row, mark, values, shown, enabled, reason)) return;
        const auto at = std::find(values.begin(), values.end(), shown);
        if (at != values.end()) value = static_cast<Enum>(at - values.begin());
    }
    // A slider over a float of the settings, rounded to 1 / `per`.
    template <class Float>
    void slide(std::string_view row, const char* mark, Float& value, double low, double high, double per,
               bool enabled = true, const Text& reason = {}) {
        SliderProps props;
        props.min = low;
        props.max = high;
        props.decimals = per >= 100.0 ? 2 : per >= 10.0 ? 1 : 0;
        props.enabled = enabled;
        props.reason = reason;
        double held = static_cast<double>(value);
        if (form.slider(row, mark, held, props)) value = static_cast<Float>(rounded(std::clamp(held, low, high), per));
    }
    void whole(std::string_view row, const char* mark, int& value, int low, int high, int step, bool enabled,
               const Text& reason) {
        NumberFieldProps props;
        props.min = low;
        props.max = high;
        props.step = step;
        props.decimals = 0;
        props.enabled = enabled;
        props.reason = reason;
        double held = value;
        if (form.number(row, mark, held, props))
            value =
                static_cast<int>(std::lround(std::clamp(held, static_cast<double>(low), static_cast<double>(high))));
    }

    void upscaler();
    void latency();
    void frame_generation();
    void ray_tracing();
    void low_resolution();
    void screen();
};

void Rows::upscaler() {
    GraphicsSettings& g = page.work;
    form.heading("h:preset", "editor.settings.graphics.preset"_k);
    pick("graphics.preset", "gfx:preset", graphics_presets(), g.preset);
    bad("/render/graphicsPreset");

    form.heading("h:upscaler", "editor.settings.graphics.upscaler"_k);
    pick("graphics.upscalerMode", "gfx:mode", upscaler_modes(), g.mode);
    bad("/render/upscaler/mode");
    pick("graphics.upscalerQuality", "gfx:quality", upscaler_qualities(), g.quality);
    bad("/render/upscaler/quality");
    slide("graphics.sharpness", "gfx:sharpness", g.sharpness, 0.0, 1.0, 100.0, g.mode != "stretch",
          "editor.settings.graphics.noSharpness"_k);
    bad("/render/upscaler/sharpness");

    render::DynamicResolutionSettings& d = g.dynamic;
    const Text off = "editor.settings.graphics.dynOff"_k;
    form.heading("h:dynamic", "editor.settings.graphics.dynamic"_k);
    form.toggle("graphics.dynEnabled", "gfx:dynEnabled", d.enabled);
    NumberFieldProps target;
    target.min = 0.0;
    target.max = 100.0;
    target.step = 0.1;
    target.decimals = 1;
    target.unit = "ms";
    target.enabled = d.enabled;
    target.reason = off;
    double ms = d.targetMs;
    if (form.number("graphics.dynTarget", "gfx:dynTarget", ms, target))
        d.targetMs = rounded(std::clamp(ms, 0.0, 100.0), 10.0);
    if (d.targetMs == 0.0) form.note("refresh", "editor.settings.graphics.refresh"_k);
    bad("/render/dynamicResolution/targetMs");
    const double floor = render::kDynamicScaleFloor, ceiling = render::kDynamicScaleCeiling;
    slide("graphics.dynMin", "gfx:dynMin", d.minScale, floor, ceiling, 100.0, d.enabled, off);
    bad("/render/dynamicResolution/minScale");
    slide("graphics.dynMax", "gfx:dynMax", d.maxScale, floor, ceiling, 100.0, d.enabled, off);
    bad("/render/dynamicResolution/maxScale");
}

void Rows::latency() {
    GraphicsSettings& g = page.work;
    form.heading("h:latency", "editor.settings.graphics.latency"_k);
    std::vector<DropOption> options = options_of(latency_modes());
    for (DropOption& option : options) {
        const LatencyRow row = latency_row(page.support, option.key);
        option.enabled = row.usable;
        if (!row.usable) option.reason = row.why;
    }
    if (form.choice("graphics.latMode", "gfx:latMode", options, g.latencyMode) &&
        !latency_mode_has_boost(g.latencyMode))
        g.latencyBoost = false;  // a switch the mode does not have is not kept
    bad("/render/latency/mode");
    form.toggle("graphics.latBoost", "gfx:latBoost", g.latencyBoost, latency_mode_has_boost(g.latencyMode),
                "editor.settings.graphics.noBoost"_k);
    bad("/render/latency/boost");
    page.lines.latency = latency_line(g.latencyMode, page.support);
    const bool warn =
        g.latencyMode != "off" && g.latencyMode != "auto" && !latency_row(page.support, g.latencyMode).usable;
    if (warn)
        form.warning("latencyLine", page.lines.latency);
    else
        form.note("latencyLine", page.lines.latency);
}

void Rows::frame_generation() {
    GraphicsSettings& g = page.work;
    form.heading("h:frameGen", "editor.settings.graphics.frameGen"_k);
    std::vector<DropOption> options = options_of(frame_gen_modes());
    for (DropOption& option : options) {
        const FrameGenModeSupport row = frame_gen_mode_support(page.support, option.key);
        option.enabled = row.usable;
        if (!row.usable) option.reason = literal_text(row.why);
    }
    form.choice("graphics.fgMode", "gfx:fgMode", options, g.frameGenMode);
    bad("/render/frameGeneration/mode");

    const bool on = g.frameGenMode != "off";
    SliderProps floor;
    floor.min = 0.0;
    floor.max = 240.0;
    floor.step = 1.0;
    floor.decimals = 0;
    floor.unit = "fps";
    floor.limitsTyped = false;  // the file takes up to 1000: typed, not dragged
    floor.enabled = on;
    floor.reason = "editor.settings.graphics.fgOff"_k;
    double fps = g.frameGenMinBaseFps;
    if (form.slider("graphics.fgMinFps", "gfx:fgMinFps", fps, floor))
        g.frameGenMinBaseFps = static_cast<int>(std::lround(std::clamp(fps, 0.0, 1000.0)));
    if (on && g.frameGenMinBaseFps == 0) form.note("never", "editor.settings.graphics.never"_k);
    bad("/render/frameGeneration/minBaseFps");

    page.lines.frameGen = frame_gen_describe(g, page.support);
    const bool warn = on && g.frameGenMode != "auto" && !frame_gen_mode_support(page.support, g.frameGenMode).usable;
    if (warn)
        form.warning("frameGenLine", literal_text(page.lines.frameGen));
    else
        form.note("frameGenLine", literal_text(page.lines.frameGen));
    page.lines.frameGenHint = frame_gen_latency_hint(g);
    if (!page.lines.frameGenHint.empty()) form.warning("frameGenHint", literal_text(page.lines.frameGenHint));
    page.lines.frameGenState = frame_gen_state_line(page.frameGenReadout, g.frameGenMinBaseFps);
    form.note("frameGenState", toolui::Text("editor.settings_graphics.say.nowInTheEditor"_k,
                                            Json{{"frameGenState", page.lines.frameGenState}}));
    form.note("frameGenNow", "editor.settings.graphics.nowNote"_k);
}

void Rows::ray_tracing() {
    GraphicsSettings& g = page.work;
    render::RayTracingSettings& rt = g.rayTracing;
    form.heading("h:rayTracing", "editor.settings.graphics.rayTracing"_k);
    const RayTracingSupport device = ray_tracing_support(page.support);
    if (device.usable) {
        page.lines.rayTracing = "editor.settings.graphics.canTrace"_k;
        page.lines.cannotShow = {};
        form.note("rtDevice", page.lines.rayTracing);
    } else {
        page.lines.rayTracing = Text("editor.settings_graphics.say.cannotTrace"_k, Json{{"why", device.why}});
        page.lines.cannotShow = page.project ? Text("editor.settings.graphics.cannotShow"_k) : Text();
        form.warning("rtDevice", page.lines.rayTracing);
        if (page.project) form.warning("rtCannotShow", page.lines.cannotShow);
    }
    // Every tooltip is the doc string of the field in render.ray_tracing or render.path_tracer.
    const auto doc = [&](const char* command, const char* field) {
        if (page.commandDoc)
            if (std::string said = page.commandDoc(command, field); !said.empty()) form.tip(literal_text(said));
    };
    const Text off = "editor.settings.graphics.rtOff"_k;
    doc("render.ray_tracing", "enabled");
    form.toggle("graphics.rtEnabled", "gfx:rtEnabled", rt.enabled);
    bad("/render/rayTracing/enabled");
    doc("render.ray_tracing", "shadows");
    pick_of("graphics.rtShadows", "gfx:rtShadows", render::kRtShadowsNames, rt.shadows, rt.enabled, off);
    bad("/render/rayTracing/shadows");
    doc("render.ray_tracing", "ao");
    form.toggle("graphics.rtAo", "gfx:rtAo", rt.ao, rt.enabled, off);
    doc("render.ray_tracing", "reflections");
    form.toggle("graphics.rtReflections", "gfx:rtReflections", rt.reflections, rt.enabled, off);
    doc("render.ray_tracing", "translucency");
    form.toggle("graphics.rtTranslucency", "gfx:rtTranslucency", rt.translucency, rt.enabled, off);
    doc("render.ray_tracing", "gi");
    pick_of("graphics.rtGi", "gfx:rtGi", render::kRtGiNames, rt.gi, rt.enabled, off);
    bad("/render/rayTracing/gi");
    doc("render.ray_tracing", "surfaces");
    pick_of("graphics.rtSurfaces", "gfx:rtSurfaces", render::kRtSurfaceDetailNames, rt.surfaces,
            rt.enabled || g.pathTracer.enabled, off);
    bad("/render/rayTracing/surfaces");
    doc("render.ray_tracing", "raysPerPixel");
    slide("graphics.rtRays", "gfx:rtRays", rt.raysPerPixel, render::kRtMinRaysPerPixel, render::kRtMaxRaysPerPixel, 1.0,
          rt.enabled, off);
    bad("/render/rayTracing/raysPerPixel");
    page.lines.presetNote = ray_tracing_preset_note(g);
    if (!page.lines.presetNote.empty()) form.warning("presetNote", literal_text(page.lines.presetNote));

    render::PathTracerSettings& pt = g.pathTracer;
    const Text ptOff = "editor.settings.graphics.ptOff"_k;
    form.heading("h:pathTracer", "editor.settings.graphics.pathTracer"_k);
    doc("render.path_tracer", "enabled");
    form.toggle("graphics.ptEnabled", "gfx:ptEnabled", pt.enabled);
    bad("/render/pathTracer/enabled");
    doc("render.path_tracer", "samplesPerFrame");
    slide("graphics.ptSamples", "gfx:ptSamplesPerFrame", pt.samplesPerFrame, render::kPtMinSamplesPerFrame,
          render::kPtMaxSamplesPerFrame, 1.0, pt.enabled, ptOff);
    bad("/render/pathTracer/samplesPerFrame");
    doc("render.path_tracer", "maxSamples");
    whole("graphics.ptMax", "gfx:ptMaxSamples", pt.maxSamples, 0, render::kPtMaxMaxSamples, 16, pt.enabled, ptOff);
    bad("/render/pathTracer/maxSamples");
    form.note("ptNote", "editor.settings.graphics.ptNote"_k);
}

void Rows::low_resolution() {
    render::LowResSettings& lr = page.work.lowRes;
    const Text off = "editor.settings.graphics.lrOff"_k;
    form.heading("h:lowRes", "editor.settings.graphics.lowRes"_k);
    form.toggle("graphics.lrEnabled", "gfx:lrEnabled", lr.enabled);
    bad("/render/lowRes/enabled");
    whole("graphics.lrWidth", "gfx:lrWidth", lr.width, render::kLowResMinSize, render::kLowResMaxSize, 8, lr.enabled,
          off);
    bad("/render/lowRes/width");
    whole("graphics.lrHeight", "gfx:lrHeight", lr.height, render::kLowResMinSize, render::kLowResMaxSize, 8, lr.enabled,
          off);
    bad("/render/lowRes/height");
    pick_of("graphics.lrScaling", "gfx:lrScaling", render::kLowResScalingNames, lr.scaling, lr.enabled, off);
    bad("/render/lowRes/scaling");
    pick_of("graphics.lrFilter", "gfx:lrFilter", render::kLowResFilterNames, lr.filter, lr.enabled, off);
    bad("/render/lowRes/filter");
    NumberFieldProps aspect;
    aspect.min = 0.0;
    aspect.max = render::kLowResMaxPixelAspect;
    aspect.step = 0.01;
    aspect.decimals = 3;
    aspect.enabled = lr.enabled;
    aspect.reason = off;
    double shape = static_cast<double>(lr.pixelAspect);
    if (form.number("graphics.lrPixelAspect", "gfx:lrPixelAspect", shape, aspect))
        lr.pixelAspect = static_cast<float>(
            rounded(std::clamp(shape, 0.0, static_cast<double>(render::kLowResMaxPixelAspect)), 1000.0));
    if (lr.pixelAspect == 0.0f) form.note("square", "editor.settings.graphics.square"_k);
    bad("/render/lowRes/pixelAspect");
    pick_of("graphics.lrHud", "gfx:lrHud", render::kLowResHudNames, lr.hud, lr.enabled, off);
    bad("/render/lowRes/hud");
}

void Rows::screen() {
    render::ScreenSettings& sc = page.work.screen;
    form.heading("h:screen", "editor.settings.graphics.screen"_k);
    pick_of("graphics.scMode", "gfx:scMode", render::kScreenModeNames, sc.mode, true, {});
    bad("/render/screen/mode");
    const std::string mode(render::screen_mode_name(sc.mode));
    const auto unit = [&](std::string_view row, const char* mark, float& value) {
        slide(row, mark, value, 0.0, 1.0, 100.0);
    };
    if (sc.mode == render::ScreenMode::Crt) {
        render::CrtSettings& c = sc.crt;
        unit("graphics.crtScanlines", "gfx:scCrtScanlines", c.scanlines);
        bad("/render/screen/crt/scanlines");
        pick_of("graphics.crtMask", "gfx:scCrtMask", render::kCrtMaskNames, c.mask, true, {});
        bad("/render/screen/crt/mask");
        unit("graphics.crtMaskStrength", "gfx:scCrtMaskStrength", c.maskStrength);
        bad("/render/screen/crt/maskStrength");
        unit("graphics.crtCurvature", "gfx:scCrtCurvature", c.curvature);
        bad("/render/screen/crt/curvature");
        unit("graphics.crtBloom", "gfx:scCrtBloom", c.bloom);
        bad("/render/screen/crt/bloom");
        unit("graphics.crtPersistence", "gfx:scCrtPersistence", c.persistence);
        bad("/render/screen/crt/persistence");
        unit("graphics.crtVignette", "gfx:scCrtVignette", c.vignette);
        bad("/render/screen/crt/vignette");
    } else if (sc.mode == render::ScreenMode::Lcd) {
        render::LcdSettings& l = sc.lcd;
        unit("graphics.lcdGrid", "gfx:scLcdGrid", l.gridStrength);
        bad("/render/screen/lcd/gridStrength");
        unit("graphics.lcdGhosting", "gfx:scLcdGhosting", l.ghosting);
        bad("/render/screen/lcd/ghosting");
        form.row("graphics.lcdTint", [&] {
            ColorFieldProps tint;
            tint.name = "editor.settings.row.graphics.lcdTint"_k;
            tint.value = Color{l.tint[0], l.tint[1], l.tint[2], 1.0f};
            tint.alpha = false;
            const ColorFieldResult picked = color_field(form.ui, "v", tint);
            form.mark("gfx:scLcdTint", "v");
            if (picked.changed || picked.committed) {
                const float channel[3] = {picked.value.r, picked.value.g, picked.value.b};
                for (int i = 0; i < 3; ++i)
                    l.tint[i] =
                        static_cast<float>(rounded(std::clamp(static_cast<double>(channel[i]), 0.0, 1.0), 100.0));
            }
        });
        bad("/render/screen/lcd/tint");
    } else if (sc.mode == render::ScreenMode::Composite) {
        render::CompositeSettings& c = sc.composite;
        pick_of("graphics.compStandard", "gfx:scCompStandard", render::kCompositeStandardNames, c.standard, true, {});
        bad("/render/screen/composite/standard");
        unit("graphics.compArtefacts", "gfx:scCompArtefacts", c.artefacts);
        bad("/render/screen/composite/artefacts");
    } else if (sc.mode == render::ScreenMode::Vhs) {
        render::VhsSettings& v = sc.vhs;
        unit("graphics.vhsTracking", "gfx:scVhsTracking", v.tracking);
        bad("/render/screen/vhs/tracking");
        unit("graphics.vhsNoise", "gfx:scVhsNoise", v.noise);
        bad("/render/screen/vhs/noise");
        unit("graphics.vhsChroma", "gfx:scVhsChroma", v.chromaShift);
        bad("/render/screen/vhs/chromaShift");
        unit("graphics.vhsWobble", "gfx:scVhsWobble", v.wobble);
        bad("/render/screen/vhs/wobble");
    }
    page.lines.screenNote = screen_support_note(page.support, mode);
    if (!page.lines.screenNote.empty()) form.warning("screenNote", page.lines.screenNote);
}

}  // namespace

void declare_graphics_page(SettingsForm& form, GraphicsPage& page) {
    if (!page.project) {
        form.note("noProject", "editor.settings.graphics.noProject"_k);
        return;
    }
    if (page.playing) form.warning("playing", "editor.settings.graphics.playing"_k);
    if (!page.loadError.empty())
        form.note("loadError",
                  toolui::Text("editor.settings_graphics.say.factoriaJson"_k, Json{{"loadError", page.loadError}}),
                  true);
    form.note("intro", "editor.settings.graphics.intro"_k);
    Rows rows{form, page, check_graphics_settings(page.work)};
    rows.upscaler();
    rows.latency();
    rows.frame_generation();
    rows.ray_tracing();
    rows.low_resolution();
    rows.screen();
}

void declare_graphics_footer(SettingsForm& form, GraphicsPage& page) {
    if (!page.project) return;
    const bool dirty = !(page.work == page.saved);
    const bool bad = !check_graphics_settings(page.work).empty();
    if (!page.message.empty())
        form.note("status", literal_text(page.message), true);
    else if (dirty)
        form.warning("status", "editor.settings.graphics.unsaved"_k);
    else
        form.note("status", "editor.settings.graphics.saved"_k);

    Ui& ui = form.ui;
    NodeDesc line;
    line.layout.direction = Direction::Row;
    line.layout.gap = Space::X6;
    line.layout.shrink = 0.0f;
    ui.open("buttons", line);
    ButtonProps save;
    save.name = "editor.settings.graphics.save"_k;
    save.style = ButtonStyle::Primary;
    save.tooltip = "editor.settings.graphics.saveTip"_k;
    save.enabled = dirty && !bad && page.loadError.empty();
    page.save |= form.button("save", "gfx:save", save);
    ButtonProps revert;
    revert.name = "editor.settings.graphics.revert"_k;
    revert.tooltip = "editor.settings.graphics.revertTip"_k;
    revert.enabled = dirty;
    page.revert |= form.button("revert", "gfx:revert", revert);
    ui.close();
}

}  // namespace fa::editor
