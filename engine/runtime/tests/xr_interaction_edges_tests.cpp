// The interaction kit where things go wrong: heavy things, carriers, switches, lost poses, a moved origin, a scaled
// player, filters and tampered numbers.
#include <doctest.h>

#include <array>
#include <cmath>
#include <limits>
#include <string>

#include "fa/scene/screen_fx.h"
#include "xr_interaction_room.h"

using namespace fa;
using namespace xrtest;

namespace {

std::string floating(float mass) {
    return R"(,"RigidBody3D":{"mass":)" + std::to_string(mass) + R"(,"gravityScale":0})";
}

std::string replaced(std::string text, const std::string& what, const std::string& with) {
    const std::size_t at = text.find(what);
    REQUIRE(at != std::string::npos);
    return text.replace(at, what.size(), with);
}

// The player with the right hand's grabber as `grabber` says.
std::string right_hand(const std::string& grabber, const std::string& player = kPlayer) {
    return replaced(player, R"("XRGrabber":{})", R"("XRGrabber":)" + grabber);
}

std::string tagged(const std::string& entity, const std::string& tag) {
    return replaced(entity, R"("components")", R"("tags":[")" + tag + R"("],"components")");
}

// How black the fade on screen is now (0 = none).
float black(Room& room) {
    float alpha = 0.0f;
    for (const Json& fx : screen_fx_json(room.world()))
        if (fx.contains("held")) alpha = std::max(alpha, fx["alpha"].get<float>());
    return alpha;
}

float heading(Room& room, const char* id) {
    const Vec3 f = Quat::from_euler_deg(room.get<Transform>(id).rotation).rotate({0, 0, -1});
    return degrees(std::atan2(-f.x, -f.z));
}

const char* kAim = R"({"right":{"position":[0.2,1.3,-0.3],"rotation":[-30,0,0],"stick":[0,1]}})";

const char* kEvents = R"(import { Behaviour } from "factoria";
export default class Thing extends Behaviour {
  n = 0;
  onHover(by, on) { this.entity.addTag(on ? "hovered" : "unhovered"); }
  onGrab(by) { this.entity.addTag("grabbed-" + by.id); }
  onRelease(by) { this.entity.addTag("released-" + by.id); }
  onPress(by, pressed) { this.entity.addTag("event" + (++this.n)); }
})";
const char* kScripted = R"(,"Script":{"path":"scripts/thing.js"})";

}  // namespace

TEST_CASE("xr interaction: a throw gives a heavy thing only what the hand's force could in that time") {
    const auto thrown = [](float mass) {
        Room room(box("thing", "[0.2,1,-0.35]", "[0.2,0.2,0.2]", mass, "{}", floating(mass)),
                  right_hand(R"({"strength":200,"breakDistance":0})"));
        room.hands(R"({"right":{"grip":1}})");
        room.frames(10);
        REQUIRE(room.held("rightHand") == room.find("thing"));
        room.move("right", {0.2f, 1.0f, -0.9f}, 6);
        room.hands(R"({"right":{"grip":0}})");
        room.frames(2);
        CHECK(room.held("rightHand") == kNullEntity);
        return -room.get<RigidBody3D>("thing").velocity.z;
    };
    CHECK(thrown(0.3f) > 3.0f);
    CHECK(thrown(50.0f) < 1.5f);
    CHECK(thrown(1000.0f) < 0.2f);
}

TEST_CASE("xr interaction: a socket on a dynamic body does not push the body that carries it") {
    const std::string gun = R"({"id":"gun","components":{"Transform":{"position":[0.2,1,-0.4]},
        "Collider3D":{"size":[0.1,0.1,0.3]},"RigidBody3D":{"mass":2,"gravityScale":0},"XRGrabbable":{}},"children":[
        {"id":"well","components":{"Transform":{"position":[0,-0.08,0]},"XRSocket":{"radius":0.1}}}]})";
    Room room(gun + "," + box("mag", "[0.2,0.92,-0.4]", "[0.05,0.15,0.05]", 0.3f));
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("gun"));
    REQUIRE(room.get<XRSocket>("well").holds == room.find("mag"));
    room.frames(300);
    CHECK(length(room.where("gun") - Vec3{0.2f, 1.0f, -0.4f}) < 0.02f);
    CHECK(length(room.where("mag") - room.where("well")) < 0.01f);
    room.hands(R"({"right":{"grip":0}})");
    room.frames(2);
    const Vec3 at = room.where("gun");
    room.frames(300);
    CHECK(length(room.where("gun") - at) < 0.02f);
    CHECK(length(room.get<RigidBody3D>("gun").angularVelocity) < 1.0f);
    CHECK(length(room.where("mag") - room.where("well")) < 0.01f);
}

