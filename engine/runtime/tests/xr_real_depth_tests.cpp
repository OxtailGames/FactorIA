// Real things in front of virtual ones (M124, docs/XR_MIXED_REALITY.md): the simulated headset measures a depth of its
// surroundings, and the eyes' pictures lose what is behind it, in colour and in coverage. It also estimates the room's
// light, which lights the eyes where XROrigin.lightEstimation asks.
#include <doctest.h>

#include <array>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/platform/xr_hands.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/world.h"
#include "xr_real_sense.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kDt = 1.0 / 60.0;
constexpr const char* kCard =
    R"({"id":"card","components":{"Transform":{"position":[0,1.6,-2],"scale":[0.8,0.8,0.01]},
        "MeshRenderer":{"mesh":"cube","color":"#ff2010"}}})";

struct Scene {
    stdfs::path dir = fs::make_temp_dir("fa_xr_depth_test").value();

    explicit Scene(const std::string& entities = kCard, const std::string& origin = R"("background":"passthrough")",
                   const std::string& xr = R"("stereo":"auto")", const std::string& camera = "") {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Depth","id":"com.example.depth",
              "mainScene":"main.scene.json","display":{"width":200,"height":200},"xr":{)" +
                                 xr + "}}");
        put("main.scene.json", R"({"format":"factoria.scene/1","entities":[{"id":"player","components":{"Transform":{},
            "XROrigin":{)" + origin +
                                   R"(}},"children":[{"id":"head","components":{"Transform":{"position":[0,1.6,0]},
            "Camera":{"projection":"perspective"})" +
                                   camera + "}}]}," + entities + "]}");
    }
    ~Scene() {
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
        return c;
    }
};

Json call(Engine& e, const char* command, const Json& args = Json::object()) {
    auto r = e.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

struct Shot {
    Image left, right;
    int drawCalls = 0;
    std::string passes;  // the names of the frame graph's, in order
    Json info;
};

// The simulated headset's two eyes after some frames, with `depth` measured. False without graphics.
bool shoot(const Scene& scene, Shot& out, const Json& depth, const Json& more = Json::object(), int frames = 4) {
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(scene.config(), nullptr, &err), err);
    if (!e.renderer()) {
        MESSAGE("no graphics on this machine: skipped");
        return false;
    }
    Json args = {{"position", {0, 1.6, 0}}, {"size", {200, 200}}, {"depth", depth}};
    for (auto it = more.begin(); it != more.end(); ++it) args[it.key()] = it.value();
    call(e, "xr.simulate", args);
    for (int i = 0; i < frames; ++i) e.frame(kDt);
    REQUIRE_MESSAGE(e.renderer()->capture_eye(0, out.left, &err), err);
    REQUIRE_MESSAGE(e.renderer()->capture_eye(1, out.right, &err), err);
    const RenderStats stats = e.renderer()->stats(true);
    out.drawCalls = stats.drawCalls;
    out.passes.clear();
    for (const RenderStats::PassTime& pass : stats.passes) out.passes += pass.name + "\n";
    out.info = call(e, "xr.info");
    return true;
}

struct Px {
    int r = 0, g = 0, b = 0, a = 0;
};

Px at(const Image& image, int x, int y) {
    const std::uint8_t* p = image.rgba.data() + (std::size_t(y) * std::size_t(image.width) + std::size_t(x)) * 4;
    return {p[0], p[1], p[2], p[3]};
}

// Pixels with any colour or coverage.
int covered(const Image& image) {
    int count = 0;
    for (std::size_t i = 0; i < image.rgba.size(); i += 4)
        if (image.rgba[i] > 2 || image.rgba[i + 1] > 2 || image.rgba[i + 2] > 2 || image.rgba[i + 3] > 2) ++count;
    return count;
}

int differing(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height) return -1;
    int count = 0;
    for (std::size_t i = 0; i < a.rgba.size(); ++i)
        if (a.rgba[i] != b.rgba[i]) ++count;
    return count;
}

// Something 1 m away on the left half of what is measured, nothing but a far wall on the right.
Json left_half(float meters = 1.0f, float behind = 5.0f) {
    return {{"meters", behind}, {"boxes", {{{"at", {0, 0, 0.5, 1}}, {"meters", meters}}}}};
}

}  // namespace

