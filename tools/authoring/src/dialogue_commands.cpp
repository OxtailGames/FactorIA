// The commands that check, read and edit dialogue files (*.dialogue, docs/DIALOGUE.md): dialogue.check, dialogue.fix_ids,
// dialogue.create, dialogue.list, dialogue.set_node, dialogue.add_node, dialogue.remove_node, dialogue.rename_node,
// dialogue.cover (which lines a play session showed) and dialogue.restore (the undo and redo of the writing commands).
//
// Every edit works on the TEXT of the file: it replaces, inserts or removes whole lines (or, for a rename, the few characters
// of a name) and leaves everything else byte for byte, comments and line ends included. The edited text is parsed and checked
// again before anything is written: when it holds an error the file did not have, nothing is written and the issues come back.
//
// dialogue.fix_ids edits the text of the file in place: it appends ` #id:<id>` to the lines of the texts that have no id and
// touches nothing else (comments between statements, blank lines, line ends and the spaces at the end of a patched line stay byte for byte). The result is parsed
// again before anything is written: when it does not hold the same document plus the ids, nothing is written.
#include <algorithm>
#include <cctype>
#include <cmath>
#include <functional>
#include <map>
#include <optional>
#include <set>
#include <system_error>

#include "authoring_internal.h"
#include "fa/authoring/dialogue_check.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/play_session.h"
#include "fa/scene/dialogue.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

std::string files_hint() {
    return "Dialogue files end in .dialogue and live under assets/, e.g. assets/dialogue/elder.dialogue.";
}

// The path argument as a project path of a .dialogue file. `writing`: the caller must be allowed to write it.
std::string need_path(const Json& a, const char* command, bool writing) {
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        throw CommandError("invalid_argument", "Missing 'path'.",
                           "Pass the dialogue file, e.g. \"assets/dialogue/elder.dialogue\". " + files_hint());
    std::string path = a["path"].get<std::string>();
    if (writing) {
        path = resolve_caller_project_path(path, command);
    } else if (!fs::is_absolute(path)) {
        auto norm = fs::normalize_checked(path);
        if (!norm.ok() || norm->empty())
            throw CommandError("invalid_argument", "'" + path + "' is outside the project.",
                               "Use a project-relative path such as assets/dialogue/elder.dialogue.");
        path = *norm;
    }
    if (!ends_with(to_lower(path), kDialogueSuffix))
        throw CommandError("invalid_argument", "'" + path + "' is not a dialogue file name.", files_hint());
    return path;
}

Json issue_json(const DialogueProjectIssue& i) {
    Json j = Json::object({{"file", i.file},
                           {"line", i.line},
                           {"column", i.column},
                           {"code", i.code},
                           {"message", i.message},
                           {"hint", i.hint}});
    return j;
}

constexpr const char* kBom = "\xEF\xBB\xBF";

// The whole file as bytes (fs::read_text drops a UTF-8 byte-order mark; an edit must give it back), split in the mark and the text.
struct RawText {
    std::string bom, text;
};
Result<RawText> read_raw(const std::string& path) {
    auto b = fs::read_bytes(path);
    if (!b.ok()) return b.error();
    std::string all(reinterpret_cast<const char*>(b->data()), b->size());
    RawText r;
    if (all.compare(0, 3, kBom) == 0) {
        r.bom = kBom;
        all.erase(0, 3);
    }
    r.text = std::move(all);
    return r;
}

Json undo_of(const std::string& path, const Json& before) {
    return Json::object({{"command", "dialogue.restore"}, {"args", Json::object({{"path", path}, {"text", before}})}});
}

Json issue_json_of(const DialogueIssue& i) {
    return issue_json(DialogueProjectIssue{i.file, i.line, i.column, i.severity == DialogueSeverity::Error, i.code,
                                           i.message, i.hint});
}

// A speaker name, by the parser's rule (docs/DIALOGUE.md, "The file"): ASCII letters, digits and `_`, not starting with a digit.
// Plain byte comparisons: std::isalnum would follow the locale of the process and a UTF-8 byte is never a letter here.
bool is_name(const std::string& n) {
    if (n.empty() || (n[0] >= '0' && n[0] <= '9')) return false;
    for (char c : n) {
        const bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
        if (!ok) return false;
    }
    return true;
}

// ------------------------------------------------------------------------------------------------ text edits --
// The lines of a text, each with its own line end (the last one may have none).
std::vector<std::string> split_keep(const std::string& t) {
    std::vector<std::string> out;
    std::size_t at = 0;
    while (at < t.size()) {
        const std::size_t nl = t.find('\n', at);
        const std::size_t end = nl == std::string::npos ? t.size() : nl + 1;
        out.push_back(t.substr(at, end - at));
        at = end;
    }
    return out;
}

std::string join_lines(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& l : v) out += l;
    return out;
}

std::string line_ending(const std::string& l) {
    if (!l.empty() && l.back() == '\n') return l.size() > 1 && l[l.size() - 2] == '\r' ? "\r\n" : "\n";
    return {};
}

std::string without_ending(const std::string& l) { return l.substr(0, l.size() - line_ending(l).size()); }

bool is_blank(const std::string& l) {
    for (char c : l)
        if (c != ' ' && c != '\t' && c != '\r' && c != '\n') return false;
    return true;
}

// The line end of a file: CRLF when its first line end is one, else LF.
std::string file_eol(const std::string& text) {
    const std::size_t nl = text.find('\n');
    return nl != std::string::npos && nl > 0 && text[nl - 1] == '\r' ? "\r\n" : "\n";
}

// The lines a caller wrote (any line end), without line ends and without the blank lines at both ends.
std::vector<std::string> given_lines(const std::string& t) {
    std::vector<std::string> out;
    for (std::string l : split_keep(t)) out.push_back(without_ending(l));
    for (std::string& l : out)
        while (!l.empty() && l.back() == '\r') l.pop_back();
    while (!out.empty() && is_blank(out.back())) out.pop_back();
    std::size_t first = 0;
    while (first < out.size() && is_blank(out[first])) ++first;
    out.erase(out.begin(), out.begin() + std::ptrdiff_t(first));
    return out;
}

// The lines of a whole node (header included) from what a caller passed: a text that starts with `== name` is the whole node;
// any other text is its body and gets `header`. The statements of a node start at column 1, like the header.
std::vector<std::string> node_lines(const std::string& node, const std::string& text, const std::string& header,
                                    const char* command) {
    std::vector<std::string> in = given_lines(text);
    if (!in.empty() && starts_with(in[0], "==")) {
        std::size_t p = 2;
        while (p < in[0].size() && (in[0][p] == ' ' || in[0][p] == '\t')) ++p;
        std::size_t q = p;
        while (q < in[0].size() && in[0][q] != ' ' && in[0][q] != '\t') ++q;
        const std::string name = in[0].substr(p, q - p);
        if (name != node)
            throw CommandError("invalid_argument",
                               "The text starts with the header of node '" + name + "', but the node is '" + node +
                                   "'.",
                               std::string("To rename a node use dialogue.rename_node (it also updates every `->`). ") +
                                   "Pass " + command + " the body only, or a text that starts with `== " + node + "`.");
        return in;
    }
    std::vector<std::string> out{header};
    for (std::string& l : in) out.push_back(l);
    return out;
}

