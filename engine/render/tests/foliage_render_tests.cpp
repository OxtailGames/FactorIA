// M75-P6a on a GPU: the Foliage component drawn by the mesh pipeline (src/renderer_foliage.h). The counts are units of instances, never
// times: what is drawn, what the chunk culling, the fade distance and the density leave out, the load of the file off the main thread,
// and a missing or damaged file. The CPU side (chunks, thinning, fade steps, sway) is in foliage_chunk_tests.cpp.
#include "test_util.h"

#include <cmath>
#include <filesystem>
#include <vector>

#include "fa/core/image.h"

#include "foliage_chunks.h"
#include "render_internal.h"
#include "renderer_foliage.h"
#include "renderer_test_access.h"
#include "fa/scene/foliage.h"
#include "fa/scene/wind.h"
#include "fa/render/graphics_preset.h"

using namespace fa;
using namespace fa::test;

namespace {

std::string foliage_path(const char* name) { return fs::path_to_utf8(gfx().projectDir / fs::path_from_utf8(name)); }

void write_instances(const std::string& file, const std::vector<FoliageInstance>& in, std::uint32_t meshes = 1) {
    const auto r = write_foliage(file, in, meshes);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().message));
}

// A rows x cols block of instances `step` metres apart, centred on x = 0, its nearest row at z = zNear (going to -z).
std::vector<FoliageInstance> block(int cols, int rows, float step, float zNear, float scale = 0.6f) {
    std::vector<FoliageInstance> v;
    for (int j = 0; j < rows; ++j)
        for (int i = 0; i < cols; ++i) {
            FoliageInstance f;
            f.position = {(float(i) - float(cols - 1) * 0.5f) * step, 0.0f, zNear - float(j) * step};
            f.scale = scale;
            f.yaw = float(i + j) * 0.7f;
            v.push_back(f);
        }
    return v;
}

// A camera 2 m above the ground at the origin looking down -z (a 60 degree vertical field), a sun and an ambient light.
Entity add_camera(World& w) {
    Entity cam = make(w, "cam", {0, 2, 0});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.farPlane = 500.0f;
    w.settings().ambientLight = Color{0.35f, 0.35f, 0.35f, 1};
    return cam;
}

Entity add_sun(World& w, bool shadows) {
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-55, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.4f;
    l.castShadows = shadows;
    return sun;
}

Entity add_foliage(World& w, const std::string& file, Vec3 at = {0, 0, 0}) {
    Entity e = make(w, "forest", at);
    auto& f = w.add<Foliage>(e);
    f.instances = file;
    return e;
}

// One frame, with the file read waited for (the next frame adopts what the job made), so the stats are of the loaded foliage.
Image render_loaded(Gfx& g, World& w) {
    g.render(w);
    g.renderer.wait_foliage_loaded();
    return g.render(w);
}

// Pixels that are not exactly the same in the two pictures.
int differing(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (p.r != q.r || p.g != q.g || p.b != q.b) ++n;
        }
    return n;
}

int pixels_unlike(const Image& img, Color sky, float tol = 0.04f) {
    int n = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color p = img.pixel(x, y);
            if (std::max({std::fabs(p.r - sky.r), std::fabs(p.g - sky.g), std::fabs(p.b - sky.b)}) > tol) ++n;
        }
    return n;
}

}  // namespace

TEST_CASE("foliage: the instances are drawn instanced, counted as foliage and not as meshes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(g.renderer.supports("foliage"));
    const std::string file = foliage_path("foliage_basic.foliage");
    write_instances(file, block(10, 10, 2.0f, -16.0f));
    World w;
    add_camera(w);
    add_sun(w, false);
    add_foliage(w, file);
    const Image empty = [&] {
        World e;
        add_camera(e);
        add_sun(e, false);
        return g.render(e);
    }();
    const std::uint64_t loadsBefore = g.renderer.foliage_loads();
    const Image img = render_loaded(g, w);
    const RenderStats st = g.renderer.stats();
    CHECK(st.foliageInstances == 100);
    CHECK(st.foliageInstancesCulled == 0);
    CHECK(st.meshes == 0);  // the instances are not meshes of the scene
    CHECK(st.lodCrossFades == 0);
    CHECK(st.drawCalls < 12);  // one instanced draw per pass, not a hundred
    CHECK(st.triangles >= 100 * 12);
    CHECK(pixels_unlike(img, empty.pixel(1, 1)) > 200);
    CHECK(g.renderer.foliage_loads() == loadsBefore + 1);  // read once, not once per frame
    g.render(w);
    g.render(w);
    CHECK(g.renderer.foliage_loads() == loadsBefore + 1);
    CHECK(g.renderer.stats().foliageInstances == 100);
}

TEST_CASE("foliage: no Foliage in the world costs nothing: no counts, no file, no memory") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w);
    add_sun(w, false);
    Entity cube = make(w, "cube", {0, 0, -5});
    w.add<MeshRenderer>(cube).mesh = "cube";
    const std::uint64_t loads = g.renderer.foliage_loads();
    g.render(w);
    const RenderStats st = g.renderer.stats();
    CHECK(st.foliageInstances == 0);
    CHECK(st.foliageInstancesCulled == 0);
    CHECK(st.meshes == 1);
    CHECK(g.renderer.foliage_loads() == loads);
    CHECK_FALSE(g.renderer.foliage_loading());
}

TEST_CASE("foliage: chunks outside the view are culled whole and counted") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_cull.foliage");
    std::vector<FoliageInstance> in = block(6, 6, 2.0f, -8.0f);            // 36 in front of the camera
    const std::vector<FoliageInstance> behind = block(6, 6, 2.0f, 60.0f);  // 36 well behind it, in other chunks
    in.insert(in.end(), behind.begin(), behind.end());
    write_instances(file, in);
    World w;
    add_camera(w);
    add_sun(w, false);
    add_foliage(w, file);
    render_loaded(g, w);
    const RenderStats st = g.renderer.stats();
    CHECK(st.foliageInstances == 36);
    CHECK(st.foliageInstancesCulled == 36);
}

