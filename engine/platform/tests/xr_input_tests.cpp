// Controllers, hands and gaze against the simulated runtime, which refuses a suggested binding the way a real one does
// (its own table of what each interaction profile has) and writes down every call the specification does not allow.
#include "fa/platform/xr.h"

#include <doctest.h>

#include <array>
#include <cmath>
#include <string>
#include <vector>

#include "fa/platform/input.h"
#include "fa/platform/xr_hands.h"

using namespace fa;

namespace {

// 26 joints of a right hand whose fingers point to -Z, wrist at the origin.
std::vector<float> open_hand() {
    std::vector<float> out(static_cast<std::size_t>(xr::kHandJoints) * 3, 0.0f);
    out[2] = -0.04f;  // the palm
    constexpr float kAcross[xr::kFingers] = {-0.06f, -0.02f, 0.0f, 0.02f, 0.04f};
    for (int finger = 0; finger < xr::kFingers; ++finger)
        for (int k = 0; k < xr::finger_joint_count(finger); ++k) {
            const auto i = static_cast<std::size_t>(xr::finger_first_joint(finger) + k) * 3;
            out[i] = kAcross[finger];
            out[i + 2] = -0.03f - 0.03f * static_cast<float>(k);
        }
    return out;
}

// Every finger but the thumb folded back into the palm.
std::vector<float> fist() {
    std::vector<float> out = open_hand();
    for (int finger = 1; finger < xr::kFingers; ++finger) {
        const auto first = static_cast<std::size_t>(xr::finger_first_joint(finger)) * 3;
        out[first + 9 + 1] = -0.03f;
        out[first + 9 + 2] = -0.09f;
        out[first + 12 + 1] = -0.03f;
        out[first + 12 + 2] = -0.06f;
    }
    return out;
}

std::vector<float> pinch() {
    std::vector<float> out = open_hand();
    const std::size_t thumb = 5 * 3, index = 10 * 3;
    out[thumb] = out[index] + 0.01f;
    out[thumb + 1] = out[index + 1];
    out[thumb + 2] = out[index + 2];
    return out;
}

xr::HandJoints joints_of(const std::vector<float>& positions) {
    xr::HandJoints hand;
    hand.active = true;
    for (std::size_t i = 0; i < hand.joints.size(); ++i) {
        hand.joints[i].position = {positions[i * 3], positions[i * 3 + 1], positions[i * 3 + 2]};
        hand.joints[i].radius = 0.008f;
    }
    return hand;
}

bool near(const Vec3& a, const Vec3& b) {
    return std::fabs(a.x - b.x) < 2e-4f && std::fabs(a.y - b.y) < 2e-4f && std::fabs(a.z - b.z) < 2e-4f;
}

}  // namespace

