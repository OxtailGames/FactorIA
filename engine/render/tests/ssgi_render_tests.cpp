// M126.1: screen-space global illumination (src/renderer_ssgi.cpp, shaders/ssgi.glsl, PostProcess.ssgi*).
//
// The corner: a camera at (0, 4, 4) that looks 45 degrees down on a lit floor (albedo 0.8, ambient 0.4) and a wall 2 m high whose face is
// the plane z = 0, unlit red (so it sends out the radiance (1, 0, 0) exactly). For a floor point d metres from the wall the wall covers
//     c(d) = (1 - d / sqrt(d^2 + h^2)) / 2
// of the cosine-weighted hemisphere (a very wide strip of height h seen from a perpendicular surface); the effect looks within its
// radius only, so the tests integrate the part of the strip that is that near. The effect replaces that share of
// the ambient light A with the wall's radiance L:  on - off = albedo * c * (L - A),  so (red gain) - (green gain) = albedo * c * L
// whatever the ambient light and the floor's own specular are. In the 320 x 180 picture column 160 has d = 0.5 on row 100, d = 1 on row
// 112 and d = 2 on row 142; the crease is on row 90.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

#include "frame_graph.h"
#include "renderer_ssgi.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kAlbedo = 0.8f;

// A renderer of its own on the test GPU, at 320x180 design pixels: every case starts without any history.
struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx, int samples = 1, const char* sceneFormat = nullptr) : g(gx) {
        EnvGuard hook("FA_SCENE_FORMAT", sceneFormat);  // read while this renderer starts
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.sampleCount = samples;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    void frame(World& w) {
        r.begin_frame();
        r.render_world(w, 1.0f / 60.0f);
        r.end_frame();
        g.gpu.end_frame();
    }
    Image image() {
        Image img;
        std::string err;
        const bool captured = r.capture(img, &err);
        INFO("capture error: " << err);
        REQUIRE(captured);
        return img;
    }
    Image draw(World& w, int frames = 1) {
        for (int i = 0; i < frames; ++i) frame(w);
        return image();
    }
    std::vector<std::string> order() {
        const render::FrameGraph* graph = render::renderer_frame_graph(r);
        REQUIRE(graph != nullptr);
        return graph->order_names();
    }
};

int count_with(const std::vector<std::string>& names, const std::string& part) {
    int n = 0;
    for (const std::string& s : names)
        if (s.find(part) != std::string::npos) ++n;
    return n;
}

bool supported(Gfx& g) {
    const bool yes = g.renderer.supports("ssgi");
    if (!yes) MESSAGE("skipped: this backend does not run ssgi (render.supports)");
    return yes;
}

Entity add_camera(World& w, const char* name, Vec3 pos, Vec3 rotation) {
    Entity cam = make(w, name, pos);
    w.get<Transform>(cam)->rotation = rotation;
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60.0f;
    c.clearColor = Color{0, 0, 0, 1};
    return cam;
}
Entity add_mesh(World& w, const char* mesh, Vec3 pos, Vec3 scale, Color color, bool unlit) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    m.unlit = unlit;
    m.roughness = 1.0f;
    return e;
}
void set_ambient(World& w, float level) {
    const Color c{level, level, level, 1.0f};
    w.settings().colorSpace = ColorSpace::Gamma;
    w.settings().ambientLight = w.settings().skyColor = w.settings().horizonColor = c;
}

struct Corner {
    World w;
    Entity cam = kNullEntity, floor = kNullEntity, wall = kNullEntity;
    explicit Corner(float ambient = 0.4f) {
        set_ambient(w, ambient);
        cam = add_camera(w, "cam", {0, 4, 4}, {-45, 0, 0});
        floor = add_mesh(w, "plane", {0, 0, 0}, {40, 1, 40}, Color{kAlbedo, kAlbedo, kAlbedo, 1}, false);
        wall = add_mesh(w, "cube", {0, 1, -0.5f}, {40, 2, 1}, Color{1, 0, 0, 1}, true);
    }
    // The wall as a lit black surface that gives out `colour`: a panel in a dark room.
    void emissive_wall(Color colour) {
        MeshRenderer& m = *w.get<MeshRenderer>(wall);
        m.unlit = false;
        m.color = Color{0, 0, 0, 1};
        m.emissive = colour;
    }
    PostProcess& ssgi(SsgiQuality quality = SsgiQuality::Medium) {
        PostProcess& p = w.add<PostProcess>(cam);
        p.ssgiEnabled = true;
        p.ssgiQuality = quality;
        p.ssgiRadius = 4.0f;
        p.ssgiThickness = 1.0f;
        return p;
    }
};