TEST_CASE("xr interaction: taking a thing out of a socket does not push the body that carried it") {
    const std::string gun = R"({"id":"gun","components":{"Transform":{"position":[0.2,1,-0.4]},
        "Collider3D":{"size":[0.1,0.1,0.3]},"RigidBody3D":{"mass":2,"gravityScale":0},"XRGrabbable":{}},"children":[
        {"id":"well","components":{"Transform":{"position":[0,-0.08,0]},"XRSocket":{"radius":0.1}}}]})";
    Room room(gun + "," + box("mag", "[0.2,0.92,-0.4]", "[0.05,0.15,0.05]", 0.3f));
    room.frames(30);
    REQUIRE(room.get<XRSocket>("well").holds == room.find("mag"));
    const Vec3 at = room.where("gun");
    room.move("left", {0.2f, 0.88f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"left":{"position":[0.2,0.88,-0.4],"grip":1}})");
    room.frames(10);
    REQUIRE(room.held("leftHand") == room.find("mag"));
    CHECK(room.get<XRSocket>("well").holds == kNullEntity);
    CHECK(length(room.where("gun") - at) < 0.005f);
    CHECK(room.get<XRSocket>("well").released == room.find("mag"));
    room.move("left", {0.2f, 0.4f, -0.4f}, 60, R"("grip":1)", 5);
    CHECK(room.get<XRSocket>("well").released == kNullEntity);
    CHECK(length(room.where("gun") - at) < 0.005f);
}

TEST_CASE("xr interaction: a hand without a pose holds no more than its strength, and coming back is not a swing") {
    const auto height_after = [](float mass) {
        Room room(box("box", "[0.2,1,-0.4]", "[0.2,0.2,0.2]", mass, "{}"));
        room.hands(R"({"right":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("rightHand") == room.find("box"));
        room.hands(R"({"right":false})");
        room.frames(20);
        CHECK(room.held("rightHand") == room.find("box"));
        return room.where("box").y;
    };
    CHECK(height_after(1.0f) > 0.95f);
    CHECK(height_after(1000.0f) < 0.7f);

    Room room(box("box", "[0.2,1,-0.4]", "[0.2,0.2,0.2]", 1.0f, "{}"));
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    room.hands(R"({"right":false})");
    room.frames(5);
    room.hands(R"({"right":{"position":[0.5,1,-0.4],"grip":1}})");
    room.frames(1);
    room.hands(R"({"right":{"position":[0.5,1,-0.4],"grip":0}})");
    room.frames(1);
    REQUIRE(room.held("rightHand") == kNullEntity);
    CHECK(std::fabs(room.get<RigidBody3D>("box").velocity.x) < 6.0f);
}

TEST_CASE("xr interaction: a mechanism goes to the value the scene says, and stops its motor when switched off") {
    Room room(jointed("lever", "[0.5,1,-0.5]", "[0.06,0.4,0.06]", 1.0f,
                      R"({"type":"hinge","anchor":[0,-0.2,0],"axis":[1,0,0],"useLimits":true,
                          "lowerLimit":-45,"upperLimit":45})",
                      R"({"value":0})"));
    room.frames(90);
    CHECK(room.get<XRMechanism>("lever").value < 0.05f);
    room.world().get<XRMechanism>(room.find("lever"))->value = 1.0f;
    room.frames(3);
    REQUIRE(room.get<Joint3D>("lever").motorSpeed != 0.0f);
    room.world().get<XRMechanism>(room.find("lever"))->enabled = false;
    room.frames(2);
    CHECK(room.get<Joint3D>("lever").motorSpeed == 0.0f);
    CHECK(room.get<Joint3D>("lever").maxMotorTorque == room.get<XRMechanism>("lever").friction);
}