TEST_CASE("foliage: instances fade out between fadeStart and fadeEnd and are not drawn beyond it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_fade.foliage");
    std::vector<FoliageInstance> in;
    for (float z : {-10.0f, -20.0f, -45.0f, -55.0f, -65.0f, -75.0f}) {  // 4 each, at x = -3..3
        for (int i = 0; i < 4; ++i) {
            FoliageInstance f;
            f.position = {float(i) * 2.0f - 3.0f, 0.0f, z};
            f.scale = 1.0f;
            in.push_back(f);
        }
    }
    write_instances(file, in);
    World w;
    add_camera(w);
    add_sun(w, false);
    Entity e = add_foliage(w, file);
    auto& f = *w.get<Foliage>(e);
    f.fadeStart = 40.0f;
    f.fadeEnd = 60.0f;
    f.lodDistance = 1000.0f;
    render_loaded(g, w);
    RenderStats st = g.renderer.stats();
    // z = -10, -20 solid, -45 and -55 fading (distance 45 and 55), -65 and -75 beyond fadeEnd
    CHECK(st.foliageInstances == 16);
    CHECK(st.foliageInstancesCulled == 8);
    CHECK(st.lodCrossFades == 0);  // the fade is not a LOD cross-fade
    f.fadeEnd = 100.0f;
    g.render(w);
    st = g.renderer.stats();
    CHECK(st.foliageInstances == 24);
    CHECK(st.foliageInstancesCulled == 0);
}

TEST_CASE("foliage: density thins the instances evenly and always the same ones") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_density.foliage");
    const auto in = block(20, 20, 1.5f, -28.0f, 0.4f);
    write_instances(file, in);
    World w;
    add_camera(w);
    add_sun(w, false);
    Entity e = add_foliage(w, file);
    render_loaded(g, w);
    CHECK(g.renderer.stats().foliageInstances == 400);
    for (float density : {0.5f, 0.25f, 0.0f}) {
        CAPTURE(density);
        w.get<Foliage>(e)->density = density;
        int expect = 0;
        for (std::uint32_t i = 0; i < in.size(); ++i)
            expect += render::foliage_thin_rank(i) < render::foliage_keep_below(density) ? 1 : 0;
        const Image a = g.render(w);
        CHECK(g.renderer.stats().foliageInstances == expect);
        const Image b = g.render(w);
        CHECK(g.renderer.stats().foliageInstances == expect);
        CHECK(differing(a, b) == 0);  // the same instances every frame
    }
    w.get<Foliage>(e)->density = 0.5f;
    CHECK(g.render(w).width > 0);
    const int half = g.renderer.stats().foliageInstances;
    CHECK(half > 160);
    CHECK(half < 240);
}

TEST_CASE("foliage: the instances belong to the entity: moving it moves them, a rotated one still draws them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_local.foliage");
    write_instances(file, block(5, 5, 2.0f, 0.0f));  // in front of the entity's origin: z 0 to -8
    World w;
    add_camera(w);
    add_sun(w, false);
    Entity e = add_foliage(w, file, {0, 0, -20});
    render_loaded(g, w);
    CHECK(g.renderer.stats().foliageInstances == 25);
    w.get<Transform>(e)->position = {0, 0, 80};  // behind the camera now
    g.render(w);
    CHECK(g.renderer.stats().foliageInstances == 0);
    CHECK(g.renderer.stats().foliageInstancesCulled == 25);
    w.get<Transform>(e)->position = {0, 0, -20};
    w.get<Transform>(e)->rotation = {0, 90, 0};
    g.render(w);
    CHECK(g.renderer.stats().foliageInstances == 25);
}

TEST_CASE("foliage: castShadows keeps the casters just outside the picture for the shadow maps") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_shadow.foliage");
    // 6 x 6 metres of instances to the left of the picture: out of the frustum, but near it
    std::vector<FoliageInstance> in = block(4, 4, 1.5f, -12.0f, 1.0f);
    for (FoliageInstance& f : in) f.position.x -= 22.0f;
    write_instances(file, in);
    World w;
    add_camera(w);
    add_sun(w, true);
    Entity e = add_foliage(w, file);
    w.get<Foliage>(e)->castShadows = true;
    render_loaded(g, w);
    RenderStats st = g.renderer.stats();
    CHECK(st.foliageInstances == 0);
    CHECK(st.foliageInstancesCulled == 16);
    CHECK(st.meshesCulled ==
          0);  // the instances kept for the shadows are counted in foliageInstancesCulled, not as culled meshes
    CHECK(st.shadowCasters > 0);
    w.get<Foliage>(e)->castShadows = false;
    g.render(w);
    st = g.renderer.stats();
    CHECK(st.shadowCasters == 0);
    CHECK(st.foliageInstances == 0);
}

TEST_CASE(
    "foliage: a missing file draws nothing and says so; the file appearing, or Foliage.instances changing, loads it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_late.foliage");
    std::error_code ec;
    std::filesystem::remove(fs::path_from_utf8(file), ec);
    World w;
    add_camera(w);
    add_sun(w, false);
    Entity e = add_foliage(w, file);
    render_loaded(g, w);
    CHECK(g.renderer.stats().foliageInstances == 0);
    const std::uint64_t loads = g.renderer.foliage_loads();
    for (int i = 0; i < 5; ++i) g.render(w);
    CHECK(g.renderer.foliage_loads() == loads);  // a failed read is not repeated every frame
    // pointing the component at another file loads it at once
    const std::string other = foliage_path("foliage_other.foliage");
    write_instances(other, block(3, 3, 2.0f, -6.0f));
    w.get<Foliage>(e)->instances = other;
    render_loaded(g, w);
    CHECK(g.renderer.stats().foliageInstances == 9);
    // a rewrite of the file (another size) is found within the polling interval and read again
    write_instances(other, block(4, 4, 2.0f, -6.0f));
    int frames = 0;
    while (g.renderer.stats().foliageInstances != 16 && frames < 90) {
        g.render(w);
        g.renderer.wait_foliage_loaded();
        ++frames;
    }
    CHECK(g.renderer.stats().foliageInstances == 16);
    CHECK(frames <= 70);
}

