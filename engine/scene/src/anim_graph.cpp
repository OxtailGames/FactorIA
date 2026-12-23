#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/anim_layers.h"

#include <algorithm>
#include <cctype>
#include <cmath>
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

void wrong_type(Issues& out, bool inFile, std::string pointer, const std::string& field, const char* type,
                const Json& got, std::string hint) {
    problem(out, inFile, std::move(pointer),
            std::format("{} must be {}, got {}", field, type, describe_json_value(got)), std::move(hint));
}

const std::vector<std::string>& interrupt_names() {
    static const std::vector<std::string> names{"none", "source", "destination", "any"};
    return names;
}

void check_curve(Issues& out, bool inFile, const std::string& pointer, const Json& curve, const std::string& name) {
    if (!curve.is_string()) {
        wrong_type(out, inFile, pointer, "`curve` of " + name, "a string", curve, "Example: \"curve\": \"inOut\".");
        return;
    }
    const std::string& value = curve.get_ref<const std::string&>();
    if (!contains(clip_ease_names(), value))
        problem(out, inFile, pointer, std::format("`curve` of {} is '{}', which is no curve", name, value),
                did_you_mean(value, clip_ease_names()));
}

void check_fade(Issues& out, bool inFile, const std::string& at, const std::string& name, const Json& t) {
    const auto fade = t.find("fade");
    if (fade == t.end() || fade->is_number()) return;
    const std::string here = at + "/fade";
    if (!fade->is_object()) {
        wrong_type(out, inFile, here, "`fade` of " + name, "a number of seconds, or an object", *fade,
                   "Example: \"fade\": 0.2, or \"fade\": {\"time\": 0.2, \"curve\": \"inOut\"}.");
        return;
    }
    unknown_keys(out, inFile, here, *fade, {"time", "curve", "from"}, ("`fade` of " + name).c_str());
    if (auto v = fade->find("time"); v != fade->end() && !v->is_number())
        wrong_type(out, inFile, here + "/time", "`fade.time` of " + name, "a number of seconds", *v,
                   "Example: \"time\": 0.2.");
    if (auto v = fade->find("curve"); v != fade->end()) {
        check_curve(out, inFile, here + "/curve", *v, name);
        if (auto outer = t.find("curve"); outer != t.end() && *outer != *v)
            problem(out, inFile, here + "/curve", name + " has two different curves",
                    "Say `curve` once, on the transition or in its `fade`.");
    }
    if (auto v = fade->find("from"); v != fade->end() && !(v->is_string() && v->get<std::string>() == "frozen"))
        problem(out, inFile, here + "/from", std::format("`fade.from` of {} must be \"frozen\"", name),
                "Write \"from\": \"frozen\" to fade from the pose as it was, or leave it out.");
}

// One level's transitions; `pointer` is where the array is.
void check_transition_list(Issues& out, bool inFile, const std::string& pointer, const Json& transitions) {
    if (!transitions.is_array()) {
        wrong_type(out, inFile, pointer, "`transitions`", "an array", transitions,
                   "Example: [{\"from\": \"idle\", \"to\": \"walk\", \"when\": \"speed > 0.1\"}].");
        return;
    }
    for (std::size_t i = 0; i < transitions.size(); ++i) {
        const Json& t = transitions[i];
        const std::string at = pointer + "/" + std::to_string(i);
        const std::string name = std::format("transition {}", i);
        if (!t.is_object()) {
            wrong_type(out, inFile, at, name, "an object", t,
                       "Example: {\"to\": \"walk\", \"when\": \"speed > 0.1\"}.");
            continue;
        }
        unknown_keys(
            out, inFile, at, t,
            {"from", "to", "when", "onFinish", "fade", "sync", "exitTime", "curve", "offset", "interrupt", "onExit"},
            name.c_str());
        for (const char* key : {"from", "to", "when", "onExit"})
            if (auto v = t.find(key); v != t.end() && !v->is_string())
                wrong_type(out, inFile, at + "/" + key, std::format("`{}` of {}", key, name), "a string", *v,
                           key == std::string_view("when") ? "Example: \"when\": \"speed > 0.1\"."
                                                           : "Name a state of `states`.");
        for (const char* key : {"onFinish", "sync"})
            if (auto v = t.find(key); v != t.end() && !v->is_boolean())
                wrong_type(out, inFile, at + "/" + key, std::format("`{}` of {}", key, name), "true or false", *v,
                           std::format("Example: \"{}\": true.", key));
        for (const char* key : {"exitTime", "offset"})
            if (auto v = t.find(key); v != t.end() && !(v->is_number() && v->get<double>() >= 0.0))
                wrong_type(out, inFile, at + "/" + key, std::format("`{}` of {}", key, name),
                           "a number of cycles, 0 or more", *v,
                           std::format("Example: \"{}\": 0.75 (three quarters of the way through).", key));
        check_fade(out, inFile, at, name, t);
        if (auto v = t.find("curve"); v != t.end()) check_curve(out, inFile, at + "/curve", *v, name);
        if (auto v = t.find("interrupt"); v != t.end()) {
            if (!v->is_string())
                wrong_type(out, inFile, at + "/interrupt", "`interrupt` of " + name, "a string", *v,
                           "One of \"none\", \"source\", \"destination\" (the default), \"any\".");
            else if (const std::string& value = v->get_ref<const std::string&>(); !contains(interrupt_names(), value))
                problem(out, inFile, at + "/interrupt",
                        std::format("`interrupt` of {} is '{}', which is none of the four", name, value),
                        did_you_mean(value, interrupt_names()));
        }
        if (bool_at(t, "sync", false) && number_at(t, "offset", 0.0f, false) != 0.0f)
            problem(out, inFile, at + "/offset", name + " has both `sync` and `offset`",
                    "Each says where the new state starts: keep one.");
    }
}

