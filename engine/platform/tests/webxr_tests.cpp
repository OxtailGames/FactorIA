// The headset of a browser (fa/platform/webxr.h) with a page made here: what the glue writes (the frame and status that
// platforms/web/webxr.test.mjs keeps in platforms/web/webxr_frame.fixture.json), what it means, the session's states,
// and what a page can get wrong.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <fstream>
#include <limits>
#include <memory>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/platform/webxr.h"
#include "fa/platform/xr.h"

using namespace fa;
using namespace fa::xr;

namespace {

constexpr std::size_t kViewsAt = web::kHeadAt + web::kPoseSize;
constexpr std::size_t kViewportAt = web::kPoseSize + 16;

struct Fixture {
    Json status;
    std::vector<double> frame;
};

Fixture fixture() {
    std::ifstream file("platforms/web/webxr_frame.fixture.json");
    REQUIRE_MESSAGE(file.good(), "run the test from the repository's root");
    const Json read = Json::parse(file);
    Fixture out;
    out.status = read.at("status");
    out.frame.assign(web::kFrameSize, 0.0);
    for (const Json& entry : read.at("frame")) out.frame.at(entry.at(0).get<std::size_t>()) = entry.at(1).get<double>();
    return out;
}

struct FakePage final : web::Page {
    Json said = fixture().status;
    std::vector<double> numbers = fixture().frame;
    Json asked;
    std::vector<std::pair<int, double>> vibrated;
    std::vector<std::string> labels;
    int ended = 0;
    bool silent = false;  // gives no frame

    FakePage() { said["phase"] = "armed"; }
    void request(const std::string& json) override {
        asked = Json::parse(json);
        said["id"] = asked["id"];
    }
    void end() override { ++ended; }
    std::string status() override { return said.dump(); }
    std::string roomSays;
    int roomAsked = 0;
    std::string room() override {
        ++roomAsked;
        return std::exchange(roomSays, "");  // told once, as the page does
    }
    std::string anchorsSay;
    std::vector<std::string> anchorAsks;  // what each frame asked, "" too
    std::string anchors(const std::string& asks) override {
        anchorAsks.push_back(asks);
        return std::exchange(anchorsSay, "");
    }
    std::size_t frame(double* out, std::size_t capacity) override {
        if (silent || capacity < numbers.size()) return 0;
        std::copy(numbers.begin(), numbers.end(), out);
        return numbers.size();
    }
    std::vector<float> depthSays;
    std::vector<double> lightSays;
    int depthAsked = 0, lightAsked = 0;
    std::size_t depth(float* out, std::size_t capacity) override {
        ++depthAsked;
        if (depthSays.size() > capacity) return 0;
        std::copy(depthSays.begin(), depthSays.end(), out);
        return depthSays.size();
    }
    std::size_t light(double* out, std::size_t capacity) override {
        ++lightAsked;
        if (lightSays.size() > capacity) return 0;
        std::copy(lightSays.begin(), lightSays.end(), out);
        return lightSays.size();
    }
    void haptic(int hand, double amplitude, double) override { vibrated.emplace_back(hand, amplitude); }
    void relabel(const std::string& text) override { labels.push_back(text); }
};

struct Installed {
    std::shared_ptr<FakePage> page = std::make_shared<FakePage>();
    Installed() { web::set_page(page); }
    ~Installed() { web::set_page(nullptr); }
};

// A source of a frame made by hand: its block's numbers.
double* source_of(std::vector<double>& frame, std::size_t i) {
    return frame.data() + web::kSourcesAt + i * web::kSourceSize;
}
constexpr std::size_t kButtonsAt = 4, kAxisAt = 4 + 2 * web::kMaxButtons, kGripAt = kAxisAt + 5,
                      kAimAt = kGripAt + web::kPoseSize;

void put_pose(double* at, double x, double y, double z) {
    const double pose[web::kPoseSize] = {1, x, y, z, 0, 0, 0, 1};
    std::copy(pose, pose + web::kPoseSize, at);
}

bool has(const ControllerState& c, Button button) { return (c.buttons & button_bit(button)) != 0; }

}  // namespace

