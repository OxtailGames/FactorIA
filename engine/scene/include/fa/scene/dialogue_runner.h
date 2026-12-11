// The dialogue runner (docs/DIALOGUE.md, "Playing a conversation"): plays a parsed `*.dialogue` document (fa/scene/dialogue.h) on a
// `DialogueRunner` component. It is stepped by calls, never by time: a conversation moves when the game starts it, advances it or
// chooses an option, so it reads no clock and no random numbers and the same calls give the same lines and the same events.
//
// ---- Where a conversation is ----
// Everything that decides what happens next lives in the reflected fields of the component (state, node, lineId, cursor, variables,
// visits, chosen), so `scene.save` keeps a conversation exactly where it was and a loaded scene shows the same line again. The
// `cursor` is a path of indexes into the node's statement tree, always of odd length: [i0] is statement i0 of the node's body;
// [i0, c, i1] is statement i1 of the body of option c of the choice list at i0 (or of branch c of the `if` at i0), and so on.
// It is opaque to games and only means something for the version of the document it was written with: a cursor that does not point
// at a line (state "line") or a choice list (state "choices") of the document ends the conversation with an error that says so.
// DialogueRunner::rt holds what is not saved: the loaded document and the list of choices shown now.
//
// ---- Stepping ----
// Entering a node counts a visit and raises "dialogue.node" before the first statement runs. `set`, `if`, `call` and `->` run at
// once; a line stops the runner (state "line", event "dialogue.line") until dialogue_advance, a choice list that lists at least one
// option stops it (state "choices", event "dialogue.choices") until dialogue_choose. A list that lists nothing is logged and the
// flow goes on after it. The end of a node without `->` or `end`, `end` and `-> end` finish the conversation (state "ended", event
// "dialogue.ended" {reason: "end"}). A run of more than kDialogueMaxRunSteps statements without a line or a choice list (a jump loop)
// is an error that ends the conversation: a count, never a time.
//
// ---- Events ----
// All go to the scripts as game events (world.events().game, or DialogueHost::send_event), with `entity` (the runner's id) and
// `file` added to the data described in dialogue.h: started {node}, node {node, visits, tags}, line {id, key, speaker, speakerId,
// text, tags, node, voice}, choices {node, choices: [{index, id, key, text, enabled, reason, tags}]}, chosen {index, id, text},
// tag {name, value, lineId}, call {name, args}, ended {reason, message?}. `tags` is an object {name: value} of the text's tags
// without `id` and `voice`; one "dialogue.tag" follows each "dialogue.line" tag, in order. A line or list shown again because a saved
// conversation was loaded carries `resumed: true`. The events of one call are sent in order when the call finishes.
#pragma once

#include <functional>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/world.h"

namespace fa {

// Statements one run may execute between two stops (a line, a choice list, the end) before it is an error.
constexpr int kDialogueMaxRunSteps = 10000;
constexpr const char* kDialogueStateFormat = "factoria.dialogue/1";  // DialogueRunner::snapshot's "format"

// What the runner needs from the game. Every member is optional (a test with no localization and no audio).
struct DialogueHost {
    // The document of a project path (with the first error of the file as the error). Unset: load_dialogue.
    std::function<Result<std::shared_ptr<const DialogueDoc>>(const std::string& path)> load;
    // The text shown for `key` ("dialogue.<stem>.<id>", "speaker.<name>"): the translation in the current language with `args` (the
    // variables) filled in, else `text` (the file's own text) with them filled in. Unset: `text` through format_message.
    std::function<std::string(const std::string& key, const std::string& text, const Json& args)> localize;
    // The voice clip of a line: the file named by a `#voice:` tag (`tagValue`), else the clip by line id in the current language, then
    // the default language (docs/DIALOGUE.md, "Voice"); "" when there is no such file. Unset: "".
    std::function<std::string(const std::string& stem, const std::string& id, const std::string& tagValue)> voice;
    // Called for every spoken line and every listed choice shown (and the reason of a disabled one): what `dialogue.cover` reads
    // from a play session.
    std::function<void(const std::string& file, const std::string& id)> seen;
    // Unset: the event is appended to world.events().game, where scripts hear it.
    std::function<void(const std::string& name, const Json& data, Entity source)> send_event;
};

struct DialogueStartOptions {
    std::string node;  // "" = DialogueRunner::startNode, else the document's start node
    Json variables =
        Json::object();  // first values that replace the `@var` ones: {name: value}; each must be declared, of its kind
};

// All of these act on the DialogueRunner of `e`, send their events before they return and report a mistake of the caller (not
// started, an index out of range, an unknown variable) as an error that changes nothing. A conversation that fails while it runs (a
// condition that divides by zero, a jump loop, a cursor that no longer fits the file) also returns the error, after it has ended
// with "dialogue.ended" {reason: "error"}.
//
// start: begins from scratch. The variables go back to their `@var` first values (those in `options` replace them), the visit counts
// and the `[once]` record are emptied, the start node is entered and the conversation runs to its first line or list. An error
// found before anything changed (a file, node or variable that does not check out) leaves the component as it was; `*began`
// (when given) tells the two kinds of error apart: false for that one, true once the runner was reset, so an error then is a
// conversation that failed while it ran (it ended with "dialogue.ended" {reason: "error"} and the component is coherent).
Result<void> dialogue_start(World& world, Entity e, const DialogueHost& host, const DialogueStartOptions& options = {},
                            bool* began = nullptr);
// advance: from a shown line to the next statement. An error when the runner waits for a choice, or is not running.
Result<void> dialogue_advance(World& world, Entity e, const DialogueHost& host);
// choose: takes the listed option `index` (its position in the last "dialogue.choices" list) or the option whose text has `id`. An
// option that is listed but disabled is an error with its reason.
Result<void> dialogue_choose(World& world, Entity e, const DialogueHost& host, int index);
Result<void> dialogue_choose_id(World& world, Entity e, const DialogueHost& host, std::string_view id);
// stop: ends a running conversation where it is ("dialogue.ended" {reason: "stopped"}); nothing happens when it is not running.
void dialogue_stop(World& world, Entity e, const DialogueHost& host);
// set_variable: sets a declared variable from the game; the value must be of the variable's kind. Nothing else moves.
Result<void> dialogue_set_variable(World& world, Entity e, const DialogueHost& host, const std::string& name,
                                   const Json& value);
// snapshot: the runner's saved state as plain JSON {format, file, startNode, state, node, lineId, cursor, variables, visits,
// chosen}: the same data the reflected fields hold, for a game that keeps its saves itself.
Json dialogue_snapshot(const World& world, Entity e);
// resume: puts a snapshot back (the document is read again, the snapshot is checked against it first: a snapshot that does not fit
// changes nothing). A conversation that was waiting on a line or a list shows it again (`resumed: true`).
Result<void> dialogue_resume(World& world, Entity e, const DialogueHost& host, const Json& state);
// view: {id, file, state, node, lineId, line?, choices?, variables, visits, chosen}: the state plus what is shown now (`line` has the
// fields of the "dialogue.line" event, `choices` the list of "dialogue.choices"; the list is evaluated again, so it follows a
// variable that was set after it was shown, and `choose` then means this list).
Json dialogue_view(World& world, Entity e, const DialogueHost& host);

// Once per fixed step: a runner that is active the first time the system sees it begins when `autostart`; one that was saved
// waiting on a line or list shows it again; one whose `file` was changed while it ran ends ("stopped"). Errors are logged once.
void update_dialogue(World& world, const DialogueHost& host);

}  // namespace fa
