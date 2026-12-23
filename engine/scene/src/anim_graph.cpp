#include "fa/scene/anim_graph.h"

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <cstring>
#include <format>
#include <map>
#include <mutex>
#include <unordered_map>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_blend.h"

namespace fa {

namespace {

// ============================================================================================ `when` as it always ran ==

double value_of(const Json& values, const std::string& token) {
    if (token == "true") return 1.0;
    if (token == "false") return 0.0;
    char* end = nullptr;
    const double d = std::strtod(token.c_str(), &end);
    if (end != token.c_str() && *end == 0) return d;
    auto it = values.find(token);
    if (it == values.end()) return 0.0;
    if (it->is_boolean()) return it->get<bool>() ? 1.0 : 0.0;
    return it->is_number() ? it->get<double>() : 0.0;
}

// One term: `name`, `!name`, or `lhs op rhs` (op > >= < <= == !=; each side a number, true/false or a parameter).
bool plain_term(const std::string& term, const Json& values, const std::vector<std::string>& triggers) {
    static const char* const ops[] = {">=", "<=", "==", "!=", ">", "<"};
    for (const char* op : ops) {
        const std::size_t at = term.find(op);
        if (at == std::string::npos) continue;
        const double l = value_of(values, std::string(trim(std::string_view(term).substr(0, at)))),
                     r = value_of(values, std::string(trim(std::string_view(term).substr(at + std::strlen(op)))));
        const std::string_view o = op;
        return o == ">="   ? l >= r
               : o == "<=" ? l <= r
               : o == "==" ? l == r
               : o == "!=" ? l != r
               : o == ">"  ? l > r
                           : l < r;
    }
    std::string name = term;
    bool negate = false;
    if (!name.empty() && name[0] == '!') {
        negate = true;
        name = std::string(trim(std::string_view(name).substr(1)));
    }
    const bool trig = std::find(triggers.begin(), triggers.end(), name) != triggers.end();
    return (trig || value_of(values, name) != 0.0) != negate;
}

bool plain_condition(const std::string& expr, const Json& values, const std::vector<std::string>& triggers) {
    std::size_t start = 0;
    while (true) {
        const std::size_t at = expr.find("&&", start);
        const std::string term(
            trim(std::string_view(expr).substr(start, at == std::string::npos ? std::string::npos : at - start)));
        if (!term.empty() && !plain_term(term, values, triggers)) return false;
        if (at == std::string::npos) return true;
        start = at + 2;
    }
}

// ================================================================================================= the parser ==========

bool contains(const std::vector<std::string>& list, const std::string& value) {
    return std::find(list.begin(), list.end(), value) != list.end();
}

constexpr int kMaxConditionDepth = 64;  // nested '(' and '!'

// 1-based column of byte `at`, counted in characters (UTF-8 continuation bytes do not count).
int column_of(const std::string& s, std::size_t at) {
    int column = 1;
    for (std::size_t i = 0; i < at && i < s.size(); ++i)
        if ((static_cast<unsigned char>(s[i]) & 0xC0) != 0x80) ++column;
    return column;
}

class ConditionParser {
public:
    ConditionParser(const std::string& text, AnimCondition& out) : s_(text), out_(out) {}

    void run() {
        out_.root = parse_or(0);
        if (out_.valid) {
            skip_space();
            if (pos_ < s_.size()) fail(pos_, "'&&', '||' or the end of the condition");
        }
        if (!out_.valid) {
            out_.nodes.clear();
            out_.root = -1;
        }
    }

private:
    using Kind = AnimCondition::Kind;

    int fail(std::size_t at, const char* expected) {
        if (out_.valid) {
            out_.valid = false;
            out_.column = column_of(s_, at);
            out_.expected = expected;
        }
        return -1;
    }

    void skip_space() {
        while (pos_ < s_.size() && std::isspace(static_cast<unsigned char>(s_[pos_]))) ++pos_;
    }

    char at(std::size_t i) const { return i < s_.size() ? s_[i] : '\0'; }

    bool match(const char* token) {
        skip_space();
        const std::size_t n = std::strlen(token);
        if (s_.compare(pos_, n, token) != 0) return false;
        pos_ += n;
        return true;
    }

    // True where a name or number ends.
    bool operator_at(std::size_t i) const {
        const char c = at(i), n = at(i + 1);
        return c == '(' || c == ')' || c == '!' || c == '<' || c == '>' || (c == '&' && n == '&') ||
               (c == '|' && n == '|') || (c == '=' && n == '=');
    }

    bool comparison(AnimCondition::Cmp& cmp) {
        using Cmp = AnimCondition::Cmp;
        if (match(">=")) return cmp = Cmp::Ge, true;
        if (match("<=")) return cmp = Cmp::Le, true;
        if (match("==")) return cmp = Cmp::Eq, true;
        if (match("!=")) return cmp = Cmp::Ne, true;
        if (match(">")) return cmp = Cmp::Gt, true;
        if (match("<")) return cmp = Cmp::Lt, true;
        return false;
    }

    bool comparison_ahead() {
        const std::size_t keep = pos_;
        AnimCondition::Cmp cmp{};
        const bool found = comparison(cmp);
        pos_ = keep;
        return found;
    }

