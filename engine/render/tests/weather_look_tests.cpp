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

// A state document of the project (`name`.weather.json) with only the puddles, the snow and the rain of the test: no wetness, so the
// puddles are the only thing that looks wet. It is loaded by its path, like a game's own state.
std::string write_state(Gfx& g, const char* name, float puddles, float snow, float rain) {
    std::ostringstream doc;
    doc << "{\"puddles\": " << puddles << ", \"snowCover\": " << snow << ", \"precipitation\": " << rain
        << ", \"precipitationKind\": \"" << (snow > 0.0f ? "snow" : "rain") << "\"}";
    const std::string text = doc.str();
    const std::string file = fs::path_to_utf8(g.projectDir / name);
    REQUIRE(fs::write_bytes(file, text.data(), text.size()).ok());
    return name;
}

// A flat ground 60 m across under a grazing camera (15 to 55 degrees below the horizon, so the water reflects the sky), instead of the sphere.
void make_pond(Look& s) {
    s.w.destroy(s.ball);
    Entity ground = make(s.w, "ground", {0, 0, -10});
    auto& m = s.w.add<MeshRenderer>(ground);
    m.mesh = "plane";
    m.color = Color{0.4f, 0.4f, 0.4f, 1};
    m.roughness = 0.7f;
    s.w.get<Transform>(ground)->scale = {60, 1, 60};
    s.ball = ground;
    s.w.get<Transform>(s.cam)->position = Vec3{0, 3, 0};
    s.w.get<Transform>(s.cam)->rotation = Vec3{-35, 0, 0};
}

// How many pixels of `b` are darker than the same pixel of `a` by more than `by`, how many are brighter by more than `by`, and how many are within
// 0.01 of it (as shares of the picture).
struct Change {
    float darker = 0, brighter = 0, same = 0;
};
Change change(const Image& a, const Image& b, float by = 0.04f) {
    Change c;
    const int n = a.width * a.height;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const float d = luma(b.pixel(x, y)) - luma(a.pixel(x, y));
            if (d < -by) c.darker += 1.0f;
            if (d > by) c.brighter += 1.0f;
            if (std::fabs(d) < 0.01f) c.same += 1.0f;
        }
    c.darker /= float(n);
    c.brighter /= float(n);
    c.same /= float(n);
    return c;
}

// The share of the pixels whose luminance differs by more than 0.01.
float differing(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x)
            if (std::fabs(luma(a.pixel(x, y)) - luma(b.pixel(x, y))) > 0.01f) ++n;
    return float(n) / float(a.width * a.height);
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
    INFO("dry mean " << dry.mean << " peak " << dry.peak << "; wet mean " << wet.mean << " peak " << wet.peak
                     << "; half mean " << half.mean << " peak " << half.peak);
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

TEST_CASE(
    "weather look: puddles stand on flat ground only where the noise is low, and weatherResponse turns them off") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s(write_state(g, "wl_puddles.weather.json", 1.0f, 0.0f, 0.8f).c_str());
    make_pond(s);
    s.run(40);  // the puddles rise 0.05 a second
    REQUIRE(weather_output(s.w).puddles > 0.95f);
    REQUIRE(weather_output(s.w).wetness == 0.0f);
    MeshRenderer& ground = *s.w.get<MeshRenderer>(s.ball);
    // The sky of the scene: dim, then bright. Under the dim one the water is only darker than the stone (the albedo went down and it mirrors
    // little); under the bright one the mirror (roughness 0.02, a clear coat) shows it and the puddle is brighter. Elsewhere the same pixel.
    for (const float sky : {0.5f, 3.0f}) {
        s.w.settings().skyColor = Color{sky, sky, sky, 1};
        s.w.settings().horizonColor = Color{sky, sky, sky, 1};
        ground.weatherResponse = 0.0f;
        const Image dry = g.render(s.w);
        ground.weatherResponse = 1.0f;
        const Image wet = g.render(s.w);
        const Change c = change(dry, wet);
        ground.weatherResponse = 0.4f;
        const Change half = change(dry, g.render(s.w));
        INFO("sky " << sky << ": darker " << c.darker << " brighter " << c.brighter << " same " << c.same
                    << "; at 0.4 darker " << half.darker << " brighter " << half.brighter);
        if (sky < 1.0f) {
            CHECK(c.darker > 0.2f);
            CHECK(c.brighter < 0.01f);
        } else {
            CHECK(c.brighter > 0.1f);
            CHECK(c.darker < 0.01f);
        }
        CHECK(c.same > 0.3f);
        // A response of 0.4 gives fewer puddles than the whole of it (the spots that fill first are fewer).
        CHECK(half.darker + half.brighter < c.darker + c.brighter);
    }
    // Puddles at 0 are the dry ground, byte for byte.
    Look none(write_state(g, "wl_nopuddles.weather.json", 0.0f, 0.0f, 0.8f).c_str());
    make_pond(none);
    none.run(40);
    s.w.settings().skyColor = none.w.settings().skyColor;
    s.w.settings().horizonColor = none.w.settings().horizonColor;
    ground.weatherResponse = 0.0f;
    CHECK(g.render(none.w).rgba == g.render(s.w).rgba);
}

