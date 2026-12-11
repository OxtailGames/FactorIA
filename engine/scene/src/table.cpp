// Data tables (fa/scene/table.h, docs/DATA_TABLES.md): parsing and checking of `*.table.json`, the cell reads (computed columns
// through fa/scene/expr.h), the canonical printer, CSV and the load cache. Everything but load_table is pure.
#include "fa/scene/table.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <format>
#include <functional>
#include <map>
#include <mutex>
#include <set>
#include <unordered_map>

#include "fa/core/csv.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/vfx.h"

namespace fa {

namespace {

struct TypeRow {
    TableColumnType type;
    const char* name;
};
constexpr TypeRow kTypes[] = {
    {TableColumnType::Id, "id"},         {TableColumnType::Text, "text"},        {TableColumnType::Int, "int"},
    {TableColumnType::Number, "number"}, {TableColumnType::Bool, "bool"},        {TableColumnType::Enum, "enum"},
    {TableColumnType::Color, "color"},   {TableColumnType::Asset, "asset"},      {TableColumnType::Row, "row"},
    {TableColumnType::List, "list"},     {TableColumnType::Computed, "computed"}};

constexpr std::size_t kMaxIssues = 1000;  // a file of nothing but mistakes does not build a million messages
constexpr int kMaxEvalRows = 2000;        // rows one cell read may visit through `a.b` names (a work count, not a time)
constexpr double kMaxSafeInt = 9007199254740992.0;  // 2^53: an `int` is exact as a double (expressions read it as one)
constexpr int kMaxEvalDepth = 16;                   // how deep computed columns of other tables may call each other

const std::vector<std::string>& asset_types() {
    static const std::vector<std::string> v = {"texture", "audio",  "mesh",     "scene", "prefab", "material",
                                               "font",    "script", "dialogue", "table", "any"};
    return v;
}

std::vector<std::string> type_names(bool scalarOnly) {
    std::vector<std::string> out;
    for (const TypeRow& t : kTypes) {
        if (scalarOnly &&
            (t.type == TableColumnType::Id || t.type == TableColumnType::List || t.type == TableColumnType::Computed))
            continue;
        out.push_back(t.name);
    }
    return out;
}

bool is_name_char(char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_'; }
bool is_column_name(std::string_view s) {
    if (s.empty() || std::isdigit(static_cast<unsigned char>(s[0]))) return false;
    return std::all_of(s.begin(), s.end(), is_name_char);
}
bool is_table_name(std::string_view s) { return !s.empty() && std::all_of(s.begin(), s.end(), is_name_char); }
bool is_row_id(std::string_view s) {
    return !s.empty() && std::all_of(s.begin(), s.end(), [](char c) {
        return std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '-';
    });
}
bool is_hex_color(std::string_view s) {
    if (s.size() != 7 && s.size() != 9) return false;
    if (s[0] != '#') return false;
    return std::all_of(s.begin() + 1, s.end(),
                       [](char c) { return std::isxdigit(static_cast<unsigned char>(c)) != 0; });
}
std::string lower_ascii(std::string s) {
    for (char& c : s)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return s;
}
std::string pointer_escape(std::string_view key) {
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}
std::vector<std::string> split_dots(std::string_view s) {
    std::vector<std::string> out;
    std::size_t start = 0;
    for (;;) {
        const std::size_t dot = s.find('.', start);
        if (dot == std::string_view::npos) {
            out.emplace_back(s.substr(start));
            return out;
        }
        out.emplace_back(s.substr(start, dot - start));
        start = dot + 1;
    }
}
std::string file_stem(std::string_view file) {
    const std::size_t slash = file.find_last_of("/\\");
    std::string name(slash == std::string_view::npos ? file : file.substr(slash + 1));
    const std::string suffix = kTableSuffix;
    if (name.size() > suffix.size() && name.compare(name.size() - suffix.size(), suffix.size(), suffix) == 0)
        return name.substr(0, name.size() - suffix.size());
    const std::size_t dot = name.rfind('.');
    return dot == std::string::npos || dot == 0 ? name : name.substr(0, dot);
}
std::string num_text(double v) { return expr_format_number(v); }

// The shortest text that reads back as the same double (locale-free: the engine never calls setlocale).
std::string double_text(double v) {
    if (v == std::floor(v) && std::fabs(v) < 1e15) return std::format("{}", static_cast<long long>(v));
    char buf[40];
    for (int precision = 15; precision <= 17; ++precision) {
        std::snprintf(buf, sizeof buf, "%.*g", precision, v);
        if (std::strtod(buf, nullptr) == v) break;
    }
    return buf;
}

std::string_view kind_word(TableColumnType t) {
    switch (t) {
        case TableColumnType::Number: return "number";
        case TableColumnType::Bool: return "bool";
        default: return "text";
    }
}

// ----------------------------------------------------------------------------------------------------- cell conversion --
// A project path: forward slashes, relative, no `.` or `..` parts, no drive letter.
bool is_project_path(const std::string& p) {
    if (p.empty() || p[0] == '/' || p.find('\\') != std::string::npos || p.find(':') != std::string::npos) return false;
    std::size_t start = 0;
    for (;;) {
        const std::size_t slash = p.find('/', start);
        const std::string seg = p.substr(start, slash == std::string::npos ? slash : slash - start);
        if (seg.empty() || seg == "." || seg == "..") return false;
        if (slash == std::string::npos) return true;
        start = slash + 1;
    }
}

// True for a JSON integer whose size is beyond 2^53 (checked on the integer: as a double 2^53 + 1 would round to 2^53).
bool int_beyond_safe(const Json& v) {
    if (v.is_number_unsigned()) return v.get<unsigned long long>() > 9007199254740992ULL;
    if (v.is_number_integer())
        return v.get<long long>() < -9007199254740992LL || v.get<long long>() > 9007199254740992LL;
    return false;
}

struct Bad {
    std::string code = "bad-value";
    std::string message;
    std::string hint;
    std::string sub;  // pointer inside the cell ("/2" for the third element of a list)
};

bool convert_scalar(const TableValueSpec& s, const Json& v, Json& out, Bad& bad) {
    auto fail = [&](std::string message, std::string hint, const char* code = "bad-value") {
        bad.code = code;
        bad.message = std::move(message);
        bad.hint = std::move(hint);
        return false;
    };
    switch (s.type) {
        case TableColumnType::Id:
            if (!v.is_string())
                return fail("expected the row's id (text), got " + describe_json_value(v),
                            "Write the id as text: \"sword\".");
            if (!is_row_id(v.get_ref<const std::string&>()) ||
                v.get_ref<const std::string&>().size() > std::size_t(kTableMaxTextBytes))
                return fail("the id " + describe_json_value(v) + " is not an id",
                            "An id is letters, digits, `_` and `-` (no `.`, it separates the parts of a localization "
                            "key), up to 4000 bytes, and not empty.");
            out = v;
            return true;
        case TableColumnType::Text:
            if (!v.is_string())
                return fail("expected text, got " + describe_json_value(v), "Write the value in double quotes.");
            if (v.get_ref<const std::string&>().size() > std::size_t(kTableMaxTextBytes))
                return fail(std::format("the text has {} bytes, at most {} are allowed",
                                        v.get_ref<const std::string&>().size(), kTableMaxTextBytes),
                            "Split the text or move it to a file.", "too-long");
            if (!is_valid_utf8(v.get_ref<const std::string&>()))
                return fail("the text is not valid UTF-8", "Save the file as UTF-8.");
            out = v;
            return true;
        case TableColumnType::Int:
        case TableColumnType::Number: {
            const bool isInt = s.type == TableColumnType::Int;
            if (isInt ? !v.is_number_integer() : !v.is_number())
                return fail(std::string("expected ") + (isInt ? "a whole number" : "a number") + ", got " +
                                describe_json_value(v),
                            isInt ? "Write a JSON number with no fraction: 10, not \"10\" or 10.5."
                                  : "Write a JSON number: 2.5, not \"2.5\".");
            const double d = v.get<double>();
            if (!std::isfinite(d)) return fail("the number is not finite", "Use a finite number.");
            if (isInt && int_beyond_safe(v))
                return fail(
                    describe_json_value(v) + " is beyond what an int holds exactly",
                    "An int column holds whole numbers from -9007199254740992 to 9007199254740992 (2^53, "
                    "what expressions and scripts read exactly); use a number column or a text for larger ones.",
                    "out-of-range");
            if (s.min && d < *s.min)
                return fail(num_text(d) + " is below the minimum " + num_text(*s.min),
                            "Use a value from " + (s.min ? num_text(*s.min) : "") +
                                (s.max ? " to " + num_text(*s.max) : " up") + ", or change `min` of the column.",
                            "out-of-range");
            if (s.max && d > *s.max)
                return fail(num_text(d) + " is above the maximum " + num_text(*s.max),
                            std::string("Use a value ") + (s.min ? "from " + num_text(*s.min) + " " : "") + "up to " +
                                num_text(*s.max) + ", or change `max` of the column.",
                            "out-of-range");
            out = v;
            return true;
        }
        case TableColumnType::Bool:
            if (!v.is_boolean())
                return fail("expected true or false, got " + describe_json_value(v),
                            "Write true or false, with no quotes.");
            out = v;
            return true;
        case TableColumnType::Enum: {
            if (!v.is_string())
                return fail(
                    "expected one of the enum's values, got " + describe_json_value(v), "Valid: " + [&] {
                        std::string j;
                        for (const std::string& e : s.values) j += (j.empty() ? "" : ", ") + e;
                        return j;
                    }() + ".");
            const std::string& t = v.get_ref<const std::string&>();
            if (std::find(s.values.begin(), s.values.end(), t) == s.values.end())
                return fail("'" + t + "' is not one of the enum's values", did_you_mean(t, s.values), "unknown-enum");
            out = v;
            return true;
        }
        case TableColumnType::Color: {
            if (!v.is_string() || !is_hex_color(v.get_ref<const std::string&>()))
                return fail("expected a color \"#rrggbb\" or \"#rrggbbaa\", got " + describe_json_value(v),
                            "Write six or eight hex digits after a #, like \"#ff3344\".");
            out = lower_ascii(v.get<std::string>());
            return true;
        }
        case TableColumnType::Asset: {
            if (!v.is_string())
                return fail("expected a project path (text), got " + describe_json_value(v),
                            "Write \"assets/icons/sword.png\" or \"\" for none.");
            const std::string& p = v.get_ref<const std::string&>();
            if (p.size() > std::size_t(kTableMaxTextBytes))
                return fail("the path is too long", "Use a shorter path.", "too-long");
            if (!p.empty()) {
                const bool bad2 = !is_project_path(p);
                if (bad2)
                    return fail("'" + p + "' is not a project path",
                                "Use a path relative to the project with forward slashes: assets/icons/sword.png.");
            }
            out = v;
            return true;
        }
        case TableColumnType::Row:
            if (!v.is_string() ||
                (!v.get_ref<const std::string&>().empty() && !is_row_id(v.get_ref<const std::string&>())))
                return fail("expected the id of a row of table '" + s.table + "', got " + describe_json_value(v),
                            "Write the row's id as text, or \"\" for no row.");
            out = v;
            return true;
        default: break;
    }
    return fail("this column kind holds no value", "");
}

bool convert_cell(const TableColumn& c, const Json& v, Json& out, Bad& bad) {
    if (c.spec.type != TableColumnType::List) return convert_scalar(c.spec, v, out, bad);
    if (!v.is_array()) {
        bad.code = "bad-value";
        bad.message = "expected a list (a JSON array), got " + describe_json_value(v);
        bad.hint = "Write [...] , with [] for an empty list.";
        return false;
    }
    if (v.size() > std::size_t(kTableMaxListLength)) {
        bad.code = "too-long";
        bad.message = std::format("a list has at most {} entries, this one has {}", kTableMaxListLength, v.size());
        bad.hint = "Split it over several rows or tables.";
        return false;
    }
    out = Json::array();
    for (std::size_t i = 0; i < v.size(); ++i) {
        Json e;
        if (!convert_scalar(c.item, v[i], e, bad)) {
            bad.sub = "/" + std::to_string(i);
            bad.message = "entry " + std::to_string(i + 1) + ": " + bad.message;
            return false;
        }
        out.push_back(std::move(e));
    }
    return true;
}

// The value of a missing cell: the explicit default, else the kind's zero.
Json column_default(const TableColumn& c) {
    if (!c.defaultValue.is_null()) return c.defaultValue;
    switch (c.spec.type) {
        case TableColumnType::Int:
        case TableColumnType::Number: return 0;
        case TableColumnType::Bool: return false;
        case TableColumnType::Enum: return c.spec.values.empty() ? Json("") : Json(c.spec.values[0]);
        case TableColumnType::Color: return "#ffffff";
        case TableColumnType::List: return Json::array();
        default: return "";
    }
}

// --------------------------------------------------------------------------------------------------------- the parser --
struct Parser {
    std::string file;
    std::vector<TableIssue> issues;
    bool capped = false;

    void err(const char* code, std::string pointer, std::string message, std::string hint = {}, std::string row = {},
             std::string column = {}) {
        if (issues.size() >= kMaxIssues) {
            if (!capped) {
                capped = true;
                issues.push_back({file, "", "", "", "too-many", "more than 1000 problems: the rest is not listed",
                                  "Fix these first and check again."});
            }
            return;
        }
        issues.push_back(
            {file, std::move(pointer), std::move(row), std::move(column), code, std::move(message), std::move(hint)});
    }
};

const std::vector<std::string>& common_keys() {
    static const std::vector<std::string> v = {"name", "type", "doc"};
    return v;
}

// The keys of a column of this kind (`isElement`: of the `of` object of a list).
std::vector<std::string> allowed_keys(TableColumnType t, bool isElement) {
    std::vector<std::string> keys;
    if (isElement)
        keys = {"type"};
    else
        keys = common_keys();
    switch (t) {
        case TableColumnType::Id: break;
        case TableColumnType::Computed: keys.insert(keys.end(), {"expr", "result"}); break;
        default:
            if (!isElement) keys.insert(keys.end(), {"required", "default", "unique"});
            break;
    }
    switch (t) {
        case TableColumnType::Text:
            if (!isElement) keys.push_back("localized");
            break;
        case TableColumnType::Int:
        case TableColumnType::Number: keys.insert(keys.end(), {"min", "max"}); break;
        case TableColumnType::Enum: keys.push_back("values"); break;
        case TableColumnType::Asset: keys.push_back("assetType"); break;
        case TableColumnType::Row: keys.push_back("table"); break;
        case TableColumnType::List:
            keys.push_back("of");
            if (!isElement) keys.push_back("localized");  // only a list of text can use it: checked with the settings
            break;
        default: break;
    }
    return keys;
}

// A key that exists for some kinds, to say which when it is on the wrong one.
const char* key_owner(const std::string& key) {
    if (key == "min" || key == "max") return "int and number";
    if (key == "values") return "enum";
    if (key == "assetType") return "asset";
    if (key == "table") return "row";
    if (key == "of") return "list";
    if (key == "expr" || key == "result") return "computed";
    if (key == "localized") return "text and list-of-text";
    return nullptr;
}

void check_unknown_keys(Parser& p, const Json& obj, const std::string& ptr, TableColumnType t, bool isElement,
                        const std::string& what) {
    const std::vector<std::string> allowed = allowed_keys(t, isElement);
    for (auto it = obj.begin(); it != obj.end(); ++it) {
        const std::string& key = it.key();
        if (std::find(allowed.begin(), allowed.end(), key) != allowed.end()) continue;
        const std::string at = ptr + "/" + pointer_escape(key);
        if (t == TableColumnType::Id && (key == "required" || key == "default" || key == "unique"))
            p.err("unknown-key", at, "the id column takes no `" + key + "`",
                  "The id is always required and unique, and has no default.");
        else if (isElement && (key == "name" || key == "doc" || key == "required" || key == "default" ||
                               key == "unique" || key == "localized"))
            p.err("unknown-key", at, "`" + key + "` is not a setting of a list's `of`",
                  "Put it on the list column itself.");
        else if (const char* owner = key_owner(key))
            p.err("unknown-key", at,
                  "`" + key + "` is not a setting of " + what + "; it belongs to " + owner + " columns",
                  did_you_mean(key, allowed));
        else
            p.err("unknown-key", at, "unknown key '" + key + "' in " + what, did_you_mean(key, allowed));
    }
}

bool read_bool(Parser& p, const Json& obj, const char* key, const std::string& ptr, bool& out) {
    auto it = obj.find(key);
    if (it == obj.end()) return true;
    if (!it->is_boolean()) {
        p.err("bad-value", ptr + "/" + key,
              std::string("`") + key + "` must be true or false, got " + describe_json_value(*it),
              std::string("Write \"") + key + "\": true or remove it.");
        return false;
    }
    out = it->get<bool>();
    return true;
}

// min, max, values, assetType and table of one kind. False when something was wrong (already reported).
bool read_settings(Parser& p, const Json& obj, const std::string& ptr, TableValueSpec& s) {
    bool ok = true;
    if (s.type == TableColumnType::Int || s.type == TableColumnType::Number) {
        for (const char* key : {"min", "max"}) {
            auto it = obj.find(key);
            if (it == obj.end()) continue;
            const bool whole = s.type == TableColumnType::Int;
            if (!(whole ? it->is_number_integer() : it->is_number()) || !std::isfinite(it->get<double>())) {
                p.err("bad-setting", ptr + "/" + key,
                      std::string("`") + key + "` must be " + (whole ? "a whole number" : "a number") + ", got " +
                          describe_json_value(*it),
                      std::string("Write \"") + key + "\": 0.");
                ok = false;
                continue;
            }
            if (whole && int_beyond_safe(*it)) {
                p.err("bad-setting", ptr + "/" + key,
                      std::string("`") + key + "` " + describe_json_value(*it) + " is beyond what an int holds exactly",
                      std::string(
                          "An int holds whole numbers from -9007199254740992 to 9007199254740992 (2^53); leave `") +
                          key + "` out for no limit.");
                ok = false;
                continue;
            }
            (std::string_view(key) == "min" ? s.min : s.max) = it->get<double>();
        }
        if (s.min && s.max && *s.min > *s.max) {
            p.err("bad-setting", ptr + "/min", "min " + num_text(*s.min) + " is above max " + num_text(*s.max),
                  "Swap them or lower `min`.");
            ok = false;
        }
    } else if (s.type == TableColumnType::Enum) {
        auto it = obj.find("values");
        if (it == obj.end() || !it->is_array()) {
            p.err("bad-setting", ptr + (it == obj.end() ? "" : "/values"),
                  it == obj.end() ? "an enum column needs `values`"
                                  : "`values` must be an array of texts, got " + describe_json_value(*it),
                  "Add \"values\": [\"common\", \"rare\"].");
            return false;
        }
        if (it->empty() || it->size() > std::size_t(kTableMaxEnumValues)) {
            p.err("bad-setting", ptr + "/values",
                  std::format("an enum has 1 to {} values, this one has {}", kTableMaxEnumValues, it->size()),
                  "List the values the cell may hold.");
            return false;
        }
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& e = (*it)[i];
            if (!e.is_string() || e.get_ref<const std::string&>().empty() ||
                !is_valid_utf8(e.get_ref<const std::string&>())) {
                p.err("bad-setting", ptr + "/values/" + std::to_string(i),
                      "an enum value must be a non-empty text, got " + describe_json_value(e),
                      "Write the value in double quotes.");
                ok = false;
            } else if (std::find(s.values.begin(), s.values.end(), e.get<std::string>()) != s.values.end()) {
                p.err("bad-setting", ptr + "/values/" + std::to_string(i),
                      "the enum value '" + e.get<std::string>() + "' is listed twice", "Remove one.");
                ok = false;
            } else {
                s.values.push_back(e.get<std::string>());
            }
        }
    } else if (s.type == TableColumnType::Asset) {
        auto it = obj.find("assetType");
        s.assetType = "any";
        if (it != obj.end()) {
            if (!it->is_string() ||
                std::find(asset_types().begin(), asset_types().end(), it->get<std::string>()) == asset_types().end()) {
                p.err("bad-setting", ptr + "/assetType",
                      "assetType " + describe_json_value(*it) + " is not an asset kind",
                      it->is_string() ? did_you_mean(it->get<std::string>(), asset_types())
                                      : "Use one of the asset kinds, or \"any\".");
                ok = false;
            } else {
                s.assetType = it->get<std::string>();
            }
        }
    } else if (s.type == TableColumnType::Row) {
        auto it = obj.find("table");
        if (it == obj.end() || !it->is_string() || !is_table_name(it->get<std::string>())) {
            p.err("bad-setting", ptr + (it == obj.end() ? "" : "/table"),
                  it == obj.end() ? "a row column needs `table`, the table its ids come from"
                                  : "`table` must be a table name, got " + describe_json_value(*it),
                  "Add \"table\": \"loot\" (letters, digits and `_`).");
            ok = false;
        } else {
            s.table = it->get<std::string>();
        }
    }
    return ok;
}

// Static kind of an expression, to compare with `result` without evaluating (Unknown when it cannot be told).
enum class K { Unknown, Number, Text, Bool };

K infer_kind(const Expr& e, int idx, const std::function<K(const std::string&)>& var) {
    const ExprNode& n = e.nodes[std::size_t(idx)];
    switch (n.kind) {
        case ExprNodeKind::Literal:
            return n.value.kind == ExprValue::Kind::Number ? K::Number
                   : n.value.kind == ExprValue::Kind::Text ? K::Text
                                                           : K::Bool;
        case ExprNodeKind::Variable: return var(n.name);
        case ExprNodeKind::Unary: return n.op == ExprOp::Neg ? K::Number : K::Bool;
        case ExprNodeKind::Binary:
            switch (n.op) {
                case ExprOp::Add: {
                    const K l = infer_kind(e, n.args[0], var);
                    return l != K::Unknown ? l : infer_kind(e, n.args[1], var);
                }
                case ExprOp::Sub:
                case ExprOp::Mul:
                case ExprOp::Div:
                case ExprOp::Mod: return K::Number;
                default: return K::Bool;
            }
        case ExprNodeKind::Call: {
            if (n.host) return K::Unknown;
            if (n.name == "str" || n.name == "lower" || n.name == "upper") return K::Text;
            if (n.name == "contains") return K::Bool;
            return K::Number;
        }
    }
    return K::Unknown;
}
const char* k_word(K k) { return k == K::Number ? "a number" : k == K::Text ? "text" : "a bool"; }
K result_k(TableColumnType t) {
    return t == TableColumnType::Number ? K::Number : t == TableColumnType::Text ? K::Text : K::Bool;
}
K column_k(const TableColumn& c) {
    switch (c.spec.type) {
        case TableColumnType::Int:
        case TableColumnType::Number: return K::Number;
        case TableColumnType::Bool: return K::Bool;
        case TableColumnType::Computed: return result_k(c.resultType);
        case TableColumnType::List: return K::Unknown;
        default: return K::Text;
    }
}

// Reads one column object into `col`. False when it has a problem (reported).
bool parse_column(Parser& p, const Json& j, std::size_t index, TableColumn& col) {
    const std::string ptr = "/columns/" + std::to_string(index);
    if (!j.is_object()) {
        p.err("bad-column", ptr, "a column must be an object, got " + describe_json_value(j),
              "Write {\"name\": \"price\", \"type\": \"int\"}.");
        return false;
    }
    bool ok = true;
    if (auto it = j.find("name"); it == j.end() || !it->is_string() || !is_column_name(it->get<std::string>())) {
        p.err("bad-column", ptr + (it == j.end() ? "" : "/name"),
              it == j.end() ? "a column needs a `name`"
                            : "the column name " + describe_json_value(*it) + " is not a name",
              "A name is letters, digits and `_`, starting with a letter or `_`.");
        ok = false;
    } else {
        col.name = it->get<std::string>();
    }
    const std::string label = col.name.empty() ? "column " + std::to_string(index) : "column '" + col.name + "'";
    auto tit = j.find("type");
    if (tit == j.end() || !tit->is_string()) {
        p.err("bad-column", ptr + (tit == j.end() ? "" : "/type"),
              tit == j.end() ? label + " needs a `type`" : "`type` must be text, got " + describe_json_value(*tit),
              did_you_mean("", type_names(false)), {}, col.name);
        return false;
    }
    auto type = table_column_type_from_name(tit->get<std::string>());
    if (!type) {
        p.err("unknown-type", ptr + "/type", "unknown column type '" + tit->get<std::string>() + "'",
              did_you_mean(tit->get<std::string>(), type_names(false)), {}, col.name);
        return false;
    }
    col.spec.type = *type;
    if (col.name == "and" || col.name == "or" || col.name == "not" || col.name == "true" || col.name == "false") {
        p.err("bad-column", ptr + "/name",
              "a column cannot be named '" + col.name +
                  "': it is a word of the expression language, so no expression could read it",
              "Rename it, for example '" + col.name + "_'.", {}, col.name);
        ok = false;
    }
    check_unknown_keys(p, j, ptr, *type, false, "a " + std::string(table_column_type_name(*type)) + " column");
    if (auto it = j.find("doc"); it != j.end()) {
        if (it->is_string())
            col.doc = it->get<std::string>();
        else
            p.err("bad-value", ptr + "/doc", "`doc` must be text, got " + describe_json_value(*it),
                  "Write the meaning of the column as text.", {}, col.name);
    }

    if (*type == TableColumnType::Computed) {
        auto e = j.find("expr");
        if (e == j.end() || !e->is_string()) {
            p.err("bad-setting", ptr + (e == j.end() ? "" : "/expr"),
                  e == j.end() ? label + " needs an `expr`" : "`expr` must be text, got " + describe_json_value(*e),
                  "Add \"expr\": \"round(price * 0.4)\".", {}, col.name);
            ok = false;
        } else {
            col.expr = e->get<std::string>();
        }
        auto r = j.find("result");
        auto rt = r != j.end() && r->is_string() ? table_column_type_from_name(r->get<std::string>()) : std::nullopt;
        if (!rt || (*rt != TableColumnType::Number && *rt != TableColumnType::Text && *rt != TableColumnType::Bool)) {
            const std::vector<std::string> names = {"number", "text", "bool"};
            p.err("bad-setting", ptr + (r == j.end() ? "" : "/result"),
                  r == j.end() ? label + " needs a `result`"
                               : "`result` " + describe_json_value(*r) + " is not number, text or bool",
                  r != j.end() && r->is_string() ? did_you_mean(r->get<std::string>(), names)
                                                 : "Add \"result\": \"number\".",
                  {}, col.name);
            ok = false;
        } else {
            col.resultType = *rt;
        }
        return ok;
    }
    if (*type == TableColumnType::Id) return ok;

    TableValueSpec* itemSpec = &col.spec;
    if (*type == TableColumnType::List) {
        auto of = j.find("of");
        if (of == j.end() || !of->is_object()) {
            p.err("bad-setting", ptr + (of == j.end() ? "" : "/of"),
                  of == j.end() ? label + " needs `of`, the kind of its entries"
                                : "`of` must be an object, got " + describe_json_value(*of),
                  "Add \"of\": {\"type\": \"text\"}.", {}, col.name);
            return false;
        }
        const std::string optr = ptr + "/of";
        auto ot = of->find("type");
        if (ot == of->end() || !ot->is_string()) {
            p.err("bad-setting", optr + (ot == of->end() ? "" : "/type"), "`of` needs a `type`",
                  did_you_mean("", type_names(true)), {}, col.name);
            return false;
        }
        auto et = table_column_type_from_name(ot->get<std::string>());
        if (!et) {
            p.err("unknown-type", optr + "/type", "unknown entry type '" + ot->get<std::string>() + "'",
                  did_you_mean(ot->get<std::string>(), type_names(true)), {}, col.name);
            return false;
        }
        if (*et == TableColumnType::List || *et == TableColumnType::Computed || *et == TableColumnType::Id) {
            p.err("bad-setting", optr + "/type",
                  std::string("a list cannot hold ") + (*et == TableColumnType::List ? "lists"
                                                        : *et == TableColumnType::Id ? "id columns"
                                                                                     : "computed columns"),
                  "Use a scalar kind: text, int, number, bool, enum, color, asset or row.", {}, col.name);
            return false;
        }
        col.item.type = *et;
        itemSpec = &col.item;
        check_unknown_keys(p, *of, optr, *et, true, "the `of` of a list");
        if (!read_settings(p, *of, optr, col.item)) ok = false;
    } else if (!read_settings(p, j, ptr, col.spec)) {
        ok = false;
    }

    if (auto it = j.find("localized"); it != j.end()) {
        if (!read_bool(p, j, "localized", ptr, col.localized))
            ok = false;
        else if (col.localized && *type != TableColumnType::Text &&
                 !(*type == TableColumnType::List && col.item.type == TableColumnType::Text)) {
            p.err("bad-setting", ptr + "/localized", "only a text column (or a list of text) can be localized",
                  "Remove `localized`.", {}, col.name);
            ok = false;
        }
    }
    if (!read_bool(p, j, "required", ptr, col.required)) ok = false;
    if (!read_bool(p, j, "unique", ptr, col.unique)) ok = false;
    if (col.unique && *type == TableColumnType::List) {
        p.err("bad-setting", ptr + "/unique", "a list column cannot be unique", "Remove `unique`.", {}, col.name);
        ok = false;
    }
    (void)itemSpec;
    if (!ok) return false;

    if (auto it = j.find("default"); it != j.end() && !it->is_null()) {
        if (col.required) {
            p.err("bad-setting", ptr + "/default", label + " is required, so a default never applies",
                  "Remove `required` or `default`.", {}, col.name);
            return false;
        }
        Json out;
        Bad bad;
        if (!convert_cell(col, *it, out, bad)) {
            p.err("bad-default", ptr + "/default" + bad.sub, "the default is wrong: " + bad.message, bad.hint, {},
                  col.name);
            return false;
        }
        col.defaultValue = out;
    } else if (!col.required) {
        if (*type == TableColumnType::Row) {
            p.err("bad-setting", ptr, label + " has no value for a missing cell: a row column has no zero",
                  "Add \"required\": true, or \"default\": \"\" (no row).", {}, col.name);
            return false;
        }
        Json out;
        Bad bad;
        if (!convert_cell(col, column_default(col), out, bad)) {
            p.err("bad-default", ptr,
                  label + ": a missing cell would be " + describe_json_value(column_default(col)) +
                      ", and that is wrong: " + bad.message,
                  "Add a \"default\" that fits the column.", {}, col.name);
            return false;
        }
    }
    return true;
}

// Parses the expressions of the computed columns and checks what they name against the columns of the table.
void check_computed(Parser& p, TableDoc& doc, const std::vector<bool>& valid) {
    const std::size_t n = doc.columns.size();
    std::vector<std::string> names;
    for (const TableColumn& c : doc.columns) names.push_back(c.name);
    std::vector<std::vector<int>> deps(n);
    std::vector<bool> parsed(n, false);
    for (std::size_t i = 0; i < n; ++i) {
        TableColumn& c = doc.columns[i];
        if (c.spec.type != TableColumnType::Computed || !valid[i] || c.expr.empty()) {
            if (c.spec.type == TableColumnType::Computed && valid[i] && c.expr.empty())
                p.err("bad-expr", "/columns/" + std::to_string(i) + "/expr",
                      "the expression of '" + c.name + "' is empty", "Write an expression like \"round(price * 0.4)\".",
                      {}, c.name);
            continue;
        }
        const std::string ptr = "/columns/" + std::to_string(i) + "/expr";
        ExprIssue ei;
        auto e = parse_expr(c.expr, {}, &ei);
        if (!e) {
            p.err("bad-expr", ptr,
                  "column '" + c.name + "': " + ei.message +
                      (ei.column > 0 ? " (column " + std::to_string(ei.column) + " of the expression)" : ""),
                  ei.hint, {}, c.name);
            continue;
        }
        c.compiled = *e;
        parsed[i] = true;
        for (const std::string& var : expr_variables(c.compiled)) {
            const std::vector<std::string> segs = split_dots(var);
            const int head = doc.column_index(segs[0]);
            if (head < 0) {
                p.err("unknown-column", ptr,
                      "the expression of '" + c.name + "' reads '" + segs[0] + "', which is not a column",
                      did_you_mean(segs[0], names), {}, c.name);
                continue;
            }
            const TableColumn& h = doc.columns[std::size_t(head)];
            if (h.spec.type == TableColumnType::List) {
                p.err("bad-expr", ptr, "the expression of '" + c.name + "' reads the list column '" + h.name + "'",
                      "A list is not readable in an expression: use another column.", {}, c.name);
                continue;
            }
            if (segs.size() > 1) {
                if (h.spec.type != TableColumnType::Row)
                    p.err("bad-expr", ptr,
                          "'" + var + "': '" + h.name + "' is not a row column, so '." + segs[1] + "' cannot follow it",
                          "Only a column of type row points to another table.", {}, c.name);
                else if (int(segs.size()) - 1 > kTableMaxRefDepth)
                    p.err("limit", ptr,
                          std::format("'{}' follows {} row columns, at most {} are allowed", var, segs.size() - 1,
                                      kTableMaxRefDepth),
                          "Add a computed column for the middle of the path.", {}, c.name);
                continue;
            }
            if (h.spec.type == TableColumnType::Computed) deps[i].push_back(head);
        }
    }
    // cycles and order: a computed column may read only computed columns declared before it
    for (std::size_t i = 0; i < n; ++i) {
        if (!parsed[i]) continue;
        for (int j : deps[i]) {
            if (std::size_t(j) < i) continue;
            // look for a way back from j to i
            std::vector<int> path{int(i), j};
            std::set<int> seen{j};
            std::function<bool(int)> back = [&](int at) {
                if (std::size_t(at) == i) return true;
                for (int next : deps[std::size_t(at)]) {
                    if (std::size_t(next) == i) {
                        path.push_back(next);
                        return true;
                    }
                    if (seen.insert(next).second) {
                        path.push_back(next);
                        if (back(next)) return true;
                        path.pop_back();
                    }
                }
                return false;
            };
            const std::string ptr = "/columns/" + std::to_string(i) + "/expr";
            if (std::size_t(j) == i) {
                p.err("cycle", ptr, "cycle: '" + doc.columns[i].name + "' reads itself",
                      "A computed column may read only the columns declared before it.", {}, doc.columns[i].name);
            } else if (back(j)) {
                std::string text;
                for (int k : path) text += (text.empty() ? "" : " -> ") + doc.columns[std::size_t(k)].name;
                p.err("cycle", ptr, "cycle between computed columns: " + text,
                      "Break the loop: a computed column may read only the columns declared before it.", {},
                      doc.columns[i].name);
            } else {
                p.err("order", ptr,
                      "'" + doc.columns[i].name + "' reads the computed column '" + doc.columns[std::size_t(j)].name +
                          "', which is declared after it",
                      "Move '" + doc.columns[std::size_t(j)].name + "' before '" + doc.columns[i].name +
                          "' in `columns`.",
                      {}, doc.columns[i].name);
            }
        }
        // the kind of the result
        const TableColumn& c = doc.columns[i];
        const K k = infer_kind(c.compiled, c.compiled.root, [&](const std::string& var) {
            if (var.find('.') != std::string::npos) return K::Unknown;
            const int idx = doc.column_index(var);
            return idx < 0 ? K::Unknown : column_k(doc.columns[std::size_t(idx)]);
        });
        if (k != K::Unknown && k != result_k(c.resultType))
            p.err("bad-result", "/columns/" + std::to_string(i) + "/result",
                  "'" + c.name + "' says result " + std::string(kind_word(c.resultType)) +
                      ", but its expression gives " + k_word(k),
                  std::string("Set \"result\": \"") +
                      (k == K::Number ? "number"
                       : k == K::Text ? "text"
                                      : "bool") +
                      "\" or change the expression.",
                  {}, c.name);
    }
}

}  // namespace

// ------------------------------------------------------------------------------------------------------ small public --
const char* table_column_type_name(TableColumnType t) {
    for (const TypeRow& r : kTypes)
        if (r.type == t) return r.name;
    return "text";
}

std::optional<TableColumnType> table_column_type_from_name(std::string_view name) {
    for (const TypeRow& r : kTypes)
        if (name == r.name) return r.type;
    return std::nullopt;
}

std::string table_issue_text(const TableIssue& issue) {
    std::string out = (issue.file.empty() ? "<table>" : issue.file) + ": " +
                      (issue.pointer.empty() ? "/" : issue.pointer) + ": " + issue.message;
    if (!issue.hint.empty()) out += " " + issue.hint;
    return out;
}

int TableDoc::column_index(std::string_view column) const {
    for (std::size_t i = 0; i < columns.size(); ++i)
        if (columns[i].name == column) return int(i);
    return -1;
}
int TableDoc::row_index(std::string_view id) const {
    if (!rowIds.empty()) {
        // `rowIds` is a hint: a hit counts only when that row really has the id (the rows may have been renamed, moved or
        // replaced since parse_table), and every other case falls through to the scan.
        auto it = rowIds.find(std::string(id));
        if (it != rowIds.end() && it->second >= 0 && std::size_t(it->second) < rows.size() &&
            rows[std::size_t(it->second)].id == id)
            return it->second;
    }
    for (std::size_t i = 0; i < rows.size(); ++i)
        if (rows[i].id == id) return int(i);
    return -1;
}
const TableColumn* TableDoc::find_column(std::string_view column) const {
    const int i = column_index(column);
    return i < 0 ? nullptr : &columns[std::size_t(i)];
}
const TableRow* TableDoc::find_row(std::string_view id) const {
    const int i = row_index(id);
    return i < 0 || std::size_t(i) >= rows.size() ? nullptr : &rows[std::size_t(i)];
}
const TableDoc* TableSet::find(std::string_view name) const {
    for (const auto& t : tables)
        if (t && t->name == name) return t.get();
    return nullptr;
}

std::string table_text_key(std::string_view table, std::string_view id, std::string_view column, int element) {
    std::string key = "data." + std::string(table) + "." + std::string(id) + "." + std::string(column);
    if (element > 0) key += "." + std::to_string(element);
    return key;
}

// ------------------------------------------------------------------------------------------------------------- parsing --
Result<std::shared_ptr<const TableDoc>> parse_table(const Json& json, std::string_view fileView,
                                                    std::vector<TableIssue>* issuesOut) {
    Parser p;
    p.file = std::string(fileView);
    auto doc = std::make_shared<TableDoc>();
    doc->file = p.file;

    auto finish = [&]() -> Result<std::shared_ptr<const TableDoc>> {
        if (issuesOut) *issuesOut = p.issues;
        if (p.issues.empty()) return std::shared_ptr<const TableDoc>(doc);
        const TableIssue& first = p.issues.front();
        std::string msg = (p.file.empty() ? "<table>" : p.file) + " " + (first.pointer.empty() ? "/" : first.pointer) +
                          ": " + first.message;
        if (p.issues.size() > 1)
            msg += std::format(" (and {} more problem{})", p.issues.size() - 1, p.issues.size() == 2 ? "" : "s");
        return make_error(msg, first.hint);
    };

    if (!json.is_object()) {
        p.err("bad-document", "", "a table file must be a JSON object, got " + describe_json_value(json),
              "Start from {\"format\": 1, \"columns\": [{\"name\": \"id\", \"type\": \"id\"}], \"rows\": []} "
              "(schemas/table.schema.json).");
        return finish();
    }
    static const std::vector<std::string> topKeys = {"$schema", "format", "name", "doc", "columns", "rows"};
    for (auto it = json.begin(); it != json.end(); ++it)
        if (std::find(topKeys.begin(), topKeys.end(), it.key()) == topKeys.end())
            p.err("unknown-key", "/" + pointer_escape(it.key()), "unknown key '" + it.key() + "'",
                  did_you_mean(it.key(), topKeys));

    if (auto it = json.find("format"); it == json.end()) {
        p.err("bad-format", "/format", "missing `format`", "Add \"format\": 1 at the top of the file.");
    } else if (it->is_number_integer() && it->get<double>() > kTableFormat) {
        p.err("bad-format", "/format",
              "the file has format " + describe_json_value(*it) +
                  ", written by a newer engine than this one (it reads format 1)",
              "Update FactorIA, or write the table in format 1.");
    } else if (!it->is_number_integer() || it->get<double>() != double(kTableFormat)) {
        p.err("bad-format", "/format", "format is " + describe_json_value(*it) + ", expected 1",
              "Write \"format\": 1.");
    }

    if (auto it = json.find("name"); it != json.end()) {
        if (it->is_string() && is_table_name(it->get<std::string>())) {
            doc->name = it->get<std::string>();
        } else {
            p.err("bad-name", "/name", "the table name " + describe_json_value(*it) + " is not a name",
                  "A table name is letters, digits and `_`.");
        }
    } else if (!p.file.empty()) {
        doc->name = file_stem(p.file);
        if (!is_table_name(doc->name)) {
            p.err("bad-name", "/name", "the file name '" + doc->name + "' is not a table name",
                  "Add \"name\": \"items\" (letters, digits and `_`), or rename the file.");
            doc->name.clear();
        }
    }
    if (auto it = json.find("doc"); it != json.end()) {
        if (it->is_string())
            doc->doc = it->get<std::string>();
        else
            p.err("bad-value", "/doc", "`doc` must be text, got " + describe_json_value(*it),
                  "Write what the table holds as text.");
    }

    // ---- columns ----
    auto cols = json.find("columns");
    std::vector<bool> valid;
    bool schemaOk = true;
    if (cols == json.end() || !cols->is_array()) {
        p.err("bad-columns", cols == json.end() ? "" : "/columns",
              cols == json.end() ? "missing `columns`"
                                 : "`columns` must be an array, got " + describe_json_value(*cols),
              "Add \"columns\": [{\"name\": \"id\", \"type\": \"id\"}].");
        schemaOk = false;
    } else if (cols->empty() || cols->size() > std::size_t(kTableMaxColumns)) {
        p.err("limit", "/columns",
              std::format("a table has 1 to {} columns, this one has {}", kTableMaxColumns, cols->size()),
              cols->empty() ? "Add the id column first." : "Split the table in two, one per topic.");
        schemaOk = false;
    } else {
        std::map<std::string, std::size_t> seen;
        for (std::size_t i = 0; i < cols->size(); ++i) {
            TableColumn col;
            const bool ok = parse_column(p, (*cols)[i], i, col);
            if (!ok) schemaOk = false;
            if (ok || !col.name.empty()) {
                if (auto s = seen.find(col.name); !col.name.empty() && s != seen.end()) {
                    p.err("duplicate-column", "/columns/" + std::to_string(i) + "/name",
                          "the column name '" + col.name + "' is already column " + std::to_string(s->second),
                          "Column names are unique in a table.", {}, col.name);
                    schemaOk = false;
                } else if (!col.name.empty()) {
                    seen[col.name] = i;
                }
            }
            if (col.spec.type == TableColumnType::Id && i != 0) {
                p.err("bad-column", "/columns/" + std::to_string(i) + "/type",
                      "a table has one id column, and it is the first",
                      "Use \"text\" for this column, or make it the first.", {}, col.name);
                schemaOk = false;
            } else if (i == 0 && ok && col.spec.type != TableColumnType::Id) {
                p.err("bad-column", "/columns/0/type", "the first column must be the id column (type \"id\")",
                      "Put {\"name\": \"id\", \"type\": \"id\"} first.", {}, col.name);
                schemaOk = false;
            }
            valid.push_back(ok);
            doc->columns.push_back(std::move(col));
        }
    }
    if (!doc->columns.empty()) {
        const std::size_t before = p.issues.size();
        check_computed(p, *doc, valid);
        if (p.issues.size() != before) schemaOk = false;
    }
    if (!schemaOk) return finish();  // the rows are checked once the columns are right

    // ---- rows ----
    auto rows = json.find("rows");
    if (rows == json.end()) return finish();
    if (!rows->is_array()) {
        p.err("bad-rows", "/rows", "`rows` must be an array, got " + describe_json_value(*rows),
              "Write \"rows\": [ {\"id\": \"a\"} ].");
        return finish();
    }
    if (rows->size() > std::size_t(kTableMaxRows)) {
        p.err("limit", "/rows",
              std::format("a table has at most {} rows, this one has {}", kTableMaxRows, rows->size()),
              "Split it into several tables.");
        return finish();
    }
    const std::size_t nc = doc->columns.size();
    std::vector<std::string> storedNames;
    for (const TableColumn& c : doc->columns)
        if (c.spec.type != TableColumnType::Computed) storedNames.push_back(c.name);
    // The columns are looked up by name once per row key, not scanned per row x column; the pointer and "who" texts of a
    // cell are built only when something is reported (a big table has hundreds of thousands of cells).
    std::unordered_map<std::string, std::size_t> columnAt;
    for (std::size_t c = 0; c < nc; ++c) columnAt.emplace(doc->columns[c].name, c);
    std::vector<const Json*> cellJson(nc, nullptr);
    for (std::size_t r = 0; r < rows->size(); ++r) {
        const Json& rj = (*rows)[r];
        TableRow row;
        row.index = int(r);
        row.cells.assign(nc, Json());
        if (!rj.is_object()) {
            p.err("bad-row", "/rows/" + std::to_string(r), "a row must be an object, got " + describe_json_value(rj),
                  "Write {\"id\": \"sword\", ...}.");
            doc->rows.push_back(std::move(row));
            continue;
        }
        std::fill(cellJson.begin(), cellJson.end(), nullptr);
        for (auto it = rj.begin(); it != rj.end(); ++it) {
            auto at = columnAt.find(it.key());
            if (at != columnAt.end() && !cellJson[at->second]) cellJson[at->second] = &it.value();
        }
        if (cellJson[0] && cellJson[0]->is_string()) row.id = cellJson[0]->get<std::string>();
        for (auto it = rj.begin(); it != rj.end(); ++it) {
            auto at = columnAt.find(it.key());
            if (at != columnAt.end() && doc->columns[at->second].spec.type != TableColumnType::Computed) continue;
            const std::string rptr = "/rows/" + std::to_string(r);
            if (at != columnAt.end())
                p.err("computed-written", rptr + "/" + pointer_escape(it.key()),
                      "row '" + row.id + "': '" + it.key() + "' is a computed column and cannot be written",
                      "Remove it: it is calculated from the other columns.", row.id, it.key());
            else
                p.err("unknown-column", rptr + "/" + pointer_escape(it.key()),
                      "row '" + row.id + "': '" + it.key() + "' is not a column", did_you_mean(it.key(), storedNames),
                      row.id, it.key());
        }
        for (std::size_t c = 0; c < nc; ++c) {
            const TableColumn& col = doc->columns[c];
            if (col.spec.type == TableColumnType::Computed) continue;
            auto cell_ptr = [&] { return "/rows/" + std::to_string(r) + "/" + pointer_escape(col.name); };
            auto who = [&] { return "row '" + row.id + "', column '" + col.name + "': "; };
            if (!cellJson[c]) {
                if (c == 0) {
                    p.err("missing-id", "/rows/" + std::to_string(r),
                          "a row needs its id: `" + col.name + "` is missing", "Add \"" + col.name + "\": \"name\".",
                          row.id, col.name);
                } else if (col.required) {
                    p.err("missing-required", "/rows/" + std::to_string(r),
                          who() + "a value is required and the cell is missing", "Add \"" + col.name + "\" to the row.",
                          row.id, col.name);
                } else {
                    row.cells[c] = column_default(col);
                }
                continue;
            }
            Bad bad;
            Json out;
            if (!convert_cell(col, *cellJson[c], out, bad)) {
                p.err(bad.code.c_str(), cell_ptr() + bad.sub, who() + bad.message, bad.hint, row.id, col.name);
                continue;
            }
            if (col.required && (col.spec.type == TableColumnType::Row || col.spec.type == TableColumnType::Asset) &&
                out.get<std::string>().empty())
                p.err("missing-required", cell_ptr(), who() + "a value is required and the cell is empty",
                      "Write the " + std::string(col.spec.type == TableColumnType::Row ? "row id" : "path") + ".",
                      row.id, col.name);
            row.cells[c] = std::move(out);
        }
        doc->rows.push_back(std::move(row));
    }

    // ---- unique ids and columns ----
    for (std::size_t c = 0; c < nc; ++c) {
        const TableColumn& col = doc->columns[c];
        if (c != 0 && !col.unique) continue;
        std::map<std::string, std::size_t> first;
        for (std::size_t r = 0; r < doc->rows.size(); ++r) {
            const Json& cell = doc->rows[r].cells[c];
            if (cell.is_null()) continue;
            if (cell.is_string() && cell.get_ref<const std::string&>().empty() && c != 0) continue;
            // numbers compare as numbers (1 and 1.0 are the same value), everything else as its JSON text
            const std::string key = cell.is_number() ? "n" + double_text(cell.get<double>()) : cell.dump();
            auto [pos, inserted] = first.emplace(key, r);
            if (inserted) continue;
            const TableRow& row = doc->rows[r];
            const TableRow& other = doc->rows[pos->second];
            if (c == 0)
                p.err("duplicate-id", "/rows/" + std::to_string(r) + "/" + col.name,
                      "the id '" + row.id + "' of row " + std::to_string(r) + " is also the id of row " +
                          std::to_string(pos->second) + " (/rows/" + std::to_string(pos->second) + ")",
                      "Row ids are unique in a table: rename one.", row.id, col.name);
            else
                p.err("duplicate-value", "/rows/" + std::to_string(r) + "/" + col.name,
                      "row '" + row.id + "', column '" + col.name + "': " + describe_json_value(cell) +
                          " is also the value of row '" + other.id + "' (/rows/" + std::to_string(pos->second) + ")",
                      "The column is `unique`: change one value or remove `unique`.", row.id, col.name);
        }
    }
    for (const TableRow& row : doc->rows) doc->rowIds.emplace(row.id, row.index);
    return finish();
}

// ------------------------------------------------------------------------------------------------------------ reading --
namespace {

const TableDoc* lookup_table(const TableDoc& self, const TableSet& others, const std::string& name) {
    if (name == self.name) return &self;
    return others.find(name);
}

struct EvalCtx {
    int rows = 0;
    int depth = 0;
};

struct RowEval {
    const TableDoc& doc;
    const TableRow& row;
    const TableSet& others;
    EvalCtx& ctx;
    std::vector<std::optional<Json>> memo;
    std::vector<char> busy;

