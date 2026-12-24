// The player's origin with a headset (XROrigin, fa/scene/xr_origin.h): the head camera follows the pose of each step,
// xr.simulate is the headset without one, the poses are inputs (recordings and rewind play them without any headset)
// and the game hears the session's state. The cases with the simulated OpenXR runtime also cover a real session.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>
#include <utility>

#include "../src/xr_hand_look.h"
#include "../src/xr_play.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/platform/input.h"
#include "fa/platform/xr_hands.h"
#include "fa/platform/xr.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/input_recorder.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/serialize.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_origin.h"

#if defined(FA_XR_FAKE_MANIFEST)
#include "programs/xr_fake/fake_client.h"
#endif

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kDt = 1.0 / 60.0;

// A walker that sums where the head is at every step, and keeps what the game heard of the headset.
const char* kWalker = R"JS(
import { Behaviour, game, world } from "factoria";
export default class Walker extends Behaviour {
    onStart() {
        globalThis.heard = [];
        game.on("xrState", (s) => globalThis.heard.push(s.previous + ">" + s.state + (s.closed ? "!" : "")));
        game.on("xrRecentred", () => globalThis.heard.push("recentred"));
    }
    onFixedUpdate() {
        const head = world.find("head");
        const p = head.position, r = head.get("Transform").rotation, me = this.entity.position;
        this.entity.position = { x: me.x + p.x * 0.01, y: me.y + p.y * 0.001 + r.y * 0.0001, z: me.z + p.z * 0.01 };
    }
}
)JS";

const char* kPlain = R"({"id":"player","components":{"Transform":{},"XROrigin":{}},
    "children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}}]},
    {"id":"walker","components":{"Transform":{},"Script":{"path":"walker.js"}}})";

struct XrGame {
    stdfs::path dir = fs::make_temp_dir("fa_xr_origin_test").value();
    std::string entities;

    explicit XrGame(const std::string& sceneEntities = kPlain, const std::string& project = "")
        : entities(sceneEntities) {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Origin","id":"com.example.origin",
              "mainScene":"main.scene.json","display":{"width":64,"height":64},"physics":{"fixedHz":60})" +
                                 (project.empty() ? std::string() : "," + project) + "}");
        put("main.scene.json", R"({"format":"factoria.scene/1","entities":[)" + entities + "]}");
        put("walker.js", kWalker);
    }
    ~XrGame() {
        xr::set_default_runtime_manifest({});
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config(bool headsetAtStart = false) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.memoryStorage = true;
        c.xrWithoutWindow = headsetAtStart;
        return c;
    }
};

#define XR_INIT(engine, game, ...)                                                                                     \
    Engine engine;                                                                                                     \
    do {                                                                                                               \
        std::string err;                                                                                               \
        REQUIRE_MESSAGE(engine.init(game.config(__VA_ARGS__), nullptr, &err), err);                                    \
    } while (false)

Json call(Engine& e, const char* command, const Json& args = Json::object()) {
    auto r = e.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

std::string refused(Engine& e, const char* command, const Json& args) {
    auto r = e.commands().call(command, args);
    CHECK_FALSE(r.ok);
    return r.error.dump();
}

void frames(Engine& e, int count) {
    for (int i = 0; i < count; ++i) e.frame(kDt);
}

Entity find(Engine& e, const char* id) {
    const Entity found = e.world().find(id);
    REQUIRE(found != kNullEntity);
    return found;
}

Transform local(Engine& e, const char* id) { return *std::as_const(e.world()).get<Transform>(find(e, id)); }

Vec3 where(Engine& e, const char* id) { return e.world().world_position(find(e, id)); }

#define CHECK_VEC(value, X, Y, Z)                                                                                      \
    do {                                                                                                               \
        const Vec3 v_ = (value);                                                                                       \
        CHECK(v_.x == doctest::Approx(X).epsilon(0.001));                                                              \
        CHECK(v_.y == doctest::Approx(Y).epsilon(0.001));                                                              \
        CHECK(v_.z == doctest::Approx(Z).epsilon(0.001));                                                              \
    } while (false)

// What the walker has summed: it grows with every step the game's time moves.
float walked(Engine& e) { return local(e, "walker").position.y; }

std::string heard(Engine& e) {
    const auto r = e.scripts().eval("globalThis.heard.splice(0).join(' ')");
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return r.value().get<std::string>();
}

}  // namespace

TEST_CASE("xr origin: the head camera takes the headset's pose under a moved, turned and scaled origin") {
    XrGame game(R"({"id":"player","components":{"Transform":{"position":[10,0,5],"rotation":[0,90,0],"scale":[2,2,2]},
        "XROrigin":{}},"children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}}]},
        {"id":"walker","components":{"Transform":{},"Script":{"path":"walker.js"}}})");
    XR_INIT(e, game);
    frames(e, 2);
    CHECK_VEC(local(e, "head").position, 0.0, 0.0, 0.0);  // no headset: the scene's own Transform
    const Json r = call(e, "xr.simulate", {{"position", Json::array({1, 1.7, 0})}});
    CHECK(r.value("simulated", false));
    CHECK(r.value("origin", "") == "player");
    CHECK(r.value("camera", "") == "head");
    frames(e, 1);
    CHECK_VEC(local(e, "head").position, 1.0, 1.7, 0.0);  // the pose is local to the origin
    CHECK_VEC(where(e, "head"), 10.0, 3.4, 3.0);          // a player twice as big, turned a quarter to the left
    CHECK_VEC(local(e, "player").position, 10.0, 0.0, 5.0);
    CHECK(call(e, "xr.info").value("state", "") == "focused");
}

TEST_CASE("xr origin: entities between the origin and the camera keep their places") {
    XrGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
        {"id":"rig","components":{"Transform":{"position":[0,0,-1],"rotation":[0,90,0]}},"children":[
        {"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}}]}]},
        {"id":"walker","components":{"Transform":{},"Script":{"path":"walker.js"}}})");
    XR_INIT(e, game);
    call(e, "xr.simulate", {{"position", Json::array({1, 1.7, 0})}});
    frames(e, 1);
    CHECK_VEC(where(e, "head"), 1.0, 1.7, 0.0);
    CHECK_VEC(local(e, "rig").position, 0.0, 0.0, -1.0);
    CHECK(local(e, "head").rotation.y == doctest::Approx(-90.0).epsilon(0.001));
}

TEST_CASE("xr origin: a runtime with no floor adds the height, a seated game adds nothing") {
    XrGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{"heightWithoutFloor":1.25}},
        "children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}}]},
        {"id":"walker","components":{"Transform":{},"Script":{"path":"walker.js"}}})");
    XR_INIT(e, game);
    call(e, "xr.simulate", {{"floor", false}, {"position", Json::array({0, 0.5, 0})}});
    frames(e, 1);
    CHECK_VEC(local(e, "head").position, 0.0, 1.75, 0.0);
    e.world().get<XROrigin>(find(e, "player"))->space = XrSpace::Local;
    frames(e, 1);
    CHECK_VEC(local(e, "head").position, 0.0, 0.5, 0.0);
}

TEST_CASE("xr simulate: a path walks the head over fixed steps") {
    XrGame game;
    XR_INIT(e, game);
    call(e, "xr.simulate",
         {{"path", Json::array({{{"step", 40}, {"position", Json::array({0, 1.7, -2})}},
                                {{"step", 60}, {"rotation", Json::array({0, 90, 0})}}})}});
    frames(e, 20);
    CHECK_VEC(local(e, "head").position, 0.0, 1.7, -1.0);
    frames(e, 20);
    CHECK_VEC(local(e, "head").position, 0.0, 1.7, -2.0);
    frames(e, 10);
    CHECK(local(e, "head").rotation.y == doctest::Approx(45.0).epsilon(0.01));
    frames(e, 30);
    CHECK(local(e, "head").rotation.y == doctest::Approx(90.0).epsilon(0.001));
    CHECK_VEC(local(e, "head").position, 0.0, 1.7, -2.0);
}

