// What a run of the assistant changed, by entry, in the editor: the model made when the run ends (ai_changes.h, on the
// store's thread), what the panel reads of it, and the person's Keep and Undo. Undo of the open scene goes through the
// scene commands as ONE undo step; a file goes back from the run's checkpoint as Revert does (ai_revert.cpp).

#include <algorithm>
#include <filesystem>
#include <map>
#include <set>
#include <span>
#include <utility>

#include "ai_change_store.h"
#include "ai_panel_view.h"
#include "editor_internal.h"
#include "fa/core/hash.h"
#include "fa/tooling/checkpoint.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

// The model and marks of each run, and the question an Undo is waiting on.
struct AiChangesState {
    ChangeStore store;
    struct Question {
        std::string chat, checkpoint;  // an empty checkpoint: no question
        std::vector<std::size_t> entries;
        bool redo = false;
        std::string text;
    } ask;
    u64 seenEdits = 0;  // the scene edits the panel was last built for
};

namespace {

constexpr std::size_t kAskedNames = 8;  // names a question lists before "and N more"

// The SHA-256 of a file's bytes; "" when there is no file.
std::string file_hash(const stdfs::path& path) {
    fs::ReadStream in(fs::os_path(path), std::ios::binary);
    if (!in) return {};
    Sha256 sha;
    std::string chunk(1u << 16, '\0');
    while (in) {
        in.read(chunk.data(), static_cast<std::streamsize>(chunk.size()));
        const std::size_t n = static_cast<std::size_t>(in.gcount());
        if (!n) break;
        sha.update(chunk.data(), n);
    }
    return sha.finish_hex();
}

// A project-relative path as checkpoints and runs write it.
std::string native_rel(const std::string& utf8) { return fs::path_from_utf8(utf8).generic_string(); }

}  // namespace

AiChangesState& Editor::ai_changes_state() {
    if (!aiChanges_) aiChanges_ = std::make_shared<AiChangesState>();
    const stdfs::path dir =
        projectDir_.empty() ? stdfs::path() : stdfs::path(projectDir_) / ".factoria" / "ai" / "changes";
    aiChanges_->store.open(dir);
    return *aiChanges_;
}

// Before the run's lists are cut: every file it changed, and the scene of before and after (the same one when the run
// left it alone; neither when the one of before cannot be compared).
void Editor::ai_build_changes(const std::string& checkpoint, std::shared_ptr<const Json> before,
                              std::shared_ptr<const Json> after, const CheckpointDiff& diff) {
    const std::string scene = fs::path_to_utf8(stdfs::path(project_relative(scenePath_, projectDir_)));
    ai_changes_state().store.build(checkpoint, [project = projectDir_, checkpoint, scene, before = std::move(before),
                                                after = std::move(after), modified = diff.modified, added = diff.added,
                                                deleted = diff.deleted](const std::atomic<bool>&) {
        ChangeSource source;
        source.checkpoint = checkpoint;
        source.scenePath = scene;
        source.before = before;
        source.after = after;
        std::vector<std::string> all = modified;
        all.insert(all.end(), added.begin(), added.end());
        all.insert(all.end(), deleted.begin(), deleted.end());
        const auto objects = checkpoint_objects(project, checkpoint, all);
        source.noCheckpoint = !objects.ok();
        source.files.reserve(all.size());
        for (std::size_t i = 0; i < all.size(); ++i) {
            ChangeFile file;
            file.path = fs::path_to_utf8(stdfs::path(all[i]));
            file.state = i < modified.size()                  ? ChangeFileState::Modified
                         : i < modified.size() + added.size() ? ChangeFileState::Added
                                                              : ChangeFileState::Deleted;
            if (objects.ok() && file.state != ChangeFileState::Added) file.before = objects.value()[i];
            if (file.state != ChangeFileState::Deleted) file.after = stdfs::path(project) / stdfs::path(all[i]);
            source.files.push_back(std::move(file));
        }
        return source;
    });
}

