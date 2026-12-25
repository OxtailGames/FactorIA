// Seeing the real world in a headset (M124, docs/XR_MIXED_REALITY.md): the eyes' pictures say in their alpha where the
// scene covers it, their colour premultiplied, and the window shows the simulated headset's real world behind. Pixels of
// the simulated headset, over each thing that writes alpha.
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/world.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kDt = 1.0 / 60.0;

std::string box(const char* id, const std::string& position, const std::string& scale, const std::string& color,
                const std::string& more = "") {
    return std::string(R"({"id":")") + id + R"(","components":{"Transform":{"position":)" + position + R"(,"scale":)" +
           scale + R"(},"MeshRenderer":{"mesh":"cube","color":")" + color + R"("})" + more + "}}";
}

struct Room {
    stdfs::path dir = fs::make_temp_dir("fa_xr_passthrough_test").value();

    Room(const std::string& background, const std::string& entities, const std::string& settings = "{}",
         const std::string& camera = "", const std::string& xr = R"("stereo":"auto")") {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Room","id":"com.example.room",
              "mainScene":"main.scene.json","display":{"width":200,"height":200},"xr":{)" +
                                 xr + "}}");
        std::string scene = R"({"format":"factoria.scene/1","settings":)" + settings +
                            R"(,"entities":[{"id":"player","components":{"Transform":{},"XROrigin":{"background":")" +
                            background + R"("}},"children":[
            {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"})" +
                            camera + "}}]}";
        if (!entities.empty()) scene += "," + entities;
        put("main.scene.json", scene + "]}");
    }
    ~Room() {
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

// FA_SCENE_FORMAT, which a renderer reads when it starts, for one test.
struct SceneFormat {
    static void set(const char* value) {
#ifdef _WIN32
        _putenv_s("FA_SCENE_FORMAT", value);
#else
        if (*value)
            setenv("FA_SCENE_FORMAT", value, 1);
        else
            unsetenv("FA_SCENE_FORMAT");
#endif
    }
    std::string old = std::getenv("FA_SCENE_FORMAT") ? std::getenv("FA_SCENE_FORMAT") : "";
    explicit SceneFormat(const char* value) { set(value); }
    ~SceneFormat() { set(old.c_str()); }
    SceneFormat(const SceneFormat&) = delete;
    SceneFormat& operator=(const SceneFormat&) = delete;
};

struct Shot {
    Image left, right, window;
};

// The simulated headset's two eyes and the window, after some frames. False without graphics.
bool shoot(const Room& room, Shot& out, const Json& more = Json::object(), int frames = 4) {
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(room.config(), nullptr, &err), err);
    if (!e.renderer()) {
        MESSAGE("no graphics on this machine: skipped");
        return false;
    }
    Json args = {{"position", {0, 1.6, 0}}, {"size", {200, 200}}};
    for (auto it = more.begin(); it != more.end(); ++it) args[it.key()] = it.value();
    call(e, "xr.simulate", args);
    for (int i = 0; i < frames; ++i) e.frame(kDt);
    REQUIRE_MESSAGE(e.capture_scaled(out.window, 1.0, &err), err);
    REQUIRE_MESSAGE(e.renderer()->capture_eye(0, out.left, &err), err);
    REQUIRE_MESSAGE(e.renderer()->capture_eye(1, out.right, &err), err);
    return true;
}

struct Px {
    int r = 0, g = 0, b = 0, a = 0;
};

Px at(const Image& image, int x, int y) {
    const std::uint8_t* p = image.rgba.data() + (std::size_t(y) * std::size_t(image.width) + std::size_t(x)) * 4;
    return {p[0], p[1], p[2], p[3]};
}

// Pixels of a premultiplied picture whose colour is above its alpha by more than rounding.
int brighter_than_cover(const Image& image) {
    int count = 0;
    for (int y = 0; y < image.height; ++y)
        for (int x = 0; x < image.width; ++x) {
            const Px p = at(image, x, y);
            if (p.r > p.a + 2 || p.g > p.a + 2 || p.b > p.a + 2) ++count;
        }
    return count;
}

int differing(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height) return -1;
    int count = 0;
    for (std::size_t i = 0; i < a.rgba.size(); ++i)
        if (a.rgba[i] != b.rgba[i]) ++count;
    return count;
}

