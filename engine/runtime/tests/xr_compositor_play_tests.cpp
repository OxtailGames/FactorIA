// A headset over an operating system's compositor (visionOS's Compositor Services) through the whole engine: a fake
// compositor::Host and the Mac's own renderer offscreen. What the host is given to show, and from where it was drawn.
#include <doctest.h>

#if defined(__APPLE__)

#include <array>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/platform/xr.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "xr/xr_compositor.h"

using namespace fa;
namespace stdfs = std::filesystem;
namespace compositor = fa::xr::compositor;

namespace {

constexpr double kDt = 1.0 / 60.0;
constexpr u32 kEye = 160;

// The head is at eye height, turned a quarter to the left when a frame begins and looking forward again by the time the
// pictures are drawn (after start_submission): what the eyes show says which of the two poses drew them.
class FakeHost final : public compositor::Host {
public:
    bool room = false;
    bool submitting = false;
    int presents = 0;
    xr::EyeImages shown;
    i64 clock = 1'000, frames = 0;

    std::string system_name() const override { return "a fake headset"; }
    std::string gpu_name() const override { return "a fake GPU"; }
    bool mixed() const override { return room; }
    compositor::LayerState state() override { return compositor::LayerState::Running; }
    i64 now() override { return clock++; }
    Result<void> start_tracking() override { return {}; }
    void stop_tracking() override {}
    bool next_frame(compositor::Timing& timing) override {
        ++frames;
        timing = {};
        timing.presentation = frames * 10'000'000;
        timing.optimalInput = timing.presentation - 5'000'000;
        submitting = false;
        return true;
    }
    void start_update() override {}
    void end_update() override {}
    void wait_until(i64) override {}
    bool start_submission(compositor::Drawable& drawable) override {
        submitting = true;
        drawable.viewCount = 2;
        for (u32 i = 0; i < 2; ++i) {
            // Right, up, back; 90 degrees of view, as the system's matrices have it.
            Mat4 projection;
            projection.at(2, 2) = 0.0f;
            projection.at(2, 3) = -1.0f;
            projection.at(3, 3) = 0.0f;
            drawable.views[i].deviceFromView = Mat4::translate(Vec3{i == 0 ? -0.032f : 0.032f, 0, 0});
            drawable.views[i].projection = projection;
        }
        drawable.width = drawable.height = kEye;
        return true;
    }
    std::optional<Mat4> device_anchor(i64) override {
        const Mat4 up = Mat4::translate(Vec3{0, 1.6f, 0});
        return submitting ? up : up * Mat4::from_quat(Quat::from_euler_deg({0, 90, 0}));
    }
    void present(const xr::EyeImages& images) override {
        ++presents;
        shown = images;
    }
};

struct Installed {
    std::shared_ptr<FakeHost> host = std::make_shared<FakeHost>();
    Installed() { compositor::set_host(host); }
    ~Installed() { compositor::set_host(nullptr); }
};

// A red card ahead, a grey one a quarter turn to the left, and a green square of the screen UI on the panel ahead.
struct Game {
    stdfs::path dir = fs::make_temp_dir("fa_xr_compositor_test").value();

