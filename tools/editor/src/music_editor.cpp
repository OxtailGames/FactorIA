// The editor's side of the Music panel (music_panel.cpp, docs/editor/EDITOR_PANELS.md): the document and its player,
// the undo entries, what the panel asks of the editor and what wakes an editor that draws on demand.
#include <algorithm>
#include <set>

#include "editor_internal.h"
#include "music_panel.h"

namespace fa::editor {

using toolui::operator""_k;

MusicUi::MusicUi() : panel(std::make_unique<MusicPanel>()) {}
MusicUi::~MusicUi() = default;
MusicUi& MusicUi::operator=(MusicUi&&) noexcept = default;

MusicModel& Editor::music_ensure_model() {
    if (!music_.model) {
        music_.model = std::make_unique<MusicModel>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            if (!args.is_object() || !args.value("dryRun", false)) after_command(name, args, r);
            return r;
        });
        if (autotest_) {
            // The autotest renders inline: what it waits for is state, not a worker thread.
            music_.model->set_async(false);
            music_.model->set_debounce_ticks(1);
        }
    }
    if (!music_.preview)
        music_.preview =
            std::make_unique<MusicPreview>(&engine_->audio(), [this] { return play_ == PlayState::Playing; });
    return *music_.model;
}

MusicHost Editor::music_host() {
    MusicHost host;
    host.model = music_.model.get();
    host.preview = music_.preview.get();
    host.canEdit = play_ == PlayState::Edit;
    host.files = &music_.files;
    host.filesRevision = music_.filesRevision;
    host.open = [this](const std::string& rel) { open_music_document(rel); };
    host.notify = [this](const toolui::Text& text, int level) { notify(text, level); };
    // Asked for while the panel is declared: update_music_panel saves, where it can be told whether a field is typed in.
    host.save = [this] {
        music_.saveAsked = true;
        wake_in(0.0, "music");
    };
    host.edited = [this](const MusicEditOutcome& out) { music_edited(out); };
    return host;
}

void Editor::declare_music_panel() {
    if (!engine_) return;
    toolui::Ui& ui = shell_->ui();
    music_ensure_model();
    if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
    if (music_.filesRevision != projBrowser_.revision + 1) {
        music_.filesRevision = projBrowser_.revision + 1;
        music_.files.clear();
        for (const BrowserFile& f : projBrowser_.listing.files)
            if (f.path.ends_with(".song.json")) music_.files.push_back(f.path);
        std::sort(music_.files.begin(), music_.files.end());
    }
    if (shell_->take_keys("music") && !ui.focus().starts_with(ui.child_id(""))) music_.panel->focus();
    const std::string from = std::exchange(music_.saveFrom, {});
    music_.panel->declare(ui, music_host());
    if (!from.empty()) {
        music_save();        // the field has kept its text
        ui.set_focus(from);  // the person goes on where they were
    }
}

// Once a frame, whether or not the panel is in front.
void Editor::update_music_panel() {
    if (!showMusic_ || !music_.model) return;
    if (std::exchange(music_.saveAsked, false)) music_save();
    const double wait = music_.panel->idle(music_host(), time_);
    if (wait >= 0.0) wake_in(wait, wait > 0.0 ? "music render" : "music");
    MusicModel& m = *music_.model;
    if (shell_ && shell_->shown("music") && m.is_open() && music_.panel->quiet() &&
        files_due(music_.lastPoll, music_.seen, 0.33) && m.poll_external()) {
        m.set_status("The file changed on disk and was read again.");
        wake_in(0.0, "music");
    }
}

void Editor::track_music() {
    if (!at_recording() || !shell_ || !showMusic_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, node] : music_.panel->nodes())
        if (ui.find(node)) at_track_node(name, node);
    for (const auto& [prefix, list] : music_.panel->lists()) {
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
}

