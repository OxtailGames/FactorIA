// M82 (H2b): the standard material's alphaMode "clip" (glTF MASK): a part of a MeshRenderer without a material of its own draws with the
// engine's clip programs (shaders/mesh_clip.glsl, src/renderer_clip.cpp), which cut the pixels whose alpha is below alphaCutoff in the
// colour pass, the shadow maps and the depth prepass; a band just above the cutoff is dithered without MSAA, and with MSAA the pipeline
// has alpha to coverage on. Opaque and blended materials do not change. Also two pieces of the hair model (flow map, glTF extras) that the
// review of H2a asked for.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/mesh_store.h"

using namespace fa;
using namespace fa::test;

namespace {

// A quad of `half` metres in the XY plane at z = 0 (an unlit white mesh when `lit` is false). `alphaLeft` / `alphaRight` are the vertex
// colour alpha of its two sides: the same value = a constant alpha, different = a ramp across the quad.
MeshInput quad_with_alpha(float half, float alphaLeft, float alphaRight, const MeshMaterial& material) {
    MeshInput in;
    in.positions = {-half, -half, 0, half, -half, 0, half, half, 0, -half, half, 0};
    in.uvs = {0, 1, 1, 1, 1, 0, 0, 0};
    in.normals = {0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1};
    in.tangents = {1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1};
    in.colors = {1, 1, 1, alphaLeft, 1, 1, 1, alphaRight, 1, 1, 1, alphaRight, 1, 1, 1, alphaLeft};
    in.indices = {0, 1, 2, 0, 2, 3};
    in.hasIndices = true;
    in.submeshes = {{material, 0, 6}};
    return in;
}

void camera_at(World& w, Vec3 pos, Vec3 rotation = {0, 0, 0}) {
    Entity cam = make(w, "cam", pos);
    w.get<Transform>(cam)->rotation = rotation;
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.clearColor = Color{0, 0, 0, 1};
    w.settings().skyColor = Color{0, 0, 0, 1};
    w.settings().horizonColor = Color{0, 0, 0, 1};
}

MeshMaterial clip_material(float cutoff = 0.5f, Color color = Color{1, 1, 1, 1}) {
    MeshMaterial m;
    m.name = "leaf";
    m.color = color;
    m.clip = true;
    m.alphaCutoff = cutoff;
    m.doubleSided = true;
    return m;
}

// Adds the mesh to the world as an entity (unlit unless `lit`), returns the entity.
Entity show_mesh(World& w, const MeshInput& in, bool lit = false, Vec3 pos = {0, 0, 0}) {
    auto id = w.meshes().create(in);
    REQUIRE(id.ok());
    Entity e = make(w, "shape", pos);
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = *id;
    m.unlit = !lit;
    m.color = Color{1, 1, 1, 1};
    return e;
}

int white_pixels(const Image& img, int x0 = 0, int y0 = 0, int x1 = -1, int y1 = -1) {
    if (x1 < 0) x1 = img.width;
    if (y1 < 0) y1 = img.height;
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) n += img.pixel(x, y).r > 0.5f ? 1 : 0;
    return n;
}

// Pixels whose red is neither black nor white (an edge a multisampled draw blends, a band the dither does not leave binary).
int grey_pixels(const Image& img, int x0, int y0, int x1, int y1) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const float r = img.pixel(x, y).r;
            n += (r > 0.08f && r < 0.92f) ? 1 : 0;
        }
    return n;
}

double mean_diff(const Image& a, const Image& b) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    double sum = 0;
    for (std::size_t i = 0; i < a.rgba.size(); ++i) sum += std::abs(int(a.rgba[i]) - int(b.rgba[i])) / 255.0;
    return sum / double(a.rgba.size());
}

// Sets a debug view for the life of the object and puts it back.
struct DebugViewScope {
    Renderer& r;
    DebugViewScope(Renderer& rr, DebugView v) : r(rr) { r.set_debug_view(v); }
    ~DebugViewScope() { r.set_debug_view(DebugView::None); }
    DebugViewScope(const DebugViewScope&) = delete;
    DebugViewScope& operator=(const DebugViewScope&) = delete;
};

