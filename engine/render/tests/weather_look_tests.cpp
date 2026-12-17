// M109: the weather reaches the shaders. The Weather's output (wetness, snow cover, lightning flash, puddles) is the vec4 `fa_weather`
// of the lit mesh shader and the terrain, which darken and shine a wet porous surface, whiten the faces that look up under snow and
// brighten the ambient light and the sky in a flash (shaders/mesh_common.glsl fa_apply_weather, fa_flash_gain;
// docs/outdoors/OUTDOORS_WEATHER.md, "The weather look"). Every check compares two pictures of the same world, so the sun, the ambient light and the camera cancel out.
// The tolerances hold on llvmpipe and WARP as well as on a real GPU (a difference of 0.15 or more where the look is on, 0.02 where it is not;
// two pictures that must be the same are compared with same_picture, 2 steps of an 8-bit channel at most, never byte for byte, unless they are
// two draws of the very same frame).
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <sstream>

#include "fa/core/image_float.h"
#include "fa/scene/precipitation.h"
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
// `camY` and `pitch` move the camera: the rings of the ripples are 3 cm apart, so they show (fa_ripples) from a camera that is a metre or less
// above the water, and the tests of the ripples look from there.
void make_pond(Look& s, float camY = 3.0f, float pitch = -35.0f) {
    s.w.destroy(s.ball);
    Entity ground = make(s.w, "ground", {0, 0, -10});
    auto& m = s.w.add<MeshRenderer>(ground);
    m.mesh = "plane";
    m.color = Color{0.4f, 0.4f, 0.4f, 1};
    m.roughness = 0.7f;
    s.w.get<Transform>(ground)->scale = {60, 1, 60};
    s.ball = ground;
    s.w.get<Transform>(s.cam)->position = Vec3{0, camY, 0};
    s.w.get<Transform>(s.cam)->rotation = Vec3{pitch, 0, 0};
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

// The largest difference of any channel of any pixel, 0..1.
float max_diff(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height || a.rgba.size() != b.rgba.size()) return 1.0f;
    int worst = 0;
    for (std::size_t i = 0; i < a.rgba.size(); ++i) worst = std::max(worst, std::abs(int(a.rgba[i]) - int(b.rgba[i])));
    return float(worst) / 255.0f;
}

// "The same picture": a GPU may round a value that two paths of the shader compute differently, by a step of the 8-bit channel or two.
bool same_picture(const Image& a, const Image& b) { return max_diff(a, b) <= 2.0f / 255.0f; }

// The share of the pixels whose luminance differs by more than 0.01.
float differing(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x)
            if (std::fabs(luma(a.pixel(x, y)) - luma(b.pixel(x, y))) > 0.01f) ++n;
    return float(n) / float(a.width * a.height);
}

// The cover map filled by hand, as the runtime's rays would (no physics): a window around `camera` whose cells `under(ix, iz)` holds are
// covered by a roof at `roofY`, the others are open. Nothing in Look::run or in a render clears it.
template <class Under>
void fill_cover(World& w, Vec3 camera, Under under, float roofY) {
    PrecipitationCover& c = weather_store(w).precip.cover;
    c.begin(camera, w.rebase_count());
    for (int i = 0; i < kPrecipGridSide * kPrecipGridSide; ++i) {
        int ix = 0, iz = 0;
        c.next_origin(ix, iz);
        c.record(ix, iz, under(ix, iz) ? roofY : std::nanf(""));
    }
    REQUIRE(c.known_cells() == kPrecipGridSide * kPrecipGridSide);
}

// The share of the pixels of the rows [y0, y1) whose luminance differs by more than 0.01.
float differing_rows(const Image& a, const Image& b, int y0, int y1) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = 0; x < a.width; ++x)
            if (std::fabs(luma(a.pixel(x, y)) - luma(b.pixel(x, y))) > 0.01f) ++n;
    return float(n) / float(a.width * (y1 - y0));
}

