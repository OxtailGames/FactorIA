// The editor's side of the Blockout panel (Panels > Blockout; level_panel.cpp draws it): a level document (*.level.json,
// docs/modeling/MODELING_LEVELS.md) is opened and read again when its file changes. Nothing here writes the file: every edit is a
// level.* command (Editor::level_run), so an AI can make the same edit, and each edit is ONE entry of the editor's undo stack,
// {"$level": the `restore` the command returned}, run as level.restore. The viewport tool (level_tool.cpp) sends its edits
// through the same Editor::level_run, so the file, the live LevelGeometry and Undo stay one path.
#include <algorithm>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "level_model.h"
#include "level_panel.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr double kLevelPollSeconds = 0.3;               // how often the open file is looked at
constexpr std::int64_t kLevelRereadBytes = 256 * 1024;  // a file up to this size is read and compared at every look

constexpr double kLevelSceneSeconds = 0.25;  // a script writes a component without moving a revision

// What the panel shows that something else than the panel changes: the viewport tool, a command, the scene.
struct Seen {
    std::uint64_t docVersion = 0;
    std::string openPath, error, noUndoNote, selectedGroup, selectedSlot, toolStatus, checkNote, selectedDocument;
    std::vector<std::string> selected;
    LevelToolMode toolMode = LevelToolMode::Off;
    bool snap = false, editable = false, inScene = false, checkDone = false, checkShow = false;
    bool capsule = false, step = false, jump = false, reach = false, slope = false;
    const void* job = nullptr;
    int checkFocus = -1;
    float body[6] = {};
    int from[6] = {};
};

// What of the scene the panel shows, and the state of the scene it was read from: finding it walks entities.
struct SceneRead {
    const World* world = nullptr;
    std::uint64_t revision = 0, list = 0, generation = 0, docVersion = 0;
    std::size_t entities = 0;
    bool guides = false, inScene = false;
    double at = 0.0;
    LevelBody body;
};

}  // namespace

struct LevelDock {
    LevelPanel panel;
    LevelHost host;
    Seen seen;
    SceneRead scene;
};

LevelDock& Editor::level_dock() {
    if (levelDock_) return *levelDock_;
    levelDock_ = std::make_shared<LevelDock>();
    LevelDock& d = *levelDock_;
    d.host.open = [this](const std::string& path) { open_level_document(path); };
    d.host.reload = [this] { level_reload(true); };
    d.host.create = [this](const std::string& path) {
        const std::string p = level_normal_path(path);
        if (level_run("level.create", Json::object({{"path", p}}))) open_level_document(p);
    };
    d.host.addToScene = [this] { level_add_to_scene(); };
    d.host.run = [this](const std::string& command, const Json& args) { return level_run(command.c_str(), args); };
    d.host.runFrom = [this](const std::string& command, const Json& args, const LevelDoc& basis) {
        return level_run_from(command.c_str(), args, basis);
    };
    d.host.finishWrites = [this] { finish_document_writes(); };
    d.host.body = [this] { return level_body(); };
    d.host.check = [this] { level_check_start(); };
    d.host.focusFinding = [this](int finding) { level_focus_finding(finding); };
    d.host.warn = [this](const std::string& message) { notify(toolui::literal_text(message), 1); };
    return d;
}

const LevelHost& Editor::level_host() {
    LevelDock& d = level_dock();
    d.host.state = &level_;
    d.host.editable = play_ == PlayState::Edit;
    const Entity sel = engine_ ? selected() : kNullEntity;
    const LevelGeometry* shown = sel.is_null() ? nullptr : world().get<LevelGeometry>(sel);
    if (!shown)
        d.host.selectedDocument.clear();
    else if (d.host.selectedDocument != shown->document)
        d.host.selectedDocument = shown->document;
    d.host.inScene = d.scene.inScene;
    d.host.checkRunning = level_check_running();
    d.host.checkStale = level_check_stale();
    return d.host;
}

LevelPanel* Editor::level_panel() { return levelDock_ ? &levelDock_->panel : nullptr; }

void Editor::declare_level_panel() {
    LevelDock& d = level_dock();
    d.scene.inScene = engine_ && !level_geometry_entity().is_null();
    d.panel.declare(shell_->ui(), level_host());
}