TEST_CASE("xr depth: a real thing nearer than a virtual one hides it, in every path of the eyes") {
    struct Path {
        const char* xr;
        const char* camera;
    };
    for (const Path path : {Path{R"("stereo":"onePass","msaa":1)", ""}, Path{R"("stereo":"twoPass","msaa":1)", ""},
                            Path{R"("stereo":"onePass","msaa":4)", ""},
                            Path{R"("stereo":"twoPass","msaa":4)", R"(,"PostProcess":{"ssaoEnabled":true})"}}) {
        CAPTURE(path.xr);
        const Scene scene(kCard, R"("background":"passthrough")", path.xr, path.camera);
        Shot shot;
        if (!shoot(scene, shot, left_half())) return;
        for (const Image* eye : {&shot.left, &shot.right}) {
            const Px hidden = at(*eye, 90, 100), seen = at(*eye, 110, 100);
            INFO("hidden " << hidden.r << " " << hidden.a << ", seen " << seen.r << " " << seen.a);
            CHECK(hidden.r <= 2);
            CHECK(hidden.a <= 2);
            CHECK(seen.r > 40);
            CHECK(seen.a == 255);
        }
    }
}

TEST_CASE("xr depth: what is behind the virtual thing, or not measured, hides nothing") {
    const Scene scene;
    Shot plain, far, nothing;
    if (!shoot(scene, plain, false)) return;
    REQUIRE(shoot(scene, far, {{"meters", 5}}));
    REQUIRE(shoot(scene, nothing, {{"meters", 0}}));
    CHECK(at(plain.left, 100, 100).a == 255);
    CHECK(differing(plain.left, far.left) == 0);
    CHECK(differing(plain.right, far.right) == 0);
    CHECK(differing(plain.left, nothing.left) == 0);
    CHECK(plain.info["environmentDepth"]["on"] == false);
    CHECK(far.info["environmentDepth"]["on"] == true);
    CHECK(far.info["environmentDepth"]["available"] == true);
    CHECK(far.info["environmentDepth"]["handsCanBeLeftOut"] == true);
}

TEST_CASE("xr depth: glass, particles and sprites behind a real thing are hidden too") {
    const std::string things = std::string(kCard) + R"(,
        {"id":"glass","components":{"Transform":{"position":[0.3,1.9,-1.5],"scale":[0.4,0.4,0.01]},
         "MeshRenderer":{"mesh":"cube","color":"#ffffff80"}}},
        {"id":"sign","components":{"Transform":{"position":[-0.4,1.2,-1.5]},"Sprite":{"size":[0.3,0.3]}}},
        {"id":"dust","components":{"Transform":{"position":[0,1.6,-2]},"ParticleEmitter":
         {"is3D":true,"rate":0,"burst":40,"lifetime":10,"speed":0.3,"spread":180,"gravity":[0,0,0],"startSize":0.3,
          "endSize":0.3,"startColor":"#60606080","endColor":"#60606080"}}})";
    for (const char* xr : {R"("stereo":"onePass")", R"("stereo":"twoPass","msaa":4)"}) {
        CAPTURE(xr);
        const Scene scene(things, R"("background":"passthrough")", xr);
        Shot without, with;
        if (!shoot(scene, without, false, Json::object(), 10)) return;
        REQUIRE(shoot(scene, with, {{"meters", 1}}, Json::object(), 10));
        CHECK(covered(without.left) > 2000);
        CHECK(covered(with.left) == 0);
        CHECK(covered(with.right) == 0);
    }
}

TEST_CASE("xr depth: the edge of a real thing is soft, and the depth is read from where it was measured") {
    const Scene scene;
    Shot coarse, shifted;
    Json depth = left_half();
    depth["size"] = {32, 32};
    if (!shoot(scene, coarse, depth)) return;
    int partly = 0;
    for (int x = 90; x <= 110; ++x) {
        const int a = at(coarse.left, x, 100).a;
        if (a > 10 && a < 245) ++partly;
    }
    CHECK(partly >= 2);
    CHECK(partly <= 12);
    CHECK(at(coarse.left, 85, 100).a == 0);
    CHECK(at(coarse.left, 115, 100).a == 255);
    // Cameras 10 cm to the right of the eyes: the middle of their picture is at tan 0.1 from an eye, 10 pixels right.
    Json moved = left_half();
    moved["offset"] = {0.1, 0, 0};
    REQUIRE(shoot(scene, shifted, moved));
    CHECK(at(shifted.left, 105, 100).a == 0);
    CHECK(at(shifted.left, 115, 100).a == 255);
}

