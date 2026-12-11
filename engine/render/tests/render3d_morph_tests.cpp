// Morph targets on the GPU (M108.1): the delta image and the per-draw header (morph.h), the programs that blend them, the culling box,
// the batching and MorphWeights by name. The meshes are built by hand (a quad whose targets move its corners) and put into the asset cache
// as a loaded glTF would be.
#include "test_util.h"

#include <array>
#include <cmath>
#include <cstdint>
#include <limits>
#include <memory>
#include <string>
#include <vector>

#include "fa/render/graphics_preset.h"
#include "morph.h"
#include "render_internal.h"
#include "render_scene.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

void add_camera(World& w, Vec3 pos, Vec3 lookAt) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    const Vec3 f = normalize(lookAt - pos);
    w.get<Transform>(cam)->rotation = {degrees(std::asin(f.y)), degrees(std::atan2(-f.x, -f.z)), 0};
}

// A unit quad in the XY plane facing +Z, corners 0 (-x -y), 1 (+x -y), 2 (+x +y), 3 (-x +y). Its targets: "up" moves the top corners up
// by 1, "right" the right corners right by 1, "far" every corner 10 to the right. `normals` / `tangents`: the deltas the image carries (zero
// ones: the layout's stride changes, the shape does not).
render::PreparedMesh morph_quad(std::vector<float> defaults, bool normals, bool tangents, bool skinned = false) {
    render::PreparedMesh m;
    render::PreparedPart part;
    const float xy[4][2] = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    for (const auto& p : xy) {
        render::MeshVertex v{};
        v.px = p[0];
        v.py = p[1];
        v.pz = 0.0f;
        v.nz = 1.0f;
        v.u = p[0] + 0.5f;
        v.v = 0.5f - p[1];
        v.tx = 1.0f;
        part.verts.push_back(v);
    }
    part.idx = {0, 1, 2, 0, 2, 3};
    part.material.bmin = {-0.5f, -0.5f, 0.0f};
    part.material.bmax = {0.5f, 0.5f, 0.0f};
    part.material.doubleSided = true;
    part.material.hasUv = true;
    if (skinned) {
        part.skinIndex = 0;
            for (int i = 0; i < 4; ++i) part.skin.push_back(render::SkinVertex{{0, 0, 0, 0}, {1.0f, 0.0f, 0.0f, 0.0f}});
    }
    auto d = std::make_shared<render::MorphData>();
    d->names = {"up", "right", "far"};
    d->targets = 3;
    d->vertices = 4;
    d->hasNormals = normals;
    d->hasTangents = tangents;
    d->positions.assign(std::size_t(3 * 4 * 3), 0.0f);
    const auto at = [](int target, int vertex, int c) { return std::size_t((target * 4 + vertex) * 3 + c); };
    d->positions[at(0, 2, 1)] = d->positions[at(0, 3, 1)] = 1.0f;  // up
    d->positions[at(1, 1, 0)] = d->positions[at(1, 2, 0)] = 1.0f;  // right
    for (int v = 0; v < 4; ++v) d->positions[at(2, v, 0)] = 10.0f;  // far
    if (normals) d->normals.assign(d->positions.size(), 0.0f);
    if (tangents) d->tangents.assign(d->positions.size(), 0.0f);
    defaults.resize(3, 0.0f);
    d->defaultWeights = defaults;
    part.morph = d;
    m.parts.push_back(std::move(part));
    m.bmin = {-0.5f, -0.5f, 0.0f};
    m.bmax = {0.5f, 0.5f, 0.0f};
    return m;
}

// The quads of these tests, put into the renderer's cache once (the renderer is shared by the whole test process).
void ensure_quads(Gfx& g) {
    struct Quad {
        const char* key;
        std::vector<float> defaults;
        bool normals, tangents, skinned;
    };
    const Quad quads[] = {{"assets/morph_quad.gltf", {}, true, false, false},
                          {"assets/morph_quad_up.gltf", {1.0f, 0.0f, 0.0f}, false, false, false},
                          {"assets/morph_quad_skin.gltf", {}, false, true, true}};
    for (const Quad& q : quads) {
        if (RendererTestAccess::find_mesh(g.renderer, q.key)) continue;
        render::PreparedMesh m = morph_quad(q.defaults, q.normals, q.tangents, q.skinned);
        REQUIRE(RendererTestAccess::adopt_mesh(g.renderer, q.key, m));
    }
}

Entity add_quad(World& w, const char* mesh, Vec3 pos) {
    Entity e = make(w, "quad", pos);
    auto& mr = w.add<MeshRenderer>(e);
    mr.mesh = mesh;
    mr.color = Color{1, 0, 0, 1};
    mr.unlit = true;
    return e;
}

