// Renaming and moving files in the editor: assets.move (tools/common) with what only the editor can check before it
// writes (the game is running, unsaved documents, another chat's lock) and what follows it afterwards (the open scene
// and documents, the panel, one undo step). The Files panel's own moves plan and write on a job.
#include <chrono>
#include <thread>

#include "background_job.h"
#include "editor_internal.h"
#include "fa/scene/components_world.h"
#include "fa/tooling/assets_move.h"
#include "graph_model.h"

namespace fa::editor {

namespace {

struct FilesMoveStep {
    std::shared_ptr<AssetMove> move;
    std::string error;
};

std::string error_text(const CommandError& e) {
    return e.hint.empty() ? std::string(e.what()) : std::string(e.what()) + " " + e.hint;
}

// Where `path` ends up: "" when it does not move.
std::string now_at(const AssetMove& move, const std::string& path) {
    return path.empty() ? std::string() : move.moved_to(fs::normalize(path));
}

}  // namespace

// The panel's move, from the plan to the last rename.
struct FilesMove {
    enum class Stage { Planning, Asking, Writing };
    Json args;
    std::string project;
    Stage stage = Stage::Planning;
    std::shared_ptr<AssetMove> move;  // planned
    BackgroundJob<FilesMoveStep> job;

    ~FilesMove() {
        // Closing the editor never cuts a write short: the files are all renamed, or all put back.
        while (stage == Stage::Writing && job.running()) std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
};

void Editor::check_asset_move(const AssetMove& move) {
    if (play_ != PlayState::Edit)
        throw CommandError("invalid_state", "The game is running: its files do not move under it.",
                           "Stop the game first (play.stop).");
    check_engine_for_move(*engine_);

    std::set<std::string> rewritten;
    for (const auto& [before, after] : move.rewrites()) rewritten.insert(before);
    const auto touches = [&](const std::string& path) {
        return !path.empty() && (rewritten.count(fs::normalize(path)) != 0 || !now_at(move, path).empty());
    };
    const auto unsaved = [](const std::string& what, const std::string& path) {
        throw CommandError("unsaved_changes",
                           "The " + what + " '" + path + "' has unsaved changes and the move writes it.",
                           "Save it (or discard the changes) first.");
    };
    // The open scene follows in memory whatever its mark; only its file must not be rewritten under unsaved changes.
    if (has_unsaved_scene() && !scenePath_.empty() && rewritten.count(fs::normalize(scenePath_)))
        unsaved("scene", scenePath_);
    if (has_unsaved_terrain()) {
        // Unwritten samples are lost when a Terrain reads another file.
        for (const Entity e : world().entities_with(TypeRegistry::global().of<Terrain3D>())) {
            const Terrain3D* t = world().get<Terrain3D>(e);
            if (!t) continue;
            bool hit = !now_at(move, t->heightmap).empty() || !now_at(move, t->holes).empty();
            if (t->splatMaps.is_array())
                for (const Json& map : t->splatMaps)
                    hit = hit || (map.is_string() && !now_at(move, map.get<std::string>()).empty());
            if (hit)
                throw CommandError("unsaved_changes",
                                   "A terrain that uses a moved file has edits that are not written yet.",
                                   "Save the scene first.");
        }
    }
    if (has_unsaved_dialogue() && touches(dialogue_.model.path())) unsaved("dialogue", dialogue_.model.path());
    if (has_unsaved_world_map() && touches(worldMap_.openPath)) unsaved("world map", worldMap_.openPath);
    if (graph_.model && graph_.model->dirty() && touches(graph_.model->path()))
        unsaved("graph material", graph_.model->path());
    const bool platformDirty = platformSettings_.loaded() && platformSettings_.dirty();
    const bool graphicsDirty =
        !projectDir_.empty() && graphicsDir_ == projectDir_ && !(graphicsWork_ == graphicsSaved_);
    if ((platformDirty || graphicsDirty) && rewritten.count("factoria.json"))
        unsaved("project settings file", "factoria.json");

    // A chat that moves files takes the folders of every file the move rewrites, not only the two of the command.
    if (!aiLockTakenBy_.empty()) {
        const std::vector<std::string> files = ai_lock_entries(
            "assets.move", Json::object(), std::vector<std::string>(rewritten.begin(), rewritten.end()));
        std::vector<std::string> taken;
        const std::optional<FolderLockHit> hit = aiLocks_.acquire(aiLockTakenBy_, files, &taken);
        aiLockTaken_.insert(aiLockTaken_.end(), taken.begin(), taken.end());
        if (hit) {
            const AiChat* holder = chat_.find(hit->holder);
            throw CommandError("folder_locked",
                               folder_lock_message(holder ? holder->title : std::string(), hit->folder, "assets.move"),
                               folder_lock_hint(hit->folder));
        }
    }
}

void Editor::follow_asset_move(const AssetMove& move) {
    const auto to = [&](const std::string& path) { return now_at(move, path); };
    apply_asset_move(*engine_, move);

    if (const std::string now = to(scenePath_); !now.empty()) {
        scenePath_ = now;
        world().set_scene_path(now);
    }
    if (const std::string now = to(pendingScene_); !now.empty()) pendingScene_ = now;
    std::map<std::string, VehicleEdits> vehicleEdits;
    for (auto& [scene, edits] : vehiclePanel_.edits) {
        const std::string now = to(scene);
        vehicleEdits.emplace(now.empty() ? scene : now, std::move(edits));
    }
    vehiclePanel_.edits = std::move(vehicleEdits);

    // The open documents go on under their new names; a rewritten one that stays is read again by its own panel.
    const auto reopen = [&](auto& model) {
        if (!model) return;
        if (const std::string now = to(model->path()); !now.empty()) model->open(now);
    };
    reopen(image_.model);
    reopen(vector_.model);
    reopen(music_.model);
    reopen(sound_.model);
    reopen(particle_.model);
    reopen(graph_.model);
    reopen(modeler_.model);
    if (anim3d_.model) {
        const std::string clip = to(anim3d_.model->path()), rig = to(anim3d_.model->rig_path());
        if (!clip.empty() || !rig.empty())
            anim3d_.model->open(clip.empty() ? anim3d_.model->path() : clip,
                                rig.empty() ? anim3d_.model->rig_path() : rig);
    }
    if (AnimGraphModel* graph = animGraph_ ? animGraph_->model() : nullptr)
        if (const std::string now = to(graph->graph()); !now.empty()) {
            const std::string entity = graph->entity();
            graph->open(now, entity);
        }
    if (const std::string now = to(timeline_.path); !now.empty()) {
        timeline_.path = now;
        timeline_.reload = true;
    }
    if (const std::string now = to(table_.path); !now.empty()) {
        table_.path = now;
        table_reload(true);
    }
    if (const std::string now = to(voxel_.openPath); !now.empty()) {
        voxel_.openPath = voxel_.path = now;
        voxel_reload(true);
    }
    if (const std::string now = to(level_.openPath); !now.empty()) {
        level_.openPath = level_.path = now;
        level_reload(true);
    }
    if (const std::string now = dialogue_.model.is_open() ? to(dialogue_.model.path()) : std::string(); !now.empty())
        dialogue_load(now);
    if (const std::string now = to(worldMap_.openPath); !now.empty()) worldmap_open(now);
    if (const std::string now = to(sheetPreviewPath_); !now.empty()) sheetPreviewPath_ = now;
    if (const std::string now = to(artCheck_.path); !now.empty()) artCheck_.path = now;

    files_panel_follow(move);
    project_files_changed();
}

void Editor::push_asset_move_undo(const Json& args, const Json& result) {
    if (!result.is_object() || !result.contains("undo")) return;
    // Files only: the step does not mark the scene. A scene that was rewritten is saved with the new paths already.
    Json back = result["undo"]["args"];
    if (undo_.push_command({{.cmd = "assets.move", .args = args}}, {{.cmd = "assets.move", .args = std::move(back)}},
                           false, CoalesceMode::Replace))
        redo_.clear();
    lastEditKey_.clear();
    lastEditKind_ = UndoEntry::Kind::Command;
}

Json Editor::run_editor_asset_move(const Json& args) {
    if (files_move_writing())
        throw CommandError("busy", "Another move is still writing files.", "Try again when it has finished.");
    sync_scene_path();  // a scene loaded since the last frame is the open one
    AssetMoveHooks hooks;
    hooks.check = [this](const AssetMove& move) { check_asset_move(move); };
    hooks.applied = [this](const AssetMove& move) { follow_asset_move(move); };
    Json out = run_asset_move(projectDir_, args, hooks);
    // An undo or a redo replays the command: it is a step already.
    if (!replayingHistory_) push_asset_move_undo(args, out);
    return out;
}

// ------------------------------------------------------------------------------------------------- the panel's moves

void Editor::start_files_move(Json args) {
    if (!engine_) return;
    if (filesMove_) {
        notify("A move is still running.", 1);
        return;
    }
    if (play_ != PlayState::Edit) {
        notify("Stop the game to move files.", 1);
        return;
    }
    filesMove_ = std::make_shared<FilesMove>();
    filesMove_->args = std::move(args);
    filesMove_->project = projectDir_;
    filesMove_->job.start("files", [dir = projectDir_, args = filesMove_->args](const std::atomic<bool>& cancel) {
        FilesMoveStep step;
        try {
            step.move = std::make_shared<AssetMove>(AssetMove::plan(dir, args, &cancel));
        } catch (const CommandError& e) {
            step.error = error_text(e);
        } catch (const std::exception& e) {
            step.error = e.what();
        }
        return step;
    });
}

// Checks again (the confirm may have waited) and writes on a job.
void Editor::write_files_move() {
    FilesMove& m = *filesMove_;
    try {
        sync_scene_path();
        check_asset_move(*m.move);
    } catch (const CommandError& e) {
        notify("Not moved: " + error_text(e), 2);
        filesMove_.reset();
        return;
    }
    m.stage = FilesMove::Stage::Writing;
    m.job.start("files", [move = m.move](const std::atomic<bool>&) {
        FilesMoveStep step{move, {}};
        try {
            move->commit();
        } catch (const CommandError& e) {
            step.error = error_text(e);
        } catch (const std::exception& e) {
            step.error = e.what();
        }
        return step;
    });
}

void Editor::poll_files_move() {
    if (!filesMove_) return;
    FilesMove& m = *filesMove_;
    const bool writing = m.stage == FilesMove::Stage::Writing;
    // Another project was opened: what was not written yet is dropped, a write ends on its own.
    if (m.project != projectDir_ && !(writing && m.job.running())) {
        filesMove_.reset();
        return;
    }
    if (!m.job.ready()) return;
    FilesMoveStep step = m.job.take();
    if (!step.error.empty()) {
        notify("Not moved: " + step.error, 2);
        filesMove_.reset();
        if (writing) project_files_changed();
        return;
    }
    if (!writing) {
        m.move = std::move(step.move);
        if (m.move->other_files_rewritten() > 1)
            m.stage = FilesMove::Stage::Asking;
        else
            write_files_move();
        return;
    }
    const std::shared_ptr<FilesMove> done = std::move(filesMove_);  // what follows may start another
    filesMove_.reset();
    follow_asset_move(*step.move);
    const Json result = step.move->result();
    push_asset_move_undo(done->args, result);
    const std::size_t moved = result["moved"].size(), left = result.value("notRewrittenTotal", std::size_t(0));
    for (const Json& mention : result["notRewritten"])
        FA_WARN("assets", "assets.move did not rewrite {}:{}: {}", mention.value("file", ""), mention.value("line", 0),
                mention.value("why", ""));
    std::string text = "Moved " + (moved == 1 ? result["moved"][0].value("to", "") : std::to_string(moved) + " items");
    if (left)
        text += ". " + std::to_string(left) + (left == 1 ? " mention was" : " mentions were") +
                " not rewritten: see the Console";
    notify(text, left ? 1 : 0);
}

bool Editor::files_move_running() const { return filesMove_ && filesMove_->stage != FilesMove::Stage::Asking; }

bool Editor::files_move_writing() const { return filesMove_ && filesMove_->stage == FilesMove::Stage::Writing; }

std::size_t Editor::files_move_question() const {
    return filesMove_ && filesMove_->stage == FilesMove::Stage::Asking ? filesMove_->move->other_files_rewritten() : 0;
}

void Editor::answer_files_move(bool move) {
    if (!filesMove_ || filesMove_->stage != FilesMove::Stage::Asking) return;
    if (move)
        write_files_move();
    else
        filesMove_.reset();
}

}  // namespace fa::editor
