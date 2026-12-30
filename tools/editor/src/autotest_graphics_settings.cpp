// Autotest section Q4: the Graphics page of the Settings window (settings_graphics_page.cpp). It opens Settings at the
// page, picks an upscaler mode and a preset with real clicks on the combos (the popups' items), Saves, and checks
// factoria.json on disk (only the keys of the window change), a wrong value (set as a script would) that disables Save
// and is named with its pointer, and Revert. The Low latency group is driven on a fixed render.supports table: a mode
// the renderer cannot run is greyed out and refused, auto and its boost are saved as render.latency, off removes the
// key. The Frame generation group the same way: dlss and xess are greyed out and refused on the fixed table, fsr and
// its minimum base frame rate are saved as render.frameGeneration, the advice for a low-latency mode shows while none
// is set, off removes the key. The Ray tracing and Path tracer groups the same way: on a table that traces, the master
// switch, the shadows combo, the effects and the gi combo (all three modes can be picked) are driven with real clicks,
// the graphics preset's caps are named, Save writes render.rayTracing and render.pathTracer and the default removes
// them; on a table whose device cannot trace the controls stay editable, with the reason that names graphics.backend
// and a note that the window cannot show the effect. The Low resolution and Display screen groups: enabling the low
// resolution unlocks its controls, the scaling, filter and screen-mode combos are driven with real clicks, a mode shows
// its own controls only, Save writes render.lowRes and render.screen with the keys that differ, a screen the renderer
// cannot draw gets a note and the defaults remove both keys. The test project's factoria.json is put back at the end.
// Every wait counts frames.
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/platform/app.h"
#include "fa/tooling/graphics_settings.h"
#include "settings_dock.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_Q4(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto original = std::make_shared<std::string>();
    const auto close_combo = [this, &step] {
        step(1, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
        step(1, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    };
    step(2, [this, project_file, original] {
        stop();
        *original = read_file(project_file("factoria.json"));
        showSettings_ = false;
        graphicsDir_.clear();
    });
    step(2, [this] { open_settings("graphics"); });
    step(5, [this] {
        at_check(showSettings_ && settings_dock().window.page() == "graphics", "Settings opens at its Graphics page");
    });
    step(4, [this] {
        at_check(
            at_visible("gfx:preset") && at_visible("gfx:mode") && at_visible("gfx:quality") &&
                at_visible("gfx:sharpness") && at_visible("gfx:dynEnabled") && at_visible("gfx:dynTarget") &&
                at_visible("gfx:dynMin") && at_visible("gfx:dynMax"),
            "the window lists the preset, the upscaler's mode and quality, the sharpness and the dynamic resolution");
        at_check(!at_enabled("gfx:dynTarget") && !at_enabled("gfx:dynMin"),
                 "the dynamic resolution's target and range are greyed out while it is off");
        at_check(graphicsWork_ == GraphicsSettings{}, "a project with no render settings shows the defaults");
        at_check(!at_enabled("gfx:sharpness"), "the sharpness is greyed out while the mode is stretch");
        at_check(at_visible("gfx:save") && !at_enabled("gfx:save"), "Save waits until something changed");
        pendingFocus_ = "Settings";
    });
    snap("editor_graphics_settings.png");

    // Mode: the real combo, then its item.
    click("gfx:mode");
    step(4, [this] {
        at_check(at_visible("gfx:mode:spatial") && at_visible("gfx:mode:metalfx"),
                 "the mode combo lists the engine's modes");
        at_check(at_visible("gfx:mode:dlss") && at_visible("gfx:mode:xess") && at_visible("gfx:mode:fsr"),
                 "...with the vendor upscalers of M78");
    });
    click("gfx:mode:spatial");
    step(4, [this] {
        at_check(graphicsWork_.mode == "spatial", "picking spatial sets the working copy");
        at_check(at_enabled("gfx:sharpness"), "...and the sharpness can be edited");
        at_check(at_enabled("gfx:save"), "...and Save is enabled");
        pendingFocus_ = "Settings";
    });
    click("gfx:preset");
    step(4, [] {});
    click("gfx:preset:low");
    step(4, [this] {
        at_check(graphicsWork_.preset == "low", "picking a preset sets the working copy");
        pendingFocus_ = "Settings";
    });
    click("gfx:dynEnabled");
    step(4, [this] {
        at_check(graphicsWork_.dynamic.enabled, "ticking Enabled turns the dynamic resolution on in the working copy");
        at_check(at_enabled("gfx:dynTarget") && at_enabled("gfx:dynMin") && at_enabled("gfx:dynMax"),
                 "...and its target and range can be edited");
        graphicsWork_.dynamic.targetMs = 16.7;  // the drag itself is not driven here: the model is what Save writes
        graphicsWork_.dynamic.minScale = 0.6f;
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("\"graphicsPreset\"") != std::string::npos && text.find("\"low\"") != std::string::npos &&
                     text.find("\"spatial\"") != std::string::npos,
                 "Save writes render.graphicsPreset and render.upscaler to factoria.json");
        at_check(text.find("\"dynamicResolution\"") != std::string::npos && text.find("16.7") != std::string::npos,
                 "...and render.dynamicResolution");
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->preset == "low" && back->mode == "spatial" && back->quality == "native" &&
                     back->dynamic.enabled && back->dynamic.minScale == 0.6f,
                 "...and the engine's own reader finds them again");
        at_check(graphicsSaved_ == graphicsWork_ && !at_enabled("gfx:save"), "...Save is disabled again");
        pendingFocus_ = "Settings";
    });

    // A wrong value (an AI or a script could not write it through this window; a person typing one cannot either).
    step(2, [this] { graphicsWork_.mode = "spatail"; });
    step(4, [this, project_file] {
        const auto problems = check_graphics_settings(graphicsWork_);
        at_check(problems.size() == 1 && problems[0].pointer == "/render/upscaler/mode",
                 "a misspelt mode is named with its pointer");
        at_check(!at_enabled("gfx:save"), "...and Save stays disabled");
        std::string err;
        at_check(!graphics_settings_save(&err) && !err.empty(), "...and saving anyway is refused with a message");
        at_check(read_file(project_file("factoria.json")).find("spatial") != std::string::npos,
                 "...and the file keeps the last good value");
        pendingFocus_ = "Settings";
    });
    click("gfx:revert");
    step(4, [this] {
        at_check(graphicsWork_.mode == "spatial" && graphicsWork_.preset == "low",
                 "Revert reads the saved values again");
    });

    // The Low latency group (render.latency, docs/LATENCY.md). The renderer's table is replaced by a fixed one (and kept from refreshing),
    // so what each mode answers does not depend on this machine's GPU: reflex and antilag2 are not usable here, xell is.
    step(2, [this] {
        graphicsSupport_ = Json::parse(
            R"({"features":[
                {"name":"reflex","supported":false,"status":"arrives with the Streamline provider"},
                {"name":"antilag2","supported":false,"status":"needs an AMD Radeon GPU on Windows"},
                {"name":"xell","supported":true,"status":"supported"},
                {"name":"dlssFrameGen","supported":false,"status":"needs an NVIDIA RTX GPU"},
                {"name":"fsrFrameGen","supported":true,"status":"supported"},
                {"name":"xessFrameGen","supported":false,"status":"needs an Intel Arc GPU on Windows"},
                {"name":"raytracing","supported":true,"status":"supported"}]})");
        graphicsSupportPinned_ = true;
        pendingFocus_ = "Settings";
    });
    step(4, [this] {
        at_check(at_visible("gfx:latMode") && at_visible("gfx:latBoost"),
                 "the window has a Low latency group with the mode and the boost");
        at_check(graphicsWork_.latencyMode == "off" && !at_enabled("gfx:latBoost"),
                 "the mode is off by default and the boost is greyed out for it");
        at_check(english(graphicsLines_.latency).find("Off") == 0,
                 "...and the line under it says that nothing is paced");
        pendingFocus_ = "Settings";
    });
    click("gfx:latMode");
    step(4, [this] {
        at_check(at_visible("gfx:latMode:off") && at_visible("gfx:latMode:auto") && at_visible("gfx:latMode:reflex") &&
                     at_visible("gfx:latMode:antilag2") && at_visible("gfx:latMode:xell"),
                 "the mode combo lists off, auto, reflex, antilag2 and xell");
        at_check(at_enabled("gfx:latMode:off") && at_enabled("gfx:latMode:auto") && at_enabled("gfx:latMode:xell"),
                 "...with the modes this machine can run enabled");
        at_check(!at_enabled("gfx:latMode:reflex") && !at_enabled("gfx:latMode:antilag2"),
                 "...and the modes it cannot run greyed out (their reason is the tooltip)");
    });
    click("gfx:latMode:auto");
    step(4, [this] {
        at_check(graphicsWork_.latencyMode == "auto", "picking auto sets the working copy");
        at_check(at_enabled("gfx:latBoost"), "...and auto has a boost switch");
        at_check(english(graphicsLines_.latency).find("xell") != std::string::npos,
                 "...and the line names the SDK this machine can run");
        pendingFocus_ = "Settings";
    });
    click("gfx:latBoost");
    step(4, [this] {
        at_check(graphicsWork_.latencyBoost, "ticking Boost sets it in the working copy");
        at_check(at_enabled("gfx:save"), "...and Save is enabled");
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("\"latency\"") != std::string::npos && text.find("\"auto\"") != std::string::npos &&
                     text.find("\"boost\": true") != std::string::npos,
                 "Save writes render.latency to factoria.json");
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->latencyMode == "auto" && back->latencyBoost && back->mode == "spatial" &&
                     back->preset == "low",
                 "...the engine's own reader finds it again and the other keys are as they were");
        pendingFocus_ = "Settings";
    });
    // A mode this machine cannot run is refused (the click does nothing) and its reason is what the window knows of it.
    click("gfx:latMode");
    step(4, [] {});
    click("gfx:latMode:reflex");
    step(4, [this] {
        at_check(graphicsWork_.latencyMode == "auto", "a click on a mode that cannot run is refused");
        at_check(!at_enabled("gfx:save"), "...and nothing is left to save");
    });
    close_combo();  // a refused item leaves the combo open
    step(3, [this] {
        at_check(!at_visible("gfx:latMode:xell"), "...and the mode combo is closed again before the next click");
    });
    step(2,
         [this] { graphicsWork_.latencyMode = "reflex"; });  // as a project file written for another machine would be
    step(4, [this] {
        at_check(english(graphicsLines_.latency).find("Not usable") == 0 &&
                     english(graphicsLines_.latency).find("arrives with the Streamline provider") != std::string::npos,
                 "a project that names such a mode shows its reason and what a run does instead");
        at_check(check_graphics_settings(graphicsWork_).empty(), "...but the value is valid, it only cannot run here");
        graphicsWork_.latencyMode = "antilag";
    });
    step(4, [this] {
        const auto problems = check_graphics_settings(graphicsWork_);
        at_check(problems.size() == 1 && problems[0].pointer == "/render/latency/mode" &&
                     problems[0].message.find("antilag2") != std::string::npos,
                 "a misspelt latency mode is named with its pointer and a \"did you mean\"");
        at_check(!at_enabled("gfx:save"), "...and Save stays disabled");
        pendingFocus_ = "Settings";
    });
    click("gfx:revert");
    step(4, [this] {
        at_check(graphicsWork_.latencyMode == "auto" && graphicsWork_.latencyBoost,
                 "Revert reads the saved latency again");
        pendingFocus_ = "Settings";
    });
    click("gfx:latMode");
    step(4, [] {});
    click("gfx:latMode:off");
    step(4, [this] {
        at_check(graphicsWork_.latencyMode == "off" && !graphicsWork_.latencyBoost,
                 "picking off puts the mode back and drops the boost it has no switch for");
        at_check(!at_enabled("gfx:latBoost") && at_enabled("gfx:save"), "...the boost is greyed out again");
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("\"latency\"") == std::string::npos && text.find("\"spatial\"") != std::string::npos,
                 "Save with the mode off removes render.latency and keeps the rest");
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->latencyMode == "off" && !back->latencyBoost, "...and the reader finds the default");
        pendingFocus_ = "Settings";
    });

    // The Frame generation group (render.frameGeneration, docs/FRAME_GENERATION.md), on the same fixed table: dlss and xess cannot run, fsr can.
    step(4, [this] {
        at_check(at_visible("gfx:fgMode") && at_visible("gfx:fgMinFps"),
                 "the window has a Frame generation group with the mode and the minimum base frame rate");
        at_check(graphicsWork_.frameGenMode == "off" && !at_enabled("gfx:fgMinFps"),
                 "the mode is off by default and the minimum is greyed out for it");
        at_check(graphicsLines_.frameGen.find("Off") == 0 && graphicsLines_.frameGenHint.empty(),
                 "...the line says that nothing is generated and there is no latency advice");
        at_check(graphicsLines_.frameGenState.find("Off") == 0 || graphicsLines_.frameGenState.find("Refused") == 0,
                 "...and the engine's readout is a line of its own (the editor's loop never generates)");
        pendingFocus_ = "Settings";
    });
    click("gfx:fgMode");
    step(4, [this] {
        at_check(at_visible("gfx:fgMode:off") && at_visible("gfx:fgMode:auto") && at_visible("gfx:fgMode:dlss") &&
                     at_visible("gfx:fgMode:fsr") && at_visible("gfx:fgMode:xess"),
                 "the frame generation combo lists off, auto, dlss, fsr and xess");
        at_check(at_enabled("gfx:fgMode:off") && at_enabled("gfx:fgMode:auto") && at_enabled("gfx:fgMode:fsr"),
                 "...with the modes this machine can run enabled");
        at_check(!at_enabled("gfx:fgMode:dlss") && !at_enabled("gfx:fgMode:xess"),
                 "...and the SDKs it cannot run greyed out (their reason is the tooltip)");
    });
    click("gfx:fgMode:dlss");
    step(4, [this] { at_check(graphicsWork_.frameGenMode == "off", "a click on a mode that cannot run is refused"); });
    close_combo();  // a refused item leaves the combo open
    step(3, [this] {
        at_check(!at_visible("gfx:fgMode:fsr"), "...and the mode combo is closed again before the next click");
    });
    click("gfx:fgMode");
    step(4, [] {});
    click("gfx:fgMode:fsr");
    step(4, [this] {
        at_check(graphicsWork_.frameGenMode == "fsr", "picking fsr sets the working copy");
        at_check(at_enabled("gfx:fgMinFps") && at_enabled("gfx:save"), "...the minimum is enabled and Save too");
        at_check(graphicsLines_.frameGen.find("Usable on this machine") == 0 &&
                     graphicsLines_.frameGen.find("fewer than 60 frames") != std::string::npos,
                 "...and the line says it can run here and what the minimum does");
        at_check(graphicsLines_.frameGenHint.find("low-latency mode") != std::string::npos,
                 "...with the advice for a low-latency mode while render.latency is off");
        graphicsWork_.frameGenMinBaseFps = 45;  // what the slider sets
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("\"frameGeneration\"") != std::string::npos && text.find("\"fsr\"") != std::string::npos &&
                     text.find("\"minBaseFps\": 45") != std::string::npos,
                 "Save writes render.frameGeneration to factoria.json");
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->frameGenMode == "fsr" && back->frameGenMinBaseFps == 45 &&
                     back->mode == "spatial" && back->preset == "low" && back->latencyMode == "off",
                 "...the engine's own reader finds it again and the other keys are as they were");
        graphicsWork_.latencyMode = "xell";  // a low-latency mode is chosen: the advice goes
    });
    step(4, [this] {
        at_check(graphicsLines_.frameGenHint.empty(), "with a low-latency mode set the advice goes");
        graphicsWork_.latencyMode = "off";
        graphicsWork_.frameGenMode = "dlss";  // as a project file written for another machine would be
    });
    step(4, [this] {
        at_check(graphicsLines_.frameGen.find("Not usable on this machine: needs an NVIDIA RTX GPU") == 0,
                 "a project that names an SDK this machine cannot run shows its reason");
        at_check(graphicsLines_.frameGenHint.find("turns NVIDIA Reflex on by itself") != std::string::npos,
                 "...and the advice says DLSS frame generation turns Reflex on itself");
        at_check(check_graphics_settings(graphicsWork_).empty(), "...but the value is valid, it only cannot run here");
        graphicsWork_.frameGenMode = "fsrr";
        graphicsWork_.frameGenMinBaseFps = 2000;
    });
    step(4, [this] {
        const auto problems = check_graphics_settings(graphicsWork_);
        at_check(problems.size() == 2 && problems[0].pointer == "/render/frameGeneration/mode" &&
                     problems[0].message.find("fsr") != std::string::npos &&
                     problems[1].pointer == "/render/frameGeneration/minBaseFps",
                 "a misspelt mode and a minimum out of range are named with their pointers");
        at_check(!at_enabled("gfx:save"), "...and Save stays disabled");
        pendingFocus_ = "Settings";
    });
    click("gfx:revert");
    step(4, [this] {
        at_check(graphicsWork_.frameGenMode == "fsr" && graphicsWork_.frameGenMinBaseFps == 45,
                 "Revert reads the saved frame generation again");
        graphicsWork_.frameGenMode = "off";
        graphicsWork_.frameGenMinBaseFps = 60;
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("frameGeneration") == std::string::npos && text.find("\"spatial\"") != std::string::npos,
                 "Save with the mode off and the minimum at 60 removes render.frameGeneration and keeps the rest");
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->frameGenMode == "off" && back->frameGenMinBaseFps == 60,
                 "...and the reader finds the default");
        pendingFocus_ = "Settings";
    });

    // The Ray tracing and Path tracer groups (render.rayTracing, render.pathTracer, docs/RAY_TRACING.md), on a table whose device traces.
    step(4, [this] {
        at_check(at_visible("gfx:rtEnabled") && at_visible("gfx:ptEnabled"),
                 "the window has a Ray tracing group and a Path tracer group");
        at_check(graphicsWork_.rayTracing == render::RayTracingSettings{} &&
                     graphicsWork_.pathTracer == render::PathTracerSettings{},
                 "a project with no ray tracing keys shows the defaults (off)");
        at_check(english(graphicsLines_.rayTracing).find("This machine can trace rays") == 0,
                 "...the line says this machine can trace rays");
        at_check(at_enabled("gfx:rtEnabled") && at_enabled("gfx:ptEnabled"), "...the master switches can be ticked");
        at_check(!at_enabled("gfx:rtShadows") && !at_enabled("gfx:rtAo") && !at_enabled("gfx:rtReflections") &&
                     !at_enabled("gfx:rtTranslucency") && !at_enabled("gfx:rtGi") && !at_enabled("gfx:rtSurfaces") &&
                     !at_enabled("gfx:rtRays"),
                 "...and the effects are greyed out while ray tracing is off");
        at_check(!at_enabled("gfx:ptSamplesPerFrame") && !at_enabled("gfx:ptMaxSamples"),
                 "...and the path tracer's numbers while it is off");
        at_check(graphicsLines_.presetNote.empty(), "...and no preset caps anything while ray tracing is off");
        graphicsWork_.preset =
            "low";  // the steps below read the line under the effects for this preset: set here, not left over
        pendingFocus_ = "Settings";
    });
    click("gfx:rtEnabled");
    step(4, [this] {
        at_check(graphicsWork_.rayTracing.enabled, "ticking Enabled turns ray tracing on in the working copy");
        at_check(at_enabled("gfx:rtShadows") && at_enabled("gfx:rtAo") && at_enabled("gfx:rtReflections") &&
                     at_enabled("gfx:rtTranslucency") && at_enabled("gfx:rtGi") && at_enabled("gfx:rtSurfaces") &&
                     at_enabled("gfx:rtRays"),
                 "...and the effects can be edited");
        pendingFocus_ = "Settings";
    });
    click("gfx:rtShadows");
    step(4, [this] {
        at_check(at_visible("gfx:rtShadows:off") && at_visible("gfx:rtShadows:hard") &&
                     at_visible("gfx:rtShadows:soft"),
                 "the shadows combo lists off, hard and soft");
    });
    click("gfx:rtShadows:soft");
    step(4, [this] {
        at_check(graphicsWork_.rayTracing.shadows == render::RtShadows::Soft, "picking soft sets the working copy");
        pendingFocus_ = "Settings";
    });
    click("gfx:rtAo");
    click("gfx:rtReflections");
    step(4, [this] {
        at_check(graphicsWork_.rayTracing.ao && graphicsWork_.rayTracing.reflections &&
                     !graphicsWork_.rayTracing.translucency,
                 "ticking Ambient occlusion and Reflections sets them in the working copy");
        at_check(graphicsWork_.preset == "low" && graphicsLines_.presetNote.find("\"low\"") != std::string::npos &&
                     graphicsLines_.presetNote.find("shadows (off)") != std::string::npos &&
                     graphicsLines_.presetNote.find("ao") != std::string::npos &&
                     graphicsLines_.presetNote.find("never turns") != std::string::npos,
                 "...and the line under them says what the preset low caps: it only lowers, never turns an effect on");
        pendingFocus_ = "Settings";
    });
    click("gfx:rtGi");
    step(4, [this] {
        at_check(at_visible("gfx:rtGi:off") && at_visible("gfx:rtGi:probes") && at_visible("gfx:rtGi:perPixel"),
                 "the gi combo lists off, probes and perPixel");
        at_check(at_enabled("gfx:rtGi:probes") && at_enabled("gfx:rtGi:perPixel"),
                 "...and every one of them can be picked: perPixel is drawn since M79-P4b-1");
    });
    click("gfx:rtGi:probes");
    step(4, [this] {
        at_check(graphicsWork_.rayTracing.gi == render::RtGi::Probes, "picking probes sets the working copy");
        graphicsWork_.rayTracing.raysPerPixel = 4;  // the slider itself is not driven: the model is what Save writes
        graphicsWork_.rayTracing.gi = render::RtGi::PerPixel;  // as a project file that names it would be
    });
    step(4, [this] {
        at_check(check_graphics_settings(graphicsWork_).empty(), "...and the value is valid");
        graphicsWork_.rayTracing.gi = render::RtGi::Probes;
        graphicsWork_.preset = "ultra";
    });
    step(4, [this] {
        at_check(graphicsLines_.presetNote.empty(), "ultra caps nothing: the line is gone");
        graphicsWork_.preset = "low";
        pendingFocus_ = "Settings";
    });
    click("gfx:ptEnabled");
    step(4, [this] {
        at_check(graphicsWork_.pathTracer.enabled, "ticking Enabled turns the path tracer on in the working copy");
        at_check(at_enabled("gfx:ptSamplesPerFrame") && at_enabled("gfx:ptMaxSamples"),
                 "...and its sample counts can be edited");
        graphicsWork_.pathTracer.maxSamples = 64;
        graphicsWork_.pathTracer.samplesPerFrame = 2;
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("\"rayTracing\"") != std::string::npos && text.find("\"soft\"") != std::string::npos &&
                     text.find("\"gi\": \"probes\"") != std::string::npos &&
                     text.find("\"pathTracer\"") != std::string::npos &&
                     text.find("\"maxSamples\": 64") != std::string::npos,
                 "Save writes render.rayTracing and render.pathTracer to factoria.json");
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->rayTracing.enabled && back->rayTracing.shadows == render::RtShadows::Soft &&
                     back->rayTracing.ao && back->rayTracing.reflections && !back->rayTracing.translucency &&
                     back->rayTracing.gi == render::RtGi::Probes && back->rayTracing.raysPerPixel == 4 &&
                     back->pathTracer.enabled && back->pathTracer.maxSamples == 64 &&
                     back->pathTracer.samplesPerFrame == 2 && back->mode == "spatial" && back->preset == "low",
                 "...the engine's own reader finds them again and the other keys are as they were");
        graphicsWork_.rayTracing = render::RayTracingSettings{};
        graphicsWork_.pathTracer = render::PathTracerSettings{};
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("rayTracing") == std::string::npos && text.find("pathTracer") == std::string::npos &&
                     text.find("\"spatial\"") != std::string::npos,
                 "Save with both at their defaults removes render.rayTracing and render.pathTracer and keeps the rest");
        graphicsWork_.rayTracing.enabled = true;
        graphicsWork_.pathTracer.enabled = true;
        // A device that cannot trace: its row of render.supports says why.
        graphicsSupport_ = Json::parse(
            R"({"features":[{"name":"raytracing","supported":false,"status":"opengl cannot trace rays: it has no ray queries"}]})");
        pendingFocus_ = "Settings";
    });
    step(4, [this] {
        at_check(english(graphicsLines_.rayTracing).find("This machine cannot trace rays: opengl cannot trace rays") ==
                         0 &&
                     english(graphicsLines_.rayTracing).find("graphics.backend") != std::string::npos,
                 "on a device that cannot trace the line gives the renderer's reason and names graphics.backend");
        const std::string note = menu_words().resolve_english("editor.settings.graphics.cannotShow"_k);
        at_check(note.find("cannot show the effect") != std::string::npos &&
                     note.find("saved in factoria.json") != std::string::npos &&
                     english(graphicsLines_.cannotShow) == english("editor.settings.graphics.cannotShow"_k),
                 "...with a note that this window cannot show the effect but the settings are saved");
        at_check(at_enabled("gfx:rtEnabled") && at_enabled("gfx:rtShadows") && at_enabled("gfx:rtGi") &&
                     at_enabled("gfx:rtAo") && at_enabled("gfx:rtRays") && at_enabled("gfx:ptEnabled") &&
                     at_enabled("gfx:ptSamplesPerFrame") && at_enabled("gfx:ptMaxSamples"),
                 "...and every ray tracing and path tracer control stays editable (the project is written for the "
                 "players' machines)");
        at_check(graphicsWork_.rayTracing.enabled && check_graphics_settings(graphicsWork_).empty(),
                 "...a project that turns them on is valid");
        graphicsWork_.rayTracing.shadows = render::RtShadows::Hard;  // what a click on the combo does
        graphicsWork_.rayTracing.ao = true;
        graphicsWork_.pathTracer.maxSamples = 32;
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->rayTracing.enabled && back->rayTracing.shadows == render::RtShadows::Hard &&
                     back->rayTracing.ao && back->pathTracer.enabled && back->pathTracer.maxSamples == 32,
                 "Save on a device that cannot trace writes the ray tracing and path tracer settings");
        Json file = Json::parse(read_file(project_file("factoria.json")));
        at_check(file["render"]["rayTracing"] == Json::parse(R"({"enabled":true,"shadows":"hard","ao":true})") &&
                     file["render"]["pathTracer"] == Json::parse(R"({"enabled":true,"maxSamples":32})"),
                 "...and only the keys that differ from the defaults");
        pendingFocus_ = "Settings";
    });
    step(4, [this] {
        graphicsSupport_ = Json::object();  // no row at all (an older engine): not usable either
    });
    step(4, [this] {
        at_check(english(graphicsLines_.rayTracing).find("cannot trace rays") != std::string::npos &&
                     at_enabled("gfx:rtEnabled"),
                 "a table with no raytracing row cannot trace either, and the controls stay editable");
        graphicsWork_.rayTracing = render::RayTracingSettings{};
        graphicsWork_.pathTracer = render::PathTracerSettings{};
        pendingFocus_ = "Settings";
    });
    step(2, [this] {
        graphicsSupport_ = Json::parse(R"({"features":[{"name":"raytracing","supported":true,"status":"supported"}]})");
    });

    // The Low resolution and Display screen groups (render.lowRes, render.screen).
    step(4, [this] {
        at_check(at_visible("gfx:lrEnabled") && at_visible("gfx:scMode"),
                 "the window has a Low resolution group and a Display screen group");
        at_check(graphicsWork_.lowRes == render::LowResSettings{} && graphicsWork_.screen == render::ScreenSettings{},
                 "a project with no lowRes or screen keys shows the defaults (off)");
        at_check(at_enabled("gfx:lrEnabled") && !at_enabled("gfx:lrWidth") && !at_enabled("gfx:lrHeight") &&
                     !at_enabled("gfx:lrScaling") && !at_enabled("gfx:lrFilter") && !at_enabled("gfx:lrPixelAspect") &&
                     !at_enabled("gfx:lrHud"),
                 "...the low resolution's numbers and choices are greyed out while it is off");
        at_check(!at_visible("gfx:scCrtScanlines") && !at_visible("gfx:scLcdGrid"),
                 "...and a screen mode none has no settings of its own");
        pendingFocus_ = "Settings";
    });
    click("gfx:lrEnabled");
    step(4, [this] {
        at_check(graphicsWork_.lowRes.enabled && at_enabled("gfx:lrWidth") && at_enabled("gfx:lrScaling") &&
                     at_enabled("gfx:lrFilter"),
                 "ticking Enabled turns the low resolution on and unlocks its controls");
        pendingFocus_ = "Settings";
    });
    click("gfx:lrScaling");
    step(4, [this] {
        at_check(at_visible("gfx:lrScaling:integer") && at_visible("gfx:lrScaling:fit") &&
                     at_visible("gfx:lrScaling:stretch"),
                 "the scaling combo lists the engine's three scalings");
    });
    click("gfx:lrScaling:fit");
    click("gfx:lrFilter");
    click("gfx:lrFilter:sharpBilinear");
    click("gfx:scMode");
    step(4, [this] {
        at_check(graphicsWork_.lowRes.scaling == render::LowResScaling::Fit &&
                     graphicsWork_.lowRes.filter == render::LowResFilter::SharpBilinear,
                 "picking fit and sharpBilinear sets the working copy");
        at_check(at_visible("gfx:scMode:none") && at_visible("gfx:scMode:crt") && at_visible("gfx:scMode:lcd") &&
                     at_visible("gfx:scMode:composite") && at_visible("gfx:scMode:vhs"),
                 "the screen mode combo lists the engine's modes");
    });
    click("gfx:scMode:crt");
    step(4, [this] {
        at_check(graphicsWork_.screen.mode == render::ScreenMode::Crt && at_visible("gfx:scCrtScanlines") &&
                     at_visible("gfx:scCrtMask") && at_visible("gfx:scCrtCurvature") && !at_visible("gfx:scLcdGrid") &&
                     !at_visible("gfx:scVhsNoise"),
                 "picking crt shows the CRT's controls and no other mode's");
        graphicsWork_.lowRes.width = 256;  // what the width field does
        graphicsWork_.lowRes.height = 224;
        graphicsWork_.screen.crt.scanlines = 0.3f;
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        auto back = read_graphics_settings(project_dir());
        at_check(back.ok() && back->lowRes == graphicsWork_.lowRes && back->screen == graphicsWork_.screen,
                 "Save writes render.lowRes and render.screen and the reader finds them again");
        const Json file = Json::parse(read_file(project_file("factoria.json")));
        const auto render = file.find("render");
        at_check(render != file.end() && render->is_object() &&
                     render->value("lowRes", Json()) ==
                         Json::parse(
                             R"({"enabled":true,"width":256,"height":224,"scaling":"fit","filter":"sharpBilinear"})"),
                 "...lowRes with only the keys that differ from the defaults");
        at_check(render != file.end() && render->is_object() &&
                     render->value("screen", Json()) == Json::parse(R"({"mode":"crt","crt":{"scanlines":0.3}})"),
                 "...and screen with only the CRT key that differs");
        pendingFocus_ = "Settings";
    });
    step(4, [this] {
        graphicsSupport_ = Json::parse(
            R"({"features":[{"name":"raytracing","supported":true,"status":"supported"},{"name":"screen.crt","supported":false,"status":"opengl cannot draw it."}]})");
        pendingFocus_ = "Settings";
    });
    step(4, [this] {
        at_check(english(graphicsLines_.screenNote).find("cannot draw the crt screen") != std::string::npos &&
                     english(graphicsLines_.screenNote).find("opengl cannot draw it.") != std::string::npos,
                 "a screen mode the renderer cannot draw gets the renderer's reason as a note");
        at_check(at_enabled("gfx:scMode") && at_enabled("gfx:scCrtScanlines"),
                 "...and the controls stay editable (the project is written for the players' machines)");
        graphicsWork_.lowRes = render::LowResSettings{};
        graphicsWork_.screen = render::ScreenSettings{};
        graphicsSupport_ = Json::parse(R"({"features":[{"name":"raytracing","supported":true,"status":"supported"}]})");
        pendingFocus_ = "Settings";
    });
    click("gfx:save");
    step(5, [this, project_file] {
        const std::string text = read_file(project_file("factoria.json"));
        at_check(text.find("lowRes") == std::string::npos && text.find("\"screen\"") == std::string::npos,
                 "Save with the defaults removes render.lowRes and render.screen");
        pendingFocus_ = "Settings";
    });

    // A range the controller cannot use (min above max) is named and Save stays off.
    step(2, [this] {
        graphicsWork_.dynamic.minScale = 0.9f;
        graphicsWork_.dynamic.maxScale = 0.7f;
    });
    step(4, [this] {
        const auto problems = check_graphics_settings(graphicsWork_);
        at_check(problems.size() == 1 && problems[0].pointer == "/render/dynamicResolution/minScale",
                 "a minimum scale above the maximum is named with its pointer");
        at_check(!at_enabled("gfx:save"), "...and Save stays disabled");
        pendingFocus_ = "Settings";
    });

    // Put the project back as it was.
    step(2, [this, project_file, original] {
        write_file(project_file("factoria.json"), *original);
        showSettings_ = false;
        graphicsDir_.clear();
        graphicsWork_ = graphicsSaved_ = GraphicsSettings{};
        graphicsSupport_ = Json();  // the renderer's own table again
        graphicsSupportAt_ = 0.0;
        graphicsSupportPinned_ = false;
        graphicsSupportStale_ = true;
    });
}

}  // namespace fa::editor