TEST_CASE("xr depth: the player's hands hide virtual things unless the scene asks otherwise") {
    // A controller 50 cm ahead, and the depth of it in the middle of the picture.
    const Json depth = {{"meters", 5}, {"boxes", {{{"at", {0.48, 0.48, 0.52, 0.52}}, {"meters", 0.5}}}}};
    const Json hand = {{"hands", {{"right", {{"position", {0, 1.6, -0.5}}}}}}};
    const Scene with;
    const Scene without(kCard, R"("background":"passthrough","realOcclusionHands":false)");
    Shot hidden, shown;
    if (!shoot(with, hidden, depth, hand)) return;
    REQUIRE(shoot(without, shown, depth, hand));
    CHECK(at(hidden.left, 100, 100).a == 0);
    CHECK(at(shown.left, 100, 100).a == 255);
}

TEST_CASE("xr depth: exactly the measured samples that lie on a hand are taken out") {
    // A surface 50 cm away from two turned views with lopsided angles; a tracked hand and a controller in front of them.
    real_depth::Frame frame;
    auto picture = std::make_shared<real_depth::Picture>();
    picture->width = 48;
    picture->height = 32;
    picture->meters.assign(2 * 48 * 32, 0.5f);
    frame.picture = picture;
    for (std::size_t n = 0; n < 2; ++n) {
        real_depth::View& v = frame.views[n];
        v.pose.position = {n == 0 ? -0.03f : 0.03f, 1.6f, 0.0f};
        v.pose.orientation = Quat::from_euler_deg({-8.0f, 17.0f, 12.0f});
        v.left = -0.9f;
        v.right = 0.5f;
        v.up = 0.6f;
        v.down = -0.8f;
    }
    // Where a point of view 0 is in the world: `x` and `y` tangents from straight ahead, `z` metres deep.
    const auto seen_at = [&](float x, float y, float z) {
        return frame.views[0].pose.position + frame.views[0].pose.orientation.rotate(Vec3{x * z, y * z, -z});
    };
    std::array<xr::HandState, xr::kHandCount> hands{};
    xr::Pose wrist;
    wrist.position = seen_at(0.1f, -0.1f, 0.52f);
    hands[0].joints = xr::make_hand(xr::Hand::Left, wrist, xr::Gesture::Open, 1.0f);
    REQUIRE(hands[0].joints.active);
    hands[1].grip.pose.position = seen_at(-0.6f, 0.3f, 0.47f);
    hands[1].grip.pose.positionValid = true;
    const auto expected = [&](const std::array<xr::HandState, xr::kHandCount>& with) {
        std::vector<float> out = picture->meters;
        for (std::size_t n = 0; n < 2; ++n) {
            const real_depth::View& v = frame.views[n];
            const float l = det::tan(v.left), r = det::tan(v.right), u = det::tan(v.up), d = det::tan(v.down);
            for (int y = 0; y < 32; ++y) {
                for (int x = 0; x < 48; ++x) {
                    const Vec3 ray{l + (r - l) * ((static_cast<float>(x) + 0.5f) / 48.0f),
                                   u + (d - u) * ((static_cast<float>(y) + 0.5f) / 32.0f), -1.0f};
                    const Vec3 p = v.pose.position + v.pose.orientation.rotate(ray * 0.5f);
                    bool hit = false;
                    if (with[0].joints.active)
                        for (const xr::Joint& j : with[0].joints.joints)
                            hit = hit || length(p - j.position) <= j.radius + 0.03f;
                    if (with[1].grip.pose.positionValid) hit = hit || length(p - with[1].grip.pose.position) <= 0.08f;
                    if (hit) out[n * 48 * 32 + static_cast<std::size_t>(y * 48 + x)] = 0.0f;
                }
            }
        }
        return out;
    };
    const real_depth::Frame cut = xr_without_hands(frame, hands);
    REQUIRE(cut.picture);
    CHECK(cut.picture->serial != picture->serial);
    const std::vector<float> want = expected(hands);
    CHECK(cut.picture->meters == want);
    int gone = 0;
    for (float m : want) gone += m == 0.0f ? 1 : 0;
    CHECK(gone > 60);
    CHECK(gone < 1500);
    // A controller held where the measure was taken from reaches anywhere in the picture.
    hands[0] = {};
    hands[1].grip.pose.position = seen_at(0.0f, 0.0f, 0.05f);
    const real_depth::Frame near_eye = xr_without_hands(frame, hands);
    REQUIRE(near_eye.picture);
    CHECK(near_eye.picture->meters == expected(hands));
    // One behind the view takes nothing, and the picture is handed back as it was.
    hands[1].grip.pose.position = seen_at(0.0f, 0.0f, -0.5f);
    CHECK(xr_without_hands(frame, hands).picture == frame.picture);
}

