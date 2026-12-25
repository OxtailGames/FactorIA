// Anchors in a game (M124, docs/XR_MIXED_REALITY.md, "Anchors"), with the simulated headset: game.xr.anchors, the
// entities that stand on them, the save data a later run loads them from, and recordings.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/input_recorder.h"
#include "fa/scene/components.h"
#include "fa/scene/real_world.h"
#include "fa/scene/world.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kDt = 1.0 / 60.0;

const char* kListener = R"JS(
import { Behaviour, game } from "factoria";
export default class Listener extends Behaviour {
    onStart() {
        globalThis.heard = [];
        for (const what of ["anchorFound", "anchorLost", "anchorSaved", "anchorNotFound", "anchorFailed", "anchorRemoved"])
            game.on(what, (a) => globalThis.heard.push(what + " " + a.name + (a.entity ? " " + a.entity.name : "")));
    }
}
)JS";

struct AnchorGame {
    stdfs::path dir = fs::make_temp_dir("fa_xr_anchor_test").value();

    explicit AnchorGame(bool rewind = false) {
        put("factoria.json", std::string(R"({"format":"factoria.project/1","name":"Anchor","id":"com.example.anchor",
              "mainScene":"main.scene.json","display":{"width":200,"height":200},"physics":{"fixedHz":60},
              "xr":{"stereo":"auto","anchors":true})") +
                                 (rewind ? R"(,"runtime":{"rewind":{"seconds":10}})" : "") + "}");
        put("main.scene.json", R"({"format":"factoria.scene/1","entities":[
            {"id":"player","components":{"Transform":{"position":[10,0,0],"rotation":[0,90,0]},"XROrigin":{}},
             "children":[{"id":"head","components":{"Transform":{"position":[0,1.6,0]},
                          "Camera":{"projection":"perspective"}}}]},
            {"id":"holder","components":{"Transform":{"position":[0,0,3],"rotation":[0,45,0]}},"children":[
              {"id":"poster","name":"Poster","components":{"Transform":{},"RealAnchor":{"anchor":"poster"}}}]},
            {"id":"listener","components":{"Transform":{},"Script":{"path":"listener.js"}}}]})");
        put("listener.js", kListener);
    }
    ~AnchorGame() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    AnchorGame(const AnchorGame&) = delete;
    AnchorGame& operator=(const AnchorGame&) = delete;
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.memoryStorage = true;
        return c;
    }
};

#define ANCHOR_INIT(engine, game)                                                                                      \
    Engine engine;                                                                                                     \
    do {                                                                                                               \
        std::string err;                                                                                               \
        REQUIRE_MESSAGE(engine.init(game.config(), nullptr, &err), err);                                               \
    } while (false)

Json call(Engine& e, const char* command, const Json& args = Json::object()) {
    auto r = e.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

void frames(Engine& e, int count) {
    for (int i = 0; i < count; ++i) e.frame(kDt);
}

Json js(Engine& e, const std::string& code) {
    const auto r = e.scripts().eval(code);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return r.value();
}

std::string heard(Engine& e) { return js(e, "globalThis.heard.splice(0).sort().join(', ')").get<std::string>(); }

std::string state_of(Engine& e) { return e.world().get<RealAnchor>(e.world().find("poster"))->state; }

Vec3 poster(Engine& e) { return e.world().world_position(e.world().find("poster")); }

void headset(Engine& e, const Json& anchors = Json()) {
    Json args = {{"position", {0, 1.6, 0}}};
    if (!anchors.is_null()) args = {{"anchors", anchors}};
    call(e, "xr.simulate", args);
    frames(e, 3);
}

#define CHECK_AT(v, ex, ey, ez)                                                                                        \
    do {                                                                                                               \
        const Vec3 got = (v);                                                                                          \
        CHECK(got.x == doctest::Approx(ex).epsilon(0.001));                                                            \
        CHECK(got.y == doctest::Approx(ey).epsilon(0.001));                                                            \
        CHECK(got.z == doctest::Approx(ez).epsilon(0.001));                                                            \
    } while (false)

}  // namespace

