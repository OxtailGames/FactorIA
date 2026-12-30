// What a run of the assistant changed, by entry, in the editor: the model made when the run ends (ai_changes.h, on the
// store's thread), what the panel reads of it, and the person's Keep and Undo. Undo of the open scene goes through the
// scene commands as ONE undo step; a file goes back from the run's checkpoint as Revert does (ai_revert.cpp), but read,
// hashed and copied on a thread of its own: the editor's thread only renames the copies into place.

#include <algorithm>
#include <filesystem>
#include <map>
#include <set>
#include <span>
#include <utility>

#include "ai_change_store.h"
#include "ai_panel_view.h"
#include "background_job.h"
#include "editor_internal.h"
#include "fa/scene/terrain.h"
#include "graph_model.h"
#include "fa/core/hash.h"
#include "fa/tooling/checkpoint.h"

namespace fa::editor {

using toolui::operator""_k;

namespace stdfs = std::filesystem;

// What the job that prepares the files of an Undo found.
struct AiUndoRead {
    std::set<std::size_t> changed;  // entries whose file is not the one expected
    // What to put in place, and the entries each part covers.
    std::vector<std::pair<std::vector<std::size_t>, std::shared_ptr<CheckpointStaged>>> staged;
    std::vector<std::string> refused;
    bool prepared = false;  // false: it only looked, something has to be asked first
    std::string moved;      // a file written while the copies were made: nothing is done
};

// An Undo or a Put back of files between the press and the files being in place.
struct AiUndoPending {
    std::string project, chat, checkpoint;
    std::size_t item = 0;
    std::vector<std::size_t> entries;
    std::map<std::size_t, std::string> files;  // entry -> project-relative path
    bool redo = false;
    int answer = 0;               // Editor::AiChangeAnswer
    std::set<std::size_t> asked;  // the entries the question named or counted
    BackgroundJob<std::shared_ptr<AiUndoRead>> job;
};

// The model and marks of each run, the question an Undo is waiting on and the Undo being prepared.
struct AiChangesState {
    ChangeStore store;
    AiUndoPending pending;
    struct Question {
        std::string chat, checkpoint;  // an empty checkpoint: no question
        std::vector<std::size_t> entries;
        std::set<std::size_t> changed;  // what the answer covers: anything else that changes is asked about again
        bool redo = false;
        std::string text;
    } ask;
    u64 seenEdits = 0;  // the scene edits the panel was last built for
};

namespace {

constexpr std::size_t kAskedNames = 8;  // names a question lists before "and N more"

// The SHA-256 of a file's bytes; "" when there is no file.
std::string file_hash(const stdfs::path& path) {
    std::error_code ec;
    if (!stdfs::is_regular_file(path, ec)) return {};  // gone, or a folder is there now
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
    ai_changes_state().store.build(checkpoint,
                                   [project = projectDir_, checkpoint, scene, before = std::move(before),
                                    after = std::move(after), modified = diff.modified, added = diff.added,
                                    deleted = diff.deleted, hashes = diff.hashes](const std::atomic<bool>&) {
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
                                           if (objects.ok() && file.state != ChangeFileState::Added)
                                               file.before = objects.value()[i];
                                           if (file.state != ChangeFileState::Deleted)
                                               file.after = stdfs::path(project) / stdfs::path(all[i]);
                                           if (const auto hash = hashes.find(all[i]); hash != hashes.end())
                                               file.hash = hash->second;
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
    host.compare = [this](std::size_t item) {
        const AiChat& chat = chat_.current();
        return item < chat.items.size() ? ai_compare_button(chat.items[item]) : AiCompareButton{};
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

bool Editor::ai_changes_busy() const {
    return aiChanges_ && (aiChanges_->store.busy() || aiChanges_->pending.job.valid());
}

void Editor::ai_change_act(std::size_t item, std::size_t first, std::size_t count, const std::string& act) {
    const AiChat& chat = chat_.current();
    if (!engine_ || item >= chat.items.size() || chat.items[item].kind != ChatItem::Kind::Run) return;
    const std::string checkpoint = chat.items[item].checkpointId;
    AiChangesState& s = ai_changes_state();
    if (act == "compare") return ai_compare_toggle(item);
    if (act == "cancel") {
        s.ask = {};
        return;
    }
    if (act == "overwrite" || act == "skip") {
        if (s.ask.chat != chat.id || s.ask.checkpoint != checkpoint) return;
        AiChangesState::Question question = std::exchange(s.ask, {});
        ai_change_apply(chat.id, item, std::move(question.entries), question.redo,
                        act == "overwrite" ? AiChangeAnswer::Overwrite : AiChangeAnswer::Skip, question.changed);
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

namespace {

// One file of an Undo: what it must be now for nothing to be asked, and where it goes back from.
struct FileWanted {
    std::size_t entry = 0;
    std::string rel;
    std::string expected;  // its hash ("": no file); of a Put back it is read from the run's checkpoint
    std::string source;    // the checkpoint it goes back from
    bool fromRun = false;  // expected is what the run's checkpoint held
    bool shared = false;   // another chat changed it too
};

// True when `changed` holds an entry the person was not asked about.
bool news(const std::set<std::size_t>& changed, const std::set<std::size_t>& asked) {
    return !std::ranges::includes(asked, changed);
}

// On the job's thread: hashes what is there, then copies what will be written. Changes no file of the project.
std::shared_ptr<AiUndoRead> read_undo(const std::string& project, const std::string& run, std::vector<FileWanted> files,
                                      const std::set<std::size_t>& asked, bool skip, bool askAnyway,
                                      const std::atomic<bool>& cancel) {
    auto out = std::make_shared<AiUndoRead>();
    std::vector<std::string> then;
    for (const FileWanted& f : files)
        if (f.fromRun) then.push_back(f.rel);
    if (!then.empty()) {
        const auto objects = checkpoint_objects(project, run, then);
        std::size_t at = 0;
        std::erase_if(files, [&](FileWanted& f) {
            if (!f.fromRun) return false;
            const std::size_t i = at++;
            if (!objects.ok() || objects.value()[i].empty()) {
                out->refused.push_back(f.rel + ": the run's checkpoint is gone");
                return true;
            }
            f.expected = fs::path_to_utf8(objects.value()[i].filename());  // an object is named by its hash
            return false;
        });
    }
    std::map<std::string, std::string> seen;  // path -> its hash now
    for (const FileWanted& f : files) {
        if (cancel) return out;
        const std::string now = seen[f.rel] = file_hash(stdfs::path(project) / stdfs::path(f.rel));
        if (now != f.expected || f.shared) out->changed.insert(f.entry);
    }
    if (askAnyway || news(out->changed, asked)) return out;

    std::map<std::string, std::pair<std::vector<std::size_t>, std::vector<std::string>>> sources;
    for (const FileWanted& f : files) {
        if (skip && out->changed.contains(f.entry)) continue;
        sources[f.source].first.push_back(f.entry);
        sources[f.source].second.push_back(f.rel);
    }
    for (auto& [source, group] : sources) {
        if (cancel) return out;
        // As in Revert: the person asked, so the AI tools' configuration files go back too.
        auto staged = checkpoint_stage_restore(project, source, group.second, /*includeAiConfig=*/true);
        if (!staged.ok()) {
            out->refused.push_back(staged.error().to_string());
            continue;
        }
        // Written between the look above and the copy: that is a change nobody was asked about.
        for (const CheckpointStaged::File& s : staged.value().files)
            if (const auto was = seen.find(s.path); was != seen.end() && was->second != s.hash) {
                out->moved = s.path;
                out->staged.clear();
                return out;
            }
        out->staged.emplace_back(std::move(group.first), std::make_shared<CheckpointStaged>(std::move(staged.value())));
    }
    out->prepared = true;
    return out;
}

}  // namespace

bool Editor::ai_change_pending() const { return aiChanges_ && aiChanges_->pending.job.valid(); }

// Why a file of an Undo may not be written now ("": it may).
std::string Editor::ai_change_held(const std::string& rel) {
    const std::string holder = aiLocks_.holder(lock_folder_of(rel));
    if (!holder.empty()) {
        const AiChat* held = chat_.find(holder);
        return rel + ": chat '" + (held ? held->title : holder) + "' is working in its folder";
    }
    if (ai_has_unsaved_file(rel)) return rel + ": it has unsaved changes in the editor, save or discard them first";
    return {};
}

// The names a question lists, one a line.
std::string Editor::ai_change_question(const ChangeModel& model, const std::set<std::size_t>& changed,
                                       const std::map<std::size_t, std::string>& who) {
    std::string text;
    std::size_t listed = 0;
    for (const std::size_t i : changed) {
        if (listed == kAskedNames) {
            text += "\n+ " + std::to_string(changed.size() - listed);
            break;
        }
        text += (listed++ ? "\n" : "") + change_name(model, i);
        if (const auto it = who.find(i); it != who.end()) text += " (" + it->second + ")";
    }
    return text;
}

// The files of `entries` another chat's run changed too, with their names.
std::map<std::size_t, std::string> Editor::ai_change_shared(const std::string& chatId, i64 startedAt,
                                                            const std::map<std::size_t, std::string>& files) {
    std::map<std::size_t, std::string> who;
    if (files.empty()) return who;
    const std::vector<RunRecord> others = ai_other_runs(chatId, startedAt);
    if (others.empty()) return who;
    std::map<std::string, std::size_t> entryOf;
    std::set<std::string> rels;
    for (const auto& [i, rel] : files) {
        entryOf[rel] = i;
        rels.insert(rel);
    }
    for (const SharedFile& shared : plan_revert(rels, "", false, others).shared) {
        const auto it = entryOf.find(shared.file);
        if (it == entryOf.end()) continue;
        std::string names;
        for (const std::string& name : shared.chats) names += (names.empty() ? "" : ", ") + name;
        who[it->second] = names;
    }
    return who;
}

// Who else edited the scene while `run` was going: what the run is shown to have changed in it may be theirs. Later edits are
// told by the values themselves (plan_change).
std::string Editor::ai_change_scene_sharers(const std::string& chatId, const ChatItem& run) {
    std::vector<std::string> names;
    for (const AiChat& t : chat_.tabs) {
        if (t.id == chatId) continue;
        const AiRun* running = ai_run_of(t.id);
        bool shared = running && running->active() && running->sceneEdited && running->startedAt <= run.endedAt;
        for (const ChatItem& r : t.items)
            shared =
                shared || (r.kind == ChatItem::Kind::Run && r.revertedBy.empty() && r.sceneChanged &&
                           r.scenePath == run.scenePath && r.startedAt <= run.endedAt && r.endedAt >= run.startedAt);
        if (shared) names.push_back(t.title.empty() ? "New chat" : t.title);
    }
    if (run.sceneOthers) names.push_back("the scene was also edited by hand during the run");
    std::string text;
    for (const std::string& name : names) text += (text.empty() ? "" : ", ") + name;
    return text;
}

void Editor::ai_change_apply(const std::string& chatId, std::size_t item, std::vector<std::size_t> entries, bool redo,
                             AiChangeAnswer answer, const std::set<std::size_t>& asked) {
    AiChat* chat = chat_.find(chatId);
    if (!engine_ || !chat || item >= chat->items.size()) return;
    const ChatItem& run = chat->items[item];
    if (ai_chat_busy(chatId)) return notify("editor.ai_changes.say.waitForThisChatS"_k, 1);
    if (play_ != PlayState::Edit) return notify("editor.ai_changes.say.stopTheGameBeforeUndoing"_k, 1);
    if (!run.revertedBy.empty()) return;
    if (ai_change_pending()) return notify("editor.ai_changes.say.anUndoIsStillBeing"_k, 1);
    AiChangesState& s = ai_changes_state();
    const ChangeView view = s.store.get(run.checkpointId);
    if (!view.model) return;
    const ChangeModel& model = *view.model;
    const ChangeMarks& marks = *view.marks;
    std::erase_if(entries, [&](std::size_t i) {
        return i >= model.changes.size() || (marks.of(i) == ChangeMark::Undone) != redo;
    });
    if (entries.empty()) return;
    s.ask = {};

    std::vector<std::size_t> scene, wanted;
    for (const std::size_t i : entries) (model.changes[i].kind == ChangeKind::File ? wanted : scene).push_back(i);
    const std::string sceneRel = project_relative(scenePath_, projectDir_);
    if (!scene.empty() && model.scenePath != fs::path_to_utf8(stdfs::path(sceneRel))) {
        notify(toolui::Text("editor.ai_changes.say.openToChangeWhatThe"_k, Json{{"scenePath", model.scenePath}}), 1);
        scene.clear();
    }

    // Files: what a chat at work holds, or what the editor has not saved, is not written.
    std::map<std::size_t, std::string> files;
    std::vector<std::string> refused;
    for (const std::size_t i : wanted) {
        const Change& c = model.changes[i];
        if (c.group >= model.groups.size()) continue;
        const std::string rel = native_rel(model.groups[c.group].path);
        if (std::string why = ai_change_held(rel); !why.empty())
            refused.push_back(std::move(why));
        else
            files[i] = rel;
    }
    const std::map<std::size_t, std::string> who = ai_change_shared(chatId, run.startedAt, files);
    std::vector<FileWanted> read;
    for (const auto& [i, rel] : files) {
        const Change& c = model.changes[i];
        FileWanted f;
        f.entry = i;
        f.rel = rel;
        f.shared = who.contains(i);
        if (!redo) {
            f.expected = c.hashAfter;
            f.source = run.checkpointId;
        } else {
            const auto safety = marks.safety.find(i);
            if (safety == marks.safety.end()) {
                refused.push_back(rel + ": what the run had left is not kept any more");
                continue;
            }
            f.source = safety->second;
            f.fromRun = c.file != ChangeFileState::Added;
        }
        read.push_back(std::move(f));
    }
    if (!refused.empty()) ai_change_refused(refused);

    if (read.empty()) {
        AiUndoRead none;
        none.prepared = true;
        ai_change_finish(chatId, item, std::move(scene), {}, redo, answer, asked, none);
        return;
    }
    // Files to read: all of it, the scene's part included, happens when they are ready (ai_changes_poll).
    AiUndoPending& p = s.pending;
    p.project = projectDir_;
    p.chat = chatId;
    p.checkpoint = run.checkpointId;
    p.item = item;
    p.entries = std::move(scene);
    p.redo = redo;
    p.answer = static_cast<int>(answer);
    p.asked = asked;
    p.files.clear();
    for (const FileWanted& f : read) p.files[f.entry] = f.rel;
    bool askAnyway = false;  // something of the scene to ask about: no file is copied yet
    if (!p.entries.empty()) {
        const std::vector<std::size_t> differ = plan_change(model, p.entries, redo, world()).changed;
        askAnyway = news(std::set<std::size_t>(differ.begin(), differ.end()), asked);
    }
    p.job.start("ai undo", [project = projectDir_, checkpoint = run.checkpointId, read = std::move(read), asked,
                            skip = answer == AiChangeAnswer::Skip, askAnyway](const std::atomic<bool>& cancel) mutable {
        return read_undo(project, checkpoint, std::move(read), asked, skip, askAnyway, cancel);
    });
    wake_in(0.03, "ai changes");
}

void Editor::ai_changes_poll() {
    if (!aiChanges_ || !aiChanges_->pending.job.ready()) return;
    AiUndoPending& p = aiChanges_->pending;
    const std::shared_ptr<AiUndoRead> read = p.job.take();
    std::vector<std::size_t> entries = std::move(p.entries);
    std::map<std::size_t, std::string> files = std::move(p.files);
    const std::set<std::size_t> asked = std::move(p.asked);
    if (!read || !engine_ || p.project != projectDir_) return;  // another project: what was read is dropped
    ai_change_finish(p.chat, p.item, std::move(entries), std::move(files), p.redo,
                     static_cast<AiChangeAnswer>(p.answer), asked, *read);
}

void Editor::ai_change_refused(const std::vector<std::string>& refused) {
    std::string text = "Not changed: " + refused.front();
    if (refused.size() > 1) text += " (and " + std::to_string(refused.size() - 1) + " more)";
    notify(toolui::literal_text(text), 1);
}

// The second half of an Undo, with everything looked at again: what was true at the press may not be any more.
void Editor::ai_change_finish(const std::string& chatId, std::size_t item, std::vector<std::size_t> scene,
                              std::map<std::size_t, std::string> files, bool redo, AiChangeAnswer answer,
                              const std::set<std::size_t>& asked, const AiUndoRead& read) {
    AiChat* chat = chat_.find(chatId);
    if (!engine_ || !chat || item >= chat->items.size() || chat->items[item].kind != ChatItem::Kind::Run) return;
    const ChatItem& run = chat->items[item];
    if (ai_chat_busy(chatId)) return notify("editor.ai_changes.say.waitForThisChatS"_k, 1);
    if (play_ != PlayState::Edit) return notify("editor.ai_changes.say.stopTheGameBeforeUndoing"_k, 1);
    if (!run.revertedBy.empty()) return;
    AiChangesState& s = ai_changes_state();
    const ChangeView view = s.store.get(run.checkpointId);
    if (!view.model) return;
    const ChangeModel& model = *view.model;
    ChangeMarks marks = *view.marks;
    const std::string sceneRel = project_relative(scenePath_, projectDir_);
    if (!scene.empty() && model.scenePath != fs::path_to_utf8(stdfs::path(sceneRel))) {
        notify(toolui::Text("editor.ai_changes.say.openToChangeWhatThe"_k, Json{{"scenePath", model.scenePath}}), 1);
        scene.clear();
    }

    if (!read.moved.empty())
        return notify(toolui::Text("editor.ai_changes.say.changedWhileTheUndoWas"_k, Json{{"moved", read.moved}}), 1);

    std::vector<std::string> refused = read.refused;
    for (const auto& [i, rel] : files)
        if (std::string why = ai_change_held(rel); !why.empty()) refused.push_back(std::move(why));
    const bool held = refused.size() > read.refused.size();

    ChangePlan plan = plan_change(model, scene, redo, world());
    std::map<std::size_t, std::string> who = ai_change_shared(chatId, run.startedAt, files);
    if (const std::string also = redo || scene.empty() ? std::string() : ai_change_scene_sharers(chatId, run);
        !also.empty())
        for (const std::size_t i : scene) who[i] = also;
    std::set<std::size_t> changed(plan.changed.begin(), plan.changed.end());
    changed.insert(read.changed.begin(), read.changed.end());
    for (const auto& w : who) changed.insert(w.first);

    // What differs from what the run left and the person has not been asked about: asked (again).
    if (news(changed, asked)) {
        std::vector<std::size_t> all = std::move(scene);
        for (const auto& f : files) all.push_back(f.first);
        std::ranges::sort(all);
        std::string text = ai_change_question(model, changed, who);
        s.ask = {chatId, run.checkpointId, std::move(all), std::move(changed), redo, std::move(text)};
        return;
    }
    // Looked only, and by now there is nothing to ask: prepare it.
    if (!read.prepared) {
        std::vector<std::size_t> all = std::move(scene);
        for (const auto& f : files) all.push_back(f.first);
        std::ranges::sort(all);
        return ai_change_apply(chatId, item, std::move(all), redo, answer, asked);
    }
    if (answer == AiChangeAnswer::Skip && !changed.empty()) {
        std::erase_if(scene, [&](std::size_t i) { return changed.contains(i); });
        plan = plan_change(model, scene, redo, world());
    }

    std::vector<std::size_t> done;
    std::shared_ptr<ChangeMarkStep> step;  // of the scene's undo step
    // The scene: one undo step for everything.
    if (!plan.steps.empty()) {
        const Json before = snapshot_state();
        std::string failed;
        for (const ChangeStep& one : plan.steps) {
            const CommandResult r = engine_->commands().call(one.command, one.args);
            if (!r.ok) {
                failed = one.command + ": " + command_error_text(r.error);
                break;
            }
        }
        if (failed.empty()) {
            step = std::make_shared<ChangeMarkStep>();
            step->checkpoint = run.checkpointId;
            for (const std::size_t i : plan.scene)
                step->entries.push_back({i, marks.of(i), redo ? ChangeMark::None : ChangeMark::Undone});
            undo_.push_back(UndoEntry::snapshot(before));
            undo_.back().aiMarks = step;
            redo_.clear();
            lastEditKey_.clear();
            lastEditKind_ = UndoEntry::Kind::Snapshot;
            note_scene_edit();
            note_cells_edit();
            done = plan.scene;
        } else {
            restore_scene(before);  // nothing is left half done
            notify(toolui::Text("editor.ai_changes.say.theSceneWasLeftAs"_k, Json{{"failed", failed}}), 2);
        }
    } else {
        done = plan.scene;  // already as asked
    }

    bool wrote = false, wroteScene = false;
    for (const auto& [group, staged] : read.staged) {
        if (held) break;  // something was taken or edited while the files were read: none is written
        const auto restored = checkpoint_commit_restore(*staged);
        if (!restored.ok()) refused.push_back(restored.error().to_string());
        for (const std::size_t i : group) {
            const auto file = files.find(i);
            if (file == files.end()) continue;
            const auto in = std::ranges::find(staged->files, file->second, &CheckpointStaged::File::path);
            // Not among them: it was already as the checkpoint has it. Among them: only if it was put in place.
            if (in != staged->files.end() ? !in->done : !restored.ok()) continue;
            if (in != staged->files.end()) {
                wrote = true;
                wroteScene = wroteScene || file->second == sceneRel;
                if (!redo) marks.safety[i] = staged->restored.safetyId;
            }
            done.push_back(i);
        }
    }
    if (wrote) {
        engine_->scripts().refresh_modules(true);
        project_files_changed();
        if (wroteScene) reload_scene_from_disk(true, /*keepHistory=*/true);
    }
    for (const std::size_t i : done) {
        marks.set(i, redo ? ChangeMark::None : ChangeMark::Undone);
        if (redo) marks.safety.erase(i);
    }
    s.store.set_marks(run.checkpointId, std::move(marks));
    for (const std::size_t i : plan.impossible) refused.push_back(change_name(model, i) + ": it is not there any more");
    if (!refused.empty()) ai_change_refused(refused);
}

// Ctrl+Z and Ctrl+Y of a step that moved marks move them back and forth.
void Editor::ai_change_marks_follow(const ChangeMarkStep& step, bool forward) {
    std::vector<std::pair<std::size_t, ChangeMark>> marks;
    marks.reserve(step.entries.size());
    for (const ChangeMarkStep::One& one : step.entries) marks.emplace_back(one.entry, forward ? one.after : one.before);
    ai_changes_state().store.patch_marks(step.checkpoint, std::move(marks));
}

// Is `rel` a file that work not saved yet (unsaved_things()) will write? Writing it now would be undone by that save.
bool Editor::ai_has_unsaved_file(const std::string& rel) {
    const auto same = [&](const std::string& path) {
        return !path.empty() && project_relative(path, projectDir_) == rel;
    };
    for (const auto& [scene, edits] : vehiclePanel_.edits)
        if (same(scene)) return true;
    if (has_unsaved_scene()) {
        if (same(scenePath_)) return true;
        for (const Entity e : world().terrain().entities())
            if (const std::shared_ptr<TerrainHeights> h = world().terrain().find(e); h && h->any_unsaved())
                if (same(h->source) || same(h->holesSource) || same(h->splat[0].source) || same(h->splat[1].source))
                    return true;
        if (cells_.any_dirty()) {
            if (same(cells_.index_path())) return true;
            for (const CellRow& row : cells_.rows(world(), 0.0, 0.0, CellEdit::kMaxLoaded))
                if (row.dirty && same(row.scene)) return true;
        }
    }
    if (has_unsaved_dialogue() && same(dialogue_.model.path())) return true;
    if (has_unsaved_world_map() && same(worldMap_.openPath)) return true;
    if (graph_ && graph_->dirty() && same(graph_->path())) return true;
    const bool settings = (platformSettings_.loaded() && platformSettings_.dirty()) ||
                          (!projectDir_.empty() && graphicsDir_ == projectDir_ && !(graphicsWork_ == graphicsSaved_));
    return settings && rel == "factoria.json";
}

}  // namespace fa::editor