// A byte offset of a 1-based CHARACTER column of a line.
std::size_t byte_of_column(const std::string& line, int column) {
    std::size_t i = 0;
    int c = 1;
    while (i < line.size() && c < column) {
        ++i;
        while (i < line.size() && (static_cast<unsigned char>(line[i]) & 0xC0) == 0x80) ++i;
        ++c;
    }
    return i;
}

// ---------------------------------------------------------------------------------------------- reading a file --
struct Loaded {
    std::string path;
    std::string bom;   // "" or the UTF-8 byte-order mark the file starts with (kept by every write)
    std::string text;  // without the mark
    DialogueParse parse;
    std::vector<DialogueIssue> problems;  // parser and checker, errors and warnings
};

std::vector<DialogueIssue> problems_of(const DialogueParse& parse) {
    std::vector<DialogueIssue> out = parse.issues;
    for (DialogueIssue& i : check_dialogue(parse.doc)) out.push_back(std::move(i));
    return out;
}

Loaded load_for(const Json& a, const char* command, bool writing) {
    Loaded l;
    l.path = need_path(a, command, writing);
    if (!fs::exists(l.path))
        throw CommandError("not_found",
                           "Dialogue file '" + l.path + "' does not exist. " +
                               did_you_mean(l.path, list_dialogue_files()),
                           files_hint() + " dialogue.create makes a new one.");
    auto text = read_raw(l.path);
    if (!text.ok()) throw CommandError("failed", l.path + ": " + text.error().message, text.error().hint);
    l.bom = text->bom;
    l.text = text->text;
    l.parse = parse_dialogue(l.text, l.path);
    l.problems = problems_of(l.parse);
    return l;
}

std::string need_string(const Json& a, const char* key, const char* what) {
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        throw CommandError("invalid_argument", std::string("Missing '") + key + "'.", what);
    return a[key].get<std::string>();
}

const DialogueNode& need_node(const Loaded& l, const std::string& name) {
    if (const DialogueNode* n = l.parse.doc.find_node(name)) return *n;
    std::vector<std::string> names;
    for (const DialogueNode& n : l.parse.doc.nodes) names.push_back(n.name);
    throw CommandError("not_found", "'" + l.path + "' has no node '" + name + "'. " + did_you_mean(name, names),
                       "dialogue.list shows its nodes.");
}

// ---------------------------------------------------------------------------------------------- writing a file --
// What makes an issue "the same one" before and after an edit: its code and its message with the line numbers it names
// ("already used on line 7") blanked, since an edit above moves them.
std::string issue_key(const DialogueIssue& i) {
    std::string msg;
    for (std::size_t p = 0; p < i.message.size();) {
        if (i.message.compare(p, 5, "line ") == 0 && p + 5 < i.message.size() &&
            std::isdigit(static_cast<unsigned char>(i.message[p + 5]))) {
            msg += "line #";
            p += 5;
            while (p < i.message.size() && std::isdigit(static_cast<unsigned char>(i.message[p]))) ++p;
        } else {
            msg += i.message[p++];
        }
    }
    return i.code + "|" + msg;
}

// Parses `patched`, refuses it when it has an error `before` did not have (or another number of nodes than expected), and
// otherwise writes it. `allowMissingTarget`: dialogue.remove_node {force} leaves `->` that point nowhere, on purpose.
Json write_checked(const std::string& path, const std::string& bom, const std::string& original,
                   const std::string& patched, int expectedNodes, const std::vector<DialogueIssue>& before,
                   bool allowMissingTarget, DialogueParse* parsed) {
    if (patched.size() > std::size_t(kDialogueMaxFileBytes))
        throw CommandError("invalid_argument", "The edit makes the file over the 2 MiB limit of a dialogue file.",
                           "Split the conversation into several files.");
    DialogueParse after = parse_dialogue(patched, path);
    std::map<std::string, int> had;
    for (const DialogueIssue& i : before)
        if (i.severity == DialogueSeverity::Error) ++had[issue_key(i)];
    Json errors = Json::array();
    for (const DialogueIssue& i : problems_of(after)) {
        if (i.severity != DialogueSeverity::Error) continue;
        auto it = had.find(issue_key(i));
        if (it != had.end() && it->second > 0) {
            --it->second;
            continue;
        }
        if (allowMissingTarget && i.code == "missing-target") continue;
        errors.push_back(issue_json_of(i));
    }
    if (!errors.empty())
        throw CommandError("invalid_argument",
                           path + ": the edit would add " + std::to_string(errors.size()) +
                               " error(s) the file does not have now, so nothing was written.",
                           "Fix the text and call again; `errors` lists what the edited file would have.",
                           Json::object({{"errors", errors}}));
    if (int(after.doc.nodes.size()) != expectedNodes)
        throw CommandError("invalid_argument",
                           path + ": the edit would leave " + std::to_string(after.doc.nodes.size()) +
                               " nodes instead of " + std::to_string(expectedNodes) + ", so nothing was written.",
                           "One call edits one node: the text holds a single `== name` header at the start and no `@` "
                           "directives; to add another node use dialogue.add_node.");
    if (auto w = fs::write_text(path, bom + patched); !w.ok())
        throw CommandError("failed", path + ": " + w.error().message,
                           w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
    clear_dialogue_cache();
    if (parsed) *parsed = std::move(after);
    return undo_of(path, bom + original);
}

// ------------------------------------------------------------------------------------------------- the model --
using ExprFn = std::function<void(const Expr&, int line)>;
using StmtFn = std::function<void(const DialogueStmt&)>;

void walk_stmts(const std::vector<DialogueStmt>& body, const StmtFn& onStmt, const ExprFn& onExpr) {
    for (const DialogueStmt& s : body) {
        onStmt(s);
        switch (s.kind) {
            case DialogueStmtKind::Set: onExpr(s.value, s.line); break;
            case DialogueStmtKind::Call:
                for (const Expr& e : s.callArgs) onExpr(e, s.line);
                break;
            case DialogueStmtKind::Choices:
                for (const DialogueChoice& c : s.choices) {
                    onExpr(c.showIf, c.line);
                    onExpr(c.enableIf, c.line);
                    walk_stmts(c.body, onStmt, onExpr);
                }
                break;
            case DialogueStmtKind::If:
                for (const DialogueBranch& b : s.branches) {
                    onExpr(b.cond, b.line);
                    walk_stmts(b.body, onStmt, onExpr);
                }
                break;
            default: break;
        }
    }
}

// The `visits("name")` calls of an expression that name `node`.
std::vector<ExprCall> visits_of(const Expr& e, const std::string& node) {
    std::vector<ExprCall> out;
    if (e.empty()) return out;
    for (ExprCall& c : expr_host_calls(e))
        if (c.name == kDialogueVisitsFunction && !c.literalArgs.empty() && c.literalArgs[0] &&
            c.literalArgs[0]->kind == ExprValue::Kind::Text && c.literalArgs[0]->text == node)
            out.push_back(std::move(c));
    return out;
}

Json tags_json(const std::vector<DialogueTag>& tags) {
    Json out = Json::array();
    for (const DialogueTag& t : tags) out.push_back(Json::object({{"name", t.name}, {"value", t.value}}));
    return out;
}

struct Ref {
    std::string kind;  // "jump", "visits", "start"
    std::string node;  // the node that holds it ("" for @start)
    int line = 0;
};

// Every `->`, `visits("x")` and `@start` that names `name`, outside the node itself.
std::vector<Ref> references_to(const DialogueDoc& doc, const std::string& name) {
    std::vector<Ref> out;
    if (doc.start == name) out.push_back({"start", "", doc.startLine});
    for (const DialogueNode& n : doc.nodes) {
        if (n.name == name) continue;
        walk_stmts(
            n.body,
            [&](const DialogueStmt& s) {
                if (s.kind == DialogueStmtKind::Jump && s.target == name) out.push_back({"jump", n.name, s.line});
            },
            [&](const Expr& e, int line) {
                for (std::size_t i = 0; i < visits_of(e, name).size(); ++i) out.push_back({"visits", n.name, line});
            });
    }
    return out;
}

Json refs_json(const std::vector<Ref>& refs) {
    Json out = Json::array();
    for (const Ref& r : refs) out.push_back(Json::object({{"kind", r.kind}, {"node", r.node}, {"line", r.line}}));
    return out;
}

Json node_result(const DialogueDoc& doc, const std::string& name) {
    const DialogueNode* n = doc.find_node(name);
    return Json::object({{"node", name}, {"line", n ? n->line : 0}, {"endLine", n ? n->endLine : 0}});
}

// A rename: the characters of one name on one line.
struct NameEdit {
    int line = 0;
    std::size_t byte = 0;
    std::string was, now;
};

std::string session_dir_hint() {
    return "Run the game with play.auto (or press Play and Stop in the editor) while a DialogueRunner plays a "
           "conversation: "
           "the session then lists the line ids it showed under `dialogueSeen`.";
}

double percent_of(std::size_t seen, std::size_t total) {
    return total == 0 ? 100.0 : std::round(double(seen) * 1000.0 / double(total)) / 10.0;
}

}  // namespace

