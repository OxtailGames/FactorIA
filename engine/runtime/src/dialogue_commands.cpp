// The commands that play dialogue documents (`*.dialogue`, docs/DIALOGUE.md): dialogue.start, .advance, .choose, .stop, .state, .set,
// .snapshot and .resume. They are the game's API (`fa.dialogue` in "factoria"), so the player has them; the commands that create,
// edit and check a document are in tools/authoring. This file also fills Impl::dialogueHost, which the runner (fa/scene/dialogue_runner.h)
// uses to translate a line, find its voice clip and record what was shown, so it must run in every Engine.
#include <algorithm>
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/dialogue_runner.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

bool alive(const World& w, Entity e) { return !e.is_null() && w.alive(e) && !w.pending_destroy(e); }

[[noreturn]] void fail(const char* command, const Error& err, const char* code = "invalid_argument") {
    throw CommandError(code, std::string(command) + ": " + err.message, err.hint);
}

// The DialogueRunner a command acts on: the one `entity` names, else the only one the world has.
Entity target(Engine::Impl& I, const Json& a, const char* command) {
    World& w = I.world;
    if (a.contains("entity") && !a["entity"].is_null()) {
        if (!a["entity"].is_string())
            throw CommandError("invalid_argument", std::string(command) + ": `entity` must be an entity id or name.",
                               "Example: \"entity\": \"elder\".");
        const Entity e = need_entity(w, a, "entity");
        if (!w.get<DialogueRunner>(e))
            throw CommandError(
                "invalid_argument", std::format("{}: '{}' has no DialogueRunner component.", command, w.id_of(e)),
                "Add one: scene.add_component {\"id\": \"" + w.id_of(e) + "\", \"component\": \"DialogueRunner\"}.");
        return e;
    }
    std::vector<Entity> list = w.entities_with(&World::type_of<DialogueRunner>());
    list.erase(std::remove_if(list.begin(), list.end(), [&](Entity e) { return !alive(w, e); }), list.end());
    if (list.size() == 1) return list.front();
    if (list.empty())
        throw CommandError("not_found", std::format("{}: the scene has no DialogueRunner entity.", command),
                           "Add a DialogueRunner component to an entity and set its `file`.");
    std::vector<std::string> ids;
    for (Entity e : list) ids.push_back(w.id_of(e));
    throw CommandError("invalid_argument",
                       std::format("{}: the scene has {} DialogueRunner entities ({}), so say which one.", command,
                                   list.size(), join(ids, ", ")),
                       "Pass `entity`.");
}

std::string text_arg(const Json& a, const char* key, const char* command) {
    if (!a.contains(key) || a[key].is_null()) return {};
    if (!a[key].is_string())
        throw CommandError("invalid_argument",
                           std::format("{}: `{}` must be a string, got {}.", command, key, a[key].dump()),
                           std::format("Example: \"{}\": \"greeting\".", key));
    return a[key].get<std::string>();
}

}  // namespace