TEST_CASE("xr simulate: the keys walk inside the room and the right button looks, only while it is focused") {
    XrGame game;
    XR_INIT(e, game);
    call(e, "xr.simulate", {{"room", {{"width", 2.0}, {"depth", 2.0}}}});
    e.input().on_key(Key::W, true);
    frames(e, 30);
    CHECK_VEC(local(e, "head").position, 0.0, 1.7, -0.75);
    frames(e, 60);
    CHECK_VEC(local(e, "head").position, 0.0, 1.7, -1.0);  // the edge of the room
    call(e, "xr.simulate", {{"state", "visible"}});
    e.input().on_key(Key::W, false);
    e.input().on_key(Key::S, true);
    frames(e, 30);
    CHECK_VEC(local(e, "head").position, 0.0, 1.7, -1.0);
    call(e, "xr.simulate", {{"state", "focused"}});
    e.input().on_key(Key::S, false);
    e.input().on_mouse_button(MouseButton::Right, true);
    e.input().on_mouse_delta({100, 0});
    frames(e, 1);
    CHECK(local(e, "head").rotation.y == doctest::Approx(-20.0).epsilon(0.001));
}

TEST_CASE("xr state: the game hears it, waits while it is not focused and ends the session") {
    XrGame game;
    XR_INIT(e, game);
    frames(e, 2);
    CHECK(heard(e) == "");
    call(e, "xr.simulate");
    frames(e, 2);
    CHECK(heard(e) == "off>focused");
    float sum = walked(e);
    frames(e, 5);
    CHECK(walked(e) > sum);

    call(e, "xr.simulate", {{"state", "visible"}});  // the headset's own menu is over the game
    frames(e, 2);
    CHECK(heard(e) == "focused>visible");
    sum = walked(e);
    frames(e, 5);
    CHECK(walked(e) == sum);
    CHECK(e.scripts().time_scale() == 0.0);
    call(e, "xr.simulate", {{"state", "asleep"}});
    frames(e, 2);
    CHECK(heard(e) == "visible>waiting");
    call(e, "xr.simulate", {{"state", "focused"}});
    frames(e, 3);
    CHECK(heard(e) == "waiting>focused");
    CHECK(walked(e) > sum);

    call(e, "xr.simulate", {{"state", "lost"}});
    frames(e, 3);
    CHECK(heard(e) == "focused>lost lost>off");
    CHECK(e.runtime_impl().xrPlay == nullptr);
    CHECK(e.scripts().time_scale() == 1.0);
    call(e, "xr.simulate");
    frames(e, 2);
    CHECK(heard(e) == "off>focused");

    call(e, "xr.simulate", {{"state", "quit"}});
    frames(e, 3);
    CHECK(heard(e) == "focused>off!");
    CHECK(e.runtime_impl().xrPlay == nullptr);
    sum = walked(e);
    frames(e, 3);
    CHECK(walked(e) > sum);  // the flat game goes on

    call(e, "xr.simulate");
    frames(e, 2);
    CHECK(call(e, "xr.stop").value("stopping", false));
    frames(e, 3);
    CHECK(heard(e) == "off>focused focused>off");
    CHECK_FALSE(call(e, "xr.stop").value("stopping", true));
}

TEST_CASE("xr state: a game that goes on unfocused does not wait") {
    XrGame game(kPlain, R"("xr":{"pauseUnfocused":false})");
    XR_INIT(e, game);
    call(e, "xr.simulate", {{"state", "visible"}});
    frames(e, 2);
    const float sum = walked(e);
    frames(e, 5);
    CHECK(walked(e) > sum);
}

TEST_CASE("xr recenter: where the player stands and looks becomes the centre") {
    XrGame game;
    XR_INIT(e, game);
    CHECK_FALSE(call(e, "xr.recenter").value("recentred", true));
    call(e, "xr.simulate", {{"position", Json::array({1, 1.5, 2})}, {"rotation", Json::array({10, 90, 0})}});
    frames(e, 2);
    heard(e);
    CHECK(call(e, "xr.recenter").value("recentred", false));
    frames(e, 2);
    CHECK_VEC(local(e, "head").position, 0.0, 1.5, 0.0);
    CHECK(local(e, "head").rotation.x == doctest::Approx(10.0).epsilon(0.001));
    CHECK(local(e, "head").rotation.y == doctest::Approx(0.0).epsilon(0.001));
    CHECK(heard(e) == "recentred");
}

TEST_CASE("xr simulate: a game's own script can put the headset on") {
    XrGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},
        "children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}}]},
        {"id":"setup","components":{"Script":{"path":"sim.js"}}})");
    game.put("sim.js", "import { Behaviour, fa } from 'factoria';\n"
                       "export default class Sim extends Behaviour {\n"
                       "  onStart() { fa.call('xr.simulate', { position: [0, 1, -0.5] }); }\n"
                       "}\n");
    XR_INIT(e, game);
    frames(e, 3);
    CHECK_VEC(local(e, "head").position, 0.0, 1.0, -0.5);
}

TEST_CASE("xr editor: a simulated headset moves the camera only in Play, and Stop takes it off") {
    XrGame game(kPlain, R"("xr":{"start":"auto"})");
    EngineConfig c = game.config(true);
    c.editorMode = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    CHECK_FALSE(e.runtime_impl().xrStartPending);  // the editor never starts a headset by itself
    call(e, "xr.simulate", {{"position", Json::array({1, 1.7, 0})}});
    frames(e, 2);
    CHECK_VEC(local(e, "head").position, 0.0, 0.0, 0.0);  // editing: the scene stays as authored
    e.set_play_world(true);
    e.set_paused(false);  // what the editor's Play does: an edited scene is paused
    frames(e, 2);
    CHECK_VEC(local(e, "head").position, 1.0, 1.7, 0.0);
    e.set_play_world(false);
    CHECK(e.runtime_impl().xrPlay == nullptr);
    CHECK(e.input().xr_tracking().state == xr::SessionState::Off);
    CHECK(e.scripts().time_scale() == 1.0);
}

TEST_CASE("xr off: a game that does not ask for a headset has none") {
    XrGame game;
#if defined(FA_XR_FAKE_MANIFEST)
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    runtime.reset();
    xr::set_default_runtime_manifest(fa_xr_fake::manifest());
#endif
    XR_INIT(e, game, true);
    frames(e, 10);
    CHECK(e.runtime_impl().xrPlay == nullptr);
    CHECK_FALSE(e.runtime_impl().xrStartPending);
    CHECK(e.input().xr_tracking().state == xr::SessionState::Off);
    CHECK_FALSE(e.input().snapshot().contains("xr"));
    CHECK_VEC(local(e, "head").position, 0.0, 0.0, 0.0);
#if defined(FA_XR_FAKE_MANIFEST)
    CHECK(runtime.calls("xrCreateInstance") == 0);
    CHECK(runtime.calls("xrNegotiateLoaderRuntimeInterface") == 0);
#endif
}

TEST_CASE("xr refusals: xr.simulate and the project setting say what is wrong and change nothing") {
    XrGame game;
    XR_INIT(e, game);
    CHECK(refused(e, "xr.simulate", {{"postion", Json::array({0, 1, 0})}}).find("position") != std::string::npos);
    CHECK(e.runtime_impl().xrPlay == nullptr);
    call(e, "xr.simulate", {{"position", Json::array({0, 1, 0})}});
    frames(e, 1);
    const Json bad[] = {
        {{"position", Json::array({0, 1e30, 0})}},
        {{"position", Json::array({0, 1})}},
        {{"position", "here"}},
        {{"rotation", Json::array({0, 0, 0})}, {"lookAt", Json::array({0, 0, -1})}},
        {{"lookAt", Json::array({0, 1, 0})}},
        {{"state", "sleeping"}},
        {{"size", Json::array({1.0e30, 64})}},
        {{"fov", {{"left", 90}}}},
        {{"room", {{"width", -1}}}},
        {{"path", Json::array()}},
        {{"path", Json::array({{{"step", -1}}})}},
        {{"path", Json::array({{{"step", 5}}, {{"step", 5}}})}},
        {{"path", Json::array({{{"step", 1.0e300}}})}},
        {{"position", Json::array({5, 5, 5})}, {"controls", 1}},
    };
    for (const Json& args : bad) {
        CAPTURE(args.dump());
        CHECK(refused(e, "xr.simulate", args).find("invalid_argument") != std::string::npos);
    }
    CHECK(refused(e, "xr.stop", {{"now", true}}).find("now") != std::string::npos);
    frames(e, 1);
    CHECK_VEC(local(e, "head").position, 0.0, 1.0, 0.0);

    XrGame wrong(kPlain, R"("xr":{"start":"always"})");
    Engine other;
    std::string err;
    const bool started = other.init(wrong.config(), nullptr, &err);
    CHECK_FALSE(started);
    CHECK(err.find("/xr/start") != std::string::npos);
}

