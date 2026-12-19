#include "fa/scene/tile_rewrite.h"

#include <algorithm>
#include <cmath>
#include <set>

#include "fa/core/json.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr int kMaxCellValue = 65535;

std::string brief(const Json& v) {
    if (v.is_array()) return "an array of " + std::to_string(v.size()) + " entries";
    if (v.is_object()) return "an object with " + std::to_string(v.size()) + " keys";
    return describe_json_value(v);
}

std::string escape_pointer(const std::string& key) {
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

bool all_digits(const std::string& s) {
    return !s.empty() && std::all_of(s.begin(), s.end(), [](char c) { return c >= '0' && c <= '9'; });
}

bool whole_in(const Json& v, std::int64_t lo, std::int64_t hi, std::int64_t& out) {
    if (!v.is_number()) return false;
    if (v.is_number_unsigned()) {
        const std::uint64_t u = v.get<std::uint64_t>();
        if (u > std::uint64_t(hi)) return false;
        out = std::int64_t(u);
        return out >= lo;
    }
    if (v.is_number_integer()) {
        out = v.get<std::int64_t>();
        return out >= lo && out <= hi;
    }
    const double d = v.get<double>();
    if (!std::isfinite(d) || d != std::floor(d) || d < double(lo) || d > double(hi)) return false;
    out = std::int64_t(d);
    return true;
}

// Collects the problems of one parse: kMaxRewriteIssues errors and as many warnings are kept (own quotas), the rest counted.
struct Sink {
    std::vector<TilemapIssue> issues;
    std::size_t total = 0;
    std::size_t errors = 0;
    std::size_t keptErrors = 0;
    void add(bool error, std::string pointer, std::string message, std::string hint) {
        ++total;
        if (error) ++errors;
        const std::size_t kept = error ? keptErrors : issues.size() - keptErrors;
        if (kept >= std::size_t(kMaxRewriteIssues)) return;
        issues.push_back({error, std::move(pointer), std::move(message), std::move(hint)});
        if (error) ++keptErrors;
    }
    void err(std::string pointer, std::string message, std::string hint = {}) {
        add(true, std::move(pointer), std::move(message), std::move(hint));
    }
    std::vector<TilemapIssue> finish() {
        if (total > issues.size())
            issues.push_back(
                {errors > keptErrors, "", "... and " + std::to_string(total - issues.size()) + " more problems", ""});
        return std::move(issues);
    }
};

void unknown_keys(const Json& obj, const std::vector<std::string>& known, const std::string& at,
                  const std::string& what, Sink& sink) {
    for (auto it = obj.begin(); it != obj.end(); ++it) {
        if (std::find(known.begin(), known.end(), it.key()) != known.end()) continue;
        sink.err(at + "/" + escape_pointer(it.key()), what + " has an unknown key '" + it.key() + "'",
                 did_you_mean(it.key(), known));
    }
}

std::vector<std::string> names_of(const std::map<std::string, int>& values) {
    std::vector<std::string> names;
    names.reserve(values.size());
    for (const auto& kv : values) names.push_back(kv.first);
    return names;
}

// A value name or a number -> its value. Returns "" when fine, else what is wrong (the fix in `hint`).
std::string resolve_value(const std::string& body, const std::map<std::string, int>& values, int& out,
                          std::string& hint) {
    if (all_digits(body)) {
        if (body.size() > 5 || std::stoi(body) > kMaxCellValue) {
            hint = "Cell values are 0..65535.";
            return "the value " + body + " is above " + std::to_string(kMaxCellValue);
        }
        out = std::stoi(body);
        return {};
    }
    if (auto it = values.find(body); it != values.end()) {
        out = it->second;
        return {};
    }
    hint = values.empty()
               ? "Name the values in the document's \"values\" (e.g. \"values\": {\"water\": 1}) or write the "
                 "number."
               : did_you_mean(body, names_of(values));
    return "unknown value '" + body + "'";
}

// `from`: the tokens of a tile rule pattern, read by the same parser (tile_rules.h, parse_pattern_token).
std::string parse_from_token(const std::string& text, const std::map<std::string, int>& values, PatternToken& out,
                             std::string& hint) {
    return parse_pattern_token(text, values, out, hint, "the document's \"values\"");
}

// `to`: a value, "." (empty) or "*" (keep: -1).
std::string parse_to_token(const std::string& text, const std::map<std::string, int>& values, int& out,
                           std::string& hint) {
    if (text == "*") {
        out = -1;
        return {};
    }
    if (text == ".") {
        out = 0;
        return {};
    }
    if (!text.empty() && text[0] == '!') {
        hint = "In `to` write what the cell becomes: a value name or number, \".\" for empty, \"*\" to keep it.";
        return "the token '" + text + "' means \"not ...\", which only `from` can say";
    }
    return resolve_value(text, values, out, hint);
}

std::vector<std::string> split_tokens(const std::string& row) {
    std::vector<std::string> out;
    std::string cur;
    for (char c : row) {
        if (c == ' ' || c == '\t' || c == '\n' || c == '\r') {
            if (!cur.empty()) out.push_back(std::move(cur));
            cur.clear();
        } else {
            cur += c;
        }
    }
    if (!cur.empty()) out.push_back(std::move(cur));
    return out;
}

struct Rows {
    int w = 0;
    int h = 0;
    std::vector<std::string> tokens;  // row-major
    bool ok = false;
};

// The rows of a pattern: a non-empty array of strings of the same number of space-separated tokens.
Rows read_rows(const Json& v, const std::string& at, const char* key, Sink& sink) {
    Rows rows;
    static const char* kExample =
        "\"from\": [\"water .\", \"water .\"] (rows of space-separated tokens, all rows the same width).";
    if (!v.is_array() || v.empty() || v.size() > std::size_t(kMaxRewritePatternSize)) {
        sink.err(at,
                 std::string(key) + " must be an array of 1 to " + std::to_string(kMaxRewritePatternSize) +
                     " rows (strings of space-separated tokens), got " + brief(v),
                 std::string("Example: ") + kExample);
        return rows;
    }
    bool ok = true;
    int width = -1;
    for (std::size_t r = 0; r < v.size(); ++r) {
        const std::string rowAt = at + "/" + std::to_string(r);
        if (!v[r].is_string()) {
            sink.err(rowAt, std::string(key) + " row " + std::to_string(r) + " must be a string, got " + brief(v[r]),
                     std::string("Example: ") + kExample);
            ok = false;
            continue;
        }
        const std::string& text = v[r].get_ref<const std::string&>();
        if (text.size() > std::size_t(kMaxRewriteRowChars)) {
            sink.err(rowAt, std::string(key) + " row " + std::to_string(r) + " is longer than " +
                                std::to_string(kMaxRewriteRowChars) + " characters");
            ok = false;
            continue;
        }
        std::vector<std::string> toks = split_tokens(text);
        if (toks.empty() || toks.size() > std::size_t(kMaxRewritePatternSize)) {
            sink.err(rowAt,
                     std::string(key) + " row " + std::to_string(r) + " has " + std::to_string(toks.size()) +
                         " tokens; a row has 1 to " + std::to_string(kMaxRewritePatternSize),
                     std::string("Example: ") + kExample);
            ok = false;
            continue;
        }
        if (width < 0) width = int(toks.size());
        if (int(toks.size()) != width) {
            sink.err(
                rowAt,
                std::string(key) + " row " + std::to_string(r) + " has " + std::to_string(toks.size()) +
                    " tokens but the first row has " + std::to_string(width) + " (the rows are ragged)",
                "Every row of a pattern has the same number of tokens; use \"*\" (any) in `from` or \"*\" (keep) in "
                "`to` for cells that do not matter.");
            ok = false;
            continue;
        }
        for (std::string& t : toks) rows.tokens.push_back(std::move(t));
    }
    if (!ok) {
        rows.tokens.clear();
        return rows;
    }
    rows.w = width;
    rows.h = int(v.size());
    rows.ok = true;
    return rows;
}

template <class T>
std::vector<T> rotate_cw(const std::vector<T>& cells, int w, int h) {
    // New size is h x w: new (x', y') = old (y', h - 1 - x'), with x' < h, y' < w.
    std::vector<T> out(cells.size());
    for (int y = 0; y < w; ++y)
        for (int x = 0; x < h; ++x)
            out[std::size_t(y) * std::size_t(h) + std::size_t(x)] =
                cells[std::size_t(h - 1 - x) * std::size_t(w) + std::size_t(y)];
    return out;
}

template <class T>
std::vector<T> flip_x(const std::vector<T>& cells, int w, int h) {
    std::vector<T> out(cells.size());
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x)
            out[std::size_t(y) * std::size_t(w) + std::size_t(x)] =
                cells[std::size_t(y) * std::size_t(w) + std::size_t(w - 1 - x)];
    return out;
}