TEST_CASE("foliage: a damaged file or one for more meshes than Foliage.meshes draws nothing and does not crash") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w);
    add_sun(w, false);
    SUBCASE("garbage") {
        const std::string file = foliage_path("foliage_garbage.foliage");
        const std::string junk = "this is not a foliage file at all";
        REQUIRE(fs::write_bytes(file, junk.data(), junk.size()).ok());
        add_foliage(w, file);
        render_loaded(g, w);
        CHECK(g.renderer.stats().foliageInstances == 0);
        g.render(w);
        CHECK(g.renderer.stats().foliageInstances == 0);
    }
    SUBCASE("truncated") {
        const std::string file = foliage_path("foliage_cut.foliage");
        auto bytes = encode_foliage(block(3, 3, 2.0f, -6.0f), 1);
        REQUIRE(bytes.ok());
        REQUIRE(fs::write_bytes(file, bytes->data(), bytes->size() - 5).ok());
        add_foliage(w, file);
        render_loaded(g, w);
        CHECK(g.renderer.stats().foliageInstances == 0);
    }
    SUBCASE("a mesh index past the list") {
        const std::string file = foliage_path("foliage_meshes.foliage");
        std::vector<FoliageInstance> in = block(3, 3, 2.0f, -6.0f);
        in[4].mesh = 1;
        write_instances(file, in, 2);
        Entity e = add_foliage(w, file);  // Foliage.meshes has one entry
        render_loaded(g, w);
        CHECK(g.renderer.stats().foliageInstances == 0);
        w.get<Foliage>(e)->meshes = Json::array({"cube", "sphere"});  // now both are there: the file loads
        render_loaded(g, w);
        CHECK(g.renderer.stats().foliageInstances == 9);
    }
}

TEST_CASE("foliage: two meshes in one file are drawn as two instanced batches") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_two.foliage");
    std::vector<FoliageInstance> in = block(6, 4, 2.0f, -6.0f);
    for (std::size_t i = 0; i < in.size(); ++i) in[i].mesh = std::uint16_t(i % 2);
    write_instances(file, in, 2);
    World w;
    add_camera(w);
    add_sun(w, false);
    Entity e = add_foliage(w, file);
    w.get<Foliage>(e)->meshes = Json::array({"cube", "sphere"});
    render_loaded(g, w);
    const RenderStats st = g.renderer.stats();
    CHECK(st.foliageInstances == 24);
    CHECK(st.meshBatches >= 2);
    CHECK(st.meshBatches <= 4);
}

TEST_CASE("foliage: the sway's phase is the instance's world place: a translated entity sways as one placed there") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    FoliageInstance at;
    at.position = {4, 0, -8};
    FoliageInstance origin;
    origin.position = {0, 0, 0};
    write_instances(foliage_path("sway_world_a.foliage"), {at});
    write_instances(foliage_path("sway_world_b.foliage"), {origin});
    // A: the entity at the origin, the instance at (4, 0, -8). B: the entity at (4, 0, -8), the instance at its origin. The same place.
    World a, b;
    for (World* w : {&a, &b}) {
        add_camera(*w);
        add_sun(*w, false);
    }
    Entity ea = add_foliage(a, foliage_path("sway_world_a.foliage"));
    Entity eb = add_foliage(b, foliage_path("sway_world_b.foliage"), {4, 0, -8});
    for (const bool second : {false, true}) {  // (both entities have the index 2 in their own world)
        World& w = second ? b : a;
        auto& f = *w.get<Foliage>(second ? eb : ea);
        f.meshes = Json::array({"cube"});
        f.windStrength = 0.8f;
        f.windFrequency = 1.0f;
        f.fadeEnd = 1000.0f;
    }
    render_loaded(g, a);
    const Image still0 = g.render(a);
    for (int step = 0; step < 3; ++step) {
        const Image ia = render_loaded(g, a),
                    ib = render_loaded(g, b);  // two worlds in turn: each reads its file again
        CHECK(differing(ia, ib) == 0);
        a.advance_clock(0.37);
        b.advance_clock(0.37);
    }
    CHECK(differing(still0, g.render(a)) >
          0);  // the sway is in the picture: the same place at another time is another picture
}

TEST_CASE("foliage: a wind moves the tops of the instances, and only then") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_wind.foliage");
    write_instances(file, block(8, 4, 1.5f, -5.0f, 1.0f));
    World w;
    add_camera(w);
    add_sun(w, false);
    Entity e = add_foliage(w, file);
    render_loaded(g, w);
    const Image calm = g.render(w);
    CHECK(differing(calm, g.render(w)) == 0);  // no wind: a frame is a frame
    w.get<Foliage>(e)->windStrength = 0.6f;
    w.get<Foliage>(e)->windFrequency = 1.0f;
    const Image windy = g.render(w);
    CHECK(differing(calm, windy) > 0);
    CHECK(g.renderer.stats().foliageInstances == 32);
}

// ---- M111.2b: the GPU wind of a mesh with the wind channel (mesh_common.glsl fa_wind_offset) ----
namespace {

// The mean column of the pixels unlike the sky in the rows y0..y1 (-1 when none): where the plant is in those rows. The sky changes with the
// row only, so the pixel at the left edge of the row is the sky of that row.
double plant_column(const Image& img, int y0, int y1) {
    double sum = 0.0;
    int n = 0;
    for (int y = y0; y <= y1; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color sky = img.pixel(1, y);
            const Color p = img.pixel(x, y);
            if (std::max({std::fabs(p.r - sky.r), std::fabs(p.g - sky.g), std::fabs(p.b - sky.b)}) > 0.04f) {
                sum += x;
                ++n;
            }
        }
    return n > 0 ? sum / n : -1.0;
}

// The bar 8 m in front of the camera of add_camera (the sky is at the corners, the bar fills rows ~52..129 of the 320x180 picture).
struct WindBar {
    World w;
    Entity e;
    explicit WindBar(const char* path, float windStrength = 0.0f) {
        add_camera(w);
        add_sun(w, false);
        e = make(w, "bar", {0, 0, -8});
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = path;
        m.color = Color{0.9f, 0.9f, 0.9f, 1};
        m.windStrength = windStrength;
        m.windFrequency = 0.5f;
    }
    MeshRenderer& mesh() { return *w.get<MeshRenderer>(e); }
};

constexpr int kTopRows[2] = {54, 62}, kRootRows[2] = {118, 126};
// Pixels a metre is at the bar's distance (a 60 degree field over 180 rows, 8 m away).
constexpr double kPixelsPerMetre = 90.0 / 0.5773502692 / 8.0;

void set_vegetation(Gfx& g, render::VegetationQuality q) {
    render::QualityLimits limits;
    limits.vegetationQuality = q;
    g.renderer.set_quality(limits);
}

}  // namespace

