// animator.* (docs/animation/ANIMATION_GRAPH_COMMANDS.md): editing graph files and Animator fields, undo, references,
// revisions, anim.check's graph findings and the runtime commands.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kGraph = "anim/hero.animgraph.json";

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Animator Commands Test",
  "id": "com.example.animatorcommands",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 },
  "physics": { "fixedHz": 60 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "hero", "name": "hero", "components": {
        "MeshRenderer": { "mesh": "rig.gltf" },
        "Animator": { "clips": { "idle": "anim/idle.anim.json", "walk": "anim/walk.anim.json",
                                 "run": "anim/run.anim.json", "attack": "anim/attack.anim.json",
                                 "alien": "anim/alien.anim.json" } } } },
    { "id": "flat", "name": "flat", "components": {
        "Animator": { "clips": { "bob": "anim/bob.anim.json", "nod": "anim/nod.anim.json" } } } },
    { "id": "bare", "name": "bare", "components": { "MeshRenderer": { "mesh": "rig.gltf" } } }
  ]
})";

void write(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

std::string clip3(const std::string& tracks, const std::string& more = R"("duration":1,"loop":true)") {
    return R"({"format":"factoria.anim3d/1",)" + more + R"(,"tracks":[)" + tracks + "]}";
}

std::string tip(double degrees) {
    return R"({"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,)" + std::to_string(degrees) + "]}]}";
}

struct Game {
    stdfs::path dir;
    Engine engine;

