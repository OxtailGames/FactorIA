// The commands that make, edit, import, export and check data tables (*.table.json, docs/DATA_TABLES.md, "9. Commands and the editor panel"): data.create,
// data.set, data.add, data.remove, data.rename_row, data.import_csv, data.export_csv, data.check and data.restore.
//
// Like the timeline.* commands (timeline_commands.cpp), every edit reads the file as JSON, changes the document and parses the
// result with the game's own parser (parse_table: the same errors a game gives, with the JSON pointer, the row and the column) and
// with validate_table against the other tables of the project (a `row` cell whose row is not there, an asset that does not exist:
// only problems the edit adds refuse it, so a table that already had one can still be fixed). Only then the file is written, in
// the canonical form of print_table, atomically (fs::write_text). A refused edit leaves every file byte for byte as it was. The
// result of each writing command carries `undo`: data.restore with the whole previous text of every file it touched (null for a
// file that did not exist); running it returns its own `undo`, the redo.
#include <algorithm>
#include <map>
#include <optional>
#include <set>

#include "authoring_internal.h"
#include "fa/authoring/table_check.h"
#include "fa/core/csv.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/table.h"

namespace fa {

namespace {

constexpr int kMaxCellsPerCall = 5000;      // cells of one data.set
constexpr int kMaxRestoreFiles = 100;       // files of one data.restore
constexpr std::size_t kMaxListedRefs = 20;  // references listed in a refusal

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

std::string files_hint() {
    return "Tables end in .table.json and live under assets/, e.g. assets/data/items.table.json.";
}

Json issue_json(const TableIssue& i) {
    return Json::object({{"file", i.file},
                         {"pointer", i.pointer},
                         {"row", i.row},
                         {"column", i.column},
                         {"code", i.code},
                         {"message", i.message},
                         {"hint", i.hint}});
}

Json issues_json(const std::vector<TableIssue>& v) {
    Json a = Json::array();
    for (std::size_t i = 0; i < v.size() && i < 100; ++i) a.push_back(issue_json(v[i]));
    return a;
}

[[noreturn]] void refuse(const std::string& what, const std::vector<TableIssue>& issues, const std::string& hint) {
    std::string text = what;
    if (!issues.empty()) text += " " + table_issue_text(issues[0]);
    if (issues.size() > 1) text += " (and " + std::to_string(issues.size() - 1) + " more in `issues`)";
    throw CommandError("invalid_argument", text, hint, Json::object({{"issues", issues_json(issues)}}));
}

[[noreturn]] void bad_arg(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", message, hint);
}

bool asset_exists(const std::string& p) {
    auto norm = fs::normalize_checked(p);
    return norm.ok() && !norm->empty() && fs::exists(*norm);
}

// ------------------------------------------------------------------------------------------------------ the arguments --

std::string need_string(const Json& a, const char* key, const char* hint) {
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        bad_arg(std::string("Missing '") + key + "'.", hint);
    return a[key].get<std::string>();
}

// The `table` argument as a project path: a project path (it has a `/` or ends in .table.json), or the file's stem.
std::string table_path(const Json& a, const char* command, bool writing) {
    std::string t = need_string(
        a, "table", "Pass the table's name (the file name without .table.json, e.g. \"items\") or its path.");
    if (t.find('/') != std::string::npos || ends_with(to_lower(t), kTableSuffix)) {
        std::string path;
        if (writing) {
            path = resolve_caller_project_path(t, command);
        } else {
            auto norm = fs::normalize_checked(t);
            if (!norm.ok() || norm->empty())
                bad_arg("'" + t + "' is outside the project.",
                        "Use a project-relative path such as assets/data/items.table.json.");
            path = *norm;
        }
        if (!ends_with(to_lower(path), kTableSuffix)) bad_arg("'" + path + "' is not a table file name.", files_hint());
        if (!fs::exists(path)) {
            std::vector<std::string> stems = list_table_files();
            throw CommandError("not_found", "Table file '" + path + "' does not exist. " + did_you_mean(path, stems),
                               "data.create {path, columns} makes a new one. " + files_hint());
        }
        return path;
    }
    const TableFileLookup found = find_table_file(t);
    if (found.path.empty()) throw CommandError("not_found", found.error, found.hint);
    return writing ? resolve_caller_project_path(found.path, command) : found.path;
}

// A table to edit: it must be valid (an edit never reads a field of a document the parser refuses).
TableFile load_for_edit(const std::string& path) {
    TableFile f = read_table_file(path);
    if (!f.doc)
        refuse(
            path + " is not a valid table, so it is not edited.", f.issues,
            "Fix the file first (data.check lists every problem), or rewrite it with data.create {overwrite: true}.");
    return f;
}

// Every table of the project (the ones that parse), for the `row` columns that point at other tables.
struct Project {
    std::vector<TableFile> files;
    Project() {
        for (const std::string& f : list_table_files()) files.push_back(read_table_file(f));
    }
    // The tables of the project, with `replace` (path -> edited document) standing in for the files it names.
    TableSet set(const std::map<std::string, std::shared_ptr<const TableDoc>>& replace = {}) const {
        TableSet s;
        std::set<std::string> used;
        for (const TableFile& f : files) {
            if (const auto it = replace.find(f.path); it != replace.end()) {
                s.tables.push_back(it->second);
                used.insert(f.path);
            } else if (f.doc) {
                s.tables.push_back(f.doc);
            }
        }
        for (const auto& [path, doc] : replace)
            if (!used.count(path)) s.tables.push_back(doc);
        return s;
    }
    const TableFile* find(const std::string& path) const {
        for (const TableFile& f : files)
            if (f.path == path) return &f;
        return nullptr;
    }
};

std::string issue_key(const TableIssue& i) { return i.code + "|" + i.row + "|" + i.column + "|" + i.message; }

// ------------------------------------------------------------------------------------------------------------- writing --

struct Change {
    std::string path;
    std::optional<std::string> before;  // nullopt: the file did not exist
    std::string text;
};

std::optional<std::string> read_before(const std::string& path) {
    if (!fs::exists(path)) return std::nullopt;
    // Bytes, not read_text: a file with a byte-order mark gets it back from the undo. A file that exists but cannot be read
    // is an error: an undo that deleted it would lose the original.
    auto t = fs::read_bytes(path);
    if (!t.ok())
        throw CommandError("failed", path + ": " + t.error().message,
                           "The file exists but cannot be read, so it is not replaced; check its permissions.");
    return std::string(t->begin(), t->end());
}

Json undo_of(const std::vector<Change>& changes) {
    Json files = Json::array();
    for (const Change& c : changes)
        files.push_back(Json::object({{"path", c.path}, {"text", c.before ? Json(*c.before) : Json(nullptr)}}));
    return Json::object({{"command", "data.restore"}, {"args", Json::object({{"files", files}})}});
}

void put_file(const std::string& path, const std::optional<std::string>& text) {
    if (text) {
        if (auto w = fs::write_text(path, *text); !w.ok())
            throw CommandError("failed", path + ": " + w.error().message,
                               w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
    } else if (fs::exists(path)) {
        std::error_code ec;
        fs::remove_file(fs::resolve(path), ec);
        if (ec) throw CommandError("failed", path + ": " + ec.message(), "Check that the file is not open elsewhere.");
    }
}

// Writes every change; when one fails, the ones already written are put back, so a command never half-applies.
void write_changes(const std::vector<Change>& changes) {
    std::size_t done = 0;
    try {
        for (; done < changes.size(); ++done) put_file(changes[done].path, changes[done].text);
    } catch (const CommandError&) {
        for (std::size_t i = 0; i < done; ++i) {
            try {
                put_file(changes[i].path, changes[i].before);
            } catch (const CommandError&) {
            }
        }
        clear_table_cache();
        throw;
    }
    clear_table_cache();
}

// The edited JSON of `path` as a Change: parsed (every problem listed), checked against the other tables (only problems the
// edit adds), printed in canonical form.
using DocMap = std::map<std::string, std::shared_ptr<const TableDoc>>;

// `others`: other files of the same command, already edited, that the check must see (data.rename_row).
// `allowDangling`: ids whose "is not a row" problems are not refused (data.remove with force).
Change prepare(const std::string& path, const Json& edited, const TableFile* before, const Project& project,
               std::shared_ptr<const TableDoc>* docOut = nullptr, const DocMap* others = nullptr,
               const std::set<std::string>* allowDangling = nullptr) {
    std::vector<TableIssue> issues;
    auto parsed = parse_table(edited, path, &issues);
    if (!parsed.ok()) {
        if (issues.empty())
            issues.push_back({path, "", "", "", "invalid", parsed.error().message, parsed.error().hint});
        refuse("The edit would make the table invalid, so nothing was written.", issues,
               "Fix the values named in `issues` and call again; the file is unchanged.");
    }
    std::shared_ptr<const TableDoc> doc = *parsed;
    DocMap replace = others ? *others : DocMap{};
    replace[path] = doc;
    const TableSet after = project.set(replace);
    std::set<std::string> known;
    if (before && before->doc)
        for (const TableIssue& i : validate_table(*before->doc, project.set(), asset_exists))
            known.insert(issue_key(i));
    std::vector<TableIssue> added;
    for (const TableIssue& i : validate_table(*doc, after, asset_exists))
        if (!known.count(issue_key(i))) {
            if (allowDangling && i.code == "unknown-row") {
                bool dangling = false;
                for (const std::string& id : *allowDangling)
                    if (i.message.find("'" + id + "' is not a row of table") != std::string::npos) dangling = true;
                if (dangling) continue;
            }
            added.push_back(i);
        }
    if (!added.empty())
        refuse("The edit refers to something that is not in the project, so nothing was written.", added,
               "Fix the values named in `issues` (a row id, a table or a file that exists) and call again.");
    if (docOut) *docOut = doc;
    Change c;
    c.path = path;
    c.before = before ? std::optional<std::string>(before->text) : read_before(path);
    c.text = print_table(*doc);
    return c;
}

// -------------------------------------------------------------------------------------------------------------- rows --

const std::string& id_column(const TableDoc& doc) { return doc.columns[0].name; }

std::vector<std::string> row_ids(const TableDoc& doc) {
    std::vector<std::string> out;
    for (const TableRow& r : doc.rows) out.push_back(r.id);
    return out;
}

std::vector<std::string> column_names(const TableDoc& doc, bool storedOnly) {
    std::vector<std::string> out;
    for (const TableColumn& c : doc.columns)
        if (!storedOnly || c.spec.type != TableColumnType::Computed) out.push_back(c.name);
    return out;
}

const TableRow& need_row(const TableDoc& doc, const std::string& id) {
    const TableRow* r = doc.find_row(id);
    if (!r)
        throw CommandError("not_found",
                           "Table '" + doc.name + "' has no row '" + id + "'. " + did_you_mean(id, row_ids(doc)),
                           "data.check lists the table's problems; the table file lists the row ids.");
    return *r;
}

// `row` (one) or `rows` (a list) of ids or objects; at most one of them.
std::vector<Json> row_args(const Json& a, bool objects) {
    const bool one = a.contains("row"), many = a.contains("rows");
    if (one && many)
        bad_arg("Both 'row' and 'rows' are given.", "Pass one row in 'row', or a list in 'rows', not both.");
    if (!one && !many)
        bad_arg("Missing 'row' or 'rows'.", objects
                                                ? "Pass the new row as an object in 'row', or a list of them in 'rows'."
                                                : "Pass a row id in 'row', or a list of ids in 'rows'.");
    std::vector<Json> out;
    if (one) {
        out.push_back(a["row"]);
    } else {
        if (!a["rows"].is_array())
            bad_arg("'rows' must be a list.", "Pass [\"id1\", \"id2\"] (or objects for data.add).");
        for (const Json& r : a["rows"]) out.push_back(r);
    }
    if (out.empty()) bad_arg("'rows' is empty.", "Name at least one row.");
    if (out.size() > std::size_t(kTableMaxRows))
        bad_arg("Too many rows in one call.", "At most " + std::to_string(kTableMaxRows) + ".");
    for (const Json& r : out)
        if (objects ? !r.is_object() : !r.is_string())
            bad_arg(std::string("A row must be ") + (objects ? "an object {column: value}" : "an id (text)") +
                        ", got " + describe_json_value(r) + ".",
                    objects ? "Write {\"id\": \"sword\", \"price\": 120}." : "Write the row's id: \"sword\".");
    return out;
}

// The rows that point at `ids` of `target`, in every table of the project.
struct Reference {
    std::string file, table, row, column;
    int rowIndex = 0;
    int element = -1;  // the index in a list cell, -1 for a plain `row` cell
};

std::vector<Reference> references_to(const Project& project, const TableDoc& target, const std::set<std::string>& ids,
                                     const std::set<std::string>& ignoreRowsOfTarget,
                                     std::vector<std::string>* unchecked = nullptr) {
    std::vector<Reference> out;
    for (const TableFile& f : project.files) {
        if (!f.doc) {
            if (unchecked) unchecked->push_back(f.path);  // does not parse: its references cannot be found
            continue;
        }
        const TableDoc& d = *f.doc;
        for (std::size_t ci = 0; ci < d.columns.size(); ++ci) {
            const TableColumn& c = d.columns[ci];
            const bool list = c.spec.type == TableColumnType::List;
            const TableValueSpec& s = list ? c.item : c.spec;
            if (s.type != TableColumnType::Row || s.table != target.name) continue;
            for (const TableRow& r : d.rows) {
                if (d.name == target.name && ignoreRowsOfTarget.count(r.id)) continue;
                if (ci >= r.cells.size()) continue;
                const Json& cell = r.cells[ci];
                if (!list) {
                    if (cell.is_string() && ids.count(cell.get<std::string>()))
                        out.push_back({f.path, d.name, r.id, c.name, r.index, -1});
                } else if (cell.is_array()) {
                    for (std::size_t k = 0; k < cell.size(); ++k)
                        if (cell[k].is_string() && ids.count(cell[k].get<std::string>()))
                            out.push_back({f.path, d.name, r.id, c.name, r.index, int(k)});
                }
            }
        }
    }
    return out;
}

// The tables that do not parse could not be searched for references.
Json unchecked_warnings(const std::vector<std::string>& files) {
    Json a = Json::array();
    for (const std::string& f : files)
        a.push_back("'" + f +
                    "' does not parse, so its references to this row could not be checked or updated; "
                    "fix it (data.check) and check its row columns by hand.");
    return a;
}

Json references_json(const std::vector<Reference>& refs) {
    Json a = Json::array();
    for (std::size_t i = 0; i < refs.size() && i < kMaxListedRefs; ++i)
        a.push_back(Json::object(
            {{"file", refs[i].file}, {"table", refs[i].table}, {"row", refs[i].row}, {"column", refs[i].column}}));
    return a;
}

// ------------------------------------------------------------------------------------------------------------- csv rows --

Json csv_row_json(const TableDoc& schema, const TableRow& row) {
    Json o = Json::object();
    for (std::size_t i = 0; i < schema.columns.size() && i < row.cells.size(); ++i)
        if (schema.columns[i].spec.type != TableColumnType::Computed && !row.cells[i].is_null())
            o[schema.columns[i].name] = row.cells[i];
    return o;
}

}  // namespace

void register_data_authoring_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;