// The same share of the wall's points within `radius` of the floor point, which is all the effect looks for (numeric integral of
// cos_floor * cos_wall / (pi r^2) over the wall; with a large radius it is c(d) above).
double wall_cover(double d, double radius = 4.0, double h = 2.0) {
    constexpr int kAcross = 2000, kRows = 100;
    const double half = std::min(radius, 20.0);
    double sum = 0.0;
    for (int i = 0; i < kAcross; ++i) {
        const double x = -half + (i + 0.5) * 2.0 * half / kAcross;
        for (int j = 0; j < kRows; ++j) {
            const double y = (j + 0.5) * h / kRows;
            const double r2 = x * x + y * y + d * d;
            if (r2 <= radius * radius) sum += y * d / (r2 * r2);
        }
    }
    return sum * (2.0 * half / kAcross) * (h / kRows) / 3.14159265358979323846;
}

struct Rgb {
    double r = 0, g = 0, b = 0;
};
// The mean of a 17 x 3 window in 8-bit levels.
Rgb window(const Image& img, int cx, int cy) {
    Rgb s;
    int n = 0;
    for (int y = cy - 1; y <= cy + 1; ++y)
        for (int x = cx - 8; x <= cx + 8; ++x, ++n) {
            const Color c = img.pixel(x, y);
            s.r += c.r * 255.0;
            s.g += c.g * 255.0;
            s.b += c.b * 255.0;
        }
    return {s.r / n, s.g / n, s.b / n};
}
int c8(float v) { return int(std::lround(v * 255.0f)); }
int max_diff(const Image& a, const Image& b, int x0 = 0, int y0 = 0, int x1 = 320, int y1 = 180) {
    int d = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            d = std::max({d, std::abs(c8(p.r) - c8(q.r)), std::abs(c8(p.g) - c8(q.g)), std::abs(c8(p.b) - c8(q.b))});
        }
    return d;
}

// Puts in place of the corner's floor a quad of the same colour whose material has an occlusion map that holds `value` of 255.
void occluded_floor(Own& own, Corner& c, std::uint8_t value) {
    Image map;
    map.width = map.height = 2;
    map.rgba.assign(16, value);
    std::string error;
    const std::string texture = own.r.create_runtime_texture(map, &error);
    INFO("occlusion map: " << error);
    REQUIRE_FALSE(texture.empty());
    MeshMaterial material;
    material.name = "occluded";
    material.occlusionTexture = texture;
    MeshInput in;
    in.positions = {-20, 0, 20, 20, 0, 20, 20, 0, -20, -20, 0, -20};
    in.uvs = {0, 1, 1, 1, 1, 0, 0, 0};
    in.normals = {0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0};
    in.tangents = {1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1};
    in.indices = {0, 1, 2, 0, 2, 3};
    in.hasIndices = true;
    in.submeshes = {{material, 0, 6}};
    const auto id = c.w.meshes().create(in);
    REQUIRE(id.ok());
    MeshRenderer& m = *c.w.get<MeshRenderer>(c.floor);
    m.mesh = *id;
    c.w.get<Transform>(c.floor)->scale = {1, 1, 1};
}
// What turning the effect on changes on the floor 1 m from the wall (row 112), in 8-bit levels, and the most it changes any floor pixel.
struct Change {
    double r = 0, g = 0;
    int most = 0;
};
Change change_of(Own& own, Corner& c) {
    const Image off = own.draw(c.w, 2);
    c.ssgi();
    const Image on = own.draw(c.w, 40);
    const Rgb a = window(off, 160, 112), b = window(on, 160, 112);
    return {b.r - a.r, b.g - a.g, max_diff(off, on, 0, 95, 320, 180)};
}

struct Spot {
    int row;
    double d;
};
constexpr Spot kSpots[] = {{100, 0.5}, {112, 1.0}, {142, 2.0}};
// How far the measured share may be from the geometry's: the march samples the picture, at half resolution.
constexpr double kLow = 0.65, kHigh = 1.25;

}  // namespace