// Steps the world until the lightning flash is at 0.5 or more (a storm strikes about six times a minute); the flash it reached.
float wait_for_flash(Look& s) {
    float flash = 0.0f;
    for (int i = 0; i < 6000 && flash < 0.5f; ++i) {  // up to 200 seconds
        s.run(1, 0.05f);
        flash = weather_output(s.w).lightningFlash;
    }
    return flash;
}

// The share of the pixels of the columns [x0, x1) whose luminance differs by more than 0.01.
float differing_in(const Image& a, const Image& b, int x0, int x1) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = x0; x < x1; ++x)
            if (std::fabs(luma(a.pixel(x, y)) - luma(b.pixel(x, y))) > 0.01f) ++n;
    return float(n) / float(a.height * (x1 - x0));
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
    CHECK(same_picture(base, sky));
    // weatherResponse is a value of the draw only while the weather has something to show.
    clear.mesh().weatherResponse = 0.25f;
    CHECK(same_picture(g.render(clear.w), base));
}

TEST_CASE("weather look: a lightning flash brightens the ambient light and the sky, and only while it lasts") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s("storm");
    s.run(2, 0.1f);
    const float flash = wait_for_flash(s);
    REQUIRE(flash >= 0.5f);
    // The same flash, drawn with the mesh's weatherResponse 1 and 0: the flash lights the ambient side of every mesh, wet look or not.
    const Image lit = g.render(s.w);
    s.mesh().weatherResponse = 0.0f;
    const Image lit0 = g.render(s.w);
    REQUIRE(weather_output(s.w).lightningFlash == doctest::Approx(flash));  // drawing does not step the weather
    s.run(1, 0.3f);  // the flash is over after a quarter of a second
    REQUIRE(weather_output(s.w).lightningFlash == 0.0f);
    const Image dark0 = g.render(s.w);
    s.mesh().weatherResponse = 1.0f;
    const Image dark = g.render(s.w);
    // The sphere's lit side keeps the sun; the sky behind it and the ambient side get 1 + 3 * flash times their light.
    const float skyLit = luma(lit.pixel(8, 8)), skyDark = luma(dark.pixel(8, 8));
    const float shadeLit = luma(lit.pixel(160, 90 + 24)), shadeDark = luma(dark.pixel(160, 90 + 24));
    const float shadeLit0 = luma(lit0.pixel(160, 90 + 24)), shadeDark0 = luma(dark0.pixel(160, 90 + 24));
    INFO("flash " << flash << ": sky " << skyDark << " -> " << skyLit << ", shade " << shadeDark << " -> " << shadeLit
                  << "; with weatherResponse 0: shade " << shadeDark0 << " -> " << shadeLit0);
    CHECK(skyLit > skyDark * 1.5f);
    CHECK(shadeLit > shadeDark * 1.5f);
    // The flash is not scaled by the mesh's weatherResponse: with 0 the same flash still lights the ambient side (a scaled
    // flash would leave the two pictures equal), though less than on the wet surface of the response 1, and the sky is the same picture.
    CHECK(shadeLit0 > shadeDark0 * 1.1f);
    CHECK(luma(lit0.pixel(8, 8)) == doctest::Approx(skyLit).epsilon(0.02));
}

TEST_CASE("weather look: the flash brightens an HDRI sky too (the picture's gain), and only while it lasts") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("environmentMap")) {
        MESSAGE("environmentMap is not supported on this GPU: not run");
        return;
    }
    // A dim, even sky: a bright one would be clipped by the picture's range before the flash showed.
    ImageF hdr = ImageF::create(16, 8, 3).value();
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 16; ++x) {
            float* p = hdr.at(x, y);
            p[0] = p[1] = p[2] = 0.01f;
        }
    const std::vector<std::uint8_t> bytes = encode_hdr(hdr);
    const std::string file = fs::path_to_utf8(g.projectDir / "assets" / "wl_flash.hdr");
    REQUIRE(fs::write_bytes(file, bytes.data(), bytes.size()).ok());
    Look s("storm");
    s.w.settings().environmentMap = "assets/wl_flash.hdr";
    s.run(2, 0.1f);
    const float flash = wait_for_flash(s);
    REQUIRE(flash >= 0.5f);
    const Image lit = g.render(s.w);
    s.run(1, 0.3f);
    REQUIRE(weather_output(s.w).lightningFlash == 0.0f);
    const Image dark = g.render(s.w);
    const float skyLit = luma(lit.pixel(8, 8)), skyDark = luma(dark.pixel(8, 8));
    INFO("flash " << flash << ": the HDRI sky " << skyDark << " -> " << skyLit);
    CHECK(skyDark > 0.02f);  // the picture is drawn at all
    CHECK(skyLit > skyDark * 1.3f);
}

