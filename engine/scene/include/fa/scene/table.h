// Data tables: a `*.table.json` file is a typed table of game data (items, enemies, recipes, loot, levels' tuning), the way a
// designer keeps it in a spreadsheet, with a schema the engine checks. A script asks it `data.table("items").get("sword")`;
// docs/DATA_TABLES.md is the format and the reference, this header is the data model and the entry points every part of M104 shares.
//
// The file is JSON with a `columns` schema and the `rows`. parse_table() turns it into a TableDoc and validates the whole document at
// once: every problem is listed with the file and the JSON pointer, what is wrong, how to fix it and a "did you mean" (TableIssue,
// like TimelineIssue and SongIssue). Values are stored as Json in the column's own kind, already converted and range-checked, so a
// reader never sees a `"10"` where a column says `int`. Computed columns are expressions of fa/scene/expr.h evaluated over the row.
// parse_table(), validate_table() and the lookups are PURE: no clock, no random numbers, no world.
//
// ---- What this header fixes, by name, so every package agrees ----
// Implemented by 104.4a (engine/scene/src/table.cpp): parse_table, validate_table, load_table, clear_table_cache, table_cell,
//   table_row_json, table_text_key, table_to_csv, table_from_csv, print_table.
// Commands:
//   runtime (engine/runtime/src/data_commands.cpp; the player has them; the JS API `data` calls them) - 104.4b, read-only:
//     data.list {table?}                              -> every table of the project (name, path, doc, rows, columns), or the ids of one
//     data.get {table, row, column?, raw?, orNull?}   -> one row (an object, computed columns included) or one cell
//     data.query {table, where?, sort?, limit?, raw?} -> rows, filtered by an expr condition (`price > 10 and rarity == "rare"`)
//   Not available yet (104.4c): data.check {path?}, the project.validate hook.
//   authoring (tools/authoring; they write project files) - 104.4c:
//     data.create   data.add_column   data.set_column   data.remove_column   data.rename_column
//     data.add_row   data.set_cell   data.remove_row   data.move_row   data.import_csv   data.export_csv   data.restore
// Event: "data.reloaded" {table, path} when hot reload read a table again (a version with an error keeps the old rows, no event).
// Script API (104.4b): `import { data } from "factoria"`; `data.table("items")` returns a handle with
//     .get(id) -> row object | null        .has(id)        .ids()        .rows()        .count
//     .find(column, value) -> first row | null      .where(exprText) -> rows      .query({where, sort, limit}) -> rows
//     .column(name) -> every value, in row order
//   and `data.get("items", "sword", "price")` for one cell, `data.tables()` for the list. Rows come back as plain objects
//   {column: value}, a `row` column holds the referenced row's id (`data.table("loot").get(row.drops)` follows it), a list
//   column is an array.
// Localization: a column with `"localized": true` is read through the locale: the key is table_text_key(table, id, column)
//   = "data.<table>.<id>.<column>" (docs/DATA_TABLES.md, "Localization").
// Project hooks (not available yet, 104.4c): project.validate checks every *.table.json; project.graph kind "data" (which tables a table
//   points to). `*.table.json` files live anywhere under assets/ (assets/data/ by convention).
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/expr.h"

