// The Files panel's (Panels > Project) art actions (right-click menu on a file): Make sprite sheet (a video), Fix sheet and Trace to vector
// (a picture), Retopologise (a model). Each opens one dialog with the command's main options, a Preview button (the
// command with dryRun: what it would write; model.retopo has none) and a Run button. The command runs in a child
// `factoria` process (child_command_job.h) so the UI never waits for a video decode or a trace; the result is read every
// frame by poll_browser_action, which says what was written and the next step, tells the Files panel to read the folder
// again and, after a trace, opens the new SVG in the Vector panel. Which actions a file gets, the arguments and the
// result lines are in project_browser_model.* (tested without a window).
#include <algorithm>
#include <cmath>
#include <filesystem>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "project_browser_model.h"

namespace fa::editor {

namespace stdfs = std::filesystem;
using toolui::operator""_k;
using toolui::literal_text;

namespace {

constexpr double kBrowserJobTimeoutSeconds =
    900;  // a safety net far above a decode or a trace: the commands' own caps decide
constexpr float kDialogWidth = 460.0f, kPreviewHeight = 120.0f;

toolui::Text run_label(BrowserAction a) {
    switch (a) {
        case BrowserAction::SheetFromVideo: return toolui::Text("editor.files_actions.say.makeSheet"_k);
        case BrowserAction::FixSheet: return toolui::Text("editor.files_actions.say.apply"_k);
        case BrowserAction::TraceToVector: return toolui::Text("editor.files_actions.say.trace"_k);
        case BrowserAction::Retopologise: return toolui::Text("editor.files_actions.say.retopologise"_k);
    }
    return toolui::Text("editor.files_actions.say.run"_k);
}

Json current_args(const BrowserActionUi& a, bool dryRun) {
    switch (a.action) {
        case BrowserAction::SheetFromVideo: return video_sheet_args(a.path, a.video, dryRun);
        case BrowserAction::FixSheet: return sheet_fix_args(a.path, a.fix, dryRun);
        case BrowserAction::TraceToVector: return trace_args(a.path, a.trace, dryRun);
        case BrowserAction::Retopologise: return retopo_args(a.path, a.retopo);
    }
    return Json::object();
}

toolui::Text current_problem(const BrowserActionUi& a) {
    switch (a.action) {
        case BrowserAction::SheetFromVideo: return video_sheet_problem(a.path, a.video);
        case BrowserAction::FixSheet: return sheet_fix_problem(a.path, a.fix);
        case BrowserAction::TraceToVector: return trace_problem(a.path, a.trace);
        case BrowserAction::Retopologise: return retopo_problem(a.path, a.retopo);
    }
    return {};
}

// The fields of the dialog, one row each: the name, then the control. All are off while the command runs.
struct Fields {
    toolui::Ui& ui;
    std::vector<std::pair<std::string, std::string>>& nodes;
    bool running = false;
    bool recording = false;