TEST_CASE("xr interaction: a hand the game switches off lets go without a throw, one that loses its pose keeps") {
    Room room(box("box", "[0.3,0.1,-0.4]", "[0.2,0.2,0.2]", 1.0f, "{}", kScripted),
              replaced(kPlayer, R"("track":"rightHand")", R"("track":"rightHand","whenLost":"hide")"),
              {{"thing.js", kEvents}});
    const auto has = [&](const char* tag) { return room.world().has_tag(room.find("box"), tag); };
    const auto enable = [&](bool on) {
        room.world().get<XRGrabber>(room.find("rightHand"))->enabled = on;
        room.frames(2);
    };
    room.move("right", {0.3f, 0.2f, -0.4f}, 20, R"("grip":0)", 2);
    CHECK(room.get<XRGrabber>("rightHand").hovered == room.find("box"));
    enable(false);
    CHECK(room.get<XRGrabber>("rightHand").hovered == kNullEntity);
    CHECK(has("unhovered"));
    enable(true);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("box"));
    room.move("right", {0.3f, 0.9f, -0.4f}, 30, R"("grip":1)", 30);

    // The pose is lost: the entity is hidden by the engine, and the thing stays in the air with it.
    const float y = room.where("box").y;
    room.hands(R"({"right":false})");
    room.frames(20);
    CHECK_FALSE(room.world().active_in_hierarchy(room.find("rightHand")));
    CHECK(room.held("rightHand") == room.find("box"));
    CHECK(room.where("box").y == doctest::Approx(y).epsilon(0.02));
    CHECK_FALSE(has("released-rightHand"));
    room.hands(R"({"right":{"position":[0.3,0.9,-0.4],"grip":1}})");
    room.frames(5);
    CHECK(room.held("rightHand") == room.find("box"));

    room.move("right", {0.6f, 0.9f, -0.4f}, 6);
    enable(false);
    CHECK(room.held("rightHand") == kNullEntity);
    CHECK(has("released-rightHand"));
    enable(true);
    room.hands(R"({"right":{"grip":0}})");
    room.frames(2);

    // Switching the entity off is the same, though the grabber is then never looked at as a hand.
    room.frames(90);  // it comes to rest
    room.move("right", room.where("box"), 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("box"));
    room.world().set_active(room.find("rightHand"), false);
    room.frames(2);
    CHECK(room.held("rightHand") == kNullEntity);
}

TEST_CASE("xr interaction: when the first hand is switched off the second one has the thing") {
    Room room(box("rifle", "[-1,1,-0.4]", "[0.08,0.08,0.8]", 2.0f, R"({"secondHand":"steer"})", floating(2.0f)));
    room.move("right", {-1.0f, 1.0f, -0.1f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    room.move("left", {-1.0f, 1.0f, -0.7f}, 20, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("leftHand") == room.find("rifle"));
    room.world().get<XRGrabber>(room.find("rightHand"))->enabled = false;
    room.frames(2);
    CHECK(room.held("rightHand") == kNullEntity);
    CHECK(room.held("leftHand") == room.find("rifle"));
    room.move("left", {-1.0f, 1.4f, -0.7f}, 30, R"("grip":1)", 60);
    CHECK(room.where("rifle").y == doctest::Approx(1.4f).epsilon(0.1));
}

TEST_CASE("xr interaction: a socket whose holds is written takes the thing from where it is") {
    Room room(box("stone", "[-1,0.05,-0.4]", "[0.1,0.1,0.1]", 0.5f) + "," +
              R"({"id":"peg","components":{"Transform":{"position":[0.5,1.2,-0.5]},
                  "XRSocket":{"radius":0.1,"snapTime":0.5}}})");
    const Vec3 start = room.where("stone");
    room.world().get<XRSocket>(room.find("peg"))->holds = room.find("stone");
    room.frames(1);
    CHECK(length(room.where("stone") - start) < 0.2f);
    room.frames(60);
    CHECK(length(room.where("stone") - Vec3{0.5f, 1.2f, -0.5f}) < 0.005f);
}