// A second renderer on the test GPU with a chosen sample count.
struct OwnRenderer {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    OwnRenderer(Gfx& gx, int samples) : g(gx) {
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.sampleCount = samples;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~OwnRenderer() { r.shutdown(); }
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

// A quad of constant alpha `a` drawn with `material`, camera at z = 4.
Image draw_constant_alpha(Gfx& g, float a, const MeshMaterial& base) {
    World w;
    camera_at(w, {0, 0, 4});
    MeshMaterial m = base;
    m.color = Color{1, 1, 1, a};
    show_mesh(w, quad_with_alpha(1.5f, 1, 1, m));
    return g.render(w);
}

}  // namespace

TEST_CASE("alpha clip: below alphaCutoff nothing is drawn, a band above it is dithered, well above it all is") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const int full = white_pixels(draw_constant_alpha(g, 1.0f, clip_material()));
    REQUIRE(full > 8000);  // 117 x 117 pixels
    CHECK(white_pixels(draw_constant_alpha(g, 0.4f, clip_material())) == 0);
    // The cutoff is a field of the material: the same alpha is above a lower cutoff.
    CHECK(white_pixels(draw_constant_alpha(g, 0.4f, clip_material(0.3f))) > full * 9 / 10);
    CHECK(white_pixels(draw_constant_alpha(g, 0.9f, clip_material())) > full * 9 / 10);
    // Just above the cutoff (a constant alpha has a band of 0.02): about half of the pixels, the same ones every frame.
    const Image band = draw_constant_alpha(g, 0.51f, clip_material());
    const int kept = white_pixels(band);
    INFO("kept " << kept << " of " << full);
    CHECK(kept > full / 4);
    CHECK(kept < full * 3 / 4);
    CHECK(band.rgba == draw_constant_alpha(g, 0.51f, clip_material()).rgba);
    // The band is binary without MSAA (a dither, not a blend).
    CHECK(grey_pixels(band, 0, 0, band.width, band.height) < full / 50);
}

TEST_CASE("alpha clip: an opaque and a blended material of the same alpha do not change") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MeshMaterial opaque;
    opaque.name = "plain";
    opaque.doubleSided = true;
    const Image whole = draw_constant_alpha(g, 1.0f, opaque);
    const int full = white_pixels(whole);
    REQUIRE(full > 8000);
    // A clip material well above its cutoff shades exactly like the opaque one.
    CHECK(mean_diff(whole, draw_constant_alpha(g, 1.0f, clip_material())) < 0.001);
    // An opaque material has no cutoff: its alpha is not tested.
    CHECK(white_pixels(draw_constant_alpha(g, 0.4f, opaque)) > full * 9 / 10);
    // A blended one still mixes with what is behind it.
    MeshMaterial blend = opaque;
    blend.blend = true;
    const Image half = draw_constant_alpha(g, 0.4f, blend);
    const float r = half.pixel(160, 90).r;
    CHECK(r > 0.15f);
    CHECK(r < 0.85f);
    // alphaCutoff does nothing without alphaMode "clip".
    MeshMaterial cutoffOnly = opaque;
    cutoffOnly.alphaCutoff = 0.9f;
    CHECK(white_pixels(draw_constant_alpha(g, 0.4f, cutoffOnly)) > full * 9 / 10);
}

TEST_CASE("alpha clip: a ramp of alpha cuts the quad where it crosses the cutoff, in colour and in the depth prepass") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    camera_at(w, {0, 0, 4});
    show_mesh(w, quad_with_alpha(1.5f, 0.0f, 1.0f, clip_material()));
    const Image img = g.render(w);
    CHECK(img.pixel(160 - 20, 90).r < 0.05f);  // alpha 0.4 here: cut
    CHECK(img.pixel(160 + 20, 90).r > 0.9f);   // alpha 0.6: kept
    const int left = white_pixels(img, 0, 0, 160, img.height);
    const int right = white_pixels(img, 160, 0, img.width, img.height);
    CHECK(left < 200);  // the band is a few pixels wide
    CHECK(right > 5000);

    // The depth prepass runs the same cut: the depth view covers the same pixels the colour does.
    Image depth;
    {
        DebugViewScope view(g.renderer, DebugView::Depth);
        depth = g.render(w);
    }
    int mismatch = 0, covered = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const bool inColour = img.pixel(x, y).r > 0.05f;
            const Color d = depth.pixel(x, y);
            const bool inDepth = std::max({d.r, d.g, d.b}) > 0.02f;
            mismatch += inColour != inDepth ? 1 : 0;
            covered += inColour ? 1 : 0;
        }
    INFO("colour " << covered << ", mismatching " << mismatch);
    CHECK(covered > 5000);
    CHECK(mismatch < 100);
    CHECK(depth.pixel(160 - 20, 90).r < 0.02f);
    CHECK(depth.pixel(160 + 20, 90).r > 0.1f);
}

