// data.get, data.query and data.list: the game's read side of the data tables (`*.table.json`, docs/DATA_TABLES.md). They are the API
// behind `fa.data.table("items")` in scripts, so the player has them; the commands that create and edit a table are in tools/authoring.
//
// The tables of the project are found by their file under assets/ (`items` is assets/**/items.table.json; the table's `name` also
// answers) and read through load_table(), which caches by path, time and size. This file keeps what the commands share: the list of
// the table files, the last good version of each (so a cross-table `row` column and `weapon.damage` in a computed column resolve),
// and the problems of the last read. A table that is edited on disk is read again by the next command and by the hot reload poll
// (Impl::dataFilesChanged), which sends the game event "data.reloaded" {table, path}; a read that fails keeps the old table, logs the
// problems with file and JSON pointer, and sends no event.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <format>
#include <map>
#include <memory>
#include <set>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/expr.h"
#include "fa/scene/table.h"

namespace fa {

namespace {

constexpr int kMaxLoggedIssues = 20;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

}  // namespace

DataFileLook data_file_look(bool present, std::int64_t mtime, std::int64_t size, std::int64_t nowNs,
                            const DataFileStamp& last, bool noTimeAssets) {
    constexpr std::int64_t kSettleNs = 2'000'000'000LL;
    if (!present) return DataFileLook::Gone;
    if (!last.read) return DataFileLook::Reread;
    if (mtime < 0)
        return noTimeAssets ? DataFileLook::Unchanged  // no time: an APK asset, which never changes
                            : DataFileLook::Reread;    // a stat that failed: look again, do not trust the stamp
    if (mtime != last.mtime || size != last.size) return DataFileLook::Reread;
    const std::int64_t away = nowNs > mtime ? nowNs - mtime : mtime - nowNs;
    return away <= kSettleNs && !last.contentSeen ? DataFileLook::Reread : DataFileLook::Unchanged;
}

namespace {

std::string stem_of(const std::string& path) {
    const std::size_t slash = path.find_last_of('/');
    std::string file = slash == std::string::npos ? path : path.substr(slash + 1);
    if (ends_with(to_lower(file), kTableSuffix)) file.resize(file.size() - std::string_view(kTableSuffix).size());
    return file;
}

std::vector<std::string> split_dots(std::string_view name) {
    std::vector<std::string> out;
    std::size_t from = 0;
    while (true) {
        const std::size_t dot = name.find('.', from);
        if (dot == std::string_view::npos) {
            out.emplace_back(name.substr(from));
            return out;
        }
        out.emplace_back(name.substr(from, dot - from));
        from = dot + 1;
    }
}

std::string join(const std::vector<std::string>& v, const char* sep = ", ") {
    std::string out;
    for (const std::string& s : v) out += (out.empty() ? "" : sep) + s;
    return out;
}

std::int64_t steady_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch())
        .count();
}
constexpr std::int64_t kLookEveryMs = 200;

struct Look {
    std::uint64_t frame = ~std::uint64_t(0), generation = ~std::uint64_t(0);
    std::int64_t ms = 0;
    // True when it is time to look (and notes it): another frame, kLookEveryMs of real time or another generation.
    bool would_be_due(const Engine::Impl& impl, std::int64_t now) const {
        return !(frame == impl.endedFrames && generation == impl.dataGeneration && now - ms < kLookEveryMs);
    }
    bool due(const Engine::Impl& impl) {
        const std::int64_t now = steady_ms();
        if (!would_be_due(impl, now)) return false;
        frame = impl.endedFrames;
        generation = impl.dataGeneration;
        ms = now;
        return true;
    }
};

