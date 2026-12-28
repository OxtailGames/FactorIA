// The model of the Table panel (table_panel.cpp, docs/editor/EDITOR_PANELS.md "Table panel"): a data table (`*.table.json`,
// fa/scene/table.h) as the panel shows it, with no ImGui and no commands, so it is unit-tested (tests/table_model_tests.cpp).
//
// What it holds: the parsed document, the problems data.check found (a mark per cell), the values of the computed columns (read
// by the panel with data.query: a computed cell is not stored), the sort (several columns, the order rules of data.query), the
// filter (text, one value per column, only rows with problems) and the selection (rows, a rectangle of cells). The rows the user
// sees are `view()`, indices into the document's rows. Nothing here writes a file: an edit is a data.* command whose arguments the
// model can build (bulk_set_args, new_row_args, ...), and the panel runs it.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/table.h"

namespace fa::editor {

// A problem of one cell (or of a row, or of the file) found by data.check or by reading a computed cell.
struct TableMark {
    bool error = true;  // false: a warning
    std::string code, message, hint;
};

struct TableSortKey {
    std::string column;  // by name: a sort survives a change of the schema when the column is still there
    bool descending = false;
    bool operator==(const TableSortKey& o) const { return column == o.column && descending == o.descending; }
};

struct TableFilter {
    std::string text;                            // every cell's text and the id contain it (case ignored)
    std::map<std::string, std::string> columns;  // column name -> the value its cell must show (see matches())
    bool problemsOnly = false;                   // only rows with a mark (error or warning)
    bool empty() const { return text.empty() && columns.empty() && !problemsOnly; }
};

enum class TablePick {
    Replace,  // a click: only this row
    Toggle,   // Ctrl click: add or remove this row
    Range,    // Shift click: every visible row between the last clicked row and this one
};

// A cell: `row` indexes the document's rows (not the view), `column` its columns.
struct TableCellRef {
    int row = -1;
    int column = -1;
    bool operator==(const TableCellRef& o) const { return row == o.row && column == o.column; }
};

// The values of the computed columns, by column then row (empty for a stored column).
using TableComputed = std::vector<std::vector<Json>>;

// What the rows shown are made of. It holds what it reads, so a worker can run table_view() while the model changes.
struct TableViewInput {
    std::shared_ptr<const TableDoc> doc;
    std::shared_ptr<const TableComputed> computed;          // null: none read
    std::shared_ptr<const std::set<std::string>> problems;  // ids of the rows with a mark (only for problemsOnly)
    std::vector<TableSortKey> sort;
    TableFilter filter;
};
// The rows that pass the filter, in the order of the sort (document indices). Empty once `cancel` is set.
std::vector<int> table_view(const TableViewInput& input, const std::atomic<bool>* cancel = nullptr);

class TableModel {
public:
    // ---- loading ------------------------------------------------------------------------------------------------------
    // Reads `text` (the file's) with the engine's own parser. On failure the previous document is dropped, load_issues() lists every
    // problem (pointer, row, column, fix) and the error is the first of them. The sort, the filter and the selection are kept for
    // the columns and rows that are still there (rows by id).
    Result<void> load_text(std::string_view text, std::string_view file);
    bool loaded() const { return doc_ != nullptr; }
    const TableDoc& doc() const { return *doc_; }
    const std::shared_ptr<const TableDoc>& shared_doc() const { return doc_; }
    const std::vector<TableIssue>& load_issues() const { return loadIssues_; }
    const Json& json() const { return json_; }  // the file as written (null when it did not parse)
    Json column_json(int column) const;         // the column as written in the file (null when unknown)
    // The state of the file on disk the document came from (`fingerprint`: size and modification time as the caller likes), and
    // whether `text` is the same text as the one loaded (a reload that changes nothing keeps everything as it is).
    void set_fingerprint(std::string fingerprint) { fingerprint_ = std::move(fingerprint); }
    const std::string& fingerprint() const { return fingerprint_; }
    bool changed_on_disk(const std::string& fingerprint) const { return fingerprint != fingerprint_; }
    bool same_text(std::string_view text) const;

    int rows() const { return doc_ ? int(doc_->rows.size()) : 0; }
    int columns() const { return doc_ ? int(doc_->columns.size()) : 0; }
    bool is_computed(int column) const;
    bool is_list(int column) const;
    int column_index(std::string_view name) const { return doc_ ? doc_->column_index(name) : -1; }

