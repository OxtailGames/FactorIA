// The editor's side of the Dialogue panel (dialogue_panel.cpp, docs/DIALOGUE.md): which file is shown, reading it and
// noticing that it changed on disk, and the commands and undo entries of an edit. Nothing is written until Save: Save,
// Fix ids and New are dialogue.* commands run by dialogue_edit() (the same calls the Console and the AI make), and
// their `undo` is a step of the editor's own stack ({"$dialogue": dialogue.restore arguments}). A file that changes on
// disk while the panel has edits asks before anything is lost.
#include <algorithm>
#include <cctype>
#include <format>

#include "dialogue_panel.h"
#include "editor_internal.h"
#include "fa/audio/audio.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr std::size_t kMaxDialogueFile = 2u * 1024u * 1024u;  // dialogue.restore refuses a longer text

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.starts_with("./")) p.erase(0, 2);
    return p;
}

bool read_raw_file(const std::string& path, std::string* out) {
    auto bytes = fs::read_bytes(path);
    if (!bytes.ok()) return false;
    out->assign(reinterpret_cast<const char*>(bytes->data()), bytes->size());
    return true;
}

}  // namespace

DialogueUi::DialogueUi() : panel(std::make_unique<DialoguePanel>()) {
    model.parse_at_once_up_to(DialoguePanel::kParseInFrame);  // a long file is parsed aside, as its edits are
}
DialogueUi::~DialogueUi() = default;
DialogueUi& DialogueUi::operator=(DialogueUi&&) noexcept = default;

// ------------------------------------------------------------------------------------------------------- which file --

bool Editor::open_dialogue_document(const std::string& rel) {
    if (!engine_) return false;
    showDialogue_ = true;
    open_panel("dialogue");
    dialogue_request_open(rel);
    return dialogue_.model.is_open() && dialogue_.model.path() == normal_path(rel);
}

// Opens `rel`, or asks first when the open file has edits that would be lost.
void Editor::dialogue_request_open(const std::string& rel) {
    DialogueUi& u = dialogue_;
    const std::string path = normal_path(rel);
    wake_in(0.0, "dialogue");
    if (u.model.is_open() && u.model.dirty() && u.model.path() == path)
        return;  // already open with edits: reading it again would drop them
    if (u.model.is_open() && u.model.dirty()) {
        u.pendingPath = path;
        u.askSwitch = true;
        u.askReload = false;
        return;
    }
    if (!dialogue_load(path))
        notify(toolui::Text("editor.dialogue.say.cannotOpenInTheDialogue"_k, Json{{"path", path}, {"error", u.error}}),
               2);
}

bool Editor::dialogue_load(const std::string& rel) {
    DialogueUi& u = dialogue_;
    const std::string path = normal_path(rel);
    std::string raw;
    if (!read_raw_file(path, &raw)) {
        u.error = toolui::Text("editor.dialogue_editor.say.cannotBeReadPickAFile"_k, Json{{"path", path}});
        return false;
    }
    u.model.open(path, raw);
    u.error = {};
    u.note = {};
    u.stampTime = fs::modified_time(path);
    u.stampSize = fs::file_size(path);
    u.checkedAt = time_;
    u.pendingPath.clear();
    u.askSwitch = u.askReload = false;
    wake_in(0.0, "dialogue");
    return true;
}

// Reads the file again and takes its text, dropping the edits (the buttons that ask first, and "Reload from disk" of the
// conflict bar).
void Editor::dialogue_take_disk() {
    DialogueUi& u = dialogue_;
    std::string raw;
    if (!u.model.is_open()) return;
    wake_in(0.0, "dialogue");
    if (!read_raw_file(u.model.path(), &raw)) {
        u.error = toolui::Text("editor.dialogue_editor.say.cannotBeReadItWasDeleted"_k, Json{{"path", u.model.path()}});
        u.model.disk_gone();
        return;
    }
    u.model.take_disk(raw);
    u.stampTime = fs::modified_time(u.model.path());
    u.stampSize = fs::file_size(u.model.path());
    u.error = {};
    u.note = toolui::Text("editor.dialogue_editor.say.reloadedFromDisk"_k);
}

