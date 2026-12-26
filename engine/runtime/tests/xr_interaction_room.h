// The room the tests of the interaction kit play in: a player with a simulated headset, and what to put beside them.
#pragma once

#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/xr_interaction.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_interaction.h"
#include "fa/scene/xr_origin.h"

namespace xrtest {

using namespace fa;
namespace stdfs = std::filesystem;

inline constexpr double kDt = 1.0 / 60.0;

// The player at the middle of a floor, with a camera and two hands that hold things.
inline const char* kPlayer = R"({"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
    {"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
    {"id":"rightHand","components":{"Transform":{},"XRTracked":{"track":"rightHand"},"XRGrabber":{}}},
    {"id":"leftHand","components":{"Transform":{},"XRTracked":{"track":"leftHand"},"XRGrabber":{}}}]},
  {"id":"floor","components":{"Transform":{"position":[0,-0.5,0]},"Collider3D":{"size":[30,1,30]}}})";

inline std::string box(const std::string& id, const std::string& position, const std::string& size, float mass,
                       const std::string& grabbable = "{}", const std::string& extra = "") {
    return R"({"id":")" + id + R"(","components":{"Transform":{"position":)" + position + R"(},"Collider3D":{"size":)" +
           size + R"(},"RigidBody3D":{"mass":)" + std::to_string(mass) + R"(},"XRGrabbable":)" + grabbable + extra +
           "}}";
}

inline std::string fixed(const std::string& id, const std::string& position, const std::string& size,
                         const std::string& extra = "") {
    return R"({"id":")" + id + R"(","components":{"Transform":{"position":)" + position + R"(},"Collider3D":{"size":)" +
           size + "}" + extra + "}}";
}

struct Room {
    stdfs::path dir = fs::make_temp_dir("fa_xr_interaction_test").value();
    Engine engine;

    explicit Room(const std::string& entities, const std::string& player = kPlayer,
                  const std::vector<std::pair<std::string, std::string>>& scripts = {}, bool headset = true,
                  const std::string& settings = "") {
        stdfs::create_directories(dir / "scripts");
        for (const auto& [name, text] : scripts) put("scripts/" + name, text);
        put("factoria.json", R"({"format":"factoria.project/1","name":"Hands","id":"com.example.hands",
              "mainScene":"main.scene.json","display":{"width":64,"height":64},"physics":{"fixedHz":60})" +
                                 settings + "}");
        put("main.scene.json",
            R"({"format":"factoria.scene/1","entities":[)" + player + (entities.empty() ? "" : "," + entities) + "]}");
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
        if (headset) hands(R"({"right":{"position":[0.2,1,-0.3]},"left":{"position":[-0.2,1,-0.3]}})");
        frames(2);
    }
    ~Room() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    Json call(const char* command, const Json& args = Json::object()) {
        auto r = engine.commands().call(command, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    void frames(int count) {
        for (int i = 0; i < count; ++i) engine.frame(kDt);
    }
    void hands(const std::string& json) { call("xr.simulate", Json{{"hands", Json::parse(json)}}); }
    // Moves a hand there over `steps` steps, its controls as `held` says.
    void move(const std::string& side, Vec3 to, int steps, const std::string& held = R"("grip":1)", int after = 0) {
        const std::string hand = "{\"position\":[" + std::to_string(to.x) + "," + std::to_string(to.y) + "," +
                                 std::to_string(to.z) + "]" + (held.empty() ? "" : "," + held) + "}";
        call("xr.simulate", Json{{"path", Json::array({{{"step", steps}, {"hands", {{side, Json::parse(hand)}}}}})}});
        frames(steps + after);
    }
    World& world() { return engine.world(); }
    Entity find(const char* id) {
        const Entity e = world().find(id);
        REQUIRE(e != kNullEntity);
        return e;
    }
    Vec3 where(const char* id) { return world().world_position(find(id)); }
    template <class T>
    const T& get(const char* id) {
        const T* c = std::as_const(world()).get<T>(find(id));
        REQUIRE(c != nullptr);
        return *c;
    }
    Entity held(const char* hand) { return get<XRGrabber>(hand).held; }
    std::string hash() { return call("game.state_hash")["hash"].get<std::string>(); }
};

inline std::string jointed(const std::string& id, const std::string& position, const std::string& size, float mass,
                           const std::string& joint, const std::string& mechanism) {
    return R"({"id":")" + id + R"(","components":{"Transform":{"position":)" + position + R"(},"Collider3D":{"size":)" +
           size + R"(},"RigidBody3D":{"mass":)" + std::to_string(mass) + R"(},"Joint3D":)" + joint +
           R"(,"XRMechanism":)" + mechanism + "}}";
}

// A player with a body, who can teleport, walk, turn and climb.
inline std::string walking_player(const std::string& locomotion) {
    std::string player = kPlayer;
    const std::string origin = R"("XROrigin":{})";
    player.replace(player.find(origin), origin.size(),
                   origin + R"(,"CharacterController3D":{"radius":0.2,"height":1.7,"center":[0,0.85,0]},)" +
                       R"("XRLocomotion":)" + locomotion);
    return player;
}

inline void stand(Room& room) {
    room.call("xr.simulate", Json::parse(R"({"position":[0,1.6,0]})"));
    room.frames(30);
}

// The session's say on who may take what: "asked" for the first `waits` questions about a thing, then the answer.
struct FakeOwnership : XrOwnership {
    Answer answer = Answer::Mine;
    int waits = 0, asked = 0;
    Answer request(World&, Entity) override { return ++asked <= waits ? Answer::Asked : answer; }
};

}  // namespace xrtest
