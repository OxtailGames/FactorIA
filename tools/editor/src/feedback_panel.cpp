// The Engine Feedback tab of the Help window: view, filter, add and update the entries of the project's
// ENGINE_FEEDBACK.json through the fa_tooling feedback API.
#include <algorithm>

#include "editor_internal.h"
#include "panel_parts.h"

#include "fa/ai/commands.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/platform/clipboard.h"
#include "fa/tooling/feedback_check.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

using toolui::ColorRole;
using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

constexpr std::size_t kShownTitle = 300;   // bytes of a title in the table
constexpr std::size_t kShownField = 4000;  // bytes of a field in the detail: Copy gives all of it

// The text for an error of a change to the feedback file. A lock another program holds is waited for 0.3 s at most (the UI thread
// does not stall), so the text says to try again.
std::string feedback_busy_text(const Error& e) {
    std::string text = e.to_string();
    if (e.message.find("Another FactorIA process") != std::string::npos)
        text += " Nothing was changed: try again in a moment.";
    return text;
}

// `text` up to `most` bytes, cut between characters.
std::string shown_text(const std::string& text, std::size_t most) {
    if (text.size() <= most) return text;
    std::size_t end = most;
    while (end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
    return text.substr(0, end) + "... (cut: Copy gives the whole entry)";
}

ColorRole status_ink(const std::string& s) {
    if (s == "rejected") return ColorRole::Danger;
    if (s == "fixed-in-engine") return ColorRole::Ok;
    if (s == "open") return ColorRole::Text;
    return ColorRole::TextDim;
}

ColorRole severity_ink(const std::string& s) {
    if (s == "blocker") return ColorRole::Danger;
    if (s == "major") return ColorRole::Text;
    return ColorRole::TextDim;
}

ColorRole share_ink(ShareKind k) {
    if (k == ShareKind::Sent) return ColorRole::Ok;
    if (k == ShareKind::Rejected) return ColorRole::Danger;
    if (k == ShareKind::Waiting) return ColorRole::Text;
    return ColorRole::TextDim;
}

// Who decided the status, in words: "the engine" (the check before filing found the gap exists), "the engine developers" (they
// rejected the shared report), "you" (a person or an AI through the commands).
std::string status_author_text(const Json& en) {
    const std::string by = en.value("statusBy", std::string());
    if (by == "engine") return "the engine";
    if (by == "developer") return "the engine developers";
    return "you";
}

// What the table row and the detail say about a closed entry's reason: "rejected by the engine: <reason>".
std::string status_reason_text(const Json& en) {
    const std::string status = en.value("status", std::string("open")),
                      reason = en.value("statusReason", std::string());
    if (reason.empty()) return {};
    return status + " by " + status_author_text(en) + ": " + reason;
}

std::vector<toolui::DropOption> options_of(const std::vector<std::string>& items, bool withAny) {
    std::vector<toolui::DropOption> out;
    if (withAny) out.push_back({"any", toolui::Text("editor.feedback.say.any"_k)});
    for (const std::string& item : items) out.push_back({item, literal_text(item)});
    return out;
}

toolui::Layout sized(float width, float minWidth) {
    toolui::Layout layout;
    layout.width = width;
    layout.minWidth = minWidth;
    return layout;
}

class FeedbackTable final : public toolui::TableModel {
public:
    std::vector<Json> rows;  // the entries listed, in the order shown
    std::uint64_t stamp = 0;

    std::size_t count() const override { return rows.size(); }
    std::string key(std::size_t row) const override { return rows[row].value("id", std::string()); }
    std::optional<std::size_t> index_of(std::string_view id) const override {
        for (std::size_t i = 0; i < rows.size(); ++i)
            if (key(i) == id) return i;
        return std::nullopt;
    }
    std::string text(std::size_t row) const override {
        return shown_text(rows[row].value("title", std::string()), kShownTitle);
    }
    std::string cell(std::size_t row, std::string_view column) const override {
        const Json& en = rows[row];
        if (column == "id") return en.value("id", std::string());
        if (column == "severity") return en.value("severity", std::string());
        // A closed entry that carries a reason is marked with "*": the row's tooltip says who closed it and why.
        if (column == "status") return en.value("status", std::string()) + (status_reason_text(en).empty() ? "" : " *");
        if (column == "share") return share_column(en).label;
        return text(row);
    }
    std::string tip(std::size_t row) const override {
        const Json& en = rows[row];
        std::string out = text(row) + "\noccurrences: " + std::to_string(en.value("occurrences", 1));
        if (const std::string why = status_reason_text(en); !why.empty()) out += "\n" + shown_text(why, kShownTitle);
        out += "\nshare: " + shown_text(share_column(en).tooltip, kShownTitle);
        return out;
    }
    std::uint64_t revision() const override { return stamp; }
};

}  // namespace

// What the tab keeps between builds.
struct FeedbackView {
    FeedbackTable table;
    toolui::Selection selection;
    toolui::TableState columns;
    std::string built;           // what `table` was made of
    std::uint64_t revision = 0;  // of the documents read
    std::string alone;           // the entry shown over the whole tab ("": the list)
    std::string entryOf;         // what `entry` and `other` were copied for: the table's `built` and the entries' ids
    Json entry;                  // the entry shown (null: none)
    Json other;                  // the second one shown beside it, while two rows are selected (null: none)
    std::uint64_t summed = ~std::uint64_t(0);  // the `revision` `efficiency` was summed from
    std::string efficiency;                    // what the open efficiency entries say a fix would save ("": none)
};

