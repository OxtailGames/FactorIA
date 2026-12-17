// M88: the counting debug views overdraw, cost and uvDensity (src/renderer_draw.cpp plan_debug_view / debug_view_pass, mesh.glsl
// debug_fs, debug_quads.glsl, prepass_view.glsl modes 8-10). The camera's meshes and quads are drawn again into an image of counts that
// the view paints over the picture. The tests read that image through RendererTestAccess::read_debug_view (a copy as floats, the red
// channel decoded to the count or to the texels per pixel, forced on with force_debug_probe):
//   - overdraw: one quad counts 1 and two stacked quads 2, for meshes and for sprites, in the float image and in the RGBA8 one of a GPU
//     that cannot blend half floats (force_debug_rgba8), where the count is capped;
//   - cost: a lit mesh under one directional light costs one more than an unlit one;
//   - uvDensity: about one texel per pixel for a texture sized to its quad, the flags of a mesh with no texture and of one with no UVs;
//   - one golden per mode (the heat map and its legend).
// The values are rounded before they are compared: an exact count on every backend, far from the rounding of either image format.
#include "test_util.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/scene/animation.h"
#include "fa/scene/card_cut.h"
#include "fa/scene/impostor.h"
#include "fa/scene/sprite_cut.h"

#include "glsl_source.h"
#include "render_internal.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

constexpr int kW = 320, kH = 180;

// A renderer of its own: the probe and the RGBA8 switch stay out of the shared one.
struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx, DebugView view, bool rgba8 = false) : g(gx) {
        RendererDesc d;
        d.designWidth = kW;
        d.designHeight = kH;
        d.sampleCount = 1;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
        if (!ok) return;
        RendererTestAccess::force_debug_probe(r, true);
        RendererTestAccess::force_debug_rgba8(r, rgba8);
        r.set_debug_view(view);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    Image draw(World& w) {
        r.begin_frame();
        r.render_world(w, 0.0f);
        r.end_frame();
        g.gpu.end_frame();
        Image img;
        std::string err;
        const bool captured = r.capture(img, &err);
        INFO("capture error: " << err);
        REQUIRE(captured);
        return img;
    }
};

struct Counts {
    std::vector<float> px;
    int w = 0, h = 0;
    const float* at(int x, int y) const { return &px[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4]; }
    long count(int x, int y) const { return std::lround(at(x, y)[0]); }
};
Counts read(Own& o) {
    Counts c;
    std::string err;
    const bool ok = RendererTestAccess::read_debug_view(o.r, c.px, c.w, c.h, &err);
    INFO("read_debug_view: " << err);
    REQUIRE(ok);
    REQUIRE(c.w == kW);
    REQUIRE(c.h == kH);
    REQUIRE(c.px.size() == std::size_t(kW) * std::size_t(kH) * 4);
    return c;
}

// A camera 10 m above the origin looking straight down (-Z turned to -Y), black behind the meshes.
void add_camera_down(World& w) {
    Entity cam = make(w, "cam", {0, 10, 0});
    w.get<Transform>(cam)->rotation = {-90.0f, 0, 0};
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60.0f;
    c.clearColor = Color{0, 0, 0, 1};
    w.settings().skyColor = w.settings().horizonColor = Color{0, 0, 0, 1};
}
// A horizontal plane (the built-in "plane", 1 x 1 m, facing up) of `size` metres at height `y`.
Entity add_plane(World& w, const char* name, Vec3 pos, float size, bool unlit = true) {
    Entity e = make(w, name, pos);
    w.get<Transform>(e)->scale = {size, 1, size};
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "plane";
    m.color = Color::white();
    m.unlit = unlit;
    return e;
}

// Seen from 10 m with a 60 degree field over 180 pixels, one metre at the ground is about 15.6 pixels: a 4 m plane at y = 0 covers
// pixels 160 +- 31, a 2 m plane at y = 1 covers 160 +- 17.
void stacked_planes(World& w) {
    add_camera_down(w);
    add_plane(w, "big", {0, 0, 0}, 4.0f);
    add_plane(w, "small", {0, 1, 0}, 2.0f);
}

// A 2D camera and two 40 x 20 sprites, the second 20 px to the right: they overlap on x 150..169 around the centre.
void stacked_sprites(World& w) {
    Entity cam = make(w, "cam");
    w.add<Camera>(cam).clearColor = Color{0, 0, 0, 1};
    for (int i = 0; i < 2; ++i) {
        Entity e = make(w, i == 0 ? "a" : "b", {float(i) * 20.0f - 10.0f, 0, 0});
        auto& s = w.add<Sprite>(e);
        s.size = {40, 20};
        s.color = Color{0.2f, 0.6f, 1.0f, 1.0f};
    }
}

