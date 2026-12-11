#include "fa/scene/expr.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>

#include "fa/core/strings.h"

namespace fa {

// ------------------------------------------------------------------------------------------------------------- values --

ExprValue ExprValue::from_number(double v) {
    ExprValue r;
    r.kind = Kind::Number;
    r.number = v;
    return r;
}
ExprValue ExprValue::from_text(std::string v) {
    ExprValue r;
    r.kind = Kind::Text;
    r.text = std::move(v);
    return r;
}
ExprValue ExprValue::from_bool(bool v) {
    ExprValue r;
    r.kind = Kind::Bool;
    r.boolean = v;
    return r;
}

std::optional<ExprValue> ExprValue::from_json(const Json& j) {
    if (j.is_boolean()) return from_bool(j.get<bool>());
    if (j.is_number()) return from_number(j.get<double>());
    if (j.is_string()) return from_text(j.get<std::string>());
    return std::nullopt;
}

Json ExprValue::to_json() const {
    switch (kind) {
        case Kind::Number:
            // A whole number is written as an integer (10, not 10.0): a saved variable reads back the way it was written.
            if (std::isfinite(number) && number == std::floor(number) && std::fabs(number) < 9007199254740992.0)
                return Json(static_cast<std::int64_t>(number));
            return Json(number);
        case Kind::Text: return Json(text);
        case Kind::Bool: return Json(boolean);
    }
    return Json();
}

std::string ExprValue::to_text() const {
    switch (kind) {
        case Kind::Number: return expr_format_number(number);
        case Kind::Text: return text;
        case Kind::Bool: return boolean ? "true" : "false";
    }
    return {};
}

namespace {

std::string quote_text(const std::string& s) {
    std::string out = "\"";
    for (const char c : s) {
        switch (c) {
            case '"': out += "\\\""; break;
            case '\\': out += "\\\\"; break;
            case '\n': out += "\\n"; break;
            case '\t': out += "\\t"; break;
            default: out += c;
        }
    }
    return out + "\"";
}

}  // namespace

std::string ExprValue::display() const { return kind == Kind::Text ? quote_text(text) : to_text(); }

bool ExprValue::operator==(const ExprValue& o) const {
    if (kind != o.kind) return false;
    switch (kind) {
        case Kind::Number: return number == o.number;
        case Kind::Text: return text == o.text;
        case Kind::Bool: return boolean == o.boolean;
    }
    return false;
}

const char* expr_kind_name(ExprValue::Kind k) {
    switch (k) {
        case ExprValue::Kind::Number: return "number";
        case ExprValue::Kind::Text: return "text";
        case ExprValue::Kind::Bool: return "bool";
    }
    return "number";
}

std::string expr_format_number(double v) {
    if (v == 0) return "0";  // also -0
    char buf[48];
    if (std::floor(v) == v && std::fabs(v) < 1e15)
        std::snprintf(buf, sizeof buf, "%.0f", v);
    else
        std::snprintf(buf, sizeof buf, "%.15g", v);
    std::string out = buf;
    std::replace(out.begin(), out.end(), ',', '.');  // a locale with a decimal comma
    return out;
}

std::string expr_issue_text(const ExprIssue& issue) {
    std::string out;
    if (issue.column > 0) out = "column " + std::to_string(issue.column) + ": ";
    out += issue.message;
    if (!issue.hint.empty()) out += " " + issue.hint;
    return out;
}

// ----------------------------------------------------------------------------------------------------------- functions --

std::span<const ExprFunction> expr_builtin_functions() {
    static const std::vector<ExprFunction> k = {
        {"abs", 1, 1, "abs(n): the number without its sign"},
        {"ceil", 1, 1, "ceil(n): the whole number at or above n"},
        {"clamp", 3, 3, "clamp(n, lo, hi): n, but not below lo and not above hi"},
        {"contains", 2, 2, "contains(text, part): true when `part` is somewhere in `text`"},
        {"floor", 1, 1, "floor(n): the whole number at or below n"},
        {"len", 1, 1, "len(text): the number of characters"},
        {"lower", 1, 1, "lower(text): the text with its ASCII letters in lower case"},
        {"max", 2, kExprVariadic, "max(a, b, ...): the largest number"},
        {"min", 2, kExprVariadic, "min(a, b, ...): the smallest number"},
        {"round", 1, 1, "round(n): the nearest whole number, halves away from zero"},
        {"sign", 1, 1, "sign(n): -1, 0 or 1"},
        {"sqrt", 1, 1, "sqrt(n): the square root (n may not be negative)"},
        {"str", 1, 1, "str(x): the value as text (3, 2.5, true)"},
        {"upper", 1, 1, "upper(text): the text with its ASCII letters in upper case"},
    };
    return k;
}

namespace {

struct ParseFail {
    ExprIssue issue;
};

// UTF-8 continuation bytes are not characters of their own.
bool is_continuation(char c) { return (static_cast<unsigned char>(c) & 0xC0) == 0x80; }

bool ident_start(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'; }
bool ident_char(char c) { return ident_start(c) || (c >= '0' && c <= '9'); }

constexpr double kPow10[] = {1e0,  1e1,  1e2,  1e3,  1e4,  1e5,  1e6,  1e7,  1e8,  1e9,  1e10, 1e11,
                             1e12, 1e13, 1e14, 1e15, 1e16, 1e17, 1e18, 1e19, 1e20, 1e21, 1e22};

struct Tok {
    enum Kind { Num, Str, Name, Var, Sym, End } kind = End;
    std::string text;  // Name / Var: the name; Str: the unescaped text; Sym: the symbol
    double num = 0;
    std::size_t pos = 0, end = 0;  // byte range in the source
};

class Parser {
public:
    Parser(std::string_view src, const ExprOptions& o) : src_(src), opt_(o) {
        col_.assign(src.size() + 1, 1);
        int c = 1;
        for (std::size_t i = 0; i <= src.size(); ++i) {
            col_[i] = c;
            if (i < src.size() && !is_continuation(src[i])) ++c;
        }
        // The column of a continuation byte is the one of its character: step back to the lead byte.
        for (std::size_t i = 1; i <= src.size(); ++i)
            if (i < src.size() && is_continuation(src[i])) col_[i] = col_[i - 1];
        for (const ExprFunction& f : expr_builtin_functions()) fnNames_.push_back(f.name);
        for (const ExprFunction& f : o.hostFunctions) fnNames_.push_back(f.name);
    }

    Expr run() {
        lex();
        Expr out;
        out.source = std::string(src_);
        if (toks_.size() == 1)
            fail_at(toks_[0], "the expression is empty", "Write a value, a variable or a comparison.");
        const int root = parse_or();
        if (cur().kind != Tok::End)
            fail_at(cur(), "unexpected " + describe(cur()) + " after the end of the expression",
                    "Join two conditions with `and` or `or`, and two values with an operator.");
        out.nodes = std::move(nodes_);
        out.root = root;
        return out;
    }

private:
    std::string_view src_;
    const ExprOptions& opt_;
    std::vector<int> col_;
    std::vector<std::string> fnNames_;
    std::vector<Tok> toks_;
    std::size_t at_ = 0;
    std::vector<ExprNode> nodes_;
    int depth_ = 0;

    int col_of(std::size_t pos) const { return col_[std::min(pos, src_.size())]; }
    int len_chars(std::size_t a, std::size_t b) const { return std::max(1, col_of(b) - col_of(a)); }

    [[noreturn]] void fail(std::size_t pos, std::size_t end, std::string message, std::string hint = {}) const {
        ExprIssue i;
        i.column = col_of(pos);
        i.length = len_chars(pos, end);
        i.message = std::move(message);
        i.hint = std::move(hint);
        throw ParseFail{std::move(i)};
    }
    [[noreturn]] void fail_at(const Tok& t, std::string message, std::string hint = {}) const {
        fail(t.pos, std::max(t.end, t.pos + 1), std::move(message), std::move(hint));
    }

    std::string describe(const Tok& t) const {
        switch (t.kind) {
            case Tok::End: return "the end of the expression";
            case Tok::Num: return "the number " + std::string(src_.substr(t.pos, t.end - t.pos));
            case Tok::Str: return "the text " + std::string(src_.substr(t.pos, t.end - t.pos));
            case Tok::Var: return "`$" + t.text + "`";
            case Tok::Name: return "`" + t.text + "`";
            case Tok::Sym: return "`" + t.text + "`";
        }
        return "something";
    }

    // ---- lexer ----
    void lex() {
        std::size_t i = 0;
        const std::size_t n = src_.size();
        while (true) {
            while (i < n && (src_[i] == ' ' || src_[i] == '\t')) ++i;
            if (i >= n) break;
            const char c = src_[i];
            Tok t;
            t.pos = i;
            if (c >= '0' && c <= '9') {
                i = lex_number(i, t);
            } else if (c == '"' || c == '\'') {
                i = lex_text(i, t);
            } else if (c == '$') {
                std::size_t j = i + 1;
                if (j >= n || !ident_start(src_[j]))
                    fail(i, i + 1, "`$` must be followed by a variable name",
                         opt_.dollarVariables ? "Write `$gold`: letters, digits and `_`, starting with a letter or `_`."
                                              : "Variables are written without `$` here: use the name only.");
                if (!opt_.dollarVariables)
                    fail(i, j + 1, "a `$` in front of a name is not used here",
                         "Write the name without the `$` (e.g. `price`, not `$price`).");
                j = ident_end(j);
                t.kind = Tok::Var;
                t.text = std::string(src_.substr(i + 1, j - i - 1));
                i = j;
            } else if (ident_start(c)) {
                const std::size_t j = ident_end(i);
                t.kind = Tok::Name;
                t.text = std::string(src_.substr(i, j - i));
                i = j;
            } else {
                i = lex_symbol(i, t);
            }
            t.end = i;
            toks_.push_back(std::move(t));
        }
        Tok e;
        e.kind = Tok::End;
        e.pos = e.end = n;
        toks_.push_back(std::move(e));
    }

    // A name with dotted parts: `a`, `a.b.c`.
    std::size_t ident_end(std::size_t i) const {
        while (true) {
            while (i < src_.size() && ident_char(src_[i])) ++i;
            if (i + 1 < src_.size() && src_[i] == '.' && ident_start(src_[i + 1])) {
                ++i;
                continue;
            }
            return i;
        }
    }

    std::size_t lex_number(std::size_t i, Tok& t) {
        const std::size_t start = i, n = src_.size();
        std::string digits;  // all digits of the mantissa, without leading zeros
        int fracDigits = 0;
        const auto take_digits = [&](bool frac) {
            while (i < n && src_[i] >= '0' && src_[i] <= '9') {
                if (!(digits.empty() && src_[i] == '0')) digits += src_[i];
                if (frac) ++fracDigits;
                ++i;
            }
        };
        take_digits(false);
        if (i < n && src_[i] == '.') {
            if (i + 1 >= n || src_[i + 1] < '0' || src_[i + 1] > '9')
                fail(start, i + 1, "a number needs digits after the point", "Write 3.0 or 3, not 3.");
            ++i;
            take_digits(true);
        }
        int exp10 = 0;
        if (i < n && (src_[i] == 'e' || src_[i] == 'E')) {
            std::size_t j = i + 1;
            bool neg = false;
            if (j < n && (src_[j] == '+' || src_[j] == '-')) neg = src_[j++] == '-';
            if (j >= n || src_[j] < '0' || src_[j] > '9')
                fail(start, j, "an exponent needs digits", "Write 1e3 or 2.5e-2.");
            int e = 0;
            while (j < n && src_[j] >= '0' && src_[j] <= '9') {
                e = std::min(e * 10 + (src_[j] - '0'), 10000);
                ++j;
            }
            exp10 = neg ? -e : e;
            i = j;
        }
        if (i < n && ident_char(src_[i]))
            fail(start, i + 1, "a number is followed by letters",
                 "Write an operator between a number and a name (e.g. 2 * $x), or put text in quotes.");
        if (digits.size() > 15)
            fail(start, i, "a number with more than 15 digits",
                 "Numbers are read with up to 15 significant digits; write fewer (a double cannot hold more).");
        double v = 0;
        for (const char d : digits) v = v * 10 + (d - '0');  // exact: at most 15 digits
        int e10 = exp10 - fracDigits;
        if (v != 0 && (e10 > 300 || e10 < -300)) fail(start, i, "a number that is too big or too small to hold");
        while (e10 > 0) {
            const int step = std::min(e10, 22);
            v *= kPow10[step];
            e10 -= step;
        }
        while (e10 < 0) {
            const int step = std::min(-e10, 22);
            v /= kPow10[step];
            e10 += step;
        }
        if (!std::isfinite(v)) fail(start, i, "a number that is too big to hold");
        t.kind = Tok::Num;
        t.num = v;
        return i;
    }

    std::size_t lex_text(std::size_t i, Tok& t) {
        const char quote = src_[i];
        std::size_t j = i + 1;
        std::string out;
        while (j < src_.size() && src_[j] != quote) {
            if (src_[j] == '\\') {
                if (j + 1 >= src_.size()) break;
                const char e = src_[j + 1];
                switch (e) {
                    case 'n': out += '\n'; break;
                    case 't': out += '\t'; break;
                    case '\\': out += '\\'; break;
                    case '"': out += '"'; break;
                    case '\'': out += '\''; break;
                    default:
                        fail(j, j + 2, std::string("an unknown escape `\\") + e + "` in a text",
                             "Escapes are \\n, \\t, \\\\, \\\" and \\'. Write \\\\ for a backslash.");
                }
                j += 2;
            } else {
                out += src_[j++];
            }
        }
        if (j >= src_.size() || src_[j] != quote)  // a backslash as the last character leaves j on it
            fail(i, src_.size(), "a text that never ends",
                 std::string("Close it with a ") + quote + " (a quote inside the text is written \\" + quote + ").");
        t.kind = Tok::Str;
        t.text = std::move(out);
        return j + 1;
    }

    std::size_t lex_symbol(std::size_t i, Tok& t) {
        const char c = src_[i];
        const char d = i + 1 < src_.size() ? src_[i + 1] : '\0';
        t.kind = Tok::Sym;
        const auto two = [&](const char* s) {
            t.text = s;
            return i + 2;
        };
        const auto one = [&](const char* s) {
            t.text = s;
            return i + 1;
        };
        switch (c) {
            case '(': return one("(");
            case ')': return one(")");
            case ',': return one(",");
            case '+': return one("+");
            case '-': return one("-");
            case '*': return one("*");
            case '/': return one("/");
            case '%': return one("%");
            case '=':
                if (d == '=') return two("==");
                fail(i, i + 1, "`=` is not an operator in an expression",
                     "Use `==` to compare. Assignment is `set $x = ...` in a dialogue.");
            case '!': return d == '=' ? two("!=") : one("!");
            case '<': return d == '=' ? two("<=") : one("<");
            case '>': return d == '=' ? two(">=") : one(">");
            case '&':
                if (d == '&') return two("&&");
                fail(i, i + 1, "a single `&` is not an operator", "Write `and` (or `&&`).");
            case '|':
                if (d == '|') return two("||");
                fail(i, i + 1, "a single `|` is not an operator", "Write `or` (or `||`).");
            default: break;
        }
        std::size_t end = i + 1;
        while (end < src_.size() && is_continuation(src_[end])) ++end;
        fail(i, end, "an unexpected character `" + std::string(src_.substr(i, end - i)) + "`",
             "An expression has numbers, \"text\", true, false, variables, operators and functions.");
    }

    // ---- parser ----
    const Tok& cur() const { return toks_[at_]; }
    bool is_sym(const char* s) const { return cur().kind == Tok::Sym && cur().text == s; }
    bool is_word(const char* w) const { return cur().kind == Tok::Name && cur().text == w; }

    int add(ExprNode n) {
        if (int(nodes_.size()) >= kExprMaxNodes)
            fail(0, src_.size(), "the expression is too big (more than " + std::to_string(kExprMaxNodes) + " parts)",
                 "Split it into smaller conditions.");
        int below = 0;
        for (const int a : n.args) below = std::max(below, nodes_[std::size_t(a)].height);
        n.height = below + 1;
        if (n.height > kExprMaxHeight)
            fail(0, src_.size(),
                 "the expression is too long a chain (more than " + std::to_string(kExprMaxHeight) +
                     " operations one after the other)",
                 "Split it into smaller conditions, or give a long sum to a table column of its own.");
        nodes_.push_back(std::move(n));
        return int(nodes_.size()) - 1;
    }
    int span_end(int idx) const { return nodes_[std::size_t(idx)].column + nodes_[std::size_t(idx)].length; }

    struct Depth {
        Parser& p;
        explicit Depth(Parser& parser) : p(parser) {
            if (++p.depth_ > kExprMaxDepth)
                p.fail_at(p.cur(),
                          "the expression is nested too deeply (more than " + std::to_string(kExprMaxDepth) +
                              " levels)",
                          "Use fewer parentheses and `not`s.");
        }
        ~Depth() { --p.depth_; }
    };

    int binary(ExprOp op, int l, int r) {
        ExprNode n;
        n.kind = ExprNodeKind::Binary;
        n.op = op;
        n.args = {l, r};
        n.column = nodes_[std::size_t(l)].column;
        n.length = std::max(1, span_end(r) - n.column);
        return add(std::move(n));
    }

    int parse_or() {
        int l = parse_and();
        while (is_word("or") || is_sym("||")) {
            ++at_;
            l = binary(ExprOp::Or, l, parse_and());
        }
        return l;
    }
    int parse_and() {
        int l = parse_not();
        while (is_word("and") || is_sym("&&")) {
            ++at_;
            l = binary(ExprOp::And, l, parse_not());
        }
        return l;
    }
    int parse_not() {
        if (is_word("not") || is_sym("!")) {
            Depth d(*this);
            const Tok t = cur();
            ++at_;
            const int operand = parse_not();
            ExprNode n;
            n.kind = ExprNodeKind::Unary;
            n.op = ExprOp::Not;
            n.args = {operand};
            n.column = col_of(t.pos);
            n.length = std::max(1, span_end(operand) - n.column);
            return add(std::move(n));
        }
        return parse_cmp();
    }
    static bool cmp_op(const Tok& t, ExprOp& op) {
        if (t.kind != Tok::Sym) return false;
        if (t.text == "==")
            op = ExprOp::Eq;
        else if (t.text == "!=")
            op = ExprOp::Ne;
        else if (t.text == "<")
            op = ExprOp::Lt;
        else if (t.text == "<=")
            op = ExprOp::Le;
        else if (t.text == ">")
            op = ExprOp::Gt;
        else if (t.text == ">=")
            op = ExprOp::Ge;
        else
            return false;
        return true;
    }
    int parse_cmp() {
        const int l = parse_add();
        ExprOp op;
        if (!cmp_op(cur(), op)) return l;
        ++at_;
        const int r = parse_add();
        ExprOp again;
        if (cmp_op(cur(), again))
            fail_at(cur(), "a comparison cannot be chained", "Write `a < b and b < c` instead of `a < b < c`.");
        return binary(op, l, r);
    }
    int parse_add() {
        int l = parse_mul();
        while (is_sym("+") || is_sym("-")) {
            const ExprOp op = cur().text == "+" ? ExprOp::Add : ExprOp::Sub;
            ++at_;
            l = binary(op, l, parse_mul());
        }
        return l;
    }
    int parse_mul() {
        int l = parse_unary();
        while (is_sym("*") || is_sym("/") || is_sym("%")) {
            const ExprOp op = cur().text == "*" ? ExprOp::Mul : cur().text == "/" ? ExprOp::Div : ExprOp::Mod;
            ++at_;
            l = binary(op, l, parse_unary());
        }
        return l;
    }
    int parse_unary() {
        if (is_sym("-")) {
            Depth d(*this);
            const Tok t = cur();
            ++at_;
            const int operand = parse_unary();
            ExprNode n;
            n.kind = ExprNodeKind::Unary;
            n.op = ExprOp::Neg;
            n.args = {operand};
            n.column = col_of(t.pos);
            n.length = std::max(1, span_end(operand) - n.column);
            return add(std::move(n));
        }
        return parse_primary();
    }

    const ExprFunction* find_function(const std::string& name, bool& host) const {
        for (const ExprFunction& f : opt_.hostFunctions)
            if (f.name == name) {
                host = true;
                return &f;
            }
        for (const ExprFunction& f : expr_builtin_functions())
            if (f.name == name) {
                host = false;
                return &f;
            }
        return nullptr;
    }

    int leaf(const Tok& t, ExprNode n) {
        n.column = col_of(t.pos);
        n.length = len_chars(t.pos, t.end);
        return add(std::move(n));
    }

    int parse_primary() {
        const Tok t = cur();
        switch (t.kind) {
            case Tok::Num: {
                ++at_;
                ExprNode n;
                n.value = ExprValue::from_number(t.num);
                return leaf(t, std::move(n));
            }
            case Tok::Str: {
                ++at_;
                ExprNode n;
                n.value = ExprValue::from_text(t.text);
                return leaf(t, std::move(n));
            }
            case Tok::Var: {
                ++at_;
                if (is_sym("("))
                    fail(t.pos, cur().end, "`$" + t.text + "` is a variable, not a function",
                         "Remove the parentheses.");
                return variable(t);
            }
            case Tok::Name: return parse_name(t);
            case Tok::Sym:
                if (t.text == "(") {
                    Depth d(*this);
                    ++at_;
                    const int inner = parse_or();
                    if (!is_sym(")"))
                        fail_at(cur(), "expected `)` but found " + describe(cur()),
                                "Close the parenthesis opened at column " + std::to_string(col_of(t.pos)) + ".");
                    ++at_;
                    return inner;
                }
                fail_at(t, "expected a value but found " + describe(t),
                        t.text == ")" || t.text == ","
                            ? "Put a value, a variable or a function call here."
                            : "A value is a number, \"text\", true, false, a variable or a function call.");
            case Tok::End:
                fail_at(t, "the expression ends where a value was expected",
                        "Finish it with a value or a variable (e.g. after `+` or `and`).");
        }
        fail_at(t, "unexpected token");
    }

    int variable(const Tok& t) {
        if (opt_.variables) {
            const auto& vars = *opt_.variables;
            if (std::find(vars.begin(), vars.end(), t.text) == vars.end())
                fail_at(t, std::string("unknown variable ") + (opt_.dollarVariables ? "$" : "") + t.text,
                        did_you_mean(t.text, vars));
        }
        ExprNode n;
        n.kind = ExprNodeKind::Variable;
        n.name = t.text;
        return leaf(t, std::move(n));
    }

    int parse_name(const Tok& t) {
        if (t.text == "true" || t.text == "false") {
            ++at_;
            ExprNode n;
            n.value = ExprValue::from_bool(t.text == "true");
            return leaf(t, std::move(n));
        }
        if (t.text == "and" || t.text == "or" || t.text == "not")
            fail_at(t, "`" + t.text + "` is a keyword and needs something on each side",
                    t.text == "not" ? "Write `not` in front of a condition."
                                    : "Write a condition before and after it.");
        const bool call = toks_[at_ + 1].kind == Tok::Sym && toks_[at_ + 1].text == "(";
        if (!call) {
            ++at_;
            if (opt_.dollarVariables)
                fail_at(t, "`" + t.text + "` is not a variable here: variables start with `$`",
                        "Write `$" + t.text + "`. Text goes in quotes (\"" + t.text +
                            "\"); true and false are the only bare words.");
            return variable(t);
        }
        if (t.text.find('.') != std::string::npos)
            fail_at(t, "`" + t.text + "` is not a function name", "Functions have no dots in their name.");
        bool host = false;
        const ExprFunction* f = find_function(t.text, host);
        if (!f) fail_at(t, "unknown function " + t.text + "()", did_you_mean(t.text, fnNames_, 20));
        Depth depth(*this);  // a call inside a call is one more level, like a parenthesis
        at_ += 2;            // name and `(`
        std::vector<int> args;
        if (!is_sym(")")) {
            while (true) {
                args.push_back(parse_or());
                if (is_sym(",")) {
                    ++at_;
                    continue;
                }
                break;
            }
        }
        if (!is_sym(")"))
            fail_at(cur(), "expected `,` or `)` in the arguments of " + t.text + "() but found " + describe(cur()),
                    "Close the call with `)`.");
        const Tok close = cur();
        ++at_;
        const int count = int(args.size());
        const int most = f->maxArgs == kExprVariadic ? kExprVariadic : f->maxArgs;
        if (count < f->minArgs || count > most) {
            std::string want = f->minArgs == most ? std::to_string(f->minArgs)
                               : f->maxArgs == kExprVariadic
                                   ? "at least " + std::to_string(f->minArgs)
                                   : std::to_string(f->minArgs) + " to " + std::to_string(most);
            fail(t.pos, close.end,
                 t.text + "() takes " + want + " argument" + (want == "1" ? "" : "s") + ", not " +
                     std::to_string(count),
                 f->doc.empty() ? std::string() : "Usage: " + f->doc + ".");
        }
        ExprNode n;
        n.kind = ExprNodeKind::Call;
        n.name = t.text;
        n.host = host;
        n.args = std::move(args);
        n.column = col_of(t.pos);
        n.length = len_chars(t.pos, close.end);
        return add(std::move(n));
    }
};

}  // namespace

Result<Expr> parse_expr(std::string_view source, const ExprOptions& options, ExprIssue* issueOut) {
    const auto fail = [&](ExprIssue issue) -> Result<Expr> {
        if (issueOut) *issueOut = issue;
        return make_error(expr_issue_text(issue));
    };
    // The spaces around it are not part of it; columns count from the first character that is.
    std::size_t a = 0, b = source.size();
    while (a < b && (source[a] == ' ' || source[a] == '\t')) ++a;
    while (b > a && (source[b - 1] == ' ' || source[b - 1] == '\t')) --b;
    source = source.substr(a, b - a);
    if (int(source.size()) > kExprMaxLength) {
        ExprIssue i;
        i.column = 1;
        i.length = 1;
        i.message = "the expression is " + std::to_string(source.size()) + " bytes long (the limit is " +
                    std::to_string(kExprMaxLength) + ")";
        i.hint = "Split it into smaller conditions.";
        return fail(std::move(i));
    }
    try {
        Parser p(source, options);
        Expr e = p.run();
        return e;
    } catch (const ParseFail& f) {
        return fail(f.issue);
    }
}

// ------------------------------------------------------------------------------------------------------------- eval --

namespace {

struct EvalFail {
    ExprIssue issue;
};

class Evaluator {
public:
    Evaluator(const Expr& e, const ExprEnv& env) : e_(e), env_(env) {}