// Once a frame while the panel is in front: the open file is looked at, and what changed behind the panel's back is shown.
void Editor::update_level_panel() {
    if (!shell_ || !shell_->shown("level") || !engine_) return;
    LevelUi& u = level_;
    if (!u.openPath.empty() && files_due(u.lastPollAt, u.seen, kLevelPollSeconds)) level_reload(false);
    LevelDock& d = level_dock();
    const bool guides = d.panel.guides_shown();
    const World& w = world();
    SceneRead& sc = d.scene;
    if (sc.world != &w || sc.revision != w.revision() || sc.list != w.list_revision() ||
        sc.generation != w.scene_generation() || sc.entities != w.entity_count() || sc.docVersion != u.docVersion ||
        sc.guides != guides || time_ < sc.at || time_ - sc.at >= kLevelSceneSeconds) {
        sc = {&w,
              w.revision(),
              w.list_revision(),
              w.scene_generation(),
              u.docVersion,
              w.entity_count(),
              guides,
              !level_geometry_entity().is_null(),
              time_,
              guides ? level_body() : LevelBody{}};
    }
    const LevelHost& host = level_host();
    const LevelCheckJob* job = u.checkJob.get();
    // Compared in place: a still panel copies nothing.
    Seen& seen = d.seen;
    bool changed = false;
    const auto take = [&changed](auto& kept, const auto& now) {
        if (kept == now) return;
        kept = now;
        changed = true;
    };
    take(seen.docVersion, u.docVersion);
    take(seen.openPath, u.openPath);
    take(seen.error, u.error);
    take(seen.noUndoNote, u.noUndoNote);
    take(seen.selectedGroup, u.selectedGroup);
    take(seen.selectedSlot, u.selectedSlot);
    take(seen.toolStatus, u.toolStatus);
    take(seen.checkNote, u.checkNote);
    take(seen.selectedDocument, host.selectedDocument);
    take(seen.selected, u.selected);
    take(seen.toolMode, u.toolMode);
    take(seen.snap, u.snap);
    take(seen.editable, host.editable);
    take(seen.inScene, host.inScene);
    take(seen.checkDone, job && job->done.load(std::memory_order_acquire));
    take(seen.checkShow, u.checkShow);
    take(seen.capsule, u.guideCapsule);
    take(seen.step, u.guideStep);
    take(seen.jump, u.guideJump);
    take(seen.reach, u.guideReach);
    take(seen.slope, u.guideSlope);
    take(seen.job, static_cast<const void*>(job));
    take(seen.checkFocus, u.checkFocus);
    if (guides) {
        const LevelBody& b = sc.body;
        const float values[6] = {b.height, b.radius, b.stepHeight, b.slopeLimit, b.jumpHeight, b.reach};
        const LevelBodySource sources[6] = {b.heightFrom,     b.radiusFrom,     b.stepHeightFrom,
                                            b.slopeLimitFrom, b.jumpHeightFrom, b.reachFrom};
        for (int i = 0; i < 6; ++i) {
            take(seen.body[i], values[i]);
            take(seen.from[i], static_cast<int>(sources[i]));
        }
    }
    if (changed) shell_->ui().invalidate();
}

void Editor::level_forget_panel() {
    const std::uint64_t version =
        level_.docVersion;  // only grows: what was made of a version is never taken for another's
    level_ = LevelUi{};
    level_.docVersion = version;
    if (levelDock_) levelDock_->panel.forget();
}

