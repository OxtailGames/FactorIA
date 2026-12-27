// The Log panel (docs/editor/EDITOR_LOG.md): the lines of the long history (fa/core/log.h) as a virtual list, the one
// selected whole below it with the code it points at, and a command line. It asks its host for everything else and knows
// no editor: tools/editor/tests/log_panel_tests.cpp covers it.
#pragma once

#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/text_editor.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/menus.h"
#include "code_place.h"
#include "log_command.h"
#include "log_model.h"

namespace fa::editor {

struct LogHost {
    // The log. None: the engine's own (read_log_history, clear_recent_logs).
    std::function<LogHistory(std::uint64_t after, std::vector<LogSpan>& spans)> history;
    std::function<void()> clear;
    bool playing = false;  // a game that plays: new lines are taken 10 times a second at most
    // The command line. No `run`: there is none.
    std::function<void(const std::string& line)> run;
    std::function<std::vector<LogCommand>()> commands;
    // Where a line points.
    std::filesystem::path root;  // the project's folder ("": none): no file outside it is read
    std::function<bool(const std::string& name)> hasEntity;
    std::function<void(const std::string& name)> selectEntity;
    std::function<bool(const std::filesystem::path& file)> canOpen;  // the editor has a window for it
    std::function<void(const std::filesystem::path& file)> open;
    std::function<void(const std::filesystem::path& file)> showInFolder;
    std::function<void(const std::string& text)> askAi;
};

// The file of the project that `name` (as a message writes it) is, or none: not there, or outside `root`.
std::optional<std::filesystem::path> log_project_file(const std::filesystem::path& root, const std::string& name);

class LogPanel {
public:
    // One build of the panel, in front.
    void declare(toolui::Ui& ui, const LogHost& host);
    // Not shown: the lines it holds are let go of once the history has dropped them.
    void idle(const LogHost& host);
    // Lines the history has and the panel has not taken yet (what wakes an editor that draws on demand).
    // A line logged and cleared before the panel read it is in no history: `checked_` counts it as read.
    bool behind(std::uint64_t lastSeq) const { return lastSeq > std::max(rows_.seen(), checked_); }

    const LogQuery& query() const { return query_; }
    void set_query(const LogQuery& query);
    void focus_input() { wantsInput_ = true; }
    // Another project: the line selected and the file it pointed at are let go.
    void forget_project();
    const std::string& input() const { return input_; }
    void set_input(std::string line);
    const std::vector<std::string>& history() const { return typed_; }
    const std::vector<LogCompletion>& offers() const { return offers_; }  // what the last build listed
    LogRows& rows() { return rows_; }
    const toolui::Selection& selection() const { return selection_; }
    void select(const std::string& key);
    void copy(toolui::Ui& ui) const;  // the selected rows
    // The nodes of the last build, by what an autotest calls them.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    std::vector<toolui::menus::Item>& menu() { return menu_; }

private:
    // What the detail below the list says of the line selected, worked out when it is another line.
    struct Detail {
        std::uint64_t seq = 0;
        LogLocation at;
        std::string suggestion;
    };

    void take(toolui::Ui& ui, const LogHost& host);
    void declare_toolbar(toolui::Ui& ui, const LogHost& host);
    void declare_list(toolui::Ui& ui, const LogHost& host);
    void row_content(toolui::Ui& ui, const toolui::RowInfo& row);
    void declare_detail(toolui::Ui& ui, const LogHost& host, float height);
    void look_at(const LogHost& host, const LogEntry& line);
    void declare_command(toolui::Ui& ui, const LogHost& host, const std::string& area);
    void clear_log(const LogHost& host);
    void ask_ai(const std::function<void(const std::string&)>& askAi) const;
    void recall(int step);
    void complete();
    void submit(toolui::Ui& ui, const LogHost& host);
    std::optional<std::size_t> selected_row() const;
    void node(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }

    LogRows rows_;
    LogQuery query_;
    toolui::Selection selection_;
    double takenAt_ = -1.0;
    std::uint64_t checked_ = 0;  // the newest line there was when the history was last read
    bool atEnd_ = true, toEnd_ = false;
    std::uint64_t readTo_ = 0;  // LogRows::appended() when the end of the list was last in sight
    std::string listId_, cursorShown_;
    std::uint64_t tipFrom_ = ~std::uint64_t{0};  // Strings::generation() when rows_.tipFormat was made
    std::vector<toolui::DropOption> categories_;
    std::uint64_t categoriesKey_ = 1;

    Detail detail_;
    toolui::TextEditor message_;
    CodePlace place_;

    std::vector<toolui::menus::Item> menu_;
    toolui::Overlay menuAt_;
    bool menuKeyboard_ = false;

    std::string input_, draft_;
    std::vector<std::string> typed_;  // the lines run, the newest last
    int recalled_ = -1;               // the one of `typed_` in the field (-1: what is being typed)
    std::uint64_t reset_ = 0;
    bool wantsInput_ = false;
    std::optional<std::string> tabFrom_;  // what was typed when Tab began to go through the completions
    std::size_t tabAt_ = 0;
    std::vector<LogCommand> commands_;
    std::vector<LogCompletion> offers_;

    std::vector<std::pair<std::string, std::string>> nodes_;
};

}  // namespace fa::editor