bool Editor::open_music_document(const std::string& rel) {
    if (!engine_) return false;
    MusicModel& m = music_ensure_model();
    music_.preview->stop();
    const bool ok = m.open(rel);
    music_.panel->opened(ok ? std::string() : m.error());
    showMusic_ = true;
    open_panel("music");
    music_.panel->focus();
    if (!ok)
        notify(toolui::Text("editor.music.say.cannotOpenInTheMusic"_k, Json{{"rel", rel}, {"error", m.error()}}), 2);
    wake_in(0.0, "music");
    return ok;
}

void Editor::music_close_document() {
    if (music_.preview) music_.preview->stop();
    if (music_.model) music_.model->close();
    music_.panel->opened({});
}

// The project closes, or the editor: before the engine goes.
void Editor::music_release() {
    music_.preview.reset();  // it owns a voice of the mixer
    music_.model.reset();    // (its render worker is joined here)
    music_.panel->opened({});
    music_.files.clear();
    music_.filesRevision = 0;
}

void Editor::music_save() {
    if (!music_.model || !music_.model->is_open() || !music_.model->valid()) return;
    if (play_ != PlayState::Edit) {
        notify("editor.music.say.stopTheGameBeforeBaking"_k, 1);
        return;
    }
    // A field keeps what was typed in it when the keyboard leaves it: the next build does that, and then saves.
    if (shell_) {
        if (const toolui::TextInputState typing = shell_->ui().text_input(); typing.wanted) {
            music_.saveFrom = typing.id;
            shell_->ui().set_focus({});
            wake_in(0.0, "music");
            return;
        }
    }
    music_.model->set_overwrite_on_save(music_.panel->overwrite_baked());
    const MusicEditOutcome out = music_.model->save();
    if (!out.ok)
        notify(toolui::literal_text(out.error), 2);
    else
        project_files_changed();
}

void Editor::music_edited(const MusicEditOutcome& out) {
    wake_in(0.0, "music");
    if (!out.ok) {
        notify(toolui::literal_text(out.error), 1);
        return;
    }
    if (out.step <= 0 || !music_.model) return;
    undo_.push_back(Json::object({{"$music", Json::object({{"step", out.step}})}}));
    redo_.clear();
    lastEditKey_.clear();
    music_collect_steps();
}

void Editor::music_collect_steps() {
    if (!music_.model) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$music") && e["$music"].is_object() && e["$music"].value("step", 0) > 0)
                keep.insert(e["$music"]["step"].get<int>());
    music_.model->retain_steps(keep);
}

void Editor::music_apply_undo(const Json& entry, bool forward) {
    const int id = entry["$music"].value("step", 0);
    if (!music_.model || !music_.model->step(id)) {
        notify("editor.music.say.thatMusicEditIsNo"_k, 1);
        return;
    }
    const std::string doc = music_.model->step_document(id);
    if (!doc.empty() && doc != music_.model->path()) open_music_document(doc);
    if (!music_.model->apply_step(id, forward)) {
        notify(
            toolui::Text("editor.music.say.couldNotTheMusicEdit"_k,
                         Json{{"forward", std::string(forward ? "redo" : "undo")}, {"status", music_.model->status()}}),
            2);
        return;
    }
    (forward ? undo_ : redo_).push_back(entry);
    project_files_changed();
    wake_in(0.0, "music");
}

// Where a note and a drum cell are on the window, for the autotest, which drives them.
Vec2 Editor::music_screen_pos(std::int64_t tick, int pitch) const {
    if (!shell_) return {};
    const auto at = music_.panel->note_px(shell_->ui(), static_cast<double>(tick), pitch);
    return at ? Vec2{at->x / dpi_, at->y / dpi_} : Vec2{};
}

Vec2 Editor::music_drum_cell_pos(const std::string& lane, int step) const {
    if (!shell_) return {};
    const auto at = music_.panel->drum_px(shell_->ui(), lane, step);
    return at ? Vec2{at->x / dpi_, at->y / dpi_} : Vec2{};
}

}  // namespace fa::editor