TEST_CASE("xr interaction: sockets ask for tags, a layer and a free hand, lock and show a preview") {
    const auto socketed = [](const std::string& id, const std::string& position, const std::string& fields) {
        return R"({"id":")" + id + R"(","components":{"Transform":{"position":)" + position + R"(},"XRSocket":)" +
               fields + "}}";
    };
    const auto at = [&](const std::string& id, const std::string& position, int layer = 0) {
        return box(id, position, "[0.05,0.05,0.05]", 0.2f, "{}",
                   floating(0.2f) + R"(,"Collider3D":{"size":[0.05,0.05,0.05],"layer":)" + std::to_string(layer) + "}");
    };
    Room room(socketed("ammo", "[1,1,-2]", R"({"tags":["ammo"]})") + "," + at("rock", "[1,1,-2]") + "," +
              tagged(at("round", "[1.05,1,-2]"), "ammo") + "," + socketed("written", "[2,1,-2]", R"({"tags":"ammo"})") +
              "," + tagged(at("spare", "[2,1,-2]"), "ammo") + "," + socketed("third", "[3,1,-2]", R"({"layer":3})") +
              "," + at("plain", "[3,1,-2]") + "," + at("layered", "[3.05,1,-2]", 3) + "," +
              socketed("vault", "[0.2,1,-0.3]", R"({"locked":true})") + "," + at("gold", "[0.2,1,-0.3]") + "," +
              socketed("cradle", "[-1,1,-0.4]", R"({"preview":"ghost","only":"tool"})") + "," +
              R"({"id":"ghost","components":{"Transform":{}}})" + "," + at("tool", "[-0.3,1,-0.4]"));
    room.frames(5);
    CHECK(room.get<XRSocket>("ammo").holds == room.find("round"));
    CHECK(room.get<XRSocket>("written").holds == kNullEntity);
    CHECK(room.get<XRSocket>("third").holds == room.find("layered"));
    REQUIRE(room.get<XRSocket>("vault").holds == room.find("gold"));
    room.hands(R"({"right":{"grip":1}})");
    room.frames(5);
    CHECK(room.held("rightHand") == kNullEntity);
    CHECK(room.get<XRSocket>("vault").holds == room.find("gold"));

    CHECK_FALSE(room.world().active_in_hierarchy(room.find("ghost")));
    room.move("left", {-0.3f, 1.0f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("leftHand") == room.find("tool"));
    room.move("left", {-1.0f, 1.0f, -0.4f}, 30, R"("grip":1)", 10);
    CHECK(room.world().active_in_hierarchy(room.find("ghost")));
    room.move("left", {-0.3f, 1.0f, -0.4f}, 30, R"("grip":1)", 10);
    CHECK_FALSE(room.world().active_in_hierarchy(room.find("ghost")));
}

TEST_CASE("xr interaction: while the entity is only asked for, nothing in the world changes") {
    FakeOwnership ownership;
    ownership.waits = 100000;
    Room room(box("key", "[0.2,1,-0.3]", "[0.1,0.1,0.1]", 0.5f, "{}", floating(0.5f) + kScripted) + "," +
                  R"({"id":"lock","components":{"Transform":{"position":[0.2,1,-0.3]},"XRSocket":{}}})" + "," +
                  jointed("lever", "[-0.5,1,-0.5]", "[0.06,0.4,0.06]", 1.0f,
                          R"({"type":"hinge","anchor":[0,-0.2,0],"axis":[1,0,0],"useLimits":true,
                              "lowerLimit":-45,"upperLimit":45})",
                          "{}"),
              kPlayer, {{"thing.js", kEvents}});
    room.engine.set_xr_ownership(&ownership);
    REQUIRE(room.get<XRSocket>("lock").holds == room.find("key"));
    room.hands(R"({"right":{"grip":1}})");
    room.move("left", {-0.5f, 1.15f, -0.5f}, 20, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    room.move("left", {-0.5f, 1.1f, -0.75f}, 30, R"("grip":1)", 10);
    CHECK(room.held("rightHand") == room.find("key"));
    CHECK(room.get<XRSocket>("lock").holds == room.find("key"));
    CHECK_FALSE(room.world().has_tag(room.find("key"), "grabbed-rightHand"));
    CHECK(room.held("leftHand") == room.find("lever"));
    CHECK(room.get<XRMechanism>("lever").value == doctest::Approx(0.5f).epsilon(0.04));
    ownership.waits = 0;
    room.frames(3);
    CHECK(room.get<XRSocket>("lock").holds == kNullEntity);
    CHECK(room.world().has_tag(room.find("key"), "grabbed-rightHand"));
    room.engine.set_xr_ownership(nullptr);
}