Image checker(int cells, int px) {
    Image img;
    img.width = img.height = cells * px;
    img.rgba.resize(std::size_t(img.width) * std::size_t(img.height) * 4);
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const bool on = ((x / px) + (y / px)) % 2 == 0;
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
            p[0] = p[1] = p[2] = on ? 230 : 40;
            p[3] = 255;
        }
    return img;
}

void install_file_from_repo(const char* repoRelative, const char* projectPath) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/" + repoRelative, std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(!text.empty());
    REQUIRE(fs::write_text(projectPath, text).ok());
}

}  // namespace

TEST_CASE("debug view overdraw: one quad counts 1, two stacked quads 2, nothing 0 (meshes)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (bool rgba8 : {false, true}) {
        INFO("rgba8 " << rgba8);
        Own o(g, DebugView::Overdraw, rgba8);
        REQUIRE(o.ok);
        World w;
        stacked_planes(w);
        o.draw(w);
        const DebugViewPrecision p = o.r.debug_view_precision();
        if (rgba8) {
            CHECK_FALSE(p.floatCounts);
            CHECK(p.countCap == 31);
            CHECK(p.format == "rgba8");
        }
        const Counts c = read(o);
        CHECK(c.count(160, 90) == 2);
        CHECK(c.count(160 + 24, 90) == 1);
        CHECK(c.count(160, 90 + 24) == 1);
        CHECK(c.count(5, 5) == 0);
        CHECK(c.count(kW - 5, kH - 5) == 0);
    }
}

TEST_CASE("debug view overdraw: hidden quads count too, and the count caps at 31 in the RGBA8 image") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera_down(w);
    for (int i = 0; i < 40; ++i) add_plane(w, ("p" + std::to_string(i)).c_str(), {0, float(i) * 0.1f, 0}, 2.0f);
    {
        Own o(g, DebugView::Overdraw);
        REQUIRE(o.ok);
        o.draw(w);
        CHECK(read(o).count(160, 90) == 40);
    }
    {
        Own o(g, DebugView::Overdraw, true);
        REQUIRE(o.ok);
        o.draw(w);
        CHECK(read(o).count(160, 90) == 31);
    }
}

TEST_CASE("debug view overdraw: sprites count like meshes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (bool rgba8 : {false, true}) {
        INFO("rgba8 " << rgba8);
        Own o(g, DebugView::Overdraw, rgba8);
        REQUIRE(o.ok);
        World w;
        stacked_sprites(w);
        o.draw(w);
        const Counts c = read(o);
        CHECK(c.count(160, 90) == 2);
        CHECK(c.count(160 - 25, 90) == 1);
        CHECK(c.count(160 + 25, 90) == 1);
        CHECK(c.count(160, 90 + 20) == 0);
        CHECK(c.count(5, 5) == 0);
    }
}

TEST_CASE("debug view cost: an unlit mesh costs 1 per layer, a lit one adds the light that shades it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera_down(w);
    add_plane(w, "unlit", {-2, 0, 0}, 2.0f, true);
    add_plane(w, "lit", {2, 0, 0}, 2.0f, false);
    Entity sun = make(w, "sun", {0, 5, 0});
    w.get<Transform>(sun)->rotation = {-90.0f, 0, 0};
    w.add<Light>(sun).type = LightType::Directional;
    Own o(g, DebugView::Cost);
    REQUIRE(o.ok);
    o.draw(w);
    const Counts c = read(o);
    const int px = int(std::lround(2.0f * 15.6f));  // 2 m from the centre
    CHECK(c.count(160 - px, 90) == 1);
    CHECK(c.count(160 + px, 90) == 2);
    CHECK(c.count(5, 5) == 0);
}

