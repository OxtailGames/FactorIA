// M64.1 particles through the renderer: gradients and curves, emission shapes, trails, collision, pixel mode, budgets.
// The simulation itself is tested without a GPU in engine/scene/tests/test_particles.cpp.
#include "test_util.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/scene/particles.h"

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <string>
#include <system_error>
#include <vector>

using namespace fa;
using namespace fa::test;

namespace {

Entity camera(World& w) {
    Entity cam = make(w, "cam");
    w.add<Camera>(cam).clearColor = Color::black();
    return cam;
}

bool near_colour(const Color& a, const Color& b, float tol = 2.5f / 255.0f) {
    return std::fabs(a.r - b.r) <= tol && std::fabs(a.g - b.g) <= tol && std::fabs(a.b - b.b) <= tol;
}

int lit_pixels(const Image& img) {
    int n = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color c = img.pixel(x, y);
            if (c.r + c.g + c.b > 0.02f) ++n;
        }
    return n;
}

// The emitters are kept by their World (World::particles()), so no test sees another one's particles; this only empties the asset caches so
// every test loads the textures it uses itself.
struct CleanEmitters {
    CleanEmitters() { gfx().renderer.clear_asset_cache(); }
    ~CleanEmitters() { gfx().renderer.clear_asset_cache(); }
};

}  // namespace

