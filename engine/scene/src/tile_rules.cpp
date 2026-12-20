#include "fa/scene/tile_rules.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <set>

#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr int kMaxTileValue = kTileFlagMask | kTileIndexMask;
constexpr int kMaxPatternRowChars = 1024;  // a pattern row longer than this is refused before it is split
constexpr double kMaxFrameMs = 3600000.0;  // one hour: a frame longer than this is a typo
constexpr double kMaxShapeCoord = 1.0e6;   // tile pixels

// A short description of a value for a message: containers are counted, never printed (a hostile array of a million
// entries or a deeply nested one must not cost a dump).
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

// Collects the problems of one parse: the first kMaxTileRulesIssues errors and the first kMaxTileRulesIssues warnings are
// kept (each kind has its own quota, so 20 warnings never hide the first error), in the order they were found; the rest are
// only counted.
struct Sink {
    std::vector<TilemapIssue> issues;
    std::size_t total = 0;   // problems found, kept or not
    std::size_t errors = 0;  // of which errors
    std::size_t keptErrors = 0;
    void add(bool error, std::string pointer, std::string message, std::string hint) {
        ++total;
        if (error) ++errors;
        const std::size_t kept = error ? keptErrors : issues.size() - keptErrors;
        if (kept >= std::size_t(kMaxTileRulesIssues)) return;
        issues.push_back({error, std::move(pointer), std::move(message), std::move(hint)});
        if (error) ++keptErrors;
    }
    void err(std::string pointer, std::string message, std::string hint = {}) {
        add(true, std::move(pointer), std::move(message), std::move(hint));
    }
    void warn(std::string pointer, std::string message, std::string hint = {}) {
        add(false, std::move(pointer), std::move(message), std::move(hint));
    }
    // The list the caller returns: the kept problems and one line for the ones that were not kept.
    std::vector<TilemapIssue> finish() {
        if (total > issues.size())
            issues.push_back(
                {errors > keptErrors, "", "... and " + std::to_string(total - issues.size()) + " more problems", ""});
        return std::move(issues);
    }
};

// The Error of a failed parse: the first problem (pointer, message, hint) and how many errors there are in all.
template <class T>
Result<T> first_error(const std::vector<TilemapIssue>& issues, std::size_t errors, const char* what) {
    const auto it = std::find_if(issues.begin(), issues.end(), [](const TilemapIssue& i) { return i.error; });
    const TilemapIssue& first = it != issues.end() ? *it : issues.front();
    std::string message = first.pointer + ": " + first.message;
    if (errors > 1)
        message +=
            " (and " + std::to_string(errors - 1) + " more problem" + (errors > 2 ? "s" : "") + " in " + what + ")";
    return make_error(message, first.hint);
}

// A JSON number that is a whole number in [lo, hi]. 3.0 counts; 3.5, NaN, a string and a bool do not.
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
    if (!std::isfinite(d) || d != std::floor(d) || std::fabs(d) >= 9.0e18 || d < double(lo) || d > double(hi))
        return false;
    out = std::int64_t(d);
    return true;
}

bool finite_number(const Json& v, double& out) {
    if (!v.is_number()) return false;
    out = v.get<double>();
    return std::isfinite(out);
}

// "key": [a, b] with both whole numbers in [lo, hi]. Reports and returns false when it is not.
bool read_pair(const Json& v, const std::string& at, const char* what, std::int64_t lo, std::int64_t hi, int& a, int& b,
               const std::string& example, Sink& sink) {
    std::int64_t x = 0, y = 0;
    if (!v.is_array() || v.size() != 2 || !whole_in(v[0], lo, hi, x) || !whole_in(v[1], lo, hi, y)) {
        sink.err(at,
                 std::string(what) + " must be [x, y]: two whole numbers from " + std::to_string(lo) + " to " +
                     std::to_string(hi) + ", got " + brief(v),
                 "Example: " + example);
        return false;
    }
    a = int(x);
    b = int(y);
    return true;
}

void unknown_keys(const Json& obj, const std::vector<std::string>& known, const std::string& at,
                  const std::string& what, Sink& sink) {
    for (auto it = obj.begin(); it != obj.end(); ++it) {
        if (std::find(known.begin(), known.end(), it.key()) != known.end()) continue;
        sink.err(at + "/" + escape_pointer(it.key()), what + " has an unknown key '" + it.key() + "'",
                 did_you_mean(it.key(), known));
    }
}

bool all_digits(const std::string& s) {
    return !s.empty() && std::all_of(s.begin(), s.end(), [](char c) { return c >= '0' && c <= '9'; });
}

std::vector<std::string> value_names(const std::map<std::string, int>& values) {
    std::vector<std::string> names;
    names.reserve(values.size());
    for (const auto& kv : values) names.push_back(kv.first);
    return names;
}

// ---- rules ---------------------------------------------------------------------------------------------------------