void check_states(Issues& out, bool inFile, const std::string& pointer, const Json& states, int depth);

// What only a machine (a state with `states`) has, and what it may not have.
void check_machine(Issues& out, bool inFile, const std::string& at, const std::string& name, const Json& state,
                   int depth) {
    const Json& states = *state.find("states");
    if (!states.is_object() || states.empty()) {
        wrong_type(out, inFile, at + "/states", "`states` of " + name, "an object of named states", states,
                   "Example: {\"walk\": {\"clip\": \"Walk\"}}.");
        return;
    }
    if (depth >= kAnimMaxDepth) {
        problem(out, inFile, at + "/states",
                std::format("{} goes deeper than {} levels of states", name, kAnimMaxDepth),
                "Flatten some of the machines.");
        return;
    }
    check_states(out, inFile, at + "/states", states, depth + 1);
    for (const char* key : {"clip", "blend"})
        if (state.contains(key))
            problem(out, inFile, at + "/" + key, std::format("{} has both `states` and `{}`", name, key),
                    std::format("A machine plays through its states: remove `{}`, or give it to one of them.", key));
    for (const char* key : {"speed", "loop"})
        if (state.contains(key))
            problem(out, inFile, at + "/" + key,
                    std::format("`{}` of {} is ignored: a machine plays nothing itself", key, name),
                    "Give it to the states inside.", true);
    if (auto v = state.find("transitions"); v != state.end())
        check_transition_list(out, inFile, at + "/transitions", *v);
    if (auto v = state.find("history"); v != state.end() && !v->is_boolean())
        wrong_type(out, inFile, at + "/history", "`history` of " + name, "true or false", *v,
                   "Example: \"history\": true.");

    const std::vector<std::string> children = keys_of(states);
    const std::string entryHint = "Example: \"entry\": \"" + children.front() + "\".";
    auto child_name = [&](const std::string& pointer, const std::string& value) {
        if (!contains(children, value))
            problem(out, inFile, pointer,
                    std::format("`entry` of {} names '{}', which is not one of its states", name, value),
                    did_you_mean(value, children));
    };
    const auto entry = state.find("entry");
    if (entry == state.end()) {
        problem(out, inFile, at, name + " is a machine without `entry`", entryHint);
    } else if (entry->is_string()) {
        child_name(at + "/entry", entry->get_ref<const std::string&>());
    } else if (entry->is_array() && !entry->empty()) {
        for (std::size_t i = 0; i < entry->size(); ++i) {
            const Json& choice = (*entry)[i];
            const std::string here = at + "/entry/" + std::to_string(i);
            const std::string* to = choice.is_object() ? string_at(choice, "to") : nullptr;
            if (!to) {
                problem(out, inFile, here, "a choice of `entry` is {\"when\": a condition, \"to\": a state}",
                        "Example: {\"when\": \"armed\", \"to\": \"" + children.front() + "\"}.");
                continue;
            }
            unknown_keys(out, inFile, here, choice, {"when", "to"}, "a choice of `entry`");
            child_name(here + "/to", *to);
            const auto when = choice.find("when");
            if (when != choice.end() && !when->is_string())
                wrong_type(out, inFile, here + "/when", "`when`", "a string", *when, "Example: \"when\": \"armed\".");
            const bool open = when == choice.end() || (when->is_string() && when->get<std::string>().empty());
            if (i + 1 == entry->size() && !open)
                problem(out, inFile, here + "/when",
                        std::format("the last choice of `entry` of {} has a `when`, so entering may find none", name),
                        "Add a last choice with `to` alone.");
            if (i + 1 < entry->size() && open)
                problem(
                    out, inFile, here,
                    std::format("this choice of `entry` of {} has no `when`, so the later ones are never taken", name),
                    "Move it to the end.", true);
        }
    } else {
        wrong_type(out, inFile, at + "/entry", "`entry` of " + name, "a state name or a list of choices", *entry,
                   entryHint);
    }
}

