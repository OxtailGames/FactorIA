// Sprite materials (M72.1, docs/SHADERS.md "Materials on sprites, shapes, tiles, text and particles"): a Sprite with
// `material` and `materialParams` is drawn by the compiled quad programs of its material. The fixtures are
// tests/data/materials/*sprite_*: their twins are committed for the backends the render tests run on
// (tools/common/tests/shaders_fixtures_test.cpp keeps them current).
#include "fa/core/engine_version.h"
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <iterator>
#include <memory>
#include <string>
#include <vector>
#include <fstream>
#include <mutex>

#include "fa/core/json.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/vfx.h"
#include "render_internal.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kTol = 0.04f;  // 4 % of a channel: 8-bit quantisation and the scene's filtering

// A test that plays *.vfx.json files starts and ends with an empty vfx cache, whichever way it leaves (a failed REQUIRE
// included).
struct VfxCacheScope {
    VfxCacheScope() { clear_vfx_cache(); }
    ~VfxCacheScope() { clear_vfx_cache(); }
    VfxCacheScope(const VfxCacheScope&) = delete;
    VfxCacheScope& operator=(const VfxCacheScope&) = delete;
};

// The warnings and errors logged while alive (the sink may run on a job thread).
struct ProblemLog {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    ProblemLog()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level < LogLevel::Warn) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~ProblemLog() { remove_log_sink(id); }
    ProblemLog(const ProblemLog&) = delete;
    ProblemLog& operator=(const ProblemLog&) = delete;
    std::vector<std::string> messages() const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return shared->lines;
    }
    int count(const std::string& needle) const {
        const std::vector<std::string> m = messages();
        return int(std::count_if(m.begin(), m.end(),
                                 [&](const std::string& x) { return x.find(needle) != std::string::npos; }));
    }
};

void camera2d(World& w) {
    Entity cam = make(w, "cam");
    w.add<Camera>(cam).clearColor = Color::black();
}

Entity sprite(World& w, Vec3 p, const char* material = "", Vec2 size = {60, 40}) {
    Entity e = make(w, "sprite", p);
    auto& s = w.add<Sprite>(e);
    s.size = size;
    s.color = Color{0.8f, 0.7f, 0.9f, 1.0f};
    s.material = material;
    return e;
}

void near(const Color& got, float r, float g, float b, float tol = kTol) {
    CHECK(std::fabs(got.r - r) <= tol);
    CHECK(std::fabs(got.g - g) <= tol);
    CHECK(std::fabs(got.b - b) <= tol);
}

constexpr const char* kEmpty = "materials/sprite_empty.material.json";
constexpr const char* kTint = "materials/sprite_tint.material.json";
constexpr const char* kCut = "materials/sprite_cut.material.json";
constexpr const char* kTime = "materials/sprite_time.material.json";
constexpr const char* kMask = "materials/sprite_mask.material.json";

}  // namespace

TEST_CASE(
    "sprite materials: a material with an empty fragment() draws the pixels of the sprite without one, in the lean "
    "program and in the full one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // The same sprites with and without the material. The first batch is `plain` (the lean quad_plain program); a lit
    // sprite and a Multiply one are not (the full quad program).
    auto frame = [&](const char* material, bool full) {
        World w;
        camera2d(w);
        Entity a = sprite(w, {-80, 20, 0}, material);
        Entity b = sprite(w, {-10, -20, 0}, material, {50, 30});
        Entity c = sprite(w, {70, 10, 0}, material, {40, 40});
        if (full) {
            w.get<Sprite>(a)->lit = true;
            w.get<Sprite>(b)->blend = BlendMode::Multiply;
            w.get<Sprite>(c)->lit = true;
        }
        return g.render(w);
    };
    ProblemLog log;
    for (const bool full : {false, true}) {
        INFO((full ? "full program" : "plain program"));
        const Image without = frame("", full);
        CHECK(g.renderer.stats().materials == 0);
        const Image with = frame(kEmpty, full);
        CHECK(g.renderer.stats().materials >= 1);
        CHECK(g.renderer.stats().materialFallbacks.empty());
        CHECK(diff_images(without, with, 2.0f / 255.0f).maxError <= 2.0 / 255.0);
    }
    CHECK(log.messages().empty());
}

TEST_CASE("sprite materials: a tint material changes the sprite's pixels and materialParams changes the tint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const Json& params, bool lit) {
        World w;
        camera2d(w);
        Entity e = sprite(w, {0, 0, 0}, kTint);
        w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
        w.get<Sprite>(e)->lit = lit;
        w.get<Sprite>(e)->materialParams = params;
        return g.render(w);
    };
    for (const bool lit : {false, true}) {
        INFO((lit ? "full program" : "plain program"));
        const Image def = frame(Json::object(), lit);
        const Image green = frame(Json::object({{"tint", Json::array({0.0, 1.0, 0.0, 1.0})}}), lit);
        Color d = def.pixel(160, 90), gr = green.pixel(160, 90);
        if (lit) {  // the 2D lights shade the picture before the snippet: only the ratios are checked
            CHECK(d.r > d.g * 2.0f);
            CHECK(gr.g > gr.r * 4.0f);
        } else {
            near(d, 1.0f, 0.25f, 0.25f);
            near(gr, 0.0f, 1.0f, 0.0f);
        }
        near(def.pixel(20, 20), 0, 0, 0);  // outside the sprite nothing changed
    }
}

TEST_CASE("sprite materials: screen_uv runs left to right and top to bottom, fa_target is the whole target") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const Json& params, bool lit) {
        World w;
        camera2d(w);
        Entity e = sprite(w, {0, 0, 0}, kCut, {300, 160});
        w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
        w.get<Sprite>(e)->lit = lit;
        w.get<Sprite>(e)->materialParams = params;
        return g.render(w);
    };
    for (const bool lit : {false, true}) {
        INFO((lit ? "full program" : "plain program"));
        // cut = 0.5 (the default): the left half of the target is gone.
        const Image left = frame(Json::object(), lit);
        near(left.pixel(80, 90), 0, 0, 0);
        CHECK(left.pixel(240, 90).r > 0.2f);
        // cut = 0.8 moves the edge to x = 256.
        const Image far = frame(Json::object({{"cut", 0.8}}), lit);
        near(far.pixel(240, 90), 0, 0, 0);
        CHECK(far.pixel(300, 90).r > 0.2f);
        // cutY = 0.5 (and no cut): the top half is gone, on every backend.
        const Image top = frame(Json::object({{"cut", 0.0}, {"cutY", 0.5}}), lit);
        near(top.pixel(160, 40), 0, 0, 0);
        CHECK(top.pixel(160, 140).r > 0.2f);
    }
}

TEST_CASE("sprite materials: QuadInput.time follows the engine clock in both programs") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](int steps, bool lit) {
        World w;
        camera2d(w);
        Entity e = sprite(w, {0, 0, 0}, kTime);
        w.get<Sprite>(e)->lit = lit;
        for (int i = 0; i < steps; ++i) w.advance_clock(1.0 / 60.0);
        return g.render(w);
    };
    for (const bool lit : {false, true}) {
        INFO((lit ? "full program" : "plain program"));
        near(frame(0, lit).pixel(160, 90), 0.0f, 0.0f, 0.0f);
        near(frame(120, lit).pixel(160, 90), 0.5f, 0.0f, 0.0f);  // 2 s * 0.25
        near(frame(240, lit).pixel(160, 90), 1.0f, 0.0f, 0.0f);
    }
}

TEST_CASE("sprite materials: a material's texture is bound after the engine's four views") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    camera2d(w);
    Entity shown = sprite(w, {-80, 0, 0}, kMask, {64, 64});
    w.get<Sprite>(shown)->color = Color{1, 1, 1, 1};
    Entity reference = sprite(w, {80, 0, 0}, "", {64, 64});  // the same texture drawn by the engine
    w.get<Sprite>(reference)->texture = "textures/checker.png";
    w.get<Sprite>(reference)->pixelArt = true;
    const Image img = g.render(w);
    const Color want = img.pixel(80 + 160 - 29, 90 - 29);  // inside the first texel of the 8x8 checker
    REQUIRE(want.a > 0.9f);
    near(img.pixel(-80 + 160, 90), want.r, want.g, want.b, 0.02f);
    CHECK(g.renderer.stats().materials == 1);
}

TEST_CASE("sprite materials: items with equal values share a batch, different values and a missing material split it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // Four sprites in a row (the same layer and height: they draw in the order they were made), each with a material
    // and params.
    struct Item {
        const char* material;
        Json params;
    };
    auto calls = [&](const std::vector<Item>& items) {
        World w;
        camera2d(w);
        float x = -105.0f;
        for (const Item& it : items) {
            Entity e = sprite(w, {x, 0, 0}, it.material, {40, 40});
            w.get<Sprite>(e)->materialParams = it.params;
            x += 70.0f;
        }
        g.render(w);
        return g.renderer.stats().drawCalls;
    };
    const Json none = Json::object();
    const Json green = Json::object({{"tint", Json::array({0.0, 1.0, 0.0, 1.0})}});
    // The default written out is the same value as no override: one batch.
    const Json spelled = Json::object({{"tint", Json::array({1.0, 0.25, 0.25, 1.0})}});
    const int one = calls({{kTint, none}, {kTint, none}, {kTint, none}, {kTint, none}});
    CHECK(calls({{kTint, none}, {kTint, spelled}, {kTint, none}, {kTint, spelled}}) == one);
    CHECK(calls({{kTint, none}, {kTint, none}, {kTint, green}, {kTint, green}}) == one + 1);
    CHECK(calls({{kTint, none}, {kTint, green}, {kTint, none}, {kTint, green}}) == one + 3);
    // Another material, or none, is another batch.
    CHECK(calls({{kTint, none}, {kTint, none}, {kEmpty, none}, {kEmpty, none}}) == one + 1);
    CHECK(calls({{kTint, none}, {kTint, none}, {"", none}, {"", none}}) == one + 1);
    CHECK(calls({{"", none}, {"", none}, {"", none}, {"", none}}) == one);
}

TEST_CASE("sprite materials: a material that does not build draws magenta, logs once and counts as a fallback") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    REQUIRE(fs::write_text(
                "materials/broken.material.json",
                R"({"format": "factoria.material/1", "kind": "sprite", "shader": "shaders/broken.fragment.glsl"})")
                .ok());
    g.renderer.set_shader_compiler([](const std::string&, const std::string&) -> Result<Json> {
        return make_error(
            "shaders/broken.fragment.glsl:3:5: error: 'colour' : no such field in structure 'QuadSurface'\n  "
            "hint: did you mean color?",
            "did you mean color?");
    });
    ProblemLog log;
    World w;
    camera2d(w);
    Entity e = sprite(w, {0, 0, 0}, "materials/broken.material.json");
    w.get<Sprite>(e)->color = Color{1, 1, 1, 0.5f};
    sprite(w, {-100, 50, 0}, "materials/broken.material.json", {20, 20});
    Image img;
    for (int i = 0; i < 3; ++i) img = g.render(w);
    // Magenta, and the sprite's alpha (blended over the black clear colour) is kept.
    near(img.pixel(160, 90), 0.5f, 0.0f, 0.5f);
    CHECK(log.count("broken.fragment.glsl:3:5") == 1);
    REQUIRE(g.renderer.stats().materialFallbacks.size() == 1);
    CHECK(g.renderer.stats().materialFallbacks[0] == "materials/broken.material.json");
    CHECK(g.renderer.stats().materials == 0);
    CHECK(g.renderer.asset_report()["failures"].size() == 1);
}