TEST_CASE("particles: gradient, shape, trail, collision and pixel mode draw the same picture every run") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    auto build = [](World& w) {
        camera(w);
        // A ring of sparks that fade white -> gold -> red -> nothing, growing then shrinking.
        Entity ring = make(w, "ring", {-90, 40, 0});
        auto& r = w.add<ParticleEmitter>(ring);
        r.rate = 0;
        r.burst = 60;
        r.seed = 4;
        r.lifetime = 1.0f;
        r.lifetimeVariance = 0;
        r.speed = 30;
        r.spread = 0;
        r.shape = ParticleShape::Circle;
        r.shapeFrom = ParticleShapeFrom::Edge;
        r.shapeSize = {24, 24, 24};
        r.shapeDirection = ParticleShapeDirection::Outward;
        r.gravity = {0, 0, 0};
        r.startSize = 8;
        r.colorGradient = Json::parse(R"([[0, "#ffffff"], [0.4, "#ffcc33"], [0.8, "#ff3300"], [1, "#ff330000"]])");
        r.sizeCurve = Json::parse("[[0, 0.5], [0.3, 1.5], [1, 0.4]]");
        // Comets with a tapering trail.
        Entity comet = make(w, "comet", {0, 60, 0});
        auto& c = w.add<ParticleEmitter>(comet);
        c.rate = 0;
        c.burst = 6;
        c.seed = 9;
        c.lifetime = 1.0f;
        c.speed = 90;
        c.direction = 270;
        c.spread = 60;
        c.gravity = {0, -40, 0};
        c.startSize = 5;
        c.endSize = 3;
        c.trail = ParticleTrail::Particle;
        c.trailTime = 0.4f;
        c.trailWidth = 5;
        c.startColor = Color::hex(0x66ccff);
        c.endColor = Color::hex(0x66ccff);
        // Bouncing balls on a floor at y = -20.
        Entity balls = make(w, "balls", {70, 40, 0});
        auto& b = w.add<ParticleEmitter>(balls);
        b.rate = 0;
        b.burst = 12;
        b.seed = 2;
        b.lifetime = 5.0f;
        b.speed = 40;
        b.spread = 180;
        b.gravity = {0, -300, 0};
        b.startSize = 6;
        b.endSize = 6;
        b.startColor = Color::hex(0x80ff80);
        b.endColor = Color::hex(0x80ff80);
        b.collision = ParticleCollision::Plane;
        b.collisionPlane = {0, 1, 0, -20};
        b.collisionBounce = 0.6f;
        // Pixel fire: four colours, 4-unit pixels.
        Entity fire = make(w, "fire", {-20, -70, 0});
        auto& p = w.add<ParticleEmitter>(fire);
        p.rate = 0;
        p.burst = 40;
        p.seed = 6;
        p.lifetime = 1.0f;
        p.speed = 40;
        p.spread = 20;
        p.gravity = {0, 60, 0};
        p.startSize = 10;
        p.endSize = 3;
        p.pixelMode = true;
        p.pixelSize = 4;
        p.palette = Json::parse(R"(["#2b0f54", "#ab1f65", "#ff4f69", "#fff7f8"])");
        p.colorGradient = Json::parse(R"([[0, "#fff7f8"], [0.5, "#ff4f69"], [1, "#2b0f54"]])");
    };
    World w1, w2;
    build(w1);
    build(w2);
    Image a, b;
    for (int i = 0; i < 45; ++i) a = g.render(w1, 1.0f / 60.0f);
    g.renderer.clear_asset_cache();
    for (int i = 0; i < 45; ++i) b = g.render(w2, 1.0f / 60.0f);
    ImageDiff d = diff_images(a, b, 1.0f / 255.0f);
    CHECK(d.meanError < 0.0005);
    CHECK(lit_pixels(a) > 400);
    expect_golden(a, "2d_particles_m64");
}

TEST_CASE("particles: pixel mode draws only palette colours on whole-pixel squares") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    World w;
    camera(w);
    Entity e = make(w, "fire", {0, -20, 0});
    auto& p = w.add<ParticleEmitter>(e);
    p.rate = 0;
    p.burst = 60;
    p.seed = 3;
    p.lifetime = 2.0f;
    p.lifetimeVariance = 0;
    p.speed = 30;
    p.spread = 40;
    p.gravity = {0, 20, 0};
    p.startSize = 9;
    p.endSize = 9;
    p.pixelMode = true;
    p.pixelSize = 3;
    const Color palette[3] = {Color::hex(0x204060), Color::hex(0xe0a020), Color::hex(0xf0f0e0)};
    p.palette = Json::parse(R"(["#204060", "#e0a020", "#f0f0e0"])");
    p.colorGradient = Json::parse(R"([[0, "#ffffff"], [1, "#101030"]])");  // none of these is in the palette
    Image img;
    for (int i = 0; i < 20; ++i) img = g.render(w, 1.0f / 60.0f);
    int lit = 0, off = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color c = img.pixel(x, y);
            if (c.r + c.g + c.b < 0.01f) continue;  // the clear colour
            ++lit;
            bool inPalette = false;
            for (const Color& pc : palette) inPalette = inPalette || near_colour(c, pc);
            if (!inPalette) ++off;
        }
    CHECK(lit > 100);
    CHECK(off == 0);

    // Without a palette (and no style.palette in the project) the colours stay as they are but the squares stay hard-edged.
    p.palette = Json::array();
    g.renderer.clear_asset_cache();
    for (int i = 0; i < 20; ++i) img = g.render(w, 1.0f / 60.0f);
    CHECK(lit_pixels(img) > 100);
}

TEST_CASE("particles: a flipbook shows a different cell as the particle ages") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    Image sheet;  // 2x1 cells of 8x8: left red, right blue
    sheet.width = 16;
    sheet.height = 8;
    sheet.rgba.resize(16 * 8 * 4);
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 16; ++x) sheet.set_pixel(x, y, x < 8 ? Color::hex(0xff0000) : Color::hex(0x0000ff));
    REQUIRE(save_png(sheet, (g.projectDir / "assets" / "flip.png").generic_string()).ok());
    World w;
    camera(w);
    Entity e = make(w, "puff");
    auto& p = w.add<ParticleEmitter>(e);
    p.rate = 0;
    p.burst = 1;
    p.lifetime = 1.0f;
    p.lifetimeVariance = 0;
    p.speed = 0;
    p.gravity = {0, 0, 0};
    p.startSize = 40;
    p.endSize = 40;
    p.texture = "assets/flip.png";
    p.flipbookColumns = 2;
    p.flipbookRows = 1;
    p.startColor = Color::white();
    p.endColor = Color::white();
    Image early = g.render(w, 0.1f);  // frame 0: red
    Image late = g.render(w, 0.6f);   // age 0.7 of 1: frame 1: blue
    const Color a = early.pixel(160, 90), b = late.pixel(160, 90);
    CHECK(a.r > 0.8f);
    CHECK(a.b < 0.2f);
    CHECK(b.b > 0.8f);
    CHECK(b.r < 0.2f);
}