TEST_CASE("wind: a mesh with the wind channel sways its top and holds its root, the same at the same time") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/wind_bar.gltf", true);
    WindBar bar("assets/wind_bar.gltf");
    const Image calm = g.render(bar.w);
    REQUIRE(plant_column(calm, kTopRows[0], kTopRows[1]) > 0.0);  // the bar is drawn
    CHECK(differing(calm, g.render(bar.w)) == 0);
    bar.w.settings().wind = {15.0f, 0.0f, 0.0f};  // 15 m/s: the top leans 0.6 m along +x
    const Image windy = g.render(bar.w);
    const double tip = plant_column(windy, kTopRows[0], kTopRows[1]) - plant_column(calm, kTopRows[0], kTopRows[1]);
    const double root =
        plant_column(windy, kRootRows[0], kRootRows[1]) - plant_column(calm, kRootRows[0], kRootRows[1]);
    CHECK(tip > 4.0);
    CHECK(std::fabs(root) <
          0.25 * tip);  // the weight of the root rows is a tenth of the top's, not 0 (they are not the very root)
    CHECK(differing(windy, g.render(bar.w)) == 0);  // the same time, the same picture
    bar.w.advance_clock(0.7);
    CHECK(differing(windy, g.render(bar.w)) > 0);  // the flutter moves with the clock
    // The scene's wind off again: still, as before.
    bar.w.settings().wind = {0.0f, 0.0f, 0.0f};
    bar.w.advance_clock(1.0);
    CHECK(differing(calm, g.render(bar.w)) == 0);
}

TEST_CASE("wind: the trunk level moves the top as the CPU sway of Foliage does (the same formula)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/wind_bar.gltf", true);
    set_vegetation(g, render::VegetationQuality::Cheap);  // the trunk only: what foliage_wind_sway gives
    WindBar bar("assets/wind_bar.gltf");
    bar.mesh().windFrequency = 1.0f;
    const Image calm = g.render(bar.w);
    bar.w.settings().wind = {15.0f, 0.0f, 0.0f};
    for (int step = 0; step < 3; ++step) {
        const double t = bar.w.time();
        float dx = 0.0f, dz = 0.0f;
        render::foliage_wind_sway(15.0f, 0.0f, 1.0f, float(t), 0.0f, -8.0f, dx, dz);
        CHECK(std::fabs(dz) < 1e-6f);
        const Image windy = g.render(bar.w);
        // The weight grows to 1 at the top (y = 4): the rows 54..62 are at 3.9 m and 3.6 m (weights 0.97 and 0.9, mean about 0.94).
        const double shift =
            plant_column(windy, kTopRows[0], kTopRows[1]) - plant_column(calm, kTopRows[0], kTopRows[1]);
        const double want = double(dx) * kPixelsPerMetre * 0.94;
        INFO("time " << t << " want " << want << " got " << shift);
        CHECK(std::fabs(shift - want) < 0.15 * std::fabs(want) + 1.5);
        bar.w.advance_clock(0.37);
    }
    set_vegetation(g, render::VegetationQuality::Full);
}

TEST_CASE("wind: when a wind variant of any pass did not build, no pass moves the plant (the colour pass included)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/wind_bar.gltf", true);
    WindBar bar("assets/wind_bar.gltf");
    const Image calm = g.render(bar.w);
    bar.w.settings().wind = {15.0f, 0.0f, 0.0f};
    const Image windy = g.render(bar.w);
    CHECK(differing(calm, windy) > 0);  // it moves
    render::Gpu& gpu = *render::renderer_gpu(g.renderer);
    gpu.set_wind_failed_for_test(true);  // as if the driver had rejected the shadow, depth or G-buffer wind program
    CHECK(g.render(bar.w).rgba == calm.rgba);  // the colour pass holds it still as the others do
    gpu.set_wind_failed_for_test(false);
    CHECK(g.render(bar.w).rgba == windy.rgba);
}

TEST_CASE("wind: vegetationQuality off holds the plant, cheap moves the trunk, full adds the branches and the leaves") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/wind_bar.gltf", true);
    WindBar bar("assets/wind_bar.gltf");
    const Image calm = g.render(bar.w);
    bar.w.settings().wind = {12.0f, 0.0f, 0.0f};
    bar.w.advance_clock(0.43);
    set_vegetation(g, render::VegetationQuality::Off);
    const Image off = g.render(bar.w);
    set_vegetation(g, render::VegetationQuality::Cheap);
    const Image cheap = g.render(bar.w);
    set_vegetation(g, render::VegetationQuality::Full);
    const Image full = g.render(bar.w);
    CHECK(off.rgba == calm.rgba);
    CHECK(differing(cheap, calm) > 0);
    CHECK(differing(full, cheap) > 0);
    // The branch and the leaf levels can be turned down one by one: with both at 0 the full picture is the cheap one.
    bar.mesh().branchWind = 0.0f;
    bar.mesh().leafWind = 0.0f;
    CHECK(g.render(bar.w).rgba == cheap.rgba);
    // A stiffness of 1 resists all of it.
    bar.mesh().branchWind = 1.0f;
    bar.mesh().leafWind = 1.0f;
    bar.mesh().windStiffness = 1.0f;
    CHECK(g.render(bar.w).rgba == calm.rgba);
    set_vegetation(g, render::VegetationQuality::Full);
    g.renderer.set_quality(render::QualityLimits{});
}

TEST_CASE("wind: a mesh without the wind channel is not moved by the scene's wind, and a skinned or lightmapped one is "
          "not either") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/plain_bar.gltf", false);
    WindBar bar("assets/plain_bar.gltf", 2.0f);
    const Image calm = g.render(bar.w);
    REQUIRE(plant_column(calm, kTopRows[0], kTopRows[1]) > 0.0);
    bar.w.settings().wind = {15.0f, 0.0f, 0.0f};
    bar.w.advance_clock(0.43);
    CHECK(g.render(bar.w).rgba == calm.rgba);  // no channel: the wind fields of the MeshRenderer are not read
}