TEST_CASE("xr hands: pinch, grab, what feeds the controls and the short form of the joints") {
    const xr::HandJoints open = joints_of(open_hand()), closed = joints_of(fist()), pinched = joints_of(pinch());
    CHECK(xr::pinch_strength(open, 1) == doctest::Approx(0.0f));
    CHECK(xr::pinch_strength(pinched, 1) == doctest::Approx(1.0f));
    CHECK(xr::pinch_strength(pinched, 4) == doctest::Approx(0.0f));
    CHECK(xr::grab_strength(open) == doctest::Approx(0.0f));
    CHECK(xr::grab_strength(closed) == doctest::Approx(1.0f));
    CHECK(xr::pinch_strength(xr::HandJoints{}, 1) == 0.0f);
    CHECK(xr::grab_strength(xr::HandJoints{}) == 0.0f);

    xr::HandState hand;
    hand.source = xr::HandSource::Hand;
    hand.joints = pinched;
    xr::HandGestures gestures;
    xr::complete_hand(hand, xr::Hand::Right, true, gestures);
    CHECK(hand.controls.trigger == doctest::Approx(1.0f));
    CHECK(hand.controls.down(xr::Button::TriggerTouch));
    CHECK(hand.grip.pose.tracked);
    CHECK(near(hand.grip.pose.position, {0, -0.008f, -0.04f}));  // the skin of the palm, its radius below the joint
    CHECK(near(hand.aim.pose.position, pinched.joints[7].position));
    xr::complete_hand(hand, xr::Hand::Right, false, gestures);  // a game that keeps hands apart from controllers
    CHECK(hand.controls.trigger == 0.0f);
    CHECK(hand.controls.buttons == 0);

    // A controller is left as the runtime gave it.
    xr::HandState held;
    held.source = xr::HandSource::Controller;
    held.controls.trigger = 0.3f;
    held.joints = closed;
    xr::complete_hand(held, xr::Hand::Right, true, gestures);
    CHECK(held.controls.trigger == doctest::Approx(0.3f));
    CHECK_FALSE(held.grip.pose.positionValid);

    xr::HandJoints back;
    xr::HandJoints moved = closed;
    for (xr::Joint& joint : moved.joints) joint.position += Vec3{1.25f, 1.5f, -2.0f};
    REQUIRE(xr::decode_radii(xr::encode_radii(moved), back));
    REQUIRE(xr::decode_joints(xr::encode_joints(moved), back));
    CHECK(back.active);
    for (std::size_t i = 0; i < back.joints.size(); ++i) {
        CHECK(near(back.joints[i].position, moved.joints[i].position));
        CHECK(back.joints[i].radius == doctest::Approx(0.008f));
    }
    CHECK(xr::encode_joints(moved).size() < 520);
    CHECK_FALSE(xr::decode_joints("AAAA", back));
    CHECK_FALSE(xr::decode_joints("not base64!", back));
    CHECK_FALSE(xr::decode_joints(std::string(100000, 'A'), back));
    CHECK_FALSE(xr::decode_radii("AAAA", back));

    // Quantising twice changes nothing: a replay reads what the game read.
    xr::HandState once;
    once.source = xr::HandSource::Hand;
    once.joints = moved;
    once.grip.pose = {{0.1234567f, 1.0f, -0.7654321f}, {}, true, true, true};
    xr::quantise_hand(once);
    xr::HandState twice = once;
    xr::quantise_hand(twice);
    CHECK(once == twice);
}

TEST_CASE("xr hands: a pinch that trembles where it starts is pressed once, and a relaxed hand is nothing") {
    const xr::HandJoints open = joints_of(open_hand());
    xr::HandGestures gestures;
    const auto apart = [&](float metres) {  // thumb and index tips
        xr::HandState hand;
        hand.source = xr::HandSource::Hand;
        hand.joints = open;
        hand.joints.joints[5].position = hand.joints.joints[10].position + Vec3{metres, 0, 0};
        xr::complete_hand(hand, xr::Hand::Right, true, gestures);
        return hand.controls;
    };
    for (const float metres : {0.043f, 0.037f, 0.046f, 0.036f, 0.044f}) {
        const xr::ControllerState controls = apart(metres);
        CHECK(controls.trigger == 0.0f);
        CHECK(controls.buttons == 0);
    }
    int presses = 0;
    bool down = false;
    // The same through an action: its deadzone does not move the points where a gesture starts and ends.
    Input in;
    in.bind("fire", "XRRightTrigger");
    int fired = 0;
    for (const float metres : {0.030f, 0.022f, 0.019f, 0.022f, 0.019f, 0.023f, 0.018f, 0.027f, 0.019f, 0.040f}) {
        const xr::ControllerState controls = apart(metres);
        const bool now = controls.trigger >= 0.5f;
        if (now && !down) ++presses;
        down = now;
        xr::Tracking tracking;
        tracking.state = xr::SessionState::Focused;
        tracking.hands[1].source = xr::HandSource::Hand;
        tracking.hands[1].controls = controls;
        in.begin_frame();
        in.on_xr_tracking(tracking);
        CHECK(in.action_down("fire") == down);
        if (in.action_pressed("fire")) ++fired;
    }
    CHECK(presses == 1);
    CHECK(fired == 1);
    CHECK_FALSE(down);
}

#if defined(FA_XR_FAKE_MANIFEST)
#include "fa/platform/openxr.h"
#include "programs/xr_fake/fake_client.h"