TEST_CASE("webxr: the glue's frame is the engine's frame") {
    const Fixture from = fixture();
    FrameData data;
    bool hands = false;
    REQUIRE(web::decode_frame(from.frame.data(), from.frame.size(), data, hands));
    CHECK(data.shouldRender);
    CHECK(data.eyeCount == 2);
    CHECK(data.head.positionValid);
    CHECK(data.head.position.y == doctest::Approx(1.6));
    CHECK(data.eyes[0].pose.position.x == doctest::Approx(-0.03125));
    CHECK(data.eyes[1].pose.position.x == doctest::Approx(0.03125));
    // The browser's projection matrices, back as the four angles they were made of.
    CHECK(data.eyes[0].fov.left == doctest::Approx(-std::atan(1.0)).epsilon(0.0005));
    CHECK(data.eyes[0].fov.right == doctest::Approx(std::atan(0.9)).epsilon(0.0005));
    CHECK(data.eyes[0].fov.up == doctest::Approx(std::atan(1.1)).epsilon(0.0005));
    CHECK(data.eyes[0].fov.down == doctest::Approx(-std::atan(1.2)).epsilon(0.0005));
    CHECK(data.eyes[1].fov.left == doctest::Approx(-std::atan(0.9)).epsilon(0.0005));
    CHECK(data.layer.framebuffer == 7);
    CHECK(data.layer.width == 2048);
    CHECK(data.layer.height == 1024);
    CHECK(data.layer.eyes[0].x == 0);
    CHECK(data.layer.eyes[1].x == 1024);
    CHECK(data.layer.eyes[1].width == 1024);

    const HandState& left = data.hands[0];
    CHECK(left.source == HandSource::Controller);
    CHECK(left.controls.trigger == doctest::Approx(0.75));
    CHECK(left.controls.grip == doctest::Approx(0.5));
    CHECK(left.controls.stick.x == doctest::Approx(0.5));
    CHECK(left.controls.stick.y == doctest::Approx(1.0));  // the Gamepad API counts down as +1
    CHECK(has(left.controls, Button::TriggerTouch));
    CHECK(has(left.controls, Button::StickTouch));
    CHECK_FALSE(has(left.controls, Button::StickClick));
    CHECK(has(left.controls, Button::Primary));
    CHECK(has(left.controls, Button::PrimaryTouch));
    CHECK_FALSE(has(left.controls, Button::Secondary));
    CHECK(left.grip.pose.position.x == doctest::Approx(-0.25));
    CHECK(left.aim.pose.position.y == doctest::Approx(1.15));

    const HandState& right = data.hands[1];
    CHECK(hands);
    CHECK(right.source == HandSource::Hand);
    REQUIRE(right.joints.active);
    // The browser's 25 joints after the palm, which is made half way along the middle finger's first bone.
    CHECK(right.joints.joints[1].position.y == doctest::Approx(1.0));
    CHECK(right.joints.joints[25].position.y == doctest::Approx(1.0 + 24.0 / 128.0));
    CHECK(right.joints.joints[0].position.y == doctest::Approx(1.0 + 10.5 / 128.0));
    CHECK(right.joints.joints[0].radius == doctest::Approx(1.0 / 128.0));
    CHECK(right.aim.pose.position.x == doctest::Approx(0.2));
}

TEST_CASE("webxr: a pointer that lives while pinched is an aim that pulls the trigger") {
    std::vector<double> frame(web::kFrameSize, 0.0);
    frame[0] = web::kFrameVersion;
    frame[7] = 2;
    // Two pointers with no side: the first takes the right hand, the second the left.
    for (std::size_t i = 0; i < 2; ++i) {
        double* s = source_of(frame, i);
        s[1] = static_cast<double>(web::RayMode::TransientPointer);
        put_pose(s + kAimAt, static_cast<double>(i + 1), 0, 0);
    }
    FrameData data;
    bool hands = false;
    REQUIRE(web::decode_frame(frame.data(), frame.size(), data, hands));
    CHECK_FALSE(hands);
    CHECK(data.hands[1].source == HandSource::Controller);
    CHECK(data.hands[1].aim.pose.position.x == doctest::Approx(1));
    CHECK(data.hands[1].controls.trigger == 1.0f);
    CHECK(data.hands[0].aim.pose.position.x == doctest::Approx(2));

    // Over a controller the gaze gives the aim, and pulls its trigger only while it is pinched.
    double* held = source_of(frame, 0);
    held[0] = 2;  // right
    held[1] = static_cast<double>(web::RayMode::TrackedPointer);
    put_pose(held + kGripAt, 5, 0, 0);
    put_pose(held + kAimAt, 5, 0, 0);
    double* gaze = source_of(frame, 1);
    gaze[0] = 2;
    gaze[1] = static_cast<double>(web::RayMode::Gaze);
    data = FrameData{};
    REQUIRE(web::decode_frame(frame.data(), frame.size(), data, hands));
    CHECK(data.hands[1].grip.pose.position.x == doctest::Approx(5));
    CHECK(data.hands[1].aim.pose.position.x == doctest::Approx(2));
    CHECK(data.hands[1].controls.trigger == 0.0f);
    gaze[3] = 1;
    gaze[kButtonsAt] = 1;
    gaze[kButtonsAt + 1] = 3;
    data = FrameData{};
    REQUIRE(web::decode_frame(frame.data(), frame.size(), data, hands));
    CHECK(data.hands[1].controls.trigger == 1.0f);
    CHECK(data.hands[0].source == HandSource::None);
}

