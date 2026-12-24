// Two eyes (M124): with a headset on, the 3D scene is drawn once per eye into images of the eye's size, the window shows
// the left one, and what does not depend on the eye is done once. Geometry is checked on the pictures of the simulated
// headset: a thin card at a known place lands on the pixel the eye's frustum says.
#include <doctest.h>

#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/image_float.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "renderer_test_access.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kDt = 1.0 / 60.0;

// A head camera under the origin, a sun with shadows and whatever the case adds as children of the origin.
std::string player(const std::string& transform, const std::string& origin, const std::string& children,
                   const std::string& head = "") {
    return R"({"id":"player","components":{"Transform":{)" + transform + R"(},"XROrigin":{)" + origin +
           R"(}},"children":[
        {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"})" +
           head + "}}" + (children.empty() ? std::string() : "," + children) + "]}";
}

std::string card(const char* id, const std::string& position, float size) {
    const std::string side = std::to_string(size);
    return std::string(R"({"id":")") + id + R"(","components":{"Transform":{"position":)" + position + R"(,"scale":[)" +
           side + "," + side + R"(,0.01]},"MeshRenderer":{"mesh":"cube","color":"#ff2010"}}})";
}

struct StereoGame {
    stdfs::path dir = fs::make_temp_dir("fa_xr_stereo_test").value();

    explicit StereoGame(const std::string& entities, const std::string& settings = "{}") {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Eyes","id":"com.example.eyes",
              "mainScene":"main.scene.json","display":{"width":200,"height":200}})");
        put("main.scene.json",
            R"({"format":"factoria.scene/1","settings":)" + settings + R"(,"entities":[)" + entities + "]}");
    }
    ~StereoGame() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config(bool editor = false) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        c.editorMode = editor;
        return c;
    }
};

Json call(Engine& e, const char* command, const Json& args = Json::object()) {
    auto r = e.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

void headset(Engine& e, const Json& more = Json::object()) {
    Json args = {{"position", {0, 1.6, 0}}, {"size", {200, 200}}, {"eyeDistance", 0.2}};
    for (auto it = more.begin(); it != more.end(); ++it) args[it.key()] = it.value();
    call(e, "xr.simulate", args);
    e.frame(kDt);
    e.frame(kDt);
}

bool eye_picture(Engine& e, int eye, Image& out) {
    std::string err;
    Image window;
    if (!e.capture_scaled(window, 1.0, &err)) return false;
    const bool ok = e.renderer()->capture_eye(eye, out, &err);
    INFO(err);
    CHECK(ok);
    return ok;
}

struct Blob {
    double x = 0, y = 0;
    int pixels = 0;
};

// The centre of the reddish pixels (the cards), in pixels.
Blob red(const Image& image) {
    Blob out;
    for (int y = 0; y < image.height; ++y)
        for (int x = 0; x < image.width; ++x) {
            const std::uint8_t* px =
                image.rgba.data() + (std::size_t(y) * std::size_t(image.width) + std::size_t(x)) * 4;
            if (int(px[0]) - int(px[1]) > 40 && int(px[0]) - int(px[2]) > 40) {
                out.x += x + 0.5;
                out.y += y + 0.5;
                ++out.pixels;
            }
        }
    if (out.pixels > 0) {
        out.x /= out.pixels;
        out.y /= out.pixels;
    }
    return out;
}

int differing(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height) return -1;
    int count = 0;
    for (std::size_t i = 0; i < a.rgba.size(); i += 4)
        if (std::abs(int(a.rgba[i]) - int(b.rgba[i])) + std::abs(int(a.rgba[i + 1]) - int(b.rgba[i + 1])) +
                std::abs(int(a.rgba[i + 2]) - int(b.rgba[i + 2])) >
            6)
            ++count;
    return count;
}

