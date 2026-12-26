// What visionOS's ARKit and spatial events become in the engine (xr/xr_vision.h), with made-up values in their place:
// the hand's joints, the system's pinch, planes, the light probe and the world anchors.
#include <doctest.h>

#include <cmath>
#include <limits>
#include <string>
#include <vector>

#include "fa/platform/xr_hands.h"
#include "xr/xr_vision.h"

using namespace fa;
namespace vision = fa::xr::vision;
using Phase = vision::PinchEvent::Phase;

namespace {

bool close(float a, float b, float within = 1e-4f) { return std::abs(a - b) < within; }
bool close(Vec3 a, Vec3 b, float within = 1e-4f) {
    return close(a.x, b.x, within) && close(a.y, b.y, within) && close(a.z, b.z, within);
}

// An open hand lying palm down, fingers towards -Z, its wrist at the anchor.
vision::RawHand flat_hand(xr::Hand side, Vec3 wrist) {
    const float mirror = side == xr::Hand::Right ? 1.0f : -1.0f;
    vision::RawHand raw;
    raw.present = true;
    raw.originFromAnchor = Mat4::translate(wrist);
    const auto at = [&raw](int joint) -> Vec3& { return raw.joints[static_cast<std::size_t>(joint)]; };
    for (int i = 0; i < 4; ++i)
        at(vision::kArkitThumbKnuckle + i) = {(-0.03f - 0.015f * i) * mirror, 0, -0.03f - 0.02f * i};
    for (int f = 0; f < 4; ++f) {
        const float x = (-0.022f + 0.019f * f) * mirror;
        const float z[5] = {-0.02f, -0.09f, -0.13f, -0.155f, -0.177f};
        for (int i = 0; i < 5; ++i) at(vision::kArkitIndexMetacarpal + f * 5 + i) = {x, 0, z[i]};
    }
    return raw;
}

const xr::Joint& joint(const xr::HandJoints& hand, int i) { return hand.joints[static_cast<std::size_t>(i)]; }

vision::PinchEvent pinch(std::uint64_t id, Phase phase, int chirality, Vec3 fingers) {
    vision::PinchEvent e;
    e.id = id;
    e.phase = phase;
    e.chirality = chirality;
    e.hasRay = e.hasPose = true;
    e.rayOrigin = {0, 1.6f, 0};
    e.rayDirection = {0, 0, -1};
    e.position = fingers;
    return e;
}

xr::Pose head_at(Vec3 position) {
    xr::Pose head;
    head.position = position;
    head.positionValid = head.orientationValid = head.tracked = true;
    return head;
}

struct Frames {
    vision::Hands hands;
    std::array<vision::RawHand, 2> raw{};
    std::array<vision::RawController, 2> held{};
    Vec3 centre{};
    std::array<xr::HandState, 2> next(const std::vector<vision::PinchEvent>& events = {}) {
        hands.push(events);
        return hands.frame(raw, held, head_at(Vec3{0, 1.6f, 0}), centre);
    }
};

constexpr u8 kPressed = xr::kPinchSystem | xr::kPinchHeld | xr::kPinchRay;
constexpr u8 kReleased = xr::kPinchSystem | xr::kPinchRay;

}  // namespace

TEST_CASE("vision: ARKit's skeleton fills the 26 joints of every headset, in the engine's order and axes") {
    for (const xr::Hand side : {xr::Hand::Left, xr::Hand::Right}) {
        CAPTURE(static_cast<int>(side));
        const vision::RawHand raw = flat_hand(side, {0.2f, 1.0f, -0.3f});
        const xr::HandJoints hand = vision::hand_joints(raw, side, {});
        REQUIRE(hand.active);
        const Vec3 wrist{0.2f, 1.0f, -0.3f};
        CHECK(close(joint(hand, xr::kWrist).position, wrist));
        CHECK(close(joint(hand, xr::kThumbTip).position, wrist + raw.joints[4]));
        CHECK(close(joint(hand, xr::kIndexProximal).position, wrist + raw.joints[6]));
        CHECK(close(joint(hand, xr::kIndexTip).position, wrist + raw.joints[9]));
        const int little = xr::finger_first_joint(4) + 4;
        CHECK(close(joint(hand, little).position, wrist + raw.joints[24]));
        // No palm in ARKit: the middle of the middle finger's first bone.
        CHECK(close(joint(hand, xr::kPalm).position, wrist + (raw.joints[10] + raw.joints[11]) * 0.5f));
        for (int i = 0; i < xr::kHandJoints; ++i) {
            CAPTURE(i);
            CHECK(joint(hand, i).radius > 0.005f);
            CHECK(joint(hand, i).radius < 0.03f);
        }
        // +Y out of the back of either hand, -Z along the bones.
        CHECK(close(joint(hand, xr::kPalm).orientation.rotate({0, 1, 0}), Vec3{0, 1, 0}));
        CHECK(close(joint(hand, xr::kPalm).orientation.rotate({0, 0, -1}), Vec3{0, 0, -1}));
        CHECK(close(joint(hand, xr::kIndexTip).orientation.rotate({0, 0, -1}), Vec3{0, 0, -1}));
        // And so the derivations every provider shares work on them.
        CHECK(xr::grab_strength(hand) == 0.0f);
        CHECK(xr::pinch_strength(hand, 1) == 0.0f);
        CHECK(close(xr::hand_aim(hand).orientation.rotate({0, 0, -1}), Vec3{0, 0, -1}));
    }
}