template <class T>
std::vector<T> flip_y(const std::vector<T>& cells, int w, int h) {
    std::vector<T> out(cells.size());
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x)
            out[std::size_t(y) * std::size_t(w) + std::size_t(x)] =
                cells[std::size_t(h - 1 - y) * std::size_t(w) + std::size_t(x)];
    return out;
}

void add_variant(std::vector<RewriteVariant>& list, RewriteVariant v) {
    if (std::find(list.begin(), list.end(), v) == list.end()) list.push_back(std::move(v));
}

void build_variants(RewriteRule& rule, RewriteVariant base) {
    RewriteVariant cur = base;
    for (int turn = 0; turn < (rule.rotate ? 4 : 1); ++turn) {
        add_variant(rule.variants, cur);
        if (rule.mirror) {
            RewriteVariant mx = cur;
            mx.from = flip_x(cur.from, cur.w, cur.h);
            mx.to = flip_x(cur.to, cur.w, cur.h);
            add_variant(rule.variants, std::move(mx));
            RewriteVariant my = cur;
            my.from = flip_y(cur.from, cur.w, cur.h);
            my.to = flip_y(cur.to, cur.w, cur.h);
            add_variant(rule.variants, std::move(my));
            RewriteVariant mxy = cur;
            mxy.from = flip_y(flip_x(cur.from, cur.w, cur.h), cur.w, cur.h);
            mxy.to = flip_y(flip_x(cur.to, cur.w, cur.h), cur.w, cur.h);
            add_variant(rule.variants, std::move(mxy));
        }
        RewriteVariant next;
        next.w = cur.h;
        next.h = cur.w;
        next.from = rotate_cw(cur.from, cur.w, cur.h);
        next.to = rotate_cw(cur.to, cur.w, cur.h);
        cur = std::move(next);
    }
}

struct Parser {
    const Json& doc;
    Sink& sink;
    RewriteProgram& out;
    std::map<std::string, int> ruleIndex;
    std::vector<std::string> ruleNames;
    int steps = 0;
    bool stepsReported = false;

    void parse_values(const std::map<std::string, int>& callerValues) {
        for (const auto& kv : callerValues) {
            if (kv.second >= 1 && kv.second <= kMaxCellValue) {
                out.values.insert(kv);
                continue;
            }
            sink.err("/values/" + escape_pointer(kv.first),
                     "the caller's value '" + kv.first + "' (the Tilemap's rules.values) is " +
                         std::to_string(kv.second) + ", which is not a cell value",
                     "Named values are whole numbers from 1 to 65535 (0 is the empty cell).");
        }
        if (!doc.contains("values")) return;
        const Json& v = doc["values"];
        if (!v.is_object()) {
            sink.err("/values", "values must be an object {\"name\": number}, got " + brief(v),
                     "Example: \"values\": {\"water\": 1, \"road\": 2}");
            return;
        }
        if (v.size() > std::size_t(kMaxRewriteValueNames)) {
            sink.err("/values", "values has " + std::to_string(v.size()) + " names; the limit is " +
                                    std::to_string(kMaxRewriteValueNames));
            return;
        }
        for (auto it = v.begin(); it != v.end(); ++it) {
            const std::string at = "/values/" + escape_pointer(it.key());
            std::int64_t n = 0;
            if (it.key().empty() || all_digits(it.key()) || it.key()[0] == '!' || it.key() == "*" || it.key() == "." ||
                it.key().find_first_of(" \t\r\n") != std::string::npos) {
                sink.err(at, "'" + it.key() + "' cannot be a value name",
                         "A name has no spaces, is not only digits and is not \"*\", \".\" or something starting with "
                         "\"!\".");
                continue;
            }
            if (!whole_in(it.value(), 1, kMaxCellValue, n)) {
                sink.err(at, "the value of '" + it.key() + "' must be a whole number from 1 to 65535, got " +
                                 brief(it.value()));
                continue;
            }
            auto found = out.values.find(it.key());
            if (found != out.values.end() && found->second != int(n)) {
                sink.err(at,
                         "'" + it.key() + "' is " + std::to_string(n) + " here but " + std::to_string(found->second) +
                             " in the values the caller gave (the Tilemap's rules.values)",
                         "Use the same number, or drop the name from the document.");
                continue;
            }
            out.values[it.key()] = int(n);
        }
    }

