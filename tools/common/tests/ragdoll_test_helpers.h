// A project with one rig.create character in an engine, shared by the ragdoll tests.
#pragma once

#include <doctest.h>

#include <string>

#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/runtime/engine.h"

namespace fa::testing {

inline const char* const kPersonModel = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";

inline const char* const kDogModel = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.3,0.3,0.8],"position":[0,0.6,0],"part":"body"},
  {"op":"box","size":[0.14,0.3,0.14],"position":[0,0.8,0.45],"part":"neck"},
  {"op":"box","size":[0.22,0.2,0.3],"position":[0,0.98,0.6],"part":"head"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[0.12,0.23,0.3],"part":"leg_front_l"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[-0.12,0.23,0.3],"part":"leg_front_r"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[0.12,0.23,-0.3],"part":"leg_back_l"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[-0.12,0.23,-0.3],"part":"leg_back_r"},
  {"op":"box","size":[0.06,0.06,0.45],"position":[0,0.65,-0.62],"part":"tail"}]})";

// A project with one rig.create character in an engine.
struct Rag : AssetsProject {
    Engine engine;
    std::string glb;

    Rag(const char* model, const char* templateName, const std::string& jobThreads = "") {
        write_all(file("assets/models/c.model.json"), model);
        ok("rig.create",
           {{"path", "assets/models/c.rig.json"}, {"model", "assets/models/c.model.json"}, {"template", templateName}});
        glb = "assets/models/c.rig.glb";
        authoring::install();
        write_all(
            file("factoria.json"),
            R"({"format":"factoria.project/1","name":"Rag","id":"com.example.rag","mainScene":"scenes/main.scene.json"})");
        write_all(file("scenes/main.scene.json"), R"({"format":"factoria.scene/1","entities":[]})");
        EngineConfig cfg;
        cfg.projectDir = dir;
        cfg.headless = true;
        cfg.hotReload = false;
        cfg.jobThreads = jobThreads;
        std::string error;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &error), error);
    }

    Json run(const std::string& name, const Json& args) {
        const CommandResult r = engine.commands().call(name, args);
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r.result;
    }
    std::string refusal(const Json& args) {
        const CommandResult r = engine.commands().call("ragdoll.create", args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    }
    void spawn(const std::string& model, double scale = 1.0) {
        run("scene.spawn",
            {{"name", "hero"},
             {"components", {{"Transform", {{"scale", {scale, scale, scale}}}}, {"Animator", {{"model", model}}}}}});
    }
    World& world() { return engine.world(); }
    std::string saved() {
        run("scene.save", {{"path", "scenes/state.scene.json"}});
        return parse_json(read_all(file("scenes/state.scene.json")), "scene").value()["entities"].dump();
    }
};

}  // namespace fa::testing
