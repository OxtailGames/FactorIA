// fa::xr::Session over an operating system's compositor (visionOS's Compositor Services): a fake host writes down the
// frame calls and answers with poses and projections of its own.
#include "fa/platform/xr.h"

#include <doctest.h>

#if defined(FA_XR_FAKE_MANIFEST)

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

class FakeHost final : public compositor::Host {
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
        timing.trackable = timing.presentation - 1;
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
        drawable.trackable = frames * 10'000'000 + 7;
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
    CHECK(host.calls == Calls{"next", "update", "anchor 9999999"});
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
    CHECK(host.calls == Calls{"next", "update", "anchor 19999999", "updated", "wait 15000000", "submit",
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

#endif
