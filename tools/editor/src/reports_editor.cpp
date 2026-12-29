// The editor's side of the Reports panel (reports_panel.h): Play > Let the AI Play and Play > Play Sessions, the bot's
// run (auto_play_job.h: a child process on a worker thread), and what a report sends to the AI chat or opens.
#include <algorithm>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "reports_panel.h"
#include "shell.h"
#include "ui_backend.h"

namespace fa::editor {

ReportsPanel& Editor::reports_panel() {
    if (reports_) return *reports_;
    reports_ = std::make_shared<ReportsPanel>();
    FileThumbnails::Textures textures;
    textures.make = [](const Image& image, std::uint32_t& texture, std::uint32_t& view) {
        return ui::make_texture(image.width, image.height, image.rgba.data(), texture, view);
    };
    textures.drop = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});  // this frame may still draw it
    };
    reports_->set_pictures(std::move(textures), import_limits());
    return *reports_;
}

void Editor::open_reports(const std::string& tab, const std::string& select) {
    reports_panel().open(tab, select);
    open_panel("reports");
}

void Editor::start_auto_play() {
    if (!engine_) {
        notify("Open a project first: the AI plays the open project.", 1);
        return;
    }
    if (autoPlay_.running()) {
        open_reports("sessions");
        return;
    }
    if (play_ != PlayState::Edit) {
        notify("Stop the game first: the AI plays it from the start, on its own.", 1);
        return;
    }
    AutoPlayRequest req;
    req.projectDir = std::filesystem::path(
        projectDir_);  // the editor keeps the folder as a native string: back to the path it names
    req.seconds = autoPlaySeconds_;
    req.screenshots = autoPlayPictures_;
    if (!autoPlay_.start(req)) return;
    autoPlayLast_.reset();
    open_reports("sessions");
    if (has_unsaved_scene()) notify("The scene has unsaved changes: the AI plays the project as saved on disk.", 1);
}

void Editor::poll_auto_play() {
    if (playSessionsOutside_.exchange(false) && reports_) reports_->sessions_changed();
    std::optional<AutoPlayOutcome> done = autoPlay_.take_result();
    if (!done) return;
    notify(auto_play_summary(*done), done->ok ? (done->problems > 0 ? 1 : 0) : (done->cancelled ? 0 : 2));
    if (done->ok) {
        const std::string name = done->session;
        notify_action(
            "Report of the AI's play", "Open report", [this, name] { open_reports("sessions", name); },
            "autoplay:report");
        open_reports("sessions", name);
    } else if (reports_) {
        reports_->sessions_changed();
    }
    autoPlayLast_ = std::move(done);
    if (shell_) shell_->ui().invalidate();
}

void Editor::reset_auto_play_state() {
    autoPlay_.cancel();  // the child is killed; nothing is written for a run that did not end
    autoPlay_.wait();
    (void)autoPlay_.take_result();
    autoPlayLast_.reset();
    if (reports_) reports_->close_project();
    reportsScene_.clear();
    reportsEntity_.clear();
    showReports_ = false;
}

void Editor::ai_attach_session(const SessionReport& report, const std::string& note) {
    ai_sync_chats();
    if (!report.error.empty()) {
        notify(report.error, 2);
        return;
    }
    const std::string dir = std::string(kPlaySessionsDir) + "/" + report.name;
    std::string& input = chat_.current().input;
    if (!input.empty() && input.back() != '\n') input += "\n";
    input += note + report.summary + " (Details: play.report; replay: " + dir + "/input.json)\n";
    for (const SessionMark& mark : report.marks)
        if (!mark.screenshot.empty())
            ai_attach_path(fs::path_to_utf8(fs::resolve(dir + "/" + mark.screenshot)));
    playNotice_.clear();
}

void Editor::ai_attach_last_session() {
    if (!engine_) return;
    reports_panel().attach_latest(fs::resolve(kPlaySessionsDir));
}