#define CHECK_PX(pixel, R, G, B, A, tolerance)                                                                         \
    do {                                                                                                               \
        const Px got = pixel;                                                                                          \
        INFO("pixel is " << got.r << " " << got.g << " " << got.b << " " << got.a);                                    \
        CHECK(std::abs(got.r - (R)) <= (tolerance));                                                                   \
        CHECK(std::abs(got.g - (G)) <= (tolerance));                                                                   \
        CHECK(std::abs(got.b - (B)) <= (tolerance));                                                                   \
        CHECK(std::abs(got.a - (A)) <= (tolerance));                                                                   \
    } while (false)

std::string card(const std::string& more = "") { return box("card", "[0,1.6,-2]", "[0.8,0.8,0.01]", "#ff2010", more); }

}  // namespace

TEST_CASE("xr passthrough: what nothing covers is transparent, what the scene draws is not, in both eyes") {
    const Room room("passthrough", card());
    Shot shot;
    if (!shoot(room, shot, {{"realWorld", "#204060"}})) return;
    for (const Image* eye : {&shot.left, &shot.right}) {
        CHECK_PX(at(*eye, 8, 8), 0, 0, 0, 0, 0);  // no sky
        CHECK(at(*eye, 100, 100).a == 255);
        CHECK(at(*eye, 100, 100).r > 40);
        CHECK(at(*eye, 100, 100).g * 2 < at(*eye, 100, 100).r);
        CHECK(brighter_than_cover(*eye) == 0);
    }
    // The window shows the simulated headset's real world behind the eye.
    CHECK_PX(at(shot.window, 8, 8), 0x20, 0x40, 0x60, 255, 2);
    CHECK(at(shot.window, 100, 100).r > 40);
    CHECK(at(shot.window, 100, 100).g * 2 < at(shot.window, 100, 100).r);
}

TEST_CASE("xr passthrough: without the real world to show, the eyes are what a game without it draws") {
    const Room plain("scene", card());
    const Room through("passthrough", card());
    Shot scene, cannot, seeing;
    if (!shoot(plain, scene)) return;
    REQUIRE(shoot(through, cannot, {{"realWorld", "none"}}));
    REQUIRE(shoot(plain, seeing, {{"realWorld", "pattern"}}));
    CHECK(differing(scene.left, cannot.left) == 0);
    CHECK(differing(scene.right, cannot.right) == 0);
    CHECK(differing(scene.window, cannot.window) == 0);
    CHECK(differing(scene.left, seeing.left) == 0);
    CHECK(differing(scene.window, seeing.window) == 0);
    CHECK(at(scene.left, 8, 8).a == 255);  // the sky
}

TEST_CASE("xr passthrough: glass, fog, bloom, grading and antialiasing keep the alpha premultiplied") {
    const std::string things = box("glass", "[0,1.6,-2]", "[0.8,0.8,0.01]", "#ffffff80") + "," +
                               box("far", "[2,1.6,-8]", "[0.5,0.5,0.5]", "#20ff10") + R"(,
        {"id":"sun","components":{"Transform":{"rotation":[-30,10,0]},"Light":{"type":"directional"}}})";
    const std::string post = R"(,"PostProcess":{"bloomEnabled":true,"bloomThreshold":0.2,"ssaoEnabled":true})";
    for (const char* xr : {R"("stereo":"onePass","msaa":1)", R"("stereo":"twoPass","msaa":4)"}) {
        CAPTURE(xr);
        const Room room("passthrough", things, R"({"fogDensity":0.08})", post, xr);
        Shot shot;
        if (!shoot(room, shot)) return;
        for (const Image* eye : {&shot.left, &shot.right}) {
            CHECK_PX(at(*eye, 8, 8), 0, 0, 0, 0, 0);
            // A blended cube draws its two faces: half over half.
            const Px glass = at(*eye, 100, 100);
            INFO("glass is " << glass.r << " " << glass.g << " " << glass.b << " " << glass.a);
            CHECK(std::abs(glass.a - 192) <= 8);
            CHECK(glass.r > 30);
        }
    }
    // Without a glow no colour is above its coverage, glass, fog and antialiasing included.
    const Room dim("passthrough", box("glass", "[0,1.6,-2]", "[0.8,0.8,0.01]", "#60606080"), R"({"fogDensity":0.08})",
                   "", R"("stereo":"auto","msaa":4)");
    Shot shot;
    if (!shoot(dim, shot)) return;
    CHECK(brighter_than_cover(shot.left) == 0);
    CHECK(brighter_than_cover(shot.right) == 0);
}