TEST_CASE("ssgi: the floor next to a red wall takes its colour, by what the geometry covers") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    for (SsgiQuality quality : {SsgiQuality::Low, SsgiQuality::Medium, SsgiQuality::Ultra}) {
        INFO("quality " << int(quality));
        Corner s;
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        const Image off = own.draw(s.w);
        s.ssgi(quality);
        const Image on = own.draw(s.w, 32);
        for (const Spot& spot : kSpots) {
            const Rgb a = window(off, 160, spot.row), b = window(on, 160, spot.row);
            const double expected = kAlbedo * wall_cover(spot.d) * 255.0;
            const double measured = (b.r - a.r) - (b.g - a.g);
            INFO("d " << spot.d << ": off " << a.r << "," << a.g << " on " << b.r << "," << b.g << " expected "
                      << expected << " measured " << measured);
            CHECK(measured > kLow * expected);
            CHECK(measured < kHigh * expected);
            CHECK(b.r > a.r + 5.0);  // redder than with it off
            CHECK(b.g < a.g);        // and the wall is where the ambient light's green came from
        }
        // The wall is unlit: it takes nothing. The furthest floor takes less than the nearest.
        CHECK(max_diff(off, on, 100, 50, 220, 80) == 0);
    }
}

TEST_CASE(
    "ssgi: the material's occlusion weighs what it adds and takes, so it never takes more ambient than the pixel has") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE(own.ok);
    auto at = [&](std::uint8_t occlusion) {
        Corner c;
        occluded_floor(own, c, occlusion);
        return change_of(own, c);
    };
    const Change open = at(255), quarter = at(64), shut = at(0);
    const double share = 64.0 / 255.0;
    INFO("green " << open.g << " / " << quarter.g << " / " << shut.g << ", red " << open.r << " / " << quarter.r);
    CHECK(open.g < -6.0);  // the share of the ambient light the wall covers
    CHECK(open.r > 20.0);
    CHECK(std::abs(quarter.g - share * open.g) <= 1.0);
    CHECK(std::abs((quarter.r - quarter.g) - share * (open.r - open.g)) <= 1.5);
    CHECK(shut.most <= 1);  // no ambient light on the surface: nothing to take, and no indirect light to add
}

TEST_CASE("ssgi: a target of 8 bits, which cannot blend a negative light, gets the same change in two draws") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    auto change = [&](const char* format) {
        Own own(g, 1, format);
        REQUIRE_MESSAGE(own.ok, own.error);
        Corner c;
        return change_of(own, c);
    };
    const Change exact = change(nullptr), stepped = change("rgba8");
    INFO("red " << exact.r << " / " << stepped.r << ", green " << exact.g << " / " << stepped.g);
    CHECK(stepped.r > 20.0);  // what is added
    CHECK(stepped.g < -6.0);  // what is taken
    CHECK(std::abs(stepped.r - exact.r) <= 2.0);
    CHECK(std::abs(stepped.g - exact.g) <= 2.0);
}

TEST_CASE("ssgi: the scene's fog dims what it adds and takes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE(own.ok);
    // The floor point is 5 m from the camera: both fogs leave half of its light there.
    auto at = [&](int fog) {
        Corner c;
        SceneSettings& ss = c.w.settings();
        ss.fogColor = Color{0, 0, 0, 1};
        if (fog == 1) ss.fogDensity = 0.1665f;
        if (fog == 2) {
            ss.fogMode = FogMode::Linear;
            ss.fogStart = 3.0f;
            ss.fogEnd = 7.0f;
        }
        return change_of(own, c);
    };
    const Change clear = at(0);
    REQUIRE(clear.g < -6.0);
    for (int fog = 1; fog <= 2; ++fog) {
        const Change dim = at(fog);
        INFO("fog " << fog << ": green " << dim.g << " of " << clear.g << ", red " << dim.r << " of " << clear.r);
        CHECK(std::abs(dim.g - 0.5 * clear.g) <= 1.0);
        CHECK(dim.r - dim.g > 0.0);
        CHECK(dim.r - dim.g <= 0.5 * (clear.r - clear.g) + 1.0);  // the wall it reads is fogged too
    }
}