struct Entry {
    std::string path;                     // project path, "assets/data/items.table.json"
    std::string stem;                     // "items"
    std::shared_ptr<const TableDoc> doc;  // the last version that read cleanly (null: none yet)
    std::string error;                    // why the last read failed ("" = it read)
    std::vector<TableIssue> issues;       // every problem of the last failed read
    DataFileStamp
        stamp;  // of the last attempt, good or not: a broken file is not parsed (and logged) again until it changes
    // The last look at the file: a look happens when the frame is another, 200 ms passed (an engine that does not tick still sees an
    // edit) or Impl::dataGeneration moved. A cache guard only: nothing of the simulation reads it.
    Look look;
    bool gone = false;  // the last look found the file missing: the caller drops the entry
    std::string name() const { return doc ? doc->name : stem; }
};

struct DataTables {
    Engine::Impl* impl = nullptr;
    std::map<std::string, Entry> byPath;
    bool indexed = false;
    Look rescanLook;  // the last listing of assets/
    TableSet set;
    bool setDirty = true;

    // ---- reading the files
    void announce(const Entry& e) {
        FA_INFO("data", "Table '{}' ({}) reloaded", e.name(), e.path);
        impl->world.events().game.push_back(
            GameEvent{"data.reloaded", Json::object({{"table", e.name()}, {"path", e.path}}), kNullEntity});
    }

    void log_failure(const Entry& e) {
        if (e.issues.empty()) {
            FA_ERROR("data", "{}", e.error);
            return;
        }
        int n = 0;
        for (const TableIssue& i : e.issues) {
            if (++n > kMaxLoggedIssues) {
                FA_ERROR("data", "{}: and {} more problems", e.path, e.issues.size() - kMaxLoggedIssues);
                break;
            }
            FA_ERROR("data", "{}", table_issue_text(i));
        }
        if (e.doc) FA_ERROR("data", "{}: the table keeps its last good version", e.path);
    }

    // Reads the file if it changed since the last attempt (data_file_look decides). Returns true when the table has a new good version.
    // Without `force` a file is looked at when it is due (see Look: another frame, 200 ms of real time or an invalidation): a command
    // called many times in a frame costs one look, and the hot reload poll (which passes `force`) covers edits while it is on. An entry whose file is gone is dropped by the caller (see `gone`).
    bool refresh(Entry& e, bool sendEvent, bool force) {
        // On Android a file with no time that was read once is an APK asset: it never changes, and nothing asks the file system again.
        if (impl->dataProbe.noTimeAssets && e.stamp.read && e.stamp.mtime < 0) return false;
        if (!(e.look.due(*impl) || force)) return false;
        e.gone = false;
        const Engine::Impl::DataFileProbe& probe = impl->dataProbe;
        const std::int64_t mtime = probe.modified_time ? probe.modified_time(e.path) : fs::modified_time(e.path);
        // Only a file with no time needs to be asked whether it is there (a real file with a time is); the size is one stat.
        const bool present = mtime >= 0 || (probe.exists ? probe.exists(e.path) : fs::exists(e.path));
        const std::int64_t size = !present ? -1 : (probe.file_size ? probe.file_size(e.path) : fs::file_size(e.path));
        const std::int64_t nowNs = fs::file_time_ns(std::filesystem::file_time_type::clock::now());
        const DataFileLook look = data_file_look(present, mtime, size, nowNs, e.stamp, impl->dataProbe.noTimeAssets);
        if (look == DataFileLook::Gone) e.gone = true;
        if (look != DataFileLook::Reread) return false;
        const bool same = e.stamp.read && mtime == e.stamp.mtime && size == e.stamp.size;
        if (!same) e.stamp.contentSeen = false;
        e.stamp.read = true;
        e.stamp.mtime = mtime;
        e.stamp.size = size;
        // Without `issues` load_table keeps the cached document when the content is the same (with them it always parses again, and
        // the pointer would differ: an unchanged table would be announced). Only a failure asks again, for the list of problems.
        std::vector<TableIssue> issues;
        auto r = load_table(e.path);
        if (!r) {
            auto again = load_table(e.path, &issues);
            if (again) {
                r = std::move(again);  // the file changed between the two reads
            } else {
                std::string error = again.error().message;
                if (issues.empty() && !again.error().hint.empty()) error += " " + again.error().hint;
                if (same && error == e.error) {
                    e.stamp.contentSeen = true;  // the same failure, not said again
                    return false;
                }
                e.error = std::move(error);
                e.issues = std::move(issues);
                log_failure(e);
                return false;
            }
        }
        if (e.doc == *r) {  // the content is the one already held
            if (same) e.stamp.contentSeen = true;
            return false;
        }
        const bool wasNew = e.doc == nullptr;
        e.doc = *r;
        e.error.clear();
        e.issues.clear();
        e.stamp.contentSeen = false;
        setDirty = true;
        if (sendEvent && (indexed || !wasNew)) announce(e);
        return true;
    }