    bool operand(AnimCondition::Operand& out) {
        skip_space();
        const std::size_t start = pos_;
        while (pos_ < s_.size() && !operator_at(pos_)) ++pos_;
        out.text = std::string(trim(std::string_view(s_).substr(start, pos_ - start)));
        out.column = column_of(s_, start);
        if (out.text.empty()) {
            fail(start, "a parameter, a number, true or false");
            return false;
        }
        if (out.text == "true" || out.text == "false") {
            out.constant = true;
            out.number = out.text == "true" ? 1.0 : 0.0;
            return true;
        }
        char* end = nullptr;
        const double d = std::strtod(out.text.c_str(), &end);
        if (end != out.text.c_str() && *end == 0) {
            out.constant = true;
            out.number = d;
        }
        return true;
    }

    int add(AnimCondition::Node node) {
        out_.nodes.push_back(std::move(node));
        return int(out_.nodes.size()) - 1;
    }

    int parse_or(int depth) { return parse_list(depth, Kind::Or, "||"); }

    int parse_list(int depth, Kind kind, const char* token) {
        auto next = [&] { return kind == Kind::Or ? parse_list(depth, Kind::And, "&&") : parse_unary(depth); };
        const int first = next();
        if (first < 0) return -1;
        std::vector<int> children{first};
        while (match(token)) {
            const int child = next();
            if (child < 0) return -1;
            children.push_back(child);
        }
        if (children.size() == 1) return first;
        AnimCondition::Node node;
        node.kind = kind;
        node.children = std::move(children);
        return add(std::move(node));
    }

    int parse_unary(int depth) {
        skip_space();
        if (at(pos_) != '!' || at(pos_ + 1) == '=') return parse_primary(depth);
        ++pos_;
        if (depth >= kMaxConditionDepth) return fail(pos_, "fewer nested '!' and parentheses");
        skip_space();
        const bool grouped = at(pos_) == '(' || at(pos_) == '!';
        const std::size_t operandAt = pos_;
        const int child = parse_unary(depth + 1);
        if (child < 0) return -1;
        if (!grouped && out_.nodes[std::size_t(child)].kind == Kind::Compare)
            return fail(operandAt, "'(' after '!' (write !(a > b) to negate a comparison)");
        AnimCondition::Node node;
        node.kind = Kind::Not;
        node.children = {child};
        return add(std::move(node));
    }

    int parse_primary(int depth) {
        skip_space();
        if (at(pos_) == '(') {
            ++pos_;
            if (depth >= kMaxConditionDepth) return fail(pos_, "fewer nested '!' and parentheses");
            const int inner = parse_or(depth + 1);
            if (inner < 0) return -1;
            if (!match(")")) return fail(pos_, "')'");
            skip_space();
            if (comparison_ahead())
                return fail(pos_, "'&&', '||' or the end (a group in parentheses cannot be compared)");
            return inner;
        }
        AnimCondition::Node node;
        if (!operand(node.lhs)) return -1;
        skip_space();
        if (comparison(node.cmp)) {
            node.kind = Kind::Compare;
            if (!operand(node.rhs)) return -1;
            skip_space();
            if (comparison_ahead()) {
                // "a > 1 and b < 2": the right side swallowed the word, so the word is what to point out.
                const std::vector<std::string> words = split(node.rhs.text, ' ', true);
                if (words.size() > 1 && (contains(words, "and") || contains(words, "or")))
                    return fail(pos_, "'&&' or '||' between comparisons (not the words and, or)");
                return fail(pos_, "'&&', '||' or the end (comparisons cannot be chained)");
            }
        }
        return add(std::move(node));
    }