TEST_CASE("particles: the per-emitter budget holds and old emitters are untouched by the new fields") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    World w;
    camera(w);
    Entity e = make(w, "flood");
    auto& p = w.add<ParticleEmitter>(e);
    p.rate = 100000;
    p.burst = 50000;
    p.maxParticles = 1000000;
    p.lifetime = 10.0f;
    p.speed = 10;
    g.render(w, 1.0f / 60.0f);
    CHECK(g.renderer.stats().particles == kParticleHardCap);
    g.render(w, 1.0f / 60.0f);
    CHECK(g.renderer.stats().particles == kParticleHardCap);
}

TEST_CASE("particles: a bad curve is logged once and the emitter still draws") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    World w;
    camera(w);
    Entity e = make(w, "bad");
    auto& p = w.add<ParticleEmitter>(e);
    p.rate = 0;
    p.burst = 30;
    p.speed = 20;
    p.startSize = 10;
    p.sizeCurve = Json::parse("[[0]]");
    clear_recent_logs();
    for (int i = 0; i < 5; ++i) g.render(w, 1.0f / 60.0f);
    CHECK(g.renderer.stats().particles == 30);
    int logged = 0;
    for (const auto& l : recent_logs(100, LogLevel::Warn))
        if (l.message.find("sizeCurve") != std::string::npos) ++logged;
    CHECK(logged == 1);
}

TEST_CASE("particles: 10000 particles with trails (the first 512 trailed) draw, and a cleared store makes the next run "
          "start the same") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    auto build = [](World& w) {
        camera(w);
        Entity e = make(w, "swarm");
        auto& p = w.add<ParticleEmitter>(e);
        p.rate = 0;
        p.burst = 10000;
        p.maxParticles = 10000;
        p.seed = 5;
        p.lifetime = 3.0f;
        p.speed = 60;
        p.spread = 180;
        p.startSize = 3;
        p.trail = ParticleTrail::Particle;
        p.trailTime = 0.5f;
        p.trailWidth = 2;
    };
    auto run = [&](World& w) {
        Image last;
        for (int i = 0; i < 20; ++i) last = g.render(w, 1.0f / 60.0f);
        return last;
    };
    World w1;
    build(w1);
    const Image a = run(w1);
    CHECK(g.renderer.stats().particles == kParticleHardCap);
    // A scene loaded again (Play, then Stop): a new world starts the emitter of the same id from its seed ...
    World w2;
    build(w2);
    const Image b = run(w2);
    ImageDiff d = diff_images(a, b, 1.0f / 255.0f);
    CHECK(d.meanError < 0.0005);
    CHECK(lit_pixels(a) > 400);
    // ... and so does the same world after its store was cleared (what every scene load does).
    w1.particles().clear();
    const Image c = run(w1);
    CHECK(diff_images(a, c, 1.0f / 255.0f).meanError < 0.0005);
    // Without the clear the world goes on from the state the first run left behind.
    World w3;
    build(w3);
    run(w3);
    const Image e = run(w3);
    CHECK(diff_images(a, e, 1.0f / 255.0f).meanError > d.meanError);
}

namespace {

// The lit pixels of `img` and how many of them are none of `palette`.
struct PaletteCount {
    int lit = 0, off = 0;
};
PaletteCount count_palette(const Image& img, const std::vector<Color>& palette) {
    PaletteCount n;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color c = img.pixel(x, y);
            if (c.r + c.g + c.b < 0.01f) continue;  // the clear colour
            ++n.lit;
            bool inPalette = false;
            for (const Color& pc : palette) inPalette = inPalette || near_colour(c, pc);
            if (!inPalette) ++n.off;
        }
    return n;
}