    // The table files under assets/: new ones are added, the ones that are gone dropped. Without `force` when it is due (see Look).
    void rescan(bool sendEvents, bool force = false) {
        if (indexed && !(rescanLook.due(*impl) || force)) return;
        if (!indexed || force) rescanLook.due(*impl);  // noted, so the next command in this frame does not list again
        std::set<std::string> found;
        for (const std::string& f : fs::list("assets", true))
            if (ends_with(to_lower(f), kTableSuffix)) found.insert(f);
        for (auto it = byPath.begin(); it != byPath.end();) {
            if (found.count(it->first) == 0) {
                FA_INFO("data", "Table file {} is gone", it->first);
                it = byPath.erase(it);
                setDirty = true;
            } else {
                ++it;
            }
        }
        for (const std::string& f : found) {
            auto [it, added] = byPath.try_emplace(f);
            if (added) {
                it->second.path = f;
                it->second.stem = stem_of(f);
            }
            refresh(it->second, sendEvents, force);
        }
        indexed = true;
    }

    // Before a command reads table `name`: its files and the tables its `row` columns point to (the direct ones: a computed column
    // reads them) are looked at, each when it is due (see Look); one that is gone is dropped.
    void ensure_fresh(const std::string& name) {
        if (!indexed) {
            rescan(false);
            return;
        }
        // Nothing allocates while no look is due (the usual case of a command called many times in a frame): the entries
        // of the table and of the tables its `row` columns point to are only asked whether their look is due.
        const std::int64_t now = steady_ms();
        bool anyDue = false;
        auto is_due = [&](const Entry& e) {
            return !(impl->dataProbe.noTimeAssets && e.stamp.read && e.stamp.mtime < 0) &&
                   e.look.would_be_due(*impl, now);
        };
        for_each_candidate(name, [&](Entry& e) {
            anyDue = anyDue || is_due(e);
            if (!e.doc || anyDue) return;
            for (const TableColumn& c : e.doc->columns) {
                const std::string& target = row_target(c);
                if (!target.empty())
                    for_each_candidate(target, [&](Entry& other) { anyDue = anyDue || is_due(other); });
            }
        });
        if (anyDue) {
            std::set<Entry*> look;
            for (Entry* e : candidates(name)) {
                look.insert(e);
                if (!e->doc) continue;
                for (const TableColumn& c : e->doc->columns) {
                    const std::string& target = row_target(c);
                    if (!target.empty())
                        for (Entry* other : candidates(target)) look.insert(other);
                }
            }
            for (Entry* e : look) refresh(*e, true, false);
        }
        for (auto it = byPath.begin(); it != byPath.end();) {
            if (it->second.gone) {
                FA_INFO("data", "Table file {} is gone", it->first);
                it = byPath.erase(it);
                setDirty = true;
            } else {
                ++it;
            }
        }
    }

    const TableSet& tables() {
        if (setDirty) {
            set.tables.clear();
            for (auto& [path, e] : byPath)
                if (e.doc) set.tables.push_back(e.doc);
            setDirty = false;
        }
        return set;
    }

    std::vector<std::string> names() const {
        std::set<std::string> out;
        for (const auto& [path, e] : byPath) {
            out.insert(e.stem);
            if (e.doc) out.insert(e.doc->name);
        }
        return {out.begin(), out.end()};
    }