TEST_CASE("vision: joints are placed by the anchor's transform, from the centre of the session") {
    vision::RawHand raw = flat_hand(xr::Hand::Right, {});
    raw.originFromAnchor = Mat4::translate(Vec3{1, 1, 1}) * Mat4::from_quat(Quat::axis_angle_deg({0, 1, 0}, 90));
    const xr::HandJoints hand = vision::hand_joints(raw, xr::Hand::Right, {1, 0, 1});
    REQUIRE(hand.active);
    CHECK(close(joint(hand, xr::kWrist).position, Vec3{0, 1, 0}));
    CHECK(close(joint(hand, xr::kPalm).orientation.rotate({0, 0, -1}), Vec3{-1, 0, 0}));
    CHECK(close(joint(hand, xr::kPalm).orientation.rotate({0, 1, 0}), Vec3{0, 1, 0}));

    raw.present = false;
    CHECK_FALSE(vision::hand_joints(raw, xr::Hand::Right, {}).active);
    raw.present = true;
    raw.joints[7].x = std::numeric_limits<float>::quiet_NaN();
    CHECK_FALSE(vision::hand_joints(raw, xr::Hand::Right, {}).active);
}

TEST_CASE("vision: the system's pinch presses, drags the ray by the hand's movement and releases") {
    Frames f;
    f.raw[1] = flat_hand(xr::Hand::Right, {0.2f, 1.0f, -0.3f});
    auto hands = f.next();
    CHECK(hands[0].source == xr::HandSource::None);
    REQUIRE(hands[1].source == xr::HandSource::Hand);
    CHECK(hands[1].pinch == xr::kPinchSystem);  // no ray before a pinch
    CHECK_FALSE(hands[1].aim.pose.positionValid);

    hands = f.next({pinch(7, Phase::Active, 2, {0.2f, 1.0f, -0.4f})});
    CHECK(hands[1].pinch == kPressed);
    CHECK(close(hands[1].aim.pose.position, Vec3{0, 1.6f, 0}));
    CHECK(close(hands[1].aim.pose.orientation.rotate({0, 0, -1}), Vec3{0, 0, -1}));
    CHECK_FALSE(hands[1].grip.pose.positionValid);  // complete_hand makes it from the palm

    // The ray stays the one the pinch began with, moved as far as the fingers.
    vision::PinchEvent later = pinch(7, Phase::Active, 2, {0.3f, 1.1f, -0.4f});
    later.rayDirection = {1, 0, 0};
    hands = f.next({later});
    CHECK(close(hands[1].aim.pose.position, Vec3{0.1f, 1.7f, 0}));
    CHECK(close(hands[1].aim.pose.orientation.rotate({0, 0, -1}), Vec3{0, 0, -1}));
    hands = f.next();
    CHECK(hands[1].pinch == kPressed);  // nothing new: still held

    // The pinch ends outside whatever it pressed: the ray of that frame is where the hand has taken it.
    hands = f.next({pinch(7, Phase::Ended, 2, {0.9f, 1.1f, -0.4f})});
    CHECK(hands[1].pinch == kReleased);
    CHECK(close(hands[1].aim.pose.position, Vec3{0.7f, 1.7f, 0}));
    hands = f.next();
    CHECK(hands[1].pinch == xr::kPinchSystem);
}