TEST_CASE("sprite materials: a mesh material on a sprite is the error material with one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ProblemLog log;
    World w;
    camera2d(w);
    Entity e = sprite(w, {0, 0, 0}, "materials/glow.material.json");
    w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
    Image img;
    for (int i = 0; i < 3; ++i) img = g.render(w);
    near(img.pixel(160, 90), 1.0f, 0.0f, 1.0f);
    CHECK(log.count("needs a \"sprite\" material") == 1);
    CHECK(g.renderer.stats().materialFallbacks.size() == 1);
}

TEST_CASE("sprite materials: hot reload swaps the shader, keeps the last good one on a broken edit and recovers") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const std::string dialect = g.renderer.shader_dialect();
    REQUIRE(fs::write_text("materials/hot.material.json",
                           R"({"format": "factoria.material/1", "kind": "sprite", "shader": "shaders/hot.txt",
                               "params": {"tint": {"type": "color", "default": [1.0, 0.25, 0.25, 1.0], "doc": "Tint."}}})")
                .ok());
    // Stands in for the tooling: the snippet on disk names the fixture twin to use ("sprite_tint" or "sprite_empty"),
    // or is broken.
    g.renderer.set_shader_compiler([dialect](const std::string&, const std::string&) -> Result<Json> {
        auto snippet = fs::read_text("shaders/hot.txt");
        if (!snippet.ok()) return snippet.error();
        if (*snippet == "broken")
            return make_error("shaders/hot.txt:1:1: error: 'broken' : undeclared identifier",
                              "Write sprite_tint or sprite_empty.");
        return load_json_file("materials/" + *snippet + ".material.json." + dialect + ".shader");
    });
    auto frame = [&]() {
        World w;
        camera2d(w);
        Entity e = sprite(w, {0, 0, 0}, "materials/hot.material.json");
        w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
        return g.render(w);
    };
    ProblemLog log;
    REQUIRE(fs::write_text("shaders/hot.txt", "sprite_tint").ok());
    const Image tinted = frame();
    near(tinted.pixel(160, 90), 1.0f, 0.25f, 0.25f);
    REQUIRE(fs::write_text("shaders/hot.txt", "sprite_empty").ok());
    g.renderer.reload_asset("shaders/hot.txt");
    const Image plain = frame();
    near(plain.pixel(160, 90), 1.0f, 1.0f, 1.0f);
    CHECK(log.messages().empty());

    REQUIRE(fs::write_text("shaders/hot.txt", "broken").ok());
    g.renderer.reload_asset("shaders/hot.txt");
    const Image kept = frame();
    frame();
    CHECK(diff_images(plain, kept, 1.0f / 255.0f).maxError <= 1.0 / 255.0);
    CHECK(log.count("shaders/hot.txt:1:1") == 1);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(g.renderer.asset_report()["failures"].size() == 1);

    REQUIRE(fs::write_text("shaders/hot.txt", "sprite_tint").ok());
    g.renderer.reload_asset("shaders/hot.txt");
    const Image back = frame();
    CHECK(diff_images(tinted, back, 1.0f / 255.0f).maxError <= 1.0 / 255.0);
    CHECK(log.messages().size() == 1);
    CHECK(g.renderer.asset_report()["failures"].empty());
}

// ---------------------------------------------------------------------------------------------------------------------------------
// The other 2D emitters (M72.5): Shape2D, Tilemap, Text, ParticleEmitter and a UI widget's background take `material`
// too.
// ---------------------------------------------------------------------------------------------------------------------------------
namespace {

enum class Kind { Shape, Tiles, Glyphs, Particles, Widget };
constexpr Kind kKinds[] = {Kind::Shape, Kind::Tiles, Kind::Glyphs, Kind::Particles, Kind::Widget};

const char* kind_name(Kind k) {
    switch (k) {
        case Kind::Shape: return "Shape2D";
        case Kind::Tiles: return "Tilemap";
        case Kind::Glyphs: return "Text";
        case Kind::Particles: return "ParticleEmitter";
        case Kind::Widget: return "UI widget background";
    }
    return "";
}

// One visual of `kind` centred on design pixel (px, 90) of the 320 x 180 picture, with `material` (and `params`). Every
// one of them is white and draws a block of at least 40 x 40 pixels (a glyph: the stem of a big letter).
Entity emitter(World& w, Kind kind, float px, const char* material, const Json& params = Json::object()) {
    const Vec3 pos{px - 160.0f, 0, 0};  // world units = design pixels at the default camera
    switch (kind) {
        case Kind::Shape: {
            Entity e = make(w, "shape", pos);
            auto& s = w.add<Shape2D>(e);
            s.shape = ShapeType::Rectangle;
            s.size = {50, 50};
            s.color = Color::white();
            s.material = material;
            s.materialParams = params;
            return e;
        }
        case Kind::Tiles: {
            Entity e = make(w, "tiles", pos - Vec3{24, 24, 0});  // a map's origin is its corner
            auto& tm = w.add<Tilemap>(e);
            tm.tileSize = {16, 16};
            set_tilemap_grid(tm, 3, 3, std::vector<int>(9, 0));
            tm.color = Color::white();
            tm.material = material;
            tm.materialParams = params;
            return e;
        }
        case Kind::Glyphs: {
            Entity e = make(w, "text", pos);
            auto& t = w.add<Text>(e);
            t.text = "I";
            t.fontSize = 120;
            t.color = Color::white();
            t.material = material;
            t.materialParams = params;
            return e;
        }
        case Kind::Particles: {
            Entity e = make(w, "sparks", pos);
            auto& p = w.add<ParticleEmitter>(e);
            p.emitting = false;
            p.rate = 0;
            p.burst = 1;
            p.lifetime = 1000.0f;
            p.lifetimeVariance = 0;
            p.speed = 0;
            p.speedVariance = 0;
            p.spread = 0;
            p.gravity = {0, 0, 0};
            p.startSize = p.endSize = 80;
            p.startColor = p.endColor = Color::white();
            p.material = material;
            p.materialParams = params;
            return e;
        }
        case Kind::Widget: {
            Entity e = make(w, "panel", {px, 90, 0});  // design pixels from the top-left corner
            auto& p = w.add<Panel>(e);
            p.size = {50, 50};
            p.color = Color::white();
            p.material = material;
            p.materialParams = params;
            return e;
        }
    }
    return {};
}

// The brightest pixel (by its largest channel) in the columns [x0, x1) of the picture.
Color brightest(const Image& img, int x0, int x1) {
    Color best{0, 0, 0, 1};
    float bestV = -1.0f;
    for (int y = 0; y < img.height; ++y)
        for (int x = x0; x < x1; ++x) {
            const Color c = img.pixel(x, y);
            const float v = std::max({c.r, c.g, c.b});
            if (v > bestV) {
                bestV = v;
                best = c;
            }
        }
    return best;
}

// A world of a camera and two visuals of `kind` in a row: one with the material (left, or right with `materialSecond`),
// the other without.
Image two_visuals(Gfx& g, Kind kind, const char* material, bool materialSecond = false,
                  const Json& params = Json::object()) {
    World w;
    camera2d(w);
    emitter(w, kind, 100, materialSecond ? "" : material, materialSecond ? Json::object() : params);
    emitter(w, kind, 220, materialSecond ? material : "", materialSecond ? params : Json::object());
    Image img;
    for (int i = 0; i < 2; ++i) img = g.render(w, 1.0f / 60.0f);
    return img;
}

}  // namespace

TEST_CASE("emitter materials: a material changes the pixels of a Shape2D, a Tilemap, Text, particles and a widget, and "
          "the next "
          "component stays on the built-in shader") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ProblemLog log;
    for (const Kind kind : kKinds) {
        INFO(kind_name(kind));
        for (const bool second : {false, true}) {  // the material on the first or on the second component of the pair
            INFO((second ? "material on the right" : "material on the left"));
            const Image img = two_visuals(g, kind, kTint, second);
            const Color with = brightest(img, second ? 160 : 0, second ? 320 : 160);
            const Color without = brightest(img, second ? 0 : 160, second ? 160 : 320);
            // The tint is (1, 0.25, 0.25): the colour keeps its red and loses three quarters of the others, whatever
            // the coverage.
            CHECK(with.r > 0.3f);
            CHECK(with.g < with.r * 0.35f);
            CHECK(with.b < with.r * 0.35f);
            // No material: white, so the material did not leak into the next (or the previous) component.
            CHECK(without.r > 0.3f);
            CHECK(without.g > without.r * 0.9f);
            CHECK(without.b > without.r * 0.9f);
        }
        CHECK(g.renderer.stats().materials == 1);
        CHECK(g.renderer.stats().materialFallbacks.empty());
        // materialParams reach the shader of this kind too.
        const Image green =
            two_visuals(g, kind, kTint, false, Json::object({{"tint", Json::array({0.0, 1.0, 0.0, 1.0})}}));
        const Color gc = brightest(green, 0, 160);
        CHECK(gc.g > 0.3f);
        CHECK(gc.r < gc.g * 0.15f);
        CHECK(gc.b < gc.g * 0.15f);
    }
    CHECK(log.messages().empty());
}

TEST_CASE("emitter materials: a material that does not build draws every emitter magenta and counts as one fallback") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    REQUIRE(fs::write_text(
                "materials/broken.material.json",
                R"({"format": "factoria.material/1", "kind": "sprite", "shader": "shaders/broken.fragment.glsl"})")
                .ok());
    g.renderer.set_shader_compiler([](const std::string&, const std::string&) -> Result<Json> {
        return make_error("shaders/broken.fragment.glsl:3:5: error: 'colour' : no such field", "did you mean color?");
    });
    ProblemLog log;
    for (const Kind kind : kKinds) {
        INFO(kind_name(kind));
        const Image img = two_visuals(g, kind, "materials/broken.material.json");
        const Color bad = brightest(img, 0, 160), fine = brightest(img, 160, 320);
        CHECK(bad.r > 0.3f);
        CHECK(bad.g < bad.r * 0.15f);  // magenta: red and blue, no green
        CHECK(bad.b > bad.r * 0.85f);
        CHECK(fine.g > fine.r * 0.9f);  // the one without a material is white
        REQUIRE(g.renderer.stats().materialFallbacks.size() == 1);
        CHECK(g.renderer.stats().materialFallbacks[0] == "materials/broken.material.json");
        CHECK(g.renderer.stats().materials == 0);
    }
    CHECK(log.count("broken.fragment.glsl:3:5") == 1);
}

TEST_CASE("emitter materials: a tilemap's material covers every tile and a particle's every particle, in one batch") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // A bigger map and a burst of particles are one material each: the calls are the same as for one tile or one
    // particle.
    auto calls = [&](int tiles, int particles) {
        World w;
        camera2d(w);
        Entity e = emitter(w, Kind::Tiles, 160, kTint);
        set_tilemap_grid(*w.get<Tilemap>(e), tiles, tiles, std::vector<int>(std::size_t(tiles * tiles), 0));
        Entity p = emitter(w, Kind::Particles, 160, kTint);
        w.get<ParticleEmitter>(p)->burst = particles;
        g.render(w, 1.0f / 60.0f);
        return g.renderer.stats().drawCalls;
    };
    CHECK(calls(8, 40) == calls(1, 1));
    CHECK(g.renderer.stats().materials == 1);
}