    // ---- values -------------------------------------------------------------------------------------------------------
    // The values of the computed columns: the `rows` array of a data.query answer (every row, in file order, computed columns
    // evaluated). False (and nothing taken) when it does not fit the document.
    bool set_computed(const Json& queryRows);
    void adopt_computed(TableComputed values);  // by column then row, evaluated by the caller
    void clear_computed();
    // One computed cell read on its own (data.get), when the whole data.query failed: the other computed cells stay unread (null).
    bool set_computed_cell(int row, int column, const Json& value);
    bool has_computed_values() const { return computedSet_; }
    // The value of a cell: a stored cell as written (a missing cell shows its default), a computed cell from set_computed (null
    // before it was read).
    Json cell_value(int row, int column) const;
    // What a cell shows until the file is read again (the value an edit just wrote). Sort and filter do not look at it.
    void overlay_cell(int row, int column, Json value);
    // What the cell shows as text, also what the filter and the text search look at: numbers without a trailing ".0", a list its
    // elements joined by ", ", a bool true / false, a null "".
    std::string cell_text(int row, int column) const;

    // ---- problems -----------------------------------------------------------------------------------------------------
    // The answer of data.check ({errors, warnings}: each {file, pointer, row, column, code, message, hint}); the entries of this
    // document's file become marks. Replaces the earlier marks (the ones from computed cells stay until set_computed).
    void set_checks(const Json& checkResult);
    void clear_checks();
    // A computed cell that could not be read: shown like any other problem of the cell.
    void add_cell_error(int row, int column, std::string message, std::string hint = {});
    // The marks of a cell, errors first; empty when there is none.
    std::vector<TableMark> marks(int row, int column) const;
    const TableMark* first_mark(int row,
                                int column) const;  // the first of marks() or null; valid until the next change
    bool row_has_problem(int row) const;            // any mark of any cell of the row, or of the row itself
    const std::vector<TableMark>& table_marks() const { return tableMarks_; }  // not about one row
    int error_count() const { return errors_; }
    int warning_count() const { return warnings_; }
    // The problems as one line each, "row 'sword', column 'price': message hint" (the panel's list), in file order of the rows.
    struct Problem {
        int row = -1;  // -1: not about a row
        int column = -1;
        TableMark mark;
    };
    std::vector<Problem> problems() const;

    // ---- sort and filter ----------------------------------------------------------------------------------------------
    // data.query's order: numbers by value, text by bytes, an enum in the order its values are declared; several columns break
    // ties in the order given and rows that tie keep the file's order. A list column cannot be sorted (ignored).
    void set_sort(std::vector<TableSortKey> keys);
    const std::vector<TableSortKey>& sort() const { return sort_; }
    // A click on a column's header: ascending, then descending, then off. `additive` (Shift) keeps the other keys and changes only
    // this one; a plain click makes it the only key.
    void toggle_sort(const std::string& column, bool additive);
    void set_filter(TableFilter filter);
    const TableFilter& filter() const { return filter_; }
    // Whether a cell's text passes a column filter: an enum or bool must be the same text (case ignored), others contain it.
    bool matches_column(int row, int column, std::string_view wanted) const;
    // The rows shown, as indices into the document, in display order.
    const std::vector<int>& view() const;
    int view_position(int row) const;  // the position of a document row in view(), -1 when it is filtered out
    // Deferred: a change of the sort or the filter leaves view() as it was until the caller, who computes the new one with
    // table_view(view_input()) (on a worker), gives it to adopt_view().
    void set_deferred(bool deferred) { deferred_ = deferred; }
    bool deferred() const { return deferred_; }
    bool view_stale() const { return viewDirty_; }
    TableViewInput view_input() const;
    void adopt_view(std::vector<int> rows) const;
    std::uint64_t view_revision() const { return viewRevision_; }  // another number whenever view() is another

    // ---- selection ----------------------------------------------------------------------------------------------------
    // A selection made elsewhere (the panel's grid): these rows, and in each of them the cells from column `first` to
    // `last` (-1: no cells).
    void set_picks(const std::vector<int>& rows, int primary, int first, int last);
    void select_row(int row, TablePick how);
    void select_all_visible();
    void clear_selection();
    bool is_selected(int row) const { return selectedRows_.count(row) != 0; }
    // The selected rows that are in the view, in view order. A row that a filter hides is not part of what an edit changes.
    std::vector<int> selected_rows() const;
    int primary_row() const { return primaryRow_; }  // the row clicked last (-1 none)
    // A rectangle of cells: select_cell starts it, with `extend` it grows from where it started.
    void select_cell(int row, int column, bool extend);
    void clear_cells();
    bool cell_selected(int row, int column) const;
    std::vector<TableCellRef> selected_cells() const;  // view order, then column order
    TableCellRef current_cell() const { return cursor_; }
    // The rows an edit of "the selection" changes: the selected rows, else the rows of the cell rectangle.
    std::vector<int> target_rows() const;