void Editor::ai_changes_host(AiPanelHost& host) {
    host.changes = [this](const ChatItem& run) {
        AiChanges out;
        if (run.checkpointId.empty()) return out;
        AiChangesState& s = ai_changes_state();
        const ChangeView view = s.store.get(run.checkpointId);
        out.model = view.model;
        out.marks = view.marks;
        if (s.ask.checkpoint == run.checkpointId) out.question = s.ask.text;
        return out;
    };
    // The value of a shown entry is no longer the one the run left (or, once undone, the one Undo left).
    host.staleChange = [this](const AiBlock& block) {
        if (!engine_ || play_ != PlayState::Edit || !block.changes || block.row >= block.changes->changes.size())
            return false;
        const std::size_t entry = block.row;
        if (block.changes->changes[entry].kind == ChangeKind::File) return false;  // reading the file waits for Undo
        if (block.changes->scenePath != fs::path_to_utf8(stdfs::path(project_relative(scenePath_, projectDir_))))
            return false;
        const bool undone = block.marks && block.marks->of(entry) == ChangeMark::Undone;
        return !plan_change(*block.changes, std::span(&entry, 1), undone, world()).changed.empty();
    };
    host.change = [this](std::size_t item, std::size_t first, std::size_t count, const std::string& act) {
        ai_change_act(item, first, count, act);
    };
}

std::size_t Editor::ai_changes_signature() {
    if (!aiChanges_) return 0;
    AiChangesState& s = *aiChanges_;
    // The rows say which values changed since the run: built again once an edit rests, not at every step of a drag.
    if (s.seenEdits != sceneEdits_) {
        if (time_ - lastEditTime_ > 0.25)
            s.seenEdits = sceneEdits_;
        else
            wake_in(0.3, "ai changes");
    }
    std::size_t at = static_cast<std::size_t>(s.store.revision());
    at = at * 1099511628211u + static_cast<std::size_t>(s.seenEdits);
    return at * 1099511628211u + std::hash<std::string>()(s.ask.checkpoint + s.ask.text);
}

bool Editor::ai_changes_busy() const { return aiChanges_ && aiChanges_->store.busy(); }

void Editor::ai_change_act(std::size_t item, std::size_t first, std::size_t count, const std::string& act) {
    const AiChat& chat = chat_.current();
    if (!engine_ || item >= chat.items.size() || chat.items[item].kind != ChatItem::Kind::Run) return;
    const std::string checkpoint = chat.items[item].checkpointId;
    AiChangesState& s = ai_changes_state();
    if (act == "cancel") {
        s.ask = {};
        return;
    }
    if (act == "overwrite" || act == "skip") {
        if (s.ask.chat != chat.id || s.ask.checkpoint != checkpoint) return;
        AiChangesState::Question question = std::exchange(s.ask, {});
        ai_change_apply(chat.id, item, std::move(question.entries), question.redo,
                        act == "overwrite" ? AiChangeAnswer::Overwrite : AiChangeAnswer::Skip);
        return;
    }
    const ChangeView view = s.store.get(checkpoint);
    if (!view.model || first >= view.model->changes.size()) return;
    const std::size_t end = first + std::min(count, view.model->changes.size() - first);
    if (act == "open") {
        const std::size_t group = view.model->changes[first].group;
        if (group >= view.model->groups.size()) return;
        const ChangeGroup& g = view.model->groups[group];
        // A file opens as a link to it does (the panel does that itself).
        if (const Entity e = world().find_by_id(g.entity); !g.isFile && !e.is_null()) {
            select_id(g.entity);
            hierRevealId_ = g.entity;
        }
        return;
    }
    if (act == "keep") {
        ChangeMarks marks = *view.marks;
        for (std::size_t i = first; i < end; ++i)
            if (marks.of(i) == ChangeMark::None) marks.set(i, ChangeMark::Kept);
        s.store.set_marks(checkpoint, std::move(marks));
        return;
    }
    if (act == "undo" || act == "redo") {
        std::vector<std::size_t> entries;
        for (std::size_t i = first; i < end; ++i) entries.push_back(i);
        ai_change_apply(chat.id, item, std::move(entries), act == "redo", AiChangeAnswer::Ask);
    }
}