// (Re)load when the file changed on disk (AIs append to it while the editor is open). Entries that are not open are moved to the
// archive file by feedback_share_tick as soon as it sees them, so what is listed here is what is still open.
// A file's time moves in steps (about 15 ms on Windows): a write right after a read can keep the time the read saw, so after a
// change the file is read once more on the next poll, whatever its time says.
void Editor::feedback_poll() {
    const std::string path = fs::join(projectDir_, engine_->project().feedbackFile);
    const std::string archivePath = feedback_archive_path(path);
    if (files_due(feedbackPolled_, feedbackSeen_, 1.0)) {
        const bool exists = fs::exists(engine_->project().feedbackFile);
        const std::int64_t mt = exists ? fs::modified_time(engine_->project().feedbackFile) : 0;
        const bool archiveExists = fs::exists(archivePath);
        const std::int64_t amt = archiveExists ? fs::modified_time(archivePath) : 0;
        if (mt != feedbackMtime_ || amt != fbArchiveMtime_ || feedbackRecheck_) {
            feedbackRecheck_ = mt != feedbackMtime_ || amt != fbArchiveMtime_;
            feedbackMtime_ = mt;
            fbArchiveMtime_ = amt;
            if (!exists) {
                feedbackDoc_ = Json();
                feedbackError_.clear();
            } else if (auto r = load_feedback(path)) {
                feedbackDoc_ = *r;
                feedbackError_.clear();
            } else {
                feedbackError_ = r.error().to_string();
            }
            fbArchive_ = Json();
            if (archiveExists)
                if (auto a = load_feedback(archivePath)) fbArchive_ = *a;
            ++fbView_->revision;
        }
    }
    if (feedbackRecheck_) wake_in(1.0, "feedback panel");
}