#define STEREO_INIT(engine, game, ...)                                                                                 \
    Engine engine;                                                                                                     \
    do {                                                                                                               \
        std::string err;                                                                                               \
        REQUIRE_MESSAGE(engine.init(game.config(__VA_ARGS__), nullptr, &err), err);                                    \
    } while (false);                                                                                                   \
    if (!engine.renderer()) {                                                                                          \
        MESSAGE("no graphics on this machine: skipped");                                                               \
        return;                                                                                                        \
    }

}  // namespace

TEST_CASE("xr stereo: a card lands on each eye's pixel, by the eye's side and its distance") {
    // 90 degrees of view on 200 px: a point x metres to the side at d metres lands 100 * x / d pixels from the middle.
    struct Place {
        const char* at;
        float size;
        double left, right;  // the column of its centre in each eye
    };
    const Place places[] = {{"[0,1.6,-1]", 0.2f, 110.0, 90.0},
                            {"[0,1.6,-4]", 0.8f, 102.5, 97.5},
                            {"[0,1.6,-50]", 10.0f, 100.2, 99.8},
                            {"[0.5,1.6,-1]", 0.2f, 160.0, 140.0}};
    for (const Place& p : places) {
        INFO("card at " << p.at);
        StereoGame game(player("", "", card("card", p.at, p.size)));
        STEREO_INIT(e, game);
        headset(e);
        REQUIRE(e.renderer()->stereo());
        Image left, right;
        if (!eye_picture(e, 0, left) || !eye_picture(e, 1, right)) return;
        CHECK(left.width == 200);
        CHECK(left.height == 200);
        REQUIRE(red(left).pixels > 100);
        REQUIRE(red(right).pixels > 100);
        CHECK(std::abs(red(left).x - p.left) < 1.0);
        CHECK(std::abs(red(right).x - p.right) < 1.0);
        CHECK(std::abs(red(left).y - 100.0) < 1.0);
        CHECK(std::abs(red(right).y - 100.0) < 1.0);
    }
}

TEST_CASE("xr stereo: sides of the field of view that differ lean the picture, and a move of the head moves it") {
    StereoGame game(player("", "", card("card", "[0,1.6,-1]", 0.2f)));
    STEREO_INIT(e, game);
    // left 45, right 25 degrees: the middle of the image is no longer straight ahead. up 45, down 25 likewise.
    headset(e, {{"eyeDistance", 0}, {"fov", {{"left", 45}, {"right", 25}, {"up", 45}, {"down", 25}}}});
    Image left;
    if (!eye_picture(e, 0, left)) return;
    const double wide = 1.0 + std::tan(25.0 * 3.14159265358979 / 180.0);
    CHECK(std::abs(red(left).x - 200.0 / wide) < 1.0);
    CHECK(std::abs(red(left).y - 200.0 / wide) < 1.0);

    // The head 0.1 to the right and 0.05 up: the card goes 10 px left and 5 px down.
    headset(e, {{"eyeDistance", 0},
                {"position", {0.1, 1.65, 0}},
                {"fov", {{"left", 45}, {"right", 45}, {"up", 45}, {"down", 45}}}});
    if (!eye_picture(e, 0, left)) return;
    CHECK(std::abs(red(left).x - 90.0) < 1.0);
    CHECK(std::abs(red(left).y - 105.0) < 1.0);
}

TEST_CASE("xr stereo: a moved, turned and scaled origin carries both eyes, and their distance grows with it") {
    StereoGame game(
        player(R"("position":[10,0,5],"rotation":[0,90,0],"scale":[3,3,3])", "", card("card", "[0,1.6,-1]", 0.2f)));
    STEREO_INIT(e, game);
    headset(e);
    Image left, right;
    if (!eye_picture(e, 0, left) || !eye_picture(e, 1, right)) return;
    CHECK(std::abs(red(left).x - 110.0) < 1.0);
    CHECK(std::abs(red(right).x - 90.0) < 1.0);
    CHECK(std::abs(red(left).y - 100.0) < 1.0);
}