TEST_CASE(
    "emitter materials: a lookup is made once per distinct material and values in a frame, not once per component") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const Json green = Json::object({{"tint", Json::array({0.0, 1.0, 0.0, 1.0})}});
    auto resolves = [&](int sprites, bool twoValues, bool shapesToo) {
        World w;
        camera2d(w);
        for (int i = 0; i < sprites; ++i) {
            Entity e = sprite(w, {float(i % 10) * 20.0f - 90.0f, float(i / 10) * 20.0f - 40.0f, 0}, kTint, {10, 10});
            if (twoValues && i % 2 == 1) w.get<Sprite>(e)->materialParams = green;
        }
        if (shapesToo)
            for (int i = 0; i < sprites; ++i) emitter(w, Kind::Shape, 160, kTint);
        g.render(w);
        return g.renderer.stats().materialResolves;
    };
    CHECK(resolves(1, false, false) == 1);
    CHECK(resolves(40, false, false) == 1);  // forty sprites with the same material and no params
    CHECK(resolves(40, false, true) == 1);   // and forty Shape2D with it: the same values, the same answer
    CHECK(resolves(40, true, false) == 2);   // two sets of values: two lookups
    CHECK(g.renderer.stats().to_json()["materialResolves"] == 2);
    CHECK(resolves(40, false, false) == 1);  // a new frame asks again, once
}

TEST_CASE("sprite materials: more than 16 distinct sets of params still cost one lookup each, however many sprites use "
          "them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](int sets, int sprites) {
        World w;
        camera2d(w);
        for (int i = 0; i < sprites; ++i) {
            Entity e = sprite(w, {float(i % 12) * 20.0f - 110.0f, float(i / 12) * 20.0f - 70.0f, 0}, kTint, {10, 10});
            w.get<Sprite>(e)->materialParams =
                Json::object({{"tint", Json::array({float(i % sets) / float(sets), 0.5, 0.5, 1.0})}});
        }
        return g.render(w);
    };
    frame(40, 120);  // 40 distinct sets (more than the 16 a path used to remember), three sprites each
    CHECK(g.renderer.stats().materialResolves == 40);
    frame(3, 120);
    CHECK(g.renderer.stats().materialResolves == 3);
    CHECK(g.renderer.stats().materials == 1);
}

TEST_CASE("sprite materials: a capture_world between two frames changes neither the picture nor the lookups of the "
          "next one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    camera2d(w);
    Entity e = sprite(w, {0, 0, 0}, kTint, {80, 60});
    w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
    w.get<Sprite>(e)->materialParams = Json::object({{"tint", Json::array({0.0, 1.0, 0.0, 1.0})}});
    const Image before = g.render(w);
    const int resolves = g.renderer.stats().materialResolves;
    REQUIRE(resolves >= 1);
    // The component changes after the frame: the capture must look it up again, not read the frame's answers.
    w.get<Sprite>(e)->materialParams = Json::object({{"tint", Json::array({0.0, 0.0, 1.0, 1.0})}});
    Renderer::WorldCapture spec;
    spec.rect = Rect{-40, -30, 80, 60};
    Image shot;
    std::string err;
    REQUIRE_MESSAGE(g.renderer.capture_world(w, spec, shot, &err), err);
    near(shot.pixel(shot.width / 2, shot.height / 2), 0.0f, 0.0f, 1.0f);
    CHECK(g.renderer.stats().materialResolves == resolves);  // the capture does not change the frame's numbers
    w.get<Sprite>(e)->materialParams = Json::object({{"tint", Json::array({0.0, 1.0, 0.0, 1.0})}});
    const Image after = g.render(w);
    CHECK(g.renderer.stats().materialResolves == resolves);
    CHECK(diff_images(before, after, 1.0f / 255.0f).maxError <= 1.0 / 255.0);
}

TEST_CASE("sprite materials: a hot reload drops the frame's answers, so the next lookup sees the rebuilt material") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const std::string dialect = g.renderer.shader_dialect();
    REQUIRE(fs::write_text("materials/reload.material.json",
                           R"({"format": "factoria.material/1", "kind": "sprite", "shader": "shaders/reload.txt",
                               "params": {"tint": {"type": "color", "default": [1.0, 0.25, 0.25, 1.0], "doc": "Tint."}}})")
                .ok());
    g.renderer.set_shader_compiler([dialect](const std::string&, const std::string&) -> Result<Json> {
        auto snippet = fs::read_text("shaders/reload.txt");
        if (!snippet.ok()) return snippet.error();
        return load_json_file("materials/" + *snippet + ".material.json." + dialect + ".shader");
    });
    auto frame = [&]() {
        World w;
        camera2d(w);
        Entity e = sprite(w, {0, 0, 0}, "materials/reload.material.json");
        w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
        const Image img = g.render(w);
        return std::pair{img, g.renderer.stats().materialResolves};
    };
    REQUIRE(fs::write_text("shaders/reload.txt", "sprite_tint").ok());
    const auto tinted = frame();
    near(tinted.first.pixel(160, 90), 1.0f, 0.25f, 0.25f);
    CHECK(tinted.second == 1);
    REQUIRE(fs::write_text("shaders/reload.txt", "sprite_empty").ok());
    g.renderer.reload_asset("shaders/reload.txt");
    const auto plain = frame();
    near(plain.first.pixel(160, 90), 1.0f, 1.0f, 1.0f);
    CHECK(plain.second == 1);  // looked up again after the reload, not answered from the frame before
}

TEST_CASE("sprite materials: in a split-screen camera screen_uv and fa_target still count the whole target") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    Entity cam = make(w, "cam");
    auto& c = w.add<Camera>(cam);
    c.clearColor = Color::black();
    c.viewport = Rect{0.5f, 0, 0.5f, 1};  // the right half of the image
    Entity e = sprite(w, {0, 0, 0}, kCut, {300, 160});
    w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
    const Image img = g.render(w);
    // cut = 0.5 of the whole target is the camera's own left edge: nothing of the sprite is cut. Counted from the
    // camera's rectangle, the left half of the sprite would be gone.
    CHECK(img.pixel(180, 90).r > 0.2f);
    CHECK(img.pixel(300, 90).r > 0.2f);
    near(img.pixel(80, 90), 0, 0, 0);  // outside the camera's rectangle
}

TEST_CASE(
    "emitter materials: stats.materials counts a material once per frame, however many passes and groups draw it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    camera2d(w);
    sprite(w, {-60, 0, 0}, kTint);
    Entity hud = sprite(w, {0, 0, 0}, kTint);  // the screen group is drawn apart from the world group
    w.get<Sprite>(hud)->space = RenderSpace::Screen;
    g.render(w);
    CHECK(g.renderer.stats().materials == 1);
    sprite(w, {60, 0, 0}, kEmpty);
    g.render(w);
    CHECK(g.renderer.stats().materials == 2);
}

TEST_CASE("emitter materials: the fading trail of an emitter with no live particle keeps the emitter's material") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    camera2d(w);
    Entity e = emitter(w, Kind::Particles, 0, kTint);  // moved below
    {
        auto& p = *w.get<ParticleEmitter>(e);
        p.emitting = true;
        p.burst = 0;
        p.rate = 0;  // no particle is ever born: only the emitter's own path is drawn
        p.worldSpace = true;
        p.trail = ParticleTrail::Emitter;
        p.trailTime = 2.0f;
        p.trailWidth = 24.0f;
    }
    Image img;
    for (int i = 0; i < 40; ++i) {
        w.get<Transform>(e)->position = Vec3{-60.0f + float(i) * 3.0f, 0, 0};
        img = g.render(w, 1.0f / 60.0f);
    }
    w.get<ParticleEmitter>(e)->emitting = false;  // the trail alone is left and fades
    for (int i = 0; i < 3; ++i) img = g.render(w, 1.0f / 60.0f);
    const Color c = brightest(img, 0, 320);
    // The tint is (1, 0.25, 0.25): without the material the ribbon would be white.
    CHECK(c.r > 0.3f);
    CHECK(c.g < c.r * 0.35f);
    CHECK(c.b < c.r * 0.35f);
    CHECK(g.renderer.stats().materials == 1);
}

TEST_CASE("emitter materials: a material whose params name the target a camera draws into samples the checker for that "
          "camera "
          "only") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    camera2d(w);
    {
        Entity cam = make(w, "cam-X", {1000, 0, 0});
        auto& c = w.add<Camera>(cam);
        c.renderTarget = "X";
        c.renderTargetSize = Vec2{64, 32};
        c.orthoSize = 16;
        c.clearColor = Color{0, 0, 1, 1};
    }
    const Json params = Json::object({{"mask", "target:X"}});
    // The same material and params in the main camera's view and in X's own view: the main camera shows X's picture,
    // X's camera gets the checker (it cannot sample the image it writes).
    Entity inMain = sprite(w, {-80, 0, 0}, kMask, {32, 32});
    w.get<Sprite>(inMain)->color = Color::white();
    w.get<Sprite>(inMain)->materialParams = params;
    Entity inX = sprite(w, {1000, 0, 0}, kMask, {16, 16});
    w.get<Sprite>(inX)->color = Color::white();
    w.get<Sprite>(inX)->materialParams = params;
    Entity shows = sprite(w, {80, 0, 0}, "", {64, 32});  // X's picture, whole
    w.get<Sprite>(shows)->texture = "target:X";
    w.get<Sprite>(shows)->color = Color::white();
    Image img;
    for (int i = 0; i < 2; ++i) img = g.render(w, 1.0f / 60.0f);
    // The main camera: the corner of X's picture, its clear colour (blue).
    INFO("main camera");
    near(img.pixel(-80 + 160, 90), 0, 0, 1, 0.05f);
    // X's camera: the missing-texture checker (its first texel is not blue), in the middle of X's picture, which the
    // main camera shows at the centre of the sprite that shows X.
    INFO("X's camera");
    const Color mid = img.pixel(80 + 160, 90);
    near(mid, 1, 0, 1);  // the magenta of the checker's first texel
}

// ---------------------------------------------------------------------------------------------------------------------------------
// Per-sprite values (M72.1): instanced params travel with every quad, so sprites of one material keep one batch.
// ---------------------------------------------------------------------------------------------------------------------------------
namespace {

constexpr const char* kInst = "materials/sprite_inst.material.json";
constexpr const char* kVtex = "materials/sprite_vtex.material.json";
constexpr const char* kLife = "materials/sprite_life.material.json";

Json color_json(float r, float g, float b) { return Json::array({double(r), double(g), double(b), 1.0}); }

}  // namespace

TEST_CASE(
    "sprite instances: 100 sprites with 100 different instanced values draw as one batch with their own colours") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ProblemLog log;
    auto frame = [&](int count, bool distinct) {
        World w;
        camera2d(w);
        for (int i = 0; i < count; ++i) {
            const int col = i % 10, row = i / 10;
            Entity e = sprite(w, {-135.0f + 30.0f * float(col), 72.0f - 16.0f * float(row), 0}, kInst, {20, 10});
            w.get<Sprite>(e)->color = Color::white();
            if (distinct)
                w.get<Sprite>(e)->materialParams =
                    Json::object({{"tint", color_json(float(col) / 9.0f, float(row) / 9.0f, 1.0f - float(i) / 99.0f)}});
        }
        return g.render(w);
    };
    frame(1, false);
    const int oneSprite = g.renderer.stats().drawCalls;
    const Image img = frame(100, true);
    CHECK(g.renderer.stats().drawCalls == oneSprite);
    CHECK(g.renderer.stats().materials == 1);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    for (int i = 0; i < 100; ++i) {
        const int col = i % 10, row = i / 10;
        INFO("sprite " << i);
        const Color c = img.pixel(160 + (-135 + 30 * col), 90 - (72 - 16 * row));
        near(c, float(col) / 9.0f, float(row) / 9.0f, 1.0f - float(i) / 99.0f, 0.03f);
    }
    CHECK(log.messages().empty());
    // The same material without the override reads the param's default.
    const Image def = frame(2, false);
    near(def.pixel(160 - 135, 90 - 72), 1.0f, 1.0f, 1.0f, 0.03f);
}