TEST_CASE("xr depth: off, or in a world of its own, the eyes are drawn as without it, in as many draws") {
    Shot plain, off, own, ownMeasured, on;
    const Scene mixed;
    if (!shoot(mixed, plain, false)) return;
    const Scene switchedOff(kCard, R"("background":"passthrough","realOcclusion":false)");
    REQUIRE(shoot(switchedOff, off, {{"meters", 1}}));
    CHECK(differing(plain.left, off.left) == 0);
    CHECK(off.drawCalls == plain.drawCalls);
    CHECK(off.passes == plain.passes);
    CHECK_FALSE(plain.passes.empty());
    CHECK(off.info["environmentDepth"]["on"] == false);
    const Scene world(kCard, R"("background":"scene")");
    REQUIRE(shoot(world, own, false));
    REQUIRE(shoot(world, ownMeasured, {{"meters", 1}}));
    CHECK(differing(own.left, ownMeasured.left) == 0);
    CHECK(ownMeasured.drawCalls == own.drawCalls);
    CHECK(ownMeasured.passes == own.passes);
    // And with it: two draws for each eye.
    REQUIRE(shoot(mixed, on, {{"meters", 1}}));
    CHECK(on.drawCalls == plain.drawCalls + 4);
}

TEST_CASE("xr depth: what xr.simulate is given is checked") {
    const Scene scene;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(scene.config(), nullptr, &err), err);
    for (const Json& bad : {Json("near"), Json{{"meter", 2}}, Json{{"meters", -1}}, Json{{"size", {4096, 4096}}},
                            Json{{"boxes", {{{"at", {0, 0, 1}}, {"meters", 1}}}}}}) {
        CAPTURE(bad.dump());
        const auto refused = e.commands().call("xr.simulate", {{"depth", bad}});
        CHECK_FALSE(refused.ok);
    }
}

namespace {

constexpr const char* kLit =
    R"({"id":"card","components":{"Transform":{"position":[0,1.6,-2],"scale":[0.8,0.8,0.01]},
        "MeshRenderer":{"mesh":"cube","color":"#ffffff"}}},
       {"id":"sun","components":{"Transform":{"rotation":[0,180,0]},"Light":{"type":"directional","intensity":1}}})";
constexpr const char* kLitOrigin = R"("background":"passthrough","lightEstimation":true)";
constexpr int kUnlit = 6;  // a face no light reaches is (4, 4, 5) after the tonemap, not quite black

struct Lit {
    Engine e;
    Image image;
    // The middle of the left eye after `frames` more frames.
    Px after(const Json& light, int frames = 150) {
        std::string err;
        call(e, "xr.simulate", {{"position", {0, 1.6, 0}}, {"size", {64, 64}}, {"light", light}});
        for (int i = 0; i < frames; ++i) e.frame(kDt);
        REQUIRE_MESSAGE(e.renderer()->capture_eye(0, image, &err), err);
        return at(image, 32, 32);
    }
};

bool start(Lit& lit, const Scene& scene) {
    std::string err;
    REQUIRE_MESSAGE(lit.e.init(scene.config(), nullptr, &err), err);
    if (lit.e.renderer()) return true;
    MESSAGE("no graphics on this machine: skipped");
    return false;
}

}  // namespace