TEST_CASE("alpha clip: the shadow of a clip quad has the holes of the quad") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // A vertical quad (alpha 0 at its left, 1 at its right) standing on a floor, seen from above; a sun at 45 degrees throws its shadow
    // along the floor, next to the quad's own (edge-on) footprint.
    auto scene = [](World& w, int mode) {  // 0 = no quad, 1 = opaque quad, 2 = clip quad
        camera_at(w, {0, 10, 0}, {-90, 0, 0});
        w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
        Entity floor = make(w, "floor", {0, 0, 0});
        w.get<Transform>(floor)->scale = {20, 1, 20};
        auto& fm = w.add<MeshRenderer>(floor);
        fm.mesh = "plane";
        fm.color = Color{1, 1, 1, 1};
        fm.castShadows = false;
        Entity sun = make(w, "sun", {0, 20, 0});
        w.get<Transform>(sun)->rotation = {-45, 0, 0};
        auto& l = w.add<Light>(sun);
        l.type = LightType::Directional;
        l.intensity = 1.5f;
        l.castShadows = true;
        if (mode == 0) return;
        MeshMaterial m = mode == 2 ? clip_material() : MeshMaterial{};
        m.doubleSided = true;
        MeshInput in = quad_with_alpha(1.0f, 0.0f, 1.0f, m);
        for (std::size_t i = 1; i < in.positions.size(); i += 3) in.positions[i] += 1.0f;  // standing on the floor
        show_mesh(w, in, true);
    };
    auto box_mean = [](const Image& img, int cx, int cy) {  // mean red of a 20 x 20 box
        double sum = 0;
        for (int y = cy - 10; y < cy + 10; ++y)
            for (int x = cx - 10; x < cx + 10; ++x) sum += img.pixel(x, y).r;
        return sum / 400.0;
    };
    World none, opaque, cut;
    scene(none, 0);
    scene(opaque, 1);
    scene(cut, 2);
    const Image lit = g.render(none);
    const Image shadowed = g.render(opaque);
    const Image holes = g.render(cut);
    // The strip of shadow is on one side of the quad's line (row 90): find it from the opaque quad.
    int row = 0;
    double darkest = 1e9;
    for (const int cy : {75, 105}) {
        const double m = box_mean(shadowed, 160 - 16, cy) + box_mean(shadowed, 160 + 16, cy);
        if (m < darkest) {
            darkest = m;
            row = cy;
        }
    }
    const double litValue = box_mean(lit, 160 - 16, row);
    REQUIRE(litValue > 0.3);
    INFO("row " << row << " lit " << litValue);
    CHECK(box_mean(shadowed, 160 - 16, row) < litValue * 0.6);  // the opaque quad shades both halves
    CHECK(box_mean(shadowed, 160 + 16, row) < litValue * 0.6);
    CHECK(box_mean(holes, 160 - 16, row) > litValue * 0.85);  // the cut half throws no shadow
    CHECK(box_mean(holes, 160 + 16, row) < litValue * 0.6);   // the kept half does
}