TEST_CASE("sprite instances: a non-instanced param still splits the batch, an instanced one does not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const std::vector<Json>& params) {
        World w;
        camera2d(w);
        float x = -105.0f;
        for (const Json& p : params) {
            Entity e = sprite(w, {x, 0, 0}, kInst, {40, 40});
            w.get<Sprite>(e)->color = Color::white();
            w.get<Sprite>(e)->materialParams = p;
            x += 70.0f;
        }
        const Image img = g.render(w);
        return std::make_pair(g.renderer.stats().drawCalls, img);
    };
    const Json a = Json::object({{"tint", color_json(1, 0, 0)}});
    const Json b = Json::object({{"tint", color_json(0, 1, 0)}, {"shift", 5.0}});
    const Json boost2 = Json::object({{"tint", color_json(1, 1, 1)}, {"boost", 0.5}});
    const int one = frame({a, a, a, a}).first;
    CHECK(frame({a, b, a, b}).first == one);
    CHECK(frame({a, a, boost2, boost2}).first == one + 1);
    const auto split = frame({a, boost2, a, boost2});
    CHECK(split.first == one + 3);
    // boost is per draw: 0.5 halves the white of the second sprite, the first keeps its red.
    near(split.second.pixel(160 - 105, 90), 1.0f, 0.0f, 0.0f, 0.03f);
    near(split.second.pixel(160 - 35, 90), 0.5f, 0.5f, 0.5f, 0.03f);
}

TEST_CASE("sprite instances: vertex() reads the instanced value of its sprite, and a texture in vertex() is sampled") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    {  // shift moves the four corners of one sprite and not its neighbour's
        World w;
        camera2d(w);
        for (const float shift : {0.0f, 30.0f}) {
            Entity e = sprite(w, {shift > 0 ? 60.0f : -60.0f, 0, 0}, kInst, {40, 40});
            w.get<Sprite>(e)->color = Color::white();
            w.get<Sprite>(e)->materialParams = Json::object({{"tint", color_json(0, 1, 0)}, {"shift", double(shift)}});
        }
        const Image img = g.render(w);
        near(img.pixel(160 - 60, 90), 0, 1, 0, 0.03f);  // unshifted: x in [-80, -40]
        near(img.pixel(160 - 30, 90), 0, 0, 0, 0.03f);  // right of it nothing
        near(img.pixel(160 + 90, 90), 0, 1, 0, 0.03f);  // shifted: x in [70, 110]
        near(img.pixel(160 + 55, 90), 0, 0, 0, 0.03f);  // where it would be without the shift (40 to 80), up to 70
        CHECK(g.renderer.stats().drawCalls >= 1);
    }
    {  // a texture read in vertex(): the white texel at (0.4, 0.05) of the checker moves the sprite 40 units to the right
        World w;
        camera2d(w);
        Entity moved = sprite(w, {-100, 0, 0}, kVtex, {40, 40});
        w.get<Sprite>(moved)->color = Color::white();
        const Image img = g.render(w);
        near(img.pixel(160 - 60, 90), 1, 1, 1, 0.03f);   // shifted: x in [-80, -40]
        near(img.pixel(160 - 100, 90), 0, 0, 0, 0.03f);  // where it would be without the vertex texture
        near(img.pixel(160 - 85, 90), 0, 0, 0, 0.03f);
    }
}

TEST_CASE("sprite instances: Shape2D, Tilemap, Text and particles pass their materialParams as instanced values") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ProblemLog log;
    for (const Kind kind : kKinds) {
        INFO(kind_name(kind));
        World w;
        camera2d(w);
        emitter(w, kind, 60, kInst, Json::object({{"tint", color_json(0, 1, 0)}}));
        emitter(w, kind, 160, kInst, Json::object({{"tint", color_json(1, 0, 0)}}));
        emitter(w, kind, 260, kInst, Json::object({{"tint", color_json(0, 0, 1)}}));
        Image img;
        for (int i = 0; i < 2; ++i) img = g.render(w, 1.0f / 60.0f);
        const int calls = g.renderer.stats().drawCalls;
        const Color l = brightest(img, 0, 110), m = brightest(img, 110, 210), r = brightest(img, 210, 320);
        CHECK(l.g > 0.3f);
        CHECK(l.r < l.g * 0.15f);
        CHECK(l.b < l.g * 0.15f);
        CHECK(m.r > 0.3f);
        CHECK(m.g < m.r * 0.15f);
        CHECK(m.b < m.r * 0.15f);
        CHECK(r.b > 0.3f);
        CHECK(r.r < r.b * 0.15f);
        CHECK(r.g < r.b * 0.15f);
        // Three values, one material: no more draws than for one value.
        World one;
        camera2d(one);
        emitter(one, kind, 160, kInst, Json::object({{"tint", color_json(1, 0, 0)}}));
        for (int i = 0; i < 2; ++i) g.render(one, 1.0f / 60.0f);
        CHECK(calls == g.renderer.stats().drawCalls);
    }
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(log.messages().empty());
}

TEST_CASE("sprite instances: QuadInput.life is how far a particle is through its life and 0 elsewhere") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    camera2d(w);
    Entity p = emitter(w, Kind::Particles, 100, kLife);
    w.get<ParticleEmitter>(p)->lifetime = 2.0f;
    emitter(w, Kind::Shape, 220, kLife);
    const Image first = g.render(w, 0.25f);
    const Image later = g.render(w, 0.5f);
    const float a = brightest(first, 0, 160).r;
    const float b = brightest(later, 0, 160).r;
    CHECK(a < b);
    CHECK(b > 0.1f);
    CHECK(b < 0.7f);
    CHECK(brightest(later, 160, 320).r < 0.02f);  // a shape has no life
}

// ---- Assets::sprite_material / post_material, called directly (POL-R2b P10..P13) ----

TEST_CASE("material lookup: the same path asked as a sprite and as a post material keeps two answers") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    ProblemLog log;
    assets.begin_material_frame();
    const Json none;
    const render::MaterialRef asSprite = assets.sprite_material(kTint, none);
    REQUIRE(asSprite.use != nullptr);
    CHECK_FALSE(asSprite.use->error);
    // A sprite material asked for a custom post pass is the error answer: it must not be the sprite's cached one.
    const render::MaterialRef asPost = assets.post_material(kTint, none);
    REQUIRE(asPost.use != nullptr);
    CHECK(asPost.use->error);
    CHECK(asPost.use != asSprite.use);
    CHECK(assets.material_resolves() == 2);
    // Asked again in the same frame, each kind is answered from its own cache: no new lookup, the same answers.
    CHECK(assets.sprite_material(kTint, none).use == asSprite.use);
    CHECK(assets.post_material(kTint, none).use == asPost.use);
    CHECK(assets.material_resolves() == 2);
    // The same with values (the by-pointer and the by-value tables).
    const Json green = Json::object({{"tint", Json::array({0.0, 1.0, 0.0, 1.0})}});
    const render::MaterialRef spriteGreen = assets.sprite_material(kTint, green);
    const render::MaterialRef postGreen = assets.post_material(kTint, green);
    CHECK_FALSE(spriteGreen.use->error);
    CHECK(postGreen.use->error);
    CHECK(assets.material_resolves() == 4);
    CHECK(assets.sprite_material(kTint, green).use == spriteGreen.use);
    CHECK(assets.post_material(kTint, green).use == postGreen.use);
    CHECK(assets.material_resolves() == 4);
    CHECK(log.count("needs a \"post\" material") == 1);  // the wrong kind says so once
    assets.clear();
}

TEST_CASE("material lookup: params with no entry are one set whether they are null, {} or [], and cost one lookup") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    assets.begin_material_frame();
    const Json nothing, emptyObject = Json::object(), emptyArray = Json::array();
    const render::MaterialRef a = assets.sprite_material(kTint, nothing);
    CHECK(assets.sprite_material(kTint, emptyObject).use == a.use);
    CHECK(assets.sprite_material(kTint, emptyArray).use == a.use);
    CHECK(assets.sprite_material(kTint, nothing).use == a.use);
    CHECK(assets.material_resolves() == 1);
    assets.clear();
}

TEST_CASE(
    "material lookup: a param that changes every frame (Water2D.material) keeps a handful of uses, not one per frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    // Every frame the water's tint is a new value, so every frame interns a new use of the material: the uses no item asked for in the
    // last frames are dropped by begin_material_frame, so 300 frames never leave more than a few.
    std::size_t most = 0;
    for (int frame = 0; frame < 300; ++frame) {
        assets.begin_material_frame();
        const double v = double(frame % 97) / 97.0 + double(frame) * 1e-4;
        const Json p = Json::object({{"tint", Json::array({v, 0.5, 0.25, 1.0})}});
        const render::MaterialRef ref = assets.sprite_material_once(kTint, p);
        REQUIRE(ref.use != nullptr);
        CHECK_FALSE(ref.use->error);
        const render::MaterialAsset* m = assets.material(kTint);
        REQUIRE(m != nullptr);
        most = std::max(most, m->uses.size());
    }
    // Exact: begin_material_frame keeps a use for kUseKeepFrames (2) frames without a request, so after this frame's own request the
    // uses of the last two frames and this one are alive: kUseKeepFrames + 1 = 3. Without the drop it would reach 300.
    CHECK(most <= 3);
    assets.clear();
}

TEST_CASE(
    "material lookup: two spellings of the same values in another key order are two lookups of one material use") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    assets.begin_material_frame();
    // Json keeps the order of its keys, and the per-frame answers compare and hash the values as written, so these
    // differ.
    const Json ab = Json::object({{"shift", 1.0}, {"boost", 2.0}});
    const Json ba = Json::object({{"boost", 2.0}, {"shift", 1.0}});
    const render::MaterialRef first = assets.sprite_material("materials/sprite_inst.material.json", ab);
    const render::MaterialRef second = assets.sprite_material("materials/sprite_inst.material.json", ba);
    REQUIRE(first.use != nullptr);
    CHECK(assets.material_resolves() == 2);
    // But the values are packed by param name, so they are one material use (one batch).
    CHECK(first.use == second.use);
    assets.clear();
}

TEST_CASE(
    "material lookup: params written to while the frame is drawn are read with their new values, with one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    ProblemLog log;
    assets.begin_material_frame();
    Json params = Json::object({{"tint", Json::array({1.0, 0.0, 0.0, 1.0})}});
    const render::MaterialRef red = assets.sprite_material(kTint, params);
    REQUIRE(red.use != nullptr);
    params["tint"] = Json::array({0.0, 0.0, 1.0, 1.0});  // the same component, written to after it was resolved
    const render::MaterialRef blue = assets.sprite_material(kTint, params);
    CHECK(blue.use != red.use);
    CHECK(assets.material_resolves() == 2);
    CHECK(assets.sprite_material(kTint, params).use == blue.use);  // answered by its new values
    CHECK(assets.material_resolves() == 2);
    params["tint"] = Json::array({0.0, 1.0, 0.0, 1.0});  // written to again: still one warning
    assets.sprite_material(kTint, params);
    CHECK(log.count("materialParams of a 2D item changed") == 1);
    // After clear() (the table is rebuilt: a hot reload does the same) a later change warns again.
    assets.clear();
    assets.begin_material_frame();
    Json again = Json::object({{"tint", Json::array({1.0, 0.0, 0.0, 1.0})}});
    REQUIRE(assets.sprite_material(kTint, again).use != nullptr);
    again["tint"] = Json::array({0.0, 0.0, 1.0, 1.0});
    assets.sprite_material(kTint, again);
    CHECK(log.count("materialParams of a 2D item changed") == 2);
    assets.clear();
}