// One token of a pattern row. Returns an empty string when it is fine, else what is wrong (the hint in `hint`).
std::string parse_token(const std::string& text, const std::map<std::string, int>& values, PatternToken& out,
                        std::string& hint, const char* valuesHome = "rules.values") {
    if (text == "*") {
        out = {PatternTokenKind::Any, 0};
        return {};
    }
    bool negate = false;
    std::string body = text;
    if (!body.empty() && body[0] == '!') {
        negate = true;
        body.erase(0, 1);
    }
    if (body.empty()) {
        hint = "\"!\" needs something after it: \"!wall\" (not wall), \"!.\" (not empty) or \"!3\".";
        return "the token \"!\" has nothing after the !";
    }
    if (body == ".") {
        out = {negate ? PatternTokenKind::NotEmpty : PatternTokenKind::Empty, 0};
        return {};
    }
    int value = -1;
    if (all_digits(body)) {
        if (body.size() > 5 || std::stoi(body) > kMaxLogicValue) {
            hint = "Logic values are 0..65535.";
            return "the logic value " + body + " is above " + std::to_string(kMaxLogicValue);
        }
        value = std::stoi(body);
    } else if (auto it = values.find(body); it != values.end()) {
        value = it->second;
    } else {
        const std::vector<std::string> names = value_names(values);
        hint = values.empty() ? std::string("Name the logic values in ") + valuesHome +
                                    ", e.g. \"values\": {\"wall\": 2}, or write the number. Tokens: a value name or "
                                    "number, \"*\" any, \"!x\" not x, \".\" empty, \"!.\" not empty."
                              : did_you_mean(body, names);
        return "unknown logic value '" + body + "'";
    }
    if (value == 0)
        out = {negate ? PatternTokenKind::NotEmpty : PatternTokenKind::Empty, 0};
    else
        out = {negate ? PatternTokenKind::IsNot : PatternTokenKind::Is, value};
    return {};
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

void parse_pattern(const Json& v, const std::string& at, const std::map<std::string, int>& values, TileRule& rule,
                   Sink& sink) {
    static const char* kExample =
        "\"pattern\": [\"* wall *\", \"* . *\", \"* * *\"] (3 rows of 3 tokens; the middle one "
        "is the cell being dressed).";
    if (!v.is_array()) {
        sink.err(at, "pattern must be an array of N strings of N space-separated tokens, got " + brief(v),
                 std::string("Example: ") + kExample);
        return;
    }
    const std::size_t n = v.size();
    if (n == 0 || n > std::size_t(kMaxPatternSize) || n % 2 == 0) {
        sink.err(at, "pattern has " + std::to_string(n) + " rows: it must be a square of N rows, N odd from 1 to 7",
                 "Use 1 (just the cell), 3, 5 or 7 rows of the same number of tokens. Example: " +
                     std::string(kExample));
        return;
    }
    rule.size = int(n);
    rule.pattern.assign(n * n, PatternToken{});
    bool ok = true;
    for (std::size_t r = 0; r < n; ++r) {
        const std::string rowAt = at + "/" + std::to_string(r);
        if (!v[r].is_string()) {
            sink.err(rowAt,
                     "pattern row " + std::to_string(r) + " must be a string of " + std::to_string(n) +
                         " space-separated tokens, got " + brief(v[r]),
                     std::string("Example: ") + kExample);
            ok = false;
            continue;
        }
        const std::string& row = v[r].get_ref<const std::string&>();
        if (row.size() > std::size_t(kMaxPatternRowChars)) {
            sink.err(rowAt,
                     "pattern row " + std::to_string(r) + " has " + std::to_string(row.size()) +
                         " characters: a row of " + std::to_string(n) + " tokens is much shorter",
                     "Write the tokens of one row separated by single spaces.");
            ok = false;
            continue;
        }
        const std::vector<std::string> tokens = split_tokens(row);
        if (tokens.size() != n) {
            sink.err(rowAt,
                     "pattern row " + std::to_string(r) + " has " + std::to_string(tokens.size()) +
                         " tokens but the pattern is " + std::to_string(n) + " x " + std::to_string(n),
                     "Every row has as many space-separated tokens as there are rows. Example: " +
                         std::string(kExample));
            ok = false;
            continue;
        }
        for (std::size_t c = 0; c < n; ++c) {
            std::string hint;
            PatternToken tok;
            const std::string problem = parse_token(tokens[c], values, tok, hint);
            if (!problem.empty()) {
                sink.err(rowAt, "pattern row " + std::to_string(r) + ", token " + std::to_string(c) + ": " + problem,
                         hint);
                ok = false;
                continue;
            }
            rule.pattern[r * n + c] = tok;
        }
    }
    if (!ok) rule.pattern.clear();
}

void parse_stamp(const Json& v, const std::string& at, TileRule& rule, Sink& sink) {
    static const char* kExample =
        "\"stamp\": {\"w\": 2, \"h\": 1, \"tiles\": [4, -1]} (-1 = leave that cell as it is).";
    if (!v.is_object()) {
        sink.err(at, "stamp must be an object {\"w\", \"h\", \"tiles\"}, got " + brief(v),
                 std::string("Example: ") + kExample);
        return;
    }
    unknown_keys(v, {"w", "h", "tiles"}, at, "stamp", sink);
    std::int64_t w = 0, h = 0;
    bool sizeOk = true;
    for (const char* key : {"w", "h"}) {
        std::int64_t& dst = key[0] == 'w' ? w : h;
        if (!v.contains(key) || !whole_in(v[key], 1, kMaxStampSize, dst)) {
            sink.err(at + "/" + key,
                     std::string("stamp ") + key + " must be a whole number from 1 to " +
                         std::to_string(kMaxStampSize) +
                         (v.contains(key) ? ", got " + brief(v[key]) : " (it is missing)"),
                     std::string("Example: ") + kExample);
            sizeOk = false;
        }
    }
    if (!v.contains("tiles") || !v["tiles"].is_array()) {
        sink.err(at + "/tiles",
                 "stamp tiles must be an array of w*h tile values (-1 = leave the cell), " +
                     (v.contains("tiles") ? "got " + brief(v["tiles"]) : std::string("it is missing")),
                 std::string("Example: ") + kExample);
        return;
    }
    const Json& tiles = v["tiles"];
    if (sizeOk && tiles.size() != std::size_t(w * h)) {
        sink.err(at + "/tiles",
                 "stamp tiles has " + std::to_string(tiles.size()) + " entries but w x h is " + std::to_string(w) +
                     " x " + std::to_string(h) + " = " + std::to_string(w * h),
                 "Give exactly w*h tiles, row-major, row 0 at the top.");
        return;
    }
    if (!sizeOk) return;
    std::vector<int> out;
    out.reserve(tiles.size());
    bool ok = true;
    for (std::size_t i = 0; i < tiles.size(); ++i) {
        std::int64_t t = 0;
        if (!whole_in(tiles[i], -1, kMaxTileValue, t)) {
            sink.err(at + "/tiles/" + std::to_string(i),
                     "stamp tile " + std::to_string(i) +
                         " must be a tile value (0 or more, flip bits allowed) or -1 to leave "
                         "the cell, got " +
                         brief(tiles[i]),
                     "Tile indices count from 0 in the tileset; -1 leaves the cell as it is.");
            ok = false;
            continue;
        }
        out.push_back(int(t));
    }
    if (!ok) return;
    rule.hasStamp = true;
    rule.stamp.w = int(w);
    rule.stamp.h = int(h);
    rule.stamp.tiles = std::move(out);
}

void parse_tiles(const Json& v, const std::string& at, TileRule& rule, Sink& sink) {
    if (!v.is_array() || v.empty()) {
        sink.err(at, "tiles must be a non-empty array of tile values, got " + brief(v),
                 "Example: \"tiles\": [12, 13] (one is picked per cell), or use \"stamp\" to write a block.");
        return;
    }
    if (v.size() > std::size_t(kMaxRuleCells)) {
        sink.err(at,
                 "tiles has " + std::to_string(v.size()) + " entries, more than the " + std::to_string(kMaxRuleCells) +
                     " a rule can hold",
                 "Split the rule into several rules.");
        return;
    }
    std::vector<int> out;
    out.reserve(v.size());
    bool ok = true;
    for (std::size_t i = 0; i < v.size(); ++i) {
        std::int64_t t = 0;
        if (!whole_in(v[i], 0, kMaxTileValue, t)) {
            sink.err(at + "/" + std::to_string(i),
                     "tile " + std::to_string(i) + " must be a tile value (0 or more, flip bits allowed), got " +
                         brief(v[i]),
                     "Tile indices count from 0 in the tileset (left-to-right, top-to-bottom); add 268435456 (flipX), "
                     "536870912 (flipY) and/or 1073741824 (transpose) to turn a tile.");
            ok = false;
            continue;
        }
        out.push_back(int(t));
    }
    if (ok) rule.tiles = std::move(out);
}

void parse_weights(const Json& v, const std::string& at, TileRule& rule, bool tilesOk, Sink& sink) {
    if (!v.is_array()) {
        sink.err(at, "weights must be an array of numbers, one per tile, got " + brief(v),
                 "Example: \"tiles\": [12, 13], \"weights\": [3, 1] (12 is picked three times as often as 13).");
        return;
    }
    if (tilesOk && v.size() != rule.tiles.size()) {
        sink.err(at,
                 "weights has " + std::to_string(v.size()) + " entries but tiles has " +
                     std::to_string(rule.tiles.size()),
                 "Give one weight per tile, in the same order.");
        return;
    }
    if (v.size() > std::size_t(kMaxRuleCells)) {
        sink.err(at, "weights has " + std::to_string(v.size()) + " entries, more than the " +
                         std::to_string(kMaxRuleCells) + " a rule can hold");
        return;
    }
    std::vector<double> out;
    out.reserve(v.size());
    double sum = 0.0;
    bool ok = true;
    for (std::size_t i = 0; i < v.size(); ++i) {
        double d = 0.0;
        if (!finite_number(v[i], d) || d < 0.0 || d > 1.0e9) {
            sink.err(at + "/" + std::to_string(i),
                     "weight " + std::to_string(i) + " must be a number from 0 to 1000000000, got " + brief(v[i]),
                     "A weight of 0 never picks that tile.");
            ok = false;
            continue;
        }
        sum += d;
        out.push_back(d);
    }
    if (!ok) return;
    if (!(sum > 0.0)) {
        sink.err(at, "the weights add up to 0, so no tile can be picked", "Give at least one tile a weight above 0.");
        return;
    }
    rule.weights = std::move(out);
}

void parse_rule(const Json& e, std::size_t index, const std::map<std::string, int>& values,
                std::set<std::string>& names, TileRule& rule, Sink& sink) {
    static const std::vector<std::string> kKeys = {"name",    "target", "pattern", "tiles",       "weights",
                                                   "stamp",   "anchor", "chance",  "seed",        "mirrorX",
                                                   "mirrorY", "offset", "every",   "everyOffset", "stop"};
    const std::string at = "/rules/rules/" + std::to_string(index);
    if (!e.is_object()) {
        sink.err(at, "rule " + std::to_string(index) + " must be an object, got " + brief(e),
                 "Example: {\"name\": \"wall top\", \"pattern\": [\"* wall *\"...], \"tiles\": [12]}.");
        return;
    }
    const std::string label = "rule " + std::to_string(index);
    unknown_keys(e, kKeys, at, label, sink);

    // name
    if (!e.contains("name") || !e["name"].is_string() || e["name"].get_ref<const std::string&>().empty()) {
        sink.err(at + "/name", label + " needs a \"name\" (a non-empty string)",
                 "The name is how checks and the editor point at the rule, e.g. \"wall top\".");
    } else {
        rule.name = e["name"].get<std::string>();
        if (!names.insert(rule.name).second)
            sink.err(at + "/name", "two rules are named '" + rule.name + "'",
                     "Names must be unique in a Tilemap: rename one of them.");
    }
    const std::string who = rule.name.empty() ? label : label + " ('" + rule.name + "')";

    // target
    if (e.contains("target")) {
        if (!e["target"].is_string())
            sink.err(
                at + "/target", "target must be a string, got " + brief(e["target"]),
                "\"\" writes this Tilemap's own tiles; otherwise give the NAME of a sibling or child Tilemap entity.");
        else
            rule.target = e["target"].get<std::string>();
    }

    // pattern
    if (!e.contains("pattern"))
        sink.err(at + "/pattern", who + " needs a \"pattern\"",
                 "Example: \"pattern\": [\"* wall *\", \"* . *\", \"* * *\"]: N rows of N tokens, N odd from 1 to 7.");
    else
        parse_pattern(e["pattern"], at + "/pattern", values, rule, sink);

    // tiles / stamp
    const bool hasStampKey = e.contains("stamp") && !e["stamp"].is_null();
    const bool hasTiles = e.contains("tiles");
    bool tilesOk = false;
    if (hasStampKey && hasTiles)
        sink.err(at + "/stamp", who + " has both \"tiles\" and \"stamp\"",
                 "Use \"tiles\" to write one tile per matched cell, or \"stamp\" to write a block; not both.");
    else if (!hasStampKey && !hasTiles)
        sink.err(at, who + " writes nothing: it needs \"tiles\" or \"stamp\"",
                 "Example: \"tiles\": [12, 13] or \"stamp\": {\"w\": 2, \"h\": 1, \"tiles\": [4, 5]}.");
    else if (hasTiles) {
        parse_tiles(e["tiles"], at + "/tiles", rule, sink);
        tilesOk = !rule.tiles.empty();
    } else {
        parse_stamp(e["stamp"], at + "/stamp", rule, sink);
    }

    // weights
    if (e.contains("weights")) {
        if (hasStampKey)
            sink.err(at + "/weights", "weights picks among \"tiles\"; " + who + " writes a stamp",
                     "Remove weights, or write \"tiles\" instead of \"stamp\".");
        else
            parse_weights(e["weights"], at + "/weights", rule, tilesOk, sink);
    }

    // anchor
    if (e.contains("anchor")) {
        int ax = 0, ay = 0;
        if (read_pair(e["anchor"], at + "/anchor", "anchor", -kMaxRuleOffset, kMaxRuleOffset, ax, ay,
                      "\"anchor\": [0, 0]", sink)) {
            if (rule.hasStamp) {
                if (ax < 0 || ay < 0 || ax >= rule.stamp.w || ay >= rule.stamp.h)
                    sink.err(at + "/anchor",
                             "anchor [" + std::to_string(ax) + ", " + std::to_string(ay) + "] lies outside the " +
                                 std::to_string(rule.stamp.w) + " x " + std::to_string(rule.stamp.h) + " stamp",
                             "The anchor is the cell of the stamp put on the matched cell: x from 0 to w - 1, y from 0 "
                             "to h - 1.");
                else {
                    rule.anchorX = ax;
                    rule.anchorY = ay;
                }
            } else if (!hasStampKey) {
                if (ax != 0 || ay != 0)
                    sink.warn(at + "/anchor", "anchor only matters with a \"stamp\"; " + who + " writes \"tiles\"",
                              "Remove it, or use offset to write somewhere else than the matched cell.");
            }
        }
    }

    // chance
    if (e.contains("chance")) {
        double c = 0.0;
        if (!finite_number(e["chance"], c) || c < 0.0 || c > 1.0)
            sink.err(at + "/chance", "chance must be a number from 0 to 1, got " + brief(e["chance"]),
                     "1 always applies (the default), 0.25 applies to about one cell in four, decided the same way "
                     "every time.");
        else
            rule.chance = c;
    }
    // seed
    if (e.contains("seed")) {
        std::int64_t s = 0;
        if (!whole_in(e["seed"], INT64_MIN, INT64_MAX, s))
            sink.err(
                at + "/seed", "seed must be a whole number, got " + brief(e["seed"]),
                "The seed changes which cells chance and the candidate tiles pick: the same seed gives the same map.");
        else
            rule.seed = s;
    }
    // booleans
    for (const char* key : {"mirrorX", "mirrorY", "stop"}) {
        if (!e.contains(key)) continue;
        if (!e[key].is_boolean()) {
            sink.err(at + "/" + key, std::string(key) + " must be true or false, got " + brief(e[key]), "");
            continue;
        }
        const bool b = e[key].get<bool>();
        if (key[0] == 's')
            rule.stop = b;
        else if (key[6] == 'X')
            rule.mirrorX = b;
        else
            rule.mirrorY = b;
    }
    // offset, every, everyOffset
    if (e.contains("offset"))
        read_pair(e["offset"], at + "/offset", "offset", -kMaxRuleOffset, kMaxRuleOffset, rule.offsetX, rule.offsetY,
                  "\"offset\": [0, -1] (write one cell up)", sink);
    if (e.contains("every"))
        read_pair(e["every"], at + "/every", "every", 1, kMaxRuleEvery, rule.everyX, rule.everyY,
                  "\"every\": [2, 2] (every second column and row)", sink);
    if (e.contains("everyOffset"))
        read_pair(e["everyOffset"], at + "/everyOffset", "everyOffset", -kMaxRuleEvery, kMaxRuleEvery,
                  rule.everyOffsetX, rule.everyOffsetY, "\"everyOffset\": [1, 0]", sink);
}

TileRules parse_rules_impl(const Json& rules, Sink& sink) {
    TileRules out;
    if (rules.is_null() || (rules.is_object() && rules.empty()) || (rules.is_array() && rules.empty())) return out;
    if (!rules.is_object()) {
        sink.err("/rules", "rules must be an object {\"values\", \"seed\", \"auto\", \"rules\"}, got " + brief(rules),
                 "Example: \"rules\": {\"values\": {\"wall\": 2}, \"rules\": [{\"name\": \"wall top\", \"pattern\": "
                 "[\"* wall *\"...], "
                 "\"tiles\": [12]}]}. Use {} for no rules.");
        return out;
    }
    static const std::vector<std::string> kKeys = {"values", "seed", "auto", "rules"};
    unknown_keys(rules, kKeys, "/rules", "rules", sink);

    // values
    if (rules.contains("values")) {
        const Json& v = rules["values"];
        if (!v.is_object()) {
            sink.err("/rules/values", "values must be an object of logic value names, got " + brief(v),
                     "Example: \"values\": {\"ground\": 1, \"wall\": 2, \"water\": 3}.");
        } else if (v.size() > std::size_t(kMaxLogicValues)) {
            sink.err("/rules/values", "values names " + std::to_string(v.size()) + " logic values, more than the " +
                                          std::to_string(kMaxLogicValues) + " allowed");
        } else {
            for (auto it = v.begin(); it != v.end(); ++it) {
                const std::string& name = it.key();
                const std::string at = "/rules/values/" + escape_pointer(name);
                std::int64_t n = 0;
                if (name.empty() || name == "*" || name == "." || name[0] == '!' || all_digits(name) ||
                    name.find_first_of(" \t\r\n") != std::string::npos) {
                    sink.err(
                        at, "'" + name + "' cannot be a logic value name",
                        "A name has no spaces, does not start with ! and is not \"*\", \".\" or a number (those mean "
                        "something in a pattern). Example: \"wall\".");
                } else if (!whole_in(it.value(), 1, kMaxLogicValue, n)) {
                    sink.err(at,
                             "the value of '" + name + "' must be a whole number from 1 to " +
                                 std::to_string(kMaxLogicValue) + ", got " + brief(it.value()),
                             "0 is always \"empty\" (written \".\" in a pattern) and cannot be named.");
                } else {
                    out.values[name] = int(n);
                }
            }
        }
    }
    // seed, auto
    if (rules.contains("seed")) {
        std::int64_t s = 0;
        if (!whole_in(rules["seed"], INT64_MIN, INT64_MAX, s))
            sink.err("/rules/seed", "seed must be a whole number, got " + brief(rules["seed"]),
                     "It mixes with each rule's own seed: the same seeds give the same map.");
        else
            out.seed = s;
    }
    if (rules.contains("auto")) {
        if (!rules["auto"].is_boolean())
            sink.err("/rules/auto", "auto must be true or false, got " + brief(rules["auto"]),
                     "true (the default) re-evaluates the rules around every logic edit; false only when asked.");
        else
            out.autoEvaluate = rules["auto"].get<bool>();
    }
    // rules
    if (!rules.contains("rules")) return out;
    const Json& list = rules["rules"];
    if (!list.is_array()) {
        sink.err("/rules/rules", "rules must be an array of rule objects, got " + brief(list),
                 "Example: \"rules\": [{\"name\": \"wall top\", \"pattern\": [\"* wall *\"...], \"tiles\": [12]}].");
        return out;
    }
    if (list.size() > std::size_t(kMaxTileRules)) {  // checked before any entry is read
        sink.err("/rules/rules",
                 "there are " + std::to_string(list.size()) + " rules, more than the " + std::to_string(kMaxTileRules) +
                     " a Tilemap can hold",
                 "Merge rules (a pattern with \"*\" covers many cases; candidate \"tiles\" with weights cover "
                 "variants) or split "
                 "the map into several Tilemap entities.");
        return out;
    }
    std::set<std::string> names;
    out.rules.reserve(list.size());
    for (std::size_t i = 0; i < list.size(); ++i) {
        TileRule rule;
        parse_rule(list[i], i, out.values, names, rule, sink);
        out.rules.push_back(std::move(rule));
    }
    return out;
}

// ---- animations ----------------------------------------------------------------------------------------------------

std::vector<TileAnimation> parse_animations_impl(const Json& v, Sink& sink) {
    std::vector<TileAnimation> out;
    if (v.is_null()) return out;
    if (!v.is_array()) {
        sink.err("/tileAnimations", "tileAnimations must be an array of animations, got " + brief(v),
                 "Example: [{\"tile\": 5, \"frames\": [{\"tile\": 5, \"ms\": 100}, {\"tile\": 6, \"ms\": 100}]}]. Use "
                 "[] for none.");
        return out;
    }
    if (v.size() > std::size_t(kMaxTileAnimations)) {
        sink.err("/tileAnimations", "there are " + std::to_string(v.size()) + " animations, more than the " +
                                        std::to_string(kMaxTileAnimations) + " a Tilemap can hold");
        return out;
    }
    static const std::vector<std::string> kKeys = {"tile", "frames"};
    static const std::vector<std::string> kFrameKeys = {"tile", "ms"};
    std::set<int> seen;
    std::size_t totalFrames = 0;  // frames of the animations read so far, against kMaxTileAnimationFramesTotal
    for (std::size_t i = 0; i < v.size(); ++i) {
        const Json& e = v[i];
        const std::string at = "/tileAnimations/" + std::to_string(i);
        if (!e.is_object()) {
            sink.err(at,
                     "animation " + std::to_string(i) + " must be an object {\"tile\", \"frames\"}, got " + brief(e),
                     "Example: {\"tile\": 5, \"frames\": [{\"tile\": 5, \"ms\": 100}, {\"tile\": 6, \"ms\": 100}]}.");
            continue;
        }
        unknown_keys(e, kKeys, at, "animation " + std::to_string(i), sink);
        TileAnimation anim;
        bool ok = true;
        std::int64_t t = 0;
        if (!e.contains("tile") || !whole_in(e["tile"], 0, kTileIndexMask, t)) {
            sink.err(at + "/tile",
                     "animation " + std::to_string(i) +
                         " needs a \"tile\": the tileset index (0 or more, no flip "
                         "bits) of the cells that animate" +
                         (e.contains("tile") ? ", got " + brief(e["tile"]) : std::string()),
                     "Every cell showing this tile index animates; its flip bits are kept.");
            ok = false;
        } else {
            anim.tile = int(t);
            if (!seen.insert(anim.tile).second) {
                sink.err(at + "/tile", "tile " + std::to_string(anim.tile) + " has two animations",
                         "Keep one entry per tile.");
                ok = false;
            }
        }
        if (!e.contains("frames") || !e["frames"].is_array() || e["frames"].empty() ||
            e["frames"].size() > std::size_t(kMaxAnimationFrames)) {
            sink.err(at + "/frames",
                     "frames must be an array of 1 to " + std::to_string(kMaxAnimationFrames) +
                         " frames {\"tile\", \"ms\"}" +
                         (e.contains("frames") ? ", got " + brief(e["frames"]) : std::string(" (it is missing)")),
                     "Example: \"frames\": [{\"tile\": 5, \"ms\": 100}, {\"tile\": 6, \"ms\": 100}].");
            continue;
        }
        const Json& frames = e["frames"];
        totalFrames += frames.size();
        if (totalFrames > std::size_t(kMaxTileAnimationFramesTotal)) {
            sink.err(at + "/frames",
                     "the animations up to entry " + std::to_string(i) + " have " + std::to_string(totalFrames) +
                         " frames in all, more than the " + std::to_string(kMaxTileAnimationFramesTotal) +
                         " a Tilemap can hold (this entry and the ones after it are skipped)",
                     "Use fewer or shorter animations: a loop of a few frames is enough for a tile.");
            break;
        }
        for (std::size_t f = 0; f < frames.size(); ++f) {
            const std::string fat = at + "/frames/" + std::to_string(f);
            const Json& fr = frames[f];
            if (!fr.is_object()) {
                sink.err(fat, "frame " + std::to_string(f) + " must be an object {\"tile\", \"ms\"}, got " + brief(fr),
                         "Example: {\"tile\": 6, \"ms\": 100}.");
                ok = false;
                continue;
            }
            unknown_keys(fr, kFrameKeys, fat, "frame " + std::to_string(f), sink);
            TileAnimationFrame frame;
            std::int64_t ft = 0;
            double ms = 0.0;
            if (!fr.contains("tile") || !whole_in(fr["tile"], 0, kTileIndexMask, ft)) {
                sink.err(fat + "/tile",
                         "frame " + std::to_string(f) + " needs a \"tile\" (a tileset index, 0 or more, no flip bits)" +
                             (fr.contains("tile") ? ", got " + brief(fr["tile"]) : std::string()),
                         "The cell's own flip bits are applied to the frame.");
                ok = false;
            } else {
                frame.tile = int(ft);
            }
            if (!fr.contains("ms") || !finite_number(fr["ms"], ms) || !(ms > 0.0) || ms > kMaxFrameMs) {
                sink.err(fat + "/ms",
                         "frame " + std::to_string(f) +
                             " needs \"ms\": how long it shows, a number above 0 and at most " +
                             std::to_string(int(kMaxFrameMs)) +
                             (fr.contains("ms") ? ", got " + brief(fr["ms"]) : std::string()),
                         "Example: \"ms\": 100 (ten frames a second).");
                ok = false;
            } else {
                frame.ms = ms;
            }
            anim.frames.push_back(frame);
            anim.totalMs += frame.ms;
        }
        if (ok) out.push_back(std::move(anim));
    }
    return out;
}

// ---- shapes --------------------------------------------------------------------------------------------------------

bool read_coords(const Json& v, std::size_t count, double* out) {
    if (!v.is_array() || v.size() != count) return false;
    for (std::size_t i = 0; i < count; ++i)
        if (!finite_number(v[i], out[i]) || std::fabs(out[i]) > kMaxShapeCoord) return false;
    return true;
}

std::vector<TileShape> parse_shapes_impl(const Json& v, Vec2 tileSize, Sink& sink) {
    std::vector<TileShape> out;
    if (v.is_null()) return out;
    if (!v.is_array()) {
        sink.err("/tileShapes", "tileShapes must be an array of entries, got " + brief(v),
                 "Example: [{\"tile\": 7, \"shapes\": [{\"rect\": [0, 8, 16, 8]}]}]. Use [] for none.");
        return out;
    }
    if (v.size() > std::size_t(kMaxTileShapeEntries)) {
        sink.err("/tileShapes", "there are " + std::to_string(v.size()) + " entries, more than the " +
                                    std::to_string(kMaxTileShapeEntries) + " a Tilemap can hold");
        return out;
    }
    static const std::vector<std::string> kKeys = {"tile", "shapes"};
    static const std::vector<std::string> kShapeKeys = {"rect", "polygon"};
    const bool checkBounds = tileSize.x > 0.0f && tileSize.y > 0.0f;
    std::set<int> seen;
    for (std::size_t i = 0; i < v.size(); ++i) {
        const Json& e = v[i];
        const std::string at = "/tileShapes/" + std::to_string(i);
        if (!e.is_object()) {
            sink.err(at, "entry " + std::to_string(i) + " must be an object {\"tile\", \"shapes\"}, got " + brief(e),
                     "Example: {\"tile\": 7, \"shapes\": [{\"rect\": [0, 8, 16, 8]}]}.");
            continue;
        }
        unknown_keys(e, kKeys, at, "entry " + std::to_string(i), sink);
        TileShape entry;
        bool ok = true;
        std::int64_t t = 0;
        if (!e.contains("tile") || !whole_in(e["tile"], 0, kTileIndexMask, t)) {
            sink.err(at + "/tile",
                     "entry " + std::to_string(i) + " needs a \"tile\": the tileset index (0 or more, no flip bits)" +
                         (e.contains("tile") ? ", got " + brief(e["tile"]) : std::string()),
                     "The shapes are applied with the flip bits of each cell showing that tile.");
            ok = false;
        } else {
            entry.tile = int(t);
            if (!seen.insert(entry.tile).second) {
                sink.err(at + "/tile", "tile " + std::to_string(entry.tile) + " has two entries",
                         "Keep one entry per tile.");
                ok = false;
            }
        }
        if (!e.contains("shapes") || !e["shapes"].is_array() || e["shapes"].empty() ||
            e["shapes"].size() > std::size_t(kMaxShapesPerTile)) {
            sink.err(at + "/shapes",
                     "shapes must be an array of 1 to " + std::to_string(kMaxShapesPerTile) + " shapes" +
                         (e.contains("shapes") ? ", got " + brief(e["shapes"]) : std::string(" (it is missing)")),
                     "Example: \"shapes\": [{\"rect\": [0, 8, 16, 8]}, {\"polygon\": [[0, 0], [16, 0], [0, 16]]}].");
            continue;
        }
        const Json& shapes = e["shapes"];
        for (std::size_t s = 0; s < shapes.size(); ++s) {
            const std::string sat = at + "/shapes/" + std::to_string(s);
            const Json& sh = shapes[s];
            if (!sh.is_object()) {
                sink.err(sat,
                         "shape " + std::to_string(s) +
                             " must be an object {\"rect\": [x, y, w, h]} or {\"polygon\": [[x, y], ...]}, got " +
                             brief(sh),
                         "Units are tile pixels from the top-left corner of the tile, +y down.");
                ok = false;
                continue;
            }
            unknown_keys(sh, kShapeKeys, sat, "shape " + std::to_string(s), sink);
            const bool hasRect = sh.contains("rect"), hasPoly = sh.contains("polygon");
            if (hasRect == hasPoly) {
                if (hasRect)
                    sink.err(sat, "shape " + std::to_string(s) + " has both \"rect\" and \"polygon\"",
                             "One shape is one of them: write two shapes.");
                else
                    sink.err(sat, "shape " + std::to_string(s) + " needs \"rect\" or \"polygon\"",
                             "Example: {\"rect\": [0, 8, 16, 8]} or {\"polygon\": [[0, 0], [16, 0], [0, 16]]}.");
                ok = false;
                continue;
            }
            TileShapePart part;
            double c[4] = {0, 0, 0, 0};
            float minX = 0, minY = 0, maxX = 0, maxY = 0;
            if (hasRect) {
                // w and h are compared after the cast to float: 1e-50 is above 0 as a double and 0 as a float.
                if (!read_coords(sh["rect"], 4, c) || !(float(c[2]) > 0.0f) || !(float(c[3]) > 0.0f)) {
                    sink.err(sat + "/rect",
                             "rect must be [x, y, w, h] with finite numbers and w, h above 0, got " + brief(sh["rect"]),
                             "Example: [0, 8, 16, 8] is the bottom half of a 16 x 16 tile.");
                    ok = false;
                    continue;
                }
                part.x = float(c[0]);
                part.y = float(c[1]);
                part.w = float(c[2]);
                part.h = float(c[3]);
                minX = part.x;
                minY = part.y;
                maxX = part.x + part.w;
                maxY = part.y + part.h;
            } else {
                const Json& pts = sh["polygon"];
                if (!pts.is_array() || pts.size() < 3 || pts.size() > std::size_t(kMaxPolygonPoints)) {
                    sink.err(sat + "/polygon",
                             "polygon must be an array of 3 to " + std::to_string(kMaxPolygonPoints) +
                                 " points [x, y], got " + brief(pts),
                             "Example: [[0, 0], [16, 0], [0, 16]].");
                    ok = false;
                    continue;
                }
                bool polyOk = true;
                for (std::size_t p = 0; p < pts.size(); ++p) {
                    if (!read_coords(pts[p], 2, c)) {
                        sink.err(sat + "/polygon/" + std::to_string(p),
                                 "point " + std::to_string(p) + " must be [x, y] with finite numbers, got " +
                                     brief(pts[p]),
                                 "Example: [8, 4].");
                        polyOk = false;
                        continue;
                    }
                    const Vec2 pt{float(c[0]), float(c[1])};
                    part.points.push_back(pt);
                    if (p == 0) {
                        minX = maxX = pt.x;
                        minY = maxY = pt.y;
                    }
                    minX = std::min(minX, pt.x);
                    maxX = std::max(maxX, pt.x);
                    minY = std::min(minY, pt.y);
                    maxY = std::max(maxY, pt.y);
                }
                if (!polyOk) {
                    ok = false;
                    continue;
                }
                part.polygon = true;
            }
            if (checkBounds &&
                (minX < -1e-3f || minY < -1e-3f || maxX > tileSize.x + 1e-3f || maxY > tileSize.y + 1e-3f))
                sink.warn(sat,
                          "shape " + std::to_string(s) + " of tile " + std::to_string(entry.tile) +
                              " reaches outside the tile (" + std::to_string(int(tileSize.x)) + " x " +
                              std::to_string(int(tileSize.y)) + ")",
                          "Shapes are in tile pixels from the top-left corner: x from 0 to tileSize.x, y from 0 to "
                          "tileSize.y.");
            entry.shapes.push_back(std::move(part));
        }
        if (ok) out.push_back(std::move(entry));
    }
    return out;
}

}  // namespace

