#include <doctest.h>

#include <map>

#include "fa/scene/expr.h"

using namespace fa;

namespace {

using Vars = std::map<std::string, ExprValue>;

ExprEnv env_of(const Vars& vars) {
    ExprEnv env;
    env.variable = [&vars](std::string_view name) -> std::optional<ExprValue> {
        const auto it = vars.find(std::string(name));
        if (it == vars.end()) return std::nullopt;
        return it->second;
    };
    env.variableNames = [&vars] {
        std::vector<std::string> out;
        for (const auto& kv : vars) out.push_back(kv.first);
        return out;
    };
    return env;
}

// Parses (bare names) and evaluates; the error text when either fails.
std::string run(const std::string& source, const Vars& vars = {}, bool dollar = false) {
    ExprOptions o;
    o.dollarVariables = dollar;
    auto e = parse_expr(source, o);
    if (!e.ok()) return "PARSE: " + e.error().message;
    auto v = eval_expr(*e, env_of(vars));
    if (!v.ok()) return "EVAL: " + v.error().message;
    return v->display();
}

std::string parse_error(const std::string& source, ExprOptions o = {}, ExprIssue* issue = nullptr) {
    auto e = parse_expr(source, o, issue);
    REQUIRE_FALSE(e.ok());
    return e.error().message;
}

bool contains(const std::string& s, const std::string& part) { return s.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("expr: literals, arithmetic and precedence") {
    CHECK(run("1 + 2 * 3") == "7");
    CHECK(run("(1 + 2) * 3") == "9");
    CHECK(run("10 - 4 - 3") == "3");  // left associative
    CHECK(run("2 * 3 % 4") == "2");
    CHECK(run("7 / 2") == "3.5");
    CHECK(run("-3 + 5") == "2");
    CHECK(run("- -3") == "3");
    CHECK(run("1.5e2") == "150");
    CHECK(run("25e-1") == "2.5");
    CHECK(run("0.1 + 0.2") == "0.3");  // 15 digits
    CHECK(run("1 / 3") == "0.333333333333333");
    CHECK(run("\"a\" + 'b'") == "\"ab\"");
    CHECK(run("true") == "true");
    CHECK(run("\"say \\\"hi\\\"\\n\"") == "\"say \\\"hi\\\"\\n\"");
}

TEST_CASE("expr: comparison and logic, with short-circuit") {
    CHECK(run("1 < 2 and 2 <= 2") == "true");
    CHECK(run("1 > 2 or 3 >= 4") == "false");
    CHECK(run("not 1 == 2") == "true");  // not (1 == 2)
    CHECK(run("!(1 == 1) || true") == "true");
    CHECK(run("true or true and false") == "true");  // and binds tighter than or
    CHECK(run("\"abc\" < \"abd\"") == "true");
    CHECK(run("\"a\" == \"a\" and true != false") == "true");
    // The right side of `and` / `or` is not evaluated when the left decides: no division by zero here.
    CHECK(run("false and 1 / 0 > 1") == "false");
    CHECK(run("true or 1 / 0 > 1") == "true");
    CHECK(contains(run("true and 1 / 0 > 1"), "division by zero"));
}

TEST_CASE("expr: variables, bare in tables and with a dollar in dialogue") {
    const Vars vars{{"gold", ExprValue::from_number(12)},
                    {"name", ExprValue::from_text("Ada")},
                    {"quest.stage", ExprValue::from_number(2)},
                    {"met", ExprValue::from_bool(true)}};
    CHECK(run("gold * 2 + 1", vars) == "25");
    CHECK(run("name + \"!\"", vars) == "\"Ada!\"");
    CHECK(run("quest.stage == 2 and met", vars) == "true");
    CHECK(run("$gold >= 10 and not $met", vars, true) == "false");
    CHECK(run("$quest.stage + 1", vars, true) == "3");
}

TEST_CASE("expr: functions") {
    CHECK(run("abs(-2.5)") == "2.5");
    CHECK(run("floor(2.7) + ceil(2.1)") == "5");
    CHECK(run("round(2.5)") == "3");
    CHECK(run("round(-2.5)") == "-3");
    CHECK(run("round(2.4)") == "2");
    CHECK(run("min(3, 1, 2) + max(3, 1, 2)") == "4");
    CHECK(run("clamp(15, 0, 10)") == "10");
    CHECK(run("sign(-4) + sign(0) + sign(9)") == "0");
    CHECK(run("sqrt(16)") == "4");
    CHECK(run("len(\"h\xC3\xA9llo\")") == "5");  // characters, not bytes
    CHECK(run("upper(\"abc\") + lower(\"DEF\")") == "\"ABCdef\"");
    CHECK(run("contains(\"a long story\", \"long\")") == "true");
    CHECK(run("str(3) + str(2.5) + str(true)") == "\"32.5true\"");
}

TEST_CASE("expr: evaluation errors say what and where") {
    ExprIssue issue;
    ExprOptions o;
    auto e = parse_expr("1 + \"a\"", o);
    REQUIRE(e.ok());
    auto v = eval_expr(*e, env_of({}), &issue);
    REQUIRE_FALSE(v.ok());
    CHECK(contains(v.error().message, "cannot add number and text"));
    CHECK(contains(v.error().message, "str(x)"));  // the hint
    CHECK(issue.column == 1);
    CHECK(issue.length == 7);

    CHECK(contains(run("1 / 0"), "division by zero"));
    CHECK(contains(run("5 % 0"), "division by zero"));
    CHECK(contains(run("sqrt(-1)"), "negative"));
    CHECK(contains(run("1e300 * 1e300"), "not a finite number"));
    CHECK(contains(run("\"a\" == 1"), "cannot compare text \"a\" with number 1"));
    CHECK(contains(run("\"a\" < 1"), "cannot order"));
    CHECK(contains(run("not 3"), "needs a bool"));
    CHECK(contains(run("1 and true"), "needs a bool"));
    CHECK(contains(run("-\"a\""), "needs a number"));
    CHECK(contains(run("clamp(1, 5, 2)"), "lowest value above its highest"));
    CHECK(contains(run("upper(3)"), "needs text"));
    const Vars vars{{"gold", ExprValue::from_number(1)}};
    const std::string unknown = run("glod + 1", vars);
    CHECK(contains(unknown, "unknown variable glod"));
    CHECK(contains(unknown, "Did you mean 'gold'?"));
}

TEST_CASE("expr: a condition must be a bool") {
    auto e = parse_expr("1 + 1");
    REQUIRE(e.ok());
    auto c = eval_condition(*e, env_of({}));
    REQUIRE_FALSE(c.ok());
    CHECK(contains(c.error().message, "must be true or false"));
    CHECK(contains(c.error().message, "x > 0"));
    auto ok = parse_expr("1 < 2");
    REQUIRE(ok.ok());
    CHECK(*eval_condition(*ok, env_of({})) == true);
}

TEST_CASE("expr: parse errors have a column, a length and a fix") {
    ExprIssue issue;
    CHECK(contains(parse_error("1 +", {}, &issue), "ends where a value was expected"));
    CHECK(issue.column == 4);
    CHECK(contains(parse_error("1 + * 2", {}, &issue), "expected a value but found `*`"));
    CHECK(issue.column == 5);
    CHECK(contains(parse_error("(1 + 2", {}, &issue), "expected `)`"));
    CHECK(contains(issue.hint, "column 1"));
    CHECK(contains(parse_error("1 2", {}, &issue), "unexpected the number 2"));
    CHECK(issue.column == 3);
    CHECK(contains(parse_error("a < b < c", {}, &issue), "cannot be chained"));
    CHECK(contains(parse_error("x = 3", {}, &issue), "`=` is not an operator"));
    CHECK(contains(issue.hint, "=="));
    CHECK(contains(parse_error("a & b"), "single `&`"));
    CHECK(contains(parse_error("\"abc"), "never ends"));
    CHECK(contains(parse_error("\"a\\qb\""), "unknown escape"));
    CHECK(contains(parse_error("3x"), "followed by letters"));
    CHECK(contains(parse_error("3."), "digits after the point"));
    CHECK(contains(parse_error("1234567890123456"), "more than 15 digits"));
    CHECK(contains(parse_error(""), "empty"));
    CHECK(contains(parse_error("   "), "empty"));
    CHECK(contains(parse_error("a @ b"), "unexpected character `@`"));
    CHECK(contains(parse_error("and"), "keyword"));
    // Columns count characters: the text before the error holds a two-byte letter.
    parse_error("\"\xC3\xA9\" + * 1", {}, &issue);
    CHECK(issue.column == 7);
    // The message carries the column too.
    CHECK(contains(parse_error("1 +"), "column 4:"));
}

TEST_CASE("expr: functions are checked when parsed, with did you mean") {
    ExprIssue issue;
    const std::string unknown = parse_error("flor(2.5)", {}, &issue);
    CHECK(contains(unknown, "unknown function flor()"));
    CHECK(contains(unknown, "Did you mean 'floor'?"));
    CHECK(issue.column == 1);
    CHECK(contains(parse_error("min(1)"), "min() takes at least 2 arguments, not 1"));
    CHECK(contains(parse_error("abs(1, 2)"), "abs() takes 1 argument, not 2"));
    CHECK(contains(parse_error("clamp(1, 2)"), "clamp() takes 3 arguments, not 2"));
    CHECK(contains(parse_error("max(1,2,3,4,5,6,7,8,9)"), "at least 2"));
    CHECK(contains(parse_error("a.b(1)"), "not a function name"));
    CHECK(contains(parse_error("abs(1"), "expected `,` or `)`"));
}

TEST_CASE("expr: dollar mode, bare names and unknown variables") {
    ExprOptions dollar;
    dollar.dollarVariables = true;
    ExprIssue issue;
    CHECK(contains(parse_error("gold > 3", dollar, &issue), "variables start with `$`"));
    CHECK(contains(issue.hint, "Write `$gold`"));
    CHECK(contains(parse_error("$ > 3", dollar), "must be followed by a variable name"));
    CHECK(contains(parse_error("$x(1)", dollar), "is a variable, not a function"));
    CHECK(contains(parse_error("$gold > 3"), "not used here"));  // tables: no dollar

    ExprOptions known;
    known.dollarVariables = true;
    known.variables = std::vector<std::string>{"gold", "met_elder"};
    const std::string e = parse_error("$gld > 3 or $met_eldr", known, &issue);
    CHECK(contains(e, "unknown variable $gld"));
    CHECK(contains(e, "Did you mean 'gold'?"));
    CHECK(issue.column == 1);
    CHECK(parse_expr("$gold > 3 or $met_elder", known).ok());
}

TEST_CASE("expr: host functions are declared to the parser and answered by the host") {
    ExprOptions o;
    o.dollarVariables = true;
    o.hostFunctions.push_back({"visits", 1, 1, "visits(\"node\"): how many times the node was entered"});
    auto e = parse_expr("visits(\"shop\") >= 2 and $gold > visits('hub')", o);
    REQUIRE(e.ok());
    const std::vector<ExprCall> calls = expr_host_calls(*e);
    REQUIRE(calls.size() == 2);
    CHECK(calls[0].name == "visits");
    CHECK(calls[0].column == 1);
    REQUIRE(calls[0].literalArgs.size() == 1);
    CHECK(calls[0].literalArgs[0]->text == "shop");
    CHECK(calls[1].literalArgs[0]->text == "hub");
    CHECK(expr_variables(*e) == std::vector<std::string>{"gold"});

    Vars vars{{"gold", ExprValue::from_number(5)}};
    ExprEnv env = env_of(vars);
    env.call = [](std::string_view name, std::span<const ExprValue> args) -> Result<ExprValue> {
        if (name == "visits") return ExprValue::from_number(args[0].text == "shop" ? 3 : 1);
        return make_error("no such function");
    };
    CHECK(*eval_condition(*e, env) == true);
    // Without a host the call fails and says why; an argument of the wrong kind is the host's to refuse.
    auto bare = eval_expr(*e, env_of(vars));
    REQUIRE_FALSE(bare.ok());
    CHECK(contains(bare.error().message, "not available here"));
    env.call = [](std::string_view, std::span<const ExprValue>) -> Result<ExprValue> {
        return make_error("there is no node called 'shop'", "Did you mean 'shopping'?");
    };
    auto refused = eval_expr(*e, env);
    REQUIRE_FALSE(refused.ok());
    CHECK(contains(refused.error().message, "there is no node called 'shop'"));
    CHECK(contains(refused.error().message, "Did you mean 'shopping'?"));
    // The same text without the declaration is an unknown function.
    CHECK(contains(parse_error("visits(\"a\")", ExprOptions{.dollarVariables = true}), "unknown function visits()"));
}

TEST_CASE("expr: the printer gives the canonical text and it parses back to the same tree") {
    ExprOptions o;
    o.dollarVariables = true;
    o.hostFunctions.push_back({"visits", 1, 1, ""});
    const std::map<std::string, std::string> cases{
        {"  $a+$b*2 ", "$a + $b * 2"},
        {"($a+$b)*2", "($a + $b) * 2"},
        {"$a-($b-$c)", "$a - ($b - $c)"},
        {"$a-$b-$c", "$a - $b - $c"},
        {"-($a+1)", "-($a + 1)"},
        {"--$a", "-(-$a)"},
        {"not($a>1)and $b", "not $a > 1 and $b"},
        {"(not $a) == $b", "(not $a) == $b"},
        {"!$a || $b && $c", "not $a or $b and $c"},
        {"($a or $b) and $c", "($a or $b) and $c"},
        {"$a or ($b and $c)", "$a or $b and $c"},
    };
    for (const auto& [src, want] : cases) {
        auto e = parse_expr(src, o);
        REQUIRE_MESSAGE(e.ok(), src);
        const std::string text = expr_to_string(*e, true);
        CHECK(text == want);
        auto again = parse_expr(text, o);
        REQUIRE_MESSAGE(again.ok(), text);
        CHECK(expr_to_string(*again, true) == text);
        CHECK(again->nodes.size() == e->nodes.size());
    }
    auto strings = parse_expr("visits(\"a\\\"b\") + 1.50 == len('x\\ny')", o);
    REQUIRE(strings.ok());
    CHECK(expr_to_string(*strings, true) == "visits(\"a\\\"b\") + 1.5 == len(\"x\\ny\")");
    auto bare = parse_expr("price * qty");
    REQUIRE(bare.ok());
    CHECK(expr_to_string(*bare) == "price * qty");
    CHECK(contains(parse_error("'a''b'"), "unexpected the text"));
}

TEST_CASE("expr: limits: length, nesting and size") {
    CHECK(contains(parse_error(std::string(kExprMaxLength + 1, '1')), "limit is"));
    std::string deep;
    for (int i = 0; i < kExprMaxDepth + 4; ++i) deep += "(";
    deep += "1";
    for (int i = 0; i < kExprMaxDepth + 4; ++i) deep += ")";
    CHECK(contains(parse_error(deep), "nested too deeply"));
    std::string nots;
    for (int i = 0; i < kExprMaxDepth + 4; ++i) nots += "not ";
    CHECK(contains(parse_error(nots + "true"), "nested too deeply"));
    // Too many parts: a call with a thousand arguments is wide, not deep.
    std::string wide = "max(1";
    for (int i = 0; i < kExprMaxNodes; ++i) wide += ",1";
    CHECK(contains(parse_error(wide + ")"), "too big"));
    // A long chain `1+1+...` stays within the nesting limit but is as high as it is long: the evaluator and printer are bounded too.
    std::string chain = "1";
    for (int i = 0; i < kExprMaxHeight - 2; ++i) chain += "+1";
    CHECK(run(chain) == std::to_string(kExprMaxHeight - 1));
    CHECK(contains(parse_error(chain + "+1+1+1"), "too long a chain"));
    // Just under the limits is fine.
    std::string ok;
    for (int i = 0; i < kExprMaxDepth / 4; ++i) ok += "(";
    ok += "1";
    for (int i = 0; i < kExprMaxDepth / 4; ++i) ok += ")";
    CHECK(run(ok) == "1");
}

TEST_CASE("expr: exactly kExprMaxDepth nested parentheses are accepted and one more is not") {
    const auto parens = [](int n) { return std::string(std::size_t(n), '(') + "1" + std::string(std::size_t(n), ')'); };
    CHECK(run(parens(kExprMaxDepth)) == "1");
    CHECK(contains(parse_error(parens(kExprMaxDepth + 1)), "nested too deeply"));
    // Nested calls count too.
    std::string calls = "1";
    for (int i = 0; i < kExprMaxDepth + 1; ++i) calls = "abs(" + calls + ")";
    CHECK(contains(parse_error(calls), "nested too deeply"));
}

TEST_CASE("expr: a text that ends in a backslash never ends") {
    CHECK(contains(parse_error("\"abc\\"), "never ends"));
    CHECK(contains(parse_error("'abc\\"), "never ends"));
    CHECK(contains(parse_error("\"abc\\\""), "never ends"));  // the backslash escapes the closing quote
    CHECK(run("\"abc\\\\\"") == "\"abc\\\\\"");               // an escaped backslash, then the closing quote
}

TEST_CASE("expr: values convert to and from JSON and to text") {
    CHECK(ExprValue::from_json(Json(3))->number == 3);
    CHECK(ExprValue::from_json(Json("x"))->text == "x");
    CHECK(ExprValue::from_json(Json(true))->boolean);
    CHECK_FALSE(ExprValue::from_json(Json()).has_value());
    CHECK_FALSE(ExprValue::from_json(Json::array()).has_value());
    CHECK(ExprValue::from_number(2).to_json() == Json(2.0));
    // A whole number is an integer in JSON (a saved variable reads 10, not 10.0); a fraction stays a double.
    CHECK(ExprValue::from_number(10).to_json().is_number_integer());
    CHECK(ExprValue::from_number(-3).to_json().is_number_integer());
    CHECK(ExprValue::from_number(2.5).to_json().is_number_float());
    CHECK(ExprValue::from_number(1e300).to_json().is_number_float());
    CHECK(ExprValue::from_number(9007199254740992.0).to_json().is_number_float());
    CHECK(ExprValue::from_number(2).to_text() == "2");
    CHECK(ExprValue::from_number(-0.0).to_text() == "0");
    CHECK(ExprValue::from_number(2.25).to_text() == "2.25");
    CHECK(ExprValue::from_text("a").display() == "\"a\"");
    CHECK(ExprValue::from_number(1) != ExprValue::from_text("1"));
    CHECK(expr_format_number(1e20) == "1e+20");
}
