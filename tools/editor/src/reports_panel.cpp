// The Reports panel (reports_panel.h).
#include "reports_panel.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <fstream>

#include "auto_play_job.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Space;
using toolui::Ui;
using toolui::operator""_k;

namespace {

constexpr float kRow = 26.0f;  // of a table's row, about
constexpr float kListWide = 280.0f, kListNarrow = 180.0f, kReviewsNarrow = 140.0f;

// The list stands over the report in a panel that is narrow and tall; otherwise beside it, and in a narrow one with less
// than half of the width, so that a short dock still shows the report and its buttons.
struct Split {
    bool stacked = false;
    float listWidth = kListWide;
};

Split split_for(const Rect& body, float scale) {
    Split out;
    if (body.w <= 0.0f) return out;
    const double w = static_cast<double>(body.w / scale), h = static_cast<double>(body.h / scale);
    if (w >= ReportsPanel::kNarrow) return out;
    out.stacked = h >= ReportsPanel::kStackedHeight;
    out.listWidth = static_cast<float>(std::clamp(w * 0.42, 100.0, static_cast<double>(kListWide)));
    return out;
}

// Words on as many lines as they take.
void say(Ui& ui, std::string_view key, const toolui::Text& text, toolui::ColorRole ink = toolui::ColorRole::Text,
         std::optional<toolui::Icon> icon = std::nullopt) {
    toolui::NodeDesc line;
    line.role = toolui::Role::Text;
    line.name = line.text = text;
    line.look.wrap = true;
    line.decor.ink = ink;
    line.decor.icon = icon;
    ui.leaf(key, line);
}

toolui::Layout wrapping_row() {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.gap = Space::X4;
    row.align = toolui::Align::Center;
    row.wrap = true;
    row.shrink = 0.0f;
    return row;
}

toolui::Layout filling(toolui::Direction direction) {
    toolui::Layout l;
    l.direction = direction;
    l.grow = 1.0f;
    l.minWidth = l.minHeight = 0.0f;
    l.gap = Space::X8;
    return l;
}

toolui::ButtonProps button_props(const toolui::Text& name, const toolui::Text& tip = {}) {
    toolui::ButtonProps p;
    p.name = name;
    p.tooltip = tip;
    return p;
}

std::string score_text(double score) {
    if (score < 0.0) return "-";
    char out[16];
    std::snprintf(out, sizeof out, "%.1f", std::min(score, 999.0));
    return out;
}

// The name of a row of the comparison (play_sessions_model.h, compare_sessions).
toolui::Text compare_name(const std::string& what) {
    static const std::pair<std::string_view, toolui::Text> kNames[] = {
        {"played", "editor.reports.compare.played"_k},     {"scene", "editor.reports.compare.scene"_k},
        {"duration", "editor.reports.compare.duration"_k}, {"ended", "editor.reports.compare.ended"_k},
        {"score", "editor.reports.compare.score"_k},       {"marks", "editor.reports.compare.marks"_k},
        {"logs", "editor.reports.compare.logs"_k},         {"stages", "editor.reports.compare.stages"_k},
        {"frames", "editor.reports.compare.frames"_k},     {"avgMs", "editor.reports.compare.avgMs"_k},
        {"p95Ms", "editor.reports.compare.p95Ms"_k},       {"maxMs", "editor.reports.compare.maxMs"_k},
        {"over16", "editor.reports.compare.over16"_k},     {"over33", "editor.reports.compare.over33"_k}};
    for (const auto& [key, name] : kNames)
        if (key == what) return name;
    return literal_text(what);
}

// A picture a session names, as it may be read: a file of its folder, never a way out of it.
bool is_session_picture(const std::string& file) {
    if (file.empty() || file.front() == '/' || file.find_first_of("\\:") != std::string::npos) return false;
    return file.find("..") == std::string::npos;
}

}  // namespace

ReportRows::Prepared ReportRows::prepare(std::vector<Row> rows) {
    Prepared out;
    out.index.reserve(rows.size());
    for (std::size_t i = 0; i < rows.size(); ++i) out.index.emplace(rows[i].key, i);
    out.rows = std::move(rows);
    return out;
}

void ReportRows::set(Prepared next) {
    const bool same = next.rows.size() == rows_.size() &&
                      std::equal(next.rows.begin(), next.rows.end(), rows_.begin(), [](const Row& a, const Row& b) {
                          return a.key == b.key && a.text == b.text && a.tip == b.tip;
                      });
    if (same) return;
    rows_ = std::move(next.rows);
    index_ = std::move(next.index);
    ++revision_;
}

std::optional<std::size_t> ReportRows::index_of(std::string_view key) const {
    const auto at = index_.find(std::string(key));
    return at == index_.end() ? std::nullopt : std::optional<std::size_t>(at->second);
}

void ReportsPanel::set_pictures(FileThumbnails::Textures textures, ImportLimits limits) {
    textures_ = std::move(textures);
    limits_ = limits;
    folder_.clear();  // the next poll sets the reader of this project
}

