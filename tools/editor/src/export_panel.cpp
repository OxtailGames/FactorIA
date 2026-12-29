#include "export_panel.h"

#include "editor_strings.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "panel_parts.h"
#include "platform_settings.h"
#include "settings_platform_page.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr float kOutputHeight = 160.0f;  // of the build's output, logical units

const char* label_of(const std::string& platform) {
    const ExportTarget* t = find_export_target(platform);
    return t ? t->label : platform.c_str();
}

Text said(toolui::Ui& ui, toolui::TextKey key, const std::string& after) {
    return literal_text(std::string(ui.strings().resolve(key)) + after);
}

std::string id_of(toolui::Ui& ui, toolui::NodeIndex node) {
    return node == toolui::kNoNode ? std::string() : std::string(ui.node(node).id);
}

}  // namespace

std::string export_time_text(double s) {
    if (s < 1.0) return std::format("{:.0f} ms", s * 1000.0);
    if (s < 60.0) return std::format("{:.1f} s", s);
    return std::format("{}m {:02}s", int(s / 60.0), int(std::fmod(s, 60.0)));
}

std::string export_problem_row(const std::string& text) {
    // "factoria.json#/export/android/signing/alias: ..." or "export.android.format".
    std::string pointer;
    auto part = [](char c) { return std::isalnum(static_cast<unsigned char>(c)) != 0 || c == '_' || c == '-'; };
    auto take = [&](std::size_t at, char separator) {
        std::string out;
        while (at < text.size() &&
               (part(text[at]) || (text[at] == separator && at + 1 < text.size() && part(text[at + 1]))))
            out += text[at] == separator ? '/' : text[at], ++at;
        return out;
    };
    if (const std::size_t at = text.find("factoria.json#/"); at != std::string::npos)
        pointer = "/" + take(at + 15, '/');
    else if (const std::size_t dot = text.find("export."); dot != std::string::npos)
        pointer = "/export/" + take(dot + 7, '.');
    if (pointer.ends_with("/signing")) pointer += "/keystore";  // the first thing to give
    // The longest prefix that has a row: "/export/android/permissions/x" goes to the permissions.
    while (pointer.size() > 1) {
        if (const std::string_view row = settings_row_of(pointer); !row.empty()) return std::string(row);
        pointer.resize(pointer.rfind('/'));
    }
    return {};
}

bool ExportPanel::press(toolui::Ui& ui, std::string name, std::string_view key, const Text& label, bool enabled,
                        const Text& reason, const Text& tip) {
    toolui::ButtonProps props;
    props.name = label;
    props.enabled = enabled;
    props.reason = reason;
    props.tooltip = tip;
    const toolui::ToggleResult button = toolui::button(ui, key, props);
    mark(std::move(name), id_of(ui, button.node));
    return button.clicked;
}

void ExportPanel::declare(toolui::Ui& ui, const ExportViewState& view) {
    nodes_.clear();
    toolui::Layout body = panel_filling();
    body.padding(toolui::Space::X8);
    body.gap = toolui::Space::X6;
    ui.scroll("body", body);
    if (!view.hasProject) {
        panel_note(ui, "noProject", "editor.exportPanel.noProject"_k);
        ui.close();
        return;
    }
    panel_note(ui, "intro", Text("editor.exportPanel.intro"_k, Json{{"project", view.projectName}}));
    ui.row("top", panel_wrapping_row());
    if (press(ui, "exp:settings", "settings", "editor.exportPanel.platformSettings"_k, true, {},
              "editor.exportPanel.platformSettingsTip"_k))
        act(ExportAct::PlatformSettings);
    ui.close();
    if (view.settingsUnsaved)
        panel_note(ui, "unsavedSettings", "editor.exportPanel.unsavedSettings"_k, false, true, false);
    if (view.sceneUnsaved) {
        panel_note(ui, "unsavedScene", "editor.exportPanel.unsavedScene"_k, false, true, false);
        ui.row("save", panel_wrapping_row());
        if (press(ui, "exp:save-scene", "scene", "editor.exportPanel.saveScene"_k, view.canSaveScene,
                  "editor.exportPanel.saveSceneReason"_k))
            act(ExportAct::SaveScene);
        ui.close();
    }
    declare_folder(ui, view);
    toolui::separator(ui, "split");
    for (std::size_t i = 0; i < export_targets().size(); ++i) declare_platform(ui, view, i);
    declare_report(ui, view);
    ui.close();
}

