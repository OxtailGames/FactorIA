// The Reports panel (docs/EDITOR.md, "Play sessions"): what has been said about the game. Its Play sessions tab lists the
// sessions under .factoria/sessions/, shows one, puts two side by side, opens the place a problem happened in, removes one
// and lets the AI play; its AI reviews tab lists the saved reviews with their reports. Every file is read and removed on a
// thread. It asks its host for everything else and knows no editor: tools/editor/tests/reports_panel_tests.cpp covers it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#include "background_job.h"
#include "fa/ai/review.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/text.h"
#include "file_thumbnails.h"
#include "perf_panel.h"
#include "play_sessions_model.h"

namespace fa::editor {

struct ReportsHost {
    std::filesystem::path sessions;  // <project>/.factoria/sessions; empty: no project is open
    std::string project;             // the project's folder, where the reviews are
    bool editing = true;             // the game is stopped: the bot can be started

    // Let the AI play.
    bool running = false, cancelling = false;
    double elapsed = 0.0;
    std::string progress;      // the run's latest line
    std::string failed, hint;  // why the last run could not play
    double* seconds = nullptr;
    bool* pictures = nullptr;
    std::function<void()> run, cancel;

    std::function<void(const SessionReport&)> attach;  // into the message being written to the AI
    std::function<void(const std::string& scene, const std::string& entity)> openPlace;
    std::function<void(const toolui::Text& message, int level)> notify;

    // The reviews.
    bool gameRuns = false, sendBusy = false;
    std::function<void(const ai::Review&)> send;
};

// The rows of the two lists: keys are the folders' names and the reviews' ids.
class ReportRows final : public toolui::ListModel {
public:
    struct Row {
        std::string key, text, tip;
    };
    // Rows with their index, built where the files are read: the thread of the UI only takes them over.
    struct Prepared {
        std::vector<Row> rows;
        std::unordered_map<std::string, std::size_t> index;
    };
    static Prepared prepare(std::vector<Row> rows);
    void set(Prepared next);
    void set(std::vector<Row> rows) { set(prepare(std::move(rows))); }
    const std::vector<Row>& rows() const { return rows_; }
    std::size_t count() const override { return rows_.size(); }
    std::string key(std::size_t row) const override { return rows_[row].key; }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t row) const override { return rows_[row].text; }
    std::string tip(std::size_t row) const override { return rows_[row].tip; }
    std::uint64_t revision() const override { return revision_; }

private:
    std::vector<Row> rows_;
    std::unordered_map<std::string, std::size_t> index_;
    std::uint64_t revision_ = 0;
};

class ReportsPanel {
public:
    // Narrower than kNarrow and at least kStackedHeight tall (logical units), the list stands over the report.
    static constexpr double kNarrow = 560.0, kStackedHeight = 360.0;
    static constexpr float kPictureWidth = 240.0f, kPictureHeight = 160.0f;
    static constexpr std::uintmax_t kPictureBytes = 32u << 20;  // a picture's file larger than this is not read

    // One build of the panel, in front.
    void declare(toolui::Ui& ui, const ReportsHost& host);
    // Once a turn while the panel is in sight: takes what the threads finished and starts what is due.
    // True: something to draw changed.
    bool poll(const ReportsHost& host);
    // In how many seconds it has something to do again; < 0: not on its own (a thread that ends wakes the app).
    double wake_after(const ReportsHost& host) const;
    void hidden() { seen_ = false; }  // out of sight: what is on disk is read again when it comes back
    // Shows a tab: "sessions" or "reviews". `select`: the session or the review to show on it.
    void open(const std::string& tab, const std::string& select = {});
    void sessions_changed() { sessionsStale_ = true; }
    void reviews_changed(const std::string& select = {}) {  // one was saved, or a run of them ended
        reviewsStale_ = true;
        if (!select.empty()) reviewPicked_ = select;
    }
    // "Attach last play session" (the AI panel): the session to attach is looked for and read off this thread, in
    // sight or not. An answer comes once.
    struct Latest {
        std::optional<SessionReport> report;  // none: there is no session yet
        bool fellBack = false;                // the bot's, because there is none of the person's
    };
    void attach_latest(const std::filesystem::path& folder);
    std::optional<Latest> take_latest();
    void close_project() {  // nothing of it is shown or acted on again
        latestJob_.cancel();
        forget_project();
    }
    void forget_project();
    bool busy() const;  // a thread still works, or a picture is still to come
    // How the pictures become textures and are let go of. `limits`: of an image being decoded.
    void set_pictures(FileThumbnails::Textures textures, ImportLimits limits);
    void release_pictures() { thumbs_.clear(); }

