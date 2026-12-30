// The Lightmap section of the Inspector (the level's row of the Hierarchy): bakes the open scene's baked lights, its sky
// and its lit meshes into lightmaps, with a progress bar and Cancel. Nothing here bakes: every action is a command
// (lightmap.bake_start, lightmap.bake_status, lightmap.bake_cancel) that the CLI and MCP run the same way. The job runs
// on a job thread of the engine, so the editor never waits for it: lightmap_poll (called once per frame by
// Editor::build_ui, the section in sight or not) asks for the state a few times a second, and the only work it does on
// the UI thread is the JSON of one small answer.
//
// The bake is started with apply false: when it is done the editor sets SceneSettings.lightmaps with
// scene_settings_edit, so the change is one undo step and the scene is dirty. It does that only when the scene it was
// started on is still the open one (the engine says so in the answer's handOver) and the game is not running; otherwise
// it says why and where the files are.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "fa/toolui/widgets/feedback.h"
#include "inspector_drawers.h"
#include "inspector_model.h"
#include "level_sections.h"
#include "tool_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

// What the engine said, shown as it is; nothing for an empty answer.
toolui::Text engine_text(const std::string& said) { return said.empty() ? toolui::Text() : toolui::literal_text(said); }

constexpr int kLightmapPageSizes[] = {512, 1024, 2048, 4096};
const char* const kLightmapSkies[] = {"auto", "environment", "gradient", "ambient", "none"};
const char* const kLightmapDevices[] = {"cpu", "gpu", "auto"};

// The doc string of lightmap.bake_start's `device` argument (the command's own text: what the tooltip shows), up to the
// part about the light probes and the helper process, which the result line says for the bake that ran. "": none.
std::string lightmap_device_doc(Engine* engine) {
    const CommandInfo* info = engine ? engine->commands().info("lightmap.bake_start") : nullptr;
    if (!info || !info->inputSchema.contains("properties") || !info->inputSchema.at("properties").contains("device"))
        return {};
    std::string doc = info->inputSchema.at("properties").at("device").value("description", std::string());
    if (const auto cut = doc.find(" The light probes always bake"); cut != std::string::npos) doc.resize(cut);
    return doc;
}

std::string seconds_text(double s) {
    char buf[48];
    if (s >= 90)
        std::snprintf(buf, sizeof buf, "%d min %02d s", int(s / 60), int(std::fmod(s, 60.0)));
    else
        std::snprintf(buf, sizeof buf, "%.1f s", s);
    return buf;
}

std::string count_text(double n) {
    char buf[48];
    if (n >= 1e9)
        std::snprintf(buf, sizeof buf, "%.2f G", n / 1e9);
    else if (n >= 1e6)
        std::snprintf(buf, sizeof buf, "%.1f M", n / 1e6);
    else if (n >= 1e3)
        std::snprintf(buf, sizeof buf, "%.1f k", n / 1e3);
    else
        std::snprintf(buf, sizeof buf, "%.0f", n);
    return buf;
}

}  // namespace

