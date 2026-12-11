// The checks of the data tables of a project: see fa/authoring/table_check.h.
#include "fa/authoring/table_check.h"

#include <algorithm>
#include <map>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"

namespace fa {

int TableProjectCheck::errorCount() const {
    int n = 0;
    for (const TableProjectIssue& i : issues) n += i.error ? 1 : 0;
    return n;
}
int TableProjectCheck::warningCount() const { return int(issues.size()) - errorCount(); }

std::string table_stem(const std::string& path) {
    const std::size_t slash = path.find_last_of('/');
    std::string name = slash == std::string::npos ? path : path.substr(slash + 1);
    const std::size_t n = std::string(kTableSuffix).size();
    if (name.size() >= n && to_lower(name.substr(name.size() - n)) == kTableSuffix) name.resize(name.size() - n);
    return name;
}

std::vector<std::string> list_table_files() {
    std::vector<std::string> out;
    for (const std::string& f : fs::list("assets", true))
        if (ends_with(to_lower(f), kTableSuffix)) out.push_back(f);
    std::sort(out.begin(), out.end());
    return out;
}

TableFileLookup find_table_file(const std::string& stem) {
    TableFileLookup r;
    const std::vector<std::string> all = list_table_files();
    std::vector<std::string> hits, stems;
    for (const std::string& f : all) {
        stems.push_back(table_stem(f));
        if (stems.back() == stem) hits.push_back(f);
    }
    if (hits.size() == 1) {
        r.path = hits[0];
        return r;
    }
    if (hits.empty()) {
        std::sort(stems.begin(), stems.end());
        stems.erase(std::unique(stems.begin(), stems.end()), stems.end());
        r.error = "The project has no table '" + stem + "'. " + did_you_mean(stem, stems);
        r.hint = "Tables are assets/**/<name>.table.json; data.create makes one. Pass the project path to name a file.";
    } else {
        r.error = "Two tables are called '" + stem + "': '" + hits[0] + "' and '" + hits[1] + "'.";
        r.hint = "Pass the project path of the one you mean, and rename one of the files: a table is found by its file "
                 "name.";
    }
    return r;
}

TableFile read_table_file(const std::string& path) {
    TableFile f;
    f.path = path;
    if (fs::file_size(path) > kTableMaxFileBytes) {
        f.issues.push_back({path, "", "", "", "too-big",
                            "the table file is over " + std::to_string(kTableMaxFileBytes) + " bytes",
                            "Split the table into several files."});
        return f;
    }
    auto text = fs::read_text(path);
    if (!text.ok()) {
        f.issues.push_back({path, "", "", "", "unreadable", "The table cannot be read: " + text.error().message,
                            text.error().hint.empty() ? "Check the file's permissions." : text.error().hint});
        return f;
    }
    f.readable = true;
    f.text = *text;
    auto json = parse_json(f.text, path);
    if (!json.ok()) {
        f.issues.push_back({path, "", "", "", "bad-json", json.error().message,
                            json.error().hint.empty()
                                ? "Fix the JSON syntax; schemas/table.schema.json describes the format."
                                : json.error().hint});
        return f;
    }
    f.json = std::move(*json);
    auto doc = parse_table(f.json, path, &f.issues);
    if (doc.ok()) {
        f.doc = *doc;
    } else if (f.issues.empty()) {
        f.issues.push_back({path, "", "", "", "invalid", doc.error().message, doc.error().hint});
    }
    return f;
}

namespace {

bool asset_exists(const std::string& p) {
    auto norm = fs::normalize_checked(p);
    return norm.ok() && !norm->empty() && fs::exists(*norm);
}

TableProjectIssue from_issue(const TableIssue& i, const std::string& file) {
    TableProjectIssue o;
    o.file = i.file.empty() ? file : i.file;
    o.pointer = i.pointer;
    o.row = i.row;
    o.column = i.column;
    o.code = i.code;
    o.message = i.message;
    o.hint = i.hint.empty() ? "Fix the table (docs/DATA_TABLES.md, schemas/table.schema.json)." : i.hint;
    return o;
}

// An asset cell names a file that exists but is of another kind than its column says ("texture" column, a .wav).
void asset_kind_issues(const TableDoc& doc, std::vector<TableProjectIssue>& out) {
    for (std::size_t ci = 0; ci < doc.columns.size(); ++ci) {
        const TableColumn& c = doc.columns[ci];
        const bool list = c.spec.type == TableColumnType::List;
        const TableValueSpec& s = list ? c.item : c.spec;
        if (s.type != TableColumnType::Asset || s.assetType.empty() || s.assetType == "any") continue;
        for (const TableRow& row : doc.rows) {
            if (ci >= row.cells.size() || row.cells[ci].is_null()) continue;
            auto check = [&](const Json& v, const std::string& ptr) {
                if (!v.is_string() || v.get_ref<const std::string&>().empty()) return;
                const std::string& p = v.get_ref<const std::string&>();
                if (!asset_exists(p)) return;  // validate_table reports a missing file
                const std::string kind = asset_type_of(p);
                if (kind == s.assetType) return;
                TableProjectIssue i;
                i.file = doc.file;
                i.pointer = ptr;
                i.row = row.id;
                i.column = c.name;
                i.error = kind != "other";
                i.code = "asset-kind";
                i.message = "row '" + row.id + "', column '" + c.name + "': '" + p + "' is " +
                            (kind == "other" ? "a file of a kind the engine does not know" : "a " + kind + " file") +
                            ", the column holds " + s.assetType + " files";
                i.hint = "Point the cell at a " + s.assetType + " file, or change the column's assetType.";
                out.push_back(std::move(i));
            };
            const std::string ptr = "/rows/" + std::to_string(row.index) + "/" + c.name;
            if (list && row.cells[ci].is_array())
                for (std::size_t k = 0; k < row.cells[ci].size(); ++k)
                    check(row.cells[ci][k], ptr + "/" + std::to_string(k));
            else if (!list)
                check(row.cells[ci], ptr);
        }
    }
}

}  // namespace

TableProjectCheck check_table_project(const std::vector<std::string>& only) {
    TableProjectCheck result;
    const std::vector<std::string> all = list_table_files();
    std::vector<std::string> files = only.empty() ? all : only;
    std::sort(files.begin(), files.end());
    files.erase(std::unique(files.begin(), files.end()), files.end());
    result.files = files;

    // Every table is read: a `row` column may point at any of them.
    std::map<std::string, TableFile> loaded;
    TableSet set;
    for (const std::string& f : all) {
        auto it = loaded.emplace(f, read_table_file(f)).first;
        if (it->second.doc) set.tables.push_back(it->second.doc);
    }
    for (const std::string& f : files)
        if (!loaded.count(f)) loaded.emplace(f, read_table_file(f));

    // Names: two files with one stem (the key of the commands) and two tables with one name (the key of `row` columns).
    std::map<std::string, std::string> stems, names;
    for (const std::string& f : all) {
        const std::string stem = to_lower(table_stem(f));
        const bool asked = std::find(files.begin(), files.end(), f) != files.end();
        if (auto [it, fresh] = stems.emplace(stem, f); !fresh && asked)
            result.issues.push_back({f, "", "", "", true, "stem-collision",
                                     "'" + f + "' and '" + it->second + "' have the same file name, so '" +
                                         table_stem(f) + "' would name both.",
                                     "Rename one of the files: a table is found by its file name (ignoring case)."});
        const auto& tf = loaded.at(f);
        if (!tf.doc) continue;
        if (auto [it, fresh] = names.emplace(tf.doc->name, f); !fresh && asked)
            result.issues.push_back({f, "/name", "", "", true, "duplicate-name",
                                     "the table name '" + tf.doc->name + "' is also used by '" + it->second + "'.",
                                     "Table names are unique in a project: change `name` in one of them."});
    }

    for (const std::string& f : files) {
        const TableFile& tf = loaded.at(f);
        if (!tf.readable && tf.issues.empty())
            result.issues.push_back({f, "", "", "", true, "unreadable", "The table cannot be read.",
                                     "Check that the file exists and its permissions."});
        for (const TableIssue& i : tf.issues) result.issues.push_back(from_issue(i, f));
        if (!tf.doc) continue;
        for (const TableIssue& i : validate_table(*tf.doc, set, asset_exists))
            result.issues.push_back(from_issue(i, f));
        asset_kind_issues(*tf.doc, result.issues);
    }
    return result;
}

}  // namespace fa
