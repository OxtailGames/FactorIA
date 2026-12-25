// fa::xr::Session over an operating system's compositor (visionOS's Compositor Services): a fake host writes down the
// frame calls and answers with poses and projections of its own.
#include "fa/platform/xr.h"

#include <doctest.h>

#if defined(FA_XR_FAKE_MANIFEST)

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "xr/xr_compositor.h"

using namespace fa;
using xr::SessionState;
namespace compositor = fa::xr::compositor;

namespace {

using States = std::vector<SessionState>;
using Calls = std::vector<std::string>;

// A right-up-back projection with these tangents of its four angles.
Mat4 projection(float left, float right, float up, float down) {
    Mat4 p;
    p.at(0, 0) = 2.0f / (right - left);
    p.at(2, 0) = (right + left) / (right - left);
    p.at(1, 1) = 2.0f / (up - down);
    p.at(2, 1) = (up + down) / (up - down);
    p.at(2, 3) = -1.0f;
    p.at(3, 3) = 0.0f;
    return p;
}

class FakeHost : public compositor::Host {
public:
    compositor::LayerState layer = compositor::LayerState::Running;
    u32 viewCount = 2;
    bool drawables = true, tracked = true, noTracking = false;
    Mat4 device = Mat4::translate(Vec3{0, 1.6f, 0}) * Mat4::from_quat(Quat::axis_angle_deg(Vec3{0, 1, 0}, 90));
    Calls calls;
    xr::EyeImages shown;
    i64 clock = 1'000;
    i64 frames = 0;

    std::string system_name() const override { return "a fake headset"; }
    std::string gpu_name() const override { return "a fake GPU"; }
    bool mixed() const override { return false; }
    compositor::LayerState state() override { return layer; }
    i64 now() override { return clock++; }
    Result<void> start_tracking() override {
        if (noTracking) return Error{"world tracking is not available", "run it on a headset"};
        calls.push_back("track");
        return {};
    }
    void stop_tracking() override { calls.push_back("untrack"); }
    bool next_frame(compositor::Timing& timing) override {
        calls.push_back("next");
        ++frames;
        timing.presentation = frames * 10'000'000;
        timing.optimalInput = timing.presentation - 5'000'000;
        return true;
    }
    void start_update() override { calls.push_back("update"); }
    void end_update() override { calls.push_back("updated"); }
    void wait_until(i64 time) override { calls.push_back("wait " + std::to_string(time)); }
    bool start_submission(compositor::Drawable& drawable) override {
        calls.push_back("submit");
        if (!drawables) return false;
        drawable.viewCount = viewCount;
        for (u32 i = 0; i < 2; ++i) {
            drawable.views[i].deviceFromView = Mat4::translate(Vec3{i == 0 ? -0.032f : 0.032f, 0, 0});
            drawable.views[i].projection =
                i == 0 ? projection(-1.5f, 1.0f, 1.2f, -1.0f) : projection(-1.0f, 1.5f, 1.2f, -1.0f);
        }
        drawable.width = 1920;
        drawable.height = 1824;
        drawable.presentation = frames * 10'000'000 + 7;
        return true;
    }
    std::optional<Mat4> device_anchor(i64 time) override {
        calls.push_back("anchor " + std::to_string(time));
        if (!tracked) return std::nullopt;
        return device;
    }
    void present(const xr::EyeImages& images) override {
        calls.push_back("present");
        shown = images;
    }
};

// A headset whose ARKit has everything, each behind the player's answer in `answers`.
class SensingHost final : public FakeHost, public xr::vision::AnchorPlatform {
public:
    std::array<xr::Access, 5> answers{xr::Access::NotAsked, xr::Access::NotAsked, xr::Access::NotAsked,
                                      xr::Access::NotAsked, xr::Access::Unavailable};
    std::array<bool, 5> started{};
    std::vector<xr::vision::PinchEvent> pinches;
    std::array<xr::vision::RawHand, 2> hands{};
    std::vector<xr::vision::AnchorEvent> events;
    std::uint32_t serial = 0;
    real_light::Estimate lit{true, {0.5f, 0.5f, 0.5f}, false, {0, 1, 0}, {}};
    bool isMixed = false, ready = true;

