// The interaction kit (XRGrabber, XRGrabbable, XRSocket, XRMechanism, XRLocomotion) with a simulated headset: things
// are picked up, thrown, socketed and pulled against the physics, the player is moved, and a run repeats bit for bit.
#include <doctest.h>

#include <string>
#include <utility>

#include "fa/runtime/snapshot.h"
#include "script_arena_env.h"
#include "xr_interaction_room.h"

using namespace fa;
using namespace xrtest;

TEST_CASE("xr interaction: a hand picks a box up, carries it and throws it, the same every run") {
    const auto play = [] {
        Room room(box("box", "[0.3,0.1,-0.4]", "[0.2,0.2,0.2]", 1.0f));
        room.move("right", {0.3f, 0.25f, -0.4f}, 20, R"("grip":0)", 2);
        CHECK(room.get<XRGrabber>("rightHand").hovered == room.find("box"));
        CHECK(room.held("rightHand") == kNullEntity);
        room.hands(R"({"right":{"grip":1}})");
        room.frames(2);
        CHECK(room.held("rightHand") == room.find("box"));
        room.move("right", {0.3f, 1.2f, -0.4f}, 40, R"("grip":1)", 30);
        CHECK(room.where("box").y == doctest::Approx(1.05f).epsilon(0.05));
        room.move("right", {0.3f, 1.3f, 0.0f}, 30, R"("grip":1)", 10);
        room.move("right", {0.3f, 1.4f, -0.7f}, 10, R"("grip":1)");
        room.hands(R"({"right":{"grip":0}})");
        room.frames(2);
        CHECK(room.held("rightHand") == kNullEntity);
        const RigidBody3D& body = room.get<RigidBody3D>("box");
        CHECK(body.velocity.z < -2.0f);
        CHECK(body.velocity.z > -8.0f);
        const float z = room.where("box").z;
        room.frames(60);
        CHECK(room.where("box").z < z - 1.0f);
        return room.hash();
    };
    CHECK(play() == play());
}

TEST_CASE("xr interaction: a heavy box lags behind the hand and a held one does not go through a wall") {
    Room room(box("heavy", "[0.6,0.15,-0.4]", "[0.3,0.3,0.3]", 50.0f) + "," +
              box("light", "[-0.6,0.15,-0.4]", "[0.3,0.3,0.3]", 1.0f) + "," +
              fixed("wall", "[-1.5,1.5,-0.4]", "[0.2,3,3]"));
    room.hands(R"({"right":{"position":[0.6,0.3,-0.4]},"left":{"position":[-0.6,0.3,-0.4]}})");
    room.frames(2);
    room.hands(R"({"right":{"grip":1},"left":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("heavy"));
    REQUIRE(room.held("leftHand") == room.find("light"));
    room.call("xr.simulate", Json::parse(R"({"path":[{"step":6,"hands":{"right":{"position":[0.6,0.9,-0.4],"grip":1},
        "left":{"position":[-0.6,0.9,-0.4],"grip":1}}}]})"));
    room.frames(12);
    const float heavy = room.where("heavy").y, light = room.where("light").y;
    CHECK(light > 0.6f);
    CHECK(heavy < 0.4f);
    // Into the wall: the hand goes 0.5 m past its face, the box stays on this side of it.
    room.move("left", {-1.8f, 0.9f, -0.4f}, 60, R"("grip":1)");
    float worst = 0.0f;
    for (int i = 0; i < 300; ++i) {
        room.frames(1);
        worst = std::min(worst, room.where("light").x - 0.15f - (-1.4f));
    }
    CHECK(worst > -0.03f);
    CHECK(room.held("leftHand") == room.find("light"));
    // And not pulled along when the hand goes far through it.
    room.move("left", {-2.6f, 0.9f, -0.4f}, 30, R"("grip":1)", 10);
    CHECK(room.held("leftHand") == kNullEntity);
    CHECK(room.where("light").x > -1.3f);
}