    ExprValue run() { return eval(e_.root); }

private:
    const Expr& e_;
    const ExprEnv& env_;

    [[noreturn]] void fail(const ExprNode& n, std::string message, std::string hint = {}) const {
        ExprIssue i;
        i.column = n.column;
        i.length = n.length;
        i.message = std::move(message);
        i.hint = std::move(hint);
        throw EvalFail{std::move(i)};
    }

    const ExprNode& node(int i) const { return e_.nodes[std::size_t(i)]; }

    double number_of(const ExprNode& at, const ExprValue& v, const char* what) const {
        if (v.kind != ExprValue::Kind::Number)
            fail(at, std::string(what) + " needs a number but got " + expr_kind_name(v.kind) + " " + v.display(),
                 v.kind == ExprValue::Kind::Text ? "A number in quotes is text: remove the quotes." : std::string());
        return v.number;
    }
    bool bool_of(const ExprNode& at, const ExprValue& v, const char* what) const {
        if (v.kind != ExprValue::Kind::Bool)
            fail(at,
                 std::string(what) + " needs a bool (true or false) but got " + expr_kind_name(v.kind) + " " +
                     v.display(),
                 v.kind == ExprValue::Kind::Number ? "Compare it: write `x != 0` or `x > 0`."
                                                   : "Compare it: write `x == \"...\"`.");
        return v.boolean;
    }
    ExprValue finite(const ExprNode& at, double v) const {
        if (!std::isfinite(v))
            fail(at, "the result is not a finite number", "Check the values: a number grew too big.");
        return ExprValue::from_number(v);
    }

