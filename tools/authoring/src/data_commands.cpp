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
#include <cmath>
#include <functional>
#include <map>
#include <optional>
#include <set>
#include <unordered_map>
#include <unordered_set>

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

// -------------------------------------------------------------------------------------------------------- invalidate --

// Writes the files, then tells the runtime to look at every table again at once (data.get and data.query of this engine see the
// new values with no step), also when the write failed half way and put the files back.
void commit(Engine& engine, const std::vector<Change>& changes) {
    // An applied change must have an undo that data.restore takes (and, from that, a redo): refuse before writing.
    if (changes.size() > std::size_t(kMaxRestoreFiles))
        throw CommandError("invalid_argument",
                           "This change writes " + std::to_string(changes.size()) +
                               " files, more than data.restore puts back in one call (" +
                               std::to_string(kMaxRestoreFiles) + "), so it could not be undone. Nothing was written.",
                           "Split the change into smaller ones.");
    for (const Change& c : changes)
        if ((c.before && c.before->size() > std::size_t(kTableMaxFileBytes)) ||
            c.text.size() > std::size_t(kTableMaxFileBytes))
            throw CommandError("invalid_argument",
                               "'" + c.path +
                                   "' is over the 8 MiB data.restore takes for a file, so this change could not "
                                   "be undone. Nothing was written.",
                               "Split the file (a table into several tables, a language file into smaller ones).");
    try {
        write_changes(changes);
    } catch (...) {
        engine.invalidate_data_tables();
        throw;
    }
    engine.invalidate_data_tables();
}

// ------------------------------------------------------------------------------------------------------ localization --

constexpr std::size_t kMaxListedKeys = 100;  // orphan keys and missing translations listed in a result

bool is_localized(const TableColumn& c) {
    return c.localized && (c.spec.type == TableColumnType::Text ||
                           (c.spec.type == TableColumnType::List && c.item.type == TableColumnType::Text));
}

std::vector<std::string> split_on(const std::string& s, char sep) {
    std::vector<std::string> out;
    std::size_t from = 0;
    for (;;) {
        const std::size_t at = s.find(sep, from);
        out.push_back(s.substr(from, at == std::string::npos ? std::string::npos : at - from));
        if (at == std::string::npos) break;
        from = at + 1;
    }
    return out;
}

bool is_meta(const std::string& k) { return !k.empty() && k[0] == '$'; }

// The names of a string table's entries as parse_string_table (engine/core/src/i18n.cpp) flattens them: a nested object adds a
// dotted segment, and a key may hold dots itself, so "data.items.sword.name" written flat at the root, nested, or half and half
// is the same name. `names` gets every entry and every dotted prefix of one (a list's "data.t.r.col" is there when the file only
// has "data.t.r.col.1").
void index_names(const Json& node, const std::string& prefix, std::unordered_set<std::string>& names) {
    for (auto it = node.begin(); it != node.end(); ++it) {
        if (is_meta(it.key())) continue;
        const std::string name = prefix.empty() ? it.key() : prefix + "." + it.key();
        for (std::size_t at = name.find('.'); at != std::string::npos; at = name.find('.', at + 1))
            names.insert(name.substr(0, at));
        names.insert(name);
        if (it->is_object()) index_names(*it, name, names);
    }
}

// The string tables of the project (locales/<tag>.json of every language factoria.json lists), read once. A file that cannot be
// read or is not a JSON object has a `problem` and is left alone (the constructor never throws).
struct Locales {
    struct File {
        std::string tag, path;
        bool exists = false;
        std::string bom;    // "" or the UTF-8 byte-order mark the file starts with (kept by a rewrite)
        bool crlf = false;  // its first line end is CRLF (kept by a rewrite)
        std::optional<std::string> text;
        Json doc;
        std::string problem;  // the file exists but cannot be read, or is not a JSON object
        std::unordered_set<std::string> names;
    };
    std::vector<File> files;
    explicit Locales(const Engine::Impl& I) {
        for (const std::string& tag : I.i18n.languages()) {
            File f;
            f.tag = tag;
            f.path = "locales/" + tag + ".json";
            f.exists = fs::exists(f.path);
            if (f.exists) {
                try {
                    f.text = read_before(f.path);
                } catch (const CommandError& e) {
                    f.problem = e.what();
                }
            }
            if (f.text) {
                std::string body = *f.text;
                if (starts_with(body, "\xEF\xBB\xBF")) {
                    f.bom = "\xEF\xBB\xBF";
                    body.erase(0, 3);
                }
                const std::size_t nl = body.find('\n');
                f.crlf = nl != std::string::npos && nl > 0 && body[nl - 1] == '\r';
                auto j = parse_json(body, f.path);
                if (!j.ok())
                    f.problem = j.error().message;
                else if (!j->is_object())
                    f.problem = "the file is not a JSON object";
                else {
                    f.doc = std::move(*j);
                    index_names(f.doc, "", f.names);
                }
            }
            files.push_back(std::move(f));
        }
    }
    static bool has(const File& f, const std::string& key) { return f.names.count(key) > 0; }
};

// The warnings for the language files that could not be used (a result lists them: their keys were not looked at).
Json locale_warnings(const Locales& loc) {
    Json out = Json::array();
    for (const Locales::File& f : loc.files)
        if (f.exists && !f.problem.empty())
            out.push_back("'" + f.path + "' could not be used (" + f.problem +
                          "), so its translations were not looked at; fix it (factoria validate lists the problem).");
    return out;
}

// A moved key: its base name before and after (`data.<table>.<id>.<column>`; the `.1`, `.2` of a list and any plural forms
// under it move along).
struct KeyMove {
    std::string from, to;
};

// A key of a language file that falls under a moved base: where it is written, so that the new key is written the same way.
struct Top {
    Json* parent;                  // the object that holds it
    std::vector<std::string> loc;  // the JSON keys from the root to it
    std::string name;              // its flattened name
    std::string from;              // the moved base it falls under
};

void find_tops(Json& node, const std::string& prefix, std::vector<std::string>& loc,
               const std::unordered_map<std::string, std::string>& moves, std::vector<Top>& out) {
    if (!node.is_object()) return;
    for (auto it = node.begin(); it != node.end(); ++it) {
        if (is_meta(it.key())) continue;
        const std::string name = prefix.empty() ? it.key() : prefix + "." + it.key();
        loc.push_back(it.key());
        const std::string* hit = nullptr;
        for (std::size_t at = name.find('.');; at = name.find('.', at + 1)) {
            const auto m = moves.find(at == std::string::npos ? name : name.substr(0, at));
            if (m != moves.end()) {
                hit = &m->first;
                break;
            }
            if (at == std::string::npos) break;
        }
        if (hit)
            out.push_back({&node, loc, name, *hit});
        else
            find_tops(it.value(), name, loc, moves, out);
        loc.pop_back();
    }
}

