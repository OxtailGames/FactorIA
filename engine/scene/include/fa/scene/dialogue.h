// Dialogue documents: a `*.dialogue` file is the text of a conversation, written the way a person writes a script, with nodes,
// lines with a speaker and tags, choices with conditions, variables, jumps, visit counts and calls into the game's scripts. A
// `DialogueRunner` component plays one in the game (docs/DIALOGUE.md is the format and the reference; this header is the data model
// and the entry points every part of M104 shares).
//
// The file is plain UTF-8 text, parsed by parse_dialogue() into a DialogueDoc: plain data, checked as a whole, every problem listed
// with the file, line and column, what is wrong, how to fix it and a "did you mean" for names (DialogueIssue, like SongIssue in
// fa/audio/song.h). parse_dialogue() and the other functions below are PURE: they read no clock, no random numbers and no world, so
// the same text gives the same document and the same ids on every run and platform. Conditions and assignments are written in
// the small expression language of fa/scene/expr.h (`$gold >= 10 and visits("hub") > 2`).
//
// ---- What this header fixes, by name, so every package agrees ----
// Implemented by 104.1a (engine/scene/src/dialogue.cpp): parse_dialogue, check_dialogue, print_dialogue, assign_dialogue_ids,
//   dialogue_texts, dialogue_text_key, dialogue_voice_base, load_dialogue, clear_dialogue_cache.
// Commands (names only; each package registers its own):
//   runtime (engine/runtime; the player has them; the JS API fa.dialogue.* calls them):
//     dialogue.start {entity | path, node, variables}   dialogue.advance {entity}   dialogue.choose {entity, index | id}
//     dialogue.stop {entity}   dialogue.state {entity}   dialogue.set {entity, name, value} (a variable)
//     dialogue.snapshot {entity} (the runner's state as plain JSON)   dialogue.resume {entity, state}
//   authoring (tools/authoring; they write project files):
//     dialogue.create   dialogue.list   dialogue.add_node   dialogue.set_node   dialogue.remove_node   dialogue.rename_node
//     dialogue.fix_ids (writes the ids the lines lack)   dialogue.restore (the undo payload of the others)
//     dialogue.check {path?} (every problem of one file, or of all)   dialogue.cover {session} (which lines a play session showed)
// Game events (world.on(name, ...); the data is a JSON object that always has `entity`, the runner's id, and `file`):
//     dialogue.started {node}        dialogue.node {node, visits}       dialogue.line {id, key, speaker, text, tags, node, voice}
//     dialogue.choices {choices: [{index, id, key, text, enabled, reason, tags}]}      dialogue.chosen {index, id}
//     dialogue.tag {name, value, lineId}   dialogue.call {name, args}   dialogue.ended {reason: "end" | "stopped" | "error"}
// Script API (104.2b): fa.dialogue.start / advance / choose / stop / state / set / snapshot / resume, and
//   fa.dialogue.onCall(name, handler) for the `call name(args)` statements.
// Component: DialogueRunner (components.h). Reflected fields, saved by scene.save: file, startNode, autostart, and the run state.
// Project hooks (104.1b): project.validate checks every *.dialogue; project.graph kind "dialogue"; the line ids join the
//   localization checks (docs/LOCALIZATION.md); `*.dialogue` files live anywhere under assets/ (assets/dialogue/ by convention).
#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/expr.h"