TEST_CASE("debug view uvDensity: texels per pixel of a textured quad, and the flags of no texture and no UVs") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(save_png(checker(8, 8), "assets/uv_density_64.png").ok());
    install_file_from_repo("engine/render/tests/data/skinned_two_bone.gltf", "assets/uv_density_rig.gltf");
    for (bool rgba8 : {false, true}) {
        INFO("rgba8 " << rgba8);
        World w;
        add_camera_down(w);
        // 64 texels over 4 m, about 62 pixels: one texel per pixel; tiled 4 times, four.
        Entity one = add_plane(w, "one", {-3, 0, 0}, 4.0f);
        w.get<MeshRenderer>(one)->texture = "assets/uv_density_64.png";
        Entity four = add_plane(w, "four", {3, 0, 0}, 4.0f);
        w.get<MeshRenderer>(four)->texture = "assets/uv_density_64.png";
        w.get<MeshRenderer>(four)->uvScale = {4, 4};
        add_plane(w, "plain", {0, 0, -3}, 1.5f);  // no texture
        Own o(g, DebugView::UvDensity, rgba8);
        REQUIRE(o.ok);
        o.draw(w);
        const Counts c = read(o);
        const int px = int(std::lround(3.0f * 15.6f));
        const float* a = c.at(160 - px, 90);
        CHECK(std::lround(a[0]) == 1);
        CHECK(a[1] < 0.5f);
        CHECK(a[2] < 0.5f);
        CHECK(a[3] > 0.5f);
        CHECK(std::lround(c.at(160 + px, 90)[0]) == 4);
        const float* plain = c.at(160, 90 - px);  // -Z is up in the picture
        CHECK(plain[2] > 0.5f);
        CHECK(plain[3] > 0.5f);
        CHECK(c.at(5, 5)[3] < 0.5f);
    }
    // A glTF with no TEXCOORD_0 (the test rig): flagged in green.
    World w;
    Entity cam = make(w, "cam", {0.5f, 1.2f, 4});
    auto& cc = w.add<Camera>(cam);
    cc.projection = Projection::Perspective;
    cc.clearColor = Color{0, 0, 0, 1};
    w.settings().skyColor = w.settings().horizonColor = Color{0, 0, 0, 1};
    Entity rig = make(w, "rig", {0, 0, 0});
    auto& m = w.add<MeshRenderer>(rig);
    m.mesh = "assets/uv_density_rig.gltf";
    m.unlit = true;
    Own o(g, DebugView::UvDensity);
    REQUIRE(o.ok);
    o.draw(w);
    const Counts c = read(o);
    int drawn = 0, noUv = 0;
    for (int y = 0; y < c.h; ++y)
        for (int x = 0; x < c.w; ++x) {
            const float* p = c.at(x, y);
            if (p[3] < 0.5f) continue;
            ++drawn;
            if (p[1] > 0.5f) ++noUv;
        }
    REQUIRE(drawn > 100);
    CHECK(noUv == drawn);
}

TEST_CASE("debug view: the probe holds nothing without a counting view") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own o(g, DebugView::Depth);
    REQUIRE(o.ok);
    World w;
    stacked_planes(w);
    o.draw(w);
    std::vector<float> px;
    int ww = 0, hh = 0;
    std::string err;
    CHECK_FALSE(RendererTestAccess::read_debug_view(o.r, px, ww, hh, &err));
    CHECK(err.find("counting debug view") != std::string::npos);
}

