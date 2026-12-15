// M109: the weather reaches the shaders. The Weather's output (wetness, snow cover, lightning flash, puddles) is the vec4 `fa_weather`
// of the lit mesh shader and the terrain, which darken and shine a wet porous surface, whiten the faces that look up under snow and
// brighten the ambient light and the sky in a flash (shaders/mesh_common.glsl fa_apply_weather, fa_flash_gain; docs/OUTDOORS.md,
// "The weather look"). Every check compares two pictures of the same world, so the sun, the ambient light and the camera cancel out.
// The tolerances hold on llvmpipe and WARP as well as on a real GPU (a difference of 0.15 or more where the look is on, 0.02 where it is not).
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <sstream>

#include "fa/scene/terrain.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/weather.h"

using namespace fa;
using namespace fa::test;

namespace {

float luma(const Color& c) { return 0.2126f * c.r + 0.7152f * c.g + 0.0722f * c.b; }

// A grey sphere (radius 0.5) in front of the camera, a sun from above and in front, a dim ambient light; a Weather in `state`.
struct Look {
    World w;
    Entity cam, ball, weather;
    Look(const char* state, bool withWeather = true) {
        cam = make(w, "cam", {0, 0, 4});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 40;
        c.clearColor = Color{0, 0, 0, 1};
        w.settings().ambientLight = Color{0.25f, 0.25f, 0.25f, 1};
        w.settings().skyColor = Color{0.3f, 0.4f, 0.6f, 1};
        w.settings().horizonColor = Color{0.5f, 0.55f, 0.6f, 1};
        Entity sun = make(w, "sun", {0, 5, 0});
        w.get<Transform>(sun)->rotation = {-50, 25, 0};
        auto& l = w.add<Light>(sun);
        l.type = LightType::Directional;
        l.intensity = 1.0f;
        ball = make(w, "ball", {0, 0, 0});
        auto& m = w.add<MeshRenderer>(ball);
        m.mesh = "sphere";
        m.color = Color{0.4f, 0.4f, 0.4f, 1};
        m.roughness = 0.7f;
        m.metallic = 0.0f;
        if (withWeather) {
            weather = w.create("weather", "weather");
            auto& wt = w.add<Weather>(weather);
            wt.state = state;
            wt.transition = 0.0f;
            wt.seed = 11;
        }
    }
    MeshRenderer& mesh() { return *w.get<MeshRenderer>(ball); }
    // `n` fixed steps of `dt` seconds: the time of day and the weather, as the runtime steps them.
    void run(int n, float dt = 1.0f) {
        for (int i = 0; i < n; ++i) {
            update_time_of_day(w, dt);
            update_weather(w, dt);
        }
    }
};

// Mean and brightest luminance of the sphere's disc (radius 31 px at 320 x 180; the inner 26 px keep off the rim).
struct Disc {
    float mean = 0, peak = 0;
};
Disc disc(const Image& img) {
    Disc d;
    int n = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x)
            if (std::hypot(x - img.width / 2, y - img.height / 2) < 26.0) {
                const float l = luma(img.pixel(x, y));
                d.mean += l;
                d.peak = std::max(d.peak, l);
                ++n;
            }
    d.mean /= float(std::max(n, 1));
    return d;
}

std::string read_text(const char* relative) {
    std::ifstream in(std::filesystem::path(FA_REPO_ROOT) / relative, std::ios::binary);
    std::ostringstream s;
    s << in.rdbuf();
    return s.str();
}

}  // namespace

TEST_CASE("weather look: a wet sphere is darker and shinier than a dry one, and weatherResponse turns it off") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s("rain");
    s.run(20);  // wetness rises 0.1 a second towards 0.9
    REQUIRE(weather_output(s.w).wetness > 0.85f);
    s.mesh().weatherResponse = 0.0f;
    const Image dryImg = g.render(s.w);
    s.mesh().weatherResponse = 1.0f;
    const Image wetImg = g.render(s.w);
    s.mesh().weatherResponse = 0.5f;
    const Image halfImg = g.render(s.w);
    const Disc dry = disc(dryImg), wet = disc(wetImg), half = disc(halfImg);
    INFO("dry mean " << dry.mean << " peak " << dry.peak << "; wet mean " << wet.mean << " peak " << wet.peak << "; half mean "
                     << half.mean << " peak " << half.peak);
    // Darker: the porous albedo loses up to 40% of its colour (the sheen adds a little back, so the bound is loose).
    CHECK(wet.mean < dry.mean * 0.93f);
    // Shinier: the highlight of roughness 0.25 and a clear coat is brighter than the one of roughness 0.7.
    CHECK(wet.peak > dry.peak + 0.02f);
    // Half the response is between the two.
    CHECK(half.mean < dry.mean);
    CHECK(half.mean > wet.mean);
}

