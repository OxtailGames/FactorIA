// Dialogue panel (View > Dialogue): the text of one `*.dialogue` file (docs/DIALOGUE.md) with the colours of its syntax, a line-number
// gutter, a zigzag under every problem the parser and checker found (the message and the hint show when the mouse is over it), an
// outline of the nodes and the list of issues; clicking a node or an issue puts the cursor there.
//
// The text is the file as plain text: typing edits an in-memory buffer (dialogue_model.h) that ImGui's text field changes in place, and
// the buffer is parsed again a few frames after the last key. Colours are drawn by this panel OVER the text field, which draws its text
// transparent (the selection, the caret and the scrolling are the field's own). Nothing is written until Save: Save and Fix ids are
// dialogue.* commands run by dialogue_edit() (the same calls the Console and the AI make), and their `undo` is a step of the editor's
// stack ({"$dialogue": dialogue.restore arguments}); typing has the text field's own undo. A file that changes on disk while the panel
// has edits asks before anything is lost.
#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdio>
#include <format>

#include "anim_model.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "imgui_internal.h"
#include "imgui_stdlib.h"

namespace fa::editor {

namespace {

constexpr std::size_t kMaxFile = 2u * 1024u * 1024u;  // dialogue.restore refuses a longer text
constexpr float kMarkerW = 16.0f;                     // the gutter's column of problem markers

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.rfind("./", 0) == 0) p.erase(0, 2);
    return p;
}

bool read_raw_file(const std::string& path, std::string* out) {
    auto bytes = fs::read_bytes(path);
    if (!bytes.ok()) return false;
    out->assign(reinterpret_cast<const char*>(bytes->data()), bytes->size());
    return true;
}

int digits_of(int n) {
    int d = 1;
    while (n >= 10) {
        n /= 10;
        ++d;
    }
    return d;
}

bool light_theme() {
    const ImVec4 bg = ImGui::GetStyle().Colors[ImGuiCol_WindowBg];
    return bg.x * 0.3f + bg.y * 0.59f + bg.z * 0.11f > 0.5f;
}

ImU32 kind_color(DialogueSpanKind k, bool light) {
    int r = 0, g = 0, b = 0;
    switch (k) {
        case DialogueSpanKind::Plain: return ImGui::GetColorU32(ImGuiCol_Text);
        case DialogueSpanKind::Comment: r = 110, g = 150, b = 110; break;
        case DialogueSpanKind::Directive: r = 200, g = 140, b = 225; break;
        case DialogueSpanKind::NodeMark: r = 245, g = 185, b = 80; break;
        case DialogueSpanKind::NodeName: r = 255, g = 205, b = 110; break;
        case DialogueSpanKind::Speaker: r = 115, g = 195, b = 255; break;
        case DialogueSpanKind::Tag: r = 150, g = 150, b = 180; break;
        case DialogueSpanKind::ChoiceMark: r = 245, g = 185, b = 80; break;
        case DialogueSpanKind::Condition: r = 235, g = 150, b = 100; break;
        case DialogueSpanKind::Keyword: r = 205, g = 120, b = 225; break;
        case DialogueSpanKind::Jump: r = 245, g = 185, b = 80; break;
        case DialogueSpanKind::Variable: r = 125, g = 220, b = 200; break;
        case DialogueSpanKind::Function: r = 240, g = 220, b = 130; break;
        case DialogueSpanKind::String: r = 215, g = 150, b = 110; break;
        case DialogueSpanKind::Number: r = 170, g = 210, b = 140; break;
        case DialogueSpanKind::Placeholder: r = 125, g = 220, b = 200; break;
        case DialogueSpanKind::Escape: r = 225, g = 125, b = 125; break;
    }
    if (light) {
        r = r * 11 / 20;
        g = g * 11 / 20;
        b = b * 11 / 20;
    }
    return IM_COL32(r, g, b, 255);
}

ImU32 severity_color(DialogueSeverity s) {
    return s == DialogueSeverity::Error ? IM_COL32(235, 80, 70, 255) : IM_COL32(235, 180, 60, 255);
}

// Tab in the text field inserts four spaces (a tab character is an error in a `.dialogue` file).
int input_callback(ImGuiInputTextCallbackData* data) {
    if (data->EventFlag == ImGuiInputTextFlags_CallbackCompletion) data->InsertChars(data->CursorPos, "    ");
    return 0;
}

// The pixel range of an issue on its line: x of its first and last character.
void issue_x_range(const DialogueModel& m, const DialogueIssue& issue, float originX, float digitW, float* x0,
                   float* x1) {
    const std::string_view line = m.line_view(issue.line - 1);
    const int b0 = dialogue_column_to_byte(line, issue.column);
    const int b1 = std::max(b0, dialogue_column_to_byte(line, issue.column + std::max(1, issue.length)));
    *x0 = originX + ImGui::CalcTextSize(line.data(), line.data() + b0).x;
    *x1 = originX + ImGui::CalcTextSize(line.data(), line.data() + b1).x;
    if (*x1 - *x0 < digitW) *x1 = *x0 + digitW;
}

