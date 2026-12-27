// The Console panel's two other views beside the Log (docs/editor/EDITOR_LOG.md): the plays of audio.log and the report of
// project.validate. They ask their host for everything else and know no editor:
// tools/editor/tests/log_views_tests.cpp covers them.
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

#include "fa/core/json.h"
#include "fa/toolui/text_editor.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "child_command_job.h"
#include "code_place.h"
#include "editor_tools.h"
#include "log_model.h"

namespace fa::editor {

enum class ConsoleView { Log, Audio, Validation };
// The row of tabs above the three. Returns the view to show.
ConsoleView console_tabs(toolui::Ui& ui, ConsoleView view);

// ---- Audio -----------------------------------------------------------------------------------------------------------

struct AudioHost {
    std::function<void()> poll;  // appends the plays since the last one to the state
    bool live = false;           // a game runs or is paused: looked at 10 times a second
};

class AudioView {
public:
    // One build of the view, in front. `state` outlives the build.
    void declare(toolui::Ui& ui, AudioLogState& state, const AudioHost& host);
    // Another project: nothing of the old one stays.
    void reset();
    const toolui::ListModel& rows() const { return rows_; }
    // The nodes of the last build, by what an autotest calls them.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }

private:
    // The plays the filter lets through, oldest first.
    class Rows : public toolui::ListModel {
    public:
        const AudioLogState* state = nullptr;
        std::vector<std::size_t> shown;  // into state->plays
        std::uint64_t changed = 0;
        std::string tipFormat;  // with {time}, {pitch} and {pan}
        std::string failedTip;
        std::uint64_t tipFrom = ~std::uint64_t{0};  // Strings::generation() when both were made

        std::size_t count() const override { return shown.size(); }
        std::string key(std::size_t row) const override;
        std::optional<std::size_t> index_of(std::string_view key) const override;
        std::string text(std::size_t row) const override { return play(row).path; }
        std::string tip(std::size_t row) const override;
        std::uint64_t revision() const override { return changed; }
        const AudioPlay& play(std::size_t row) const { return state->plays[shown[row]]; }
    };

    void refresh(const AudioLogState& state);
    void row_content(toolui::Ui& ui, const toolui::RowInfo& row);
    void node(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }

    Rows rows_;
    toolui::Selection selection_;
    double polledAt_ = -1.0;
    // What `rows_.shown` was made of.
    std::uint64_t first_ = 0, last_ = 0;
    std::size_t size_ = 0, failed_ = 0;
    std::string filter_;
    bool onlyFailed_ = false;
    std::vector<std::pair<std::string, std::string>> nodes_;
};

// ---- Validation ------------------------------------------------------------------------------------------------------

struct ValidationHost {
    std::function<void()> run;     // starts project.validate in the background
    std::function<void()> cancel;  // stops it; the last report stays
    bool running = false;
    std::filesystem::path root;  // the project's folder ("": none open)
    std::function<bool(const std::filesystem::path& file)> canOpen;
    std::function<void(const std::filesystem::path& file)> open;
    std::function<void(const std::filesystem::path& file)> showInFolder;
    std::function<bool(const std::string& name)> hasEntity;
    std::function<void(const std::string& name)> selectEntity;
};

// Where an issue of the report points: the line its message names in its own file, else what its pointer names.
LogLocation validation_place(const std::string& file, const std::string& pointer, const std::string& message);

class ValidationView {
public:
    struct Issue {
        int kind = 0;  // 0 error, 1 warning, 2 note
        std::string file, pointer, message, hint;
    };

    void declare(toolui::Ui& ui, const ValidationHost& host);
    // The result of project.validate.
    void set_report(const Json& report);
    // It could not be run: why, and what to do.
    void set_failure(std::string error, std::string hint);
    void reset();

    bool has_report() const { return hasReport_; }
    std::size_t errors() const { return errors_; }
    std::size_t warnings() const { return warnings_; }
    const std::vector<Issue>& issues() const { return issues_; }  // by file, then by kind
    const toolui::ListModel& rows() const { return rows_; }
    void select(const std::string& key) { selection_.select(key); }
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }

private:
    // A heading for each file and a row for each of its issues.
    class Rows : public toolui::ListModel {
    public:
        struct Row {
            std::string key, text;
            std::ptrdiff_t issue = -1;  // into `issues_` (-1: a heading)
        };
        std::vector<Row> items;
        std::unordered_map<std::string, std::size_t> at;  // the row of each key
        std::uint64_t changed = 0;

        std::size_t count() const override { return items.size(); }
        std::string key(std::size_t row) const override { return items[row].key; }
        std::optional<std::size_t> index_of(std::string_view key) const override;
        std::string text(std::size_t row) const override { return items[row].text; }
        std::uint64_t revision() const override { return changed; }
    };

    void build_rows(toolui::Ui& ui);
    void row_content(toolui::Ui& ui, const toolui::RowInfo& row);
    void declare_detail(toolui::Ui& ui, const ValidationHost& host, float height);
    const Issue* selected() const;
    void look_at(const ValidationHost& host, const Issue& issue);
    void activate(const ValidationHost& host);
    void node(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }

    bool hasReport_ = false, ok_ = false, stale_ = false;
    std::string error_, hint_;
    std::vector<Issue> issues_;
    std::size_t errors_ = 0, warnings_ = 0, notes_ = 0, scenes_ = 0, scripts_ = 0;
    Rows rows_;
    toolui::Selection selection_;
    std::string listId_, looked_;
    LogLocation at_;
    toolui::TextEditor message_;
    CodePlace place_;
    std::vector<std::pair<std::string, std::string>> nodes_;
};

// What the editor keeps of the Console panel's views (the Log itself is LogPanel).
struct ConsoleViews {
    ConsoleView view = ConsoleView::Log;
    AudioView audio;
    ValidationView validation;
    ChildCommandJob check;  // project.validate, while it runs
    std::string tabs;       // the id of the row of tabs, as last declared
};

}  // namespace fa::editor