TEST_CASE("vision: a pinch between two frames is held for one, and a cancelled one leaves no ray") {
    Frames f;
    auto hands = f.next({pinch(1, Phase::Active, 1, {}), pinch(1, Phase::Ended, 1, {})});
    CHECK(hands[0].pinch == kPressed);
    CHECK(f.next()[0].pinch == kReleased);
    CHECK(f.next()[0].source == xr::HandSource::None);  // no joints: nothing of this hand is left

    // Only the end was told of (a tap): still a press and a release.
    hands = f.next({pinch(2, Phase::Ended, 1, {})});
    CHECK(hands[0].pinch == kPressed);
    CHECK(f.next()[0].pinch == kReleased);
    f.next();

    CHECK(f.next({pinch(3, Phase::Active, 1, {})})[0].pinch == kPressed);
    hands = f.next({pinch(3, Phase::Cancelled, 1, {})});
    CHECK(hands[0].pinch == xr::kPinchSystem);  // released with no ray: nothing is clicked
    CHECK(f.next()[0].source == xr::HandSource::None);
    CHECK(f.next({pinch(4, Phase::Cancelled, 1, {})})[0].source == xr::HandSource::None);
}

TEST_CASE("vision: two pinches are two hands, sided by the system or by the head, and a third is not taken") {
    Frames f;
    auto hands = f.next({pinch(1, Phase::Active, 0, {0.3f, 1, -0.3f}), pinch(2, Phase::Active, 0, {-0.3f, 1, -0.3f})});
    CHECK(hands[0].pinch == kPressed);
    CHECK(hands[1].pinch == kPressed);
    CHECK(close(hands[0].grip.pose.position, Vec3{-0.3f, 1, -0.3f}));
    CHECK(close(hands[1].grip.pose.position, Vec3{0.3f, 1, -0.3f}));
    hands = f.next({pinch(3, Phase::Active, 2, {0.5f, 1, -0.3f}), pinch(3, Phase::Ended, 2, {0.5f, 1, -0.3f})});
    CHECK(close(hands[1].grip.pose.position, Vec3{0.3f, 1, -0.3f}));
    hands = f.next({pinch(1, Phase::Ended, 0, {0.3f, 1, -0.3f})});
    CHECK(hands[1].pinch == kReleased);
    CHECK(hands[0].pinch == kPressed);

    // A new pinch of a hand that is just letting go waits a frame for its turn.
    f.hands.reset();
    CHECK(f.next({pinch(5, Phase::Active, 2, {})})[1].pinch == kPressed);
    hands = f.next({pinch(5, Phase::Ended, 2, {}), pinch(6, Phase::Active, 2, {})});
    CHECK(hands[1].pinch == kReleased);
    CHECK(f.next()[1].pinch == kPressed);
}

TEST_CASE("vision: with no joints the pinching fingers hold, and joints lost in a drag move nothing") {
    Frames f;  // the player did not allow hand tracking
    auto hands = f.next({pinch(1, Phase::Active, 2, {0.2f, 1.0f, -0.4f})});
    REQUIRE(hands[1].source == xr::HandSource::Hand);
    CHECK_FALSE(hands[1].joints.active);
    CHECK(close(hands[1].grip.pose.position, Vec3{0.2f, 1.0f, -0.4f}));
    hands = f.next({pinch(1, Phase::Active, 2, {0.3f, 1.0f, -0.4f})});
    CHECK(close(hands[1].grip.pose.position, Vec3{0.3f, 1.0f, -0.4f}));
    f.next({pinch(1, Phase::Ended, 2, {})});
    f.next();

    f.raw[1] = flat_hand(xr::Hand::Right, {0.2f, 0.9f, -0.3f});
    hands = f.next({pinch(2, Phase::Active, 2, {0.2f, 1.0f, -0.4f})});
    xr::HandState seen = hands[1];
    xr::HandGestures gestures;
    xr::complete_hand(seen, xr::Hand::Right, true, gestures);
    REQUIRE(seen.grip.pose.positionValid);
    f.raw[1] = {};
    hands = f.next();
    CHECK(close(hands[1].grip.pose.position, seen.grip.pose.position));
    hands = f.next({pinch(2, Phase::Active, 2, {0.25f, 1.0f, -0.4f})});
    CHECK(close(hands[1].grip.pose.position, seen.grip.pose.position + Vec3{0.05f, 0, 0}));

    // A direct touch the system gives no ray for holds where it is and points at nothing.
    Frames direct;
    vision::PinchEvent touch = pinch(9, Phase::Active, 1, {0, 1, -0.2f});
    touch.hasRay = false;
    CHECK(direct.next({touch})[0].pinch == (xr::kPinchSystem | xr::kPinchHeld));
}