    explicit Game(const std::string& name) {
        dir = fs::make_temp_dir("fa_animator_cmd_" + name).value();
        write(dir / "factoria.json", kProject);
        write(dir / "scenes/main.scene.json", kScene);
        std::error_code ec;
        stdfs::copy_file(stdfs::path(FA_RENDER_DATA_DIR) / "skinned_two_bone.gltf", dir / "rig.gltf", ec);
        REQUIRE_FALSE(ec);
        write(dir / "anim/idle.anim.json", clip3(tip(0)));
        write(dir / "anim/walk.anim.json", clip3(tip(20), R"("duration":1,"loop":true,"groundSpeed":1.5)"));
        write(dir / "anim/run.anim.json", clip3(tip(40), R"("duration":0.5,"loop":true,"groundSpeed":4)"));
        write(dir / "anim/attack.anim.json", clip3(tip(90), R"("duration":0.25,"loop":false)"));
        write(dir / "anim/alien.anim.json",
              clip3(R"({"bone":"pelvis","channel":"rotation","keys":[{"t":0,"value":[0,0,0]}]},
                       {"bone":"spine","channel":"rotation","keys":[{"t":0,"value":[0,0,0]}]})"));
        for (const char* n : {"bob", "nod"})
            write(dir / ("anim/" + std::string(n) + ".anim.json"),
                  R"({"format":"factoria.anim/1","duration":1,"loop":true,"tracks":[
                      {"path":"","component":"Transform","field":"position","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,4,0]}]}]})");
        EngineConfig config;
        config.projectDir = dir.generic_string();
        config.headless = true;
        config.hotReload = false;
        std::string error;
        REQUIRE_MESSAGE(engine.init(config, nullptr, &error), error);
    }
    ~Game() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    Json ok(const std::string& command, const Json& args) {
        const CommandResult r = engine.commands().call(command, args);
        INFO(command, " ", args.dump());
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    // The text of the refusal.
    std::string no(const std::string& command, const Json& args) {
        const CommandResult r = engine.commands().call(command, args);
        INFO(command, " ", args.dump());
        CHECK_FALSE(r.ok);
        return r.ok ? std::string() : r.error.dump();
    }
    Json undo(const Json& result) {
        REQUIRE(result.contains("undo"));
        return ok(result["undo"]["command"].get<std::string>(), result["undo"]["args"]);
    }
    std::string text(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    Json file(const std::string& rel) const { return Json::parse(text(rel)); }
    bool exists(const std::string& rel) const { return stdfs::exists(dir / rel); }
    Json animator(const char* id) { return ok("scene.get_entity", {{"id", id}})["components"]["Animator"]; }
};

bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

Json g(Json args) {
    args["graph"] = kGraph;
    return args;
}

Json clip_state(const char* clip) { return Json{{"clip", clip}}; }

// idle <-> move{walk, run}, an attack from anywhere and a second layer.
Json locomotion() {
    return Json::parse(R"({
      "params": { "speed": 0, "sprint": false, "arm": 1 },
      "states": {
        "idle": { "clip": "idle" },
        "move": {
          "states": { "walk": { "clip": "walk" }, "run": { "clip": "run" } },
          "entry": "walk",
          "transitions": [
            { "from": "walk", "to": "run", "when": "speed > 2" },
            { "from": "run", "to": "walk", "when": "speed <= 2" }
          ]
        },
        "attack": { "clip": "attack", "loop": false }
      },
      "transitions": [
        { "from": "idle", "to": "move", "when": "speed > 0.1" },
        { "from": "move", "to": "idle", "when": "speed <= 0.1" },
        { "from": "idle", "to": "/move/run", "when": "sprint" },
        { "to": "attack", "when": "hit" },
        { "from": "attack", "to": "idle", "onFinish": true }
      ],
      "masks": { "upper": { "bones": ["Tip"] } },
      "layers": [
        { "name": "arms", "mask": "upper", "weight": "arm",
          "states": { "rest": { "clip": "idle" }, "wave": { "clip": "walk" } },
          "transitions": [ { "from": "rest", "to": "wave", "when": "speed > 3" },
                           { "from": "wave", "to": "rest", "when": "speed <= 3" } ] }
      ]
    })");
}

Json create_args() {
    Json args = locomotion();
    args["graph"] = kGraph;
    args["entity"] = "hero";
    return args;
}

std::vector<std::string> kinds(const Json& checked) {
    std::vector<std::string> out;
    for (const Json& f : checked["findings"]) out.push_back(f["kind"].get<std::string>());
    return out;
}

const Json* finding(const Json& checked, const std::string& kind) {
    for (const Json& f : checked["findings"])
        if (f["kind"] == kind) return &f;
    return nullptr;
}

}  // namespace

TEST_CASE("animator.create writes the graph and gives it to the entity, and undo takes both back") {
    Game game("create");
    Json dry = create_args();
    dry["dryRun"] = true;
    const Json planned = game.ok("animator.create", dry);
    CHECK(planned["dryRun"] == true);
    CHECK_FALSE(game.exists(kGraph));

    const Json made = game.ok("animator.create", create_args());
    CHECK(made["graph"] == kGraph);
    CHECK(made["entity"] == "hero");
    CHECK(made["revision"] == planned["revision"]);
    CHECK(game.file(kGraph).begin().key() == "format");
    CHECK(game.animator("hero")["graph"] == kGraph);
    CHECK(has(game.no("animator.create", create_args()), "overwrite"));

    const Json got = game.ok("animator.get", {{"graph", kGraph}});
    CHECK(got["revision"] == made["revision"]);
    CHECK(got["statePaths"] == Json::array({"idle", "move", "move/walk", "move/run", "attack"}));
    CHECK(got["transitions"].size() == 5);
    CHECK(got["layers"][0]["name"] == "arms");
    const std::size_t inAll = 5 + got["layers"][0]["states"].size();
    CHECK(got["layers"][0]["states"].size() > 0);
    CHECK(got["stateCount"] == inAll);  // the same whichever layer is asked for
    CHECK(game.ok("animator.get", {{"graph", kGraph}, {"layer", "arms"}})["stateCount"] == inAll);
    const Json ofEntity = game.ok("animator.get", {{"entity", "hero"}});
    CHECK(ofEntity["stateCount"] == inAll);
    CHECK(ofEntity["kind"] == "skeletal");
    CHECK(ofEntity["states"].empty());
    CHECK(ofEntity["merged"]["states"].contains("move"));

    game.undo(made);
    CHECK_FALSE(game.exists(kGraph));
    CHECK(game.animator("hero").value("graph", std::string()).empty());

    // An entity without an Animator gets one, and undo removes it.
    const Json bare = game.ok("animator.create", {{"graph", kGraph}, {"entity", "bare"}});
    CHECK(game.animator("bare")["graph"] == kGraph);
    const Json removed = game.undo(bare);
    CHECK_FALSE(game.ok("scene.get_entity", {{"id", "bare"}})["components"].contains("Animator"));
    game.undo(removed);  // redo
    CHECK(game.animator("bare")["graph"] == kGraph);

    // A graph that `validate` would refuse is not written.
    CHECK(has(game.no("animator.create", {{"graph", "anim/bad.animgraph.json"},
                                          {"states", {{"a", clip_state("idle")}}},
                                          {"transitions", Json::array({{{"to", "nowhere"}, {"when", "x"}}})}}),
              "nowhere"));
    CHECK_FALSE(game.exists("anim/bad.animgraph.json"));
}

TEST_CASE(
    "animator.set_state, set_param and set_transition keep key order and unknown keys; refused edits write nothing") {
    Game game("edit");
    write(game.dir / kGraph, R"({"format":"factoria.animgraph/1","$schema":"x.json","editor":{"note":1},
        "states":{"idle":{"clip":"idle","note":"keep"}}})");

    const Json param = game.ok("animator.set_param", g({{"name", "speed"}, {"value", 0}}));
    CHECK(param["changed"] == true);
    Json file = game.file(kGraph);
    std::vector<std::string> keys;
    for (auto it = file.begin(); it != file.end(); ++it) keys.push_back(it.key());
    CHECK(keys == std::vector<std::string>{"format", "$schema", "editor", "states", "params"});
    CHECK(file["editor"]["note"] == 1);

    // The field `note` of a state is not one of the machine's: the edit that touches another state keeps it.
    const Json added = game.ok("animator.set_state", g({{"state", "walk"}, {"fields", clip_state("walk")}}));
    CHECK(added["created"] == true);
    CHECK(game.file(kGraph)["states"]["idle"]["note"] == "keep");
    game.ok("animator.set_state", g({{"state", "walk"}, {"fields", {{"loop", false}}}, {"first", true}}));
    file = game.file(kGraph);
    CHECK(file["states"].begin().key() == "walk");
    CHECK(file["states"]["walk"] == Json{{"clip", "walk"}, {"loop", false}});
    game.ok("animator.set_state", g({{"state", "walk"}, {"fields", {{"loop", nullptr}}}}));
    CHECK_FALSE(game.file(kGraph)["states"]["walk"].contains("loop"));

    // A state inside a state.
    game.ok("animator.set_state",
            g({{"state", "move"}, {"fields", {{"entry", "walk"}, {"states", {{"walk", clip_state("walk")}}}}}}));
    game.ok("animator.set_state", g({{"state", "move/run"}, {"fields", clip_state("run")}}));
    CHECK(game.file(kGraph)["states"]["move"]["states"]["run"]["clip"] == "run");
    CHECK(has(game.no("animator.set_state", g({{"state", "moev/run"}, {"fields", clip_state("run")}})), "move"));

    const std::string before = game.text(kGraph);
    const Json first = game.ok("animator.set_transition",
                               g({{"fields", {{"from", "idle"}, {"to", "walk"}, {"when", "speed > 0.1"}}}}));
    CHECK(first["index"] == 0);
    CHECK(has(game.no("animator.set_transition", g({{"fields", {{"from", "idle"}, {"to", "nowhere"}}}})), "nowhere"));
    CHECK(has(game.no("animator.set_state", g({{"state", "walk"}, {"fields", {{"loop", "no"}}}})), "loop"));
    CHECK(has(game.no("animator.set_transition", g({{"fields", {{"to", "walk"}, {"when", "nope > 1"}}}})), "nope"));
    CHECK(game.file(kGraph)["transitions"].size() == 1);

    game.undo(first);
    CHECK(game.text(kGraph) == before);

    // Nothing to do: not written, no undo.
    const Json same = game.ok("animator.set_param", g({{"name", "speed"}, {"value", 0}}));
    CHECK(same["changed"] == false);
    CHECK_FALSE(same.contains("undo"));
}

TEST_CASE("animator transitions are changed by position under a revision, and a changed file is a conflict") {
    Game game("transitions");
    game.ok("animator.create", create_args());
    const std::string revision = game.ok("animator.get", {{"graph", kGraph}})["revision"];

    CHECK(has(game.no("animator.remove_transition", g({{"index", 0}})), "revision"));
    CHECK(has(game.no("animator.set_transition", g({{"index", 0}, {"fields", {{"fade", 0.1}}}})), "revision"));

    const Json changed =
        game.ok("animator.set_transition", g({{"index", 0}, {"revision", revision}, {"fields", {{"fade", 0.5}}}}));
    CHECK(game.file(kGraph)["transitions"][0]["fade"] == 0.5);
    CHECK(game.file(kGraph)["transitions"][0]["when"] == "speed > 0.1");
    CHECK(changed["revision"] != revision);

    const std::string stale =
        game.no("animator.move_transition", g({{"index", 0}, {"toIndex", 2}, {"revision", revision}}));
    CHECK(has(stale, "conflict"));

    // The refusal of a condition that does not parse ends its sentence once.
    const std::string unreadable =
        game.no("animator.set_transition", g({{"fields", {{"from", "idle"}, {"to", "move"}, {"when", "speed >"}}}}));
    CHECK(has(unreadable, "true or false."));
    CHECK_FALSE(has(unreadable, ".."));

    const Json moved =
        game.ok("animator.move_transition", g({{"index", 0}, {"toIndex", 2}, {"revision", changed["revision"]}}));
    CHECK(game.file(kGraph)["transitions"][2]["fade"] == 0.5);
    const Json removed = game.ok("animator.remove_transition", g({{"index", 2}, {"revision", moved["revision"]}}));
    CHECK(removed["removed"]["fade"] == 0.5);
    CHECK(game.file(kGraph)["transitions"].size() == 4);

    // A sub-machine's own transitions.
    const Json inner =
        game.ok("animator.set_transition",
                g({{"machine", "move"}, {"fields", {{"from", "walk"}, {"to", "run"}, {"when", "sprint"}}}}));
    CHECK(inner["index"] == 2);
    CHECK(game.file(kGraph)["states"]["move"]["transitions"].size() == 3);
    // And a layer's.
    const Json upper =
        game.ok("animator.set_transition",
                g({{"layer", "arms"}, {"fields", {{"from", "rest"}, {"to", "wave"}, {"when", "sprint"}}}}));
    CHECK(upper["index"] == 2);

    for (const double index : {-1.0, 99.0, 0.5, 1e300})
        game.no("animator.remove_transition",
                g({{"index", index}, {"revision", game.ok("animator.get", {{"graph", kGraph}})["revision"]}}));

    // Someone else writes the file: the revision read before is refused.
    const std::string mine = game.ok("animator.get", {{"graph", kGraph}})["revision"];
    game.ok("animator.set_param", g({{"name", "other"}, {"value", 1}}));
    CHECK(has(game.no("animator.set_param", g({{"name", "speed"}, {"value", 2}, {"revision", mine}})), "conflict"));
    CHECK(game.file(kGraph)["params"]["speed"] == 0);
}

TEST_CASE("animator.rename_state follows every reference, at every level, in layers and in the layout") {
    Game game("rename");
    game.ok("animator.create", create_args());
    game.ok("animator.set_layout",
            g({{"positions", {{"idle", {0, 0}}, {"move", {200, 0}}, {"move/run", {10.123, 5}}}}}));
    write(game.dir / "scripts/hero.js", "if (self.entity.animator.state === 'move') {}\n");
    const std::string before = game.text(kGraph);

    const Json outer = game.ok("animator.rename_state", g({{"state", "move"}, {"to", "locomotion"}}));
    CHECK(outer["state"] == "locomotion");
    CHECK(outer["mentions"]["files"] == Json::array({"scripts/hero.js"}));
    Json file = game.file(kGraph);
    std::vector<std::string> states;
    for (auto it = file["states"].begin(); it != file["states"].end(); ++it) states.push_back(it.key());
    CHECK(states == std::vector<std::string>{"idle", "locomotion", "attack"});
    CHECK(file["transitions"][0]["to"] == "locomotion");
    CHECK(file["transitions"][1]["from"] == "locomotion");
    CHECK(file["transitions"][2]["to"] == "/locomotion/run");
    CHECK(file["editor"]["layout"][""].contains("locomotion/run"));
    CHECK(file["editor"]["layout"][""]["locomotion/run"] == Json::array({10.12, 5.0}));

    game.ok("animator.rename_state", g({{"state", "locomotion/walk"}, {"to", "stroll"}}));
    file = game.file(kGraph);
    CHECK(file["states"]["locomotion"]["entry"] == "stroll");
    CHECK(file["states"]["locomotion"]["transitions"][0]["from"] == "stroll");
    CHECK(file["states"]["locomotion"]["transitions"][1]["to"] == "stroll");

    game.ok("animator.rename_state", g({{"layer", "arms"}, {"state", "rest"}, {"to", "down"}}));
    file = game.file(kGraph);
    CHECK(file["layers"][0]["states"].begin().key() == "down");
    CHECK(file["layers"][0]["transitions"][0]["from"] == "down");
    CHECK(file["layers"][0]["transitions"][1]["to"] == "down");
    CHECK(game.ok("animator.get", {{"graph", kGraph}})["issues"].empty());

    CHECK(has(game.no("animator.rename_state", g({{"state", "idle"}, {"to", "attack"}})), "already"));
    game.no("animator.rename_state", g({{"state", "idle"}, {"to", "a/b"}}));
    game.no("animator.rename_state", g({{"state", "idle"}, {"to", "exit"}}));
    CHECK(has(game.no("animator.rename_state", g({{"state", "idel"}, {"to", "x"}})), "idle"));

    // The undo of the first rename is the file as it was, but not over the renames that came after it unasked.
    const std::string later = game.text(kGraph);
    CHECK(has(game.no("animator.restore", outer["undo"]["args"]), "conflict"));
    CHECK(game.text(kGraph) == later);
    Json forced = outer["undo"]["args"];
    forced["files"][0].erase("now");
    const Json back = game.ok("animator.restore", forced);
    CHECK(game.text(kGraph) == before);
    game.undo(back);  // redo
    CHECK(game.text(kGraph) == later);
}

TEST_CASE("an edit of a shared graph warns about the Animators whose own fields it breaks") {
    Game game("users");
    game.ok("animator.create", create_args());
    game.ok("animator.set_transition",
            {{"entity", "hero"}, {"fields", {{"from", "move"}, {"to", "attack"}, {"when", "sprint"}}}});
    const Json clean = game.ok("animator.set_param", g({{"name", "spare"}, {"value", 1}}));
    CHECK_FALSE(clean.contains("warnings"));
    const Json renamed = game.ok("animator.rename_state", g({{"state", "move"}, {"to", "locomotion"}}));
    REQUIRE(renamed.contains("warnings"));
    CHECK(has(renamed["warnings"].dump(), "hero"));
    CHECK(has(renamed["warnings"].dump(), "move"));
}

TEST_CASE("animator.restore puts everything back when one of its entities is refused") {
    Game game("restore");
    game.ok("animator.create", create_args());
    const std::string text = game.text(kGraph);
    const Json hero = game.animator("hero");
    const Json files = Json::array({{{"path", kGraph}, {"text", "{\"format\":\"factoria.animgraph/1\"}"}}});
    game.no("animator.restore",
            {{"files", files},
             {"entities", Json::array({{{"entity", "hero"}, {"fields", {{"state", "idle"}, {"graph", ""}}}},
                                       {{"entity", "bare"}, {"fields", {{"state", "idle"}}}},
                                       {{"entity", "flat"}, {"fields", {{"states", "nonsense"}, {"speed", "x"}}}}})}});
    CHECK(game.text(kGraph) == text);
    CHECK(game.animator("hero") == hero);
    CHECK_FALSE(game.ok("scene.get_entity", {{"id", "bare"}})["components"].contains("Animator"));
}

TEST_CASE("animator.remove_state, remove_param, set_mask and the layers refuse to leave references behind") {
    Game game("remove");
    game.ok("animator.create", create_args());

    const std::string named = game.no("animator.remove_state", g({{"state", "move/walk"}}));
    CHECK(has(named, "force"));
    CHECK(has(named, "entry"));
    const Json walk = game.ok("animator.remove_state", g({{"state", "move/walk"}, {"force", true}}));
    CHECK(walk["removedTransitions"] == 2);
    Json file = game.file(kGraph);
    CHECK(walk["entry"] == "run");
    CHECK(file["states"]["move"]["entry"] == "run");
    CHECK(file["states"]["move"]["states"].size() == 1);
    game.undo(walk);

    const Json move = game.ok("animator.remove_state", g({{"state", "move"}, {"force", true}}));
    CHECK(move["removedTransitions"] == 3);
    CHECK(game.file(kGraph)["transitions"].size() == 2);
    game.undo(move);

    CHECK(has(game.no("animator.remove_param", g({{"name", "speed"}})), "transition"));
    CHECK(has(game.no("animator.remove_param", g({{"name", "arm"}})), "weight"));
    game.no("animator.remove_param", g({{"name", "nothing"}}));
    game.ok("animator.set_param", g({{"name", "spare"}, {"value", true}}));
    game.ok("animator.remove_param", g({{"name", "spare"}}));
    CHECK_FALSE(game.file(kGraph)["params"].contains("spare"));

    CHECK(has(game.no("animator.set_mask", g({{"name", "upper"}, {"mask", nullptr}})), "arms"));
    game.ok("animator.set_mask", g({{"name", "root"}, {"mask", {{"bones", {"Root"}}, {"children", false}}}}));
    CHECK(game.file(kGraph)["masks"].contains("root"));
    game.ok("animator.set_mask", g({{"name", "root"}, {"mask", nullptr}}));
    CHECK_FALSE(game.file(kGraph)["masks"].contains("root"));

    const Json body =
        game.ok("animator.set_layer", g({{"layer", "lean"}, {"fields", {{"clip", "walk"}, {"mode", "additive"}}}}));
    CHECK(body["created"] == true);
    CHECK(body["index"] == 1);
    game.ok("animator.move_layer", g({{"layer", "lean"}, {"toIndex", 0}}));
    CHECK(game.file(kGraph)["layers"][0]["name"] == "lean");
    game.ok("animator.set_layer", g({{"layer", "lean"}, {"fields", {{"name", "tilt"}, {"weight", 0.5}}}}));
    CHECK(game.file(kGraph)["layers"][0] ==
          Json{{"name", "tilt"}, {"clip", "walk"}, {"mode", "additive"}, {"weight", 0.5}});
    CHECK(has(game.no("animator.set_layer", g({{"layer", "tilt"}, {"fields", {{"name", "arms"}}}})), "already"));
    CHECK(has(game.no("animator.set_layer", g({{"layer", "masked"}, {"fields", {{"mask", "uper"}}}})), "upper"));
    const Json gone = game.ok("animator.remove_layer", g({{"layer", "tilt"}}));
    CHECK(game.file(kGraph)["layers"].size() == 1);
    CHECK(has(game.no("animator.remove_layer", g({{"layer", "amrs"}})), "arms"));
    game.undo(gone);
    CHECK(game.file(kGraph)["layers"].size() == 2);

    const std::string revision = game.ok("animator.get", {{"graph", kGraph}})["revision"];
    const Json layout = game.ok("animator.set_layout", g({{"layer", "arms"}, {"positions", {{"rest", {1, 2}}}}}));
    CHECK(layout["revision"] == revision);  // positions are not the machine
    CHECK(game.ok("animator.get", g({{"layer", "arms"}}))["layout"]["rest"] == Json::array({1.0, 2.0}));
    game.no("animator.set_layout", g({{"positions", {{"idle", {1}}}}}));
    game.no("animator.set_layout", g({{"positions", {{"idle", "here"}}}}));
    game.no("animator.set_layout", {{"entity", "hero"}, {"positions", Json::object()}});
}

TEST_CASE("animator.* edits an Animator's own fields over its graph, and moves a machine to a file and back") {
    Game game("inline");
    game.ok("animator.set_state", {{"entity", "hero"}, {"state", "idle"}, {"fields", clip_state("idle")}});
    const Json param = game.ok("animator.set_param", {{"entity", "hero"}, {"name", "speed"}, {"value", 0}});
    game.ok("animator.set_state", {{"entity", "hero"}, {"state", "walk"}, {"fields", clip_state("walk")}});
    game.ok("animator.set_transition",
            {{"entity", "hero"}, {"fields", {{"from", "idle"}, {"to", "walk"}, {"when", "speed > 0"}}}});
    CHECK(game.animator("hero")["states"]["walk"]["clip"] == "walk");
    CHECK(game.animator("hero")["params"].contains("speed"));
    const Json renamed = game.ok("animator.rename_state", {{"entity", "hero"}, {"state", "walk"}, {"to", "go"}});
    CHECK(game.animator("hero")["transitions"][0]["to"] == "go");
    game.undo(renamed);
    CHECK(game.animator("hero")["states"].contains("walk"));
    CHECK(param.contains("undo"));
    game.no("animator.set_state", {{"entity", "hero"}, {"state", "walk"}, {"fields", {{"clip", "wlak"}}}});
    CHECK(game.animator("hero")["states"]["walk"]["clip"] == "walk");

    const Json extracted = game.ok("animator.extract", {{"entity", "hero"}, {"graph", kGraph}});
    CHECK(game.animator("hero")["graph"] == kGraph);
    CHECK(game.animator("hero").value("states", Json::object()).empty());
    CHECK(game.file(kGraph)["states"]["walk"]["clip"] == "walk");
    CHECK(game.file(kGraph)["transitions"].size() == 1);

    // Over a graph file, an edit of a state the file has is kept in the Animator and leaves the file alone.
    const std::string shared = game.text(kGraph);
    game.ok("animator.set_state", {{"entity", "hero"}, {"state", "walk"}, {"fields", {{"speed", 2}}}});
    CHECK(game.animator("hero")["states"]["walk"] == Json{{"clip", "walk"}, {"speed", 2}});
    CHECK(game.text(kGraph) == shared);
    CHECK(has(game.no("animator.rename_state", {{"entity", "hero"}, {"state", "idle"}, {"to", "wait"}}), "graph file"));
    CHECK(has(game.no("animator.remove_state", {{"entity", "hero"}, {"state", "idle"}}), "graph file"));

    const Json inlined = game.ok("animator.inline", {{"entity", "hero"}});
    CHECK(game.animator("hero").value("graph", std::string()).empty());
    CHECK(game.animator("hero")["states"]["walk"]["speed"] == 2);
    CHECK(game.animator("hero")["states"]["idle"]["clip"] == "idle");
    CHECK(game.exists(kGraph));
    game.undo(inlined);
    CHECK(game.animator("hero")["graph"] == kGraph);
    CHECK_FALSE(game.animator("hero")["states"].contains("idle"));

    game.undo(extracted);
    CHECK_FALSE(game.exists(kGraph));
    CHECK(game.animator("hero").value("graph", std::string()).empty());
    CHECK(game.animator("hero")["states"]["walk"]["clip"] == "walk");

    // Sync markers have nowhere to go inline.
    game.ok("animator.create",
            {{"graph", kGraph}, {"entity", "bare"}, {"markers", {{"walk", {{{"name", "footL"}, {"time", 0}}}}}}});
    CHECK(has(game.no("animator.inline", {{"entity", "bare"}}), "dropMarkers"));
    CHECK(game.ok("animator.inline", {{"entity", "bare"}, {"dropMarkers", true}})["droppedMarkers"] ==
          Json::array({"walk"}));
}

TEST_CASE("animator.* works on a 2D clip Animator and answers about it at run time") {
    Game game("flat");
    game.ok("animator.set_state", {{"entity", "flat"}, {"state", "bob"}, {"fields", clip_state("bob")}});
    game.ok("animator.set_state", {{"entity", "flat"}, {"state", "nod"}, {"fields", clip_state("nod")}});
    game.ok("animator.set_param", {{"entity", "flat"}, {"name", "tired"}, {"value", false}});
    game.ok("animator.set_transition",
            {{"entity", "flat"}, {"fields", {{"from", "bob"}, {"to", "nod"}, {"when", "tired"}, {"fade", 0}}}});
    CHECK(game.ok("animator.get", {{"entity", "flat"}})["kind"] == "clips");

    game.ok("game.step", {{"frames", 6}});
    Json state = game.ok("animator.state", {{"entity", "flat"}});
    CHECK(state["kind"] == "clips");
    CHECK(state["state"] == "bob");

    // Scrub reads a pose and changes nothing.
    const std::string hash = game.ok("game.state_hash", Json::object()).dump();
    const Json scrubbed = game.ok("animator.scrub", {{"entity", "flat"}, {"state", "bob"}, {"time", 0.5}});
    CHECK(scrubbed["tracks"][0]["value"][1].get<double>() == doctest::Approx(2.0).epsilon(0.01));
    CHECK(game.ok("game.state_hash", Json::object()).dump() == hash);

    game.ok("animator.set", {{"entity", "flat"}, {"name", "tired"}, {"value", true}});
    game.ok("game.step", {{"frames", 6}});
    state = game.ok("animator.state", {{"entity", "flat"}});
    CHECK(state["state"] == "nod");
    REQUIRE_FALSE(state["transitions"].empty());
    CHECK(state["transitions"].back()["from"] == "bob");
    CHECK(state["transitions"].back()["to"] == "nod");
    CHECK(state["transitions"].back()["reason"] == "when tired");

    CHECK(has(game.no("animator.state", {{"entity", "bare"}}), "Animator"));
    game.no("animator.set", {{"entity", "flat"}, {"name", "tired"}, {"value", Json::array()}});
    game.no("animator.scrub", {{"entity", "flat"}, {"state", "nothing"}});
    game.no("animator.scrub", {{"entity", "flat"}, {"time", 1e30}});
}

TEST_CASE("animator.state and scrub tell the open states, the sources and the bones of a skinned model") {
    Game game("skinned");
    game.ok("animator.create", create_args());
    game.ok("animator.set", {{"entity", "hero"}, {"name", "speed"}, {"value", 1}});
    game.ok("game.step", {{"frames", 60}});
    Json state = game.ok("animator.state", {{"entity", "hero"}});
    CHECK(state["kind"] == "skeletal");
    CHECK(state["graph"] == kGraph);
    REQUIRE(state["open"].size() == 2);
    CHECK(state["open"][0]["path"] == "move");
    CHECK(state["open"][1]["path"] == "move/walk");
    REQUIRE(state["sources"].size() == 1);
    CHECK(state["sources"][0]["clip"] == "walk");
    CHECK(state["layers"][0]["name"] == "arms");
    CHECK(state["layers"][0]["state"] == "rest");
    CHECK(state["transitions"].back()["reason"] == "when speed > 0.1");

    game.ok("animator.trigger", {{"entity", "hero"}, {"name", "hit"}});
    game.ok("game.step", {{"frames", 1}});
    CHECK(game.ok("animator.state", {{"entity", "hero"}})["state"] == "attack");

    const std::string hash = game.ok("game.state_hash", Json::object()).dump();
    const Json a = game.ok("animator.scrub", {{"entity", "hero"}, {"state", "idle"}, {"bones", {"Tip"}}});
    const Json b = game.ok("animator.scrub", {{"entity", "hero"}, {"state", "idle"}, {"bones", {"Tip"}}});
    CHECK(a == b);
    CHECK(a["bones"][0]["bone"] == "Tip");
    CHECK(game.ok("game.state_hash", Json::object()).dump() == hash);
}

TEST_CASE("animator.scrub without Play shows the graph as it is now, with the start values of its parameters") {
    Game game("scrub_edit");
    Json args = create_args();
    args["params"] = {{"speed", 1.5}, {"arm", 1}, {"sprint", false}};
    args["states"]["go"] = {
        {"blend", {{"type", "1d"}, {"x", "speed"}, {"points", Json::parse(R"([{"clip":"idle","at":0},
        {"clip":"walk","at":1.5}])")}}}};
    game.ok("animator.create", args);
    const Json tip = {{"entity", "hero"}, {"state", "go"}, {"bones", {"Tip"}}};
    const Json walk = game.ok("animator.scrub", tip);
    CHECK(walk["values"]["speed"] == 1.5);
    REQUIRE(walk["sources"].size() == 1);
    CHECK(has(walk["sources"].dump(), "walk"));
    CHECK(walk["layers"][0]["weight"] == 1.0);
    Json still = tip;
    still["values"] = {{"speed", 0}};
    CHECK(game.ok("animator.scrub", still)["values"]["speed"] == 0);

    // Edits of the file and of the Animator's own fields, with no step in between.
    game.ok("animator.set_state", g({{"state", "fresh"}, {"fields", clip_state("run")}}));
    CHECK(game.ok("animator.scrub", {{"entity", "hero"}, {"state", "fresh"}})["clip"] == "run");
    game.ok("animator.set_state", g({{"state", "fresh"}, {"fields", clip_state("attack")}}));
    CHECK(game.ok("animator.scrub", {{"entity", "hero"}, {"state", "fresh"}})["clip"] == "attack");
    game.ok("animator.set_state", {{"entity", "hero"}, {"state", "own"}, {"fields", clip_state("walk")}});
    CHECK(game.ok("animator.scrub", {{"entity", "hero"}, {"state", "own"}})["clip"] == "walk");
    game.ok("animator.set_param", g({{"name", "added"}, {"value", 3}}));
    CHECK(game.ok("animator.state", {{"entity", "hero"}})["values"]["added"] == 3);

    // A 2D machine inside a state is entered.
    game.ok("animator.set_state",
            {{"entity", "flat"},
             {"state", "move"},
             {"fields", {{"entry", "bob"}, {"states", {{"nod", clip_state("nod")}, {"bob", clip_state("bob")}}}}}});
    const Json flat = game.ok("animator.scrub", {{"entity", "flat"}, {"time", 0.5}});
    CHECK(flat["state"] == "move/bob");
    CHECK(flat["clip"] == "bob");
    CHECK(flat["tracks"].size() == 1);
}

TEST_CASE("anim.check finds what is wrong with a graph and gives a command that mends it") {
    Game game("check");
    write(game.dir / "scripts/hero.js", "self.entity.animator.set(\"vx\", 1);\nanimator.set('vy', 0);\n");
    Json args = Json::parse(R"({
      "entity": "hero",
      "params": { "vx": 0, "vy": 0, "ghost": 0 },
      "states": {
        "move": { "blend": { "type": "2d", "x": "vx", "y": "vy", "space": "directional", "sync": true, "points": [
          { "clip": "walk", "at": [0, 9] }, { "clip": "run", "at": [4, 0] }, { "clip": "alien", "at": [-1, 0] } ] } },
        "lost": { "clip": "idle" }
      },
      "layers": [ { "name": "arms", "clip": "idle", "mask": { "bones": ["Nope"] } } ]
    })");
    args["graph"] = kGraph;
    // A mask that touches nothing is not an error of `validate`: the graph is written and anim.check says it.
    game.ok("animator.create", args);

    const Json checked = game.ok("anim.check", {{"entity", "hero"}});
    INFO(checked.dump(1));
    CHECK(checked["ok"] == false);
    const Json* unreached = finding(checked, "unreachable_state");
    REQUIRE(unreached);
    CHECK((*unreached)["part"] == "lost");
    const Json* ghost = finding(checked, "param_never_set");
    REQUIRE(ghost);
    CHECK((*ghost)["part"] == "ghost");
    CHECK(has((*ghost)["message"], "text search"));
    // vx and vy are set by the script, so only `ghost` is reported.
    const std::vector<std::string> found = kinds(checked);
    CHECK(std::count(found.begin(), found.end(), std::string("param_never_set")) == 1);
    REQUIRE(finding(checked, "foreign_clip"));
    CHECK((*finding(checked, "foreign_clip"))["clip"] == "alien");
    CHECK((*finding(checked, "foreign_clip"))["fix"]["command"] == "anim3d.retarget");
    REQUIRE(finding(checked, "blend_speed"));
    CHECK(has((*finding(checked, "blend_speed"))["message"], "walk"));
    REQUIRE(finding(checked, "blend_hole"));
    REQUIRE(finding(checked, "mask_empty"));
    REQUIRE(finding(checked, "sync_no_markers"));

    // The fixes of the three that need nothing else.
    for (const char* kind : {"param_never_set", "blend_speed", "unreachable_state"}) {
        const Json& fix = (*finding(checked, kind))["fix"];
        game.ok(fix["command"].get<std::string>(), fix["args"]);
    }
    const Json again = game.ok("anim.check", {{"graph", kGraph}});
    INFO(again.dump(1));
    CHECK_FALSE(finding(again, "param_never_set"));
    CHECK_FALSE(finding(again, "unreachable_state"));
    CHECK(game.file(kGraph)["states"]["move"]["blend"]["points"][0]["at"] == Json::array({0.0, 1.5}));

    // A state of a layer that nothing reaches says its layer.
    game.ok(
        "animator.create",
        {{"graph", "anim/layered.animgraph.json"},
         {"states", {{"idle", clip_state("idle")}}},
         {"layers", Json::array({Json{{"name", "arms"},
                                      {"states", {{"rest", clip_state("idle")}, {"lost", clip_state("idle")}}}}})}});
    const Json layered = game.ok("anim.check", {{"graph", "anim/layered.animgraph.json"}});
    REQUIRE(finding(layered, "unreachable_state"));
    CHECK((*finding(layered, "unreachable_state"))["part"] == "layer arms: lost");

    // A clean graph has no findings, and a broken file is a finding.
    game.ok("animator.create", {{"graph", "anim/clean.animgraph.json"}, {"states", {{"idle", clip_state("idle")}}}});
    CHECK(game.ok("anim.check", {{"graph", "anim/clean.animgraph.json"}})["ok"] == true);
    write(game.dir / "anim/broken.animgraph.json", "{ not json");
    CHECK(finding(game.ok("anim.check", {{"graph", "anim/broken.animgraph.json"}}), "graph_error"));
}

TEST_CASE("animator.* refuses hostile arguments and leaves the project as it was") {
    Game game("hostile");
    game.ok("animator.create", create_args());
    const std::string before = game.text(kGraph);

    game.no("animator.get", Json::object());
    game.no("animator.get", {{"graph", kGraph}, {"entity", "hero"}});
    game.no("animator.get", {{"graph", "factoria.json"}});
    game.no("animator.get", {{"graph", "anim/missing.animgraph.json"}});
    game.no("animator.get", {{"graph", "../outside.animgraph.json"}});
    game.no("animator.get", {{"entity", "nobody"}});
    write(game.dir / "anim/not.animgraph.json", "[1, 2]");
    game.no("animator.set_param", {{"graph", "anim/not.animgraph.json"}, {"name", "a"}, {"value", 1}});
    CHECK(game.text("anim/not.animgraph.json") == "[1, 2]");
    game.no("animator.create", {{"graph", "anim/not.animgraph.json/x.animgraph.json"}});
    game.no("animator.set_param", g({{"name", ""}, {"value", 1}}));
    game.no("animator.set_param", g({{"name", std::string(10000, 'a')}, {"value", 1}}));
    game.no("animator.set_param", g({{"name", "a"}, {"value", "text"}}));
    game.no("animator.set_state", g({{"state", "a//b"}, {"fields", clip_state("idle")}}));
    game.no("animator.set_state", g({{"state", "*"}, {"fields", clip_state("idle")}}));
    game.no("animator.set_state", g({{"state", "a/b/c/d/e/f/g/h/i/j"}, {"fields", clip_state("idle")}}));
    game.no("animator.set_state", g({{"state", "idle"}, {"fields", 3}}));
    game.no("animator.set_state", g({{"state", "idle"}, {"fields", {{"states", 3}}}}));
    game.no("animator.set_transition", g({{"fields", {{"to", 7}}}}));
    game.no("animator.set_layer", g({{"layer", "arms"}, {"fields", {{"states", "x"}}}}));
    game.no("animator.restore", Json::object());
    auto restore = [&](const std::string& json) { game.no("animator.restore", Json::parse(json)); };
    const std::string graph = std::string("{\"path\":\"") + kGraph + "\",";
    restore(R"({"files":[{"path":"factoria.json","text":null}]})");
    restore("{\"files\":[" + graph + "\"text\":\"nonsense\"}]}");
    restore("{\"files\":[" + graph + "\"text\":null}," + graph + "\"text\":null}]}");
    // All or nothing: the second entry is bad, so the first is not applied.
    restore("{\"files\":[" + graph + "\"text\":null}],\"entities\":[{\"entity\":\"nobody\",\"remove\":true}]}");
    CHECK(game.text(kGraph) == before);
    CHECK(game.exists("factoria.json"));
}