    ExprValue eval(int idx) {
        const ExprNode& n = node(idx);
        switch (n.kind) {
            case ExprNodeKind::Literal: return n.value;
            case ExprNodeKind::Variable: {
                std::optional<ExprValue> v;
                if (env_.variable) v = env_.variable(n.name);
                if (!v) {
                    std::string hint;
                    if (env_.variableNames) hint = did_you_mean(n.name, env_.variableNames());
                    fail(n, "unknown variable " + n.name, hint);
                }
                return *v;
            }
            case ExprNodeKind::Unary: {
                const ExprValue v = eval(n.args[0]);
                if (n.op == ExprOp::Not) return ExprValue::from_bool(!bool_of(node(n.args[0]), v, "`not`"));
                return ExprValue::from_number(-number_of(node(n.args[0]), v, "`-`"));
            }
            case ExprNodeKind::Binary: return binary(n);
            case ExprNodeKind::Call: return call(n);
        }
        fail(n, "bad expression");
    }

    ExprValue binary(const ExprNode& n) {
        const ExprNode& ln = node(n.args[0]);
        const ExprNode& rn = node(n.args[1]);
        if (n.op == ExprOp::And || n.op == ExprOp::Or) {
            const bool isAnd = n.op == ExprOp::And;
            const char* what = isAnd ? "`and`" : "`or`";
            const bool l = bool_of(ln, eval(n.args[0]), what);
            if (isAnd ? !l : l) return ExprValue::from_bool(l);
            return ExprValue::from_bool(bool_of(rn, eval(n.args[1]), what));
        }
        const ExprValue l = eval(n.args[0]);
        const ExprValue r = eval(n.args[1]);
        switch (n.op) {
            case ExprOp::Add:
                if (l.kind == ExprValue::Kind::Text && r.kind == ExprValue::Kind::Text)
                    return ExprValue::from_text(l.text + r.text);
                if (l.kind == ExprValue::Kind::Number && r.kind == ExprValue::Kind::Number)
                    return finite(n, l.number + r.number);
                fail(n, std::string("cannot add ") + expr_kind_name(l.kind) + " and " + expr_kind_name(r.kind),
                     "`+` adds two numbers or joins two texts. Use str(x) to turn a value into text.");
            case ExprOp::Sub: return finite(n, number_of(ln, l, "`-`") - number_of(rn, r, "`-`"));
            case ExprOp::Mul: return finite(n, number_of(ln, l, "`*`") * number_of(rn, r, "`*`"));
            case ExprOp::Div: {
                const double a = number_of(ln, l, "`/`"), b = number_of(rn, r, "`/`");
                if (b == 0) fail(n, "division by zero", "Check the divisor first: `x == 0 or 10 / x > 1`.");
                return finite(n, a / b);
            }
            case ExprOp::Mod: {
                const double a = number_of(ln, l, "`%`"), b = number_of(rn, r, "`%`");
                if (b == 0) fail(n, "remainder of a division by zero", "Check the divisor first.");
                return finite(n, std::fmod(a, b));
            }
            case ExprOp::Eq:
            case ExprOp::Ne: {
                if (l.kind != r.kind)
                    fail(n,
                         std::string("cannot compare ") + expr_kind_name(l.kind) + " " + l.display() + " with " +
                             expr_kind_name(r.kind) + " " + r.display(),
                         "Both sides of a comparison must be the same kind; str(x) turns a value into text.");
                return ExprValue::from_bool((l == r) == (n.op == ExprOp::Eq));
            }
            case ExprOp::Lt:
            case ExprOp::Le:
            case ExprOp::Gt:
            case ExprOp::Ge: {
                int c = 0;
                if (l.kind == ExprValue::Kind::Number && r.kind == ExprValue::Kind::Number) {
                    c = l.number < r.number ? -1 : l.number > r.number ? 1 : 0;
                } else if (l.kind == ExprValue::Kind::Text && r.kind == ExprValue::Kind::Text) {
                    c = l.text.compare(r.text);
                    c = c < 0 ? -1 : c > 0 ? 1 : 0;
                } else {
                    fail(n,
                         std::string("cannot order ") + expr_kind_name(l.kind) + " " + l.display() + " and " +
                             expr_kind_name(r.kind) + " " + r.display(),
                         "`<` `<=` `>` `>=` compare two numbers or two texts.");
                }
                const bool v = n.op == ExprOp::Lt   ? c < 0
                               : n.op == ExprOp::Le ? c <= 0
                               : n.op == ExprOp::Gt ? c > 0
                                                    : c >= 0;
                return ExprValue::from_bool(v);
            }
            default: break;
        }
        fail(n, "bad operator");
    }