void Editor::open_report_place(const std::string& scene, const std::string& entity) {
    if (!engine_ || scene.empty()) return;
    reportsScene_ = scene;
    reportsEntity_ = entity;
    if (scene != scenePath_) {
        if (has_unsaved_scene())
            pendingScene_ = scene;  // the "Unsaved changes" dialog asks first
        else
            open_scene(scene);
    } else if (play_ != PlayState::Edit) {
        stop();
    }
    wake_in(0.0, "panels");
}

ReportsHost Editor::reports_host() {
    ReportsHost host;
    if (engine_) {
        host.sessions = fs::resolve(kPlaySessionsDir);
        host.project = projectDir_;
    }
    host.editing = play_ == PlayState::Edit;
    host.running = autoPlay_.running();
    if (host.running) {
        host.cancelling = autoPlay_.cancelling();
        host.elapsed = autoPlay_.elapsed_seconds();
        host.progress = autoPlay_.progress_line();
    } else if (autoPlayLast_ && !autoPlayLast_->ok && !autoPlayLast_->cancelled) {
        host.failed = autoPlayLast_->error;
        host.hint = autoPlayLast_->hint;
    }
    host.seconds = &autoPlaySeconds_;
    host.pictures = &autoPlayPictures_;
    host.run = [this] { start_auto_play(); };
    host.cancel = [this] { autoPlay_.cancel(); };
    host.attach = [this](const SessionReport& report) {
        ai_attach_session(report,
                          report.row.isAuto ? "(This session was played by the AI's bot with play.auto.) " : "");
    };
    host.openPlace = [this](const std::string& scene, const std::string& entity) { open_report_place(scene, entity); };
    host.notify = [this](const std::string& text, int level) { notify(text, level); };
    host.gameRuns = play_ != PlayState::Edit;
    host.sendBusy = aiReview_.active || ai_run_count() >= ai_max_runs() || ai_chat_busy(chat_.current().id);
    host.send = [this](const ai::Review& review) {
        open_panel("ai");
        ai_review_send(review);
    };
    return host;
}

void Editor::declare_reports_panel() { reports_panel().declare(shell_->ui(), reports_host()); }

void Editor::update_reports_panel() {
    if (!reportsScene_.empty()) {  // a place a report asked for, once its scene is the open one
        if (scenePath_ == reportsScene_ && pendingScene_.empty()) {
            if (!reportsEntity_.empty() && world().find_by_id(reportsEntity_) != kNullEntity) select_id(reportsEntity_);
            reportsScene_.clear();
        } else if (pendingScene_ != reportsScene_) {
            reportsScene_.clear();  // the person said no, or another scene was asked for
        }
    }
    if (!reports_ || !shell_) return;
    if (const std::optional<ReportsPanel::Latest> latest = reports_->take_latest()) {
        if (!latest->report) {
            notify("No play session yet: press Play, then Stop.", 1);
        } else {
            // The button means the session the person played. Only when there is none is the newest automatic one
            // attached, and the message says whose play it was, so the AI does not take the bot's session for the
            // person's.
            if (latest->fellBack)
                notify("You have no play session of your own yet: attached the latest session of the AI's bot.", 1);
            ai_attach_session(*latest->report,
                              latest->fellBack ? "(This is a session the AI's bot played with play.auto, not one the "
                                                 "user played.) "
                                               : "");
        }
        shell_->ui().invalidate();
    }
    if (!shell_->shown("reports")) {
        reports_->hidden();
        return;
    }
    const ReportsHost host = reports_host();
    if (reports_->poll(host)) {
        shell_->ui().invalidate();
        wake_in(0.0, "reports");
    }
    if (const double next = reports_->wake_after(host); next >= 0) {
        if (time_ - reportsTickAt_ >= next) {
            reportsTickAt_ = time_;
            shell_->ui().invalidate();
        }
        wake_in(next, "reports");
    }
}

void Editor::track_reports() {
    if (!at_recording() || !shell_ || !reports_ || shell_->stage()) return;
    for (const auto& [name, node] : reports_->nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

}  // namespace fa::editor