TEST_CASE("weather look: the flash brightens a physical sky too (the exposure), and only while it lasts") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("physicalSky")) {
        MESSAGE("physicalSky is not supported on this GPU: not run");
        return;
    }
    Look s("storm");
    s.w.settings().skyModel = SkyModel::Physical;
    s.w.settings().skyExposure = 0.1f;  // dim: the flash must not be clipped by the picture's range
    s.run(2, 0.1f);
    const float flash = wait_for_flash(s);
    REQUIRE(flash >= 0.5f);
    const Image lit = g.render(s.w);
    s.run(1, 0.3f);
    REQUIRE(weather_output(s.w).lightningFlash == 0.0f);
    const Image dark = g.render(s.w);
    const float skyLit = luma(lit.pixel(8, 8)), skyDark = luma(dark.pixel(8, 8));
    INFO("flash " << flash << ": the physical sky " << skyDark << " -> " << skyLit);
    CHECK(skyDark > 0.02f);
    CHECK(skyLit > skyDark * 1.3f);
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
    CHECK(same_picture(g.render(none.w), g.render(s.w)));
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
    CHECK(same_picture(on, off));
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
    make_pond(rain, 0.5f, -45.0f);  // close to the water: the rings are 3 cm apart (they fade out from afar)
    make_pond(calm, 0.5f, -45.0f);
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
    CHECK(same_picture(calmA, calmB));
    // The same frame again is the same picture (the ripples are a function of the clock only).
    CHECK(g.render(rain.w).rgba == rainB.rgba);
    // weatherResponse 0 removes the ripples with the puddles.
    rain.w.get<MeshRenderer>(rain.ball)->weatherResponse = 0.0f;
    const Image offA = g.render(rain.w);
    rain.w.advance_clock(0.37);
    CHECK(same_picture(g.render(rain.w), offA));
}

TEST_CASE("weather look: the rings do not jump when the rain changes, late in the game") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Two rains almost the same (0.99 and 1.0) at a game time of 300 s. The speed of a ring must not depend on the rain: if it did, the phase
    // would differ by 0.5 * 0.01 * 300 = 1.5 cycles and every ring would be somewhere else. Only the 0.7% of the cells that gain a drop differ.
    Look a(write_state(g, "wl_ripple_099.weather.json", 1.0f, 0.0f, 0.99f).c_str());
    Look b(write_state(g, "wl_ripple_100.weather.json", 1.0f, 0.0f, 1.0f).c_str());
    make_pond(a, 0.5f, -45.0f);
    make_pond(b, 0.5f, -45.0f);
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