    RowEval(const TableDoc& d, const TableRow& r, const TableSet& o, EvalCtx& c)
        : doc(d), row(r), others(o), ctx(c), memo(d.columns.size()), busy(d.columns.size(), 0) {}

    std::string where(const std::string& column) const {
        return "table '" + doc.name + "', row '" + row.id + "', column '" + column + "'";
    }

    Result<Json> cell(int col) {
        const TableColumn& c = doc.columns[std::size_t(col)];
        if (c.spec.type != TableColumnType::Computed) {
            if (std::size_t(col) < row.cells.size() && !row.cells[std::size_t(col)].is_null())
                return row.cells[std::size_t(col)];
            return column_default(c);
        }
        if (memo[std::size_t(col)]) return *memo[std::size_t(col)];
        if (busy[std::size_t(col)])
            return make_error(where(c.name) + ": the column reads itself",
                              "A computed column may read only the columns declared before it.");
        busy[std::size_t(col)] = 1;
        auto r = compute(col);
        busy[std::size_t(col)] = 0;
        if (r) memo[std::size_t(col)] = *r;
        return r;
    }

    // The value of a dotted name (`weapon.ammo.damage`) from segment k on, in this row.
    Result<Json> path(const std::vector<std::string>& segs, std::size_t k) {
        const int col = doc.column_index(segs[k]);
        if (col < 0)
            return make_error("table '" + doc.name + "' has no column '" + segs[k] + "'", did_you_mean(segs[k], [&] {
                                  std::vector<std::string> n;
                                  for (const TableColumn& c : doc.columns) n.push_back(c.name);
                                  return n;
                              }()));
        auto v = cell(col);
        if (!v || k + 1 == segs.size()) return v;
        const TableColumn& c = doc.columns[std::size_t(col)];
        if (c.spec.type != TableColumnType::Row)
            return make_error("'" + c.name + "' is not a row column, so '." + segs[k + 1] + "' cannot follow it",
                              "Only a column of type row points to another table.");
        const std::string id = v->get<std::string>();
        if (id.empty())
            return make_error("the row column '" + c.name + "' of row '" + row.id + "' points nowhere (it is empty)",
                              "Give the cell a row id, or do not read through it.");
        const TableDoc* target = lookup_table(doc, others, c.spec.table);
        if (!target)
            return make_error("table '" + c.spec.table + "' (the `table` of column '" + c.name + "') is not loaded",
                              "Read the table through the project's tables.");
        const TableRow* found = target->find_row(id);
        if (!found)
            return make_error("the row column '" + c.name + "' points to '" + id + "', which is not a row of table '" +
                                  target->name + "'",
                              "Fix the id in the cell.");
        if (++ctx.rows > kMaxEvalRows || ctx.depth >= kMaxEvalDepth)
            return make_error("reading '" + c.name +
                                  "' follows too many rows (a loop between computed columns of different tables?)",
                              "Computed columns that read each other across tables must end.");
        RowEval sub(*target, *found, others, ctx);
        ++ctx.depth;
        auto r = sub.path(segs, k + 1);
        --ctx.depth;
        return r;
    }