    const std::string& s_;
    AnimCondition& out_;
    std::size_t pos_ = 0;
};

// ================================================================================================ evaluation ===========

struct Scope {
    const Json& values;
    const std::vector<std::string>& triggers;
    bool* missing;
};

double operand_value(const AnimCondition::Operand& op, const Scope& s, bool triggered) {
    if (op.constant) return op.number;
    auto it = s.values.find(op.text);
    if (it == s.values.end()) {
        if (s.missing && !triggered) *s.missing = true;
        return 0.0;
    }
    if (it->is_boolean()) return it->get<bool>() ? 1.0 : 0.0;
    return it->is_number() ? it->get<double>() : 0.0;
}

bool evaluate(const AnimCondition& c, int index, const Scope& s) {
    const AnimCondition::Node& n = c.nodes[std::size_t(index)];
    switch (n.kind) {
        case AnimCondition::Kind::Term: {
            const bool trig = std::find(s.triggers.begin(), s.triggers.end(), n.lhs.text) != s.triggers.end();
            const double v = operand_value(n.lhs, s, trig);
            return trig || v != 0.0;
        }
        case AnimCondition::Kind::Compare: {
            const double l = operand_value(n.lhs, s, false), r = operand_value(n.rhs, s, false);
            switch (n.cmp) {
                case AnimCondition::Cmp::Ge: return l >= r;
                case AnimCondition::Cmp::Le: return l <= r;
                case AnimCondition::Cmp::Eq: return l == r;
                case AnimCondition::Cmp::Ne: return l != r;
                case AnimCondition::Cmp::Gt: return l > r;
                case AnimCondition::Cmp::Lt: return l < r;
            }
            return false;
        }
        case AnimCondition::Kind::Not: return !evaluate(c, n.children.front(), s);
        case AnimCondition::Kind::And:
            for (int child : n.children)
                if (!evaluate(c, child, s)) return false;
            return true;
        case AnimCondition::Kind::Or:
            for (int child : n.children)
                if (evaluate(c, child, s)) return true;
            return false;
    }
    return false;
}

// ================================================================================================= small helpers =======

const std::string* string_at(const Json& o, const char* key) {
    auto it = o.find(key);
    return it != o.end() && it->is_string() ? it->get_ptr<const std::string*>() : nullptr;
}
bool bool_at(const Json& o, const char* key, bool def) {
    auto it = o.find(key);
    return it != o.end() && it->is_boolean() ? it->get<bool>() : def;
}
float number_at(const Json& o, const char* key, float def, bool boolCounts) {
    auto it = o.find(key);
    if (it == o.end()) return def;
    if (it->is_number()) return it->get<float>();
    if (boolCounts && it->is_boolean()) return it->get<bool>() ? 1.0f : 0.0f;
    return def;
}

// A JSON pointer segment (RFC 6901).
std::string pointer_key(std::string_view key) {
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

std::vector<std::string> keys_of(const Json& object) {
    std::vector<std::string> out;
    if (object.is_object())
        for (auto it = object.begin(); it != object.end(); ++it) out.push_back(it.key());
    return out;
}

}  // namespace

// ================================================================================================= conditions ==========

std::shared_ptr<const AnimCondition> compile_anim_condition(const std::string& text) {
    // Per thread, so no lock; bounded, so a script that builds a new text every step cannot grow it for ever.
    constexpr std::size_t kCached = 4096;
    thread_local std::unordered_map<std::string, std::shared_ptr<const AnimCondition>> cache;
    if (auto it = cache.find(text); it != cache.end()) return it->second;
    auto c = std::make_shared<AnimCondition>();
    c->source = text;
    ConditionParser(c->source, *c).run();
    if (cache.size() >= kCached) cache.clear();
    cache.emplace(text, c);
    return c;
}

bool anim_condition_holds(const AnimCondition& c, const Json& values, const std::vector<std::string>& triggers,
                          bool* missing) {
    if (!c.valid) return plain_condition(c.source, values, triggers);
    return evaluate(c, c.root, Scope{values, triggers, missing});
}

std::vector<AnimGraphIssue> anim_condition_issues(const AnimCondition& c, const std::vector<std::string>& known) {
    std::vector<AnimGraphIssue> out;
    auto add = [&](int column, const std::string& what, std::string hint, bool warning) {
        AnimGraphIssue issue;
        issue.message = std::format("column {} of \"{}\": {}", column, c.source, what);
        issue.hint = std::move(hint);
        issue.warning = warning;
        issue.column = column;
        out.push_back(std::move(issue));
    };
    std::string params;
    for (std::size_t i = 0; i < known.size() && i < 12; ++i) params += (i ? ", " : "") + known[i];
    params = known.empty() ? std::string("No parameters are declared.") : "Parameters: " + params + ".";
    const std::string grammar =
        "`when` is made of parameters, triggers, numbers, true, false, comparisons (> >= < <= == !=), !, &&, || and "
        "parentheses. ";
    if (!c.valid) {
        add(c.column, "expected " + c.expected + ".",
            grammar + params + " Until fixed it runs as it always did: split at \"&&\", an unknown name counting as 0.",
            false);
        return out;
    }
    auto check = [&](const AnimCondition::Operand& op, bool alone) {
        if (op.constant || contains(known, op.text)) return;
        // Text that reads like two things with the operator between them missing or misspelled.
        const char* expected = nullptr;
        if (op.text.find('&') != std::string::npos)
            expected = "expected '&&'.";
        else if (op.text.find('|') != std::string::npos)
            expected = "expected '||'.";
        else if (op.text.find('=') != std::string::npos)
            expected = "expected '=='.";
        else {
            const std::vector<std::string> words = split(op.text, ' ', true);
            if (words.size() > 1) {
                if (contains(words, "and") || contains(words, "or") || contains(words, "not"))
                    expected = "expected '&&', '||' or '!' (not the words and, or, not).";
                else if (contains(known, words.front()))
                    expected = "expected a comparison, '&&' or '||' after the first name.";
            }
        }
        if (expected) {
            add(op.column, expected, grammar + params, false);
            return;
        }
        const std::string close = closest_match(op.text, known);
        if (!alone) {
            add(op.column,
                std::format("'{}' is not a parameter, so it counts as 0.{}", op.text,
                            close.empty() ? "" : " Did you mean '" + close + "'?"),
                "Declare it in `params`. " + params, false);
        } else if (!close.empty()) {
            add(op.column, std::format("'{}' is not a parameter. Did you mean '{}'?", op.text, close),
                "A trigger of that name (animator.trigger) still works. " + params, true);
        }
    };
    for (const AnimCondition::Node& n : c.nodes) {
        if (n.kind == AnimCondition::Kind::Term) check(n.lhs, true);
        if (n.kind == AnimCondition::Kind::Compare) {
            check(n.lhs, false);
            check(n.rhs, false);
        }
    }
    return out;
}

// ================================================================================================= graph files =========

namespace {

using Issues = std::vector<AnimGraphIssue>;

void problem(Issues& out, bool inFile, std::string pointer, std::string message, std::string hint,
             bool warning = false) {
    out.push_back({inFile, std::move(pointer), std::move(message), std::move(hint), warning, 0, false});
}

// For a problem that another Animator of the same graph may not have.
void entity_problem(Issues& out, bool inFile, std::string pointer, std::string message, std::string hint,
                    bool warning = false) {
    problem(out, inFile, std::move(pointer), std::move(message), std::move(hint), warning);
    out.back().ofEntity = true;
}

void unknown_keys(Issues& out, bool inFile, const std::string& pointer, const Json& object,
                  const std::vector<std::string>& valid, const char* what) {
    for (auto it = object.begin(); it != object.end(); ++it)
        if (!contains(valid, it.key()))
            problem(out, inFile, pointer + "/" + pointer_key(it.key()),
                    std::format("unknown key '{}' in {}", it.key(), what), did_you_mean(it.key(), valid),
                    !inFile);  // the inline fields have always ignored them
}

// The types of one machine's three parts (null = none). `what` of a wrong value says what it does at run time.
void check_structure(Issues& out, bool inFile, const Json* params, const Json* states, const Json* transitions) {
    auto wrong = [&](std::string pointer, const std::string& field, const char* type, const Json& got,
                     std::string hint) {
        problem(out, inFile, std::move(pointer),
                std::format("{} must be {}, got {}", field, type, describe_json_value(got)), std::move(hint));
    };
    if (params && !params->is_null()) {
        if (!params->is_object())
            wrong("/params", "`params`", "an object of parameters and their start values", *params,
                  "Example: {\"speed\": 0, \"grounded\": true}.");
        else
            for (auto it = params->begin(); it != params->end(); ++it)
                if (!it->is_number() && !it->is_boolean())
                    wrong("/params/" + pointer_key(it.key()), "parameter '" + it.key() + "'", "a number or a boolean",
                          *it, "Example: \"" + it.key() + "\": 0.");
    }
    if (states && !states->is_null()) {
        if (!states->is_object())
            wrong("/states", "`states`", "an object of named states", *states,
                  "Example: {\"idle\": {\"clip\": \"Idle\"}}.");
        else
            for (auto it = states->begin(); it != states->end(); ++it) {
                const std::string at = "/states/" + pointer_key(it.key());
                const std::string name = "state '" + it.key() + "'";
                if (!it->is_object()) {
                    wrong(at, name, "an object", *it, "Example: {\"clip\": \"Idle\", \"loop\": true}.");
                    continue;
                }
                unknown_keys(out, inFile, at, *it, {"clip", "loop", "speed", "onEnter", "blend"}, name.c_str());
                for (const char* key : {"clip", "onEnter"})
                    if (auto v = it->find(key); v != it->end() && !v->is_string())
                        wrong(at + "/" + key, std::format("`{}` of {}", key, name), "a string", *v,
                              "Example: \"" + std::string(key) + "\": \"walk\".");
                if (auto v = it->find("loop"); v != it->end() && !v->is_boolean())
                    wrong(at + "/loop", "`loop` of " + name, "true or false", *v, "Example: \"loop\": false.");
                if (auto v = it->find("speed"); v != it->end() && !v->is_number())
                    wrong(at + "/speed", "`speed` of " + name, "a number", *v, "Example: \"speed\": 1.5.");
                if (auto v = it->find("blend"); v != it->end()) {
                    if (it->contains("clip"))
                        problem(out, inFile, at + "/blend", name + " has both `clip` and `blend`",
                                "A state plays one or the other: remove `clip`.");
                    AnimBlendDef def;
                    for (AnimGraphIssue issue : read_anim_blend(*v, at + "/blend", def)) {
                        issue.inFile = inFile;
                        out.push_back(std::move(issue));
                    }
                }
            }
    }
    if (transitions && !transitions->is_null()) {
        if (!transitions->is_array())
            wrong("/transitions", "`transitions`", "an array", *transitions,
                  "Example: [{\"from\": \"idle\", \"to\": \"walk\", \"when\": \"speed > 0.1\"}].");
        else
            for (std::size_t i = 0; i < transitions->size(); ++i) {
                const Json& t = (*transitions)[i];
                const std::string at = "/transitions/" + std::to_string(i);
                const std::string name = std::format("transition {}", i);
                if (!t.is_object()) {
                    wrong(at, name, "an object", t, "Example: {\"to\": \"walk\", \"when\": \"speed > 0.1\"}.");
                    continue;
                }
                unknown_keys(out, inFile, at, t, {"from", "to", "when", "onFinish", "fade", "sync"}, name.c_str());
                if (auto v = t.find("sync"); v != t.end() && !v->is_boolean())
                    wrong(at + "/sync", "`sync` of " + name, "true or false", *v, "Example: \"sync\": true.");
                for (const char* key : {"from", "to", "when"})
                    if (auto v = t.find(key); v != t.end() && !v->is_string())
                        wrong(at + "/" + key, std::format("`{}` of {}", key, name), "a string", *v,
                              key == std::string_view("when") ? "Example: \"when\": \"speed > 0.1\"."
                                                              : "Name a state of `states`.");
                if (auto v = t.find("onFinish"); v != t.end() && !v->is_boolean())
                    wrong(at + "/onFinish", "`onFinish` of " + name, "true or false", *v,
                          "Example: \"onFinish\": true.");
                if (auto v = t.find("fade"); v != t.end() && !v->is_number())
                    wrong(at + "/fade", "`fade` of " + name, "a number of seconds", *v, "Example: \"fade\": 0.2.");
            }
    }
}

struct MergedTransition {
    const Json* transition;
    bool inFile;
    std::size_t index;  // in the array it comes from
};

std::pair<std::string, std::string> transition_pair(const Json& t) {
    const std::string* from = string_at(t, "from");
    const std::string* to = string_at(t, "to");
    return {from ? *from : std::string("*"), to ? *to : std::string()};
}

std::vector<MergedTransition> merged_transitions(const Json* file, const Json* inlined) {
    const bool hasInline = inlined && inlined->is_array();
    std::map<std::pair<std::string, std::string>, std::vector<std::size_t>> byPair;
    if (hasInline)
        for (std::size_t i = 0; i < inlined->size(); ++i)
            if ((*inlined)[i].is_object()) byPair[transition_pair((*inlined)[i])].push_back(i);
    std::vector<MergedTransition> out;
    std::vector<bool> used(hasInline ? inlined->size() : 0, false);
    if (file && file->is_array())
        for (std::size_t i = 0; i < file->size(); ++i) {
            const Json& t = (*file)[i];
            auto same = t.is_object() ? byPair.find(transition_pair(t)) : byPair.end();
            if (same == byPair.end()) {
                out.push_back({&t, true, i});
                continue;
            }
            for (std::size_t j : same->second)
                if (!used[j]) {
                    used[j] = true;
                    out.push_back({&(*inlined)[j], false, j});
                }
        }
    if (hasInline)
        for (std::size_t j = 0; j < inlined->size(); ++j)
            if (!used[j]) out.push_back({&(*inlined)[j], false, j});
    return out;
}

void merge_object(const Json* file, const Json* inlined, Json& out) {
    out = file && file->is_object() ? *file : Json::object();
    if (inlined && inlined->is_object())
        for (auto it = inlined->begin(); it != inlined->end(); ++it) out[it.key()] = *it;
}

struct GraphCacheEntry {
    std::int64_t mtime = -1;
    std::int64_t size = -1;
    std::shared_ptr<const AnimGraphAsset> asset;
};
std::mutex g_graphMutex;
std::map<std::string, GraphCacheEntry>& graph_cache() {
    static std::map<std::string, GraphCacheEntry> cache;
    return cache;
}

// The `markers` of a graph file: {clip: [{name, time}]}, the sync markers of clips that carry none themselves.
void read_graph_markers(Issues& out, const Json& markers, Json& kept) {
    const std::string example =
        "{\"Walk\": [{\"name\": \"footL\", \"time\": 0}, {\"name\": \"footR\", \"time\": 0.5}]}";
    if (!markers.is_object()) {
        problem(out, true, "/markers",
                "`markers` must be an object, clip name -> markers, got " + describe_json_value(markers),
                "Example: " + example + ".");
        return;
    }
    for (auto it = markers.begin(); it != markers.end(); ++it) {
        const std::string at = "/markers/" + pointer_key(it.key());
        if (!it->is_array()) {
            problem(out, true, at, "the markers of '" + it.key() + "' must be an array", "Example: " + example + ".");
            continue;
        }
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& m = (*it)[i];
            const std::string here = at + "/" + std::to_string(i);
            const std::string* name = m.is_object() ? string_at(m, "name") : nullptr;
            const auto time = m.is_object() ? m.find("time") : m.end();
            if (!name || name->empty() || time == m.end() || !time->is_number() || !(time->get<double>() >= 0.0) ||
                !(time->get<double>() <= 1.0e6))
                problem(out, true, here, "a marker is {\"name\": a text, \"time\": seconds, 0 or more}",
                        "Example: {\"name\": \"footL\", \"time\": 0.12}.");
            else
                unknown_keys(out, true, here, m, {"name", "time"}, "a marker");
        }
    }
    kept = markers;
}

}  // namespace

bool is_anim_graph_json(const Json& json) {
    if (!json.is_object()) return false;
    const std::string* format = string_at(json, "format");
    return format && format->starts_with("factoria.animgraph/");
}

std::vector<AnimGraphIssue> parse_anim_graph(const Json& json, AnimGraphAsset& out) {
    Issues issues;
    if (!json.is_object()) {
        problem(issues, true, "", "an animation graph is a JSON object, got " + describe_json_value(json),
                std::format("Start with {{\"format\": \"{}\", \"states\": {{}}}}.", kAnimGraphFormat));
        return issues;
    }
    const std::string* format = string_at(json, "format");
    if (!format || *format != kAnimGraphFormat)
        problem(issues, true, "/format", std::format("`format` must be \"{}\"", kAnimGraphFormat),
                "Add it as the first key of the file.");
    unknown_keys(issues, true, "", json, {"$schema", "format", "params", "states", "transitions", "markers"},
                 "the graph");
    if (auto it = json.find("markers"); it != json.end()) read_graph_markers(issues, *it, out.markers);
    auto part = [&](const char* key) -> const Json* {
        auto it = json.find(key);
        return it == json.end() ? nullptr : &*it;
    };
    check_structure(issues, true, part("params"), part("states"), part("transitions"));
    // Stricter than the inline fields, as the schema: a section is left out rather than null, and `to` is required.
    for (const char* key : {"params", "states", "transitions"})
        if (const Json* p = part(key); p && p->is_null())
            problem(issues, true, std::string("/") + key, std::format("`{}` is null", key), "Leave the key out.");
    if (const Json* p = part("transitions"); p && p->is_array())
        for (std::size_t i = 0; i < p->size(); ++i)
            if ((*p)[i].is_object() && !(*p)[i].contains("to"))
                problem(issues, true, "/transitions/" + std::to_string(i), "the transition has no `to`",
                        "Name the state it goes to.");
    if (const Json* p = part("params"); p && p->is_object()) out.params = *p;
    if (const Json* p = part("states"); p && p->is_object()) out.states = *p;
    if (const Json* p = part("transitions"); p && p->is_array()) out.transitions = *p;
    return issues;
}

Result<std::shared_ptr<const AnimGraphAsset>> load_anim_graph(const std::string& path) {
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    {
        std::lock_guard lock(g_graphMutex);
        auto it = graph_cache().find(path);
        if (it != graph_cache().end() && it->second.mtime == mtime && it->second.size == size) return it->second.asset;
    }
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the animation graph: " + text.error().message,
                          text.error().hint.empty() ? "Graphs are *.animgraph.json files; check Animator.graph."
                                                    : text.error().hint);
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto asset = std::make_shared<AnimGraphAsset>();
    asset->path = path;
    for (const AnimGraphIssue& issue : parse_anim_graph(*json, *asset))
        if (!issue.warning) return make_error(path + " " + issue.pointer + ": " + issue.message, issue.hint);
    std::shared_ptr<const AnimGraphAsset> shared = asset;
    std::lock_guard lock(g_graphMutex);
    graph_cache()[path] = GraphCacheEntry{mtime, size, shared};
    return shared;
}