TEST_CASE("xr interaction: the ray brings a far box to the hand, and two hands steer a long one without spinning") {
    Room room(box("far", "[0.2,1,-2.5]", "[0.2,0.2,0.2]", 1.0f, "{}", R"(,"RigidBody3D":{"gravityScale":0})") + "," +
              box("rifle", "[-1,1,-0.4]", "[0.08,0.08,0.8]", 2.0f, R"({"secondHand":"steer"})",
                  R"(,"RigidBody3D":{"mass":2,"gravityScale":0})"));
    room.frames(2);
    CHECK(room.get<XRGrabber>("rightHand").hovered == room.find("far"));
    room.hands(R"({"right":{"grip":1}})");
    room.frames(90);
    REQUIRE(room.held("rightHand") == room.find("far"));
    CHECK(length(room.where("far") - Vec3{0.2f, 1.0f, -0.3f}) < 0.1f);
    room.hands(R"({"right":{"grip":0}})");
    room.frames(2);
    // The rifle: the right hand at the back, the left one in front; the front hand goes up.
    room.move("right", {-1.0f, 1.0f, -0.1f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("rifle"));
    room.move("left", {-1.0f, 1.0f, -0.7f}, 20, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("leftHand") == room.find("rifle"));
    room.move("left", {-1.0f, 1.3f, -0.62f}, 40, R"("grip":1)", 90);
    const Vec3 front = Quat::from_euler_deg(room.get<Transform>("rifle").rotation).rotate({0, 0, -1});
    CHECK(front.y == doctest::Approx(0.447f).epsilon(0.08));
    CHECK(length(room.get<RigidBody3D>("rifle").angularVelocity) < 2.0f);
    // The back hand lets go: the front one keeps it.
    room.hands(R"({"right":{"grip":0}})");
    room.frames(30);
    CHECK(room.held("leftHand") == room.find("rifle"));
    CHECK(length(room.get<RigidBody3D>("rifle").angularVelocity) < 2.0f);
}

TEST_CASE("xr interaction: a socket takes the thing that fits, and a hand takes it back") {
    Room room(box("key", "[0.3,0.05,-0.4]", "[0.1,0.1,0.1]", 0.5f, "{}", "") + "," +
              box("stone", "[-0.5,0.05,-0.4]", "[0.1,0.1,0.1]", 0.5f) + "," +
              R"({"id":"lock","components":{"Transform":{"position":[0.5,1.1,-0.5],"rotation":[0,90,0]},
                  "XRSocket":{"radius":0.15,"only":"key"}}})");
    room.move("right", {0.3f, 0.1f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("key"));
    room.move("right", {0.5f, 1.1f, -0.5f}, 40, R"("grip":1)", 30);
    CHECK(room.get<XRSocket>("lock").holds == kNullEntity);  // not while the hand has it
    room.hands(R"({"right":{"grip":0}})");
    room.frames(30);
    CHECK(room.get<XRSocket>("lock").holds == room.find("key"));
    CHECK(length(room.where("key") - Vec3{0.5f, 1.1f, -0.5f}) < 0.005f);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    CHECK(room.held("rightHand") == room.find("key"));
    CHECK(room.get<XRSocket>("lock").holds == kNullEntity);
}

