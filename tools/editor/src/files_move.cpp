// Renaming and moving files in the editor: assets.move (tools/common) with what only the editor can check before it
// writes (the game is running, unsaved documents, another chat's lock) and what follows it afterwards (the open scene
// and documents, the panel, one undo step). Every move that does not come from a script plans and writes on a job: the
// Files panel's, the AI's and MCP's, the Console's, and Undo and Redo. Only the open scene follows on the main thread,
// a slice each frame.
#include <chrono>
#include <thread>
#include <utility>

#include "background_job.h"
#include "anim_graph_panel.h"
#include "editor_internal.h"
#include "image_panel.h"
#include "fa/scene/components_world.h"
#include "fa/tooling/assets_move.h"
#include "graph_model.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr double kFollowMs = 1.5;  // of each frame, for the open scene

struct FilesMoveStep {
    std::shared_ptr<AssetMove> move;
    Json error;  // null: it went well
};

Json error_of(const CommandError& e) {
    Json out = {{"code", e.code}, {"message", e.what()}, {"hint", e.hint}};
    if (!e.data.is_null()) out["data"] = e.data;
    return out;
}

Json error_of(const char* code, const std::string& message, const std::string& hint) {
    return {{"code", code}, {"message", message}, {"hint", hint}};
}

CommandResult refusal(Json error) {
    CommandResult out;
    out.error = std::move(error);
    return out;
}

CommandResult answered(Json result) {
    CommandResult out;
    out.ok = true;
    out.result = std::move(result);
    return out;
}

// Where `path` ends up: "" when it does not move.
std::string now_at(const AssetMove& move, const std::string& path) {
    return path.empty() ? std::string() : move.moved_to(fs::normalize(path));
}

}  // namespace