void ExportPanel::declare_folder(toolui::Ui& ui, const ExportViewState& view) {
    ExportModel& model = *view.model;
    toolui::heading(ui, "folder", {.text = "editor.exportPanel.folder"_k});
    toolui::TextFieldProps field;
    field.name = "editor.exportPanel.folder"_k;
    field.value = model.settings.outDir;
    field.placeholder = literal_text(view.parent);
    field.tooltip = Text("editor.exportPanel.folderTip"_k, Json{{"path", view.parent}});
    const toolui::TextFieldResult out = toolui::text_field(ui, "outdir", field);
    mark("exp:outdir", id_of(ui, out.node));
    if (out.changed) {
        model.settings.outDir = out.value;
        model.invalidate();
    }
    ui.row("folderButtons", panel_wrapping_row());
    if (press(ui, "exp:choose-dir", "choose", "editor.exportPanel.choose"_k)) act(ExportAct::ChooseFolder);
    if (press(ui, "exp:default-dir", "default", "editor.exportPanel.default"_k, !model.settings.outDir.empty(),
              "editor.exportPanel.defaultReason"_k, "editor.exportPanel.defaultTip"_k)) {
        model.settings.outDir.clear();
        model.invalidate();
    }
    if (press(ui, "exp:show-dir", "show", Text("editor.exportPanel.showIn"_k, Json{{"manager", view.fileManager}}),
              model.found.folderExists, "editor.exportPanel.showInReason"_k))
        act(ExportAct::ShowFolder);
    ui.close();
    toolui::LabelProps note;
    note.text = "editor.exportPanel.replaces"_k;
    note.tooltip = "editor.exportPanel.replacesTip"_k;
    note.wrap = note.dim = true;
    toolui::label(ui, "replaces", note);
    toolui::CheckboxProps release;
    release.name = "editor.exportPanel.release"_k;
    release.value = model.settings.release ? toolui::CheckState::On : toolui::CheckState::Off;
    release.tooltip = "editor.exportPanel.releaseTip"_k;
    release.enabled = !model.job.running();
    release.reason = "editor.exportPanel.running"_k;
    const toolui::CheckResult box = toolui::checkbox(ui, "release", release);
    mark("exp:release", id_of(ui, box.node));
    if (box.changed) {
        model.settings.release = box.checked;
        model.invalidate();
    }
}