TEST_CASE("ssgi: an emissive panel lights the floor of a dark room") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s(0.0f);
    s.emissive_wall(Color{1.0f, 0.5f, 0.0f, 1.0f});
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    const Image off = own.draw(s.w);
    s.ssgi();
    const Image on = own.draw(s.w, 32);
    for (const Spot& spot : kSpots) {
        const Rgb a = window(off, 160, spot.row), b = window(on, 160, spot.row);
        const double expected = kAlbedo * wall_cover(spot.d) * 255.0;
        INFO("d " << spot.d << ": off " << a.r << " on " << b.r << "," << b.g << "," << b.b << " expected "
                  << expected);
        CHECK(a.r < 4.0);
        CHECK(b.r - a.r > kLow * expected);
        CHECK(b.r - a.r < kHigh * expected);
        CHECK(std::abs((b.g - a.g) - 0.5 * (b.r - a.r)) < 4.0);  // the panel's own colour
        CHECK(b.b < 3.0);
    }
}

TEST_CASE("ssgi: off is the frame as it was; on declares its passes, by name") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    const Image plain = own.draw(s.w);
    const std::vector<std::string> plainOrder = own.order();
    CHECK(count_with(plainOrder, "ssgi") == 0);
    CHECK(count_with(plainOrder, "game-opaque") == 0);
    CHECK(count_with(plainOrder, "gbuffer") == 0);
    CHECK(count_with(plainOrder, "prepass") == 0);
    render::Ssgi* ssgi = RendererTestAccess::ssgi(own.r);
    REQUIRE(ssgi != nullptr);

    PostProcess& p = s.ssgi();
    p.ssgiEnabled = false;
    CHECK(max_diff(plain, own.draw(s.w)) == 0);
    CHECK(own.order() == plainOrder);
    p.ssgiEnabled = true;
    p.ssgiIntensity = 0.0f;  // nothing to add: no pass
    CHECK(max_diff(plain, own.draw(s.w)) == 0);
    CHECK(own.order() == plainOrder);
    CHECK(ssgi->histories() == 0);

    p.ssgiIntensity = 1.0f;
    own.draw(s.w);
    const std::vector<std::string> order = own.order();
    for (const char* pass : {"gbuffer", "game-opaque", "/ssgi-trace", "/ssgi-temporal", "/ssgi-blur-h", "/ssgi-blur-v",
                             "/ssgi-upsample"}) {
        INFO(pass);
        CHECK(count_with(order, pass) == 1);
    }
    CHECK(ssgi->histories() == 1);
    CHECK(ssgi->history_bytes() == std::uint64_t(160) * 90 * 32);  // half resolution, two sides of two RGBA16F images
    p.ssgiQuality = SsgiQuality::Ultra;
    own.draw(s.w);
    CHECK(ssgi->history_bytes() == std::uint64_t(320) * 180 * 32);
    // Turned off again: the frame of before, and the history goes.
    p.ssgiEnabled = false;
    CHECK(max_diff(plain, own.draw(s.w, 3)) == 0);
    CHECK(own.order() == plainOrder);
    CHECK(ssgi->histories() == 0);
}

TEST_CASE("ssgi: a multisampled target keeps its picture through the split of the main pass") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s;
    Own own(g, 4);
    REQUIRE_MESSAGE(own.ok, own.error);
    const Image off = own.draw(s.w);
    s.ssgi();
    const Image on = own.draw(s.w, 16);
    const Rgb a = window(off, 160, 112), b = window(on, 160, 112);
    CHECK((b.r - a.r) - (b.g - a.g) > kLow * kAlbedo * wall_cover(1.0) * 255.0);
    CHECK(max_diff(off, on, 100, 50, 220, 80) == 0);  // the wall, drawn before the effect, is still there
}

TEST_CASE("ssgi: two runs give the same picture, and a still picture does not flicker after 16 frames") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    std::vector<Image> first, second;
    for (std::vector<Image>* out : {&first, &second}) {
        Corner s;
        s.ssgi();
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        out->push_back(own.draw(s.w, 16));
        out->push_back(own.draw(s.w));
    }
    CHECK(max_diff(first[0], second[0]) == 0);
    CHECK(max_diff(first[1], second[1]) == 0);
    CHECK(max_diff(first[0], first[1]) <= 2);  // frames 16 and 17
}