TEST_CASE("xr passthrough: a half transparent surface is half its colour, and a glow adds its own light") {
    // An unlit red quad on the left, the same at half alpha in the middle, and a glow (additive, no coverage) on the
    // right.
    const auto quad = [](const char* id, const char* position, const char* color, const char* size = "[0.5,0.5,1]") {
        return std::string(R"({"id":")") + id + R"(","components":{"Transform":{"position":)" + position +
               R"(,"scale":)" + size + R"(},"MeshRenderer":{"mesh":"quad","unlit":true,"color":")" + color + R"("}}})";
    };
    const std::string things = quad("solid", "[-0.7,1.6,-2]", "#c04020") + "," +
                               quad("half", "[0,1.6,-2]", "#c0402080") +
                               R"(,{"id":"glow","components":{"Transform":{"position":[0.7,1.6,-2]},"ParticleEmitter":
        {"is3D":true,"rate":0,"burst":1,"lifetime":100,"speed":0,"gravity":[0,0,0],"startSize":0.5,"endSize":0.5,
         "startColor":"#306090","endColor":"#306090","blend":"additive"}}})";
    for (const char* space : {R"({"colorSpace":"gamma"})", R"({"colorSpace":"linear"})"}) {
        CAPTURE(space);
        const Room room("passthrough", things, space);
        // The same things before a black wall, to compare the glow with.
        const Room wall("scene", things + "," + quad("wall", "[0,1.6,-3]", "#000000", "[12,12,1]"), space);
        Shot shot, black;
        if (!shoot(room, shot, {{"realWorld", "#000000"}}, 6)) return;
        REQUIRE(shoot(wall, black, Json::object(), 6));
        for (const bool right : {false, true}) {
            const Image& eye = right ? shot.right : shot.left;
            const Image& flat = right ? black.right : black.left;
            const Px solid = at(eye, 65, 100), half = at(eye, 100, 100), glow = at(eye, 135, 100);
            const Px lit = at(flat, 135, 100);
            CHECK(lit.b > 100);  // the glow is there to compare with
            CHECK_PX(solid, 0xc0, 0x40, 0x20, 255, 3);
            CHECK_PX(half, 0x60, 0x20, 0x10, 128, 3);
            // Light without coverage: over a black room, what a black sky shows.
            CHECK_PX(glow, lit.r, lit.g, lit.b, 0, 3);
        }
    }
}

TEST_CASE("xr passthrough: glass and water let the real world through where nothing of the scene is behind them") {
    const Json white = {{"realWorld", "#ffffff"}};
    {
        CAPTURE("glass");
        const std::string glass = box("glass", "[0,1.6,-2]", "[0.8,0.8,0.01]", "#ffffff");
        std::string clear = glass;
        clear.insert(clear.find(R"("color")"), R"("transmission":1,)");
        const Room alone("passthrough", clear);
        Shot shot;
        if (!shoot(alone, shot, white, 6)) return;
        CHECK(at(shot.left, 100, 100).a < 64);  // the real world shows: it was 255, black glass
        CHECK(at(shot.window, 50, 100).r > 180);

        std::string wall = box("behind", "[0,1.6,-2.5]", "[2,2,0.01]", "#ff2010");
        wall.insert(wall.find(R"("color")"), R"("unlit":true,)");
        const Room before("passthrough", clear + "," + wall);
        REQUIRE(shoot(before, shot, white, 6));
        const Px through = at(shot.left, 100, 100);
        CHECK(through.a >= 253);  // the scene behind covers as much through the glass as without it
        CHECK(through.r > 120);
        CHECK(through.g < through.r / 2);
    }
    {
        CAPTURE("water");
        const std::string water =
            R"({"id":"water","components":{"Transform":{"position":[0,1.0,-2]},"Water":{"size":[4,4],"waveHeight":0,"shoreFoamWidth":0}}})";
        const Json down = {{"realWorld", "#ffffff"}, {"lookAt", {0, 0.9, -1.5}}};
        const Room over("passthrough",
                        water + "," + box("floor", "[0,0.8,-2]", "[6,0.1,6]", "#ffffff", R"(,"RealSurface":{})"));
        Shot shot;
        REQUIRE(shoot(over, shot, down, 8));
        const Px shallow = at(shot.left, 100, 100);
        INFO("alpha over the real floor " << shallow.a);
        CHECK(shallow.a < 200);
        CHECK(shallow.a > 0);  // the water itself is there: its reflections and its colour
        const Room pool("passthrough", water + "," + box("bottom", "[0,0.8,-2]", "[6,0.1,6]", "#ffffff"));
        REQUIRE(shoot(pool, shot, down, 8));
        CHECK(at(shot.left, 100, 100).a >= 253);  // over a floor of the scene it covers all of it
    }
}