    static const std::string& row_target(const TableColumn& c) {
        static const std::string none;
        return c.spec.type == TableColumnType::Row    ? c.spec.table
               : c.spec.type == TableColumnType::List ? (c.item.table.empty() ? none : c.item.table)
                                                      : none;
    }

    template <class F>
    void for_each_candidate(const std::string& name, F&& fn) {
        for (auto& [path, e] : byPath)
            if (e.stem == name || (e.doc && e.doc->name == name)) fn(e);
    }

    std::vector<Entry*> candidates(const std::string& name) {
        std::vector<Entry*> out;
        for (auto& [path, e] : byPath)
            if (e.stem == name || (e.doc && e.doc->name == name)) out.push_back(&e);
        return out;
    }

    // The table called `name`, or a CommandError that lists what exists.
    Entry& find(const std::string& command, const std::string& name) {
        ensure_fresh(name);
        std::vector<Entry*> c = candidates(name);
        if (c.empty()) {
            rescan(true);  // a file added since the last look (assets/ is listed when due, see Look)
            c = candidates(name);
        }
        if (c.empty()) {
            const std::vector<std::string> all = names();
            const std::string sugg = did_you_mean(name, all);
            throw CommandError("not_found", std::format("{}: there is no table named '{}'", command, name),
                               all.empty()
                                   ? "This project has no *.table.json file under assets/ (docs/DATA_TABLES.md "
                                     "shows the format). data.list lists the tables."
                                   : (sugg.empty() ? "" : sugg + " ") + "Tables of this project: " + join(all) + ".");
        }
        if (c.size() > 1)
            throw CommandError("invalid_argument",
                               std::format("{}: the name '{}' is ambiguous: {} and {} are both tables of that name",
                                           command, name, c[0]->path, c[1]->path),
                               "Rename one of the files (or its `name`) so every table has a name of its own.");
        return *c[0];
    }

    // The table `name` as a readable document: a table with no good version is an error that lists its problems.
    const TableDoc& doc_of(const std::string& command, const std::string& name) {
        Entry& e = find(command, name);
        if (!e.doc) {
            std::string text;
            int n = 0;
            for (const TableIssue& i : e.issues) {
                if (++n > 5) {
                    text += std::format("\n... and {} more problems", e.issues.size() - 5);
                    break;
                }
                text += (text.empty() ? "" : "\n") + table_issue_text(i);
            }
            if (text.empty()) text = e.error;
            throw CommandError("failed",
                               std::format("{}: table '{}' ({}) cannot be read:\n{}", command, name, e.path, text),
                               "Fix the file; the engine reads it again as soon as it changes.");
        }
        return *e.doc;
    }
};

// ---------------------------------------------------------------------------------------------------- reading cells --
std::vector<std::string> column_names(const TableDoc& doc, bool includeLists = true) {
    std::vector<std::string> n;
    for (const TableColumn& c : doc.columns)
        if (includeLists || c.spec.type != TableColumnType::List) n.push_back(c.name);
    return n;
}

[[noreturn]] void fail_value(const std::string& command, const Error& error) {
    throw CommandError("failed", command + ": " + error.message, error.hint);
}

// The text of a `localized` cell in the language in use (docs/DATA_TABLES.md, section 6), when a string table has it.
void localize_cell(const Engine::Impl& I, const TableDoc& doc, const TableRow& row, const TableColumn& col,
                   Json& value) {
    if (!I.i18n.enabled() || !col.localized) return;
    if (col.spec.type == TableColumnType::Text && value.is_string()) {
        if (auto t = I.i18n.translate(table_text_key(doc.name, row.id, col.name))) value = *t;
    } else if (col.spec.type == TableColumnType::List && col.item.type == TableColumnType::Text && value.is_array()) {
        for (std::size_t k = 0; k < value.size(); ++k)
            if (value[k].is_string())
                if (auto t = I.i18n.translate(table_text_key(doc.name, row.id, col.name, int(k) + 1))) value[k] = *t;
    }
}