TEST_CASE("ssgi: a light switched off is gone within 0.3 seconds") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s(0.0f);
    s.emissive_wall(Color{1, 1, 1, 1});
    s.ssgi();
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    const Image lit = own.draw(s.w, 32);
    CHECK(window(lit, 160, 112).r > 30.0);
    s.w.get<MeshRenderer>(s.wall)->emissive = Color{0, 0, 0, 1};
    const Image dark = own.draw(s.w, 18);
    Own fresh(g);
    REQUIRE_MESSAGE(fresh.ok, fresh.error);
    CHECK(max_diff(dark, fresh.draw(s.w, 18)) <= 2);
}

TEST_CASE("ssgi: a moving lamp leaves no trail") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    // A small emissive cube over the floor of a dark room, moving to the right.
    const auto build = [](World& w) {
        set_ambient(w, 0.0f);
        const Entity cam = add_camera(w, "cam", {0, 4, 4}, {-45, 0, 0});
        add_mesh(w, "plane", {0, 0, 0}, {40, 1, 40}, Color{kAlbedo, kAlbedo, kAlbedo, 1}, false);
        const Entity lamp = add_mesh(w, "cube", {-2.5f, 0.4f, 0}, {0.6f, 0.6f, 0.6f}, Color{0, 0, 0, 1}, false);
        w.get<MeshRenderer>(lamp)->emissive = Color{1, 1, 1, 1};
        PostProcess& p = w.add<PostProcess>(cam);
        p.ssgiEnabled = true;
        p.ssgiIntensity = 4.0f;
        p.ssgiThickness = 1.0f;
        return lamp;
    };
    World moving;
    const Entity lamp = build(moving);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    own.draw(moving, 20);
    for (int i = 1; i <= 30; ++i) {
        moving.get<Transform>(lamp)->position.x = -2.5f + float(i) * (4.0f / 30.0f);
        own.frame(moving);
    }
    const Image during = own.image();  // the lamp is at x = 1.5 and still moving
    World still;
    const Entity at = build(still);
    still.get<Transform>(at)->position.x = 1.5f;
    Own ref(g);
    REQUIRE_MESSAGE(ref.ok, ref.error);
    const Image reference = ref.draw(still, 32);
    // The floor where the lamp was (left third of the picture): no brighter than it is without the lamp ever having been there.
    int worst = 0;
    for (int y = 90; y < 150; ++y)
        for (int x = 0; x < 100; ++x) worst = std::max(worst, c8(during.pixel(x, y).r) - c8(reference.pixel(x, y).r));
    CHECK(worst <= 4);
    const Image after = own.draw(moving, 32);
    CHECK(max_diff(after, reference) <= 12);  // and the lamp's new place has its light
}

TEST_CASE("ssgi: the half-resolution light does not bleed over a depth step") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    // A white box above the height of the emissive wall, in front of the lit floor on screen: nothing that gives light is in the
    // hemisphere of any face the camera sees, so it stays black while the floor around its outline is bright.
    Corner s(0.0f);
    s.emissive_wall(Color{1, 1, 1, 1});
    Entity box = add_mesh(s.w, "cube", {0, 2.65f, 2.95f}, {0.5f, 0.5f, 0.5f}, Color{1, 1, 1, 1}, true);
    s.w.get<MeshRenderer>(box)->color = Color{0, 1, 0, 1};
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    const Image mask = own.draw(s.w);  // the unlit green box marks its pixels
    MeshRenderer& m = *s.w.get<MeshRenderer>(box);
    m.unlit = false;
    m.color = Color{1, 1, 1, 1};
    s.ssgi();
    const Image on = own.draw(s.w, 32);
    int pixels = 0, worst = 0, around = 0;
    for (int y = 1; y < 179; ++y)
        for (int x = 1; x < 319; ++x) {
            const auto green = [&](int px, int py) {
                return c8(mask.pixel(px, py).g) > 250 && c8(mask.pixel(px, py).r) < 5;
            };
            if (green(x, y)) {
                ++pixels;
                worst = std::max(worst, c8(on.pixel(x, y).r));
            } else if (green(x - 1, y) || green(x + 1, y) || green(x, y - 1) || green(x, y + 1)) {
                around = std::max(around, c8(on.pixel(x, y).r));
            }
        }
    INFO("box pixels " << pixels << ", brightest " << worst << ", brightest floor beside it " << around);
    REQUIRE(pixels > 100);
    CHECK(around > 20);
    CHECK(worst <= 4);
}