Json* descend(Json& root, const std::vector<std::string>& keys, std::size_t n) {
    Json* node = &root;
    for (std::size_t i = 0; i < n; ++i) {
        if (!node->is_object()) return nullptr;
        auto it = node->find(keys[i]);
        if (it == node->end()) return nullptr;
        node = &*it;
    }
    return node;
}

std::size_t dotted_segments(const std::string& s) { return std::size_t(std::count(s.begin(), s.end(), '.')) + 1; }

// The text of a rewritten language file: the canonical JSON in the file's own line ends, after its byte-order mark.
std::string restyle(const std::string& dumped, const Locales::File& f) {
    std::string out = f.bom;
    for (char c : dumped) {
        if (c == '\n' && f.crlf) out += '\r';
        out += c;
    }
    return out;
}

// The keys `moves` names, moved in every language file that has them, each written in the form the file has it (flat, nested or
// mixed). A destination that is taken, or a file that is not usable, refuses before anything is written. Returns the changed files.
std::vector<Change> move_locale_keys(const Locales& loc, const std::vector<KeyMove>& moves, int* movedKeys) {
    std::vector<Change> out;
    if (moves.empty()) return out;
    std::unordered_map<std::string, std::string> byFrom;
    for (const KeyMove& m : moves) byFrom[m.from] = m.to;
    for (const Locales::File& f : loc.files) {
        if (!f.exists) continue;
        if (!f.problem.empty())
            throw CommandError("invalid_argument", "'" + f.path + "' cannot be used: " + f.problem + ".",
                               "Fix the language file first (factoria validate lists the problem); its keys move with "
                               "the rows and columns.");
        Json d = f.doc;
        std::vector<Top> tops;
        std::vector<std::string> path;
        find_tops(d, "", path, byFrom, tops);
        if (tops.empty()) continue;
        struct Plan {
            std::size_t top;
            std::vector<std::string> chunks;  // the JSON keys of the new name, grouped like the old ones
            bool sameParent;
        };
        std::vector<Plan> plans;
        for (std::size_t i = 0; i < tops.size(); ++i) {
            const Top& t = tops[i];
            const std::string newName = byFrom[t.from] + t.name.substr(t.from.size());
            if (f.names.count(newName))
                throw CommandError("invalid_argument",
                                   "'" + f.path + "' already has the key '" + newName + "', so '" + t.name +
                                       "' cannot move there.",
                                   "Delete the stale key from " + f.path + " (or pick another name) and call again.");
            const std::vector<std::string> segs = split_on(newName, '.');
            std::vector<std::string> chunks;
            std::size_t used = 0;
            for (const std::string& k : t.loc) {
                const std::size_t n = dotted_segments(k);
                if (used + n > segs.size()) break;
                chunks.push_back(join(std::vector<std::string>(segs.begin() + std::ptrdiff_t(used),
                                                               segs.begin() + std::ptrdiff_t(used + n)),
                                      "."));
                used += n;
            }
            if (chunks.size() != t.loc.size() || used != segs.size()) chunks = {newName};
            const bool same =
                chunks.size() == t.loc.size() && std::equal(chunks.begin(), chunks.end() - 1, t.loc.begin());
            plans.push_back({i, std::move(chunks), same});
        }
        // Keys that stay in their object are renamed in place (the object is rebuilt once, deepest first: rebuilding an
        // object moves its children, so the ones below it are done before).
        std::map<std::pair<std::size_t, Json*>, std::unordered_map<std::string, std::string>, std::greater<>> renames;
        for (const Plan& p : plans)
            if (p.sameParent) {
                const Top& t = tops[p.top];
                renames[{t.loc.size(), t.parent}][t.loc.back()] = p.chunks.back();
            }
        for (auto& [at, names] : renames) {
            Json* parent = at.second;
            auto& obj = *parent->get_ptr<Json::object_t*>();
            Json::object_t rebuilt;
            rebuilt.reserve(obj.size());
            for (auto& kv : obj) {
                const auto r = names.find(kv.first);
                rebuilt.emplace_back(r == names.end() ? kv.first : r->second, std::move(kv.second));
            }
            *parent = Json(std::move(rebuilt));
        }
        // The rest change their place (a row id in the middle of a nested key): by their path, which a few keys can afford.
        for (const Plan& p : plans) {
            if (p.sameParent) continue;
            const Top& t = tops[p.top];
            Json* holder = descend(d, t.loc, t.loc.size() - 1);
            Json value = std::move((*holder)[t.loc.back()]);
            holder->erase(t.loc.back());
            for (std::size_t depth = t.loc.size() - 1; depth >= 1; --depth) {  // empty groups left behind go
                Json* n = descend(d, t.loc, depth);
                if (!n || !n->is_object() || !n->empty()) break;
                descend(d, t.loc, depth - 1)->erase(t.loc[depth - 1]);
            }
            Json* at = &d;
            for (std::size_t i = 0; i + 1 < p.chunks.size(); ++i) {
                if (!at->contains(p.chunks[i])) (*at)[p.chunks[i]] = Json::object();
                at = &(*at)[p.chunks[i]];
                if (!at->is_object())
                    throw CommandError("invalid_argument",
                                       "'" + f.path + "' has a value, not a group, at '" + join(p.chunks, ".") + "'.",
                                       "Fix the language file (a key and a group cannot share a name).");
            }
            (*at)[p.chunks.back()] = std::move(value);
        }
        if (movedKeys) *movedKeys += int(tops.size());
        Change c;
        c.path = f.path;
        c.before = f.text;
        c.text = restyle(dump_json(d), f);
        out.push_back(std::move(c));
    }
    return out;
}

// The localization keys of the localized cells of the row `id` (a list of text adds `.1`, `.2`... under its key, so the key of
// the column stands for all of them).
void row_key_bases(const TableDoc& doc, const std::string& id, std::vector<std::string>& out) {
    for (const TableColumn& c : doc.columns)
        if (is_localized(c)) out.push_back(table_text_key(doc.name, id, c.name));
}