TEST_CASE("xr passthrough: a linear scene whose usual format has no alpha still says what it covers") {
    // What a GPU that cannot render to RGBA16F draws a linear scene in: R11G11B10, read as covered everywhere.
    const SceneFormat hook("r11g11b10");
    const Room room("passthrough", card(), R"({"colorSpace":"linear"})");
    Shot shot;
    if (!shoot(room, shot, {{"realWorld", "#406080"}})) return;
    CHECK(at(shot.left, 100, 100).a == 255);
    CHECK_PX(at(shot.left, 5, 5), 0, 0, 0, 0, 1);
    CHECK_PX(at(shot.window, 50, 5), 0x40, 0x60, 0x80, 255, 3);
}

TEST_CASE("xr passthrough: temporal antialiasing is not drawn in eyes that see the real world") {
    const Room room("passthrough", box("card", "[0.03,1.6,-2]", "[0.8,0.8,0.01]", "#ff2010"), "{}",
                    R"(,"PostProcess":{"temporalAAEnabled":true})");
    Shot first, later;
    if (!shoot(room, first, Json::object(), 8)) return;
    REQUIRE(shoot(room, later, Json::object(), 9));
    CHECK(differing(first.left, later.left) == 0);  // nothing moves by parts of a pixel from frame to frame
    CHECK(brighter_than_cover(first.left) == 0);
}

TEST_CASE("xr passthrough: a picture of the real world that is not there is refused") {
    const Room room("passthrough", "");
    room.put("lounge.png", "not looked at here");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(room.config(), nullptr, &err), err);
    const auto r = e.commands().call("xr.simulate", {{"realWorld", "lounge.jpg"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("there is no picture 'lounge.jpg'") != std::string::npos);
    CHECK(r.error.dump().find("lounge.png") != std::string::npos);  // did you mean
    CHECK_FALSE(call(e, "xr.info").dump().find("lounge.jpg") != std::string::npos);
    call(e, "xr.simulate", {{"realWorld", "lounge.png"}});
}

TEST_CASE("xr passthrough: a RealSurface hole opens the scene onto the real world, and hides what is behind it") {
    // A portal in front of a red card, over the sky of an opaque background.
    const std::string things =
        card() + "," + box("portal", "[0,1.6,-1]", "[0.2,0.2,0.01]", "#808080", R"(,"RealSurface":{})");
    for (const char* xr : {R"("stereo":"onePass")", R"("stereo":"twoPass")"}) {
        CAPTURE(xr);
        const Room room("scene", things, "{}", "", xr);
        Shot shot;
        if (!shoot(room, shot)) return;
        for (const Image* eye : {&shot.left, &shot.right}) {
            CHECK_PX(at(*eye, 100, 100), 0, 0, 0, 0, 0);
            CHECK(at(*eye, 8, 8).a == 255);  // the sky stays
            CHECK(at(*eye, 100, 130).r > 40);
            CHECK(at(*eye, 100, 130).a == 255);
        }
    }
}

TEST_CASE("xr passthrough: a camera that is not an eye draws no surface that is there only over the real world") {
    const std::string things =
        card() + "," +
        box("portal", "[0,1.6,-1]", "[0.2,0.2,0.01]", "#808080", R"(,"RealSurface":{"onlyInPassthrough":true})");
    const Room room("passthrough", things);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(room.config(), nullptr, &err), err);
    if (!e.renderer()) {
        MESSAGE("no graphics on this machine: skipped");
        return;
    }
    call(e, "xr.simulate", {{"position", {0, 1.6, 0}}, {"size", {200, 200}}});
    for (int i = 0; i < 4; ++i) e.frame(kDt);
    Image eye, other;
    REQUIRE_MESSAGE(e.renderer()->capture_eye(0, eye, &err), err);
    CHECK_PX(at(eye, 100, 100), 0, 0, 0, 0, 0);  // the eyes have it: a hole in front of the card
    Renderer::CameraCapture spec;
    spec.camera = e.world().find("head");
    spec.width = spec.height = 200;
    REQUIRE_MESSAGE(e.renderer()->capture_camera(e.world(), spec, other, &err), err);
    // Neither the hole nor the grey box it would be otherwise: the red card behind.
    CHECK(at(other, 100, 100).r > 40);
    CHECK(at(other, 100, 100).g < 30);
}

