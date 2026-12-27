// The UI in the world with a headset (docs/UI_WORLD.md): the ray and the finger tip of each hand on WorldCanvas widgets.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/ui/ui.h"
#include "xr_interaction_room.h"

using namespace xrtest;

namespace {

// A panel of 30 x 20 cm facing the player at chest height, with one toggle filling its middle.
std::string panel(const std::string& id, float x) {
    return R"({"id":")" + id + R"(","components":{"Transform":{"position":[)" + std::to_string(x) +
           R"(,1.2,-0.6]},"WorldCanvas":{"size":[0.3,0.2]}},"children":[
        {"id":")" +
           id + R"(Toggle","components":{"Toggle":{"anchor":[0.5,0.5],"label":"On","size":[240,120]}}}]})";
}

std::string panels() { return panel("left", -0.25f) + "," + panel("right", 0.25f); }

bool on(Room& room, const char* id) { return room.get<Toggle>(id).value; }

std::string at(float x, float z, const std::string& more = "") {
    return R"({"position":[)" + std::to_string(x) + ",1.2," + std::to_string(z) + "]" +
           (more.empty() ? "" : "," + more) + "}";
}

// The right hand's finger (a controller's is where it points from) goes to `z` over a few steps.
void push(Room& room, const char* side, float x, float z) { room.move(side, {x, 1.2f, z}, 6, "", 2); }

}  // namespace

TEST_CASE("xr canvas: a finger presses by going through the surface, and clicks as it comes back") {
    Room room(panels());
    room.hands(R"({"right":)" + at(0.25f, -0.5f) + "}");
    room.frames(2);
    push(room, "right", 0.25f, -0.595f);  // 5 mm in front: not yet
    CHECK(room.engine.ui()->canvas_pressed("right") == kNullEntity);
    push(room, "right", 0.25f, -0.61f);  // 10 mm past it
    CHECK(room.engine.ui()->canvas_pressed("right") == room.find("right"));
    push(room, "right", 0.25f, -0.595f);  // back, but not by pokeRelease
    CHECK(room.engine.ui()->canvas_pressed("right") == room.find("right"));
    CHECK_FALSE(on(room, "rightToggle"));
    push(room, "right", 0.25f, -0.56f);
    CHECK(room.engine.ui()->canvas_pressed("right") == kNullEntity);
    CHECK(on(room, "rightToggle"));
    CHECK_FALSE(on(room, "leftToggle"));
}

TEST_CASE("xr canvas: a finger that comes from behind presses nothing") {
    Room room(panels());
    room.hands(R"({"right":)" + at(0.25f, -0.66f) + "}");
    room.frames(2);
    for (const float z : {-0.61f, -0.6f, -0.55f}) {
        push(room, "right", 0.25f, z);
        CHECK(room.engine.ui()->canvas_pressed("right") == kNullEntity);
    }
    CHECK_FALSE(on(room, "rightToggle"));
    push(room, "right", 0.25f, -0.62f);  // now it was in front: it presses
    push(room, "right", 0.25f, -0.55f);
    CHECK(on(room, "rightToggle"));
}

TEST_CASE("xr canvas: two hands press two panels at once, each with its own pointer") {
    Room room(panels());
    room.hands(R"({"right":)" + at(0.25f, -0.5f) + R"(,"left":)" + at(-0.25f, -0.5f) + "}");
    room.frames(2);
    room.call("xr.simulate", Json::parse(R"({"path":[{"step":6,"hands":{"right":{"position":[0.25,1.2,-0.61]},)"
                                         R"("left":{"position":[-0.25,1.2,-0.61]}}}]})"));
    room.frames(8);
    CHECK(room.engine.ui()->canvas_pressed("right") == room.find("right"));
    CHECK(room.engine.ui()->canvas_pressed("left") == room.find("left"));
    room.call("xr.simulate", Json::parse(R"({"path":[{"step":6,"hands":{"right":{"position":[0.25,1.2,-0.5]},)"
                                         R"("left":{"position":[-0.25,1.2,-0.5]}}}]})"));
    room.frames(8);
    CHECK(on(room, "rightToggle"));
    CHECK(on(room, "leftToggle"));
}

TEST_CASE("xr canvas: the trigger presses what the hand points at, and nothing behind the panel is taken") {
    Room room(panels() + "," + box("behind", "[0.25,1.2,-1.2]", "[0.1,0.1,0.1]", 1.0f, "{}"));
    room.hands(R"({"right":)" + at(0.25f, -0.2f) + "}");
    room.frames(2);
    room.hands(R"({"right":)" + at(0.25f, -0.2f, R"("trigger":1,"grip":1)") + "}");
    room.frames(4);
    CHECK(room.engine.ui()->canvas_pressed("right") == room.find("right"));
    CHECK(room.held("rightHand") == kNullEntity);
    // xr.simulate keeps what a call leaves out: a release says 0.
    room.hands(R"({"right":)" + at(0.25f, -0.2f, R"("trigger":0,"grip":0)") + "}");
    room.frames(2);
    CHECK(on(room, "rightToggle"));
    // Beside the panels the same hand takes the box from afar.
    room.find("behind");
    room.world().get<Transform>(room.find("behind"))->position = {0.6f, 1.2f, -1.2f};
    room.hands(R"({"right":)" + at(0.6f, -0.2f, R"("grip":1)") + "}");
    room.frames(4);
    CHECK(room.held("rightHand") == room.find("behind"));
}