void ReportsPanel::forget_project() {
    listJob_.cancel();
    reportJob_.cancel();
    deleteJob_.cancel();
    reviewsJob_.cancel();
    thumbs_.clear();
    sessionRows_.clear();
    sessionList_.set(ReportRows::Prepared{});
    reviewList_.set(ReportRows::Prepared{});
    sessionSelection_.clear();
    reviewSelection_.clear();
    picked_.clear();
    loading_.clear();
    report_.reset();
    pinned_.reset();
    asking_.clear();
    reviews_.clear();
    reviewPicked_.clear();
    textOf_.clear();
    listed_ = reviewsListed_ = reportStale_ = false;
    sessionsStale_ = reviewsStale_ = true;
    project_.clear();
}

void ReportsPanel::open(const std::string& tab, const std::string& select) {
    tab_ = tab == "reviews" ? "reviews" : "sessions";
    sessionsStale_ = true;
    reviewsStale_ = true;
    if (select.empty()) return;
    if (tab_ == "reviews")
        reviewPicked_ = select;
    else
        pick(select);
}

void ReportsPanel::pick(const std::string& name) {
    picked_ = name;
    if (name.empty())
        sessionSelection_.clear();
    else
        sessionSelection_.select(name);
}

const SessionReport* ReportsPanel::report() const { return report_ && report_->name == picked_ ? &*report_ : nullptr; }

const ai::Review* ReportsPanel::review() const {
    for (const ai::Review& r : reviews_)
        if (r.id == reviewPicked_) return &r;
    return reviews_.empty() ? nullptr : &reviews_.front();
}

void ReportsPanel::pin() {
    if (const SessionReport* r = report(); r && r->error.empty()) pinned_ = *r;
}

void ReportsPanel::ask_delete() {
    if (!picked_.empty() && !deleteJob_.valid()) asking_ = picked_;
}

bool ReportsPanel::busy() const {
    return listJob_.valid() || reportJob_.valid() || deleteJob_.valid() || reviewsJob_.valid() || latestJob_.valid() ||
           thumbs_.busy();
}

void ReportsPanel::attach_latest(const std::filesystem::path& folder) {
    latestJob_.start("reports: latest session", [folder](const std::atomic<bool>& cancel) {
        Latest out;
        try {
            const std::vector<PlaySessionRow> rows = read_play_sessions(folder, kPlaySessionRows, &cancel);
            if (const PlaySessionRow* row = session_to_attach(rows, out.fellBack))
                out.report = read_session_report(folder, row->name);
        } catch (const std::exception& e) {
            SessionReport failed;
            failed.error = e.what();
            out.report = std::move(failed);
        }
        return out;
    });
}

std::optional<ReportsPanel::Latest> ReportsPanel::take_latest() {
    if (!latestJob_.ready()) return std::nullopt;
    return latestJob_.take();
}

double ReportsPanel::wake_after(const ReportsHost& host) const {
    return host.running && tab_ == "sessions" ? 0.5 : -1.0;  // the seconds the bot has been playing
}