TEST_CASE("xr passthrough: a shadows surface darkens the real floor where something shades it, and nowhere else") {
    const std::string things = box("floor", "[0,-0.05,-3]", "[6,0.1,6]", "#ffffff",
                                   R"(,"RealSurface":{"show":"shadows","shadowStrength":0.6})") +
                               "," + box("table", "[0,1.0,-3]", "[1,0.1,1]", "#ff2010") + R"(,
        {"id":"sun","components":{"Transform":{"rotation":[-90,0,0]},"Light":{"type":"directional","castShadows":true}}})";
    const Room room("passthrough", things);
    Shot shot;
    if (!shoot(room, shot)) return;
    for (const Image* eye : {&shot.left, &shot.right}) {
        const Px shaded = at(*eye, 100, 153), lit = at(*eye, 165, 153);
        CHECK_PX(shaded, 0, 0, 0, 153, 8);
        CHECK_PX(lit, 0, 0, 0, 0, 2);
    }
}

TEST_CASE("xr passthrough: particles over the real world cover it as much as they are drawn") {
    const Room room("passthrough", R"({"id":"dust","components":{"Transform":{"position":[0,1.6,-2]},"ParticleEmitter":
        {"is3D":true,"rate":0,"burst":40,"lifetime":10,"speed":0.3,"spread":180,"gravity":[0,0,0],"startSize":0.3,
         "endSize":0.3,"startColor":"#60606080","endColor":"#60606080"}}})");
    Shot shot;
    if (!shoot(room, shot, Json::object(), 10)) return;
    for (const Image* eye : {&shot.left, &shot.right}) {
        int partly = 0;
        for (std::size_t i = 3; i < eye->rgba.size(); i += 4)
            if (eye->rgba[i] > 40 && eye->rgba[i] < 255) ++partly;
        CHECK(partly > 100);
        CHECK_PX(at(*eye, 8, 8), 0, 0, 0, 0, 0);
        CHECK(brighter_than_cover(*eye) == 0);
    }
}

TEST_CASE("xr passthrough: a picture stands for the real world, and a word it does not know is refused") {
    const Room room("passthrough", card());
    Image picture;
    picture.width = picture.height = 4;
    for (int i = 0; i < 16; ++i) picture.rgba.insert(picture.rgba.end(), {10, 200, 90, 255});
    REQUIRE(save_png(picture, (room.dir / "real.png").generic_string()).ok());
    Shot shot;
    if (!shoot(room, shot, {{"realWorld", "real.png"}})) return;
    CHECK_PX(at(shot.window, 8, 8), 10, 200, 90, 255, 2);

    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(room.config(), nullptr, &err), err);
    const auto refused = e.commands().call("xr.simulate", {{"realWorld", "kitchen"}});
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("pattern") != std::string::npos);
}