void register_dialogue_authoring_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;

    I.commands.add(
        {"dialogue.check",
         "Read dialogue files and list every problem, with file, line, column, code, message and fix.",
         "Checks one `.dialogue` file (`path`) or, without `path`, every `.dialogue` under assets/. Per file: "
         "everything "
         "parse_dialogue and check_dialogue find (bad indents, a `->` to a node that is not there, an undeclared "
         "variable, "
         "an unknown speaker, a duplicate id, an unreachable node, a dead end, a text without an id...: "
         "docs/DIALOGUE.md, "
         "\"Checks\"). For the project: two files with the same name (ignoring case) are an error (`stem-collision`); "
         "and, "
         "as warnings, a line id that a language of `localization.languages` lacks in its table "
         "(`missing-translation`), a key `dialogue.<stem>.<id>` of a table whose line does not exist "
         "(`unused-translation`) and a recording `assets/voice/<language>/<stem>/<id>.ogg` of a line that does not "
         "exist "
         "(`orphan-voice`); only ids written in the file count, never the provisional ones. With a `path` the "
         "translation and voice checks cover that file only. Per kind and table at most 100 are listed, then one issue "
         "says how many were left out. Result: {ok, files: [paths read], errors: [{file, line, column, code, message, "
         "hint}], warnings: [...]}; `ok` is true when there are no errors. Read-only. Example: dialogue.check "
         "{\"path\":\"assets/dialogue/elder.dialogue\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "path":{"type":"string","x-fa-path":"read","description":"Project path of one dialogue, e.g. \"assets/dialogue/elder.dialogue\". Without it every .dialogue under assets/ is checked."}}})"),
         true, "assets"},
        [](const Json& a) {
            std::vector<std::string> only;
            if (a.contains("path") && !a["path"].is_null()) {
                const std::string path = need_path(a, "dialogue.check", false);
                if (!fs::exists(path))
                    throw CommandError("not_found",
                                       "Dialogue file '" + path + "' does not exist. " +
                                           did_you_mean(path, list_dialogue_files()),
                                       files_hint());
                only.push_back(path);
            }
            const DialogueProjectCheck r = check_dialogue_project(only);
            Json errors = Json::array(), warnings = Json::array();
            for (const DialogueProjectIssue& i : r.issues) (i.error ? errors : warnings).push_back(issue_json(i));
            Json files = Json::array();
            for (const std::string& f : r.files) files.push_back(f);
            return Json::object({{"ok", errors.empty()}, {"files", files}, {"errors", errors}, {"warnings", warnings}});
        });

    I.commands.add(
        {"dialogue.fix_ids", "Write the line ids that a dialogue file does not have yet (`#id:...`).",
         "Gives every spoken line and choice text without a written id its stable id (docs/DIALOGUE.md, \"Line ids\": "
         "a hash "
         "of the file name, node, speaker and text) by appending ` #id:<id>` to its line. Nothing else in the file "
         "changes: "
         "comments, blank lines, order and line ends stay as they are, and ids already written never change, even when "
         "their text was edited. Run it again and nothing happens. A file with errors is refused (dialogue.check lists "
         "them) and nothing is written. Result: {path, assigned, ids: [{line, id, text}], undo}; `undo` is "
         "{command, args} for dialogue.restore that puts the file back (null when nothing was assigned). Example: "
         "dialogue.fix_ids {\"path\":\"assets/dialogue/elder.dialogue\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."}}})"),
         false, "assets"},
        [](const Json& a) {
            const std::string path = need_path(a, "dialogue.fix_ids", true);
            if (!fs::exists(path))
                throw CommandError("not_found",
                                   "Dialogue file '" + path + "' does not exist. " +
                                       did_you_mean(path, list_dialogue_files()),
                                   files_hint());
            auto raw = read_raw(path);
            if (!raw.ok()) throw CommandError("failed", path + ": " + raw.error().message, raw.error().hint);
            const std::string bom = raw->bom;
            auto text = Result<std::string>(raw->text);
            DialogueParse parse = parse_dialogue(*text, path);
            std::vector<DialogueIssue> problems = parse.issues;
            for (DialogueIssue& i : check_dialogue(parse.doc)) problems.push_back(std::move(i));
            Json errors = Json::array();
            for (const DialogueIssue& i : problems)
                if (i.severity == DialogueSeverity::Error)
                    errors.push_back(
                        issue_json(DialogueProjectIssue{i.file, i.line, i.column, true, i.code, i.message, i.hint}));
            if (!errors.empty())
                throw CommandError(
                    "invalid_argument", path + " has errors, so its ids are not assigned.",
                    "Fix them first (dialogue.check lists every problem), then run dialogue.fix_ids again.",
                    Json::object({{"errors", errors}}));
            DialogueDoc doc = std::move(parse.doc);
            const std::vector<DialogueTextRef> before = dialogue_texts(doc);
            const int assigned = assign_dialogue_ids(doc);
            const std::vector<DialogueTextRef> after = dialogue_texts(doc);
            if (assigned == 0 || before.size() != after.size())
                return Json::object({{"path", path}, {"assigned", 0}, {"ids", Json::array()}, {"undo", nullptr}});

            // Split the file into lines, keeping each line end, and append the ids.
            std::vector<std::string> lines;
            {
                std::size_t at = 0;
                while (at < text->size()) {
                    std::size_t nl = text->find('\n', at);
                    const std::size_t end = nl == std::string::npos ? text->size() : nl + 1;
                    lines.push_back(text->substr(at, end - at));
                    at = end;
                }
            }
            Json ids = Json::array();
            for (std::size_t i = 0; i < before.size(); ++i) {
                if (before[i].explicitId || before[i].kind == "reason") continue;
                const int ln = before[i].line;
                if (ln < 1 || std::size_t(ln) > lines.size())
                    throw CommandError(
                        "failed", path + ": a text is on line " + std::to_string(ln) + ", which is not in the file.",
                        "Report this: the parser and the file disagree.");
                std::string& l = lines[std::size_t(ln - 1)];
                std::string ending;
                while (!l.empty() && (l.back() == '\n' || l.back() == '\r')) {
                    ending.insert(ending.begin(), l.back());
                    l.pop_back();
                }
                // The spaces at the end of the line stay; the tag follows them (or gets one space of its own).
                const bool spaced = !l.empty() && (l.back() == ' ' || l.back() == '\t');
                l += std::string(spaced ? "" : " ") + "#id:" + after[i].id + ending;
                ids.push_back(Json::object({{"line", ln}, {"id", after[i].id}, {"text", before[i].text}}));
            }
            std::string patched;
            for (const std::string& l : lines) patched += l;

            // The patched text must be the same document with the ids (never write a guess).
            DialogueParse again = parse_dialogue(patched, path);
            const std::vector<DialogueTextRef> check = dialogue_texts(again.doc);
            bool same = again.ok() && check.size() == after.size();
            for (std::size_t i = 0; same && i < check.size(); ++i)
                same = check[i].id == after[i].id && check[i].text == after[i].text &&
                       check[i].explicitId == after[i].explicitId;
            if (!same)
                throw CommandError(
                    "failed", path + ": the file with the ids does not read back the same, so nothing was written.",
                    "Report this: a line has a form dialogue.fix_ids cannot patch.");
            if (auto w = fs::write_text(path, bom + patched); !w.ok())
                throw CommandError("failed", path + ": " + w.error().message,
                                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
            clear_dialogue_cache();
            return Json::object(
                {{"path", path}, {"assigned", assigned}, {"ids", ids}, {"undo", undo_of(path, bom + *text)}});
        });

    I.commands.add(
        {"dialogue.restore",
         "Put a dialogue file back to a whole text, or delete it: the undo and redo of the dialogue.* edits.",
         "Every command that writes a dialogue returns `undo` = {command: \"dialogue.restore\", args: {path, text}}; "
         "calling "
         "it writes `text` (the whole previous file, at most 2 MiB; it is not checked, the file may have had errors) "
         "or, when "
         "`text` is null, deletes the file (the undo of creating one). Its own result carries the `undo` that goes "
         "forward "
         "again (redo). Example: dialogue.restore {\"path\":\"assets/dialogue/elder.dialogue\",\"text\":null}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","text"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."},
               "text":{"type":["string","null"],"description":"The whole text to write, or null to delete the file."}}})"),
         false, "assets"},
        [](const Json& a) {
            const std::string path = need_path(a, "dialogue.restore", true);
            if (!a.contains("text"))
                throw CommandError("invalid_argument", "Missing `text`.",
                                   "Pass the text to write, or null to delete the file.");
            // The undo of this call is the file as it is now: when it cannot be read, nothing is replaced or deleted.
            Json before = nullptr;
            if (fs::exists(path)) {
                auto t = read_raw(path);
                if (!t.ok())
                    throw CommandError("failed",
                                       path + ": the current file cannot be read (" + t.error().message +
                                           "), so it was not changed: there would be no undo.",
                                       "Check that the file is not open or locked elsewhere, then call again.");
                before = t->bom + t->text;
            }
            if (a["text"].is_null()) {
                if (!fs::exists(path))
                    throw CommandError("not_found", "'" + path + "' does not exist, so there is nothing to delete.",
                                       "Nothing to undo here.");
                std::error_code ec;
                fs::remove_file(fs::resolve(path), ec);
                if (ec)
                    throw CommandError("failed", path + ": " + ec.message(),
                                       "Check that the file is not open elsewhere.");
                clear_dialogue_cache();
                return Json::object({{"path", path}, {"deleted", true}, {"undo", undo_of(path, before)}});
            }
            if (!a["text"].is_string())
                throw CommandError("invalid_argument", "`text` must be a string or null.", "Pass the whole file text.");
            const std::string& text = a["text"].get_ref<const std::string&>();
            if (text.size() > std::size_t(kDialogueMaxFileBytes))
                throw CommandError("invalid_argument", "`text` is over the 2 MiB limit of a dialogue file.",
                                   "Split the conversation into several files.");
            if (auto w = fs::write_text(path, text); !w.ok())
                throw CommandError("failed", path + ": " + w.error().message,
                                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
            clear_dialogue_cache();
            return Json::object({{"path", path}, {"deleted", false}, {"undo", undo_of(path, before)}});
        });

    I.commands.add(
        {"dialogue.create", "Create a new dialogue file with a start node (it refuses to overwrite one).",
         "Writes `path` (a new `.dialogue` file under assets/) with an optional `@speakers` line, an `@start` line "
         "when `start` "
         "is given, and one node (`start` by default) that just ends the conversation: fill it with dialogue.set_node. "
         "Refuses a file that already exists. Result: {path, start, speakers, undo}; `undo` is a dialogue.restore call "
         "that "
         "deletes the file. Example: dialogue.create "
         "{\"path\":\"assets/dialogue/elder.dialogue\",\"speakers\":[\"elder\","
         "\"hero\"]}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The new dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."},
               "speakers":{"type":"array","items":{"type":"string"},"description":"The names a line may use (written as `@speakers`). Omit to accept any speaker."},
               "start":{"type":"string","description":"Name of the first node. Default \"start\"."}}})"),
         false, "assets"},
        [](const Json& a) {
            const std::string path = need_path(a, "dialogue.create", true);
            if (fs::exists(path))
                throw CommandError(
                    "invalid_argument", "Dialogue file '" + path + "' already exists.",
                    "dialogue.create never overwrites. Edit it with dialogue.set_node or pick another path.");
            const std::string start =
                a.contains("start") && a["start"].is_string() && !a["start"].get<std::string>().empty()
                    ? a["start"].get<std::string>()
                    : "start";
            std::vector<std::string> speakers;
            if (a.contains("speakers") && a["speakers"].is_array())
                for (const Json& s : a["speakers"]) {
                    if (!s.is_string())
                        throw CommandError("invalid_argument", "/speakers must hold texts.",
                                           "Pass speaker names such as [\"elder\",\"hero\"].");
                    const std::string name = s.get<std::string>();
                    if (!is_name(name))
                        throw CommandError("invalid_argument",
                                           "/speakers/" + std::to_string(speakers.size()) + ": '" + name +
                                               "' is not a speaker name.",
                                           "A speaker is one word: letters, digits and `_`, starting with a letter or "
                                           "`_` (no spaces, commas or line breaks), e.g. [\"elder\",\"hero\"].");
                    speakers.push_back(name);
                }
            std::string text;
            if (!speakers.empty()) text += "@speakers " + join(speakers, ", ") + "\n";
            if (start != "start") text += "@start " + start + "\n";
            if (!text.empty()) text += "\n";
            text += "== " + start + "\nend\n";
            DialogueParse parsed = parse_dialogue(text, path);
            if (!parsed.ok()) {
                Json errors = Json::array();
                for (const DialogueIssue& i : parsed.issues)
                    if (i.severity == DialogueSeverity::Error) errors.push_back(issue_json_of(i));
                throw CommandError(
                    "invalid_argument", path + ": the speakers or the start name are not valid, nothing was written.",
                    "Names are letters, digits and `_`, starting with a letter or `_`; `end` is reserved.",
                    Json::object({{"errors", errors}}));
            }
            if (auto w = fs::write_text(path, text); !w.ok())
                throw CommandError("failed", path + ": " + w.error().message,
                                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
            clear_dialogue_cache();
            Json sp = Json::array();
            for (const std::string& s : speakers) sp.push_back(s);
            return Json::object({{"path", path}, {"start", start}, {"speakers", sp}, {"undo", undo_of(path, nullptr)}});
        });

    I.commands.add(
        {"dialogue.list", "List the nodes, texts, speakers and variables of a dialogue file.",
         "Reads one `.dialogue` file. Result: {path, start (the node a conversation begins at), speakers, variables: "
         "[{name, "
         "initial, line}], nodes: [{name, line, endLine, tags: [{name, value}], targets (the nodes its `->` jump to, "
         "in "
         "order; `-> end` is not one), texts: [{id, key, kind (line, choice, reason), line, speaker, text, "
         "explicitId}]}], issues "
         "(counts of errors and warnings)}. `line`..`endLine` is the range dialogue.set_node replaces. A text with "
         "`explicitId` false shows its provisional id: run dialogue.fix_ids. Read-only. Example: dialogue.list "
         "{\"path\":\"assets/dialogue/elder.dialogue\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"read","description":"Project path of the dialogue, e.g. \"assets/dialogue/elder.dialogue\"."}}})"),
         true, "assets"},
        [](const Json& a) {
            const Loaded l = load_for(a, "dialogue.list", false);
            const DialogueDoc& doc = l.parse.doc;
            const std::vector<DialogueTextRef> texts = dialogue_texts(doc);
            Json nodes = Json::array();
            for (const DialogueNode& n : doc.nodes) {
                std::vector<std::string> targets;
                walk_stmts(
                    n.body,
                    [&](const DialogueStmt& s) {
                        if (s.kind == DialogueStmtKind::Jump &&
                            std::find(targets.begin(), targets.end(), s.target) == targets.end())
                            targets.push_back(s.target);
                    },
                    [](const Expr&, int) {});
                Json tj = Json::array(), xj = Json::array();
                for (const std::string& t : targets) tj.push_back(t);
                for (const DialogueTextRef& t : texts)
                    if (t.node == n.name)
                        xj.push_back(Json::object({{"id", t.id},
                                                   {"key", t.key},
                                                   {"kind", t.kind},
                                                   {"line", t.line},
                                                   {"speaker", t.speaker},
                                                   {"text", t.text},
                                                   {"explicitId", t.explicitId}}));
                nodes.push_back(Json::object({{"name", n.name},
                                              {"line", n.line},
                                              {"endLine", n.endLine},
                                              {"tags", tags_json(n.tags)},
                                              {"targets", tj},
                                              {"texts", xj}}));
            }
            Json sp = Json::array(), vars = Json::array();
            for (const std::string& s : doc.speakers) sp.push_back(s);
            for (const DialogueVar& v : doc.vars)
                vars.push_back(Json::object({{"name", v.name}, {"initial", v.initial.to_json()}, {"line", v.line}}));
            int errors = 0, warnings = 0;
            for (const DialogueIssue& i : l.problems) (i.severity == DialogueSeverity::Error ? errors : warnings)++;
            return Json::object({{"path", l.path},
                                 {"start", doc.start_node()},
                                 {"speakers", sp},
                                 {"variables", vars},
                                 {"nodes", nodes},
                                 {"issues", Json::object({{"errors", errors}, {"warnings", warnings}})}});
        });

    I.commands.add(
        {"dialogue.set_node",
         "Replace the text of one node of a dialogue file, keeping the rest of the file byte for byte.",
         "Replaces the lines `line`..`endLine` of the node (dialogue.list) with `text`: a text that starts with `== "
         "<node>` is "
         "the whole node; any other text is the body and the node's own header line (with its tags) is kept; the "
         "statements of a node start at column 1. Comments above the header, other nodes, blank lines and line ends "
         "(LF or "
         "CRLF) stay as they are. The new file is parsed and checked: when it has an error the file did not have, or "
         "when the "
         "text is not exactly one node, nothing is written and `errors` lists the issues. To rename a node use "
         "dialogue.rename_node. Result: {path, node, line, endLine, undo}; `undo` is a dialogue.restore call. Example: "
         "dialogue.set_node {\"path\":\"assets/dialogue/elder.dialogue\",\"node\":\"start\",\"text\":\"elder: "
         "Hello.\\n-> end\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","node","text"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."},
               "node":{"type":"string","description":"The node to replace."},
               "text":{"type":"string","description":"The new body of the node, or the whole node starting with `== <node>`."}}})"),
         false, "assets"},
        [](const Json& a) {
            const Loaded l = load_for(a, "dialogue.set_node", true);
            const std::string name = need_string(a, "node", "Pass the node name (dialogue.list shows them).");
            if (!a.contains("text") || !a["text"].is_string())
                throw CommandError("invalid_argument", "Missing 'text'.", "Pass the new body of the node as text.");
            const std::string& given = a["text"].get_ref<const std::string&>();
            if (given.size() > std::size_t(kDialogueMaxFileBytes))
                throw CommandError("invalid_argument", "'text' is over the 2 MiB limit of a dialogue file.",
                                   "Send less text.");
            const DialogueNode& node = need_node(l, name);
            std::vector<std::string> lines = split_keep(l.text);
            if (node.line < 1 || node.endLine < node.line || std::size_t(node.endLine) > lines.size())
                throw CommandError("failed", l.path + ": node '" + name + "' is on lines the file does not have.",
                                   "Report this: the parser and the file disagree.");
            const std::size_t b = std::size_t(node.line - 1), e = std::size_t(node.endLine);
            const std::string eol = file_eol(l.text), lastEnd = line_ending(lines[e - 1]);
            std::vector<std::string> repl;
            const std::vector<std::string> fresh =
                node_lines(name, given, without_ending(lines[b]), "dialogue.set_node");
            for (std::size_t i = 0; i < fresh.size(); ++i)
                repl.push_back(fresh[i] + (i + 1 == fresh.size() ? lastEnd : eol));
            lines.erase(lines.begin() + std::ptrdiff_t(b), lines.begin() + std::ptrdiff_t(e));
            lines.insert(lines.begin() + std::ptrdiff_t(b), repl.begin(), repl.end());
            DialogueParse after;
            const Json undo = write_checked(l.path, l.bom, l.text, join_lines(lines), int(l.parse.doc.nodes.size()),
                                            l.problems, false, &after);
            Json out = node_result(after.doc, name);
            out["path"] = l.path;
            out["undo"] = undo;
            return out;
        });

    I.commands.add(
        {"dialogue.add_node", "Add a node to a dialogue file, after another node or at the end.",
         "Inserts the node `node` (a new name) with a blank line between it and its neighbours; the rest of the file "
         "stays "
         "byte for byte. `text` is the body (or the whole node starting with `== <node>`; default: a body that just "
         "ends the "
         "conversation); `after` names the node it goes after (default: the end of the file). The new file is parsed "
         "and "
         "checked like dialogue.set_node: an error the file did not have refuses the write. Result: {path, node, line, "
         "endLine, "
         "undo}. Example: dialogue.add_node "
         "{\"path\":\"assets/dialogue/elder.dialogue\",\"node\":\"farewell\",\"text\":\"elder: "
         "Goodbye.\\n-> end\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","node"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."},
               "node":{"type":"string","description":"Name of the new node: letters, digits and `_`, starting with a letter or `_`; not `end`."},
               "text":{"type":"string","description":"The body of the node, or the whole node starting with `== <node>`. Default: `end`."},
               "after":{"type":"string","description":"An existing node: the new one goes right after it. Default: the end of the file."}}})"),
         false, "assets"},
        [](const Json& a) {
            const Loaded l = load_for(a, "dialogue.add_node", true);
            const std::string name = need_string(a, "node", "Pass the name of the new node.");
            if (l.parse.doc.find_node(name))
                throw CommandError("invalid_argument", "'" + l.path + "' already has a node '" + name + "'.",
                                   "Pick another name, or change that node with dialogue.set_node.");
            const std::string given =
                a.contains("text") && a["text"].is_string() ? a["text"].get<std::string>() : "end";
            if (given.size() > std::size_t(kDialogueMaxFileBytes))
                throw CommandError("invalid_argument", "'text' is over the 2 MiB limit of a dialogue file.",
                                   "Send less text.");
            std::vector<std::string> lines = split_keep(l.text);
            std::size_t pos = lines.size();
            if (a.contains("after") && a["after"].is_string() && !a["after"].get<std::string>().empty()) {
                const std::string after = a["after"].get<std::string>();  // named: no temporary under the reference
                const DialogueNode& prev = need_node(l, after);
                if (prev.endLine < 1 || std::size_t(prev.endLine) > lines.size())
                    throw CommandError("failed", l.path + ": a node is on lines the file does not have.",
                                       "Report this: the parser and the file disagree.");
                pos = std::size_t(prev.endLine);
            }
            const std::string eol = file_eol(l.text);
            if (pos > 0 && line_ending(lines[pos - 1]).empty()) lines[pos - 1] += eol;
            std::vector<std::string> block;
            if (pos > 0 && !is_blank(lines[pos - 1])) block.push_back(eol);
            for (const std::string& n : node_lines(name, given, "== " + name, "dialogue.add_node"))
                block.push_back(n + eol);
            if (pos < lines.size() && !is_blank(lines[pos])) block.push_back(eol);
            lines.insert(lines.begin() + std::ptrdiff_t(pos), block.begin(), block.end());
            DialogueParse after;
            const Json undo = write_checked(l.path, l.bom, l.text, join_lines(lines), int(l.parse.doc.nodes.size()) + 1,
                                            l.problems, false, &after);
            Json out = node_result(after.doc, name);
            out["path"] = l.path;
            out["undo"] = undo;
            return out;
        });

    I.commands.add(
        {"dialogue.remove_node", "Remove a node (and the comments right above its header) from a dialogue file.",
         "Deletes the lines of the node and the comment lines right above its header; the rest of the file stays byte "
         "for "
         "byte. It refuses while a `->` of another node, a `visits(\"node\")` or `@start` names the node, and "
         "`references` "
         "lists them (line and node): change them first, or pass `force` to remove it anyway (the `->` that point at "
         "it then "
         "show up as errors of dialogue.check). Result: {path, node, removed (lines), references, undo}. Example: "
         "dialogue.remove_node {\"path\":\"assets/dialogue/elder.dialogue\",\"node\":\"old\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","node"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."},
               "node":{"type":"string","description":"The node to remove."},
               "force":{"type":"boolean","default":false,"description":"Remove it even when a `->`, `visits()` or `@start` names it."}}})"),
         false, "assets"},
        [](const Json& a) {
            const Loaded l = load_for(a, "dialogue.remove_node", true);
            const std::string name = need_string(a, "node", "Pass the node to remove (dialogue.list shows them).");
            const DialogueNode& node = need_node(l, name);
            const bool force = a.value("force", false);
            const std::vector<Ref> refs = references_to(l.parse.doc, name);
            if (!refs.empty() && !force) {
                std::string where;
                for (std::size_t i = 0; i < refs.size() && i < 5; ++i)
                    where += (i ? ", " : "") + refs[i].kind + " on line " + std::to_string(refs[i].line);
                throw CommandError(
                    "invalid_argument",
                    "Node '" + name + "' is still named " + std::to_string(refs.size()) + " time(s): " + where +
                        (refs.size() > 5 ? ", ..." : "") + ". Nothing was removed.",
                    "Change those first (dialogue.set_node, dialogue.rename_node), or pass force:true to "
                    "remove the node anyway.",
                    Json::object({{"references", refs_json(refs)}}));
            }
            std::vector<std::string> lines = split_keep(l.text);
            const std::size_t e = std::size_t(node.endLine);
            if (node.line < 1 || e > lines.size() || std::size_t(node.line - 1) < node.comments.size())
                throw CommandError("failed", l.path + ": node '" + name + "' is on lines the file does not have.",
                                   "Report this: the parser and the file disagree.");
            const std::size_t b = std::size_t(node.line - 1) - node.comments.size();
            lines.erase(lines.begin() + std::ptrdiff_t(b), lines.begin() + std::ptrdiff_t(e));
            if (b < lines.size() && is_blank(lines[b]) && (b == 0 || is_blank(lines[b - 1])))
                lines.erase(lines.begin() + std::ptrdiff_t(b));
            const Json undo = write_checked(l.path, l.bom, l.text, join_lines(lines), int(l.parse.doc.nodes.size()) - 1,
                                            l.problems, force, nullptr);
            return Json::object({{"path", l.path},
                                 {"node", name},
                                 {"removed", int(e - b)},
                                 {"references", refs_json(refs)},
                                 {"undo", undo}});
        });

    I.commands.add(
        {"dialogue.rename_node", "Rename a node and every `->`, `visits(\"...\")` and `@start` that names it.",
         "Changes the name in the header `== from`, in every `-> from`, in every `visits(\"from\")` of an expression "
         "and in "
         "`@start from`; the rest of the file stays byte for byte. Refuses a `to` that is not a node name, is `end` or "
         "is already a node. Texts without a written id have provisional ids that contain the node name: run "
         "dialogue.fix_ids "
         "first so their ids (and the translations and voice files named after them) do not change. Result: {path, "
         "from, "
         "to, changes, undo}. Example: dialogue.rename_node "
         "{\"path\":\"assets/dialogue/elder.dialogue\",\"from\":\"start\","
         "\"to\":\"greeting\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","from","to"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."},
               "from":{"type":"string","description":"The node's current name."},
               "to":{"type":"string","description":"The new name: letters, digits and `_`, starting with a letter or `_`; not `end`."}}})"),
         false, "assets"},
        [](const Json& a) {
            const Loaded l = load_for(a, "dialogue.rename_node", true);
            const std::string from = need_string(a, "from", "Pass the node's current name.");
            const std::string to = need_string(a, "to", "Pass the new name.");
            const DialogueDoc& doc = l.parse.doc;
            const DialogueNode& node = need_node(l, from);
            if (from == to)
                throw CommandError("invalid_argument", "'from' and 'to' are the same name.", "Pass a new name.");
            if (doc.find_node(to))
                throw CommandError("invalid_argument", "'" + l.path + "' already has a node '" + to + "'.",
                                   "Pick a name no node has.");
            bool valid = !to.empty() && to != kDialogueEndTarget && !(to[0] >= '0' && to[0] <= '9');
            for (char c : to)
                if (!(std::isalnum(static_cast<unsigned char>(c)) || c == '_' ||
                      (static_cast<unsigned char>(c) >= 0x80)))
                    valid = false;
            if (!valid)
                throw CommandError(
                    "invalid_argument", "'" + to + "' is not a node name.",
                    "A node name is letters, digits and `_`, starting with a letter or `_`; `end` is reserved.");

            std::vector<std::string> lines = split_keep(l.text);
            std::vector<NameEdit> edits;
            auto at_column = [&](int line, int column, const std::string& want) {
                if (line < 1 || std::size_t(line) > lines.size()) return;
                const std::string& ln = lines[std::size_t(line - 1)];
                const std::size_t b = byte_of_column(ln, column);
                if (ln.compare(b, want.size(), want) == 0) edits.push_back({line, b, from, to});
            };
            // The header: `== from`.
            {
                const std::string& ln = lines[std::size_t(node.line - 1)];
                std::size_t p = 2;
                while (p < ln.size() && (ln[p] == ' ' || ln[p] == '\t')) ++p;
                if (ln.compare(p, from.size(), from) == 0) edits.push_back({node.line, p, from, to});
            }
            if (doc.start == from && doc.startLine > 0) at_column(doc.startLine, doc.startColumn, from);
            for (const DialogueNode& n : doc.nodes)
                walk_stmts(
                    n.body,
                    [&](const DialogueStmt& s) {
                        if (s.kind != DialogueStmtKind::Jump || s.target != from) return;
                        if (s.targetColumn > 0) {
                            at_column(s.line, s.targetColumn, from);
                        } else if (s.line >= 1 && std::size_t(s.line) <= lines.size()) {
                            const std::string& ln = lines[std::size_t(s.line - 1)];
                            const std::size_t arrow = ln.find("->");
                            const std::size_t p = arrow == std::string::npos ? arrow : ln.find(from, arrow + 2);
                            if (p != std::string::npos) edits.push_back({s.line, p, from, to});
                        }
                    },
                    [&](const Expr& e, int line) {
                        for (const ExprCall& c : visits_of(e, from)) {
                            if (line < 1 || std::size_t(line) > lines.size()) continue;
                            const std::string& ln = lines[std::size_t(line - 1)];
                            const std::size_t b = byte_of_column(ln, c.column);
                            const std::size_t end = byte_of_column(ln, c.column + c.length);
                            // The name is the text right after the opening quote of the literal (not a match inside `visits`).
                            const std::size_t quote = ln.find_first_of("\"'", b);
                            if (quote == std::string::npos || quote + 1 + from.size() > end) continue;
                            if (ln.compare(quote + 1, from.size(), from) == 0)
                                edits.push_back({line, quote + 1, from, to});
                        }
                    });
            std::sort(edits.begin(), edits.end(), [](const NameEdit& x, const NameEdit& y) {
                return x.line != y.line ? x.line > y.line : x.byte > y.byte;
            });
            for (std::size_t i = 0; i < edits.size(); ++i) {
                if (i > 0 && edits[i].line == edits[i - 1].line && edits[i].byte == edits[i - 1].byte) continue;
                lines[std::size_t(edits[i].line - 1)].replace(edits[i].byte, edits[i].was.size(), edits[i].now);
            }
            DialogueParse after;
            const Json undo = write_checked(l.path, l.bom, l.text, join_lines(lines), int(doc.nodes.size()), l.problems,
                                            false, &after);
            if (!after.doc.find_node(to) || after.doc.find_node(from))
                throw CommandError(
                    "failed",
                    l.path + ": the rename did not read back, so the file was written but is not as intended.",
                    "Report this; dialogue.restore with the `undo` of this call puts the file back.",
                    Json::object({{"undo", undo}}));
            return Json::object(
                {{"path", l.path}, {"from", from}, {"to", to}, {"changes", int(edits.size())}, {"undo", undo}});
        });

    I.commands.add(
        {"dialogue.cover", "Which dialogue lines a play session showed and which it never did.",
         "Reads the play session `session` (a folder name of play.sessions; default: the newest session that recorded "
         "dialogue) "
         "and its `dialogueSeen`: {\"<dialogue path>\": [\"<line id>\", ...]}, the ids the DialogueRunners showed "
         "during the run "
         "(play.auto or Play in the editor). Per dialogue file (`path`, or every one under assets/): total texts "
         "(spoken "
         "lines, choices and disabled reasons, with their ids as dialogue.list shows them), seen, percent, `unseen`: "
         "[{id, key, kind, line, node, text}], `unseenNodes` (nodes with texts none of which was shown; a node with no "
         "text "
         "is not listed, the session only records texts) and `staleSeen` (ids the session has that the file no longer "
         "has, not counted; "
         "the file changed since; choices and disabled reasons count as texts). The session's paths are matched after "
         "normalizing them (and ignoring case on Windows and macOS); `missingFiles` lists the dialogue paths the "
         "session "
         "recorded that name no file in the project (deleted or renamed since). Read-only. Example: dialogue.cover "
         "{\"path\":\"assets/dialogue/elder.dialogue\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "session":{"type":"string","description":"Session folder name from play.sessions. Default: the newest session that has `dialogueSeen`."},
               "path":{"type":"string","x-fa-path":"read","description":"Project path of one dialogue. Default: every .dialogue under assets/."}}})"),
         true, "assets"},
        [](const Json& a) {
            std::vector<std::string> only;
            if (a.contains("path") && !a["path"].is_null()) {
                const std::string path = need_path(a, "dialogue.cover", false);
                if (!fs::exists(path))
                    throw CommandError("not_found",
                                       "Dialogue file '" + path + "' does not exist. " +
                                           did_you_mean(path, list_dialogue_files()),
                                       files_hint());
                only.push_back(path);
            }
            const std::vector<std::string> names = play_session_names();
            auto seen_of = [&](const std::string& name) -> std::optional<Json> {
                auto r = load_json_file(std::string(kPlaySessionsDir) + "/" + name + "/session.json");
                if (!r.ok() || !r.value().is_object() || !r.value().contains("dialogueSeen") ||
                    !r.value()["dialogueSeen"].is_object())
                    return std::nullopt;
                return r.value()["dialogueSeen"];
            };
            std::string session;
            std::optional<Json> seen;
            if (a.contains("session") && a["session"].is_string() && !a["session"].get<std::string>().empty()) {
                session = a["session"].get<std::string>();
                if (std::find(names.begin(), names.end(), session) == names.end())
                    throw CommandError("not_found",
                                       "No play session named '" + session + "'. " + did_you_mean(session, names),
                                       "Use play.sessions to list them.");
                seen = seen_of(session);
                if (!seen)
                    throw CommandError("not_found",
                                       "Play session '" + session +
                                           "' has no `dialogueSeen`: it did not record dialogue lines.",
                                       session_dir_hint());
            } else {
                for (std::size_t i = 0; i < names.size() && i < 50 && !seen; ++i)
                    if ((seen = seen_of(names[i]))) session = names[i];
                if (!seen)
                    throw CommandError("not_found",
                                       names.empty()
                                           ? "No play session found under " + std::string(kPlaySessionsDir) + "."
                                           : "None of the newest play sessions has a `dialogueSeen`.",
                                       session_dir_hint());
            }
            // The session's keys are paths as the game wrote them: normalize them like the other commands do (slashes, `./`,
            // `..`) and compare them the way the file system does (dialogue_file_key: ignoring case on Windows and macOS).
            std::map<std::string, std::set<std::string>> byFile;
            std::set<std::string> keyed;
            std::vector<std::string> missingFiles;  // keys of the session that name no file of the project
            for (auto it = seen->begin(); it != seen->end(); ++it) {
                std::string key = it.key();
                for (char& c : key)
                    if (c == '\\') c = '/';
                if (auto norm = fs::normalize_checked(key); norm.ok() && !norm->empty()) key = *norm;
                if (!it.value().is_array()) continue;
                const std::string folded = dialogue_file_key(key);
                if (keyed.insert(folded).second && !fs::exists(key)) missingFiles.push_back(key);
                for (const Json& id : it.value())
                    if (id.is_string()) byFile[folded].insert(id.get<std::string>());
            }
            const std::vector<std::string> files = only.empty() ? list_dialogue_files() : only;
            Json out = Json::array();
            std::size_t allTotal = 0, allSeen = 0;
            for (const std::string& f : files) {
                auto text = fs::read_text(f);
                if (!text.ok()) continue;
                const DialogueParse parse = parse_dialogue(*text, f);
                const std::set<std::string> none;
                auto at = byFile.find(dialogue_file_key(f));
                const std::set<std::string>& ids = at == byFile.end() ? none : at->second;
                std::set<std::string> known;
                Json unseen = Json::array();
                std::size_t total = 0, seenCount = 0;
                std::map<std::string, std::pair<int, int>> perNode;  // node -> {texts, seen}
                std::vector<std::string> order;
                for (const DialogueTextRef& t : dialogue_texts(parse.doc)) {
                    ++total;
                    known.insert(t.id);
                    if (!perNode.count(t.node)) order.push_back(t.node);
                    ++perNode[t.node].first;
                    if (ids.count(t.id)) {
                        ++seenCount;
                        ++perNode[t.node].second;
                    } else {
                        unseen.push_back(Json::object({{"id", t.id},
                                                       {"key", t.key},
                                                       {"kind", t.kind},
                                                       {"line", t.line},
                                                       {"node", t.node},
                                                       {"text", t.text}}));
                    }
                }
                Json never = Json::array(), unknown = Json::array();
                for (const std::string& n : order)
                    if (perNode[n].second == 0) never.push_back(n);
                for (const std::string& id : ids)
                    if (!known.count(id)) unknown.push_back(id);
                allTotal += total;
                allSeen += seenCount;
                out.push_back(Json::object({{"path", f},
                                            {"total", int(total)},
                                            {"seen", int(seenCount)},
                                            {"percent", percent_of(seenCount, total)},
                                            {"unseen", unseen},
                                            {"unseenNodes", never},
                                            {"staleSeen", unknown}}));
            }
            Json missing = Json::array();
            for (const std::string& m : missingFiles) missing.push_back(m);
            return Json::object({{"session", session},
                                 {"total", int(allTotal)},
                                 {"seen", int(allSeen)},
                                 {"percent", percent_of(allSeen, allTotal)},
                                 {"files", out},
                                 {"missingFiles", missing}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"dialogue.check", capability_sets::reads()},
                                                 {"dialogue.fix_ids", capability_sets::writes_project()},
                                                 {"dialogue.restore", capability_sets::writes_project()},
                                                 {"dialogue.create", capability_sets::writes_project()},
                                                 {"dialogue.list", capability_sets::reads()},
                                                 {"dialogue.set_node", capability_sets::writes_project()},
                                                 {"dialogue.add_node", capability_sets::writes_project()},
                                                 {"dialogue.remove_node", capability_sets::writes_project()},
                                                 {"dialogue.rename_node", capability_sets::writes_project()},
                                                 {"dialogue.cover", capability_sets::reads()},
                                             });
}

}  // namespace fa