TEST_CASE("xr stereo: the far clip of the origin cuts both eyes") {
    StereoGame game(
        player("", R"("farClip":2)", card("near", "[-0.3,1.6,-1]", 0.2f) + "," + card("far", "[1.5,1.6,-4]", 0.8f)));
    STEREO_INIT(e, game);
    headset(e, {{"eyeDistance", 0}});
    Image left;
    if (!eye_picture(e, 0, left)) return;
    CHECK(std::abs(red(left).x - 70.0) < 1.0);  // only the near one is left
}

TEST_CASE("xr stereo: the near clip of the origin cuts both eyes") {
    StereoGame game(
        player("", R"("nearClip":2)", card("near", "[-0.3,1.6,-1]", 0.2f) + "," + card("far", "[1.5,1.6,-4]", 0.8f)));
    STEREO_INIT(e, game);
    headset(e, {{"eyeDistance", 0}});
    Image left;
    if (!eye_picture(e, 0, left)) return;
    CHECK(std::abs(red(left).x - 137.5) < 1.0);  // only the far one
}

TEST_CASE("xr stereo: an orthographic head is drawn flat without making the images again at every picture") {
    StereoGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
        {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"orthographic"}}}]})");
    STEREO_INIT(e, game);
    e.frame(kDt);
    const int made = RendererTestAccess::target_builds(*e.renderer());
    headset(e);
    for (int i = 0; i < 4; ++i) e.frame(kDt);
    CHECK_FALSE(e.renderer()->stereo());
    CHECK(RendererTestAccess::target_builds(*e.renderer()) == made);
}

TEST_CASE("xr stereo: an eye fills its image whatever part of the window the camera draws in") {
    StereoGame game(R"({"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
        {"id":"head","components":{"Transform":{"position":[0,1.6,0]},
            "Camera":{"projection":"perspective","viewport":[0,0,0.5,1]}}},)" +
                    card("card", "[0,1.6,-1]", 0.2f) + "]}");
    STEREO_INIT(e, game);
    headset(e, {{"eyeDistance", 0}});
    Image left;
    if (!eye_picture(e, 0, left)) return;
    CHECK(std::abs(red(left).x - 100.0) < 1.0);
}

TEST_CASE("xr stereo: a scene-linear picture with a headset on is the head camera's own flat view") {
    StereoGame game(player("", "", card("card", "[0,1.6,-1]", 0.2f)), R"({"colorSpace":"linear"})");
    STEREO_INIT(e, game);
    e.frame(kDt);
    ImageF flat, worn;
    std::string err;
    if (!e.capture_linear(flat, 1.0, &err)) return;  // no float target here
    headset(e, {{"size", {128, 160}}});
    REQUIRE_MESSAGE(e.capture_linear(worn, 1.0, &err), err);
    CHECK(worn.width == flat.width);
    CHECK(worn.height == flat.height);
    CHECK(worn.data == flat.data);
    e.frame(kDt);
    Image window;
    REQUIRE(e.capture_scaled(window, 1.0, &err));
    CHECK(e.renderer()->stereo());  // and the eyes are back
}