TEST_CASE("xr origin: what cannot work is said when the scene loads") {
    XrGame game(R"({"id":"a","components":{"Transform":{"scale":[1,2,1]},"XROrigin":{}},
        "children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"orthographic"},"FollowCamera":{}}}]},
        {"id":"b","components":{"Transform":{},"XROrigin":{}}},
        {"id":"lost","components":{"Transform":{},"XRHand":{}}},
        {"id":"walker","components":{"Transform":{},"Script":{"path":"walker.js"}}})");
    XR_INIT(e, game);
    std::string all;
    for (const std::string& issue : e.runtime_impl().sceneIssues) all += issue + "\n";
    CAPTURE(all);
    CHECK(all.find("unevenly") != std::string::npos);
    CHECK(all.find("orthographic") != std::string::npos);
    CHECK(all.find("FollowCamera") != std::string::npos);
    CHECK(all.find("a second XROrigin") != std::string::npos);
    CHECK(all.find("no Camera below it") != std::string::npos);
    CHECK(all.find("'lost': XRHand is not below an XROrigin") != std::string::npos);
    CHECK(xr_origin_problems(e.world()).size() == 6);
}

TEST_CASE("xr replay: 300 steps of a walking headset play the same with no headset at all") {
    XrGame game;
    EngineConfig c = game.config();
    Json played;
    int count = 0;
    {
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        const std::uint64_t first = e.frame_index();
        e.start_input_recording();
        call(e, "xr.simulate",
             {{"path", Json::array({{{"step", 100}, {"position", Json::array({1, 1.6, -1})}},
                                    {{"step", 250}, {"rotation", Json::array({5, 120, 0})}}})}});
        const double dts[] = {0.016, 0.05, 0.004, 0.004, 0.033, 0.001, 0.02};
        for (int i = 0; e.fixed_step_index() < 300; ++i) {
            if (i == 40) call(e, "xr.simulate", {{"state", "visible"}});
            if (i == 44) call(e, "xr.simulate", {{"state", "focused"}});
            e.frame(dts[i % static_cast<int>(std::size(dts))]);
            REQUIRE(i < 2000);
        }
        count = static_cast<int>(e.frame_index() - first);
        played = call(e, "game.state_hash", {{"perEntity", true}});
        const Json recorded = e.stop_input_recording();
        e.shutdown();
        game.put("input.json", recorded.dump());
    }
    Json replayed;
    {
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        auto recorded = load_json_file((game.dir / "input.json").generic_string());
        REQUIRE(recorded.ok());
        const Json& entries = recorded.value().at("frames");
        const Json& timing = recorded.value().at("timing");
        std::vector<std::string> problems;
        for (int i = 0; i < count; ++i) {
            const std::string key = std::to_string(i);
            if (entries.contains(key)) e.apply_input_entry(entries.at(key), problems, i);
            const Json& t = timing.at(static_cast<std::size_t>(i));
            e.frame(t.at(0).get<double>());
        }
        CHECK(problems.empty());
        CHECK(e.runtime_impl().xrPlay == nullptr);
        replayed = call(e, "game.state_hash", {{"perEntity", true}});
    }
    CHECK(replayed.at("hash") == played.at("hash"));
    CHECK(replayed.dump() == played.dump());
}

TEST_CASE("xr replay: the xr commands of a script touch no headset, real or simulated") {
#if defined(FA_XR_FAKE_MANIFEST)
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    runtime.reset();
#endif
    // The script writes what xr.start answered into the log; a call that throws is a script error and a failed run.
    XrGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},
        "children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}}]},
        {"id":"setup","components":{"Script":{"path":"start.js"}}})");
    game.put("start.js",
             "import { Behaviour, fa } from 'factoria';\n"
             "export default class Start extends Behaviour {\n"
             "  onStart() {\n"
             "    const r = fa.call('xr.start');\n"
             "    if (!r.replay || !r.headset) throw new Error('not the recording: ' + JSON.stringify(r));\n"
             "    fa.call('xr.simulate', { position: [5, 5, 5] });\n"
             "    fa.call('xr.recenter');\n"
             "    fa.call('xr.stop');\n"
             "    if (fa.call('xr.info').state !== 'waiting') throw new Error('changed');\n"
             "  }\n"
             "}\n");
#if defined(FA_XR_FAKE_MANIFEST)
    xr::set_default_runtime_manifest(fa_xr_fake::manifest());
#endif
    xr::Tracking pose;
    pose.state = xr::SessionState::Focused;
    pose.head.position = {0.25f, 1.5f, 0.0f};
    pose.head.positionValid = pose.head.orientationValid = pose.head.tracked = true;
    game.put("replay.json", Json{{"frames", {{"3", {{"xr", xr_tracking_to_json(pose)}}}}}}.dump());
    HeadlessRunOptions options;
    options.frames = 8;
    options.inputReplayPath = (game.dir / "replay.json").generic_string();
    Json report;
    CHECK_MESSAGE(run_headless(game.config(), options, &report) == 0, report.dump());

    // Recorded without a headset, xr.start fails as it did in the run, whatever this machine has.
    game.put("replay.json", R"({"frames":{"3":{"press":["jump"]}}})");
    CHECK(run_headless(game.config(), options, &report) == 1);
    CHECK(report.at("scriptErrors").dump().find("recorded without a headset") != std::string::npos);
#if defined(FA_XR_FAKE_MANIFEST)
    CHECK(runtime.calls("xrCreateInstance") == 0);
    CHECK(runtime.calls("xrNegotiateLoaderRuntimeInterface") == 0);
#endif
}

TEST_CASE("xr in factoria test: the simulated headset of one test does not reach the next") {
    XrGame game;
    std::filesystem::create_directories(game.dir / "tests");
    game.put("tests/headset.test.js", R"JS(
import { test, expect, game } from "factoria:test";
import { game as running, fa, world } from "factoria";
test("puts the headset on and leaves it with its menu open", () => {
  game.load("main.scene.json");
  fa.call("xr.simulate", { state: "visible" });
  game.step(3);
  const y = world.find("walker").position.y;
  game.step(3);
  expect(world.find("walker").position.y).toBe(y);
});
test("starts with none", () => {
  const heard = [];
  running.on("xrState", (s) => heard.push(s.state));
  const y = world.find("walker").position.y;
  game.step(3);
  expect(heard.length).toBe(0);
  expect(world.find("walker").position.y).toBeGreaterThan(y);
});
)JS");
    XR_INIT(e, game);
    const TestReport rep = e.scripts().run_tests({"tests/headset.test.js"});
    CHECK_MESSAGE(rep.ok(), rep.summary());
    CHECK(e.runtime_impl().xrPlay == nullptr);
    CHECK(e.input().xr_tracking().state == xr::SessionState::Off);
}

TEST_CASE("xr replay: a wrong entry is a problem, not a pose") {
    XrGame game;
    XR_INIT(e, game);
    std::vector<std::string> problems;
    e.apply_input_entry({{"xr", {{"state", "floating"}}}}, problems, 3);
    e.apply_input_entry({{"xr", {{"state", "focused"}, {"head", {{"position", "up"}}}}}}, problems, 4);
    CHECK(problems.size() == 2);
    CHECK(e.input().xr_tracking().state == xr::SessionState::Off);
}

TEST_CASE("xr rewind: going back plays the recorded head poses again") {
    XrGame game(kPlain, R"("runtime":{"rewind":{"seconds":30,"every":20}})");
    XR_INIT(e, game);
    call(e, "xr.simulate", {{"path", Json::array({{{"step", 120}, {"position", Json::array({3, 1.2, -4})}}})}});
    std::string at90;
    for (int i = 0; i < 130; ++i) {
        e.step(1);
        if (e.fixed_step_index() == 90) at90 = call(e, "game.state_hash").at("hash").get<std::string>();
    }
    const Vec3 head = local(e, "head").position;
    call(e, "play.restore", {{"step", 90}});
    CHECK(call(e, "game.state_hash").at("hash").get<std::string>() == at90);
    CHECK(local(e, "head").position.x != head.x);
}

#if defined(FA_XR_FAKE_MANIFEST)