TEST_CASE("webxr: what a page can get wrong") {
    const Fixture from = fixture();
    FrameData data;
    bool hands = false;
    CHECK_FALSE(web::decode_frame(from.frame.data(), from.frame.size() - 1, data, hands));
    CHECK_FALSE(web::decode_frame(nullptr, 0, data, hands));
    std::vector<double> frame = from.frame;
    frame[0] = 2;  // another version of the glue
    CHECK_FALSE(web::decode_frame(frame.data(), frame.size(), data, hands));

    const double wrong[] = {std::numeric_limits<double>::quiet_NaN(), std::numeric_limits<double>::infinity(), -1.0e300,
                            1.0e300};
    for (const double bad : wrong) {
        CAPTURE(bad);
        std::vector<double> all(web::kFrameSize, bad);
        all[0] = web::kFrameVersion;
        data = FrameData{};
        REQUIRE(web::decode_frame(all.data(), all.size(), data, hands));
        CHECK(data.layer.width >= 0);
        CHECK(data.layer.width <= 16384);
        CHECK(std::isfinite(data.head.position.x));
        for (const Eye& eye : data.eyes) {
            CHECK(std::isfinite(eye.fov.left));
            CHECK(eye.fov.left < eye.fov.right);
        }
        for (const HandState& hand : data.hands) {
            CHECK(hand.controls.trigger >= 0.0f);
            CHECK(hand.controls.trigger <= 1.0f);
            CHECK(std::isfinite(hand.aim.pose.position.x));
        }
    }
    // A hand seen in part is a hand not seen.
    frame = from.frame;
    source_of(frame, 1)[kGripAt + 2 * web::kPoseSize + 3 * (web::kPoseSize + 1)] = 0;
    data = FrameData{};
    REQUIRE(web::decode_frame(frame.data(), frame.size(), data, hands));
    CHECK_FALSE(data.hands[1].joints.active);
    // One view (a phone held as a window): both eyes are it.
    frame = from.frame;
    frame[6] = 1;
    data = FrameData{};
    REQUIRE(web::decode_frame(frame.data(), frame.size(), data, hands));
    CHECK(data.eyes[1].pose.position.x == data.eyes[0].pose.position.x);
    CHECK(data.layer.eyes[1].x == data.layer.eyes[0].x);
    CHECK(frame[kViewsAt + kViewportAt + 2] == 1024);
}

TEST_CASE("webxr: the session waits for the button, runs, loses the focus and ends") {
    Installed here;
    FakePage& page = *here.page;
    Session session;
    SessionOptions options;
    options.page.buttonText = "Enter VR";
    REQUIRE(session.start(options));
    CHECK(session.pending());
    CHECK(session.state() == SessionState::Off);
    CHECK(page.asked["mode"] == "immersive-vr");
    CHECK(page.asked["optional"] == Json::array({"local-floor", "hand-tracking"}));
    CHECK(page.asked["wait"] == false);
    CHECK(session.info().problem.has_value());
    CHECK(session.info().source == "browser");
    session.relabel("Entrar");
    session.relabel("Entrar");
    CHECK(page.labels == std::vector<std::string>{"Entrar"});
    CHECK_FALSE(session.begin_frame());

    page.said["phase"] = "running";
    page.silent = true;
    session.poll();
    CHECK_FALSE(session.pending());
    CHECK(session.state() == SessionState::Waiting);  // no frame yet
    CHECK_FALSE(session.begin_frame());
    page.silent = false;
    {
        Frame frame = session.begin_frame();
        REQUIRE(frame);
        CHECK(frame.data().layer.framebuffer == 7);
    }
    session.poll();
    CHECK(session.state() == SessionState::Focused);
    const Info info = session.info();
    CHECK(info.runtimeName == "WebXR");
    CHECK(info.handTracking);
    CHECK(info.profiles[0] == "generic-trigger-squeeze-thumbstick");
    CHECK(info.eyeWidth == 1024);
    CHECK(info.floorOrigin);

    session.haptic(Hand::Right, 0.5f, 0.1f);
    CHECK(page.vibrated.size() == 1);
    page.said["visibility"] = "visible-blurred";
    session.poll();
    CHECK(session.state() == SessionState::Visible);
    session.haptic(Hand::Right, 0.5f, 0.1f);
    CHECK(page.vibrated.size() == 1);  // a game without the focus vibrates nothing
    page.said["visibility"] = "hidden";
    session.poll();
    CHECK(session.state() == SessionState::Waiting);

    page.said["recentred"] = 1;
    CHECK(session.poll().recentred);
    page.said["phase"] = "ended";
    page.said["closedByBrowser"] = true;
    const PollResult last = session.poll();
    CHECK(last.closedByRuntime);
    CHECK(session.state() == SessionState::Off);
    CHECK_FALSE(session.pending());
}