namespace {

// A card of constant alpha lying flat 3 m above a white floor, seen from straight above; a light at 45 degrees throws
// its shadow on the floor beside it.
struct LeafShadow {
    float alpha = 1.0f;  // 0 = no card
    CutoutShadow mode = CutoutShadow::Soft;
    ShadowMethod method = ShadowMethod::Cascades;
    float cameraX = 0.0f;
    ShadowFilter filter = ShadowFilter::Pcf;
    bool hardTwin = false;  // a second card of the same mesh 4 m to the right, its shadow cut hard
};

void build_leaf(World& w, const LeafShadow& s) {
    camera_at(w, {s.cameraX, 10, 0}, {-90, 0, 0});
    w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
    w.settings().shadowMethod = s.method;
    w.settings().shadowCascades = 1;
    Entity floor = make(w, "floor", {0, 0, 0});
    w.get<Transform>(floor)->scale = {20, 1, 20};
    auto& fm = w.add<MeshRenderer>(floor);
    fm.mesh = "plane";
    fm.color = Color{1, 1, 1, 1};
    Entity sun = make(w, "sun", {0, 20, 0});
    w.get<Transform>(sun)->rotation = {-45, 0, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.0f;
    l.shadowFilter = s.filter;
    l.castShadows = true;
    if (s.alpha <= 0.0f) return;
    MeshMaterial m = clip_material();
    m.color.a = s.alpha;
    const Entity card = show_mesh(w, quad_with_alpha(1.5f, 1, 1, m), true, {0, 3, 0});
    w.get<Transform>(card)->rotation = {-90, 0, 0};
    w.get<MeshRenderer>(card)->cutoutShadow = s.mode;
    if (!s.hardTwin) return;
    const Entity twin = make(w, "twin", {4, 3, 0});
    w.get<Transform>(twin)->rotation = {-90, 0, 0};
    MeshRenderer copy = *w.get<MeshRenderer>(card);
    copy.cutoutShadow = CutoutShadow::Hard;
    w.add<MeshRenderer>(twin) = copy;
}

// The mean red of a 20 x 20 box of floor at (x, row).
double floor_mean(const Image& img, int x, int row) {
    double sum = 0;
    for (int y = row - 10; y < row + 10; ++y)
        for (int i = x - 10; i < x + 10; ++i) sum += img.pixel(i, y).r;
    return sum / 400.0;
}

}  // namespace

TEST_CASE("alpha clip: cutoutShadow soft follows the alpha and holds still under a moving camera") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto picture = [&](const LeafShadow& s) {
        World w;
        build_leaf(w, s);
        Image img;
        for (int i = 0; i < 2; ++i) {
            g.renderer.update(w);
            img = g.draw(w);
        }
        for (int round = 0; round < 4 && g.renderer.complete_shadow_pages() > 0; ++round) g.draw(w);
        if (s.method == ShadowMethod::Virtual) img = g.draw(w);
        return img;
    };
    for (const ShadowMethod method : {ShadowMethod::Cascades, ShadowMethod::Virtual}) {
        INFO("shadow method " << int(method));
        LeafShadow s;
        s.method = method;
        s.alpha = 0.0f;
        const Image lit = picture(s);
        s.alpha = 1.0f;
        const Image solid = picture(s);
        // The row the shadow falls on: 3 m from the card, on one side of it or the other.
        const int up = 90 - 47, down = 90 + 47;
        const int row = floor_mean(solid, 160, up) < floor_mean(solid, 160, down) ? up : down;
        const double bright = floor_mean(lit, 160, row);
        const double dark = floor_mean(solid, 160, row);
        REQUIRE(bright - dark > 0.2);
        const auto shaded = [&](const Image& img) { return (bright - floor_mean(img, 160, row)) / (bright - dark); };
        s.mode = CutoutShadow::Hard;
        s.alpha = 0.45f;
        CHECK(shaded(picture(s)) < 0.05);
        s.alpha = 0.55f;
        CHECK(shaded(picture(s)) > 0.95);
        s.mode = CutoutShadow::Soft;
        for (const float alpha : {0.25f, 0.5f, 0.75f}) {
            s.alpha = alpha;
            const double part = shaded(picture(s));
            INFO("alpha " << alpha << " shades " << part);
            CHECK(part > alpha - 0.2);
            CHECK(part < alpha + 0.2);
        }
        // Two cards that differ only in this are not drawn as one batch.
        s.alpha = 0.55f;
        s.hardTwin = true;
        const Image both = picture(s);
        const int twinX = 160 + int(std::lround(4.0f / (2.0f * 10.0f * std::tan(radians(30.0f)) / 180.0f)));
        CHECK(shaded(both) < 0.75);
        CHECK((bright - floor_mean(both, twinX, row)) / (bright - dark) > 0.9);
        s.hardTwin = false;
        // Seen with a hard filter (each pixel reads the map once), a camera moved by whole pixels of the floor sees the
        // same pattern, shifted: it is fixed to the card, not to the screen. (A soft filter turns its taps by pixel.)
        const float pixel = 2.0f * 10.0f * std::tan(radians(30.0f)) / 180.0f;
        s.alpha = 0.5f;
        s.filter = ShadowFilter::Hard;
        const Image first = picture(s);
        s.cameraX = 7.0f * pixel;
        const Image moved = picture(s);
        double difference = 0;
        for (int y = row - 10; y < row + 10; ++y)
            for (int x = 150; x < 170; ++x) difference += std::abs(first.pixel(x, y).r - moved.pixel(x - 7, y).r);
        CHECK(difference / 400.0 < 0.01);
        // With the soft filter, the camera moved by fractions of a pixel sees the same shade.
        s.filter = ShadowFilter::Pcf;
        s.cameraX = 0;
        const double still = floor_mean(picture(s), 160, row);
        for (const float step : {0.3f, 1.6f, 2.45f, 7.0f}) {
            s.cameraX = step * pixel;
            CHECK(std::abs(floor_mean(picture(s), 160 - int(std::lround(step)), row) - still) < 0.03);
        }
        // "auto" follows alpha to coverage: hard on this renderer of one sample.
        s.cameraX = 0;
        s.alpha = 0.55f;
        s.mode = CutoutShadow::Auto;
        CHECK(shaded(picture(s)) > 0.95);
    }
    OwnRenderer msaa(g, 4);
    REQUIRE_MESSAGE(msaa.ok, msaa.error);
    World w;
    LeafShadow s;
    s.alpha = 0.55f;
    s.mode = CutoutShadow::Hard;
    build_leaf(w, s);
    const Image hard = msaa.draw(w);
    w.get<MeshRenderer>(w.find("shape"))->cutoutShadow = CutoutShadow::Auto;
    const Image smoothed = msaa.draw(w);
    CHECK(mean_diff(hard, smoothed) > 0.002);
}

