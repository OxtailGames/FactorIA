// The Table panel on the tools' own interface (tools/toolui, docs/editor/EDITOR_PANELS.md "Table panel"): the toolbar,
// the grid of the open table (virtual in both directions, edited like a spreadsheet), its pickers and popups, and what
// data.check and the project graph say about it. What it shows is TableModel; this class only declares widgets and keeps
// what the view remembers. It knows nothing of the Editor: what it needs comes in TableHost, so the panel is tested
// without a window.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <span>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/toolui/text_editor.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "table_model.h"

namespace fa::editor {

// The strings of the panel ("editor.table.*"), merged into the English table.
Json table_panel_strings();

// What one edit answered.
struct TableEditResult {
    bool ok = false;
    std::string error;  // "data.set: ...": why it was refused
    Json data;          // the error's `data`: references, uses, cells, issues
};

struct TableHost {
    std::shared_ptr<TableModel> model;  // of the open file; null: none
    std::uint64_t generation = 0;       // another number when `model` is another object
    std::string path;                   // project path of the file, "" none
    bool hasProject = false;
    bool canEdit = true;   // false while the game runs
    bool reading = false;  // the file is being read: what is shown may be the text before it
    std::string loadError;
    std::string checkNote;                            // what data.check or data.query could not do
    std::uint64_t marksRevision = 0;                  // changes when the model's marks or values do
    const std::vector<std::string>* files = nullptr;  // the *.table.json of the project, sorted
    std::uint64_t filesRevision = 0;                  // changes when `files` does

    // "Used by": the project graph's references to the file.
    enum class Scan { NotAsked, Running, Done, Failed };
    Scan scan = Scan::NotAsked;
    const std::vector<std::string>* usedBy = nullptr;
    std::uint64_t usedByRevision = 0;

    std::function<void(const std::string&)> open;  // shows a file in the panel
    // Runs one data.* command (a data.set of many cells in as many calls as it takes) as one step of Undo (`key` says which
    // edits may join it).
    std::function<TableEditResult(const std::string& key, const std::string& command, const Json& args)> edit;
    std::function<bool(const std::string& command)> hasCommand;
    // "(none)" and the files of the project that a column of this asset type takes, and in `revision` the number of the list.
    std::function<std::span<const toolui::DropOption>(const std::string& type, bool looked, std::uint64_t& revision)>
        assets;
    // The ids of the rows of the table called `table` (a `row` column's choices); they stand until the next build.
    std::function<const std::vector<std::string>&(const std::string& table)> rowIds;
    std::function<void(bool again)> scanUsedBy;  // starts the scan when there is none (`again`: a new one)
    std::function<std::string()> pickCsv;        // a CSV file of the project, "" when given up
    toolui::ColorAt dropper;
};

class TableRows;  // the model as the grid reads it (table_panel.cpp)

class TablePanel {
public:
    // What is open over the panel.
    enum class Pop {
        None,
        Rename,        // a row's id
        Bulk,          // one value for many cells
        Csv,           // import and export
        Column,        // the menu of a header
        AddColumn,     // a column's JSON
        RenameColumn,  // its name
        EditColumn,    // its JSON
        RemoveColumn,  // "remove it?"
        Choice,        // the values of an enum, the files of an asset, the rows of another table
        List           // the entries of a list cell
    };

    TablePanel();
    ~TablePanel();
    TablePanel(const TablePanel&) = delete;
    TablePanel& operator=(const TablePanel&) = delete;

    void declare(toolui::Ui& ui, const TableHost& host);
    // Another file: the selection, the columns' layout, the popups and the messages start over.
    void opened();
    // Puts the keyboard on the grid at the next build.
    void focus_grid() { wantsFocus_ = true; }
    bool focused() const { return focused_; }
    // Selects the cell of `column` in the row `id` and brings it into sight.
    void select_cell(toolui::Ui& ui, const std::string& id, const std::string& column);
    // Closes the popups and forgets the last refusal (an undo step changed the document).
    void give_up();
    // A refusal that came after its edit had returned (a big table is written on a thread).
    void show_error(const std::string& error, const Json& data);