Json row_json(const std::string& command, const Engine::Impl& I, const TableDoc& doc, const TableRow& row,
              const TableSet& set, bool raw) {
    auto r = table_row_json(doc, row, set);
    if (!r) fail_value(command, r.error());
    if (!raw)
        for (const TableColumn& col : doc.columns)
            if (col.localized) localize_cell(I, doc, row, col, (*r)[col.name]);
    return std::move(*r);
}

// `command` is a C string so a literal binds no temporary to the reference these return (GCC's -Wdangling-reference).
const TableRow& find_row(const char* command, const TableDoc& doc, const std::string& id) {
    const TableRow* row = doc.find_row(id);
    if (row) return *row;
    std::vector<std::string> ids;
    ids.reserve(doc.rows.size());
    for (const TableRow& r : doc.rows) ids.push_back(r.id);
    throw CommandError("not_found", std::format("{}: table '{}' has no row '{}'", command, doc.name, id),
                       did_you_mean(id, ids));
}

const TableColumn& find_column(const char* command, const TableDoc& doc, const std::string& name,
                               const char* argument) {
    if (const TableColumn* c = doc.find_column(name)) return *c;
    throw CommandError("not_found",
                       std::format("{}: table '{}' has no column '{}' (in `{}`)", command, doc.name, name, argument),
                       did_you_mean(name, column_names(doc)));
}

// The value of `a.b.c` in a row: each name but the last is a `row` column that points to a row of another table.
Result<Json> read_path(const TableDoc& doc, const TableRow& row, const std::vector<std::string>& segs, std::size_t k,
                       const TableSet& set) {
    auto v = table_cell(doc, row, segs[k], set);
    if (!v || k + 1 == segs.size()) return v;
    const TableColumn* c = doc.find_column(segs[k]);
    if (!c || c->spec.type != TableColumnType::Row)
        return make_error("'" + segs[k] + "' is not a row column, so '." + segs[k + 1] + "' cannot follow it",
                          "Only a column of type row points to another table.");
    if (int(k) + 1 >= kTableMaxRefDepth)
        return make_error("the name follows more than " + std::to_string(kTableMaxRefDepth) + " row columns", "");
    const std::string id = v->get<std::string>();
    const TableDoc* target = c->spec.table == doc.name ? &doc : set.find(c->spec.table);
    if (id.empty())
        return make_error("the row column '" + c->name + "' of row '" + row.id + "' points nowhere (it is empty)",
                          "Give the cell a row id, or do not read through it.");
    if (!target)
        return make_error("table '" + c->spec.table + "' (the `table` of column '" + c->name + "') is not loaded", "");
    const TableRow* next = target->find_row(id);
    if (!next)
        return make_error("the row column '" + c->name + "' points to '" + id + "', which is not a row of table '" +
                              target->name + "'",
                          "Fix the id in the cell.");
    return read_path(*target, *next, segs, k + 1, set);
}

// `where`: parsed once, every name checked against the columns (a typo is an error with "did you mean", not "false" for every row).
Expr compile_where(const TableDoc& doc, const std::string& text) {
    ExprIssue ei;
    auto e = parse_expr(text, {}, &ei);
    if (!e)
        throw CommandError("invalid_argument",
                           "data.query: `where` is not a valid expression: " + ei.message +
                               (ei.column > 0 ? " (column " + std::to_string(ei.column) + " of the expression)" : ""),
                           ei.hint.empty() ? "Write the condition over the table's columns, like: price > 50 and "
                                             "rarity != \"common\"."
                                           : ei.hint);
    for (const std::string& var : expr_variables(*e)) {
        const std::vector<std::string> segs = split_dots(var);
        const TableColumn* c = doc.find_column(segs[0]);
        if (!c)
            throw CommandError("not_found",
                               std::format("data.query: `where` reads '{}', but table '{}' has no column '{}'", var,
                                           doc.name, segs[0]),
                               did_you_mean(segs[0], column_names(doc, false)));
        if (c->spec.type == TableColumnType::List)
            throw CommandError(
                "invalid_argument",
                std::format("data.query: `where` reads '{}', a list column, which an expression cannot read", var),
                "Use a column of one value, or filter the rows in the script.");
        if (segs.size() > 1 && c->spec.type != TableColumnType::Row)
            throw CommandError(
                "invalid_argument",
                std::format("data.query: `where` reads '{}', but '{}' is not a row column", var, segs[0]),
                "Only a column of type row points to another table: weapon.damage.");
    }
    return *e;
}