void Editor::declare_feedback_tab() {
    toolui::Ui& ui = shell_->ui();
    if (!fbView_) fbView_ = std::make_shared<FeedbackView>();
    if (!engine_) {
        panel_note(ui, "noProject", "editor.fb.noProject"_k);
        return;
    }
    if (feedback_apply_retrospective()) wake_in(0.0, "panels");
    feedback_poll();
    FeedbackView& view = *fbView_;
    const std::string path = fs::join(projectDir_, engine_->project().feedbackFile);
    const auto mark = [&](const std::string& name, std::string_view key) {
        helpNodes_.push_back({name, ui.child_id(key)});
    };
    const auto row = [&](std::string_view key) {
        toolui::NodeDesc desc;
        desc.layout = panel_wrapping_row();
        desc.layout.paddingX = toolui::Space::X8;
        ui.open(key, desc);
    };

    toolui::NodeDesc column;
    column.layout = panel_filling();
    column.layout.gap = toolui::Space::X6;
    ui.open("feedback", column);

    row("head");
    mark("fb:file", "file");
    panel_note(ui, "file", literal_text(engine_->project().feedbackFile), false, false);
    const char* mode = share_.mode == ShareMode::Always  ? "always"
                       : share_.mode == ShareMode::Ask   ? "ask me each time"
                       : share_.mode == ShareMode::Never ? "never"
                                                         : "not chosen yet";
    mark("fb:sharing", "sharing");
    panel_note(ui, "sharing", toolui::Text("editor.feedback.say.sharingFileFeedbackSettings"_k, Json{{"mode", mode}}),
               false, true);
    ui.close();
    if (!feedbackError_.empty()) panel_note(ui, "error", literal_text(feedbackError_), true);

    // The two things a person does here: write down a gap, and send the open ones to the engine developers.
    row("buttons");
    {
        toolui::ButtonProps add;
        add.name = "editor.fb.addButton"_k;
        add.tooltip = "editor.fb.addTip"_k;
        mark("fb:add", "addEntry");
        if (toolui::button(ui, "addEntry", add).clicked) {
            fbAddOpen_ = true;
            fbMessage_.clear();
        }

        const bool never = share_.mode == ShareMode::Never, unavailable = !share_.sharingAvailable;
        toolui::ButtonProps send;
        send.name = "editor.fb.send"_k;
        send.tooltip = "editor.fb.sendTip"_k;
        send.enabled = !never && !unavailable && !feedbackDoc_.is_null();
        send.reason = unavailable ? "editor.fb.unavailable"_k : never ? "editor.fb.never"_k : "editor.fb.noFile"_k;
        mark("fb:send", "send");
        if (toolui::button(ui, "send", send).clicked) open_send_window();

        bool running;
        {
            std::lock_guard<std::mutex> lock(fbRetro_->mu);
            running = fbRetro_->running;
        }
        toolui::ButtonProps retro;
        retro.name = running ? "editor.fb.looking"_k : "editor.fb.retrospective"_k;
        retro.tooltip = "editor.fb.retrospectiveTip"_k;
        retro.enabled = !running && !feedbackDoc_.is_null() && !projectDir_.empty();
        retro.reason = running ? "editor.fb.looking"_k : "editor.fb.noFile"_k;
        mark("fb:retrospective", "retrospective");
        if (toolui::button(ui, "retrospective", retro).clicked) {
            feedback_start_retrospective();
            wake_in(0.0, "panels");
        }

        toolui::CheckboxProps closed;
        closed.name = "editor.fb.closed"_k;
        closed.tooltip = "editor.fb.closedTip"_k;
        closed.value = fbShowClosed_ ? toolui::CheckState::On : toolui::CheckState::Off;
        mark("fb:closed", "closed");
        const toolui::CheckResult c = toolui::checkbox(ui, "closed", closed);
        if (c.changed) {
            fbShowClosed_ = c.checked;
            wake_in(0.0, "panels");
        }
    }
    ui.close();
    if (!fbMessage_.empty() && !fbAddOpen_) {
        mark("fb:message", "message");
        panel_note(ui, "message", literal_text(fbMessage_));
    }
    // What the open efficiency entries say a fix would save, per game (measured from the transcripts, never guessed):
    // summed once for each read of the file.
    if (view.summed != view.revision) {
        view.summed = view.revision;
        view.efficiency.clear();
        int n = 0;
        double minutes = 0;
        double tokens = 0;
        if (feedbackDoc_.is_object() && feedbackDoc_.contains("entries") && feedbackDoc_["entries"].is_array())
            for (const Json& e : feedbackDoc_["entries"]) {
                if (e.value("kind", std::string()) != "efficiency" || e.value("status", std::string("open")) != "open")
                    continue;
                const Json* sv = e.contains("saving") && e["saving"].is_object() ? &e["saving"] : nullptr;
                if (!sv) continue;
                ++n;
                minutes += sv->value("minutes", 0.0);
                tokens += sv->value("tokens", 0.0);
            }
        if (n > 0) {
            char text[160];
            std::snprintf(text, sizeof text,
                          "Efficiency: %d open entr%s, fixes would save about %.0f min and %.0fk tokens per game", n,
                          n == 1 ? "y" : "ies", minutes, tokens / 1000.0);
            view.efficiency = text;
        }
    }
    if (!view.efficiency.empty()) {
        mark("fb:saving", "saving");
        panel_note(ui, "saving", literal_text(view.efficiency));
    }

    if (feedbackDoc_.is_null()) {
        panel_note(ui, "none", "editor.fb.none"_k);
        row("createRow");
        toolui::ButtonProps create;
        create.name = "editor.fb.create"_k;
        mark("fb:create", "create");
        if (toolui::button(ui, "create", create).clicked) {
            const ShareWaitCap shortWait(
                ui_lock_wait_sec());  // the UI thread never waits seconds for another program's lock
            if (auto r = create_feedback_file(path, projectName_); !r)
                notify(toolui::literal_text(feedback_busy_text(r.error())), 2);
            feedbackMtime_ = INT64_MIN;
            feedbackPolled_ = -10;
            wake_in(0.0, "panels");
        }
        ui.close();
        declare_feedback_dialogs();
        ui.close();
        return;
    }

    // Filters.
    FeedbackFilter filter;
    row("filters");
    {
        const auto one = [&](const char* key, Text name, const std::vector<std::string>& items, int& index) {
            const std::vector<toolui::DropOption> options = options_of(items, true);
            index = std::clamp(index, 0, static_cast<int>(items.size()));
            toolui::DropDownProps props;
            props.name = std::move(name);
            props.tooltip = props.name;
            props.options = options;
            props.value = options[static_cast<std::size_t>(index)].key;
            props.layout = sized(150.0f, 90.0f);
            mark(std::string("fb:filter:") + key, key);
            const toolui::DropDownResult r = toolui::drop_down(ui, key, props);
            if (r.changed) {
                for (std::size_t i = 0; i < options.size(); ++i)
                    if (options[i].key == r.value) index = static_cast<int>(i);
                wake_in(0.0, "panels");
            }
        };
        one("status", "editor.fb.filterStatus"_k, feedback_statuses(), fbStatus_);
        one("category", "editor.fb.filterCategory"_k, feedback_categories(), fbCategory_);
        one("severity", "editor.fb.filterSeverity"_k, feedback_severities(), fbSeverity_);
    }
    ui.close();
    if (fbStatus_ > 0) filter.status = feedback_statuses()[size_t(fbStatus_ - 1)];
    if (fbCategory_ > 0) filter.category = feedback_categories()[size_t(fbCategory_ - 1)];
    if (fbSeverity_ > 0) filter.severity = feedback_severities()[size_t(fbSeverity_ - 1)];

    const std::string built = std::to_string(view.revision) + "/" + std::to_string(fbStatus_) + "/" +
                              std::to_string(fbCategory_) + "/" + std::to_string(fbSeverity_) +
                              (fbShowClosed_ ? "c" : "");
    if (built != view.built) {
        view.built = built;
        view.table.rows.clear();
        for (const Json& e : list_feedback(feedbackDoc_, filter)) view.table.rows.push_back(e);
        // Closed entries are in the archive: listed when "closed" is ticked, or when the status filter asks for one of them.
        if (fbShowClosed_ || (!filter.status.empty() && filter.status != "open"))
            for (const Json& e : list_feedback(fbArchive_, filter)) view.table.rows.push_back(e);
        ++view.table.stamp;
    }

    // The entry shown is a copy, so that an action below may rewrite the files and reload the documents; it is made again
    // when the files, the filters or the entry shown change.
    // Two rows selected (Ctrl or Cmd + click) are shown side by side: the second is the one that is not fbSelected_.
    const auto second_id = [&] {
        if (!view.alone.empty() || view.selection.size() != 2 || !view.selection.contains(fbSelected_))
            return std::string();
        for (const std::string& key : view.selection.keys)
            if (key != fbSelected_) return key;
        return std::string();
    };
    const auto entry_key = [&] {
        return built + (view.alone.empty() ? "/" + fbSelected_ + "/" + second_id() : "/alone/" + view.alone);
    };
    if (view.entryOf != entry_key()) {
        if (!view.alone.empty() && !feedback_entry(view.alone)) view.alone.clear();
        const std::string second = second_id();
        const Json* found = nullptr;
        const Json* beside = nullptr;
        if (view.alone.empty()) {
            for (const Json& e : view.table.rows) {
                const std::string id = e.value("id", std::string());
                if (id == fbSelected_) found = &e;
                if (id == second) beside = &e;
            }
        } else {
            found = feedback_entry(view.alone);
        }
        view.entry = found ? *found : Json();
        view.other = found && beside ? *beside : Json();
        view.entryOf = entry_key();
    }
    const Json& entry = view.entry;
    const std::string detailed = view.alone.empty() ? fbSelected_ : view.alone;

    const auto one_detail = [&](const char* key, const char* name, const Json& shown) {
        toolui::ScrollAreaProps area;
        area.focusable = true;
        area.layout = panel_filling();
        mark(name, key);
        toolui::scroll_area_begin(ui, key, area);
        toolui::Layout content;
        content.gap = toolui::Space::X4;
        content.paddingX = toolui::Space::X8;
        content.shrink = 0.0f;
        ui.column("fields", content);
        const std::size_t named = helpNodes_.size();
        if (shown.is_object()) declare_feedback_detail(shown, path);
        if (std::string_view(key) == "beside")  // its widgets' names are its own
            for (std::size_t i = named; i < helpNodes_.size(); ++i) helpNodes_[i].first += ":beside";
        ui.close();
        toolui::scroll_area_end(ui);
    };
    const auto detail = [&] {
        if (!view.other.is_object()) {
            one_detail("detail", "fb:detail", entry);
            return;
        }
        toolui::NodeDesc pair;
        pair.layout = panel_filling();
        pair.layout.direction = toolui::Direction::Row;
        ui.open("pair", pair);
        one_detail("detail", "fb:detail", entry);
        one_detail("beside", "fb:detail:beside", view.other);
        ui.close();
    };

    if (!view.alone.empty()) {
        row("aloneRow");
        toolui::ButtonProps back;
        back.name = "editor.fb.backToList"_k;
        back.icon = toolui::Icon::ChevronLeft;
        mark("fb:win:close", "backToList");
        if (toolui::button(ui, "backToList", back).clicked) {
            view.alone.clear();
            wake_in(0.0, "panels");
        }
        mark("fb:win:" + detailed, "which");
        panel_note(ui, "which", literal_text(detailed), false, false);
        ui.close();
        detail();
    } else {
        toolui::SplitterProps split;
        split.name = "editor.fb.split"_k;
        split.direction = toolui::Direction::Column;
        // The table takes the room its rows need, up to a part of the window; the detail gets the rest.
        split.size = std::clamp(28.0f * static_cast<float>(view.table.rows.size() + 1) + 8.0f, 96.0f, 240.0f);
        split.min = 60.0f;
        split.minOther = 60.0f;
        split.layout = panel_filling();
        const toolui::SplitterFrame frame = toolui::splitter_begin(ui, "split", split);
        {
            if (view.selection.cursor != fbSelected_) {
                if (fbSelected_.empty())
                    view.selection.clear();
                else
                    view.selection.select(fbSelected_);
            }
            toolui::TableProps table;
            table.name = "editor.fb.entries"_k;
            table.model = &view.table;
            const auto col = [](const char* key, Text name, float width) {
                toolui::TableColumn c;
                c.key = key;
                c.name = std::move(name);
                c.width = width;
                c.sortable = false;
                return c;
            };
            table.columns = {col("id", "editor.fb.id"_k, 72.0f), col("severity", "editor.fb.severity"_k, 72.0f),
                             col("status", "editor.fb.status"_k, 112.0f), col("share", "editor.fb.share"_k, 80.0f),
                             col("title", "editor.fb.title"_k, 320.0f)};
            table.state = &view.columns;
            table.selection = &view.selection;
            table.multiple = true;  // two selected rows are shown side by side
            table.placeholder = "editor.fb.noMatch"_k;
            table.layout = panel_filling();
            table.cell = [this](toolui::Ui& cells, const toolui::CellInfo& info) {
                if (info.row >= fbView_->table.rows.size()) return;
                const Json& en = fbView_->table.rows[info.row];
                const std::string id = en.value("id", std::string());
                ColorRole ink = ColorRole::Text;
                std::string name;
                if (info.column == "id") name = "fb:row:" + id;
                if (info.column == "severity") ink = severity_ink(en.value("severity", std::string()));
                if (info.column == "status") {
                    ink = status_ink(en.value("status", std::string()));
                    name = "fb:status:" + id;
                }
                if (info.column == "share") {
                    ink = share_ink(share_column(en).kind);
                    name = "fb:share:" + id;
                }
                if (!name.empty()) helpNodes_.push_back({name, cells.child_id("v")});
                toolui::NodeDesc desc;
                desc.kind = "label";
                desc.role = toolui::Role::Text;
                desc.text = literal_text(info.text);
                desc.decor.ink = ink;
                desc.layout.shrink = 1.0f;
                cells.leaf("v", desc);
            };
            mark("fb:table", "table");
            const toolui::TableResult r = toolui::table(ui, "table", table);
            // A row taken out of the selection (Ctrl or Cmd + click) leaves the one still selected as the entry shown.
            if (r.changed && !view.selection.keys.empty() && !view.selection.contains(view.selection.cursor))
                view.selection.cursor = *view.selection.keys.begin();
            if (r.changed) wake_in(0.0, "panels");
            if (r.changed && view.selection.cursor != fbSelected_) {
                fbSelected_ = view.selection.cursor;
            }
            // A double click or Enter shows the entry alone, over the whole tab.
            if (r.activated) {
                fbSelected_ = view.alone = *r.activated;
                wake_in(0.0, "panels");
            }
        }
        toolui::splitter_middle(ui, "split", split, frame);
        detail();
        toolui::splitter_end(ui);
    }
    declare_feedback_dialogs();
    ui.close();
}