TEST_CASE("debug view: every float of the GLES3 and WebGL2 prepass view fragment source is highp (the checker and the "
          "legend)") {
    // The legend and the uv density's checker work in pixels (p = uv * size): in a mediump (fp16) float the position loses its digits
    // above 1024 pixels and the checker turns to noise. sokol-shdc writes `precision mediump float;` as the default of a GLSL ES 3.00
    // fragment shader and qualifies every declaration with highp; this decodes the generated source (glsl_source.h) and scans it.
    const std::string src = glsl_source_from_header("prepass_view.glsl.h", "prepass_view_fs_source_glsl300es");
    REQUIRE(!src.empty());
    CHECK(src.find("highp") != std::string::npos);
    const auto is_word = [](char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_'; };
    std::vector<std::string> bad;
    for (const char* type : {"float", "vec2", "vec3", "vec4", "mat2", "mat3", "mat4"}) {
        const std::string t = type;
        for (std::size_t at = src.find(t); at != std::string::npos; at = src.find(t, at + 1)) {
            if (at > 0 && is_word(src[at - 1])) continue;
            const std::size_t nl = src.rfind('\n', at);
            const std::size_t lineStart = nl == std::string::npos ? 0 : nl + 1;
            if (src.compare(lineStart, 9, "precision") == 0) continue;
            std::size_t after = at + t.size();
            if (after < src.size() && is_word(src[after])) continue;
            while (after < src.size() && src[after] == ' ') ++after;
            if (after < src.size() && src[after] == '(') continue;  // a constructor
            std::size_t before = at;
            while (before > 0 && src[before - 1] == ' ') --before;
            if (!(before >= 5 && src.compare(before - 5, 5, "highp") == 0)) bad.push_back(src.substr(lineStart, 80));
        }
    }
    for (const std::string& l : bad) MESSAGE("not highp: " << l);
    CHECK(bad.empty());
}

TEST_CASE("debug view overdraw: a card cut to its picture shades fewer fragments than its quad (M111.4a)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The picture of a leaf: a disc of alpha in a 64 x 64 card. The quad covers all of it, the cut polygon (16 vertices) only the disc.
    Image leaf;
    leaf.width = leaf.height = 64;
    leaf.rgba.assign(64 * 64 * 4, 0);
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x) {
            const double dx = x + 0.5 - 32, dy = y + 0.5 - 32;
            leaf.rgba[(std::size_t(y) * 64 + std::size_t(x)) * 4 + 3] = dx * dx + dy * dy <= 28 * 28 ? 255 : 0;
        }
    CardCutParams cp;
    cp.budget = 16;
    auto cut = cut_card(leaf, cp);
    REQUIRE(cut.ok());

    auto fragments = [&](bool cutCard) {
        World w;
        add_camera_down(w);
        // 4 m square at the origin, lying flat; texel (tx, ty) is at x = (tx / 64 - 0.5) * 4, z = (ty / 64 - 0.5) * 4.
        MeshInput in;
        if (cutCard) {
            for (std::size_t i = 0; i < cut->vertex_count(); ++i) {
                in.positions.insert(in.positions.end(), {(cut->positions[i * 2] / 64.0f - 0.5f) * 4.0f, 0.0f,
                                                         (cut->positions[i * 2 + 1] / 64.0f - 0.5f) * 4.0f});
                in.uvs.insert(in.uvs.end(), {cut->positions[i * 2] / 64.0f, cut->positions[i * 2 + 1] / 64.0f});
            }
            in.indices.assign(cut->indices.begin(), cut->indices.end());
        } else {
            in.positions = {-2, 0, -2, 2, 0, -2, 2, 0, 2, -2, 0, 2};
            in.uvs = {0, 0, 1, 0, 1, 1, 0, 1};
            in.indices = {0, 1, 2, 0, 2, 3};
        }
        in.hasIndices = true;
        MeshSubmesh sm;
        sm.count = kSubmeshToEnd;
        sm.material.doubleSided = true;  // the winding of either mesh is not what this test is about
        in.submeshes = {sm};
        auto id = w.meshes().create(in);
        REQUIRE_MESSAGE(id.ok(), id.error().to_string());
        Entity e = make(w, "card", {0, 0, 0});
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = *id;
        m.color = Color::white();
        m.unlit = true;
        Own o(g, DebugView::Overdraw);
        REQUIRE(o.ok);
        o.draw(w);
        const Counts c = read(o);
        long total = 0;
        for (int y = 0; y < kH; ++y)
            for (int x = 0; x < kW; ++x) total += c.count(x, y);
        return total;
    };
    const long quad = fragments(false);
    const long polygon = fragments(true);
    INFO("quad " << quad << " fragments, cut mesh " << polygon);
    CHECK(quad > 3000);  // 4 m at about 15.6 px/m: about 62 x 62
    CHECK(polygon > 0);
    // A disc fills 60% of its square and the 16-gon around it about 65%: far fewer fragments, and the saving is real, not noise.
    CHECK(polygon < quad * 0.8);
    CHECK(polygon > quad * 0.5);
}