namespace {

using fa_xr_fake::Control;

constexpr const char* kTouch = "/interaction_profiles/oculus/touch_controller";
constexpr const char* kIndex = "/interaction_profiles/valve/index_controller";
constexpr const char* kVive = "/interaction_profiles/htc/vive_controller";
constexpr const char* kSimple = "/interaction_profiles/khr/simple_controller";
constexpr const char* kWmr = "/interaction_profiles/microsoft/motion_controller";
constexpr const char* kPro = "/interaction_profiles/facebook/touch_controller_pro";
constexpr const char* kPlus = "/interaction_profiles/meta/touch_controller_plus";
constexpr const char* kEyes = "/interaction_profiles/ext/eye_gaze_interaction";

struct Fake {
    const Control& runtime = fa_xr_fake::control();
    Fake() { runtime.reset(); }
    ~Fake() {
        CHECK(std::string(runtime.violations()) == "");
        CHECK(runtime.liveHandles() == 0);
    }
    xr::SessionOptions options() const {
        xr::SessionOptions o;
        o.runtimeManifest = fa_xr_fake::manifest();
        return o;
    }
    void start(xr::Session& session) const { start(session, options()); }
    void start(xr::Session& session, const xr::SessionOptions& o) const {
        const Result<void> started = session.start(o);
        REQUIRE_MESSAGE(started.ok(), (started.ok() ? std::string() : started.error().to_string()));
        session.poll();
    }
    void place(int which, const Vec3& at, float yaw = 0, int flags = 2, const Vec3& velocity = {}) const {
        const float position[3] = {at.x, at.y, at.z};
        const float speed[3] = {velocity.x, velocity.y, velocity.z};
        runtime.pose(which, position, yaw, speed, flags);
    }
};

xr::FrameData frame(xr::Session& session) {
    xr::Frame next = session.begin_frame();
    REQUIRE(next);
    const xr::FrameData data = next.data();
    CHECK(next.end().ok());
    return data;
}

bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("xr input: every profile's bindings are accepted and the actions attached once") {
    Fake fake;
    xr::SessionOptions options = fake.options();
    bool extensions = false;
    SUBCASE("the core's profiles") {}
    SUBCASE("with the profiles of extensions and the eyes") {
        extensions = true;
        fake.runtime.extension("XR_FB_touch_controller_pro", 1);
        fake.runtime.extension("XR_META_touch_controller_plus", 1);
        fake.runtime.extension("XR_EXT_eye_gaze_interaction", 1);
        options.eyeGaze = true;
    }
    xr::Session session;
    fake.start(session, options);
    for (const char* profile : {kSimple, kTouch, kIndex, kVive, kWmr}) {
        const std::string bound = fake.runtime.suggested(profile);
        CHECK_MESSAGE(has(bound, "grip_pose=/user/hand/left/input/grip/pose"), profile);
        CHECK_MESSAGE(has(bound, "aim_pose=/user/hand/right/input/aim/pose"), profile);
        CHECK_MESSAGE(has(bound, "haptic=/user/hand/right/output/haptic"), profile);
    }
    CHECK(has(fake.runtime.suggested(kTouch), "trigger=/user/hand/left/input/trigger/value"));
    CHECK(has(fake.runtime.suggested(kTouch), "primary=/user/hand/left/input/x/click"));
    CHECK(has(fake.runtime.suggested(kTouch), "primary=/user/hand/right/input/a/click"));
    CHECK(std::string(fake.runtime.suggested(kPro)).empty() == !extensions);
    CHECK(std::string(fake.runtime.suggested(kPlus)).empty() == !extensions);
    CHECK(std::string(fake.runtime.suggested(kEyes)).empty() == !extensions);
    CHECK(fake.runtime.calls("xrSuggestInteractionProfileBindings") == (extensions ? 8 : 5));
    CHECK(fake.runtime.calls("xrAttachSessionActionSets") == 1);
    CHECK(session.info().eyeGaze == extensions);
    CHECK(session.info().handTracking);
    CHECK(session.info().inputProblem.empty());
    CHECK(session.info().profiles[0].empty());
    for (int i = 0; i < 3; ++i) frame(session);
    CHECK(fake.runtime.calls("xrAttachSessionActionSets") == 1);
    CHECK(fake.runtime.calls("xrSyncActions") == 3);
}

TEST_CASE("xr input: buttons, axes, poses and velocities of two controllers") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    fake.runtime.profile(0, kTouch);
    fake.runtime.profile(1, kIndex);
    session.poll();
    CHECK(session.info().profiles[0] == kTouch);
    CHECK(session.info().profiles[1] == kIndex);