// The project's limits and the files a test wrote, put back when the test ends.
struct ScopedProjectFiles {
    std::vector<std::string> files;
    ~ScopedProjectFiles() {
        gfx().renderer.set_import_limits(ImportLimits{});
        std::error_code ec;
        for (const std::string& f : files) std::filesystem::remove(fs::project_root() / f, ec);
    }
};

Image solid_picture(int side, std::uint8_t grey) {
    Image img;
    img.width = img.height = side;
    img.rgba.assign(std::size_t(side) * std::size_t(side) * 4, grey);
    return img;
}

}  // namespace

TEST_CASE(
    "particles: the pixel-mode palette image honours the project's import limits, and a refused read is not kept") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    ScopedProjectFiles files;
    // assets.json names a 4 x 1 picture of three colours as the style palette.
    Image pal;
    pal.width = 4;
    pal.height = 1;
    pal.rgba = {0x20, 0x40, 0x60, 255, 0xe0, 0xa0, 0x20, 255, 0xf0, 0xf0, 0xe0, 255, 0xf0, 0xf0, 0xe0, 255};
    REQUIRE(save_png(pal, "assets/style_palette_limits.png").ok());
    files.files.push_back("assets/style_palette_limits.png");
    REQUIRE(
        fs::write_text(assets::kManifestFile, R"({"format":1,"style":{"palette":"assets/style_palette_limits.png"}})")
            .ok());
    files.files.push_back(assets::kManifestFile);
    const std::vector<Color> palette = {Color::hex(0x204060), Color::hex(0xe0a020), Color::hex(0xf0f0e0)};

    World w;
    camera(w);
    Entity e = make(w, "fire", {0, -20, 0});
    auto& p = w.add<ParticleEmitter>(e);
    p.rate = 0;
    p.burst = 60;
    p.seed = 3;
    p.lifetime = 4.0f;
    p.lifetimeVariance = 0;
    p.speed = 30;
    p.spread = 40;
    p.gravity = {0, 20, 0};
    p.startSize = 9;
    p.endSize = 9;
    p.pixelMode = true;
    p.pixelSize = 3;
    p.colorGradient = Json::parse(R"([[0, "#ffffff"], [1, "#101030"]])");  // none of these is in the palette
    auto run = [&](int frames) {
        Image img;
        for (int i = 0; i < frames; ++i) img = g.render(w, 1.0f / 60.0f);
        return img;
    };

    // The picture is 4 pixels and the limit allows 2: the palette cannot be read, so the particles use the four levels
    // per channel that a project with no palette gets.
    ImportLimits tiny;
    tiny.maxImagePixels = 2;
    g.renderer.set_import_limits(tiny);
    PaletteCount refused = count_palette(run(20), palette);
    CHECK(refused.lit > 100);
    CHECK(refused.off > refused.lit * 9 / 10);

    // The limit is raised, the file and the manifest are the same: the palette is read now (the refusal was not kept).
    g.renderer.set_import_limits(ImportLimits{});
    PaletteCount read = count_palette(run(3), palette);
    CHECK(read.lit > 100);
    CHECK(read.off == 0);

    // And lowered again: the palette read under the larger limits does not outlive them.
    g.renderer.set_import_limits(tiny);
    refused = count_palette(run(3), palette);
    CHECK(refused.off > refused.lit * 9 / 10);
}