TEST_CASE("xr session: a game that starts with a headset follows it until the player quits") {
    XrGame game(kPlain, R"("xr":{"start":"auto"})");
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    runtime.reset();
    const float position[3] = {0.5f, 1.6f, 0};
    const float perFrame[3] = {0, 0, -0.01f};
    runtime.head(position, 90, perFrame, 0);
    xr::set_default_runtime_manifest(fa_xr_fake::manifest());
    {
        XR_INIT(e, game, true);
        frames(e, 30);
        CHECK(call(e, "xr.info").value("state", "") == "focused");
        CHECK_FALSE(call(e, "xr.info").value("simulated", true));
        CHECK(local(e, "head").position.x == doctest::Approx(0.5).epsilon(0.001));
        CHECK(local(e, "head").position.z < -0.1f);
        CHECK(local(e, "head").rotation.y == doctest::Approx(90.0).epsilon(0.001));
        CHECK(heard(e).find(">focused") != std::string::npos);
        CHECK(refused(e, "xr.simulate", Json::object()).find("invalid_state") != std::string::npos);

        runtime.act("quit", 0);
        frames(e, 10);
        CHECK(heard(e).find(">off!") != std::string::npos);
        CHECK(e.runtime_impl().xrPlay == nullptr);
        CHECK_FALSE(e.quit_requested());
    }
    CHECK(std::string(runtime.violations()) == "");
    CHECK(runtime.liveHandles() == 0);
}

TEST_CASE("xr session: xr.start and xr.stop, and a session that is lost") {
    XrGame game;
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    runtime.reset();
    xr::set_default_runtime_manifest(fa_xr_fake::manifest());
    {
        XR_INIT(e, game);
        CHECK(runtime.calls("xrCreateInstance") == 0);
        call(e, "xr.start");
        frames(e, 10);
        CHECK(e.input().xr_tracking().state == xr::SessionState::Focused);
        CHECK(local(e, "head").position.y == doctest::Approx(1.6).epsilon(0.001));
        CHECK(call(e, "xr.stop").value("stopping", false));
        frames(e, 10);
        CHECK(e.runtime_impl().xrPlay == nullptr);
        CHECK(e.input().xr_tracking().state == xr::SessionState::Off);

        call(e, "xr.start");
        frames(e, 10);
        // Paused: the session is still polled and xr.info follows it; the game hears of it when it runs again.
        e.set_paused(true);
        runtime.act("sleep", 0);
        frames(e, 10);
        CHECK(call(e, "xr.info").value("state", "") == "waiting");
        runtime.act("wake", 0);
        frames(e, 10);
        CHECK(call(e, "xr.info").value("state", "") == "focused");
        e.set_paused(false);
        frames(e, 3);

        // xr.stop and xr.start at once: a new session, not the one that is ending.
        CHECK(call(e, "xr.stop").value("stopping", false));
        call(e, "xr.start");
        frames(e, 10);
        CHECK(e.runtime_impl().xrPlay != nullptr);
        CHECK(e.input().xr_tracking().state == xr::SessionState::Focused);

        // A lost session ends once the game has heard of it: the flat game goes on.
        (void)heard(e);
        float sum = walked(e);
        runtime.act("instanceLoss", 0);
        frames(e, 10);
        CHECK(heard(e) == "focused>lost lost>off");
        CHECK(e.runtime_impl().xrPlay == nullptr);
        CHECK(e.input().xr_tracking().state == xr::SessionState::Off);
        CHECK(e.scripts().time_scale() == 1.0);
        CHECK(walked(e) > sum);
        runtime.reset();
        call(e, "xr.start");
        frames(e, 10);
        CHECK(e.input().xr_tracking().state == xr::SessionState::Focused);

        // Stopped and started again with no headset left: the game still hears that the old session ended.
        runtime.set("headset", 0);
        call(e, "xr.stop");
        CHECK(refused(e, "xr.start", Json::object()).find("unavailable") != std::string::npos);
        frames(e, 3);
        CHECK(e.runtime_impl().xrPlay == nullptr);
        CHECK(e.input().xr_tracking().state == xr::SessionState::Off);
        CHECK(e.scripts().time_scale() == 1.0);
    }
    CHECK(runtime.liveHandles() == 0);
}

TEST_CASE("xr session: without a headset an auto game is the flat game and a required one says why it ends") {
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    runtime.reset();
    runtime.set("headset", 0);
    xr::set_default_runtime_manifest(fa_xr_fake::manifest());
    {
        XrGame game(kPlain, R"("xr":{"start":"auto"})");
        xr::set_default_runtime_manifest(fa_xr_fake::manifest());
        XR_INIT(e, game, true);
        frames(e, 5);
        CHECK(e.runtime_impl().xrPlay == nullptr);
        CHECK_FALSE(e.quit_requested());
        CHECK(e.fixed_step_index() >= 4);
        CHECK(refused(e, "xr.start", Json::object()).find("unavailable") != std::string::npos);
    }
    {
        XrGame game(kPlain, R"("xr":{"start":"required"})");
        xr::set_default_runtime_manifest(fa_xr_fake::manifest());
        XR_INIT(e, game, true);
        frames(e, 1);
        CHECK(e.quit_requested());
        std::string problems;
        for (const std::string& p : e.runtime_impl().startupProblems) problems += p;
        CHECK(problems.find("xr: ") != std::string::npos);
        CHECK(e.runtime_impl().xrRequiredFailure.find("needs a headset") != std::string::npos);
    }
    {
        XrGame game(kPlain, R"("xr":{"start":"required"})");
        xr::set_default_runtime_manifest(fa_xr_fake::manifest());
        HeadlessRunOptions options;
        options.frames = 10;
        Json report;
        CHECK(run_headless(game.config(true), options, &report) == 1);
        CHECK(report.value("error", "").find("needs a headset") != std::string::npos);
    }
    CHECK(runtime.liveHandles() == 0);
}

#endif

namespace {

// A player whose hands and eyes are followed by entities below the origin, which stands ten metres to the side.
const char* kHanded = R"({"id":"player","components":{"Transform":{"position":[10,0,0]},"XROrigin":{}},
    "children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
        {"id":"right","components":{"Transform":{},"XRTracked":{}}},
        {"id":"leftAim","components":{"Transform":{},"XRTracked":{"track":"leftHand","pose":"aim","whenLost":"hide"}}},
        {"id":"look","components":{"Transform":{},"XRTracked":{"track":"gaze"}}}]},
    {"id":"walker","components":{"Transform":{},"Script":{"path":"walker.js"}}})";
const char* kHandedProject =
    R"("xr":{"eyeGaze":true},"input":{"actions":{"fire":["XRRightTrigger"],"hold":["XRRightGrip"]}})";

Json hands(const Json& both) { return Json::object({{"hands", both}}); }

bool shown(Engine& e, const char* id) { return std::as_const(e.world()).info(find(e, id)).active; }

const xr::HandState& hand_of(Engine& e, xr::Hand hand) {
    return e.input().xr_tracking().hands[static_cast<std::size_t>(hand)];
}

}  // namespace

TEST_CASE("xr hands: XRTracked entities follow a grip, an aim and the gaze below the origin, and hide when lost") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    call(e, "xr.simulate",
         {{"hands",
           {{"right", {{"position", {0.2, 1.3, -0.4}}}},
            {"left", {{"position", {-0.2, 1.2, -0.3}}, {"aim", {{"position", {-0.2, 1.25, -0.35}}}}}}}},
          {"gaze", {{"rotation", {-10, 30, 0}}}}});
    frames(e, 2);
    CHECK_VEC(where(e, "right"), 10.2, 1.3, -0.4);
    CHECK_VEC(where(e, "leftAim"), 9.8, 1.25, -0.35);
    CHECK_VEC(local(e, "look").rotation, -10.0, 30.0, 0.0);
    CHECK(shown(e, "leftAim"));
    call(e, "xr.simulate", hands({{"left", false}}));
    frames(e, 2);
    CHECK_FALSE(shown(e, "leftAim"));
    CHECK(shown(e, "right"));
    CHECK_VEC(where(e, "right"), 10.2, 1.3, -0.4);
    call(e, "xr.simulate", hands({{"left", Json::object()}}));
    frames(e, 2);
    CHECK(shown(e, "leftAim"));
    // Without the focus a runtime gives no controller: the right one holds where it was.
    call(e, "xr.simulate", {{"state", "visible"}});
    frames(e, 2);
    CHECK_FALSE(shown(e, "leftAim"));
    CHECK_VEC(where(e, "right"), 10.2, 1.3, -0.4);
}