void flow(float width) {
    const float right = ImGui::GetWindowPos().x + ImGui::GetWindowWidth() - ImGui::GetStyle().WindowPadding.x;
    if (ImGui::GetItemRectMax().x + ImGui::GetStyle().ItemSpacing.x + width <= right) ImGui::SameLine();
}
float button_width(const char* label) { return ImGui::CalcTextSize(label).x + ImGui::GetStyle().FramePadding.x * 2.0f; }
float check_width(const char* label) {
    return ImGui::GetFrameHeight() + ImGui::GetStyle().ItemInnerSpacing.x + ImGui::CalcTextSize(label).x;
}

void issue_tooltip(const DialogueIssue& i) {
    if (!ImGui::BeginTooltip()) return;
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.0f);
    ImGui::TextColored(ImGui::ColorConvertU32ToFloat4(severity_color(i.severity)), "%s",
                       i.severity == DialogueSeverity::Error ? "Error" : "Warning");
    ImGui::SameLine();
    ImGui::TextUnformatted(i.message.c_str());
    if (!i.hint.empty()) ImGui::TextDisabled("%s", i.hint.c_str());
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- which file --
bool Editor::open_dialogue_document(const std::string& rel) {
    if (!engine_) return false;
    showDialogue_ = true;
    focus_window("Dialogue");
    dialogue_request_open(rel);
    return dialogue_.model.is_open() && dialogue_.model.path() == normal_path(rel);
}

// Opens `rel`, or asks first when the open file has edits that would be lost.
void Editor::dialogue_request_open(const std::string& rel) {
    DialogueUi& u = dialogue_;
    const std::string path = normal_path(rel);
    if (u.model.is_open() && u.model.dirty() && u.model.path() == path)
        return;  // already open with edits: reading it again would drop them
    if (u.model.is_open() && u.model.dirty()) {
        u.pendingPath = path;
        u.pendingReload = false;
        u.askOpen = true;
        return;
    }
    if (!dialogue_load(path)) notify("Cannot open " + path + " in the Dialogue panel: " + u.error, 2);
}

bool Editor::dialogue_load(const std::string& rel) {
    DialogueUi& u = dialogue_;
    const std::string path = normal_path(rel);
    std::string raw;
    if (!read_raw_file(path, &raw)) {
        u.error = path + " cannot be read. Pick a file of the list, or press New.";
        return false;
    }
    u.model.open(path, raw);
    u.graph = DialogueGraphUi{};  // another file: its own places, view and preview
    u.preview.reset();
    u.previewOpen = false;
    u.varEdit.clear();
    u.selFirstLine = u.selLastLine = 1;
    u.error.clear();
    u.note.clear();
    u.resetWidget = true;
    u.jumpLine = 0;
    u.stampTime = fs::modified_time(path);
    u.stampSize = fs::file_size(path);
    u.checkedAt = time_;
    u.pendingPath.clear();
    return true;
}

// Reads the file again and takes its text, dropping the edits (the buttons that ask first, and "Reload from disk" of the conflict bar).
void Editor::dialogue_take_disk() {
    DialogueUi& u = dialogue_;
    std::string raw;
    if (!u.model.is_open()) return;
    if (!read_raw_file(u.model.path(), &raw)) {
        u.error = u.model.path() + " cannot be read: it was deleted or moved.";
        u.model.disk_gone();
        return;
    }
    u.model.take_disk(raw);
    u.stampTime = fs::modified_time(u.model.path());
    u.stampSize = fs::file_size(u.model.path());
    u.reloadWidget = true;
    u.error.clear();
    u.note = "Reloaded from disk.";
}

// Once in half a second: did the file change on disk? A small file is read every time (the 15 ms steps of a Windows file time can
// hide a change); a big one only when its time or size changed.
void Editor::dialogue_poll() {
    DialogueUi& u = dialogue_;
    if (!u.model.is_open() || time_ - u.checkedAt < 0.5) return;
    u.checkedAt = time_;
    const std::string& path = u.model.path();
    const long long size = fs::file_size(path);
    if (size < 0) {
        if (!u.model.missing()) u.model.disk_gone();
        return;
    }
    const long long stamp = fs::modified_time(path);
    if (size > 256 * 1024 && stamp == u.stampTime && size == u.stampSize && !u.model.missing()) return;
    u.stampTime = stamp;
    u.stampSize = size;
    std::string raw;
    if (read_raw_file(path, &raw)) dialogue_sync(raw);
}

// The bytes the file has now: a clean buffer takes them, an edited one raises the conflict question.
void Editor::dialogue_sync(const std::string& raw) {
    DialogueUi& u = dialogue_;
    if (u.model.disk_changed(raw) == DialogueDisk::Reloaded) {
        u.reloadWidget = true;
        u.note = "The file changed on disk: reloaded.";
    }
}

// ----------------------------------------------------------------------------------------------------------- edits --
bool Editor::dialogue_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error, int* done) {
    DialogueUi& u = dialogue_;
    if (done) *done = 0;
    auto fail = [&](const std::string& message) {
        u.error = message;
        if (error) *error = message;
        return false;
    };
    if (!engine_) return fail("No project is open.");
    Json undoArgs;
    std::string problem;
    for (const ModelCall& call : calls) {
        const CommandResult r = engine_->commands().call(call.first, call.second);
        if (!r.ok) {
            problem = call.first + ": " + command_error_text(r.error);
            break;
        }
        if (done) ++*done;
        u.lastResult = r.result;
        if (undoArgs.is_null() && r.result.is_object() && r.result.contains("undo") &&
            r.result["undo"].contains("args"))
            undoArgs =
                r.result["undo"]["args"];  // the first call's undo holds the file as it was before the whole edit
    }
    if (!undoArgs.is_null()) {
        undo_.push_back(Json::object({{"$dialogue", undoArgs}}));
        redo_.clear();
        lastEditKey_ = key;
        lastEditTime_ = time_;
        lastEditKind_ =
            UndoEntry::Kind::Special;  // a dialogue entry: neither a snapshot nor a command edit merges into it
    }
    if (!problem.empty()) return fail(problem);
    u.error.clear();
    return true;
}