    void parse_rules() {
        if (!doc.contains("rules")) {
            sink.err("/rules", "the document has no \"rules\"",
                     "Add \"rules\": {\"grow\": {\"from\": [\"water .\"], \"to\": [\"water water\"]}}.");
            return;
        }
        const Json& rules = doc["rules"];
        if (!rules.is_object() || rules.empty()) {
            sink.err("/rules",
                     "rules must be an object with at least one rule {\"name\": {from, to}}, got " + brief(rules));
            return;
        }
        if (rules.size() > std::size_t(kMaxRewriteRules)) {
            sink.err("/rules", "the document has " + std::to_string(rules.size()) + " rules; the limit is " +
                                   std::to_string(kMaxRewriteRules));
            return;
        }
        for (auto it = rules.begin(); it != rules.end(); ++it) {
            const std::string at = "/rules/" + escape_pointer(it.key());
            RewriteRule rule;
            rule.name = it.key();
            rule.pointer = at;
            const Json& e = it.value();
            const int index = int(out.rules.size());
            ruleIndex[rule.name] = index;
            ruleNames.push_back(rule.name);
            bool ok = true;
            if (rule.name.empty()) {
                sink.err(at, "a rule has an empty name", "Name it: \"grow\", \"branch\"...");
                ok = false;
            }
            if (!e.is_object()) {
                sink.err(at, "rule '" + rule.name + "' must be an object {\"from\", \"to\"}, got " + brief(e));
                out.rules.push_back(std::move(rule));
                continue;
            }
            unknown_keys(e, {"from", "to", "weight", "rotate", "mirror", "doc"}, at, "rule '" + rule.name + "'", sink);
            if (e.contains("weight")) {
                std::int64_t w = 0;
                if (!whole_in(e["weight"], 1, kMaxRewriteWeight, w)) {
                    sink.err(at + "/weight", "weight must be a whole number from 1 to " +
                                                 std::to_string(kMaxRewriteWeight) + ", got " + brief(e["weight"]));
                    ok = false;
                } else {
                    rule.weight = int(w);
                }
            }
            for (const char* key : {"rotate", "mirror"}) {
                if (!e.contains(key)) continue;
                if (!e[key].is_boolean()) {
                    sink.err(at + "/" + key, std::string(key) + " must be true or false, got " + brief(e[key]));
                    ok = false;
                } else {
                    (key[0] == 'r' ? rule.rotate : rule.mirror) = e[key].get<bool>();
                }
            }
            Rows from, to;
            for (const char* key : {"from", "to"}) {
                if (!e.contains(key)) {
                    sink.err(at + "/" + key, "rule '" + rule.name + "' has no \"" + key + "\"",
                             "Add rows of tokens: \"from\": [\"water .\"], \"to\": [\"water water\"].");
                    ok = false;
                    continue;
                }
                Rows r = read_rows(e[key], at + "/" + key, key, sink);
                if (!r.ok) ok = false;
                (key[0] == 'f' ? from : to) = std::move(r);
            }
            RewriteVariant base;
            if (from.ok && to.ok && (from.w != to.w || from.h != to.h)) {
                sink.err(at + "/to",
                         "rule '" + rule.name + "': from is " + std::to_string(from.w) + " x " +
                             std::to_string(from.h) + " cells but to is " + std::to_string(to.w) + " x " +
                             std::to_string(to.h),
                         "`to` replaces the matched block cell by cell, so it has the same rows and tokens per row as "
                         "`from`.");
                ok = false;
            }
            if (from.ok) {
                base.w = from.w;
                base.h = from.h;
                base.from.assign(from.tokens.size(), PatternToken{});
                for (std::size_t i = 0; i < from.tokens.size(); ++i) {
                    std::string hint;
                    const std::string problem = parse_from_token(from.tokens[i], out.values, base.from[i], hint);
                    if (problem.empty()) continue;
                    const std::size_t row = i / std::size_t(from.w);
                    sink.err(at + "/from/" + std::to_string(row),
                             "rule '" + rule.name + "' from row " + std::to_string(row) + ", token " +
                                 std::to_string(i % std::size_t(from.w)) + ": " + problem,
                             hint);
                    ok = false;
                }
            }
            if (to.ok) {
                base.to.assign(to.tokens.size(), -1);
                for (std::size_t i = 0; i < to.tokens.size(); ++i) {
                    std::string hint;
                    const std::string problem = parse_to_token(to.tokens[i], out.values, base.to[i], hint);
                    if (problem.empty()) continue;
                    const std::size_t row = i / std::size_t(to.w);
                    sink.err(at + "/to/" + std::to_string(row),
                             "rule '" + rule.name + "' to row " + std::to_string(row) + ", token " +
                                 std::to_string(i % std::size_t(to.w)) + ": " + problem,
                             hint);
                    ok = false;
                }
            }
            if (ok) build_variants(rule, std::move(base));
            out.rules.push_back(std::move(rule));
        }
    }

    // A rule name -> its index, or -1 after reporting it.
    int rule_ref(const Json& v, const std::string& at) {
        if (!v.is_string()) {
            sink.err(at, "a rule name must be a string, got " + brief(v));
            return -1;
        }
        const std::string& name = v.get_ref<const std::string&>();
        auto it = ruleIndex.find(name);
        if (it == ruleIndex.end()) {
            sink.err(at, "unknown rule '" + name + "'",
                     ruleNames.empty() ? "Define it in \"rules\" first." : did_you_mean(name, ruleNames));
            return -1;
        }
        return it->second;
    }