namespace fa {

inline constexpr const char* kDialogueSuffix = ".dialogue";
// The first word after `->` that means "end the conversation"; no node may have this name.
inline constexpr const char* kDialogueEndTarget = "end";
// The name of the function the dialogue language adds to expr.h: visits("node") = how many times the runner entered the node.
inline constexpr const char* kDialogueVisitsFunction = "visits";

// ------------------------------------------------------------------------------------------------------------ limits --
// A deterministic count of what a file holds, never a time: a file over a limit is an error that names the limit.
constexpr int kDialogueMaxFileBytes = 2 * 1024 * 1024;
constexpr int kDialogueMaxNodes = 2000;
constexpr int kDialogueMaxStatements = 20000;  // in the whole file
constexpr int kDialogueMaxDepth = 16;          // nesting of if / choice blocks (the indentation levels)
constexpr int kDialogueMaxChoices = 16;        // choices of one list
constexpr int kDialogueMaxTextBytes = 4000;    // one line or choice text
constexpr int kDialogueMaxVars = 500;
constexpr int kDialogueMaxCallArgs = 8;

// --------------------------------------------------------------------------------------------------------------- issues --
enum class DialogueSeverity { Error, Warning };

// One problem of a `.dialogue` file. `line` and `column` are 1-based (the column counts characters, not bytes); `length` is how
// many characters it covers (an editor underlines them). `code` is a short stable name of the problem ("missing-target",
// "unreachable-node", "dead-end", "unknown-variable", "unknown-speaker", "duplicate-id", "bad-indent", ...): tests and tools
// switch on it, people read `message` and `hint`.
struct DialogueIssue {
    std::string file;
    int line = 0;
    int column = 0;
    int length = 1;
    DialogueSeverity severity = DialogueSeverity::Error;
    std::string code;
    std::string message;
    std::string hint;
};

// "<file>: line L, column C: [warning: ]<message> <hint>": the message every command and CLI shows for an issue.
std::string dialogue_issue_text(const DialogueIssue& issue);

// ------------------------------------------------------------------------------------------------------------- the model --
// A `#name` or `#name:value` marker at the end of a line (docs/DIALOGUE.md, "Tags"). `id` and nothing else is reserved: it is
// kept in DialogueText::id, not here. `voice` is a normal tag that names an audio file.
struct DialogueTag {
    std::string name;
    std::string value;  // "" for a `#name` with no value
};

// A text a person reads and a translator translates: a spoken line, the text of a choice, the reason of a disabled choice.
struct DialogueText {
    std::string text;  // as written, escapes resolved; `{name}` placeholders are kept (the localization placeholders)
    // The stable id of this text (docs/DIALOGUE.md, "Line ids"). When `explicitId` the file has `#id:...`; otherwise the parser
    // filled in the PROVISIONAL id "<node>_<n>" (n counts the texts of the node from 1) so a document always has an id for
    // every text, and assign_dialogue_ids() makes the real ones.
    std::string id;
    bool explicitId = false;
    std::vector<DialogueTag> tags;
    int line = 0;
    int column = 1;
    // Where the characters of `text` are in the source, so a check can point at a placeholder: the column of its first
    // character (0 = not known) and the offsets of `text` where a written escape (`\n`, `\\`...) stands for one character.
    int bodyColumn = 0;
    std::vector<int> escapeAt;
};

enum class DialogueStmtKind { Line, Choices, If, Set, Jump, Call, End };
const char* dialogue_stmt_kind_name(DialogueStmtKind k);  // "line", "choices", "if", "set", "jump", "call", "end"

struct DialogueStmt;

// One option of a choice list: `* [if COND] [enable COND else "reason"] [once] text`.
struct DialogueChoice {
    DialogueText text;
    Expr showIf;    // empty() = always listed; false hides the choice
    Expr enableIf;  // empty() = always selectable; false lists it greyed out and it cannot be chosen
    DialogueText
        disabledReason;  // text of `else "..."` (empty text = none); its id is "<choice id>_why", never written
    bool once = false;   // `[once]`: hidden after it was chosen once (the runner records it)
    std::vector<DialogueStmt> body;
    int line = 0;
};

// One branch of an if block: `if COND` / `elif COND` (cond not empty) or `else` (cond empty).
struct DialogueBranch {
    Expr cond;
    std::vector<DialogueStmt> body;
    int line = 0;
    bool isElse = false;
};

struct DialogueStmt {
    DialogueStmtKind kind = DialogueStmtKind::Line;
    int line = 0;
    int column = 1;
    // Line: `speaker: text #tags`  (speaker "" for narration written `: text`)
    std::string speaker;
    DialogueText text;
    // Choices: the options of one list, in order. After the chosen option's body the flow continues after the list.
    std::vector<DialogueChoice> choices;
    // If: `if` / `elif` / `else` branches, in order.
    std::vector<DialogueBranch> branches;
    // Set: `set $variable = value`, `+=`, `-=`, `*=`, `/=`. `compound` is None for `=`, else the operator applied to the old value.
    std::string variable;    // without the `$`
    int variableColumn = 0;  // Set: the column of the `$` on `line` (1-based; 0 = not known)
    Expr value;              // Set: the right side
    ExprOp compound = ExprOp::None;
    // Jump: `-> node`. Call: `call name(args)`.
    std::string target;
    int targetColumn = 0;  // Jump: the column of the node name on `line` (1-based; 0 = not known)
    std::string callName;
    std::vector<Expr> callArgs;
};

struct DialogueNode {
    std::string name;  // letters, digits and `_`, starting with a letter or `_`; unique in the file; not "end"
    std::vector<DialogueTag> tags;      // the `#tags` of the `== name #tags` header
    std::vector<std::string> comments;  // the `//` lines right above the header, without the `//` and one space
    std::vector<DialogueStmt> body;
    int line = 0;     // the `==` line
    int endLine = 0;  // the last line that belongs to the node (a splice replaces line..endLine)
};

struct DialogueVar {
    std::string name;
    ExprValue initial;  // `@var gold = 10`
    int line = 0;
};

struct DialogueDoc {
    std::string file;  // the path the text was read from, for messages ("" for text with no file)
    std::string stem;  // the file name without folders and without ".dialogue": the namespace of its localization keys
    std::vector<std::string> comments;  // the `//` lines before the first directive or node
    std::string start;                  // `@start node`; "" = none written
    int startLine = 0;  // the line of `@start` (0 = none); the node name starts at startColumn (1-based)
    int startColumn = 1;
    std::vector<std::string> speakers;  // `@speakers a, b`; empty = any speaker is accepted
    std::vector<DialogueVar> vars;
    std::vector<DialogueNode> nodes;
    std::int64_t mtime = 0;  // when it was loaded from a file (load_dialogue); 0 otherwise