    bool mixed() const override { return isMixed; }
    xr::Access access(compositor::Sense sense) override { return answers[static_cast<std::size_t>(sense)]; }
    void start(compositor::Sense sense) override {
        started[static_cast<std::size_t>(sense)] = true;
        xr::Access& a = answers[static_cast<std::size_t>(sense)];
        if (a == xr::Access::NotAsked) a = xr::Access::Asking;
    }
    bool anchors_ready() override { return ready; }
    void sample(i64, std::array<xr::vision::RawHand, 2>& out, std::array<xr::vision::RawController, 2>&) override {
        out = hands;
    }
    std::vector<xr::vision::PinchEvent> take_pinches() override { return std::exchange(pinches, {}); }
    real_room::RoomPtr room(Vec3) override { return real_room::preset("office"); }
    real_light::Estimate light() override { return lit; }
    xr::vision::AnchorPlatform* anchor_platform() override { return this; }
    std::vector<xr::vision::AnchorEvent> take_anchor_events() override { return std::exchange(events, {}); }
    void add(std::uint32_t s, const Mat4&) override { serial = s; }
    void list(std::uint32_t s) override { serial = s; }
    void remove(std::uint32_t, const std::string& id) override { calls.push_back("forget " + id); }
};

struct Sensing {
    std::shared_ptr<SensingHost> host = std::make_shared<SensingHost>();
    xr::Session session;
    Sensing() { compositor::set_host(host); }
    ~Sensing() {
        session.stop();
        compositor::set_host(nullptr);
    }
    // One whole frame: what the game reads of it.
    xr::FrameData frame() {
        xr::Frame f = session.begin_frame();
        REQUIRE(f);
        const xr::FrameData data = f.data();
        REQUIRE(f.end());
        return data;
    }
    void pinch(std::uint64_t id, xr::vision::PinchEvent::Phase phase) {
        xr::vision::PinchEvent e;
        e.id = id;
        e.phase = phase;
        e.chirality = 2;
        e.hasRay = e.hasPose = true;
        e.position = {0.2f, 1, -0.3f};
        host->pinches.push_back(e);
    }
};

struct Installed {
    std::shared_ptr<FakeHost> host = std::make_shared<FakeHost>();
    Installed() { compositor::set_host(host); }
    ~Installed() { compositor::set_host(nullptr); }
};

bool close(float a, float b) { return std::abs(a - b) < 1e-4f; }
bool close(Vec3 a, Vec3 b) { return close(a.x, b.x) && close(a.y, b.y) && close(a.z, b.z); }

}  // namespace