// The pond of make_pond seen from (0, 3, 0): the ground from x = -7 to 7 in view, the middle of the picture is x = 0 (column 160 of 320). The
// cells with ix < 0 are the left half. 45 columns (0.35 m at the near edge) are left out around the middle, where the 1 m cells blend.
TEST_CASE("weather look: a roof keeps the puddles off the ground under it and only there") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s(write_state(g, "wl_shelter_pond.weather.json", 1.0f, 0.0f, 0.8f).c_str());
    make_pond(s);
    s.run(40);
    REQUIRE(weather_output(s.w).puddles > 0.95f);
    s.w.settings().skyColor = Color{3, 3, 3, 1};
    s.w.settings().horizonColor = Color{3, 3, 3, 1};
    MeshRenderer& ground = *s.w.get<MeshRenderer>(s.ball);
    ground.weatherResponse = 0.0f;
    const Image dry = g.render(s.w);
    ground.weatherResponse = 1.0f;
    const Image open = g.render(s.w);  // no cover map at all
    // The pond has puddles in both halves.
    REQUIRE(differing_in(dry, open, 0, 115) > 0.05f);
    REQUIRE(differing_in(dry, open, 205, 320) > 0.05f);
    // The left half under a roof 2 m above the ground (1 m below the camera's rays' start does not matter: the roof is a cell value).
    fill_cover(s.w, Vec3{0, 3, 0}, [](int ix, int) { return ix < 0; }, 2.0f);
    const Image half = g.render(s.w);
    INFO("covered half: " << differing_in(dry, half, 0, 115) << " of its pixels differ from the dry ground; open half: "
                          << differing_in(open, half, 205, 320) << " differ from the pond without a map");
    CHECK(differing_in(dry, half, 0, 115) == 0.0f);     // as if there was no weather there
    CHECK(differing_in(open, half, 205, 320) == 0.0f);  // the open half is what it was
    CHECK(differing_in(dry, half, 205, 320) > 0.05f);
    // The map with nothing covered, and the map dropped, are the pond as it is.
    fill_cover(s.w, Vec3{0, 3, 0}, [](int, int) { return false; }, 2.0f);
    CHECK(same_picture(g.render(s.w), open));
    weather_store(s.w).precip.cover.deactivate();
    CHECK(same_picture(g.render(s.w), open));
    // A map that is there while the weather has nothing to show changes nothing either.
    Look none(write_state(g, "wl_shelter_dry.weather.json", 0.0f, 0.0f, 0.8f).c_str());
    make_pond(none);
    none.run(40);
    none.w.settings().skyColor = Color{3, 3, 3, 1};
    none.w.settings().horizonColor = Color{3, 3, 3, 1};
    const Image plain = g.render(none.w);
    fill_cover(none.w, Vec3{0, 3, 0}, [](int ix, int) { return ix < 0; }, 2.0f);
    CHECK(same_picture(g.render(none.w), plain));
}

TEST_CASE("weather look: ground above the roof of its cell is not sheltered") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s(write_state(g, "wl_shelter_above.weather.json", 1.0f, 0.0f, 0.8f).c_str());
    make_pond(s);
    s.run(40);
    s.w.settings().skyColor = Color{3, 3, 3, 1};
    s.w.settings().horizonColor = Color{3, 3, 3, 1};
    const Image open = g.render(s.w);
    // A roof at 0.2 m: the ground (y = 0, tested 0.3 m up along its normal) is above it. Every cell is covered and nothing is spared.
    fill_cover(s.w, Vec3{0, 3, 0}, [](int, int) { return true; }, 0.2f);
    CHECK(same_picture(g.render(s.w), open));
    // The same cells with the roof 2 m up shelter all of it: the ground is what the dry one is.
    fill_cover(s.w, Vec3{0, 3, 0}, [](int, int) { return true; }, 2.0f);
    const Image under = g.render(s.w);
    MeshRenderer& ground = *s.w.get<MeshRenderer>(s.ball);
    ground.weatherResponse = 0.0f;
    const Image dry = g.render(s.w);
    CHECK(differing(dry, under) == 0.0f);
    CHECK(differing(dry, open) > 0.05f);
}