TEST_CASE(
    "xr stereo: the window shows an eye, game.screenshot takes either, and xr.stop brings the flat picture back") {
    StereoGame game(player("", "", card("card", "[0,1.6,-1]", 0.2f)));
    STEREO_INIT(e, game);
    e.frame(kDt);
    Image flat;
    std::string err;
    if (!e.capture_scaled(flat, 1.0, &err)) return;
    CHECK_FALSE(e.renderer()->stereo());
    Image none;
    CHECK_FALSE(e.renderer()->capture_eye(0, none, &err));
    const auto refused = e.commands().call("game.screenshot", {{"eye", "left"}});
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("xr.simulate") != std::string::npos);
    const int flatCasters = e.renderer()->stats().shadowCasters;
    const int flatMeshes = e.renderer()->stats().meshes;

    headset(e);
    Image window, left, right;
    REQUIRE(e.capture_scaled(window, 1.0, &err));
    REQUIRE(e.renderer()->capture_eye(0, left, &err));
    REQUIRE(e.renderer()->capture_eye(1, right, &err));
    CHECK(window.width == 200);
    CHECK(std::abs(red(window).x - 110.0) < 1.0);  // the left eye
    CHECK(differing(left, right) > 100);

    // The shadow map is drawn once for both eyes; the meshes once in each.
    CHECK(e.renderer()->stats().shadowCasters == flatCasters);
    CHECK(e.renderer()->stats().meshes == 2 * flatMeshes);
    CHECK(call(e, "xr.info")["stereo"] == true);

    const Json both = call(e, "game.screenshot", {{"eye", "both"}, {"keep", "eyes"}});
    CHECK(both["width"] == 400);
    CHECK(both["height"] == 200);
    CHECK(call(e, "game.screenshot", {{"eye", "right"}, {"keep", "eye"}, {"scale", 2}})["width"] == 400);
    for (const Json& bad : {Json{{"eye", "middle"}}, Json{{"eye", "left"}, {"frames", 4}},
                            Json{{"eye", "left"}, {"region", {0, 0, 10, 10}}}}) {
        INFO(bad.dump());
        CHECK_FALSE(e.commands().call("game.screenshot", bad).ok);
    }

    call(e, "xr.stop");
    e.frame(kDt);
    e.frame(kDt);
    Image after;
    REQUIRE(e.capture_scaled(after, 1.0, &err));
    CHECK_FALSE(e.renderer()->stereo());
    CHECK(differing(flat, after) == 0);
}

TEST_CASE("xr stereo: the screen UI is on the eyes only as the origin's panel") {
    const std::string label =
        R"(,{"id":"label","components":{"Transform":{"position":[20,60]},"Text":{"text":"HHHH","fontSize":40,"space":"screen"}}})";
    Image without, with;
    for (const bool panel : {false, true}) {
        StereoGame game(player("", panel ? R"("uiDistance":2)" : "", card("card", "[0,1.6,-1]", 0.2f)) + label);
        STEREO_INIT(e, game);
        headset(e);
        if (!eye_picture(e, 0, panel ? with : without)) return;
        Image window;
        std::string err;
        REQUIRE(e.capture_scaled(window, 1.0, &err));
        CHECK(differing(window, panel ? with : without) > 50);  // the window has the HUD flat over it
    }
    CHECK(differing(without, with) > 50);
}

TEST_CASE("xr stereo: the editor's view stays one until the scene plays") {
    StereoGame game(player("", "", card("card", "[0,1.6,-1]", 0.2f)));
    STEREO_INIT(e, game, true);
    headset(e);
    Image out;
    std::string err;
    if (!e.capture_scaled(out, 1.0, &err)) return;
    CHECK_FALSE(e.renderer()->stereo());
    e.set_play_world(true);
    e.set_paused(false);
    headset(e);
    REQUIRE(e.capture_scaled(out, 1.0, &err));
    CHECK(e.renderer()->stereo());
    e.set_play_world(false);
    e.frame(kDt);
    REQUIRE(e.capture_scaled(out, 1.0, &err));
    CHECK_FALSE(e.renderer()->stereo());
}