TEST_CASE("ssgi: an orthographic camera") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s;
    Camera& c = *s.w.get<Camera>(s.cam);
    c.projection = Projection::Orthographic;
    c.orthoSize = 2.5f;
    s.w.get<Transform>(s.cam)->position = {0, 10, 10};
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    const Image off = own.draw(s.w);
    s.ssgi();
    const Image on = own.draw(s.w, 32);
    // The floor point d is seen on row 90 * (1 + d * sin45 / 2.5).
    for (const double d : {0.5, 1.0}) {
        const int row = int(std::lround(90.0 * (1.0 + d * std::sqrt(0.5) / 2.5)));
        const Rgb a = window(off, 160, row), b = window(on, 160, row);
        const double expected = kAlbedo * wall_cover(d) * 255.0;
        const double measured = (b.r - a.r) - (b.g - a.g);
        INFO("d " << d << " row " << row << ": expected " << expected << " measured " << measured);
        CHECK(measured > kLow * expected);
        CHECK(measured < kHigh * expected);
    }
}

TEST_CASE("ssgi: each camera of a split screen has its own light and history") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s;
    s.w.get<Camera>(s.cam)->viewport = {0, 0, 0.5f, 1};
    const Entity right = add_camera(s.w, "right", {0, 4, 4}, {-45, 0, 0});
    s.w.get<Camera>(right)->viewport = {0.5f, 0, 0.5f, 1};
    s.w.get<Camera>(right)->depth = 1;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    const Image off = own.draw(s.w);
    s.ssgi();
    const Image one = own.draw(s.w, 16);
    render::Ssgi* ssgi = RendererTestAccess::ssgi(own.r);
    CHECK(ssgi->histories() == 1);
    CHECK(max_diff(off, one, 160, 0, 320, 180) == 0);  // the right camera has no effect
    CHECK((window(one, 80, 112).r - window(off, 80, 112).r) > 20.0);

    PostProcess& p = s.w.add<PostProcess>(right);
    p.ssgiEnabled = true;
    p.ssgiRadius = 4.0f;
    p.ssgiThickness = 1.0f;
    const Image two = own.draw(s.w, 16);
    CHECK(ssgi->histories() == 2);
    CHECK((window(two, 240, 112).r - window(off, 240, 112).r) > 20.0);
    CHECK(std::abs(window(two, 240, 112).r - window(two, 80, 112).r) < 6.0);  // the same view, the same light

    // A new size of the rectangle is a new history.
    const int resets = ssgi->resets();
    s.w.get<Camera>(right)->viewport = {0.5f, 0, 0.4f, 1};
    own.draw(s.w);
    CHECK(ssgi->resets() > resets);
    s.w.remove<PostProcess>(right);
    own.draw(s.w, 3);
    CHECK(ssgi->histories() == 1);
}