TEST_CASE("xr interaction: a thing thrown at a socket flies into it, the same every run") {
    const auto play = [] {
        Room room(box("dart", "[0.3,0.1,-0.1]", "[0.1,0.1,0.1]", 0.5f) + "," +
                  R"({"id":"hoop","components":{"Transform":{"position":[0.3,1.2,-1.2]},"XRSocket":{"radius":0.35}}})");
        room.move("right", {0.3f, 0.15f, -0.1f}, 20, R"("grip":0)", 2);
        room.hands(R"({"right":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("rightHand") == room.find("dart"));
        room.move("right", {0.3f, 1.25f, -0.1f}, 40, R"("grip":1)", 30);
        room.move("right", {0.3f, 1.25f, -0.7f}, 12, R"("grip":1)");
        room.hands(R"({"right":{"grip":0}})");
        room.frames(2);
        CHECK(room.held("rightHand") == kNullEntity);
        CHECK(room.get<XRSocket>("hoop").holds == kNullEntity);  // still on its way
        room.frames(60);
        CHECK(room.get<XRSocket>("hoop").holds == room.find("dart"));
        CHECK(length(room.where("dart") - Vec3{0.3f, 1.2f, -1.2f}) < 0.005f);
        return room.hash();
    };
    CHECK(play() == play());
}

TEST_CASE("xr interaction: a lever and a drawer are pulled, a button is pressed, and a script moves them") {
    const auto play = [] {
        Room room(jointed("lever", "[0.5,1,-0.5]", "[0.06,0.4,0.06]", 1.0f,
                          R"({"type":"hinge","anchor":[0,-0.2,0],"axis":[1,0,0],"useLimits":true,
                              "lowerLimit":-45,"upperLimit":45})",
                          "{}") +
                  "," +
                  jointed("drawer", "[-0.5,1,-0.5]", "[0.3,0.15,0.3]", 2.0f,
                          R"({"type":"slider","axis":[0,0,1],"useLimits":true,"lowerLimit":0,"upperLimit":0.3})",
                          R"({"kind":"slider"})") +
                  "," +
                  jointed("button", "[0,0.9,-0.6]", "[0.1,0.04,0.1]", 0.2f,
                          R"({"type":"slider","axis":[0,-1,0],"useLimits":true,"lowerLimit":0,"upperLimit":0.03})",
                          R"({"kind":"button"})"));
        room.frames(30);
        CHECK(room.get<XRMechanism>("lever").value == doctest::Approx(0.5f).epsilon(0.01));
        CHECK(room.get<XRMechanism>("drawer").value == doctest::Approx(0.0f));
        const Vec3 rest = room.get<Transform>("lever").rotation;
        room.frames(60);
        CHECK(length(room.get<Transform>("lever").rotation - rest) < 0.05f);  // nothing trembles

        room.move("right", {0.5f, 1.15f, -0.5f}, 20, R"("grip":0)", 2);
        room.hands(R"({"right":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("rightHand") == room.find("lever"));
        room.move("right", {0.5f, 1.1f, -0.75f}, 40, R"("grip":1)", 30);
        CHECK(room.get<XRMechanism>("lever").value < 0.15f);
        room.hands(R"({"right":{"grip":0}})");
        room.frames(60);
        CHECK(room.get<XRMechanism>("lever").value < 0.15f);  // stays where it was left

        room.world().get<XRMechanism>(room.find("lever"))->value = 1.0f;
        room.frames(90);
        CHECK(room.get<XRMechanism>("lever").value == doctest::Approx(1.0f).epsilon(0.02));
        CHECK(room.get<Joint3D>("lever").angle == doctest::Approx(45.0f).epsilon(0.05));

        room.move("left", {-0.5f, 1.0f, -0.33f}, 20, R"("grip":0)", 2);
        room.hands(R"({"left":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("leftHand") == room.find("drawer"));
        room.move("left", {-0.5f, 1.0f, -0.13f}, 40, R"("grip":1)", 30);
        CHECK(room.get<XRMechanism>("drawer").value == doctest::Approx(0.667f).epsilon(0.05));
        CHECK(room.where("drawer").z == doctest::Approx(-0.3f).epsilon(0.05));
        room.move("left", {-0.5f, 1.0f, 0.4f}, 30, R"("grip":1)", 30);  // past the end: it stops at its limit
        CHECK(room.where("drawer").z == doctest::Approx(-0.2f).epsilon(0.05));
        room.hands(R"({"left":{"grip":0}})");

        room.move("right", {0.0f, 1.1f, -0.6f}, 20, R"("grip":0)", 2);
        CHECK_FALSE(room.get<XRMechanism>("button").pressed);
        room.move("right", {0.0f, 0.885f, -0.6f}, 10, R"("grip":0)", 20);
        CHECK(room.get<XRMechanism>("button").pressed);
        CHECK(room.get<XRMechanism>("button").value > 0.9f);
        room.move("right", {0.0f, 1.2f, -0.6f}, 10, R"("grip":0)", 30);
        CHECK_FALSE(room.get<XRMechanism>("button").pressed);
        CHECK(room.get<XRMechanism>("button").value < 0.1f);
        return room.hash();
    };
    CHECK(play() == play());
}

TEST_CASE("xr interaction: the stick teleports along an arc and turns the player in steps, the same every run") {
    const auto play = [] {
        Room room(fixed("block", "[3,0.5,0]", "[1,1,1]"), walking_player("{}"));
        stand(room);
        CHECK(room.where("player").y == doctest::Approx(0.0f).epsilon(0.02));
        room.hands(R"({"right":{"position":[0.2,1.3,-0.3],"rotation":[-30,0,0],"stick":[0,1]}})");
        room.frames(2);
        const XRLocomotion& aiming = room.get<XRLocomotion>("player");
        REQUIRE(aiming.aiming);
        CHECK(aiming.aimValid);
        CHECK(aiming.aimPoint.z == doctest::Approx(-1.95f).epsilon(0.1));
        CHECK(length(room.where("player")) < 0.05f);  // nothing moves while aiming
        const Vec3 target = aiming.aimPoint;
        room.hands(R"({"right":{"stick":[0,0]}})");
        room.frames(5);
        const Vec3 head = room.where("head");
        CHECK(head.x == doctest::Approx(target.x).epsilon(0.05));
        CHECK(head.z == doctest::Approx(target.z).epsilon(0.05));

        const Vec3 before = room.where("head");
        room.hands(R"({"right":{"stick":[1,0]}})");
        room.frames(10);
        CHECK(room.get<Transform>("player").rotation.y == doctest::Approx(-45.0f).epsilon(0.01));
        CHECK(length(room.where("head") - before) < 0.05f);  // turned about the head
        room.hands(R"({"right":{"stick":[0,0]}})");
        room.frames(2);
        return room.hash();
    };
    CHECK(play() == play());
}

TEST_CASE("xr interaction: walking stops at a wall, and leaning into it pushes the player back") {
    Room room(fixed("wall", "[0,1.5,-2]", "[6,3,0.2]"), walking_player(R"({"move":"smooth"})"));
    stand(room);
    room.hands(R"({"left":{"stick":[0,1]}})");
    room.frames(30);
    CHECK(room.where("player").z < -0.8f);
    CHECK(room.get<XRLocomotion>("player").vignetteNow > 0.4f);
    room.frames(90);
    CHECK(room.where("head").z == doctest::Approx(-1.7f).epsilon(0.03));  // the wall's face at -1.9, the radius 0.2
    room.hands(R"({"left":{"stick":[0,0]}})");
    room.frames(30);
    CHECK(room.get<XRLocomotion>("player").vignetteNow == 0.0f);
    room.call("xr.simulate", Json::parse(R"({"path":[{"step":30,"position":[0,1.6,-0.6]}]})"));
    room.frames(40);
    CHECK(room.where("head").z > -1.75f);
}

TEST_CASE("xr interaction: a hand climbs by pulling a fixed hold down, and letting go falls") {
    const auto play = [] {
        Room room(fixed("hold", "[0.2,1.5,-0.4]", "[0.3,0.1,0.1]", R"(,"XRGrabbable":{"mode":"climb"})"),
                  walking_player("{}"));
        stand(room);
        room.move("right", {0.2f, 1.5f, -0.4f}, 20, R"("grip":0)", 2);
        room.hands(R"({"right":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("rightHand") == room.find("hold"));
        room.move("right", {0.2f, 0.9f, -0.4f}, 30, R"("grip":1)", 10);
        CHECK(room.where("player").y == doctest::Approx(0.6f).epsilon(0.05));
        CHECK(room.where("hold").y == doctest::Approx(1.5f));
        room.hands(R"({"right":{"grip":0}})");
        room.frames(90);
        CHECK(room.where("player").y == doctest::Approx(0.0f).epsilon(0.02));
        return room.hash();
    };
    CHECK(play() == play());
}

TEST_CASE("xr interaction: a grab waits for the entity, and one that is refused is let go") {
    FakeOwnership ownership;
    ownership.waits = 10;
    Room room(box("box", "[0.3,0.1,-0.4]", "[0.2,0.2,0.2]", 1.0f));
    room.engine.set_xr_ownership(&ownership);
    room.move("right", {0.3f, 0.2f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    CHECK(room.held("rightHand") == room.find("box"));  // the hand has it; the body waits for the answer
    const float y = room.where("box").y;
    room.move("right", {0.3f, 0.6f, -0.4f}, 5, R"("grip":1)");
    CHECK(room.where("box").y == doctest::Approx(y).epsilon(0.05));
    room.frames(30);
    CHECK(room.where("box").y > 0.4f);

    room.hands(R"({"right":{"grip":0}})");
    room.frames(90);
    ownership = FakeOwnership{};
    ownership.answer = XrOwnership::Answer::Refused;
    room.move("right", {0.3f, 0.2f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(3);
    CHECK(room.held("rightHand") == kNullEntity);
    CHECK(ownership.asked > 0);
    room.engine.set_xr_ownership(nullptr);
}

TEST_CASE("xr interaction: a script takes, keeps the comfort options, moves the player and hears the hands") {
    const std::string player = R"({"id":"player","components":{"Transform":{},"XROrigin":{},"XRLocomotion":{},
        "Script":{"path":"scripts/player.js"}},"children":[
        {"id":"head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
        {"id":"rightHand","components":{"Transform":{},"XRTracked":{"track":"rightHand"},"XRGrabber":{}}},
        {"id":"leftHand","components":{"Transform":{},"XRTracked":{"track":"leftHand"},"XRGrabber":{}}}]},
      {"id":"floor","components":{"Transform":{"position":[0,-0.5,0]},"Collider3D":{"size":[30,1,30]}}})";
    const std::string playerScript = R"(import { Behaviour, game } from "factoria";
    export default class Player extends Behaviour {
      n = 0;
      onFixedUpdate() {
        const n = ++this.n;
        if (n === 2) game.xr.grab("right", "box");
        if (n === 8 && game.xr.holding("right")?.id === "box") this.entity.addTag("holding");
        if (n === 10) game.xr.setComfort({ turn: "smooth", vignette: 0.25 });
        if (n === 12) game.xr.player.set("XRLocomotion", { turn: "none", vignette: 0.9 });
        if (n === 14 && game.xr.restoreComfort() && game.xr.comfort.turn === "smooth") this.entity.addTag("restored");
        if (n === 16) game.xr.release("right");
        if (n === 20) game.xr.teleport([3, 0, 2], 90);
        if (n === 60 && game.xr.calibrate(1.7)) this.entity.addTag("calibrated");
      }
    })";
    const std::string thing = R"(import { Behaviour } from "factoria";
    export default class Thing extends Behaviour {
      onHover(by, on) { if (on) this.entity.addTag("hovered"); }
      onGrab(by) { this.entity.addTag("grabbed-" + by.id); }
      onRelease(by) { this.entity.addTag("released-" + by.id); }
    })";
    Room room(box("box", "[0.6,0.1,-0.4]", "[0.2,0.2,0.2]", 1.0f, "{}", R"(,"Script":{"path":"scripts/thing.js"})"),
              player, {{"player.js", playerScript}, {"thing.js", thing}});
    room.frames(70);
    const auto tagged = [&](const char* id, const char* tag) { return room.world().has_tag(room.find(id), tag); };
    CHECK(tagged("player", "holding"));
    CHECK(tagged("player", "restored"));
    CHECK(tagged("player", "calibrated"));
    CHECK(tagged("box", "grabbed-rightHand"));
    CHECK(tagged("box", "released-rightHand"));
    CHECK(room.get<XRLocomotion>("player").vignette == doctest::Approx(0.25f));
    CHECK(room.where("player").x == doctest::Approx(3.0f).epsilon(0.1));
    CHECK(room.where("player").z == doctest::Approx(2.0f).epsilon(0.1));
    CHECK(room.where("head").y == doctest::Approx(1.7f).epsilon(0.02));

    // A hand that comes near: the hover reaches the script.
    Room near(box("box", "[0.3,0.1,-0.4]", "[0.2,0.2,0.2]", 1.0f, "{}", R"(,"Script":{"path":"scripts/thing.js"})"),
              kPlayer, {{"thing.js", thing}});
    near.move("right", {0.3f, 0.2f, -0.4f}, 20, R"("grip":0)", 2);
    CHECK(near.world().has_tag(near.find("box"), "hovered"));
}

TEST_CASE("xr interaction: a restored snapshot holds what was held, and goes on the same") {
    ScriptArenaOn arena;
    Room room(box("box", "[0.3,0.1,-0.4]", "[0.2,0.2,0.2]", 1.0f));
    room.move("right", {0.3f, 0.2f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    room.move("right", {0.3f, 0.9f, -0.4f}, 20, R"("grip":1)", 10);
    REQUIRE(room.held("rightHand") == room.find("box"));
    EngineSnapshot at;
    REQUIRE(room.engine.capture(at).ok());
    const auto rest = [&] {
        room.hands(R"({"right":{"position":[0.3,0.9,-0.4],"grip":1}})");
        room.frames(20);
        room.hands(R"({"right":{"position":[0.3,0.9,-0.4],"grip":0}})");
        room.frames(30);
        return room.hash();
    };
    const std::string first = rest();
    CHECK(room.held("rightHand") == kNullEntity);
    REQUIRE(room.engine.restore(at).ok());
    CHECK(room.held("rightHand") == room.find("box"));
    CHECK(rest() == first);
}

TEST_CASE("xr interaction: a thing goes from hand to hand, sits at its attach point and grows between two hands") {
    const std::string still = R"(,"RigidBody3D":{"mass":1,"gravityScale":0})";
    Room room(box("rod", "[0.3,1,-0.4]", "[0.2,0.2,0.2]", 1.0f, "{}", still) + "," +
              box("tool", "[1,1,-0.4]", "[0.1,0.1,0.1]", 1.0f,
                  R"({"attach":true,"attachPosition":[0.01,-0.05,0],"farGrab":false})", still) +
              "," +
              box("ball", "[0,1,-1]", "[0.2,0.2,0.2]", 1.0f,
                  R"({"secondHand":"scale","maxScale":1.5,"minScale":0.6,"farGrab":false})", still) +
              "," + fixed("card", "[-1,1,-0.4]", "[0.1,0.1,0.02]", R"(,"XRGrabbable":{})"));
    // Hand to hand.
    room.move("right", {0.42f, 1.0f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("rod"));
    room.move("left", {0.18f, 1.0f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    CHECK(room.held("leftHand") == room.find("rod"));
    CHECK(room.held("rightHand") == kNullEntity);
    room.hands(R"({"right":{"grip":0},"left":{"grip":0}})");
    room.frames(2);
    // Attach points: the right hand holds the point that is said, the left one its mirror.
    room.move("right", {1.0f, 1.0f, -0.3f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(30);
    REQUIRE(room.held("rightHand") == room.find("tool"));
    CHECK(length(room.where("tool") - Vec3{0.99f, 1.05f, -0.3f}) < 0.01f);
    room.hands(R"({"right":{"grip":0}})");
    room.frames(2);
    room.world().set_world_position(room.find("tool"), {-0.6f, 1.0f, -0.4f});
    room.move("left", {-0.6f, 1.0f, -0.3f}, 40, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(30);
    REQUIRE(room.held("leftHand") == room.find("tool"));
    CHECK(length(room.where("tool") - Vec3{-0.59f, 1.05f, -0.3f}) < 0.01f);
    room.hands(R"({"left":{"grip":0}})");
    room.frames(2);
    // A thing with no body follows the hand exactly, and stays where it is let go.
    room.move("left", {-1.0f, 1.0f, -0.35f}, 30, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("leftHand") == room.find("card"));
    room.move("left", {-1.0f, 1.4f, -0.35f}, 20, R"("grip":1)", 3);
    CHECK(room.where("card").y == doctest::Approx(1.4f).epsilon(0.01));
    room.hands(R"({"left":{"grip":0}})");
    room.frames(30);
    CHECK(room.where("card").y == doctest::Approx(1.4f).epsilon(0.01));
    // Two hands apart and together: the size follows, within its limits.
    room.move("right", {0.13f, 1.0f, -1.0f}, 30, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("ball"));
    room.move("left", {-0.13f, 1.0f, -1.0f}, 40, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("leftHand") == room.find("ball"));
    room.move("left", {-0.5f, 1.0f, -1.0f}, 30, R"("grip":1)", 5);
    CHECK(room.get<Transform>("ball").scale.x == doctest::Approx(1.5f).epsilon(0.02));
    room.move("left", {0.08f, 1.0f, -1.0f}, 30, R"("grip":1)", 5);
    CHECK(room.get<Transform>("ball").scale.x == doctest::Approx(0.6f).epsilon(0.02));
}

TEST_CASE("xr interaction: a wheel is turned, a dial stops on a step, and a script hears the values") {
    const std::string listener = R"(import { Behaviour } from "factoria";
    export default class Thing extends Behaviour {
      onValue(by, value) { if (value > 0.6 || value < 0.4) this.entity.addTag("moved"); }
    })";
    const std::string hinge = R"({"type":"hinge","axis":[0,0,1],"useLimits":true,"lowerLimit":-135,"upperLimit":135})";
    std::string wheel = jointed("wheel", "[0.5,1,-0.5]", "[0.3,0.3,0.05]", 1.0f, hinge, R"({"kind":"wheel"})");
    wheel.replace(wheel.size() - 2, 2, R"(,"Script":{"path":"scripts/thing.js"}}})");
    Room room(wheel + "," +
                  jointed("dial", "[-0.5,1,-0.5]", "[0.1,0.1,0.04]", 0.3f, hinge, R"({"kind":"dial","steps":5})"),
              kPlayer, {{"thing.js", listener}});
    room.frames(30);
    CHECK(room.get<XRMechanism>("dial").step == 2);
    const auto turn = [&](const char* side, const char* hand, const char* id, float centre, float radius,
                          float degrees) {
        const auto at = [&](float angle) {
            return Vec3{centre - radius * std::sin(radians(angle)), 1.0f + radius * std::cos(radians(angle)), -0.5f};
        };
        room.move(side, at(0.0f), 20, R"("grip":0)", 2);
        room.hands(std::string(R"({")") + side + R"(":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held(hand) == room.find(id));
        for (int i = 1; i <= 8; ++i) room.move(side, at(degrees * static_cast<float>(i) / 8.0f), 5);
        room.frames(20);
        room.hands(std::string(R"({")") + side + R"(":{"grip":0}})");
        room.frames(60);
    };
    turn("right", "rightHand", "wheel", 0.5f, 0.12f, 90.0f);
    // A quarter turn the way the hand went, out of the 270 degrees of travel.
    CHECK(room.get<XRMechanism>("wheel").value == doctest::Approx(0.833f).epsilon(0.05));
    CHECK(room.world().has_tag(room.find("wheel"), "moved"));
    turn("left", "leftHand", "dial", -0.5f, 0.06f, 60.0f);
    const XRMechanism& dial = room.get<XRMechanism>("dial");
    CHECK(dial.step != 2);
    CHECK(dial.value == doctest::Approx(static_cast<float>(dial.step) / 4.0f).epsilon(0.02));
}

TEST_CASE("xr interaction: in a flat game the mouse takes a thing with the camera, without any session") {
    const char* camera = R"({"id":"eye","components":{"Transform":{"position":[0,1,0]},"XRGrabber":{"farGrab":"hold"},
        "Camera":{"projection":"perspective"}}})";
    Room room(box("crate", "[0,1,-2]", "[0.3,0.3,0.3]", 1.0f, "{}", R"(,"RigidBody3D":{"mass":1,"gravityScale":0})"),
              camera, {}, false);
    const auto mouse = [&](bool left) {
        room.call("game.input", Json{{"mouse", Json{{"position", Json::array({32, 32})}, {"left", left}}}});
        room.frames(2);
    };
    mouse(false);
    CHECK(room.get<XRGrabber>("eye").hovered == room.find("crate"));
    mouse(true);
    REQUIRE(room.held("eye") == room.find("crate"));
    // It stays at its distance and follows the camera.
    for (int i = 1; i <= 60; ++i) {
        room.world().get<Transform>(room.find("eye"))->position.x = static_cast<float>(i) / 60.0f;
        room.frames(1);
    }
    room.frames(30);
    CHECK(room.held("eye") == room.find("crate"));
    CHECK(length(room.where("crate") - Vec3{1.0f, 1.0f, -2.0f}) < 0.1f);
    mouse(false);
    CHECK(room.held("eye") == kNullEntity);
}