std::string parse_pattern_token(const std::string& text, const std::map<std::string, int>& values, PatternToken& out,
                                std::string& hint, const char* valuesHome) {
    return parse_token(text, values, out, hint, valuesHome);
}

Result<TileRules> parse_tile_rules(const Json& rules) {
    Sink sink;
    TileRules out = parse_rules_impl(rules, sink);
    const std::vector<TilemapIssue> issues = sink.finish();
    if (sink.errors > 0) return first_error<TileRules>(issues, sink.errors, "rules");
    return out;
}

std::vector<TilemapIssue> tile_rules_issues(const Json& rules) {
    Sink sink;
    parse_rules_impl(rules, sink);
    return sink.finish();
}

Result<std::vector<TileAnimation>> parse_tile_animations(const Json& tileAnimations) {
    Sink sink;
    std::vector<TileAnimation> out = parse_animations_impl(tileAnimations, sink);
    const std::vector<TilemapIssue> issues = sink.finish();
    if (sink.errors > 0) return first_error<std::vector<TileAnimation>>(issues, sink.errors, "tileAnimations");
    return out;
}

std::vector<TileAnimation> parse_tile_animations_lenient(const Json& tileAnimations) {
    Sink sink;
    return parse_animations_impl(tileAnimations, sink);
}