    // Parses one step; returns its node index or -1 (the problem is reported).
    int parse_step(const Json& v, const std::string& at, int depth) {
        if (++steps > kMaxRewriteSteps) {
            if (!stepsReported)
                sink.err(at, "the program has more than " + std::to_string(kMaxRewriteSteps) + " steps",
                         "Use `times` or a `loop` instead of repeating a step.");
            stepsReported = true;
            return -1;
        }
        if (depth > kMaxRewriteDepth) {
            sink.err(at, "steps are nested deeper than " + std::to_string(kMaxRewriteDepth) + " levels",
                     "Flatten the program: a `sequence` inside a `sequence` adds nothing.");
            return -1;
        }
        if (!v.is_object()) {
            sink.err(at, "a step must be an object like {\"apply\": \"rule\", \"times\": 3}, got " + brief(v),
                     "A step has one of: apply, applyAll, sequence, loop, choice.");
            return -1;
        }
        static const std::vector<std::string> kMain = {"apply", "applyAll", "sequence", "loop", "choice"};
        std::vector<std::string> present;
        for (const std::string& k : kMain)
            if (v.contains(k)) present.push_back(k);
        if (present.size() != 1) {
            if (present.empty()) {
                std::string hint = "A step has one of: apply, applyAll, sequence, loop, choice.";
                for (auto it = v.begin(); it != v.end(); ++it) {
                    const std::string s = did_you_mean(it.key(), kMain);
                    if (!s.empty()) {
                        hint = s;
                        break;
                    }
                }
                sink.err(at, "this step does nothing: it has none of apply, applyAll, sequence, loop or choice", hint);
            } else {
                sink.err(at, "a step does one thing, but this one has " + present[0] + " and " + present[1],
                         "Put each in its own step, in a `sequence` if they go together.");
            }
            return -1;
        }
        const std::string& kind = present[0];
        std::vector<std::string> allowed = {kind};
        if (kind == "apply") allowed = {"apply", "times", "until", "max"};
        unknown_keys(v, allowed, at, "a `" + kind + "` step", sink);

        const int index = int(out.nodes.size());
        out.nodes.emplace_back();
        out.nodes[index].pointer = at;

        if (kind == "apply" || kind == "applyAll") {
            RewriteNode node;
            node.pointer = at;
            node.kind = kind == "apply" ? RewriteNodeKind::Apply : RewriteNodeKind::ApplyAll;
            const Json& ref = v[kind];
            const std::string refAt = at + "/" + kind;
            bool ok = true;
            if (kind == "apply" && ref.is_array()) {
                node.listForm = true;
                if (ref.empty() || ref.size() > std::size_t(kMaxRewriteList)) {
                    sink.err(refAt, "the list of rules must have 1 to " + std::to_string(kMaxRewriteList) +
                                        " names, got " + brief(ref));
                    ok = false;
                } else {
                    for (std::size_t j = 0; j < ref.size(); ++j) {
                        const int r = rule_ref(ref[j], refAt + "/" + std::to_string(j));
                        if (r < 0)
                            ok = false;
                        else
                            node.rules.push_back(r);
                    }
                }
            } else {
                const int r = rule_ref(ref, refAt);
                if (r < 0)
                    ok = false;
                else
                    node.rules.push_back(r);
            }
            if (kind == "apply") {
                const bool hasTimes = v.contains("times"), hasUntil = v.contains("until");
                if (hasTimes && hasUntil) {
                    sink.err(at + "/until", "an apply step has `times` or `until`, not both",
                             "Use \"times\": N for N rewrites, or \"until\": \"noMatch\" with \"max\".");
                    ok = false;
                } else if (!hasTimes && !hasUntil) {
                    sink.err(at, "an apply step needs `times` (a number of rewrites) or `until`",
                             "Example: {\"apply\": \"grow\", \"times\": 10} or {\"apply\": \"grow\", \"until\": "
                             "\"noMatch\", \"max\": 200}.");
                    ok = false;
                } else if (hasTimes) {
                    std::int64_t n = 0;
                    if (v.contains("max")) {
                        sink.err(at + "/max", "`max` goes with \"until\": \"noMatch\", not with `times`",
                                 "Remove `max`, or use \"until\" instead of `times`.");
                        ok = false;
                    }
                    if (!whole_in(v["times"], 1, kMaxRewriteRepeat, n)) {
                        sink.err(at + "/times", "times must be a whole number from 1 to " +
                                                    std::to_string(kMaxRewriteRepeat) + ", got " + brief(v["times"]));
                        ok = false;
                    } else {
                        node.times = int(n);
                    }
                } else {
                    std::int64_t n = 0;
                    if (!v["until"].is_string() || v["until"].get_ref<const std::string&>() != "noMatch") {
                        sink.err(at + "/until", "until must be \"noMatch\", got " + brief(v["until"]),
                                 "\"until\": \"noMatch\" repeats the step until no rule of it has a match.");
                        ok = false;
                    }
                    if (!v.contains("max")) {
                        sink.err(at + "/max", "an `until` step needs `max`, the most rewrites it may do",
                                 "Add \"max\": 200 (1 to " + std::to_string(kMaxRewriteRepeat) +
                                     "): it stops a rule that keeps matching its own result.");
                        ok = false;
                    } else if (!whole_in(v["max"], 1, kMaxRewriteRepeat, n)) {
                        sink.err(at + "/max", "max must be a whole number from 1 to " +
                                                  std::to_string(kMaxRewriteRepeat) + ", got " + brief(v["max"]));
                        ok = false;
                    } else {
                        node.times = int(n);
                    }
                    node.untilNoMatch = true;
                }
            }
            if (!ok) return -1;
            out.nodes[index] = std::move(node);
            return index;
        }

        RewriteNode node;
        node.pointer = at;
        const Json& body = v[kind];
        const std::string bodyAt = at + "/" + kind;
        bool ok = true;
        if (kind == "sequence") {
            node.kind = RewriteNodeKind::Sequence;
            ok = parse_children(body, bodyAt, depth, node);
        } else if (kind == "loop") {
            node.kind = RewriteNodeKind::Loop;
            if (!body.is_object()) {
                sink.err(bodyAt, "loop must be an object {\"steps\": [...], \"times\": N}, got " + brief(body));
                ok = false;
            } else {
                unknown_keys(body, {"steps", "times"}, bodyAt, "a loop", sink);
                std::int64_t n = 0;
                if (!body.contains("times") || !whole_in(body["times"], 1, kMaxRewriteRepeat, n)) {
                    sink.err(bodyAt + "/times",
                             "loop times must be a whole number from 1 to " + std::to_string(kMaxRewriteRepeat) +
                                 (body.contains("times") ? ", got " + brief(body["times"]) : " (it is missing)"));
                    ok = false;
                } else {
                    node.times = int(n);
                }
                if (!body.contains("steps")) {
                    sink.err(bodyAt + "/steps", "a loop needs \"steps\", the steps it repeats");
                    ok = false;
                } else if (!parse_children(body["steps"], bodyAt + "/steps", depth, node)) {
                    ok = false;
                }
            }
        } else {
            node.kind = RewriteNodeKind::Choice;
            if (!body.is_array() || body.empty() || body.size() > std::size_t(kMaxRewriteList)) {
                sink.err(bodyAt, "choice must be an array of 1 to " + std::to_string(kMaxRewriteList) +
                                     " entries {\"weight\": w, \"step\": {...}}, got " + brief(body));
                ok = false;
            } else {
                for (std::size_t i = 0; i < body.size(); ++i) {
                    const std::string at2 = bodyAt + "/" + std::to_string(i);
                    const Json& e = body[i];
                    if (!e.is_object()) {
                        sink.err(at2,
                                 "a choice entry must be an object {\"weight\": w, \"step\": {...}}, got " + brief(e));
                        ok = false;
                        continue;
                    }
                    unknown_keys(e, {"weight", "step"}, at2, "a choice entry", sink);
                    std::int64_t w = 1;
                    if (e.contains("weight") && !whole_in(e["weight"], 1, kMaxRewriteWeight, w)) {
                        sink.err(at2 + "/weight", "weight must be a whole number from 1 to " +
                                                      std::to_string(kMaxRewriteWeight) + ", got " +
                                                      brief(e["weight"]));
                        ok = false;
                    }
                    if (!e.contains("step")) {
                        sink.err(at2 + "/step", "a choice entry needs a \"step\"");
                        ok = false;
                        continue;
                    }
                    const int c = parse_step(e["step"], at2 + "/step", depth + 1);
                    if (c < 0) {
                        ok = false;
                        continue;
                    }
                    node.children.push_back(c);
                    node.weights.push_back(int(w));
                }
            }
        }
        if (!ok) return -1;
        out.nodes[index] = std::move(node);
        return index;
    }