// The keys of `keys` that a language file has: [{key, languages}], capped; `total` counts them all.
Json orphan_keys(const Locales& loc, const std::vector<std::string>& keys, int* total) {
    Json out = Json::array();
    int n = 0;
    for (const std::string& k : keys) {
        Json langs = Json::array();
        for (const Locales::File& f : loc.files)
            if (f.exists && f.problem.empty() && Locales::has(f, k)) langs.push_back(f.tag);
        if (langs.empty()) continue;
        ++n;
        if (out.size() < kMaxListedKeys) out.push_back(Json::object({{"key", k}, {"languages", langs}}));
    }
    if (total) *total = n;
    return out;
}

// ---------------------------------------------------------------------------------------------------------- expressions --

std::size_t byte_offset(const std::string& s, int chars) {
    std::size_t i = 0;
    for (int c = 0; c < chars && i < s.size(); ++c) {
        ++i;
        while (i < s.size() && (static_cast<unsigned char>(s[i]) & 0xC0) == 0x80) ++i;
    }
    return i;
}

// Does the computed column `col` of `owner` read the column `from` of the table `targetName` (by its own name, or through `row`
// columns: `weapon.damage` where `weapon` points at that table)? With `to`, `*rewritten` gets the expression with every such
// name replaced. An expression this cannot rewrite faithfully is an error, never a guess.
bool expr_reads(const TableSet& set, const TableDoc& owner, const TableColumn& col, const std::string& targetName,
                const std::string& from, const std::string* to, std::string* rewritten) {
    const Expr& e = col.compiled;
    struct Edit {
        std::size_t begin, end;
        std::string text;
    };
    std::vector<Edit> edits;
    bool uses = false;
    for (const ExprNode& n : e.nodes) {
        if (n.kind != ExprNodeKind::Variable) continue;
        const std::vector<std::string> segs = split_on(n.name, '.');
        std::vector<std::string> out = segs;
        const TableDoc* cur = &owner;
        bool hit = false;
        for (std::size_t k = 0; k < segs.size() && cur; ++k) {
            if (cur->name == targetName && segs[k] == from) {
                hit = true;
                if (to) out[k] = *to;
            }
            const TableColumn* c = cur->find_column(segs[k]);
            if (!c || c->spec.type != TableColumnType::Row || k + 1 == segs.size()) break;
            cur = set.find(c->spec.table);
        }
        if (!hit) continue;
        uses = true;
        if (!to) continue;
        const std::size_t begin = byte_offset(e.source, n.column - 1);
        const std::size_t end = begin + n.name.size();
        if (end > e.source.size() || e.source.compare(begin, n.name.size(), n.name) != 0)
            throw CommandError("failed",
                               "The expression of column '" + col.name + "' in '" + owner.name +
                                   "' could not be rewritten (the name '" + n.name + "' is not where the parser says).",
                               "Change the expression by hand, then rename the column.");
        edits.push_back({begin, end, join(out, ".")});
    }
    if (to && uses) {
        std::string s = e.source;
        std::sort(edits.begin(), edits.end(), [](const Edit& a, const Edit& b) { return a.begin > b.begin; });
        for (const Edit& ed : edits) s.replace(ed.begin, ed.end - ed.begin, ed.text);
        *rewritten = s;
    }
    return uses;
}

// A cell of a column of kind `from` as the kind `to` (set_column with convert): what converts without losing anything.
std::optional<Json> convert_cell(const Json& v, TableColumnType from, TableColumnType to) {
    if (from == to) return std::nullopt;
    if (to == TableColumnType::Number && v.is_number()) return v;
    if (to == TableColumnType::Int && v.is_number()) {
        const double d = v.get<double>();
        if (d == std::floor(d) && std::fabs(d) <= 9007199254740992.0) return Json(static_cast<std::int64_t>(d));
        return std::nullopt;
    }
    if (to == TableColumnType::Text) {
        if (v.is_string()) return v;
        if (v.is_boolean()) return Json(v.get<bool>() ? "true" : "false");
        if (v.is_number()) return Json(expr_format_number(v.get<double>()));
    }
    if (to == TableColumnType::Enum && v.is_string()) return v;
    return std::nullopt;
}

// Every edited file parsed first, then each checked against the others as they will be: the changes, or a refusal that
// writes nothing. `updated` gets the files.
std::vector<Change> prepare_all(const std::map<std::string, Json>& edited, const std::string& path,
                                const TableFile& edit, const Project& project, const char* what, Json* updated) {
    DocMap docs;
    for (const auto& [file, json] : edited) {
        std::vector<TableIssue> issues;
        auto parsed = parse_table(json, file, &issues);
        if (!parsed.ok()) {
            if (issues.empty())
                issues.push_back({file, "", "", "", "invalid", parsed.error().message, parsed.error().hint});
            refuse(std::string("The ") + what + " would make '" + file + "' invalid, so nothing was written.", issues,
                   "Fix the values named in `issues`; the files are unchanged.");
        }
        docs[file] = *parsed;
    }
    std::vector<Change> changes;
    for (const auto& [file, json] : edited) {
        changes.push_back(prepare(file, json, file == path ? &edit : project.find(file), project, nullptr, &docs));
        if (updated) updated->push_back(file);
    }
    return changes;
}