    const std::string& tab() const { return tab_; }
    const std::vector<PlaySessionRow>& sessions() const { return sessionRows_; }
    const std::string& picked() const { return picked_; }
    void pick(const std::string& name);
    const SessionReport* report() const;  // of the picked session, once read
    const SessionReport* pinned() const { return pinned_ ? &*pinned_ : nullptr; }
    void pin();
    void unpin() { pinned_.reset(); }
    void ask_delete();  // the picked session: asks first
    const std::string& asking() const { return asking_; }
    const std::vector<ai::Review>& reviews() const { return reviews_; }
    const ai::Review* review() const;  // the one shown
    // The nodes of the last build, by what an autotest and an agent call them.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }

private:
    struct Deleted {
        std::string name, error;
    };
    void declare_sessions(toolui::Ui& ui, const ReportsHost& host);
    void declare_bot(toolui::Ui& ui, const ReportsHost& host);
    void declare_list(toolui::Ui& ui, const ReportsHost& host, bool stacked, float listWidth);
    void declare_report(toolui::Ui& ui, const ReportsHost& host);
    void declare_actions(toolui::Ui& ui, const ReportsHost& host, const SessionReport& r);
    void declare_compare(toolui::Ui& ui, const SessionReport& r);
    void declare_marks(toolui::Ui& ui, const ReportsHost& host, const SessionReport& r);
    void declare_picture(toolui::Ui& ui, std::string_view key, const std::string& session, const std::string& file,
                         const toolui::Text& name);
    void declare_question(toolui::Ui& ui, const ReportsHost& host);
    void declare_reviews(toolui::Ui& ui, const ReportsHost& host);
    void declare_review(toolui::Ui& ui, const ReportsHost& host, const ai::Review& r);
    void later(std::function<void()> act) { later_.push_back(std::move(act)); }
    void node(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }

    std::filesystem::path folder_;
    std::string project_, tab_ = "sessions";
    bool seen_ = false, sessionsStale_ = true, reviewsStale_ = true, listed_ = false, reviewsListed_ = false;

    std::vector<PlaySessionRow> sessionRows_;
    ReportRows sessionList_, reviewList_;
    toolui::Selection sessionSelection_, reviewSelection_;
    std::string picked_, loading_;  // the session shown, and the one being read
    std::optional<SessionReport> report_, pinned_;
    bool reportStale_ = false;
    std::string asking_;  // the session whose removal is asked about
    PerfRows compare_;
    bool namesSet_ = false;  // the tips of the rows are in the editor's language
    std::uint64_t namesLanguage_ = 0;
    std::string byAi_, byYou_, kindArt_, kindGame_;

    std::vector<ai::Review> reviews_;
    std::string reviewPicked_;
    toolui::TextEditor text_;
    std::string textOf_;

    struct Listed {
        std::vector<PlaySessionRow> rows;
        ReportRows::Prepared shown;  // the same, as the list shows them
        std::string error;           // it could not be read
    };
    BackgroundJob<Listed> listJob_;
    BackgroundJob<SessionReport> reportJob_;
    BackgroundJob<Deleted> deleteJob_;
    BackgroundJob<std::vector<ai::Review>> reviewsJob_;
    BackgroundJob<Latest> latestJob_;

    FileThumbnails thumbs_;
    FileThumbnails::Textures textures_;
    ImportLimits limits_;

    std::vector<std::function<void()>> later_;  // what was pressed, done when the build is over
    std::vector<std::pair<std::string, std::string>> nodes_;
};

}  // namespace fa::editor