    // ---- edits (the arguments of the data.* commands; the panel runs them) -------------------------------------------------
    // data.set for one cell. `value` null clears it.
    Json set_args(int row, int column, const Json& value) const;
    // data.set `cells` for column `column` of every target row (one command, all or none). An error says what is wrong: nothing
    // selected, a computed column, the id column (ids are unique: Rename), a unique column with several rows, more cells than the
    // command takes.
    Result<Json> bulk_set_args(const std::string& column, const Json& value) const;
    // data.set `cells` for the cell rectangle: every selected cell of a stored column gets `value` (a mixed rectangle of different
    // kinds is the caller's to avoid: the command checks each cell against its column).
    Result<Json> cells_set_args(const Json& value) const;
    // data.add for one row: `row` is {id, columns...}; `after` the id the row goes after ("" = the end).
    Json new_row_args(const Json& row, const std::string& after = {}) const;
    // data.remove for the target rows (or `ids`).
    Result<Json> remove_args(bool force) const;
    Json remove_ids_args(const std::vector<std::string>& ids, bool force) const;
    Json rename_args(const std::string& id, const std::string& to) const;
    // The cells a new row must give: every stored column that is required and has no default, with a plausible value.
    Json required_template() const;
    // An id no row has: `base`, else base2, base3, ...
    std::string suggest_row_id(const std::string& base) const;
    // The text the localization key of a localized text cell (table_text_key).
    std::string localization_key(int row, int column, int element = 0) const;

    static constexpr int kMaxBulkCells = 5000;  // what data.set takes in one call

private:
    void rebuild_view() const;
    void set_problem_row(const std::string& id);

    std::shared_ptr<const TableDoc> doc_;
    Json json_;
    std::vector<TableIssue> loadIssues_;
    std::string fingerprint_;
    std::size_t textHash_ = 0;
    std::size_t textSize_ = 0;
    bool haveText_ = false;

    std::shared_ptr<TableComputed> computed_;  // copied before a change while a worker holds it
    std::map<std::pair<int, int>, Json> overlay_;
    bool computedSet_ = false;
    std::map<std::pair<std::string, std::string>, std::vector<TableMark>> cellMarks_;  // (row id, column name) -> marks
    std::map<std::pair<std::string, std::string>, std::vector<TableMark>> computedMarks_;
    std::shared_ptr<std::set<std::string>> problemRows_;  // ids of the rows with a mark
    std::vector<TableMark> tableMarks_;
    int errors_ = 0, warnings_ = 0;

    std::vector<TableSortKey> sort_;
    TableFilter filter_;
    mutable bool viewDirty_ = true;
    mutable std::vector<int> view_;
    mutable std::vector<int> pos_;  // document row -> position in view_ (-1 hidden)
    mutable std::uint64_t viewRevision_ = 0;
    bool deferred_ = false;
    int pickFirst_ = -1, pickLast_ = -1;  // set_picks: the columns of the picked cells

    std::set<int> selectedRows_;
    int primaryRow_ = -1;
    int anchorRow_ = -1;
    TableCellRef anchorCell_, cursor_;
};

// The kind's zero: 0, "", false, the first enum value, "#ffffff", an empty list (an asset or a row has none: "").
Json table_zero_value(const TableValueSpec& spec);
// "#rrggbb" or "#rrggbbaa" to four floats (false when it is not one) and back (`alpha`: write the alpha digits).
bool table_color_to_rgba(std::string_view hex, float out[4]);
std::string table_rgba_to_color(const float rgba[4], bool alpha);
// The settings to send to data.set_column to turn the column `before` into `after` (both as in the file, the name left out): every
// key whose value differs, and null for a key `after` no longer has (data.set_column removes a setting set to null).
Json table_column_spec_diff(const Json& before, const Json& after);
// What data.set_column gets for an edited column: the changed settings only, except when the `type` changes. A column of another type
// keeps only its name, doc, required, unique and localized, so then every setting of `after` (but the name) is sent.
Json table_column_edit_spec(const Json& before, const Json& after);

// The text of a JSON cell as the table shows it (the model's cell_text for a value without a column).
std::string table_value_text(const Json& value);

// ---- text from outside: a typed cell, a paste --------------------------------------------------------------------------
// What `text` means in a cell of `column`: null for "" (the cell takes the default again), a number for a number column, one
// of the values of an enum (case ignored), a list as JSON or as "a, b". The command still checks limits and references.
Result<Json> table_parse_cell(const TableColumn& column, std::string_view text);
// The text of a spreadsheet's clipboard: rows by newlines (CRLF too), cells by tabs; a cell that starts with a quote goes on
// to the closing one, with "" for a quote inside. A newline at the end adds no row.
std::vector<std::vector<std::string>> table_parse_tsv(std::string_view text);
// The `cells` of data.set for a paste of `text` over the selection: `rows` are the selected document rows in view order,
// `first` and `last` the selected columns. One value fills all of them; a block goes down the view and to the right from the
// first selected cell, cut at the edges. The id and computed columns are left as they are. An error names the row and column
// of the first value that does not fit, and then nothing is written.
Result<Json> table_plan_paste(const TableDoc& doc, const std::vector<int>& view, const std::vector<int>& rows,
                              int first, int last, std::string_view text);
inline constexpr std::size_t kTableMaxPasteCells = 100000;

}  // namespace fa::editor