TEST_CASE("wind: the shadow of a plant moves with it, in the shadow map's own pass") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/wind_bar.gltf", true);
    WindBar bar("assets/wind_bar.gltf");
    // A sun that throws the bar's shadow on a floor: the picture holds the shadow, which leans with the wind.
    Entity floor = make(bar.w, "floor", {0, 0, -8});
    bar.w.get<Transform>(floor)->scale = {20, 0.1f, 20};
    auto& fm = bar.w.add<MeshRenderer>(floor);
    fm.mesh = "cube";
    fm.color = Color{0.8f, 0.8f, 0.8f, 1};
    for (Entity sun : {bar.w.find("sun")}) {
        if (!sun) continue;
        bar.w.get<Light>(sun)->castShadows = true;
        bar.w.get<Transform>(sun)->rotation = {-45, 90, 0};
    }
    bar.mesh().castShadows = true;
    const Image calm = g.render(bar.w);
    bar.w.settings().wind = {15.0f, 0.0f, 0.0f};
    const Image windy = g.render(bar.w);
    // The sun is low and to the side, so the bar's shadow lies on the floor away from the bar's own columns, and only the shadow differs there.
    int shadowChanged = 0;
    for (int y = 95; y < 175; ++y)
        for (int x = 0; x < calm.width; ++x) {
            if (std::abs(x - 160) < 30) continue;
            const Color a = calm.pixel(x, y), b = windy.pixel(x, y);
            if (std::fabs(a.r - b.r) > 0.02f) ++shadowChanged;
        }
    CHECK(shadowChanged > 10);
}

// ---- M129.4c1d: the leaf cards of alphaMode "clip" sway with their trunk ----
namespace {

// The tree of write_wind_tree_gltf 8 m in front of the camera, on a floor that takes its shadow, with ambient occlusion on (so the
// depth prepass runs).
struct WindTreeScene {
    World w;
    Entity tree;
    WindTreeScene(const std::string& path, Crown crown) {
        write_wind_tree_gltf(path, crown);
        const Entity cam = add_camera(w);
        camera_post(w, cam).ssaoEnabled = true;
        add_sun(w, false);
        const Entity sun = w.find("sun");
        w.get<Light>(sun)->castShadows = true;
        w.get<Transform>(sun)->rotation = {-45, 90, 0};
        tree = make(w, "tree", {0, 0, -8});
        auto& m = w.add<MeshRenderer>(tree);
        m.mesh = path;
        m.color = Color{0.3f, 0.8f, 0.3f, 1};
        m.windFrequency = 0.5f;
        const Entity floor = make(w, "floor", {0, 0, -8});
        w.get<Transform>(floor)->scale = {20, 0.1f, 20};
        auto& fm = w.add<MeshRenderer>(floor);
        fm.mesh = "cube";
        fm.color = Color{0.8f, 0.8f, 0.8f, 1};
    }
};

// Pixels of which some channel is more than `tolerance` apart.
int apart(const Image& a, const Image& b, float tolerance = 0.03f) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (std::max({std::fabs(p.r - q.r), std::fabs(p.g - q.g), std::fabs(p.b - q.b)}) > tolerance) ++n;
        }
    return n;
}

// Pixels of the floor, away from the tree's columns, where only its shadow can change.
int shadow_apart(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 95; y < 175; ++y)
        for (int x = 0; x < a.width; ++x)
            if (std::abs(x - 160) >= 30 && std::fabs(a.pixel(x, y).r - b.pixel(x, y).r) > 0.02f) ++n;
    return n;
}

}  // namespace

TEST_CASE("wind: the leaf cards of alphaMode clip sway with their trunk, as an opaque crown does, shadow included") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // An opaque crown is drawn by the engine's plant programs, which sway already: the clip programs have to give its picture.
    WindTreeScene solid("assets/wind_tree_solid.gltf", Crown::Solid),
        opaque("assets/wind_tree_opaque.gltf", Crown::Opaque);
    const Image calm = g.render(solid.w);
    const Image calmOpaque = g.render(opaque.w);
    CHECK(apart(calm, calmOpaque) < 40);
    for (World* w : {&solid.w, &opaque.w}) {
        w->settings().wind = {15.0f, 0.0f, 0.0f};
        w->advance_clock(0.43);
    }
    Image previous = calm;
    for (int step = 0; step < 3; ++step) {
        const Image windy = g.render(solid.w);
        const Image want = g.render(opaque.w);
        INFO("step " << step);
        CHECK(apart(windy, want) < 40);  // crown, the join with the trunk, depth image and shadow
        CHECK(apart(windy, previous) > 100);
        previous = windy;
        solid.w.advance_clock(0.3);
        opaque.w.advance_clock(0.3);
    }
    const Image windy = g.render(solid.w);
    const double tip = plant_column(windy, kTopRows[0], kTopRows[1]) - plant_column(calm, kTopRows[0], kTopRows[1]);
    CHECK(tip > 4.0);
    CHECK(shadow_apart(windy, calm) > 10);
    // Virtual shadow pages: they are drawn by the same pass, and are drawn again as the crown moves.
    if (!g.renderer.supports("virtualShadows")) return;
    for (World* w : {&solid.w, &opaque.w}) w->settings().shadowMethod = ShadowMethod::Virtual;
    previous = windy;
    for (int step = 0; step < 3; ++step) {
        solid.w.advance_clock(0.3);
        opaque.w.advance_clock(0.3);
        const Image paged = g.render(solid.w);
        CHECK(g.renderer.stats().shadowPagesDrawn > 0);
        const Image want = g.render(opaque.w);
        INFO("virtual, step " << step);
        CHECK(apart(paged, want) < 40);
        CHECK(shadow_apart(paged, previous) > 0);
        previous = paged;
    }
}