TEST_CASE("webxr: stop, a failed session, a lost context") {
    Installed here;
    FakePage& page = *here.page;
    Session session;
    SessionOptions options;
    options.origin = OriginSpace::Stage;
    options.handTracking = false;
    options.page.augmented = true;
    options.page.buttonOnly = true;
    options.page.framebufferScale = 9.0f;
    page.said["ar"] = "yes";
    REQUIRE(session.start(options));
    CHECK(page.asked["mode"] == "immersive-ar");
    CHECK(page.asked["optional"] == Json::array({"local-floor", "bounded-floor"}));
    CHECK(page.asked["wait"] == true);
    CHECK(page.asked["scale"] == 2.0);
    session.stop();  // it was only waiting for the click
    CHECK(page.ended == 1);
    session.poll();
    CHECK(session.state() == SessionState::Off);
    CHECK_FALSE(session.pending());

    page.said["phase"] = "armed";
    REQUIRE(session.start(options));
    page.said["phase"] = "failed";
    page.said["problem"] = "no reference space";
    page.said["hint"] = "reload";
    session.poll();
    CHECK(session.state() == SessionState::Error);
    CHECK(session.error().message == "no reference space");

    page.said["phase"] = "armed";
    page.said["problem"] = "";
    REQUIRE(session.start(options));
    page.said["phase"] = "running";
    page.said["contextLost"] = true;
    session.poll();
    CHECK(session.state() == SessionState::Lost);
    CHECK_FALSE(session.error().message.empty());
}

TEST_CASE("webxr: a page with no headset says what to do") {
    for (const auto& [key, value, word] : {std::tuple<const char*, Json, const char*>{"secure", false, "https"},
                                           {"api", false, "WebXR"},
                                           {"policy", false, "xr-spatial-tracking"},
                                           {"vr", "no", "immersive"}}) {
        CAPTURE(key);
        Installed here;
        here.page->said["phase"] = "idle";
        here.page->said[key] = value;
        Session session;
        const Result<void> started = session.start({});
        REQUIRE_FALSE(started);
        CHECK(started.error().to_string().find(word) != std::string::npos);
        CHECK_FALSE(started.error().hint.empty());
        CHECK(here.page->asked.is_null());
        CHECK(probe({}).problem.has_value());
    }
    // A status that is not JSON, or has the wrong types, is no headset and no crash.
    Installed here;
    here.page->said = Json::parse(R"({"secure": "yes", "phase": 7, "width": "wide", "profiles": 3})");
    Session session;
    CHECK_FALSE(session.start({}));
}