void check_states(Issues& out, bool inFile, const std::string& pointer, const Json& states, int depth) {
    const bool hasMachines =
        depth > 1 || std::any_of(states.begin(), states.end(), [](const Json& v) { return v.contains("states"); });
    for (auto it = states.begin(); it != states.end(); ++it) {
        const std::string at = pointer + "/" + pointer_key(it.key());
        const std::string name = "state '" + it.key() + "'";
        if (!it->is_object()) {
            wrong_type(out, inFile, at, name, "an object", *it, "Example: {\"clip\": \"Idle\", \"loop\": true}.");
            continue;
        }
        if (hasMachines && it.key().find('/') != std::string::npos)
            problem(out, inFile, at, name + " has a '/' in its name, which separates the levels of a path",
                    "Rename it.", true);
        unknown_keys(
            out, inFile, at, *it,
            {"clip", "loop", "speed", "onEnter", "onExit", "blend", "states", "transitions", "entry", "history"},
            name.c_str());
        for (const char* key : {"clip", "onEnter", "onExit"})
            if (auto v = it->find(key); v != it->end() && !v->is_string())
                wrong_type(out, inFile, at + "/" + key, std::format("`{}` of {}", key, name), "a string", *v,
                           "Example: \"" + std::string(key) + "\": \"walk\".");
        if (auto v = it->find("loop"); v != it->end() && !v->is_boolean())
            wrong_type(out, inFile, at + "/loop", "`loop` of " + name, "true or false", *v,
                       "Example: \"loop\": false.");
        if (auto v = it->find("speed"); v != it->end() && !v->is_number()) {
            const std::string example =
                "Example: \"speed\": 1.5, \"speed\": \"pace\" or \"speed\": {\"param\": \"pace\", \"scale\": 0.5}.";
            if (v->is_object()) {
                unknown_keys(out, inFile, at + "/speed", *v, {"param", "scale", "min", "max"},
                             ("`speed` of " + name).c_str());
                if (!string_at(*v, "param"))
                    problem(out, inFile, at + "/speed", "`speed` of " + name + " names no `param`", example);
                for (const char* key : {"scale", "min", "max"})
                    if (auto n = v->find(key); n != v->end() && !n->is_number())
                        wrong_type(out, inFile, at + "/speed/" + key, std::format("`speed.{}` of {}", key, name),
                                   "a number", *n, example);
                if (number_at(*v, "min", -100.0f, false) > number_at(*v, "max", 100.0f, false))
                    problem(out, inFile, at + "/speed/min", "`speed.min` of " + name + " is above its `max`",
                            "Swap them.");
            } else if (!v->is_string()) {
                wrong_type(out, inFile, at + "/speed", "`speed` of " + name,
                           "a number, a parameter name or {param, scale, min, max}", *v, example);
            }
        }
        if (auto v = it->find("blend"); v != it->end() && !it->contains("states")) {
            if (it->contains("clip"))
                problem(out, inFile, at + "/blend", name + " has both `clip` and `blend`",
                        "A state plays one or the other: remove `clip`.");
            AnimBlendDef def;
            for (AnimGraphIssue issue : read_anim_blend(*v, at + "/blend", def)) {
                issue.inFile = inFile;
                out.push_back(std::move(issue));
            }
        }
        if (it->contains("states")) {
            check_machine(out, inFile, at, name, *it, depth);
        } else {
            for (const char* key : {"transitions", "entry", "history"})
                if (it->contains(key))
                    problem(out, inFile, at + "/" + key, std::format("{} has `{}` but no `states`", name, key),
                            "Only a machine has it: give the state its `states`, or remove the key.");
        }
    }
}

// The types of one machine's three parts (null = none). `what` of a wrong value says what it does at run time.
void check_structure(Issues& out, bool inFile, const Json* params, const Json* states, const Json* transitions) {
    if (params && !params->is_null()) {
        if (!params->is_object())
            wrong_type(out, inFile, "/params", "`params`", "an object of parameters and their start values", *params,
                       "Example: {\"speed\": 0, \"grounded\": true}.");
        else
            for (auto it = params->begin(); it != params->end(); ++it)
                if (!it->is_number() && !it->is_boolean())
                    wrong_type(out, inFile, "/params/" + pointer_key(it.key()), "parameter '" + it.key() + "'",
                               "a number or a boolean", *it, "Example: \"" + it.key() + "\": 0.");
    }
    if (states && !states->is_null()) {
        if (!states->is_object())
            wrong_type(out, inFile, "/states", "`states`", "an object of named states", *states,
                       "Example: {\"idle\": {\"clip\": \"Idle\"}}.");
        else
            check_states(out, inFile, "/states", *states, 1);
    }
    if (transitions && !transitions->is_null()) check_transition_list(out, inFile, "/transitions", *transitions);
}

struct MergedTransition {
    const Json* transition;
    bool inFile;
    std::size_t index;  // in the array it comes from
};