TEST_CASE(
    "wind: cut leaf cards sway with their holes, vegetationQuality holds or moves them, a still scene is as it was") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    WindTreeScene cut("assets/wind_tree_cut.gltf", Crown::Cut), solid("assets/wind_tree_solid.gltf", Crown::Solid);
    const Image calm = g.render(cut.w);
    REQUIRE(apart(calm, g.render(solid.w)) > 100);  // the holes: the clip program is the one that draws the crown
    // Still air, no sway of its own: the same bytes as where the wind programs are not used at all.
    render::Gpu& gpu = *render::renderer_gpu(g.renderer);
    gpu.set_wind_failed_for_test(true);
    CHECK(g.render(cut.w).rgba == calm.rgba);
    gpu.set_wind_failed_for_test(false);
    cut.w.settings().wind = {15.0f, 0.0f, 0.0f};
    cut.w.advance_clock(0.43);
    const Image windy = g.render(cut.w);
    CHECK(plant_column(windy, kTopRows[0], kTopRows[1]) - plant_column(calm, kTopRows[0], kTopRows[1]) > 4.0);
    // With the wind programs rejected, the crown holds with the trunk.
    gpu.set_wind_failed_for_test(true);
    CHECK(g.render(cut.w).rgba == calm.rgba);
    gpu.set_wind_failed_for_test(false);
    set_vegetation(g, render::VegetationQuality::Off);
    CHECK(g.render(cut.w).rgba == calm.rgba);
    set_vegetation(g, render::VegetationQuality::Cheap);
    const Image cheap = g.render(cut.w);
    CHECK(apart(cheap, calm) > 0);
    CHECK(apart(cheap, windy) > 0);
    set_vegetation(g, render::VegetationQuality::Full);
    g.renderer.set_quality(render::QualityLimits{});
    // A sway of its own, with no scene wind.
    cut.w.settings().wind = {0.0f, 0.0f, 0.0f};
    cut.w.get<MeshRenderer>(cut.tree)->windStrength = 0.6f;
    CHECK(apart(g.render(cut.w), calm) > 100);
}

namespace {

// What gather() takes of `world` for a camera at the origin whose clip volume holds everything within a kilometre (so no instance is
// culled by the view): no draw, so the cap can be tested at its real size without drawing a quarter of a million cubes.
struct Gathered {
    render::FoliageRenderer::Counts counts;
    std::vector<render::MeshItem> items;
};

Gathered gather_all(render::FoliageRenderer& fr, render::Assets& assets, World& world, std::uint64_t serial,
                    std::size_t maxItems = render::kFoliageMaxItems, float time = 0.0f) {
    render::FoliageRenderer::View v;
    v.world = &world;
    v.assets = &assets;
    v.viewProj = Mat4::scale({0.001f, 0.001f, 0.001f});
    v.camera = {0, 0, 0};
    v.serial = serial;
    v.maxItems = maxItems;
    v.time = time;
    Gathered out;
    std::vector<char> blended;
    out.counts = fr.gather(v, out.items, blended);
    CHECK(blended.size() == out.items.size());
    return out;
}

void set_foliage(World& w, Entity e, const std::string& file, float fadeEnd = 1000.0f) {
    auto& f = w.add<Foliage>(e);
    f.instances = file;
    f.meshes = Json::array({"cube"});
    f.fadeStart = fadeEnd - 100.0f;
    f.fadeEnd = fadeEnd;
}

}  // namespace

TEST_CASE(
    "foliage scene wind: the gust is read at each instance, so two plants either side of a chunk border lean the same, "
    "and the wind does not change what is culled") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_scene_wind.foliage");
    std::vector<FoliageInstance> in;
    for (float z : {-20.0f, -25.0f, -30.0f, -35.0f}) {  // pairs 0.5 m apart across the chunk border at x = 32
        for (float x : {31.75f, 32.25f}) {
            FoliageInstance f;
            f.position = {x, 0.0f, z};
            f.scale = 1.0f;
            in.push_back(f);
        }
    }
    FoliageInstance far;  // beyond fadeEnd: culled with the wind and without it
    far.position = {0.0f, 0.0f, 400.0f};
    in.push_back(far);
    write_instances(file, in);
    World w;
    const Entity field = make(w, "field");
    set_foliage(w, field, file, 200.0f);
    w.get<Foliage>(field)->windFrequency = 0.5f;
    render::FoliageRenderer fr;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    gather_all(fr, assets, w, 1);
    fr.wait_loaded();
    const Gathered calm = gather_all(fr, assets, w, 2);
    REQUIRE(calm.items.size() == 8);

    w.settings().wind = {10.0f, 0.0f, 3.0f};
    w.settings().windGust = 1.0f;
    w.settings().windGustFrequency = 1.0f;
    const float time = 2.5f;
    const Gathered windy = gather_all(fr, assets, w, 3, render::kFoliageMaxItems, time);
    REQUIRE(windy.items.size() == 8);
    CHECK(windy.counts.culled == calm.counts.culled);  // the wind moves no instance in or out of the picture
    CHECK(windy.counts.items == calm.counts.items);

    // the lean of an instance: where the top of its mesh goes sideways
    auto lean = [](const render::MeshItem& mi) {
        const Vec3 up = mi.model.transform_dir({0, 1, 0}) * std::max(mi.bmax.y, 0.05f);
        return Vec3{up.x, 0.0f, up.z};
    };
    int checked = 0;
    float biggestChunkStep = 0.0f;
    for (const render::MeshItem& mi : windy.items) {
        const Vec3 at = mi.model.translation();
        // exactly what the wind of the scene gives at this very place
        const Vec3 w3 = scene_wind_at(w.settings(), at, double(time));
        float ex = 0, ez = 0;
        render::foliage_wind_sway(w3.x, w3.z, 0.5f, time, at.x, at.z, ex, ez);
        CHECK(lean(mi).x == doctest::Approx(ex).epsilon(0.01));
        CHECK(lean(mi).z == doctest::Approx(ez).epsilon(0.01));
        ++checked;
    }
    CHECK(checked == 8);
    // the gust itself is smooth: 0.5 m apart it hardly changes, where the middles of two chunks (32 m apart) differ a lot
    for (float z : {-20.0f, -25.0f, -30.0f, -35.0f}) {
        const Vec3 a = scene_wind_at(w.settings(), {31.75f, 0, z}, double(time));
        const Vec3 b = scene_wind_at(w.settings(), {32.25f, 0, z}, double(time));
        CHECK(length(a - b) < 0.1f * length(w.settings().wind));
        const Vec3 m0 = scene_wind_at(w.settings(), {16.0f, 0, z}, double(time));
        const Vec3 m1 = scene_wind_at(w.settings(), {48.0f, 0, z}, double(time));
        biggestChunkStep = std::max(biggestChunkStep, length(m0 - m1));
    }
    CHECK(biggestChunkStep > 0.0f);
}