    Result<Json> compute(int col) {
        const TableColumn& c = doc.columns[std::size_t(col)];
        std::string pending;
        ExprEnv env;
        env.variable = [&](std::string_view name) -> std::optional<ExprValue> {
            const std::vector<std::string> segs = split_dots(name);
            Result<Json> v = segs.size() == 1 ? [&]() -> Result<Json> {
                const int idx = doc.column_index(segs[0]);
                if (idx < 0) return make_error("no column '" + segs[0] + "'");
                return cell(idx);
            }()
                : path(segs, 0);
            if (!v) {
                pending = v.error().message;
                return std::nullopt;
            }
            auto ev = ExprValue::from_json(*v);
            if (!ev) {
                pending = "'" + std::string(name) + "' is not a number, text or bool";
                return std::nullopt;
            }
            return ev;
        };
        env.variableNames = [&] {
            std::vector<std::string> n;
            for (const TableColumn& x : doc.columns)
                if (x.spec.type != TableColumnType::List) n.push_back(x.name);
            return n;
        };
        ExprIssue ei;
        auto r = eval_expr(c.compiled, env, &ei);
        if (!r)
            return make_error(where(c.name) + ": " + (pending.empty() ? r.error().message : pending),
                              pending.empty() ? r.error().hint : "");
        const ExprValue::Kind want = c.resultType == TableColumnType::Number ? ExprValue::Kind::Number
                                     : c.resultType == TableColumnType::Text ? ExprValue::Kind::Text
                                                                             : ExprValue::Kind::Bool;
        if (r->kind != want)
            return make_error(where(c.name) + ": the expression gave " + expr_kind_name(r->kind) +
                                  ", but `result` is " + table_column_type_name(c.resultType),
                              "Change `result` or the expression.");
        if (r->kind == ExprValue::Kind::Number && r->number == std::floor(r->number) && std::fabs(r->number) < 9e15)
            return Json(static_cast<long long>(r->number));
        return r->to_json();
    }
};

}  // namespace

Result<Json> table_cell(const TableDoc& doc, const TableRow& row, std::string_view column, const TableSet& others) {
    const int idx = doc.column_index(column);
    if (idx < 0) {
        std::vector<std::string> names;
        for (const TableColumn& c : doc.columns) names.push_back(c.name);
        return make_error("table '" + doc.name + "' has no column '" + std::string(column) + "'",
                          did_you_mean(column, names));
    }
    EvalCtx ctx;
    RowEval ev(doc, row, others, ctx);
    return ev.cell(idx);
}

Result<Json> table_row_json(const TableDoc& doc, const TableRow& row, const TableSet& others) {
    EvalCtx ctx;
    RowEval ev(doc, row, others, ctx);
    Json out = Json::object();
    for (std::size_t i = 0; i < doc.columns.size(); ++i) {
        auto v = ev.cell(int(i));
        if (!v) return v.error();
        out[doc.columns[i].name] = std::move(*v);
    }
    return out;
}

// ---------------------------------------------------------------------------------------------------------- validating --
std::vector<TableIssue> validate_table(const TableDoc& doc, const TableSet& others,
                                       const std::function<bool(const std::string&)>& asset_exists) {
    std::vector<TableIssue> out;
    bool capped = false;
    auto add = [&](const char* code, std::string pointer, std::string message, std::string hint, std::string row = {},
                   std::string column = {}) {
        if (out.size() >= kMaxIssues) {
            if (!capped) {
                capped = true;
                out.push_back({doc.file, "", "", "", "too-many", "more than 1000 problems: the rest is not listed",
                               "Fix these first and check again."});
            }
            return;
        }
        out.push_back({doc.file, std::move(pointer), std::move(row), std::move(column), code, std::move(message),
                       std::move(hint)});
    };
    std::vector<std::string> tableNames;
    for (const auto& t : others.tables)
        if (t) tableNames.push_back(t->name);
    if (!doc.name.empty() && std::find(tableNames.begin(), tableNames.end(), doc.name) == tableNames.end())
        tableNames.push_back(doc.name);

    std::map<std::string, std::vector<std::string>> idCache;
    auto ids_of = [&](const TableDoc& t) -> const std::vector<std::string>& {
        auto [it, inserted] = idCache.try_emplace(t.name);
        if (inserted)
            for (const TableRow& r : t.rows) it->second.push_back(r.id);
        return it->second;
    };

    // the tables the row columns name
    auto spec_of = [](const TableColumn& c) -> const TableValueSpec* {
        if (c.spec.type == TableColumnType::Row) return &c.spec;
        if (c.spec.type == TableColumnType::List && c.item.type == TableColumnType::Row) return &c.item;
        return nullptr;
    };
    for (std::size_t i = 0; i < doc.columns.size(); ++i) {
        const TableColumn& c = doc.columns[i];
        if (const TableValueSpec* s = spec_of(c); s && !lookup_table(doc, others, s->table))
            add("unknown-table",
                "/columns/" + std::to_string(i) + (c.spec.type == TableColumnType::List ? "/of" : "") + "/table",
                "column '" + c.name + "' points to table '" + s->table + "', which does not exist",
                did_you_mean(s->table, tableNames), {}, c.name);
    }

    // the cells (the pointer and "who" texts are built only for a cell that has an error)
    std::vector<const TableDoc*> targetOf(doc.columns.size(), nullptr);
    std::vector<bool> checked(doc.columns.size(), false);
    for (std::size_t ci = 0; ci < doc.columns.size(); ++ci) {
        const TableColumn& c = doc.columns[ci];
        if (const TableValueSpec* s = spec_of(c); s && s->type == TableColumnType::Row)
            targetOf[ci] = lookup_table(doc, others, s->table);
        checked[ci] =
            c.spec.type == TableColumnType::List
                ? c.item.type == TableColumnType::Row || (c.item.type == TableColumnType::Asset && asset_exists)
                : c.spec.type == TableColumnType::Row || (c.spec.type == TableColumnType::Asset && asset_exists);
    }
    for (const TableRow& row : doc.rows) {
        for (std::size_t ci = 0; ci < doc.columns.size() && ci < row.cells.size(); ++ci) {
            if (!checked[ci]) continue;
            const TableColumn& c = doc.columns[ci];
            const Json& cell = row.cells[ci];
            if (cell.is_null()) continue;
            auto check_one = [&](const TableValueSpec& s, const Json& v, auto&& pointer) {
                if (!v.is_string() || v.get_ref<const std::string&>().empty()) return;
                const std::string& t = v.get_ref<const std::string&>();
                auto who = [&] { return "row '" + row.id + "', column '" + c.name + "': "; };
                if (s.type == TableColumnType::Row) {
                    const TableDoc* target = targetOf[ci];
                    if (target && !target->find_row(t))
                        add("unknown-row", pointer(), who() + "'" + t + "' is not a row of table '" + s.table + "'",
                            did_you_mean(t, ids_of(*target)), row.id, c.name);
                } else if (s.type == TableColumnType::Asset && asset_exists && !asset_exists(t)) {
                    add("asset-not-found", pointer(), who() + "asset not found: '" + t + "'",
                        "Check the path, or import the file into the project.", row.id, c.name);
                }
            };
            auto cell_ptr = [&] { return "/rows/" + std::to_string(row.index) + "/" + pointer_escape(c.name); };
            if (c.spec.type == TableColumnType::List) {
                if (cell.is_array())
                    for (std::size_t k = 0; k < cell.size(); ++k)
                        check_one(c.item, cell[k], [&] { return cell_ptr() + "/" + std::to_string(k); });
            } else {
                check_one(c.spec, cell, cell_ptr);
            }
        }
    }

    // `a.b` names of the computed columns, resolved through the other tables
    for (std::size_t i = 0; i < doc.columns.size(); ++i) {
        const TableColumn& c = doc.columns[i];
        if (c.spec.type != TableColumnType::Computed || c.compiled.empty()) continue;
        const std::string ptr = "/columns/" + std::to_string(i) + "/expr";
        bool broken = false;
        std::map<std::string, K> kinds;
        for (const std::string& var : expr_variables(c.compiled)) {
            const std::vector<std::string> segs = split_dots(var);
            if (segs.size() == 1) continue;
            const TableDoc* cur = &doc;
            K kind = K::Unknown;
            const TableColumn* head = doc.find_column(segs[0]);
            if (!head || head->spec.type != TableColumnType::Row) continue;  // parse_table reported it
            for (std::size_t k = 0; k < segs.size() && cur; ++k) {
                const TableColumn* col = cur->find_column(segs[k]);
                if (!col) {
                    std::vector<std::string> names;
                    for (const TableColumn& x : cur->columns) names.push_back(x.name);
                    add("unknown-column", ptr,
                        "'" + var + "': table '" + cur->name + "' has no column '" + segs[k] + "'",
                        did_you_mean(segs[k], names), {}, c.name);
                    broken = true;
                    break;
                }
                if (k + 1 == segs.size()) {
                    if (col->spec.type == TableColumnType::List) {
                        add("bad-expr", ptr, "'" + var + "' is a list, and a list is not readable in an expression",
                            "Read another column.", {}, c.name);
                        broken = true;
                    }
                    kind = column_k(*col);
                    break;
                }
                if (col->spec.type != TableColumnType::Row) {
                    add("bad-expr", ptr,
                        "'" + var + "': '" + col->name + "' is not a row column, so '." + segs[k + 1] +
                            "' cannot follow it",
                        "Only a column of type row points to another table.", {}, c.name);
                    broken = true;
                    break;
                }
                cur = lookup_table(doc, others, col->spec.table);  // a missing table was reported with its column
                if (!cur) {
                    broken = true;
                    break;
                }
            }
            kinds[var] = kind;
        }
        if (broken) continue;
        const K k = infer_kind(c.compiled, c.compiled.root, [&](const std::string& var) {
            if (var.find('.') != std::string::npos) {
                auto it = kinds.find(var);
                return it == kinds.end() ? K::Unknown : it->second;
            }
            const int idx = doc.column_index(var);
            return idx < 0 ? K::Unknown : column_k(doc.columns[std::size_t(idx)]);
        });
        if (k != K::Unknown && k != result_k(c.resultType))
            add("bad-result", "/columns/" + std::to_string(i) + "/result",
                "'" + c.name + "' says result " + std::string(kind_word(c.resultType)) + ", but its expression gives " +
                    k_word(k),
                std::string("Set \"result\": \"") +
                    (k == K::Number ? "number"
                     : k == K::Text ? "text"
                                    : "bool") +
                    "\" or change the expression.",
                {}, c.name);
    }
    return out;
}

// -------------------------------------------------------------------------------------------------------------- printing --
namespace {

Json value_spec_json(const TableValueSpec& s, bool isElement, const TableColumn* col) {
    Json j = Json::object();
    if (isElement) j["type"] = table_column_type_name(s.type);
    if (col && col->localized) j["localized"] = true;
    if (s.min)
        j["min"] = *s.min == std::floor(*s.min) && s.type == TableColumnType::Int ? Json(static_cast<long long>(*s.min))
                                                                                  : Json(*s.min);
    if (s.max)
        j["max"] = *s.max == std::floor(*s.max) && s.type == TableColumnType::Int ? Json(static_cast<long long>(*s.max))
                                                                                  : Json(*s.max);
    if (s.type == TableColumnType::Enum) j["values"] = s.values;
    if (s.type == TableColumnType::Asset && s.assetType != "any") j["assetType"] = s.assetType;
    if (s.type == TableColumnType::Row) j["table"] = s.table;
    return j;
}

}  // namespace

std::string print_table(const TableDoc& doc) {
    Json out = Json::object();
    out["format"] = kTableFormat;
    if (!doc.name.empty())
        out["name"] = doc.name;  // a table with no name prints without one: `name: ""` would not parse
    if (!doc.doc.empty()) out["doc"] = doc.doc;
    Json cols = Json::array();
    for (const TableColumn& c : doc.columns) {
        Json j = Json::object();
        j["name"] = c.name;
        j["type"] = table_column_type_name(c.spec.type);
        if (c.spec.type == TableColumnType::Computed) {
            j["result"] = table_column_type_name(c.resultType);
            j["expr"] = c.expr;
        } else if (c.spec.type == TableColumnType::List) {
            if (c.localized) j["localized"] = true;
            j["of"] = value_spec_json(c.item, true, nullptr);
        } else {
            const Json settings = value_spec_json(c.spec, false, &c);
            for (auto it = settings.begin(); it != settings.end(); ++it) j[it.key()] = it.value();
        }
        if (c.required) j["required"] = true;
        if (c.unique && c.spec.type != TableColumnType::Id) j["unique"] = true;
        if (!c.defaultValue.is_null()) j["default"] = c.defaultValue;
        if (!c.doc.empty()) j["doc"] = c.doc;
        cols.push_back(std::move(j));
    }
    out["columns"] = std::move(cols);
    Json rows = Json::array();
    for (const TableRow& r : doc.rows) {
        Json j = Json::object();
        for (std::size_t i = 0; i < doc.columns.size() && i < r.cells.size(); ++i) {
            const TableColumn& c = doc.columns[i];
            if (c.spec.type == TableColumnType::Computed) continue;
            if (i != 0 && !c.required && (r.cells[i].is_null() || r.cells[i] == column_default(c))) continue;
            if (r.cells[i].is_null()) continue;
            j[c.name] = r.cells[i];
        }
        rows.push_back(std::move(j));
    }
    out["rows"] = std::move(rows);
    return out.dump(2, ' ', false, Json::error_handler_t::replace) + "\n";
}

// ------------------------------------------------------------------------------------------------------------------ CSV --
namespace {

std::string scalar_csv(const Json& v) {
    if (v.is_string()) return v.get<std::string>();
    if (v.is_boolean()) return v.get<bool>() ? "true" : "false";
    if (v.is_number_unsigned()) return std::to_string(v.get<unsigned long long>());
    if (v.is_number_integer()) return std::to_string(v.get<long long>());
    if (v.is_number()) return double_text(v.get<double>());
    return "";
}

// A list of exactly one empty text would print as an empty cell, which reads back as `[]`: it is written `\e`.
constexpr const char* kCsvOneEmptyElement = "\\e";

std::string list_csv(const Json& list) {
    if (list.size() == 1 && scalar_csv(list[0]).empty()) return kCsvOneEmptyElement;
    std::string out;
    bool first = true;
    for (const Json& e : list) {
        if (!first) out += '|';
        first = false;
        for (char ch : scalar_csv(e)) {
            if (ch == '\\' || ch == '|') out += '\\';
            out += ch;
        }
    }
    return out;
}

// One cell of CSV text as the Json value of `spec`; false with `bad` when it does not fit.
bool csv_scalar(const TableValueSpec& spec, const std::string& text, Json& out, Bad& bad) {
    Json v;
    switch (spec.type) {
        case TableColumnType::Int: {
            std::size_t i = text[0] == '-' ? 1 : 0;
            bool digits = text.size() > i;
            for (std::size_t k = i; k < text.size(); ++k) digits = digits && text[k] >= '0' && text[k] <= '9';
            if (digits && text.size() - i > 18) {
                bad = {"out-of-range", "\"" + text + "\" is beyond what an int holds exactly",
                       "An int holds whole numbers from -9007199254740992 to 9007199254740992 (2^53).", ""};
                return false;
            }
            if (!digits) {
                bad = {"bad-value", "expected a whole number, got \"" + text + "\"",
                       "Write digits only, like 10 or -3.", ""};
                return false;
            }
            v = std::stoll(text);
            break;
        }
        case TableColumnType::Number: {
            char* end = nullptr;
            const bool plain = text.find_first_not_of("0123456789+-.eE") == std::string::npos;
            const double d = plain ? std::strtod(text.c_str(), &end) : 0;
            if (!plain || end != text.c_str() + text.size() || !std::isfinite(d)) {
                bad = {"bad-value", "expected a number, got \"" + text + "\"",
                       "Write a number like 2.5 (a point, no thousands separator).", ""};
                return false;
            }
            // a whole number is stored as an integer, as JSON and `compute` do: 3 stays 3, never 3.0
            v = d == std::floor(d) && std::fabs(d) <= kMaxSafeInt ? Json(static_cast<long long>(d)) : Json(d);
            break;
        }
        case TableColumnType::Bool: {
            const std::string t = lower_ascii(text);
            if (t != "true" && t != "false") {
                bad = {"bad-value", "expected true or false, got \"" + text + "\"", "Write true or false.", ""};
                return false;
            }
            v = t == "true";
            break;
        }
        default: v = text; break;
    }
    return convert_scalar(spec, v, out, bad);
}

std::vector<std::string> split_csv_list(const std::string& text) {
    std::vector<std::string> out;
    std::string cur;
    for (std::size_t i = 0; i < text.size(); ++i) {
        if (text[i] == '\\' && i + 1 < text.size() && (text[i + 1] == '|' || text[i + 1] == '\\')) {
            cur += text[++i];
        } else if (text[i] == '|') {
            out.push_back(cur);
            cur.clear();
        } else {
            cur += text[i];
        }
    }
    out.push_back(cur);
    return out;
}

}  // namespace

std::string table_to_csv(const TableDoc& doc, bool includeComputed, char delimiter) {
    std::vector<std::vector<std::string>> rows;
    std::vector<std::size_t> used;
    std::vector<std::string> header;
    for (std::size_t i = 0; i < doc.columns.size(); ++i) {
        if (doc.columns[i].spec.type == TableColumnType::Computed && !includeComputed) continue;
        used.push_back(i);
        header.push_back(doc.columns[i].name);
    }
    rows.push_back(header);
    const TableSet none;
    for (const TableRow& r : doc.rows) {
        EvalCtx ctx;
        RowEval ev(doc, r, none, ctx);
        std::vector<std::string> line;
        for (std::size_t i : used) {
            auto v = ev.cell(int(i));
            if (!v) {
                line.emplace_back();
                continue;
            }
            line.push_back(v->is_array() ? list_csv(*v) : scalar_csv(*v));
        }
        rows.push_back(std::move(line));
    }
    CsvOptions options;
    options.delimiter = delimiter;
    return format_csv(rows, options);
}

Result<std::vector<TableRow>> table_from_csv(const TableDoc& schema, std::string_view csv, std::string_view file) {
    const std::string name = file.empty() ? "<csv>" : std::string(file);
    CsvOptions options;
    options.delimiter = '\0';
    CsvIssue ci;
    auto parsed = parse_csv(csv, options, &ci);
    if (!parsed) return make_error(name + ": " + csv_issue_text(ci), ci.hint);
    if (parsed->rows.empty()) return make_error(name + ": the CSV is empty", "The first row holds the column names.");
    const CsvRow& head = parsed->rows[0];
    std::vector<std::string> storedNames;
    for (const TableColumn& c : schema.columns)
        if (c.spec.type != TableColumnType::Computed) storedNames.push_back(c.name);
    std::vector<int> map;  // CSV column -> schema column
    std::set<int> mapped;
    for (std::size_t k = 0; k < head.cells.size(); ++k) {
        const std::string& h = head.cells[k];
        const int idx = schema.column_index(h);
        const std::string at = name + ": line " + std::to_string(head.line) + ", field " + std::to_string(k + 1) + ": ";
        if (idx < 0)
            return make_error(at + "'" + h + "' is not a column of table '" + schema.name + "'",
                              did_you_mean(h, storedNames));
        if (schema.columns[std::size_t(idx)].spec.type == TableColumnType::Computed)
            return make_error(at + "'" + h + "' is a computed column and cannot be imported",
                              "Remove the column from the CSV: it is calculated.");
        if (!mapped.insert(idx).second) return make_error(at + "the column '" + h + "' is listed twice", "Remove one.");
        map.push_back(idx);
    }
    if (schema.columns.empty() || !mapped.count(0))
        return make_error(name + ": the CSV has no `" + (schema.columns.empty() ? "id" : schema.columns[0].name) +
                              "` column",
                          "Every row needs its id: add the column.");
    for (std::size_t c = 1; c < schema.columns.size(); ++c)
        if (schema.columns[c].required && schema.columns[c].spec.type != TableColumnType::Computed &&
            !mapped.count(int(c)))
            return make_error(name + ": the CSV has no `" + schema.columns[c].name + "` column, and it is required",
                              "Add the column to the CSV, or make it not required.");
    if (parsed->rows.size() - 1 > std::size_t(kTableMaxRows))
        return make_error(std::format("{}: the CSV has {} rows, a table has at most {}", name, parsed->rows.size() - 1,
                                      kTableMaxRows),
                          "Split it into several tables.");
    std::vector<TableRow> out;
    std::map<std::string, int> ids;                             // id -> CSV line
    std::map<std::size_t, std::map<std::string, int>> uniques;  // unique column -> value -> CSV line of its first row
    for (std::size_t r = 1; r < parsed->rows.size(); ++r) {
        const CsvRow& line = parsed->rows[r];
        TableRow row;
        row.index = int(out.size());
        row.cells.assign(schema.columns.size(), Json());
        if (line.cells.size() != head.cells.size())
            return make_error(std::format("{}: line {}: the row has {} cells, the header has {}", name, line.line,
                                          line.cells.size(), head.cells.size()),
                              "Every row needs one cell per column (an empty cell is two delimiters in a row).");
        for (std::size_t k = 0; k < line.cells.size(); ++k) {
            const TableColumn& col = schema.columns[std::size_t(map[k])];
            const std::string& text = line.cells[k];
            const std::string at = std::format("{}: line {}, field {} ('{}'): ", name, line.line, k + 1, col.name);
            Bad bad;
            Json v;
            if (text.empty() && col.spec.type != TableColumnType::Text && col.spec.type != TableColumnType::Id &&
                col.spec.type != TableColumnType::List) {  // an empty list cell is `[]`, below
                if (col.required) return make_error(at + "a value is required and the cell is empty", "Fill the cell.");
                if (col.spec.type == TableColumnType::Row || col.spec.type == TableColumnType::Asset) {
                    row.cells[std::size_t(map[k])] = "";  // "" is a value of these (none), not a missing cell
                    continue;
                }
                continue;  // takes the default below
            }
            bool ok = true;
            if (col.spec.type == TableColumnType::List) {
                Json list = Json::array();
                if (!text.empty()) {
                    const std::vector<std::string> parts =
                        text == kCsvOneEmptyElement ? std::vector<std::string>{""} : split_csv_list(text);
                    for (const std::string& part : parts) {
                        Json e;
                        if (!csv_scalar(col.item, part, e, bad)) {
                            ok = false;
                            break;
                        }
                        list.push_back(std::move(e));
                    }
                }
                if (ok && !convert_cell(col, list, v, bad)) ok = false;
            } else if (col.spec.type == TableColumnType::Text || col.spec.type == TableColumnType::Id) {
                ok = convert_scalar(col.spec, Json(text), v, bad);
            } else {
                ok = csv_scalar(col.spec, text, v, bad);
            }
            if (!ok) return make_error(at + bad.message, bad.hint);
            row.cells[std::size_t(map[k])] = std::move(v);
        }
        for (std::size_t c = 1; c < schema.columns.size(); ++c)
            if (row.cells[c].is_null() && schema.columns[c].spec.type != TableColumnType::Computed)
                row.cells[c] = column_default(schema.columns[c]);
        row.id = row.cells[0].get<std::string>();
        if (auto [it, inserted] = ids.emplace(row.id, line.line); !inserted)
            return make_error(
                std::format("{}: line {}: the id '{}' is already used on line {}", name, line.line, row.id, it->second),
                "Row ids are unique in a table.");
        for (std::size_t c = 1; c < schema.columns.size(); ++c) {
            const TableColumn& col = schema.columns[c];
            const Json& cell = row.cells[c];
            if (!col.unique || !mapped.count(int(c)) || cell.is_null()) continue;
            if (cell.is_string() && cell.get_ref<const std::string&>().empty()) continue;
            // the same key as the parser's check: numbers compare as numbers, everything else as its JSON text
            const std::string key = cell.is_number() ? "n" + double_text(cell.get<double>()) : cell.dump();
            if (auto [it, inserted] = uniques[c].emplace(key, line.line); !inserted)
                return make_error(
                    std::format("{}: line {}, column '{}': {} is also the value on line {}, and the column "
                                "is `unique`",
                                name, line.line, col.name, describe_json_value(cell), it->second),
                    "Change one of the values, or remove `unique` from the column.");
        }
        out.push_back(std::move(row));
    }
    return out;
}

// -------------------------------------------------------------------------------------------------------------- loading --
namespace {

struct CacheEntry {
    std::int64_t mtime = 0;
    std::int64_t size = 0;
    std::uint64_t hash = 0;
    std::shared_ptr<const TableDoc> doc;
};
std::mutex g_mutex;
std::map<std::string, CacheEntry>& cache() {
    static auto* c =
        new std::map<std::string, CacheEntry>();  // leaked: a table may be read while statics are destroyed
    return *c;
}
std::uint64_t content_hash(std::string_view text) {
    std::uint64_t h = 1469598103934665603ULL;  // FNV-1a
    for (unsigned char c : text) h = (h ^ c) * 1099511628211ULL;
    return h;
}

}  // namespace

Result<std::shared_ptr<const TableDoc>> load_table(std::string_view pathView, std::vector<TableIssue>* issues) {
    const std::string path(pathView);
    const std::int64_t nowNs = fs::file_time_ns(std::filesystem::file_time_type::clock::now());
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    std::shared_ptr<const TableDoc> cached;
    std::uint64_t cachedHash = 0;
    VfxCacheUse use = VfxCacheUse::Parse;
    {
        std::lock_guard lock(g_mutex);
        auto it = cache().find(path);
        if (it != cache().end()) {
            use = vfx_cache_use(mtime, size, nowNs, true, it->second.mtime, it->second.size, issues != nullptr);
            if (use != VfxCacheUse::Parse) {
                cached = it->second.doc;
                cachedHash = it->second.hash;
            }
        }
    }
    if (use == VfxCacheUse::Trust) return cached;
    if (size > kTableMaxFileBytes)
        return make_error(
            std::format("{}: the table file has {} bytes, at most {} are allowed", path, size, kTableMaxFileBytes),
            "Split the table into several files.");
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the table: " + text.error().message,
                          text.error().hint.empty() ? "Tables are *.table.json files; check the path."
                                                    : text.error().hint);
    if (text->size() > std::size_t(kTableMaxFileBytes))
        return make_error(std::format("{}: the table file has {} bytes, at most {} are allowed", path, text->size(),
                                      kTableMaxFileBytes),
                          "Split the table into several files.");
    const std::uint64_t hash = content_hash(*text);
    if (cached && hash == cachedHash) return cached;
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto parsed = parse_table(*json, path, issues);
    if (!parsed) return parsed.error();
    auto doc = std::make_shared<TableDoc>(**parsed);
    doc->mtime = mtime;
    std::shared_ptr<const TableDoc> shared = doc;
    std::lock_guard lock(g_mutex);
    cache()[path] = CacheEntry{mtime, size, hash, shared};
    return shared;
}

void clear_table_cache() {
    std::lock_guard lock(g_mutex);
    cache().clear();
}

}  // namespace fa
