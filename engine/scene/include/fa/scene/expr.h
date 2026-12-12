// The one small expression language of the data features of M104: the conditions and assignments of `*.dialogue` files
// (docs/DIALOGUE.md) and the computed columns and `where` filters of `*.table.json` files (docs/DATA_TABLES.md) are written in it,
// parsed once into an AST and evaluated against a variable lookup the host gives. It is NOT a script language: no statements, no
// loops, no assignment, no user functions, nothing it can call that the host did not declare, and no clock or random numbers, so
// the same expression with the same values gives the same result on every run and platform (a dialogue or a table can be checked
// without running a game).
//
// ---- The language ----
//   literals     numbers (12, 3.5, 1e3; no leading ".5": write 0.5), text in "double" or 'single' quotes (escapes \" \' \\ \n \t),
//                true and false
//   variables    in dialogue `$gold` (ExprOptions.dollarVariables); in tables the bare column name `price`; a name may have dotted
//                parts (`$quest.stage`, `weapon.damage`)
//   operators    arithmetic + - * / % (and unary -), comparison == != < <= > >=, logic `and` `or` `not` (also && || !), parentheses.
//                Precedence from the loosest: or, and, not, comparison, + -, * / % , unary minus. A comparison does not chain:
//                `a < b < c` is an error (write `a < b and b < c`).
//   types        number (a double), text, bool. There is no conversion behind your back: `1 + "a"`, `"a" == 1` and `not 3` are
//                errors that say so; `str(x)` turns a value into text. `+` joins two texts. `and`, `or`, `not` and a condition
//                need bools (write `$gold > 0`, not `$gold`). `and` / `or` do not evaluate their right side when the left decides.
//                Text compares by bytes (UTF-8), so it orders the same everywhere.
//   functions    abs(n) ceil(n) clamp(n, lo, hi) floor(n) len(text) lower(text) max(a, b, ...) min(a, b, ...) round(n) sign(n)
//                sqrt(n) str(x) upper(text) contains(text, part): see expr_builtin_functions(). `round` rounds halves away from
//                zero; `len` counts characters (code points); `lower`/`upper` change ASCII letters only. The host may declare more
//                (ExprOptions.hostFunctions): dialogue adds `visits("node")`.
// Division by zero, the square root of a negative number and a result that is not a finite number are evaluation errors, not
// silent NaN or infinity.
//
// ---- Errors ----
// Every error has the 1-based column (in characters) and length of what is wrong, what is wrong and how to fix it; a name that is
// not a function gets "did you mean" with the real ones. The callers add the file and the line (dialogue: the line of the
// statement and the column of the expression inside it). Limits: kExprMaxLength bytes of source, kExprMaxNodes nodes and
// kExprMaxDepth levels of nesting and kExprMaxHeight levels from the root to a leaf, so a hostile file cannot make the parser or evaluator recurse or allocate without bound.
#pragma once

#include <cstdint>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

constexpr int kExprMaxLength = 4000;  // bytes of source
constexpr int kExprMaxNodes = 1000;
constexpr int kExprMaxDepth = 64;  // nested parentheses, calls and `not`s / unary minuses
constexpr int kExprMaxHeight =
    256;  // longest path from the root to a leaf (a chain `1+1+1+...` has one level per term)

// ------------------------------------------------------------------------------------------------------------- values --
struct ExprValue {
    enum class Kind { Number, Text, Bool };
    Kind kind = Kind::Number;
    double number = 0;
    std::string text;
    bool boolean = false;

    static ExprValue from_number(double v);
    static ExprValue from_text(std::string v);
    static ExprValue from_bool(bool v);
    // A JSON number, string or bool; nullopt for anything else (null, array, object).
    static std::optional<ExprValue> from_json(const Json& j);

    Json to_json() const;
    // How `str(x)` and the dialogue placeholders write it: numbers without a trailing ".0" ("3", "2.5"), text as it is, "true" / "false".
    std::string to_text() const;
    // A value for messages and the printer: like to_text, but text in double quotes.
    std::string display() const;

    bool operator==(const ExprValue& o) const;
    bool operator!=(const ExprValue& o) const { return !(*this == o); }
};
const char* expr_kind_name(ExprValue::Kind k);  // "number", "text", "bool"
// A number as text: whole numbers with no decimals ("3", "-12"), others with up to 15 significant digits ("2.5", "0.333333333333333").
// Locale-free (the decimal point is always ".").
std::string expr_format_number(double v);