TEST_CASE("compositor: a session goes to focused, reads the eyes late and shows the pictures it is given") {
    Installed installed;
    FakeHost& host = *installed.host;
    xr::Session session;
    REQUIRE(session.start());
    CHECK(session.state() == SessionState::Waiting);
    CHECK_FALSE(session.begin_frame());
    CHECK(session.poll().changes == States{SessionState::Waiting, SessionState::Visible, SessionState::Focused});
    CHECK(session.takes_eye_images());
    host.calls.clear();

    xr::Frame frame = session.begin_frame();
    REQUIRE(frame);
    CHECK(host.calls == Calls{"next", "update", "anchor 10000000"});
    CHECK(frame.data().shouldRender);
    CHECK(frame.data().head.tracked);
    CHECK(frame.data().eyeCount == 0);  // the views come with the first drawable
    CHECK_FALSE(session.begin_frame());
    host.calls.clear();
    REQUIRE(session.latch(frame));
    CHECK(host.calls == Calls{"updated", "wait 5000000", "submit", "anchor 10000007"});
    CHECK_FALSE(session.latch(frame));

    const xr::FrameData& data = frame.data();
    REQUIRE(data.eyeCount == 2);
    CHECK(close(data.head.position, Vec3{0, 1.6f, 0}));
    CHECK(close(data.head.orientation.rotate(Vec3{0, 0, -1}), Vec3{-1, 0, 0}));
    // The head is turned a quarter to the left: its left is towards +Z.
    CHECK(close(data.eyes[0].pose.position, Vec3{0, 1.6f, 0.032f}));
    CHECK(close(data.eyes[1].pose.position, Vec3{0, 1.6f, -0.032f}));
    CHECK(close(data.eyes[0].fov.left, -std::atan(1.5f)));
    CHECK(close(data.eyes[0].fov.right, std::atan(1.0f)));
    CHECK(close(data.eyes[0].fov.up, std::atan(1.2f)));
    CHECK(close(data.eyes[0].fov.down, -std::atan(1.0f)));
    CHECK(close(data.eyes[1].fov.right, std::atan(1.5f)));

    const xr::Info info = session.info();
    CHECK(info.source == "visionos");
    CHECK_FALSE(info.hover);  // no gaze: a bare hand points from afar only while it pinches
    CHECK(info.eyeWidth == 1920);
    CHECK(info.eyeHeight == 1824);
    CHECK(info.graphicsApi == "metal");
    CHECK(info.originSpace == "localFloor");
    CHECK(info.floorOrigin);
    CHECK(xr::probe().eyeWidth == 1920);  // the live session's answer

    xr::EyeImages images;
    images.color = {&host, &host};
    images.nearZ = 0.1f;
    images.farZ = 100.0f;
    session.submit(frame, images);
    host.calls.clear();
    REQUIRE(frame.end());
    CHECK(host.calls == Calls{"present"});
    CHECK(host.shown.color[1] == static_cast<const void*>(&host));
    CHECK(host.shown.depth[0] == nullptr);
    CHECK(close(host.shown.farZ, 100.0f));

    // The next frame has the eyes from the start, and one that is not drawn is still shown, empty.
    host.calls.clear();
    frame = session.begin_frame();
    REQUIRE(frame);
    CHECK(frame.data().eyeCount == 2);
    CHECK(frame.data().displayPeriod == 10'000'000);
    REQUIRE(frame.end());
    CHECK(host.calls == Calls{"next", "update", "anchor 20000000", "updated", "wait 15000000", "submit",
                              "anchor 20000007", "present"});
    CHECK(host.shown.color[0] == nullptr);
}

TEST_CASE("compositor: one view, no drawable and no tracking") {
    Installed installed;
    FakeHost& host = *installed.host;
    host.viewCount = 1;
    xr::Session session;
    REQUIRE(session.start());
    session.poll();
    xr::Frame frame = session.begin_frame();
    REQUIRE(session.latch(frame));
    REQUIRE(frame.data().eyeCount == 2);
    CHECK(close(frame.data().eyes[1].pose.position, frame.data().eyes[0].pose.position));
    REQUIRE(frame.end());

    host.drawables = false;
    frame = session.begin_frame();
    host.calls.clear();
    REQUIRE(session.latch(frame));
    CHECK_FALSE(frame.data().shouldRender);
    REQUIRE(frame.end());
    CHECK(host.calls == Calls{"updated", "wait 15000000", "submit"});  // nothing to present

    host.drawables = true;
    host.tracked = false;
    frame = session.begin_frame();
    REQUIRE(session.latch(frame));
    CHECK_FALSE(frame.data().head.orientationValid);
    CHECK(frame.data().eyeCount == 0);
    REQUIRE(frame.end());
}

