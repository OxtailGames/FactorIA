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

const char* run_label(BrowserAction a) {
    switch (a) {
        case BrowserAction::SheetFromVideo: return "Make sheet";
        case BrowserAction::FixSheet: return "Apply";
        case BrowserAction::TraceToVector: return "Trace";
        case BrowserAction::Retopologise: return "Retopologise";
    }
    return "Run";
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

std::string current_problem(const BrowserActionUi& a) {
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
    void row(const char* key, const char* name, const char* tip, Control&& control) {
        toolui::FormRowProps props;
        props.name = literal_text(name);
        props.tooltip = literal_text(tip);
        toolui::form_row(ui, key, props, std::forward<Control>(control));
    }
    void number(const char* key, const char* name, const char* at, const char* tip, double& value, double min,
                double max, int decimals, const char* unit = "") {
        row(key, name, tip, [&] {
            toolui::NumberFieldProps props;
            props.name = literal_text(name);
            props.value = value;
            props.min = min;
            props.max = max;
            props.step = decimals == 0 ? 1.0 : 0.0;
            props.decimals = decimals;
            props.unit = unit;
            props.tooltip = literal_text(tip);
            props.enabled = !running;
            note(at);
            if (const toolui::NumberFieldResult r = toolui::number_field(ui, "value", props); r.changed)
                value = std::clamp(r.value, min, max);
        });
    }
    void integer(const char* key, const char* name, const char* at, const char* tip, int& value, int min, int max) {
        double v = value;
        number(key, name, at, tip, v, min, max, 0);
        value = int(std::lround(std::clamp(v, double(min), double(max))));
    }
    void text(const char* key, const char* name, const char* at, const char* tip, const std::string& hint,
              std::string& value) {
        row(key, name, tip, [&] {
            toolui::TextFieldProps props;
            props.name = literal_text(name);
            props.value = value;
            props.placeholder = literal_text(hint);
            props.tooltip = literal_text(tip);
            props.enabled = !running;
            note(at);
            const toolui::TextFieldResult r = toolui::text_field(ui, "value", props);
            if (r.changed || r.value != value) value = r.value;
        });
    }
    void check(const char* key, const char* name, const char* at, const char* tip, bool& value) {
        toolui::CheckboxProps props;
        props.name = literal_text(name);
        props.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
        props.tooltip = literal_text(tip);
        props.enabled = !running;
        if (recording) nodes.emplace_back(at, ui.child_id(key));
        if (const toolui::CheckResult r = toolui::checkbox(ui, key, props); r.changed) value = r.checked;
    }
    // `choices`: {key, name}.
    void choice(const char* key, const char* name, const char* at, const char* tip,
                std::initializer_list<std::pair<const char*, const char*>> choices, std::string& value,
                bool enabled = true, const char* why = "") {
        row(key, name, tip, [&] {
            std::vector<toolui::DropOption> options;
            for (const auto& [k, n] : choices) options.push_back({.key = k, .name = literal_text(n)});
            toolui::DropDownProps props;
            props.name = literal_text(name);
            props.options = options;
            props.value = value;
            props.tooltip = literal_text(tip);
            props.enabled = enabled && !running;
            props.reason = literal_text(why);
            note(at);
            if (const toolui::DropDownResult r = toolui::drop_down(ui, "value", props); r.changed) value = r.value;
        });
    }
};

void video_fields(Fields& f, VideoSheetForm& form) {
    f.number("fps", "Frames per second", "proj:act:fps",
             "How many frames are sampled per second of video (up to 60). 0 uses the video's own rate.", form.fps, 0,
             1000, 2);
    f.check("loop", "Find the best loop", "proj:act:loop",
            "Pick the shortest part of the run that repeats best, so the clip loops without a jump. Off keeps every "
            "frame and plays it once.",
            form.loop);
    if (form.loop)
        f.integer("minloop", "Fewest loop frames", "proj:act:minloop",
                  "The loop the search picks has at least this many frames.", form.minLoopFrames, 1, 256);
    if (form.background != "auto" && form.background != "colour") form.background = "none";
    f.choice("background", "Background", "proj:act:background",
             "A flat background colour to make transparent in every frame. Auto measures it from the borders of the "
             "video.",
             {{"none", "None (keep the picture)"}, {"auto", "Auto (measure from the borders)"}, {"colour", "A colour"}},
             form.background);
    if (form.background == "colour")
        f.text("colour", "Colour", "proj:act:colour", "The colour to key out, like #00ff00.", "", form.colour);
    f.text("out", "Save as", "proj:act:out",
           "The PNG to write. Empty: <video name>_sheet.png next to the video. An existing file is replaced.",
           "<video>_sheet.png", form.out);
}

void fix_fields(Fields& f, SheetFixForm& form, const std::string& path) {
    if (form.pivot != "center" && form.pivot != "keep") form.pivot = "feet";
    f.choice("pivot", "Pivot", "proj:act:pivot",
             "What every frame is lined up on: feet (the lowest ink row on one baseline, the body on one column), "
             "center (the middle of the ink) or keep (nothing moves; only the cell is unified).",
             {{"feet", "feet"}, {"center", "center"}, {"keep", "keep"}}, form.pivot);
    f.check("keepmotion", "Keep the real motion", "proj:act:keepmotion",
            "Off: the character stands on one column. On: it keeps its path across the cell and only one-frame jitter "
            "is removed.",
            form.keepMotion);
    f.check("mirror", "Mirror frames that face the other way", "proj:act:mirror",
            "Flip a frame that is much closer to its neighbours mirrored (clips of 3 frames or more).", form.mirror);
    f.number("fps", "Frames per second", "proj:act:fps", "The new speed of every clip. 0 keeps the sheet's own.",
             form.fps, 0, 1000, 2);
    f.integer("columns", "Columns", "proj:act:columns",
              "Only for a picture with no sheet entry: frames per row. 0 uses the sheet entry.", form.columns, 0, 1024);
    f.integer("rows", "Rows", "proj:act:rows",
              "Only for a picture with no sheet entry: number of rows. 0 uses the sheet entry.", form.rows, 0, 1024);
    f.text("out", "Save as", "proj:act:out",
           "The PNG to write. Empty: <name>_fixed.png next to the picture; the original is kept.", "<name>_fixed.png",
           form.out);
    if (browser_same_file(form.out, path))
        f.check("replace", "Replace the original", "proj:act:replace",
                "Save as is the picture itself: applying overwrites it. Leave it off to keep the original.",
                form.replaceSource);
}

void retopo_fields(Fields& f, RetopoForm& form) {
    f.integer("faces", "Faces", "proj:act:faces",
              "Faces wanted, about: 2000 suits a prop, 8000 to 20000 a character.", form.faces, 4, 200000);
    if (form.symmetry != "x" && form.symmetry != "y" && form.symmetry != "z") form.symmetry = "none";
    f.choice("symmetry", "Mirror", "proj:act:symmetry",
             "Rebuild the half on the positive side of the plane through the origin and mirror it, so both sides "
             "match.",
             {{"none", "None"}, {"x", "Across X"}, {"y", "Across Y"}, {"z", "Across Z"}}, form.symmetry);
    f.number("keephard", "Hard edges from", "proj:act:keephard",
             "Edges sharper than this many degrees stay sharp edges. 180 keeps none.", form.keepHard, 0, 180, 0,
             " deg");
    if (form.uv != "unwrap") form.uv = "hidden";
    f.choice("uv", "UVs", "proj:act:uv", "Where the new mesh is cut to lie flat.",
             {{"hidden", "Seams out of sight"}, {"unwrap", "xatlas unwrap"}}, form.uv);
    f.check("bake", "Bake the original's maps", "proj:act:bake",
            "Normal, occlusion and colour maps (and metal-rough and emissive when it has them) taken from the dense "
            "mesh. Off: the new mesh keeps the material factors but none of the pictures.",
            form.bake);
    std::string size = std::to_string(form.size);
    f.choice("mapsize", "Map size", "proj:act:mapsize",
             "Pixels of each side of the maps. Larger keeps finer detail and takes longer.",
             {{"512", "512"}, {"1024", "1024"}, {"2048", "2048"}, {"4096", "4096"}}, size, form.bake,
             "Turn on \"Bake the original's maps\" first.");
    form.size = size == "512" ? 512 : size == "2048" ? 2048 : size == "4096" ? 4096 : size == "1024" ? 1024 : form.size;
    f.text("out", "Save as", "proj:act:out",
           "The model document to write, under assets/. Empty: <name>_retopo.model.json next to the source, which is "
           "never changed.",
           "<name>_retopo.model.json", form.out);
    f.check("overwrite", "Replace files that exist", "proj:act:overwrite",
            "Without this the files of an earlier run are only remade with the same options and if nobody changed them.",
            form.overwrite);
}

void trace_fields(Fields& f, TraceForm& form) {
    f.integer("colours", "Colours", "proj:act:colours",
              "How many colours the SVG keeps (1 to 64). A picture with fewer keeps its own.", form.colours, 1, 64);
    f.integer("minarea", "Smallest region (px)", "proj:act:minarea",
              "Regions of fewer pixels than this are merged into their neighbour. For pixel art use 1.", form.minArea,
              0, 100000);
    toolui::ButtonProps pixel;
    pixel.name = literal_text("Pixel art: 1");
    pixel.enabled = !f.running;
    if (f.recording) f.nodes.emplace_back("proj:act:pixelart", f.ui.child_id("pixelart"));
    if (toolui::button(f.ui, "pixelart", pixel).clicked) {
        form.minArea = 1;
        f.ui.invalidate();
    }
    f.text("out", "Save as", "proj:act:out", "The .svg to write. Empty: the picture's name with .svg.",
           "<picture>.svg", form.out);
    f.check("overwrite", "Replace it if it exists", "proj:act:overwrite",
            "Without this an existing .svg is kept and the trace stops with a message.", form.overwrite);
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
    const std::string problem = current_problem(a);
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
    a.message.clear();
    a.messageBad = false;
    if (!browserJob_.start(stdfs::path(projectDir_), a.runCommand, a.runArgs, kBrowserJobTimeoutSeconds)) {
        a.message = "Another command is still running: wait for it or press Cancel.";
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
        a.message = "Cancelled: nothing was reported, and a file may have been written: check the Project panel. Run "
                    "it again when you are ready.";
        a.messageBad = false;
        return;
    }
    if (!done->ok) {
        a.message = done->error + (done->hint.empty() ? std::string() : " " + done->hint);
        a.messageBad = true;
        if (!a.open) notify(std::string(browser_action_label(a.runAction)) + " failed: " + a.message, 2);
        return;
    }
    if (a.runDry) {
        a.previewLines = browser_action_preview(a.runAction, done->value, a.runArgs);
        Json key = a.runArgs;
        key.erase("dryRun");
        a.previewKey = key.dump();
        a.previewBad = false;
        a.message.clear();
        return;
    }
    // The editor reacts as to any command (the Files panel reads the folder again, the assets are listed anew).
    CommandResult r;
    r.ok = true;
    r.result = done->value;
    after_command(a.runCommand, a.runArgs, r);
    project_files_changed();
    std::string file;
    const std::string text = browser_action_done(a.runAction, done->value, file);
    const std::string next = browser_action_next_step(done->value);
    notify(text + (next.empty() ? std::string() : " Next: " + next));
    if (a.runAction == BrowserAction::Retopologise && a.open && a.path == a.runPath) {
        // the report (distances, seam in sight, warnings) stays in the dialog until it is closed
        a.previewLines = browser_action_preview(a.runAction, done->value, a.runArgs);
        a.previewKey = a.runArgs.dump();
        a.message.clear();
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
    const std::string problem = current_problem(a);
    const bool blocked = a.running || !problem.empty();

    toolui::DialogProps props;
    props.title = literal_text(browser_action_label(act));
    props.message = literal_text(a.path);
    props.layout.width = kDialogWidth;
    const char* whyBlocked = a.running ? "The command is running." : "Fix what is written over the buttons first.";
    if (act != BrowserAction::Retopologise)  // model.retopo has no dry run
        props.buttons.push_back(
            {.key = "preview",
             .name = literal_text("Preview"),
             .enabled = !blocked,
             .reason = literal_text(whyBlocked),
             .tooltip = literal_text("Run the command with dryRun: it reports what it would write and writes nothing.")});
    props.buttons.push_back({.key = "run",
                             .name = literal_text(run_label(act)),
                             .enabled = !blocked,
                             .reason = literal_text(whyBlocked)});
    if (act == BrowserAction::Retopologise)
        props.buttons.back().tooltip =
            literal_text("Writes a new model next to the source; the source is not changed.");
    if (a.running)  // Escape does not stop a command
        props.buttons.push_back({.key = "stop",
                                 .name = literal_text("Cancel"),
                                 .tooltip = literal_text("Stop the command; nothing is reported.")});
    else
        props.buttons.push_back({.key = "close", .name = literal_text("Close"), .cancel = true});

    toolui::DialogResult dialog = toolui::dialog_begin(ui, "editor/files-action", props);
    Fields f{ui, nodes, a.running, recording};
    switch (act) {
        case BrowserAction::SheetFromVideo: video_fields(f, a.video); break;
        case BrowserAction::FixSheet: fix_fields(f, a.fix, a.path); break;
        case BrowserAction::Retopologise: retopo_fields(f, a.retopo); break;
        case BrowserAction::TraceToVector: trace_fields(f, a.trace); break;
    }
    const auto say = [&](const char* key, const std::string& text, toolui::ColorRole ink) {
        toolui::NodeDesc line;
        line.text = literal_text(text);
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
                ? (stale ? "Result of the last run (the options changed since)" : "Result")
                : (stale ? "Preview (the options changed: press Preview again)" : "Preview"),
            toolui::ColorRole::TextDim);
        toolui::ScrollAreaProps box;
        box.name = literal_text("Preview");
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
        say("working", "Working... " + std::to_string(int(browserJob_.elapsed_seconds())) + " s",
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

// What the agents are told besides where a widget of the dialog is (track_files, right after it): which take text, and
// whether the run writes over a file of the project.
void Editor::track_browser_action(const std::string& name) {
    const BrowserActionUi& a = browserAct_;
    if (!a.open && !a.running) return;
    if (name == "proj:act:minloop" || name == "proj:act:columns" || name == "proj:act:rows" ||
        name == "proj:act:faces" || name == "proj:act:colours" || name == "proj:act:minarea" || name == "proj:act:fps" ||
        name == "proj:act:keephard")
        agent_record_number();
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
    agent_replaces(replaces);
}

}  // namespace fa::editor