    bool parse_children(const Json& list, const std::string& at, int depth, RewriteNode& node) {
        if (!list.is_array() || list.empty()) {
            sink.err(at, "expected a non-empty array of steps, got " + brief(list));
            return false;
        }
        if (list.size() > std::size_t(kMaxRewriteSteps)) {
            sink.err(at, "this list has " + std::to_string(list.size()) + " steps; the program may have " +
                             std::to_string(kMaxRewriteSteps) + " in all");
            return false;
        }
        bool ok = true;
        for (std::size_t i = 0; i < list.size(); ++i) {
            const int c = parse_step(list[i], at + "/" + std::to_string(i), depth + 1);
            if (c < 0)
                ok = false;
            else
                node.children.push_back(c);
        }
        return ok;
    }

    void parse_program() {
        if (!doc.contains("program")) {
            sink.err("/program", "the document has no \"program\"",
                     "Add \"program\": [{\"apply\": \"grow\", \"times\": 10}].");
            return;
        }
        RewriteNode root;
        root.kind = RewriteNodeKind::Sequence;
        root.pointer = "/program";
        out.nodes.clear();
        out.nodes.emplace_back();
        const Json& list = doc["program"];
        if (list.is_array() && list.empty()) {
            sink.err("/program", "the program is empty: it has no steps",
                     "Add a step, e.g. {\"apply\": \"grow\", \"times\": 10}.");
            return;
        }
        if (!parse_children(list, "/program", 0, root)) return;
        out.nodes[0] = std::move(root);
    }
};

void parse_all(const Json& doc, const std::map<std::string, int>& values, RewriteProgram& program, Sink& sink) {
    if (!doc.is_object()) {
        sink.err("", "a rewrite document must be an object {\"rules\": {...}, \"program\": [...]}, got " + brief(doc));
        return;
    }
    unknown_keys(doc, {"$schema", "format", "doc", "values", "rules", "program"}, "", "the document", sink);
    if (doc.contains("format") &&
        !(doc["format"].is_string() && doc["format"].get<std::string>() == "factoria.rewrite/1"))
        sink.err("/format", "format must be \"factoria.rewrite/1\", got " + brief(doc["format"]));
    Parser p{doc, sink, program, {}, {}, 0, false};
    p.parse_values(values);
    p.parse_rules();
    p.parse_program();
}

}  // namespace

Result<RewriteProgram> parse_rewrite(const Json& doc, const std::map<std::string, int>& values) {
    RewriteProgram program;
    Sink sink;
    parse_all(doc, values, program, sink);
    if (sink.errors == 0) return program;
    const std::vector<TilemapIssue> issues = sink.finish();
    const auto it = std::find_if(issues.begin(), issues.end(), [](const TilemapIssue& i) { return i.error; });
    const TilemapIssue& first = it != issues.end() ? *it : issues.front();
    std::string message = first.pointer.empty() ? first.message : first.pointer + ": " + first.message;
    if (sink.errors > 1)
        message += " (and " + std::to_string(sink.errors - 1) + " more problem" + (sink.errors > 2 ? "s" : "") +
                   " in the rewrite document)";
    return make_error(message, first.hint);
}

std::vector<TilemapIssue> rewrite_issues(const Json& doc, const std::map<std::string, int>& values) {
    RewriteProgram program;
    Sink sink;
    parse_all(doc, values, program, sink);
    return sink.finish();
}

// ---- the never-match analysis ----------------------------------------------------------------------------------------

namespace {

using Alphabet = std::set<int>;

// What `from` asks that the alphabet cannot give: true when every token can be met.
bool needs_met(const PatternToken& t, const Alphabet& a) {
    switch (t.kind) {
        case PatternTokenKind::Any: return true;
        case PatternTokenKind::Empty: return a.count(0) != 0;
        case PatternTokenKind::NotEmpty: return std::any_of(a.begin(), a.end(), [](int v) { return v != 0; });
        case PatternTokenKind::Is: return a.count(t.value) != 0;
        case PatternTokenKind::IsNot: return std::any_of(a.begin(), a.end(), [&](int v) { return v != t.value; });
    }
    return true;
}

const PatternToken* first_unmet(const RewriteRule& r, const Alphabet& a) {
    for (const PatternToken& t : r.variants[0].from)
        if (!needs_met(t, a)) return &t;
    return nullptr;
}

void produce(const RewriteRule& r, Alphabet& a) {
    for (const RewriteVariant& v : r.variants)
        for (int t : v.to)
            if (t >= 0) a.insert(t);
}

struct Analysis {
    const RewriteProgram& prog;
    std::vector<TilemapIssue> issues;

    std::string value_name(int v) const {
        for (const auto& kv : prog.values)
            if (kv.second == v) return kv.first;
        return std::to_string(v);
    }

    void collect_rules(int ni, std::set<int>& out) const {
        const RewriteNode& n = prog.nodes[std::size_t(ni)];
        for (int r : n.rules) out.insert(r);
        for (int c : n.children) collect_rules(c, out);
    }