TEST_CASE("weather look: the inner face of a wall under the roof stays dry and its outer face gets wet") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s("rain");
    s.run(20);
    REQUIRE(weather_output(s.w).wetness > 0.85f);
    // A slab 8 m wide, 8 m tall and 0.2 m thick in the plane z = 0, a roof over everything behind it (z < 0).
    s.mesh().mesh = "cube";
    s.w.get<Transform>(s.ball)->scale = {8, 8, 0.2f};
    s.mesh().color = Color{0.6f, 0.6f, 0.6f, 1};
    auto look_from = [&](float z, float yaw) {
        s.w.get<Transform>(s.cam)->position = Vec3{0, 0, z};
        s.w.get<Transform>(s.cam)->rotation = Vec3{0, yaw, 0};
    };
    auto dry_and_wet = [&](Image& dry, Image& wet) {
        s.mesh().weatherResponse = 0.0f;
        dry = g.render(s.w);
        s.mesh().weatherResponse = 1.0f;
        wet = g.render(s.w);
    };
    Image dryFront, wetFront, dryBack, wetBack;
    look_from(4, 0);
    fill_cover(s.w, Vec3{0, 0, 4}, [](int, int iz) { return iz < 0; }, 6.0f);
    dry_and_wet(dryFront, wetFront);
    look_from(-4, 180);
    fill_cover(s.w, Vec3{0, 0, -4}, [](int, int iz) { return iz < 0; }, 6.0f);
    dry_and_wet(dryBack, wetBack);
    INFO("outer face: " << differing(dryFront, wetFront)
                        << " of the pixels wet; inner face: " << differing(dryBack, wetBack));
    CHECK(differing(dryFront, wetFront) > 0.1f);  // the face on the open side
    CHECK(differing(dryBack, wetBack) == 0.0f);   // the face under the roof
    // Without the map the inner face is wet too.
    weather_store(s.w).precip.cover.deactivate();
    Image dryNone, wetNone;
    dry_and_wet(dryNone, wetNone);
    CHECK(differing(dryNone, wetNone) > 0.1f);
}

TEST_CASE("weather look: the roof map is a window of 32 cells: it follows its origin and what is outside it is open") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s(write_state(g, "wl_shelter_window.weather.json", 1.0f, 0.0f, 0.8f).c_str());
    make_pond(s);
    s.run(40);
    s.w.settings().skyColor = Color{3, 3, 3, 1};
    s.w.settings().horizonColor = Color{3, 3, 3, 1};
    const Image open = g.render(s.w);
    auto left = [](int ix, int) { return ix < 0; };
    fill_cover(s.w, Vec3{0, 3, 0}, left, 2.0f);  // the window is x in [-16, 16)
    const Image centred = g.render(s.w);
    CHECK(differing_in(open, centred, 0, 115) > 0.05f);  // the covered half is spared
    // The window moves 8 cells right (x in [-8, 24)): the cells wrap around the ring and the left half is covered the same.
    fill_cover(s.w, Vec3{8, 3, 0}, left, 2.0f);
    CHECK(same_picture(g.render(s.w), centred));
    // ... and 13 cells left (x in [-29, 3)), the other way round.
    fill_cover(s.w, Vec3{-13, 3, 0}, left, 2.0f);
    CHECK(same_picture(g.render(s.w), centred));
    // A window that does not hold the pond (x in [24, 56)) spares nothing: the same cells as the first time are not there.
    fill_cover(s.w, Vec3{40, 3, 0}, left, 2.0f);
    CHECK(same_picture(g.render(s.w), open));
}

TEST_CASE("weather look: the ripples fade out where a ring is under two pixels: far away and at a grazing angle") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look rain(write_state(g, "wl_fade_rain.weather.json", 1.0f, 0.0f, 1.0f).c_str());
    Look calm(write_state(g, "wl_fade_calm.weather.json", 1.0f, 0.0f, 0.0f).c_str());
    // 0.5 m above the water, looking 20 degrees below the horizon: the top of the picture is the horizon, the bottom 40 degrees below it.
    make_pond(rain, 0.5f, -20.0f);
    make_pond(calm, 0.5f, -20.0f);
    rain.run(40);
    calm.run(40);
    rain.w.advance_clock(0.37);
    calm.w.advance_clock(0.37);
    for (Look* l : {&rain, &calm}) {
        l->w.settings().skyColor = Color{3, 3, 3, 1};
        l->w.settings().horizonColor = Color{3, 3, 3, 1};
    }
    const Image a = g.render(rain.w), b = g.render(calm.w);
    const float farRows = differing_rows(a, b, 0, 90), nearRows = differing_rows(a, b, 150, 180);
    INFO("the rings change " << farRows << " of the far half's pixels and " << nearRows << " of the near strip's");
    CHECK(farRows == 0.0f);    // a pixel there covers more than 3 cm: no ring is drawn
    CHECK(nearRows > 0.004f);  // the water just below the camera has them
}