// Writes the buffer (dialogue.restore: the bytes with the mark and line ends the file had) and, when asked and the file has no errors,
// writes the ids of the texts that have none (dialogue.fix_ids). One undo step for both.
bool Editor::dialogue_save(bool writeIds) {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    if (!engine_ || !m.is_open()) return false;
    m.flush();
    const std::string raw = m.raw_for_save();
    if (raw.size() > kMaxFile) {
        u.error = "The file is longer than 2 MiB: dialogue.restore cannot write it. Split it into two dialogues.";
        notify(u.error, 2);
        return false;
    }
    std::vector<ModelCall> calls;
    const bool write = m.dirty() || m.missing() || m.mixed_line_ends();  // mixed line ends are written back as one kind
    if (write) calls.push_back({"dialogue.restore", Json::object({{"path", m.path()}, {"text", raw}})});
    const bool ids = writeIds && m.errors() == 0 && m.missing_ids() > 0;
    if (ids) calls.push_back({"dialogue.fix_ids", Json::object({{"path", m.path()}})});
    if (calls.empty()) {
        u.note = "Nothing to save.";
        return true;
    }
    std::string err;
    int done = 0;
    const bool ok = dialogue_edit("dlg:save:" + std::to_string(uiFrame_), calls, &err, &done);
    if (done > 0) {  // the file on disk is what the commands wrote: the buffer follows it (fix_ids changed the text)
        std::string now;
        if (read_raw_file(m.path(), &now)) {
            if (now == raw) {
                m.mark_saved(now);
            } else {
                m.take_disk(now);
                u.reloadWidget = true;
            }
            u.stampTime = fs::modified_time(m.path());
            u.stampSize = fs::file_size(m.path());
        }
        project_files_changed();
    }
    if (!ok) {
        notify("Could not save " + m.path() + ": " + err, 2);
        return false;
    }
    u.checkedAt = time_;
    int assigned = 0;
    if (ids && u.lastResult.is_object()) assigned = u.lastResult.value("assigned", 0);
    if (assigned > 0)
        u.note = std::format("Saved and wrote {} id{}.", assigned, assigned == 1 ? "" : "s");
    else if (writeIds && m.errors() > 0)
        u.note = "Saved. Ids were not written: the file has errors (dialogue.fix_ids refuses it).";
    else
        u.note = "Saved.";
    return true;
}

void Editor::dialogue_fix_ids() {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    if (!m.is_open()) return;
    m.flush();
    if (m.errors() > 0) {
        u.error = "Fix the errors first: dialogue.fix_ids refuses a file with errors (the Issues tab lists them).";
        return;
    }
    if (m.missing_ids() == 0 && !m.dirty()) {
        u.note = "Every text already has an id.";
        return;
    }
    dialogue_save(true);
}

bool Editor::dialogue_new(const std::string& name, const std::string& speakers) {
    DialogueUi& u = dialogue_;
    bool plain = !name.empty();
    for (char c : name)
        if (!(std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '-')) plain = false;
    if (!plain) {
        u.error = "A dialogue name is letters, digits, '_' and '-' (it becomes assets/dialogue/<name>.dialogue and the "
                  "stem of its text keys).";
        return false;
    }
    Json names = Json::array();
    std::size_t at = 0;
    while (at <= speakers.size()) {
        std::size_t comma = speakers.find(',', at);
        if (comma == std::string::npos) comma = speakers.size();
        std::string s = speakers.substr(at, comma - at);
        s.erase(0, s.find_first_not_of(" \t"));
        s.erase(s.find_last_not_of(" \t") == std::string::npos ? 0 : s.find_last_not_of(" \t") + 1);
        if (!s.empty()) names.push_back(s);
        at = comma + 1;
    }
    const std::string rel = "assets/dialogue/" + name + ".dialogue";
    Json args = Json::object({{"path", rel}});
    if (!names.empty()) args["speakers"] = names;
    std::string err;
    if (!dialogue_edit("dlg:new:" + std::to_string(uiFrame_), {{"dialogue.create", args}}, &err)) return false;
    project_files_changed();
    dialogue_request_open(rel);
    return true;
}