bool ReportsPanel::poll(const ReportsHost& host) {
    bool changed = false;
    if (host.sessions != folder_ || host.project != project_) {
        forget_project();
        folder_ = host.sessions;
        project_ = host.project;
        if (textures_.make) {
            thumbs_.set_functions(textures_, [root = folder_, limits = limits_](const std::string& path) {
                std::error_code ec;
                const std::filesystem::path file = root / fs::path_from_utf8(path);
                const std::uintmax_t size = std::filesystem::file_size(file, ec);
                if (ec || size == 0 || size > kPictureBytes) return Image{};
                std::ifstream in(file, std::ios::binary);
                std::vector<std::uint8_t> bytes(static_cast<std::size_t>(size));
                if (!in.read(reinterpret_cast<char*>(bytes.data()), std::streamsize(bytes.size()))) return Image{};
                Result<Image> image = decode_image(bytes.data(), bytes.size(), limits, path);
                return image ? std::move(*image) : Image{};
            });
        }
        changed = true;
    }
    if (!seen_) {  // back in sight: what is on disk may have changed
        seen_ = true;
        sessionsStale_ = reviewsStale_ = true;
    }
    if (listJob_.ready()) {
        Listed got = listJob_.take();
        listed_ = true;
        if (got.error.empty()) {
            sessionRows_ = std::move(got.rows);
            sessionList_.set(std::move(got.shown));
        } else if (host.notify) {  // the rows it had stay
            host.notify(toolui::Text("editor.reports.say.thePlaySessionsCouldNot"_k, Json{{"error", got.error}}), 2);
        }
        if (!picked_.empty() && !sessionList_.index_of(picked_)) pick("");
        if (picked_.empty() && !sessionRows_.empty()) pick(sessionRows_.front().name);
        reportStale_ = true;
        changed = true;
    }
    if (reportJob_.ready()) {
        SessionReport got = reportJob_.take();
        loading_.clear();
        if (got.name == picked_) report_ = std::move(got);
        changed = true;
    }
    if (deleteJob_.ready()) {
        const Deleted got = deleteJob_.take();
        if (!got.error.empty()) {
            if (host.notify) host.notify(toolui::literal_text(got.error), 2);
        } else {
            if (pinned_ && pinned_->name == got.name) pinned_.reset();
            if (picked_ == got.name) {  // the one that stood after it takes its place
                const std::optional<std::size_t> at = sessionList_.index_of(got.name);
                std::string next;
                if (at && *at + 1 < sessionList_.count())
                    next = sessionList_.key(*at + 1);
                else if (at && *at > 0)
                    next = sessionList_.key(*at - 1);
                pick(next);
            }
        }
        sessionsStale_ = true;
        changed = true;
    }
    if (reviewsJob_.ready()) {
        reviews_ = reviewsJob_.take();
        reviewsListed_ = true;
        std::vector<ReportRows::Row> rows;
        rows.reserve(reviews_.size());
        for (const ai::Review& r : reviews_)
            rows.push_back({r.id,
                            r.time + "  " + (r.role == "artCritic" ? kindArt_ : kindGame_) + "  " +
                                score_text(r.score) + "  " + r.persona + "  " + r.gameVersion,
                            {}});
        reviewList_.set(std::move(rows));
        if (const ai::Review* r = review()) {
            reviewPicked_ = r->id;
            reviewSelection_.select(r->id);
        }
        textOf_.clear();
        changed = true;
    }
    changed = thumbs_.pump() || changed;
    if (folder_.empty()) return changed;

    if (tab_ == "sessions") {
        if (sessionsStale_ && namesSet_) {
            sessionsStale_ = false;
            listJob_.start("reports: sessions",
                           [folder = folder_, byAi = byAi_, byYou = byYou_](const std::atomic<bool>& cancel) {
                               Listed out;
                               try {
                                   out.rows = read_play_sessions(folder, kReportSessions, &cancel);
                                   std::vector<ReportRows::Row> shown;
                                   shown.reserve(out.rows.size());
                                   for (const PlaySessionRow& row : out.rows) {
                                       std::string tip = row.isAuto ? byAi : byYou;
                                       if (!row.scene.empty()) tip += "\n" + row.scene;
                                       shown.push_back({row.name, play_session_label(row), std::move(tip)});
                                   }
                                   out.shown = ReportRows::prepare(std::move(shown));
                               } catch (const std::exception& e) {
                                   out = {};
                                   out.error = e.what();
                               }
                               return out;
                           });
            changed = true;
        }
        const bool have = report_ && report_->name == picked_;
        if (!picked_.empty() && (listed_ || !listJob_.valid()) && (reportStale_ || (!have && loading_ != picked_))) {
            reportStale_ = false;
            loading_ = picked_;
            reportJob_.start("reports: session", [folder = folder_, name = picked_](const std::atomic<bool>&) {
                try {
                    return read_session_report(folder, name);
                } catch (const std::exception& e) {
                    SessionReport r;
                    r.name = r.row.name = name;
                    r.error = r.row.error = e.what();
                    return r;
                }
            });
            changed = true;
        }
    } else if (reviewsStale_) {
        reviewsStale_ = false;
        reviewsJob_.start("reports: reviews", [project = project_](const std::atomic<bool>&) {
            try {
                return ai::list_reviews(project, {}, 50);
            } catch (const std::exception&) {
                return std::vector<ai::Review>{};
            }
        });
        changed = true;
    }
    return changed;
}

void ReportsPanel::declare(Ui& ui, const ReportsHost& host) {
    nodes_.clear();
    later_.clear();
    if (namesLanguage_ != ui.strings().generation() || !namesSet_) {  // the rows say these: listed again with them
        namesLanguage_ = ui.strings().generation();
        namesSet_ = true;
        byAi_ = ui.strings().resolve("editor.reports.byAi"_k);
        byYou_ = ui.strings().resolve("editor.reports.byYou"_k);
        kindArt_ = ui.strings().resolve("editor.reports.kindArt"_k);
        kindGame_ = ui.strings().resolve("editor.reports.kindGame"_k);
        sessionsStale_ = reviewsStale_ = true;
        ui.invalidate();
    }

    toolui::Layout root = filling(toolui::Direction::Column);
    root.gap = Space::X4;
    root.paddingX = root.paddingY = Space::X8;
    ui.column("reports", root, "editor.reports.title"_k);

    static constexpr const char* kTabs[] = {"sessions", "reviews"};
    const toolui::TabItem items[] = {{kTabs[0], "editor.reports.sessions"_k}, {kTabs[1], "editor.reports.reviews"_k}};
    const std::string strip = ui.child_id("tabs");
    toolui::TabsProps tabs;
    tabs.name = "editor.reports.tabs"_k;
    tabs.tabs = items;
    tabs.value = tab_;
    for (const char* key : kTabs) node(std::string("rep:tab:") + key, strip + "/strip/tab:" + key);
    if (const toolui::TabsResult r = toolui::tabs(ui, "tabs", tabs); r.value != tab_) {
        open(r.value);
        ui.invalidate();
    }

    if (folder_.empty()) {
        say(ui, "noProject", "editor.reports.noProject"_k, toolui::ColorRole::TextDim);
    } else if (tab_ == "sessions") {
        declare_sessions(ui, host);
    } else {
        declare_reviews(ui, host);
    }
    ui.close();
    declare_question(ui, host);

    if (!later_.empty()) {  // what was pressed: done when everything is declared
        std::vector<std::function<void()>> pressed;
        pressed.swap(later_);
        for (const std::function<void()>& act : pressed) act();
        ui.invalidate();
    }
}