TEST_CASE("xr interaction: a button whose releaseAt is above pressAt presses once and lets go once") {
    Room room(replaced(jointed("button", "[0,0.9,-0.6]", "[0.1,0.04,0.1]", 0.2f,
                               R"({"type":"slider","axis":[0,-1,0],"useLimits":true,"lowerLimit":0,
                                   "upperLimit":0.03})",
                               R"({"kind":"button","pressAt":0.1,"releaseAt":0.99})"),
                       R"("Joint3D")", R"("Script":{"path":"scripts/thing.js"},"Joint3D")"),
              kPlayer, {{"thing.js", kEvents}});
    room.move("right", {0.0f, 1.1f, -0.6f}, 20, R"("grip":0)", 2);
    room.move("right", {0.0f, 0.885f, -0.6f}, 10, R"("grip":0)", 30);
    CHECK(room.get<XRMechanism>("button").pressed);
    room.move("right", {0.0f, 1.2f, -0.6f}, 10, R"("grip":0)", 40);
    CHECK_FALSE(room.get<XRMechanism>("button").pressed);
    CHECK(room.world().has_tag(room.find("button"), "event2"));
    CHECK_FALSE(room.world().has_tag(room.find("button"), "event3"));
}

TEST_CASE("xr interaction: a hinge on a ship that pitches reads the same") {
    const std::string player = replaced(kPlayer, R"(,
  {"id":"floor")",
                                        R"(]},
  {"id":"floor")");
    const std::string ship = R"({"id":"ship","components":{"Transform":{"position":[0,1,0]},
        "Collider3D":{"size":[0.1,0.1,0.1]},"RigidBody3D":{"type":"kinematic"}},"children":[)" +
                             replaced(player, R"("Transform":{})", R"("Transform":{"position":[0,-1,0]})");
    Room room(jointed("lever", "[0.5,1,-0.5]", "[0.06,0.4,0.06]", 1.0f,
                      R"({"type":"hinge","connected":"ship","anchor":[0,-0.2,0],"axis":[1,0,0],"useLimits":true,
                          "lowerLimit":-45,"upperLimit":45})",
                      "{}"),
              ship);
    room.move("right", {0.5f, 1.15f, -0.5f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("lever"));
    room.frames(30);
    const float before = room.get<XRMechanism>("lever").value;
    for (int i = 1; i <= 90; ++i) {
        room.world().get<Transform>(room.find("ship"))->rotation.x = static_cast<float>(i) / 3.0f;
        room.frames(1);
    }
    room.frames(30);
    CHECK(std::fabs(room.get<XRMechanism>("lever").value - before) < 0.1f);
}

TEST_CASE("xr interaction: what is let go inside the player is not thrown out of them") {
    Room room(box("can", "[0.2,1,-0.3]", "[0.15,0.15,0.15]", 1.0f, "{}", floating(1.0f)), walking_player("{}"));
    stand(room);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("can"));
    room.move("right", {0.0f, 1.0f, 0.0f}, 30, R"("grip":1)", 20);
    room.hands(R"({"right":{"grip":0}})");
    room.frames(2);
    const Vec3 at = room.where("can");
    room.frames(60);
    CHECK(length(room.where("can") - at) < 0.1f);
    CHECK(room.get<XRGrabber>("rightHand").released == room.find("can"));
    room.world().get<XRLocomotion>(room.find("player"))->moveBy = {2.0f, 0.0f, 0.0f};
    room.frames(5);
    CHECK(room.get<XRGrabber>("rightHand").released == kNullEntity);
}

TEST_CASE("xr interaction: two hands cannot scale a thing further by letting go and taking it again") {
    Room room(box("ball", "[0,1,-1]", "[0.2,0.2,0.2]", 1.0f,
                  R"({"secondHand":"scale","maxScale":1.5,"minScale":0.6,"farGrab":false})", floating(1.0f)));
    for (int round = 0; round < 2; ++round) {
        CAPTURE(round);
        room.move("right", {0.13f, 1.0f, -1.0f}, 30, R"("grip":0)", 2);
        room.hands(R"({"right":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("rightHand") == room.find("ball"));
        room.move("left", {-0.13f, 1.0f, -1.0f}, 30, R"("grip":0)", 2);
        room.hands(R"({"left":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("leftHand") == room.find("ball"));
        room.move("left", {-0.7f, 1.0f, -1.0f}, 30, R"("grip":1)", 5);
        CHECK(room.get<Transform>("ball").scale.x == doctest::Approx(1.5f).epsilon(0.02));
        room.hands(R"({"right":{"grip":0},"left":{"grip":0}})");
        room.frames(30);
    }
}

TEST_CASE("xr interaction: a moved floating origin takes the climbing hand's point and a socket's snap along") {
    Room room(fixed("hold", "[0.2,1.5,-0.4]", "[0.3,0.1,0.1]", R"(,"XRGrabbable":{"mode":"climb"})") + "," +
                  box("stone", "[-1,0.05,-0.4]", "[0.1,0.1,0.1]", 0.5f) + "," +
                  R"({"id":"peg","components":{"Transform":{"position":[-0.5,1.2,-0.5]},
                      "XRSocket":{"radius":0.1,"snapTime":3}}})",
              walking_player("{}"), {}, true,
              R"(,"world":{"floatingOrigin":{"enabled":true,"threshold":100000,"step":64}})");
    stand(room);
    room.move("right", {0.2f, 1.5f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("hold"));
    room.world().get<XRSocket>(room.find("peg"))->holds = room.find("stone");
    room.frames(10);
    room.call("world.rebase", Json::parse(R"({"origin":[512,0,0]})"));
    room.frames(5);
    CHECK(std::fabs(room.where("player").x + 512.0f) < 0.2f);
    CHECK(std::fabs(room.where("player").y) < 0.2f);
    CHECK(room.where("stone").x < -500.0f);
}