// Once in half a second: did the file change on disk? A small file is read every time (the 15 ms steps of a Windows file
// time can hide a change); a big one only when its time or size changed.
void Editor::dialogue_poll() {
    DialogueUi& u = dialogue_;
    if (!u.model.is_open() || !files_due(u.checkedAt, u.seen, 0.5)) return;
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
    if (u.model.disk_changed(raw) == DialogueDisk::Reloaded)
        u.note = toolui::Text("editor.dialogue_editor.say.theFileChangedOnDiskReloaded"_k);
}

// The answer to the question about unsaved edits: "save", "discard" or "cancel".
void Editor::dialogue_answer(const std::string& answer) {
    DialogueUi& u = dialogue_;
    const bool reload = u.askReload;
    if (answer == "cancel") {
        u.pendingPath.clear();
        u.askSwitch = u.askReload = false;
        return;
    }
    if (answer == "save" && !dialogue_save(u.writeIds)) return;  // the question stays
    u.askSwitch = u.askReload = false;
    if (reload) {
        dialogue_take_disk();
        return;
    }
    const std::string next = u.pendingPath;
    if (!dialogue_load(next))
        notify(toolui::Text("editor.dialogue.say.cannotOpen"_k, Json{{"next", next}, {"error", u.error}}), 2);
}

// ----------------------------------------------------------------------------------------------------------- edits --

bool Editor::dialogue_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error, int* done) {
    DialogueUi& u = dialogue_;
    if (done) *done = 0;
    auto fail = [&](const std::string& message) {
        u.error = toolui::literal_text(message);  // an engine's answer, shown as it is
        if (error) *error = message;
        wake_in(0.0, "dialogue");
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
        // The first call's undo holds the file as it was before the whole edit.
        if (undoArgs.is_null() && r.result.is_object() && r.result.contains("undo") &&
            r.result["undo"].contains("args"))
            undoArgs = r.result["undo"]["args"];
    }
    if (!undoArgs.is_null()) {
        undo_.push_back(Json::object({{"$dialogue", undoArgs}}));
        redo_.clear();
        lastEditKey_ = key;
        lastEditTime_ = time_;
        lastEditKind_ = UndoEntry::Kind::Special;  // neither a snapshot nor a command edit merges into it
    }
    if (!problem.empty()) return fail(problem);
    u.error = {};
    wake_in(0.0, "dialogue");
    return true;
}

// Writes the buffer (dialogue.restore: the bytes with the mark and line ends the file had) and, when asked and the file
// has no errors, writes the ids of the texts that have none (dialogue.fix_ids). One undo step for both.
bool Editor::dialogue_save(bool writeIds) {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    if (!engine_ || !m.is_open()) return false;
    wake_in(0.0, "dialogue");
    m.flush();
    const std::string raw = m.raw_for_save();
    if (raw.size() > kMaxDialogueFile) {
        u.error = toolui::Text("editor.dialogue_editor.say.theFileIsLongerThan2"_k);
        notify(u.error, 2);
        return false;
    }
    std::vector<ModelCall> calls;
    const bool write = m.dirty() || m.missing() || m.mixed_line_ends();  // mixed line ends are written back as one kind
    if (write) calls.push_back({"dialogue.restore", Json::object({{"path", m.path()}, {"text", raw}})});
    const bool ids = writeIds && m.errors() == 0 && m.missing_ids() > 0;
    if (ids) calls.push_back({"dialogue.fix_ids", Json::object({{"path", m.path()}})});
    if (calls.empty()) {
        u.note = toolui::Text("editor.dialogue_editor.say.nothingToSave"_k);
        return true;
    }
    std::string err;
    int done = 0;
    const bool ok = dialogue_edit("dlg:save:" + std::to_string(uiFrame_), calls, &err, &done);
    if (done > 0) {  // the file on disk is what the commands wrote: the buffer follows it (fix_ids changed the text)
        std::string now;
        if (read_raw_file(m.path(), &now)) {
            if (now == raw)
                m.mark_saved(now);
            else
                m.take_disk(now);
            u.stampTime = fs::modified_time(m.path());
            u.stampSize = fs::file_size(m.path());
        }
        project_files_changed();
    }
    if (!ok) {
        notify(toolui::Text("editor.dialogue.say.couldNotSave"_k, Json{{"path", m.path()}, {"err", err}}), 2);
        return false;
    }
    u.checkedAt = time_;
    int assigned = 0;
    if (ids && u.lastResult.is_object()) assigned = u.lastResult.value("assigned", 0);
    if (assigned > 0)
        u.note = toolui::Text("editor.dialogue_editor.say.savedAndWroteId"_k, Json{{"count", assigned}});
    else if (writeIds && m.errors() > 0)
        u.note = toolui::Text("editor.dialogue_editor.say.savedIdsWereNotWrittenThe"_k);
    else
        u.note = toolui::Text("editor.dialogue_editor.say.saved"_k);
    return true;
}