void ReportsPanel::declare_sessions(Ui& ui, const ReportsHost& host) {
    declare_bot(ui, host);
    const std::string body = ui.child_id("body");
    const Split split = split_for(ui.last_rect(body), ui.scale());
    ui.open("body",
            toolui::NodeDesc{.layout = filling(split.stacked ? toolui::Direction::Column : toolui::Direction::Row)});
    declare_list(ui, host, split.stacked, split.listWidth);
    declare_report(ui, host);
    ui.close();
    const Rect now = ui.last_rect(body);
    if (now.w <= 0.0f) ui.invalidate();  // its width is known at the next build
}

void ReportsPanel::declare_bot(Ui& ui, const ReportsHost& host) {
    ui.open("bot", toolui::NodeDesc{.layout = wrapping_row()});

    toolui::ButtonProps run = button_props("editor.reports.run"_k, "editor.reports.runTip"_k);
    run.enabled = !host.running && host.editing;
    run.reason = !host.editing ? toolui::Text("editor.reports.stopFirst"_k) : toolui::Text("editor.reports.going"_k);
    node("rep:run", ui.child_id("run"));
    if (toolui::button(ui, "run", run).clicked && host.run) later(host.run);

    if (host.seconds) {
        toolui::NumberFieldProps seconds;
        seconds.name = "editor.reports.seconds"_k;
        seconds.value = *host.seconds;
        seconds.min = kAutoPlayMinSeconds;
        seconds.max = kAutoPlayMaxSeconds;
        seconds.step = 1.0;
        seconds.decimals = 0;
        seconds.unit = "s";
        seconds.tooltip =
            toolui::Text("editor.reports.secondsTip"_k, Json::object({{"min", static_cast<int>(kAutoPlayMinSeconds)},
                                                                      {"max", static_cast<int>(kAutoPlayMaxSeconds)}}));
        seconds.enabled = !host.running;
        seconds.reason = "editor.reports.going"_k;
        seconds.layout.width = 80.0f;
        node("rep:seconds", ui.child_id("seconds"));
        if (const toolui::NumberFieldResult r = toolui::number_field(ui, "seconds", seconds); r.changed)
            *host.seconds = std::clamp(r.value, kAutoPlayMinSeconds, kAutoPlayMaxSeconds);
    }
    if (host.pictures) {
        toolui::CheckboxProps pictures;
        pictures.name = "editor.reports.pictures"_k;
        pictures.tooltip = "editor.reports.picturesTip"_k;
        pictures.value = *host.pictures ? toolui::CheckState::On : toolui::CheckState::Off;
        pictures.enabled = !host.running;
        pictures.reason = "editor.reports.going"_k;
        node("rep:pictures", ui.child_id("pictures"));
        if (const toolui::CheckResult r = toolui::checkbox(ui, "pictures", pictures); r.changed)
            *host.pictures = r.checked;
    }
    if (host.running) {
        toolui::ButtonProps cancel = button_props(host.cancelling ? toolui::Text("editor.reports.cancelling"_k)
                                                                  : toolui::Text("editor.reports.cancel"_k),
                                                  "editor.reports.cancelTip"_k);
        cancel.enabled = !host.cancelling;
        cancel.reason = "editor.reports.cancelling"_k;
        node("rep:cancel", ui.child_id("cancel"));
        if (toolui::button(ui, "cancel", cancel).clicked && host.cancel) later(host.cancel);
    }
    ui.close();

    if (host.running) {
        node("rep:running", ui.child_id("running"));
        say(ui, "running",
            toolui::Text("editor.reports.playing"_k,
                         Json::object({{"seconds", static_cast<i64>(std::clamp(host.elapsed, 0.0, 1e9))}})),
            toolui::ColorRole::TextDim);
        if (!host.progress.empty()) say(ui, "progress", literal_text(host.progress), toolui::ColorRole::TextDim);
    } else if (!host.failed.empty()) {
        node("rep:error", ui.child_id("error"));
        say(ui, "error", toolui::Text("editor.reports.failed"_k, Json::object({{"error", host.failed}})),
            toolui::ColorRole::Danger);
        if (!host.hint.empty()) say(ui, "hint", literal_text(host.hint), toolui::ColorRole::TextDim);
    } else if (!host.editing) {
        say(ui, "notEdit", "editor.reports.notEdit"_k, toolui::ColorRole::TextDim);
    }
}