    const DialogueNode* find_node(std::string_view name) const;
    // The node a conversation starts at: `@start`, else a node called "start", else the first one; "" for no nodes.
    std::string start_node() const;
};

// ---------------------------------------------------------------------------------------------------------------- parse --
struct DialogueParse {
    DialogueDoc doc;
    std::vector<DialogueIssue> issues;  // errors and warnings, in file order
    bool ok() const {
        for (const DialogueIssue& i : issues)
            if (i.severity == DialogueSeverity::Error) return false;
        return true;
    }
};

// Reads the text of a `.dialogue` file. It never throws and never stops at the first problem: it lists what it can and still
// returns the nodes it understood (an editor shows them). Syntax only (what is on every line, indentation, expressions, ids,
// duplicate node names); whether a jump has a target, a variable exists and so on is check_dialogue(). `file` is the project
// path, used for the messages and for `doc.stem`.
DialogueParse parse_dialogue(std::string_view text, std::string_view file = {});

// What a game can answer that a file cannot say by itself.
struct DialogueCheckOptions {
    // Names of the game's `call` handlers; when not empty, a `call` of another name is an error with "did you mean". Empty: not checked.
    std::vector<std::string> knownCalls;
    // Speakers the project knows (from the other dialogue files and the `speaker.<id>` localization keys), added to the file's
    // own `@speakers` list when it has one.
    std::vector<std::string> knownSpeakers;
};

// The problems of a parsed document that need the whole of it: a `->` to a node that is not there (error, with "did you mean"),
// a node nothing can reach from the start node (warning), a node whose flow ends without `end` or `->` (warning: write `end`
// to say it is on purpose), a variable used but not declared with `@var` (error, "did you mean"), a `{placeholder}` of a text
// that is no variable (error), a speaker not in `@speakers` (error), `visits("node")` of a node that is not there (error),
// an id used twice (error), a text without an explicit id (warning: "run dialogue.fix_ids"), a `set` of a variable to a kind of
// value other than its `@var` (error), a choice list with no choice that can ever be listed (warning). Same issue type as the parser.
std::vector<DialogueIssue> check_dialogue(const DialogueDoc& doc, const DialogueCheckOptions& options = {});

// The canonical text of a document: 4-space indentation, one blank line between nodes, the order `@` directives, nodes with their
// comments, tags and `#id:` at the end of each text, expressions through expr_to_string. parse_dialogue(print_dialogue(d)) gives
// a document equal to d, and printing that gives the same text again. Comments between statements are not kept (only those above a
// node and at the top): the commands that edit a node replace the lines of that node and leave the rest of the file as it is.
std::string print_dialogue(const DialogueDoc& doc);

// ------------------------------------------------------------------------------------------------------------------- ids --
// One text of a document with where it is and what its localization key is.
struct DialogueTextRef {
    std::string id;
    std::string key;   // dialogue_text_key(doc.stem, id)
    std::string kind;  // "line", "choice" or "reason"
    std::string node;
    std::string speaker;  // "" for narration and for choices
    std::string text;
    bool explicitId = false;
    int line = 0;
    int column = 1;
};

// Every text of the document in file order: spoken lines, choice texts, and the reasons of disabled choices.
std::vector<DialogueTextRef> dialogue_texts(const DialogueDoc& doc);

// The localization key of a text: "dialogue.<stem>.<id>" (so locales/<lang>.json holds {"dialogue": {"<stem>": {"<id>": "..."}}}).
std::string dialogue_text_key(std::string_view stem, std::string_view id);
// The id of the reason of a disabled choice: "<choice id>_why".
std::string dialogue_reason_id(std::string_view choiceId);
// Where the voice clip of a text is, without extension: "assets/voice/<language>/<stem>/<id>" (docs/DIALOGUE.md, "Voice").
std::string dialogue_voice_base(std::string_view language, std::string_view stem, std::string_view id);
// The key to compare a file or folder name of a voice clip (a stem, an id) the way the platform's file system does: lower case on
// Windows and macOS (their default volumes ignore case, so `Elder/` serves the dialogue `elder`), unchanged elsewhere. Never for the
// localization keys: a string table compares text exactly on every platform.
std::string dialogue_file_key(std::string_view name);

// Gives every text without an explicit id its real id and marks it explicit; returns how many it set. Deterministic: the id is the first
// six lower-case hex digits of the 64-bit FNV-1a hash of "<stem> NUL <node> NUL <speaker> NUL <text>", and when the file already uses
// that id the hash input gets "NUL <n>" (n = 2, 3, ...) added until it is free. An id that is written is never changed again, even
// when its text is edited: that is what keeps translations and voice files attached (docs/DIALOGUE.md, "Line ids").
int assign_dialogue_ids(DialogueDoc& doc);

// ------------------------------------------------------------------------------------------------------------------ files --
// Reads, parses and caches `path` (a project path), by path, modification time and size, like load_timeline. An error is the first
// error of the file (all of them in `issues` when given, warnings included).
Result<std::shared_ptr<const DialogueDoc>> load_dialogue(std::string_view path,
                                                         std::vector<DialogueIssue>* issues = nullptr);
void clear_dialogue_cache();

}  // namespace fa