void Editor::dialogue_fix_ids() {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    if (!m.is_open()) return;
    wake_in(0.0, "dialogue");
    m.flush();
    if (m.errors() > 0) {
        u.error = toolui::Text("editor.dialogue_editor.say.fixTheErrorsFirstDialogueFix"_k);
        return;
    }
    if (m.missing_ids() == 0 && !m.dirty()) {
        u.note = toolui::Text("editor.dialogue_editor.say.everyTextAlreadyHasAnId"_k);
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
        u.error = toolui::Text("editor.dialogue_editor.say.aDialogueNameIsLettersDigits"_k);
        wake_in(0.0, "dialogue");
        return false;
    }
    Json names = Json::array();
    for (const std::string& part : split(speakers, ','))
        if (const std::string_view one = trim(part); !one.empty()) names.push_back(std::string(one));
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
        notify(toolui::Text(
                   "editor.dialogue.say.couldNotTheDialogueEdit"_k,
                   Json{{"forward", std::string(forward ? "redo" : "undo")}, {"error", command_error_text(r.error)}}),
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
            notify(toolui::Text(forward ? toolui::TextKey("editor.dialogue.say.redidChange"_k)
                                        : toolui::TextKey("editor.dialogue.say.undidChange"_k),
                                Json{{"path", path}}));
    }
    wake_in(0.0, "dialogue");
    project_files_changed();
}

void Editor::dialogue_jump(int line, int column) {
    dialogue_.panel->jump(line, column);
    wake_in(0.0, "dialogue");
}

// ------------------------------------------------------------------------------------------------------------ panel --

void Editor::dialogue_play_voice(const std::string& path) {
    DialogueUi& u = dialogue_;
    if (!engine_) return;
    if (u.voice != 0) engine_->audio().stop(u.voice);
    u.voice = path.empty() ? 0 : engine_->audio().play(path);
    if (!path.empty() && u.voice == 0)
        notify(toolui::Text("editor.dialogue.say.couldNotPlay"_k, Json{{"path", path}}), 1);
}

DialoguePanelHost Editor::dialogue_host() {
    DialogueUi& u = dialogue_;
    DialoguePanelHost host;
    host.model = &u.model;
    host.hasProject = engine_ != nullptr;
    host.files = &u.files;
    host.filesRevision = u.filesRevision;
    host.localization = engine_ ? &engine_->project().localization : nullptr;
    host.error = u.error;
    host.note = u.note;
    host.writeIds = u.writeIds;
    host.question = u.askSwitch   ? DialoguePanelHost::Question::Switch
                    : u.askReload ? DialoguePanelHost::Question::Reload
                                  : DialoguePanelHost::Question::None;
    host.open = [this](const std::string& rel) { dialogue_request_open(rel); };
    host.create = [this](const std::string& name, const std::string& speakers) { return dialogue_new(name, speakers); };
    host.save = [this] { dialogue_save(dialogue_.writeIds); };
    host.reload = [this] {
        if (dialogue_.model.dirty())
            dialogue_.askReload = true;
        else
            dialogue_take_disk();
        wake_in(0.0, "dialogue");
    };
    host.fixIds = [this] { dialogue_fix_ids(); };
    host.keepMine = [this] { dialogue_.model.keep_mine(); };
    host.takeDisk = [this] { dialogue_take_disk(); };
    host.setWriteIds = [this](bool on) { dialogue_.writeIds = on; };
    host.answer = [this](const std::string& answer) { dialogue_answer(answer); };
    host.readFile = [](const std::string& path) {
        std::string text;
        if (!fs::exists(path) || !read_raw_file(path, &text)) text.clear();
        return text;
    };
    host.writeFile = [this](const std::string& path, const std::string& text) {
        const auto written = fs::write_text(path, text);
        if (!written.ok())
            dialogue_.error = toolui::Text("editor.dialogue_editor.say.couldNotSaveTheBoxPlaces"_k,
                                           Json{{"path", path}, {"why", written.error().message}});
        return written.ok();
    };
    host.badPlaces = [this](const std::string& path, const std::string& why) {
        dialogue_.note =
            toolui::Text("editor.dialogue_editor.say.ignoredTheSavedBoxPlaces"_k, Json{{"path", path}, {"why", why}});
    };
    host.fileExists = [](const std::string& path) { return fs::exists(path); };
    host.playVoice = [this](const std::string& path) { dialogue_play_voice(path); };
    return host;
}