void Editor::dialogue_apply_undo(const Json& entry, bool forward) {
    DialogueUi& u = dialogue_;
    const Json& args = entry["$dialogue"];
    const CommandResult r = engine_->commands().call("dialogue.restore", args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") +
                   " the dialogue edit: " + command_error_text(r.error),
               2);
        return;
    }
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args")) {
        auto& other = forward ? undo_ : redo_;
        other.push_back(Json::object({{"$dialogue", r.result["undo"]["args"]}}));
    }
    const std::string path = normal_path(args.value("path", std::string()));
    if (!path.empty() && u.model.is_open() && u.model.path() == path) {
        std::string raw;
        if (read_raw_file(path, &raw))
            dialogue_sync(raw);  // a clean buffer follows the file; one with edits asks
        else
            u.model.disk_gone();
        u.stampTime = fs::modified_time(path);
        u.stampSize = fs::file_size(path);
    } else if (!path.empty() && fs::exists(path)) {
        if (!u.model.is_open() || !u.model.dirty())
            dialogue_load(path);
        else
            notify(std::string(forward ? "Redid" : "Undid") + " a change of " + path +
                   " (the open file has edits, so it was not switched).");
    }
    project_files_changed();
}

void Editor::dialogue_jump(int line, int column) {
    DialogueUi& u = dialogue_;
    u.jumpLine = std::max(1, line);
    u.jumpColumn = std::max(1, column);
    u.jumpFrames = 6;
}