MorphWeights& set_weights(World& w, Entity e, Json names, std::vector<float> weights) {
    MorphWeights& m = w.has<MorphWeights>(e) ? *w.get<MorphWeights>(e) : w.add<MorphWeights>(e);
    m.names = std::move(names);
    m.weights.clear();
    for (float x : weights) m.weights.push_back(x);
    return m;
}

// The red pixels of a picture (the unlit quads) and the mean column of them.
struct RedArea {
    int count = 0;
    double meanX = 0.0;
};
RedArea red_area(const Image& img) {
    RedArea a;
    double sumX = 0.0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
            if (p[0] > 150 && p[1] < 90 && p[2] < 90) {
                ++a.count;
                sumX += x;
            }
        }
    a.meanX = a.count ? sumX / a.count : 0.0;
    return a;
}

void morph_scene(World& w) { add_camera(w, {0, 0.5f, 6}, {0, 0.5f, 0}); }

}  // namespace

TEST_CASE("morph helpers: the delta image layout, the pick of the largest weights, names and non-finite weights") {
    render::MorphData d;
    d.names = {"a", "b"};
    d.targets = 2;
    d.vertices = 3;
    d.hasNormals = true;
    for (int i = 0; i < 18; ++i) d.positions.push_back(float(i));
    for (int i = 0; i < 18; ++i) d.normals.push_back(100.0f + float(i));
    const render::MorphImage img = render::morph_pack_image(d, 4096);
    CHECK(img.targets == 2);
    CHECK(img.stride == 2);
    CHECK(img.flags == kMorphFlagNormals);
    CHECK(img.width == kMorphMinWidth);
    CHECK(img.rows == 1);
    CHECK_FALSE(img.dropped);
    // Texel (target 1, vertex 2) * stride: the position delta, then the normal delta.
    const std::size_t t = std::size_t((1 * 3 + 2) * 2);
    CHECK(img.texels[t * 4 + 0] == 15.0f);
    CHECK(img.texels[t * 4 + 2] == 17.0f);
    CHECK(img.texels[(t + 1) * 4 + 0] == 115.0f);
    CHECK(img.maxDelta == doctest::Approx(std::sqrt(15.0f * 15.0f + 16.0f * 16.0f + 17.0f * 17.0f)));
    // A GPU whose images are 4 x 4 texels holds both targets (12 texels); at 2 x 2 not even one (6 texels): nothing is uploaded.
    CHECK(render::morph_pack_image(d, 4).targets == 2);
    const render::MorphImage tiny = render::morph_pack_image(d, 2);
    CHECK(tiny.targets == 0);
    CHECK(tiny.dropped);

    // The largest |weight| wins, ties to the lower index, the result ordered by index; 0 and non-finite weights never count.
    render::MorphActive a;
    render::morph_pick({0.1f, -0.9f, 0.0f, 0.5f, 0.5f, std::numeric_limits<float>::quiet_NaN()}, 2, a);
    REQUIRE(a.count == 2);
    CHECK(a.target[0] == 1);
    CHECK(a.target[1] == 3);
    CHECK(a.weight[0] == -0.9f);
    render::morph_pick({0.0f, 0.0f}, 8, a);
    CHECK(a.count == 0);
    render::morph_pick({0.2f, 0.3f}, 0, a);  // clamped to 1
    CHECK(a.count == 1);
    CHECK(a.target[0] == 1);

    // The header: (count, vertices, width, flags), then the (target, weight) pairs.
    render::morph_pick({0.0f, 0.25f, 0.5f}, 64, a);
    std::vector<float> header(std::size_t(morph_header_texels(a.count)) * 4, -1.0f);
    render::morph_pack_header(a, 3, 1024, kMorphFlagNormals, header.data());
    CHECK(header == std::vector<float>{2, 3, 1024, 1, 1, 0.25f, 2, 0.5f});

    // Names: the component's order maps to the part's; a name it lacks is -1; an empty list is the part's own order.
    render::MorphNameMap map;
    render::morph_map_names(Json::array({"b", "x", "a"}), d.names, map);
    CHECK(map.index == std::vector<int>{2, 0});
    CHECK(map.key == render::morph_names_key(Json::array({"b", "x", "a"}), d.names));
    CHECK(map.key != render::morph_names_key(Json::array({"a", "x", "b"}), d.names));
    render::morph_map_names(Json::array(), d.names, map);
    CHECK(map.index == std::vector<int>{0, 1});

    // Weights: through the map, NaN and infinity count as 0, a missing entry is 0, no component = the defaults.
    MorphWeights mw;
    mw.weights.push_back(std::numeric_limits<float>::infinity());
    mw.weights.push_back(0.5f);
    render::morph_map_names(Json::array({"b", "a"}), d.names, map);
    std::vector<float> out;
    render::morph_resolve_weights(&mw, &map, {}, 2, out);
    CHECK(out == std::vector<float>{0.5f, 0.0f});
    render::morph_resolve_weights(nullptr, nullptr, {0.25f}, 2, out);
    CHECK(out == std::vector<float>{0.25f, 0.0f});
    float sum = 0.0f;
    CHECK(render::morph_weight_sum(&mw, {}, sum));
    CHECK(sum == 0.5f);
    mw.weights[1] = std::numeric_limits<float>::quiet_NaN();
    CHECK_FALSE(render::morph_weight_sum(&mw, {1.0f}, sum));
    CHECK(render::morph_weight_sum(nullptr, {0.0f, -2.0f}, sum));
    CHECK(sum == 2.0f);
}