// One move, from the plan to the last component that follows it.
struct FilesMove {
    enum class Stage { Planning, Asking, Writing, Following };
    Json args;
    Stage stage = Stage::Planning;
    std::shared_ptr<AssetMove> move;                   // planned
    std::unique_ptr<AssetMoveFollow> follow;           // of the open scene
    std::function<void(const CommandResult&)> answer;  // none: the panel's own, which asks first and says how it went
    Editor::AiLockRecord locks;                        // what a chat holds for it
    std::shared_ptr<std::atomic<bool>> abandoned;      // turns true when the caller gives it up (a chat's Stop)
    bool record = true;                                // a new undo step (false: it is an undo or a redo)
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
    if (projectWindows_)
        for (const ProjectWindows::DirtyTab& tab : projectWindows_->dirty_tabs())
            if (touches(tab.file)) unsaved("file", tab.file);
    if (has_unsaved_world_map() && touches(worldMap_.openPath)) unsaved("world map", worldMap_.openPath);
    if (graph_ && graph_->dirty() && touches(graph_->path())) unsaved("graph material", graph_->path());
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

// What the editor itself holds by path, once the files are written.
void Editor::follow_moved_documents(const AssetMove& move) {
    const auto to = [&](const std::string& path) { return now_at(move, path); };
    if (projectWindows_) projectWindows_->follow_moved(to);  // the tabs of a project's file editors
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
    reopen(image_);
    reopen(vector_);
    reopen(music_.model);
    reopen(sound_.model);
    reopen(particle_.model);
    reopen(graph_);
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
    if (const std::string now = to(timeline_.model.path); !now.empty()) {
        timeline_.model.path = now;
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
    if (ImagePanel* panel = image_panel())
        if (const std::string now = to(panel->art().path); !now.empty()) panel->art().path = now;

    // Settings read from factoria.json would write the old paths back at their next save (they had nothing unsaved).
    for (const auto& [before, after] : move.rewrites()) {
        if (before != "factoria.json") continue;
        if (!projectDir_.empty() && graphicsDir_ == projectDir_) graphics_settings_reload();
        if (platformSettings_.loaded() && platformSettings_.project_dir() == projectDir_)
            platformSettings_.reload_project();
    }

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
    hooks.applied = [this](const AssetMove& move) {
        apply_asset_move(*engine_, move);
        follow_moved_documents(move);
    };
    Json out = run_asset_move(projectDir_, args, hooks);
    push_asset_move_undo(args, out);
    return out;
}

// ------------------------------------------------------------------------------------------------------- on a job

void Editor::begin_files_move(Json args) {
    if (filesMove_) throw CommandError("busy", "Another move is still running.", "Try again when it has finished.");
    if (play_ != PlayState::Edit)
        throw CommandError("invalid_state", "The game is running: its files do not move under it.",
                           "Stop the game first (play.stop).");
    filesMove_ = std::make_shared<FilesMove>();
    filesMove_->args = std::move(args);
    filesMove_->job.start("files", [dir = projectDir_, args = filesMove_->args](const std::atomic<bool>& cancel) {
        FilesMoveStep step;
        try {
            step.move = std::make_shared<AssetMove>(AssetMove::plan(dir, args, &cancel));
        } catch (const CommandError& e) {
            step.error = error_of(e);
        } catch (const std::exception& e) {
            step.error = error_of("failed", e.what(), "");
        }
        return step;
    });
}

void Editor::start_files_move(Json args) {
    if (!engine_) return;
    try {
        begin_files_move(std::move(args));
    } catch (const CommandError& e) {
        notify(toolui::Text("editor.files_move.say.notMoved"_k, Json{{"e", command_error_text(error_of(e))}}), 1);
    }
}

void Editor::defer_asset_move(const Json& args, std::function<void(const CommandResult&)> answer, AiLockRecord locks,
                              std::shared_ptr<std::atomic<bool>> abandoned, bool record) {
    // The call goes through the registry, so what the caller may do and the project's command hooks are asked first; the
    // handler then only starts the job (install_command_overrides).
    deferMove_ = true;
    CommandResult r = engine_->commands().call("assets.move", args);
    const bool started = !std::exchange(deferMove_, false);
    if (!r.ok || !started) {
        ai_give_back_locks(locks, r);
        answer(r);
        return;
    }
    filesMove_->answer = std::move(answer);
    filesMove_->locks = std::move(locks);
    filesMove_->abandoned = std::move(abandoned);
    filesMove_->record = record;
}

// The plan is ready: checks what only the editor can (a confirm may have waited since), then writes on a job.
void Editor::write_files_move() {
    FilesMove& m = *filesMove_;
    sync_scene_path();
    if (!m.locks.chat.empty() && !ai_run_of(m.locks.chat)) m.locks = {};  // its run ended: nothing to hold for it
    aiLockTakenBy_ = m.locks.chat;
    aiLockTaken_ = std::move(m.locks.folders);
    Json error;
    try {
        check_asset_move(*m.move);
    } catch (const CommandError& e) {
        error = error_of(e);
    }
    m.locks = ai_take_lock_record();
    if (!error.is_null()) return end_files_move(refusal(std::move(error)));
    if (m.move->dry_run()) return end_files_move(answered(m.move->result()));
    m.stage = FilesMove::Stage::Writing;
    m.job.start("files", [move = m.move](const std::atomic<bool>&) {
        FilesMoveStep step{move, {}};
        try {
            move->commit();
        } catch (const CommandError& e) {
            step.error = error_of(e);
        } catch (const std::exception& e) {
            step.error = error_of("failed", e.what(), "");
        }
        return step;
    });
}

void Editor::poll_files_move() {
    if (!filesMove_) return;
    FilesMove& m = *filesMove_;
    if (m.stage == FilesMove::Stage::Following) {
        if (!m.follow->step(kFollowMs)) return wake_in(0.0, "files");  // no job wakes the loop for the rest
        const Json result = m.move->result();
        if (m.record) push_asset_move_undo(m.args, result);
        end_files_move(answered(result));
        return;
    }
    const bool writing = m.stage == FilesMove::Stage::Writing;
    if (!writing && m.abandoned && m.abandoned->load()) {  // nothing is written for a caller that gave up
        m.job.cancel();                                    // it ends by itself: this frame does not wait for it
        return end_files_move(refusal(error_of("cancelled", "The move was stopped before it wrote anything.", "")));
    }
    if (!m.job.ready()) return;
    FilesMoveStep step = m.job.take();
    if (!step.error.is_null()) {
        if (writing) project_files_changed();
        return end_files_move(refusal(std::move(step.error)));
    }
    if (!writing) {
        m.move = std::move(step.move);
        if (!m.answer && m.move->other_files_rewritten() > 1)
            m.stage = FilesMove::Stage::Asking;
        else
            write_files_move();
        return;
    }
    // Written. The editor's own paths follow at once, so no frame sees a half-moved editor; the scene's components over
    // as many frames as it takes, during which nothing else edits or saves.
    m.stage = FilesMove::Stage::Following;
    m.follow = std::make_unique<AssetMoveFollow>(*engine_, *m.move);
    follow_moved_documents(*m.move);
    wake_in(0.0, "files");
}

void Editor::end_files_move(const CommandResult& r) {
    const std::shared_ptr<FilesMove> done = std::move(filesMove_);
    filesMove_.reset();  // the answer may start another
    ai_give_back_locks(done->locks, r);
    if (done->answer) return done->answer(r);

    if (!r.ok) {
        notify(toolui::Text("editor.files_move.say.notMoved2"_k, Json{{"error", command_error_text(r.error)}}), 2);
        return;
    }
    const Json& result = r.result;
    const std::size_t moved = result["moved"].size(), left = result.value("notRewrittenTotal", std::size_t(0));
    for (const Json& mention : result["notRewritten"])
        FA_WARN("assets", "assets.move did not rewrite {}:{}: {}", mention.value("file", ""), mention.value("line", 0),
                mention.value("why", ""));
    if (result.contains("note")) FA_WARN("assets", "assets.move: {}", result.value("note", ""));
    const Json movedOne = Json{{"to", moved == 1 ? result["moved"][0].value("to", "") : std::string()}};
    const toolui::Text what = moved == 1 ? toolui::Text("editor.files_move.say.movedTo"_k, movedOne)
                                         : toolui::Text("editor.files_move.say.movedItems"_k, Json{{"count", moved}});
    toolui::Text text = what;
    if (left)
        text = toolui::Text("editor.files_move.say.notRewritten"_k, Json{{"done", what}, {"count", left}});
    else if (result.contains("note"))
        text = toolui::Text("editor.files_move.say.notEveryMention"_k, Json{{"done", what}});
    notify(text, left || result.contains("note") ? 1 : 0);
}

// The project is closing: a write under way ends first; nothing that had not started is written.
void Editor::drop_files_move() {
    waitingGroup_ = 0;  // the project is closing: nothing more of a step is applied
    if (!filesMove_) return;
    FilesMove& m = *filesMove_;
    CommandResult r =
        refusal(error_of("project_closed", "The editor closed the project before the move started to write.",
                         "Open the project again and repeat the call."));
    if (m.stage == FilesMove::Stage::Writing) {
        while (m.job.running()) std::this_thread::sleep_for(std::chrono::milliseconds(2));
        FilesMoveStep step = m.job.take();
        r = step.error.is_null() ? answered(m.move->result()) : refusal(std::move(step.error));
    } else if (m.stage == FilesMove::Stage::Following) {
        r = answered(m.move->result());  // written; the scene that was following is being closed
    }
    end_files_move(r);
}

bool Editor::files_move_running() const { return filesMove_ && filesMove_->stage != FilesMove::Stage::Asking; }

bool Editor::files_move_writing() const {
    if (!filesMove_) return false;
    // An undo or a redo has its step out of both stacks from its plan on: an edit in between would go under it.
    return !filesMove_->record || filesMove_->stage == FilesMove::Stage::Writing ||
           filesMove_->stage == FilesMove::Stage::Following;
}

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

// Undo (forward false) or redo of a move. A step that is refused for a passing reason (a file in use, an unsaved
// document, a locked folder) stays to be tried again; one whose files are gone is dropped, or it would block the rest.
void Editor::step_asset_move(UndoEntry entry, bool forward) {
    const UndoCommand c = (forward ? entry.forward : entry.inverse).front();
    auto held = std::make_shared<UndoEntry>(std::move(entry));
    defer_asset_move(
        c.args,
        [this, c, held, forward](const CommandResult& r) {
            after_command(c.cmd, c.args, r);
            project_files_changed();
            const std::uint64_t waiting = std::exchange(waitingGroup_, 0);
            if (r.ok) {
                const std::uint64_t group = held->group;
                (forward ? undo_ : redo_).push_back(std::move(*held));
                if (group && waiting == group) step_rest_of_group(group, forward);
                return;
            }
            const std::string code = r.error.value("code", "");
            if (code != "not_found") (forward ? redo_ : undo_).push_back(std::move(*held));
            notify(toolui::Text("editor.files_move.say.couldNotTheMove"_k,
                                Json{{"forward", std::string(forward ? "redo" : "undo")},
                                     {"error", command_error_text(r.error)}}),
                   2);
        },
        {}, nullptr, false);
}

}  // namespace fa::editor