TEST_CASE("xr hands: a bare hand's grip is turned as a controller's is, so what is held there lies the same") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    const Json place = {{"position", {0.2, 1.3, -0.4}}, {"rotation", {25, -40, 70}}};
    for (const char* side : {"left", "right"}) {
        const xr::Hand hand = side[0] == 'l' ? xr::Hand::Left : xr::Hand::Right;
        CAPTURE(side);
        xr::Pose held;
        for (const char* source : {"controller", "hand"}) {
            CAPTURE(source);
            Json one = place;
            one["source"] = source;
            call(e, "xr.simulate", hands({{side, one}}));
            frames(e, 2);
            const xr::Pose grip = hand_of(e, hand).grip.pose;
            const Quat wanted = Quat::from_euler_deg({25, -40, 70});
            const float same = std::fabs(grip.orientation.x * wanted.x + grip.orientation.y * wanted.y +
                                         grip.orientation.z * wanted.z + grip.orientation.w * wanted.w);
            CHECK(same == doctest::Approx(1.0f).epsilon(2e-4));
            CHECK_VEC(grip.position, 0.2, 1.3, -0.4);
            if (held.positionValid) {
                CHECK_VEC(grip.position, held.position.x, held.position.y, held.position.z);
                CHECK_VEC(grip.orientation.to_euler_deg(), held.orientation.to_euler_deg().x,
                          held.orientation.to_euler_deg().y, held.orientation.to_euler_deg().z);
            }
            held = grip;
        }
    }
}

TEST_CASE("xr hands: a path moves them, and the poses say how fast") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    call(e, "xr.simulate", hands({{"right", {{"position", {0, 1, 0}}}}}));
    call(e, "xr.simulate",
         {{"path", {{{"step", 60}, {"hands", {{"right", {{"position", {1, 1, 0}}, {"rotation", {0, 90, 0}}}}}}}}}});
    frames(e, 30);
    const xr::HandState& right = hand_of(e, xr::Hand::Right);
    REQUIRE(right.grip.velocityValid);
    CHECK(right.grip.velocity.x == doctest::Approx(1.0).epsilon(0.02));
    REQUIRE(right.grip.angularValid);
    CHECK(right.grip.angularVelocity.y == doctest::Approx(1.5708).epsilon(0.02));
    frames(e, 60);
    CHECK_VEC(where(e, "right"), 11.0, 1.0, 0.0);
    CHECK(hand_of(e, xr::Hand::Right).grip.velocity.x == doctest::Approx(0.0));
}

TEST_CASE("xr hands: a controller's trigger and a bare hand's pinch reach the actions, and letting go releases") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    call(e, "xr.simulate", hands({{"right", {{"trigger", 1}}}}));
    frames(e, 1);
    CHECK(e.input().action_down("fire"));
    CHECK_FALSE(e.input().action_down("hold"));
    call(e, "xr.simulate", {{"state", "visible"}});
    frames(e, 1);
    CHECK_FALSE(e.input().action_down("fire"));
    call(e, "xr.simulate", {{"state", "focused"}});
    call(e, "xr.simulate", hands({{"right", {{"gesture", "pinch"}}}}));
    frames(e, 1);
    CHECK(hand_of(e, xr::Hand::Right).source == xr::HandSource::Hand);
    CHECK(e.input().action_down("fire"));
    call(e, "xr.simulate", hands({{"right", {{"gesture", "fist"}}}}));
    frames(e, 1);
    CHECK(e.input().action_down("hold"));
    call(e, "xr.simulate", hands({{"right", {{"gesture", "open"}}}}));
    frames(e, 1);
    CHECK_FALSE(e.input().action_down("fire"));
    CHECK_FALSE(e.input().action_down("hold"));
}

TEST_CASE("xr hands: a game can keep bare hands out of the controls") {
    XrGame game(kHanded, R"("xr":{"handsAsControllers":false},"input":{"actions":{"fire":["XRRightTrigger"]}})");
    XR_INIT(e, game);
    call(e, "xr.simulate", hands({{"right", {{"gesture", "pinch"}}}}));
    frames(e, 2);
    CHECK_FALSE(e.input().action_down("fire"));
}

TEST_CASE("xr hands: what is drawn follows this frame's pose, the World the pose of the last step") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    call(e, "xr.simulate", hands({{"right", {{"position", {0, 1, 0}}}}}));
    frames(e, 2);
    call(e, "xr.simulate", hands({{"right", {{"position", {0.5, 1, 0}}}}}));
    e.frame(0.0001);  // samples the headset; no step runs
    auto& play = e.runtime_impl().xrPlay;
    REQUIRE(play != nullptr);
    xr_draw_late(e.world(), play->tracking(), &play->frame());
    const Mat4 drawn = e.world().drawn_matrix(find(e, "right"), 1.0f);
    CHECK_VEC((Vec3{drawn.m[12], drawn.m[13], drawn.m[14]}), 10.5, 1.0, 0.0);
    CHECK_VEC(where(e, "right"), 10.0, 1.0, 0.0);
    xr_draw_late(e.world(), {}, nullptr);
    const Mat4 back = e.world().drawn_matrix(find(e, "right"), 1.0f);
    CHECK_VEC((Vec3{back.m[12], back.m[13], back.m[14]}), 10.0, 1.0, 0.0);
}

TEST_CASE("xr hands: holding Z or C moves a simulated hand with the mouse and presses with its buttons") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    call(e, "xr.simulate");
    frames(e, 1);
    e.input().on_key(Key::C, true);
    frames(e, 1);
    const Vec3 start = where(e, "right");
    CHECK_VEC(start, 10.2, 1.35, -0.35);
    e.input().on_mouse_delta({100, 0});
    e.input().on_mouse_button(MouseButton::Left, true);
    e.input().on_mouse_button(MouseButton::Right, true);
    frames(e, 2);
    CHECK_VEC(where(e, "right"), 10.4, 1.35, -0.35);
    CHECK_VEC(local(e, "head").rotation, 0.0, 0.0, 0.0);  // the right button grips, it does not look
    CHECK(e.input().action_down("fire"));
    CHECK(e.input().action_down("hold"));
    e.input().on_key(Key::C, false);
    frames(e, 2);
    CHECK_FALSE(e.input().action_down("fire"));
}

TEST_CASE("xr hands: haptics are asked for by hand, and a stop or a bad request says so") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    REQUIRE(e.scripts().eval(R"(import("factoria").then(({ input }) => { globalThis.input = input; }))").ok());
    frames(e, 1);
    const auto asked = e.scripts().eval("input.rumble('right', 3, 0.1, 160); input.stopRumble('left'); 1");
    REQUIRE_MESSAGE(asked.ok(), (asked.ok() ? std::string() : asked.error().to_string()));
    const std::vector<HapticRequest>& log = e.input().haptic_requests();
    REQUIRE(log.size() == 2);
    CHECK(log[0] == HapticRequest{1, 1.0f, 0.1f, 160.0f});
    CHECK(log[1] == HapticRequest{0, 0.0f, 0.0f, 0.0f});
    const auto bad = e.scripts().eval("input.rumble('middle', 1, 0.1)");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("\"left\" or \"right\"") != std::string::npos);
    CHECK_FALSE(e.scripts().eval("input.rumble('left', 1, 11)").ok());
}

TEST_CASE("xr hands: xr.simulate says what a hand cannot be, and changes nothing") {
    XrGame game(kHanded);
    XR_INIT(e, game);
    CHECK(refused(e, "xr.simulate", {{"gaze", {{"rotation", {0, 0, 0}}}}}).find("eyeGaze") != std::string::npos);
    CHECK(refused(e, "xr.simulate", hands({{"middle", Json::object()}})).find("left") != std::string::npos);
    CHECK(refused(e, "xr.simulate", hands({{"right", {{"buttons", {"primry"}}}}})).find("primary") !=
          std::string::npos);
    CHECK(refused(e, "xr.simulate", hands({{"right", {{"gesture", "pinsh"}}}})).find("pinch") != std::string::npos);
    CHECK(refused(e, "xr.simulate", hands({{"right", {{"source", "controller"}, {"gesture", "fist"}}}}))
              .find("gesture") != std::string::npos);
    CHECK(refused(e, "xr.simulate", hands({{"right", {{"gesture", "fist"}, {"trigger", 1}}}})).find("fist") !=
          std::string::npos);
    CHECK(refused(e, "xr.simulate", hands({{"right", {{"trigger", 2}}}})).find("trigger") != std::string::npos);
    CHECK(e.runtime_impl().xrPlay == nullptr);
    CHECK_FALSE(call(e, "xr.simulate").at("eyeGaze").get<bool>());  // the game does not ask for the eyes
}