TEST_CASE("vision: a spatial controller is a controller, and its hand pinches nothing") {
    Frames f;
    f.centre = {1, 0, 0};
    f.held[0].present = true;
    f.held[0].originFromGrip = Mat4::translate(Vec3{1, 1, 0});
    f.held[0].originFromAim = Mat4::translate(Vec3{1, 1, -0.1f});
    f.held[0].controls.trigger = 0.7f;
    f.raw[0] = flat_hand(xr::Hand::Left, {});
    const auto hands = f.next({pinch(1, Phase::Active, 1, {})});
    CHECK(hands[0].source == xr::HandSource::Controller);
    CHECK(hands[0].pinch == 0);
    CHECK_FALSE(hands[0].joints.active);
    CHECK(close(hands[0].grip.pose.position, Vec3{0, 1, 0}));
    CHECK(close(hands[0].aim.pose.position, Vec3{0, 1, -0.1f}));
    CHECK(hands[0].controls.trigger == 0.7f);
}

TEST_CASE("vision: only the system's pinch presses; the joints say how near it is and no more") {
    Frames f;
    f.raw[1] = flat_hand(xr::Hand::Right, {});
    f.raw[1].joints[4] = f.raw[1].joints[9];  // thumb tip on index tip
    xr::HandState hand = f.next()[1];
    REQUIRE(xr::pinch_strength(hand.joints, 1) == 1.0f);
    xr::HandGestures gestures;
    xr::complete_hand(hand, xr::Hand::Right, true, gestures);
    CHECK(hand.controls.trigger < 0.4f);  // under what presses and what keeps a panel pressed
    CHECK(hand.controls.trigger > 0.3f);
    CHECK(hand.grip.pose.positionValid);
    CHECK(hand.aim.pose.positionValid);  // XRTracked has an aim between pinches

    hand = f.next({pinch(1, Phase::Active, 2, {})})[1];
    xr::complete_hand(hand, xr::Hand::Right, true, gestures);
    CHECK(hand.controls.trigger == 1.0f);
    CHECK(hand.controls.down(xr::Button::TriggerTouch));
    CHECK(close(hand.aim.pose.position, Vec3{0, 1.6f, 0}));  // the event's ray, not the joints'
}

TEST_CASE("vision: events pushed faster than they are read cancel every pinch") {
    vision::PinchQueue queue;
    queue.push(pinch(1, Phase::Active, 1, {0, 0, 0}));
    queue.push(pinch(1, Phase::Active, 1, {1, 0, 0}));
    vision::PinchEvent bare = pinch(1, Phase::Active, 1, {2, 0, 0});
    bare.hasRay = bare.hasPose = false;
    queue.push(bare);
    auto taken = queue.take();
    REQUIRE(taken.size() == 2);  // where it began, and the newest one with the ray and the pose it lacked
    CHECK(taken[0].position.x == 0);
    CHECK(taken[1].position.x == 1);
    CHECK(taken[1].hasRay);
    CHECK(taken[1].hasPose);
    CHECK(queue.take().empty());

    for (std::uint64_t i = 0; i < 2000; ++i) queue.push(pinch(i + 10, Phase::Active, 1, {}));
    taken = queue.take();
    REQUIRE_FALSE(taken.empty());
    CHECK(taken.size() <= 300);
    CHECK(taken.front().phase == Phase::Cancelled);

    Frames f;
    CHECK(f.next({pinch(1, Phase::Active, 1, {})})[0].pinch == kPressed);
    CHECK(f.next({taken.front()})[0].pinch == xr::kPinchSystem);
}

TEST_CASE("vision: a pinch that began and moved between two frames drags from where it began") {
    vision::PinchQueue queue;
    queue.push(pinch(1, Phase::Active, 2, {0, 0, 0}));
    queue.push(pinch(1, Phase::Active, 2, {0.1f, 0, 0}));
    queue.push(pinch(1, Phase::Active, 2, {0.3f, 0, 0}));
    Frames still, moved;
    const Vec3 from = still.next({pinch(1, Phase::Active, 2, {0, 0, 0})})[1].aim.pose.position;
    const Vec3 to = moved.next(queue.take())[1].aim.pose.position;
    CHECK(close(to - from, Vec3{0.3f, 0, 0}));
}