TEST_CASE("weather look: snow whitens the top of a sphere and not its bottom") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s("snow");
    s.run(60);  // the cover builds 0.02 a second
    REQUIRE(weather_output(s.w).snowCover > 0.95f);
    s.mesh().weatherResponse = 0.0f;
    const Image off = g.render(s.w);
    s.mesh().weatherResponse = 1.0f;
    const Image on = g.render(s.w);
    // 24 px above and below the middle of the disc: the normal there is 51 degrees from horizontal.
    const float topOff = luma(off.pixel(160, 90 - 24)), topOn = luma(on.pixel(160, 90 - 24));
    const float botOff = luma(off.pixel(160, 90 + 24)), botOn = luma(on.pixel(160, 90 + 24));
    INFO("top " << topOff << " -> " << topOn << "; bottom " << botOff << " -> " << botOn);
    CHECK(topOn > topOff + 0.2f);
    CHECK(topOn > 0.6f);
    CHECK(std::fabs(botOn - botOff) < 0.05f);
}

TEST_CASE("weather look: a mesh with no Weather, or one in a clear sky, is drawn as before") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look none("clear", false);
    const Image base = g.render(none.w);
    Look clear("clear");
    clear.run(5);
    REQUIRE(weather_output(clear.w).wetness == 0.0f);
    REQUIRE(weather_output(clear.w).snowCover == 0.0f);
    REQUIRE(weather_output(clear.w).lightningFlash == 0.0f);
    const Image sky = g.render(clear.w);
    CHECK(base.rgba == sky.rgba);  // byte for byte
    // weatherResponse is a value of the draw only while the weather has something to show.
    clear.mesh().weatherResponse = 0.25f;
    CHECK(g.render(clear.w).rgba == base.rgba);
}

TEST_CASE("weather look: a lightning flash brightens the ambient light and the sky, and only while it lasts") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s("storm");
    s.run(2, 0.1f);
    float flash = 0.0f;
    for (int i = 0; i < 6000 && flash < 0.5f; ++i) {  // up to 200 seconds: a storm strikes about six times a minute
        s.run(1, 0.05f);
        flash = weather_output(s.w).lightningFlash;
    }
    REQUIRE(flash >= 0.5f);
    const Image lit = g.render(s.w);
    s.run(1, 0.3f);  // the flash is over after a quarter of a second
    REQUIRE(weather_output(s.w).lightningFlash == 0.0f);
    const Image dark = g.render(s.w);
    // The sphere's lit side keeps the sun; the sky behind it and the ambient side get 1 + 3 * flash times their light.
    const float skyLit = luma(lit.pixel(8, 8)), skyDark = luma(dark.pixel(8, 8));
    const float shadeLit = luma(lit.pixel(160, 90 + 24)), shadeDark = luma(dark.pixel(160, 90 + 24));
    INFO("flash " << flash << ": sky " << skyDark << " -> " << skyLit << ", shade " << shadeDark << " -> " << shadeLit);
    CHECK(skyLit > skyDark * 1.5f);
    CHECK(shadeLit > shadeDark * 1.5f);
    // The flash is not scaled by the mesh's weatherResponse (it lights every mesh through the ambient light).
    s.run(1, 0.0f);
    s.mesh().weatherResponse = 0.0f;
    CHECK(luma(g.render(s.w).pixel(160, 90 + 24)) == doctest::Approx(shadeDark).epsilon(0.05));
}

TEST_CASE("weather look: the terrain gets the snow, and its weatherResponse turns it off") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(g.renderer.supports("terrain"));
    // A flat terrain: every normal looks up.
    GrayImage16 h;
    h.width = h.height = 33;
    h.sixteenBit = true;
    h.samples.assign(std::size_t(33) * 33, std::uint16_t(20000));
    const auto png = encode_png_gray16(h);
    const std::string file = fs::path_to_utf8(g.projectDir / "weather_look_flat.png");
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    Look s("snow");
    s.w.destroy(s.ball);
    Entity ground = make(s.w, "ground", {0, 0, 0});
    auto& t = s.w.add<Terrain3D>(ground);
    t.heightmap = file;
    t.size = {32.0f, 32.0f};
    t.heightScale = 10.0f;
    s.w.get<Transform>(s.cam)->position = Vec3{0, 6, 6};
    s.w.get<Transform>(s.cam)->rotation = Vec3{-40, 0, 0};
    s.run(60);
    REQUIRE(weather_output(s.w).snowCover > 0.95f);
    s.w.get<Terrain3D>(ground)->weatherResponse = 0.0f;
    const Image off = g.render(s.w);
    s.w.get<Terrain3D>(ground)->weatherResponse = 1.0f;
    const Image on = g.render(s.w);
    const float lumOff = luma(off.pixel(160, 150)), lumOn = luma(on.pixel(160, 150));
    INFO("terrain " << lumOff << " -> " << lumOn);
    CHECK(lumOn > lumOff + 0.2f);
    CHECK(lumOn > 0.6f);
}

TEST_CASE("weather look: the shaders and the renderer agree on the flash factor") {
    // The CPU raises the HDRI gain and the physical sky's exposure by 1 + kWeatherFlashGain * flash; the shaders have the same literal.
    std::ostringstream gain;
    gain << "1.0 + " << kWeatherFlashGain << ".0 * clamp(fa_weather.z, 0.0, 1.0)";
    CHECK(read_text("engine/render/shaders/mesh_common.glsl").find(gain.str()) != std::string::npos);
    CHECK(read_text("engine/render/shaders/sky_common.glsl").find(gain.str()) != std::string::npos);
}
