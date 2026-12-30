// The Particles panel inside the Editor (particle_panel.h draws it): opening a document, its undo steps and the preview's
// clock. Panels > Particles, or a double click on a *.vfx.json in the Project panel.
#include <algorithm>
#include <format>
#include <set>

#include "editor_internal.h"
#include "fa/core/strings.h"

namespace fa::editor {

using toolui::operator""_k;

ParticleUi::ParticleUi() : panel(std::make_unique<ParticlePanel>()) {}
ParticleUi::~ParticleUi() = default;
ParticleUi& ParticleUi::operator=(ParticleUi&&) noexcept = default;

ParticleModel& Editor::particle_ensure_model() {
    if (!particle_.model) {
        particle_.model =
            std::make_unique<ParticleModel>(projectDir_, [this](const std::string& name, const Json& args) {
                CommandResult r = engine_->commands().call(name, args);
                if (!args.is_object() || !args.value("dryRun", false)) after_command(name, args, r);
                return r;
            });
    }
    if (!particle_.preview) particle_.preview = std::make_unique<ParticlePreview>();
    return *particle_.model;
}

bool Editor::open_particle_document(const std::string& rel) {
    if (!engine_) return false;
    ParticleModel& m = particle_ensure_model();
    ParticleUi& u = particle_;
    const bool ok = m.open(rel);
    u.openError = ok ? std::string() : m.error();
    u.play.selectedPart = ok && !m.parts().empty() ? 0 : -1;
    u.play.playing = true;
    u.play.scrubbing = false;
    u.play.loopWait = 0.0;
    if (ok) {
        u.preview->set_document(m.doc());
        u.preview->seek(0.0);
    }
    u.panel->opened();
    showParticle_ = true;
    open_panel("particle");
    wake_in(0.0, "particle");
    if (!ok)
        notify(toolui::Text("editor.particle.say.cannotOpenInTheParticles"_k, Json{{"rel", rel}, {"error", m.error()}}),
               2);
    return ok;
}

void Editor::particle_close_document() {
    if (particle_.model) particle_.model->close();
    if (particle_.preview) {
        particle_.preview->set_document(nullptr);
        particle_.preview->seek(0.0);
    }
}

void Editor::particle_edited(const ParticleEditOutcome& out) {
    if (!out.ok) {
        notify(toolui::literal_text(out.error), 1);
        return;
    }
    wake_in(0.0, "particle");  // the preview shows it
    if (out.step <= 0 || !particle_.model) return;
    particle_drop_stale_step();  // an edit made on top of the outside change: the refused step cannot be applied any more
    undo_.push_back(Json::object({{"$particle", Json::object({{"step", out.step}})}}));
    redo_.clear();
    lastEditKey_.clear();
    particle_collect_steps();
}

void Editor::particle_drop_stale_step() {
    if (!particle_.model) return;
    const int id = particle_.model->take_stale_step();
    if (id <= 0) return;
    for (auto* stack : {&undo_, &redo_})
        stack->erase_if([id](const UndoEntry& e) {
            return e.is_special("$particle") && e.data["$particle"].is_object() &&
                   e.data["$particle"].value("step", 0) == id;
        });
    lastEditKey_.clear();
    particle_collect_steps();
}

void Editor::particle_reload() {
    if (!particle_.model) return;
    particle_.model->reload();
    particle_drop_stale_step();
}

void Editor::particle_collect_steps() {
    if (!particle_.model) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$particle") && e["$particle"].is_object() &&
                e["$particle"].value("step", 0) > 0)
                keep.insert(e["$particle"]["step"].get<int>());
    particle_.model->retain_steps(keep);
}

void Editor::particle_apply_undo(const Json& entry, bool forward) {
    ParticleUi& u = particle_;
    const int id = entry["$particle"].value("step", 0);
    if (!u.model || !u.model->step(id)) {
        notify("editor.particle.say.thatEffectEditIsNo"_k, 1);
        return;
    }
    const std::string doc = u.model->step_document(id);
    if (!doc.empty() && doc != u.model->path()) open_particle_document(doc);
    if (!u.model->apply_step(id, forward)) {
        // A refusal because the file changed outside the editor leaves the step where it was (the Reload button of the
        // panel decides).
        if (u.model->conflict()) (forward ? redo_ : undo_).push_back(entry);
        notify(toolui::Text("editor.particle.say.couldNotTheEffectEdit"_k,
                            Json{{"forward", std::string(forward ? "redo" : "undo")}, {"status", u.model->status()}}),
               2);
        return;
    }
    (forward ? undo_ : redo_).push_back(entry);
    const int parts = int(u.model->parts().size());
    if (u.play.selectedPart >= parts) u.play.selectedPart = parts - 1;
    wake_in(0.0, "particle");
    project_files_changed();
}

// ----------------------------------------------------------------------------------------------------------- panel --