TEST_CASE("xr replay: hands, gestures and buttons play the same for 300 steps, and the gaze is not in the file") {
    XrGame game(kHanded, kHandedProject);
    EngineConfig c = game.config();
    Json played;
    int count = 0;
    {
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        const std::uint64_t first = e.frame_index();
        e.start_input_recording();
        call(e, "xr.simulate",
             hands({{"right", {{"trigger", 1}, {"buttons", {"primary"}}}}, {"left", {{"gesture", "open"}}}}));
        call(e, "xr.simulate", Json::parse(R"({"path": [
            {"step": 80, "hands": {"right": {"position": [1, 1, 0], "trigger": 0.25}}},
            {"step": 150, "hands": {"left": {"gesture": "pinch"}, "right": false}},
            {"step": 250, "hands": {"left": {"gesture": "fist", "position": [-1, 1.4, -0.5]}}}]})"));
        for (int i = 0; e.fixed_step_index() < 300; ++i) {
            e.frame(i % 3 == 0 ? 0.004 : 0.02);
            REQUIRE(i < 2000);
        }
        count = static_cast<int>(e.frame_index() - first);
        played = call(e, "game.state_hash", {{"perEntity", true}});
        const Json recorded = e.stop_input_recording();
        e.shutdown();
        game.put("input.json", recorded.dump());
        MESSAGE("a recording of two hands: " << recorded.dump().size() / static_cast<std::size_t>(count)
                                             << " bytes a frame over " << count << " frames");
        CHECK(recorded.dump().find("gaze") == std::string::npos);
    }
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    auto recorded = load_json_file((game.dir / "input.json").generic_string());
    REQUIRE(recorded.ok());
    const Json& entries = recorded.value().at("frames");
    std::vector<std::string> problems;
    for (int i = 0; i < count; ++i) {
        const std::string key = std::to_string(i);
        if (entries.contains(key)) e.apply_input_entry(entries.at(key), problems, i);
        e.frame(recorded.value().at("timing").at(static_cast<std::size_t>(i)).at(0).get<double>());
    }
    CHECK(problems.empty());
    CHECK(call(e, "game.state_hash", {{"perEntity", true}}).dump() == played.dump());
}

TEST_CASE("xr replay: a gaze the run had is not in the file, and the replay reads it as unknown") {
    XrGame game(kHanded, kHandedProject);
    const EngineConfig c = game.config();
    int count = 0;
    {
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        const std::uint64_t first = e.frame_index();
        e.start_input_recording();
        call(e, "xr.simulate", {{"gaze", {{"rotation", {10, 30, 0}}}}});
        for (int i = 0; i < 20; ++i) e.frame(0.02);
        CHECK(e.input().xr_tracking().gaze.orientationValid);
        count = static_cast<int>(e.frame_index() - first);
        const Json recorded = e.stop_input_recording();
        e.shutdown();
        game.put("input.json", recorded.dump());
        CHECK(recorded.dump().find("gaze") == std::string::npos);
    }
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    auto recorded = load_json_file((game.dir / "input.json").generic_string());
    REQUIRE(recorded.ok());
    const Json& entries = recorded.value().at("frames");
    std::vector<std::string> problems;
    for (int i = 0; i < count; ++i) {
        const std::string key = std::to_string(i);
        if (entries.contains(key)) e.apply_input_entry(entries.at(key), problems, i);
        e.frame(recorded.value().at("timing").at(static_cast<std::size_t>(i)).at(0).get<double>());
    }
    CHECK(problems.empty());
    CHECK(e.input().xr_tracking().state == xr::SessionState::Focused);  // the headset is there, only the eyes are not
    CHECK_FALSE(e.input().xr_tracking().gaze.orientationValid);
}

TEST_CASE("xr replay: the hands of a recorded frame read back as they were") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    call(e, "xr.simulate",
         hands({{"right", {{"trigger", 0.5}, {"stick", {0.25, -1}}}}, {"left", {{"gesture", "point"}}}}));
    frames(e, 2);
    const xr::Tracking live = e.input().xr_tracking();
    const Json first = xr_tracking_to_json(live);
    xr::Tracking read;
    std::string why;
    REQUIRE_MESSAGE(xr_tracking_from_json(first, read, why), why);
    CHECK(read.hands[0] == live.hands[0]);
    CHECK(read.hands[1] == live.hands[1]);
    // Nothing moved: the next entry names no hand, and reading it keeps them.
    CHECK_FALSE(xr_tracking_to_json(live, live).contains("hands"));
    xr::Tracking again = read;
    REQUIRE(xr_tracking_from_json(xr_tracking_to_json(live, live), again, why));
    CHECK(again.hands[0] == live.hands[0]);
    for (const char* wrong : {R"({"state":"focused","hands":{"left":{"source":"paw"}}})",
                              R"({"state":"focused","hands":{"left":{"source":"controller","trigger":2}}})",
                              R"({"state":"focused","hands":{"left":{"source":"hand","joints":"AAAA"}}})",
                              R"({"state":"focused","hands":{"left":{"source":"controller","buttons":[7]}}})",
                              R"({"state":"focused","hands":[]})"}) {
        CAPTURE(wrong);
        CHECK_FALSE(xr_tracking_from_json(Json::parse(wrong), read, why));
        CHECK(why.find("xr.hands") != std::string::npos);
    }
}

TEST_CASE("xr script: game.xr says where the head and the hands are in the world, and how fast") {
    XrGame game(kHanded, kHandedProject);
    XR_INIT(e, game);
    REQUIRE(e.scripts().eval(R"(import("factoria").then(({ game }) => { globalThis.xr = game.xr; }))").ok());
    frames(e, 1);
    const auto read = [&](const char* code) {
        const auto r = e.scripts().eval(code);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        return r.value();
    };
    CHECK(read("[xr.state, xr.head, xr.hand('left').source]").dump() == R"(["off",null,"none"])");
    call(e, "xr.simulate",
         {{"hands",
           {{"right", {{"position", {0.2, 1.3, -0.4}}, {"trigger", 0.5}, {"buttons", {"primary"}}}},
            {"left", {{"gesture", "pinch"}, {"position", {-0.2, 1.2, -0.3}}}}}},
          {"gaze", {{"rotation", {0, 0, 0}}}}});
    frames(e, 2);
    CHECK(read("xr.state").get<std::string>() == "focused");
    CHECK(read("Math.round(xr.head.position.x * 100) / 100").get<double>() == doctest::Approx(10.0));
    CHECK(read("Math.round(xr.hand('right').grip.position.x * 100) / 100").get<double>() == doctest::Approx(10.2));
    CHECK(read("[xr.hand('right').trigger, xr.hand('right').buttons, xr.hand('right').palm.tracked]").dump() ==
          R"([0.5,["primary"],true])");
    CHECK(read("xr.gaze.forward.z").get<double>() == doctest::Approx(-1.0));
    CHECK(read("xr.hand('left').pinch.index").get<double>() == doctest::Approx(1.0));
    CHECK(read("xr.joint('left', 'indexTip').radius > 0").get<bool>());
    CHECK(read("xr.joint('right', 'indexTip')").is_null());
    CHECK(read("xr.jointNames.length").get<int>() == 26);
    call(e, "xr.simulate",
         {{"path", Json::parse(R"([{"step": 60, "hands": {"right": {"position": [1.2, 1.3, -0.4]}}}])")}});
    frames(e, 10);
    CHECK(read("xr.hand('right').grip.velocity.x").get<double>() == doctest::Approx(1.0).epsilon(0.02));
    read("xr.haptic('left', 0.5, 0.1); 1");
    CHECK(e.input().haptic_requests().back().hand == 0);
    const auto bad = e.scripts().eval("xr.joint('left', 'indexTp')");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("indexTip") != std::string::npos);
    CHECK_FALSE(e.scripts().eval("xr.hand('middle')").ok());
}