// A whole 3D picture through both eyes: shadows, fog, bloom, ambient occlusion, temporal antialiasing, particles and a
// floor. Far things are the same in both eyes up to the parallax, so with the eyes together the two pictures are equal.
TEST_CASE("xr stereo: a scene with shadows, fog, bloom and particles is the same picture in both eyes") {
    const std::string world = card("card", "[0,1.6,-3]", 0.8f) + R"(,
        {"id":"floor","components":{"Transform":{"position":[0,-0.1,-5],"scale":[20,0.2,20]},
            "MeshRenderer":{"mesh":"cube","color":"#808890"}}},
        {"id":"sun","components":{"Transform":{"rotation":[-50,30,0]},"Light":{"type":"directional","castShadows":true}}},
        {"id":"sparks","components":{"Transform":{"position":[1,1,-3]},"ParticleEmitter":{}}})";
    StereoGame game(player("", "", world, R"(,"PostProcess":{"bloomEnabled":true,"ssaoEnabled":true})"),
                    R"({"fogDensity":0.05})");
    STEREO_INIT(e, game);
    headset(e, {{"eyeDistance", 0}});
    for (int i = 0; i < 20; ++i) e.frame(kDt);
    Image left, right;
    if (!eye_picture(e, 0, left) || !eye_picture(e, 1, right)) return;
    CHECK(differing(left, right) < 40);
    CHECK(red(left).pixels > 100);
}

// The one culling volume holds both frustums: what only one eye sees, at its outer edge, is there.
TEST_CASE("xr stereo: what only one eye sees at its edge is drawn in it") {
    for (const double x : {-1.05, 1.05}) {
        INFO("card at x " << x);
        StereoGame game(player("", "", card("card", "[" + std::to_string(x) + ",1.6,-1]", 0.2f)));
        STEREO_INIT(e, game);
        headset(e);
        Image left, right;
        if (!eye_picture(e, 0, left) || !eye_picture(e, 1, right)) return;
        CHECK(red(x < 0 ? left : right).pixels > 50);
        CHECK(red(x < 0 ? right : left).pixels == 0);
    }
}

// Each eye keeps its own history: a shared one would leave the other eye's card behind as a ghost.
TEST_CASE("xr stereo: temporal antialiasing keeps a history per eye") {
    StereoGame game(player("", "", card("card", "[0,1.6,-1]", 0.2f), R"(,"PostProcess":{"temporalAAEnabled":true})"));
    STEREO_INIT(e, game);
    headset(e);
    for (int i = 0; i < 12; ++i) e.frame(kDt);
    Image left, right;
    if (!eye_picture(e, 0, left) || !eye_picture(e, 1, right)) return;
    CHECK(std::abs(red(left).x - 110.0) < 1.0);
    CHECK(std::abs(red(right).x - 90.0) < 1.0);
    CHECK(red(left).pixels < 500);  // the card is 20 px: no second one beside it
    CHECK(red(right).pixels < 500);
    CHECK(RendererTestAccess::taa_images(*e.renderer()) == 4);  // two images for each eye, none shared
}

// A headset's frustum has unequal sides: the screen-space ambient occlusion reads positions through it, so a bare floor
// stays as unoccluded as through a symmetric one.
TEST_CASE("xr stereo: ambient occlusion of a flat floor does not darken it through a lopsided eye") {
    Image with, without;
    for (const bool ssao : {false, true}) {
        const std::string head = ssao ? R"(,"PostProcess":{"ssaoEnabled":true,"ssaoIntensity":2})" : "";
        const std::string floor =
            R"({"id":"floor","components":{"Transform":{"position":[0,-0.1,-5],"scale":[60,0.2,60]},
                "MeshRenderer":{"mesh":"cube","color":"#c0c0c0"}}})";
        StereoGame game(player("", "", floor, head));
        STEREO_INIT(e, game);
        headset(e, {{"eyeDistance", 0},
                    {"rotation", {-35, 0, 0}},
                    {"fov", {{"left", 55}, {"right", 15}, {"up", 15}, {"down", 55}}}});
        if (!eye_picture(e, 0, ssao ? with : without)) return;
    }
    // The levels it takes away over the whole picture: about 6000 (its rounding), ten times that when the positions are
    // read as if the frustum were even.
    long darkened = 0;
    for (std::size_t i = 0; i < with.rgba.size(); i += 4)
        darkened += std::abs(int(with.rgba[i]) - int(without.rgba[i]));
    CHECK(darkened < 20000);
}