TEST_CASE("weather look: a wall gets no puddles") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s(write_state(g, "wl_puddles.weather.json", 1.0f, 0.0f, 0.8f).c_str());
    s.w.destroy(s.ball);
    Entity wall = make(s.w, "wall", {0, 0, 0});
    auto& m = s.w.add<MeshRenderer>(wall);
    m.mesh = "quad";
    m.color = Color{0.4f, 0.4f, 0.4f, 1};
    m.roughness = 0.7f;
    s.w.get<Transform>(wall)->scale = {8, 8, 1};
    s.run(40);
    REQUIRE(weather_output(s.w).puddles > 0.95f);
    s.w.get<MeshRenderer>(wall)->weatherResponse = 0.0f;
    const Image off = g.render(s.w);
    s.w.get<MeshRenderer>(wall)->weatherResponse = 1.0f;
    const Image on = g.render(s.w);
    CHECK(on.rgba == off.rgba);
}

TEST_CASE("weather look: snow covers the puddles") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look puddles(write_state(g, "wl_snow_puddles.weather.json", 1.0f, 1.0f, 0.5f).c_str());
    make_pond(puddles);
    puddles.run(80);
    REQUIRE(weather_output(puddles.w).snowCover > 0.99f);
    REQUIRE(weather_output(puddles.w).puddles > 0.95f);
    Look snow(write_state(g, "wl_snow_only.weather.json", 0.0f, 1.0f, 0.5f).c_str());
    make_pond(snow);
    snow.run(80);
    REQUIRE(snow.w.get<Weather>(snow.weather) != nullptr);
    const Image a = g.render(puddles.w), b = g.render(snow.w);
    INFO("pixels that differ: " << differing(a, b));
    CHECK(differing(a, b) < 0.01f);
}

TEST_CASE("weather look: the ripples move while it rains and the water is still without rain") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look rain(write_state(g, "wl_ripple_rain.weather.json", 1.0f, 0.0f, 1.0f).c_str());
    Look calm(write_state(g, "wl_ripple_calm.weather.json", 1.0f, 0.0f, 0.0f).c_str());
    make_pond(rain);
    make_pond(calm);
    rain.run(40);
    calm.run(40);
    REQUIRE(weather_output(rain.w).puddles > 0.95f);
    REQUIRE(weather_output(rain.w).precipitation > 0.9f);
    REQUIRE(weather_output(calm.w).precipitation == 0.0f);
    const Image rainA = g.render(rain.w);
    const Image calmA = g.render(calm.w);
    rain.w.advance_clock(0.37);
    calm.w.advance_clock(0.37);
    const Image rainB = g.render(rain.w);
    const Image calmB = g.render(calm.w);
    INFO("rain: " << differing(rainA, rainB) << " of the pixels moved; calm: " << differing(calmA, calmB));
    CHECK(differing(rainA, rainB) > 0.02f);
    CHECK(calmA.rgba == calmB.rgba);
    // The same frame again is the same picture (the ripples are a function of the clock only).
    CHECK(g.render(rain.w).rgba == rainB.rgba);
    // weatherResponse 0 removes the ripples with the puddles.
    rain.w.get<MeshRenderer>(rain.ball)->weatherResponse = 0.0f;
    const Image offA = g.render(rain.w);
    rain.w.advance_clock(0.37);
    CHECK(g.render(rain.w).rgba == offA.rgba);
}

TEST_CASE("weather look: the rings do not jump when the rain changes, late in the game") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Two rains almost the same (0.99 and 1.0) at a game time of 300 s. The speed of a ring must not depend on the rain: if it did, the phase
    // would differ by 0.5 * 0.01 * 300 = 1.5 cycles and every ring would be somewhere else. Only the 0.7% of the cells that gain a drop differ.
    Look a(write_state(g, "wl_ripple_099.weather.json", 1.0f, 0.0f, 0.99f).c_str());
    Look b(write_state(g, "wl_ripple_100.weather.json", 1.0f, 0.0f, 1.0f).c_str());
    make_pond(a);
    make_pond(b);
    a.run(40);
    b.run(40);
    REQUIRE(weather_output(a.w).precipitation == doctest::Approx(0.99f).epsilon(0.001));
    REQUIRE(weather_output(b.w).precipitation == doctest::Approx(1.0f).epsilon(0.001));
    a.w.advance_clock(300.0);
    b.w.advance_clock(300.0);
    const Image ia = g.render(a.w), ib = g.render(b.w);
    // The rings are really there: a half second later the picture is another one.
    a.w.advance_clock(0.5);
    const float moved = differing(ia, g.render(a.w));
    const float apart = differing(ia, ib);
    INFO("rain 0.99 against 1.0: " << apart << " of the pixels differ; the same rain half a second later: " << moved);
    CHECK(moved > 0.02f);
    CHECK(apart < 0.01f);
}