TEST_CASE("vision: a pinch cut by a pause is let go when the game goes on") {
    Frames f;
    CHECK(f.next({pinch(1, Phase::Active, 2, {})})[1].pinch == kPressed);
    f.hands.let_go();
    const xr::HandState hand = f.next({})[1];
    CHECK(hand.source == xr::HandSource::Hand);
    CHECK(hand.pinch == xr::kPinchSystem);  // no ray: nothing is clicked
    CHECK(f.next({})[1].source == xr::HandSource::None);
}

TEST_CASE("vision: what the system still says of a pinch that a pause cut does not click") {
    Frames f;
    f.next({pinch(1, Phase::Active, 2, {})});
    f.hands.let_go();
    // Its end comes with the first frame after the pause, with the ray it began with.
    CHECK(f.next({pinch(1, Phase::Active, 2, {}), pinch(1, Phase::Ended, 2, {})})[1].pinch == xr::kPinchSystem);
    CHECK(f.next({})[1].source == xr::HandSource::None);

    // Or frames later: it is not a new pinch.
    f.next({pinch(2, Phase::Active, 2, {})});
    f.hands.let_go();
    f.next({});
    CHECK(f.next({pinch(2, Phase::Active, 2, {})})[1].source == xr::HandSource::None);
    CHECK(f.next({pinch(2, Phase::Ended, 2, {})})[1].source == xr::HandSource::None);
    CHECK(f.next({pinch(3, Phase::Active, 2, {})})[1].pinch == kPressed);
    f.next({pinch(3, Phase::Ended, 2, {})});
    f.next({});
    CHECK(f.next({pinch(2, Phase::Active, 2, {})})[1].pinch == kPressed);  // it ended: the number may come again
}

TEST_CASE("vision: the hand that holds a controller is not the one pinching") {
    Frames f;
    f.held[1].present = true;
    vision::PinchEvent e = pinch(1, Phase::Active, 0, {0.3f, 0, -0.4f});  // on the right, hand unknown
    const auto hands = f.next({e});
    CHECK(hands[0].pinch == kPressed);
    CHECK(hands[1].source == xr::HandSource::Controller);
}

TEST_CASE("vision: a plane is a piece with its normal as +Y and its outline as the polygon") {
    vision::RawPlane plane;
    plane.id = "plane-1";
    plane.label = real_room::Label::Floor;
    plane.originFromAnchor = Mat4::translate(Vec3{1, 0, -2});
    // A 2 x 1 floor around (0.5, 0, 0) of its anchor, in two triangles wound to face down.
    plane.vertices = {{-0.5f, 0, -0.5f}, {1.5f, 0, -0.5f}, {1.5f, 0, 0.5f}, {-0.5f, 0, 0.5f}};
    plane.indices = {0, 1, 2, 0, 2, 3};
    plane.anchorFromExtent = Mat4::translate(Vec3{0.5f, 0, 0});
    real_room::Piece p = vision::plane_piece(plane);
    CHECK(p.label == real_room::Label::Floor);
    CHECK(close(p.position, Vec3{1.5f, 0, -2}));
    CHECK(close(p.orientation.rotate({0, 1, 0}), Vec3{0, 1, 0}));  // a floor faces up whatever the winding
    CHECK(close(p.size, Vec3{2, 0, 1}));
    REQUIRE(p.polygon.size() == 4);
    float area = 0;
    for (std::size_t i = 0; i < 4; ++i) area += cross(p.polygon[i], p.polygon[(i + 1) % 4]);
    CHECK(close(area * 0.5f, -2.0f));  // counter-clockwise seen from above

    // A wall with no triangles: its rectangle, the extent's z the normal.
    plane = {};
    plane.id = "plane-2";
    plane.label = real_room::Label::Wall;
    plane.originFromAnchor = Mat4::translate(Vec3{0, 1, -3});
    plane.width = 4;
    plane.height = 2;
    p = vision::plane_piece(plane);
    CHECK(close(p.orientation.rotate({0, 1, 0}), Vec3{0, 0, 1}));
    CHECK(close(p.size, Vec3{4, 0, 2}));
    CHECK(p.polygon.size() == 4);
    const std::vector<real_room::Piece> kept = real_room::sanitize({p});
    CHECK(kept.size() == 1);
}