TEST_CASE("compositor: paused, invalidated, stopped and the seated origin") {
    Installed installed;
    FakeHost& host = *installed.host;
    xr::Session session;
    xr::SessionOptions seated;
    seated.origin = xr::OriginSpace::Local;
    REQUIRE(session.start(seated));
    session.poll();
    xr::Frame frame = session.begin_frame();
    REQUIRE(frame);
    CHECK(close(frame.data().head.position, Vec3{0, 0, 0}));  // where it started
    CHECK(session.info().originSpace == "local");
    CHECK_FALSE(session.info().floorOrigin);
    REQUIRE(frame.end());

    host.layer = compositor::LayerState::Paused;
    CHECK(session.poll().changes == States{SessionState::Visible, SessionState::Waiting});
    CHECK_FALSE(session.running());
    CHECK_FALSE(session.begin_frame());
    host.layer = compositor::LayerState::Running;
    CHECK(session.poll().changes == States{SessionState::Visible, SessionState::Focused});

    session.stop();
    CHECK(session.state() == SessionState::Stopping);
    xr::PollResult polled = session.poll();
    CHECK(polled.changes == States{SessionState::Stopping, SessionState::Off});
    CHECK_FALSE(polled.closedByRuntime);
    CHECK(host.calls.back() == "untrack");

    REQUIRE(session.start());
    session.poll();
    host.layer = compositor::LayerState::Invalidated;
    polled = session.poll();
    CHECK(polled.closedByRuntime);
    CHECK(session.state() == SessionState::Off);
    const Result<void> again = session.start();
    REQUIRE_FALSE(again);
    CHECK(again.error().message == "the immersive space has closed");
}

TEST_CASE("compositor: a tracking failure is the session's error, and probe answers without a session") {
    Installed installed;
    installed.host->noTracking = true;
    xr::Session session;
    const Result<void> started = session.start();
    REQUIRE_FALSE(started);
    CHECK(started.error().message == "world tracking is not available");
    CHECK(session.state() == SessionState::Error);
    const xr::Info info = xr::probe();
    CHECK(info.installed);
    CHECK(info.headset);
    CHECK(info.system == "a fake headset");
    CHECK(info.runtimeName == "Compositor Services");
    CHECK(info.state == SessionState::Off);
}

TEST_CASE("compositor: hands and pinches reach the frame, and a session or a pause ends a pinch") {
    using Phase = xr::vision::PinchEvent::Phase;
    Sensing s;
    REQUIRE(s.session.start());
    CHECK(s.host->started[static_cast<std::size_t>(compositor::Sense::Hands)]);
    CHECK_FALSE(s.host->started[static_cast<std::size_t>(compositor::Sense::Room)]);  // asked at first use
    s.session.poll();
    CHECK_FALSE(s.session.info().handTracking);  // still asking
    s.host->answers[0] = xr::Access::Refused;
    CHECK(s.session.info().inputProblem.find("did not allow hand tracking") != std::string::npos);

    s.pinch(1, Phase::Active);
    xr::FrameData data = s.frame();
    CHECK(data.hands[1].source == xr::HandSource::Hand);
    CHECK(data.hands[1].pinch == (xr::kPinchSystem | xr::kPinchHeld | xr::kPinchRay));
    CHECK(close(data.hands[1].grip.pose.position, Vec3{0.2f, 1, -0.3f}));
    CHECK(data.hands[0].source == xr::HandSource::None);

    // The headset is taken off in the middle of it: when it comes back the hand lets go, without a click (no ray).
    s.host->layer = compositor::LayerState::Paused;
    s.session.poll();
    s.host->layer = compositor::LayerState::Running;
    s.session.poll();
    CHECK(s.frame().hands[1].pinch == xr::kPinchSystem);
    CHECK(s.frame().hands[1].source == xr::HandSource::None);

    // A session that ends in the middle of one leaves nothing for the next.
    s.pinch(2, Phase::Active);
    CHECK(s.frame().hands[1].pinch != 0);
    s.pinch(2, Phase::Active);
    s.session.stop();
    s.session.poll();
    REQUIRE(s.session.start());
    s.session.poll();
    CHECK(s.frame().hands[1].source == xr::HandSource::None);
}