TEST_CASE("emitter materials: an emitter part of a *.vfx.json takes material and materialParams and draws with them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    VfxCacheScope vfxScope;
    const Json doc = Json::parse(R"({
        "format": "factoria.vfx/1",
        "parts": [{"type": "emitter", "name": "glow", "at": 0, "emitter": {
            "burst": 1, "rate": 0, "lifetime": 20, "lifetimeVariance": 0, "speed": 0, "speedVariance": 0, "spread": 0,
            "gravity": [0, 0, 0], "startSize": 80, "endSize": 80,
            "startColor": [1, 1, 1, 1], "endColor": [1, 1, 1, 1],
            "material": "materials/sprite_tint.material.json", "materialParams": {"tint": [0, 1, 0, 1]}}}]
    })");
    REQUIRE(fs::write_text("effects/glow.vfx.json", doc.dump(2)).ok());
    ProblemLog log;
    World w;
    camera2d(w);
    auto played = vfx_play(w, "effects/glow.vfx.json");
    REQUIRE(played.ok());
    update_vfx(w, 0.05f, VfxHost{});
    Entity glow = kNullEntity;
    for (Entity c : w.children(*played))
        if (w.get<ParticleEmitter>(c)) glow = c;
    REQUIRE_FALSE(glow.is_null());
    const ParticleEmitter* pe = w.get<ParticleEmitter>(glow);
    CHECK(pe->material == "materials/sprite_tint.material.json");
    REQUIRE(pe->materialParams.is_object());
    CHECK(pe->materialParams.contains("tint"));
    const Image img = g.render(w, 0.05f);
    const Color c = brightest(img, 0, 320);
    CHECK(c.g > 0.3f);  // the green tint of the params, not the default (1, 0.25, 0.25) and not white
    CHECK(c.r < c.g * 0.15f);
    CHECK(c.b < c.g * 0.15f);
    CHECK(g.renderer.stats().materials == 1);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(log.messages().empty());
}

// ---- SpriteFx (M105): the built-in stackable effects ----

namespace {

// A sprite of 60x40 at the middle of the 320x180 target (pixels x 130..190, y 70..110), colour (0.8, 0.7, 0.9), with the SpriteFx `setup`
// sets, and the frame it draws.
template <class F>
Image fx_frame(Gfx& g, F&& setup, const char* material = "", Vec2 size = {60, 40}) {
    World w;
    camera2d(w);
    Entity e = sprite(w, {0, 0, 0}, material, size);
    setup(w.add<SpriteFx>(e));
    return g.render(w);
}

int count_lit(const Image& img, int x0, int y0, int x1, int y1) {  // the pixels of the box that are not black
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const Color c = img.pixel(x, y);
            if (c.r + c.g + c.b > 0.15f) ++n;
        }
    return n;
}

}  // namespace

TEST_CASE("SpriteFx: an outline is drawn around the silhouette, as wide as asked and no further") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image img = fx_frame(g, [](SpriteFx& fx) {
        fx.outlineWidth = 4.0f;
        fx.outlineColor = Color{1, 0, 0, 1};
    });
    near(img.pixel(160, 90), 0.8f, 0.7f, 0.9f);  // the picture itself is untouched
    near(img.pixel(128, 90), 1, 0, 0);           // left of the sprite
    near(img.pixel(192, 90), 1, 0, 0);           // right
    near(img.pixel(160, 68), 1, 0, 0);           // above
    near(img.pixel(160, 112), 1, 0, 0);          // below
    near(img.pixel(120, 90), 0, 0, 0);           // past the width: nothing
    near(img.pixel(160, 60), 0, 0, 0);
}

TEST_CASE("SpriteFx: an inner outline lines the inside of the edge") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image img = fx_frame(g, [](SpriteFx& fx) {
        fx.innerOutlineWidth = 3.0f;
        fx.innerOutlineColor = Color{0, 0, 1, 1};
    });
    near(img.pixel(160, 90), 0.8f, 0.7f, 0.9f);
    near(img.pixel(131, 90), 0, 0, 1);  // the first pixel inside the left edge
    near(img.pixel(160, 71), 0, 0, 1);  // inside the top edge
    near(img.pixel(120, 90), 0, 0, 0);  // nothing outside
}

TEST_CASE("SpriteFx: the hit flash mixes the colour towards the flash colour and keeps the alpha") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image full = fx_frame(g, [](SpriteFx& fx) { fx.flashAmount = 1.0f; });
    near(full.pixel(160, 90), 1, 1, 1);
    near(full.pixel(100, 90), 0, 0, 0);  // the flash does not grow the sprite
    const Image half = fx_frame(g, [](SpriteFx& fx) {
        fx.flashAmount = 0.5f;
        fx.flashColor = Color{1, 0, 0, 1};
    });
    near(half.pixel(160, 90), 0.9f, 0.35f, 0.45f);
}

TEST_CASE("SpriteFx: a shine band sweeps across the picture with its progress") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto frame = [&](float progress) {
        return fx_frame(g, [&](SpriteFx& fx) {
            fx.shineProgress = progress;
            fx.shineAngle = 0.0f;
            fx.shineWidth = 0.4f;
            fx.shineColor = Color{1, 1, 1, 1};
        });
    };
    const Image mid = frame(0.5f);
    near(mid.pixel(160, 90), 1, 1, 1);           // the band is over the middle
    near(mid.pixel(135, 90), 0.8f, 0.7f, 0.9f);  // and not over the left side
    const Image left = frame(0.2f);
    CHECK(left.pixel(160, 90).r < 0.9f);                 // the band moved away from the middle
    CHECK(left.pixel(134, 90).g > 0.95f);                // and is over the left
    near(frame(0.0f).pixel(160, 90), 0.8f, 0.7f, 0.9f);  // at 0 the effect is off
    near(frame(1.0f).pixel(160, 90), 0.8f, 0.7f, 0.9f);
}

TEST_CASE("SpriteFx: a glow lights the surroundings under the picture and fades with the distance") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image img = fx_frame(g, [](SpriteFx& fx) {
        fx.glowAmount = 1.0f;
        fx.glowRadius = 8.0f;
        fx.glowColor = Color{0, 1, 0, 1};
    });
    near(img.pixel(160, 90), 0.8f, 0.7f, 0.9f);
    const Color near_edge = img.pixel(128, 90), far_edge = img.pixel(124, 90);
    CHECK(near_edge.g > 0.3f);
    CHECK(near_edge.r < 0.05f);
    CHECK(far_edge.g < near_edge.g);
    CHECK(far_edge.g > 0.0f);
    near(img.pixel(100, 90), 0, 0, 0);
}

TEST_CASE("SpriteFx: a drop shadow is the silhouette moved by its offset, under the picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image img = fx_frame(g, [](SpriteFx& fx) {
        fx.shadowColor = Color{1, 0, 0, 1};
        fx.shadowOffset = Vec2{10, -10};  // right and down
        fx.shadowSoftness = 0.0f;
    });
    near(img.pixel(160, 90), 0.8f, 0.7f, 0.9f);
    near(img.pixel(195, 115), 1, 0, 0);          // past the corner of the picture, inside the moved copy
    near(img.pixel(135, 75), 0.8f, 0.7f, 0.9f);  // the picture covers the shadow
    near(img.pixel(135, 115), 0, 0, 0);          // below the left part: outside the copy
    near(img.pixel(195, 75), 0, 0, 0);
}

TEST_CASE("SpriteFx: dissolve eats the picture with a noise, deterministic, up to nothing at 1") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto frame = [&](float amount) {
        return fx_frame(g, [&](SpriteFx& fx) {
            fx.dissolveAmount = amount;
            fx.dissolveEdgeWidth = 0.1f;
            fx.dissolveEdgeColor = Color{1, 0, 0, 1};
            fx.noiseScale = 2.0f;
        });
    };
    // The effect starts at an amount above 0 without a jump: a hair of it changes no pixel (the noise is 0 on a few pixels in a hundred, and
    // the threshold starts below that).
    const Image untouched = fx_frame(g, [](SpriteFx&) {});
    CHECK(diff_images(untouched, frame(0.001f), 0.0f).maxError <= 2.0 / 255.0);
    CHECK(count_lit(frame(0.001f), 130, 70, 190, 110) == 2400);
    const Image half = frame(0.5f);
    const int alive = count_lit(half, 130, 70, 190, 110);
    CHECK(alive > 600);
    CHECK(alive < 1800);
    CHECK(count_lit(frame(1.0f), 130, 70, 190, 110) == 0);
    // The same amount twice is the same picture.
    CHECK(diff_images(half, frame(0.5f), 0.0f).maxError == 0.0);
    // The edge colour is on some pixel of the half dissolved picture.
    bool red = false;
    for (int y = 70; y < 110 && !red; ++y)
        for (int x = 130; x < 190; ++x) {
            const Color c = half.pixel(x, y);
            if (c.r > 0.9f && c.g < 0.3f && c.b < 0.3f) {
                red = true;
                break;
            }
        }
    CHECK(red);
}

TEST_CASE("SpriteFx: a burn runs across the picture along its angle and leaves a char edge") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto frame = [&](float amount) {
        return fx_frame(g, [&](SpriteFx& fx) {
            fx.burnAmount = amount;
            fx.burnAngle = 0.0f;  // the front travels towards +x
        });
    };
    CHECK(count_lit(frame(1.0f), 130, 70, 190, 110) == 0);
    const Image half = frame(0.5f);
    const int leftAlive = count_lit(half, 130, 70, 160, 110), rightAlive = count_lit(half, 160, 70, 190, 110);
    CHECK(leftAlive != rightAlive);
    CHECK(std::abs(leftAlive - rightAlive) > 400);  // one side is burnt away, the other is not (of 1200 pixels each)
    CHECK(count_lit(frame(0.001f), 130, 70, 190, 110) > 2300);
}

TEST_CASE("SpriteFx: a component with no active effect draws the picture of the sprite without one, in its batch") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto frame = [&](bool withFx) {
        World w;
        camera2d(w);
        for (int i = 0; i < 4; ++i) {
            Entity e = sprite(w, {float(i) * 50.0f - 75.0f, 0, 0}, "", {40, 40});
            if (withFx) w.add<SpriteFx>(e);  // every amount and width 0
        }
        return g.render(w);
    };
    const Image without = frame(false);
    const int callsWithout = g.renderer.stats().drawCalls;
    const Image with = frame(true);
    CHECK(g.renderer.stats().drawCalls == callsWithout);
    CHECK(diff_images(without, with, 0.0f).maxError == 0.0);
}