TEST_CASE("3D morph targets: weights 0, 1 and 0.5 blend the shape; an all-zero entity draws the plain program") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    const render::MeshAsset* mesh = RendererTestAccess::find_mesh(g.renderer, "assets/morph_quad.gltf");
    REQUIRE(mesh);
    REQUIRE(mesh->parts.size() == 1);
    CHECK(mesh->parts[0].morphTargets == 3);
    CHECK(mesh->parts[0].morphFlags == kMorphFlagNormals);
    CHECK(mesh->morphNames == Json::array({"up", "right", "far"}));
    CHECK(g.renderer.mesh_morph_targets("assets/morph_quad.gltf") == Json::array({"up", "right", "far"}));
    CHECK(g.renderer.mesh_morph_targets("assets/not_loaded.gltf") == Json::array());

    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    clear_recent_logs();
    const RedArea base = red_area(g.render(w));
    CHECK(error_count() == 0);
    REQUIRE(base.count > 200);
    set_weights(w, q, Json::array({"up", "right", "far"}), {1.0f, 0.0f, 0.0f});
    const RedArea up = red_area(g.render(w));
    CHECK(double(up.count) / base.count == doctest::Approx(2.0).epsilon(0.08));
    set_weights(w, q, Json::array({"up", "right", "far"}), {0.5f, 0.0f, 0.0f});
    const RedArea half = red_area(g.render(w));
    CHECK(double(half.count) / base.count == doctest::Approx(1.5).epsilon(0.08));
    set_weights(w, q, Json::array({"up", "right", "far"}), {0.0f, 1.0f, 0.0f});
    const RedArea right = red_area(g.render(w));
    CHECK(double(right.count) / base.count == doctest::Approx(2.0).epsilon(0.08));
    CHECK(right.meanX > base.meanX + 5.0);  // it grew to the right only
    CHECK(error_count() == 0);

    // Weights of 0 (and non-finite ones) blend nothing: the plain program, and the two quads share one instanced draw.
    set_weights(w, q, Json::array({"up", "right", "far"}), {0.0f, std::numeric_limits<float>::quiet_NaN(), 0.0f});
    Entity q2 = add_quad(w, "assets/morph_quad.gltf", {-2, 0, 0});
    const Image zero = g.render(w);
    CHECK(g.renderer.stats().meshes == 2);
    CHECK(g.renderer.stats().meshBatches == 1);
    // One entity that blends is a batch of its own.
    set_weights(w, q2, Json::array(), {1.0f});
    g.render(w);
    CHECK(g.renderer.stats().meshes == 2);
    CHECK(g.renderer.stats().meshBatches == 2);
    // The all-zero picture is the plain one.
    w.remove<MorphWeights>(q2);
    w.remove<MorphWeights>(q);
    CHECK(diff_images(zero, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
}

TEST_CASE("3D morph targets: MorphWeights by name in any order, the mesh's default weights, NaN counts as 0") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    set_weights(w, q, Json::array({"up", "right", "far"}), {1.0f, 0.0f, 0.0f});
    const Image byModelOrder = g.render(w);
    // The same weight through reordered names (and a name the model does not have).
    set_weights(w, q, Json::array({"far", "nose", "right", "up"}), {0.0f, 5.0f, 0.0f, 1.0f});
    CHECK(diff_images(byModelOrder, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
    // Empty names: the weights follow the model's own order.
    set_weights(w, q, Json::array(), {1.0f});
    CHECK(diff_images(byModelOrder, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
    // NaN and infinity count as 0.
    set_weights(w, q, Json::array({"right", "up"}),
                {std::numeric_limits<float>::quiet_NaN(), 1.0f});
    CHECK(diff_images(byModelOrder, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
    set_weights(w, q, Json::array({"right", "up", "far"}),
                {0.0f, 1.0f, std::numeric_limits<float>::infinity()});
    CHECK(diff_images(byModelOrder, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
    // No MorphWeights: the mesh's own default weights (this quad's are up = 1).
    w.remove<MorphWeights>(q);
    w.get<MeshRenderer>(q)->mesh = "assets/morph_quad_up.gltf";
    CHECK(diff_images(byModelOrder, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
}

TEST_CASE("3D morph targets: more targets than QualityLimits.maxActiveMorphTargets keeps the largest weights") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    set_weights(w, q, Json::array({"up", "right", "far"}), {0.0f, 1.0f, 0.0f});
    const Image rightOnly = g.render(w);
    set_weights(w, q, Json::array({"up", "right", "far"}), {0.3f, 1.0f, 0.0f});
    const Image both = g.render(w);
    CHECK(diff_images(rightOnly, both, 1.0f / 255.0f).meanError > 1e-3);
    render::QualityLimits limits;
    limits.maxActiveMorphTargets = 1;
    g.renderer.set_quality(limits);
    const Image capped = g.render(w);
    g.renderer.set_quality(render::QualityLimits{});
    CHECK(diff_images(rightOnly, capped, 1.0f / 255.0f).meanError < 1e-5);
    CHECK(diff_images(both, g.render(w), 1.0f / 255.0f).meanError < 1e-5);  // the limit lifted: both again
}

TEST_CASE("3D morph targets with skinning: the blend comes before the joints") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad_skin.gltf", {0, 0, 0});
    const RedArea base = red_area(g.render(w));  // no Animator: the bind pose
    REQUIRE(base.count > 200);
    w.add<Animator>(q).palette = {Mat4::translate({1, 0, 0})};
    const RedArea moved = red_area(g.render(w));
    CHECK(double(moved.count) / base.count == doctest::Approx(1.0).epsilon(0.08));
    CHECK(moved.meanX > base.meanX + 15.0);
    set_weights(w, q, Json::array({"up", "right", "far"}), {1.0f, 0.0f, 0.0f});
    clear_recent_logs();
    const RedArea both = red_area(g.render(w));
    CHECK(error_count() == 0);
    CHECK(double(both.count) / base.count == doctest::Approx(2.0).epsilon(0.08));
    CHECK(both.meanX == doctest::Approx(moved.meanX).epsilon(0.03));
    CHECK(g.renderer.stats().meshes == 1);
}

TEST_CASE("3D morph targets: the culling box holds the blended shape") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    const render::MeshAsset* mesh = RendererTestAccess::find_mesh(g.renderer, "assets/morph_quad.gltf");
    REQUIRE(mesh);
    CHECK(mesh->parts[0].morphMaxDelta == doctest::Approx(10.0f));
    // The box grows by the sum of the weights times the longest delta: "far" at 1 reaches x = 10.5.
    MorphWeights mw;
    mw.names = Json::array({"far"});
    mw.weights.push_back(1.0f);
    Vec3 lo, hi;
    const Animator* anim = nullptr;
    bool morphed = false;
    render::mesh_cull_bounds(*mesh, nullptr, lo, hi, anim, &mw, &morphed);
    CHECK(morphed);
    CHECK(hi.x >= 10.5f);
    mw.weights[0] = 0.0f;
    render::mesh_cull_bounds(*mesh, nullptr, lo, hi, anim, &mw, &morphed);
    CHECK_FALSE(morphed);
    CHECK(hi.x == doctest::Approx(0.5f));

    // A camera that sees only where "far" puts the quad: culled in the base shape, drawn once the weight is 1.
    World w;
    add_camera(w, {10, 0, 6}, {10, 0, 0});
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    CHECK(red_area(g.render(w)).count == 0);
    CHECK(g.renderer.stats().meshes == 0);
    set_weights(w, q, Json::array({"far"}), {1.0f});
    CHECK(red_area(g.render(w)).count > 200);
    CHECK(g.renderer.stats().meshes == 1);
}

TEST_CASE("3D morph targets: a GPU that cannot sample the palette draws the base shape, with one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    const Image base = g.render(w);
    set_weights(w, q, Json::array({"up"}), {1.0f});
    RendererTestAccess::force_no_palette_sampling(g.renderer, true);
    clear_recent_logs();
    const Image fallback = g.render(w);
    g.render(w);
    RendererTestAccess::force_no_palette_sampling(g.renderer, false);
    CHECK(error_count() == 0);
    int warnings = 0;
    for (const LogEntry& e : recent_logs(200, LogLevel::Warn))
        if (e.message.find("morph targets need") != std::string::npos) ++warnings;
    CHECK(warnings == 1);
    CHECK(diff_images(base, fallback, 1.0f / 255.0f).meanError < 1e-5);
    // Sampling back: blended again.
    CHECK(diff_images(base, g.render(w), 1.0f / 255.0f).meanError > 1e-3);
}