void clear_anim_graph_cache() {
    std::lock_guard lock(g_graphMutex);
    graph_cache().clear();
}

// ================================================================================================= static checks =======

std::vector<AnimGraphIssue> check_anim_graph(const AnimGraphCheck& in) {
    Issues issues;
    check_structure(issues, false, in.params, in.states, in.transitions);

    const Json* fileParams = in.file ? &in.file->params : nullptr;
    const Json* fileStates = in.file ? &in.file->states : nullptr;
    if (fileParams && in.params && in.params->is_object())
        for (auto it = in.params->begin(); it != in.params->end(); ++it) {
            auto base = fileParams->find(it.key());
            if (base == fileParams->end()) continue;
            if ((base->is_boolean() && it->is_number()) || (base->is_number() && it->is_boolean()))
                problem(issues, false, "/params/" + pointer_key(it.key()),
                        std::format("parameter '{}' is {} in {} and {} here", it.key(),
                                    base->is_boolean() ? "a boolean" : "a number", in.file->path,
                                    it->is_boolean() ? "a boolean" : "a number"),
                        "Use the same type, or another name.");
        }

    Json params, states;
    merge_object(fileParams, in.params, params);
    merge_object(fileStates, in.states, states);
    const std::vector<MergedTransition> transitions =
        merged_transitions(in.file ? &in.file->transitions : nullptr, in.transitions);
    std::vector<std::string> known = keys_of(params);
    if (in.values)
        for (const std::string& name : keys_of(*in.values))
            if (!contains(known, name)) known.push_back(name);
    const std::vector<std::string> names = keys_of(states);

    auto in_file_state = [&](const std::string& name) {
        return fileStates && fileStates->contains(name) &&
               !(in.states && in.states->is_object() && in.states->contains(name));
    };
    auto check_clip = [&](const std::string& name, const std::string& clip, const std::string& pointer) {
        if (in.clips && !clip.empty() && !contains(*in.clips, clip))
            entity_problem(issues, in_file_state(name), pointer,
                           std::format("state '{}' plays '{}', which is not a clip of this Animator", name, clip),
                           did_you_mean(clip, *in.clips));
    };
    for (const std::string& name : names) {
        const Json& state = states[name];
        if (!state.is_object()) continue;
        const std::string at = "/states/" + pointer_key(name);
        const auto blend = state.find("blend");
        if (blend == state.end()) {
            if (const std::string* clip = string_at(state, "clip")) check_clip(name, *clip, at + "/clip");
            continue;
        }
        if (in.clips2d) {
            entity_problem(issues, in_file_state(name), at + "/blend",
                           std::format("state '{}' has a `blend`, which only a 3D (glTF) Animator plays", name),
                           "Give the state a `clip`: blend spaces of 2D clips are not supported.");
            continue;
        }
        AnimBlendDef def;
        read_anim_blend(*blend, at + "/blend", def);  // what is wrong with its shape is reported with the structure
        for (const auto& [key, param] : {std::pair{"x", &def.x}, std::pair{"y", &def.y}})
            if (!param->empty() && !contains(known, *param))
                entity_problem(issues, in_file_state(name), at + "/blend/" + key,
                               std::format("`{}` names '{}', which is not a parameter", key, *param),
                               "Declare it in `params`. " + did_you_mean(*param, known));
        for (const AnimBlendPoint& point : def.points) check_clip(name, point.clip, at + "/blend/points");
    }
    if (in.file && in.clips && in.file->markers.is_object())
        for (auto it = in.file->markers.begin(); it != in.file->markers.end(); ++it)
            if (!contains(*in.clips, it.key()))
                entity_problem(issues, true, "/markers/" + pointer_key(it.key()),
                               std::format("markers for '{}', which is not a clip of this Animator", it.key()),
                               did_you_mean(it.key(), *in.clips), true);

    for (const MergedTransition& m : transitions) {
        const Json& t = *m.transition;
        if (!t.is_object()) continue;
        const std::string at = "/transitions/" + std::to_string(m.index);
        const std::string* from = string_at(t, "from");
        const std::string* to = string_at(t, "to");
        if (!to || to->empty()) {
            if (!t.contains("to") || to)
                problem(issues, m.inFile, at, "the transition has no `to`, so it never fires",
                        "Name the state it goes to.");
        } else if (!contains(names, *to)) {
            entity_problem(issues, m.inFile, at + "/to", std::format("`to` names '{}', which is not a state", *to),
                           did_you_mean(*to, names));
        }
        if (from && *from != "*" && !contains(names, *from))
            entity_problem(issues, m.inFile, at + "/from",
                           std::format("`from` names '{}', which is not a state", *from),
                           did_you_mean(*from, names) + " \"*\" (the default) is any state.");
        const std::string* when = string_at(t, "when");
        if (!when || when->empty()) {
            if (!bool_at(t, "onFinish", false) && (!t.contains("when") || when))
                problem(issues, m.inFile, at, "the transition has no condition, so it never fires",
                        "Give it a `when` (\"speed > 0.1\", a trigger name) or \"onFinish\": true.");
            continue;
        }
        const std::shared_ptr<const AnimCondition> compiled = compile_anim_condition(*when);
        for (AnimGraphIssue issue : anim_condition_issues(*compiled, known)) {
            issue.ofEntity = compiled->valid;  // a syntax error is the text's own; a name depends on the parameters
            issue.inFile = m.inFile;
            issue.pointer = at + "/when";
            issues.push_back(std::move(issue));
        }
    }

    if (names.empty()) return issues;
    if (!in.state.empty() && !contains(names, in.state))
        problem(issues, false, "/state", std::format("`state` is '{}', which is not a state", in.state),
                did_you_mean(in.state, names) + " Empty means the first state.");

    // Reachability from the start state over the transitions that can fire.
    std::vector<std::string> reached{anim_start_state(states, in.state)};
    for (std::size_t i = 0; i < reached.size(); ++i) {
        const std::string current = reached[i];
        for (const MergedTransition& m : transitions) {
            const Json& t = *m.transition;
            if (!t.is_object()) continue;
            const auto [from, to] = transition_pair(t);
            const std::string* when = string_at(t, "when");
            if (to.empty() || (from != "*" && from != current) || !contains(names, to) || contains(reached, to))
                continue;
            if (!bool_at(t, "onFinish", false) && (!when || when->empty())) continue;
            reached.push_back(to);
        }
    }
    for (const std::string& name : names)
        if (!contains(reached, name))
            entity_problem(issues, in_file_state(name), "/states/" + pointer_key(name),
                           std::format("no transition leads from the start state to '{}'", name),
                           "Add a transition with `to` naming it, or remove the state.", true);
    return issues;
}