TEST_CASE("alpha clip: with MSAA the edge is alpha to coverage, without it a dither") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The ramp crosses the cutoff on one pixel column, the same in every row, so whether that column is a partial coverage depends on where the
    // cutoff falls inside the pixel (and on how the backend rounds a coverage to its samples: Metal, llvmpipe and WARP differ). A few cutoffs
    // spread over about nine pixels of the ramp (it changes 0.0085 per pixel) put the cut at every fraction of a pixel, so one of them always has
    // an edge pixel, whatever the rounding; the quad's own border is outside the box looked at.
    const float cutoffs[] = {0.40f, 0.42f, 0.44f, 0.46f, 0.48f};
    OwnRenderer msaa(g, 4);
    REQUIRE_MESSAGE(msaa.ok, msaa.error);
    int plainGrey = 0, plainWhite = 0, smoothGrey = 0, smoothHoles = 0, smoothKept = 0;
    for (const float cutoff : cutoffs) {
        World w;
        camera_at(w, {0, 0, 4});
        show_mesh(w, quad_with_alpha(1.5f, 0.0f, 1.0f, clip_material(cutoff)));
        // One sample: every pixel of the ramp's edge is black or white.
        const Image plain = g.render(w);
        plainGrey += grey_pixels(plain, 120, 50, 200, 130);
        plainWhite += white_pixels(plain, 120, 50, 200, 130);
        // Four samples: the alpha is the coverage of the pixel, so the edge pixels have some of the four samples.
        const Image smooth = msaa.draw(w);
        smoothGrey += grey_pixels(smooth, 120, 50, 200, 130);
        smoothHoles += smooth.pixel(160 - 40, 90).r < 0.05f ? 1 : 0;  // alpha about 0.16: cut for every cutoff above
        smoothKept += smooth.pixel(160 + 40, 90).r > 0.9f ? 1 : 0;    // alpha about 0.84: kept
    }
    INFO("edge pixels with a partial coverage, summed over the cutoffs: " << smoothGrey);
    CHECK(plainGrey == 0);
    CHECK(plainWhite > 5 * 1000);
    CHECK(smoothGrey > 20);
    CHECK(smoothHoles == 5);
    CHECK(smoothKept == 5);
}