TEST_CASE("compositor: the room, the light and the anchors wait for the player's answer") {
    Sensing s;
    s.host->isMixed = true;
    xr::SessionOptions options;
    options.room = options.anchors = options.light = true;
    REQUIRE(s.session.start(options));
    s.session.poll();
    CHECK(s.session.info().lightEstimation);
    CHECK(s.session.info().passthrough == "alphaBlend");
    CHECK(s.session.info().blendMode == "alphaBlend");
    // The room is behind a picture only while the game sees through: then its alpha is its coverage.
    for (const bool on : {true, false}) {
        s.session.set_passthrough(on);
        xr::Frame frame = s.session.begin_frame();
        REQUIRE(frame);
        REQUIRE(s.session.latch(frame));
        xr::EyeImages images;
        images.color = {&frame, &frame};
        s.session.submit(frame, images);
        REQUIRE(frame.end());
        CHECK(s.host->shown.covered == on);
    }

    CHECK(s.session.access(xr::Need::Room) == xr::Access::NotAsked);
    CHECK_FALSE(s.session.room());
    s.session.set_room_wanted(true);
    CHECK(s.session.access(xr::Need::Room) == xr::Access::Asking);
    s.host->answers[1] = xr::Access::Granted;
    REQUIRE(s.session.room());
    CHECK_FALSE(s.session.room()->pieces.empty());

    CHECK_FALSE(s.frame().light.valid);  // not wanted
    s.session.set_light_wanted(true);
    CHECK(s.host->started[static_cast<std::size_t>(compositor::Sense::Light)]);
    CHECK(s.frame().light.valid);

    anchors::Request make;
    make.name = "door";
    REQUIRE(s.session.anchor_request(make));
    CHECK(s.session.access(xr::Need::Anchors) == xr::Access::Asking);
    s.frame();
    CHECK_FALSE(s.session.anchors());  // held until the answer
    s.host->answers[2] = xr::Access::Granted;
    s.host->ready = false;  // allowed, but the headset does not track the world yet
    s.frame();
    CHECK_FALSE(s.session.anchors());
    s.host->ready = true;
    s.frame();
    REQUIRE(s.session.anchors());
    CHECK(s.session.anchors()->find("door")->state == anchors::State::Pending);
    xr::vision::AnchorEvent added;
    added.kind = xr::vision::AnchorEvent::Kind::Added;
    added.serial = s.host->serial;
    added.ok = true;
    added.id = "uuid-1";
    s.host->events.push_back(added);
    s.frame();
    CHECK(s.session.anchors()->find("door")->state == anchors::State::Tracked);

    s.host->answers[2] = xr::Access::Refused;
    make.name = "lamp";
    REQUIRE(s.session.anchor_request(make));
    s.frame();
    CHECK(s.session.anchors()->find("lamp")->error.find("did not allow anchors") != std::string::npos);

    // Never saved: it goes with the session.
    s.host->calls.clear();
    s.session.stop();
    s.session.poll();
    CHECK(std::find(s.host->calls.begin(), s.host->calls.end(), "forget uuid-1") != s.host->calls.end());
}

TEST_CASE("compositor: what the project does not use of the room is neither asked for nor there") {
    Sensing s;
    REQUIRE(s.session.start());
    s.session.poll();
    s.session.set_room_wanted(true);
    s.session.set_light_wanted(true);
    anchors::Request make;
    make.name = "door";
    CHECK_FALSE(s.session.anchor_request(make));
    s.host->answers[1] = s.host->answers[2] = xr::Access::Granted;
    CHECK_FALSE(s.frame().light.valid);
    CHECK_FALSE(s.session.room());
    CHECK(s.session.access(xr::Need::Room) == xr::Access::Unavailable);
    CHECK(s.session.access(xr::Need::Anchors) == xr::Access::Unavailable);
    CHECK_FALSE(s.session.info().lightEstimation);
    for (const compositor::Sense sense :
         {compositor::Sense::Room, compositor::Sense::Anchors, compositor::Sense::Light})
        CHECK_FALSE(s.host->started[static_cast<std::size_t>(sense)]);
}

#endif