// ================================================================================================= the machine =========

void merge_anim_graph(const AnimGraphAsset* file, const Json& params, const Json& states, const Json& transitions,
                      Json& outParams, Json& outStates, Json& outTransitions) {
    merge_object(file ? &file->params : nullptr, &params, outParams);
    merge_object(file ? &file->states : nullptr, &states, outStates);
    Json merged = Json::array();
    for (const MergedTransition& m : merged_transitions(file ? &file->transitions : nullptr, &transitions))
        merged.push_back(*m.transition);
    outTransitions = std::move(merged);
}

AnimMachine anim_machine(const Animator& a) {
    if (!a.graph.empty() && a.rt.graph.built) return {&a.rt.graph.params, &a.rt.graph.states, &a.rt.graph.transitions};
    return {&a.params, &a.states, &a.transitions};
}

namespace {

// Merges again what changed, and records in `a.rt.graph` what a started machine has to do about it.
void rebuild_graph(World& w, Entity e, Animator& a, bool poll) {
    constexpr int kPollCalls = 15;  // as the 2D clip files (clip_animator.cpp)
    AnimGraphRuntime& g = a.rt.graph;
    const bool pathChanged = !g.built || g.path != a.graph;
    std::shared_ptr<const AnimGraphAsset> file = g.file;
    if (a.graph.empty()) {
        file.reset();
    } else if (pathChanged || (poll && ++g.sincePoll >= kPollCalls)) {
        g.sincePoll = 0;
        auto r = load_anim_graph(a.graph);
        if (r) {
            file = *r;
            g.problem.clear();
        } else {
            if (pathChanged) file.reset();  // else the last good one stays
            std::string what = r.error().to_string();
            if (what != g.problem) {
                FA_WARN("animation", "entity '{}' Animator: graph {}", w.id_of(e), what);
                g.problem = std::move(what);
            }
        }
    }
    const bool otherFile = pathChanged || file != g.file;
    if (!otherFile && a.params == g.fromParams && a.states == g.fromStates && a.transitions == g.fromTransitions)
        return;

    // A graph file (or `graph` itself) that changes under a started machine, one that had no graph included; an edit of
    // the inline fields alone does not.
    const bool reload = a.rt.started && otherFile;
    Json before;
    if (reload) before = g.states;
    g.fromParams = a.params;
    g.fromStates = a.states;
    g.fromTransitions = a.transitions;
    merge_anim_graph(file.get(), a.params, a.states, a.transitions, g.params, g.states, g.transitions);
    g.file = std::move(file);
    g.markers = g.file ? g.file->markers : Json();
    g.path = a.graph;
    g.built = true;
    g.reloaded = g.reloaded || reload;
    if (reload && !a.state.empty() && before.is_object() && before.contains(a.state)) {
        if (!g.states.contains(a.state))
            g.stateGone = true;
        else if (g.states[a.state] != before[a.state])
            g.stateChanged = true;
    }
    if (a.graph.empty()) {  // back to the inline fields, which anim_machine now reads
        AnimGraphRuntime none;
        none.reloaded = g.reloaded;
        none.stateGone = g.stateGone;
        none.stateChanged = g.stateChanged;
        g = std::move(none);
    }
}

// The parameters of the machine that `values` lacks, with their start values.
void add_new_params(Animator& a) {
    const Json& params = *anim_machine(a).params;
    if (!params.is_object() || !a.values.is_object()) return;
    for (auto it = params.begin(); it != params.end(); ++it)
        if (!a.values.contains(it.key())) a.values[it.key()] = it.value();
}

}  // namespace