// One entry: every field, with the actions on top where a short window still shows them.
void Editor::declare_feedback_detail(const Json& en, const std::string& path) {
    toolui::Ui& ui = shell_->ui();
    const std::string id = en.value("id", std::string());
    declare_feedback_actions(en, path);
    int n = 0;
    const auto note = [&](const std::string& text, bool bad, bool dim, const char* name = nullptr) {
        const std::string key = "f" + std::to_string(n++);
        if (name) helpNodes_.push_back({name, ui.child_id(key)});
        panel_note(ui, key, literal_text(text), bad, true, dim);
    };
    const auto field = [&](const char* label, const std::string& value, const char* name = nullptr) {
        if (value.empty()) return;
        note(label, false, true);
        note(shown_text(value, kShownField), false, false, name);
    };
    const auto list_field = [&](const char* label, const Json& arr) {
        if (!arr.is_array() || arr.empty()) return;
        std::string text;
        for (const Json& v : arr) {
            text += std::string(text.empty() ? "" : "\n") + (v.is_string() ? v.get<std::string>() : v.dump());
            if (text.size() > kShownField) break;
        }
        field(label, text);
    };
    note(shown_text(en.value("title", std::string()), kShownTitle) + "  [" + en.value("category", std::string()) +
             "]  x" + std::to_string(en.value("occurrences", 1)),
         false, false, "fb:detail:title");
    const std::string status = en.value("status", std::string("open"));
    if (status != "open") {
        note("status: " + status, status == "rejected", false);
        const std::string reason = en.value("statusReason", std::string());
        if (!reason.empty()) {
            note(status + " by " + status_author_text(en) + ":", false, true);
            note(shown_text(reason, kShownField), false, false, "fb:reason:text");
        }
    }
    field("missing", en.value("missing", std::string()));
    field("workaround", en.value("workaround", std::string()));
    list_field("workaround files", en.value("workaroundFiles", Json::array()));
    field("suggestion", en.value("suggestion", std::string()));
    field("engine issue", en.value("engineIssue", std::string()));
    std::string line = en.value("severity", std::string()) + " severity";
    if (en.contains("effort")) line += ", " + en["effort"].dump() + " effort";
    line += ", " + std::to_string(en.value("occurrences", 1)) +
            (en.value("occurrences", 1) == 1 ? " occurrence" : " occurrences");
    if (en.contains("date")) line += ", filed " + en.value("date", std::string());
    if (en.contains("reviewed")) line += en.value("reviewed", false) ? ", reviewed" : ", not reviewed";
    field("details", line);
    if (en.contains("reporter") && en["reporter"].is_object()) field("reported by", en["reporter"].dump());
    if (en.contains("notes")) list_field("notes", en["notes"]);
    if (en.contains("distinctFrom")) list_field("not the same as", en["distinctFrom"]);
    if (en.contains("claimCheck")) field("claim check", en.value("claimCheck", std::string()));
    if (en.contains("share") && en["share"].is_object()) {
        const ShareFields sf = ShareFields::from_entry(en);
        field("share text: title", sf.title);
        field("share text: missing", sf.missing);
        field("share text: suggestion", sf.suggestion);
        field("share text: workaround", sf.workaround);
    }
    if (en.contains("remote") && en["remote"].is_object()) field("remote", en["remote"].dump());
    const ShareColumn c = share_column(en);
    note("share: " + c.label, false, false, "fb:share:state");
    note(shown_text(c.tooltip, kShownField), false, true);
}