TEST_CASE("particles: a particle texture over the project's import limits is refused with the setting that raises it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    ScopedProjectFiles files;
    REQUIRE(save_png(solid_picture(8, 255), "assets/particle_limits.png").ok());  // 64 pixels
    files.files.push_back("assets/particle_limits.png");

    World w;
    camera(w);
    Entity e = make(w, "puff", {0, -20, 0});
    auto& p = w.add<ParticleEmitter>(e);
    p.rate = 0;
    p.burst = 10;
    p.seed = 5;
    p.lifetime = 4.0f;
    p.speed = 20;
    p.startSize = 12;
    p.endSize = 12;
    p.texture = "assets/particle_limits.png";

    ImportLimits tiny;
    tiny.maxImagePixels = 16;
    g.renderer.set_import_limits(tiny);
    for (int i = 0; i < 3; ++i) g.render(w, 1.0f / 60.0f);
    bool refused = false;
    const Json before = g.renderer.asset_report();  // a local: a range-for over a member of a temporary dangles
    for (const Json& f : before["failures"])
        if (f["path"] == "assets/particle_limits.png") {
            refused = true;
            const std::string both = f["message"].get<std::string>() + " " + f["hint"].get<std::string>();
            CHECK(both.find("importLimits.maxImagePixels") != std::string::npos);
        }
    CHECK(refused);

    // A raised limit and an emptied cache load it: nothing about the refusal outlives the cache.
    g.renderer.set_import_limits(ImportLimits{});
    g.renderer.clear_asset_cache();
    for (int i = 0; i < 3; ++i) g.render(w, 1.0f / 60.0f);
    const Json after = g.renderer.asset_report();
    for (const Json& f : after["failures"]) CHECK(f["path"] != "assets/particle_limits.png");
    bool loaded = false;
    for (const Json& t : after["textures"])
        if (t["path"] == "assets/particle_limits.png") loaded = true;
    CHECK(loaded);
}

TEST_CASE("particles: velocityStretch lengthens a particle along its motion and keeps its width") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CleanEmitters clean;
    struct Extent {
        int lit = 0, x0 = 1 << 20, x1 = -1, y0 = 1 << 20, y1 = -1;
    };
    auto measure = [&](float stretch, float speed) {
        World w;
        camera(w);
        Entity e = make(w, "streak", {-60, 0, 0});
        auto& p = w.add<ParticleEmitter>(e);
        p.rate = 0;
        p.burst = 1;
        p.seed = 1;
        p.lifetime = 2.0f;
        p.lifetimeVariance = 0;
        p.speed = speed;
        p.speedVariance = 0;
        p.direction = 0;  // to the right
        p.spread = 0;
        p.gravity = {0, 0, 0};
        p.startSize = 6;
        p.endSize = 6;
        p.startColor = Color::white();
        p.endColor = Color::white();
        p.velocityStretch = stretch;
        Image img;
        for (int i = 0; i < 6; ++i) img = g.render(w, 1.0f / 60.0f);
        Extent r;
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x) {
                const Color c = img.pixel(x, y);
                if (c.r + c.g + c.b <= 0.02f) continue;
                ++r.lit;
                r.x0 = std::min(r.x0, x);
                r.x1 = std::max(r.x1, x);
                r.y0 = std::min(r.y0, y);
                r.y1 = std::max(r.y1, y);
            }
        return r;
    };
    const Extent plain = measure(0.0f, 100.0f);
    const Extent streak = measure(0.4f, 100.0f);  // 100 px/s * 0.4 s = 40 px longer
    const Extent slow = measure(0.4f, 30.0f);     // the same field, a slower particle: a shorter streak
    REQUIRE(plain.lit > 0);
    REQUIRE(streak.lit > 0);
    REQUIRE(slow.lit > 0);
    CHECK(streak.lit > plain.lit * 3);
    CHECK((streak.x1 - streak.x0) > (plain.x1 - plain.x0) + 25);
    CHECK((streak.y1 - streak.y0) <= (plain.y1 - plain.y0) + 1);  // the width does not change
    CHECK((slow.x1 - slow.x0) < (streak.x1 - streak.x0));
    CHECK((slow.x1 - slow.x0) > (plain.x1 - plain.x0));
    // The head stays on the particle: both end where the unstretched one does, the tail trails behind it.
    CHECK(std::abs(streak.x1 - plain.x1) <= 3);
    CHECK(streak.x0 < plain.x0 - 25);
}