TEST_CASE("xr interaction: no turn while the same stick aims, and switching teleport off cancels the aim") {
    Room room("", walking_player("{}"));
    stand(room);
    room.hands(kAim);
    room.frames(2);
    REQUIRE(room.get<XRLocomotion>("player").aiming);
    room.hands(R"({"right":{"stick":[1,0.2]}})");
    room.frames(10);
    CHECK(room.get<XRLocomotion>("player").aiming);
    CHECK(std::fabs(heading(room, "player")) < 0.5f);
    room.hands(R"({"right":{"stick":[0,0]}})");
    room.frames(5);
    const float facing = heading(room, "player");
    room.hands(R"({"right":{"stick":[1,0]}})");
    room.frames(5);
    CHECK(std::fabs(std::remainder(heading(room, "player") - (facing - 45.0f), 360.0f)) < 0.5f);

    room.hands(R"({"right":{"stick":[0,0]}})");
    room.frames(2);
    room.hands(kAim);
    room.frames(2);
    REQUIRE(room.get<XRLocomotion>("player").aiming);
    const Vec3 at = room.where("player");
    room.world().get<XRLocomotion>(room.find("player"))->teleport = false;
    room.frames(3);
    CHECK_FALSE(room.get<XRLocomotion>("player").aiming);
    CHECK(length(room.where("player") - at) < 0.05f);
}