void Editor::declare_dialogue_panel() {
    DialogueUi& u = dialogue_;
    toolui::Ui& ui = shell_->ui();
    if (engine_) {
        if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
        if (u.filesRevision != projBrowser_.revision + 1) {
            u.filesRevision = projBrowser_.revision + 1;
            u.files.clear();
            for (const BrowserFile& f : projBrowser_.listing.files)
                if (to_lower(f.path).ends_with(".dialogue")) u.files.push_back(f.path);
            std::sort(u.files.begin(), u.files.end());
        }
    }
    dialogue_poll();
    if (shell_->take_keys("dialogue") && !ui.focus().starts_with(ui.child_id(""))) u.panel->focus_content();
    u.panel->declare(ui, dialogue_host());
}

// The names the autotest (and an agent) clicks by: the controls the panel declared, the items of its open lists and
// menus, and the boxes of the graph.
void Editor::track_dialogue() {
    if (!at_recording() || !shell_ || !showDialogue_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    const DialoguePanel& panel = *dialogue_.panel;
    for (const auto& [name, node] : panel.nodes())
        if (ui.find(node)) at_track_node(name, node);
    for (const auto& [prefix, list] : panel.lists()) {
        const toolui::Node* rows = ui.find(list + "/rows");
        if (!rows) continue;
        std::vector<std::pair<std::string, std::string>> found;
        for (toolui::NodeIndex i = rows->firstChild; i != toolui::kNoNode; i = ui.nodes()[i].nextSibling) {
            const std::string_view id = ui.nodes()[i].id;
            const std::size_t at = id.rfind("/o:");
            if (at != std::string_view::npos) found.emplace_back(prefix + std::string(id.substr(at + 3)), id);
        }
        for (const auto& [name, node] : found) at_track_node(name, node);
    }
    at_track_menu(panel.menu());

    const toolui::Node* graph = nullptr;
    for (const auto& [name, node] : panel.nodes())
        if (name == "dlg:graph") graph = ui.find(node);
    if (!graph) return;
    int recorded = 0;
    for (const toolui::GraphNode& box : panel.graph().nodes) {
        const std::optional<Vec2> px = panel.box_px(ui, box.key);
        if (!px || px->x < graph->clip.x || px->y < graph->clip.y || px->x >= graph->clip.x + graph->clip.w ||
            px->y >= graph->clip.y + graph->clip.h)
            continue;
        const std::string name = "dlg:box:" + box.key;
        const Vec2 at{px->x / dpi_, px->y / dpi_};
        atWidgets_[name] = at;
        atWidgetFrame_[name] = uiFrame_;
        atWidgetEnabled_[name] = graph->enabled;
        atWidgetShown_[name] = true;
        agent_record(name, Vec2{at.x - 4, at.y - 4}, Vec2{at.x + 4, at.y + 4}, graph->enabled, true, graph->id);
        if (++recorded >= 200) break;
    }
}

}  // namespace fa::editor