// What an inline transition replaces: the file's with the same `from` and `to` (and `onExit`).
std::pair<std::string, std::string> transition_pair(const Json& t) {
    const std::string* from = string_at(t, "from");
    const std::string* to = string_at(t, "to");
    std::string left = from ? *from : std::string("*");
    if (const std::string* machine = string_at(t, "onExit")) left = "onExit\n" + *machine;
    return {std::move(left), to ? *to : std::string()};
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

// The `masks` and `layers` of a graph file.
void read_graph_layers(Issues& out, const Json& json, AnimGraphAsset& asset) {
    if (auto it = json.find("masks"); it != json.end()) {
        if (!it->is_object()) {
            problem(out, true, "/masks", "`masks` must be an object, name -> mask, got " + describe_json_value(*it),
                    "Example: {\"upper\": {\"bones\": [\"spine*\"]}}.");
        } else {
            asset.masks = *it;
            for (auto m = it->begin(); m != it->end(); ++m) {
                AnimMaskDef mask;
                for (AnimGraphIssue issue : read_anim_mask(*m, "/masks/" + pointer_key(m.key()), mask)) {
                    issue.inFile = true;
                    out.push_back(std::move(issue));
                }
            }
        }
    }
    if (auto it = json.find("layers"); it != json.end()) {
        std::vector<AnimLayerDef> layers;
        for (AnimGraphIssue issue : read_anim_layers(*it, asset.masks, "/layers", layers)) {
            issue.inFile = true;
            out.push_back(std::move(issue));
        }
        asset.layers = *it;
    }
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
    unknown_keys(issues, true, "", json,
                 {"$schema", "format", "params", "states", "transitions", "markers", "layers", "masks", "editor"},
                 "the graph");  // `editor`: what tools keep (node positions); not read, and left out of exports
    if (auto it = json.find("markers"); it != json.end()) read_graph_markers(issues, *it, out.markers);
    read_graph_layers(issues, json, out);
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

namespace {

// One level of states: the outermost one, or those of a machine.
struct CheckLevel {
    std::string prefix;  // of its paths: "", "locomotion/", ...
    const Json* states = nullptr;
    std::string pointer;  // of `states`
    std::string root;     // the outermost state it is in, which says where it was written
    std::string name;     // of its machine
    int parent = -1;      // the level of its machine
};

struct CheckTransition {
    const Json* t = nullptr;
    bool inFile = false;
    std::string pointer;
    int level = 0;
};

// Where a `to` of a level leads.
struct CheckTarget {
    bool exit = false;
    std::string path;  // empty (and not exit): nowhere
};

CheckTarget check_target(const Json& all, const CheckLevel& level, const std::string& to) {
    if (to == "exit" && !level.states->contains(to)) return {true, {}};
    if (to.starts_with('/') && !level.states->contains(to)) {
        const std::string rest = to.substr(1);
        return {false, anim_find_state(all, rest) ? rest : std::string()};
    }
    return {false, level.states->contains(to) ? level.prefix + to : std::string()};
}

// Whether `path` is `machine` or a state inside it.
bool path_within(const std::string& path, const std::string& machine) {
    return path == machine ||
           (path.size() > machine.size() && path.starts_with(machine) && path[machine.size()] == '/');
}

// The name `path` has at the level whose prefix is `prefix` ("" when it is not inside it).
std::string name_at(const std::string& path, const std::string& prefix) {
    if (!path.starts_with(prefix)) return {};
    return path.substr(prefix.size(), path.find('/', prefix.size()) - prefix.size());
}

bool has_condition(const Json& t) {
    const std::string* when = string_at(t, "when");
    return (when && !when->empty()) || bool_at(t, "onFinish", false) || t.contains("exitTime");
}

// Whether `first`, tried before `later`, takes every step on which `later` could. Only what can be told from the text.
bool shadows(const Json& all, const std::vector<CheckLevel>& levels, const CheckTransition& first,
             const CheckTransition& later) {
    const Json &a = *first.t, &b = *later.t;
    const CheckLevel &la = levels[std::size_t(first.level)], &lb = levels[std::size_t(later.level)];
    if (!lb.prefix.starts_with(la.prefix)) return false;
    const std::string *toA = string_at(a, "to"), *toB = string_at(b, "to");
    if (!toA || !toB) return false;
    const std::string *exitA = string_at(a, "onExit"), *exitB = string_at(b, "onExit");
    const std::string *whenA = string_at(a, "when"), *whenB = string_at(b, "when");
    if (whenA && !whenA->empty() && (!whenB || *whenA != *whenB)) return false;
    if (bool_at(a, "onFinish", false) && !bool_at(b, "onFinish", false)) return false;
    if (a.contains("exitTime") &&
        !(b.contains("exitTime") && number_at(b, "exitTime", 0.0f, false) >= number_at(a, "exitTime", 0.0f, false)))
        return false;
    const CheckTarget target = check_target(all, la, *toA);
    if (target.exit || target.path.empty()) return false;  // an `exit` may find no `onExit` that holds
    if (exitA || exitB) return exitA && exitB && *exitA == *exitB && first.level == later.level;
    if (!has_condition(a)) return false;  // it never fires
    const std::string* fromA = string_at(a, "from");
    const std::string* fromB = string_at(b, "from");
    const bool anyA = !fromA || *fromA == "*", anyB = !fromB || *fromB == "*";
    if (!anyA) {
        const std::string covered =
            first.level == later.level ? (anyB ? std::string() : *fromB) : name_at(lb.prefix, la.prefix);
        if (*fromA != covered) return false;
    }
    // A transition is not taken into the state that plays: `first` must not stand back where `later` would not.
    if (anyB) {
        const CheckTarget other = check_target(all, lb, *toB);
        return !other.exit && other.path == target.path;
    }
    const std::string state = lb.prefix + *fromB;
    return !path_within(state, target.path) && !path_within(target.path, state);
}

// Everything that needs the machine as a whole: names, targets, conditions, clips, what can be reached and left.
void check_machine_semantics(Issues& issues, const AnimGraphCheck& in, const Json& states,
                             const std::vector<MergedTransition>& merged, const std::vector<std::string>& known) {
    const Json* fileStates = in.file ? &in.file->states : nullptr;
    auto in_file_state = [&](const std::string& root) {
        return fileStates && fileStates->contains(root) &&
               !(in.states && in.states->is_object() && in.states->contains(root));
    };
    auto check_clip = [&](const CheckLevel& level, const std::string& path, const std::string& clip,
                          const std::string& pointer) {
        if (in.clips && !clip.empty() && !contains(*in.clips, clip))
            entity_problem(issues, in_file_state(level.root), pointer,
                           std::format("state '{}' plays '{}', which is not a clip of this Animator", path, clip),
                           did_you_mean(clip, *in.clips));
    };
    auto check_when = [&](bool inFile, const std::string& pointer, const std::string& when) {
        const std::shared_ptr<const AnimCondition> compiled = compile_anim_condition(when);
        for (AnimGraphIssue issue : anim_condition_issues(*compiled, known)) {
            issue.ofEntity = compiled->valid;  // a syntax error is the text's own; a name depends on the parameters
            issue.inFile = inFile;
            issue.pointer = pointer;
            issues.push_back(std::move(issue));
        }
    };
    std::vector<CheckLevel> levels{{"", &states, "/states", "", "", -1}};
    for (std::size_t li = 0; li < levels.size(); ++li) {
        const CheckLevel level = levels[li];
        for (auto it = level.states->begin(); it != level.states->end(); ++it) {
            const Json& state = *it;
            if (!state.is_object()) continue;
            const std::string path = level.prefix + it.key();
            const std::string at = level.pointer + "/" + pointer_key(it.key());
            const std::string root = level.parent < 0 ? it.key() : level.root;
            const CheckLevel here{level.prefix, level.states, level.pointer, root, level.name, level.parent};
            if (const Json* sub = anim_sub_states(state)) {
                if (std::count(path.begin(), path.end(), '/') + 1 < kAnimMaxDepth)
                    levels.push_back({path + "/", sub, at + "/states", root, it.key(), int(li)});
                if (const auto entry = state.find("entry"); entry != state.end() && entry->is_array())
                    for (std::size_t i = 0; i < entry->size(); ++i)
                        if ((*entry)[i].is_object())
                            if (const std::string* when = string_at((*entry)[i], "when"); when && !when->empty())
                                check_when(in_file_state(root), at + "/entry/" + std::to_string(i) + "/when", *when);
                continue;
            }
            const AnimStateDef def = anim_state_def(state, true);
            if (def.speedParam && !contains(known, *def.speedParam))
                entity_problem(
                    issues, in_file_state(root), at + "/speed",
                    std::format("`speed` of state '{}' names '{}', which is not a parameter", path, *def.speedParam),
                    "Declare it in `params`. " + did_you_mean(*def.speedParam, known));
            if (def.loopIsBool && !def.loop && state.contains("speed") &&
                (def.speedParam ? def.speedMax <= 0.0f || def.speedMin < 0.0f || def.speedScale < 0.0f
                                : def.speed <= 0.0f))
                problem(issues, in_file_state(root), at + "/speed",
                        std::format("state '{}' does not loop, and only a clip that loops can stand still or play "
                                    "backwards",
                                    path),
                        "Keep its speed above 0, or let it loop.", true);
            const auto blend = state.find("blend");
            if (blend == state.end()) {
                if (const std::string* clip = string_at(state, "clip")) check_clip(here, path, *clip, at + "/clip");
                continue;
            }
            if (in.clips2d) {
                entity_problem(issues, in_file_state(root), at + "/blend",
                               std::format("state '{}' has a `blend`, which only a 3D (glTF) Animator plays", path),
                               "Give the state a `clip`: blend spaces of 2D clips are not supported.");
                continue;
            }
            AnimBlendDef blendDef;
            read_anim_blend(*blend, at + "/blend", blendDef);  // what is wrong with its shape is a structure issue
            for (const auto& [key, param] : {std::pair{"x", &blendDef.x}, std::pair{"y", &blendDef.y}})
                if (!param->empty() && !contains(known, *param))
                    entity_problem(issues, in_file_state(root), at + "/blend/" + key,
                                   std::format("`{}` names '{}', which is not a parameter", key, *param),
                                   "Declare it in `params`. " + did_you_mean(*param, known));
            for (const AnimBlendPoint& point : blendDef.points)
                check_clip(here, path, point.clip, at + "/blend/points");
        }
    }
    if (in.file && in.clips && in.file->markers.is_object())
        for (auto it = in.file->markers.begin(); it != in.file->markers.end(); ++it)
            if (!contains(*in.clips, it.key()))
                entity_problem(issues, true, "/markers/" + pointer_key(it.key()),
                               std::format("markers for '{}', which is not a clip of this Animator", it.key()),
                               did_you_mean(it.key(), *in.clips), true);

    // Every transition, in the order in which they are tried: the outer levels first.
    std::vector<CheckTransition> all;
    for (const MergedTransition& m : merged)
        if (m.transition->is_object())
            all.push_back({m.transition, m.inFile, "/transitions/" + std::to_string(m.index), 0});
    for (std::size_t li = 1; li < levels.size(); ++li) {
        const CheckLevel& level = levels[li];
        const Json* machine =
            anim_find_state(states, std::string_view(level.prefix).substr(0, level.prefix.size() - 1));
        if (!machine) continue;
        const auto list = machine->find("transitions");
        if (list == machine->end() || !list->is_array()) continue;
        const std::string pointer =
            level.pointer.substr(0, level.pointer.size() - std::strlen("states")) + "transitions/";
        for (std::size_t i = 0; i < list->size(); ++i)
            if ((*list)[i].is_object())
                all.push_back({&(*list)[i], in_file_state(level.root), pointer + std::to_string(i), int(li)});
    }

    // The `onExit` transitions that decide where leaving `level` goes.
    auto has_exit_of = [&](int level) {
        const CheckLevel& machine = levels[std::size_t(level)];
        return std::any_of(all.begin(), all.end(), [&](const CheckTransition& u) {
            const std::string* left = string_at(*u.t, "onExit");
            return u.level == machine.parent && left && *left == machine.name;
        });
    };

    for (const CheckTransition& c : all) {
        const Json& t = *c.t;
        const CheckLevel& level = levels[std::size_t(c.level)];
        const std::vector<std::string> names = keys_of(*level.states);
        const std::string* from = string_at(t, "from");
        const std::string* to = string_at(t, "to");
        const std::string* left = string_at(t, "onExit");
        if (!to || to->empty()) {
            if (!t.contains("to") || to)
                problem(issues, c.inFile, c.pointer, "the transition has no `to`, so it never fires",
                        "Name the state it goes to.");
        } else {
            const CheckTarget target = check_target(states, level, *to);
            if (target.exit && c.level == 0) {
                problem(issues, c.inFile, c.pointer + "/to",
                        "`to` is \"exit\", which only means something inside a machine", "Name the state it goes to.");
            } else if (target.exit) {
                if (!has_exit_of(c.level))
                    problem(issues, c.inFile, c.pointer + "/to",
                            std::format("`to` is \"exit\", but no transition has \"onExit\": \"{}\" to say where it "
                                        "goes",
                                        level.name),
                            "Add one next to that machine.", true);
                for (const char* key : {"fade", "curve", "offset", "sync", "interrupt"})
                    if (t.contains(key))
                        problem(issues, c.inFile, c.pointer + "/" + key,
                                std::format("`{}` is ignored on a transition to \"exit\"", key),
                                std::format("Say it on the \"onExit\": \"{}\" transition.", level.name), true);
            } else if (target.path.empty()) {
                std::string hint = did_you_mean(*to, names);
                if (c.level > 0 && anim_find_state(states, *to))
                    hint = std::format("For the state of that path write \"/{}\".", *to);
                entity_problem(issues, c.inFile, c.pointer + "/to",
                               std::format("`to` names '{}', which is not a state", *to), hint);
            }
        }
        if (left && !(level.states->contains(*left) && anim_sub_states((*level.states)[*left])))
            entity_problem(issues, c.inFile, c.pointer + "/onExit",
                           std::format("`onExit` names '{}', which is not a machine of this level", *left),
                           did_you_mean(*left, names));
        if (from && *from != "*" && !contains(names, *from))
            entity_problem(issues, c.inFile, c.pointer + "/from",
                           std::format("`from` names '{}', which is not a state", *from),
                           did_you_mean(*from, names) + " \"*\" (the default) is any state.");

        if (const auto exitTime = t.find("exitTime");
            exitTime != t.end() && exitTime->is_number() && from && level.states->contains(*from)) {
            const Json& source = (*level.states)[*from];
            if (source.is_object() && !anim_sub_states(source)) {
                const AnimStateDef def = anim_state_def(source, true);
                const bool stands = def.speedParam ? def.speedMin == 0.0f && def.speedMax == 0.0f : def.speed == 0.0f;
                if (stands || (!def.clip && !def.blend))
                    entity_problem(issues, c.inFile, c.pointer + "/exitTime",
                                   std::format("`exitTime` waits for state '{}', which never advances ({})", *from,
                                               stands ? "its speed is 0" : "it plays no clip"),
                                   "Use `when`, or give the state something that plays.");
                else if (def.loopIsBool && !def.loop && exitTime->get<double>() > 1.0)
                    problem(issues, c.inFile, c.pointer + "/exitTime",
                            std::format("`exitTime` is above 1, and state '{}' does not loop, so it never gets there",
                                        *from),
                            "Use 1 at most, or let the state loop.", true);
            }
        }

        const std::string* when = string_at(t, "when");
        if (!when || when->empty()) {
            if (!left && !has_condition(t) && (!t.contains("when") || when))
                problem(issues, c.inFile, c.pointer, "the transition has no condition, so it never fires",
                        "Give it a `when` (\"speed > 0.1\", a trigger name), \"onFinish\": true or \"exitTime\".");
            continue;
        }
        check_when(c.inFile, c.pointer + "/when", *when);
    }

    // Quadratic, so only for graphs somebody can have written.
    constexpr std::size_t kCompared = 2000;
    for (std::size_t j = 1; j < all.size() && all.size() <= kCompared; ++j)
        for (std::size_t i = 0; i < j; ++i)
            if (shadows(states, levels, all[i], all[j])) {
                problem(issues, all[j].inFile, all[j].pointer,
                        std::format("the transition never wins: the one at {} is tried first and holds whenever it "
                                    "does",
                                    all[i].pointer),
                        "Remove it, put it first, or give the other a narrower `when`.", true);
                break;
            }

    if (states.empty()) return;
    if (!in.state.empty() && !states.contains(in.state) && !anim_find_state(states, in.state))
        problem(issues, false, "/state", std::format("`state` is '{}', which is not a state", in.state),
                did_you_mean(in.state, anim_state_paths(states)) + " Empty means the first state.");

    // Reachability from the start state over the transitions that can fire.
    std::vector<std::string> reached, playing;
    auto enter = [&](auto&& self, const std::string& path, int depth) -> void {
        const Json* state = anim_find_state(states, path);
        if (!state || depth > kAnimMaxDepth) return;
        for (std::size_t end = path.find('/'); end != std::string::npos; end = path.find('/', end + 1))
            if (!contains(reached, path.substr(0, end))) reached.push_back(path.substr(0, end));
        if (!contains(reached, path)) reached.push_back(path);
        const Json* sub = anim_sub_states(*state);
        if (!sub) {
            if (!contains(playing, path)) playing.push_back(path);
            return;
        }
        std::vector<std::string> choices;
        const auto entry = state->find("entry");
        if (entry != state->end() && entry->is_string()) choices.push_back(entry->get<std::string>());
        if (entry != state->end() && entry->is_array())
            for (const Json& choice : *entry)
                if (choice.is_object())
                    if (const std::string* to = string_at(choice, "to")) choices.push_back(*to);
        if (std::none_of(choices.begin(), choices.end(), [&](const std::string& n) { return sub->contains(n); }))
            choices.push_back(sub->begin().key());
        for (const std::string& name : choices)
            if (sub->contains(name)) self(self, path + "/" + name, depth + 1);
    };
    enter(enter, anim_start_state(states, in.state), 0);
    for (std::size_t i = 0; i < playing.size(); ++i) {
        const std::string current = playing[i];
        for (const CheckTransition& c : all) {
            const CheckLevel& level = levels[std::size_t(c.level)];
            const std::string name = name_at(current, level.prefix);
            const std::string* from = string_at(*c.t, "from");
            const std::string* to = string_at(*c.t, "to");
            if (name.empty() || !to || string_at(*c.t, "onExit") || !has_condition(*c.t) ||
                (from && *from != "*" && *from != name))
                continue;
            CheckTarget target = check_target(states, level, *to);
            if (!target.exit) {
                if (!target.path.empty()) enter(enter, target.path, 0);
                continue;
            }
            // Out through the `onExit` transitions, which may leave further machines.
            std::vector<int> left{c.level};
            for (std::size_t k = 0; k < left.size(); ++k) {
                const CheckLevel& machine = levels[std::size_t(left[k])];
                if (machine.parent < 0) continue;
                for (const CheckTransition& u : all) {
                    const std::string* of = string_at(*u.t, "onExit");
                    const std::string* next = string_at(*u.t, "to");
                    if (u.level != machine.parent || !of || *of != machine.name || !next) continue;
                    target = check_target(states, levels[std::size_t(u.level)], *next);
                    if (target.exit)
                        left.push_back(u.level);
                    else if (!target.path.empty())
                        enter(enter, target.path, 0);
                }
            }
        }
    }
    for (const CheckLevel& level : levels) {
        if (level.parent >= 0 && !contains(reached, level.prefix.substr(0, level.prefix.size() - 1))) continue;
        for (auto it = level.states->begin(); it != level.states->end(); ++it)
            if (!contains(reached, level.prefix + it.key()))
                entity_problem(issues, in_file_state(level.parent < 0 ? it.key() : level.root),
                               level.pointer + "/" + pointer_key(it.key()),
                               std::format("no transition leads from the start state to '{}'", level.prefix + it.key()),
                               "Add a transition with `to` naming it, or remove the state.", true);
    }

    // A machine that nothing leaves, with states next to it that are then never reached from inside.
    for (std::size_t li = 1; li < levels.size(); ++li) {
        const CheckLevel& level = levels[li];
        const CheckLevel& above = levels[std::size_t(level.parent)];
        const std::string machine = level.prefix.substr(0, level.prefix.size() - 1);
        if (above.states->size() < 2 || !contains(reached, machine)) continue;
        const bool leaves = std::any_of(all.begin(), all.end(), [&](const CheckTransition& c) {
            const CheckLevel& of = levels[std::size_t(c.level)];
            const std::string* to = string_at(*c.t, "to");
            if (!to || (!string_at(*c.t, "onExit") && !has_condition(*c.t))) return false;
            const CheckTarget target = check_target(states, of, *to);
            const bool inside = of.prefix.starts_with(level.prefix);
            if (!inside) {
                // A transition of a level around it that applies while it plays.
                const std::string name = name_at(machine, of.prefix);
                const std::string* from = string_at(*c.t, "from");
                if (name.empty() || string_at(*c.t, "onExit") || (from && *from != "*" && *from != name)) return false;
            }
            if (target.exit) return !inside || (of.prefix == level.prefix && has_exit_of(int(li)));
            return !target.path.empty() && !path_within(target.path, machine);
        });
        if (!leaves)
            entity_problem(issues, in_file_state(level.root), level.pointer.substr(0, level.pointer.size() - 7),
                           std::format("nothing leaves the machine '{}'", machine),
                           std::format("Add a transition from \"{}\", or one to \"exit\" inside it with an \"onExit\": "
                                       "\"{}\" next to it.",
                                       level.name, level.name),
                           true);
    }
}

}  // namespace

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
    check_machine_semantics(issues, in, states, transitions, known);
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

constexpr int kPollCalls = 15;  // as the 2D clip files (clip_animator.cpp)

// Merges again what changed, and records in `a.rt.graph` what a started machine has to do about it.
void rebuild_graph(World& w, Entity e, Animator& a, bool poll) {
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
    if (const Json* was =
            reload && !a.state.empty() && before.is_object() ? anim_find_state(before, a.state) : nullptr) {
        const Json* now = anim_find_state(g.states, a.state);
        if (!now)
            g.stateGone = true;
        else if (*now != *was)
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
    const Json* found = anim_find_state(*m.states, a.state);
    if (!found || anim_sub_states(*found)) {  // gone, or a machine now: it is entered
        out.enter = true;
        out.state = a.state;
        if (!found) {
            // The innermost machine of the path that is still there, else the start state.
            std::size_t cut = out.state.rfind('/');
            for (; cut != std::string::npos; cut = out.state.rfind('/')) {
                out.state.resize(cut);
                const Json* machine = anim_find_state(*m.states, out.state);
                if (machine && anim_sub_states(*machine)) break;
            }
            if (cut == std::string::npos) out.state = anim_start_state(*m.states, a.state);
        }
        if (change.stateGone)
            FA_WARN("animation", "entity '{}' Animator: state '{}' is gone from graph '{}'; playing '{}'", w.id_of(e),
                    a.state, a.graph, out.state);
    } else if (change.stateChanged) {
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

void anim_graph_refresh(World& w, Entity e, Animator& a) {
    if (a.graph.empty() && !a.rt.graph.built) return;
    a.rt.graph.sincePoll = kPollCalls;
    rebuild_graph(w, e, a, true);
    if (a.rt.graph.reloaded) add_new_params(a);
}

AnimStateDef anim_state_def(const Json& state, bool boolSpeed) {
    AnimStateDef def;
    def.clip = string_at(state, "clip");
    def.onEnter = string_at(state, "onEnter");
    def.onExit = string_at(state, "onExit");
    auto loop = state.find("loop");
    def.hasLoop = loop != state.end();
    def.loopIsBool = def.hasLoop && loop->is_boolean();
    def.loop = def.loopIsBool ? loop->get<bool>() : true;
    def.speed = number_at(state, "speed", 1.0f, boolSpeed);
    if (auto speed = state.find("speed"); speed != state.end()) {
        if (speed->is_string()) {
            def.speedParam = speed->get_ptr<const std::string*>();
        } else if (speed->is_object()) {
            def.speedParam = string_at(*speed, "param");
            def.speedScale = number_at(*speed, "scale", 1.0f, false);
            def.speedMin = number_at(*speed, "min", def.speedMin, false);
            def.speedMax = number_at(*speed, "max", def.speedMax, false);
        }
    }
    if (auto blend = state.find("blend"); blend != state.end()) def.blend = &*blend;
    return def;
}

float anim_state_speed(const AnimStateDef& def, const Json& values) {
    if (!def.speedParam) return def.speed;
    float v = 1.0f;
    if (values.is_object())
        if (const auto it = values.find(*def.speedParam); it != values.end()) {
            if (it->is_number()) v = it->get<float>();
            if (it->is_boolean()) v = it->get<bool>() ? 1.0f : 0.0f;
        }
    v *= def.speedScale;
    if (!std::isfinite(v)) return 0.0f;
    // As std::clamp, and defined when a graph gives `min` above `max` (`validate` says so).
    return std::max(def.speedMin, std::min(def.speedMax, v));
}

float anim_directed_speed(const AnimStateDef& def, float speed, bool loop, bool content, bool& reverse) {
    reverse = content && speed < 0.0f && loop;
    if (reverse) return -speed;
    return def.speedParam && speed < 0.0f ? 0.0f : speed;
}

}  // namespace fa
