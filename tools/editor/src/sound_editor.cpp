// The editor's side of the Sound panel (sound_panel.cpp, docs/editor/EDITOR_PANELS.md): the document and its player,
// the undo entries, what the panel asks of the editor and what wakes an editor that draws on demand.
#include <algorithm>
#include <set>

#include "editor_internal.h"
#include "sound_panel.h"
#include "ui_backend.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

bool is_sound_file(const std::string& path) {
    for (const char* end : {".sfx.json", ".audio.json", ".wav", ".ogg"})
        if (path.ends_with(end)) return true;
    return false;
}

}  // namespace

SoundUi::SoundUi() : panel(std::make_unique<SoundPanel>()) {}
SoundUi::~SoundUi() = default;
SoundUi& SoundUi::operator=(SoundUi&&) noexcept = default;

SoundModel& Editor::sound_ensure_model() {
    if (!sound_.model) {
        sound_.model = std::make_unique<SoundModel>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            if (!args.is_object() || !args.value("dryRun", false)) after_command(name, args, r);
            return r;
        });
    }
    if (!sound_.player)
        sound_.player =
            std::make_unique<SoundPlayer>(&engine_->audio(), [this] { return play_ == PlayState::Playing; });
    return *sound_.model;
}

SoundHost Editor::sound_host() {
    SoundHost host;
    host.model = sound_.model.get();
    host.player = sound_.player.get();
    host.canEdit = play_ == PlayState::Edit;
    host.files = &sound_.files;
    host.filesRevision = sound_.filesRevision;
    host.open = [this](const std::string& rel) { open_sound_document(rel); };
    host.notify = [this](const toolui::Text& text, int level) { notify(text, level); };
    host.save = [this] { sound_save(); };
    host.edited = [this](const SoundEditOutcome& out) { sound_edited(out); };
    host.picture = [this](int w, int h, const std::uint8_t* rgba) -> std::uint32_t {
        SoundUi::Picture p;
        if (!ui::make_texture(w, h, rgba, p.image, p.view)) return 0;
        sound_.pictures.push_back(p);
        return p.view;
    };
    host.dropPicture = [this](std::uint32_t view) {
        const auto found = std::find_if(sound_.pictures.begin(), sound_.pictures.end(),
                                        [view](const SoundUi::Picture& p) { return p.view == view; });
        if (found == sound_.pictures.end()) return;
        found->dropped = uiFrame_;
        sound_.dead.push_back(*found);
        sound_.pictures.erase(found);
    };
    return host;
}

void Editor::declare_sound_panel() {
    if (!engine_) return;
    toolui::Ui& ui = shell_->ui();
    sound_ensure_model();
    if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
    if (sound_.filesRevision != projBrowser_.revision + 1) {
        sound_.filesRevision = projBrowser_.revision + 1;
        sound_.files.clear();
        for (const BrowserFile& f : projBrowser_.listing.files)
            if (is_sound_file(f.path)) sound_.files.push_back(f.path);
    }
    if (shell_->take_keys("sound") && !ui.focus().starts_with(ui.child_id(""))) sound_.panel->focus_wave();
    sound_.panel->declare(ui, sound_host());
}

// Once a frame, whether or not the panel is in front.
void Editor::update_sound_panel() {
    std::erase_if(sound_.dead, [this](const SoundUi::Picture& p) {
        if (p.dropped + 4 >= uiFrame_) return false;
        ui::destroy_texture(p.image, p.view);
        return true;
    });
    if (!showSound_ || !sound_.model) return;
    const SoundHost host = sound_host();
    const double wait = sound_.panel->idle(host, time_);
    if (wait >= 0.0) wake_in(wait, wait > 0.0 ? "sound render" : "sound");
    SoundModel& m = *sound_.model;
    if (shell_ && shell_->shown("sound") && m.is_open() && sound_.panel->quiet(host) &&
        files_due(sound_.lastPoll, sound_.seen, 0.33) && m.poll_external()) {
        m.set_status("The file changed on disk and was read again.");
        wake_in(0.0, "sound");
    }
}