TEST_CASE("debug view overdraw: the polygon of an impostor card shades fewer fragments than its quad (M111.4b)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The atlas of the bake: 9 x 9 frames of 128 pixels, each a disc of a quarter of the frame in radius. impostor_card_cut is the polygon
    // the renderer gives every card of the atlas; the debug view does not draw the cards themselves (renderer_draw.cpp: an impostor is
    // skipped), so the same card is measured as an ordinary mesh of that polygon, 4 m a side, against the 4 m quad it replaces.
    const int views = 9, frame = 128, side = views * frame;
    std::vector<std::uint8_t> rgba(std::size_t(side) * std::size_t(side) * 4, 0);
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            const double dx = double(x % frame) + 0.5 - frame * 0.5, dy = double(y % frame) + 0.5 - frame * 0.5;
            if (dx * dx + dy * dy <= double(frame) * frame / 16.0)
                rgba[(std::size_t(y) * side + std::size_t(x)) * 4 + 3] = 255;
        }
    ImpostorAtlas atlas;
    atlas.mode = ImpostorMode::HemiOctahedral;
    atlas.views = views;
    atlas.frameSize = frame;
    atlas.albedo = "a.png";
    atlas.normal = "n.png";
    atlas.radius = 2.0f;
    atlas.cutBudget = 8;
    for (int j = 0; j < views; ++j)
        for (int i = 0; i < views; ++i) atlas.cut.push_back(impostor_frame_polygon(rgba.data(), side, frame, i, j, 8));
    const ImpostorCardCut card = impostor_card_cut(atlas);
    REQUIRE(card.polygon.size() >= 8);

    auto fragments = [&](bool cutCard) {
        World w;
        add_camera_down(w);
        MeshInput in;
        if (cutCard) {
            for (std::size_t i = 0; i < card.polygon.size() / 2; ++i) {
                const float kx = card.polygon[i * 2], ky = card.polygon[i * 2 + 1];
                in.positions.insert(in.positions.end(), {kx * 2.0f, 0.0f, -ky * 2.0f});
                in.uvs.insert(in.uvs.end(), {kx * 0.5f + 0.5f, 0.5f - ky * 0.5f});
            }
            for (std::size_t i = 2; i < card.polygon.size() / 2; ++i)
                in.indices.insert(in.indices.end(), {0u, std::uint32_t(i - 1), std::uint32_t(i)});
        } else {
            in.positions = {-2, 0, -2, 2, 0, -2, 2, 0, 2, -2, 0, 2};
            in.uvs = {0, 0, 1, 0, 1, 1, 0, 1};
            in.indices = {0, 1, 2, 0, 2, 3};
        }
        in.hasIndices = true;
        MeshSubmesh sm;
        sm.count = kSubmeshToEnd;
        sm.material.doubleSided = true;
        in.submeshes = {sm};
        auto id = w.meshes().create(in);
        REQUIRE_MESSAGE(id.ok(), id.error().to_string());
        Entity e = make(w, "card", {0, 0, 0});
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = *id;
        m.color = Color::white();
        m.unlit = true;
        Own o(g, DebugView::Overdraw);
        REQUIRE(o.ok);
        o.draw(w);
        const Counts c = read(o);
        long total = 0;
        for (int y = 0; y < kH; ++y)
            for (int x = 0; x < kW; ++x) total += c.count(x, y);
        return total;
    };
    const long quad = fragments(false);
    const long polygon = fragments(true);
    INFO("quad " << quad << " fragments, polygon mesh " << polygon << ", area fraction " << card.areaFraction);
    CHECK(quad > 3000);
    CHECK(polygon > 0);
    // the fragments follow the polygon's area (a few percent for the pixel edges), and are fewer than the quad's by that share
    CHECK(double(polygon) / double(quad) == doctest::Approx(double(card.areaFraction)).epsilon(0.08));
    CHECK(polygon < quad * 0.9);
}

TEST_CASE("debug view goldens: overdraw, cost and uvDensity") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(save_png(checker(8, 8), "assets/uv_density_64.png").ok());
    auto scene = [](World& w) {
        add_camera_down(w);
        add_plane(w, "floor", {0, 0, 0}, 9.0f, false);
        add_plane(w, "a", {-2, 0.5f, 0}, 3.0f, false);
        add_plane(w, "b", {-1, 1.0f, 0.5f}, 3.0f, false);
        add_plane(w, "c", {-0.5f, 1.5f, 1.0f}, 2.0f, false);
        Entity t = add_plane(w, "tex", {2.5f, 0.5f, 0}, 3.0f, false);
        w.get<MeshRenderer>(t)->texture = "assets/uv_density_64.png";
        Entity t4 = add_plane(w, "tex4", {2.5f, 0.6f, -2.5f}, 2.0f, false);
        w.get<MeshRenderer>(t4)->texture = "assets/uv_density_64.png";
        w.get<MeshRenderer>(t4)->uvScale = {6, 6};
        Entity sun = make(w, "sun", {0, 5, 0});
        w.get<Transform>(sun)->rotation = {-60.0f, 20.0f, 0};
        w.add<Light>(sun).type = LightType::Directional;
    };
    const struct {
        DebugView view;
        const char* golden;
    } cases[] = {{DebugView::Overdraw, "debug_view_overdraw"},
                 {DebugView::Cost, "debug_view_cost"},
                 {DebugView::UvDensity, "debug_view_uv_density"}};
    for (const auto& k : cases) {
        INFO(k.golden);
        Own o(g, k.view);
        REQUIRE(o.ok);
        World w;
        scene(w);
        CHECK(expect_golden(o.draw(w), k.golden).ok());
    }
}