TEST_CASE("SpriteFx: fifty sprites with different effects are drawn in the draw calls of fifty without") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ProblemLog log;
    auto calls = [&](bool withFx) {
        World w;
        camera2d(w);
        for (int i = 0; i < 50; ++i) {
            const float x = float(i % 10) * 30.0f - 135.0f, y = float(i / 10) * 30.0f - 60.0f;
            Entity e = sprite(w, {x, y, 0}, "", {20, 20});
            if (!withFx) continue;
            SpriteFx& fx = w.add<SpriteFx>(e);
            switch (i % 5) {
                case 0: fx.outlineWidth = 1.0f + float(i % 3); break;
                case 1: fx.flashAmount = 0.1f + 0.02f * float(i); break;
                case 2:
                    fx.glowAmount = 0.5f;
                    fx.glowRadius = 3.0f;
                    break;
                case 3: fx.dissolveAmount = 0.02f * float(i); break;
                default:
                    fx.shadowColor = Color{0, 0, 0, 0.5f};
                    fx.shadowOffset = Vec2{float(i % 4), -2.0f};
                    break;
            }
        }
        const Image img = g.render(w);
        (void)img;
        return g.renderer.stats().drawCalls;
    };
    const int plain = calls(false);
    CHECK(calls(true) == plain);
    CHECK(log.messages().empty());
}

TEST_CASE("SpriteFx: the effects stack on a sprite material, which still shades the picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ProblemLog log;
    World w;
    camera2d(w);
    Entity e = sprite(w, {0, 0, 0}, kTint, {60, 40});
    w.get<Sprite>(e)->color = Color{1, 1, 1, 1};
    SpriteFx& fx = w.add<SpriteFx>(e);
    fx.outlineWidth = 3.0f;
    fx.outlineColor = Color{0, 1, 0, 1};
    const Image img = g.render(w);
    near(img.pixel(160, 90), 1.0f, 0.25f, 0.25f);  // the material's tint, as without the effect
    near(img.pixel(128, 90), 0, 1, 0);             // and the outline around it
    CHECK(g.renderer.stats().materials >= 1);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(log.messages().empty());
}

TEST_CASE("SpriteFx: a flipped sprite keeps the shadow's offset on screen and the effects are on a Tilemap's tiles") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    camera2d(w);
    Entity e = sprite(w, {0, 0, 0}, "", {60, 40});
    w.get<Sprite>(e)->flipX = true;
    w.get<Sprite>(e)->flipY = true;
    SpriteFx& fx = w.add<SpriteFx>(e);
    fx.shadowColor = Color{1, 0, 0, 1};
    fx.shadowOffset = Vec2{10, -10};
    fx.shadowSoftness = 0.0f;
    const Image img = g.render(w);
    near(img.pixel(195, 115), 1, 0, 0);
    near(img.pixel(135, 115), 0, 0, 0);

    World t;
    camera2d(t);
    Entity m = make(t, "tiles", Vec3{-24, -24, 0});
    auto& tm = t.add<Tilemap>(m);
    tm.tileSize = {16, 16};
    set_tilemap_grid(tm, 3, 3, std::vector<int>(9, 0));
    tm.color = Color::white();
    t.add<SpriteFx>(m).flashAmount = 1.0f;
    t.get<SpriteFx>(m)->flashColor = Color{1, 0, 0, 1};
    const Image tiles = g.render(t);
    const Color c = brightest(tiles, 130, 190);
    CHECK(c.r > 0.9f);
    CHECK(c.g < 0.1f);
    CHECK(c.b < 0.1f);
}

// ---- SpriteFx part 2: distortions, recolours and fills ----

namespace {

constexpr const char* kQuadrants =
    "textures/spritefx_quadrants.png";  // 8x8: red | green over blue | yellow, 4x4 texels each

// A 64x64 sprite of the quadrants texture at the middle of the target (pixels x 128..192, y 58..122, white, nearest): the quadrants'
// middle points are (144, 74) red, (176, 74) green, (144, 106) blue, (176, 106) yellow.
Entity quad_sprite(World& w) {
    Entity e = sprite(w, {0, 0, 0}, "", {64, 64});
    Sprite* s = w.get<Sprite>(e);
    s->texture = kQuadrants;
    s->color = Color::white();
    s->pixelArt = true;
    return e;
}

template <class F>
Image quad_frame(Gfx& g, F&& setup, bool reduceMotion = false, double time = 0.0) {
    World w;
    camera2d(w);
    w.feel().reduceMotionSetting = reduceMotion;
    w.advance_clock(time);
    setup(w.add<SpriteFx>(quad_sprite(w)));
    return g.render(w);
}

// The 60x40 sprite of the SpriteFx tests at `time`, with or without reduce motion.
template <class F>
Image timed_frame(Gfx& g, F&& setup, double time, bool reduceMotion = false, const char* material = "") {
    World w;
    camera2d(w);
    w.feel().reduceMotionSetting = reduceMotion;
    w.advance_clock(time);
    setup(w.add<SpriteFx>(sprite(w, {0, 0, 0}, material, {60, 40})));
    return g.render(w);
}

bool lit_px(const Color& c) { return c.r + c.g + c.b > 0.15f; }

int first_lit_y(const Image& img, int x, int y0 = 40, int y1 = 140) {  // the topmost lit pixel of a column, -1 = none
    for (int y = y0; y < y1; ++y)
        if (lit_px(img.pixel(x, y))) return y;
    return -1;
}

int first_lit_x(const Image& img, int y, int x0 = 100, int x1 = 230) {  // the leftmost lit pixel of a row, -1 = none
    for (int x = x0; x < x1; ++x)
        if (lit_px(img.pixel(x, y))) return x;
    return -1;
}

}  // namespace

TEST_CASE("SpriteFx: a colour split shifts red and blue apart and leaves a coloured fringe outside the silhouette") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image img = fx_frame(g, [](SpriteFx& fx) {
        fx.colorSplitAmount = 4.0f;
        fx.colorSplitAngle = 0.0f;  // red towards +x, blue towards -x
    });
    near(img.pixel(160, 90), 0.8f, 0.7f, 0.9f);  // the middle is untouched
    near(img.pixel(192, 90), 0.8f, 0.0f, 0.0f);  // right of the sprite: only the red copy
    near(img.pixel(128, 90), 0.0f, 0.0f, 0.9f);  // left: only the blue copy
    near(img.pixel(132, 90), 0.0f, 0.7f, 0.9f);  // inside the left edge: red has not arrived yet
    near(img.pixel(188, 90), 0.8f, 0.7f, 0.0f);  // inside the right edge: blue has gone
    near(img.pixel(160, 68), 0.0f, 0.0f, 0.0f);  // the split is along x: nothing above
    // The same amount towards the other side swaps the fringes.
    const Image back = fx_frame(g, [](SpriteFx& fx) {
        fx.colorSplitAmount = 4.0f;
        fx.colorSplitAngle = 180.0f;
    });
    near(back.pixel(192, 90), 0.0f, 0.0f, 0.9f);
    near(back.pixel(128, 90), 0.8f, 0.0f, 0.0f);
}

TEST_CASE("SpriteFx: a wave ripples the silhouette within its amplitude and grows the quad to hold it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image plain = fx_frame(g, [](SpriteFx&) {});
    const Image wave = fx_frame(g, [](SpriteFx& fx) {
        fx.waveAmplitude = Vec2{0.0f, 4.0f};
        fx.waveLength = 20.0f;
        fx.waveSpeed = 0.0f;
    });
    int lo = 1000, hi = -1000;
    for (int x = 135; x < 186; ++x) {
        const int t = first_lit_y(wave, x);
        REQUIRE(t >= 0);
        lo = std::min(lo, t);
        hi = std::max(hi, t);
        CHECK(first_lit_y(plain, x) == 70);
    }
    CHECK(hi - lo >= 6);  // the top edge moves up and down over the columns
    CHECK(lo <= 68);      // and rises above the sprite's own frame: the quad grew by the amplitude
    CHECK(lo >= 64);      // by no more than its amplitude
    CHECK(hi <= 76);
    const int total = count_lit(wave, 120, 55, 200, 125);
    CHECK(std::abs(total - 2400) < 300);  // a ripple keeps the area, about
}

TEST_CASE("SpriteFx: a wave moves with the clock, and with reduce motion it stands at the pose of time 0") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto setup = [](SpriteFx& fx) {
        fx.waveAmplitude = Vec2{0.0f, 4.0f};
        fx.waveLength = 20.0f;
        fx.waveSpeed = 1.0f;
    };
    const Image t0 = timed_frame(g, setup, 0.0);
    const Image t1 = timed_frame(g, setup, 0.25);
    CHECK(diff_images(t0, t1, 2.0f / 255.0f).meanError > 0.002);
    CHECK(diff_images(t1, timed_frame(g, setup, 0.25), 0.0f).maxError ==
          0.0);  // the same time twice is the same picture
    const Image r0 = timed_frame(g, setup, 0.0, true);
    const Image r1 = timed_frame(g, setup, 0.25, true);
    CHECK(diff_images(r0, r1, 0.0f).maxError == 0.0);
    CHECK(diff_images(r0, t0, 0.0f).maxError == 0.0);  // frozen at the pose the clock has at 0
}

TEST_CASE(
    "SpriteFx: Renderer::set_fx_clock moves the effects of a world whose clock stands still (the editor's edit view)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto setup = [](SpriteFx& fx) {
        fx.waveAmplitude = Vec2{0.0f, 4.0f};
        fx.waveLength = 20.0f;
        fx.waveSpeed = 1.0f;
    };
    // The world clock is 0 in every frame: only the renderer's own fx clock differs between them.
    g.renderer.set_fx_clock(0.0);
    const Image c0 = timed_frame(g, setup, 0.0);
    g.renderer.set_fx_clock(0.25);
    const Image c1 = timed_frame(g, setup, 0.0);
    g.renderer.set_fx_clock(0.25);
    const Image c1b = timed_frame(g, setup, 0.0);
    CHECK(diff_images(c0, c1, 2.0f / 255.0f).meanError > 0.002);  // the effect moved with the fx clock
    CHECK(diff_images(c1, c1b, 0.0f).maxError == 0.0);            // the same fx clock twice is the same picture
    // Off (the default, and what a negative value means): the world's clock again, so two frames of a still world are equal.
    g.renderer.set_fx_clock(-1.0);
    CHECK(g.renderer.fx_clock() < 0.0);
    const Image o0 = timed_frame(g, setup, 0.0);
    const Image o1 = timed_frame(g, setup, 0.0);
    CHECK(diff_images(o0, o1, 0.0f).maxError == 0.0);
    CHECK(diff_images(o0, c0, 0.0f).maxError == 0.0);  // fx clock 0 is the world clock 0
    // The world clock still drives the effect when no fx clock is set.
    CHECK(diff_images(o0, timed_frame(g, setup, 0.25), 2.0f / 255.0f).meanError > 0.002);
}

TEST_CASE("SpriteFx: a wobble squashes and stretches about the middle, keeping the area") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto setup = [](SpriteFx& fx) {
        fx.wobbleAmount = 0.3f;
        fx.wobbleSpeed = 2.0f;
    };
    // The clock at an eighth of a second: sin(2 pi * 2 * 0.125) = 1, the picture is 1.3 times wider and 1 / 1.3 as tall.
    const Image img = timed_frame(g, setup, 0.125);
    int row = 0, col = 0;
    for (int x = 90; x < 230; ++x) row += lit_px(img.pixel(x, 90)) ? 1 : 0;
    for (int y = 40; y < 140; ++y) col += lit_px(img.pixel(160, y)) ? 1 : 0;
    CHECK(std::abs(row - 78) <= 3);
    CHECK(std::abs(col - 31) <= 3);
    CHECK(std::abs(count_lit(img, 80, 40, 240, 140) - 2400) < 150);
    // At the clock 0 it is the plain picture, and with reduce motion it stays so.
    const Image rest = timed_frame(g, setup, 0.0);
    CHECK(diff_images(fx_frame(g, [](SpriteFx&) {}), rest, 2.0f / 255.0f).maxError <= 2.0 / 255.0);
    CHECK(diff_images(rest, timed_frame(g, setup, 0.125, true), 2.0f / 255.0f).maxError <= 2.0 / 255.0);
}