AnimGraphChange anim_graph_sync(World& w, Entity e, Animator& a, bool step) {
    if (!a.graph.empty() || a.rt.graph.built) rebuild_graph(w, e, a, step);
    AnimGraphRuntime& g = a.rt.graph;
    const AnimGraphChange change{g.reloaded, g.stateGone, g.stateChanged};
    if (step) g.reloaded = g.stateGone = g.stateChanged = false;
    return change;
}

AnimResume anim_graph_resume(const World& w, Entity e, Animator& a, const AnimGraphChange& change) {
    AnimResume out;
    add_new_params(a);
    const AnimMachine m = anim_machine(a);
    if (!m.states->is_object() || m.states->empty()) {
        if (!a.state.empty()) {
            FA_WARN("animation",
                    "entity '{}' Animator: the machine has no states left, so it leaves '{}' (the clip goes on)",
                    w.id_of(e), a.state);
            a.state.clear();
        }
        return out;
    }
    auto it = m.states->find(a.state);
    if (it == m.states->end()) {
        out.enter = true;
        out.state = anim_start_state(*m.states, a.state);
        if (change.stateGone)
            FA_WARN("animation", "entity '{}' Animator: state '{}' is gone from graph '{}'; playing '{}'", w.id_of(e),
                    a.state, a.graph, out.state);
    } else if (change.stateChanged && it->is_object()) {
        out.apply = true;
        out.state = a.state;
    }
    return out;
}