TEST_CASE("xr light: the room's colours and direction light the eyes, and the scene's own come back") {
    for (const char* xr : {R"("stereo":"onePass")", R"("stereo":"twoPass","msaa":4)"}) {
        CAPTURE(xr);
        const Scene scene(kLit, kLitOrigin, xr);
        Lit lit;
        if (!start(lit, scene)) return;
        const Px own = lit.after(false, 4);
        const Image ownImage = lit.image;
        CHECK(own.r > 60);
        CHECK(std::abs(own.r - own.b) < 30);
        // All of it from where the player stands, red, with no ambient.
        const Px red = lit.after({{"ambient", {0, 0, 0}}, {"direction", {0, 0, 1}}, {"color", {1, 0, 0}}});
        CHECK(red.r > 60);
        CHECK(red.g <= kUnlit);
        CHECK(red.b <= kUnlit);
        CHECK(red.a == 255);
        // From behind the card: the face the eyes see is not lit by it.
        const Px behind = lit.after({{"ambient", {0, 0, 0}}, {"direction", {0, 0, -1}}, {"color", {1, 0, 0}}});
        CHECK(behind.r <= kUnlit);
        // No direction brighter than the rest: the ambient colour lights alone, and the sun is out.
        const Px green = lit.after({{"ambient", {0, 0.5, 0}}});
        CHECK(green.g > 60);
        CHECK(green.r <= kUnlit);
        CHECK(green.b <= kUnlit);
        CHECK(lit.e.world().settings().ambientLight.g == lit.e.world().settings().ambientLight.r);
        const Px back = lit.after(false);
        CHECK(back.r == own.r);
        CHECK(differing(lit.image, ownImage) == 0);
    }
}

TEST_CASE("xr light: a scene without a directional light gets the room's, and cameras that are not eyes do not") {
    const Scene scene(
        R"({"id":"card","components":{"Transform":{"position":[0,1.6,-2],"scale":[0.8,0.8,0.01]},
            "MeshRenderer":{"mesh":"cube","color":"#ffffff"}}})",
        kLitOrigin);
    Lit lit;
    if (!start(lit, scene)) return;
    std::string err;
    Renderer::CameraCapture spec;
    spec.camera = lit.e.world().find("head");
    spec.width = spec.height = 64;
    Image before, after;
    lit.after(false, 4);
    REQUIRE_MESSAGE(lit.e.renderer()->capture_camera(lit.e.world(), spec, before, &err), err);
    const Px red = lit.after({{"ambient", {0, 0, 0}}, {"direction", {0, 0, 1}}, {"color", {1, 0, 0}}});
    CHECK(red.r > 60);
    CHECK(red.g <= kUnlit);
    REQUIRE_MESSAGE(lit.e.renderer()->capture_camera(lit.e.world(), spec, after, &err), err);
    CHECK(differing(before, after) == 0);
}

TEST_CASE("xr light: without XROrigin.lightEstimation, or in a world of its own, nothing changes and nothing costs") {
    const Json light = {{"ambient", {0, 0, 0}}, {"direction", {0, 0, 1}}, {"color", {1, 0, 0}}};
    for (const char* origin : {R"("background":"passthrough")", R"("background":"scene","lightEstimation":true)"}) {
        CAPTURE(origin);
        const Scene scene(kLit, origin);
        Shot without, with;
        if (!shoot(scene, without, false, Json::object(), 20)) return;
        REQUIRE(shoot(scene, with, false, {{"light", light}}, 20));
        CHECK(differing(without.left, with.left) == 0);
        CHECK(differing(without.right, with.right) == 0);
        CHECK(with.drawCalls == without.drawCalls);
        CHECK(with.passes == without.passes);
        CHECK(with.info["lightEstimation"]["on"] == false);
    }
    // Asked for and there: other colours in as many draws.
    const Scene scene(kLit, kLitOrigin);
    Shot without, with;
    if (!shoot(scene, without, false, Json::object(), 20)) return;
    REQUIRE(shoot(scene, with, false, {{"light", light}}, 20));
    CHECK(differing(without.left, with.left) > 0);
    CHECK(with.drawCalls == without.drawCalls);
    CHECK(with.info["lightEstimation"]["on"] == true);
}
