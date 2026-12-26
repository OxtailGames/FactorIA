// The Project panel's art actions (right-click menu on a file): Make sprite sheet (a video), Fix sheet and Trace to vector (a
// picture). Each opens one popup with the command's main options, a Preview button (the command with dryRun: what it would write)
// and a Run button. The command runs in a child `factoria` process (child_command_job.h) so the UI never waits for a video decode
// or a trace; the result is read every frame by poll_browser_action, which says what was written and the next step, tells the
// Project panel to read the folder again and, after a trace, opens the new SVG in the Vector panel. Which actions a file gets, the
// arguments and the result lines are in project_browser_model.* (tested without ImGui).
#include <algorithm>
#include <filesystem>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "imgui_stdlib.h"
#include "project_browser_model.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

constexpr double kBrowserJobTimeoutSeconds =
    900;  // a safety net far above a decode or a trace: the commands' own caps decide
constexpr float kPopupWidth = 460.0f;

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

}  // namespace

void Editor::open_browser_action(BrowserAction action, const std::string& path) {
    if (browserAct_.running) return;  // the popup of the running command is still the one to finish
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
    std::optional<ChildCommandOutcome> done = browserJob_.take_result();
    if (!done) return;
    BrowserActionUi& a = browserAct_;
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
    // The editor reacts as to any command (the Project panel reads the folder again, the assets are listed anew).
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
        // the report (distances, seam in sight, warnings) stays in the popup until it is closed
        a.previewLines = browser_action_preview(a.runAction, done->value, a.runArgs);
        a.previewKey = a.runArgs.dump();
        a.message.clear();
        return;
    }
    const bool stillHere =
        a.open && a.path == a.runPath;  // the popup was not closed or turned to another file meanwhile
    if (a.runAction == BrowserAction::TraceToVector && !file.empty() && stillHere) open_vector_document(file);
    if (stillHere) a.open = false;
    a.previewLines.clear();
    a.previewKey.clear();
}