void register_dialogue_commands(Engine& /*engine*/, Engine::Impl& I) {
    DialogueHost& h = I.dialogueHost;

    // The text of a key in the current language (the file's own text when no table has it), with the variables filled in.
    h.localize = [&I](const std::string& key, const std::string& text, const Json& args) {
        if (std::optional<std::string> t = I.i18n.translate(key, args)) return *t;
        return format_message(text, args, nullptr,
                              I.i18n.enabled() ? std::string_view(I.i18n.language()) : std::string_view());
    };
    // The voice clip of a line: the file of a `#voice:` tag, else assets/voice/<language>/<stem>/<id>.<ext> in the current language, then
    // the default language (docs/DIALOGUE.md, "Voice"). Needs `localization` in factoria.json for the language folders.
    h.voice = [&I](const std::string& stem, const std::string& id, const std::string& tagValue) -> std::string {
        if (!tagValue.empty()) return fs::exists(tagValue) ? tagValue : std::string();
        std::vector<std::string> languages;
        for (const std::string& l : {I.i18n.language(), I.i18n.default_language()})
            if (!l.empty() && std::find(languages.begin(), languages.end(), l) == languages.end())
                languages.push_back(l);
        for (const std::string& language : languages)
            for (const char* ext : {".ogg", ".wav", ".mp3", ".qoa"}) {
                const std::string path = dialogue_voice_base(language, stem, id) + ext;
                if (fs::exists(path)) return path;
            }
        return {};
    };
    h.seen = [&I](const std::string& file, const std::string& id) {
        std::string key = file;  // the project path with forward slashes, whatever the scene wrote
        std::replace(key.begin(), key.end(), '\\', '/');
        I.dialogueSeen[key].insert(id);
    };

    I.commands.add({"dialogue.start", "Start a conversation (a *.dialogue document) from the beginning.",
                    "Begins the conversation of the DialogueRunner of `entity` from scratch: its variables go back to "
                    "their `@var` first values "
                    "(those in `variables` replace them), the visit counts and the `[once]` record are emptied, the "
                    "start node is entered "
                    "(`node`, else DialogueRunner.startNode, else the document's `@start`) and the conversation runs "
                    "to its first line or "
                    "choice list. Events: \"dialogue.started\", \"dialogue.node\", \"dialogue.line\" or "
                    "\"dialogue.choices\" (docs/DIALOGUE.md, "
                    "\"Playing a conversation\"); they reach scripts in the next step. The file is read now: an error "
                    "names file, line and "
                    "column of its first problem. With only `path`, it starts on the runner entity that has that file "
                    "(one is made when the "
                    "scene has none). A start the call refuses (a file, node or variable that does not check out) "
                    "changes nothing: the runner "
                    "keeps its file, state and variables, and a runner made for the call is removed. Started over a "
                    "conversation that is "
                    "running, it first ends that one with \"dialogue.ended\" {reason: \"stopped\"}. An error found "
                    "while the conversation "
                    "runs (a line that fails) ends it with {reason: \"error\"} and the message. Returns the state like "
                    "dialogue.state. "
                    "Example: dialogue.start "
                    "{\"entity\":\"elder\",\"variables\":{\"gold\":3}}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the one with `path`, or the only DialogueRunner of the scene."},
               "path":{"type":"string","description":"Project path of the document, e.g. \"assets/dialogue/elder.dialogue\". Replaces DialogueRunner.file of `entity`; without `entity` it picks (or makes) the runner entity of that document."},
               "node":{"type":"string","description":"The node to begin at. Default: DialogueRunner.startNode, else the document's @start, else the node `start`, else the first one."},
               "variables":{"type":"object","description":"First values that replace the @var ones, {name: value}. Each must be declared in the document and be of its kind (number, text or bool)."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       World& w = I.world;
                       const std::string path = text_arg(a, "path", "dialogue.start");
                       Entity e;
                       bool created = false;
                       if (a.contains("entity") && !a["entity"].is_null()) {
                           e = target(I, a, "dialogue.start");
                       } else if (!path.empty()) {
                           for (Entity c : w.entities_with(&World::type_of<DialogueRunner>()))
                               if (alive(w, c) && w.get<DialogueRunner>(c)->file == path) {
                                   e = c;
                                   break;
                               }
                           if (e.is_null()) {
                               e = w.create("dialogue");
                               w.info(e).scriptSpawned = true;
                               w.add<DialogueRunner>(e).file = path;
                               created = true;
                           }
                       } else {
                           e = target(I, a, "dialogue.start");
                       }
                       DialogueRunner& rn = *w.get<DialogueRunner>(e);
                       const std::string oldFile = rn.file;
                       if (!path.empty()) rn.file = path;
                       DialogueStartOptions o;
                       o.node = text_arg(a, "node", "dialogue.start");
                       if (a.contains("variables")) {
                           if (!a["variables"].is_object() && !a["variables"].is_null())
                               throw CommandError("invalid_argument",
                                                  "dialogue.start: `variables` must be an object {name: value}, got " +
                                                      a["variables"].dump() + ".",
                                                  "Example: \"variables\": {\"gold\": 3}.");
                           if (a["variables"].is_object()) o.variables = a["variables"];
                       }
                       if (auto r = dialogue_start(w, e, I.dialogueHost, o); !r.ok()) {
                           // A start that fails (a bad file, node or variable) changes nothing: the runner keeps its file, and one made for this call goes.
                           if (created)
                               w.destroy(e);
                           else
                               rn.file = oldFile;
                           fail("dialogue.start", r.error());
                       }
                       return dialogue_view(w, e, I.dialogueHost);
                   });

    I.commands.add({"dialogue.advance", "Move a conversation on from the line it shows.",
                    "Continues the conversation of `entity` (the only DialogueRunner when not given) after the line it "
                    "waits on: the next lines, "
                    "choice lists, jumps and `set`/`call` statements run until the next line or choice list, or the "
                    "end. An error when "
                    "the runner shows a choice list (use dialogue.choose) or is not running (dialogue.start). Returns "
                    "the state like "
                    "dialogue.state. Example: dialogue.advance {\"entity\":\"elder\"}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the only DialogueRunner of the scene."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       const Entity e = target(I, a, "dialogue.advance");
                       if (auto r = dialogue_advance(I.world, e, I.dialogueHost); !r.ok())
                           fail("dialogue.advance", r.error());
                       return dialogue_view(I.world, e, I.dialogueHost);
                   });

    I.commands.add({"dialogue.choose", "Take an option of the choice list a conversation shows.",
                    "Takes the option `index` (its position in the list of the last \"dialogue.choices\" event or "
                    "dialogue.state, counting the "
                    "disabled ones) or the option whose text has the line id `id`, then runs the conversation on to "
                    "its next line, list or end. "
                    "An index out of range, an unknown id and an option that is listed but disabled are errors that "
                    "give the valid ones (a "
                    "disabled option's reason is in the message). Give exactly one of `index` and `id`. Returns the "
                    "state like dialogue.state. "
                    "Example: dialogue.choose {\"entity\":\"elder\",\"index\":1}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the only DialogueRunner of the scene."},
               "index":{"type":"integer","minimum":0,"description":"Position of the option in the list shown (0 is the first listed one)."},
               "id":{"type":"string","description":"The line id of the option's text (the `id` of an entry of \"dialogue.choices\")."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       const bool hasIndex = a.contains("index") && !a["index"].is_null();
                       const bool hasId = a.contains("id") && !a["id"].is_null();
                       if (hasIndex == hasId)
                           throw CommandError("invalid_argument",
                                              hasIndex
                                                  ? "dialogue.choose: give `index` or `id`, not both (/index and /id)."
                                                  : "dialogue.choose: give `index` or `id` (neither was given).",
                                              "Example: {\"index\": 0} or {\"id\": \"c0de42\"}.");
                       int index = -1;
                       std::string id;
                       if (hasIndex) {
                           const Json& v = a["index"];
                           if (!v.is_number_integer() || v.get<long long>() < 0 || v.get<long long>() > 1000000)
                               throw CommandError("invalid_argument",
                                                  "dialogue.choose: `index` must be a whole number from 0, got " +
                                                      v.dump() + " (/index).",
                                                  "Example: \"index\": 0 is the first listed option.");
                           index = int(v.get<long long>());
                       } else {
                           id = text_arg(a, "id", "dialogue.choose");
                       }
                       const Entity e = target(I, a, "dialogue.choose");
                       auto r = hasIndex ? dialogue_choose(I.world, e, I.dialogueHost, index)
                                         : dialogue_choose_id(I.world, e, I.dialogueHost, id);
                       if (!r.ok()) fail("dialogue.choose", r.error());
                       return dialogue_view(I.world, e, I.dialogueHost);
                   });

    I.commands.add(
        {"dialogue.stop", "End a conversation where it is.",
         "Ends the conversation of `entity` (the only DialogueRunner when not given) with the event \"dialogue.ended\" "
         "{reason: "
         "\"stopped\"}; its variables, visit counts and `[once]` record stay (dialogue.start resets them). Nothing "
         "happens when "
         "it is not running. Returns the state like dialogue.state. Example: dialogue.stop {\"entity\":\"elder\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the only DialogueRunner of the scene."}}})"),
         false, "game"},
        [&I](const Json& a) {
            const Entity e = target(I, a, "dialogue.stop");
            dialogue_stop(I.world, e, I.dialogueHost);
            return dialogue_view(I.world, e, I.dialogueHost);
        });

    I.commands.add(
        {"dialogue.state", "What a conversation shows now: its line or choices, variables and visit counts.",
         "Returns {id, file, state, node, lineId, variables, visits, chosen} of the DialogueRunner of `entity` (the "
         "only one when not "
         "given), with `line` {id, key, speaker, speakerId, text, tags, node, voice} while state is \"line\" and "
         "`choices` [{index, "
         "id, key, text, enabled, reason, tags}] while it is \"choices\" (the list is evaluated again against the "
         "variables, so it "
         "follows a `dialogue.set`; dialogue.choose then means this list). `error` says why a saved position no longer "
         "fits the "
         "file. Read-only: it changes nothing in the runner (not the visit counts, not the record of what was shown). "
         "A game that "
         "was loaded mid-conversation draws its box from this. Example: dialogue.state {\"entity\":\"elder\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the only DialogueRunner of the scene."}}})"),
         true, "game"},
        [&I](const Json& a) { return dialogue_view(I.world, target(I, a, "dialogue.state"), I.dialogueHost); });

    I.commands.add(
        {"dialogue.set", "Set a variable of a conversation from the game.",
         "Sets the declared (`@var`) variable `name` of the DialogueRunner of `entity` to `value`, which must be of "
         "the variable's kind "
         "(number, text or bool): the conditions of the document read it as `$name` from the next statement on, and "
         "`dialogue.state` "
         "lists the choices again with it. dialogue.start resets the variables, so set them after it (or pass "
         "`variables` to it). A "
         "name the document does not declare is an error with \"did you mean\". Returns the state like dialogue.state. "
         "Example: "
         "dialogue.set {\"name\":\"gold\",\"value\":12}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["name","value"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the only DialogueRunner of the scene."},
               "name":{"type":"string","description":"The variable, without the `$`."},
               "value":{"description":"The new value: a number, a text or a bool, of the kind the document declares."}}})"),
         false, "game"},
        [&I](const Json& a) {
            const std::string name = text_arg(a, "name", "dialogue.set");
            if (name.empty() || !a.contains("value"))
                throw CommandError("invalid_argument", "dialogue.set: `name` and `value` are required.",
                                   "Example: {\"name\":\"gold\",\"value\":12}.");
            const Entity e = target(I, a, "dialogue.set");
            if (auto r = dialogue_set_variable(I.world, e, I.dialogueHost, name, a["value"]); !r.ok())
                fail("dialogue.set", r.error());
            return dialogue_view(I.world, e, I.dialogueHost);
        });

    I.commands.add({"dialogue.snapshot", "The state of a conversation as plain JSON, to keep in a save slot.",
                    "Returns {id, state} where `state` is {format, file, startNode, state, node, lineId, cursor, "
                    "variables, visits, chosen}: "
                    "exactly what the DialogueRunner component saves with the scene, for a game that keeps its saves "
                    "itself (storage). "
                    "dialogue.resume puts it back. Example: dialogue.snapshot {\"entity\":\"elder\"}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the only DialogueRunner of the scene."}}})"),
                    true, "game"},
                   [&I](const Json& a) {
                       const Entity e = target(I, a, "dialogue.snapshot");
                       return Json::object({{"id", I.world.id_of(e)}, {"state", dialogue_snapshot(I.world, e)}});
                   });

    I.commands.add(
        {"dialogue.resume", "Put a saved conversation back where it was.",
         "Restores the DialogueRunner of `entity` from a `state` that dialogue.snapshot returned: file, variables, "
         "visit counts, "
         "`[once]` record and position. The document is read again and the snapshot is checked against it first (a "
         "node, a "
         "position or a variable the file no longer has is an error that changes nothing). A conversation that waited "
         "on a line "
         "or a choice list shows it again with the events \"dialogue.line\" / \"dialogue.choices\" (`resumed: true`). "
         "Returns "
         "the state like dialogue.state. Example: dialogue.resume {\"state\": {...}}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["state"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the DialogueRunner. Without it: the only DialogueRunner of the scene."},
               "state":{"type":"object","description":"What dialogue.snapshot returned in `state`, unchanged."}}})"),
         false, "game"},
        [&I](const Json& a) {
            if (!a.contains("state") || !a["state"].is_object())
                throw CommandError(
                    "invalid_argument",
                    "dialogue.resume: `state` is required and must be the object dialogue.snapshot returned (/state).",
                    "Example: dialogue.resume {\"state\": <the `state` of dialogue.snapshot>}.");
            const Entity e = target(I, a, "dialogue.resume");
            if (auto r = dialogue_resume(I.world, e, I.dialogueHost, a["state"]); !r.ok())
                fail("dialogue.resume", r.error());
            return dialogue_view(I.world, e, I.dialogueHost);
        });

    declare_command_capabilities(I.commands, {
                                                 {"dialogue.start", capability_sets::changes_state()},
                                                 {"dialogue.advance", capability_sets::changes_state()},
                                                 {"dialogue.choose", capability_sets::changes_state()},
                                                 {"dialogue.stop", capability_sets::changes_state()},
                                                 {"dialogue.state", capability_sets::reads()},
                                                 {"dialogue.set", capability_sets::changes_state()},
                                                 {"dialogue.snapshot", capability_sets::reads()},
                                                 {"dialogue.resume", capability_sets::changes_state()},
                                             });
}

}  // namespace fa