// ------------------------------------------------------------------------------------------------------------ panel --
void Editor::draw_dialogue_panel() {
    if (ImGuiWindow* anim = ImGui::FindWindowByName("Animation"); anim && anim->DockId != 0)
        ImGui::SetNextWindowDockID(anim->DockId, ImGuiCond_FirstUseEver);
    else if (ImGuiWindow* console = ImGui::FindWindowByName("Console"); console && console->DockId != 0)
        ImGui::SetNextWindowDockID(console->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(900, 460), ImGuiCond_FirstUseEver);
    DialogueUi& u = dialogue_;
    if (!ImGui::Begin("Dialogue", &showDialogue_)) {
        u.focused = false;
        ImGui::End();
        return;
    }
    u.focused = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows);
    if (!engine_) {
        ImGui::TextDisabled("Open a project to edit its dialogues.");
        ImGui::End();
        return;
    }
    DialogueModel& m = u.model;
    if (m.is_open()) {
        dialogue_poll();
        m.tick();
    }
    draw_dialogue_toolbar();
    if (!u.error.empty()) ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", u.error.c_str());
    if (m.is_open() && m.conflict()) {
        ImGui::TextColored(ImVec4(1, 0.8f, 0.3f, 1), "This file changed on disk while you were editing it.");
        ImGui::SameLine();
        if (ImGui::Button("Reload from disk")) dialogue_take_disk();
        at_track("dlg:conflict:reload");
        ImGui::SetItemTooltip("Take the file's text and lose your edits");
        ImGui::SameLine();
        if (ImGui::Button("Keep mine")) m.keep_mine();
        at_track("dlg:conflict:keep");
        ImGui::SetItemTooltip("Keep your edits; Save writes them over the file");
    }
    if (m.is_open() && m.missing())
        ImGui::TextColored(ImVec4(1, 0.8f, 0.3f, 1), "The file is no longer on disk. Save writes it again.");
    if (m.is_open() && m.mixed_line_ends())
        ImGui::TextDisabled("This file mixes LF and CRLF line ends: Save writes them all as %s.",
                            m.crlf() ? "CRLF" : "LF");
    if (!m.is_open()) {
        ImGui::TextWrapped("Pick a dialogue file above, press New to make one (assets/dialogue/<name>.dialogue), or "
                           "double click a *.dialogue "
                           "in the Project panel. The format is in the dialogue guide (factoria docs DIALOGUE).");
    } else {
        dialogue_graph_sync();
        const float statusH = ImGui::GetFrameHeightWithSpacing();
        const ImVec2 avail = ImGui::GetContentRegionAvail();
        const float spacing = ImGui::GetStyle().ItemSpacing.x;
        // The side column (nodes, issues) goes with the text or the graph alone; side by side they need the room.
        const float sideW =
            (u.view != DialogueView::Split && avail.x > 560.0f) ? std::clamp(avail.x * 0.28f, 190.0f, 300.0f) : 0.0f;
        const float previewH = u.previewOpen && u.preview ? std::clamp(avail.y * 0.42f, 170.0f, 320.0f) : 0.0f;
        const float bodyH =
            std::max(80.0f, avail.y - statusH - (previewH > 0 ? previewH + ImGui::GetStyle().ItemSpacing.y : 0.0f));
        const float mainW = avail.x - sideW - (sideW > 0 ? spacing : 0.0f);
        if (u.view == DialogueView::Split) {
            const float textW = std::floor(mainW * 0.42f);
            draw_dialogue_text(ImVec2(textW, bodyH));
            ImGui::SameLine();
            draw_dialogue_graph(ImVec2(mainW - textW - spacing, bodyH));
        } else if (u.view == DialogueView::Graph) {
            u.active = false;  // the text field is not drawn: it has no keyboard
            draw_dialogue_graph(ImVec2(mainW, bodyH));
        } else {
            draw_dialogue_text(ImVec2(mainW, bodyH));
        }
        if (sideW > 0) {
            ImGui::SameLine();
            draw_dialogue_side(ImVec2(sideW, bodyH));
        }
        if (previewH > 0) draw_dialogue_preview(ImVec2(avail.x, previewH));
        draw_dialogue_status();
    }

    // The question when a switch or a reload would lose edits.
    if (u.askOpen) {
        ImGui::OpenPopup("Unsaved dialogue changes");
        u.askOpen = false;
    }
    ImGui::SetNextWindowPos(ImGui::GetWindowViewport()->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    if (ImGui::BeginPopupModal("Unsaved dialogue changes", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        if (u.pendingReload) {
            ImGui::TextWrapped("Reload %s from disk and lose the edits you made?", m.path().c_str());
            if (ImGui::Button("Reload")) {
                dialogue_take_disk();
                u.pendingReload = false;
                ImGui::CloseCurrentPopup();
            }
            at_track("dlg:ask:reload");
        } else {
            ImGui::TextWrapped("%s has changes that are not saved.", m.path().c_str());
            if (ImGui::Button("Save")) {
                if (dialogue_save(u.writeIds)) {
                    const std::string next = u.pendingPath;
                    if (!dialogue_load(next)) notify("Cannot open " + next + ": " + u.error, 2);
                    ImGui::CloseCurrentPopup();
                }
            }
            at_track("dlg:ask:save");
            ImGui::SameLine();
            if (ImGui::Button("Discard")) {
                const std::string next = u.pendingPath;
                if (!dialogue_load(next)) notify("Cannot open " + next + ": " + u.error, 2);
                ImGui::CloseCurrentPopup();
            }
            at_track("dlg:ask:discard");
        }
        ImGui::SameLine();
        if (ImGui::Button("Cancel")) {
            u.pendingPath.clear();
            u.pendingReload = false;
            ImGui::CloseCurrentPopup();
        }
        at_track("dlg:ask:cancel");
        ImGui::EndPopup();
    }
    ImGui::End();
}

// A project switch (or a close to the welcome screen) builds a new engine and drops the buffer: with edits it waits for this answer.
void Editor::draw_dialogue_project_ask() {
    const bool waiting = (!pendingOpen_.empty() || pendingWelcome_) && has_unsaved_dialogue();
    if (waiting) ImGui::OpenPopup("Unsaved dialogue##project");
    ImGui::SetNextWindowPos(ImGui::GetMainViewport()->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    if (!ImGui::BeginPopupModal("Unsaved dialogue##project", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) return;
    if (!waiting) {  // answered some other way (the buffer was saved or the switch dropped)
        ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
        return;
    }
    ImGui::TextWrapped("%s has changes that are not saved. The project is about to close.",
                       dialogue_.model.path().c_str());
    if (ImGui::Button("Save and continue")) {
        if (dialogue_save(dialogue_.writeIds)) ImGui::CloseCurrentPopup();  // the next frame switches
    }
    at_track("dlg:project:save");
    ImGui::SameLine();
    if (ImGui::Button("Discard and continue")) {
        dialogue_ = DialogueUi{};
        ImGui::CloseCurrentPopup();
    }
    at_track("dlg:project:discard");
    ImGui::SameLine();
    if (ImGui::Button("Cancel")) {
        pendingOpen_.clear();
        pendingWelcome_ = false;
        ImGui::CloseCurrentPopup();
    }
    at_track("dlg:project:cancel");
    ImGui::EndPopup();
}

void Editor::draw_dialogue_toolbar() {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    ImGui::SetNextItemWidth(300);
    if (ImGui::BeginCombo("##dlgfile", m.is_open() ? m.path().c_str() : "Open a dialogue...")) {
        // The list is made only while the combo is open (it lowercases every file name of the project).
        std::vector<std::string> files;
        for (const BrowserFile& f : projBrowser_.listing.files)
            if (ends_with(to_lower(f.path), ".dialogue")) files.push_back(f.path);
        std::sort(files.begin(), files.end());
        for (const std::string& f : files) {
            if (ImGui::Selectable(f.c_str(), m.is_open() && normal_path(f) == m.path())) dialogue_request_open(f);
            at_track("dlg:file:" + f);
        }
        if (files.empty()) ImGui::TextDisabled("No dialogues in the project yet. New makes one.");
        ImGui::EndCombo();
    }
    at_track("dlg:open");
    ImGui::SetItemTooltip(
        "The dialogues (*.dialogue) of the project. A double click on one in the Project panel opens it here too.");
    flow(button_width("New"));
    if (ImGui::Button("New")) ImGui::OpenPopup("##dlgnew");
    at_track("dlg:new");
    ImGui::SetItemTooltip(
        "dialogue.create: a new assets/dialogue/<name>.dialogue with a start node that ends the conversation");
    if (ImGui::BeginPopup("##dlgnew")) {
        ImGui::TextDisabled("New dialogue");
        if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
        ImGui::SetNextItemWidth(220);
        ImGui::InputText("name", &u.newName);
        at_track("dlg:new:name");
        ImGui::SetNextItemWidth(220);
        ImGui::InputText("speakers", &u.newSpeakers);
        at_track("dlg:new:speakers");
        ImGui::SetItemTooltip(
            "The names a line may start with, separated by commas (written as @speakers). Empty accepts any speaker.");
        if (ImGui::Button("Create")) {
            if (dialogue_new(u.newName, u.newSpeakers)) ImGui::CloseCurrentPopup();
        }
        at_track("dlg:new:create");
        ImGui::EndPopup();
    }
    const bool open = m.is_open();
    ImGui::BeginDisabled(!open);
    flow(button_width("Save"));
    if (ImGui::Button("Save")) dialogue_save(u.writeIds);
    at_track("dlg:save");
    ImGui::SetItemTooltip("dialogue.restore: writes the text with the byte-order mark and line ends the file had; then "
                          "dialogue.fix_ids writes the ids "
                          "of the texts that have none when \"Write ids on save\" is on and the file has no errors "
                          "(Ctrl+S in the text does the same)");
    flow(button_width("Reload"));
    if (ImGui::Button("Reload")) {
        if (m.dirty()) {
            u.pendingReload = true;
            u.askOpen = true;
        } else {
            dialogue_take_disk();
        }
    }
    at_track("dlg:reload");
    ImGui::SetItemTooltip("Read the file from disk again (asks first when you have unsaved edits)");
    flow(button_width("Fix ids"));
    ImGui::BeginDisabled(open && m.errors() > 0);
    if (ImGui::Button("Fix ids")) dialogue_fix_ids();
    ImGui::EndDisabled();
    at_track("dlg:fixids");
    ImGui::SetItemTooltip("dialogue.fix_ids: appends ` #id:<id>` to every text that has none (the key of its "
                          "translation and recording), saving the file "
                          "first. Disabled while the file has errors.");
    flow(check_width("Write ids on save"));
    ImGui::Checkbox("Write ids on save", &u.writeIds);
    at_track("dlg:writeids");
    ImGui::SetItemTooltip("Save also writes the ids of the texts that have none (only when the file has no errors)");
    // ---- the views and "Play from this node"
    struct ViewButton {
        const char* label;
        DialogueView view;
        const char* track;
        const char* tip;
    };
    const ViewButton views[] = {
        {"Text", DialogueView::Text, "dlg:view:text", "Only the text of the file, with the nodes and issues beside it"},
        {"Graph", DialogueView::Graph, "dlg:view:graph",
         "The flow of the conversation: a box per node and a link for every jump, choice and branch. Click a box to "
         "put "
         "the text cursor on its node; right click it to play from there; drag it to move it (the places are saved in "
         ".factoria/dialogue-layout/, never in the text)."},
        {"Split", DialogueView::Split, "dlg:view:split", "The text and the graph side by side"},
    };
    for (const ViewButton& v : views) {
        flow(button_width(v.label));
        const bool on = u.view == v.view;
        if (on) ImGui::PushStyleColor(ImGuiCol_Button, ImGui::GetStyleColorVec4(ImGuiCol_ButtonActive));
        if (ImGui::Button(v.label)) u.view = v.view;
        if (on) ImGui::PopStyleColor();
        at_track(v.track);
        ImGui::SetItemTooltip("%s", v.tip);
    }
    flow(button_width("Play"));
    if (ImGui::Button("Play")) {
        const DialogueNode* here = m.node_at_line(u.cursorLine);
        dialogue_play(here ? here->name : std::string());
    }
    at_track("dlg:play");
    ImGui::SetItemTooltip(
        "Play the conversation from the node under the cursor (the start node when the cursor is not in "
        "one) in a preview under the text. It runs the text as it is now, edits included, with no game "
        "running: the scene and the play session are not touched.");
    ImGui::EndDisabled();
}

void Editor::draw_dialogue_status() {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    ImGui::TextDisabled("Ln %d, Col %d", u.cursorLine, u.cursorColumn);
    ImGui::SameLine();
    if (m.errors() > 0)
        ImGui::TextColored(ImGui::ColorConvertU32ToFloat4(severity_color(DialogueSeverity::Error)), "%d error%s",
                           m.errors(), m.errors() == 1 ? "" : "s");
    else
        ImGui::TextDisabled("no errors");
    ImGui::SameLine();
    if (m.warnings() > 0)
        ImGui::TextColored(ImGui::ColorConvertU32ToFloat4(severity_color(DialogueSeverity::Warning)), "%d warning%s",
                           m.warnings(), m.warnings() == 1 ? "" : "s");
    if (m.stale()) {
        ImGui::SameLine();
        ImGui::TextDisabled("checking...");
    }
    ImGui::SameLine();
    ImGui::TextDisabled("%s%s%s", m.dirty() ? "modified" : "saved", m.has_bom() ? ", BOM" : "",
                        m.crlf() ? ", CRLF" : "");
    if (!u.note.empty()) {
        ImGui::SameLine();
        ImGui::TextDisabled("- %s", u.note.c_str());
    }
}

// ------------------------------------------------------------------------------------------------------------- text --
void Editor::draw_dialogue_text(ImVec2 size) {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    ImGuiContext& g = *ImGui::GetCurrentContext();
    ImGuiWindow* win = ImGui::GetCurrentWindow();
    const float lineH = ImGui::GetFontSize();  // the text field's line height
    const float digitW = ImGui::CalcTextSize("0").x;
    const int total = m.line_count();
    const float gutterW = std::ceil(digitW * float(std::max(3, digits_of(total)))) + kMarkerW + 6.0f;
    const ImVec2 p0 = ImGui::GetCursorScreenPos();
    ImGui::SetCursorScreenPos(ImVec2(p0.x + gutterW, p0.y));

    u.textId = ImGui::GetID("##dlgtext");
    char childName[320];
    std::snprintf(childName, sizeof childName, "%s/##dlgtext_%08X", win->Name, u.textId);

    if (u.resetWidget) {  // another file: no keyboard focus, a text field with an undo history of its own
        if (g.ActiveId == u.textId) ImGui::ClearActiveID();
        u.resetWidget = false;
    }
    if (u.reloadWidget) {  // the buffer was replaced outside the field: it loads it again (keeps the cursor)
        if (ImGuiInputTextState* st = ImGui::GetInputTextState(u.textId)) st->WantReloadUserBuf = true;
        u.reloadWidget = false;
    }
    if (u.jumpLine > 0) ImGui::SetKeyboardFocusHere(0);

    ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(0, 0, 0, 0));  // the colours below are drawn over the transparent text
    const bool changed = ImGui::InputTextMultiline("##dlgtext", &m.text_ref(), ImVec2(size.x - gutterW, size.y),
                                                   ImGuiInputTextFlags_CallbackCompletion, input_callback);
    ImGui::PopStyleColor();
    at_track("dlg:text");
    const bool hovered = ImGui::IsItemHovered();
    if (changed) m.edited();

    ImGuiInputTextState* st = ImGui::GetInputTextState(u.textId);
    u.active = g.ActiveId == u.textId;
    if (u.active && st) {
        m.position_of(st->GetCursorPos(), &u.cursorLine, &u.cursorColumn);
        {  // the lines the selection covers: the graph lights their boxes
            const int a = std::min({st->GetSelectionStart(), st->GetSelectionEnd(), st->GetCursorPos()});
            const int b = std::max({st->GetSelectionStart(), st->GetSelectionEnd(), st->GetCursorPos()});
            int col = 1;
            m.position_of(a, &u.selFirstLine, &col);
            m.position_of(b, &u.selLastLine, &col);
        }
        const ImGuiIO& io = ImGui::GetIO();
        if (io.KeyCtrl && ImGui::IsKeyPressed(ImGuiKey_S, false))
            dialogue_save(u.writeIds);  // the global Ctrl+S ignores a text field
    }
    if (u.jumpLine > 0) {
        if (st && u.active) {
            const int off = m.offset_of(u.jumpLine, u.jumpColumn);
            st->SetSelection(off, off);
            st->CursorFollow = true;
            st->CursorAnimReset();
            m.position_of(off, &u.cursorLine, &u.cursorColumn);
            u.jumpLine = 0;
        } else if (--u.jumpFrames < 0) {
            u.jumpLine = 0;
        }
    }

    // ---- the colours, the squiggles and the gutter
    const bool light = light_theme();
    ImGuiWindow* child = ImGui::FindWindowByName(childName);
    const ImVec2 g0 = p0, g1(p0.x + gutterW, p0.y + size.y);
    ImDrawList* pd = ImGui::GetWindowDrawList();
    pd->AddRectFilled(g0, g1, ImGui::GetColorU32(ImGuiCol_FrameBg, 0.55f));
    u.lineHeight = lineH;
    u.hoverIssue = -1;
    if (child) {
        const float ox = child->Pos.x + ImGui::GetStyle().FramePadding.x - (u.active && st ? st->Scroll.x : 0.0f);
        const float oy = child->Pos.y + ImGui::GetStyle().FramePadding.y - child->Scroll.y;
        const ImRect clip = child->InnerClipRect;
        u.originX = ox;
        u.originY = oy;
        u.rectMinX = child->Pos.x;
        u.rectMinY = child->Pos.y;
        u.rectMaxX = child->Pos.x + child->Size.x;
        u.rectMaxY = child->Pos.y + child->Size.y;
        const int first = std::max(0, int(std::floor((clip.Min.y - oy) / lineH)));
        const int last = std::min(m.line_count() - 1, int(std::floor((clip.Max.y - oy) / lineH)));
        ImDrawList* dl = child->DrawList;
        dl->PushClipRect(clip.Min, clip.Max, true);
        for (int i = first; i <= last; ++i) {
            const std::string_view line = m.line_view(i);
            const float y = oy + float(i) * lineH;
            for (const DialogueSpan& s : m.spans(i)) {
                const float x = ox + (s.begin == 0 ? 0.0f : ImGui::CalcTextSize(line.data(), line.data() + s.begin).x);
                if (x > clip.Max.x) break;
                dl->AddText(ImVec2(x, y), kind_color(s.kind, light), line.data() + s.begin, line.data() + s.end);
            }
        }
        // a zigzag under the range of every issue
        std::vector<ImVec2> zig;
        for (const DialogueIssue& issue : m.issues()) {
            const int i = issue.line - 1;
            if (i < first || i > last) continue;
            float x0, x1;
            issue_x_range(m, issue, ox, digitW, &x0, &x1);
            if (x1 < clip.Min.x || x0 > clip.Max.x) continue;
            const float yb = oy + float(i + 1) * lineH - 2.0f;
            zig.clear();
            int step = 0;
            for (float x = x0; x < x1 + 2.0f; x += 2.0f, ++step)
                zig.push_back(ImVec2(std::min(x, x1), yb + ((step & 1) ? 0.0f : 2.0f)));
            dl->AddPolyline(zig.data(), int(zig.size()), severity_color(issue.severity), ImDrawFlags_None, 1.0f);
        }
        dl->PopClipRect();

        // the issue under the mouse
        const ImVec2 mp = ImGui::GetIO().MousePos;
        if (hovered && mp.x >= clip.Min.x && mp.x < clip.Max.x && mp.y >= clip.Min.y && mp.y < clip.Max.y) {
            const int line = int(std::floor((mp.y - oy) / lineH)) + 1;
            for (int k : m.issues_on_line(line)) {
                float x0, x1;
                issue_x_range(m, m.issues()[std::size_t(k)], ox, digitW, &x0, &x1);
                if (mp.x >= x0 && mp.x <= x1) {
                    u.hoverIssue = k;
                    issue_tooltip(m.issues()[std::size_t(k)]);
                    break;
                }
            }
        }

        // the gutter: line numbers and the marker of the worst issue of the line
        pd->PushClipRect(g0, g1, true);
        const ImU32 numCol = ImGui::GetColorU32(ImGuiCol_TextDisabled);
        const ImU32 curCol = ImGui::GetColorU32(ImGuiCol_Text);
        for (int i = first; i <= last; ++i) {
            const float y = oy + float(i) * lineH;
            char num[16];
            std::snprintf(num, sizeof num, "%d", i + 1);
            const float w = ImGui::CalcTextSize(num).x;
            pd->AddText(ImVec2(g1.x - 4.0f - w, y), i + 1 == u.cursorLine ? curCol : numCol, num);
            const std::vector<int>& marks = m.issues_on_line(i + 1);
            if (!marks.empty()) {
                bool error = false;
                for (int k : marks) error = error || m.issues()[std::size_t(k)].severity == DialogueSeverity::Error;
                pd->AddCircleFilled(ImVec2(g0.x + kMarkerW * 0.5f, y + lineH * 0.5f), lineH * 0.28f,
                                    severity_color(error ? DialogueSeverity::Error : DialogueSeverity::Warning));
            }
        }
        pd->PopClipRect();
        if (ImGui::IsWindowHovered() && ImGui::IsMouseHoveringRect(g0, ImVec2(g0.x + kMarkerW + 4.0f, g1.y))) {
            const int line = int(std::floor((ImGui::GetIO().MousePos.y - oy) / lineH)) + 1;
            const std::vector<int>& marks = m.issues_on_line(line);
            if (!marks.empty()) issue_tooltip(m.issues()[std::size_t(marks.front())]);
        }
    }
}

// ------------------------------------------------------------------------------------------------------------- side --
void Editor::draw_dialogue_side(ImVec2 size) {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    ImGui::BeginChild("##dlgside", size, ImGuiChildFlags_Borders);
    const std::string issuesLabel = std::format("Issues ({})###dlgissues", m.issues().size());
    if (ImGui::BeginTabBar("##dlgsidetabs")) {
        if (ImGui::BeginTabItem("Nodes")) {
            const std::vector<DialogueNode>& nodes = m.doc().nodes;
            if (nodes.empty()) ImGui::TextDisabled("No nodes yet. A node starts with == name.");
            ImGuiListClipper nodeClip;  // a long dialogue has hundreds of nodes: only the visible rows are made
            nodeClip.Begin(int(nodes.size()));
            while (nodeClip.Step())
                for (int ni = nodeClip.DisplayStart; ni < nodeClip.DisplayEnd; ++ni) {
                    const DialogueNode& n = nodes[std::size_t(ni)];
                    int errors = 0, warnings = 0;
                    m.node_counts(std::size_t(ni), &errors, &warnings);
                    const bool here = u.cursorLine >= n.line && u.cursorLine <= std::max(n.line, n.endLine);
                    if (errors > 0) ImGui::PushStyleColor(ImGuiCol_Text, severity_color(DialogueSeverity::Error));
                    if (ImGui::Selectable((n.name + "##node" + std::to_string(n.line)).c_str(), here))
                        dialogue_jump(n.line, 1);
                    if (errors > 0) ImGui::PopStyleColor();
                    at_track("dlg:node:" + n.name);
                    if (ImGui::BeginItemTooltip()) {
                        ImGui::Text("Line %d to %d", n.line, std::max(n.line, n.endLine));
                        if (errors > 0 || warnings > 0) ImGui::Text("%d error(s), %d warning(s)", errors, warnings);
                        ImGui::EndTooltip();
                    }
                }
            ImGui::EndTabItem();
        }
        if (ImGui::BeginTabItem(issuesLabel.c_str())) {
            if (m.issues().empty()) ImGui::TextDisabled("No problems.");
            ImGuiListClipper issueClip;  // the Issues list of a big broken file has thousands of rows
            issueClip.Begin(int(m.issues().size()));
            while (issueClip.Step())
                for (int ki = issueClip.DisplayStart; ki < issueClip.DisplayEnd; ++ki) {
                    const std::size_t k = std::size_t(ki);
                    const DialogueIssue& i = m.issues()[k];
                    ImGui::PushStyleColor(ImGuiCol_Text, severity_color(i.severity));
                    const std::string label = std::format("{}:{}  {}##issue{}", i.line, i.column, i.message, k);
                    if (ImGui::Selectable(label.c_str(), false)) dialogue_jump(i.line, i.column);
                    ImGui::PopStyleColor();
                    at_track("dlg:issue:" + std::to_string(k));
                    if (ImGui::IsItemHovered()) issue_tooltip(i);
                }
            ImGui::EndTabItem();
        }
        ImGui::EndTabBar();
    }
    ImGui::EndChild();
}

}  // namespace fa::editor