// ------------------------------------------------------------------------------------------------------------- the AST --
enum class ExprNodeKind { Literal, Variable, Unary, Binary, Call };
enum class ExprOp { None, Neg, Not, Add, Sub, Mul, Div, Mod, Eq, Ne, Lt, Le, Gt, Ge, And, Or };

struct ExprNode {
    ExprNodeKind kind = ExprNodeKind::Literal;
    ExprOp op = ExprOp::None;  // Unary, Binary
    ExprValue value;           // Literal
    std::string name;          // Variable: without the `$`; Call: the function name
    bool host = false;         // Call: a host function (ExprOptions.hostFunctions), not a builtin
    std::vector<int> args;     // indices into Expr::nodes: 1 operand (Unary), 2 (Binary), the arguments (Call)
    int column = 1;            // 1-based, in characters, where this node starts in the source
    int length = 1;            // characters it covers
    int height = 1;            // 1 + the highest of its arguments: the recursion depth evaluating or printing it takes
};

// A parsed expression: nodes are stored children first, `root` is the last. Plain data: copy it, keep it, evaluate it as often as
// you like.
struct Expr {
    std::string source;  // as written (trimmed of the spaces around it)
    std::vector<ExprNode> nodes;
    int root = -1;
    bool empty() const { return root < 0; }
};

// ----------------------------------------------------------------------------------------------------------- functions --
struct ExprFunction {
    std::string name;
    int minArgs = 0;
    int maxArgs = 0;  // the same as minArgs for a fixed count; kExprVariadic for "any number from minArgs on"
    std::string doc;  // one line, shown by the docs and editors
};
constexpr int kExprVariadic =
    8;  // the most arguments a call may have (max / min), and the maxArgs meaning "no fixed count"
// The functions of the language, in a fixed order.
std::span<const ExprFunction> expr_builtin_functions();

struct ExprOptions {
    // True (dialogue): a variable is written `$name`, and a bare word is only a keyword or a function. False (tables): a variable
    // is the bare name, and `$` is an error that says to drop it.
    bool dollarVariables = false;
    // Functions only the host can answer (dialogue: visits("node")); the parser checks their name and argument count.
    std::vector<ExprFunction> hostFunctions;
    // When set, a variable that is not in this list is a parse error with "did you mean". Unset: any name parses and the lookup
    // decides at evaluation time.
    std::optional<std::vector<std::string>> variables;
};

// ---------------------------------------------------------------------------------------------------------- parse / eval --
struct ExprIssue {
    int column = 0;  // 1-based, in characters; 0 = not at one place
    int length = 1;
    std::string message;
    std::string hint;
};
// "column C: <message> <hint>"
std::string expr_issue_text(const ExprIssue& issue);

// Parses `source`. The error carries the same text as `issue` (when given) with its column and length.
Result<Expr> parse_expr(std::string_view source, const ExprOptions& options = {}, ExprIssue* issue = nullptr);

struct ExprEnv {
    // The value of a variable (`name` without any `$`); nullopt = there is no such variable (an error).
    std::function<std::optional<ExprValue>(std::string_view name)> variable;
    // Every variable name, for "did you mean" in the error of an unknown one. Optional.
    std::function<std::vector<std::string>()> variableNames;
    // The host functions the parser accepted: called with already evaluated arguments (a failure is an error with its message).
    std::function<Result<ExprValue>(std::string_view name, std::span<const ExprValue> args)> call;
};

Result<ExprValue> eval_expr(const Expr& expr, const ExprEnv& env, ExprIssue* issue = nullptr);
// eval_expr that must give a bool (a condition); anything else is an error that says what came out.
Result<bool> eval_condition(const Expr& expr, const ExprEnv& env, ExprIssue* issue = nullptr);

// ------------------------------------------------------------------------------------------------------ static analysis --
// The variables an expression reads, without duplicates, in order of first use (what dialogue.check compares with the declared ones).
std::vector<std::string> expr_variables(const Expr& expr);
struct ExprCall {
    std::string name;
    int column = 1;
    int length = 1;
    std::vector<std::optional<ExprValue>> literalArgs;  // per argument: its value when it is a literal, else nullopt
};
// The calls of host functions, in source order (dialogue.check looks up the node named by `visits("node")`).
std::vector<ExprCall> expr_host_calls(const Expr& expr);
// The canonical text: single spaces, only the parentheses that are needed, "double quoted" text, `and` / `or` / `not` as words,
// variables with `$` when `dollarVariables`. Parsing it again gives the same tree (the dialogue and table printers use it).
std::string expr_to_string(const Expr& expr, bool dollarVariables = false);

}  // namespace fa