// ---------------------------------------------------------------------------------------------------------------------------------
// M111.4c: Sprite.cutBudget. A sprite is drawn as a polygon around its opaque pixels: the picture is the quad's (a pixel of edge at most)
// and the overdraw view counts fewer fragments. Flip, 9-slice, a SpriteFx and a material keep the quad.
// ---------------------------------------------------------------------------------------------------------------------------------
namespace {

// A 64 x 64 picture with a disc of 26 pixels in radius, soft at its edge (alpha ramps over two pixels), green with a lighter centre.
void write_cut_disc(const char* path) {
    Image img;
    img.width = img.height = 64;
    img.rgba.assign(std::size_t(64) * 64 * 4, 0);
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x) {
            const double dx = x + 0.5 - 32.0, dy = y + 0.5 - 32.0;
            const double d = std::sqrt(dx * dx + dy * dy);
            const double a = std::clamp((27.0 - d) * 0.5, 0.0, 1.0);
            std::uint8_t* p = &img.rgba[(std::size_t(y) * 64 + std::size_t(x)) * 4];
            p[0] = std::uint8_t(60 + int(d * 2));
            p[1] = std::uint8_t(200 - int(d * 3));
            p[2] = 80;
            p[3] = std::uint8_t(std::lround(a * 255.0));
        }
    REQUIRE(save_png(img, path).ok());
}

Entity add_cut_sprite(World& w, int cutBudget, bool pixelArt, float side) {
    Entity cam = make(w, "cam");
    w.add<Camera>(cam).clearColor = Color{0.9f, 0.3f, 0.2f, 1};
    Entity e = make(w, "disc", {0, 0, 0});
    auto& s = w.add<Sprite>(e);
    s.texture = "assets/cut_disc.png";
    s.size = {side, side};
    s.pixelArt = pixelArt;
    s.cutBudget = cutBudget;
    return e;
}

long overdraw_total(Gfx& g, World& w) {
    Own o(g, DebugView::Overdraw);
    REQUIRE(o.ok);
    o.draw(w);
    const Counts c = read(o);
    long total = 0;
    for (int y = 0; y < kH; ++y)
        for (int x = 0; x < kW; ++x) total += c.count(x, y);
    return total;
}

int differing_pixels(const Image& a, const Image& b, float t = 0.02f) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (std::fabs(p.r - q.r) > t || std::fabs(p.g - q.g) > t || std::fabs(p.b - q.b) > t) ++n;
        }
    return n;
}

}  // namespace

TEST_CASE(
    "sprite cut: a sprite cut to its picture is the same image as its quad and shades fewer fragments (M111.4c)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_cut_disc("assets/cut_disc.png");
    // 1:1 and magnified with nearest filtering, magnified and shrunk (mip levels) with linear filtering
    const struct {
        bool pixelArt;
        float side;
    } cases[] = {{true, 64.0f}, {true, 128.0f}, {false, 128.0f}, {false, 64.0f}, {false, 20.0f}, {true, 20.0f}};
    for (const auto& k : cases) {
        INFO("pixelArt " << k.pixelArt << " side " << k.side);
        World quad, cut;
        add_cut_sprite(quad, 0, k.pixelArt, k.side);
        add_cut_sprite(cut, 16, k.pixelArt, k.side);
        const long quadFragments = overdraw_total(g, quad);
        const long cutFragments = overdraw_total(g, cut);
        const Image quadImage = g.render(quad);
        const Image cutImage = g.render(cut);
        INFO("quad " << quadFragments << " fragments, cut " << cutFragments);
        CHECK(quadFragments > 0);
        // a disc of 26 in 32 half-width fills about 52% of its square, with the margin and the polygon around it well under 90%;
        // a sprite shrunk 3 times (side 20) has a margin of 8 texels, which reaches the corners of the square: the cut is the quad then
        if (k.side >= 32.0f)
            CHECK(cutFragments < quadFragments * 0.9);
        else
            CHECK(cutFragments <= quadFragments);
        CHECK(cutFragments > quadFragments * 0.5);
        // the same picture: at most 0.1% of the pixels of the frame differ (the edge of a polygon on llvmpipe and WARP)
        CHECK(differing_pixels(quadImage, cutImage) <= kW * kH / 1000);
    }
}

TEST_CASE(
    "sprite cut: a sprite shrunk 8 times keeps its faint edge (the margin follows the reduction), and a transparent "
    "region draws nothing (M111.4c)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_cut_disc("assets/cut_disc.png");
    for (float side : {8.0f, 12.0f, 16.0f}) {
        INFO("side " << side);
        World quad, cut;
        add_cut_sprite(quad, 0, false, side);
        add_cut_sprite(cut, 16, false, side);
        CHECK(differing_pixels(g.render(quad), g.render(cut)) <= kW * kH / 1000);
    }
    // the corner of the picture holds no visible texel: the quad draws only transparent pixels, the cut sprite draws nothing
    World quad, cut;
    for (World* w : {&quad, &cut}) {
        Entity e = add_cut_sprite(*w, w == &cut ? 16 : 0, true, 8.0f);
        w->get<Sprite>(e)->region = Rect{0, 0, 8, 8};
    }
    CHECK(overdraw_total(g, quad) > 0);
    CHECK(overdraw_total(g, cut) == 0);
    CHECK(differing_pixels(g.render(quad), g.render(cut)) == 0);
}