void ReportsPanel::declare_list(Ui& ui, const ReportsHost& host, bool stacked, float listWidth) {
    toolui::Layout column;
    column.gap = Space::X4;
    column.minWidth = column.minHeight = 0.0f;
    if (stacked)
        column.height = kListNarrow;
    else
        column.width = listWidth;
    column.shrink = 0.0f;
    ui.column("sessionColumn", column);

    ui.open("head", toolui::NodeDesc{.layout = wrapping_row()});
    node("rep:refresh", ui.child_id("refresh"));
    if (toolui::button(ui, "refresh", button_props("editor.reports.refresh"_k, "editor.reports.refreshTip"_k))
            .clicked) {
        sessionsStale_ = true;
        ui.invalidate();
    }
    node("rep:count", ui.child_id("count"));
    say(ui, "count",
        listed_ ? toolui::Text("editor.reports.count"_k, Json::object({{"count", sessionRows_.size()}}))
                : toolui::Text("editor.reports.reading"_k),
        toolui::ColorRole::TextDim);
    ui.close();

    if (listed_ && sessionRows_.empty()) {
        toolui::EmptyStateProps empty;
        empty.name = "editor.reports.none"_k;
        empty.hint = "editor.reports.noneHint"_k;
        node("rep:none", ui.child_id("none"));
        toolui::empty_state(ui, "none", empty);
    } else {
        toolui::ListProps list;
        list.name = "editor.reports.sessions"_k;
        list.model = &sessionList_;
        list.selection = &sessionSelection_;
        list.multiple = false;
        list.panelKeys = true;  // a press on a row gives it the arrows and Delete
        list.layout.grow = 1.0f;
        list.layout.minHeight = 0.0f;
        const std::string view = ui.child_id("sessions");
        node("rep:list", view);
        const toolui::ListResult r = toolui::list(ui, "sessions", list);
        for (std::size_t i = r.first; i < r.first + r.declared && i < sessionList_.count(); ++i)
            node("rep:row:" + sessionList_.key(i), toolui::view_row_id(view, sessionList_.key(i)));
        if (!sessionSelection_.cursor.empty() && sessionSelection_.cursor != picked_ &&
            sessionList_.index_of(sessionSelection_.cursor)) {
            picked_ = sessionSelection_.cursor;
            ui.invalidate();
        }
        if (!r.remove.empty()) {
            ask_delete();
            ui.invalidate();
        }
    }
    ui.close();
    (void)host;
}

void ReportsPanel::declare_report(Ui& ui, const ReportsHost& host) {
    toolui::ScrollAreaProps area;
    area.name = "editor.reports.report"_k;
    area.layout = filling(toolui::Direction::Column);
    area.layout.gap = Space::X4;
    toolui::scroll_area_begin(ui, "report", area);
    const SessionReport* r = report();
    if (picked_.empty()) {
        say(ui, "pick", "editor.reports.pick"_k, toolui::ColorRole::TextDim);
    } else if (!r) {
        say(ui, "wait", "editor.reports.readingOne"_k, toolui::ColorRole::TextDim);
    } else if (!r->error.empty()) {
        node("rep:cannot", ui.child_id("cannot"));
        say(ui, "cannot", toolui::Text("editor.reports.cannotRead"_k, Json::object({{"error", r->error}})),
            toolui::ColorRole::Danger);
        ui.open("actions", toolui::NodeDesc{.layout = wrapping_row()});
        toolui::ButtonProps remove = button_props("editor.reports.delete"_k, "editor.reports.deleteTip"_k);
        remove.style = toolui::ButtonStyle::Danger;
        node("rep:delete", ui.child_id("delete"));
        if (toolui::button(ui, "delete", remove).clicked) {
            ask_delete();
            ui.invalidate();
        }
        ui.close();
    } else {
        say(ui, "by", r->row.isAuto ? toolui::Text("editor.reports.byAi"_k) : toolui::Text("editor.reports.byYou"_k));
        say(ui, "name", literal_text(r->name), toolui::ColorRole::TextDim);
        declare_actions(ui, host, *r);
        declare_compare(ui, *r);
        if (r->row.isAuto) {
            node("rep:ended", ui.child_id("ended"));
            say(ui, "ended",
                toolui::Text("editor.reports.ended"_k,
                             Json::object({{"words", play_session_ended_words(r->row.ended)}})));
            if (!r->endedWhy.empty()) say(ui, "why", literal_text(r->endedWhy), toolui::ColorRole::TextDim);
            if (!r->score.empty())
                say(ui, "score", toolui::Text("editor.reports.scored"_k, Json::object({{"score", r->score}})));
            for (std::size_t i = 0; i < r->notes.size(); ++i)
                say(ui, "note" + std::to_string(i), literal_text(r->notes[i]), toolui::ColorRole::Text,
                    toolui::Icon::Warning);
        }
        toolui::LabelProps summary;
        summary.text = literal_text(r->summary);
        summary.wrap = true;
        summary.selectable = true;
        summary.layout.shrink = 0.0f;
        node("rep:summary", ui.child_id("summary"));
        toolui::label(ui, "summary", summary);

        if (r->row.isAuto && !r->stages.empty()) {
            say(ui, "stagesHead", "editor.reports.stages"_k);
            for (std::size_t i = 0; i < r->stages.size(); ++i)
                say(ui, "stage" + std::to_string(i),
                    toolui::Text("editor.reports.stage"_k,
                                 Json::object({{"n", i + 1},
                                               {"name", r->stages[i].name},
                                               {"time", std::format("{:.1f}", r->stages[i].time)}})),
                    toolui::ColorRole::TextDim);
            if (r->stagesAll > r->stages.size())
                say(ui, "moreStages",
                    toolui::Text("editor.reports.moreStages"_k,
                                 Json::object({{"count", r->stagesAll - r->stages.size()}})),
                    toolui::ColorRole::TextDim);
        }
        declare_marks(ui, host, *r);
        if (!r->endScreenshot.empty()) {
            say(ui, "lastHead", "editor.reports.lastFrame"_k);
            declare_picture(ui, "last", r->name, r->endScreenshot, "editor.reports.lastFrame"_k);
        }
    }
    toolui::scroll_area_end(ui);
    thumbs_.end_build();
    if (thumbs_.pump()) ui.invalidate();  // what this build asked for is read now, not a frame later
}