TEST_CASE("vision: the pieces ARKit tells of make the room, from the centre of the session") {
    vision::RoomStore store;
    CHECK_FALSE(store.room({}));
    store.looked();
    store.publish();
    REQUIRE(store.room({}));
    CHECK(store.room({})->pieces.empty());  // looked, and there is nothing

    vision::RawMesh mesh;
    mesh.id = "scan-1";
    mesh.originFromAnchor = Mat4::translate(Vec3{2, 0, 0});
    mesh.vertices = {{0, 0, 0}, {1, 0, 0}, {0, 0, -1}};
    mesh.indices = {0, 1, 2};
    store.put(vision::mesh_piece(mesh));
    store.publish();
    const real_room::RoomPtr room = store.room({});
    REQUIRE(room->pieces.size() == 1);
    CHECK(room->pieces[0]->label == real_room::Label::Mesh);
    CHECK(room->pieces[0]->indices.size() == 3);
    CHECK(close(room->pieces[0]->position, Vec3{2, 0, 0}));
    store.publish();
    CHECK(store.room({}) == room);  // nothing changed: the same pointer

    const real_room::RoomPtr moved = store.room({2, 0, 0});
    CHECK(close(moved->pieces[0]->position, Vec3{}));
    CHECK(store.room({2, 0, 0}) == moved);
    store.remove("scan-1");
    store.publish();
    CHECK(store.room({})->pieces.empty());
    store.clear();
    CHECK_FALSE(store.room({}));
}

TEST_CASE("vision: the light of an environment cube") {
    constexpr int kSide = 8;
    std::vector<float> cube(kSide * kSide * 6 * 4, 0.25f);
    real_light::Estimate light = vision::light_from_cube(kSide, cube, {});
    REQUIRE(light.valid);
    CHECK(close(light.ambient, Vec3{0.25f, 0.25f, 0.25f}, 1e-3f));
    CHECK_FALSE(light.hasMain);

    // A lamp overhead: the middle of the +Y face.
    for (int row = 3; row < 5; ++row)
        for (int col = 3; col < 5; ++col)
            for (int c = 0; c < 3; ++c) cube[static_cast<std::size_t>(((2 * kSide + row) * kSide + col) * 4 + c)] = 20;
    light = vision::light_from_cube(kSide, cube, {});
    REQUIRE(light.hasMain);
    CHECK(close(light.toMain, Vec3{0, 1, 0}, 1e-3f));
    CHECK(light.mainColor.x > 0.5f);
    CHECK(light.ambient.x > 0.25f);
    // The probe turned on its side.
    light = vision::light_from_cube(kSide, cube, Quat::axis_angle_deg({0, 0, 1}, 90));
    CHECK(close(light.toMain, Vec3{-1, 0, 0}, 1e-3f));

    CHECK_FALSE(vision::light_from_cube(kSide + 1, cube, {}).valid);
    CHECK_FALSE(vision::light_from_cube(0, {}, {}).valid);
    CHECK_FALSE(vision::light_from_cube(100000, cube, {}).valid);
}

namespace {

struct FakeAnchors final : vision::AnchorPlatform {
    std::vector<std::string> calls;
    std::uint32_t last = 0;
    Mat4 added;
    void add(std::uint32_t serial, const Mat4& at) override {
        last = serial;
        added = at;
        calls.push_back("add");
    }
    void list(std::uint32_t serial) override {
        last = serial;
        calls.push_back("list");
    }
    void remove(std::uint32_t, const std::string& id) override { calls.push_back("remove " + id); }
};

vision::AnchorEvent answer(vision::AnchorEvent::Kind kind, std::uint32_t serial, const std::string& id, Vec3 at = {}) {
    vision::AnchorEvent e;
    e.kind = kind;
    e.serial = serial;
    e.ok = e.tracked = true;
    e.id = id;
    e.originFromAnchor = Mat4::translate(at);
    return e;
}

anchors::Request ask(anchors::Request::Kind kind, const std::string& name, const std::string& id = {}) {
    anchors::Request r;
    r.kind = kind;
    r.name = name;
    r.id = id;
    return r;
}

std::uint32_t answered(const vision::Anchors& anchors, const std::string& name, anchors::Answer what) {
    const anchors::SetPtr set = anchors.set();
    const anchors::Anchor* a = set ? set->find(name) : nullptr;
    return a ? a->answers[static_cast<std::size_t>(what)] : 0;
}

}  // namespace