TEST_CASE("webxr: the planes and meshes of the page are the room, when the game wants it") {
    Installed installed;
    FakePage& page = *installed.page;
    Session session;
    SessionOptions options;
    options.room = true;
    REQUIRE(session.start(options).ok());
    const auto has = [&](const char* feature) {
        const Json& optional = page.asked.at("optional");
        return std::find(optional.begin(), optional.end(), Json(feature)) != optional.end();
    };
    CHECK(has("plane-detection"));
    CHECK(has("mesh-detection"));
    page.said["phase"] = "running";
    const auto frame = [&] {
        session.poll();
        Frame f = session.begin_frame();
        REQUIRE(f);
        REQUIRE(f.end().ok());
    };
    page.roomSays = R"({"pieces": [
        {"id": "plane-1", "label": "table", "position": [0, 0.75, -1],
         "polygon": [[-0.6, -0.4], [0.6, -0.4], [0.6, 0.4], [-0.6, 0.4]]},
        {"id": "plane-2", "label": "no such thing", "position": [0, 0, 0], "size": [1, 0, 1]},
        {"id": "mesh-3", "label": "mesh", "position": [0, 0, 0],
         "mesh": {"vertices": [0,0,0, 1,0,0, 0,0,1], "indices": [0,2,1]}},
        {"id": "mesh-4", "label": "mesh", "position": [0, 0, 0],
         "mesh": {"vertices": [0,0,0, 1,0,0, 0,0,1], "indices": [0,2,7]}}]})";
    frame();
    CHECK(page.roomAsked == 0);  // nothing is read for a game that did not ask
    CHECK(!session.room());
    session.set_room_wanted(true);
    frame();
    const real_room::RoomPtr first = session.room();
    REQUIRE(first);
    REQUIRE(first->pieces.size() == 2);  // the two that are wrong are left out, each on its own
    CHECK(first->find("plane-1")->size.x == doctest::Approx(1.2f));
    CHECK(first->find("mesh-3")->mesh());
    frame();
    CHECK(session.room() == first);  // "": nothing new
    page.roomSays = "not JSON";
    frame();
    CHECK(session.room() == first);
    session.set_room_wanted(false);
    CHECK(!session.room());
    // Back from a menu: the page says "" (nothing changed since it last told), and the room is still the one it told.
    page.roomSays = "";
    frame();
    session.set_room_wanted(true);
    CHECK(session.room() == first);
    frame();
    CHECK(session.room() == first);
    session.close();
}

TEST_CASE("webxr: anchors go to the page inside a frame and come back checked") {
    Installed installed;
    FakePage& page = *installed.page;
    Session session;
    anchors::Request make;
    make.name = "poster";
    make.position = {0, 1, -2};
    SessionOptions options;
    REQUIRE(session.start(options).ok());
    CHECK_FALSE(session.anchor_request(make));  // a game without the setting asks the browser for none
    session.close();

    options.anchors = true;
    REQUIRE(session.start(options).ok());
    const Json& optional = page.asked.at("optional");
    CHECK(std::find(optional.begin(), optional.end(), Json("anchors")) != optional.end());
    REQUIRE(session.anchor_request(make));  // before the player entered: kept for the first frame
    page.said["phase"] = "running";
    const auto frame = [&] {
        session.poll();
        Frame f = session.begin_frame();
        REQUIRE(f);
        REQUIRE(f.end().ok());
    };
    page.anchorsSay = R"({"anchors": [{"name": "poster", "state": "tracked", "position": [0, 1, -2],
                                      "rotation": [0, 0, 0, 1], "saved": "uuid-1"}]})";
    frame();
    const Json asked = Json::parse(page.anchorAsks.back());
    REQUIRE(asked.size() == 1);
    CHECK(asked[0]["do"] == "create");
    CHECK(asked[0]["name"] == "poster");
    CHECK(asked[0]["position"] == Json::array({0.0, 1.0, -2.0}));
    const anchors::SetPtr first = session.anchors();
    REQUIRE(first);
    REQUIRE(first->find("poster"));
    CHECK(first->find("poster")->state == anchors::State::Tracked);
    CHECK(first->find("poster")->saved == "uuid-1");
    for (const char* wrong : {"", "not JSON", R"({"anchors": [{"name": "x", "state": "asleep"}]})",
                              R"({"anchors": [{"name": "x", "state": "tracked", "position": [0, 1e9, 0]}]})"}) {
        page.anchorsSay = wrong;
        frame();
        CHECK(session.anchors() == first);
    }
    CHECK(page.anchorAsks.back().empty());  // nothing asked since
    // The page's answers that change nothing else come through too: a number on the anchor, or a reply.
    page.anchorsSay = R"({"anchors": [{"name": "poster", "state": "tracked", "position": [0, 1, -2],
                                      "rotation": [0, 0, 0, 1], "saved": "uuid-1", "answers": {"saved": 7}}],
                          "replies": [{"number": 8, "name": "nothing", "removed": true}]})";
    frame();
    const auto answered = anchors::changes(first, session.anchors());
    REQUIRE(answered.size() == 2);
    CHECK(answered[0].kind == anchors::Change::Kind::Saved);
    CHECK(answered[1].kind == anchors::Change::Kind::Removed);
    CHECK(answered[1].name == "nothing");
    session.close();
    CHECK(!session.anchors());
}