void ReportsPanel::declare_actions(Ui& ui, const ReportsHost& host, const SessionReport& r) {
    ui.open("actions", toolui::NodeDesc{.layout = wrapping_row()});

    toolui::ButtonProps open = button_props("editor.reports.open"_k, "editor.reports.openTip"_k);
    open.enabled = !r.row.scene.empty();
    open.reason = "editor.reports.noScene"_k;
    node("rep:open", ui.child_id("open"));
    if (toolui::button(ui, "open", open).clicked && host.openPlace)
        later([act = host.openPlace, scene = r.row.scene] { act(scene, {}); });

    node("rep:attach", ui.child_id("attach"));
    if (toolui::button(ui, "attach", button_props("editor.reports.attach"_k, "editor.reports.attachTip"_k)).clicked &&
        host.attach)
        later([act = host.attach, report = r] { act(report); });

    if (!r.replay.empty()) {
        node("rep:replay", ui.child_id("replay"));
        if (toolui::button(ui, "replay", button_props("editor.reports.replay"_k, "editor.reports.replayTip"_k))
                .clicked) {
            ui.clipboard().set(r.replay);
            if (host.notify) host.notify(toolui::literal_text(ui.strings().resolve("editor.reports.copied"_k)), 0);
        }
    }
    if (pinned_) {
        node("rep:unpin", ui.child_id("unpin"));
        if (toolui::button(ui, "unpin", button_props("editor.reports.unpin"_k)).clicked) {
            unpin();
            ui.invalidate();
        }
    } else {
        node("rep:pin", ui.child_id("pin"));
        if (toolui::button(ui, "pin", button_props("editor.reports.pin"_k, "editor.reports.pinTip"_k)).clicked) {
            pin();
            ui.invalidate();
        }
    }
    toolui::ButtonProps remove = button_props("editor.reports.delete"_k, "editor.reports.deleteTip"_k);
    remove.style = toolui::ButtonStyle::Danger;
    remove.enabled = !deleteJob_.valid();
    remove.reason = "editor.reports.deleting"_k;
    node("rep:delete", ui.child_id("delete"));
    if (toolui::button(ui, "delete", remove).clicked) {
        ask_delete();
        ui.invalidate();
    }
    ui.close();
}

void ReportsPanel::declare_compare(Ui& ui, const SessionReport& r) {
    if (!pinned_) return;
    if (pinned_->name == r.name) {
        node("rep:compareSame", ui.child_id("compareSame"));
        say(ui, "compareSame", "editor.reports.compareSame"_k, toolui::ColorRole::TextDim);
        return;
    }
    std::vector<PerfRows::Row> rows;
    for (const SessionCompare& c : compare_sessions(r, *pinned_)) {
        PerfRows::Row row;
        row.key = c.what;
        row.cells = {ui.strings().resolve(compare_name(c.what)), c.first, c.second};
        rows.push_back(std::move(row));
    }
    compare_.columns = {"what", "this", "kept"};
    compare_.set(std::move(rows));
    say(ui, "compareHead",
        toolui::Text("editor.reports.compareHead"_k, Json::object({{"first", r.name}, {"second", pinned_->name}})));
    toolui::TableProps table;
    table.name = "editor.reports.compareName"_k;
    table.model = &compare_;
    const auto column = [](const char* key, toolui::Text name, float width) {
        toolui::TableColumn c;
        c.key = key;
        c.name = std::move(name);
        c.width = width;
        c.sortable = false;
        return c;
    };
    table.columns = {column("what", "editor.reports.colWhat"_k, 150.0f),
                     column("this", "editor.reports.colThis"_k, 130.0f),
                     column("kept", "editor.reports.colKept"_k, 130.0f)};
    table.multiple = false;
    table.panelKeys = true;
    table.layout.height = kRow * static_cast<float>(compare_.count() + 1) + 4.0f;
    table.layout.shrink = 0.0f;
    node("rep:compare", ui.child_id("compare"));
    toolui::table(ui, "compare", table);
}