std::vector<TilemapIssue> tile_animations_issues(const Json& tileAnimations) {
    Sink sink;
    parse_animations_impl(tileAnimations, sink);
    return sink.finish();
}

Result<std::vector<TileShape>> parse_tile_shapes(const Json& tileShapes, Vec2 tileSize) {
    Sink sink;
    std::vector<TileShape> out = parse_shapes_impl(tileShapes, tileSize, sink);
    const std::vector<TilemapIssue> issues = sink.finish();
    if (sink.errors > 0) return first_error<std::vector<TileShape>>(issues, sink.errors, "tileShapes");
    return out;
}

std::vector<TilemapIssue> tile_shapes_issues(const Json& tileShapes, Vec2 tileSize) {
    Sink sink;
    parse_shapes_impl(tileShapes, tileSize, sink);
    return sink.finish();
}

TileRulesReach tile_rules_reach(const TileRules& rules) {
    TileRulesReach reach;
    for (const TileRule& r : rules.rules) {
        reach.window = std::max(reach.window, r.size / 2);
        reach.offset = std::max({reach.offset, std::abs(r.offsetX), std::abs(r.offsetY)});
        if (r.hasStamp)
            reach.stamp =
                std::max({reach.stamp, r.anchorX, r.stamp.w - 1 - r.anchorX, r.anchorY, r.stamp.h - 1 - r.anchorY});
    }
    return reach;
}

TileRegion tile_rules_region(int margin, int col, int row, int width, int height) {
    TileRegion out;
    if (width <= 0 || height <= 0 || col < 0 || row < 0 || col >= width || row >= height) return out;
    const std::int64_t m = std::max(0, margin);
    out.col0 = int(std::max<std::int64_t>(0, col - m));
    out.row0 = int(std::max<std::int64_t>(0, row - m));
    out.col1 = int(std::min<std::int64_t>(width - 1, col + m));
    out.row1 = int(std::min<std::int64_t>(height - 1, row + m));
    return out;
}

}  // namespace fa