void Editor::track_sound() {
    if (!at_recording() || !shell_ || !showSound_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, node] : sound_.panel->nodes())
        if (ui.find(node)) at_track_node(name, node);
    for (const auto& [prefix, list] : sound_.panel->lists()) {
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

bool Editor::open_sound_document(const std::string& rel) {
    if (!engine_) return false;
    SoundModel& m = sound_ensure_model();
    sound_.panel->stop(sound_host());
    const bool ok = m.open(rel);
    sound_.panel->opened(ok ? std::string() : m.error());
    showSound_ = true;
    open_panel("sound");
    sound_.panel->focus_wave();
    if (!ok)
        notify(toolui::Text("editor.sound.say.cannotOpenInTheSound"_k, Json{{"rel", rel}, {"error", m.error()}}), 2);
    wake_in(0.0, "sound");
    return ok;
}

void Editor::sound_close_document() {
    sound_.panel->stop(sound_host());
    if (sound_.model) sound_.model->close();
    sound_.panel->opened({});
}

// The project closes, or the editor: before the engine and the painter go.
void Editor::sound_release() {
    sound_.panel->release(sound_host().dropPicture);
    for (const auto* list : {&sound_.pictures, &sound_.dead})
        for (const SoundUi::Picture& p : *list) ui::destroy_texture(p.image, p.view);
    sound_.pictures.clear();
    sound_.dead.clear();
    sound_.player.reset();  // it owns a voice of the mixer
    sound_.model.reset();   // (its render worker is joined here)
    sound_.panel->opened({});
    sound_.files.clear();
    sound_.filesRevision = 0;
}

void Editor::sound_save() {
    if (!sound_.model || !sound_.model->is_open() || !sound_.model->editable()) return;
    if (play_ != PlayState::Edit) {
        notify("editor.sound.say.stopTheGameBeforeBaking"_k, 1);
        return;
    }
    sound_.model->set_overwrite_on_save(sound_.panel->overwrite_baked());
    const SoundEditOutcome out = sound_.model->save();
    if (!out.ok)
        notify(toolui::literal_text(out.error), 2);
    else {
        sound_.model->set_status("Baked " + sound_.model->baked_path());
        project_files_changed();
    }
}

void Editor::sound_edited(const SoundEditOutcome& out) {
    wake_in(0.0, "sound");
    if (!out.ok) {
        notify(toolui::literal_text(out.error), 1);
        return;
    }
    if (out.step <= 0 || !sound_.model) return;
    undo_.push_back(Json::object({{"$sound", Json::object({{"step", out.step}})}}));
    redo_.clear();
    lastEditKey_.clear();
    sound_collect_steps();
}

void Editor::sound_collect_steps() {
    if (!sound_.model) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$sound") && e["$sound"].is_object() && e["$sound"].value("step", 0) > 0)
                keep.insert(e["$sound"]["step"].get<int>());
    sound_.model->retain_steps(keep);
}

void Editor::sound_apply_undo(const Json& entry, bool forward) {
    const int id = entry["$sound"].value("step", 0);
    if (!sound_.model || !sound_.model->step(id)) {
        notify("editor.sound.say.thatSoundEditIsNo"_k, 1);
        return;
    }
    const std::string doc = sound_.model->step_document(id);
    if (!doc.empty() && doc != sound_.model->path()) open_sound_document(doc);
    if (!sound_.model->apply_step(id, forward)) {
        notify(
            toolui::Text("editor.sound.say.couldNotTheSoundEdit"_k,
                         Json{{"forward", std::string(forward ? "redo" : "undo")}, {"status", sound_.model->status()}}),
            2);
        return;
    }
    (forward ? undo_ : redo_).push_back(entry);
    project_files_changed();
    wake_in(0.0, "sound");
}

// Where a time of the waveform is on the window, for the autotest, which drives it.
Vec2 Editor::sound_screen_pos(double seconds, double yFraction) const {
    if (!shell_) return {};
    const auto at = sound_.panel->wave_px(shell_->ui(), seconds, yFraction);
    return at ? Vec2{at->x / dpi_, at->y / dpi_} : Vec2{};
}

}  // namespace fa::editor