void ReportsPanel::declare_marks(Ui& ui, const ReportsHost& host, const SessionReport& r) {
    if (r.marks.empty()) return;
    say(ui, "marksHead",
        r.row.isAuto ? toolui::Text("editor.reports.problems"_k) : toolui::Text("editor.reports.marks"_k));
    for (std::size_t i = 0; i < r.marks.size(); ++i) {
        const SessionMark& m = r.marks[i];
        const std::string n = std::to_string(i);
        ui.open("mark" + n, toolui::NodeDesc{.layout = toolui::Layout{.shrink = 0.0f, .gap = Space::X4}});
        say(ui, "title",
            toolui::Text("editor.reports.mark"_k,
                         Json::object({{"n", m.number}, {"kind", m.kind}, {"time", std::format("{:.1f}", m.time)}})));
        say(ui, "text", literal_text(m.note));
        if (!m.replayable) say(ui, "notReplayable", "editor.reports.notReplayable"_k, toolui::ColorRole::TextDim);
        if (!m.screenshot.empty())
            declare_picture(ui, "picture", r.name, m.screenshot,
                            toolui::Text("editor.reports.picture"_k, Json::object({{"n", m.number}})));
        toolui::ButtonProps place = button_props("editor.reports.open"_k, "editor.reports.openMarkTip"_k);
        place.enabled = !m.scene.empty();
        place.reason = "editor.reports.noScene"_k;
        place.layout.alignSelf = toolui::Align::Start;
        node("rep:open:" + n, ui.child_id("open"));
        if (toolui::button(ui, "open", place).clicked && host.openPlace)
            later([act = host.openPlace, scene = m.scene, entity = m.entity] { act(scene, entity); });
        ui.close();
    }
    if (static_cast<std::size_t>(std::max(0, r.row.marks)) > r.marks.size())
        say(ui, "moreMarks",
            toolui::Text("editor.reports.moreMarks"_k,
                         Json::object({{"count", static_cast<std::size_t>(r.row.marks) - r.marks.size()}})),
            toolui::ColorRole::TextDim);
}

void ReportsPanel::declare_picture(Ui& ui, std::string_view key, const std::string& session, const std::string& file,
                                   const toolui::Text& name) {
    if (!is_session_picture(file)) return;
    toolui::PictureProps picture;
    picture.name = name;
    float width = kPictureWidth, height = kPictureHeight;
    const int side = static_cast<int>(std::clamp(kPictureWidth * ui.scale(), 16.0f, 1024.0f));
    // With nothing to make textures with, nothing is asked for: it could never arrive.
    const ThumbnailPicture* t = textures_.make ? thumbs_.get(session + "/" + file, 1, side) : nullptr;
    if (t && t->width > 0 && t->height > 0) {
        picture.view = t->view;
        picture.size = Vec2{static_cast<float>(t->width), static_cast<float>(t->height)};
        const float fit = std::min(kPictureWidth / picture.size.x, kPictureHeight / picture.size.y);
        width = picture.size.x * fit;
        height = picture.size.y * fit;
    } else {
        picture.size = Vec2{kPictureWidth, kPictureHeight};
    }
    picture.layout.width = width;
    picture.layout.height = height;
    picture.layout.shrink = 0.0f;
    picture.layout.alignSelf = toolui::Align::Start;
    toolui::picture(ui, key, picture);
}

void ReportsPanel::declare_question(Ui& ui, const ReportsHost& host) {
    if (asking_.empty()) return;
    toolui::DialogProps props;
    props.title = "editor.reports.askTitle"_k;
    props.message = toolui::Text("editor.reports.askBody"_k, Json::object({{"name", asking_}}));
    props.buttons = {{"cancel", "editor.reports.cancel"_k, false, true},
                     {"delete", "editor.reports.askDelete"_k, false, false, true}};
    toolui::DialogResult result = toolui::dialog_begin(ui, "reportsAsk", props);
    toolui::dialog_end(ui, props, result);
    if (result.node != toolui::kNoNode) {
        const auto nodes = ui.nodes();
        for (std::size_t i = static_cast<std::size_t>(result.node); i < nodes.size(); ++i) {
            // Each name in full: the rules of what only the person may press are checked against them.
            if (nodes[i].id.ends_with("/buttons/cancel")) node("rep:ask:cancel", std::string(nodes[i].id));
            if (nodes[i].id.ends_with("/buttons/delete")) node("rep:ask:delete", std::string(nodes[i].id));
        }
    }
    if (result.chosen.empty()) return;
    if (result.chosen == "delete") {
        deleteJob_.start("reports: delete", [folder = folder_, name = asking_](const std::atomic<bool>&) {
            try {
                return Deleted{name, delete_play_session(folder, name)};
            } catch (const std::exception& e) {
                return Deleted{name, e.what()};
            }
        });
    }
    asking_.clear();
    ui.wake_in(0.0);
    (void)host;
}