TEST_CASE("vision: an anchor is made, saved, loaded and removed through ARKit's world anchors") {
    using Kind = anchors::Request::Kind;
    using Event = vision::AnchorEvent::Kind;
    FakeAnchors arkit;
    vision::Anchors anchors;
    const Vec3 centre{1, 0, 0};
    anchors::Request make = ask(Kind::Create, "door");
    make.position = {0, 1, -2};
    anchors.apply(make, arkit, centre);
    CHECK(arkit.calls == std::vector<std::string>{"add"});
    CHECK(close(arkit.added.transform_point({}), Vec3{1, 1, -2}));
    CHECK(anchors.set()->find("door")->state == anchors::State::Pending);
    anchors.apply(ask(Kind::Save, "door"), arkit, centre);  // too early
    CHECK(answered(anchors, "door", anchors::Answer::Failed) > 0);

    anchors.event(answer(Event::Added, arkit.last, "uuid-1", {1, 1, -2}), arkit, centre);
    CHECK(anchors.set()->find("door")->state == anchors::State::Tracked);
    CHECK(close(anchors.set()->find("door")->position, Vec3{0, 1, -2}));
    CHECK(answered(anchors, "door", anchors::Answer::Found) > 0);
    anchors.event(answer(Event::Updated, 0, "uuid-1", {1, 1.5f, -2}), arkit, centre);
    CHECK(close(anchors.set()->find("door")->position, Vec3{0, 1.5f, -2}));
    anchors.event(answer(Event::Gone, 0, "uuid-1"), arkit, centre);
    CHECK(anchors.set()->find("door")->state == anchors::State::Lost);
    CHECK(close(anchors.set()->find("door")->position, Vec3{0, 1.5f, -2}));
    anchors.event(answer(Event::Updated, 0, "uuid-1", {1, 1, -2}), arkit, centre);
    anchors.apply(ask(Kind::Save, "door"), arkit, centre);
    CHECK(anchors.set()->find("door")->saved == "uuid-1");
    CHECK(answered(anchors, "door", anchors::Answer::Saved) > 0);

    // Another one, never saved, goes with the session; the saved one stays in the headset.
    anchors.apply(ask(Kind::Create, "lamp"), arkit, centre);
    anchors.event(answer(Event::Added, arkit.last, "uuid-2"), arkit, centre);
    arkit.calls.clear();
    anchors.end(arkit);
    CHECK(arkit.calls == std::vector<std::string>{"remove uuid-2"});
    CHECK_FALSE(anchors.set());

    // The next session loads it by the id the save data kept.
    anchors.apply(ask(Kind::Load, "door", "uuid-1"), arkit, centre);
    const std::uint32_t listing = arkit.last;
    anchors.event(answer(Event::Updated, 0, "uuid-1", {1, 1, -2}), arkit, centre);
    vision::AnchorEvent listed = answer(Event::Listed, listing, "");
    listed.ids = {"uuid-1"};
    anchors.event(listed, arkit, centre);
    CHECK(anchors.set()->find("door")->state == anchors::State::Tracked);
    CHECK(anchors.set()->find("door")->saved == "uuid-1");
    CHECK(answered(anchors, "door", anchors::Answer::Found) > 0);

    // One the headset knows but has not placed yet is found once it has.
    anchors.apply(ask(Kind::Load, "bed", "uuid-3"), arkit, centre);
    listed.serial = arkit.last;
    listed.ids = {"uuid-3"};
    anchors.event(listed, arkit, centre);
    CHECK(anchors.set()->find("bed")->state == anchors::State::Pending);
    anchors.event(answer(Event::Updated, 0, "uuid-3", {1, 0, 0}), arkit, centre);
    CHECK(anchors.set()->find("bed")->state == anchors::State::Tracked);
    CHECK(answered(anchors, "bed", anchors::Answer::Found) > 0);

    anchors.apply(ask(Kind::Load, "gone", "uuid-4"), arkit, centre);
    listed.serial = arkit.last;
    anchors.event(listed, arkit, centre);
    CHECK(anchors.set()->find("gone")->state == anchors::State::NotFound);
    anchors.apply(ask(Kind::Load, "never", ""), arkit, centre);
    CHECK(answered(anchors, "never", anchors::Answer::NotFound) > 0);

    arkit.calls.clear();
    anchors.apply(ask(Kind::Remove, "door", "uuid-1"), arkit, centre);
    CHECK(arkit.calls == std::vector<std::string>{"remove uuid-1"});
    CHECK_FALSE(anchors.set()->find("door"));
    REQUIRE_FALSE(anchors.set()->replies.empty());
    CHECK(anchors.set()->replies.back().removed);
    // One saved in an earlier session and not loaded is removed by its id.
    arkit.calls.clear();
    anchors.apply(ask(Kind::Remove, "old", "uuid-9"), arkit, centre);
    CHECK(arkit.calls == std::vector<std::string>{"remove uuid-9"});
}