int compare_json(const Json& a, const Json& b) {
    if (a.is_number() && b.is_number()) {
        const double x = a.get<double>(), y = b.get<double>();
        return x < y ? -1 : (x > y ? 1 : 0);
    }
    if (a.is_string() && b.is_string()) return a.get_ref<const std::string&>().compare(b.get_ref<const std::string&>());
    if (a.is_boolean() && b.is_boolean()) return int(a.get<bool>()) - int(b.get<bool>());
    return a.dump().compare(b.dump());
}

struct SortKey {
    int column;
    bool descending;
};

std::vector<SortKey> parse_sort(const TableDoc& doc, const Json& sort) {
    std::vector<std::string> items;
    if (sort.is_string())
        items.push_back(sort.get<std::string>());
    else if (sort.is_array())
        for (const Json& s : sort) {
            if (!s.is_string())
                throw CommandError("invalid_argument",
                                   "data.query: every entry of `sort` is a column name, like \"price\" or \"-price\"",
                                   "Write sort as \"price\" or [\"-rarity\", \"name\"].");
            items.push_back(s.get<std::string>());
        }
    std::vector<SortKey> keys;
    for (std::string name : items) {
        bool desc = false;
        if (!name.empty() && (name[0] == '-' || name[0] == '+')) {
            desc = name[0] == '-';
            name.erase(0, 1);
        }
        const TableColumn& c = find_column("data.query", doc, name, "sort");
        if (c.spec.type == TableColumnType::List)
            throw CommandError("invalid_argument", "data.query: `sort` cannot use the list column '" + name + "'",
                               "Sort by a column of one value.");
        keys.push_back({doc.column_index(name), desc});
    }
    return keys;
}

}  // namespace

