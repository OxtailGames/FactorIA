// The editor's side of the Voxel panel (Panels > Voxel; voxel_panel.cpp draws it): a voxel document (*.voxel.json,
// docs/modeling/MODELING_VOXELS.md) is opened, read again when its file changes and baked. Nothing here writes the file: every edit is
// a voxel.* command (Editor::voxel_run), so an AI can make the same edit, and each edit is ONE entry of the editor's undo stack,
// {"$voxel": the `restore` the command returned}, run as its own command (voxel.restore, or voxel.set_layer with the old values).
#include <algorithm>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "painter_pictures.h"
#include "voxel_panel.h"

namespace fa::editor {

namespace {

constexpr double kVoxelPollSeconds = 0.3;  // how often the open file is looked at for a change made outside the panel
constexpr double kVoxelBakeTimeoutSeconds = 900;  // a safety net far above a bake: the command's own caps decide

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.rfind("./", 0) == 0) p.erase(0, 2);
    return p;
}

}  // namespace

struct VoxelDock {
    PainterPictures pictures;  // before the panel: it lets go of its textures when it is destroyed
    std::unique_ptr<VoxelPanel> panel;
    VoxelHost host;
    bool front = false;
};

VoxelDock& Editor::voxel_dock() {
    if (voxelDock_) return *voxelDock_;
    voxelDock_ = std::make_shared<VoxelDock>();
    VoxelDock& d = *voxelDock_;
    d.pictures.retire = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});
    };
    d.panel = std::make_unique<VoxelPanel>(d.pictures);
    d.host.open = [this](const std::string& path) { open_voxel_document(path); };
    d.host.reload = [this] { voxel_reload(true); };
    d.host.run = [this](const std::string& command, const Json& args) { voxel_run(command.c_str(), args); };
    d.host.bake = [this] { voxel_bake(); };
    d.host.cancelBake = [this] { voxelBakeJob_.cancel(); };
    return d;
}

const VoxelHost& Editor::voxel_host() {
    VoxelDock& d = voxel_dock();
    d.host.state = &voxel_;
    d.host.editable = play_ == PlayState::Edit;
    d.host.baking = voxelBakeJob_.running();
    d.host.focusLosses = focusLosses_;
    return d.host;
}

void Editor::declare_voxel_panel() {
    VoxelDock& d = voxel_dock();
    if (shell_->take_keys("voxel")) d.panel->focus_canvas();
    d.front = true;
    d.panel->declare(shell_->ui(), voxel_host());
}

// Once a frame: what the panel was doing ends when it stops being in front, and the open file is looked at.
void Editor::update_voxel_panel() {
    VoxelUi& u = voxel_;
    if (!shell_ || !shell_->shown("voxel")) {
        if (voxelDock_ && std::exchange(voxelDock_->front, false)) voxel_idle();
        return;
    }
    // Never in the middle of a stroke.
    if (u.openPath.empty() || u.stroke.active() || u.tool.active()) return;
    if (files_due(u.lastPollAt, u.seen, kVoxelPollSeconds)) {
        const std::uint64_t before = u.docVersion;
        voxel_reload(false);
        if (u.docVersion != before) shell_->ui().invalidate();
    }
}

// A stroke never outlives the panel it was drawn in.
void Editor::voxel_idle() {
    voxel_.stroke.cancel();
    voxel_.tool.cancel();
}

void Editor::voxel_forget_panel() {
    const std::uint64_t version =
        voxel_.docVersion;  // only grows: what was made of a version is never taken for another's
    voxel_ = VoxelUi{};
    voxel_.docVersion = version;
    if (voxelDock_) voxelDock_->panel->forget();
}

void Editor::voxel_release_textures() { voxelDock_.reset(); }

