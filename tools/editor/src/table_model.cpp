#include "table_model.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"

namespace fa::editor {

namespace {

std::string lower_ascii(std::string_view s) {
    std::string r(s);
    for (char& c : r)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return r;
}

bool contains_nocase(std::string_view haystack, std::string_view needle) {
    if (needle.empty()) return true;
    return lower_ascii(haystack).find(lower_ascii(needle)) != std::string::npos;
}

// data.query's order for two values (engine/runtime/src/data_commands.cpp compare_json): numbers by value, text by bytes, bools
// false before true, anything else by its JSON text.
int compare_values(const Json& a, const Json& b) {
    if (a.is_number() && b.is_number()) {
        const double x = a.get<double>(), y = b.get<double>();
        return x < y ? -1 : (x > y ? 1 : 0);
    }
    if (a.is_string() && b.is_string()) return a.get_ref<const std::string&>().compare(b.get_ref<const std::string&>());
    if (a.is_boolean() && b.is_boolean()) return int(a.get<bool>()) - int(b.get<bool>());
    return a.dump().compare(b.dump());
}

std::string number_text(double x) {
    if (std::isfinite(x) && x == std::floor(x) && std::fabs(x) < 1e15)
        return std::format("{}", static_cast<long long>(x));
    return std::format("{}", x);
}

std::string table_arg(const TableDoc& doc) { return doc.file.empty() ? doc.name : doc.file; }

Error err(std::string message, std::string hint) { return make_error(std::move(message), std::move(hint)); }

void errors_first(std::vector<TableMark>& v) {
    std::stable_sort(v.begin(), v.end(), [](const TableMark& a, const TableMark& b) { return a.error && !b.error; });
}

// A stored cell as written (a missing one shows its default), a computed one as read.
Json value_at(const TableDoc& doc, const TableComputed* computed, int row, int column) {
    const TableColumn& col = doc.columns[std::size_t(column)];
    if (col.spec.type == TableColumnType::Computed) {
        if (!computed || std::size_t(column) >= computed->size() ||
            std::size_t(row) >= (*computed)[std::size_t(column)].size())
            return Json();
        return (*computed)[std::size_t(column)][std::size_t(row)];
    }
    const TableRow& r = doc.rows[std::size_t(row)];
    if (std::size_t(column) < r.cells.size() && !r.cells[std::size_t(column)].is_null())
        return r.cells[std::size_t(column)];
    return col.defaultValue;
}

// Whether a cell's text passes a column filter: an enum or bool must be the same text (case ignored), others contain it.
bool passes(const TableColumn& column, const std::string& text, std::string_view wanted) {
    const TableColumnType t = column.spec.type;
    if (t == TableColumnType::Enum || t == TableColumnType::Bool) return lower_ascii(text) == lower_ascii(wanted);
    return contains_nocase(text, wanted);
}

std::string_view trimmed(std::string_view s) {
    while (!s.empty() && (s.front() == ' ' || s.front() == '\t' || s.front() == '\r' || s.front() == '\n')) s.remove_prefix(1);
    while (!s.empty() && (s.back() == ' ' || s.back() == '\t' || s.back() == '\r' || s.back() == '\n')) s.remove_suffix(1);
    return s;
}

Result<Json> parse_value(const TableValueSpec& spec, std::string_view text) {
    const std::string shown = "'" + std::string(text.substr(0, 40)) + (text.size() > 40 ? "..." : "") + "'";
    switch (spec.type) {
        case TableColumnType::Int:
        case TableColumnType::Number: {
            const std::string_view t = trimmed(text);
            const Json v = Json::parse(t.begin(), t.end(), nullptr, false);
            if (v.is_discarded() || !v.is_number())
                return err(shown + " is not a number.", "Write digits, with a point for decimals: 12.5");
            if (spec.type == TableColumnType::Number || v.is_number_integer()) return v;
            const double d = v.get<double>();
            if (!(std::fabs(d) < 9.0e15) || d != std::floor(d))
                return err(shown + " is not a whole number.", "This column takes whole numbers.");
            return Json(static_cast<std::int64_t>(d));
        }
        case TableColumnType::Bool: {
            const std::string t = lower_ascii(trimmed(text));
            if (t == "true" || t == "1" || t == "yes") return Json(true);
            if (t == "false" || t == "0" || t == "no") return Json(false);
            return err(shown + " is not true or false.", "Write true or false.");
        }
        case TableColumnType::Enum: {
            const std::string t = lower_ascii(trimmed(text));
            for (const std::string& v : spec.values)
                if (lower_ascii(v) == t) return Json(v);
            return err(shown + " is not one of the column's values.", did_you_mean(trimmed(text), spec.values));
        }
        case TableColumnType::Color: {
            const std::string t(trimmed(text));
            float rgba[4];
            if (!table_color_to_rgba(t, rgba)) return err(shown + " is not a color.", "Write #rrggbb or #rrggbbaa.");
            return Json(t);
        }
        default: return Json(std::string(text));
    }
}

}  // namespace

Result<Json> table_parse_cell(const TableColumn& column, std::string_view text) {
    if (text.empty()) return Json(nullptr);
    if (column.spec.type == TableColumnType::Computed)
        return err("A computed column holds no value.", "Change its expression with Edit column.");
    if (column.spec.type != TableColumnType::List) return parse_value(column.spec, text);
    const std::string_view t = trimmed(text);
    if (t.starts_with("[")) {
        const Json v = Json::parse(t.begin(), t.end(), nullptr, false);
        if (v.is_discarded() || !v.is_array())
            return err("The list is not a JSON array.", "Write it as [\"a\", \"b\"] or as a, b");
        return v;
    }
    Json out = Json::array();
    for (std::size_t at = 0; at <= t.size() && !t.empty();) {
        const std::size_t comma = std::min(t.find(',', at), t.size());
        auto item = parse_value(column.item, trimmed(t.substr(at, comma - at)));
        if (!item.ok()) return item.error();
        out.push_back(std::move(*item));
        at = comma + 1;
    }
    return out;
}

std::vector<std::vector<std::string>> table_parse_tsv(std::string_view text) {
    std::vector<std::vector<std::string>> rows;
    std::vector<std::string> row;
    std::string cell;
    std::size_t i = 0;
    bool more = false;  // the row has a cell that is not closed yet
    while (i < text.size()) {
        if (cell.empty() && text[i] == '"') {
            for (++i; i < text.size(); ++i) {
                if (text[i] == '"') {
                    if (i + 1 < text.size() && text[i + 1] == '"') {
                        cell += '"';
                        ++i;
                        continue;
                    }
                    ++i;
                    break;
                }
                if (text[i] != '\r') cell += text[i];
            }
            more = true;
        }
        for (; i < text.size() && text[i] != '\t' && text[i] != '\n'; ++i)
            if (!(text[i] == '\r' && (i + 1 == text.size() || text[i + 1] == '\n'))) {
                cell += text[i];
                more = true;
            }
        if (i == text.size()) break;
        const bool newline = text[i++] == '\n';
        row.push_back(std::move(cell));
        cell.clear();
        more = !newline;
        if (newline) {
            rows.push_back(std::move(row));
            row.clear();
        }
    }
    if (more || !row.empty()) {
        row.push_back(std::move(cell));
        rows.push_back(std::move(row));
    }
    return rows;
}

Result<Json> table_plan_paste(const TableDoc& doc, const std::vector<int>& view, const std::vector<int>& rows, int first,
                              int last, std::string_view text) {
    const int columns = int(doc.columns.size());
    if (rows.empty() || first < 0 || last < first || last >= columns)
        return err("No cell is selected.", "Click the cell where the paste starts.");
    if (text.size() > std::size_t(kTableMaxFileBytes))
        return err("The clipboard holds more than a table can.", "Import a large sheet with CSV.");
    const std::vector<std::vector<std::string>> block = table_parse_tsv(text);
    if (block.empty()) return err("The clipboard is empty.", "Copy the cells first.");
    const bool fill = block.size() == 1 && block[0].size() == 1;
    Json cells = Json::array();
    std::size_t count = 0;
    auto put = [&](int row, int column, const std::string& value) -> Result<void> {
        const TableColumn& col = doc.columns[std::size_t(column)];
        if (col.spec.type == TableColumnType::Id || col.spec.type == TableColumnType::Computed) return {};
        if (++count > kTableMaxPasteCells)
            return err("The paste is over " + std::to_string(kTableMaxPasteCells) + " cells.",
                       "Paste it in parts, or import it with CSV.");
        const std::string& id = doc.rows[std::size_t(row)].id;
        auto v = table_parse_cell(col, value);
        if (!v.ok())
            return err("row '" + id + "', column '" + col.name + "': " + v.error().message, v.error().hint);
        cells.push_back(Json::object({{"row", id}, {"column", col.name}, {"value", std::move(*v)}}));
        return {};
    };
    if (fill) {
        for (int r : rows)
            for (int c = first; c <= last; ++c)
                if (auto done = put(r, c, block[0][0]); !done.ok()) return done.error();
    } else {
        const auto from = std::find(view.begin(), view.end(), rows.front());
        if (from == view.end()) return err("No cell is selected.", "Click the cell where the paste starts.");
        const std::size_t top = std::size_t(from - view.begin());
        for (std::size_t i = 0; i < block.size() && top + i < view.size(); ++i)
            for (std::size_t k = 0; k < block[i].size() && first + int(k) < columns; ++k)
                if (auto done = put(view[top + i], first + int(k), block[i][k]); !done.ok()) return done.error();
    }
    if (cells.empty())
        return err("The paste lands only on the id or computed columns.", "Select a cell of another column.");
    return cells;
}

std::vector<int> table_view(const TableViewInput& input, const std::atomic<bool>* cancel) {
    std::vector<int> out;
    if (!input.doc) return out;
    const TableDoc& doc = *input.doc;
    const TableFilter& filter = input.filter;
    const TableComputed* computed = input.computed.get();
    const int rows = int(doc.rows.size()), columns = int(doc.columns.size());
    auto text_of = [&](int r, int c) { return table_value_text(value_at(doc, computed, r, c)); };
    std::vector<std::pair<int, std::string>> colFilters;
    for (const auto& [name, wanted] : filter.columns) {
        const int c = doc.column_index(name);
        if (c >= 0 && !wanted.empty()) colFilters.emplace_back(c, wanted);
    }
    const std::string needle = lower_ascii(filter.text);
    for (int r = 0; r < rows; ++r) {
        if (cancel && (r & 255) == 0 && cancel->load()) return {};
        if (filter.problemsOnly &&
            (!input.problems || input.problems->count(doc.rows[std::size_t(r)].id) == 0))
            continue;
        bool ok = true;
        for (const auto& [c, wanted] : colFilters)
            if (!passes(doc.columns[std::size_t(c)], text_of(r, c), wanted)) {
                ok = false;
                break;
            }
        if (ok && !needle.empty()) {
            ok = lower_ascii(doc.rows[std::size_t(r)].id).find(needle) != std::string::npos;
            for (int c = 1; c < columns && !ok; ++c) ok = lower_ascii(text_of(r, c)).find(needle) != std::string::npos;
        }
        if (ok) out.push_back(r);
    }
    std::vector<std::pair<int, bool>> keys;
    for (const TableSortKey& k : input.sort) {
        const int c = doc.column_index(k.column);
        if (c >= 0 && doc.columns[std::size_t(c)].spec.type != TableColumnType::List)
            keys.emplace_back(c, k.descending);
    }
    if (keys.empty()) return out;
    // The key of every row is read once; an enum sorts by the order its values are declared in.
    std::vector<std::vector<Json>> keyed(static_cast<std::size_t>(rows));
    for (int r : out) {
        if (cancel && (r & 255) == 0 && cancel->load()) return {};
        for (const auto& [c, desc] : keys) {
            Json v = value_at(doc, computed, r, c);
            const TableColumn& col = doc.columns[std::size_t(c)];
            if (col.spec.type == TableColumnType::Enum && v.is_string())
                v = int(std::find(col.spec.values.begin(), col.spec.values.end(), v.get<std::string>()) -
                        col.spec.values.begin());
            keyed[std::size_t(r)].push_back(std::move(v));
        }
    }
    std::stable_sort(out.begin(), out.end(), [&](int a, int b) {
        for (std::size_t i = 0; i < keys.size(); ++i) {
            const int c = compare_values(keyed[std::size_t(a)][i], keyed[std::size_t(b)][i]);
            if (c != 0) return keys[i].second ? c > 0 : c < 0;
        }
        return false;
    });
    return out;
}

std::string table_value_text(const Json& value) {
    if (value.is_null()) return {};
    if (value.is_string()) return value.get<std::string>();
    if (value.is_boolean()) return value.get<bool>() ? "true" : "false";
    if (value.is_number()) return number_text(value.get<double>());
    if (value.is_array()) {
        std::string out;
        for (const Json& e : value) {
            if (!out.empty()) out += ", ";
            out += table_value_text(e);
        }
        return out;
    }
    return value.dump();
}

Json table_zero_value(const TableValueSpec& spec) {
    switch (spec.type) {
        case TableColumnType::Int:
        case TableColumnType::Number: {
            double v = 0;
            if (spec.min && v < *spec.min) v = *spec.min;
            if (spec.max && v > *spec.max) v = *spec.max;
            if (spec.type == TableColumnType::Int) return Json(static_cast<std::int64_t>(std::llround(v)));
            return Json(v);
        }
        case TableColumnType::Bool: return Json(false);
        case TableColumnType::Enum: return spec.values.empty() ? Json("") : Json(spec.values.front());
        case TableColumnType::Color: return Json("#ffffff");
        case TableColumnType::List: return Json::array();
        default: return Json("");
    }
}

bool table_color_to_rgba(std::string_view hex, float out[4]) {
    if (hex.size() != 7 && hex.size() != 9) return false;
    if (hex[0] != '#') return false;
    int v[4] = {0, 0, 0, 255};
    for (std::size_t i = 0; i < (hex.size() - 1) / 2; ++i) {
        int n = 0;
        for (std::size_t k = 0; k < 2; ++k) {
            const char c = hex[1 + i * 2 + k];
            int d;
            if (c >= '0' && c <= '9')
                d = c - '0';
            else if (c >= 'a' && c <= 'f')
                d = 10 + c - 'a';
            else if (c >= 'A' && c <= 'F')
                d = 10 + c - 'A';
            else
                return false;
            n = n * 16 + d;
        }
        v[i] = n;
    }
    for (int i = 0; i < 4; ++i) out[i] = float(v[i]) / 255.0f;
    return true;
}

std::string table_rgba_to_color(const float rgba[4], bool alpha) {
    auto byte = [](float f) { return int(std::lround(std::clamp(f, 0.0f, 1.0f) * 255.0f)); };
    if (alpha)
        return std::format("#{:02x}{:02x}{:02x}{:02x}", byte(rgba[0]), byte(rgba[1]), byte(rgba[2]), byte(rgba[3]));
    return std::format("#{:02x}{:02x}{:02x}", byte(rgba[0]), byte(rgba[1]), byte(rgba[2]));
}

Json table_column_spec_diff(const Json& before, const Json& after) {
    Json out = Json::object();
    if (!after.is_object()) return out;
    for (auto it = after.begin(); it != after.end(); ++it) {
        if (it.key() == "name") continue;
        if (!before.is_object() || !before.contains(it.key()) || before[it.key()] != it.value())
            out[it.key()] = it.value();
    }
    if (before.is_object())
        for (auto it = before.begin(); it != before.end(); ++it)
            if (it.key() != "name" && !after.contains(it.key())) out[it.key()] = Json();
    return out;
}

Json table_column_edit_spec(const Json& before, const Json& after) {
    if (!after.is_object()) return Json::object();
    const bool typeChanges =
        before.is_object() && after.contains("type") && before.contains("type") && before["type"] != after["type"];
    if (!typeChanges) return table_column_spec_diff(before, after);
    Json out = after;
    out.erase("name");
    return out;
}

// ------------------------------------------------------------------------------------------------------------- loading --

Result<void> TableModel::load_text(std::string_view text, std::string_view file) {
    // What survives a reload: the selection by row id; the sort and the filter by column name.
    std::vector<std::string> keepRows;
    if (doc_)
        for (int r : selectedRows_)
            if (r >= 0 && r < rows()) keepRows.push_back(doc_->rows[std::size_t(r)].id);
    std::string primaryId;
    if (doc_ && primaryRow_ >= 0 && primaryRow_ < rows()) primaryId = doc_->rows[std::size_t(primaryRow_)].id;

    doc_.reset();
    json_ = Json();
    loadIssues_.clear();
    clear_computed();
    clear_checks();
    selectedRows_.clear();
    primaryRow_ = anchorRow_ = -1;
    anchorCell_ = cursor_ = {};
    pickFirst_ = pickLast_ = -1;
    overlay_.clear();
    view_.clear();
    pos_.clear();
    ++viewRevision_;
    viewDirty_ = true;
    haveText_ = true;
    textHash_ = std::hash<std::string_view>{}(text);
    textSize_ = text.size();

    Json parsed = Json::parse(text.begin(), text.end(), nullptr, false);
    if (parsed.is_discarded()) {
        std::string why = "the file is not valid JSON";
        try {
            const Json again = Json::parse(text.begin(), text.end());  // throws with the position; GCC ignores (void)
            (void)again;
        } catch (const std::exception& e) {
            why = e.what();
        }
        TableIssue issue;
        issue.file = std::string(file);
        issue.pointer = "";
        issue.code = "bad-json";
        issue.message = "Not valid JSON: " + why;
        issue.hint = "Fix the syntax at that position, or undo the last change.";
        loadIssues_.push_back(issue);
        return err(issue.message, issue.hint);
    }
    json_ = std::move(parsed);
    std::vector<TableIssue> issues;
    auto doc = parse_table(json_, file, &issues);
    loadIssues_ = issues;
    if (!doc) {
        if (loadIssues_.empty()) {
            TableIssue issue;
            issue.file = std::string(file);
            issue.code = "invalid";
            issue.message = doc.error().message;
            issue.hint = doc.error().hint;
            loadIssues_.push_back(issue);
        }
        return doc.error();
    }
    doc_ = *doc;

    // The sort keeps the columns that are still there.
    std::vector<TableSortKey> keys;
    for (const TableSortKey& k : sort_)
        if (doc_->column_index(k.column) >= 0) keys.push_back(k);
    sort_ = std::move(keys);
    for (auto it = filter_.columns.begin(); it != filter_.columns.end();)
        it = doc_->column_index(it->first) >= 0 ? std::next(it) : filter_.columns.erase(it);

    for (const std::string& id : keepRows) {
        const int r = doc_->row_index(id);
        if (r >= 0) selectedRows_.insert(r);
    }
    if (!primaryId.empty()) primaryRow_ = doc_->row_index(primaryId);
    anchorRow_ = primaryRow_;
    return {};
}

bool TableModel::same_text(std::string_view text) const {
    return haveText_ && text.size() == textSize_ && std::hash<std::string_view>{}(text) == textHash_;
}

Json TableModel::column_json(int column) const {
    if (!doc_ || column < 0 || column >= columns() || !json_.is_object()) return Json();
    const auto cols = json_.find("columns");
    if (cols == json_.end() || !cols->is_array() || std::size_t(column) >= cols->size()) return Json();
    return (*cols)[std::size_t(column)];
}

bool TableModel::is_computed(int column) const {
    return doc_ && column >= 0 && column < columns() &&
           doc_->columns[std::size_t(column)].spec.type == TableColumnType::Computed;
}

bool TableModel::is_list(int column) const {
    return doc_ && column >= 0 && column < columns() &&
           doc_->columns[std::size_t(column)].spec.type == TableColumnType::List;
}

// ------------------------------------------------------------------------------------------------------------- values --

bool TableModel::set_computed(const Json& queryRows) {
    if (!doc_ || !queryRows.is_array() || queryRows.size() != doc_->rows.size()) return false;
    const std::string& idName = doc_->columns.empty() ? std::string() : doc_->columns[0].name;
    std::vector<std::vector<Json>> values(doc_->columns.size());
    for (std::size_t c = 0; c < doc_->columns.size(); ++c)
        if (doc_->columns[c].spec.type == TableColumnType::Computed) values[c].resize(doc_->rows.size());
    for (std::size_t r = 0; r < doc_->rows.size(); ++r) {
        const Json& obj = queryRows[r];
        if (!obj.is_object()) return false;
        const auto id = obj.find(idName);
        if (id == obj.end() || !id->is_string() || id->get<std::string>() != doc_->rows[r].id) return false;
        for (std::size_t c = 0; c < doc_->columns.size(); ++c) {
            if (values[c].empty()) continue;
            const auto v = obj.find(doc_->columns[c].name);
            if (v != obj.end()) values[c][r] = *v;
        }
    }
    adopt_computed(std::move(values));
    computedMarks_.clear();
    return true;
}

void TableModel::adopt_computed(TableComputed values) {
    computed_ = std::make_shared<TableComputed>(std::move(values));
    computedSet_ = true;
    viewDirty_ = true;
}

void TableModel::clear_computed() {
    computed_.reset();
    computedSet_ = false;
    computedMarks_.clear();
    viewDirty_ = true;
}

bool TableModel::set_computed_cell(int row, int column, const Json& value) {
    if (!doc_ || row < 0 || row >= rows() || !is_computed(column)) return false;
    if (!computed_)
        computed_ = std::make_shared<TableComputed>();
    else if (computed_.use_count() > 1)
        computed_ = std::make_shared<TableComputed>(*computed_);
    if (computed_->size() != doc_->columns.size()) computed_->assign(doc_->columns.size(), {});
    auto& col = (*computed_)[std::size_t(column)];
    if (col.size() != doc_->rows.size()) col.resize(doc_->rows.size());
    col[std::size_t(row)] = value;
    computedSet_ = true;
    if (!sort_.empty()) viewDirty_ = true;
    return true;
}

Json TableModel::cell_value(int row, int column) const {
    if (!doc_ || row < 0 || row >= rows() || column < 0 || column >= columns()) return Json();
    if (!overlay_.empty())
        if (const auto at = overlay_.find({row, column}); at != overlay_.end())
            return at->second.is_null() ? doc_->columns[std::size_t(column)].defaultValue : at->second;
    return value_at(*doc_, computed_.get(), row, column);
}

void TableModel::overlay_cell(int row, int column, Json value) {
    if (!doc_ || row < 0 || row >= rows() || column < 0 || column >= columns()) return;
    overlay_[{row, column}] = std::move(value);
}

std::string TableModel::cell_text(int row, int column) const { return table_value_text(cell_value(row, column)); }

// ----------------------------------------------------------------------------------------------------------- problems --

void TableModel::set_problem_row(const std::string& id) {
    if (!problemRows_)
        problemRows_ = std::make_shared<std::set<std::string>>();
    else if (problemRows_.use_count() > 1)
        problemRows_ = std::make_shared<std::set<std::string>>(*problemRows_);
    problemRows_->insert(id);
}

void TableModel::clear_checks() {
    cellMarks_.clear();
    problemRows_.reset();
    tableMarks_.clear();
    errors_ = warnings_ = 0;
    for (const auto& [key, marks] : computedMarks_) {
        set_problem_row(key.first);
        for (const TableMark& m : marks) (m.error ? errors_ : warnings_)++;
    }
    viewDirty_ = true;
}

void TableModel::set_checks(const Json& checkResult) {
    clear_checks();
    if (!doc_ || !checkResult.is_object()) return;
    for (int pass = 0; pass < 2; ++pass) {
        const auto list = checkResult.find(pass == 0 ? "errors" : "warnings");
        if (list == checkResult.end() || !list->is_array()) continue;
        for (const Json& e : *list) {
            if (!e.is_object()) continue;
            const std::string file = e.value("file", std::string());
            if (!doc_->file.empty() && !file.empty() && file != doc_->file) continue;
            TableMark m;
            m.error = pass == 0;
            m.code = e.value("code", std::string());
            m.message = e.value("message", std::string());
            m.hint = e.value("hint", std::string());
            (m.error ? errors_ : warnings_)++;
            const std::string row = e.value("row", std::string());
            const std::string column = e.value("column", std::string());
            if (row.empty()) {
                tableMarks_.push_back(m);
                continue;
            }
            set_problem_row(row);
            cellMarks_[{row, column}].push_back(std::move(m));
        }
    }
    for (auto& [key, v] : cellMarks_) errors_first(v);
}

void TableModel::add_cell_error(int row, int column, std::string message, std::string hint) {
    if (!doc_ || row < 0 || row >= rows() || column < 0 || column >= columns()) return;
    const std::string& id = doc_->rows[std::size_t(row)].id;
    TableMark m;
    m.error = true;
    m.code = "computed";
    m.message = std::move(message);
    m.hint = std::move(hint);
    computedMarks_[{id, doc_->columns[std::size_t(column)].name}].push_back(std::move(m));
    set_problem_row(id);
    ++errors_;
    viewDirty_ = true;
}

std::vector<TableMark> TableModel::marks(int row, int column) const {
    std::vector<TableMark> out;
    if (!doc_ || row < 0 || row >= rows() || column < -1 || column >= columns()) return out;
    if (cellMarks_.empty() && computedMarks_.empty()) return out;
    const std::pair<std::string, std::string> key{doc_->rows[std::size_t(row)].id,
                                                  column < 0 ? std::string() : doc_->columns[std::size_t(column)].name};
    if (auto it = cellMarks_.find(key); it != cellMarks_.end())
        out.insert(out.end(), it->second.begin(), it->second.end());
    if (auto it = computedMarks_.find(key); it != computedMarks_.end())
        out.insert(out.end(), it->second.begin(), it->second.end());
    errors_first(out);
    return out;
}

const TableMark* TableModel::first_mark(int row, int column) const {
    if (!doc_ || row < 0 || row >= rows() || column < -1 || column >= columns()) return nullptr;
    if (cellMarks_.empty() && computedMarks_.empty()) return nullptr;
    const std::pair<std::string, std::string> key{doc_->rows[std::size_t(row)].id,
                                                  column < 0 ? std::string() : doc_->columns[std::size_t(column)].name};
    const auto a = cellMarks_.find(key);
    if (a != cellMarks_.end() && !a->second.empty()) return &a->second.front();
    const auto b = computedMarks_.find(key);
    if (b != computedMarks_.end() && !b->second.empty()) return &b->second.front();
    return nullptr;
}

bool TableModel::row_has_problem(int row) const {
    if (!doc_ || row < 0 || row >= rows()) return false;
    return problemRows_ && problemRows_->count(doc_->rows[std::size_t(row)].id) != 0;
}

std::vector<TableModel::Problem> TableModel::problems() const {
    std::vector<Problem> out;
    for (const TableMark& m : tableMarks_) out.push_back({-1, -1, m});
    if (!doc_) return out;
    std::vector<Problem> cells;
    auto add = [&](const std::map<std::pair<std::string, std::string>, std::vector<TableMark>>& from) {
        for (const auto& [key, marks] : from) {
            const int r = doc_->row_index(key.first);
            if (r < 0) continue;
            const int c = key.second.empty() ? -1 : doc_->column_index(key.second);
            for (const TableMark& m : marks) cells.push_back({r, c, m});
        }
    };
    add(cellMarks_);
    add(computedMarks_);
    std::stable_sort(cells.begin(), cells.end(), [](const Problem& a, const Problem& b) {
        if (a.row != b.row) return a.row < b.row;
        if (a.column != b.column) return a.column < b.column;
        return a.mark.error && !b.mark.error;
    });
    out.insert(out.end(), cells.begin(), cells.end());
    return out;
}

// ---------------------------------------------------------------------------------------------------- sort and filter --

void TableModel::set_sort(std::vector<TableSortKey> keys) {
    sort_ = std::move(keys);
    viewDirty_ = true;
}

void TableModel::toggle_sort(const std::string& column, bool additive) {
    auto at = std::find_if(sort_.begin(), sort_.end(), [&](const TableSortKey& k) { return k.column == column; });
    // none -> ascending -> descending -> none
    enum { None, Asc, Desc } next = Asc;
    if (at != sort_.end()) next = at->descending ? None : Desc;
    if (additive) {
        if (at == sort_.end())
            sort_.push_back({column, false});
        else if (next == None)
            sort_.erase(at);
        else
            at->descending = true;
    } else {
        sort_.clear();
        if (next != None) sort_.push_back({column, next == Desc});
    }
    viewDirty_ = true;
}

void TableModel::set_filter(TableFilter filter) {
    filter_ = std::move(filter);
    for (auto it = filter_.columns.begin(); it != filter_.columns.end();)
        it = it->second.empty() ? filter_.columns.erase(it) : std::next(it);
    viewDirty_ = true;
}

bool TableModel::matches_column(int row, int column, std::string_view wanted) const {
    if (wanted.empty()) return true;
    if (!doc_ || column < 0 || column >= columns()) return false;
    return passes(doc_->columns[std::size_t(column)], cell_text(row, column), wanted);
}

TableViewInput TableModel::view_input() const {
    return {doc_, computed_, filter_.problemsOnly ? problemRows_ : nullptr, sort_, filter_};
}

void TableModel::adopt_view(std::vector<int> rowsShown) const {
    view_ = std::move(rowsShown);
    pos_.assign(std::size_t(rows()), -1);
    for (std::size_t i = 0; i < view_.size(); ++i)
        if (view_[i] >= 0 && view_[i] < rows()) pos_[std::size_t(view_[i])] = int(i);
    viewDirty_ = false;
    ++viewRevision_;
}

void TableModel::rebuild_view() const { adopt_view(table_view(view_input())); }

const std::vector<int>& TableModel::view() const {
    if (viewDirty_ && !deferred_) rebuild_view();
    return view_;
}

int TableModel::view_position(int row) const {
    if (viewDirty_ && !deferred_) rebuild_view();
    return row >= 0 && std::size_t(row) < pos_.size() ? pos_[std::size_t(row)] : -1;
}

// ---------------------------------------------------------------------------------------------------------- selection --

void TableModel::set_picks(const std::vector<int>& picked, int primary, int first, int last) {
    selectedRows_.clear();
    for (int r : picked)
        if (r >= 0 && r < rows()) selectedRows_.insert(r);
    primaryRow_ = anchorRow_ = primary >= 0 && primary < rows() ? primary : -1;
    anchorCell_ = cursor_ = {};
    const bool cells = first >= 0 && last >= first && last < columns();
    pickFirst_ = cells ? first : -1;
    pickLast_ = cells ? last : -1;
    if (cells && primaryRow_ >= 0) cursor_ = {primaryRow_, first};
}

void TableModel::select_row(int row, TablePick how) {
    if (!doc_ || row < 0 || row >= rows()) return;
    switch (how) {
        case TablePick::Replace:
            selectedRows_.clear();
            selectedRows_.insert(row);
            anchorRow_ = row;
            break;
        case TablePick::Toggle:
            if (!selectedRows_.erase(row)) selectedRows_.insert(row);
            anchorRow_ = row;
            break;
        case TablePick::Range: {
            const int a = view_position(anchorRow_ >= 0 ? anchorRow_ : row), b = view_position(row);
            if (a < 0 || b < 0) {
                selectedRows_.clear();
                selectedRows_.insert(row);
                anchorRow_ = row;
                break;
            }
            selectedRows_.clear();
            const auto& v = view();
            for (int i = std::min(a, b); i <= std::max(a, b); ++i) selectedRows_.insert(v[std::size_t(i)]);
            break;
        }
    }
    primaryRow_ = row;
}

void TableModel::select_all_visible() {
    selectedRows_.clear();
    for (int r : view()) selectedRows_.insert(r);
    if (!selectedRows_.empty()) primaryRow_ = *selectedRows_.begin();
}

void TableModel::clear_selection() {
    selectedRows_.clear();
    primaryRow_ = anchorRow_ = -1;
}

std::vector<int> TableModel::selected_rows() const {
    std::vector<int> out;
    for (int r : view())
        if (selectedRows_.count(r)) out.push_back(r);
    return out;
}

void TableModel::select_cell(int row, int column, bool extend) {
    if (!doc_ || row < 0 || row >= rows() || column < 0 || column >= columns()) return;
    pickFirst_ = pickLast_ = -1;
    if (!extend || anchorCell_.row < 0) anchorCell_ = {row, column};
    cursor_ = {row, column};
}

void TableModel::clear_cells() {
    anchorCell_ = cursor_ = {};
    pickFirst_ = pickLast_ = -1;
}

bool TableModel::cell_selected(int row, int column) const {
    if (pickFirst_ >= 0) return selectedRows_.count(row) && column >= pickFirst_ && column <= pickLast_;
    if (anchorCell_.row < 0 || cursor_.row < 0) return false;
    const int ra = view_position(anchorCell_.row), rb = view_position(cursor_.row), rr = view_position(row);
    if (ra < 0 || rb < 0 || rr < 0) return false;
    return rr >= std::min(ra, rb) && rr <= std::max(ra, rb) && column >= std::min(anchorCell_.column, cursor_.column) &&
           column <= std::max(anchorCell_.column, cursor_.column);
}

std::vector<TableCellRef> TableModel::selected_cells() const {
    std::vector<TableCellRef> out;
    if (pickFirst_ >= 0) {
        for (int r : selected_rows())
            for (int c = pickFirst_; c <= pickLast_; ++c) out.push_back({r, c});
        return out;
    }
    if (anchorCell_.row < 0 || cursor_.row < 0) return out;
    const int ra = view_position(anchorCell_.row), rb = view_position(cursor_.row);
    if (ra < 0 || rb < 0) return out;
    const auto& v = view();
    for (int i = std::min(ra, rb); i <= std::max(ra, rb); ++i)
        for (int c = std::min(anchorCell_.column, cursor_.column); c <= std::max(anchorCell_.column, cursor_.column);
             ++c)
            out.push_back({v[std::size_t(i)], c});
    return out;
}

std::vector<int> TableModel::target_rows() const {
    std::vector<int> rowsOut = selected_rows();
    if (!rowsOut.empty()) return rowsOut;
    for (const TableCellRef& c : selected_cells())
        if (rowsOut.empty() || rowsOut.back() != c.row) rowsOut.push_back(c.row);
    return rowsOut;
}

// ------------------------------------------------------------------------------------------------------------- edits --

Json TableModel::set_args(int row, int column, const Json& value) const {
    return Json::object({{"table", table_arg(*doc_)},
                         {"row", doc_->rows[std::size_t(row)].id},
                         {"column", doc_->columns[std::size_t(column)].name},
                         {"value", value}});
}

Result<Json> TableModel::bulk_set_args(const std::string& column, const Json& value) const {
    if (!doc_) return err("No table is open.", "Open a *.table.json first.");
    const int c = doc_->column_index(column);
    if (c < 0) return err("The table has no column '" + column + "'.", "Pick one of the table's columns.");
    const TableColumn& col = doc_->columns[std::size_t(c)];
    if (col.spec.type == TableColumnType::Computed)
        return err("Column '" + column + "' is computed: it holds no value to write.",
                   "Change its expression with Edit column in the header's menu.");
    if (col.spec.type == TableColumnType::Id)
        return err("The id column is unique: one value cannot go to several rows.",
                   "Rename one row at a time (Rename).");
    const std::vector<int> targets = target_rows();
    if (targets.empty())
        return err("No row is selected.",
                   "Click the id cell of a row (Ctrl to add rows, Shift for a range), then apply.");
    if (col.unique && targets.size() > 1 && !value.is_null())
        return err("Column '" + column + "' is unique: " + std::to_string(targets.size()) +
                       " rows cannot hold the same value.",
                   "Select one row, or clear the cells (null).");
    if (targets.size() > std::size_t(kMaxBulkCells))
        return err("More than " + std::to_string(kMaxBulkCells) + " rows are selected.",
                   "Filter or select fewer rows.");
    Json cells = Json::array();
    for (int r : targets)
        cells.push_back(Json::object({{"row", doc_->rows[std::size_t(r)].id}, {"column", col.name}, {"value", value}}));
    return Json::object({{"table", table_arg(*doc_)}, {"cells", cells}});
}

Result<Json> TableModel::cells_set_args(const Json& value) const {
    if (!doc_) return err("No table is open.", "Open a *.table.json first.");
    Json cells = Json::array();
    for (const TableCellRef& c : selected_cells()) {
        const TableColumn& col = doc_->columns[std::size_t(c.column)];
        if (col.spec.type == TableColumnType::Computed || col.spec.type == TableColumnType::Id) continue;
        cells.push_back(
            Json::object({{"row", doc_->rows[std::size_t(c.row)].id}, {"column", col.name}, {"value", value}}));
    }
    if (cells.empty())
        return err("No editable cell is selected.", "Select cells of stored columns (not the id or computed ones).");
    if (cells.size() > std::size_t(kMaxBulkCells))
        return err("More than " + std::to_string(kMaxBulkCells) + " cells are selected.", "Select fewer cells.");
    return Json::object({{"table", table_arg(*doc_)}, {"cells", cells}});
}

Json TableModel::new_row_args(const Json& row, const std::string& after) const {
    Json a = Json::object({{"table", table_arg(*doc_)}, {"row", row}});
    if (!after.empty()) a["after"] = after;
    return a;
}

Json TableModel::remove_ids_args(const std::vector<std::string>& ids, bool force) const {
    Json list = Json::array();
    for (const std::string& id : ids) list.push_back(id);
    Json a = Json::object({{"table", table_arg(*doc_)}, {"rows", list}});
    if (force) a["force"] = true;
    return a;
}

Result<Json> TableModel::remove_args(bool force) const {
    if (!doc_) return err("No table is open.", "Open a *.table.json first.");
    std::vector<std::string> ids;
    for (int r : target_rows()) ids.push_back(doc_->rows[std::size_t(r)].id);
    if (ids.empty()) return err("No row is selected.", "Click the id cell of the rows to remove.");
    return remove_ids_args(ids, force);
}

Json TableModel::rename_args(const std::string& id, const std::string& to) const {
    return Json::object({{"table", table_arg(*doc_)}, {"row", id}, {"to", to}});
}

Json TableModel::required_template() const {
    Json out = Json::object();
    if (!doc_) return out;
    for (const TableColumn& col : doc_->columns) {
        if (!col.required || !col.defaultValue.is_null()) continue;
        switch (col.spec.type) {
            case TableColumnType::Int:
            case TableColumnType::Number:
                out[col.name] =
                    col.spec.min ? *col.spec.min : (col.spec.max && *col.spec.max < 0 ? *col.spec.max : 0.0);
                if (col.spec.type == TableColumnType::Int) out[col.name] = std::int64_t(out[col.name].get<double>());
                break;
            case TableColumnType::Text: out[col.name] = ""; break;
            case TableColumnType::Bool: out[col.name] = false; break;
            case TableColumnType::Enum:
                if (!col.spec.values.empty()) out[col.name] = col.spec.values.front();
                break;
            case TableColumnType::Color: out[col.name] = "#ffffff"; break;
            case TableColumnType::List: out[col.name] = Json::array(); break;
            default: break;  // id, asset, row and computed: the caller picks (an asset or a row has no plausible value)
        }
    }
    return out;
}

std::string TableModel::suggest_row_id(const std::string& base) const {
    std::string clean;
    for (char c : base)
        if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-')
            clean += c;
    if (clean.empty()) clean = "row";
    if (!doc_ || doc_->row_index(clean) < 0) return clean;
    for (int n = 2;; ++n) {
        std::string candidate = clean + std::to_string(n);
        if (doc_->row_index(candidate) < 0) return candidate;
    }
}

std::string TableModel::localization_key(int row, int column, int element) const {
    if (!doc_ || row < 0 || row >= rows() || column < 0 || column >= columns()) return {};
    return table_text_key(doc_->name, doc_->rows[std::size_t(row)].id, doc_->columns[std::size_t(column)].name,
                          element);
}

}  // namespace fa::editor