    // ------------------------------------------------------------------------------------------------------ create --
    I.commands.add(
        {"data.create", "Make a data table file (*.table.json) with its columns and, optionally, its rows.",
         "Writes `path` (under assets/, ending in .table.json) in the format of docs/DATA_TABLES.md: `columns` is the "
         "schema "
         "(the first column is the `id` column), `rows` the data. Everything is checked with the game's own parser and "
         "nothing "
         "is written if it is wrong (errors name the JSON pointer, the row, the column and the fix). It refuses to "
         "replace a "
         "file unless `overwrite` is true, and a file name that another table already has. Result: {path, name, "
         "columns, rows, "
         "undo}; `undo` is {command, args} for data.restore that puts the file back (or deletes the new one). Example: "
         "data.create {\"path\":\"assets/data/items.table.json\",\"columns\":[{\"name\":\"id\",\"type\":\"id\"},"
         "{\"name\":\"price\",\"type\":\"int\",\"min\":0}],\"rows\":[{\"id\":\"sword\",\"price\":120}]}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","columns"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The new table, under assets/, e.g. \"assets/data/items.table.json\"."},
               "columns":{"type":"array","description":"The schema: column objects {name, type, ...} (docs/DATA_TABLES.md, section 3); the first is the id column."},
               "rows":{"type":"array","description":"Rows as objects {column: value}. Default: none."},
               "name":{"type":"string","description":"The table's name for fa.data.table(\"name\") and `row` columns. Default: the file name without .table.json."},
               "doc":{"type":"string","description":"What the table holds."},
               "overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."}}})"),
         false, "data"},
        [](const Json& a) {
            std::string path = resolve_caller_project_path(
                need_string(a, "path", "Pass the new table, e.g. \"assets/data/items.table.json\"."), "data.create");
            if (!ends_with(to_lower(path), kTableSuffix))
                bad_arg("'" + path + "' is not a table file name.", files_hint());
            if (!starts_with(path, "assets/"))
                bad_arg("'" + path + "' is not under assets/.",
                        "Tables live under assets/; assets/data/ by convention.");
            if (!a.contains("columns") || !a["columns"].is_array())
                bad_arg("Missing 'columns'.", "Pass the schema: [{\"name\":\"id\",\"type\":\"id\"}, ...].");
            if (fs::exists(path) && !a.value("overwrite", false))
                bad_arg("'" + path + "' already exists.", "Edit it with data.set, data.add and the other data.* "
                                                          "commands, or pass overwrite: true to replace it.");
            Project project;
            for (const TableFile& f : project.files)
                if (f.path != path && to_lower(table_stem(f.path)) == to_lower(table_stem(path)))
                    bad_arg("Another table, '" + f.path + "', has the file name '" + table_stem(path) + "'.",
                            "A table is found by its file name: pick another one.");
            Json doc = Json::object({{"format", kTableFormat}});
            if (a.contains("name")) doc["name"] = a["name"];
            if (a.contains("doc")) doc["doc"] = a["doc"];
            doc["columns"] = a["columns"];
            doc["rows"] = a.contains("rows") ? a["rows"] : Json::array();
            std::shared_ptr<const TableDoc> made;
            Change c = prepare(path, doc, nullptr, project, &made);
            for (const TableFile& f : project.files)
                if (f.path != path && f.doc && f.doc->name == made->name)
                    bad_arg("Another table, '" + f.path + "', is already named '" + made->name + "'.",
                            "Table names are unique in a project: pass another `name`.");
            write_changes({c});
            return Json::object({{"path", path},
                                 {"name", made->name},
                                 {"columns", int(made->columns.size())},
                                 {"rows", int(made->rows.size())},
                                 {"undo", undo_of({c})}});
        });

    // --------------------------------------------------------------------------------------------------------- set --
    I.commands.add(
        {"data.set", "Set cells of a table: one cell, or a batch of them.",
         "Gives the cell at (`row` id, `column`) the `value`, or sets many with `cells`: [{row, column, value}, ...] "
         "(not together "
         "with row/column/value). `value` is in the column's own kind (a number for `int`, a list for `list`...); null "
         "clears "
         "the cell, so it takes the column's default again. A computed column cannot be written. The table is checked "
         "as a whole "
         "before it is written and the file stays as it was when anything is wrong. `table` is the table's file name "
         "(\"items\") "
         "or its path. A file of another kind in an `asset` cell is not refused here: data.check reports it. Result: "
         "{path, changed, undo}. Example: data.set {\"table\":\"items\",\"row\":\"sword\",\"column\":"
         "\"price\",\"value\":150}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "row":{"type":"string","description":"The row's id."},
               "column":{"type":"string","description":"The column's name."},
               "value":{"description":"The new value, in the column's kind; null clears the cell."},
               "cells":{"type":"array","description":"A batch: [{row, column, value}, ...]; up to 5000.","items":{"type":"object"}}}})"),
         false, "data"},
        [](const Json& a) {
            const std::string path = table_path(a, "data.set", true);
            const bool batch = a.contains("cells");
            if (batch && (a.contains("row") || a.contains("column") || a.contains("value")))
                bad_arg("'cells' is given together with row, column or value.",
                        "Pass one cell as row + column + value, or a batch in 'cells', not both.");
            std::vector<Json> cells;
            if (batch) {
                if (!a["cells"].is_array() || a["cells"].empty())
                    bad_arg("'cells' must be a list with at least one cell.",
                            "Pass [{\"row\":\"sword\",\"column\":\"price\",\"value\":150}].");
                if (a["cells"].size() > std::size_t(kMaxCellsPerCall))
                    bad_arg("'cells' has " + std::to_string(a["cells"].size()) + " cells, at most " +
                                std::to_string(kMaxCellsPerCall) + " in one call.",
                            "Split the batch into several calls.");
                for (const Json& c : a["cells"]) cells.push_back(c);
            } else {
                if (!a.contains("row") || !a.contains("column") || !a.contains("value"))
                    bad_arg("Missing 'row', 'column' or 'value'.", "Pass {row, column, value} for one cell, or 'cells' "
                                                                   "for a batch. A null value clears the cell.");
                cells.push_back(Json::object({{"row", a["row"]}, {"column", a["column"]}, {"value", a["value"]}}));
            }
            Project project;
            const TableFile* file = project.find(path);
            TableFile edit = load_for_edit(path);
            Json json = edit.json;
            const TableDoc& doc = *edit.doc;
            for (std::size_t i = 0; i < cells.size(); ++i) {
                const Json& c = cells[i];
                const std::string at = batch ? "cells[" + std::to_string(i) + "]: " : "";
                if (!c.is_object() || !c.contains("row") || !c["row"].is_string() || !c.contains("column") ||
                    !c["column"].is_string() || !c.contains("value"))
                    bad_arg(at + "a cell is {row: id, column: name, value: ...}.",
                            "Write {\"row\":\"sword\",\"column\":\"price\",\"value\":150}.");
                const TableRow& row = need_row(doc, c["row"].get<std::string>());
                const std::string col = c["column"].get<std::string>();
                const TableColumn* column = doc.find_column(col);
                if (!column)
                    throw CommandError("not_found",
                                       at + "Table '" + doc.name + "' has no column '" + col + "'. " +
                                           did_you_mean(col, column_names(doc, true)),
                                       "The columns are listed in the table file's `columns`.");
                if (column->spec.type == TableColumnType::Computed)
                    bad_arg(at + "column '" + col +
                                "' is computed: it is calculated from the others and cannot be written.",
                            "Change the columns its expression reads, or the expression in the table file.");
                Json& target = json["rows"][std::size_t(row.index)];
                if (c["value"].is_null())
                    target.erase(col);
                else
                    target[col] = c["value"];
            }
            Change change = prepare(path, json, file ? file : &edit, project);
            write_changes({change});
            return Json::object({{"path", path}, {"changed", int(cells.size())}, {"undo", undo_of({change})}});
        });

    // --------------------------------------------------------------------------------------------------------- add --
    I.commands.add({"data.add", "Add one or more rows to a table.",
                    "Adds the row object `row` (or the list `rows`): {column: value}, the id column included; missing "
                    "cells take the column's "
                    "default. They go at the end, or right after the row `after`. The table is checked as a whole "
                    "before it is written: a "
                    "duplicate id, a missing required cell, a value of the wrong kind or a `row` cell that points at "
                    "nothing refuse the "
                    "edit and the file stays as it was; a file of another kind in an `asset` cell is not refused here, "
                    "data.check reports it. Result: {path, added: [ids], undo}. Example: data.add {\"table\":\"items\","
                    "\"row\":{\"id\":\"shield\",\"name\":\"Wooden shield\",\"price\":60}}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"required":["table"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "row":{"type":"object","description":"One row: {column: value}."},
               "rows":{"type":"array","description":"Several rows, in order.","items":{"type":"object"}},
               "after":{"type":"string","description":"The id of the row they go after. Default: the end."}}})"),
                    false, "data"},
                   [](const Json& a) {
                       const std::string path = table_path(a, "data.add", true);
                       const std::vector<Json> rows = row_args(a, true);
                       Project project;
                       TableFile edit = load_for_edit(path);
                       Json json = edit.json;
                       const TableDoc& doc = *edit.doc;
                       std::size_t at = json["rows"].size();
                       if (a.contains("after") && !a["after"].is_null()) {
                           if (!a["after"].is_string())
                               bad_arg("'after' must be a row id.", "Pass the id of the row they go after.");
                           at = std::size_t(need_row(doc, a["after"].get<std::string>()).index) + 1;
                       }
                       Json added = Json::array();
                       for (std::size_t i = 0; i < rows.size(); ++i) {
                           if (!rows[i].contains(id_column(doc)) || !rows[i][id_column(doc)].is_string())
                               bad_arg("Row " + std::to_string(i) + " has no `" + id_column(doc) + "` (the id column).",
                                       "Every row needs its id: {\"" + id_column(doc) + "\": \"new_row\", ...}.");
                           added.push_back(rows[i][id_column(doc)]);
                           json["rows"].insert(json["rows"].begin() + std::ptrdiff_t(at + i), rows[i]);
                       }
                       Change change = prepare(path, json, &edit, project);
                       write_changes({change});
                       return Json::object({{"path", path}, {"added", added}, {"undo", undo_of({change})}});
                   });

    // ------------------------------------------------------------------------------------------------------ remove --
    I.commands.add(
        {"data.remove", "Remove rows from a table; refused while other tables refer to them, unless forced.",
         "Removes the row `row` (or the list `rows`) by id. A row that a `row` cell of another table (or of the same "
         "table, in a "
         "row that stays) points at is not removed: the refusal lists every such cell, so the references can be "
         "changed first; "
         "`force` removes the rows anyway and leaves those cells pointing at nothing (data.check then lists them). "
         "Result: "
         "{path, removed: [ids], dangling: [{file, table, row, column}] (only with force), undo}. Example: data.remove "
         "{\"table\":\"items\",\"row\":\"shield\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "row":{"type":"string","description":"The id of the row."},
               "rows":{"type":"array","description":"The ids of several rows.","items":{"type":"string"}},
               "force":{"type":"boolean","default":false,"description":"Remove even when other rows refer to them."}}})"),
         false, "data"},
        [](const Json& a) {
            const std::string path = table_path(a, "data.remove", true);
            const std::vector<Json> ids = row_args(a, false);
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            std::set<std::string> gone;
            for (const Json& id : ids) {
                need_row(doc, id.get<std::string>());
                gone.insert(id.get<std::string>());
            }
            std::vector<std::string> unchecked;
            const std::vector<Reference> refs = references_to(project, doc, gone, gone, &unchecked);
            const bool force = a.value("force", false);
            if (!refs.empty() && !force)
                throw CommandError("invalid_argument",
                                   std::to_string(refs.size()) +
                                       " cell(s) refer to the rows to remove, the first: table '" + refs[0].table +
                                       "', row '" + refs[0].row + "', column '" + refs[0].column + "'.",
                                   "Change those cells first (data.set), or pass force: true to remove the rows and "
                                   "leave the references "
                                   "dangling.",
                                   Json::object({{"references", references_json(refs)}, {"count", int(refs.size())}}));
            Json json = edit.json;
            Json kept = Json::array();
            Json removed = Json::array();
            for (const TableRow& r : doc.rows) {
                if (gone.count(r.id))
                    removed.push_back(r.id);
                else
                    kept.push_back(json["rows"][std::size_t(r.index)]);
            }
            json["rows"] = kept;
            Change change = prepare(path, json, &edit, project, nullptr, nullptr, force ? &gone : nullptr);
            write_changes({change});
            Json out = Json::object({{"path", path}, {"removed", removed}, {"undo", undo_of({change})}});
            if (!refs.empty()) out["dangling"] = references_json(refs);
            if (!unchecked.empty()) out["warnings"] = unchecked_warnings(unchecked);
            return out;
        });

    // ------------------------------------------------------------------------------------------------- rename_row --
    I.commands.add(
        {"data.rename_row", "Change a row's id and every reference to it in the project's tables.",
         "Renames the row `row` to `to`: its id cell, and every `row` cell (also inside list cells) of any table that "
         "points at it, "
         "the table's own included, are rewritten in the same call; all of the files are checked before the first is "
         "written, "
         "and none is written when one fails. Localization keys `data.<table>.<id>.<column>` in locales/ and scripts "
         "that name "
         "the id are not changed: data.check and project.graph show what is left. Result: {path, from, to, updated: "
         "[files], "
         "references, undo}. Example: data.rename_row {\"table\":\"items\",\"row\":\"sword\",\"to\":\"iron_sword\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","row","to"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "row":{"type":"string","description":"The current id."},
               "to":{"type":"string","description":"The new id: letters, digits, `_` and `-`; not used by another row."}}})"),
         false, "data"},
        [](const Json& a) {
            const std::string path = table_path(a, "data.rename_row", true);
            const std::string from = need_string(a, "row", "Pass the row's current id.");
            const std::string to = need_string(a, "to", "Pass the new id.");
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            need_row(doc, from);
            if (from == to) bad_arg("The row already has the id '" + to + "'.", "Pass a different id in 'to'.");
            std::vector<std::string> unchecked;
            const std::vector<Reference> refs = references_to(project, doc, {from}, {}, &unchecked);
            std::map<std::string, Json> edited;
            edited[path] = edit.json;
            edited[path]["rows"][std::size_t(doc.find_row(from)->index)][id_column(doc)] = to;
            for (const Reference& r : refs) {
                if (!edited.count(r.file)) edited[r.file] = project.find(r.file)->json;
                Json& cell = edited[r.file]["rows"][std::size_t(r.rowIndex)][r.column];
                if (r.element < 0)
                    cell = to;
                else
                    cell[std::size_t(r.element)] = to;
            }
            DocMap docs;  // every edited file parsed first: each is checked against the others as they will be
            for (auto& [file, json] : edited) {
                std::vector<TableIssue> issues;
                auto parsed = parse_table(json, file, &issues);
                if (!parsed.ok()) {
                    if (issues.empty())
                        issues.push_back({file, "", "", "", "invalid", parsed.error().message, parsed.error().hint});
                    refuse("The rename would make '" + file + "' invalid, so nothing was written.", issues,
                           "Fix the values named in `issues`; the files are unchanged.");
                }
                docs[file] = *parsed;
            }
            std::vector<Change> changes;
            Json updated = Json::array();
            for (auto& [file, json] : edited) {
                const TableFile* before = file == path ? &edit : project.find(file);
                changes.push_back(prepare(file, json, before, project, nullptr, &docs));
                updated.push_back(file);
            }
            write_changes(changes);
            Json result = Json::object({{"path", path},
                                        {"from", from},
                                        {"to", to},
                                        {"updated", updated},
                                        {"references", int(refs.size())},
                                        {"undo", undo_of(changes)}});
            if (!unchecked.empty()) result["warnings"] = unchecked_warnings(unchecked);
            return result;
        });

    // ------------------------------------------------------------------------------------------------- import_csv --
    I.commands.add(
        {"data.import_csv", "Fill a table from a CSV file (a spreadsheet export), replacing or merging its rows.",
         "Reads `file` (CSV: the first row holds column names; quotes, line breaks in cells, CRLF, a byte-order mark "
         "and the "
         "delimiters , ; and tab are understood) with the table's schema deciding every type (docs/DATA_TABLES.md, "
         "section 7); "
         "a cell that does not fit is an error with the CSV line and field. `mode` \"replace\" makes the CSV's rows "
         "the table's "
         "rows; \"merge\" updates the rows whose id is in the CSV (only the columns the CSV has; the others keep their "
         "values) "
         "and adds the new ones, keeping the rows the CSV lacks. The result is checked as a whole (unique columns, "
         "rows that "
         "point at nothing) and nothing is written if it is wrong. Result: {path, mode, added, updated, removed, rows, "
         "undo}. "
         "Example: data.import_csv {\"table\":\"items\",\"file\":\"design/items.csv\",\"mode\":\"merge\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","file","mode"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "file":{"type":"string","x-fa-path":"read","description":"The CSV file to read."},
               "mode":{"type":"string","enum":["replace","merge"],"description":"replace: the CSV's rows become the table's rows. merge: update by id, add new rows, keep the others."}}})"),
         false, "data"},
        [](const Json& a) {
            const std::string path = table_path(a, "data.import_csv", true);
            const std::string file =
                resolve_caller_project_path(need_string(a, "file", "Pass the CSV file to read."), "data.import_csv");
            const std::string mode = need_string(a, "mode", "Pass \"replace\" or \"merge\".");
            if (mode != "replace" && mode != "merge")
                bad_arg("'mode' is '" + mode + "'.",
                        "Pass \"replace\" (the CSV's rows become the table's) or \"merge\".");
            if (!fs::exists(file))
                throw CommandError("not_found", "CSV file '" + file + "' does not exist.", "Pass a project path.");
            auto csv = fs::read_text(file);
            if (!csv.ok()) throw CommandError("failed", file + ": " + csv.error().message, csv.error().hint);
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            auto rows = table_from_csv(doc, *csv, file);
            if (!rows.ok()) throw CommandError("invalid_argument", rows.error().message, rows.error().hint);
            Json json = edit.json;
            int added = 0, updated = 0, removed = 0;
            Json out = Json::array();
            if (mode == "replace") {
                for (const TableRow& r : *rows) {
                    out.push_back(csv_row_json(doc, r));
                    if (doc.find_row(r.id))
                        ++updated;
                    else
                        ++added;
                }
                std::set<std::string> inCsv;
                for (const TableRow& r : *rows) inCsv.insert(r.id);
                for (const TableRow& r : doc.rows)
                    if (!inCsv.count(r.id)) ++removed;
            } else {
                CsvOptions co;
                co.delimiter = '\0';
                std::set<std::string> header;
                if (auto p = parse_csv(*csv, co); p.ok() && !p->rows.empty())
                    for (const std::string& h : p->rows[0].cells) header.insert(h);
                out = json["rows"];
                std::map<std::string, std::size_t> at;
                for (std::size_t i = 0; i < out.size(); ++i) at[out[i][id_column(doc)].get<std::string>()] = i;
                for (const TableRow& r : *rows) {
                    const auto it = at.find(r.id);
                    if (it == at.end()) {
                        out.push_back(csv_row_json(doc, r));
                        ++added;
                        continue;
                    }
                    Json& target = out[it->second];
                    for (std::size_t ci = 0; ci < doc.columns.size(); ++ci) {
                        const TableColumn& c = doc.columns[ci];
                        if (c.spec.type == TableColumnType::Computed || !header.count(c.name)) continue;
                        if (ci < r.cells.size() && !r.cells[ci].is_null())
                            target[c.name] = r.cells[ci];
                        else
                            target.erase(c.name);
                    }
                    ++updated;
                }
            }
            json["rows"] = out;
            // table_from_csv does not look at `unique` columns: the parse in prepare() does, and refuses duplicates.
            Change change = prepare(path, json, &edit, project);
            write_changes({change});
            return Json::object({{"path", path},
                                 {"mode", mode},
                                 {"added", added},
                                 {"updated", updated},
                                 {"removed", removed},
                                 {"rows", int(out.size())},
                                 {"undo", undo_of({change})}});
        });

    // ------------------------------------------------------------------------------------------------- export_csv --
    I.commands.add(
        {"data.export_csv", "Write a table as a CSV file a spreadsheet opens.",
         "Writes `file` (a .csv path inside the project): the first row holds the column names, then one row per table "
         "row; "
         "a list cell is its elements joined by `|`, a bool is true or false, a color its #hex (docs/DATA_TABLES.md, "
         "section 7). "
         "Computed columns are left out unless `includeComputed` is true (then data.import_csv cannot read the file "
         "back). The "
         "file is written with a byte-order mark and CRLF line ends, which Excel and LibreOffice expect. The table "
         "must be valid. "
         "Result: {path, file, rows, columns: [names], undo}. Example: data.export_csv {\"table\":\"items\",\"file\":"
         "\"design/items.csv\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","file"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "file":{"type":"string","x-fa-path":"write","description":"The CSV file to write; its name ends in .csv. An existing file is replaced (undo puts it back)."},
               "includeComputed":{"type":"boolean","default":false,"description":"Also write the computed columns."}}})"),
         false, "data"},
        [](const Json& a) {
            // The file is judged before the table, so a path outside the project is refused whatever the table.
            const std::string file =
                resolve_caller_project_path(need_string(a, "file", "Pass the CSV file to write."), "data.export_csv");
            if (!ends_with(to_lower(file), ".csv"))
                bad_arg("'" + file + "' does not end in .csv.", "Name the file like design/items.csv.");
            const std::string path = table_path(a, "data.export_csv", false);
            TableFile edit = load_for_edit(path);
            const bool computed = a.value("includeComputed", false);
            Change change;
            change.path = file;
            change.before = read_before(file);
            change.text = table_to_csv(*edit.doc, computed);
            write_changes({change});
            Json names = Json::array();
            for (const TableColumn& c : edit.doc->columns)
                if (computed || c.spec.type != TableColumnType::Computed) names.push_back(c.name);
            return Json::object({{"path", path},
                                 {"file", file},
                                 {"rows", int(edit.doc->rows.size())},
                                 {"columns", names},
                                 {"undo", undo_of({change})}});
        });

    // ------------------------------------------------------------------------------------------------------ check --
    I.commands.add(
        {"data.check",
         "Read the tables and list every problem, with file, JSON pointer, row, column, code, message and fix.",
         "Checks one table (`table`: file name or path) or, without it, every *.table.json under assets/. Per file: "
         "everything "
         "parse_table finds (the format, column names and kinds, every cell against its column, duplicate ids, missing "
         "required "
         "cells, computed expressions: docs/DATA_TABLES.md, \"Checks\"); against the project: a `row` cell whose row "
         "is not in "
         "its table, a `row` column that names a missing table, an `asset` cell whose file is missing (error) or of "
         "another "
         "kind (error; a warning when the engine does not know the file's kind), two files with one name, two tables "
         "with "
         "one `name`. Result: {ok, files, errors: [{file, pointer, row, column, code, message, hint}], warnings: "
         "[...]}; `ok` "
         "is true when there are no errors. Read-only. Example: data.check {\"table\":\"items\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "table":{"type":"string","description":"One table: its file name without .table.json, or its project path. Without it every table is checked."}}})"),
         true, "data"},
        [](const Json& a) {
            std::vector<std::string> only;
            if (a.contains("table") && !a["table"].is_null()) only.push_back(table_path(a, "data.check", false));
            const TableProjectCheck r = check_table_project(only);
            Json errors = Json::array(), warnings = Json::array();
            for (const TableProjectIssue& i : r.issues)
                (i.error ? errors : warnings)
                    .push_back(Json::object({{"file", i.file},
                                             {"pointer", i.pointer},
                                             {"row", i.row},
                                             {"column", i.column},
                                             {"code", i.code},
                                             {"message", i.message},
                                             {"hint", i.hint}}));
            Json files = Json::array();
            for (const std::string& f : r.files) files.push_back(f);
            return Json::object({{"ok", errors.empty()}, {"files", files}, {"errors", errors}, {"warnings", warnings}});
        });

    // ----------------------------------------------------------------------------------------------------- restore --
    I.commands.add(
        {"data.restore",
         "Put table and CSV files back to whole texts, or delete them: the undo and redo of the data.* edits.",
         "Every command that writes a table or a CSV returns `undo` = {command: \"data.restore\", args: {files: "
         "[{path, text}]}}; "
         "calling it writes each `text` (the whole previous file, at most 8 MiB; it is not checked, the file may have "
         "had "
         "errors) or, when `text` is null, deletes the file (the undo of creating one). Only *.table.json and *.csv "
         "files are "
         "accepted. All of the files are written, or none (a failure puts the already written ones back). Its own "
         "result "
         "carries the `undo` that goes forward again (redo). Example: data.restore {\"files\":[{\"path\":"
         "\"assets/data/items.table.json\",\"text\":null}]}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["files"],"properties":{
               "files":{"type":"array","description":"[{path, text}]: text is the whole file, or null to delete it. Up to 100.","items":{"type":"object"}}}})"),
         false, "data"},
        [](const Json& a) {
            if (!a.contains("files") || !a["files"].is_array() || a["files"].empty())
                bad_arg("Missing 'files'.",
                        "Pass [{\"path\": ..., \"text\": ...}]: the `undo` of a data.* command has it.");
            if (a["files"].size() > std::size_t(kMaxRestoreFiles))
                bad_arg("'files' has " + std::to_string(a["files"].size()) + " files, at most " +
                            std::to_string(kMaxRestoreFiles) + ".",
                        "Restore them in several calls.");
            std::vector<Change> changes;
            std::vector<std::string> seen;
            Json deleted = Json::array();
            for (std::size_t i = 0; i < a["files"].size(); ++i) {
                const Json& f = a["files"][i];
                const std::string at = "files[" + std::to_string(i) + "]: ";
                if (!f.is_object() || !f.contains("path") || !f["path"].is_string() || !f.contains("text"))
                    bad_arg(at + "a file is {path, text}.",
                            "Write {\"path\":\"assets/data/items.table.json\",\"text\":\"...\"} (text null deletes).");
                const std::string path = resolve_caller_project_path(f["path"].get<std::string>(), "data.restore");
                const std::string lower = to_lower(path);
                if (!ends_with(lower, kTableSuffix) && !ends_with(lower, ".csv"))
                    bad_arg(at + "'" + path + "' is not a table or CSV file.",
                            "data.restore only writes *.table.json and *.csv files.");
                if (std::find(seen.begin(), seen.end(), path) != seen.end())
                    bad_arg(at + "'" + path + "' is listed twice.", "Give each file once.");
                seen.push_back(path);
                Change c;
                c.path = path;
                c.before = read_before(path);
                if (f["text"].is_null()) {
                    if (!c.before)
                        bad_arg(at + "'" + path + "' does not exist, so there is nothing to delete.",
                                "Nothing to undo here.");
                    deleted.push_back(path);
                } else if (!f["text"].is_string()) {
                    bad_arg(at + "`text` must be a string or null.", "Pass the whole file text.");
                } else {
                    c.text = f["text"].get<std::string>();
                    if (c.text.size() > std::size_t(kTableMaxFileBytes))
                        bad_arg(at + "`text` is over the 8 MiB limit of a table file.",
                                "Split the table into several files.");
                }
                changes.push_back(std::move(c));
            }
            // A null text is a deletion: put_file takes nullopt for it.
            std::size_t done = 0;
            try {
                for (; done < changes.size(); ++done) {
                    const Json& f = a["files"][done];
                    put_file(changes[done].path,
                             f["text"].is_null() ? std::nullopt : std::optional<std::string>(changes[done].text));
                }
            } catch (const CommandError&) {
                for (std::size_t i = 0; i < done; ++i) {
                    try {
                        put_file(changes[i].path, changes[i].before);
                    } catch (const CommandError&) {
                    }
                }
                clear_table_cache();
                throw;
            }
            clear_table_cache();
            return Json::object({{"files", int(changes.size())}, {"deleted", deleted}, {"undo", undo_of(changes)}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"data.create", capability_sets::writes_project()},
                                                 {"data.set", capability_sets::writes_project()},
                                                 {"data.add", capability_sets::writes_project()},
                                                 {"data.remove", capability_sets::writes_project()},
                                                 {"data.rename_row", capability_sets::writes_project()},
                                                 {"data.import_csv", capability_sets::writes_project()},
                                                 {"data.export_csv", capability_sets::writes_project()},
                                                 {"data.check", capability_sets::reads()},
                                                 {"data.restore", capability_sets::writes_project()},
                                             });
}

}  // namespace fa