TEST_CASE("xr canvas: a recording of fingers and triggers replays to the same state") {
    Json recorded;
    std::string played;
    int count = 0;
    {
        Room room(panels());
        const std::uint64_t first = room.engine.frame_index();
        room.engine.start_input_recording();
        room.hands(R"({"right":)" + at(0.25f, -0.5f) + R"(,"left":)" + at(-0.25f, -0.2f) + "}");
        room.frames(2);
        push(room, "right", 0.25f, -0.61f);
        push(room, "right", 0.25f, -0.5f);
        room.hands(R"({"left":)" + at(-0.25f, -0.2f, R"("trigger":1)") + "}");
        room.frames(3);
        room.hands(R"({"left":)" + at(-0.25f, -0.2f, R"("trigger":0)") + "}");
        room.frames(3);
        CHECK(on(room, "rightToggle"));
        CHECK(on(room, "leftToggle"));
        count = static_cast<int>(room.engine.frame_index() - first);
        played = room.hash();
        recorded = room.engine.stop_input_recording();
    }
    Room room(panels());
    const Json& entries = recorded.at("frames");
    std::vector<std::string> problems;
    for (int i = 0; i < count; ++i) {
        const std::string key = std::to_string(i);
        if (entries.contains(key)) room.engine.apply_input_entry(entries.at(key), problems, i);
        room.frames(1);
    }
    CHECK(problems.empty());
    CHECK(on(room, "rightToggle"));
    CHECK(on(room, "leftToggle"));
    CHECK(room.hash() == played);
}

TEST_CASE("world canvas: game.click reaches a widget through the camera, or says why it cannot") {
    const std::string camera =
        R"({"id":"camera","components":{"Transform":{"position":[0,1.2,0]},"Camera":{"projection":"perspective"}}})";
    const auto sign = [](const std::string& id, const std::string& position, const std::string& more = "") {
        return R"({"id":")" + id + R"(","components":{"Transform":{"position":)" + position +
               R"(},"WorldCanvas":{"size":[0.3,0.2])" + more + R"(}},"children":[{"id":")" + id +
               R"(Toggle","components":{"Toggle":{"anchor":[0.5,0.5],"label":"On","size":[240,120]}}}]})";
    };
    Room room(sign("front", "[0,1.2,-1]") + "," + sign("behind", "[0,1.2,1]") + "," + sign("aside", "[9,1.2,-1]") +
                  "," + sign("far", "[0.6,1.2,-2]", R"(,"interactable":false)") + "," + sign("hidden", "[0,1.2,-2]"),
              camera, {}, false);
    const auto why = [&](const char* id) {
        auto r = room.engine.commands().call("game.click", Json{{"id", id}});
        INFO(id << " " << r.result.dump());
        CHECK_FALSE(r.ok);
        return r.error.dump();
    };
    CHECK(why("behindToggle").find("behind the camera") != std::string::npos);
    CHECK(why("farToggle").find("interactable = false") != std::string::npos);
    CHECK(why("hiddenToggle").find("'front' is in front of its WorldCanvas 'hidden'") != std::string::npos);
    const Json clicked = room.call("game.click", Json{{"id", "frontToggle"}});
    CHECK(clicked["widget"] == "frontToggle");
    CHECK(on(room, "frontToggle"));
    CHECK_FALSE(on(room, "behindToggle"));
    CHECK(room.call("game.click", Json{{"id", "asideToggle"}})["widget"] == "asideToggle");  // off the screen's edge
    CHECK(on(room, "asideToggle"));

    stdfs::create_directories(room.dir / "tests");
    room.put("tests/sign.test.js", R"JS(
import { test, expect, game } from "factoria:test";
test("a click by id on a panel of the world", () => {
  game.click("frontToggle");
  expect(game.find("frontToggle").get("Toggle").value).toBe(true);
  expect(() => game.click("behindToggle")).toThrow(/behind the camera/);
  expect(() => game.mouseMove("behindToggle")).toThrow(/has no place on the screen/);
});
)JS");
    const Json run = room.call("project.test");
    CHECK_MESSAGE(run["ok"].get<bool>(), run.dump(2));
    CHECK(run["passed"].get<int>() == 1);
}