void Editor::draw_browser_action_popup() {
    BrowserActionUi& a = browserAct_;
    static const char* kTitle = "Art action##projact";
    if (a.open && !ImGui::IsPopupOpen(kTitle)) ImGui::OpenPopup(kTitle);
    if (!ImGui::BeginPopupModal(kTitle, nullptr, ImGuiWindowFlags_AlwaysAutoResize)) return;
    if (!a.open && !a.running) {
        ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
        return;
    }
    const BrowserAction act = a.action;
    ImGui::TextUnformatted(browser_action_label(act));
    ImGui::SameLine();
    ImGui::TextDisabled("%s", a.path.c_str());
    ImGui::Separator();
    ImGui::BeginDisabled(a.running);
    ImGui::PushItemWidth(240);
    if (act == BrowserAction::SheetFromVideo) {
        VideoSheetForm& f = a.video;
        ImGui::InputDouble("Frames per second", &f.fps, 0.0, 0.0, "%.2f");
        at_track("proj:act:fps");
        ImGui::SetItemTooltip(
            "How many frames are sampled per second of video (up to 60). 0 uses the video's own rate.");
        ImGui::Checkbox("Find the best loop", &f.loop);
        at_track("proj:act:loop");
        ImGui::SetItemTooltip(
            "Pick the shortest part of the run that repeats best, so the clip loops without a jump. Off keeps every "
            "frame and plays it once.");
        if (f.loop) {
            ImGui::InputInt("Fewest loop frames", &f.minLoopFrames);
            f.minLoopFrames = std::clamp(f.minLoopFrames, 1, 256);
            at_track_number("proj:act:minloop");
            ImGui::SetItemTooltip("The loop the search picks has at least this many frames.");
        }
        static const char* kBg[] = {"None (keep the picture)", "Auto (measure from the borders)", "A colour"};
        int bg = f.background == "auto" ? 1 : f.background == "colour" ? 2 : 0;
        if (ImGui::Combo("Background", &bg, kBg, 3)) f.background = bg == 1 ? "auto" : bg == 2 ? "colour" : "none";
        at_track("proj:act:background");
        ImGui::SetItemTooltip(
            "A flat background colour to make transparent in every frame. Auto measures it from the borders of the "
            "video.");
        if (bg == 2) {
            ImGui::InputText("Colour", &f.colour);
            at_track("proj:act:colour");
            ImGui::SetItemTooltip("The colour to key out, like #00ff00.");
        }
        ImGui::InputTextWithHint("Save as", "<video>_sheet.png", &f.out);
        at_track("proj:act:out");
        ImGui::SetItemTooltip(
            "The PNG to write. Empty: <video name>_sheet.png next to the video. An existing file is replaced.");
    } else if (act == BrowserAction::FixSheet) {
        SheetFixForm& f = a.fix;
        static const char* kPivot[] = {"feet", "center", "keep"};
        int pv = f.pivot == "center" ? 1 : f.pivot == "keep" ? 2 : 0;
        if (ImGui::Combo("Pivot", &pv, kPivot, 3)) f.pivot = kPivot[pv];
        at_track("proj:act:pivot");
        ImGui::SetItemTooltip(
            "What every frame is lined up on: feet (the lowest ink row on one baseline, the body on one column), "
            "center (the middle of the ink) or keep (nothing moves; only the cell is unified).");
        ImGui::Checkbox("Keep the real motion", &f.keepMotion);
        at_track("proj:act:keepmotion");
        ImGui::SetItemTooltip(
            "Off: the character stands on one column. On: it keeps its path across the cell and only one-frame "
            "jitter is removed.");
        ImGui::Checkbox("Mirror frames that face the other way", &f.mirror);
        at_track("proj:act:mirror");
        ImGui::SetItemTooltip(
            "Flip a frame that is much closer to its neighbours mirrored (clips of 3 frames or more).");
        ImGui::InputDouble("Frames per second", &f.fps, 0.0, 0.0, "%.2f");
        at_track("proj:act:fps");
        ImGui::SetItemTooltip("The new speed of every clip. 0 keeps the sheet's own.");
        ImGui::InputInt("Columns", &f.columns);
        f.columns = std::clamp(f.columns, 0, 1024);
        at_track_number("proj:act:columns");
        ImGui::SetItemTooltip("Only for a picture with no sheet entry: frames per row. 0 uses the sheet entry.");
        ImGui::InputInt("Rows", &f.rows);
        f.rows = std::clamp(f.rows, 0, 1024);
        at_track_number("proj:act:rows");
        ImGui::SetItemTooltip("Only for a picture with no sheet entry: number of rows. 0 uses the sheet entry.");
        ImGui::InputTextWithHint("Save as", "<name>_fixed.png", &f.out);
        at_track("proj:act:out");
        ImGui::SetItemTooltip("The PNG to write. Empty: <name>_fixed.png next to the picture; the original is kept.");
        if (browser_same_file(f.out, a.path)) {
            ImGui::Checkbox("Replace the original", &f.replaceSource);
            at_track("proj:act:replace");
            ImGui::SetItemTooltip(
                "Save as is the picture itself: applying overwrites it. Leave it off to keep the original.");
        }
    } else if (act == BrowserAction::Retopologise) {
        RetopoForm& f = a.retopo;
        ImGui::InputInt("Faces", &f.faces, 100, 1000);
        f.faces = std::clamp(f.faces, 4, 200000);
        at_track_number("proj:act:faces");
        ImGui::SetItemTooltip("Faces wanted, about: 2000 suits a prop, 8000 to 20000 a character.");
        static const char* kSym[] = {"none", "x", "y", "z"};
        static const char* kSymLabel[] = {"None", "Across X", "Across Y", "Across Z"};
        int sym = f.symmetry == "x" ? 1 : f.symmetry == "y" ? 2 : f.symmetry == "z" ? 3 : 0;
        if (ImGui::Combo("Mirror", &sym, kSymLabel, 4)) f.symmetry = kSym[sym];
        at_track("proj:act:symmetry");
        ImGui::SetItemTooltip("Rebuild the half on the positive side of the plane through the origin and mirror it, so "
                              "both sides match.");
        ImGui::InputDouble("Hard edges from", &f.keepHard, 0.0, 0.0, "%.0f deg");
        f.keepHard = std::clamp(f.keepHard, 0.0, 180.0);
        at_track("proj:act:keephard");
        ImGui::SetItemTooltip("Edges sharper than this many degrees stay sharp edges. 180 keeps none.");
        static const char* kUv[] = {"Seams out of sight", "xatlas unwrap"};
        int uv = f.uv == "unwrap" ? 1 : 0;
        if (ImGui::Combo("UVs", &uv, kUv, 2)) f.uv = uv == 1 ? "unwrap" : "hidden";
        at_track("proj:act:uv");
        ImGui::SetItemTooltip("Where the new mesh is cut to lie flat.");
        ImGui::Checkbox("Bake the original's maps", &f.bake);
        at_track("proj:act:bake");
        ImGui::SetItemTooltip(
            "Normal, occlusion and colour maps (and metal-rough and emissive when it has them) taken from the dense "
            "mesh. Off: the new mesh keeps the material factors but none of the pictures.");
        ImGui::BeginDisabled(!f.bake);
        if (ImGui::BeginCombo("Map size", std::to_string(f.size).c_str())) {
            for (const int px : {512, 1024, 2048, 4096})
                if (ImGui::Selectable(std::to_string(px).c_str(), f.size == px)) f.size = px;
            ImGui::EndCombo();
        }
        at_track("proj:act:mapsize", f.bake);
        ImGui::SetItemTooltip("Pixels of each side of the maps. Larger keeps finer detail and takes longer.");
        ImGui::EndDisabled();
        ImGui::InputTextWithHint("Save as", "<name>_retopo.model.json", &f.out);
        at_track("proj:act:out");
        ImGui::SetItemTooltip(
            "The model document to write, under assets/. Empty: <name>_retopo.model.json next to the source, which is "
            "never changed.");
        ImGui::Checkbox("Replace files that exist", &f.overwrite);
        at_track("proj:act:overwrite");
        ImGui::SetItemTooltip(
            "Without this the files of an earlier run are only remade with the same options and if nobody changed "
            "them.");
    } else {
        TraceForm& f = a.trace;
        ImGui::InputInt("Colours", &f.colours);
        f.colours = std::clamp(f.colours, 1, 64);
        at_track_number("proj:act:colours");
        ImGui::SetItemTooltip("How many colours the SVG keeps (1 to 64). A picture with fewer keeps its own.");
        ImGui::InputInt("Smallest region (px)", &f.minArea);
        f.minArea = std::clamp(f.minArea, 0, 100000);
        at_track_number("proj:act:minarea");
        ImGui::SetItemTooltip(
            "Regions of fewer pixels than this are merged into their neighbour. For pixel art use 1.");
        ImGui::SameLine();
        if (ImGui::SmallButton("Pixel art: 1")) f.minArea = 1;
        at_track("proj:act:pixelart");
        ImGui::InputTextWithHint("Save as", "<picture>.svg", &f.out);
        at_track("proj:act:out");
        ImGui::SetItemTooltip("The .svg to write. Empty: the picture's name with .svg.");
        ImGui::Checkbox("Replace it if it exists", &f.overwrite);
        at_track("proj:act:overwrite");
        ImGui::SetItemTooltip("Without this an existing .svg is kept and the trace stops with a message.");
    }
    ImGui::PopItemWidth();
    ImGui::EndDisabled();

    const std::string problem = current_problem(a);
    ImGui::PushTextWrapPos(ImGui::GetCursorPos().x + kPopupWidth);
    if (!problem.empty()) ImGui::TextColored(kStatusWarn, "%s", problem.c_str());
    ImGui::PopTextWrapPos();

    // Preview: what the command would write, in a scrolling box so a long list of frames never grows the popup.
    if (!a.previewLines.empty()) {
        const bool stale = a.previewKey != current_args(a, false).dump();
        ImGui::Spacing();
        if (act == BrowserAction::Retopologise)
            ImGui::TextDisabled(stale ? "Result of the last run (the options changed since)" : "Result");
        else
            ImGui::TextDisabled(stale ? "Preview (the options changed: press Preview again)" : "Preview");
        if (ImGui::BeginChild("##projactpreview", ImVec2(kPopupWidth, 120), ImGuiChildFlags_Borders)) {
            ImGui::PushTextWrapPos(kPopupWidth - 16);
            for (const std::string& line : a.previewLines) {
                if (stale)
                    ImGui::TextDisabled("%s", line.c_str());
                else
                    ImGui::TextWrapped("%s", line.c_str());
            }
            ImGui::PopTextWrapPos();
        }
        ImGui::EndChild();
        at_track("proj:act:preview-box");
    }
    if (!a.message.empty()) {
        ImGui::Spacing();
        ImGui::PushTextWrapPos(ImGui::GetCursorPos().x + kPopupWidth);
        ImGui::TextColored(a.messageBad ? kStatusFailed : kStatusWarn, "%s", a.message.c_str());
        ImGui::PopTextWrapPos();
        at_track("proj:act:message");
    }
    if (a.running) {
        ImGui::Spacing();
        ImGui::Text("Working... %.0f s", browserJob_.elapsed_seconds());
        at_track("proj:act:working");
    }

    ImGui::Separator();
    const bool blocked = a.running || !problem.empty();
    if (act != BrowserAction::Retopologise) {  // model.retopo has no dry run
        ImGui::BeginDisabled(blocked);
        if (ImGui::Button("Preview", ImVec2(96, 0))) start_browser_action(true);
        at_track("proj:act:preview", !blocked);
        ImGui::SetItemTooltip("Run the command with dryRun: it reports what it would write and writes nothing.");
        ImGui::EndDisabled();
        fit_same_line(run_label(act));
    }
    ImGui::BeginDisabled(blocked);
    if (ImGui::Button(run_label(act), ImVec2(std::max(96.0f, ImGui::CalcTextSize(run_label(act)).x + 16.0f), 0)))
        start_browser_action(false);
    at_track("proj:act:run", !blocked);
    // A file of the project that the run writes over: the person ticked the box, or the command does so by itself.
    bool replaces = act == BrowserAction::Retopologise ? a.retopo.overwrite
                                                       : a.trace.overwrite && act == BrowserAction::TraceToVector;
    if (agent_listening() && (act == BrowserAction::SheetFromVideo || act == BrowserAction::FixSheet)) {
        const bool video = act == BrowserAction::SheetFromVideo;
        std::string out = video ? a.video.out : a.fix.out;
        if (out.empty()) out = a.path.substr(0, a.path.find_last_of('.')) + (video ? "_sheet.png" : "_fixed.png");
        replaces = fs::exists(projectDir_ + "/" + out);
    }
    agent_replaces(replaces);
    if (act == BrowserAction::Retopologise)
        ImGui::SetItemTooltip("Writes a new model next to the source; the source is not changed.");
    ImGui::EndDisabled();
    fit_same_line("Cancel");
    if (a.running) {
        if (ImGui::Button("Cancel", ImVec2(96, 0))) browserJob_.cancel();
        at_track("proj:act:cancel");
        ImGui::SetItemTooltip("Stop the command; nothing is reported.");
    } else {
        const bool close = ImGui::Button("Close", ImVec2(96, 0)) || ImGui::IsKeyPressed(ImGuiKey_Escape);
        at_track("proj:act:close");
        if (close) {
            a.open = false;
            ImGui::CloseCurrentPopup();
        }
    }
    ImGui::EndPopup();
}

}  // namespace fa::editor