    void note(const char* name) {
        if (recording) nodes.emplace_back(name, ui.child_id("value"));
    }
    template <class Control>
    void row(const char* key, const toolui::Text& name, const toolui::Text& tip, Control&& control) {
        toolui::FormRowProps props;
        props.name = name;
        props.tooltip = tip;
        toolui::form_row(ui, key, props, std::forward<Control>(control));
    }
    void number(const char* key, const toolui::Text& name, const char* at, const toolui::Text& tip, double& value,
                double min, double max, int decimals, const char* unit = "") {
        row(key, name, tip, [&] {
            toolui::NumberFieldProps props;
            props.name = name;
            props.value = value;
            props.min = min;
            props.max = max;
            props.step = decimals == 0 ? 1.0 : 0.0;
            props.decimals = decimals;
            props.unit = unit;
            props.tooltip = tip;
            props.enabled = !running;
            note(at);
            if (const toolui::NumberFieldResult r = toolui::number_field(ui, "value", props); r.changed)
                value = std::clamp(r.value, min, max);
        });
    }
    void integer(const char* key, const toolui::Text& name, const char* at, const toolui::Text& tip, int& value,
                 int min, int max) {
        double v = value;
        number(key, name, at, tip, v, min, max, 0);
        value = int(std::lround(std::clamp(v, double(min), double(max))));
    }
    void text(const char* key, const toolui::Text& name, const char* at, const toolui::Text& tip,
              const toolui::Text& hint, std::string& value) {
        row(key, name, tip, [&] {
            toolui::TextFieldProps props;
            props.name = name;
            props.value = value;
            props.placeholder = hint;
            props.tooltip = tip;
            props.enabled = !running;
            note(at);
            const toolui::TextFieldResult r = toolui::text_field(ui, "value", props);
            if (r.changed || r.value != value) value = r.value;
        });
    }
    void check(const char* key, const toolui::Text& name, const char* at, const toolui::Text& tip, bool& value) {
        toolui::CheckboxProps props;
        props.name = name;
        props.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
        props.tooltip = tip;
        props.enabled = !running;
        if (recording) nodes.emplace_back(at, ui.child_id(key));
        if (const toolui::CheckResult r = toolui::checkbox(ui, key, props); r.changed) value = r.checked;
    }
    // `choices`: {key, name}.
    void choice(const char* key, const toolui::Text& name, const char* at, const toolui::Text& tip,
                std::initializer_list<std::pair<const char*, toolui::Text>> choices, std::string& value,
                bool enabled = true, const toolui::Text& why = {}) {
        row(key, name, tip, [&] {
            std::vector<toolui::DropOption> options;
            for (const auto& [k, n] : choices) options.push_back({.key = k, .name = n});
            toolui::DropDownProps props;
            props.name = name;
            props.options = options;
            props.value = value;
            props.tooltip = tip;
            props.enabled = enabled && !running;
            props.reason = why;
            note(at);
            if (const toolui::DropDownResult r = toolui::drop_down(ui, "value", props); r.changed) value = r.value;
        });
    }
};

void video_fields(Fields& f, VideoSheetForm& form) {
    f.number("fps", toolui::Text("editor.files_actions.say.framesPerSecond"_k), "proj:act:fps",
             toolui::Text("editor.files_actions.say.howManyFramesAreSampledPer"_k), form.fps, 0, 1000, 2);
    f.check("loop", toolui::Text("editor.files_actions.say.findTheBestLoop"_k), "proj:act:loop",
            toolui::Text("editor.files_actions.say.pickTheShortestPartOfThe"_k), form.loop);
    if (form.loop)
        f.integer("minloop", toolui::Text("editor.files_actions.say.fewestLoopFrames"_k), "proj:act:minloop",
                  toolui::Text("editor.files_actions.say.theLoopTheSearchPicksHas"_k), form.minLoopFrames, 1, 256);
    if (form.background != "auto" && form.background != "colour") form.background = "none";
    f.choice("background", toolui::Text("editor.files_actions.say.background"_k), "proj:act:background",
             toolui::Text("editor.files_actions.say.aFlatBackgroundColourToMake"_k),
             {{"none", toolui::Text("editor.files_actions.say.noneKeepThePicture"_k)},
              {"auto", toolui::Text("editor.files_actions.say.autoMeasureFromTheBorders"_k)},
              {"colour", toolui::Text("editor.files_actions.say.aColour"_k)}},
             form.background);
    if (form.background == "colour")
        f.text("colour", toolui::Text("editor.files_actions.say.colour"_k), "proj:act:colour",
               toolui::Text("editor.files_actions.say.theColourToKeyOutLike"_k), {}, form.colour);
    f.text("out", toolui::Text("editor.files_actions.say.saveAs"_k), "proj:act:out",
           toolui::Text("editor.files_actions.say.thePngToWriteEmptyVideo"_k),
           toolui::Text("editor.files_actions.say.videoSheetPng"_k), form.out);
}

void fix_fields(Fields& f, SheetFixForm& form, const std::string& path) {
    if (form.pivot != "center" && form.pivot != "keep") form.pivot = "feet";
    f.choice("pivot", toolui::Text("editor.files_actions.say.pivot"_k), "proj:act:pivot",
             toolui::Text("editor.files_actions.say.whatEveryFrameIsLinedUp"_k),
             {{"feet", toolui::Text("editor.files_actions.say.pivotFeet"_k)},
              {"center", toolui::Text("editor.files_actions.say.pivotCenter"_k)},
              {"keep", toolui::Text("editor.files_actions.say.pivotKeep"_k)}},
             form.pivot);
    f.check("keepmotion", toolui::Text("editor.files_actions.say.keepTheRealMotion"_k), "proj:act:keepmotion",
            toolui::Text("editor.files_actions.say.offTheCharacterStandsOnOne"_k), form.keepMotion);
    f.check("mirror", toolui::Text("editor.files_actions.say.mirrorFramesThatFaceTheOther"_k), "proj:act:mirror",
            toolui::Text("editor.files_actions.say.flipAFrameThatIsMuch"_k), form.mirror);
    f.number("fps", toolui::Text("editor.files_actions.say.framesPerSecond"_k), "proj:act:fps",
             toolui::Text("editor.files_actions.say.theNewSpeedOfEveryClip"_k), form.fps, 0, 1000, 2);
    f.integer("columns", toolui::Text("editor.files_actions.say.columns"_k), "proj:act:columns",
              toolui::Text("editor.files_actions.say.onlyForAPictureWithNo"_k), form.columns, 0, 1024);
    f.integer("rows", toolui::Text("editor.files_actions.say.rows"_k), "proj:act:rows",
              toolui::Text("editor.files_actions.say.onlyForAPictureWithNo2"_k), form.rows, 0, 1024);
    f.text("out", toolui::Text("editor.files_actions.say.saveAs"_k), "proj:act:out",
           toolui::Text("editor.files_actions.say.thePngToWriteEmptyName"_k),
           toolui::Text("editor.files_actions.say.nameFixedPng"_k), form.out);
    if (browser_same_file(form.out, path))
        f.check("replace", toolui::Text("editor.files_actions.say.replaceTheOriginal"_k), "proj:act:replace",
                toolui::Text("editor.files_actions.say.saveAsIsThePictureItself"_k), form.replaceSource);
}

void retopo_fields(Fields& f, RetopoForm& form) {
    f.integer("faces", toolui::Text("editor.files_actions.say.faces"_k), "proj:act:faces",
              toolui::Text("editor.files_actions.say.facesWantedAbout2000SuitsA"_k), form.faces, 4, 200000);
    if (form.symmetry != "x" && form.symmetry != "y" && form.symmetry != "z") form.symmetry = "none";
    f.choice("symmetry", toolui::Text("editor.files_actions.say.mirror"_k), "proj:act:symmetry",
             toolui::Text("editor.files_actions.say.rebuildTheHalfOnThePositive"_k),
             {{"none", toolui::Text("editor.files_actions.say.none"_k)},
              {"x", toolui::Text("editor.files_actions.say.acrossX"_k)},
              {"y", toolui::Text("editor.files_actions.say.acrossY"_k)},
              {"z", toolui::Text("editor.files_actions.say.acrossZ"_k)}},
             form.symmetry);
    f.number("keephard", toolui::Text("editor.files_actions.say.hardEdgesFrom"_k), "proj:act:keephard",
             toolui::Text("editor.files_actions.say.edgesSharperThanThisManyDegrees"_k), form.keepHard, 0, 180, 0,
             " deg");
    if (form.uv != "unwrap") form.uv = "hidden";
    f.choice("uv", toolui::literal_text("UVs"), "proj:act:uv",
             toolui::Text("editor.files_actions.say.whereTheNewMeshIsCut"_k),
             {{"hidden", toolui::Text("editor.files_actions.say.seamsOutOfSight"_k)},
              {"unwrap", toolui::Text("editor.files_actions.say.xatlasUnwrap"_k)}},
             form.uv);
    f.check("bake", toolui::Text("editor.files_actions.say.bakeTheOriginalSMaps"_k), "proj:act:bake",
            toolui::Text("editor.files_actions.say.normalOcclusionAndColourMapsAnd"_k), form.bake);
    std::string size = std::to_string(form.size);
    f.choice("mapsize", toolui::Text("editor.files_actions.say.mapSize"_k), "proj:act:mapsize",
             toolui::Text("editor.files_actions.say.pixelsOfEachSideOfThe"_k),
             {{"512", toolui::literal_text("512")},
              {"1024", toolui::literal_text("1024")},
              {"2048", toolui::literal_text("2048")},
              {"4096", toolui::literal_text("4096")}},
             size, form.bake, toolui::Text("editor.files_actions.say.turnOnBakeTheOriginalS"_k));
    form.size = size == "512" ? 512 : size == "2048" ? 2048 : size == "4096" ? 4096 : size == "1024" ? 1024 : form.size;
    f.text("out", toolui::Text("editor.files_actions.say.saveAs"_k), "proj:act:out",
           toolui::Text("editor.files_actions.say.theModelDocumentToWriteUnder"_k),
           toolui::Text("editor.files_actions.say.nameRetopoModelJson"_k), form.out);
    f.check("overwrite", toolui::Text("editor.files_actions.say.replaceFilesThatExist"_k), "proj:act:overwrite",
            toolui::Text("editor.files_actions.say.withoutThisTheFilesOfAn"_k), form.overwrite);
}

void trace_fields(Fields& f, TraceForm& form) {
    f.integer("colours", toolui::Text("editor.files_actions.say.colours"_k), "proj:act:colours",
              toolui::Text("editor.files_actions.say.howManyColoursTheSvgKeeps"_k), form.colours, 1, 64);
    f.integer("minarea", toolui::Text("editor.files_actions.say.smallestRegionPx"_k), "proj:act:minarea",
              toolui::Text("editor.files_actions.say.regionsOfFewerPixelsThanThis"_k), form.minArea, 0, 100000);
    toolui::ButtonProps pixel;
    pixel.name = toolui::Text("editor.files.say.pixelArt1"_k);
    pixel.enabled = !f.running;
    if (f.recording) f.nodes.emplace_back("proj:act:pixelart", f.ui.child_id("pixelart"));
    if (toolui::button(f.ui, "pixelart", pixel).clicked) {
        form.minArea = 1;
        f.ui.invalidate();
    }
    f.text("out", toolui::Text("editor.files_actions.say.saveAs"_k), "proj:act:out",
           toolui::Text("editor.files_actions.say.theSvgToWriteEmptyThe"_k),
           toolui::Text("editor.files_actions.say.pictureSvg"_k), form.out);
    f.check("overwrite", toolui::Text("editor.files_actions.say.replaceItIfItExists"_k), "proj:act:overwrite",
            toolui::Text("editor.files_actions.say.withoutThisAnExistingSvgIs"_k), form.overwrite);
}

}  // namespace

void Editor::open_browser_action(BrowserAction action, const std::string& path) {
    if (browserAct_.running) return;  // the dialog of the running command is still the one to finish
    browserAct_ = BrowserActionUi{};
    browserAct_.open = true;
    browserAct_.action = action;
    browserAct_.path = path;
}

void Editor::reset_browser_action() {
    browserJob_.cancel();  // the child is killed; what it had not finished writing is not reported
    browserJob_.wait();
    (void)browserJob_.take_result();
    browserAct_ = BrowserActionUi{};
}

void Editor::start_browser_action(bool dryRun) {
    BrowserActionUi& a = browserAct_;
    if (!engine_ || a.running || a.path.empty() || projectDir_.empty()) return;
    const toolui::Text problem = current_problem(a);
    if (!problem.empty()) {
        a.message = problem;
        a.messageBad = true;
        return;
    }
    a.runAction = a.action;
    a.runDry = dryRun;
    a.runPath = a.path;
    a.runProject = projectDir_;
    a.runCommand = browser_action_command(a.action);
    a.runArgs = current_args(a, dryRun);
    a.message = {};
    a.messageBad = false;
    if (!browserJob_.start(stdfs::path(projectDir_), a.runCommand, a.runArgs, kBrowserJobTimeoutSeconds)) {
        a.message = toolui::Text("editor.files_actions.say.anotherCommandIsStillRunningWait"_k);
        a.messageBad = true;
        return;
    }
    a.running = true;
}

void Editor::poll_browser_action() {
    BrowserActionUi& a = browserAct_;
    std::optional<ChildCommandOutcome> done = browserJob_.take_result();
    if (!done) {
        const int second = a.running ? int(browserJob_.elapsed_seconds()) : -1;
        if (a.running && shell_) {  // the dialog counts the seconds
            if (second != a.shownSecond) shell_->ui().invalidate();
            a.shownSecond = second;
            wake_in(1.0, "files");
        }
        return;
    }
    if (shell_) shell_->ui().invalidate();
    const bool mine = a.running && a.runProject == projectDir_;  // a result of another project is dropped
    a.running = false;
    if (!mine) return;
    if (done->cancelled) {
        a.message = toolui::Text("editor.files_actions.say.cancelledNothingWasReportedAndA"_k);
        a.messageBad = false;
        return;
    }
    if (!done->ok) {
        a.message = toolui::literal_text(done->error + (done->hint.empty() ? std::string() : " " + done->hint));
        a.messageBad = true;
        if (!a.open)
            notify(toolui::Text("editor.files.say.actionFailed"_k,
                                Json{{"action", browser_action_label(a.runAction)}, {"error", a.message}}),
                   2);
        return;
    }
    if (a.runDry) {
        a.previewLines = browser_action_preview(a.runAction, done->value, a.runArgs);
        Json key = a.runArgs;
        key.erase("dryRun");
        a.previewKey = key.dump();
        a.previewBad = false;
        a.message = {};
        return;
    }
    // The editor reacts as to any command (the Files panel reads the folder again, the assets are listed anew).
    CommandResult r;
    r.ok = true;
    r.result = done->value;
    after_command(a.runCommand, a.runArgs, r);
    project_files_changed();
    std::string file;
    const toolui::Text text = browser_action_done(a.runAction, done->value, file);
    const std::string next = browser_action_next_step(done->value);
    notify(next.empty() ? text : toolui::Text("editor.files.say.next"_k, Json{{"text", text}, {"next", next}}));
    if (a.runAction == BrowserAction::Retopologise && a.open && a.path == a.runPath) {
        // the report (distances, seam in sight, warnings) stays in the dialog until it is closed
        a.previewLines = browser_action_preview(a.runAction, done->value, a.runArgs);
        a.previewKey = a.runArgs.dump();
        a.message = {};
        return;
    }
    const bool stillHere = a.open && a.path == a.runPath;  // not closed or turned to another file meanwhile
    if (a.runAction == BrowserAction::TraceToVector && !file.empty() && stillHere) open_vector_document(file);
    if (stillHere) a.open = false;
    a.previewLines.clear();
    a.previewKey.clear();
}

void Editor::declare_browser_action_dialog(std::vector<std::pair<std::string, std::string>>& nodes) {
    BrowserActionUi& a = browserAct_;
    if (!a.open && !a.running) return;
    toolui::Ui& ui = shell_->ui();
    const BrowserAction act = a.action;
    const bool recording = at_recording();
    const toolui::Text problem = current_problem(a);
    const bool blocked = a.running || !problem.empty();

    toolui::DialogProps props;
    props.title = browser_action_label(act);
    props.message = literal_text(a.path);
    props.layout.width = kDialogWidth;
    const toolui::Text whyBlocked = a.running ? toolui::Text("editor.files_actions.say.theCommandIsRunning"_k)
                                              : toolui::Text("editor.files_actions.say.fixWhatIsWrittenOverThe"_k);
    if (act != BrowserAction::Retopologise)  // model.retopo has no dry run
        props.buttons.push_back({.key = "preview",
                                 .name = toolui::Text("editor.files.say.preview"_k),
                                 .enabled = !blocked,
                                 .reason = whyBlocked,
                                 .tooltip = toolui::Text("editor.files.say.runTheCommandWithDryrun"_k)});
    props.buttons.push_back({.key = "run", .name = run_label(act), .enabled = !blocked, .reason = whyBlocked});
    if (act == BrowserAction::Retopologise)
        props.buttons.back().tooltip = toolui::Text("editor.files.say.writesANewModelNext"_k);
    if (a.running)  // Escape does not stop a command
        props.buttons.push_back({.key = "stop",
                                 .name = toolui::Text("editor.files.say.cancel"_k),
                                 .tooltip = toolui::Text("editor.files.say.stopTheCommandNothingIs"_k)});
    else
        props.buttons.push_back({.key = "close", .name = toolui::Text("editor.files.say.close"_k), .cancel = true});

    toolui::DialogResult dialog = toolui::dialog_begin(ui, "editor/files-action", props);
    Fields f{ui, nodes, a.running, recording};
    switch (act) {
        case BrowserAction::SheetFromVideo: video_fields(f, a.video); break;
        case BrowserAction::FixSheet: fix_fields(f, a.fix, a.path); break;
        case BrowserAction::Retopologise: retopo_fields(f, a.retopo); break;
        case BrowserAction::TraceToVector: trace_fields(f, a.trace); break;
    }
    const auto say = [&](const char* key, const toolui::Text& text, toolui::ColorRole ink) {
        toolui::NodeDesc line;
        line.text = text;
        line.look.wrap = true;
        line.decor.ink = ink;
        ui.leaf(key, line);
    };
    if (!problem.empty()) say("problem", problem, toolui::ColorRole::Danger);
    // Preview: what the command would write, in a scrolling box so a long list of frames never grows the dialog.
    if (!a.previewLines.empty()) {
        const bool stale = a.previewKey != current_args(a, false).dump();
        say("heading",
            act == BrowserAction::Retopologise
                ? (stale ? toolui::Text("editor.files_actions.say.resultOfTheLastRunThe"_k)
                         : toolui::Text("editor.files_actions.say.result"_k))
                : (stale ? toolui::Text("editor.files_actions.say.previewTheOptionsChangedPressPreview"_k)
                         : toolui::Text("editor.files_actions.say.preview"_k)),
            toolui::ColorRole::TextDim);
        toolui::ScrollAreaProps box;
        box.name = toolui::Text("editor.files.say.preview"_k);
        box.focusable = true;
        box.layout.height = kPreviewHeight;
        if (recording) nodes.emplace_back("proj:act:preview-box", ui.child_id("preview-box"));
        toolui::scroll_area(ui, "preview-box", box, [&] {
            for (std::size_t i = 0; i < a.previewLines.size() && !ui.full(); ++i)
                say(std::to_string(i).c_str(), a.previewLines[i],
                    stale ? toolui::ColorRole::TextDim : toolui::ColorRole::Text);
        });
    }
    if (!a.message.empty()) {
        if (recording) nodes.emplace_back("proj:act:message", ui.child_id("message"));
        say("message", a.message, a.messageBad ? toolui::ColorRole::Danger : toolui::ColorRole::Text);
    }
    if (a.running) {
        if (recording) nodes.emplace_back("proj:act:working", ui.child_id("working"));
        say("working",
            toolui::Text("editor.files_actions.say.workingS"_k, Json{{"seconds", int(browserJob_.elapsed_seconds())}}),
            toolui::ColorRole::Text);
    }
    toolui::dialog_end(ui, props, dialog);
    if (recording && dialog.node != toolui::kNoNode) {
        const std::string buttons = std::string(ui.node(dialog.node).id) + "/buttons/";
        if (act != BrowserAction::Retopologise) nodes.emplace_back("proj:act:preview", buttons + "preview");
        nodes.emplace_back("proj:act:run", buttons + "run");
        if (a.running)
            nodes.emplace_back("proj:act:cancel", buttons + "stop");
        else
            nodes.emplace_back("proj:act:close", buttons + "close");
    }
    if (dialog.chosen == "preview") {
        start_browser_action(true);
        ui.invalidate();
    } else if (dialog.chosen == "run") {
        start_browser_action(false);
        ui.invalidate();
    } else if (dialog.chosen == "stop") {
        browserJob_.cancel();
    } else if (dialog.chosen == "close") {
        a.open = false;
        ui.invalidate();
    }
}

// What the agents are told besides where a widget of the dialog is (track_files, right after it): whether the run
// writes over a file of the project.
void Editor::track_browser_action(const std::string& name) {
    const BrowserActionUi& a = browserAct_;
    if (!a.open && !a.running) return;
    if (name != "proj:act:run" || !agent_listening()) return;
    // The person ticked the box, or the command writes over its own earlier file by itself.
    bool replaces = (a.action == BrowserAction::Retopologise && a.retopo.overwrite) ||
                    (a.action == BrowserAction::TraceToVector && a.trace.overwrite);
    if (a.action == BrowserAction::SheetFromVideo || a.action == BrowserAction::FixSheet) {
        const bool video = a.action == BrowserAction::SheetFromVideo;
        std::string out = video ? a.video.out : a.fix.out;
        if (out.empty()) out = a.path.substr(0, a.path.find_last_of('.')) + (video ? "_sheet.png" : "_fixed.png");
        replaces = fs::exists(projectDir_ + "/" + out);
    }
    agent_replaces(name, replaces);
}

}  // namespace fa::editor