namespace {

const char* kShownHands = R"({"id":"player","components":{"Transform":{"position":[10,0,0]},"XROrigin":{}},
    "children":[{"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
        {"id":"mine","components":{"Transform":{},"XRHand":{}}},
        {"id":"other","components":{"Transform":{},"XRHand":{"hand":"left","controllers":false}}}]})";

// A .glb of a right hand's bones alone, named as many rigs name them, under a turned armature in centimetres. The
// fingers lie along +X with the palm down, which is nothing like the frame the headset's joints are in.
std::string hand_glb() {
    std::string nodes = R"({"name":"Armature","rotation":[0,0.7071068,0,0.7071068],"scale":[0.01,0.01,0.01],)"
                        R"("children":[1]},{"name":"mixamorig:RightHand","translation":[0,100,0],"children":[)"
                        R"(2,6,10,14,18]})";
    const char* fingers[] = {"Thumb", "Index", "Middle", "Ring", "Pinky"};
    int node = 2;
    for (int f = 0; f < 5; ++f) {
        for (int k = 1; k <= 4; ++k, ++node) {
            const std::string at =
                k == 1 ? std::to_string(f == 0 ? 3 : 8) + ",0," + std::to_string(f * 2 - 4) : std::string("3,0,0");
            nodes += std::string(R"(,{"name":"mixamorig:RightHand)") + fingers[f] + std::to_string(k) +
                     R"(","translation":[)" + at + "]" +
                     (k < 4 ? R"(,"children":[)" + std::to_string(node + 1) + "]" : std::string()) + "}";
        }
    }
    std::string chunk = R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[)" + nodes +
                        R"(],"skins":[{"joints":[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21],)"
                        R"("skeleton":0}]})";
    while (chunk.size() % 4 != 0) chunk.push_back(' ');
    const auto u32 = [](std::string& out, std::size_t v) {
        for (int i = 0; i < 4; ++i) out.push_back(static_cast<char>((v >> (8 * i)) & 0xFF));
    };
    std::string glb = "glTF";
    u32(glb, 2);
    u32(glb, 12 + 8 + chunk.size());
    u32(glb, chunk.size());
    glb += "JSON";
    glb += chunk;
    return glb;
}

}  // namespace

TEST_CASE("xr hands: a XRHand with no model is a hand of capsules at the wrist, hidden while the hand is lost") {
    XrGame game(kShownHands);
    XR_INIT(e, game);
    call(e, "xr.simulate",
         hands({{"right", {{"position", {0.2, 1.3, -0.4}}}}, {"left", {{"position", {-0.2, 1.2, -0.3}}}}}));
    frames(e, 2);
    const MeshRenderer* shownMesh = std::as_const(e.world()).get<MeshRenderer>(find(e, "mine"));
    REQUIRE(shownMesh);
    const std::string id = shownMesh->mesh;
    const MeshStore::Entry* mesh = e.world().meshes().find(id);
    REQUIRE(mesh);
    CHECK(mesh->data.vertex_count() == 27 * 26);  // 24 bones and 3 across the knuckles
    CHECK(e.world().meshes().ids().empty());      // the engine's own: not one of the game's meshes
    CHECK(shown(e, "mine"));
    CHECK(length(where(e, "mine") - Vec3{10.2f, 1.3f, -0.4f}) < 0.15f);  // the wrist, a little behind the grip
    // The hand is around the wrist: nothing of it further than a hand is long.
    CHECK(length(mesh->data.bmax - mesh->data.bmin) < 0.4f);
    CHECK(mesh->data.bmin.z < -0.1f);
    // A controller, with `controllers` off: no hand.
    CHECK_FALSE(shown(e, "other"));
    const std::uint64_t version = mesh->version;
    frames(e, 3);
    CHECK(e.world().meshes().find(id)->version == version);  // a still hand is not built again
    call(e, "xr.simulate", hands({{"right", {{"gesture", "fist"}}}, {"left", {{"gesture", "open"}}}}));
    frames(e, 2);
    CHECK(e.world().meshes().find(id)->version > version);
    CHECK(shown(e, "other"));
    CHECK(std::as_const(e.world()).get<MeshRenderer>(find(e, "other"))->mesh != id);
    call(e, "xr.simulate", hands({{"right", false}}));
    frames(e, 2);
    CHECK_FALSE(shown(e, "mine"));
}

TEST_CASE("xr hands: whenLost gives back only what it switched off, across a rewind, and once when a session ends") {
    XrGame game(kShownHands, R"("runtime":{"rewind":{"seconds":30,"every":20}})");
    XR_INIT(e, game);
    const Json there = hands({{"right", {{"position", {0.2, 1.3, -0.4}}}}});
    const Json gone = hands({{"right", false}});
    e.step(2);
    CHECK(shown(e, "mine"));  // never a headset: nothing is lost
    CHECK(shown(e, "other"));
    call(e, "xr.simulate", there);
    e.step(2);
    CHECK(shown(e, "mine"));
    // The game's word wins: what it hid stays hidden, tracked or lost and found.
    e.world().set_active(find(e, "mine"), false);
    e.step(2);
    CHECK_FALSE(shown(e, "mine"));
    call(e, "xr.simulate", gone);
    e.step(2);
    call(e, "xr.simulate", there);
    e.step(2);
    CHECK_FALSE(shown(e, "mine"));
    e.world().set_active(find(e, "mine"), true);
    e.step(2);
    CHECK(shown(e, "mine"));
    // Lost at the step that is restored: hidden there, and back once it is found.
    call(e, "xr.simulate", gone);
    e.step(2);
    CHECK_FALSE(shown(e, "mine"));
    const auto lost = e.fixed_step_index();
    e.step(30);
    call(e, "xr.simulate", there);
    e.step(2);
    CHECK(shown(e, "mine"));
    call(e, "play.restore", {{"step", lost}});
    CHECK_FALSE(shown(e, "mine"));
    call(e, "xr.simulate", there);
    e.step(2);
    CHECK(shown(e, "mine"));
    // A session that ends takes the hand with it, once: the game may show it again.
    call(e, "xr.stop");
    e.step(2);
    CHECK_FALSE(shown(e, "mine"));
    e.world().set_active(find(e, "mine"), true);
    e.step(2);
    CHECK(shown(e, "mine"));
}

TEST_CASE("xr hands: an entity that leaves the headset's control gets back what the headset took") {
    XrGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
        {"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
        {"id":"moved","components":{"Transform":{},"XRHand":{"whenLost":"hide"}}},
        {"id":"bare","components":{"Transform":{},"XRTracked":{"track":"rightHand","whenLost":"hide"}}},
        {"id":"own","components":{"Transform":{},"XRHand":{"whenLost":"hide"},"MeshRenderer":{"mesh":"cube"}}}]})");
    XR_INIT(e, game);
    call(e, "xr.simulate", hands({{"right", {{"position", {0.2, 1.3, -0.4}}}}}));
    e.step(2);
    const Entity own = find(e, "own");
    const std::string made = MeshStore::keyed_id(own.index);
    REQUIRE(std::as_const(e.world()).get<MeshRenderer>(own)->mesh == made);
    call(e, "xr.simulate", hands({{"right", false}}));
    e.step(2);
    for (const char* id : {"moved", "bare", "own"}) {
        CAPTURE(id);
        CHECK_FALSE(shown(e, id));
    }
    // Out of the origin's tree nothing looks for its pose any more.
    e.world().set_parent(find(e, "moved"), kNullEntity);
    e.step(2);
    CHECK(shown(e, "moved"));
    CHECK_FALSE(shown(e, "bare"));
    // Without the component that hid it.
    e.world().remove<XRTracked>(find(e, "bare"));
    CHECK(shown(e, "bare"));
    e.world().remove<XRHand>(own);
    CHECK(shown(e, "own"));
    CHECK(std::as_const(e.world()).get<MeshRenderer>(own)->mesh == "cube");
    CHECK_FALSE(e.world().meshes().find(made));
}