    // The values the rules of `set` can write, starting from `a`: the closure of the rules that can match.
    void close(const std::set<int>& set, Alphabet& a) const {
        for (bool grew = true; grew;) {
            grew = false;
            for (int r : set) {
                const RewriteRule& rule = prog.rules[std::size_t(r)];
                if (rule.variants.empty() || first_unmet(rule, a)) continue;
                const std::size_t before = a.size();
                produce(rule, a);
                if (a.size() != before) grew = true;
            }
        }
    }

    void report(const RewriteNode& n, std::size_t j, const RewriteRule& rule, const PatternToken& tok) {
        std::string need, producers;
        std::vector<std::string> writers;
        auto writes = [&](const RewriteRule& other) {
            for (const RewriteVariant& v : other.variants)
                for (int t : v.to) {
                    if (t < 0) continue;
                    switch (tok.kind) {
                        case PatternTokenKind::Empty:
                            if (t == 0) return true;
                            break;
                        case PatternTokenKind::NotEmpty:
                            if (t != 0) return true;
                            break;
                        case PatternTokenKind::Is:
                            if (t == tok.value) return true;
                            break;
                        case PatternTokenKind::IsNot:
                            if (t != tok.value) return true;
                            break;
                        case PatternTokenKind::Any: break;
                    }
                }
            return false;
        };
        switch (tok.kind) {
            case PatternTokenKind::Empty: need = "an empty cell (\".\")"; break;
            case PatternTokenKind::NotEmpty: need = "a non-empty cell (\"!.\")"; break;
            case PatternTokenKind::Is: need = "'" + value_name(tok.value) + "'"; break;
            case PatternTokenKind::IsNot: need = "a cell that is not '" + value_name(tok.value) + "'"; break;
            case PatternTokenKind::Any: break;
        }
        for (const RewriteRule& other : prog.rules)
            if (writes(other)) writers.push_back(other.name);
        std::string hint = "The pattern needs " + need +
                           ", which the grid does not have where this step runs and no rule that "
                           "runs before it writes. ";
        if (writers.empty()) {
            hint += "No rule of the document writes it: add it to the starting grid or to the `to` of a rule.";
        } else {
            hint += "Rules that write it: ";
            for (std::size_t i = 0; i < writers.size() && i < 8; ++i) hint += (i ? ", " : "") + writers[i];
            hint += ". Run one of them in an earlier step, or put the token in the starting grid.";
        }
        std::string pointer = n.pointer + "/" + (n.kind == RewriteNodeKind::ApplyAll ? "applyAll" : "apply");
        if (n.listForm) pointer += "/" + std::to_string(j);
        issues.push_back({false, pointer, "rule '" + rule.name + "' can never match: its `from` needs " + need, hint});
    }

    // Walks node `ni` in program order; `a` is the alphabet before it and, after, the one that can exist.
    // `quiet`: only update `a`, report nothing.
    void walk(int ni, Alphabet& a, bool quiet) {
        const RewriteNode& n = prog.nodes[std::size_t(ni)];
        switch (n.kind) {
            case RewriteNodeKind::Apply:
            case RewriteNodeKind::ApplyAll: {
                std::set<int> set(n.rules.begin(), n.rules.end());
                const bool repeats = n.kind == RewriteNodeKind::Apply && (n.times > 1 || n.untilNoMatch);
                if (repeats) close(set, a);
                for (std::size_t j = 0; j < n.rules.size(); ++j) {
                    const RewriteRule& rule = prog.rules[std::size_t(n.rules[j])];
                    if (rule.variants.empty()) continue;
                    if (const PatternToken* t = first_unmet(rule, a)) {
                        if (!quiet) report(n, j, rule, *t);
                    }
                }
                if (!repeats) {
                    Alphabet before = a;
                    for (int r : n.rules) {
                        const RewriteRule& rule = prog.rules[std::size_t(r)];
                        if (!rule.variants.empty() && !first_unmet(rule, before)) produce(rule, a);
                    }
                }
                break;
            }
            case RewriteNodeKind::Sequence:
                for (int c : n.children) walk(c, a, quiet);
                break;
            case RewriteNodeKind::Loop: {
                if (n.times > 1) {
                    std::set<int> set;
                    collect_rules(ni, set);
                    close(set, a);
                }
                for (int c : n.children) walk(c, a, quiet);
                break;
            }
            case RewriteNodeKind::Choice: {
                Alphabet merged = a;
                for (int c : n.children) {
                    Alphabet branch = a;
                    walk(c, branch, quiet);
                    merged.insert(branch.begin(), branch.end());
                }
                a = std::move(merged);
                break;
            }
        }
    }
};

}  // namespace

std::vector<TilemapIssue> rewrite_never_match_issues(const RewriteProgram& program, std::span<const int> startCells) {
    if (program.nodes.empty()) return {};
    Analysis an{program, {}};
    Alphabet a(startCells.begin(), startCells.end());
    an.walk(0, a, false);
    return std::move(an.issues);
}

// ---- the engine ------------------------------------------------------------------------------------------------------

RewriteRun::RewriteRun(const RewriteProgram& program, RewriteGrid grid, std::uint64_t seed, std::uint64_t maxWork)
    : program_(&program), grid_(std::move(grid)), rng_(seed), maxWork_(maxWork) {
    ruleRewrites_.assign(program.rules.size(), 0);
    const std::int64_t cells = std::int64_t(grid_.width) * std::int64_t(grid_.height);
    if (grid_.width <= 0 || grid_.height <= 0 || cells > kMaxRewriteGridCells ||
        std::int64_t(grid_.cells.size()) != cells) {
        error_ = Error{"the grid is " + std::to_string(grid_.width) + " x " + std::to_string(grid_.height) + " with " +
                           std::to_string(grid_.cells.size()) + " cells",
                       "A grid has width * height cells (1 to " + std::to_string(kMaxRewriteGridCells) +
                           " of them), row-major."};
        return;
    }
    for (int c : grid_.cells)
        if (c < 0 || c > kMaxCellValue) {
            error_ = Error{"the grid holds the value " + std::to_string(c), "Cell values are 0..65535."};
            return;
        }
    if (program.nodes.empty()) {
        error_ = Error{"the program is empty", "Parse a document with parse_rewrite() first."};
        return;
    }
    Frame f;
    f.node = 0;
    stack_.push_back(std::move(f));
}

std::string RewriteRun::step_pointer(const RewriteNode& node) {
    if (node.kind == RewriteNodeKind::Apply) return node.pointer + "/apply";
    if (node.kind == RewriteNodeKind::ApplyAll) return node.pointer + "/applyAll";
    return node.pointer;
}