TEST_CASE("SpriteFx: pixelate reads one texel for a whole block") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const Image plain = quad_frame(g, [](SpriteFx&) {});
    near(plain.pixel(156, 74), 1, 0, 0);  // left of the middle of the picture: the red quadrant
    near(plain.pixel(166, 74), 0, 1, 0);
    const Image px = quad_frame(g, [](SpriteFx& fx) { fx.pixelateSize = 3.0f; });
    // Blocks of 3 texels (24 units): the second block starts at 152, so 156 reads the texel in the middle of it, in the green quadrant.
    near(px.pixel(156, 74), 0, 1, 0);
    near(px.pixel(166, 74), 0, 1, 0);
    near(px.pixel(144, 74), 1, 0, 0);
    near(px.pixel(144, 106), 0, 0, 1);
    near(px.pixel(120, 90), 0, 0, 0);  // the picture does not grow
}

TEST_CASE("SpriteFx: a hue shift turns the texture's colours about the grey axis, before the tint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const Image img = quad_frame(g, [](SpriteFx& fx) { fx.hueShift = 120.0f; });
    near(img.pixel(144, 74), 0, 1, 0);                                                        // red -> green
    near(img.pixel(176, 74), 0, 0, 1);                                                        // green -> blue
    near(img.pixel(144, 106), 1, 0, 0);                                                       // blue -> red
    near(img.pixel(176, 106), 0, 1, 1);                                                       // yellow -> cyan
    near(quad_frame(g, [](SpriteFx& fx) { fx.hueShift = 360.0f; }).pixel(144, 74), 1, 0, 0);  // a full turn: nothing
    // The sprite's own tint is not turned: white stays white times the tint.
    const Image tinted = fx_frame(g, [](SpriteFx& fx) { fx.hueShift = 120.0f; });
    near(tinted.pixel(160, 90), 0.8f, 0.7f, 0.9f);
}

// A turn that would take a channel under zero (red by 45 or 60 degrees leaves blue negative) clamps it to zero, so the colour is always
// in range; the average of r, g and b is the one the turn keeps where nothing is clamped.
TEST_CASE("SpriteFx: a hue shift of 45 and 60 degrees clamps the channel that would be negative") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const Image sixty = quad_frame(g, [](SpriteFx& fx) { fx.hueShift = 60.0f; });
    near(sixty.pixel(144, 74), 2.0f / 3.0f, 2.0f / 3.0f, 0.0f);  // red: blue would be -1/3
    near(sixty.pixel(176, 74), 0.0f, 2.0f / 3.0f, 2.0f / 3.0f);  // green: red would be -1/3
    const Image fortyFive = quad_frame(g, [](SpriteFx& fx) { fx.hueShift = 45.0f; });
    near(fortyFive.pixel(144, 74), 0.805f, 0.506f, 0.0f);  // red: blue would be -0.31
    near(fortyFive.pixel(176, 74), 0.0f, 0.805f, 0.506f);  // green: red would be -0.31
}

TEST_CASE("SpriteFx: a palette swap changes the colours near each From, as far as its tolerance and amount say") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const Image img = quad_frame(g, [](SpriteFx& fx) {
        fx.paletteAmount = 1.0f;
        fx.paletteFrom0 = Color{1, 0, 0, 1};
        fx.paletteTo0 = Color{1, 1, 1, 1};
        fx.paletteFrom1 = Color{0, 0, 1, 1};
        fx.paletteTo1 = Color{1, 1, 0, 1};
    });
    near(img.pixel(144, 74), 1, 1, 1);   // red -> white
    near(img.pixel(144, 106), 1, 1, 0);  // blue -> yellow
    near(img.pixel(176, 74), 0, 1, 0);   // green: no pair, as it was
    near(img.pixel(176, 106), 1, 1, 0);  // yellow: no pair
    auto near_red = [&](float tolerance, float amount) {
        return quad_frame(g, [&](SpriteFx& fx) {
            fx.paletteAmount = amount;
            fx.paletteTolerance = tolerance;
            fx.paletteFrom0 = Color{0.9f, 0.1f, 0.1f, 1};  // a red 0.14 away from the texture's
            fx.paletteTo0 = Color{1, 1, 1, 1};
        });
    };
    near(near_red(0.05f, 1.0f).pixel(144, 74), 1, 0, 0);     // too far for the tolerance
    near(near_red(0.5f, 1.0f).pixel(144, 74), 1, 1, 1);      // within it
    const Color none = near_red(0.5f, 0.0f).pixel(144, 74);  // amount 0: the effect is off
    near(none, 1, 0, 0);
    const Color half = near_red(0.5f, 0.5f).pixel(144, 74);
    CHECK(half.g > 0.2f);
    CHECK(half.g < 0.9f);
    // A pair whose From has no alpha is not used.
    near(quad_frame(g,
                    [](SpriteFx& fx) {
                        fx.paletteAmount = 1.0f;
                        fx.paletteFrom0 = Color{1, 0, 0, 0};
                        fx.paletteTo0 = Color{1, 1, 1, 1};
                    })
             .pixel(144, 74),
         1, 0, 0);
}

TEST_CASE("SpriteFx: a gradient fill paints a ramp from one colour to the other along its angle") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto frame = [&](float angle, float amount) {
        return fx_frame(g, [&](SpriteFx& fx) {
            fx.gradientAmount = amount;
            fx.gradientColorA = Color{1, 0, 0, 1};
            fx.gradientColorB = Color{0, 0, 1, 1};
            fx.gradientAngle = angle;
        });
    };
    const Image across = frame(0.0f, 1.0f);  // A at the left, B at the right
    CHECK(across.pixel(135, 90).r > across.pixel(135, 90).b + 0.3f);
    CHECK(across.pixel(185, 90).b > across.pixel(185, 90).r + 0.3f);
    CHECK(std::fabs(across.pixel(160, 90).r - across.pixel(160, 90).b) < 0.12f);
    CHECK(across.pixel(160, 90).g < 0.05f);
    CHECK(across.pixel(135, 75).r > across.pixel(135, 105).r - 0.1f);  // constant along the other axis
    CHECK(across.pixel(135, 75).b < across.pixel(185, 75).b);
    const Image up = frame(90.0f, 1.0f);  // B at the top
    CHECK(up.pixel(160, 73).b > up.pixel(160, 73).r + 0.3f);
    CHECK(up.pixel(160, 107).r > up.pixel(160, 107).b + 0.3f);
    // Amount 0 is off; half of it keeps some of the picture's colour.
    near(frame(0.0f, 0.0f).pixel(135, 90), 0.8f, 0.7f, 0.9f);
    CHECK(frame(0.0f, 0.5f).pixel(135, 90).g > 0.2f);
    near(frame(0.0f, 1.0f).pixel(100, 90), 0, 0, 0);  // the fill does not grow the sprite
}

TEST_CASE("SpriteFx: a hologram draws tinted scanlines, flickers with the clock and holds still with reduce motion") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto setup = [](SpriteFx& fx) {
        fx.hologramAmount = 1.0f;
        fx.hologramColor = Color{0.35f, 0.9f, 1.0f, 1.0f};
        fx.hologramLineSize = 3.0f;
        fx.hologramFlicker = 0.0f;
        fx.hologramScroll = 0.0f;
    };
    const Image img = timed_frame(g, setup, 0.0);
    float top = 0.0f, bottom = 1.0f;
    int dark = 0, rows = 0;
    for (int y = 71; y < 109; ++y) {
        const Color c = img.pixel(160, y);
        top = std::max(top, c.g);
        bottom = std::min(bottom, c.g);
    }
    for (int y = 71; y < 109; ++y) {
        const Color c = img.pixel(160, y);
        ++rows;
        if (c.g < 0.5f * (top + bottom)) ++dark;
        CHECK(c.g > c.r);  // the tint is cyan, in the bright lines and in the dark ones
    }
    CHECK(top > 0.5f);
    CHECK(bottom < 0.6f * top);  // the dark half of each line
    CHECK(dark >= rows * 3 / 10);
    CHECK(dark <= rows * 7 / 10);
    near(img.pixel(100, 90), 0, 0, 0);
    // Flicker and scroll follow the clock; with reduce motion they are off, whatever the clock says.
    auto moving = [](SpriteFx& fx) {
        fx.hologramAmount = 1.0f;
        fx.hologramFlicker = 0.5f;
        fx.hologramScroll = 2.0f;
    };
    CHECK(diff_images(timed_frame(g, moving, 0.0), timed_frame(g, moving, 0.3), 2.0f / 255.0f).meanError > 0.002);
    const Image still = timed_frame(g, moving, 0.3, true);
    CHECK(diff_images(still, timed_frame(g, moving, 0.9, true), 0.0f).maxError == 0.0);
    auto calm = [](SpriteFx& fx) {
        fx.hologramAmount = 1.0f;
        fx.hologramFlicker = 0.0f;
        fx.hologramScroll = 0.0f;
    };
    CHECK(diff_images(still, timed_frame(g, calm, 0.3), 0.0f).maxError == 0.0);
}

TEST_CASE("SpriteFx: a glitch tears the picture in bands that jump with the clock, and is off with reduce motion") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto setup = [](SpriteFx& fx) {
        fx.glitchAmount = 1.0f;
        fx.glitchShift = 10.0f;
        fx.glitchBandHeight = 4.0f;
        fx.glitchSpeed = 10.0f;
    };
    const Image img = timed_frame(g, setup, 0.35);
    std::vector<int> edges;
    for (int y = 70; y < 110; ++y) {
        const int e = first_lit_x(img, y);
        REQUIRE(e >= 0);
        edges.push_back(e);
        CHECK(e >= 118);  // by no more than the shift (and the margin it grows by)
        CHECK(e <= 142);
    }
    std::sort(edges.begin(), edges.end());
    CHECK(edges.back() - edges.front() >= 8);  // the bands do not line up
    CHECK(edges.front() < 130);                // some of them went out of the frame to the left, into the margin
    // Another step of the clock tears elsewhere; the same time is the same picture.
    CHECK(diff_images(img, timed_frame(g, setup, 0.55), 2.0f / 255.0f).meanError > 0.002);
    CHECK(diff_images(img, timed_frame(g, setup, 0.35), 0.0f).maxError == 0.0);
    // Reduce motion draws no glitch at all.
    const Image calm = timed_frame(g, setup, 0.35, true);
    CHECK(diff_images(calm, fx_frame(g, [](SpriteFx&) {}), 2.0f / 255.0f).maxError <= 2.0 / 255.0);
}

