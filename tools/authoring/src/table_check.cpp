// The checks of the data tables of a project: see fa/authoring/table_check.h.
#include "fa/authoring/table_check.h"

#include <algorithm>
#include <map>
#include <unordered_set>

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

bool is_localized(const TableColumn& c) {
    return c.localized && (c.spec.type == TableColumnType::Text ||
                           (c.spec.type == TableColumnType::List && c.item.type == TableColumnType::Text));
}

constexpr int kMaxListedMissing = 100;

// The names of one language file, or why it cannot be used (a missing file has neither: it is no problem here).
struct LocaleNames {
    std::string tag, path, problem;
    bool exists = false;
    std::unordered_set<std::string> names;
};

LocaleNames read_locale_names(const std::string& tag) {
    LocaleNames f;
    f.tag = tag;
    f.path = "locales/" + tag + ".json";
    f.exists = fs::exists(f.path);
    if (!f.exists) return f;
    auto bytes = fs::read_bytes(f.path);
    if (!bytes.ok()) {
        f.problem = bytes.error().message;
        return f;
    }
    std::string body(bytes->begin(), bytes->end());
    if (starts_with(body, "\xEF\xBB\xBF")) body.erase(0, 3);
    auto j = parse_json(body, f.path);
    if (!j.ok())
        f.problem = j.error().message;
    else if (!j->is_object())
        f.problem = "the file is not a JSON object";
    else
        index_locale_names(*j, "", f.names);
    return f;
}

// The warnings `missing-localization`: a localized cell with text and no key in the string table of a language other than the
// default one. Lists up to kMaxListedMissing and a last warning that counts the rest; returns how many cells lack a key.
int missing_localization(const TableLocalization& loc, const std::vector<std::string>& files,
                         const std::map<std::string, TableFile>& loaded, std::vector<TableProjectIssue>& out) {
    auto warn = [&](std::string file, std::string pointer, std::string row, std::string column, const char* code,
                    std::string message, std::string hint) {
        out.push_back({std::move(file), std::move(pointer), std::move(row), std::move(column), false, code,
                       std::move(message), std::move(hint)});
    };
    std::vector<LocaleNames> locales;
    for (const std::string& tag : loc.languages) locales.push_back(read_locale_names(tag));
    // a file that cannot be used is a warning, never a failure of the check
    for (const LocaleNames& lf : locales)
        if (lf.exists && !lf.problem.empty())
            warn(lf.path, "", "", "", "locale-unreadable",
                 "'" + lf.path + "' could not be used (" + lf.problem + "), so the translations of language '" +
                     lf.tag + "' were not checked.",
                 "Fix the language file (factoria validate lists the problem).");
    int total = 0;
    for (const std::string& file : files) {
        const auto found = loaded.find(file);
        if (found == loaded.end() || !found->second.doc) continue;
        const TableDoc& doc = *found->second.doc;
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
                    for (const LocaleNames& lf : locales) {
                        if (lf.tag == loc.defaultLanguage || (lf.exists && lf.problem.empty() && lf.names.count(key)))
                            continue;
                        if (lf.exists && !lf.problem.empty()) continue;  // the file itself is the problem (validate)
                        if (++total > kMaxListedMissing) continue;
                        warn(file, pointer, row.id, c.name, "missing-localization",
                             "row '" + row.id + "', column '" + c.name + "': no translation for the key '" + key +
                                 "' in language '" + lf.tag + "' (" + lf.path + ").",
                             "Add the key to " + lf.path +
                                 " (i18n.import fills many at once); until then the game shows the default language's "
                                 "text.");
                    }
            }
        }
    }
    if (total > kMaxListedMissing)
        warn("", "", "", "", "missing-localization",
             "and " + std::to_string(total - kMaxListedMissing) + " more cells without a translation are not listed.",
             "Fix the listed ones, or run i18n.state for the counts per language.");
    return total;
}

}  // namespace

void index_locale_names(const Json& node, const std::string& prefix, std::unordered_set<std::string>& names) {
    for (auto it = node.begin(); it != node.end(); ++it) {
        if (!it.key().empty() && it.key()[0] == '$') continue;
        const std::string name = prefix.empty() ? it.key() : prefix + "." + it.key();
        for (std::size_t at = name.find('.'); at != std::string::npos; at = name.find('.', at + 1))
            names.insert(name.substr(0, at));
        names.insert(name);
        if (it->is_object()) index_locale_names(*it, name, names);
    }
}

TableProjectCheck check_table_project(const std::vector<std::string>& only, const TableLocalization* localization) {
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
    // A collision is reported on the file that was asked, whichever of the two it is (the first or the later one).
    std::map<std::string, std::string> stems, names;
    auto is_asked = [&](const std::string& f) { return std::find(files.begin(), files.end(), f) != files.end(); };
    for (const std::string& f : all) {
        const std::string stem = to_lower(table_stem(f));
        if (auto [it, fresh] = stems.emplace(stem, f); !fresh && (is_asked(f) || is_asked(it->second))) {
            const std::string& on = is_asked(f) ? f : it->second;
            const std::string& other = is_asked(f) ? it->second : f;
            result.issues.push_back({on, "", "", "", true, "stem-collision",
                                     "'" + on + "' and '" + other + "' have the same file name, so '" + table_stem(on) +
                                         "' would name both.",
                                     "Rename one of the files: a table is found by its file name (ignoring case)."});
        }
        const auto& tf = loaded.at(f);
        if (!tf.doc) continue;
        if (auto [it, fresh] = names.emplace(tf.doc->name, f); !fresh && (is_asked(f) || is_asked(it->second))) {
            const std::string& on = is_asked(f) ? f : it->second;
            const std::string& other = is_asked(f) ? it->second : f;
            result.issues.push_back({on, "/name", "", "", true, "duplicate-name",
                                     "the table name '" + tf.doc->name + "' is also used by '" + other + "'.",
                                     "Table names are unique in a project: change `name` in one of them."});
        }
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
    if (localization && !localization->languages.empty())
        result.missingLocalization = missing_localization(*localization, files, loaded, result.issues);
    return result;
}

}  // namespace fa