// The warnings `missing-localization`: a localized cell with text and no key in the string table of a language other than the
// default one. Appends up to kMaxListedKeys warnings and a last one that counts the rest; returns how many cells lack a key.
int missing_localization(const Engine::Impl& I, const std::vector<std::string>& files, Json& warnings) {
    const Locales loc(I);
    const std::string& def = I.i18n.default_language();
    int total = 0;
    for (const Locales::File& lf : loc.files)  // a file that cannot be used is a warning, never a failure of the check
        if (lf.exists && !lf.problem.empty())
            warnings.push_back(
                Json::object({{"file", lf.path},
                              {"pointer", ""},
                              {"row", ""},
                              {"column", ""},
                              {"code", "locale-unreadable"},
                              {"message", "'" + lf.path + "' could not be used (" + lf.problem +
                                              "), so the translations of language '" + lf.tag + "' were not checked."},
                              {"hint", "Fix the language file (factoria validate lists the problem)."}}));
    for (const std::string& file : files) {
        const TableFile tf = read_table_file(file);
        if (!tf.doc) continue;
        const TableDoc& doc = *tf.doc;
        for (std::size_t ci = 0; ci < doc.columns.size(); ++ci) {
            const TableColumn& c = doc.columns[ci];
            if (!is_localized(c)) continue;
            for (const TableRow& row : doc.rows) {
                const Json& cell = ci < row.cells.size() && !row.cells[ci].is_null() ? row.cells[ci] : c.defaultValue;
                std::vector<std::pair<std::string, std::string>> keys;  // key, pointer
                const std::string ptr = "/rows/" + std::to_string(row.index) + "/" + c.name;
                if (c.spec.type == TableColumnType::List) {
                    if (cell.is_array())
                        for (std::size_t k = 0; k < cell.size(); ++k)
                            if (cell[k].is_string() && !cell[k].get<std::string>().empty())
                                keys.push_back({table_text_key(doc.name, row.id, c.name, int(k) + 1),
                                                ptr + "/" + std::to_string(k)});
                } else if (cell.is_string() && !cell.get<std::string>().empty()) {
                    keys.push_back({table_text_key(doc.name, row.id, c.name), ptr});
                }
                for (const auto& [key, pointer] : keys)
                    for (const Locales::File& lf : loc.files) {
                        if (lf.tag == def || (lf.exists && lf.problem.empty() && Locales::has(lf, key))) continue;
                        if (lf.exists && !lf.problem.empty()) continue;  // the file itself is the problem (validate)
                        if (++total > int(kMaxListedKeys)) continue;
                        warnings.push_back(Json::object(
                            {{"file", file},
                             {"pointer", pointer},
                             {"row", row.id},
                             {"column", c.name},
                             {"code", "missing-localization"},
                             {"message", "row '" + row.id + "', column '" + c.name + "': no translation for the key '" +
                                             key + "' in language '" + lf.tag + "' (" + lf.path + ")."},
                             {"hint", "Add the key to " + lf.path +
                                          " (i18n.import fills many at once); until then the game shows the default "
                                          "language's text."}}));
                    }
            }
        }
    }
    if (total > int(kMaxListedKeys))
        warnings.push_back(
            Json::object({{"file", ""},
                          {"pointer", ""},
                          {"row", ""},
                          {"column", ""},
                          {"code", "missing-localization"},
                          {"message", "and " + std::to_string(total - int(kMaxListedKeys)) +
                                          " more cells without a translation are not listed."},
                          {"hint", "Fix the listed ones, or run i18n.state for the counts per language."}}));
    return total;
}

const TableColumn& need_column(const TableDoc& doc, const std::string& name) {
    const TableColumn* c = doc.find_column(name);
    if (!c)
        throw CommandError("not_found",
                           "Table '" + doc.name + "' has no column '" + name + "'. " +
                               did_you_mean(name, column_names(doc, false)),
                           "The columns are listed in the table file's `columns`.");
    return *c;
}

// The computed columns of every table of the project that read `column` of `doc` (the table's own and, through `row`
// columns, other tables'), as {file, table, column}. `unchecked` gets the tables that do not parse.
struct ExprUse {
    std::string file, table, column;
    int tableIndex = 0;  // index in project.files
    int columnIndex = 0;
};
std::vector<ExprUse> expression_uses(const Project& project, const TableDoc& doc, const std::string& column,
                                     const std::string* to, std::vector<std::string>* unchecked,
                                     std::map<std::string, std::string>* rewritten = nullptr) {
    std::vector<ExprUse> out;
    const TableSet set = project.set();
    for (std::size_t fi = 0; fi < project.files.size(); ++fi) {
        const TableFile& f = project.files[fi];
        if (!f.doc) {
            if (unchecked) unchecked->push_back(f.path);
            continue;
        }
        for (std::size_t ci = 0; ci < f.doc->columns.size(); ++ci) {
            const TableColumn& c = f.doc->columns[ci];
            if (c.spec.type != TableColumnType::Computed) continue;
            if (f.doc->name == doc.name && c.name == column) continue;  // the column itself
            std::string text;
            if (expr_reads(set, *f.doc, c, doc.name, column, to, &text)) {
                out.push_back({f.path, f.doc->name, c.name, int(fi), int(ci)});
                if (rewritten) (*rewritten)[f.path + "|" + std::to_string(ci)] = text;
            }
        }
    }
    return out;
}

Json uses_json(const std::vector<ExprUse>& uses) {
    Json a = Json::array();
    for (std::size_t i = 0; i < uses.size() && i < kMaxListedRefs; ++i)
        a.push_back(Json::object({{"file", uses[i].file}, {"table", uses[i].table}, {"column", uses[i].column}}));
    return a;
}

Json unchecked_expr_warnings(const std::vector<std::string>& files) {
    Json a = Json::array();
    for (const std::string& f : files)
        a.push_back("'" + f +
                    "' does not parse, so its computed columns could not be checked or updated; fix it (data.check) "
                    "and check its expressions by hand.");
    return a;
}

// Parses an edited document, telling the problems of the schema (refused as they are) from the cells that do not fit it
// (listed as {row, pointer, column, why} in the error's data).
void refuse_unfit_cells(const Json& edited, const std::string& path, const std::string& column) {
    std::vector<TableIssue> issues;
    if (parse_table(edited, path, &issues).ok()) return;
    std::vector<TableIssue> schema, cells;
    for (const TableIssue& i : issues) (starts_with(i.pointer, "/rows/") ? cells : schema).push_back(i);
    if (!schema.empty())
        refuse("The new settings are not valid, so nothing was written.", schema,
               "Fix the settings named in `issues` (docs/DATA_TABLES.md, section 3) and call again.");
    if (cells.empty()) return;
    Json list = Json::array();
    for (std::size_t i = 0; i < cells.size() && i < 100; ++i)
        list.push_back(Json::object({{"row", cells[i].row},
                                     {"pointer", cells[i].pointer},
                                     {"column", cells[i].column},
                                     {"why", cells[i].message}}));
    throw CommandError(
        "invalid_argument",
        std::to_string(cells.size()) + " cell(s) of column '" + column +
            "' do not fit the new settings, the first: row '" + cells[0].row + "' (" + cells[0].pointer +
            "): " + cells[0].message,
        "Change those cells first (data.set), loosen the settings, or pass convert: true to convert what "
        "converts (a whole number to text, an int to a number, ...). Nothing was written.",
        Json::object({{"cells", list}, {"count", int(cells.size())}}));
}

}  // namespace