    // What the autotest and the tests look at and set.
    const toolui::Selection& selection() const { return selection_; }
    const std::string& error() const { return error_; }
    const std::string& note() const { return note_; }
    const Json& error_data() const { return errorData_; }
    Pop pop() const { return pop_; }
    bool details() const { return details_; }
    void set_details(bool on) { details_ = on; }
    toolui::TextEditor& column_editor() { return columnEditor_; }
    std::string& csv_path() { return csvPath_; }
    // The controls of the last build by the autotest's names, and the drop-down lists whose options are named
    // "<prefix><option name>" once open.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    const std::vector<std::pair<std::string, std::string>>& lists() const { return lists_; }
    const std::vector<toolui::menus::Item>& menu() const { return menu_; }  // the open one with autotest names
    const std::string& grid_id() const { return gridId_; }

private:
    void declare_toolbar(toolui::Ui& ui, const TableHost& host);
    void declare_filters(toolui::Ui& ui, const TableHost& host);
    void declare_error(toolui::Ui& ui, const TableHost& host);
    void declare_grid(toolui::Ui& ui, const TableHost& host);
    void declare_cell(toolui::Ui& ui, const TableHost& host, const toolui::CellInfo& cell);
    void declare_side(toolui::Ui& ui, const TableHost& host);
    void declare_popups(toolui::Ui& ui, const TableHost& host);
    void declare_column_menu(toolui::Ui& ui, const TableHost& host, int column);
    void declare_choice(toolui::Ui& ui, const TableHost& host, int row, int column);
    void declare_list(toolui::Ui& ui, const TableHost& host, int row, int column);
    void declare_bulk(toolui::Ui& ui, const TableHost& host);
    void declare_csv(toolui::Ui& ui, const TableHost& host);
    void grid_input(toolui::Ui& ui, const TableHost& host, const toolui::TableResult& result);
    bool run(const TableHost& host, const std::string& key, const std::string& command, const Json& args);
    void add_row(toolui::Ui& ui, const TableHost& host);
    void remove_rows(const TableHost& host);
    void set_cell(const TableHost& host, int row, int column, const Json& value);
    void type_cell(const TableHost& host, int row, int column, const std::string& text);
    void rename_row(const TableHost& host, const std::string& from, const std::string& to);
    void paste(const TableHost& host, const std::string& text);
    void clear_cells(const TableHost& host);
    void scrub(toolui::Ui& ui, const TableHost& host, const toolui::TableScrub& drag);
    void end_drag(const TableHost& host);  // the cell shows what it held
    void later(std::function<void()> act) { later_.push_back(std::move(act)); }
    void run_later(toolui::Ui& ui);
    void open(Pop pop, std::string anchor, const std::string& row = {}, const std::string& column = {});
    void close_pop();
    // The document rows of the selected keys, in view order, and the range of selected columns.
    void sync_picks(const TableHost& host);
    std::vector<std::string> selected_ids(const TableModel& model) const;
    bool cell_of(const TableModel& model, const std::string& id, const std::string& column, int& row, int& col) const;
    std::string once(const char* key);
    void node(const std::string& name, std::string id) { nodes_.emplace_back(name, std::move(id)); }

    std::unique_ptr<TableRows> rows_;
    toolui::Selection selection_;
    toolui::TableState state_;
    std::string path_;  // the file the view's state is of
    std::vector<std::pair<std::string, std::string>> nodes_, lists_;
    std::vector<toolui::menus::Item> menu_;
    toolui::TableProps grid_;  // kept: its columns are made again only when the document or the sort changes
    std::uint64_t columnsOf_ = ~std::uint64_t{0};
    std::string columnsSort_;
    std::string reveal_;  // the row to bring into sight once the grid has it
    std::string rootId_, gridId_;
    bool focused_ = false, wantsFocus_ = false, toGrid_ = false;
    std::uint64_t presses_ = 0;
    // What changes the model, after everything was declared, in the order it was asked for; a rename of a row is last:
    // the others name the row as it was.
    std::vector<std::function<void()>> later_;
    std::function<void()> rename_;
    bool ran_ = false;  // a command ran since run_later() began

    // Messages.
    std::string error_, note_;
    Json errorData_;
    std::string forceCommand_;
    Json forceArgs_;

    // The toolbar, the filter and the popups.
    std::string filterText_;
    bool details_ = true;
    std::string tab_ = "problems";
    Pop pop_ = Pop::None;
    std::string popRow_, popColumn_;  // by id and name: they survive a reading of the file
    std::string popAnchor_;           // the node the popup opens from
    bool popFresh_ = false;           // just opened: the next build of the popups takes it as fresh_
    bool fresh_ = false;              // this build shows a popup for the first time: its first field takes the keys
    std::string renameTo_;
    std::string columnText_;           // the new name in the rename column popup
    toolui::TextEditor columnEditor_;  // the JSON of a column
    bool convert_ = true;
    std::string bulkColumn_, bulkSeen_, bulkText_;
    Json bulkValue_;
    bool bulkClear_ = false, bulkCells_ = false;
    std::string csvPath_;
    bool csvReplace_ = false;
    Json listValue_, listFrom_;  // the entries being edited, and the cell when the popup opened
    Json columnFrom_;            // the definition the text of the edit column popup was made of
    // The number being dragged. Told of again in every build of the drag: one that is not, is over.
    struct Drag {
        bool on = false, told = false;
        std::string row, column;
        std::uint64_t generation = 0;
        Json from;  // what the cell held, null when nothing
    } drag_;

    // The lists of the popups and of the toolbar.
    std::vector<toolui::DropOption> fileOptions_;
    std::uint64_t filesRevision_ = 0;
    std::vector<toolui::SearchEntry> choices_;
    std::uint64_t choicesRevision_ = 0;
    std::string choicesOf_;
    toolui::VectorModel problemRows_, usedByRows_;
    toolui::Selection problemSelection_, usedBySelection_;
    std::vector<TableModel::Problem> problems_;
    std::uint64_t problemsSeen_ = ~std::uint64_t{0}, usedBySeen_ = ~std::uint64_t{0};
};

}  // namespace fa::editor