TEST_CASE("xr anchors: an entity stands where its anchor is, follows a correction and waits while it is lost") {
    AnchorGame game;
    ANCHOR_INIT(e, game);
    frames(e, 1);
    // No headset: an anchor cannot be made, and the error says how to get one.
    const auto none = e.scripts().eval("game.xr.anchors.create('poster', {position: [1, 2, 3]})");
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().to_string().find("xr.simulate") != std::string::npos);

    headset(e);
    CHECK(state_of(e) == "none");
    js(e, "game.xr.anchors.create('poster', {position: [9, 1.5, -2], rotation: [0, 30, 0]})");
    frames(e, 3);
    CHECK(heard(e) == "anchorFound poster Poster");
    CHECK(state_of(e) == "tracked");
    CHECK_AT(poster(e), 9, 1.5, -2);
    CHECK(js(e, "game.xr.anchors.get('poster').position.x").get<double>() == doctest::Approx(9));
    CHECK(js(e, "game.xr.anchors.get('poster').rotation.y").get<double>() == doctest::Approx(30));
    CHECK(js(e, "game.xr.anchors.get('poster').entity.name").get<std::string>() == "Poster");

    // The headset corrects itself: its own space is the origin's, turned 90 degrees at x = 10 in the world.
    headset(e, {{"move", {{"poster", {{"position", {1, 1.5, -2}}}}}}});
    CHECK_AT(poster(e), 8, 1.5, -1);
    CHECK(heard(e).empty());

    headset(e, {{"lose", {"poster"}}});
    CHECK(heard(e) == "anchorLost poster Poster");
    CHECK(state_of(e) == "lost");
    CHECK_AT(poster(e), 8, 1.5, -1);
    headset(e, {{"find", {"poster"}}});
    CHECK(heard(e) == "anchorFound poster Poster");

    const auto bad = e.commands().call("xr.simulate", {{"anchors", {{"lose", {"postr"}}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("poster") != std::string::npos);

    js(e, "game.xr.anchors.remove('poster')");
    frames(e, 3);
    CHECK(heard(e) == "anchorRemoved poster Poster");
    CHECK(state_of(e) == "none");
    CHECK_AT(poster(e), 8, 1.5, -1);
    CHECK(js(e, "game.xr.anchors.list().length").get<int>() == 0);
}

TEST_CASE("xr anchors: what is saved is in the save data and is found again after a restart") {
    AnchorGame game;
    Json record;
    {
        ANCHOR_INIT(e, game);
        headset(e);
        // Saving what is not there fails with an event, and writes nothing.
        js(e, "game.xr.anchors.save('nobody')");
        frames(e, 3);
        CHECK(heard(e) == "anchorFailed nobody");
        CHECK(js(e, "game.xr.anchors.saved().length").get<int>() == 0);
        CHECK(js(e, "game.xr.anchors.load('poster')").get<bool>() == false);
        const Json made = call(e, "xr.anchor", {{"do", "create"}, {"name", "poster"}, {"position", {9, 1.5, -2}}});
        CHECK(made.at("anchors").size() == 1);  // the failed one; the new one comes with the next frames
        frames(e, 3);
        js(e, "game.xr.anchors.save('poster')");
        frames(e, 3);
        CHECK(heard(e) == "anchorFound poster Poster, anchorSaved poster Poster");
        CHECK(call(e, "xr.anchor").at("saved") == Json::array({"poster"}));
        record = js(e, "storage.get('xr.anchors')");
    }
    ANCHOR_INIT(e, game);
    js(e, "storage.set('xr.anchors', " + record.dump() + ")");
    headset(e);
    CHECK(state_of(e) == "none");
    CHECK(js(e, "game.xr.anchors.load('poster')").get<bool>());
    frames(e, 3);
    CHECK(heard(e) == "anchorFound poster Poster");
    CHECK_AT(poster(e), 9, 1.5, -2);
    CHECK(js(e, "game.xr.anchors.load('poster')").get<bool>());  // one that is here already is answered too
    frames(e, 3);
    CHECK(heard(e) == "anchorFound poster Poster");

    // Another room: the headset cannot place it. The save keeps it for when it can.
    call(e, "xr.stop");
    frames(e, 3);
    heard(e);
    CHECK(state_of(e) == "lost");
    headset(e, {{"missing", {"poster"}}});
    CHECK(js(e, "game.xr.anchors.load('poster')").get<bool>());
    frames(e, 3);
    CHECK(heard(e) == "anchorNotFound poster Poster");
    CHECK(state_of(e) == "notFound");
    CHECK(js(e, "game.xr.anchors.saved().length").get<int>() == 1);
    js(e, "game.xr.anchors.remove('poster')");
    CHECK(js(e, "game.xr.anchors.saved().length").get<int>() == 0);

    // With no session nothing can be forgotten: it says so and the save data stays.
    js(e, "storage.set('xr.anchors', " + record.dump() + ")");
    call(e, "xr.stop");
    frames(e, 3);
    REQUIRE(js(e, "game.xr.state").get<std::string>() == "off");
    CHECK(js(e, "try { game.xr.anchors.remove('poster'); false } catch (x) { true }").get<bool>());
    CHECK(js(e, "game.xr.anchors.saved().length").get<int>() == 1);
}

TEST_CASE("xr anchors: a game that asks twice hears twice, and removing what is not there is answered") {
    AnchorGame game;
    ANCHOR_INIT(e, game);
    headset(e);
    const auto ask = [&](const char* code) {
        js(e, code);
        frames(e, 3);
        return heard(e);
    };
    CHECK(ask("game.xr.anchors.create('poster', {position: [9, 1.5, -2]})") == "anchorFound poster Poster");
    CHECK(ask("game.xr.anchors.create('poster', {position: [8, 1.5, -2]})") == "anchorFound poster Poster");
    CHECK(ask("game.xr.anchors.save('poster')") == "anchorSaved poster Poster");
    CHECK(ask("game.xr.anchors.save('poster')") == "anchorSaved poster Poster");
    CHECK(ask("game.xr.anchors.save('nobody')") == "anchorFailed nobody");
    CHECK(ask("game.xr.anchors.save('nobody')") == "anchorFailed nobody");
    CHECK(ask("game.xr.anchors.remove('nothing')") == "anchorRemoved nothing");
    for (int i = 0; i < 62; ++i) js(e, "game.xr.anchors.create('a" + std::to_string(i) + "', {position: [0, 1, 0]})");
    frames(e, 3);
    heard(e);
    REQUIRE(js(e, "game.xr.anchors.list().length").get<int>() == 64);
    CHECK(ask("game.xr.anchors.create('more', {position: [0, 1, 0]})") == "anchorFailed more");
    CHECK(js(e, "game.xr.anchors.list().length").get<int>() == 64);

    // A headset that was not allowed them answers each time as well.
    call(e, "xr.simulate", {{"permissions", {{"anchors", "refused"}}}});
    frames(e, 3);
    heard(e);
    CHECK(ask("game.xr.anchors.create('late', {position: [0, 1, 0]})") == "anchorFailed late");
    CHECK(ask("game.xr.anchors.create('late', {position: [0, 1, 0]})") == "anchorFailed late");
    CHECK(ask("game.xr.anchors.remove('late')") == "anchorRemoved late");
    // Allowed again, and refused again: nothing answered before is said a second time.
    for (const char* answer : {"granted", "refused", "granted"}) {
        CAPTURE(answer);
        call(e, "xr.simulate", {{"permissions", {{"anchors", answer}}}});
        frames(e, 3);
        CHECK(heard(e) == "");
    }
}

TEST_CASE("xr anchors: a session that is lost loses them and removes nothing") {
    AnchorGame game;
    ANCHOR_INIT(e, game);
    headset(e);
    js(e, "game.xr.anchors.create('poster', {position: [9, 1.5, -2]})");
    frames(e, 3);
    heard(e);
    call(e, "xr.simulate", {{"state", "lost"}});
    frames(e, 4);
    CHECK(heard(e) == "anchorLost poster Poster");
    CHECK(state_of(e) == "lost");
    CHECK_AT(poster(e), 9, 1.5, -2);
}

TEST_CASE("xr anchors: a recording plays them again with no headset") {
    AnchorGame game;
    Json played;
    int count = 0;
    {
        ANCHOR_INIT(e, game);
        const std::uint64_t first = e.frame_index();
        e.start_input_recording();
        for (int i = 0; i < 60; ++i) {
            if (i == 5) call(e, "xr.simulate", {{"position", {0, 1.6, 0}}});
            if (i == 10) js(e, "game.xr.anchors.create('poster', {position: [9, 1.5, -2]})");
            if (i == 30) call(e, "xr.simulate", {{"anchors", {{"move", {{"poster", {{"position", {1, 1, -1}}}}}}}}});
            e.frame(kDt);
        }
        count = static_cast<int>(e.frame_index() - first);
        played = call(e, "game.state_hash", {{"perEntity", true}});
        game.put("input.json", e.stop_input_recording().dump());
    }
    ANCHOR_INIT(e, game);
    auto recorded = load_json_file((game.dir / "input.json").generic_string());
    REQUIRE(recorded.ok());
    const Json& entries = recorded.value().at("frames");
    const Json& timing = recorded.value().at("timing");
    // A leaderboard's replay proof never sends such a recording; one with the headset alone holds nothing of the room.
    CHECK(replay_has_real_world(entries));
    CHECK_FALSE(replay_has_real_world(Json{{"5", entries.at("5")}}));
    std::vector<std::string> problems;
    for (int i = 0; i < count; ++i) {
        const std::string key = std::to_string(i);
        if (entries.contains(key)) e.apply_input_entry(entries.at(key), problems, i);
        e.frame(timing.at(static_cast<std::size_t>(i)).at(0).get<double>());
    }
    CHECK(problems.empty());
    CHECK(state_of(e) == "tracked");
    CHECK(call(e, "game.state_hash", {{"perEntity", true}}).dump() == played.dump());
}

TEST_CASE("xr anchors: a rewind puts back the anchors of that moment") {
    AnchorGame game(true);
    ANCHOR_INIT(e, game);
    headset(e);
    js(e, "game.xr.anchors.create('poster', {position: [9, 1.5, -2]})");
    frames(e, 3);
    for (int i = 0; i < 50; ++i) e.step(1);
    const std::uint64_t step = e.fixed_step_index();
    const std::string before = call(e, "game.state_hash").at("hash").get<std::string>();
    call(e, "xr.simulate", {{"anchors", {{"move", {{"poster", {{"position", {1, 1, -1}}}}}}}}});
    for (int i = 0; i < 30; ++i) e.step(1);
    const Vec3 moved = poster(e);
    CHECK(std::abs(moved.z + 2.0f) > 0.5f);
    call(e, "play.restore", {{"step", step}});
    CHECK(call(e, "game.state_hash").at("hash").get<std::string>() == before);
    CHECK_AT(poster(e), 9, 1.5, -2);
    CHECK(js(e, "game.xr.anchors.get('poster').position.x").get<double>() == doctest::Approx(9).epsilon(0.001));
    e.step(1);  // live again: the headset's anchors of now
    CHECK_AT(poster(e), moved.x, moved.y, moved.z);
}