// The status of the entry (rejected asks for the reason first), Copy (the whole entry as JSON on the clipboard) and Delete (a
// closed or developer-refused entry, after a confirmation).
void Editor::declare_feedback_actions(const Json& en, const std::string& path) {
    toolui::Ui& ui = shell_->ui();
    const std::string id = en.value("id", std::string());
    const std::string curStatus = en.value("status", std::string("open"));
    const std::vector<toolui::DropOption> options = options_of(feedback_statuses(), false);
    toolui::NodeDesc desc;
    desc.layout = panel_wrapping_row();
    ui.open("actions", desc);

    toolui::DropDownProps status;
    status.name = "editor.fb.status"_k;
    status.tooltip = "editor.fb.statusTip"_k;
    status.options = options;
    status.value = curStatus;
    status.layout = sized(170.0f, 110.0f);
    helpNodes_.push_back({"fb:status", ui.child_id("status")});
    // The rows of its list, while it is open: a status is chosen by name, as the autotest and agents do.
    const std::string rows = ui.child_id("status.list") + "/rows/o:";
    for (const std::string& value : feedback_statuses())
        helpNodes_.push_back({"fb:status:item:" + value, rows + value});
    const toolui::DropDownResult chosen = toolui::drop_down(ui, "status", status);
    if (chosen.changed && !chosen.value.empty() && chosen.value != curStatus) {
        if (chosen.value == "rejected") {
            // A rejection says why: the reason is what the person (or the AI that filed it) reads in the table later.
            fbAsk_ = FbAsk{id, "rejected", en.value("statusReason", std::string()), {}, true};
        } else {
            const ShareWaitCap shortWait(
                ui_lock_wait_sec());  // the UI thread never waits seconds for another program's lock
            if (auto r = update_feedback_file(path, id, chosen.value, ""); !r) {
                notify(toolui::literal_text(feedback_busy_text(r.error())), 2);
            } else if (chosen.value != "open") {
                notify(
                    toolui::Text(
                        "editor.feedback.say.isItMovesToThe"_k,
                        Json{{"id", id}, {"value", chosen.value}, {"feedbackFile", engine_->project().feedbackFile}}),
                    0);
            }
            feedback_reload_soon();
        }
        wake_in(0.0, "panels");
    }

    toolui::ButtonProps copy;
    copy.name = "editor.fb.copy"_k;
    copy.tooltip = "editor.fb.copyTip"_k;
    helpNodes_.push_back({"fb:copy", ui.child_id("copy")});
    if (toolui::button(ui, "copy", copy).clicked) {
        ui.clipboard().set(en.dump(2));
        notify(toolui::Text("editor.feedback.say.copiedToTheClipboard"_k, Json{{"id", id}}), 0);
    }

    std::string whyNot;
    const bool deletable = feedback_entry_deletable(en, &whyNot);
    toolui::ButtonProps remove;
    remove.name = "editor.fb.delete"_k;
    remove.style = toolui::ButtonStyle::Danger;
    remove.tooltip = "editor.fb.deleteTip"_k;
    remove.enabled = deletable;
    remove.reason = literal_text(whyNot);
    helpNodes_.push_back({"fb:delete", ui.child_id("delete")});
    if (toolui::button(ui, "delete", remove).clicked) {
        fbAsk_ = FbAsk{id, "delete", {}, {}, true};
        wake_in(0.0, "panels");
    }
    ui.close();
}