void register_data_commands(Engine& /*engine*/, Engine::Impl& I) {
    auto state = std::make_shared<DataTables>();
    state->impl = &I;

    // The hot reload poll (Engine::Impl::poll_hot_reload) says which table files changed; they are read now and "data.reloaded" goes out.
    I.dataFilesChanged = [state](const std::vector<std::string>& changed) {
        if (!state->indexed) {
            // Nothing read a table yet: the files are read now, and each one that reads is announced.
            state->rescan(false, true);
            for (const std::string& p : changed) {
                auto it = state->byPath.find(p);
                if (it != state->byPath.end() && it->second.doc) state->announce(it->second);
            }
            return;
        }
        state->rescan(true, true);
    };

    I.commands.add(
        {"data.list", "List the data tables of the project, or the row ids of one.",
         "Without `table`: every *.table.json under assets/ with its name, file, row count and columns (a table that "
         "cannot be read says "
         "why). With `table`: its row ids in file order. Tables are named by their file (`items` for "
         "assets/data/items.table.json) or "
         "by the `name` inside it. Example: data.list {\"table\": \"items\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "table":{"type":"string","description":"A table's name. Without it: every table of the project."}}})"),
         true, "game"},
        [state](const Json& a) {
            DataTables& d = *state;
            if (a.contains("table")) {
                const TableDoc& doc = d.doc_of("data.list", a["table"].get<std::string>());
                Json ids = Json::array();
                for (const TableRow& r : doc.rows) ids.push_back(r.id);
                return Json::object({{"table", doc.name}, {"ids", ids}, {"count", doc.rows.size()}});
            }
            d.rescan(
                d.indexed);  // the discovery command also sees files added since the last look (when due, see Look)
            Json list = Json::array();
            for (const auto& [path, e] : d.byPath) {
                Json t = Json::object({{"name", e.name()}, {"path", path}});
                if (e.doc) {
                    t["doc"] = e.doc->doc;
                    t["rows"] = e.doc->rows.size();
                    Json cols = Json::array();
                    for (const TableColumn& c : e.doc->columns)
                        cols.push_back(Json::object({{"name", c.name}, {"type", table_column_type_name(c.spec.type)}}));
                    t["columns"] = cols;
                }
                if (!e.error.empty()) t["error"] = e.error;
                list.push_back(std::move(t));
            }
            return Json::object({{"tables", list}, {"count", list.size()}});
        });

    I.commands.add(
        {"data.get", "Read one row of a data table, or one cell of it.",
         "Returns {table, row: {column: value, ...}} with the computed columns evaluated, or with `column` {table, "
         "row, column, value}. "
         "Values are typed: numbers, text, bools, lists as arrays, a `row` column as the id of the other table's row, "
         "a color as \"#rrggbb\". "
         "Text of `localized` columns comes in the language in use unless `raw` is true. A row or column that does not "
         "exist is an error "
         "with \"did you mean\" (with `orNull`, a missing row answers row null). Example: data.get "
         "{\"table\":\"items\",\"row\":\"sword\","
         "\"column\":\"price\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table","row"],"properties":{
               "table":{"type":"string","description":"The table's name (data.list lists them)."},
               "row":{"type":"string","description":"The row's id (the first column)."},
               "column":{"type":"string","description":"One column: the answer is that cell's value instead of the whole row."},
               "raw":{"type":"boolean","description":"True: localized text columns give the text of the file, not the translation. Default false."},
               "orNull":{"type":"boolean","description":"True: a row that does not exist answers row null instead of an error. Default false."}}})"),
         true, "game"},
        [&I, state](const Json& a) {
            DataTables& d = *state;
            const TableDoc& doc = d.doc_of("data.get", a["table"].get<std::string>());
            const std::string id = a["row"].get<std::string>();
            const bool raw = a.value("raw", false);
            if (a.value("orNull", false) && !doc.find_row(id))
                return Json::object({{"table", doc.name}, {"row", nullptr}});
            const TableRow& row = find_row("data.get", doc, id);
            if (a.contains("column")) {
                const std::string name = a["column"].get<std::string>();
                const TableColumn& col = find_column("data.get", doc, name, "column");
                auto v = table_cell(doc, row, name, d.tables());
                if (!v) fail_value("data.get", v.error());
                if (!raw) localize_cell(I, doc, row, col, *v);
                return Json::object({{"table", doc.name}, {"row", id}, {"column", name}, {"value", *v}});
            }
            return Json::object({{"table", doc.name}, {"row", row_json("data.get", I, doc, row, d.tables(), raw)}});
        });

    I.commands.add(
        {"data.query", "Find rows of a data table: filter by a condition, sort, limit.",
         "Returns {table, rows: [row objects], count, matched}: the rows for which `where` is true (all without it), "
         "sorted by `sort`, "
         "the first `limit` of them; `matched` counts before the limit. `where` is an expression over the columns "
         "(computed ones "
         "too, `weapon.damage` through a row column): price > 50 and rarity != \"common\". `sort` is a column or a "
         "list, \"-price\" "
         "for descending; the order of the file breaks ties. `where` and `sort` see the text of the file, not "
         "translations. "
         "Example: data.query {\"table\":\"items\",\"where\":\"price > 50\",\"sort\":\"-price\",\"limit\":3}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["table"],"properties":{
               "table":{"type":"string","description":"The table's name (data.list lists them)."},
               "where":{"type":"string","description":"A condition over the row's columns, in the expression language of docs/DIALOGUE.md section 4. Default: every row."},
               "sort":{"anyOf":[{"type":"string"},{"type":"array","items":{"type":"string"}}],"description":"A column name, or a list of them; a leading - sorts descending. An enum column sorts in the order its values are declared."},
               "limit":{"type":"integer","minimum":0,"maximum":20000,"description":"At most this many rows. Default: all."},
               "raw":{"type":"boolean","description":"True: localized text columns give the text of the file, not the translation. Default false."}}})"),
         true, "game"},
        [&I, state](const Json& a) {
            DataTables& d = *state;
            const TableDoc& doc = d.doc_of("data.query", a["table"].get<std::string>());
            const TableSet& set = d.tables();
            const bool raw = a.value("raw", false);
            std::optional<Expr> where;
            if (a.contains("where") && !a["where"].get<std::string>().empty()) where = compile_where(doc, a["where"]);
            std::vector<SortKey> keys;
            if (a.contains("sort")) keys = parse_sort(doc, a["sort"]);

            std::vector<const TableRow*> matched;
            for (const TableRow& row : doc.rows) {
                if (where) {
                    std::string pending;
                    ExprEnv env;
                    env.variable = [&](std::string_view name) -> std::optional<ExprValue> {
                        auto v = read_path(doc, row, split_dots(name), 0, set);
                        if (!v) {
                            pending = v.error().message;
                            return std::nullopt;
                        }
                        auto ev = ExprValue::from_json(*v);
                        if (!ev) pending = "'" + std::string(name) + "' is not a number, text or bool";
                        return ev;
                    };
                    env.variableNames = [&] { return column_names(doc, false); };
                    ExprIssue ei;
                    auto ok = eval_condition(*where, env, &ei);
                    if (!ok)
                        throw CommandError("failed",
                                           std::format("data.query: row '{}' of table '{}': {}", row.id, doc.name,
                                                       pending.empty() ? ok.error().message : pending),
                                           pending.empty() ? ok.error().hint : "");
                    if (!*ok) continue;
                }
                matched.push_back(&row);
            }
            if (!keys.empty()) {
                // The key of each row is read once, so a computed column is not evaluated at every comparison.
                std::vector<std::pair<const TableRow*, std::vector<Json>>> keyed;
                keyed.reserve(matched.size());
                for (const TableRow* row : matched) {
                    std::vector<Json> k;
                    for (const SortKey& sk : keys) {
                        const TableColumn& col = doc.columns[std::size_t(sk.column)];
                        auto v = table_cell(doc, *row, col.name, set);
                        if (!v) fail_value("data.query", v.error());
                        if (col.spec.type == TableColumnType::Enum && v->is_string()) {
                            // An enum sorts in the order its values are declared (common, rare, epic), not alphabetically.
                            const auto at =
                                std::find(col.spec.values.begin(), col.spec.values.end(), v->get<std::string>());
                            k.push_back(int(at - col.spec.values.begin()));
                        } else {
                            k.push_back(std::move(*v));
                        }
                    }
                    keyed.emplace_back(row, std::move(k));
                }
                std::stable_sort(keyed.begin(), keyed.end(), [&](const auto& x, const auto& y) {
                    for (std::size_t i = 0; i < keys.size(); ++i) {
                        const int c = compare_json(x.second[i], y.second[i]);
                        if (c != 0) return keys[i].descending ? c > 0 : c < 0;
                    }
                    return false;
                });
                for (std::size_t i = 0; i < keyed.size(); ++i) matched[i] = keyed[i].first;
            }
            const std::size_t total = matched.size();
            std::size_t take = total;
            if (a.contains("limit")) take = std::min<std::size_t>(total, std::size_t(a["limit"].get<std::int64_t>()));
            Json rows = Json::array();
            for (std::size_t i = 0; i < take; ++i)
                rows.push_back(row_json("data.query", I, doc, *matched[i], set, raw));
            return Json::object({{"table", doc.name}, {"rows", rows}, {"count", take}, {"matched", total}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"data.list", capability_sets::reads()},
                                                 {"data.get", capability_sets::reads()},
                                                 {"data.query", capability_sets::reads()},
                                             });
}

}  // namespace fa