TEST_CASE("xr hands: what the engine makes to show a hand is in no file and counts as no edit") {
    XrGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
        {"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
        {"id":"mine","components":{"Transform":{},"XRHand":{}}},
        {"id":"own","components":{"Transform":{},"XRHand":{"hand":"left"},"MeshRenderer":{"mesh":"cube"}}}]})");
    XR_INIT(e, game);
    const auto revision = [&e](const char* id) { return e.world().entity_revision(find(e, id)); };
    const auto mine = revision("mine");
    const auto own = revision("own");
    call(e, "xr.simulate",
         hands({{"right", {{"position", {0.2, 1.3, -0.4}}}}, {"left", {{"position", {-0.2, 1.2, -0.3}}}}}));
    frames(e, 2);
    const std::string madeMine = MeshStore::keyed_id(find(e, "mine").index);
    const std::string madeOwn = MeshStore::keyed_id(find(e, "own").index);
    REQUIRE(std::as_const(e.world()).get<MeshRenderer>(find(e, "mine")));
    CHECK(std::as_const(e.world()).get<MeshRenderer>(find(e, "own"))->mesh == madeOwn);
    call(e, "xr.simulate", hands({{"left", false}}));
    frames(e, 2);
    CHECK_FALSE(shown(e, "own"));
    CHECK(revision("mine") == mine);
    CHECK(revision("own") == own);
    const Json prefab = make_prefab(e.world(), find(e, "mine"));
    CHECK_FALSE(prefab.at("entity").at("components").contains("MeshRenderer"));
    call(e, "scene.save", {{"path", "saved.scene.json"}});
    std::ifstream in(game.dir / "saved.scene.json", std::ios::binary);
    const std::string text{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    CHECK(text.find(madeMine) == std::string::npos);
    CHECK(text.find(madeOwn) == std::string::npos);
    CHECK(text.find("\"active\"") == std::string::npos);
    call(e, "xr.stop");
    call(e, "scene.load", {{"path", "saved.scene.json"}});
    frames(e, 2);
    CHECK_FALSE(std::as_const(e.world()).get<MeshRenderer>(find(e, "mine")));
    REQUIRE(std::as_const(e.world()).get<MeshRenderer>(find(e, "own")));
    CHECK(std::as_const(e.world()).get<MeshRenderer>(find(e, "own"))->mesh == "cube");
    CHECK(shown(e, "own"));
    // The mesh the engine made goes with its entity.
    call(e, "xr.simulate", hands({{"right", {{"position", {0.2, 1.3, -0.4}}}}}));
    frames(e, 2);
    const Entity gone = find(e, "mine");
    const std::string mesh = MeshStore::keyed_id(gone.index);
    REQUIRE(e.world().meshes().find(mesh));
    e.world().destroy(gone);
    frames(e, 1);
    CHECK_FALSE(e.world().meshes().find(mesh));
}

TEST_CASE("xr hands: joints estimated from a held controller show a hand only where `controllers` does") {
    xr::Tracking tracking;
    xr::HandState& right = tracking.hands[1];
    right.source = xr::HandSource::Controller;
    right.joints.active = true;
    XRHand hand;
    xr::HandJoints joints;
    CHECK(xr_hand_joints(tracking, hand, joints));
    hand.controllers = false;
    CHECK_FALSE(xr_hand_joints(tracking, hand, joints));
    right.source = xr::HandSource::Hand;  // a hand the headset itself sees
    CHECK(xr_hand_joints(tracking, hand, joints));
}

TEST_CASE("xr hands: the bones of a model follow the tracked joints, whatever way the rig points") {
    XrGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
        {"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
        {"id":"mine","components":{"Transform":{},"XRHand":{},"MeshRenderer":{"mesh":"hand.glb"},"Animator":{}}}]})");
    game.put("hand.glb", hand_glb());
    XR_INIT(e, game);
    call(e, "xr.simulate", hands({{"right", {{"position", {0.2, 1.3, -0.4}}, {"gesture", "point"}}}}));
    frames(e, 3);
    const Animator* an = std::as_const(e.world()).get<Animator>(find(e, "mine"));
    REQUIRE(an);
    REQUIRE(an->rt.skeleton);
    const SkeletonAsset& sk = *an->rt.skeleton;
    const auto map = xr_hand_bones(sk, Json::object(), 1);
    CHECK(map[1] == sk.find_node("mixamorig:RightHand"));
    CHECK(map[2] == sk.find_node("mixamorig:RightHandThumb1"));
    CHECK(map[7] == sk.find_node("mixamorig:RightHandIndex1"));
    CHECK(map[25] == sk.find_node("mixamorig:RightHandPinky4"));
    CHECK(map[6] == -1);                                               // no metacarpals in this rig
    CHECK(xr_hand_bones(sk, Json::object(), 0)[1] == -1);              // a right hand's bones
    CHECK(xr_hand_bones(sk, Json{{"wrist", "Armature"}}, 1)[1] == 0);  // what the game says wins
    // A joint or a bone that does not exist changes nothing that was found, and is said with what was meant.
    std::vector<std::string> problems;
    const auto kept =
        xr_hand_bones(sk, Json{{"indexProximal", "mixamorig:RightHandIndx1"}, {"wrsit", "Armature"}}, 1, &problems);
    CHECK(kept == map);
    REQUIRE(problems.size() == 2);
    CHECK(problems[0].find("'indexProximal' names 'mixamorig:RightHandIndx1'") != std::string::npos);
    CHECK(problems[0].find("Did you mean 'mixamorig:RightHandIndex1'") != std::string::npos);
    CHECK(problems[1].find("'wrsit' is no joint") != std::string::npos);
    CHECK(problems[1].find("Did you mean 'wrist'") != std::string::npos);
    const std::vector<Mat4> globals = pose_globals(sk, an->rt.pose);
    const auto at = [&](int node) { return globals[static_cast<std::size_t>(node)].translation(); };
    // The wrist bone is at the entity, which is at the tracked wrist.
    CHECK(length(at(map[1])) < 0.001f);
    const xr::HandJoints& joints = hand_of(e, xr::Hand::Right).joints;
    REQUIRE(joints.active);
    const Quat back = normalize(joints.joints[1].orientation).conjugate();
    int checked = 0;
    for (int finger = 1; finger < 5; ++finger) {
        const int first = xr::finger_first_joint(finger);
        for (int joint = first + 1; joint < first + 4; ++joint) {
            const auto i = static_cast<std::size_t>(joint);
            const Vec3 tracked = back.rotate(joints.joints[i + 1].position - joints.joints[i].position);
            const Vec3 bone = at(map[i + 1]) - at(map[i]);
            CHECK(dot(normalize(tracked), normalize(bone)) > 0.999f);
            ++checked;
        }
    }
    CHECK(checked == 12);
    // The model keeps its own lengths (3 cm), and no capsule hand is made for it.
    CHECK(length(at(map[8]) - at(map[7])) == doctest::Approx(0.03).epsilon(0.01));
    CHECK(std::as_const(e.world()).get<MeshRenderer>(find(e, "mine"))->mesh == "hand.glb");
}

TEST_CASE("xr rewind: going back gives the hands of that step again, and their mesh is built again") {
    XrGame game(kShownHands, R"("runtime":{"rewind":{"seconds":30,"every":20}})");
    XR_INIT(e, game);
    call(e, "xr.simulate", hands({{"right", {{"gesture", "open"}}}}));
    const auto length_of_hand = [&e] {
        const MeshRenderer* shownMesh = std::as_const(e.world()).get<MeshRenderer>(find(e, "mine"));
        REQUIRE(shownMesh);
        const MeshStore::Entry* entry = e.world().meshes().find(shownMesh->mesh);
        REQUIRE(entry);
        return entry->data.bmax.z - entry->data.bmin.z;
    };
    std::string at90;
    float open = 0;
    for (int i = 0; i < 130; ++i) {
        e.step(1);
        if (e.fixed_step_index() != 90) continue;
        at90 = call(e, "game.state_hash").at("hash").get<std::string>();
        open = length_of_hand();
        call(e, "xr.simulate", hands({{"right", {{"gesture", "fist"}}}}));
    }
    CHECK(length_of_hand() < open * 0.8f);
    call(e, "play.restore", {{"step", 90}});
    CHECK(call(e, "game.state_hash").at("hash").get<std::string>() == at90);
    // The mesh is the engine's own and no snapshot holds it: the next step lays it again, though the hand it gets is the
    // one the restored component remembers.
    call(e, "xr.simulate", hands({{"right", {{"gesture", "open"}}}}));
    e.step(1);
    CHECK(length_of_hand() == doctest::Approx(open).epsilon(0.02));
}