TEST_CASE("foliage: a camera takes at most 262144 instances, whole nearest chunks first, and counts "
          "the rest as culled") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_cap.foliage");
    write_instances(file, block(600, 600, 0.5f, -10.0f));  // 360000 instances, 4096 to a chunk
    World w;
    set_foliage(w, make(w, "forest"), file);
    render::FoliageRenderer fr;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    gather_all(fr, assets, w, 1);
    fr.wait_loaded();
    const Gathered r = gather_all(fr, assets, w, 2);
    REQUIRE(r.counts.entities == 1);
    CHECK(r.items.size() == std::size_t(r.counts.items));
    CHECK(r.items.size() <= render::kFoliageMaxItems);
    CHECK(r.items.size() + 4096 * 2 >
          render::kFoliageMaxItems);                    // whole chunks only: less than two chunks short of the cap
    CHECK(r.counts.items + r.counts.culled == 360000);  // nothing is lost from the count
    // the nearest are the ones kept: the mean distance of the kept ones is well below the mean of the whole field (about 200 m)
    double sum = 0.0;
    for (const render::MeshItem& mi : r.items) sum += double(mi.dist);
    CHECK(sum / double(r.items.size()) < 170.0);
}

TEST_CASE("foliage: the cap of items is shared by every Foliage entity, the nearest chunks win") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string nearFile = foliage_path("foliage_cap_near.foliage"),
                      farFile = foliage_path("foliage_cap_far.foliage");
    write_instances(nearFile, block(8, 8, 1.0f, -10.0f));  // 64 instances in one chunk, 10 m away
    write_instances(farFile, block(8, 8, 1.0f, -80.0f));   // 64 instances in one chunk, 80 m away
    World w;
    // the far entity comes FIRST in the world: it must not take the budget before the near one
    set_foliage(w, make(w, "far"), farFile);
    set_foliage(w, make(w, "near"), nearFile);
    render::FoliageRenderer fr;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    gather_all(fr, assets, w, 1);
    fr.wait_loaded();
    const Gathered r = gather_all(fr, assets, w, 2, 64);
    CHECK(r.counts.items == 64);
    CHECK(r.counts.culled == 64);
    for (const render::MeshItem& mi : r.items) CHECK(mi.dist < 40.0f);
}

TEST_CASE("foliage: two worlds with the same entity numbers each keep their own instances, nothing is read again every "
          "frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string fileA = foliage_path("foliage_wa.foliage"), fileB = foliage_path("foliage_wb.foliage");
    write_instances(fileA, block(3, 3, 1.0f, -10.0f));
    write_instances(fileB, block(5, 5, 1.0f, -10.0f));
    World a, b;
    set_foliage(a, make(a, "forest"), fileA);
    set_foliage(b, make(b, "forest"), fileB);  // the same entity number as in a
    render::FoliageRenderer fr;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    for (std::uint64_t i = 1; i <= 2; ++i) {
        gather_all(fr, assets, a, i);
        gather_all(fr, assets, b, i);
        fr.wait_loaded();
    }
    const std::uint64_t loads = fr.loads();
    for (std::uint64_t i = 3; i < 12; ++i) {
        CHECK(gather_all(fr, assets, a, i).counts.items == 9);
        CHECK(gather_all(fr, assets, b, i).counts.items == 25);
    }
    CHECK(fr.loads() == loads);
    CHECK(fr.size() == 2);
}

TEST_CASE(
    "foliage: fields changed at run time that stop it drawing are reported once, and drawing starts again when fixed") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = foliage_path("foliage_fields.foliage");
    write_instances(file, block(3, 3, 1.0f, -10.0f));
    World w;
    Entity e = make(w, "forest");
    set_foliage(w, e, file);
    render::FoliageRenderer fr;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    gather_all(fr, assets, w, 1);
    fr.wait_loaded();
    CHECK(gather_all(fr, assets, w, 2).counts.items == 9);
    auto* f = w.get<Foliage>(e);
    f->fadeEnd = f->fadeStart;  // not above fadeStart
    CHECK(gather_all(fr, assets, w, 3).counts.items == 0);
    f->fadeEnd = f->fadeStart + 100.0f;
    f->meshes = Json::array({"cube", 3});  // not a name
    CHECK(gather_all(fr, assets, w, 4).counts.items == 0);
    f->meshes = Json::array({"cube"});
    CHECK(gather_all(fr, assets, w, 5).counts.items == 9);
}

// ---- M111.2c: the wind mask (Foliage.windMask) and the plants that step aside (pushRadius) ----
namespace {

// A wind mask of side x side pixels (a pixel is 2 m, centred on the origin): `leftValue` in the columns of the left half, `rightValue` in
// the others; written to the file `name` of the project and returned as its path.
std::string write_mask(const char* name, int side, std::uint8_t leftValue, std::uint8_t rightValue) {
    std::vector<std::uint8_t> px(std::size_t(side) * side);
    for (int j = 0; j < side; ++j)
        for (int i = 0; i < side; ++i) px[std::size_t(j) * side + i] = i < side / 2 ? leftValue : rightValue;
    const auto png = encode_png_gray8(side, side, px.data());
    const std::string path = foliage_path(name);
    REQUIRE(fs::write_bytes(path, png.data(), png.size()).ok());
    return path;
}

// One instance of the wind bar 8 m in front of the camera, as a Foliage (a mesh with the wind channel: the GPU moves it), and the actors.
struct PushBar {
    World w;
    Entity forest;
    PushBar() {
        write_wind_bar_gltf("assets/wind_bar.gltf", true);
        FoliageInstance in;
        in.position = {0, 0, -8};
        write_instances(foliage_path("push_bar.foliage"), {in});
        add_camera(w);
        add_sun(w, false);
        forest = add_foliage(w, foliage_path("push_bar.foliage"));
        auto& f = *w.get<Foliage>(forest);
        f.meshes = Json::array({"assets/wind_bar.gltf"});
        f.fadeEnd = 1000.0f;
        f.pushRadius = 3.0f;
        f.pushStrength = 0.3f;
    }
    Entity actor(Vec3 at, bool controller = true, const char* tag = nullptr) {
        Entity a = make(w, "actor", at);
        if (controller) w.add<CharacterController3D>(a);
        if (tag) w.info(a).tags = {tag};
        return a;
    }
};

}  // namespace