TEST_CASE("ssgi: a step of the dynamic resolution carries the history over to the new size") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s(0.0f);
    s.emissive_wall(Color{0, 0, 0, 1});
    // A small bright source: one frame finds it with a few of its samples, so a new history is noisy.
    const Entity lamp = add_mesh(s.w, "cube", {0.0f, 0.4f, 0.8f}, {0.4f, 0.4f, 0.4f}, Color{0, 0, 0, 1}, false);
    s.w.get<MeshRenderer>(lamp)->emissive = Color{12.0f, 12.0f, 12.0f, 1.0f};
    s.ssgi(SsgiQuality::Low);
    const auto difference = [](const Image& a, const Image& b) {
        double sum = 0.0;
        REQUIRE((a.width == b.width && a.height == b.height));
        for (int y = 0; y < a.height; ++y)
            for (int x = 0; x < a.width; ++x)
                sum += std::abs(c8(a.pixel(x, y).r) - c8(b.pixel(x, y).r)) +
                       std::abs(c8(a.pixel(x, y).g) - c8(b.pixel(x, y).g));
        return sum;
    };
    Image converged, fresh;
    {
        Own ref(g);
        REQUIRE_MESSAGE(ref.ok, ref.error);
        ref.r.set_render_scale(0.75f, 1.0f);
        fresh = ref.draw(s.w);
        converged = ref.draw(s.w, 32);
    }
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    own.r.set_render_scale(1.0f, 1.0f);
    own.draw(s.w, 32);
    render::Ssgi* ssgi = RendererTestAccess::ssgi(own.r);
    const int resets = ssgi->resets();
    own.r.set_render_scale(0.75f, 1.0f);  // the base stays: a step
    const Image stepped = own.draw(s.w);
    CHECK(ssgi->resets() == resets);
    MESSAGE("difference from 32 frames at the new size: a new history ", difference(fresh, converged),
            ", the carried one ", difference(stepped, converged));
    CHECK(difference(stepped, converged) < 0.5 * difference(fresh, converged));
    own.draw(s.w);  // both sides of the history are at the new size now: half of 240x135, two images of 8 bytes, twice
    CHECK(ssgi->history_bytes() == std::uint64_t(120) * 68 * 32);
    CHECK(ssgi->resets() == resets);
    own.r.set_render_scale(1.0f, 1.0f);
    own.draw(s.w);
    CHECK(ssgi->resets() == resets);
    own.r.set_render_scale(0.5f, 0.5f);  // another base: the player's own setting, a new history
    own.draw(s.w);
    CHECK(ssgi->history_bytes() == std::uint64_t(80) * 45 * 32);
}

TEST_CASE("ssgi: history images the GPU refuses are not asked for again every frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    own.r.set_render_scale(1.0f, 1.0f);
    const Image off = own.draw(s.w, 2);
    s.ssgi();
    render::Ssgi* ssgi = RendererTestAccess::ssgi(own.r);
    ssgi->set_refuse(true);
    CHECK(max_diff(off, own.draw(s.w, 6)) == 0);
    CHECK(ssgi->attempts() == 1);
    CHECK(ssgi->histories() == 0);
    own.r.set_render_scale(0.75f, 1.0f);  // another size is asked for, once
    own.draw(s.w, 6);
    CHECK(ssgi->attempts() == 2);
    own.r.set_render_scale(1.0f, 1.0f);  // the refused size again, after a step: still remembered
    own.draw(s.w, 3);
    CHECK(ssgi->attempts() == 2);
    Corner other;  // another scene asks again: the memory may be there now
    other.ssgi();
    other.w.set_scene_path("scenes/other.scene.json");
    own.draw(other.w, 3);
    CHECK(ssgi->attempts() == 3);
    ssgi->set_refuse(false);
    own.r.set_render_scale(0.5f, 0.5f);  // the targets are made anew: the refusals are forgotten
    own.r.set_render_scale(1.0f, 1.0f);
    CHECK(max_diff(off, own.draw(s.w, 32)) > 8);
    CHECK(ssgi->histories() == 1);
}

TEST_CASE("ssgi: the two eyes of a headset each keep a history and agree") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Corner s;
    s.ssgi();
    render::StereoView v;
    v.head = s.cam;
    v.width = 320;
    v.height = 180;
    v.passes = render::StereoPasses::Two;
    v.screenEffects = true;
    for (int i = 0; i < 2; ++i) {
        render::StereoEye& e = v.eyes[std::size_t(i)];
        e.left = radians(-45.0f);
        e.right = radians(45.0f);
        e.up = radians(30.0f);
        e.down = radians(-30.0f);
        e.offset = {i == 0 ? -0.03f : 0.03f, 0, 0};
    }
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    own.r.set_stereo(&v);
    for (int i = 0; i < 32; ++i) own.frame(s.w);
    CHECK(RendererTestAccess::ssgi(own.r)->histories() == 2);
    Image eyes[2];
    for (int e = 0; e < 2; ++e) {
        std::string err;
        REQUIRE_MESSAGE(own.r.capture_eye(e, eyes[e], &err), err);
    }
    for (const int row : {100, 112, 142}) {
        const Rgb a = window(eyes[0], 160, row), b = window(eyes[1], 160, row);
        INFO("row " << row << ": " << a.r << "," << a.g << " " << b.r << "," << b.g);
        CHECK(a.r - a.g > 15.0);
        CHECK(std::abs(a.r - b.r) < 5.0);
        CHECK(std::abs(a.g - b.g) < 5.0);
    }
}