void register_data_authoring_commands(Engine& engine, Engine::Impl& I) {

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
        [&](const Json& a) {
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
            commit(engine, {c});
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
        [&](const Json& a) {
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
            commit(engine, {change});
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
                   [&](const Json& a) {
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
                       commit(engine, {change});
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
         "The translations of the removed rows stay in the language files: `orphanKeys` lists them. Result: "
         "{path, removed: [ids], dangling: [{file, table, row, column}] (only with force), orphanKeys: [{key, "
         "languages}] "
         "(only when a language file has some), undo}. Example: data.remove "
         "{\"table\":\"items\",\"row\":\"shield\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "row":{"type":"string","description":"The id of the row."},
               "rows":{"type":"array","description":"The ids of several rows.","items":{"type":"string"}},
               "force":{"type":"boolean","default":false,"description":"Remove even when other rows refer to them."}}})"),
         false, "data"},
        [&](const Json& a) {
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
            const Locales loc(
                I);  // read before the write: a language file that cannot be read must not fail a change made
            commit(engine, {change});
            Json out = Json::object({{"path", path}, {"removed", removed}, {"undo", undo_of({change})}});
            std::vector<std::string> keys;
            for (const Json& id : removed) row_key_bases(doc, id.get<std::string>(), keys);
            Json warnings = unchecked.empty() ? Json::array() : unchecked_warnings(unchecked);
            if (!keys.empty()) {
                int total = 0;
                Json orphans = orphan_keys(loc, keys, &total);
                if (total > 0) {
                    out["orphanKeys"] = orphans;
                    out["orphanKeyCount"] = total;
                }
                for (const Json& w : locale_warnings(loc)) warnings.push_back(w);
            }
            if (!refs.empty()) out["dangling"] = references_json(refs);
            if (!warnings.empty()) out["warnings"] = warnings;
            return out;
        });

    // ------------------------------------------------------------------------------------------------- rename_row --
    I.commands.add(
        {"data.rename_row", "Change a row's id and every reference to it in the project's tables.",
         "Renames the row `row` to `to`: its id cell, and every `row` cell (also inside list cells) of any table that "
         "points at it, "
         "the table's own included, are rewritten in the same call; all of the files are checked before the first is "
         "written, "
         "and none is written when one fails. The localization keys `data.<table>.<id>.<column>` of its localized "
         "columns move in every locales/<language>.json of the project in the same write (a language file that "
         "already has the new key refuses the rename). Scripts that name the id are not changed: project.graph shows "
         "what is left. Result: {path, from, to, updated: [files], references, localizationKeys, localeFiles, "
         "undo}. Example: data.rename_row {\"table\":\"items\",\"row\":\"sword\",\"to\":\"iron_sword\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","row","to"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "row":{"type":"string","description":"The current id."},
               "to":{"type":"string","description":"The new id: letters, digits, `_` and `-`; not used by another row."}}})"),
         false, "data"},
        [&](const Json& a) {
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
            // The translations of the row's localized cells move with it, in every language file of the project.
            std::vector<KeyMove> moves;
            for (const TableColumn& c : doc.columns)
                if (is_localized(c))
                    moves.push_back({table_text_key(doc.name, from, c.name), table_text_key(doc.name, to, c.name)});
            int movedKeys = 0;
            Json localeFiles = Json::array();
            for (Change& c : move_locale_keys(Locales(I), moves, &movedKeys)) {
                localeFiles.push_back(c.path);
                changes.push_back(std::move(c));
            }
            commit(engine, changes);
            Json result = Json::object({{"path", path},
                                        {"from", from},
                                        {"to", to},
                                        {"updated", updated},
                                        {"references", int(refs.size())},
                                        {"localizationKeys", movedKeys},
                                        {"localeFiles", localeFiles},
                                        {"undo", undo_of(changes)}});
            if (!unchecked.empty()) result["warnings"] = unchecked_warnings(unchecked);
            return result;
        });

    // ------------------------------------------------------------------------------------------------------ add_column --
    I.commands.add(
        {"data.add_column", "Add a column to a table; the rows that exist take its default.",
         "Adds `column` (an object {name, type, ...settings} as in docs/DATA_TABLES.md, section 3) at the end of the "
         "schema, or right after the column `after`. Every existing row takes the column's default (the kind's zero "
         "without one); a `required` column with no default is refused, and the refusal lists every row that would "
         "lack it. A computed column's expression is checked against the table (unknown names with \"did you mean\", "
         "cycles, a result of the wrong kind). Nothing is written when anything is wrong. Result: {path, column, "
         "index, "
         "rows, undo}. Example: data.add_column {\"table\":\"items\",\"column\":{\"name\":\"weight\",\"type\":"
         "\"number\",\"min\":0,\"default\":1},\"after\":\"price\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","column"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "column":{"type":"object","description":"The new column: {name, type, ...settings}; the settings of its kind (min, max, values, table, of, expr, default, required, unique, localized, doc)."},
               "after":{"type":"string","description":"The column it goes after. Default: the end."}}})"),
         false, "data"},
        [&](const Json& a) {
            const std::string path = table_path(a, "data.add_column", true);
            if (!a.contains("column") || !a["column"].is_object() || !a["column"].contains("name") ||
                !a["column"]["name"].is_string())
                bad_arg("'column' must be an object with a `name` and a `type`.",
                        "Pass {\"name\":\"weight\",\"type\":\"number\"}.");
            const std::string name = a["column"]["name"].get<std::string>();
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            if (doc.find_column(name))
                bad_arg("Table '" + doc.name + "' already has a column '" + name + "'.",
                        "Pick another name, or change the column with data.set_column.");
            Json json = edit.json;
            std::size_t at = json["columns"].size();
            if (a.contains("after") && !a["after"].is_null()) {
                if (!a["after"].is_string())
                    bad_arg("'after' must be a column name.", "Pass the column it goes after.");
                need_column(doc, a["after"].get<std::string>());
                at = std::size_t(doc.column_index(a["after"].get<std::string>())) + 1;
            }
            json["columns"].insert(json["columns"].begin() + std::ptrdiff_t(at), a["column"]);
            Change change = prepare(path, json, &edit, project);
            commit(engine, {change});
            return Json::object({{"path", path},
                                 {"column", name},
                                 {"index", int(at)},
                                 {"rows", int(doc.rows.size())},
                                 {"undo", undo_of({change})}});
        });

    // ------------------------------------------------------------------------------------------------------ set_column --
    I.commands.add(
        {"data.set_column", "Change a column's settings: type, range, enum values, default, doc, unique, localized...",
         "`spec` holds the settings to change; the others stay (a null value removes a setting). `name` is not one of "
         "them: data.rename_column renames. When `type` changes, only the name, `doc`, `required`, `unique` and "
         "`localized` (text only) carry over: write the settings of the new kind in `spec`. It is refused while a "
         "cell does not fit the new settings (a value out of the new range, an enum value that is no longer listed, "
         "a text in a column that became a number): the error's `data` has `cells`, one {row, pointer, column, why} "
         "per cell (up to 100) and `count`. With `convert` true the cells that convert without loss are converted "
         "first (a number to text, an int to a number, a number to an int when it is whole, text to an enum when the "
         "value is listed) and the rest still refuse. The id column keeps its type. Computed columns of other tables "
         "that read this one are not re-evaluated here: data.check does. A localized column that stops being "
         "localized (or text) leaves its translations in the language files: `orphanKeys` lists them. Result: {path, "
         "column, converted, orphanKeys, undo}. "
         "Example: data.set_column {\"table\":\"items\",\"column\":\"price\",\"spec\":{\"type\":\"number\","
         "\"max\":9999},\"convert\":true}",
         parse_schema(
             R"({"type":"object","additionalProperties":false,"required":["table","column","spec"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "column":{"type":"string","description":"The column's name."},
               "spec":{"type":"object","description":"The settings to change: type, min, max, values, assetType, table, of, expr, result, default, required, unique, localized, doc. null removes one."},
               "convert":{"type":"boolean","default":false,"description":"Convert the cells that convert without loss to the new type."}}})"),
         false, "data"},
        [&](const Json& a) {
            const std::string path = table_path(a, "data.set_column", true);
            const std::string name = need_string(a, "column", "Pass the column's name.");
            if (!a.contains("spec") || !a["spec"].is_object() || a["spec"].empty())
                bad_arg("'spec' must be an object with the settings to change.",
                        "Pass e.g. {\"min\":0,\"max\":100} or {\"type\":\"number\"}.");
            const Json& spec = a["spec"];
            if (spec.contains("name"))
                bad_arg("'spec' has a `name`.", "data.rename_column changes a column's name (and what reads it).");
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            const TableColumn& col = need_column(doc, name);
            const std::size_t ci = std::size_t(doc.column_index(name));
            Json json = edit.json;
            const Json oldCol = json["columns"][ci];
            const bool typeChange = spec.contains("type") && spec["type"] != oldCol["type"];
            if (col.spec.type == TableColumnType::Id && typeChange)
                bad_arg("The id column '" + name + "' keeps the type id.", "Change its `doc` only.");
            Json newCol = oldCol;
            if (typeChange) {
                newCol = Json::object({{"name", name}});
                for (const char* keep : {"doc", "required", "unique"})
                    if (oldCol.contains(keep)) newCol[keep] = oldCol[keep];
                if (oldCol.contains("localized") && spec["type"] == "text") newCol["localized"] = oldCol["localized"];
            }
            for (auto it = spec.begin(); it != spec.end(); ++it) {
                if (it.value().is_null())
                    newCol.erase(it.key());
                else
                    newCol[it.key()] = it.value();
            }
            int converted = 0;
            if (typeChange && a.value("convert", false) && spec["type"].is_string()) {
                const auto to = table_column_type_from_name(spec["type"].get<std::string>());
                const auto scalar = [](TableColumnType t) {
                    return t != TableColumnType::List && t != TableColumnType::Computed;
                };
                if (to && scalar(*to) && scalar(col.spec.type))
                    for (Json& row : json["rows"])
                        if (row.is_object() && row.contains(name))
                            if (auto c = convert_cell(row[name], col.spec.type, *to)) {
                                if (*c != row[name]) ++converted;
                                row[name] = *c;
                            }
            }
            json["columns"][ci] = newCol;
            refuse_unfit_cells(json, path, name);
            std::shared_ptr<const TableDoc> after;
            Change change = prepare(path, json, &edit, project, &after);
            const Locales loc(
                I);  // read before the write: a language file that cannot be read must not fail a change made
            commit(engine, {change});
            Json out =
                Json::object({{"path", path}, {"column", name}, {"converted", converted}, {"undo", undo_of({change})}});
            const TableColumn* now = after ? after->find_column(name) : nullptr;
            if (is_localized(col) && !(now && is_localized(*now))) {  // its translations no longer belong to a cell
                std::vector<std::string> keys;
                for (const TableRow& r : doc.rows) keys.push_back(table_text_key(doc.name, r.id, name));
                int total = 0;
                Json orphans = orphan_keys(loc, keys, &total);
                if (total > 0) {
                    out["orphanKeys"] = orphans;
                    out["orphanKeyCount"] = total;
                }
                const Json warnings = locale_warnings(loc);
                if (!warnings.empty()) out["warnings"] = warnings;
            }
            return out;
        });

    // ---------------------------------------------------------------------------------------------------- rename_column --
    I.commands.add(
        {"data.rename_column", "Rename a column and everything that reads it: rows, expressions and translations.",
         "Renames the column `column` to `to`: the schema, the cell of every row, the computed columns of this table "
         "whose expression names it and the expressions of OTHER tables that reach it through a `row` column "
         "(`weapon.damage` where `weapon` points at this table), and, for a localized column, the keys "
         "`data.<table>.<id>.<column>` of every language file of the project. All files are checked before the first "
         "is written and none is written when one fails (a language file that already has a key at the new name "
         "refuses). The id column can be renamed; it stays the id column. Result: {path, from, to, updated: [files], "
         "expressions, localizationKeys, localeFiles, undo}. Example: data.rename_column {\"table\":\"items\","
         "\"column\":\"price\",\"to\":\"cost\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","column","to"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "column":{"type":"string","description":"The current name."},
               "to":{"type":"string","description":"The new name: letters, digits and `_`, starting with a letter or `_`; not used by another column."}}})"),
         false, "data"},
        [&](const Json& a) {
            const std::string path = table_path(a, "data.rename_column", true);
            const std::string from = need_string(a, "column", "Pass the column's current name.");
            const std::string to = need_string(a, "to", "Pass the new name.");
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            const TableColumn& col = need_column(doc, from);
            if (from == to) bad_arg("The column already is called '" + to + "'.", "Pass a different name in 'to'.");
            if (doc.find_column(to))
                bad_arg("Table '" + doc.name + "' already has a column '" + to + "'.", "Pick a name no column has.");
            std::map<std::string, Json> edited;
            edited[path] = edit.json;
            edited[path]["columns"][std::size_t(doc.column_index(from))]["name"] = to;
            for (Json& row : edited[path]["rows"]) {
                if (!row.is_object() || !row.contains(from)) continue;
                Json renamed = Json::object();
                for (auto it = row.begin(); it != row.end(); ++it)
                    renamed[it.key() == from ? to : it.key()] = it.value();
                row = std::move(renamed);
            }
            std::vector<std::string> unchecked;
            std::map<std::string, std::string> texts;
            const std::vector<ExprUse> uses = expression_uses(project, doc, from, &to, &unchecked, &texts);
            for (const ExprUse& u : uses) {
                if (!edited.count(u.file)) edited[u.file] = project.files[std::size_t(u.tableIndex)].json;
                edited[u.file]["columns"][std::size_t(u.columnIndex)]["expr"] =
                    texts[u.file + "|" + std::to_string(u.columnIndex)];
            }
            Json updated = Json::array();
            std::vector<Change> changes = prepare_all(edited, path, edit, project, "rename", &updated);
            std::vector<KeyMove> moves;
            if (is_localized(col))
                for (const TableRow& r : doc.rows)
                    moves.push_back({table_text_key(doc.name, r.id, from), table_text_key(doc.name, r.id, to)});
            int movedKeys = 0;
            Json localeFiles = Json::array();
            for (Change& c : move_locale_keys(Locales(I), moves, &movedKeys)) {
                localeFiles.push_back(c.path);
                changes.push_back(std::move(c));
            }
            commit(engine, changes);
            Json result = Json::object({{"path", path},
                                        {"from", from},
                                        {"to", to},
                                        {"updated", updated},
                                        {"expressions", int(uses.size())},
                                        {"localizationKeys", movedKeys},
                                        {"localeFiles", localeFiles},
                                        {"undo", undo_of(changes)}});
            if (!unchecked.empty()) result["warnings"] = unchecked_expr_warnings(unchecked);
            return result;
        });

    // ---------------------------------------------------------------------------------------------------- remove_column --
    I.commands.add(
        {"data.remove_column",
         "Remove a column and its cells; refused while a computed column reads it, unless forced.",
         "Removes the column `column` from the schema and its cell from every row. A computed column of this table or "
         "of another one (through a `row` column) that reads it makes the call refuse: the error's `data` lists them "
         "(`uses`, `count`), so they can be changed first. `force` removes it anyway when only OTHER tables read it "
         "and returns them in `broken` (data.check then reports each); a computed column of the same table that reads "
         "it still refuses, because the table would not be valid. The id column cannot be removed. The translations "
         "of a localized column stay in the language files: `orphanKeys` lists them. Result: {path, column, broken: "
         "[{file, table, column}] (only with force), orphanKeys: [{key, languages}], undo}. Example: "
         "data.remove_column {\"table\":\"items\",\"column\":\"weight\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","column"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "column":{"type":"string","description":"The column to remove."},
               "force":{"type":"boolean","default":false,"description":"Remove even when computed columns of other tables read it."}}})"),
         false, "data"},
        [&](const Json& a) {
            const std::string path = table_path(a, "data.remove_column", true);
            const std::string name = need_string(a, "column", "Pass the column's name.");
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            const TableColumn& col = need_column(doc, name);
            if (col.spec.type == TableColumnType::Id)
                bad_arg("The id column '" + name + "' cannot be removed.", "Every table has its id column.");
            std::vector<std::string> unchecked;
            const std::vector<ExprUse> uses = expression_uses(project, doc, name, nullptr, &unchecked);
            const bool force = a.value("force", false);
            std::vector<ExprUse> same;
            for (const ExprUse& u : uses)
                if (u.table == doc.name) same.push_back(u);
            if ((!uses.empty() && !force) || !same.empty()) {
                const std::vector<ExprUse>& shown = same.empty() ? uses : same;
                throw CommandError(
                    "invalid_argument",
                    std::to_string(shown.size()) + " computed column(s) read '" + name + "', the first: table '" +
                        shown[0].table + "', column '" + shown[0].column + "'.",
                    same.empty() ? "Change those columns first (data.set_column), or pass force: true to "
                                   "remove it and let data.check report them."
                                 : "A computed column of this table reads it, so the table would not be "
                                   "valid: remove or change it first (force covers other tables only).",
                    Json::object({{"uses", uses_json(shown)}, {"count", int(shown.size())}}));
            }
            Json json = edit.json;
            json["columns"].erase(json["columns"].begin() + doc.column_index(name));
            for (Json& row : json["rows"])
                if (row.is_object()) row.erase(name);
            Change change = prepare(path, json, &edit, project);
            const Locales loc(
                I);  // read before the write: a language file that cannot be read must not fail a change made
            commit(engine, {change});
            Json out = Json::object({{"path", path}, {"column", name}, {"undo", undo_of({change})}});
            if (!uses.empty()) out["broken"] = uses_json(uses);
            Json warnings = unchecked.empty() ? Json::array() : unchecked_expr_warnings(unchecked);
            if (is_localized(col)) {
                std::vector<std::string> keys;
                for (const TableRow& r : doc.rows) keys.push_back(table_text_key(doc.name, r.id, name));
                int total = 0;
                Json orphans = orphan_keys(loc, keys, &total);
                if (total > 0) {
                    out["orphanKeys"] = orphans;
                    out["orphanKeyCount"] = total;
                }
                for (const Json& w : locale_warnings(loc)) warnings.push_back(w);
            }
            if (!warnings.empty()) out["warnings"] = warnings;
            return out;
        });

    // ----------------------------------------------------------------------------------------------------- move_column --
    I.commands.add(
        {"data.move_column", "Change the order of the columns.",
         "Moves the column `column` to the position `to` (0 is the first; the id column stays there, so it is 1 or "
         "more) or right after the column `after`: give one of them. Only the order of the schema changes (the "
         "columns of the editor, the CSV and the rows of `data.get`); a computed column must stay after the computed "
         "columns it reads. Result: {path, column, index, undo}. Example: data.move_column "
         "{\"table\":\"items\",\"column\":"
         "\"weight\",\"after\":\"id\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","column"],"properties":{
               "table":{"type":"string","description":"The table: its file name without .table.json (\"items\"), or its project path."},
               "column":{"type":"string","description":"The column to move."},
               "to":{"type":"integer","description":"Its new position, counted from 0; at least 1."},
               "after":{"type":"string","description":"The column it goes after."}}})"),
         false, "data"},
        [&](const Json& a) {
            const std::string path = table_path(a, "data.move_column", true);
            const std::string name = need_string(a, "column", "Pass the column's name.");
            if (a.contains("to") == a.contains("after"))
                bad_arg("Give either 'to' (a position) or 'after' (a column), not both and not neither.",
                        "Pass {\"to\": 1} or {\"after\": \"id\"}.");
            Project project;
            TableFile edit = load_for_edit(path);
            const TableDoc& doc = *edit.doc;
            const TableColumn& col = need_column(doc, name);
            if (col.spec.type == TableColumnType::Id)
                bad_arg("The id column '" + name + "' stays the first column.", "Move the other columns.");
            Json json = edit.json;
            Json& cols = json["columns"];
            const Json item = cols[std::size_t(doc.column_index(name))];
            cols.erase(cols.begin() + doc.column_index(name));
            std::size_t at = 0;
            if (a.contains("after")) {
                const std::string after = a["after"].is_string() ? a["after"].get<std::string>() : "";
                if (after == name) bad_arg("A column cannot go after itself.", "Name another column in 'after'.");
                need_column(doc, after);
                for (std::size_t i = 0; i < cols.size(); ++i)
                    if (cols[i]["name"] == after) at = i + 1;
            } else {
                if (!a["to"].is_number_integer() || a["to"].get<std::int64_t>() < 1 ||
                    a["to"].get<std::int64_t>() >= std::int64_t(doc.columns.size()))
                    bad_arg("'to' must be a position from 1 to " + std::to_string(doc.columns.size() - 1) + ".",
                            "Position 0 is the id column's.");
                at = std::size_t(a["to"].get<std::int64_t>());
            }
            cols.insert(cols.begin() + std::ptrdiff_t(at), item);
            Change change = prepare(path, json, &edit, project);
            commit(engine, {change});
            return Json::object({{"path", path}, {"column", name}, {"index", int(at)}, {"undo", undo_of({change})}});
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
        [&](const Json& a) {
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
            commit(engine, {change});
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
        [&](const Json& a) {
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
            commit(engine, {change});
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
         "one `name`. In a project with languages, a localized column's cell with no translation key "
         "(`data.<table>.<id>.<column>`) in a language other than the default one is the warning "
         "`missing-localization` "
         "(one per cell and language, the first 100 listed; `missingLocalization` counts them all). Result: {ok, "
         "files, errors: [{file, pointer, row, column, code, message, hint}], warnings: "
         "[...]}; `ok` "
         "is true when there are no errors. Read-only. Example: data.check {\"table\":\"items\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "table":{"type":"string","description":"One table: its file name without .table.json, or its project path. Without it every table is checked."}}})"),
         true, "data"},
        [&](const Json& a) {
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
            int missing = 0;
            if (I.i18n.enabled()) missing = missing_localization(I, r.files, warnings);
            Json out =
                Json::object({{"ok", errors.empty()}, {"files", files}, {"errors", errors}, {"warnings", warnings}});
            if (missing > 0) out["missingLocalization"] = missing;
            return out;
        });

    // ----------------------------------------------------------------------------------------------------- restore --
    I.commands.add(
        {"data.restore",
         "Put table and CSV files back to whole texts, or delete them: the undo and redo of the data.* edits.",
         "Every command that writes a table or a CSV returns `undo` = {command: \"data.restore\", args: {files: "
         "[{path, text}]}}; "
         "calling it writes each `text` (the whole previous file, at most 8 MiB; it is not checked, the file may have "
         "had "
         "errors) or, when `text` is null, deletes the file (the undo of creating one). Only *.table.json, *.csv and "
         "the "
         "locales/<language>.json of the languages factoria.json lists are "
         "accepted. All of the files are written, or none (a failure puts the already written ones back). Its own "
         "result "
         "carries the `undo` that goes forward again (redo). Example: data.restore {\"files\":[{\"path\":"
         "\"assets/data/items.table.json\",\"text\":null}]}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["files"],"properties":{
               "files":{"type":"array","description":"[{path, text}]: text is the whole file, or null to delete it. Up to 100.","items":{"type":"object"}}}})"),
         false, "data"},
        [&](const Json& a) {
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
                bool locale = false;  // locales/<tag>.json of a language factoria.json lists, and nothing else
                if (starts_with(path, "locales/") && ends_with(lower, ".json")) {
                    const std::string tag = path.substr(8, path.size() - 8 - 5);
                    for (const std::string& l : I.i18n.languages()) locale = locale || l == tag;
                }
                if (!ends_with(lower, kTableSuffix) && !ends_with(lower, ".csv") && !locale)
                    bad_arg(at + "'" + path + "' is not a table, CSV or language file.",
                            "data.restore only writes *.table.json, *.csv and the locales/<language>.json of the "
                            "languages factoria.json lists.");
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
                    if (locale &&
                        !parse_json(starts_with(c.text, "\xEF\xBB\xBF") ? c.text.substr(3) : c.text, path).ok())
                        bad_arg(at + "`text` of '" + path + "' is not JSON.", "A language file is a JSON object.");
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
                engine.invalidate_data_tables();
                throw;
            }
            clear_table_cache();
            engine.invalidate_data_tables();
            return Json::object({{"files", int(changes.size())}, {"deleted", deleted}, {"undo", undo_of(changes)}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"data.create", capability_sets::writes_project()},
                                                 {"data.set", capability_sets::writes_project()},
                                                 {"data.add", capability_sets::writes_project()},
                                                 {"data.remove", capability_sets::writes_project()},
                                                 {"data.rename_row", capability_sets::writes_project()},
                                                 {"data.add_column", capability_sets::writes_project()},
                                                 {"data.set_column", capability_sets::writes_project()},
                                                 {"data.rename_column", capability_sets::writes_project()},
                                                 {"data.remove_column", capability_sets::writes_project()},
                                                 {"data.move_column", capability_sets::writes_project()},
                                                 {"data.import_csv", capability_sets::writes_project()},
                                                 {"data.export_csv", capability_sets::writes_project()},
                                                 {"data.check", capability_sets::reads()},
                                                 {"data.restore", capability_sets::writes_project()},
                                             });
}

}  // namespace fa