TEST_CASE("SpriteFx: wind sways the top of a sprite and leaves its base, the lean is a steady bend") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image img = fx_frame(g, [](SpriteFx& fx) {
        fx.windLean = 10.0f;
        fx.windStrength = 0.0f;
    });
    // The bend grows with the square of the height over the base: the top row moves by about 10, the middle row by about 2.5, the base none.
    CHECK(std::abs(first_lit_x(img, 71) - 140) <= 2);
    CHECK(std::abs(first_lit_x(img, 90) - 132) <= 2);
    CHECK(std::abs(first_lit_x(img, 109) - 130) <= 1);
    near(img.pixel(197, 71), 0.8f, 0.7f,
         0.9f);  // the top reaches past the right edge, into the margin the quad grew by
    near(img.pixel(197, 109), 0, 0, 0);
    // Reduce motion keeps the lean and stills the sway.
    auto swaying = [](SpriteFx& fx) {
        fx.windStrength = 8.0f;
        fx.windSpeed = 2.0f;
    };
    CHECK(diff_images(timed_frame(g, swaying, 0.1), timed_frame(g, swaying, 0.3), 2.0f / 255.0f).meanError > 0.002);
    CHECK(diff_images(timed_frame(g, swaying, 0.1, true), timed_frame(g, swaying, 0.3, true), 0.0f).maxError == 0.0);
}

TEST_CASE("SpriteFx: the new effects stack with each other and with the first part, in one pass") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // A hue shift on the texture, an outline round the result.
    const Image img = quad_frame(g, [](SpriteFx& fx) {
        fx.hueShift = 120.0f;
        fx.outlineWidth = 3.0f;
        fx.outlineColor = Color{1, 0, 1, 1};
    });
    near(img.pixel(144, 74), 0, 1, 0);
    near(img.pixel(126, 90), 1, 0, 1);
    near(img.pixel(98, 90), 0, 0, 0);  // 3 texels of 8 units is the reach
    // A wave moves the picture, and the outline, the lights and the other effects follow it.
    const Image waved = fx_frame(g, [](SpriteFx& fx) {
        fx.waveAmplitude = Vec2{0.0f, 4.0f};
        fx.waveLength = 20.0f;
        fx.waveSpeed = 0.0f;
        fx.outlineWidth = 2.0f;
        fx.outlineColor = Color{1, 0, 0, 1};
    });
    for (int x = 136; x < 186; x += 7) {
        int top = -1;
        for (int y = 40; y < 140 && top < 0; ++y)
            if (waved.pixel(x, y).g > 0.5f) top = y;  // the first pixel of the picture itself
        REQUIRE(top > 8);
        CAPTURE(x);
        const Color ring = waved.pixel(x, top - 1);
        CHECK(ring.r > 0.7f);  // the outline lies on the rippled silhouette
        CHECK(ring.g < 0.3f);
        near(waved.pixel(x, top - 7), 0, 0, 0);
    }
    // A hologram over a colour split over a glow: all in the one frame, the batch the same as without.
    const Image all = fx_frame(g, [](SpriteFx& fx) {
        fx.hologramAmount = 0.8f;
        fx.hologramFlicker = 0.0f;
        fx.colorSplitAmount = 2.0f;
        fx.glowAmount = 1.0f;
        fx.glowRadius = 6.0f;
        fx.glowColor = Color{0, 1, 0, 1};
        fx.flashAmount = 0.2f;
    });
    CHECK(count_lit(all, 120, 60, 200, 120) > 2000);
}

TEST_CASE("SpriteFx: sprites with different new effects stay in the draw calls of sprites with none") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ProblemLog log;
    auto calls = [&](bool withFx) {
        World w;
        camera2d(w);
        w.advance_clock(0.4);
        for (int i = 0; i < 60; ++i) {
            const float x = float(i % 12) * 26.0f - 143.0f, y = float(i / 12) * 30.0f - 60.0f;
            Entity e = sprite(w, {x, y, 0}, "", {16, 16});
            if (!withFx) continue;
            SpriteFx& fx = w.add<SpriteFx>(e);
            switch (i % 10) {
                case 0: fx.glitchAmount = 0.5f; break;
                case 1: fx.colorSplitAmount = 1.0f + float(i % 3); break;
                case 2: fx.waveAmplitude = Vec2{2.0f, float(i % 4)}; break;
                case 3: fx.wobbleAmount = 0.05f * float(1 + i % 5); break;
                case 4: fx.pixelateSize = 2.0f + float(i % 3); break;
                case 5: fx.hueShift = 20.0f * float(i); break;
                case 6:
                    fx.paletteAmount = 1.0f;
                    fx.paletteFrom0 = Color{0.8f, 0.7f, 0.9f, 1.0f};
                    fx.paletteTo0 = Color{0, 1, 0, 1};
                    break;
                case 7: fx.hologramAmount = 0.1f * float(1 + i % 9); break;
                case 8: fx.gradientAmount = 0.1f * float(1 + i % 9); break;
                default: fx.windLean = 1.0f + float(i % 5); break;
            }
        }
        const Image img = g.render(w);
        (void)img;
        return g.renderer.stats().drawCalls;
    };
    const int plain = calls(false);
    CHECK(calls(true) == plain);
    CHECK(log.messages().empty());
}

namespace {

// 120 sprites of 10x10 in a grid of 20 x 6 (16 apart) around the middle, each with a row of 10 texels (3 + outline 2 + flash 1 + dissolve 2 +
// shadow 2): the table of the frame passes its first 1024 texels at the 103rd, whose row straddles the end of the first line. Even sprites
// flash red, odd ones green; the outline is blue.
void fx_grid(World& w, int count = 120) {
    for (int i = 0; i < count; ++i) {
        const float wx = -152.0f + 16.0f * float(i % 20), wy = 40.0f - 16.0f * float(i / 20);
        Entity e = sprite(w, {wx, wy, 0}, "", {10, 10});
        SpriteFx& fx = w.add<SpriteFx>(e);
        fx.flashAmount = 1.0f;
        fx.flashColor = i % 2 == 0 ? Color{1, 0, 0, 1} : Color{0, 1, 0, 1};
        fx.outlineWidth = 2.0f;
        fx.outlineColor = Color{0, 0, 1, 1};
        fx.dissolveAmount = 0.001f;  // active, and (a hair of it) changes no pixel
        fx.shadowColor = Color{0, 0, 0, 0.5f};
        fx.shadowOffset = Vec2{0, 0};
    }
}

// What sprite `i` of the grid shows at its middle: 1 red, 2 green, 0 the sprite's own colour, -1 something else.
int grid_state(const Image& img, int i) {
    const int cx = 160 - 152 + 16 * (i % 20), cy = 90 - (40 - 16 * (i / 20));
    const Color c = img.pixel(cx, cy);
    if (c.r > 0.9f && c.g < 0.15f && c.b < 0.15f) return 1;
    if (c.g > 0.9f && c.r < 0.15f && c.b < 0.15f) return 2;
    if (std::fabs(c.r - 0.8f) < 0.06f && std::fabs(c.g - 0.7f) < 0.06f && std::fabs(c.b - 0.9f) < 0.06f) return 0;
    return -1;
}

struct FxCapRestore {
    Renderer& r;
    ~FxCapRestore() { RendererTestAccess::set_palette_row_cap(r, fa::render::kPrevPaletteMaxRows); }
};

}  // namespace

TEST_CASE("SpriteFx: 120 sprites with rows past the first 1024 texels of the table each show their own effect") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ProblemLog log;
    World w;
    camera2d(w);
    fx_grid(w);
    const Image img = g.render(w);
    for (int i = 0; i < 120; ++i) {
        CAPTURE(i);
        CHECK(grid_state(img, i) == (i % 2 == 0 ? 1 : 2));
        // The outline of every one of them, just left of its edge.
        const int cx = 160 - 152 + 16 * (i % 20), cy = 90 - (40 - 16 * (i / 20));
        near(img.pixel(cx - 6, cy), 0, 0, 1, 0.1f);
    }
    CHECK(log.messages().empty());
}

TEST_CASE("SpriteFx: past the table's cap the sprites that do not fit are drawn without effects, with one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    FxCapRestore restore{g.renderer};
    RendererTestAccess::reset_sprite_fx_warning(g.renderer);
    RendererTestAccess::set_palette_row_cap(g.renderer, 1);  // the table holds one line of 1024 texels
    ProblemLog log;
    World w;
    camera2d(w);
    fx_grid(w);
    const Image img = g.render(w);
    int flashed = 0, plain = 0, other = 0;
    for (int i = 0; i < 120; ++i) {
        const int s = grid_state(img, i);
        if (s == (i % 2 == 0 ? 1 : 2))
            ++flashed;
        else if (s == 0)
            ++plain;
        else
            ++other;
    }
    CHECK(other == 0);
    CHECK(flashed >= 95);  // 102 rows of 10 texels fit in the 1023 after the empty one
    CHECK(flashed <= 110);
    CHECK(plain == 120 - flashed);
    CHECK(log.count("Too many sprites with SpriteFx") == 1);
    // Another frame of the same: the same sprites, the one warning stays one.
    const Image again = g.render(w);
    CHECK(diff_images(img, again, 0.0f).maxError == 0.0);
    CHECK(log.count("Too many sprites with SpriteFx") == 1);
    // With the cap back, all of them show their effect and there is nothing more to say.
    RendererTestAccess::set_palette_row_cap(g.renderer, fa::render::kPrevPaletteMaxRows);
    const Image full = g.render(w);
    for (int i = 0; i < 120; ++i) CHECK(grid_state(full, i) == (i % 2 == 0 ? 1 : 2));
    CHECK(log.count("Too many sprites with SpriteFx") == 1);
}

TEST_CASE("SpriteFx: two cameras each build a table of their own rows and show every effect") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ProblemLog log;
    World w;
    Entity left = make(w, "camLeft");
    {
        Camera& c = w.add<Camera>(left);
        c.clearColor = Color::black();
        c.viewport = Rect{0, 0, 0.5f, 1};
    }
    Entity right = make(w, "camRight");
    {
        Camera& c = w.add<Camera>(right);
        c.clearColor = Color::black();
        c.viewport = Rect{0.5f, 0, 0.5f, 1};
        c.depth = 1;
    }
    fx_grid(w);
    const Image img = g.render(w);
    for (const int half : {0, 1}) {
        CAPTURE(half);
        int effect = 0, ownColour = 0;
        for (int y = 0; y < 180; ++y)
            for (int x = half * 160; x < half * 160 + 160; ++x) {
                const Color c = img.pixel(x, y);
                if (std::fabs(c.r - 0.8f) < 0.05f && std::fabs(c.g - 0.7f) < 0.05f && std::fabs(c.b - 0.9f) < 0.05f)
                    ++ownColour;
                if ((c.r > 0.9f && c.g < 0.15f && c.b < 0.15f) || (c.g > 0.9f && c.r < 0.15f && c.b < 0.15f)) ++effect;
            }
        CHECK(effect > 100);
        CHECK(ownColour == 0);  // no sprite lost its row
    }
    CHECK(log.messages().empty());
}

TEST_CASE("SpriteFx: reduce motion stills every moving effect and keeps the static ones") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto setup = [](SpriteFx& fx) {
        fx.glitchAmount = 1.0f;
        fx.waveAmplitude = Vec2{0.0f, 3.0f};
        fx.waveSpeed = 3.0f;
        fx.wobbleAmount = 0.2f;
        fx.windStrength = 6.0f;
        fx.windSpeed = 2.0f;
        fx.hologramAmount = 0.7f;
        fx.hologramFlicker = 0.6f;
        fx.hologramScroll = 3.0f;
        fx.flashAmount = 0.2f;  // a static one, and it stays
    };
    const Image a = timed_frame(g, setup, 0.13, true), b = timed_frame(g, setup, 0.71, true);
    CHECK(diff_images(a, b, 0.0f).maxError == 0.0);
    CHECK(diff_images(timed_frame(g, setup, 0.13), timed_frame(g, setup, 0.71), 2.0f / 255.0f).meanError > 0.002);
    CHECK(count_lit(a, 120, 60, 200, 120) > 1500);
}