// The three questions of the tab, declared last so that they are over it.
void Editor::declare_feedback_dialogs() {
    toolui::Ui& ui = shell_->ui();
    const std::string path = fs::join(projectDir_, engine_->project().feedbackFile);
    if (fbAsk_.open && !feedback_entry(fbAsk_.id)) fbAsk_.open = false;  // deleted, or the file replaced
    const auto mark = [&](const std::string& name, const std::string& node) { helpNodes_.push_back({name, node}); };

    if (fbAddOpen_) {
        toolui::DialogProps props;
        props.title = "editor.fb.addTitle"_k;
        props.buttons = {{"ok", "editor.fb.add"_k, true}, {"cancel", "editor.fb.cancel"_k, false, true}};
        props.layout.width = 560.0f;
        const std::string dialog = ui.child_id("addDialog");
        toolui::DialogResult result = toolui::dialog_begin(ui, "addDialog", props);
        const auto& cats = feedback_categories();
        const auto& sevs = feedback_severities();
        const auto choose = [&](const char* key, Text name, const std::vector<std::string>& items, int& index) {
            const std::vector<toolui::DropOption> options = options_of(items, false);
            index = std::clamp(index, 0, static_cast<int>(items.size()) - 1);
            toolui::DropDownProps drop;
            drop.name = std::move(name);
            drop.options = options;
            drop.value = items[static_cast<std::size_t>(index)];
            panel_note(ui, std::string(key) + "Label", drop.name, false, false);
            mark(std::string("fb:add:") + key, ui.child_id(key));
            const toolui::DropDownResult r = toolui::drop_down(ui, key, drop);
            if (r.changed)
                for (std::size_t i = 0; i < items.size(); ++i)
                    if (items[i] == r.value) index = static_cast<int>(i);
        };
        choose("category", "editor.fb.category"_k, cats, fbNewCategory_);
        choose("severity", "editor.fb.severity"_k, sevs, fbNewSeverity_);
        const auto label = [&](const char* key, const Text& text) { panel_note(ui, key, text, false, false); };
        label("titleLabel", "editor.fb.titleField"_k);
        toolui::TextFieldProps title;
        title.name = "editor.fb.titleField"_k;
        title.value = fbNewTitle_;
        title.reportsEdits = false;
        mark("fb:add:title", ui.child_id("title"));
        const toolui::TextFieldResult t = toolui::text_field(ui, "title", title);
        if (t.changed) fbNewTitle_ = t.value;
        result.submit = t.submitted;
        const auto area = [&](const char* key, Text name, std::string& value, std::size_t rows) {
            label((std::string(key) + "Label").c_str(), name);
            toolui::TextAreaProps a;
            a.name = std::move(name);
            a.value = value;
            a.rows = rows;
            a.maxRows = rows + 2;
            mark(std::string("fb:add:") + key, ui.child_id(key));
            const toolui::TextAreaResult r = toolui::text_area(ui, key, a);
            if (r.changed) value = r.value;
        };
        area("missing", "editor.fb.missing"_k, fbNewMissing_, 3);
        area("workaround", "editor.fb.workaround"_k, fbNewWorkaround_, 2);
        area("suggestion", "editor.fb.suggestion"_k, fbNewSuggestion_, 2);
        if (!fbMessage_.empty()) {
            mark("fb:add:message", ui.child_id("message"));
            panel_note(ui, "message", literal_text(fbMessage_), true);
        }
        mark("fb:add:ok", dialog + "/buttons/ok");
        mark("fb:add:cancel", dialog + "/buttons/cancel");
        toolui::dialog_end(ui, props, result);

        const auto clear = [&] {
            fbNewTitle_.clear();
            fbNewMissing_.clear();
            fbNewWorkaround_.clear();
            fbNewSuggestion_.clear();
        };
        if (result.chosen == "ok") {
            std::string lacking;
            const auto need = [&](const std::string& text, const char* name) {
                if (!trim(text).empty()) return;
                lacking += (lacking.empty() ? "" : ", ") + std::string(name);
            };
            need(fbNewTitle_, "the title");
            need(fbNewMissing_, "what is missing");
            need(fbNewWorkaround_, "the workaround");
            if (!lacking.empty()) {
                fbMessage_ = "Fill in " + lacking + " first.";
            } else {
                FeedbackInput in;
                in.category = cats[static_cast<std::size_t>(fbNewCategory_)];
                in.severity = sevs[static_cast<std::size_t>(fbNewSeverity_)];
                in.title = std::string(trim(fbNewTitle_));
                in.missing = std::string(trim(fbNewMissing_));
                in.workaround = std::string(trim(fbNewWorkaround_));
                in.suggestion = std::string(trim(fbNewSuggestion_));
                in.reporter = Json::object({{"kind", "human"}, {"agent", "factoria-editor"}});
                // The same check as feedback.report and `factoria feedback add`: a gap the engine already covers is not filed.
                const ClaimResult claim =
                    check_feedback_claim(ClaimInput{in.title, in.missing, in.suggestion}, &engine_->commands());
                Result<FeedbackAddResult> r = make_error(claim.message(), claim.hint());
                if (!claim.refused()) {
                    // Under the lock the other writers take; this is the UI thread, so a busy lock is waited for 0.3 s at most.
                    const ShareWaitCap shortWait(ui_lock_wait_sec());
                    FeedbackFileLock lock(ui_share_env(), path);
                    r = lock.held() ? add_feedback_entry_to_file(path, in, projectName_)
                                    : Result<FeedbackAddResult>(make_error(lock.error(), "Try again in a moment."));
                }
                if (r) {
                    fbMessage_ = (r->merged ? "Merged into " : "Added ") + r->id +
                                 (r->merged ? " (occurrences " + std::to_string(r->occurrences) + ")" : "");
                    fbSelected_ = r->id;
                    clear();
                    share_.tickAt = -10;
                    feedbackMtime_ = INT64_MIN;
                    feedbackPolled_ = -10;
                    fbAddOpen_ = false;
                } else {
                    fbMessage_ = r.error().to_string();
                }
            }
            wake_in(0.0, "panels");
        } else if (result.chosen == "cancel") {  // Cancel or Escape: nothing is saved
            clear();
            fbMessage_.clear();
            fbAddOpen_ = false;
            wake_in(0.0, "panels");
        }
    }

    if (fbAsk_.open && fbAsk_.status == "rejected") {
        const std::string id = fbAsk_.id;
        const int chars = text_chars(fbAsk_.reason);
        const bool ready = !sanitize_status_reason(fbAsk_.reason).empty() && chars <= kFeedbackReasonMax;
        toolui::DialogProps props;
        props.title = "editor.fb.rejectTitle"_k;
        props.message = toolui::Text("editor.feedback.say.whyIsThisNotA"_k, Json{{"id", id}});
        toolui::DialogButton ok{"ok", "editor.fb.reject"_k, true};
        ok.enabled = ready;
        ok.reason = "editor.fb.needReason"_k;
        props.buttons = {ok, {"cancel", "editor.fb.cancel"_k, false, true}};
        props.layout.width = 480.0f;
        const std::string dialog = ui.child_id("rejectDialog");
        toolui::DialogResult result = toolui::dialog_begin(ui, "rejectDialog", props);
        toolui::TextAreaProps a;
        a.name = "editor.fb.rejectTitle"_k;
        a.value = fbAsk_.reason;
        a.rows = 4;
        mark("fb:reason", ui.child_id("reason"));
        const toolui::TextAreaResult typed = toolui::text_area(ui, "reason", a);
        if (typed.changed) {
            fbAsk_.reason = typed.value;
            wake_in(0.0, "panels");  // the count and the button follow
        }
        panel_note(ui, "count",
                   toolui::Text("editor.feedback.say.characters"_k,
                                Json{{"chars", chars}, {"kFeedbackReasonMax", kFeedbackReasonMax}}),
                   chars > kFeedbackReasonMax, false);
        if (!fbAsk_.error.empty()) panel_note(ui, "error", literal_text(fbAsk_.error), true);
        mark("fb:reason:ok", dialog + "/buttons/ok");
        mark("fb:reason:cancel", dialog + "/buttons/cancel");
        toolui::dialog_end(ui, props, result);
        if (result.chosen == "ok") {
            const ShareWaitCap shortWait(
                ui_lock_wait_sec());  // the UI thread never waits seconds for another program's lock
            if (auto r = update_feedback_file(path, id, "rejected", "", "", fbAsk_.reason, "user"); !r) {
                fbAsk_.error = feedback_busy_text(r.error());
            } else {
                fbAsk_.open = false;
                notify(toolui::Text("editor.feedback.say.isRejectedItMovesTo"_k,
                                    Json{{"id", id}, {"feedbackFile", engine_->project().feedbackFile}}),
                       0);
                feedback_reload_soon();
            }
            wake_in(0.0, "panels");
        } else if (result.chosen == "cancel") {
            fbAsk_.open = false;
            wake_in(0.0, "panels");
        }
    }

    if (fbAsk_.open && fbAsk_.status == "delete") {
        const std::string id = fbAsk_.id;
        const Json* en = feedback_entry(id);
        toolui::DialogProps props;
        props.title = "editor.fb.deleteTitle"_k;
        props.message = toolui::Text(
            "editor.feedback.say.deleteForGoodItIs"_k,
            Json{{"id", id},
                 {"kShownTitle", shown_text(en ? en->value("title", std::string()) : std::string(), kShownTitle)},
                 {"feedbackFile", engine_->project().feedbackFile}});
        toolui::DialogButton ok{"ok", "editor.fb.delete"_k};
        ok.danger = true;
        props.buttons = {ok, {"cancel", "editor.fb.cancel"_k, false, true}};
        props.layout.width = 480.0f;
        const std::string dialog = ui.child_id("deleteDialog");
        toolui::DialogResult result = toolui::dialog_begin(ui, "deleteDialog", props);
        if (!fbAsk_.error.empty()) panel_note(ui, "error", literal_text(fbAsk_.error), true);
        mark("fb:delete:ok", dialog + "/buttons/ok");
        mark("fb:delete:cancel", dialog + "/buttons/cancel");
        toolui::dialog_end(ui, props, result);
        if (result.chosen == "ok") {
            const ShareWaitCap shortWait(
                ui_lock_wait_sec());  // the command takes the sharing lock; the UI thread never waits seconds for it
            const CommandResult r = engine_->commands().call("feedback.delete", Json::object({{"id", id}}));
            if (!r.ok) {
                fbAsk_.error = command_error_text(r.error);
            } else {
                fbAsk_.open = false;
                if (fbSelected_ == id) fbSelected_.clear();
                if (fbView_->alone == id) fbView_->alone.clear();
                notify(toolui::Text("editor.feedback.say.deleted"_k, Json{{"id", id}}), 0);
                feedback_reload_soon();
            }
            wake_in(0.0, "panels");
        } else if (result.chosen == "cancel") {
            fbAsk_.open = false;
            wake_in(0.0, "panels");
        }
    }
}