void anim_graph_ensure(World& w, Entity e, Animator& a) {
    const AnimGraphRuntime& g = a.rt.graph;
    if (g.built ? g.path == a.graph : a.graph.empty()) return;
    if (anim_graph_sync(w, e, a, false).reloaded) add_new_params(a);
}

AnimStateDef anim_state_def(const Json& state, bool boolSpeed) {
    AnimStateDef def;
    def.clip = string_at(state, "clip");
    def.onEnter = string_at(state, "onEnter");
    auto loop = state.find("loop");
    def.hasLoop = loop != state.end();
    def.loopIsBool = def.hasLoop && loop->is_boolean();
    def.loop = def.loopIsBool ? loop->get<bool>() : true;
    def.speed = number_at(state, "speed", 1.0f, boolSpeed);
    if (auto blend = state.find("blend"); blend != state.end()) def.blend = &*blend;
    return def;
}

std::string anim_start_state(const Json& states, const std::string& state) {
    return states.contains(state) ? state : std::string(states.begin().key());
}

bool anim_pick_transition(const World& w, Entity e, Animator& a, const Json& states, const Json& transitions,
                          const std::string& state, bool finished, bool boolFade, AnimPick& out) {
    if (!states.is_object() || states.empty() || !transitions.is_array()) return false;
    for (const Json& t : transitions) {
        if (!t.is_object()) continue;
        const std::string* from = string_at(t, "from");
        const std::string* to = string_at(t, "to");
        if (!to || to->empty() || *to == state) continue;
        if (from && *from != "*" && *from != state) continue;
        const bool onFinish = bool_at(t, "onFinish", false);
        const std::string* when = string_at(t, "when");
        const bool conditional = when && !when->empty();
        if (onFinish && !finished) continue;
        if (!onFinish && !conditional) continue;  // a transition with no condition would fire every step
        if (conditional) {
            const std::shared_ptr<const AnimCondition> c = compile_anim_condition(*when);
            bool missing = false;
            const bool holds = anim_condition_holds(*c, a.values, a.rt.triggers, &missing);
            if (!c->valid || missing) {
                // Said once per entity and text; the lists are bounded for scripts that build a new text every step. A
                // trigger that has not fired is "missing" too: it has nothing to say and takes none of the warnings.
                constexpr std::size_t kSaid = 32, kQuiet = 256;
                std::vector<std::string>& said = a.rt.conditionsSeen;
                std::vector<std::string>& quiet = a.rt.conditionsQuiet;
                if (said.size() < kSaid && !contains(said, *when) && !contains(quiet, *when)) {
                    std::vector<std::string> known = keys_of(a.values);
                    if (const Json* params = anim_machine(a).params)
                        for (const std::string& name : keys_of(*params))
                            if (!contains(known, name)) known.push_back(name);
                    const std::vector<AnimGraphIssue> issues = anim_condition_issues(*c, known);
                    if (!issues.empty()) {
                        said.push_back(*when);
                        FA_WARN("animation", "entity '{}' Animator: `when` {} {}", w.id_of(e), issues.front().message,
                                issues.front().hint);
                    } else if (quiet.size() < kQuiet) {
                        quiet.push_back(*when);
                    }
                }
            }
            if (!holds) continue;
        }
        out.to = *to;
        out.fade = number_at(t, "fade", 0.2f, boolFade);
        out.sync = bool_at(t, "sync", false);
        return true;
    }
    return false;
}

}  // namespace fa