bool RewriteRun::fail_work(const RewriteNode& node, int rule) {
    const std::string where = rule >= 0 ? " while it ran rule '" + program_->rules[std::size_t(rule)].name + "'" : "";
    error_ = Error{step_pointer(node) + ": the work limit of " + std::to_string(maxWork_) +
                       " cell tests was reached after " + std::to_string(rewrites_) + " rewrites" + where,
                   "The grid is large for this program, or a step repeats too much: lower `times` / `max` / the loops, "
                   "use a smaller grid, or raise the limit."};
    stack_.clear();
    return false;
}

void RewriteRun::note(const std::string& pointer, const std::string& message) {
    for (RewriteNote& n : notes_)
        if (n.pointer == pointer && n.message == message) {
            ++n.times;
            return;
        }
    if (notes_.size() < std::size_t(kMaxRewriteNotes)) notes_.push_back({pointer, message, 1});
}

bool RewriteRun::matches_at(const RewriteVariant& v, int x, int y) const {
    for (int ty = 0; ty < v.h; ++ty) {
        const int* row = &grid_.cells[std::size_t(y + ty) * std::size_t(grid_.width) + std::size_t(x)];
        const PatternToken* pat = &v.from[std::size_t(ty) * std::size_t(v.w)];
        for (int tx = 0; tx < v.w; ++tx) {
            const PatternToken& t = pat[tx];
            const int c = row[tx];
            switch (t.kind) {
                case PatternTokenKind::Any: break;
                case PatternTokenKind::Empty:
                    if (c != 0) return false;
                    break;
                case PatternTokenKind::NotEmpty:
                    if (c == 0) return false;
                    break;
                case PatternTokenKind::Is:
                    if (c != t.value) return false;
                    break;
                case PatternTokenKind::IsNot:
                    if (c == t.value) return false;
                    break;
            }
        }
    }
    return true;
}

template <class F>
bool RewriteRun::scan(int rule, F&& visit) {
    const RewriteRule& r = program_->rules[std::size_t(rule)];
    for (std::size_t vi = 0; vi < r.variants.size(); ++vi) {
        const RewriteVariant& v = r.variants[vi];
        // A row of positions costs what testing every cell of the pattern at each of them costs (an upper bound: a test stops at
        // its first cell that does not fit), so `maxWork` bounds the time of a full scan, whatever the size of the pattern.
        const std::uint64_t perPosition = std::uint64_t(v.w) * std::uint64_t(v.h);
        for (int y = 0; y + v.h <= grid_.height; ++y) {
            if (v.w > grid_.width) break;
            work_ += std::uint64_t(grid_.width - v.w + 1) * perPosition;
            if (work_ > maxWork_) return false;
            for (int x = 0; x + v.w <= grid_.width; ++x)
                if (matches_at(v, x, y) && visit(int(vi), x, y)) return true;
        }
    }
    return true;
}

void RewriteRun::apply_at(int rule, int variant, int x, int y) {
    const RewriteVariant& v = program_->rules[std::size_t(rule)].variants[std::size_t(variant)];
    for (int ty = 0; ty < v.h; ++ty)
        for (int tx = 0; tx < v.w; ++tx) {
            const int t = v.to[std::size_t(ty) * std::size_t(v.w) + std::size_t(tx)];
            if (t >= 0) grid_.cells[std::size_t(y + ty) * std::size_t(grid_.width) + std::size_t(x + tx)] = t;
        }
    ++rewrites_;
    ++ruleRewrites_[std::size_t(rule)];
    last_ = {rule, variant, x, y, v.w, v.h};
}

RewriteRun::Outcome RewriteRun::step_apply(const RewriteNode& node) {
    Frame& f = stack_.back();
    const std::string at = step_pointer(node);
    if (f.count >= std::uint64_t(node.times)) {
        if (node.untilNoMatch) {
            bool any = false;
            for (int r : node.rules) {
                bool found = false;
                if (!scan(r, [&](int, int, int) {
                        found = true;
                        return true;
                    })) {
                    fail_work(node, r);
                    return Outcome::Failed;
                }
                if (found) any = true;
            }
            if (any) note(at, "stopped at max " + std::to_string(node.times) + " with matches left");
        }
        stack_.pop_back();
        return Outcome::Continue;
    }
    counts_.assign(node.rules.size(), 0);
    for (std::size_t i = 0; i < node.rules.size(); ++i) {
        std::uint64_t n = 0;
        if (!scan(node.rules[i], [&](int, int, int) {
                ++n;
                return false;
            })) {
            fail_work(node, node.rules[i]);
            return Outcome::Failed;
        }
        counts_[i] = n;
    }
    std::int64_t total = 0;
    for (std::size_t i = 0; i < node.rules.size(); ++i)
        if (counts_[i] > 0) total += program_->rules[std::size_t(node.rules[i])].weight;
    if (total == 0) {
        if (f.done == 0) note(at, "found no match, so it changed nothing");
        stack_.pop_back();
        return Outcome::Continue;
    }
    std::size_t pick = 0;
    if (node.rules.size() == 1) {
        pick = 0;
    } else {
        std::int64_t roll = std::int64_t(rng_.next_u32() % std::uint64_t(total));
        for (std::size_t i = 0; i < node.rules.size(); ++i) {
            if (counts_[i] == 0) continue;
            roll -= program_->rules[std::size_t(node.rules[i])].weight;
            if (roll < 0) {
                pick = i;
                break;
            }
        }
    }
    const std::uint64_t k = counts_[pick] > 1 ? rng_.next_u32() % counts_[pick] : 0;
    std::uint64_t seen = 0;
    int fv = 0, fx = 0, fy = 0;
    const int rule = node.rules[pick];
    if (!scan(rule, [&](int v, int x, int y) {
            if (seen++ != k) return false;
            fv = v;
            fx = x;
            fy = y;
            return true;
        })) {
        fail_work(node, rule);
        return Outcome::Failed;
    }
    apply_at(rule, fv, fx, fy);
    ++f.count;
    ++f.done;
    return Outcome::Rewrote;
}

