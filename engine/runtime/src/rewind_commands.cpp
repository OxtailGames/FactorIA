// play.snapshot, play.restore, play.snapshots, play.forget: taking the running game back (docs/REWIND.md).
#include <cmath>

#include "fa/core/command.h"
#include "fa/runtime/internal/engine_impl.h"

namespace fa {

namespace {
Json parse_schema(const char* text) { return Json::parse(text); }

Json answer(Result<Json> r) {
    if (!r) throw CommandError("invalid_state", r.error().message, r.error().hint);
    return std::move(r.value());
}
}  // namespace

void register_rewind_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"play.snapshot", "Keep the running game as it is now, under a name, to go back to it with play.restore.",
         "Keeps in memory everything the game carries from one step to the next: entities and components, physics, "
         "script "
         "variables, timers, tweens and pending promises, input and looping sounds. Not a save game: it lives while "
         "the "
         "scene runs. Taking a name that exists replaces it; at most 32. From a script (game.snapshot) it is taken at "
         "the end of the frame and the answer is {\"pending\": true}. Result: {name, step, time, bytes, issues: what a "
         "replay would not repeat, each with its fix}. Refused while a tilemap.generate, level.assemble or async "
         "scene.load runs, with a debugger attached and in a streamed world. Example: play.snapshot "
         "{\"name\":\"before_jump\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "name":{"type":"string","minLength":1,"maxLength":64,"default":"default","description":"What play.restore will call it."}}})"),
         false, "game"},
        [&I](const Json& a) { return answer(I.rewind->snapshot(a.value("name", std::string("default")))); });

    I.commands.add(
        {"play.restore", "Take the running game back: to a snapshot by name, or to an earlier step of runtime.rewind.",
         "Give exactly one of `name` (a play.snapshot), `secondsAgo` or `step` (both need factoria.json "
         "runtime.rewind; "
         "`secondsAgo` stops at the oldest step kept and says \"clamped\"). The keys and buttons held now stay held. "
         "Script log lines, one-shot sounds, rumble and requests to the outside are not repeated. "
         "game.on(\"restored\") "
         "fires afterwards. From a script (game.restore, game.rewind) it happens at the end of the frame. A restore of "
         "a "
         "name drops the rewind past. Refused, changing nothing, after a scene change or a script reload since the "
         "capture. Example: play.restore {\"secondsAgo\":2}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "name":{"type":"string","description":"A snapshot taken with play.snapshot."},
               "secondsAgo":{"type":"number","minimum":0,"description":"Game seconds to go back (fixed steps / physics.fixedHz). Needs runtime.rewind."},
               "step":{"type":"integer","minimum":0,"description":"The fixed step to go back to (play.snapshots says the range). Needs runtime.rewind."}}})"),
         false, "game"},
        [&I](const Json& a) {
            const bool name = a.contains("name"), seconds = a.contains("secondsAgo"), step = a.contains("step");
            if (int(name) + int(seconds) + int(step) != 1)
                throw CommandError("invalid_argument", "play.restore takes exactly one of /name, /secondsAgo or /step",
                                   "e.g. play.restore {\"name\": \"before_jump\"} or {\"secondsAgo\": 2}");
            if (name) return answer(I.rewind->restore(a["name"].get<std::string>()));
            if (seconds) return answer(I.rewind->rewind(a["secondsAgo"].get<double>()));
            const double s = a["step"].get<double>();
            if (!(s >= 0.0 && s < 9e15))
                throw CommandError("invalid_argument", "/step is a fixed step of this run, 0 or more",
                                   "play.snapshots says which steps the game can return to");
            return answer(I.rewind->restore_step(static_cast<std::uint64_t>(s)));
        });

    I.commands.add({"play.snapshots", "The snapshots kept and how far back the running game can go.",
                    "Result: {snapshots: [{name, step, time, bytes}], rewind: {enabled, step (now), seconds, every, "
                    "memoryMB, oldestStep, reachSeconds, captures, bytes, unavailable (why the last capture was "
                    "refused)}}. Example: play.snapshots {}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{}})"), true, "game"},
                   [&I](const Json&) { return I.rewind->list(); });

    I.commands.add({"play.forget", "Drop a snapshot, or all of them, and free its memory.",
                    "Give `name` or `all`: true. The past of runtime.rewind stays. Example: play.forget {\"all\":true}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "name":{"type":"string","description":"The snapshot to drop."},
               "all":{"type":"boolean","default":false,"description":"Drop every snapshot."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       const bool all = a.value("all", false);
                       if (a.contains("name") == all)
                           throw CommandError("invalid_argument",
                                              "play.forget takes /name or /all: true, not both or none",
                                              "e.g. play.forget {\"name\": \"before_jump\"}");
                       return answer(I.rewind->forget(a.value("name", std::string()), all));
                   });

    declare_command_capabilities(I.commands, {
                                                 {"play.snapshot", capability_sets::changes_state()},
                                                 {"play.restore", capability_sets::changes_state()},
                                                 {"play.snapshots", capability_sets::reads()},
                                                 {"play.forget", capability_sets::changes_state()},
                                             });
}

}  // namespace fa