void ExportPanel::declare_platform(toolui::Ui& ui, const ExportViewState& view, std::size_t index) {
    ExportModel& model = *view.model;
    const ExportTarget& t = export_targets()[index];
    const std::string platform = t.platform;
    const ExportStatus* status = model.row(platform);
    const bool busy = model.job.running();
    const bool android = platform == "android", windows = platform == "windows";

    toolui::Layout block;
    block.gap = toolui::Space::X4;
    block.shrink = 0.0f;
    ui.column(platform, block);
    ui.row("head", panel_wrapping_row());
    toolui::heading(ui, "name", {.text = literal_text(t.label)});
    toolui::BadgeProps badge;
    badge.text = !status         ? Text("editor.exportPanel.checking"_k)
                 : status->ready ? Text("editor.exportPanel.ready"_k)
                                 : Text("editor.exportPanel.unavailable"_k);
    badge.tone = !status ? toolui::Tone::Neutral : status->ready ? toolui::Tone::Success : toolui::Tone::Error;
    toolui::badge(ui, "state", badge);
    ui.close();
    ui.row("go", panel_wrapping_row());
    if (press(ui, "exp:" + platform, "export", Text("editor.exportPanel.export"_k, Json{{"platform", t.label}}),
              !busy && status && status->ready,
              busy      ? Text("editor.exportPanel.running"_k)
              : !status ? Text("editor.exportPanel.checking"_k)
                        : Text("editor.exportPanel.unavailableReason"_k)))
        act(ExportAct::Export, platform);
    ui.close();

    const std::string format = android   ? model.found.saved.android.format
                               : windows ? model.found.saved.windows.format
                                         : std::string();
    auto problem = [&](std::string_view key, const std::string& row) {
        if (row.empty()) return;
        ui.row(key, panel_wrapping_row());
        if (press(ui, "exp:problem:" + platform + ":" + row, "open", "editor.exportPanel.openSetting"_k, true, {},
                  literal_text(row)))
            act(ExportAct::Setting, row);
        ui.close();
    };
    if (status && status->ready) {
        toolui::LabelProps note;
        note.text = literal_text(export_target_note(t, format));
        note.wrap = true;
        std::string where = status->plan.outputDir;
        if (!status->plan.artifact.empty()) where += "\n" + status->plan.artifact;
        if (!status->plan.player.empty()) where += "\n" + status->plan.player;
        note.tooltip = literal_text(where);
        toolui::label(ui, "note", note);
        if (status->plan.mode == "prebuilt")
            panel_note(ui, "mode",
                       android ? Text("editor.exportPanel.mode.prebuiltAndroid"_k)
                               : Text("editor.exportPanel.mode.prebuilt"_k));
        else if (status->plan.mode == "source")
            panel_note(ui, "mode", "editor.exportPanel.mode.source"_k);
        std::string row;
        for (std::size_t i = 0; i < status->plan.warnings.size(); ++i) {
            const std::string& warning = status->plan.warnings[i];
            panel_note(ui, "warning" + std::to_string(i), literal_text(warning), false, true, false);
            if (row.empty()) row = export_problem_row(warning);
        }
        problem("fix", row);
    } else if (status) {
        panel_note(ui, "why", said(ui, "editor.exportPanel.notHere"_k, export_error_text(status->error)), true);
        if (!status->hint.empty()) panel_note(ui, "hint", said(ui, "editor.exportPanel.howToFix"_k, status->hint));
        problem("fix", export_problem_row(status->error + " " + status->hint));
    }

    if (status && view.setupActions) {
        const std::vector<SetupAction> actions = view.setupActions(platform, *status);
        for (const SetupAction& action : actions) {
            if (!action.why.empty()) panel_note(ui, "setupWhy:" + action.key, literal_text(action.why));
            ui.row("setup:" + action.key, panel_wrapping_row());
            if (press(ui, "exp:setup:" + platform + ":" + action.key, "run", literal_text(action.label),
                      !view.setupBusy && !busy, "editor.exportPanel.setupBusy"_k, literal_text(action.tooltip))) {
                setup_ = action;
                act(ExportAct::Setup);
            }
            ui.close();
        }
    }

    if (android || windows) {  // saved in factoria.json when changed here
        const std::vector<SettingsChoice>& choices = android ? android_formats() : windows_formats();
        std::vector<toolui::DropOption> options;
        options.reserve(choices.size());
        for (const SettingsChoice& c : choices) {
            const std::string id = platform + ".format." + c.value;
            toolui::DropOption option{.key = c.value, .name = described(ui.strings(), "choice", id, c.label)};
            option.tooltip = described(ui.strings(), "choiceNote", id, c.note);
            options.push_back(std::move(option));
        }
        toolui::DropDownProps props;
        props.name = "editor.exportPanel.format"_k;
        props.options = options;
        props.value = format;
        props.tooltip =
            android ? Text("editor.exportPanel.formatAndroid"_k) : Text("editor.exportPanel.formatWindows"_k);
        props.enabled = !busy && !model.found.rows.empty() && model.found.savedError.empty();
        props.reason = busy                             ? Text("editor.exportPanel.running"_k)
                       : model.found.savedError.empty() ? Text("editor.exportPanel.checking"_k)
                                                        : literal_text(export_error_text(model.found.savedError));
        const toolui::DropDownResult chosen = toolui::drop_down(ui, "format", props);
        mark(android ? "exp:android-format" : "exp:windows-format", id_of(ui, chosen.node));
        if (chosen.changed && chosen.value != format) act(ExportAct::Format, platform + ":" + chosen.value);
        if (!model.found.savedError.empty())
            panel_note(ui, "saved",
                       said(ui, "editor.exportPanel.savedError"_k, export_error_text(model.found.savedError)), true);
    }

    ui.row("more", panel_wrapping_row());
    if (settings_tab_for_platform(platform))
        if (press(ui, "exp:settings:" + platform, "settings", "editor.exportPanel.settings"_k, true, {},
                  Text("editor.exportPanel.settingsTip"_k, Json{{"platform", t.label}})))
            act(ExportAct::Settings, platform);
    if (platform == "web") {
        toolui::CheckboxProps single;
        single.name = "editor.exportPanel.singleFile"_k;
        single.value = model.settings.webSingleFile ? toolui::CheckState::On : toolui::CheckState::Off;
        single.tooltip = "editor.exportPanel.singleFileTip"_k;
        single.enabled = !busy;
        single.reason = "editor.exportPanel.running"_k;
        const toolui::CheckResult box = toolui::checkbox(ui, "single", single);
        mark("exp:web-single-file", id_of(ui, box.node));
        if (box.changed) {
            model.settings.webSingleFile = box.checked;
            model.invalidate();
        }
        if (press(ui, "exp:play-phone", "phone", "editor.exportPanel.playPhone"_k, true, {},
                  "editor.exportPanel.playPhoneTip"_k))
            act(ExportAct::PlayOnPhone);
    }
    if (export_needs_player(platform)) {
        if (press(ui, "exp:choose-player:" + platform, "choose", "editor.exportPanel.choosePlayer"_k, !busy,
                  "editor.exportPanel.running"_k,
                  Text("editor.exportPanel.choosePlayerTip"_k, Json{{"platform", t.label}})))
            act(ExportAct::ChoosePlayer, platform);
        if (model.settings.players.contains(platform))
            if (press(ui, "exp:clear-player:" + platform, "clear", "editor.exportPanel.clearPlayer"_k, !busy,
                      "editor.exportPanel.running"_k)) {
                model.settings.players.erase(platform);
                model.invalidate();
            }
    }
    ui.close();
    toolui::separator(ui, "end");
    ui.close();
}