TEST_CASE("webxr: what the player gave is what the running session enabled") {
    Installed installed;
    FakePage& page = *installed.page;
    Session session;
    SessionOptions options;
    REQUIRE(session.start(options).ok());
    CHECK(session.access(Need::Room) == Access::Unavailable);  // a game without the setting never asks
    CHECK(session.access(Need::Anchors) == Access::Unavailable);
    session.close();

    options.room = true;
    options.anchors = true;
    REQUIRE(session.start(options).ok());
    CHECK(session.access(Need::Room) == Access::Asking);  // the browser asks when the player enters
    page.said["phase"] = "running";
    page.said["features"] = {"local-floor", "plane-detection"};
    session.poll();
    CHECK(session.access(Need::Room) == Access::Granted);
    CHECK(session.access(Need::Anchors) == Access::Unavailable);
    page.said["features"] = {"anchors"};
    session.poll();
    CHECK(session.access(Need::Room) == Access::Unavailable);
    CHECK(session.access(Need::Anchors) == Access::Granted);
    page.said.erase("features");  // a browser that does not say: what was asked for is taken as there
    session.poll();
    CHECK(session.access(Need::Room) == Access::Granted);
    session.close();
}

TEST_CASE("webxr: the depth and the light are read only when they are wanted, from a session that sees through") {
    Installed installed;
    FakePage& page = *installed.page;
    Session session;
    SessionOptions options;
    options.depth = true;
    options.light = true;
    const auto asked = [&](const char* feature) {
        const Json& optional = page.asked.at("optional");
        return std::find(optional.begin(), optional.end(), Json(feature)) != optional.end();
    };
    REQUIRE(session.start(options).ok());
    CHECK_FALSE(asked("depth-sensing"));  // an immersive-vr session shows nothing real
    CHECK_FALSE(asked("light-estimation"));
    session.close();

    options.page.augmented = true;
    page.said["ar"] = "yes";
    REQUIRE(session.start(options).ok());
    CHECK(asked("depth-sensing"));
    CHECK(asked("light-estimation"));
    page.said["phase"] = "running";
    page.said["features"] = {"local-floor", "depth-sensing", "light-estimation"};
    const auto frame = [&] {
        session.poll();
        Frame f = session.begin_frame();
        REQUIRE(f);
        FrameData data = f.data();
        REQUIRE(f.end().ok());
        return data;
    };
    page.depthSays = {2, 1, 1.5f, 0, 2.5f, 3};
    page.lightSays = {1, 2, 3, 0, 0, -1, 4, 5, 600, 0, std::sqrt(0.5), 0, std::sqrt(0.5)};
    const FrameData idle = frame();
    CHECK(page.depthAsked == 0);
    CHECK(page.lightAsked == 0);
    CHECK_FALSE(idle.depth.picture);
    CHECK_FALSE(idle.light.valid);
    CHECK(session.info().environmentDepth);
    CHECK(session.info().environmentDepthWithoutHands);
    CHECK(session.info().lightEstimation);

    session.set_depth_wanted(true, true);
    session.set_light_wanted(true);
    const FrameData seen = frame();
    REQUIRE(seen.depth.picture);
    CHECK(seen.depth.picture->width == 2);
    CHECK(seen.depth.picture->height == 1);
    CHECK(seen.depth.picture->meters == std::vector<float>{1.5f, 0.0f, 2.5f, 3.0f});
    CHECK(seen.depth.views[1].pose.position.x == seen.eyes[1].pose.position.x);
    CHECK(seen.depth.views[1].left == seen.eyes[1].fov.left);
    REQUIRE(seen.light.valid);
    CHECK(seen.light.ambient.y == doctest::Approx(2 * real_light::kShAverage));
    REQUIRE(seen.light.hasMain);
    CHECK(seen.light.toMain.x == doctest::Approx(-1.0));  // the probe's space is turned a quarter
    CHECK(seen.light.mainColor.z == 16.0f);               // what a page says is bounded
    CHECK(frame().depth.picture->serial != seen.depth.picture->serial);

    // A picture that says more than it holds, and a browser that hands the depth to the GPU alone.
    page.depthSays = {160, 160, 1.0f};
    CHECK_FALSE(frame().depth.picture);
    page.said["depthUsage"] = "gpu-optimized";
    session.poll();
    CHECK_FALSE(session.info().environmentDepth);
    session.close();
}
