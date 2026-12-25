// The player's permissions of a mixed reality game (M124, docs/XR_MIXED_REALITY.md, "Permissions"), with the simulated
// headset: nothing is asked before the game uses it, "no" is an event and nothing else, and a recording keeps the answer.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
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
        globalThis.game = game;
        globalThis.heard = [];
        game.on("xrPermission", (p) => globalThis.heard.push("permission " + p.feature + " " + p.state));
        //ROOM game.on("roomAdded", (p) => { if (p.id === "table") globalThis.heard.push("added table"); });
        //ROOM game.on("roomRemoved", (p) => { if (p.id === "table") globalThis.heard.push("removed table"); });
        game.on("anchorFound", (a) => globalThis.heard.push("found " + a.name));
        game.on("anchorFailed", (a) => globalThis.heard.push("failed " + a.name));
    }
}
)JS";

struct PermissionGame {
    stdfs::path dir = fs::make_temp_dir("fa_xr_permission_test").value();

    explicit PermissionGame(bool realRoom = true) {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Ask","id":"com.example.ask",
              "mainScene":"main.scene.json","display":{"width":200,"height":200},"physics":{"fixedHz":60},
              "xr":{"stereo":"auto","room":true,"anchors":true}})");
        const std::string room = realRoom ? R"(,"RealRoom":{})" : "";
        put("main.scene.json", R"({"format":"factoria.scene/1","entities":[
            {"id":"player","components":{"Transform":{},"XROrigin":{})" +
                                   room + R"(},"children":[
              {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"}}}]},
            {"id":"listener","components":{"Transform":{},"Script":{"path":"listener.js"}}}]})");
        // A listener of the room's events asks for the room by itself: the game without a RealRoom has none.
        std::string listener = kListener;
        for (std::size_t at = listener.find("//ROOM "); realRoom && at != std::string::npos;
             at = listener.find("//ROOM "))
            listener.erase(at, 7);
        put("listener.js", listener);
    }
    ~PermissionGame() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    PermissionGame(const PermissionGame&) = delete;
    PermissionGame& operator=(const PermissionGame&) = delete;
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

#define PERMISSION_INIT(engine, game)                                                                                  \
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

std::string permission(Engine& e, const char* feature) {
    return js(e, std::string("game.xr.permission('") + feature + "')").get<std::string>();
}

void headset(Engine& e, const Json& more = Json::object()) {
    Json args = {{"position", {0, 1.6, 0}}};
    for (auto it = more.begin(); it != more.end(); ++it) args[it.key()] = it.value();
    call(e, "xr.simulate", args);
    frames(e, 3);
}

int pieces(Engine& e) {
    const World& world = e.world();
    int count = 0;
    for (Entity entity : world.entities_with<RealPiece>()) count += world.pending_destroy(entity) ? 0 : 1;
    return count;
}

}  // namespace

TEST_CASE("xr permissions: a refused permission gives an event and nothing else") {
    PermissionGame game;
    PERMISSION_INIT(e, game);
    headset(e, {{"room", "livingRoom"}, {"permissions", {{"room", "refused"}, {"anchors", "refused"}}}});
    CHECK(heard(e) == "permission room refused");
    CHECK(pieces(e) == 0);
    CHECK(js(e, "game.xr.room()").is_null());
    CHECK(permission(e, "room") == "refused");
    CHECK(permission(e, "anchors") == "notAsked");  // the game has not used them
    js(e, "game.xr.anchors.create('lamp', {position: [0, 1, -1]})");
    frames(e, 3);
    CHECK(heard(e) == "failed lamp, permission anchors refused");
    CHECK(js(e, "game.xr.anchors.get('lamp').error").get<std::string>().find("did not allow") != std::string::npos);
    frames(e, 30);
    CHECK(heard(e).empty());  // said once
    const Json said = call(e, "xr.info").at("permissions");
    CHECK(said.at("room") == "refused");
    CHECK(said.at("anchors") == "refused");

    // Said yes later, in the system's settings.
    call(e, "xr.simulate", {{"permissions", {{"room", "granted"}}}});
    frames(e, 3);
    CHECK(heard(e) == "added table, permission room granted");
    CHECK(pieces(e) == 11);
}

TEST_CASE("xr permissions: what the game asks of its anchors waits for the player's answer") {
    PermissionGame game(false);
    PERMISSION_INIT(e, game);
    headset(e, {{"room", "livingRoom"}, {"permissions", {{"anchors", "asking"}}}});
    CHECK(heard(e).find("permission") == std::string::npos);  // no RealRoom and no anchor: nothing is asked
    CHECK(permission(e, "room") == "notAsked");
    CHECK(permission(e, "anchors") == "notAsked");
    js(e, "game.xr.anchors.create('lamp', {position: [0, 1, -1]})");
    frames(e, 5);
    CHECK(heard(e) == "permission anchors asking");
    CHECK(js(e, "game.xr.anchors.list().length") == 0);
    call(e, "xr.simulate", {{"permissions", {{"anchors", "granted"}}}});
    frames(e, 3);
    CHECK(heard(e) == "found lamp, permission anchors granted");
}