void ExportPanel::declare_report(toolui::Ui& ui, const ExportViewState& view) {
    ExportModel& model = *view.model;
    toolui::Layout block;
    block.gap = toolui::Space::X4;
    block.shrink = 0.0f;
    reportId_ = id_of(ui, ui.column("report", block));
    outputId_.clear();
    ExportJob& job = model.job;
    if (job.running()) {
        ui.row("running", panel_wrapping_row());
        const Text what = Text(job.cancelling() ? "editor.exportPanel.cancelling"_k : "editor.exportPanel.exporting"_k,
                               Json{{"platform", label_of(job.platform())}});
        toolui::busy(ui, "spin", {.name = what, .showName = true});
        ui.close();
        ui.row("cancelRow", panel_wrapping_row());
        if (press(ui, "exp:cancel", "cancel", "editor.exportPanel.cancel"_k, !job.cancelling(),
                  "editor.exportPanel.cancelReason"_k, "editor.exportPanel.cancelTip"_k))
            job.cancel();
        ui.close();
        if (const std::string line = job.progress_line(); !line.empty()) panel_note(ui, "progress", literal_text(line));
        const std::vector<std::string> lines = job.recent_lines();
        if (!lines.empty()) {
            toolui::section(ui, "output", {.name = "editor.exportPanel.output"_k}, [&] {
                toolui::Layout area;
                area.height = kOutputHeight;
                area.shrink = 0.0f;
                outputId_ = id_of(ui, ui.scroll("lines", area, "editor.exportPanel.output"_k));
                std::string all;
                for (const std::string& l : lines) all += l + '\n';
                all.pop_back();
                toolui::LabelProps text;
                text.text = literal_text(std::move(all));
                text.wrap = text.selectable = true;
                text.font = toolui::FontStep::Small;
                text.layout.shrink = 0.0f;
                toolui::label(ui, "text", text);
                ui.close();
                outputMoved_ = lines.size() != outputLines_ || lines.back() != outputLast_;
                outputLines_ = lines.size();
                outputLast_ = lines.back();
            });
        }
    } else if (!model.last) {
        panel_note(ui, "none", "editor.exportPanel.none"_k);
    } else if (model.last->ok) {
        declare_success(ui, view, *model.last);
    } else if (model.last->cancelled) {
        panel_note(ui, "cancelled",
                   Text("editor.exportPanel.cancelled"_k, Json{{"platform", label_of(model.last->platform)},
                                                               {"time", export_time_text(model.last->seconds)}}),
                   false, true, false);
        panel_note(ui, "again", "editor.exportPanel.cancelledAgain"_k);
    } else {
        const ExportOutcome& done = *model.last;
        const Text failed = Text("editor.exportPanel.failed"_k, Json{{"platform", label_of(done.platform)}});
        panel_note(ui, "failed", literal_text(ui.strings().resolve(failed) + export_error_text(done.error)), true);
        if (!done.hint.empty())
            panel_note(ui, "hint", said(ui, "editor.exportPanel.howToFix"_k, done.hint), false, true, false);
        const std::string row = export_problem_row(done.error + " " + done.hint);
        ui.row("after", panel_wrapping_row());
        if (!row.empty())
            if (press(ui, "exp:problem:report:" + row, "open", "editor.exportPanel.openSetting"_k, true, {},
                      literal_text(row)))
                act(ExportAct::Setting, row);
        if (press(ui, "exp:copy-report", "copy", "editor.exportPanel.copyReport"_k))
            act(ExportAct::Copy, export_report_text(done));
        ui.close();
    }
    ui.close();
}