namespace fa {

inline constexpr const char* kTableSuffix = ".table.json";
constexpr int kTableFormat = 1;

// ------------------------------------------------------------------------------------------------------------ limits --
// Deterministic counts, never times; a table over a limit is an error that names the limit (tests stay far below them).
constexpr int kTableMaxFileBytes = 8 * 1024 * 1024;
constexpr int kTableMaxColumns = 64;
constexpr int kTableMaxRows = 20000;
constexpr int kTableMaxListLength = 256;
constexpr int kTableMaxTextBytes = 4000;
constexpr int kTableMaxEnumValues = 64;
constexpr int kTableMaxRefDepth = 8;  // how many `row` columns a computed column may follow (`weapon.ammo.damage` = 2)

// -------------------------------------------------------------------------------------------------------------- issues --
// One problem of a table. `file` is the project path; `pointer` is the JSON pointer of the value ("/rows/3/price"); `row` and
// `column` are filled in (row id and column name) when the problem is in a cell, so a table editor can select it.
struct TableIssue {
    std::string file;
    std::string pointer;
    std::string row;     // the row's id, "" when the problem is not in one row
    std::string column;  // the column's name, "" when the problem is not in one column
    std::string code;  // short stable name: "unknown-column", "duplicate-id", "bad-value", "unknown-row", "cycle", ...
    std::string message;
    std::string hint;
};

// "<file>: <pointer>: <message> <hint>": the message every command and CLI shows for an issue.
std::string table_issue_text(const TableIssue& issue);

// ------------------------------------------------------------------------------------------------------------- the model --
// The kind of value a column holds (the JSON `type` string is in the comment).
enum class TableColumnType {
    Id,  // "id": text, unique in the table, the row's name: letters, digits, `_` `-` (no `.`: it separates the parts of a localization key); exactly one column, the first
    Text,    // "text": any text (optionally `localized`)
    Int,     // "int": a whole number (a JSON number with no fraction), optional min / max
    Number,  // "number": any finite number, optional min / max
    Bool,    // "bool": true or false
    Enum,    // "enum": one of `values`, stored as that text
    Color,   // "color": "#rrggbb" or "#rrggbbaa", stored lower case
    Asset,  // "asset": a project path of an `assetType` file ("texture", "audio", "mesh", "scene", "prefab", ... or "any")
    Row,       // "row": the id of a row of another table (`table`), checked when the tables are checked together
    List,      // "list": an array of `of` (a column type without list or computed), at most kTableMaxListLength entries
    Computed,  // "computed": not stored; the value of an expression over the row's other columns (expr.h)
};
const char* table_column_type_name(TableColumnType t);  // the JSON `type` string
std::optional<TableColumnType> table_column_type_from_name(std::string_view name);

// The settings of one scalar kind, shared by a column and by the elements of a `list` column.
struct TableValueSpec {
    TableColumnType type = TableColumnType::Text;
    std::optional<double> min, max;   // Int, Number (and the length of a Text: no)
    std::vector<std::string> values;  // Enum
    std::string assetType;            // Asset
    std::string table;                // Row: the id column of that table holds the value
};

struct TableColumn {
    std::string name;       // letters, digits, `_`, starting with a letter or `_`; unique in the table (case-sensitive)
    std::string doc;        // what the column means: shown by the editor, listed by data.tables, read by AIs
    TableValueSpec spec;    // for a List column, `item` is the element
    TableValueSpec item;    // List: the kind of every element
    bool required = false;  // true: a row must set it; false: a missing cell takes `defaultValue`
    Json
        defaultValue;  // null = the kind's zero (0, "", false, first enum value, empty list, "#ffffff"); Row has no zero
    bool localized = false;  // Text (and List of Text): read through the locale (see the header comment)
    bool unique = false;     // no two rows have the same value (Id is always unique)
    std::string expr;        // Computed: the expression
    Expr compiled;           // Computed: `expr` parsed (bare names; a `column` or `rowColumn.column` of this table)
    TableColumnType resultType =
        TableColumnType::Number;  // Computed: Number, Text or Bool, taken from `result` in the file
};

struct TableRow {
    std::string id;
    std::vector<Json>
        cells;      // one per column, in column order; a Computed column's cell is null here (table_cell computes it)
    int index = 0;  // the position in `rows` (the pointer is "/rows/<index>")
};

struct TableDoc {
    std::string file;  // the path it was read from ("" for text with no file)
    std::string
        name;  // the table's name, the first word of `fa.data.table("name")`: `name` in the file, else the file stem
    std::string doc;  // what the table holds
    std::vector<TableColumn> columns;
    std::vector<TableRow> rows;
    std::int64_t mtime = 0;  // when it was loaded from a file (load_table); 0 otherwise
    // id -> index into `rows`, filled by parse_table. row_index tries it first and trusts a hit only when that row really has the
    // id; a miss or a stale entry (rows renamed, moved, added or removed after parsing, or a document built by hand) falls back
    // to a scan, so the answer is always right and the map only makes the usual lookup fast.
    std::unordered_map<std::string, int> rowIds;