RewriteRun::Outcome RewriteRun::step_apply_all(const RewriteNode& node) {
    Frame& f = stack_.back();
    const std::string at = step_pointer(node);
    if (!f.started) {
        f.started = true;
        const std::size_t cells = grid_.cells.size();
        f.order.resize(cells);
        for (std::size_t i = 0; i < cells; ++i) f.order[i] = std::uint32_t(i);
        for (std::size_t i = cells; i > 1; --i) std::swap(f.order[i - 1], f.order[rng_.next_u32() % i]);
        f.used.assign(cells, 0);
    }
    const int rule = node.rules[0];
    const RewriteRule& r = program_->rules[std::size_t(rule)];
    std::uint64_t variantCost = 0;  // the cell tests of trying every variant at one cell (an upper bound)
    for (const RewriteVariant& v : r.variants) variantCost += std::uint64_t(v.w) * std::uint64_t(v.h);
    while (f.count < f.order.size()) {
        const std::uint32_t cell = f.order[std::size_t(f.count++)];
        const int x = int(cell % std::uint32_t(grid_.width)), y = int(cell / std::uint32_t(grid_.width));
        work_ += variantCost;
        if (work_ > maxWork_) {
            fail_work(node, rule);
            return Outcome::Failed;
        }
        for (std::size_t vi = 0; vi < r.variants.size(); ++vi) {
            const RewriteVariant& v = r.variants[vi];
            if (x + v.w > grid_.width || y + v.h > grid_.height) continue;
            bool free = true;
            for (int ty = 0; ty < v.h && free; ++ty)
                for (int tx = 0; tx < v.w; ++tx)
                    if (f.used[std::size_t(y + ty) * std::size_t(grid_.width) + std::size_t(x + tx)]) {
                        free = false;
                        break;
                    }
            if (!free || !matches_at(v, x, y)) continue;
            for (int ty = 0; ty < v.h; ++ty)
                for (int tx = 0; tx < v.w; ++tx)
                    f.used[std::size_t(y + ty) * std::size_t(grid_.width) + std::size_t(x + tx)] = 1;
            apply_at(rule, int(vi), x, y);
            ++f.done;
            return Outcome::Rewrote;
        }
    }
    if (f.done == 0) note(at, "found no match, so it changed nothing");
    stack_.pop_back();
    return Outcome::Continue;
}

bool RewriteRun::step() {
    if (error_ || finished_) return false;
    for (;;) {
        if (stack_.empty()) {
            finished_ = true;
            return false;
        }
        const RewriteNode& n = program_->nodes[std::size_t(stack_.back().node)];
        if (++work_ > maxWork_) return fail_work(n, -1);
        switch (n.kind) {
            case RewriteNodeKind::Sequence: {
                Frame& f = stack_.back();
                if (f.pos < n.children.size()) {
                    Frame child;
                    child.node = n.children[f.pos++];
                    stack_.push_back(std::move(child));
                } else {
                    stack_.pop_back();
                }
                break;
            }
            case RewriteNodeKind::Loop: {
                Frame& f = stack_.back();
                if (f.count >= std::uint64_t(n.times)) {
                    stack_.pop_back();
                } else if (f.pos < n.children.size()) {
                    Frame child;
                    child.node = n.children[f.pos++];
                    stack_.push_back(std::move(child));
                } else {
                    f.pos = 0;
                    ++f.count;
                }
                break;
            }
            case RewriteNodeKind::Choice: {
                Frame& f = stack_.back();
                if (f.pos != 0) {
                    stack_.pop_back();
                    break;
                }
                f.pos = 1;
                std::uint64_t total = 0;
                for (int w : n.weights) total += std::uint64_t(w);
                std::uint64_t roll = rng_.next_u32() % total;
                std::size_t pick = 0;
                for (; pick + 1 < n.children.size(); ++pick) {
                    if (roll < std::uint64_t(n.weights[pick])) break;
                    roll -= std::uint64_t(n.weights[pick]);
                }
                Frame child;
                child.node = n.children[pick];
                stack_.push_back(std::move(child));
                break;
            }
            case RewriteNodeKind::Apply:
            case RewriteNodeKind::ApplyAll: {
                const Outcome o = n.kind == RewriteNodeKind::Apply ? step_apply(n) : step_apply_all(n);
                if (o == Outcome::Rewrote) return true;
                if (o == Outcome::Failed) return false;
                break;
            }
        }
    }
}

Result<RewriteResult> RewriteRun::run_all(int maxFrames) {
    maxFrames = std::clamp(maxFrames, 1, kMaxRewriteFrames);
    RewriteResult res;
    const std::size_t cap =
        maxFrames >= 2 ? std::size_t(maxFrames) : 0;  // frames kept while running (0: only the final)
    std::uint64_t stride = 1;
    if (error_) return *error_;
    // The snapshots are kept in memory, so their cells are capped (one more than `cap` exists for a moment).
    const std::uint64_t cells = std::uint64_t(grid_.cells.size());
    if (cap > 0 && (std::uint64_t(cap) + 1) * cells > std::uint64_t(kMaxRewriteFrameCells)) {
        const std::uint64_t fits = std::uint64_t(kMaxRewriteFrameCells) / cells;
        return Error{
            "keeping " + std::to_string(maxFrames) + " frames of a " + std::to_string(grid_.width) + " x " +
                std::to_string(grid_.height) + " grid would hold " + std::to_string((std::uint64_t(cap) + 1) * cells) +
                " cells; the limit is " + std::to_string(kMaxRewriteFrameCells),
            fits >= 3
                ? "Ask for at most " + std::to_string(fits - 1) + " frames, or for no snapshots (the final grid only)."
                : "Ask for no snapshots (the final grid only) or use a smaller grid."};
    }
    const std::uint64_t base = rewrites_;
    if (cap > 0) {
        res.frames.push_back(grid_);
        res.frameRewrite.push_back(rewrites_);
    }
    while (step()) {
        if (cap == 0 || (rewrites_ - base) % stride != 0) continue;
        res.frames.push_back(grid_);
        res.frameRewrite.push_back(rewrites_);
        if (res.frames.size() > cap) {
            std::size_t keep = 0;
            for (std::size_t i = 0; i < res.frames.size(); i += 2, ++keep) {
                if (keep != i) {
                    res.frames[keep] = std::move(res.frames[i]);
                    res.frameRewrite[keep] = res.frameRewrite[i];
                }
            }
            res.frames.resize(keep);
            res.frameRewrite.resize(keep);
            stride *= 2;
        }
    }
    if (error_) return *error_;
    if (res.frames.empty() || res.frameRewrite.back() != rewrites_) {
        if (cap > 0 && res.frames.size() >= cap) {  // no slot left: the final grid takes the place of the last one
            res.frames.back() = grid_;
            res.frameRewrite.back() = rewrites_;
        } else {
            res.frames.push_back(grid_);
            res.frameRewrite.push_back(rewrites_);
        }
    }
    res.grid = grid_;
    res.rewrites = rewrites_;
    res.ruleRewrites = ruleRewrites_;
    res.work = work_;
    res.notes = notes_;
    return res;
}

}  // namespace fa