TEST_CASE("xr interaction: the climbing hand changes, or the player turns, without a jump") {
    Room room(fixed("bar", "[0,1.5,-0.4]", "[0.8,0.1,0.1]", R"(,"XRGrabbable":{"mode":"climb"})"),
              walking_player("{}"));
    stand(room);
    room.move("right", {0.2f, 1.5f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    room.move("left", {-0.2f, 1.5f, -0.4f}, 20, R"("grip":0)", 2);
    room.hands(R"({"left":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("leftHand") == room.find("bar"));
    room.move("right", {0.2f, 1.0f, -0.4f}, 20, R"("grip":1)", 5);  // the other hand climbs: this one is free
    const Vec3 before = room.where("player");
    room.hands(R"({"left":{"grip":0}})");
    room.frames(5);
    CHECK(length(room.where("player") - before) < 0.05f);

    const Vec3 head = room.where("head");
    room.world().get<XRLocomotion>(room.find("player"))->turnBy = 90.0f;
    room.frames(5);
    CHECK(length(room.where("head") - head) < 0.05f);
}

TEST_CASE("xr interaction: a giant and an ant have their capsule and their eye height in their own metres") {
    const std::string script = R"(import { Behaviour, game } from "factoria";
    export default class Player extends Behaviour {
      n = 0;
      onFixedUpdate() { if (++this.n === 100) game.xr.calibrate(1.5); }
    })";
    for (const float scale : {2.0f, 0.5f}) {
        CAPTURE(scale);
        const std::string s = std::to_string(scale);
        const std::string player =
            replaced(walking_player("{}"), R"("Transform":{})",
                     R"("Script":{"path":"scripts/player.js"},"Transform":{"scale":[)" + s + "," + s + "," + s + "]}");
        Room room("", player, {{"player.js", script}});
        stand(room);
        CHECK(room.get<CharacterController3D>("player").height == doctest::Approx(1.7f).epsilon(0.02));
        CHECK(std::fabs(room.where("player").y) < 0.05f);
        room.call("xr.simulate", Json::parse(R"({"position":[0.3,1.6,0]})"));
        room.frames(10);
        CHECK(room.get<CharacterController3D>("player").center.x == doctest::Approx(0.3f).epsilon(0.05));
        CHECK(std::fabs(room.where("player").x) < 0.05f);
        room.frames(80);
        CHECK(room.where("head").y == doctest::Approx(1.5f * scale).epsilon(0.03));
    }
}

TEST_CASE("xr interaction: the black a wall leaves goes when locomotion stops or the player teleports") {
    Room room(fixed("wall", "[0,1.5,-1]", "[6,3,0.2]"), walking_player(R"({"wall":"fade","fade":0})"));
    stand(room);
    const auto through = [&] {
        room.call("xr.simulate", Json::parse(R"({"path":[{"step":30,"position":[0,1.6,-1.6]}]})"));
        room.frames(60);
        CHECK(room.get<XRLocomotion>("player").blocked);
        CHECK(black(room) == doctest::Approx(1.0f));
        CHECK(std::fabs(room.where("player").z) < 0.01f);
    };
    through();
    room.world().get<XRLocomotion>(room.find("player"))->enabled = false;
    room.frames(30);
    CHECK_FALSE(room.get<XRLocomotion>("player").blocked);
    CHECK(black(room) == 0.0f);
    room.world().get<XRLocomotion>(room.find("player"))->enabled = true;
    room.frames(30);
    CHECK(black(room) == doctest::Approx(1.0f));
    XRLocomotion& mover = *room.world().get<XRLocomotion>(room.find("player"));
    mover.teleportRequest = true;
    mover.teleportTo = {0.0f, 0.0f, 2.0f};
    room.frames(5);
    CHECK_FALSE(room.get<XRLocomotion>("player").blocked);
    CHECK(black(room) == 0.0f);
}

TEST_CASE("xr interaction: teleporting asks for a layer, a tag, a slope and room for the whole player") {
    const auto lands = [](const std::string& locomotion, const std::string& extra) {
        Room room(extra, walking_player(locomotion));
        stand(room);
        room.hands(kAim);
        room.frames(3);
        REQUIRE(room.get<XRLocomotion>("player").aiming);
        return room.get<XRLocomotion>("player").aimValid;
    };
    CHECK(lands("{}", ""));
    CHECK_FALSE(lands(R"({"teleportMask":2})", ""));
    CHECK_FALSE(lands(R"({"teleportTags":["ground"]})", ""));
    CHECK_FALSE(lands(R"({"teleportTags":"ground"})", ""));
    CHECK_FALSE(lands("{}", fixed("beam", "[0.2,1.3,-1.95]", "[0.3,0.2,0.3]")));  // at the height of the chest
    CHECK_FALSE(lands("{}", R"({"id":"npc","components":{"Transform":{"position":[0.55,0,-1.95]},
        "CharacterController3D":{"radius":0.2,"height":1.7,"center":[0,0.85,0]}}})"));
    CHECK(lands("{}", R"({"id":"zone","components":{"Transform":{"position":[0.2,1,-1.95]},
        "Collider3D":{"size":[1,1,1],"isTrigger":true}}})"));
    CHECK_FALSE(lands("{}", R"({"id":"ramp","components":{"Transform":{"position":[0.2,0,-1.9],"rotation":[40,0,0]},
        "Collider3D":{"size":[1,0.1,1]}}})"));
}

TEST_CASE("xr interaction: the arc goes past what the teleporting hand carries") {
    Room room(box("torch", "[0.2,1,-0.4]", "[0.1,0.1,0.1]", 0.5f, "{}", floating(0.5f)), walking_player("{}"));
    stand(room);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("torch"));
    room.hands(R"({"right":{"position":[0.2,1.3,-0.3],"rotation":[-30,0,0],"stick":[0,1],"grip":1}})");
    room.frames(20);
    REQUIRE(room.held("rightHand") == room.find("torch"));
    const XRLocomotion& aim = room.get<XRLocomotion>("player");
    REQUIRE(aim.aiming);
    CHECK(aim.aimValid);
    CHECK(aim.aimPoint.z == doctest::Approx(-1.95f).epsilon(0.1));
}