    fake.runtime.input(0, "/input/x/click", 1, 0);
    fake.runtime.input(0, "/input/trigger/value", 0.75f, 0);
    fake.runtime.input(0, "/input/thumbstick", 0.5f, -1.0f);
    fake.runtime.input(1, "/input/squeeze/value", 2.5f, 0);  // a runtime out of range
    fake.runtime.input(1, "/input/trackpad/force", 1, 0);
    fake.runtime.input(1, "/input/b/touch", 1, 0);
    fake.place(0, {-0.2f, 1.2f, -0.4f}, 0, 2, {0.0f, 2.0f, -1.0f});
    fake.place(1, {0.2f, 1.2f, -0.4f}, 90, 1);
    const xr::FrameData data = frame(session);

    const xr::HandState& left = data.hands[0];
    CHECK(left.source == xr::HandSource::Controller);
    CHECK(left.controls.down(xr::Button::Primary));
    CHECK_FALSE(left.controls.down(xr::Button::Secondary));
    CHECK(left.controls.trigger == doctest::Approx(0.75f));
    CHECK(left.controls.stick.x == doctest::Approx(0.5f));
    CHECK(left.controls.stick.y == doctest::Approx(-1.0f));
    CHECK(left.grip.pose.tracked);
    CHECK(near(left.grip.pose.position, {-0.2f, 1.2f, -0.4f}));
    CHECK(near(left.aim.pose.position, {-0.2f, 1.2f, -0.45f}));
    CHECK(left.grip.velocityValid);
    CHECK(near(left.grip.velocity, {0.0f, 2.0f, -1.0f}));
    CHECK(left.grip.angularValid);
    CHECK(near(left.grip.angularVelocity, {0.0f, 1.5f, 0.0f}));

    const xr::HandState& right = data.hands[1];
    CHECK(right.controls.grip == doctest::Approx(1.0f));
    CHECK(right.controls.down(xr::Button::PadClick));
    CHECK(right.controls.down(xr::Button::SecondaryTouch));
    CHECK(right.grip.pose.positionValid);
    CHECK_FALSE(right.grip.pose.tracked);  // inferred
}

TEST_CASE("xr input: what a controller lacks reads as zero, and a lost one lets go") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    fake.runtime.profile(1, kVive);
    session.poll();
    fake.runtime.input(1, "/input/thumbstick", 1, 1);  // a Vive wand has none
    fake.runtime.input(1, "/input/trackpad", 0.25f, 0.5f);
    fake.runtime.input(1, "/input/squeeze/click", 1, 0);
    fake.place(1, {0.2f, 1.0f, -0.3f});
    xr::FrameData data = frame(session);
    CHECK(data.hands[1].controls.stick.x == 0.0f);
    CHECK(data.hands[1].controls.pad.y == doctest::Approx(0.5f));
    CHECK(data.hands[1].controls.grip == doctest::Approx(1.0f));
    CHECK(data.hands[0].source == xr::HandSource::None);
    CHECK(data.hands[0].controls == xr::ControllerState{});

    fake.runtime.profile(1, "");  // asleep, or out of batteries
    session.poll();
    data = frame(session);
    CHECK(data.hands[1].source == xr::HandSource::None);
    CHECK(data.hands[1].controls == xr::ControllerState{});
    CHECK_FALSE(data.hands[1].grip.pose.positionValid);
    CHECK(session.info().profiles[1].empty());

    fake.runtime.profile(1, kWmr);  // another one is picked up
    session.poll();
    data = frame(session);
    CHECK(data.hands[1].source == xr::HandSource::Controller);
    CHECK(data.hands[1].controls.stick.x == doctest::Approx(1.0f));
}

TEST_CASE("xr input: without the focus everything is released") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    fake.runtime.profile(0, kTouch);
    session.poll();
    fake.runtime.input(0, "/input/trigger/value", 1, 0);
    fake.place(0, {-0.2f, 1.2f, -0.4f});
    CHECK(frame(session).hands[0].controls.trigger == doctest::Approx(1.0f));
    session.haptic(xr::Hand::Left, 0.5f, 0.1f, 160);

    fake.runtime.act("state", static_cast<int>(openxr::XR_SESSION_STATE_VISIBLE));
    session.poll();
    const xr::FrameData held = frame(session);
    CHECK(held.hands[0].controls == xr::ControllerState{});
    CHECK(held.hands[0].source == xr::HandSource::None);
    session.haptic(xr::Hand::Right, 1, 1);  // nothing buzzes behind the system's menu
    session.stop_haptics();
    CHECK(std::string(fake.runtime.haptics()) == "left 0.50 100000000 160\n");

    fake.runtime.act("state", static_cast<int>(openxr::XR_SESSION_STATE_FOCUSED));
    session.poll();
    CHECK(frame(session).hands[0].controls.trigger == doctest::Approx(1.0f));
    session.haptic(xr::Hand::Right, 7.0f, 0.0f);  // clamped, and the shortest pulse
    session.stop_haptics();
    CHECK(std::string(fake.runtime.haptics()) == "left 0.50 100000000 160\nright 1.00 -1 0\nstop left\nstop right\n");
    session.stop_haptics(xr::Hand::Right);  // one hand, what XrPlay does with a request of 0 seconds
    CHECK(std::string(fake.runtime.haptics()) ==
          "left 0.50 100000000 160\nright 1.00 -1 0\nstop left\nstop right\nstop right\n");
}