void ExportPanel::declare_success(toolui::Ui& ui, const ExportViewState& view, const ExportOutcome& done) {
    const ExportReport& r = done.report;
    const Text show = Text("editor.exportPanel.showIn"_k, Json{{"manager", view.fileManager}});
    panel_note(ui, "done",
               Text("editor.exportPanel.done"_k,
                    Json{{"platform", label_of(done.platform)}, {"time", export_time_text(done.seconds)}}),
               false, true, false);
    auto line = [&](std::string_view key, std::string text) {
        toolui::LabelProps props;
        props.text = literal_text(std::move(text));
        props.wrap = props.selectable = true;
        toolui::label(ui, key, props);
    };
    if (!r.artifact.empty()) {  // the APK / AAB that was built
        const std::string kind = export_format_label(r.format);
        const std::string built = kind.empty() ? std::string(ui.strings().resolve("editor.exportPanel.built"_k)) : kind;
        line("artifact",
             built + ": " + r.artifact + (done.artifactBytes ? " (" + export_size_text(done.artifactBytes) + ")" : ""));
        ui.row("artifactButtons", panel_wrapping_row());
        if (press(ui, "exp:reveal-artifact", "show", show)) act(ExportAct::RevealArtifact);
        if (press(ui, "exp:copy-artifact", "copy", "editor.exportPanel.copyFile"_k)) act(ExportAct::Copy, r.artifact);
        ui.close();
    }
    line("folder", std::string(ui.strings().resolve("editor.exportPanel.outputFolder"_k)) + r.outputDir);
    ui.row("folderButtons", panel_wrapping_row());
    if (press(ui, "exp:reveal", "show", show)) act(ExportAct::OpenOutput);
    if (press(ui, "exp:copy-path", "path", "editor.exportPanel.copyPath"_k)) act(ExportAct::Copy, r.outputDir);
    if (press(ui, "exp:copy-report", "report", "editor.exportPanel.copyReport"_k))
        act(ExportAct::Copy, export_report_text(done));
    ui.close();
    panel_note(ui, "size",
               Text("editor.exportPanel.size"_k, Json{{"size", export_size_text(done.bytes)},
                                                      {"files", std::to_string(r.files.size())},
                                                      {"notices", r.notices}}));
    if (!r.format.empty())
        panel_note(ui, "format", said(ui, "editor.exportPanel.formatLine"_k, export_format_label(r.format)));
    if (!r.mode.empty()) panel_note(ui, "mode", said(ui, "editor.exportPanel.modeLine"_k, r.mode));
    if (const auto geometry = export_geometry_rows(r); !geometry.empty()) {
        toolui::heading(
            ui, "models",
            {.text = Text("editor.exportPanel.models"_k, Json{{"rewritten", std::to_string(geometry.size())},
                                                              {"total", std::to_string(r.geometry.size())}})});
        for (std::size_t i = 0; i < geometry.size(); ++i) {
            toolui::LabelProps props;
            props.text = literal_text("- " + geometry[i].text);
            props.wrap = true;
            props.tooltip = literal_text(geometry[i].notes);
            toolui::label(ui, "model" + std::to_string(i), props);
        }
    }
    if (!r.warnings.empty()) {
        toolui::heading(ui, "warnings", {.text = "editor.exportPanel.warnings"_k});
        for (std::size_t i = 0; i < r.warnings.size(); ++i) line("warned" + std::to_string(i), "- " + r.warnings[i]);
    }
    if (!r.nextSteps.empty()) {
        toolui::heading(ui, "next", {.text = "editor.exportPanel.nextSteps"_k});
        for (std::size_t i = 0; i < r.nextSteps.size(); ++i)
            line("step" + std::to_string(i), std::to_string(i + 1) + ". " + r.nextSteps[i]);
    }
}

void ExportPanel::after_layout(toolui::Ui& ui) {
    if (!outputId_.empty()) {
        if (const toolui::Node* area = ui.find(outputId_)) {
            // It follows the last line, unless the user scrolled up to read.
            if (outputMoved_ && outputAtEnd_) {
                ui.set_scroll(outputId_, {0.0f, float(1 << 20)});  // the end: kept inside the content
                outputMoved_ = false;
            } else {
                outputAtEnd_ = area->scroll.y + area->rect.h >= area->contentSize.y - 4.0f;
            }
        }
    }
    if (showReport_ > 0 && !reportId_.empty()) {
        ui.scroll_into_view(reportId_);
        --showReport_;
    }
}

}  // namespace fa::editor