TEST_CASE("xr permissions: without a RealRoom, the script's first use of the room asks for it") {
    for (const char* use : {"game.xr.room()", "game.on('roomAdded', () => globalThis.heard.push('a piece'))"}) {
        CAPTURE(std::string(use));
        PermissionGame game(false);
        PERMISSION_INIT(e, game);
        headset(e, {{"room", "livingRoom"}});
        CHECK(permission(e, "room") == "notAsked");  // nothing has used it: the simulated headset tells nothing
        js(e, use);
        frames(e, 3);
        CHECK(permission(e, "room") == "granted");
        CHECK(heard(e).find("permission room granted") != std::string::npos);
        CHECK(js(e, "game.xr.room().length") == 11);
        CHECK(js(e, "game.xr.room()[0].entity").is_null());
        CHECK(pieces(e) == 0);
    }
}

TEST_CASE("xr permissions: a headset without the feature says unavailable") {
    PermissionGame game;
    PERMISSION_INIT(e, game);
    headset(e, {{"room", "livingRoom"}, {"permissions", {{"room", "unavailable"}, {"anchors", "unavailable"}}}});
    CHECK(heard(e) == "permission room unavailable");
    CHECK(pieces(e) == 0);
    js(e, "game.xr.anchors.create('lamp', {position: [0, 1, -1]})");
    frames(e, 3);
    CHECK(heard(e) == "failed lamp, permission anchors unavailable");
    CHECK(js(e, "game.xr.anchors.get('lamp').error").get<std::string>().find("keeps no anchors") != std::string::npos);
}

TEST_CASE("xr permissions: a session lost while the room is loaded takes the room away and nothing breaks") {
    PermissionGame game;
    PERMISSION_INIT(e, game);
    headset(e, {{"room", "livingRoom"}});
    CHECK(heard(e) == "added table, permission room granted");
    CHECK(pieces(e) == 11);
    call(e, "xr.simulate", {{"state", "lost"}});
    frames(e, 30);
    CHECK(pieces(e) == 0);
    CHECK(heard(e) == "removed table");
    CHECK(js(e, "game.xr.room()").is_null());
    CHECK(permission(e, "room") == "notAsked");
}

TEST_CASE("xr permissions: a recording keeps what the player answered") {
    PermissionGame game;
    Json played;
    int count = 0;
    {
        PERMISSION_INIT(e, game);
        const std::uint64_t first = e.frame_index();
        e.start_input_recording();
        for (int i = 0; i < 40; ++i) {
            if (i == 5)
                call(e, "xr.simulate",
                     {{"position", {0, 1.6, 0}}, {"room", "livingRoom"}, {"permissions", {{"room", "refused"}}}});
            if (i == 20) call(e, "xr.simulate", {{"permissions", {{"room", "granted"}}}});
            e.frame(kDt);
        }
        count = static_cast<int>(e.frame_index() - first);
        CHECK(heard(e) == "added table, permission room granted, permission room refused");
        played = call(e, "game.state_hash", {{"perEntity", true}});
        game.put("input.json", e.stop_input_recording().dump());
    }
    PERMISSION_INIT(e, game);
    auto recorded = load_json_file((game.dir / "input.json").generic_string());
    REQUIRE(recorded.ok());
    const Json& entries = recorded.value().at("frames");
    const Json& timing = recorded.value().at("timing");
    std::vector<std::string> problems;
    for (int i = 0; i < count; ++i) {
        const std::string key = std::to_string(i);
        if (entries.contains(key)) e.apply_input_entry(entries.at(key), problems, i);
        e.frame(timing.at(static_cast<std::size_t>(i)).at(0).get<double>());
    }
    CHECK(problems.empty());
    CHECK(heard(e) == "added table, permission room granted, permission room refused");
    CHECK(call(e, "game.state_hash", {{"perEntity", true}}).dump() == played.dump());
}

TEST_CASE("xr permissions: what is asked wrong says how to ask it") {
    PermissionGame game;
    PERMISSION_INIT(e, game);
    for (const Json& wrong : {Json{{"room", "maybe"}}, Json{{"room", "notAsked"}}, Json{{"camera", "refused"}},
                              Json{{"room", 1}}, Json("refused")}) {
        const auto r = e.commands().call("xr.simulate", {{"permissions", wrong}});
        CHECK_MESSAGE(!r.ok, wrong.dump());
    }
    frames(e, 1);  // the listener keeps `game`
    const auto after = e.scripts().eval("globalThis.game.xr.permission('rooms')");
    REQUIRE(!after.ok());
    CHECK(after.error().message.find("did you mean \"room\"") != std::string::npos);
}