TEST_CASE("xr input: tracked hands give joints, and win over the controller a runtime invents for them") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    const std::vector<float> hand = open_hand();
    fake.runtime.joints(1, hand.data());
    fake.place(1, {}, 0, 0, {0.0f, 0.0f, -3.0f});
    xr::FrameData data = frame(session);
    CHECK(data.hands[1].source == xr::HandSource::Hand);
    REQUIRE(data.hands[1].joints.active);
    CHECK(near(data.hands[1].joints.joints[10].position, {-0.02f, 0.0f, -0.15f}));
    CHECK(data.hands[1].joints.joints[10].radius == doctest::Approx(0.01f));
    CHECK(near(data.hands[1].grip.pose.position, {0, -0.01f, -0.04f}));  // the palm: nothing else places the hand
    CHECK(near(data.hands[1].grip.velocity, {0.0f, 0.0f, -3.0f}));
    CHECK(data.hands[0].source == xr::HandSource::None);
    CHECK_FALSE(data.hands[0].joints.active);

    fake.runtime.profile(1, kSimple);
    session.poll();
    CHECK(frame(session).hands[1].source == xr::HandSource::Hand);
    fake.runtime.profile(1, kTouch);  // joints estimated from a held controller
    session.poll();
    data = frame(session);
    CHECK(data.hands[1].source == xr::HandSource::Controller);
    CHECK(data.hands[1].joints.active);

    fake.runtime.joints(1, nullptr);
    fake.runtime.profile(1, "");
    session.poll();
    data = frame(session);
    CHECK(data.hands[1].source == xr::HandSource::None);
    CHECK_FALSE(data.hands[1].joints.active);
}

TEST_CASE("xr input: a simple controller keeps its select where the runtime says its joints are estimated from it") {
    Fake fake;
    fake.runtime.extension("XR_EXT_hand_tracking_data_source", 1);
    xr::Session session;
    fake.start(session);
    const std::vector<float> hand = open_hand();
    fake.runtime.joints(1, hand.data());
    fake.place(1, {}, 0, 0, {});
    fake.runtime.profile(1, kSimple);
    session.poll();
    fake.runtime.input(1, "/input/select/click", 1, 0);
    CHECK(frame(session).hands[1].source == xr::HandSource::Hand);  // seen joints: a bare hand
    fake.runtime.set("handSource", 2);
    const xr::FrameData data = frame(session);
    CHECK(data.hands[1].source == xr::HandSource::Controller);
    CHECK(data.hands[1].controls.trigger == 1.0f);
    CHECK(data.hands[1].joints.active);
}