TEST_CASE("sprite cut: flip, 9-slice, SpriteFx and a region that is not whole pixels keep the quad (M111.4c)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_cut_disc("assets/cut_disc.png");
    World reference;
    add_cut_sprite(reference, 0, true, 64.0f);
    const long quadFragments = overdraw_total(g, reference);
    World cutOne;
    add_cut_sprite(cutOne, 16, true, 64.0f);
    REQUIRE(overdraw_total(g, cutOne) < quadFragments);  // the cut itself works here

    auto keepsQuad = [&](const char* what, auto&& change) {
        INFO(what);
        World w;
        Entity e = add_cut_sprite(w, 16, true, 64.0f);
        change(w, e);
        CHECK(overdraw_total(g, w) == quadFragments);
    };
    keepsQuad("flipX", [](World& w, Entity e) { w.get<Sprite>(e)->flipX = true; });
    keepsQuad("flipY", [](World& w, Entity e) { w.get<Sprite>(e)->flipY = true; });
    keepsQuad("slice", [](World& w, Entity e) { w.get<Sprite>(e)->slice = {8, 8, 8, 8}; });
    keepsQuad("fractional region", [](World& w, Entity e) { w.get<Sprite>(e)->region = {0.5f, 0, 63, 64}; });
    keepsQuad("SpriteFx", [](World& w, Entity e) { w.add<SpriteFx>(e); });
    keepsQuad("mesh grid", [](World& w, Entity e) {
        w.get<Sprite>(e)->meshColumns = 1;
        w.get<Sprite>(e)->meshRows = 1;
    });
    keepsQuad("no budget", [](World& w, Entity e) { w.get<Sprite>(e)->cutBudget = 0; });
}