TEST_CASE("vision: a saved anchor that is not placed in a while is not found, and found if it is placed later") {
    using Event = vision::AnchorEvent::Kind;
    FakeAnchors arkit;
    vision::Anchors anchors;
    anchors.apply(ask(anchors::Request::Kind::Load, "door", "uuid-1"), arkit, {});
    vision::AnchorEvent listed = answer(Event::Listed, arkit.last, "");
    listed.ids = {"uuid-1"};
    anchors.event(listed, arkit, {});
    i64 now = 5'000'000'000;
    const auto play = [&](i64 time) {  // the game runs for this long, ten frames a second
        for (i64 passed = 0; passed < time; passed += 100'000'000) anchors.tick(now += 100'000'000);
    };
    anchors.tick(now);
    vision::AnchorEvent untracked = answer(Event::Updated, 0, "uuid-1");
    untracked.tracked = false;
    anchors.event(untracked, arkit, {});
    play(vision::Anchors::kLoadWait / 2);
    now += 5 * vision::Anchors::kLoadWait;  // the headset is off the head: nothing can be found meanwhile
    play(vision::Anchors::kLoadWait / 2 - 1'000'000'000);
    CHECK(anchors.set()->find("door")->state == anchors::State::Pending);
    play(1'000'000'000);
    CHECK(anchors.set()->find("door")->state == anchors::State::NotFound);
    const auto said = answered(anchors, "door", anchors::Answer::NotFound);
    CHECK(said > 0);
    play(2 * vision::Anchors::kLoadWait);
    CHECK(answered(anchors, "door", anchors::Answer::NotFound) == said);  // said once
    anchors.event(answer(Event::Updated, 0, "uuid-1", {1, 1, -2}), arkit, {});
    CHECK(anchors.set()->find("door")->state == anchors::State::Tracked);
    CHECK(answered(anchors, "door", anchors::Answer::Found) > said);
}

TEST_CASE("vision: an anchor replaced or refused before ARKit answers leaves nothing behind") {
    using Kind = anchors::Request::Kind;
    using Event = vision::AnchorEvent::Kind;
    FakeAnchors arkit;
    vision::Anchors anchors;
    anchors.apply(ask(Kind::Create, "a"), arkit, {});
    const std::uint32_t first = arkit.last;
    anchors.apply(ask(Kind::Create, "a"), arkit, {});
    const std::uint32_t second = arkit.last;
    arkit.calls.clear();
    anchors.event(answer(Event::Added, first, "old"), arkit, {});
    CHECK(arkit.calls == std::vector<std::string>{"remove old"});
    CHECK(anchors.set()->find("a")->state == anchors::State::Pending);
    anchors.apply(ask(Kind::Remove, "a"), arkit, {});
    arkit.calls.clear();
    anchors.event(answer(Event::Added, second, "new"), arkit, {});
    CHECK(arkit.calls == std::vector<std::string>{"remove new"});
    CHECK_FALSE(anchors.set()->find("a"));

    anchors.apply(ask(Kind::Create, "b"), arkit, {});
    vision::AnchorEvent no = answer(Event::Added, arkit.last, "");
    no.ok = false;
    no.error = "too many anchors in this place";
    anchors.event(no, arkit, {});
    CHECK(anchors.set()->find("b")->state == anchors::State::Failed);
    CHECK(anchors.set()->find("b")->error == "too many anchors in this place");

    anchors.deny(ask(Kind::Create, "c"), "the player did not allow anchors");
    CHECK(anchors.set()->find("c")->state == anchors::State::Failed);
}