    // `origin`: more fields of the XROrigin.
    explicit Game(const char* xr, const char* origin = "") {
        put("factoria.json", std::string(R"({"format":"factoria.project/1","name":"Room","id":"com.example.room",
              "mainScene":"main.scene.json","display":{"width":200,"height":200},"xr":{"start":"auto")") +
                                 xr + "}}");
        put("main.scene.json", std::string(R"({"format":"factoria.scene/1","entities":[
            {"id":"player","components":{"Transform":{},"XROrigin":{"uiDistance":2)") +
                                   origin + R"(}},"children":[
              {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"}}}]},
            {"id":"red","components":{"Transform":{"position":[0,1.6,-2],"scale":[0.8,0.8,0.01]},
              "MeshRenderer":{"mesh":"cube","color":"#ff2010","unlit":true}}},
            {"id":"grey","components":{"Transform":{"position":[-2,1.6,0],"scale":[0.01,0.8,0.8]},
              "MeshRenderer":{"mesh":"cube","color":"#808080","unlit":true}}},
            {"id":"solid","components":{"Transform":{"position":[100,150]},
              "Sprite":{"size":[60,30],"space":"screen","color":"#10ff20"}}}]})");
    }
    ~Game() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        c.xrWithoutWindow = true;
        return c;
    }
};

struct Seen {
    int red = 0, grey = 0, green = 0, greenNear = 0, empty = 0;
};

}  // namespace

TEST_CASE("xr compositor: the host is given both eyes and their depth, drawn from where the head was last") {
    struct Case {
        const char* what;
        const char* xr;
        bool room, depth;
        const char* origin = "";
    };
    const Case cases[] = {
        {"mixed", "", true, true},
        {"full: auto keeps no depth that nothing draws", "", false, false},
        {"mixed without depth", R"(,"depthLayer":"off")", true, false},
        // The one that shows the room: its rig asks for it behind the scene.
        {"mixed, a passthrough rig", "", true, true, R"(,"background":"passthrough")"},
    };
    for (const Case& c : cases) {
        CAPTURE(std::string(c.what));
        Installed installed;
        FakeHost& host = *installed.host;
        host.room = c.room;
        Game game(c.xr, c.origin);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(game.config(), nullptr, &err), err);
        if (!e.renderer()) {
            MESSAGE("no GPU here: the compositor's pictures are not checked");
            return;
        }
        for (int i = 0; i < 8; ++i) e.frame(kDt);

        const auto info = e.commands().call("xr.info", Json::object());
        REQUIRE_MESSAGE(info.ok, info.error.dump());
        // A mixed space shows the room by the picture's coverage, so it can only for a game that asks for it.
        const bool through = c.room && *c.origin != '\0';
        CHECK(info.result["passthrough"]["available"] == c.room);
        CHECK(info.result["passthrough"]["on"] == through);
        CHECK(info.result["hover"] == false);
        CHECK(host.shown.covered == through);
        CHECK(host.presents >= 6);
        REQUIRE(host.shown.color[0] != nullptr);
        REQUIRE(host.shown.color[1] != nullptr);
        CHECK(host.shown.color[0] != host.shown.color[1]);
        CHECK((host.shown.depth[0] != nullptr) == c.depth);
        CHECK((host.shown.depth[1] != nullptr) == c.depth);
        if (c.depth) CHECK(host.shown.farZ > host.shown.nearZ);

        for (int eye = 0; eye < 2; ++eye) {
            CAPTURE(eye);
            Image picture;
            REQUIRE_MESSAGE(e.renderer()->capture_eye(eye, picture, &err), err);
            REQUIRE(picture.width == static_cast<int>(kEye));
            std::vector<float> depth;
            int width = 0, height = 0;
            if (c.depth) REQUIRE_MESSAGE(e.renderer()->capture_eye_depth(eye, depth, width, height, &err), err);
            Seen seen;
            for (std::size_t i = 0; i < std::size_t(kEye) * kEye; ++i) {
                const int r = picture.rgba[i * 4], g = picture.rgba[i * 4 + 1], b = picture.rgba[i * 4 + 2];
                const bool green = g > 200 && r < 80;
                seen.red += r > 200 && g < 80 ? 1 : 0;
                seen.grey += std::abs(r - 128) < 8 && std::abs(r - g) < 4 && std::abs(r - b) < 4 ? 1 : 0;
                seen.green += green ? 1 : 0;
                if (!c.depth) continue;
                seen.greenNear += green && depth[i] < 1.0f ? 1 : 0;
                seen.empty += depth[i] == 1.0f ? 1 : 0;
            }
            CHECK(seen.red > 100);  // the card ahead: the pose of the latch
            CHECK(seen.grey == 0);  // not the one the frame began with
            CHECK(seen.green > 50);
            std::size_t covered = 0;
            for (std::size_t i = 0; i < std::size_t(kEye) * kEye; ++i) covered += picture.rgba[i * 4 + 3] == 255;
            if (through)
                CHECK(covered + 1000 < std::size_t(kEye) * kEye);  // the room shows where nothing was drawn
            else
                CHECK(covered == std::size_t(kEye) * kEye);
            if (!c.depth) continue;
            CHECK(seen.greenNear * 20 > seen.green * 19);  // the screen UI is not left to the room
            CHECK(seen.empty > 1000);                      // where nothing opaque was drawn
        }
    }
}

#endif