    ExprValue call(const ExprNode& n) {
        std::vector<ExprValue> a;
        a.reserve(n.args.size());
        for (const int arg : n.args) a.push_back(eval(arg));
        if (n.host) {
            if (!env_.call) fail(n, n.name + "() is not available here", "This place has no game to answer it.");
            Result<ExprValue> r = env_.call(n.name, a);
            if (!r.ok()) fail(n, r.error().message, r.error().hint);
            return *r;
        }
        const std::string& f = n.name;
        const auto num = [&](std::size_t i) { return number_of(node(n.args[i]), a[i], (f + "()").c_str()); };
        const auto txt = [&](std::size_t i) -> const std::string& {
            if (a[i].kind != ExprValue::Kind::Text)
                fail(node(n.args[i]), f + "() needs text but got " + expr_kind_name(a[i].kind) + " " + a[i].display(),
                     "str(x) turns a value into text.");
            return a[i].text;
        };
        if (f == "abs") return ExprValue::from_number(std::fabs(num(0)));
        if (f == "ceil") return ExprValue::from_number(std::ceil(num(0)));
        if (f == "floor") return ExprValue::from_number(std::floor(num(0)));
        if (f == "round") return ExprValue::from_number(std::round(num(0)));
        if (f == "sign") return ExprValue::from_number(num(0) > 0 ? 1 : num(0) < 0 ? -1 : 0);
        if (f == "sqrt") {
            if (num(0) < 0)
                fail(n, "the square root of a negative number (" + expr_format_number(num(0)) + ")",
                     "Check the value first.");
            return ExprValue::from_number(std::sqrt(num(0)));
        }
        if (f == "clamp") {
            if (num(1) > num(2))
                fail(n, "clamp() has its lowest value above its highest", "The order is clamp(n, lo, hi).");
            return ExprValue::from_number(std::min(std::max(num(0), num(1)), num(2)));
        }
        if (f == "min" || f == "max") {
            double best = num(0);
            for (std::size_t i = 1; i < a.size(); ++i)
                best = f == "min" ? std::min(best, num(i)) : std::max(best, num(i));
            return ExprValue::from_number(best);
        }
        if (f == "str") return ExprValue::from_text(a[0].to_text());
        if (f == "len") {
            double count = 0;
            for (const char c : txt(0)) count += !is_continuation(c);
            return ExprValue::from_number(count);
        }
        if (f == "lower" || f == "upper") {
            std::string s = txt(0);
            for (char& c : s) {
                if (f == "lower" && c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
                if (f == "upper" && c >= 'a' && c <= 'z') c = char(c - 'a' + 'A');
            }
            return ExprValue::from_text(std::move(s));
        }
        if (f == "contains") return ExprValue::from_bool(txt(0).find(txt(1)) != std::string::npos);
        fail(n, "unknown function " + f + "()");
    }
};

}  // namespace

Result<ExprValue> eval_expr(const Expr& expr, const ExprEnv& env, ExprIssue* issueOut) {
    if (expr.root < 0 || expr.root >= int(expr.nodes.size())) {
        ExprIssue i;
        i.message = "the expression is empty";
        if (issueOut) *issueOut = i;
        return make_error(i.message);
    }
    try {
        return Evaluator(expr, env).run();
    } catch (const EvalFail& f) {
        if (issueOut) *issueOut = f.issue;
        return make_error(expr_issue_text(f.issue));
    }
}

Result<bool> eval_condition(const Expr& expr, const ExprEnv& env, ExprIssue* issueOut) {
    auto v = eval_expr(expr, env, issueOut);
    if (!v.ok()) return v.error();
    if (v->kind != ExprValue::Kind::Bool) {
        ExprIssue i;
        const ExprNode& root = expr.nodes[std::size_t(expr.root)];
        i.column = root.column;
        i.length = root.length;
        i.message = std::string("a condition must be true or false but this is a ") + expr_kind_name(v->kind) + " (" +
                    v->display() + ")";
        i.hint = v->kind == ExprValue::Kind::Number ? "Compare it: write `x > 0` or `x != 0`."
                                                    : "Compare it: write `x == \"...\"`.";
        if (issueOut) *issueOut = i;
        return make_error(expr_issue_text(i));
    }
    return v->boolean;
}

// ------------------------------------------------------------------------------------------------------ static analysis --

std::vector<std::string> expr_variables(const Expr& expr) {
    std::vector<std::string> out;
    for (const ExprNode& n : expr.nodes)
        if (n.kind == ExprNodeKind::Variable && std::find(out.begin(), out.end(), n.name) == out.end())
            out.push_back(n.name);
    return out;
}

std::vector<ExprCall> expr_host_calls(const Expr& expr) {
    std::vector<ExprCall> out;
    for (const ExprNode& n : expr.nodes) {
        if (n.kind != ExprNodeKind::Call || !n.host) continue;
        ExprCall c;
        c.name = n.name;
        c.column = n.column;
        c.length = n.length;
        for (const int a : n.args) {
            const ExprNode& arg = expr.nodes[std::size_t(a)];
            c.literalArgs.push_back(arg.kind == ExprNodeKind::Literal ? std::optional<ExprValue>(arg.value)
                                                                      : std::nullopt);
        }
        out.push_back(std::move(c));
    }
    std::sort(out.begin(), out.end(), [](const ExprCall& a, const ExprCall& b) { return a.column < b.column; });
    return out;
}

namespace {

int precedence(const Expr& e, int idx) {
    const ExprNode& n = e.nodes[std::size_t(idx)];
    if (n.kind == ExprNodeKind::Unary) return n.op == ExprOp::Not ? 3 : 7;
    if (n.kind != ExprNodeKind::Binary) return 8;
    switch (n.op) {
        case ExprOp::Or: return 1;
        case ExprOp::And: return 2;
        case ExprOp::Eq:
        case ExprOp::Ne:
        case ExprOp::Lt:
        case ExprOp::Le:
        case ExprOp::Gt:
        case ExprOp::Ge: return 4;
        case ExprOp::Add:
        case ExprOp::Sub: return 5;
        default: return 6;
    }
}

const char* op_text(ExprOp op) {
    switch (op) {
        case ExprOp::Add: return "+";
        case ExprOp::Sub: return "-";
        case ExprOp::Mul: return "*";
        case ExprOp::Div: return "/";
        case ExprOp::Mod: return "%";
        case ExprOp::Eq: return "==";
        case ExprOp::Ne: return "!=";
        case ExprOp::Lt: return "<";
        case ExprOp::Le: return "<=";
        case ExprOp::Gt: return ">";
        case ExprOp::Ge: return ">=";
        case ExprOp::And: return "and";
        case ExprOp::Or: return "or";
        default: return "?";
    }
}

std::string print(const Expr& e, int idx, bool dollar, int minPrec) {
    const ExprNode& n = e.nodes[std::size_t(idx)];
    std::string s;
    switch (n.kind) {
        case ExprNodeKind::Literal: s = n.value.display(); break;
        case ExprNodeKind::Variable: s = (dollar ? "$" : "") + n.name; break;
        case ExprNodeKind::Unary:
            if (n.op == ExprOp::Not)
                s = "not " + print(e, n.args[0], dollar, 3);
            else
                s = "-" + print(e, n.args[0], dollar, 8);
            break;
        case ExprNodeKind::Binary: {
            const int p = precedence(e, idx);
            const bool cmp = p == 4;
            s = print(e, n.args[0], dollar, cmp ? p + 1 : p) + " " + op_text(n.op) + " " +
                print(e, n.args[1], dollar, p + 1);
            break;
        }
        case ExprNodeKind::Call: {
            s = n.name + "(";
            for (std::size_t i = 0; i < n.args.size(); ++i) s += (i ? ", " : "") + print(e, n.args[i], dollar, 0);
            s += ")";
            break;
        }
    }
    return precedence(e, idx) < minPrec ? "(" + s + ")" : s;
}

}  // namespace

std::string expr_to_string(const Expr& expr, bool dollarVariables) {
    if (expr.root < 0) return {};
    return print(expr, expr.root, dollarVariables, 0);
}

}  // namespace fa