TEST_CASE("sprite cut: a polygon is made once per picture, region and budget, and again when the picture is reloaded "
          "(M111.4c)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_cut_disc("assets/cut_cache.png");
    render::Assets assets(*render::renderer_gpu(g.renderer));
    render::TextureAsset* tex = assets.texture("assets/cut_cache.png");
    REQUIRE(tex != nullptr);
    REQUIRE(tex->width == 64);
    const std::size_t before = assets.sprite_cut_count();
    const SpriteCutShape* first = assets.sprite_cut("assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1);
    REQUIRE(first != nullptr);
    CHECK(first->vertex_count() <= 16);
    CHECK(assets.sprite_cut_count() == before + 1);
    for (int i = 0; i < 100; ++i) CHECK(assets.sprite_cut("assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1) == first);
    // the entity's memo answers the same polygon without a lookup
    CHECK(assets.sprite_cut_of(3, "assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1) == first);
    CHECK(assets.sprite_cut_of(3, "assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1) == first);
    CHECK(assets.sprite_cut_count() == before + 1);  // nothing was made again
    // an entity of a very high index is memoized as well, without a table as long as its index (it was 90 MB at 1 << 20)
    CHECK(assets.sprite_cut_of(0x7FFFFFFEu, "assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1) == first);
    CHECK(assets.sprite_cut_of(0x7FFFFFFEu, "assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1) == first);
    CHECK(assets.sprite_cut_count() == before + 1);
    // another budget and another region are polygons of their own; a region outside the picture is the quad
    const SpriteCutShape* eight = assets.sprite_cut("assets/cut_cache.png", *tex, 0, 0, 64, 64, 8, 1);
    REQUIRE(eight != nullptr);
    CHECK(eight->vertex_count() <= 8);
    CHECK(assets.sprite_cut("assets/cut_cache.png", *tex, 40, 40, 32, 32, 16, 1) == nullptr);
    CHECK(assets.sprite_cut_count() == before + 2);
    const std::vector<float> positions = first->positions;
    const std::vector<float> positions8 = eight->positions;

    // the same call after a reload of an unchanged file gives the same polygon (deterministic) ...
    assets.reload("assets/cut_cache.png");
    CHECK(assets.sprite_cut_count() == before);
    tex = assets.texture("assets/cut_cache.png");
    const SpriteCutShape* again = assets.sprite_cut("assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1);
    REQUIRE(again != nullptr);
    CHECK(assets.sprite_cut_of(3, "assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1) ==
          again);  // the memo did not keep the erased one
    CHECK(again->positions == positions);
    // ... and a picture that changed is cut again: a small square instead of the disc
    Image square;
    square.width = square.height = 64;
    square.rgba.assign(std::size_t(64) * 64 * 4, 0);
    for (int y = 24; y < 40; ++y)
        for (int x = 24; x < 40; ++x) square.rgba[(std::size_t(y) * 64 + std::size_t(x)) * 4 + 3] = 255;
    REQUIRE(save_png(square, "assets/cut_cache.png").ok());
    assets.reload("assets/cut_cache.png");
    tex = assets.texture("assets/cut_cache.png");
    const SpriteCutShape* small = assets.sprite_cut("assets/cut_cache.png", *tex, 0, 0, 64, 64, 16, 1);
    REQUIRE(small != nullptr);
    CHECK(small->savedFraction > 0.85);
    CHECK(small->positions != positions);

    // a picture that is not a project file is the quad, and costs no polygon
    const std::size_t made = assets.sprite_cut_count();
    CHECK(assets.sprite_cut("assets/missing_cut.png", *assets.texture("assets/missing_cut.png"), 0, 0, 4, 4, 16, 1) ==
          nullptr);
    CHECK(assets.sprite_cut("runtime:3", *tex, 0, 0, 64, 64, 16, 1) == nullptr);
    CHECK(assets.sprite_cut("", *tex, 0, 0, 64, 64, 16, 1) == nullptr);
    CHECK(assets.sprite_cut_count() == made);
    assets.clear();
}

// ---------------------------------------------------------------------------------------------------------------------------------
// M111.2b: a plant with the wind channel (COLOR_1) and a wind strength is drawn by the wind variants of the programs; the debug views draw
// it with their own programs and must still show it, at the place the wind moved it to (the sway is a small part of the plant's width).
// ---------------------------------------------------------------------------------------------------------------------------------
TEST_CASE("debug views: a plant with the wind channel under wind is drawn by every view, and its count is the still "
          "plant's (M111.2b)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_wind_bar_gltf("assets/wind_bar.gltf", true, 1.0f);
    auto build = [](World& w, float strength) {
        Entity cam = make(w, "cam", {0, 2, 0});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60.0f;
        c.clearColor = Color{0, 0, 0, 1};
        w.settings().skyColor = w.settings().horizonColor = Color{0, 0, 0, 1};
        Entity bar = make(w, "bar", {0, 0, -8});
        auto& m = w.add<MeshRenderer>(bar);
        m.mesh = "assets/wind_bar.gltf";
        m.color = Color::white();
        m.unlit = true;
        m.windStrength = strength;
        m.windFrequency = 1.0f;
        w.advance_clock(0.35);
    };
    for (DebugView view :
         {DebugView::Overdraw, DebugView::Cost}) {  // (the bar has no UVs: uvDensity has nothing to say)
        INFO("view " << int(view));
        World still, windy;
        build(still, 0.0f);
        build(windy, 1.0f);
        long totals[2] = {};
        int k = 0;
        for (World* w : {&still, &windy}) {
            Own o(g, view);
            REQUIRE_MESSAGE(o.ok, o.error);
            o.draw(*w);
            const Counts c = read(o);
            for (int y = 0; y < kH; ++y)
                for (int x = 0; x < kW; ++x) totals[k] += c.count(x, y) > 0 ? 1 : 0;
            ++k;
        }
        INFO("still " << totals[0] << " px, windy " << totals[1] << " px");
        CHECK(totals[0] > 100);  // the plant is in view
        CHECK(totals[1] > 100);
        // the top sways by a part of its width: the covered area stays about the same (it never vanishes or doubles)
        CHECK(std::abs(totals[1] - totals[0]) <= totals[0] / 3);
    }
    // the views drawn through the prepass (depth, normals) show the plant too
    World empty;
    {
        Entity cam = make(empty, "cam", {0, 2, 0});
        auto& c = empty.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60.0f;
        c.clearColor = Color{0, 0, 0, 1};
        empty.settings().skyColor = empty.settings().horizonColor = Color{0, 0, 0, 1};
    }
    World windy;
    build(windy, 1.0f);
    for (DebugView view : {DebugView::Depth, DebugView::Normals}) {
        INFO("view " << int(view));
        Own o(g, view);
        REQUIRE_MESSAGE(o.ok, o.error);
        const Image withPlant = o.draw(windy);
        const Image without = o.draw(empty);
        CHECK(differing_pixels(withPlant, without) > 100);
    }
}