    int column_index(std::string_view column) const;  // -1 when there is none
    int row_index(
        std::string_view id) const;  // -1 when there is none (a hash lookup when `rowIds` is current, else a scan)
    const TableColumn* find_column(std::string_view column) const;
    const TableRow* find_row(std::string_view id) const;
};

// What a table can ask about the others: `row` columns and `a.b` names in computed columns read another table.
struct TableSet {
    std::vector<std::shared_ptr<const TableDoc>> tables;
    const TableDoc* find(std::string_view name) const;
};

// ------------------------------------------------------------------------------------------------------------------ read --
// Parses and validates one table document. It never throws and never stops at the first problem: `issues` gets every one, and the
// result is an error (the first issue as Error with the full list in `issues`) when any is an error. What it checks: the JSON shape and
// the `format`, the column names and kinds, every cell against its column (a kind, a range, an enum value, a color, a path form), unique
// ids and unique columns, required cells, list lengths, computed expressions (parse errors with the column of the text inside the
// expression, unknown columns with "did you mean", a cycle between computed columns, a result of a kind other than `result`).
// References to other tables are NOT checked here (the tables may not be loaded): validate_table does that.
Result<std::shared_ptr<const TableDoc>> parse_table(const Json& json, std::string_view file,
                                                    std::vector<TableIssue>* issues = nullptr);

// The problems that need the other tables: a `row` cell whose id is not in its table (with "did you mean"), a `row` column that
// names a table that does not exist, a computed column whose `a.b` names are not columns of the table `a` points to. A loop
// through computed columns of different tables is not found here: it is reported when a cell is read (table_cell). `asset_exists` (optional) is asked about every `asset` cell; false is a warning-free error "asset not found".
std::vector<TableIssue> validate_table(const TableDoc& doc, const TableSet& others,
                                       const std::function<bool(const std::string&)>& asset_exists = {});

// The value of one cell as a reader sees it: a stored cell as written, a Computed column evaluated for that row (so a computed price
// may be read like a stored one), a missing cell its default. An error names the table, row and column and says what failed
// (a division by zero in an expression, a row that points nowhere). `others` is needed only for `row` navigation.
Result<Json> table_cell(const TableDoc& doc, const TableRow& row, std::string_view column, const TableSet& others = {});

// A row as the plain object a script gets: {column: value} in column order, computed columns evaluated, the id under the id column.
Result<Json> table_row_json(const TableDoc& doc, const TableRow& row, const TableSet& others = {});

// The text of the table in the canonical form (2-space JSON, keys in the order of docs/DATA_TABLES.md, rows in order): reading
// it back gives the same document. The authoring commands write this.
std::string print_table(const TableDoc& doc);

// "data.<table>.<id>.<column>": the localization key of a `localized` text cell (locales/<lang>.json holds
// {"data": {"<table>": {"<id>": {"<column>": "..."}}}}). An element of a list of text (`element` from 1) adds ".<element>".
std::string table_text_key(std::string_view table, std::string_view id, std::string_view column, int element = 0);

// CSV (fa/core/csv.h): the header row holds the column names, one row per table row, a list cell is its elements joined by `|`
// (a `|` in a text element is written `\|` and a backslash `\\`; a list of one empty text is `\e`, an empty cell is `[]`), a bool `true`/`false`, a color its #hex. table_to_csv leaves computed columns out unless
// asked; table_from_csv returns the `rows` of a table for the given schema, with an error for the first bad cell or repeated id or `unique` value (CSV line and
// field number in the message). The columns of the schema decide the types; extra CSV columns are an error with "did you mean".
std::string table_to_csv(const TableDoc& doc, bool includeComputed = false, char delimiter = ',');
Result<std::vector<TableRow>> table_from_csv(const TableDoc& schema, std::string_view csv, std::string_view file = {});

// Reads, parses and caches `path` (a project path), by path, modification time and size, like load_timeline. `issues` gets every
// problem (the error return carries the first).
Result<std::shared_ptr<const TableDoc>> load_table(std::string_view path, std::vector<TableIssue>* issues = nullptr);
void clear_table_cache();

}  // namespace fa