void Editor::feedback_start_retrospective() {
    auto job = fbRetro_;
    {
        std::lock_guard<std::mutex> lock(job->mu);
        if (job->running || projectDir_.empty()) return;
        job->running = true;
        job->finished = false;
        job->cancel = false;
        job->dir = projectDir_;
    }
    fbMessage_ = "Looking back at the AI runs of this project...";
    if (fbRetroThread_.joinable()) fbRetroThread_.join();
    auto reg = std::make_shared<CommandRegistry>();
    ai::AiCommandOptions ao;
    ao.loadConfig = [this]() -> Result<ai::AiConfig> { return ai_project_config(true); };
    ao.projectDir = [dir = projectDir_] { return dir; };
    ao.providerFactory = aiFactory_;
    ao.cancel = &job->cancel;
    ai::register_ai_commands(*reg, ao);
    fbRetroThread_ = std::thread([job, reg] {
        const AppWakeOnExit wake("retrospective");
        const CommandResult res = reg->call("ai.retrospective", Json::object());
        std::lock_guard<std::mutex> lock(job->mu);
        job->ok = res.ok;
        job->result = res.ok ? res.result : Json();
        job->message = res.ok ? std::string()
                              : res.error.value("message", std::string("The retrospective failed.")) + " " +
                                    res.error.value("hint", std::string());
        job->running = false;
        job->finished = true;
    });
}