void Editor::track_voxel() {
    if (!at_recording() || !shell_ || !voxelDock_ || shell_->stage() || !shell_->shown("voxel")) return;
    for (const auto& [name, node] : voxelDock_->panel->nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

VoxelPanel* Editor::voxel_panel() { return voxelDock_ ? voxelDock_->panel.get() : nullptr; }

// ----------------------------------------------------------------------------------------------------------- the file --
bool Editor::open_voxel_document(const std::string& rel) {
    if (!engine_) return false;
    VoxelUi& u = voxel_;
    voxel_idle();
    u.openPath = normal_path(rel);
    u.path = u.openPath;
    u.noUndoNote.clear();
    u.status.clear();
    voxel_reload(true);
    showVoxel_ = true;
    focus_window("Voxel");
    wake_in(0.0, "voxel");
    if (!u.doc) {
        notify("Cannot open " + rel + " in the Voxel panel: " + u.error, 2);
        return false;
    }
    u.sel = VoxelSelection{};
    u.sel.sliceY = u.doc->size.y / 2;
    u.sel.clamp(*u.doc);
    return true;
}

// The bake runs in a child `factoria` on a worker thread (child_command_job.h), so the window keeps drawing: it can take seconds
// for a big document. It reads the file when it starts: an edit made while it runs may not be in the model (bake again).
void Editor::voxel_bake() {
    VoxelUi& u = voxel_;
    if (u.openPath.empty() || voxelBakeJob_.running()) return;
    voxelBakePath_ = u.openPath;
    voxelBakeProject_ = projectDir_;
    if (voxelBakeJob_.start(fs::path_from_utf8(projectDir_), "voxel.bake", voxel_bake_args(u.openPath),
                            kVoxelBakeTimeoutSeconds))
        u.status = "Baking...";
    else
        u.status = "Another bake is still running.";
}

// The result of the child factoria that baked a document: the Project panel lists the new files, the panel says what happened. A result
// of another project (opened meanwhile) is dropped.
void Editor::poll_voxel_bake() {
    std::optional<ChildCommandOutcome> done = voxelBakeJob_.take_result();
    if (!done) return;
    VoxelUi& u = voxel_;
    const bool mine = voxelBakeProject_ == projectDir_;
    const std::string doc = voxelBakePath_;
    if (!mine) return;
    if (shell_) shell_->ui().invalidate();
    if (done->cancelled) {
        u.status = "Bake cancelled: a file it had not finished may be left half written.";
        project_files_changed();
        return;
    }
    if (!done->ok) {
        u.status = "Bake failed: " + done->error + (done->hint.empty() ? std::string() : " " + done->hint);
        notify(u.status, 2);
        project_files_changed();  // a failed bake may have written some of its files
        return;
    }
    u.status = "Baked " + (done->value.contains("output") && done->value["output"].is_string()
                               ? done->value["output"].get<std::string>()
                               : doc);
    CommandResult r;
    r.ok = true;
    r.result = done->value;
    after_command("voxel.bake", voxel_bake_args(doc), r);
    project_files_changed();
}

void Editor::voxel_reload(bool force) {
    VoxelUi& u = voxel_;
    u.lastPollAt = time_;
    if (u.openPath.empty()) {
        u.doc.reset();
        return;
    }
    if (force) clear_voxel_doc_cache();  // a file written by a command a moment ago has the same size and a close time
    auto loaded = load_voxel_doc(u.openPath);
    if (!loaded.ok()) {
        const std::string why = loaded.error().to_string();
        if (!u.doc && u.error == why) return;  // still the same failure: nothing to draw again
        u.doc.reset();
        u.error = why;
        ++u.docVersion;
        return;
    }
    u.error.clear();
    if (u.doc == *loaded) return;             // the cache gave the same document
    if (u.doc && **loaded == *u.doc) return;  // nothing changed
    u.doc = *loaded;
    ++u.docVersion;
    u.sel.clamp(*u.doc);
}

// Runs one voxel.* command and, when it changed the file, pushes its undo entry.
bool Editor::voxel_run(const char* command, const Json& args) {
    VoxelUi& u = voxel_;
    if (!engine_) return false;
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify(std::string(command) + ": " + command_error_text(r.error), 2);
        u.lastResult = Json(nullptr);
        voxel_reload(true);
        return false;
    }
    after_command(command, args, r);
    u.lastResult = r.result;
    u.noUndoNote = voxel_no_undo_note(r.result);
    if (auto entry = voxel_undo_entry(r.result)) {
        undo_.push_back(*entry);
        redo_.clear();
        lastEditKey_.clear();
    } else if (!u.noUndoNote.empty()) {
        redo_.clear();  // the file changed in a way the redo steps do not know
        notify(u.noUndoNote, 1);
    }
    voxel_reload(true);
    project_files_changed();
    return true;
}

void Editor::voxel_apply_undo(const Json& entry, bool forward) {
    VoxelUi& u = voxel_;
    const Json args = voxel_undo_args(entry);
    const std::string command = voxel_undo_command(entry);
    if (args.is_null() || command.empty() || !engine_) {
        notify("That voxel edit is no longer usable.", 1);
        return;
    }
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") +
                   " the voxel edit: " + command_error_text(r.error),
               2);
        return;
    }
    after_command(command, args, r);
    if (auto back = voxel_undo_entry(r.result))
        (forward ? undo_ : redo_).push_back(*back);
    else
        notify(std::string("This step cannot be ") + (forward ? "undone" : "redone") + " again.", 1);
    const std::string doc = args.value("path", std::string());
    if (!doc.empty() && doc != u.openPath) {
        u.openPath = doc;
        u.path = doc;
    }
    voxel_idle();
    voxel_reload(true);
    project_files_changed();
    if (shell_) shell_->ui().invalidate();
}

}  // namespace fa::editor