// ---------------------------------------------------------------------------------------------------------------------
// The hair model (review of H2a): the flow map, and a model whose material carries hair in its glTF extras
// ---------------------------------------------------------------------------------------------------------------------
namespace {

struct HairBall {
    World world;
    Entity ball;
    explicit HairBall(const std::string& mesh) {
        Entity cam = make(world, "cam", {0, 0, 4});
        auto& c = world.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 40;
        world.settings().ambientLight = Color{0, 0, 0, 1};
        world.settings().skyColor = Color{0, 0, 0, 1};
        world.settings().horizonColor = Color{0, 0, 0, 1};
        ball = make(world, "ball", {0, 0, 0});
        auto& m = world.add<MeshRenderer>(ball);
        m.mesh = mesh;
        m.color = Color{0.25f, 0.12f, 0.05f, 1};
        m.roughness = 0.5f;
        Entity sun = make(world, "sun", {0, 0, 4});
        world.get<Transform>(sun)->rotation = {-30, -30, 0};
        auto& l = world.add<Light>(sun);
        l.type = LightType::Directional;
        l.intensity = 2.0f;
        l.castShadows = false;
    }
    MeshRenderer& mesh() { return *world.get<MeshRenderer>(ball); }
};

void write_flat_png(const char* path, std::uint8_t r, std::uint8_t gr, std::uint8_t b) {
    Image img;
    img.width = 4;
    img.height = 4;
    img.rgba.resize(4 * 4 * 4);
    for (std::size_t i = 0; i < img.rgba.size(); i += 4) {
        img.rgba[i] = r;
        img.rgba[i + 1] = gr;
        img.rgba[i + 2] = b;
        img.rgba[i + 3] = 255;
    }
    const auto png = encode_png(img);
    REQUIRE(fs::write_bytes(path, png.data(), png.size()).ok());
}

}  // namespace

TEST_CASE("hair: a flow map gives the strand direction from the normal map's RG instead of a bump") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_flat_png("assets/hair_flow.png", 128, 255, 128);  // the strand runs along the bitangent
    HairBall ball("sphere");
    ball.mesh().hair = 1.0f;
    const Image tangentOnly = g.render(ball.world);  // no map: along the tangent
    ball.mesh().hairFlowMap = true;
    CHECK(g.render(ball.world).rgba == tangentOnly.rgba);  // the flow map flag without a map changes nothing
    ball.mesh().normalMap = "assets/hair_flow.png";
    const Image flow = g.render(ball.world);
    CHECK(mean_diff(tangentOnly, flow) > 0.001);
    // Without the flag the same map is a bump map (a normal tilted all the way): another picture again.
    ball.mesh().hairFlowMap = false;
    const Image bump = g.render(ball.world);
    CHECK(mean_diff(flow, bump) > 0.001);
}

TEST_CASE("hair: a model whose material has extras.factoriaHair draws the hair, and the field 0 keeps it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto make_glb = [](bool withHair) {
        MeshMaterial m;
        m.name = "strands";
        m.color = Color{0.25f, 0.12f, 0.05f, 1};
        m.roughness = 0.5f;
        if (withHair) m.layers.hair = 1.0f;
        MeshInput in = quad_with_alpha(1.0f, 1, 1, m);
        in.colors.clear();
        auto mesh = build_mesh_data(in);
        REQUIRE(mesh.ok());
        auto bytes = mesh_to_glb(*mesh, withHair ? "assets/hair_on.glb" : "assets/hair_off.glb");
        REQUIRE(bytes.ok());
        REQUIRE(fs::write_bytes(withHair ? "assets/hair_on.glb" : "assets/hair_off.glb", bytes->data(), bytes->size())
                    .ok());
    };
    make_glb(false);
    make_glb(true);
    HairBall off("assets/hair_off.glb");
    HairBall on("assets/hair_on.glb");
    off.mesh().color = on.mesh().color = Color{1, 1, 1, 1};  // the model's own colour
    const Image a = g.render(off.world);
    const Image b = g.render(on.world);
    CHECK(mean_diff(a, b) > 0.001);  // the strand highlights reached the pixels through SubMesh::layers
    // The field's 0 is the default, not an off switch: the model keeps its hair.
    on.mesh().hair = 0.0f;
    CHECK(g.render(on.world).rgba == b.rgba);
    // Turned on by the field it replaces the model's value.
    off.mesh().hair = 1.0f;
    CHECK(mean_diff(g.render(off.world), b) < 0.001);
}