TEST_CASE("xr input: a runtime's quaternions that are not of length 1 are made so") {
    Fake fake;
    xr::Session session;
    xr::SessionOptions options = fake.options();
    options.eyeGaze = true;
    SUBCASE("short") { fake.runtime.set("quatPercent", 98); }
    SUBCASE("long") { fake.runtime.set("quatPercent", 102); }
    fake.runtime.extension("XR_EXT_eye_gaze_interaction", 1);
    fake.start(session, options);
    const std::vector<float> hand = open_hand();
    fake.runtime.profile(0, kTouch);
    fake.runtime.joints(1, hand.data());
    session.poll();
    fake.place(0, {-0.2f, 1.2f, -0.4f}, 30);
    fake.place(2, {}, 10);  // the eyes
    const xr::FrameData data = frame(session);
    const auto length = [](const Quat& q) { return std::sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w); };
    CHECK(length(data.head.orientation) == doctest::Approx(1.0f).epsilon(1e-4));
    for (const xr::Eye& eye : data.eyes) CHECK(length(eye.pose.orientation) == doctest::Approx(1.0f).epsilon(1e-4));
    CHECK(length(data.hands[0].grip.pose.orientation) == doctest::Approx(1.0f).epsilon(1e-4));
    CHECK(length(data.hands[0].aim.pose.orientation) == doctest::Approx(1.0f).epsilon(1e-4));
    REQUIRE(data.gaze.orientationValid);
    CHECK(length(data.gaze.orientation) == doctest::Approx(1.0f).epsilon(1e-4));
    REQUIRE(data.hands[1].joints.active);
    for (const xr::Joint& joint : data.hands[1].joints.joints)
        CHECK(length(joint.orientation) == doctest::Approx(1.0f).epsilon(1e-4));
    CHECK(length(data.hands[1].grip.pose.orientation) == doctest::Approx(1.0f).epsilon(1e-4));
}

TEST_CASE("xr input: a headset without hand tracking, and a game that does not ask for it") {
    Fake fake;
    xr::Session session;
    xr::SessionOptions options = fake.options();
    SUBCASE("the headset has none") { fake.runtime.set("handTracking", 0); }
    SUBCASE("the runtime has no extension") { fake.runtime.extension("XR_EXT_hand_tracking", 0); }
    SUBCASE("not asked") { options.handTracking = false; }
    fake.start(session, options);
    const std::vector<float> hand = open_hand();
    fake.runtime.joints(0, hand.data());
    CHECK_FALSE(session.info().handTracking);
    CHECK_FALSE(frame(session).hands[0].joints.active);
    CHECK(fake.runtime.calls("xrCreateHandTrackerEXT") == 0);
}

TEST_CASE("xr input: eye gaze only when asked, and says why it is refused") {
    Fake fake;
    xr::Session session;
    xr::SessionOptions options = fake.options();
    options.eyeGaze = true;
    fake.place(2, {0.0f, 1.6f, 0.0f}, 30);
    SUBCASE("given") {
        fake.runtime.extension("XR_EXT_eye_gaze_interaction", 1);
        fake.start(session, options);
        CHECK(session.info().eyeGaze);
        CHECK(session.info().eyeGazeProblem.empty());
        const xr::FrameData data = frame(session);
        CHECK(data.gaze.tracked);
        CHECK(near(data.gaze.position, {0.0f, 1.6f, 0.0f}));
    }
    SUBCASE("not asked") {
        fake.runtime.extension("XR_EXT_eye_gaze_interaction", 1);
        fake.start(session);
        CHECK_FALSE(session.info().eyeGaze);
        CHECK(session.info().eyeGazeProblem.empty());
        CHECK_FALSE(frame(session).gaze.positionValid);
    }
    SUBCASE("the runtime has none") {
        fake.start(session, options);
        CHECK_FALSE(session.info().eyeGaze);
        CHECK(has(session.info().eyeGazeProblem, "XR_EXT_eye_gaze_interaction"));
    }
    SUBCASE("the headset or the player refuses") {
        fake.runtime.extension("XR_EXT_eye_gaze_interaction", 1);
        fake.runtime.set("eyeGaze", 0);
        fake.start(session, options);
        CHECK_FALSE(session.info().eyeGaze);
        CHECK(has(session.info().eyeGazeProblem, "allowed"));
        CHECK_FALSE(frame(session).gaze.positionValid);
    }
}

TEST_CASE("xr input: a runtime without actions still gives the head, and a new session makes its own actions") {
    Fake fake;
    xr::Session session;
    fake.runtime.fail("missing:xrCreateActionSet", 0, 0, 1);
    fake.start(session);
    CHECK(has(session.info().inputProblem, "actions"));
    CHECK(frame(session).head.tracked);
    CHECK(fake.runtime.calls("xrSyncActions") == 0);
    session.close();
    fake.runtime.fail("missing:xrCreateActionSet", 0, 0, 0);
    fake.start(session);
    CHECK(session.info().inputProblem.empty());
    fake.runtime.profile(0, kTouch);
    session.poll();
    fake.runtime.input(0, "/input/menu/click", 1, 0);
    CHECK(frame(session).hands[0].controls.down(xr::Button::Menu));
}

#endif