TEST_CASE("weather look: puddles and ripples stay where they are when the world origin is rebased") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s(write_state(g, "wl_rebase_pond.weather.json", 1.0f, 0.0f, 1.0f).c_str());
    make_pond(s, 0.5f, -45.0f);  // close, so the rings are in the picture too
    s.run(40);
    s.w.settings().skyColor = Color{3, 3, 3, 1};
    s.w.settings().horizonColor = Color{3, 3, 3, 1};
    MeshRenderer& ground = *s.w.get<MeshRenderer>(s.ball);
    ground.weatherResponse = 0.0f;
    const Image dry = g.render(s.w);
    ground.weatherResponse = 1.0f;
    const Image before = g.render(s.w);
    REQUIRE(differing(dry, before) > 0.1f);  // puddles are there
    // The camera and the ground are roots: a rebase moves them and the origin by the same amounts, and the picture is the same one. The two
    // offsets are no multiple of the pattern's period (1280 m), and the second brings the origin back through a negative one.
    s.w.rebase(Vec3{384, 0, -640});
    REQUIRE(s.w.rebase_count() == 1);
    const Image after = g.render(s.w);
    INFO("after a rebase of (384, 0, -640): " << differing(before, after) << " of the pixels differ, at most "
                                              << max_diff(before, after));
    // Away from the origin the float positions round differently, so a few edge pixels of the rings change (0.4% of them on
    // Mesa's Vulkan llvmpipe): 1% still catches puddles that moved, which change far more than 10% of the picture.
    CHECK(differing(before, after) < 0.01f);
    s.w.rebase(Vec3{-1024, 0, 256});
    const Image again = g.render(s.w);
    INFO("after a second rebase: " << differing(before, again) << " of the pixels differ");
    CHECK(differing(before, again) < 0.01f);
    // Back at the origin (0, 0, 0): the local positions are the first ones again.
    s.w.rebase(Vec3{640, 0, 384});
    REQUIRE(s.w.origin().x == 0.0);
    REQUIRE(s.w.origin().z == 0.0);
    CHECK(differing(before, g.render(s.w)) < 0.002f);
}

TEST_CASE("weather look: the frame after a rebase does not use the roof map of the old origin") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Look s(write_state(g, "wl_rebase_cover.weather.json", 1.0f, 0.0f, 0.8f).c_str());
    make_pond(s);
    s.run(40);
    s.w.settings().skyColor = Color{3, 3, 3, 1};
    s.w.settings().horizonColor = Color{3, 3, 3, 1};
    const Image open = g.render(s.w);
    fill_cover(s.w, Vec3{0, 3, 0}, [](int ix, int) { return ix < 0; }, 2.0f);
    const Image half = g.render(s.w);
    REQUIRE(differing(open, half) > 0.05f);  // the map spares the left half
    // A rebase of 2 m: the map is still in the world and its cells are still under the pond, but they are the cells of the old origin until the
    // runtime moves the window again (PrecipitationCover::begin), and the picture must not use them.
    s.w.rebase(Vec3{2, 0, 0});
    REQUIRE(weather_store(s.w).precip.cover.rebase_count() != s.w.rebase_count());
    CHECK(same_picture(g.render(s.w), open));
    // The map made again for the new origin (its cells are now 2 m to the left in local coordinates) is the same picture as before the rebase.
    fill_cover(s.w, Vec3{-2, 3, 0}, [](int ix, int) { return ix < -2; }, 2.0f);
    REQUIRE(weather_store(s.w).precip.cover.rebase_count() == s.w.rebase_count());
    CHECK(differing(half, g.render(s.w)) < 0.002f);
}