bool Editor::feedback_apply_retrospective() {
    auto job = fbRetro_;
    bool ok;
    Json result;
    std::string message, dir;
    {
        std::lock_guard<std::mutex> lock(job->mu);
        if (!job->finished) return false;
        job->finished = false;
        dir = job->dir;
        ok = job->ok;
        result = job->result;
        message = job->message;
    }
    if (dir != projectDir_) return false;  // another project is open now: this answer is about the one that was closed
    if (!ok) {
        fbMessage_ = message.rfind("cancelled", 0) == 0 ? "Retrospective stopped: nothing was filed."
                                                        : "Retrospective failed: " + message;
        return true;
    }
    std::string text = result.value("note", std::string());
    const double cost = result.value("costUsd", 0.0);
    if (cost > 0) {
        char buf[48];
        std::snprintf(buf, sizeof buf, " (the model call cost $%.4f)", cost);
        text += buf;
    }
    fbMessage_ = text;
    if (!result.value("filed", Json::array()).empty()) feedback_reload_soon();
    return true;
}

const Json* Editor::feedback_entry(const std::string& id) const {
    for (const Json* doc : {&feedbackDoc_, &fbArchive_}) {
        if (!doc->is_object() || !doc->contains("entries") || !(*doc)["entries"].is_array()) continue;
        for (const Json& e : (*doc)["entries"])
            if (e.value("id", std::string()) == id) return &e;
    }
    return nullptr;
}

// After this editor wrote the file: both files are read at the next poll, and the share tick runs at once (the archive move).
void Editor::feedback_reload_soon() {
    feedbackMtime_ = INT64_MIN;
    fbArchiveMtime_ = INT64_MIN;
    feedbackPolled_ = -10;
    share_.tickAt = -10;
    share_.docStamp = INT64_MIN;
}

}  // namespace fa::editor