bool Editor::lightmap_start(std::string* error) {
    std::string err;
    auto fail = [&](const std::string& message, const std::string& hint) {
        lightmap_.error = toolui::literal_text(message);  // an engine's answer, shown as it is
        lightmap_.hint = engine_text(hint);
        lightmap_.note = {};
        if (error) *error = message;
        return false;
    };
    if (!engine_) return fail("No project is open.", "Open or create a project, then open a 3D scene.");
    if (play_ != PlayState::Edit)
        return fail("The game is running.", "Stop the game, then bake: a bake reads the scene as it is saved.");
    if (lightmap_.state == "running") return fail("A bake is already running.", "Cancel it, or wait for it to finish.");
    Json args = Json::object();
    args["texelsPerMeter"] = double(std::clamp(lightmap_.texelsPerMeter, 0.01f, 4096.0f));
    args["samples"] = std::clamp(lightmap_.samples, 1, 65536);
    args["shadowSamples"] = std::clamp(lightmap_.shadowSamples, 1, 1024);
    args["maxPageSize"] = kLightmapPageSizes[std::clamp(lightmap_.pageSizeIndex, 0, 3)];
    args["sky"] = kLightmapSkies[std::clamp(lightmap_.skyIndex, 0, 4)];
    args["device"] = kLightmapDevices[std::clamp(lightmap_.deviceIndex, 0, 2)];
    if (!lightmap_.path.empty()) args["path"] = lightmap_.path;
    args["apply"] = false;  // the panel sets SceneSettings.lightmaps itself: an undo step and a dirty scene
    const CommandResult r = engine_->commands().call("lightmap.bake_start", args);
    if (!r.ok) {
        const std::string text = command_error_text(r.error);
        return fail(r.error.value("message", text), r.error.value("hint", std::string()));
    }
    lightmap_ =
        LightmapUi{lightmap_.texelsPerMeter, lightmap_.samples,     lightmap_.shadowSamples, lightmap_.pageSizeIndex,
                   lightmap_.skyIndex,       lightmap_.deviceIndex, lightmap_.path};
    lightmap_.job = r.result.value("job", std::string());
    lightmap_.scene = scenePath_;
    lightmap_.engine = engine_.get();
    lightmap_.state = "running";
    lightmap_.phase = r.result.value("phase", std::string("starting"));
    lightmap_.lastPoll = -1;
    return true;
}

void Editor::lightmap_cancel() {
    if (!engine_ || lightmap_.job.empty() || lightmap_.state != "running" || lightmap_.engine != engine_.get()) return;
    (void)engine_->commands().call("lightmap.bake_cancel", Json::object({{"job", lightmap_.job}}));
    lightmap_.lastPoll = -1;  // look at the state on the next frame
}

void Editor::lightmap_poll() {
    if (lightmap_.state != "running") return;
    if (!engine_ || lightmap_.engine != engine_.get()) {  // the project was closed: its job is gone
        lightmap_.state = "failed";
        lightmap_.error = toolui::Text("editor.lightmap_panel.say.theBakeStoppedWithTheProject"_k);
        lightmap_.hint = toolui::Text("editor.lightmap_panel.say.openTheProjectAndBakeAgain"_k);
        return;
    }
    wake_in(0.1, "lightmap bake");
    if (lightmap_.lastPoll >= 0 && time_ - lightmap_.lastPoll < 0.1) return;
    lightmap_.lastPoll = time_;
    const CommandResult r =
        engine_->commands().call("lightmap.bake_status", Json::object({{"job", lightmap_.job}, {"apply", false}}));
    if (!r.ok) {
        lightmap_.state = "failed";
        lightmap_.error = toolui::literal_text(r.error.value("message", command_error_text(r.error)));
        lightmap_.hint = engine_text(r.error.value("hint", std::string()));
        return;
    }
    const Json& s = r.result;
    lightmap_.state = s.value("state", std::string("failed"));
    lightmap_.phase = s.value("phase", std::string());
    lightmap_.progress = s.value("progress", 0.0);
    lightmap_.elapsed = s.value("elapsedSeconds", 0.0);
    lightmap_.eta = s.contains("etaSeconds") ? s.value("etaSeconds", -1.0) : -1.0;
    lightmap_.rays = s.value("rays", std::uint64_t(0));
    if (lightmap_.state == "failed" || lightmap_.state == "cancelled") {
        lightmap_.error = lightmap_.state == "cancelled"
                              ? toolui::Text("editor.lightmap_panel.say.theBakeWasCancelledNoFile"_k)
                              : engine_text(s.value("error", std::string()));
        lightmap_.hint = engine_text(s.value("hint", std::string()));
        return;
    }
    if (lightmap_.state != "done") return;
    lightmap_.result = s.value("result", Json::object());
    // The scene it was started on is still the open one (the engine checked its own current scene; the editor's path is the second check)
    // and the game is not running: the manifest becomes SceneSettings.lightmaps, one undo step.
    const std::string manifest = s.value("manifest", std::string());
    const Json hand = s.value("handOver", Json::object());
    if (!hand.contains("settingsChanged")) {
        const std::string why = hand.value("note", std::string());
        lightmap_.note = why.empty() ? toolui::Text("editor.lightmap_panel.say.theSceneWasChangedDuringThe"_k)
                                     : toolui::literal_text(why);
    } else if (lightmap_.scene != scenePath_) {
        lightmap_.note = toolui::Text("editor.lightmap_panel.say.anotherSceneIsOpenNowScenesettings"_k,
                                      Json{{"manifest", manifest}});
    } else if (play_ != PlayState::Edit) {
        lightmap_.note = toolui::Text("editor.lightmap_panel.say.theGameIsRunningScenesettingsLightmaps"_k,
                                      Json{{"manifest", manifest}});
    } else if (world().settings().lightmaps == manifest) {
        lightmap_.note =
            toolui::Text("editor.lightmap_panel.say.theSceneAlreadyUsesTheRenderer"_k, Json{{"manifest", manifest}});
    } else {
        std::string err;
        if (scene_settings_edit("lightmaps", manifest, false, &err))
            lightmap_.note = toolui::Text("editor.lightmap_panel.say.scenesettingsLightmapsUndoTakesItBack"_k,
                                          Json{{"manifest", manifest}});
        else
            lightmap_.note =
                toolui::Text("editor.lightmap_panel.say.couldNotSetScenesettingsLightmaps"_k, Json{{"err", err}});
    }
}