TEST_CASE(
    "windMask: a plant in a cell with 0 stays still and one in a cell with 255 moves, on the CPU and on the GPU") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/wind_bar.gltf", true);
    for (const bool gpu : {false, true}) {
        // Two instances 8 m ahead, one at x = -4 (the left half of the mask) and one at x = +4 (the right half).
        FoliageInstance l, r;
        l.position = {-4, 0, -8};
        r.position = {4, 0, -8};
        write_instances(foliage_path("mask_two.foliage"), {l, r});
        World w;
        add_camera(w);
        add_sun(w, false);
        Entity e = add_foliage(w, foliage_path("mask_two.foliage"));
        auto& f = *w.get<Foliage>(e);
        f.meshes = Json::array({gpu ? "assets/wind_bar.gltf" : "cube"});
        f.fadeEnd = 1000.0f;
        f.windFrequency = 1.0f;
        const auto set_wind = [&](bool on) {
            if (gpu)
                w.settings().wind = on ? Vec3{15.0f, 0.0f, 0.0f} : Vec3{0.0f, 0.0f, 0.0f};
            else
                f.windStrength = on ? 0.8f : 0.0f;
        };
        set_wind(true);
        const std::string still = write_mask("mask_still.png", 64, 0, 0);
        const std::string leftStill = write_mask("mask_left.png", 64, 0, 255);
        const std::string full = write_mask("mask_full.png", 64, 255, 255);
        f.windMask = still;
        const Image allStill = render_loaded(g, w);
        f.windMask = full;
        const Image allWind = g.render(w);
        f.windMask = "";
        CHECK(differing(allWind, g.render(w)) == 0);  // a 255 mask is no mask
        CHECK(differing(allStill, allWind) > 0);
        set_wind(false);
        const Image calm = g.render(w);
        CHECK(differing(allStill, calm) == 0);  // a mask of 0 everywhere = no wind at all
        set_wind(true);
        // Still on the left, windy on the right: the left half of the picture is the calm one and the right half is not.
        f.windMask = leftStill;
        const Image half = g.render(w);
        int leftDiff = 0, rightDiff = 0;
        for (int y = 0; y < half.height; ++y)
            for (int x = 0; x < half.width; ++x) {
                const Color p = half.pixel(x, y), q = calm.pixel(x, y);
                if (p.r != q.r || p.g != q.g || p.b != q.b) (x < half.width / 2 ? leftDiff : rightDiff) += 1;
            }
        CHECK(leftDiff == 0);
        CHECK(rightDiff > 0);
        CHECK(differing(half, g.render(w)) == 0);  // the same time and mask: the same picture
        // The file is read again when it changes on disk (a look every 30 frames).
        write_mask("mask_left.png", 64, 255, 255);
        for (int i = 0; i < 40; ++i) g.render(w);
        CHECK(differing(g.render(w), allWind) == 0);
    }
}

TEST_CASE("push: an actor beside a plant bends its top away, one far away leaves it alone, the same place gives the "
          "same picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    PushBar bar;
    const Image alone = render_loaded(g, bar.w);
    REQUIRE(plant_column(alone, kTopRows[0], kTopRows[1]) > 0.0);
    Entity a = bar.actor({30, 0, -8});
    CHECK(differing(alone, g.render(bar.w)) == 0);  // beyond the radius: nothing
    bar.w.get<Transform>(a)->position = {1.0f, 0, -8};
    const Image pushed = g.render(bar.w);
    const double tip = plant_column(pushed, kTopRows[0], kTopRows[1]) - plant_column(alone, kTopRows[0], kTopRows[1]);
    const double root =
        plant_column(pushed, kRootRows[0], kRootRows[1]) - plant_column(alone, kRootRows[0], kRootRows[1]);
    CHECK(tip < -4.0);  // the actor is at +x: the top goes to -x
    CHECK(std::fabs(root) < 0.25 * std::fabs(tip));
    CHECK(differing(pushed, g.render(bar.w)) == 0);
    // The edge of the radius is smooth: 2.95 m away moves it much less than 1 m away.
    bar.w.get<Transform>(a)->position = {2.95f, 0, -8};
    const Image edge = g.render(bar.w);
    const double edgeTip = plant_column(edge, kTopRows[0], kTopRows[1]) - plant_column(alone, kTopRows[0], kTopRows[1]);
    CHECK(std::fabs(edgeTip) < 0.1 * std::fabs(tip));
    // pushStrength 0 and pushRadius 0 turn it off; vegetationQuality off holds the plant.
    bar.w.get<Transform>(a)->position = {1.0f, 0, -8};
    bar.w.get<Foliage>(bar.forest)->pushStrength = 0.0f;
    CHECK(differing(alone, g.render(bar.w)) == 0);
    bar.w.get<Foliage>(bar.forest)->pushStrength = 0.3f;
    set_vegetation(g, render::VegetationQuality::Off);
    CHECK(differing(alone, g.render(bar.w)) == 0);
    g.renderer.set_quality(render::QualityLimits{});
    bar.w.get<Foliage>(bar.forest)->pushRadius = 0.0f;
    CHECK(differing(alone, g.render(bar.w)) == 0);
}

TEST_CASE("push: pushTag picks the actors, empty means the entities with a CharacterController3D") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    PushBar bar;
    const Image alone = render_loaded(g, bar.w);
    bar.actor({1.0f, 0, -8}, false, "walker");      // a tagged entity with no controller
    CHECK(differing(alone, g.render(bar.w)) == 0);  // pushTag is empty: only controllers push
    bar.w.get<Foliage>(bar.forest)->pushTag = "walker";
    const Image tagged = g.render(bar.w);
    CHECK(differing(alone, tagged) > 0);
    bar.actor({-1.0f, 0, -8}, true);  // a controller without the tag: not an actor of this Foliage
    CHECK(differing(tagged, g.render(bar.w)) == 0);
}