void Editor::track_level() {
    if (!at_recording() || !shell_ || !levelDock_ || shell_->stage() || !shell_->shown("level")) return;
    for (const auto& [name, node] : levelDock_->panel.nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

// ----------------------------------------------------------------------------------------------------------- the file --
bool Editor::open_level_document(const std::string& rel) {
    if (!engine_) return false;
    LevelUi& u = level_;
    u.openPath = level_normal_path(rel);
    u.path = u.openPath;
    u.noUndoNote.clear();
    u.status.clear();
    u.selected.clear();
    u.selectedGroup.clear();
    level_reload(true);
    showLevel_ = true;
    focus_window("Level");
    wake_in(0.0, "level");
    if (!u.doc) {
        notify(toolui::Text("editor.level.say.cannotOpenInTheBlockout"_k, Json{{"rel", rel}, {"error", u.error}}), 2);
        return false;
    }
    return true;
}

// Reads the open document again when its file changed (a different time or size) or when `force` says a command just wrote it.
void Editor::level_reload(bool force) {
    LevelUi& u = level_;
    u.lastPollAt = time_;
    if (u.openPath.empty()) {
        u.doc.reset();
        return;
    }
    const std::int64_t mtime = fs::modified_time(u.openPath), size = fs::file_size(u.openPath);
    // A small file is read and compared every time: its time and size can stay the same after an edit (a same-size change within
    // the file system's time step, ~15 ms on Windows). A big one is read when its time or size changes.
    const bool small = size >= 0 && size <= kLevelRereadBytes;
    if (!force && u.doc && !small && mtime == u.stampTime && size == u.stampSize) return;
    u.stampTime = mtime;
    u.stampSize = size;
    auto loaded = load_level_doc(u.openPath);
    if (!loaded.ok()) {
        const std::string why = loaded.error().to_string();
        if (u.doc || u.error != why) ++u.docVersion;
        u.doc.reset();
        u.error = why;
        return;
    }
    u.error.clear();
    if (u.doc && *u.doc == *loaded) return;  // nothing changed
    level_adopt(std::make_shared<const LevelDoc>(std::move(*loaded)));
}

// The panel shows `doc`, the document just read; what is selected has to exist still.
void Editor::level_adopt(std::shared_ptr<const LevelDoc> doc) {
    LevelUi& u = level_;
    u.doc = std::move(doc);
    ++u.docVersion;
    auto gone = [&](const std::string& id) { return level_brush_index(*u.doc, id) < 0; };
    u.selected.erase(std::remove_if(u.selected.begin(), u.selected.end(), gone), u.selected.end());
    if (!u.selectedGroup.empty() && level_group_index(*u.doc, u.selectedGroup) < 0) u.selectedGroup.clear();
    if (u.doc->materials.empty()) return;
    bool slot = false;
    for (const LevelMaterial& m : u.doc->materials) slot = slot || m.name == u.selectedSlot;
    if (!slot) u.selectedSlot = u.doc->materials.front().name;
}

// Runs one level.* command and, when it changed the file, pushes its undo entry (one step per command). A big document is
// written on a thread (aside_writes.cpp): true then says the command was taken, and level_ran has its answer.
bool Editor::level_run(const char* command, const Json& args, std::function<void(const Json&)> done) {
    if (!engine_) return false;
    finish_document_writes();  // one write of a document at a time, in the order pressed
    const std::string path = args.is_object() ? args.value("path", std::string()) : std::string();
    if (document_write_aside(path)) return level_write_aside(command, args, nullptr, std::move(done));
    const CommandResult r = engine_->commands().call(command, args);
    if (!level_ran(command, args, r, 0, nullptr)) return false;
    if (done) done(r.result);
    return true;
}

bool Editor::level_write_aside(const std::string& command, const Json& args, std::shared_ptr<const LevelDoc> basis,
                               std::function<void(const Json&)> done) {
    // what the worker tells: the file no longer held `basis`, or the document it wrote and the file's time and size
    struct Read {
        bool changed = false;
        std::shared_ptr<const LevelDoc> doc;
        std::int64_t mtime = 0, size = -1;
    };
    const std::string path = args.value("path", std::string());
    const std::uint64_t step = push_pending_step("$level");
    auto read = std::make_shared<Read>();
    AsideCommand c{command, args, {}, {}};
    c.done = [this, command, args, step, read, done = std::move(done)](const CommandResult& r) {
        if (read->changed) {
            settle_pending_step("$level", step, nullptr);
            level_refused_stale();
            return TableEditResult{false, {}, {}};
        }
        if (read->doc && args.value("path", std::string()) == level_.openPath) {
            level_.stampTime = read->mtime;
            level_.stampSize = read->size;
        }
        const bool ok = level_ran(command, args, r, step, read->doc);
        if (ok && done) done(r.result);
        return TableEditResult{ok, {}, {}};
    };
    if (basis)
        c.hooks.refuse = [path, basis = std::move(basis), read]() -> std::string {
            auto now = load_level_doc(path);
            read->changed = !now.ok() || !(now.value() == *basis);
            return read->changed ? "the level file changed" : "";
        };
    c.hooks.then = [path, read] {
        const std::int64_t mtime = fs::modified_time(path), size = fs::file_size(path);
        if (auto loaded = load_level_doc(path); loaded.ok()) {
            read->doc = std::make_shared<const LevelDoc>(std::move(*loaded));
            read->mtime = mtime;
            read->size = size;
        }
    };
    const TableEditResult taken = run_aside(std::move(c));
    wake_in(0.0, "level");
    return taken.ok;
}

// What follows a level.* command: its step of Undo (`step`: the pending one of a command that ran aside) and the document
// read again (`read`: what the worker read).
bool Editor::level_ran(const std::string& command, const Json& args, const CommandResult& r, std::uint64_t step,
                       const std::shared_ptr<const LevelDoc>& read) {
    LevelUi& u = level_;
    if (!engine_) return false;
    if (!r.ok) {
        if (step != 0) settle_pending_step("$level", step, nullptr);
        notify(toolui::literal_text(command + ": " + command_error_text(r.error)), 2);
        u.lastResult = Json(nullptr);
        level_reload(true);
        return false;
    }
    after_command(command, args, r);
    u.lastResult = r.result;
    u.noUndoNote = level_no_undo_note(r.result);
    const auto entry = level_undo_entry(r.result);
    if (step != 0) {
        settle_pending_step("$level", step, entry ? (*entry)["$level"] : Json(nullptr));
    } else if (entry) {
        undo_.push_back(*entry);
        redo_.clear();
        lastEditKey_.clear();
    }
    if (!entry && !u.noUndoNote.empty()) {
        redo_.clear();  // the file changed in a way the redo steps do not know
        notify(toolui::literal_text(u.noUndoNote), 1);
    }
    if (read && args.value("path", std::string()) == u.openPath) {
        u.lastPollAt = time_;
        u.error.clear();
        level_adopt(read);
        if (shell_) shell_->ui().invalidate();
    } else {
        level_reload(true);
    }
    project_files_changed();
    return true;
}

void Editor::level_refused_stale() {
    level_.toolStatus =
        "The level file changed while you were editing (the Console, an AI or another program): the edit was not "
        "written. Press Reload in the Blockout panel and do it again.";
    notify(toolui::literal_text(level_.toolStatus), 1);
    level_reload(true);
}

// level_run for an edit that WRITES a document made from `basis` (a whole-document level.restore, or level.set_brush with the
// brush's every field): when the file no longer holds `basis` (the Console, an AI or another program wrote it meanwhile) the edit
// would put the old numbers back over those changes, so nothing is written, the user is told and the panel reads the file again.
// The file is compared just before the write, which narrows the window a write by someone else can fall in to the time of the
// command; it does not close it (the editor holds no lock the other writers take).
bool Editor::level_run_from(const char* command, const Json& args, const LevelDoc& basis) {
    if (!engine_) return false;
    finish_document_writes();
    const std::string path = args.is_object() ? args.value("path", std::string()) : std::string();
    if (document_write_aside(path))
        return level_write_aside(command, args, std::make_shared<const LevelDoc>(basis), {});
    auto now = path.empty() ? Result<LevelDoc>(Error{"no path", ""}) : load_level_doc(path);
    if (!now.ok() || !(now.value() == basis)) {
        level_refused_stale();
        return false;
    }
    return level_run(command, args);
}

// scene.spawn an entity whose LevelGeometry shows the open document: one Undo step of the scene.
void Editor::level_add_to_scene() {
    const std::string path = level_.openPath;
    if (!engine_ || path.empty()) return;
    const Json comps = Json::object({{"LevelGeometry", Json::object({{"document", path}})}});
    std::string err;
    const CommandResult r = edit_command("level:spawn:" + std::to_string(uiFrame_), "scene.spawn",
                                         Json::object({{"name", "Level"}, {"components", comps}}), &err);
    if (!r.ok)
        notify(toolui::Text("editor.level.say.couldNotAddTheLevel"_k, Json{{"err", err}}), 2);
    else
        select_id(r.result.value("id", std::string()));
}

void Editor::level_apply_undo(const Json& entry, bool forward) {
    LevelUi& u = level_;
    const Json args = level_undo_args(entry);
    const std::string command = level_undo_command(entry);
    if (args.is_null() || command.empty() || !engine_) {
        notify("editor.level.say.thatLevelEditIsNo"_k, 1);
        return;
    }
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify(toolui::Text(
                   "editor.level.say.couldNotTheLevelEdit"_k,
                   Json{{"forward", std::string(forward ? "redo" : "undo")}, {"error", command_error_text(r.error)}}),
               2);
        return;
    }
    after_command(command, args, r);
    if (auto back = level_undo_entry(r.result))
        (forward ? undo_ : redo_).push_back(*back);
    else
        notify(toolui::Text("editor.level.say.thisStepCannotBeAgain"_k,
                            Json{{"forward", (forward ? "undone" : "redone")}}),
               1);
    const std::string doc = args.value("path", std::string());
    if (!doc.empty() && doc != u.openPath) {
        u.openPath = doc;
        u.path = doc;
    }
    level_reload(true);
    project_files_changed();
    if (shell_) shell_->ui().invalidate();
}

}  // namespace fa::editor