void Editor::ai_change_apply(const std::string& chatId, std::size_t item, std::vector<std::size_t> entries, bool redo,
                             AiChangeAnswer answer) {
    AiChat* chat = chat_.find(chatId);
    if (!engine_ || !chat || item >= chat->items.size()) return;
    const ChatItem& run = chat->items[item];
    if (ai_chat_busy(chatId)) return notify("Wait for this chat's run to end before changing what it did.", 1);
    if (play_ != PlayState::Edit) return notify("Stop the game before undoing a change.", 1);
    if (!run.revertedBy.empty()) return;
    AiChangesState& s = ai_changes_state();
    const ChangeView view = s.store.get(run.checkpointId);
    if (!view.model) return;
    const ChangeModel& model = *view.model;
    ChangeMarks marks = *view.marks;
    std::erase_if(entries, [&](std::size_t i) {
        return i >= model.changes.size() || (marks.of(i) == ChangeMark::Undone) != redo;
    });
    if (entries.empty()) return;
    s.ask = {};

    const std::string sceneRel = project_relative(scenePath_, projectDir_);
    std::vector<std::size_t> scene, files;
    for (const std::size_t i : entries) (model.changes[i].kind == ChangeKind::File ? files : scene).push_back(i);
    if (!scene.empty() && model.scenePath != fs::path_to_utf8(stdfs::path(sceneRel))) {
        notify("Open " + model.scenePath + " to change what the run did in it.", 1);
        scene.clear();
    }
    ChangePlan plan = plan_change(model, scene, redo, world());
    std::set<std::size_t> changed(plan.changed.begin(), plan.changed.end());
    std::vector<std::string> refused;

    // Files: what a chat at work holds, or what the editor has not saved, is not written; what changed since the run, or
    // another chat changed too, is asked about.
    std::map<std::size_t, std::string> fileRel, fileWho;
    const std::vector<RunRecord> others = ai_other_runs(chatId, run.startedAt);
    for (const std::size_t i : files) {
        const Change& c = model.changes[i];
        if (c.group >= model.groups.size()) continue;
        const std::string rel = native_rel(model.groups[c.group].path);
        const std::string holder = aiLocks_.holder(lock_folder_of(rel));
        if (!holder.empty()) {
            const AiChat* held = chat_.find(holder);
            refused.push_back(rel + ": chat '" + (held ? held->title : holder) + "' is working in its folder");
            continue;
        }
        if (ai_has_unsaved_file(rel)) {
            refused.push_back(rel + ": it has unsaved changes in the editor, save or discard them first");
            continue;
        }
        const std::string now = file_hash(stdfs::path(projectDir_) / stdfs::path(rel));
        std::string expected;
        if (!redo) {
            expected = c.hashAfter;
        } else if (c.file != ChangeFileState::Added) {
            const auto objects = checkpoint_objects(projectDir_, run.checkpointId, {rel});
            if (!objects.ok() || objects.value().empty()) {
                refused.push_back(rel + ": the run's checkpoint is gone");
                continue;
            }
            expected = file_hash(objects.value().front());
        }
        fileRel[i] = rel;
        if (now != expected) changed.insert(i);
        for (const SharedFile& shared : plan_revert({rel}, "", false, others).shared) {
            std::string who;
            for (const std::string& name : shared.chats) who += (who.empty() ? "" : ", ") + name;
            fileWho[i] = who;
            changed.insert(i);
        }
    }

    if (answer == AiChangeAnswer::Ask && !changed.empty()) {
        std::string text;
        std::size_t listed = 0;
        for (const std::size_t i : changed) {
            if (listed == kAskedNames) {
                text += "\n+ " + std::to_string(changed.size() - listed);
                break;
            }
            text += (listed++ ? "\n" : "") + change_name(model, i);
            if (const auto who = fileWho.find(i); who != fileWho.end()) text += " (" + who->second + ")";
        }
        s.ask = {chatId, run.checkpointId, std::move(entries), redo, std::move(text)};
        return;
    }
    if (answer == AiChangeAnswer::Skip && !changed.empty()) {
        std::erase_if(scene, [&](std::size_t i) { return changed.contains(i); });
        std::erase_if(fileRel, [&](const auto& f) { return changed.contains(f.first); });
        plan = plan_change(model, scene, redo, world());
    }

    std::vector<std::size_t> done;
    // The scene: one undo step for everything.
    if (!plan.steps.empty()) {
        const Json before = snapshot_state();
        std::string failed;
        for (const ChangeStep& step : plan.steps) {
            const CommandResult r = engine_->commands().call(step.command, step.args);
            if (!r.ok) {
                failed = step.command + ": " + command_error_text(r.error);
                break;
            }
        }
        if (failed.empty()) {
            undo_.push_back(UndoEntry::snapshot(before));
            redo_.clear();
            lastEditKey_.clear();
            lastEditKind_ = UndoEntry::Kind::Snapshot;
            note_scene_edit();
            note_cells_edit();
            done = plan.scene;
        } else {
            restore_scene(before);  // nothing is left half done
            notify("The scene was left as it was. " + failed, 2);
        }
    } else {
        done = plan.scene;  // already as asked
    }

    // Files, grouped by the checkpoint each comes from: Undo takes the run's, "put back" the safety one Undo made.
    std::map<std::string, std::vector<std::size_t>> sources;
    for (const auto& [i, rel] : fileRel) {
        std::string source = run.checkpointId;
        if (redo) {
            const auto safety = marks.safety.find(i);
            source = safety == marks.safety.end() ? std::string() : safety->second;
        }
        if (source.empty())
            refused.push_back(rel + ": what the run had left is not kept any more");
        else
            sources[source].push_back(i);
    }
    bool wrote = false, wroteScene = false;
    for (const auto& [source, group] : sources) {
        std::vector<std::string> only;
        for (const std::size_t i : group) only.push_back(fileRel[i]);
        // As in Revert: the person asked, so the AI tools' configuration files go back too.
        const auto restored = checkpoint_restore(projectDir_, source, only, /*includeAiConfig=*/true);
        if (!restored.ok()) {
            refused.push_back(restored.error().to_string());
            continue;
        }
        wrote = true;
        wroteScene = wroteScene || std::ranges::find(only, sceneRel) != only.end();
        for (const std::size_t i : group) {
            if (!redo) marks.safety[i] = restored.value().safetyId;
            done.push_back(i);
        }
    }
    if (wrote) {
        engine_->scripts().refresh_modules(true);
        project_files_changed();
        if (wroteScene) reload_scene_from_disk(true);
    }
    for (const std::size_t i : done) {
        marks.set(i, redo ? ChangeMark::None : ChangeMark::Undone);
        if (redo) marks.safety.erase(i);
    }
    s.store.set_marks(run.checkpointId, std::move(marks));
    for (const std::size_t i : plan.impossible) refused.push_back(change_name(model, i) + ": it is not there any more");
    if (!refused.empty()) {
        std::string text = "Not changed: " + refused.front();
        if (refused.size() > 1) text += " (and " + std::to_string(refused.size() - 1) + " more)";
        notify(text, 1);
    }
}

bool Editor::ai_has_unsaved_file(const std::string& rel) {
    const auto same = [&](const std::string& path) {
        return !path.empty() && project_relative(path, projectDir_) == rel;
    };
    if (has_unsaved_scene() && same(scenePath_)) return true;
    if (has_unsaved_dialogue() && same(dialogue_.model.path())) return true;
    if (has_unsaved_world_map() && same(worldMap_.openPath)) return true;
    return graph_.model && graph_.model->dirty() && same(graph_.model->path());
}

}  // namespace fa::editor
