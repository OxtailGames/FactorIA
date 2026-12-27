// A headset that has its own pinch (visionOS's look and pinch) through the game: no ray and no hover before it, and
// what it presses and takes while it is held (HandState::pinch, fa/platform/xr_types.h).
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/ui/ui.h"
#include "fa/runtime/input_recorder.h"
#include "../src/xr_play.h"
#include "xr_interaction_room.h"

using namespace xrtest;

namespace {

constexpr u8 kIdle = xr::kPinchSystem, kHeld = xr::kPinchSystem | xr::kPinchHeld | xr::kPinchRay,
             kLet = xr::kPinchSystem | xr::kPinchRay;

// The right hand at `at`, aiming straight ahead (-Z), with what the system says of its pinch.
void right_hand(Room& room, Vec3 at, u8 pinch) {
    xr::Tracking t;
    t.state = xr::SessionState::Focused;
    t.floorOrigin = true;
    t.head.position = {0, 1.6f, 0};
    t.head.positionValid = t.head.orientationValid = t.head.tracked = true;
    xr::HandState& hand = t.hands[1];
    hand.source = xr::HandSource::Hand;
    hand.pinch = pinch;
    hand.grip.pose.position = at;
    hand.grip.pose.positionValid = hand.grip.pose.orientationValid = hand.grip.pose.tracked = true;
    hand.aim.pose = hand.grip.pose;
    hand.controls.trigger = (pinch & xr::kPinchHeld) != 0 ? 1.0f : 0.0f;
    std::vector<std::string> problems;
    room.engine.apply_input_entry(Json{{"xr", xr_tracking_to_json(t)}}, problems, 0);
    REQUIRE_MESSAGE(problems.empty(), problems.front());
    room.frames(4);
}

}  // namespace

TEST_CASE("xr vision: a hand takes from afar only while it pinches, and hovers nothing before") {
    Room room(box("crate", "[0.2,1.2,-1.5]", "[0.1,0.1,0.1]", 1.0f), kPlayer, {}, false);
    right_hand(room, {0.2f, 1.2f, -0.2f}, kIdle);
    CHECK(room.get<XRGrabber>("rightHand").hovered == kNullEntity);
    right_hand(room, {0.2f, 1.2f, -0.2f}, kHeld);
    CHECK(room.held("rightHand") == room.find("crate"));
    right_hand(room, {0.2f, 1.2f, -0.2f}, kIdle);  // cancelled: no ray, nothing held
    CHECK(room.held("rightHand") == kNullEntity);

    // The same hand of a system without one hovers what it points at.
    Room plain(box("crate", "[0.2,1.2,-1.5]", "[0.1,0.1,0.1]", 1.0f), kPlayer, {}, false);
    right_hand(plain, {0.2f, 1.2f, -0.2f}, 0);
    CHECK(plain.get<XRGrabber>("rightHand").hovered == plain.find("crate"));
}

TEST_CASE("xr vision: without joints the finger that touches is where the pinch is, not at the eyes") {
    xr::Tracking t;
    xr::HandState& hand = t.hands[1];
    hand.source = xr::HandSource::Hand;
    hand.grip.pose = {{0.2f, 1.0f, -0.3f}, {}, true, true, true};
    hand.aim.pose = {{0, 1.6f, 0}, {}, true, true, true};
    xr::Pose finger;
    hand.pinch = kHeld;
    REQUIRE(xr_tracked_pose(t, XrTrack::RightHand, XrPoint::Poke, finger));
    CHECK(finger.position == hand.grip.pose.position);
    hand.pinch = 0;  // a hand of any other system aims from itself
    REQUIRE(xr_tracked_pose(t, XrTrack::RightHand, XrPoint::Poke, finger));
    CHECK(finger.position == hand.aim.pose.position);
}

TEST_CASE("xr vision: a pinch presses a panel of the world, a cancelled one clicks nothing") {
    const std::string panel =
        R"({"id":"sign","components":{"Transform":{"position":[0.2,1.2,-0.8]},"WorldCanvas":{"size":[0.3,0.2]}},
            "children":[{"id":"signToggle","components":{"Toggle":{"anchor":[0.5,0.5],"label":"On","size":[240,120]}}}]})";
    Room room(panel, kPlayer, {}, false);
    const Vec3 at{0.2f, 1.2f, -0.2f};
    right_hand(room, at, kIdle);
    CHECK_FALSE(room.get<Toggle>("signToggle").hovered);
    Room plain(panel, kPlayer, {}, false);
    right_hand(plain, at, 0);
    CHECK(plain.get<Toggle>("signToggle").hovered);
    right_hand(room, at, kHeld);
    CHECK(room.engine.ui()->canvas_pressed("right") == room.find("sign"));
    right_hand(room, at, kIdle);
    CHECK_FALSE(room.get<Toggle>("signToggle").value);
    right_hand(room, at, kHeld);
    right_hand(room, at, kLet);
    CHECK(room.get<Toggle>("signToggle").value);
}