void ReportsPanel::declare_reviews(Ui& ui, const ReportsHost& host) {
    if (!reviewsListed_) {
        say(ui, "wait", "editor.reports.readingReviews"_k, toolui::ColorRole::TextDim);
        return;
    }
    const ai::Review* chosen = review();
    if (!chosen) {
        node("rep:noReviews", ui.child_id("empty"));
        say(ui, "empty", "editor.reports.noReviews"_k, toolui::ColorRole::TextDim);
        return;
    }
    const std::string body = ui.child_id("reviewBody");
    const Split split = split_for(ui.last_rect(body), ui.scale());
    ui.open("reviewBody",
            toolui::NodeDesc{.layout = filling(split.stacked ? toolui::Direction::Column : toolui::Direction::Row)});

    toolui::ListProps list;
    list.name = "editor.reports.reviewList"_k;
    list.model = &reviewList_;
    list.selection = &reviewSelection_;
    list.multiple = false;
    list.panelKeys = true;
    list.layout.shrink = 0.0f;
    list.layout.minHeight = 0.0f;
    if (split.stacked)
        list.layout.height = kReviewsNarrow;
    else
        list.layout.width = split.listWidth;
    const std::string view = ui.child_id("list");
    const toolui::ListResult result = toolui::list(ui, "list", list);
    for (std::size_t i = result.first; i < result.first + result.declared && i < reviewList_.count(); ++i)
        node("rep:review:" + reviewList_.key(i), toolui::view_row_id(view, reviewList_.key(i)));
    if (!reviewSelection_.cursor.empty() && reviewSelection_.cursor != reviewPicked_ &&
        reviewList_.index_of(reviewSelection_.cursor)) {
        reviewPicked_ = reviewSelection_.cursor;
        chosen = review();
        ui.invalidate();
    }
    declare_review(ui, host, *chosen);
    ui.close();
    if (ui.last_rect(body).w <= 0.0f) ui.invalidate();
}

void ReportsPanel::declare_review(Ui& ui, const ReportsHost& host, const ai::Review& r) {
    toolui::ScrollAreaProps area;
    area.name = "editor.reports.report"_k;
    area.layout = filling(toolui::Direction::Column);
    area.layout.gap = Space::X4;
    toolui::scroll_area_begin(ui, "review", area);
    // The score and what can be done with the report first: in sight however short the panel is
    ui.open("actions", toolui::NodeDesc{.layout = wrapping_row()});
    node("rep:review:score", ui.child_id("score"));
    say(ui, "score", toolui::Text("editor.reports.score"_k, Json::object({{"score", score_text(r.score)}})));
    toolui::ButtonProps send = button_props("editor.reports.send"_k, "editor.reports.sendTip"_k);
    send.enabled = !host.sendBusy && !host.gameRuns;
    send.reason =
        host.gameRuns ? toolui::Text("editor.ai.panel.gameRuns"_k) : toolui::Text("editor.reports.sendBusy"_k);
    node("rep:review:send", ui.child_id("send"));
    if (toolui::button(ui, "send", send).clicked && host.send)
        later([act = host.send, review = r] { act(review); });  // a copy: sending may read the list again
    node("rep:review:copy", ui.child_id("copy"));
    if (toolui::button(ui, "copy", button_props("editor.ai.block.copy"_k)).clicked) ui.clipboard().set(r.text);
    ui.close();
    const Json meta = Json::object({{"persona", r.persona}, {"time", r.time}, {"model", r.model}});
    say(ui, "meta",
        r.model.empty() ? toolui::Text("editor.reports.meta"_k, meta)
                        : toolui::Text("editor.reports.metaModel"_k, meta),
        toolui::ColorRole::TextDim);
    if (!r.subScores.empty()) {
        std::string subs;
        for (const auto& [name, value] : r.subScores)
            subs += (subs.empty() ? "" : "   ") + name + " " + score_text(value);
        say(ui, "subs", literal_text(subs), toolui::ColorRole::TextDim);
    }
    if (r.pixelArt.is_object()) {  // the pixel-art checklist: one score per rule, the notes under the pointer
        std::string rules, notes;
        for (auto it = r.pixelArt.begin(); it != r.pixelArt.end(); ++it) {
            const Json& rule = it.value();
            double value = -1.0;
            std::string why;
            if (rule.is_object()) {  // a reviewer wrote it: anything may be there
                if (const auto score = rule.find("score"); score != rule.end() && score->is_number())
                    value = score->get<double>();
                if (const auto said = rule.find("note"); said != rule.end() && said->is_string())
                    why = said->get<std::string>();
            }
            rules += (rules.empty() ? "" : "   ") + it.key() + " " + score_text(value);
            if (!why.empty()) notes += (notes.empty() ? "" : "\n") + it.key() + ": " + why;
        }
        toolui::NodeDesc line;
        line.role = toolui::Role::Text;
        line.name = line.text = toolui::Text("editor.reports.pixel"_k, Json::object({{"rules", rules}}));
        line.tooltip = literal_text(notes);
        line.look.wrap = true;
        line.decor.ink = toolui::ColorRole::TextDim;
        line.input.hover = !notes.empty();
        ui.leaf("pixel", line);
    }

    if (textOf_ != r.id) {
        textOf_ = r.id;
        text_.set_text(r.text);
    }
    toolui::TextEditorProps text;
    text.name = "editor.reports.reportText"_k;
    text.readOnly = true;
    text.wrap = true;
    text.lineNumbers = text.currentLine = text.monospace = text.tabIndents = false;
    text.layout.grow = 1.0f;
    text.layout.shrink = 1.0f;
    text.layout.minHeight = 120.0f;
    node("rep:review:text", ui.child_id("text"));
    toolui::text_editor(ui, "text", text_, text);

    toolui::LabelProps path;
    path.text = literal_text(r.path);
    path.tooltip = literal_text(r.path);
    path.dim = true;
    toolui::label(ui, "path", path);
    toolui::scroll_area_end(ui);
}

}  // namespace fa::editor