TEST_CASE("xr interaction: a door or a climbing hold in the other hand still stops the arc") {
    const std::string at = "[0,1.1,-1]", size = "[2,2,0.05]";
    for (const std::string& closed :
         {jointed(
              "door", at, size, 20.0f,
              R"({"type":"hinge","anchor":[-1,0,0],"axis":[0,1,0],"useLimits":true,"lowerLimit":0,"upperLimit":90})",
              "{}"),
          fixed("door", at, size, R"(,"XRGrabbable":{"mode":"climb"})")}) {
        CAPTURE(closed);
        Room room(closed, walking_player("{}"));
        stand(room);
        room.move("left", {-0.2f, 1.2f, -0.95f}, 20, R"("grip":0)", 2);
        room.hands(R"({"left":{"grip":1}})");
        room.frames(2);
        REQUIRE(room.held("leftHand") == room.find("door"));
        room.hands(kAim);
        room.frames(3);
        REQUIRE(room.held("leftHand") == room.find("door"));
        REQUIRE(room.get<XRLocomotion>("player").aiming);
        CHECK_FALSE(room.get<XRLocomotion>("player").aimValid);
        CHECK(room.get<XRLocomotion>("player").aimPoint.z > -1.1f);
    }
}

TEST_CASE("xr interaction: toggle takes and lets go on presses, and a child of a turned, scaled parent is carried") {
    const std::string rack = R"({"id":"rack","components":{"Transform":{"rotation":[0,90,0],"scale":[2,2,2]}},
        "children":[{"id":"card","components":{"Transform":{"position":[0.2,0.5,0.1]},
        "Collider3D":{"size":[0.05,0.1,0.1]},"XRGrabbable":{}}}]})";
    Room room(rack, right_hand(R"({"toggle":true})"));
    CHECK(length(room.where("card") - Vec3{0.2f, 1.0f, -0.4f}) < 0.01f);
    const auto grip = [&](int value) {
        room.hands(R"({"right":{"grip":)" + std::to_string(value) + "}}");
        room.frames(2);
    };
    grip(1);
    REQUIRE(room.held("rightHand") == room.find("card"));
    grip(0);
    CHECK(room.held("rightHand") == room.find("card"));
    room.move("right", {0.2f, 1.5f, -0.3f}, 30, R"("grip":0)", 3);
    CHECK(length(room.where("card") - Vec3{0.2f, 1.5f, -0.4f}) < 0.01f);
    grip(1);
    CHECK(room.held("rightHand") == kNullEntity);
    grip(0);
    CHECK(length(room.where("card") - Vec3{0.2f, 1.5f, -0.4f}) < 0.01f);
}

TEST_CASE("xr interaction: a door is pulled open by its edge and stays open") {
    Room room(jointed("door", "[0.5,1,-0.5]", "[0.4,0.6,0.05]", 5.0f,
                      R"({"type":"hinge","anchor":[0.2,0,0],"axis":[0,1,0],"useLimits":true,"lowerLimit":0,
                          "upperLimit":90})",
                      R"({"kind":"door"})"));
    room.frames(30);
    CHECK(room.get<XRMechanism>("door").value < 0.02f);
    const auto handle = [](float angle) {
        return Vec3{0.7f - 0.38f * std::cos(radians(angle)), 1.0f, -0.5f + 0.38f * std::sin(radians(angle))};
    };
    room.move("right", handle(0.0f), 20, R"("grip":0)", 2);
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("door"));
    for (int i = 1; i <= 8; ++i) room.move("right", handle(60.0f * static_cast<float>(i) / 8.0f), 6);
    room.frames(30);
    room.hands(R"({"right":{"grip":0}})");
    room.frames(60);
    CHECK(room.get<XRMechanism>("door").value == doctest::Approx(0.667f).epsilon(0.15));
}

TEST_CASE("xr interaction: working numbers a save was tampered with do no harm") {
    Room room(box("box", "[0.2,1,-0.3]", "[0.1,0.1,0.1]", 1.0f));
    room.hands(R"({"right":{"grip":1}})");
    room.frames(2);
    REQUIRE(room.held("rightHand") == room.find("box"));
    std::array<float, 62> numbers{};
    for (const float bad : {std::numeric_limits<float>::quiet_NaN(), -1e30f, 1e30f}) {
        CAPTURE(bad);
        numbers.fill(bad);
        room.world().get<XRGrabber>(room.find("rightHand"))->memory.assign(numbers.data(), numbers.size());
        room.frames(3);
        CHECK(std::isfinite(room.where("box").x + room.where("box").y + room.where("box").z));
    }
    room.hands(R"({"right":{"grip":0}})");
    room.frames(3);
    CHECK(std::isfinite(room.where("box").x + room.where("box").y + room.where("box").z));
}