void Editor::declare_lightmap_section(toolui::Ui& ui, InspectorHost& host, const InspectorDrawers&) {
    if (!engine_) return;
    LevelSections& s = level_state();
    const ToolNamed named = [&host](std::string_view name, std::string_view node) {
        host.named(std::string(name), node, true);
    };
    toolui::SectionProps head;
    head.name = "editor.panel.lightmap"_k;
    head.open = s.lightmapOpen;
    tool_mark(ui, named, "lm:section", "fold");
    const toolui::SectionResult section = toolui::section_begin(ui, "fold", head);
    if (section.changed) {
        s.lightmapOpen = section.open;
        ui.invalidate();
    }
    if (!section.open) {
        toolui::section_end(ui, section);
        return;
    }
    const bool running = lightmap_.state == "running";
    const bool playing = play_ != PlayState::Edit;
    panel_note(ui, "intro", "editor.sceneRow.lmIntro"_k);
    if (playing) panel_note(ui, "playing", "editor.sceneRow.playNote"_k, false, true, false);

    // One option: its name, and the control that `declare` makes (off while a bake runs).
    const auto row = [&](const char* key, const Text& name, const Text& tooltip, const auto& declare) {
        toolui::FormRowProps props;
        props.name = name;
        props.tooltip = tooltip;
        props.enabled = !running;
        props.reason = "editor.sceneRow.lmRunning"_k;
        toolui::form_row(ui, key, props, [&] {
            ui.row("fit", {});  // in a row the field gives up width where the Inspector is narrow
            declare(props);
            ui.close();
        });
    };
    const auto fits = [](toolui::Layout& layout) {
        layout.grow = 1.0f;
        layout.minWidth = 0.0f;
    };
    const auto number = [&](const char* key, const char* id, const Text& name, const Text& tooltip, double value,
                            double lo, double hi, int decimals, const auto& set) {
        row(key, name, tooltip, [&](const toolui::FormRowProps& base) {
            toolui::NumberFieldProps props;
            fits(props.layout);
            props.name = name;
            props.value = value;
            props.min = lo;
            props.max = hi;
            props.decimals = decimals;
            props.tooltip = tooltip;
            props.enabled = base.enabled;
            props.reason = base.reason;
            tool_mark(ui, named, id, "control");
            if (const toolui::NumberFieldResult r = toolui::number_field(ui, "control", props); r.changed)
                set(std::clamp(r.value, lo, hi));
        });
    };
    const auto choice = [&](const char* key, const char* id, const Text& name, const Text& tooltip,
                            std::span<const toolui::DropOption> options, int& index) {
        row(key, name, tooltip, [&](const toolui::FormRowProps& base) {
            toolui::DropDownProps props;
            fits(props.layout);
            props.name = name;
            props.options = options;
            props.value = options[static_cast<std::size_t>(std::clamp(index, 0, int(options.size()) - 1))].key;
            props.tooltip = tooltip;
            props.enabled = base.enabled;
            props.reason = base.reason;
            tool_mark(ui, named, id, "control");
            const toolui::DropDownResult r = toolui::drop_down(ui, "control", props);
            for (std::size_t i = 0; i < options.size(); ++i)
                if (r.changed && options[i].key == r.value) index = int(i);
        });
    };

    number("tpm", "lm:tpm", "editor.sceneRow.lmTpm"_k, "editor.sceneRow.lmTpmTip"_k, double(lightmap_.texelsPerMeter),
           0.5, 256.0, 1, [&](double v) { lightmap_.texelsPerMeter = static_cast<float>(v); });
    number("samples", "lm:samples", "editor.sceneRow.lmSamples"_k, "editor.sceneRow.lmSamplesTip"_k,
           double(lightmap_.samples), 1.0, 4096.0, 0, [&](double v) { lightmap_.samples = static_cast<int>(v); });
    number("shadow", "lm:shadowsamples", "editor.sceneRow.lmShadow"_k, "editor.sceneRow.lmShadowTip"_k,
           double(lightmap_.shadowSamples), 1.0, 256.0, 0,
           [&](double v) { lightmap_.shadowSamples = static_cast<int>(v); });

    static const std::vector<toolui::DropOption> pages = [] {
        std::vector<toolui::DropOption> out;
        for (const int size : kLightmapPageSizes)
            out.push_back({.key = std::to_string(size), .name = literal_text(std::to_string(size))});
        return out;
    }();
    static const std::vector<toolui::DropOption> skies = [] {
        std::vector<toolui::DropOption> out;
        const toolui::TextKey tips[] = {"editor.sceneRow.lmSkyAuto"_k, "editor.sceneRow.lmSkyEnvironment"_k,
                                        "editor.sceneRow.lmSkyGradient"_k, "editor.sceneRow.lmSkyAmbient"_k,
                                        "editor.sceneRow.lmSkyNone"_k};
        for (std::size_t i = 0; i < std::size(kLightmapSkies); ++i)
            out.push_back(
                {.key = kLightmapSkies[i], .name = literal_text(kLightmapSkies[i]), .tooltip = Text(tips[i])});
        return out;
    }();
    static const std::vector<toolui::DropOption> devices = [] {
        std::vector<toolui::DropOption> out;
        const char* const names[] = {"CPU", "GPU", "Auto"};
        const toolui::TextKey tips[] = {"editor.sceneRow.lmCpu"_k, "editor.sceneRow.lmGpu"_k,
                                        "editor.sceneRow.lmAuto"_k};
        for (std::size_t i = 0; i < std::size(kLightmapDevices); ++i)
            out.push_back({.key = kLightmapDevices[i], .name = literal_text(names[i]), .tooltip = Text(tips[i])});
        return out;
    }();
    choice("page", "lm:page", "editor.sceneRow.lmPage"_k, "editor.sceneRow.lmPageTip"_k, pages,
           lightmap_.pageSizeIndex);
    choice("sky", "lm:sky", "editor.sceneRow.lmSky"_k, skies[std::size_t(std::clamp(lightmap_.skyIndex, 0, 4))].tooltip,
           skies, lightmap_.skyIndex);
    const std::string deviceDoc = lightmap_device_doc(engine_.get());
    choice("device", "lm:device", "editor.sceneRow.lmDevice"_k,
           deviceDoc.empty() ? Text("editor.sceneRow.lmDeviceDoc"_k) : literal_text(deviceDoc), devices,
           lightmap_.deviceIndex);
    row("path", "editor.sceneRow.lmManifest"_k, "editor.sceneRow.lmManifestTip"_k,
        [&](const toolui::FormRowProps& base) {
            toolui::TextFieldProps props;
            fits(props.layout);
            props.name = "editor.sceneRow.lmManifest"_k;
            props.value = lightmap_.path;
            props.placeholder = "editor.sceneRow.lmManifestHint"_k;
            props.tooltip = "editor.sceneRow.lmManifestTip"_k;
            props.maxLength = 512;
            props.enabled = base.enabled;
            props.reason = base.reason;
            tool_mark(ui, named, "lm:path", "control");
            const toolui::TextFieldResult r = toolui::text_field(ui, "control", props);
            if (r.changed) lightmap_.path = r.value;
        });

    tool_mark(ui, named, "lm:showprobes", "showprobes");
    if (tool_check(ui, "showprobes", "editor.sceneRow.lmProbes"_k, showProbes_, "editor.sceneRow.lmProbesTip"_k))
        ui.invalidate();
    if (Renderer* r = engine_->renderer(); r && r->initialized()) {
        refresh_probe_cache(*r);
        if (probeStaleGroups_ > 0) {
            tool_mark(ui, named, "lm:stale", "stale");
            panel_note(ui, "stale", Text("editor.sceneRow.lmStale"_k, Json{{"count", probeStaleGroups_}}), false, true,
                       false);
        }
    }

    ui.row("buttons", panel_wrapping_row());
    toolui::ButtonProps start;
    start.name = "editor.sceneRow.lmStart"_k;
    start.tooltip = "editor.sceneRow.lmStartTip"_k;
    start.enabled = !running && !playing;
    start.reason = running ? Text("editor.sceneRow.lmStartRunning"_k) : Text("editor.sceneRow.lmStartPlaying"_k);
    tool_mark(ui, named, "lm:start", "start");
    if (toolui::button(ui, "start", start).clicked) {
        std::string err;
        if (!lightmap_start(&err)) notify(toolui::Text("editor.lightmap.say.lightmapBake"_k, Json{{"err", err}}), 2);
        ui.invalidate();
    }
    toolui::ButtonProps cancel;
    cancel.name = "editor.sceneRow.lmCancel"_k;
    cancel.tooltip = "editor.sceneRow.lmCancelTip"_k;
    cancel.enabled = running;
    cancel.reason = "editor.sceneRow.lmCancelIdle"_k;
    tool_mark(ui, named, "lm:cancel", "cancel");
    if (toolui::button(ui, "cancel", cancel).clicked) {
        lightmap_cancel();
        ui.invalidate();
    }
    ui.close();

    if (running) {
        toolui::ProgressProps bar;
        bar.name = "editor.sceneRow.lmProgress"_k;
        bar.value = static_cast<float>(std::clamp(lightmap_.progress, 0.0, 1.0));
        tool_mark(ui, named, "lm:progress", "progress");
        toolui::progress(ui, "progress", bar);
        const Text phase =
            lightmap_.phase.empty() ? Text("editor.sceneRow.lmStarting"_k) : literal_text(lightmap_.phase);
        if (lightmap_.eta >= 0)
            panel_note(ui, "phase",
                       Text("editor.sceneRow.lmEta"_k,
                            Json{{"phase", ui.strings().resolve(phase)}, {"time", seconds_text(lightmap_.eta)}}));
        else
            panel_note(ui, "phase", phase);
        if (lightmap_.rays > 0)
            panel_note(ui, "rays",
                       Text("editor.sceneRow.lmRays"_k, Json{{"rays", count_text(double(lightmap_.rays))},
                                                             {"time", seconds_text(lightmap_.elapsed)}}));
    }
    if (!lightmap_.error.empty()) {
        tool_mark(ui, named, "lm:error", "error");
        panel_note(ui, "error", lightmap_.error, lightmap_.state != "cancelled", true, false);
        if (!lightmap_.hint.empty()) panel_note(ui, "hint", lightmap_.hint);
    }
    if (lightmap_.state == "done" && lightmap_.result.is_object()) {
        const Json& res = lightmap_.result;
        panel_note(ui, "baked", "editor.sceneRow.lmBaked"_k, false, true, false);
        const Json pageList = res.value("pages", Json::array());
        tool_mark(ui, named, "lm:summary", "summary");
        panel_note(
            ui, "summary",
            Text("editor.sceneRow.lmSummary"_k, Json{{"pages", pageList.size()},
                                                     {"texels", count_text(res.value("texels", 0.0))},
                                                     {"meshes", res.value("entities", 0)},
                                                     {"rays", count_text(double(res.value("rays", std::uint64_t(0))))},
                                                     {"time", seconds_text(lightmap_.elapsed)}}),
            false, true, false);
        if (res.contains("device") && res.at("device").is_object()) {
            const Json& dev = res.at("device");
            const std::string name = dev.value("name", std::string());
            const Json words{{"name", name.empty() ? std::string() : " (" + name + ")"},
                             {"process", dev.value("process", std::string()) == "helper"
                                             ? ui.strings().resolve("editor.sceneRow.lmHelper"_k)
                                             : std::string()}};
            tool_mark(ui, named, "lm:device_used", "device");
            panel_note(ui, "device",
                       dev.value("used", std::string()) == "gpu" ? Text("editor.sceneRow.lmOnGpu"_k, words)
                                                                 : Text("editor.sceneRow.lmOnCpu"_k, words),
                       false, true, false);
            const std::string note = dev.value("note", std::string());
            if (!note.empty()) panel_note(ui, "device-note", literal_text(note));
        }
        if (res.contains("probes") && res.at("probes").is_object()) {
            const Json& probes = res.at("probes");
            tool_mark(ui, named, "lm:probes", "probes");
            panel_note(ui, "probes",
                       Text("editor.sceneRow.lmProbeCount"_k,
                            Json{{"count", probes.value("count", 0)}, {"invalid", probes.value("invalid", 0)}}),
                       false, true, false);
        }
        // A bake of a big scene has many lines: the first of each list, and how many more there are.
        constexpr std::size_t kLines = 50;
        const auto lines = [&](const char* key, const Json& list, const auto& text_of, bool bad) {
            std::size_t i = 0;
            for (const Json& entry : list) {
                if (i == kLines) break;
                panel_note(ui, key + std::to_string(i++), text_of(entry), bad, true, false);
            }
            if (list.size() > kLines)
                panel_note(ui, key + std::string("more"), literal_text(std::format("+{}", list.size() - kLines)));
        };
        lines(
            "page", pageList,
            [](const Json& p) {
                return literal_text(std::format("{}  {} x {}", p.value("file", std::string()), p.value("width", 0),
                                                p.value("height", 0)));
            },
            false);
        lines(
            "skipped", res.value("skipped", Json::array()),
            [](const Json& k) {
                return Text("editor.sceneRow.lmSkipped"_k,
                            Json{{"id", k.value("id", std::string())}, {"reason", k.value("reason", std::string())}});
            },
            false);
        lines(
            "warning", res.value("warnings", Json::array()),
            [](const Json& w) { return literal_text(w.is_string() ? w.get<std::string>() : std::string()); }, false);
        if (!lightmap_.note.empty()) {
            tool_mark(ui, named, "lm:note", "note");
            panel_note(ui, "note", lightmap_.note, false, true, false);
        }
    }
    toolui::section_end(ui, section);
}

}  // namespace fa::editor