ParticleHost Editor::particle_host() {
    ParticleHost host;
    if (engine_) particle_ensure_model();
    host.model = particle_.model.get();
    host.preview = particle_.preview.get();
    host.state = &particle_.play;
    host.hasProject = engine_ != nullptr;
    host.canEdit = play_ == PlayState::Edit;
    host.openError = particle_.openError;
    host.files = &particle_.files;
    host.filesRevision = particle_.filesRevision;
    host.open = [this](const std::string& rel) { open_particle_document(rel); };
    host.create = [this] {
        ParticleModel& m = particle_ensure_model();
        std::string rel;
        for (int i = 1; i < 1000; ++i) {
            rel = i == 1 ? "assets/vfx/effect.vfx.json" : std::format("assets/vfx/effect{}.vfx.json", i);
            std::error_code ec;
            if (!std::filesystem::exists(fs::path_from_utf8(projectDir_) / rel, ec)) break;
        }
        const ParticleEditOutcome out = m.create(rel);
        if (!out.ok) {
            notify(toolui::literal_text(out.error), 1);
        } else {
            project_files_changed();
            open_particle_document(rel);
        }
    };
    host.reload = [this] { particle_reload(); };
    host.edited = [this](const ParticleEditOutcome& out) { particle_edited(out); };
    host.notify = [this](const toolui::Text& text, int level) { notify(text, level); };
    host.firstSound = [this] {
        const std::vector<std::string> files = list_asset_files(projectDir_, "audio", 1);
        return files.empty() ? std::string() : files.front();
    };
    host.assets = [this](const std::string& type, bool looked, std::uint64_t& revision) {
        return particle_.assets.read(type, projBrowser_, looked, revision);
    };
    host.dropper = color_dropper();
    return host;
}

void Editor::declare_particle_panel() {
    ParticleUi& u = particle_;
    toolui::Ui& ui = shell_->ui();
    if (engine_) {
        if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
        if (u.filesRevision != projBrowser_.revision + 1) {
            u.filesRevision = projBrowser_.revision + 1;
            u.files.clear();
            for (const BrowserFile& f : projBrowser_.listing.files)
                if (to_lower(f.path).ends_with(".vfx.json")) u.files.push_back(f.path);
            std::sort(u.files.begin(), u.files.end());
        }
    }
    if (shell_->take_keys("particle") && !ui.focus().starts_with(ui.child_id(""))) u.panel->focus_keys();
    u.panel->declare(ui, particle_host());
    // A seek or an edit of this build still has steps to run.
    if (u.preview && u.preview->catching_up()) wake_in(0.0, "particle");
}

// Once a frame. The preview's clock runs only while the panel is in sight: behind another tab or closed, nothing runs and
// no frame is asked for.
void Editor::update_particle_panel() {
    ParticleUi& u = particle_;
    if (!showParticle_ || !shell_ || !engine_ || !u.model) return;
    ParticleModel& m = *u.model;
    if (!shell_->shown("particle")) {
        if (m.field_previewing()) m.cancel_field_preview();  // a drag cannot go on in a panel that is not there
        u.play.scrubbing = false;
        return;
    }
    if (m.is_open() && !m.field_previewing() && files_due(u.checkedAt, u.seen, 0.33) && m.poll_external()) {
        m.set_status("The file changed on disk and was read again.");
        wake_in(0.0, "particle");
    }
    if (particle_tick(u.play, m, *u.preview, ui_dt())) wake_in(0.0, "particle");
}

Vec2 Editor::particle_time_pos(double seconds, double yFraction) const {
    if (!shell_) return {};
    const std::optional<Vec2> px = particle_.panel->time_px(shell_->ui(), seconds, yFraction);
    return px ? Vec2{px->x / dpi_, px->y / dpi_} : Vec2{};
}

Vec2 Editor::particle_canvas_pos(float worldX, float worldY) const {
    if (!shell_) return {};
    const std::optional<Vec2> px = particle_.panel->world_px(shell_->ui(), worldX, worldY);
    return px ? Vec2{px->x / dpi_, px->y / dpi_} : Vec2{};
}

void Editor::track_particle() {
    if (!at_recording() || !shell_ || !showParticle_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, node] : particle_.panel->nodes())
        if (ui.find(node)) at_track_node(name, node);
    // The rows of the file list while it is open.
    const toolui::Node* rows = ui.find(particle_.panel->files_list_id() + "/rows");
    if (!rows) return;
    std::vector<std::pair<std::string, std::string>> found;
    for (toolui::NodeIndex i = rows->firstChild; i != toolui::kNoNode; i = ui.nodes()[i].nextSibling) {
        const std::string_view id = ui.nodes()[i].id;
        const std::size_t at = id.rfind("/o:");
        if (at != std::string_view::npos) found.emplace_back("pt:file:" + std::string(id.substr(at + 3)), id);
    }
    for (const auto& [name, node] : found) at_track_node(name, node);
}

}  // namespace fa::editor
