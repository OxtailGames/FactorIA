// Morph targets on the GPU (M108.1): the delta image and the per-draw header (morph.h), the programs that blend them, the culling box,
// the batching and MorphWeights by name; the other passes (shadows, the depth prepass and its motion vectors of a weight change, the thin
// G-buffer, the counting debug views) and the parts with alphaMode "clip" (the engine's clip material). The meshes are built by hand (a quad
// whose targets move its corners) and put into the asset cache as a loaded glTF would be.
#include "test_util.h"

#include <chrono>
#include <array>
#include <cmath>
#include <cstdint>
#include <functional>
#include <limits>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "fa/render/graphics_preset.h"
#include "morph.h"
#include "postprocess.h"
#include "render_internal.h"
#include "render_scene.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

Entity add_camera(World& w, Vec3 pos, Vec3 lookAt) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    const Vec3 f = normalize(lookAt - pos);
    w.get<Transform>(cam)->rotation = {degrees(std::asin(f.y)), degrees(std::atan2(-f.x, -f.z)), 0};
    return cam;
}

// A unit quad in the XY plane facing +Z, corners 0 (-x -y), 1 (+x -y), 2 (+x +y), 3 (-x +y). Its targets: "up" moves the top corners up
// by 1, "right" the right corners right by 1, "far" every corner 10 to the right. `normals` / `tangents`: the deltas the image carries (zero
// ones: the layout's stride changes, the shape does not).
// `clip`: its material has alphaMode "clip" (glTF MASK), drawn with the engine's clip material.
render::PreparedMesh morph_quad(std::vector<float> defaults, bool normals, bool tangents, bool skinned = false,
                                bool clip = false) {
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
    part.material.alphaClip = clip;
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
    d->positions[at(0, 2, 1)] = d->positions[at(0, 3, 1)] = 1.0f;   // up
    d->positions[at(1, 1, 0)] = d->positions[at(1, 2, 0)] = 1.0f;   // right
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

// The quads of these tests, put into a renderer's cache once (the shared one lives as long as the test process).
void ensure_quads(Renderer& r) {
    struct Quad {
        const char* key;
        std::vector<float> defaults;
        bool normals, tangents, skinned, clip;
    };
    const Quad quads[] = {{"assets/morph_quad.gltf", {}, true, false, false, false},
                          {"assets/morph_quad_up.gltf", {1.0f, 0.0f, 0.0f}, false, false, false, false},
                          {"assets/morph_quad_skin.gltf", {}, false, true, true, false},
                          {"assets/morph_quad_clip.gltf", {}, true, false, false, true},
                          {"assets/morph_quad_clip_skin.gltf", {}, false, false, true, true}};
    for (const Quad& q : quads) {
        if (RendererTestAccess::find_mesh(r, q.key)) continue;
        render::PreparedMesh m = morph_quad(q.defaults, q.normals, q.tangents, q.skinned, q.clip);
        REQUIRE(RendererTestAccess::adopt_mesh(r, q.key, m));
    }
}
void ensure_quads(Gfx& g) { ensure_quads(g.renderer); }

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
    CHECK(render::morph_weight_sum(&mw, Json::array(), d, 2, sum));
    CHECK(sum == 0.5f);
    mw.weights[1] = std::numeric_limits<float>::quiet_NaN();
    CHECK_FALSE(render::morph_weight_sum(&mw, Json::array(), d, 2, sum));
    render::MorphData withDefaults = d;
    withDefaults.defaultWeights = {0.0f, -2.0f};
    CHECK(render::morph_weight_sum(nullptr, Json::array(), withDefaults, 2, sum));
    CHECK(sum == 2.0f);
    // The sum follows the resolved weights: an entry no target names is not counted, and two targets with one name count it twice (as they
    // blend, which is what the culling box must hold).
    mw.weights = {0.5f, 0.25f};
    mw.names = Json::array({"a"});
    CHECK(render::morph_weight_sum(&mw, Json::array(), d, 2, sum));
    CHECK(sum == 0.5f);
    render::MorphData twice = d;
    twice.names = {"a", "a"};
    CHECK(render::morph_weight_sum(&mw, Json::array(), twice, 2, sum));
    CHECK(sum == 1.0f);
    // Only the targets the image holds count; the mesh's names serve while the component has none.
    CHECK(render::morph_weight_sum(&mw, Json::array(), twice, 1, sum));
    CHECK(sum == 0.5f);
    mw.names = Json::array();
    CHECK(render::morph_weight_sum(&mw, Json::array({"b"}), d, 2, sum));
    CHECK(sum == 0.5f);
}

TEST_CASE("3D morph targets: morph_weight_sum caches the name mapping (same sums, duplicate names, a timing)") {
    render::MorphData d;
    constexpr int kTargets = 52;
    Json names = Json::array();
    for (int t = 0; t < kTargets; ++t) {
        d.names.push_back("t" + std::to_string(t));
        names.push_back("t" + std::to_string(kTargets - 1 - t));  // the component lists them in the reverse order
    }
    d.names[7] = "t3";  // two targets with one name: the weight counts twice
    MorphWeights mw;
    mw.names = names;
    for (int i = 0; i < kTargets; ++i) mw.weights.push_back(i == 48 ? 0.5f : 0.0f);  // names[48] = "t3"
    float cold = 0.0f, warm = 0.0f, other = 0.0f;
    CHECK(render::morph_weight_sum(&mw, Json::array(), d, kTargets, cold));  // builds the cache entry
    CHECK(cold == 1.0f);                                                     // targets 3 and 7
    CHECK(d.sumCache.maps.size() == 1);
    CHECK(render::morph_weight_sum(&mw, Json::array(), d, kTargets, warm));  // served from it
    CHECK(warm == cold);
    CHECK(d.sumCache.maps.size() == 1);
    mw.names = Json::array();  // no names list: the model's order, which needs no entry
    CHECK(render::morph_weight_sum(&mw, Json::array(), d, kTargets, other));
    CHECK(other == 0.5f);
    CHECK(d.sumCache.maps.size() == 1);
    mw.names = Json::array();  // another names list is another entry, with its own answer: weights[48] drives target 10
    for (int i = 0; i < kTargets; ++i) mw.names.push_back(i == 48 ? "t10" : "none");
    CHECK(render::morph_weight_sum(&mw, Json::array(), d, kTargets, other));
    CHECK(other == 0.5f);
    CHECK(d.sumCache.maps.size() == 2);
    // A copy of the data starts with an empty cache and gives the same sums.
    const render::MorphData copy = d;
    CHECK(copy.sumCache.maps.empty());
    float again = 0.0f;
    mw.names = names;
    CHECK(render::morph_weight_sum(&mw, Json::array(), copy, kTargets, again));
    CHECK(again == cold);
    // Rough timing of 200 entities x 2 calls (printed, never asserted).
    const auto t0 = std::chrono::steady_clock::now();
    float acc = 0.0f;
    for (int e = 0; e < 200; ++e)
        for (int pass = 0; pass < 2; ++pass) {
            float s = 0.0f;
            render::morph_weight_sum(&mw, Json::array(), d, kTargets, s);
            acc += s;
        }
    const auto us =
        std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - t0).count();
    CHECK(acc == 400.0f);
    MESSAGE("400 morph_weight_sum calls, 52 targets: " << us << " us");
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
    set_weights(w, q, Json::array({"right", "up"}), {std::numeric_limits<float>::quiet_NaN(), 1.0f});
    CHECK(diff_images(byModelOrder, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
    set_weights(w, q, Json::array({"right", "up", "far"}), {0.0f, 1.0f, std::numeric_limits<float>::infinity()});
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

namespace {
// The quad of morph_quad with `targets` targets named t0, t1, ...; `delta(target, vertex, xyz)` fills each one's position deltas.
void adopt_many_targets(Renderer& r, const std::string& key, int targets,
                        const std::function<float(int, int, int)>& delta) {
    if (RendererTestAccess::find_mesh(r, key)) return;
    render::PreparedMesh m = morph_quad({}, false, false);
    auto d = std::make_shared<render::MorphData>();
    for (int t = 0; t < targets; ++t) d->names.push_back("t" + std::to_string(t));
    d->targets = targets;
    d->vertices = 4;
    d->positions.assign(std::size_t(targets) * 4 * 3, 0.0f);
    for (int t = 0; t < targets; ++t)
        for (int v = 0; v < 4; ++v)
            for (int c = 0; c < 3; ++c) d->positions[std::size_t((t * 4 + v) * 3 + c)] = delta(t, v, c);
    d->defaultWeights.assign(std::size_t(targets), 0.0f);
    m.parts[0].morph = d;
    REQUIRE(RendererTestAccess::adopt_mesh(r, key, m));
}
}  // namespace

TEST_CASE("3D morph targets: a mesh keeps 65 or 256 targets and the last one alone moves the picture (M119)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    const Image flat = g.render(w);
    set_weights(w, q, Json::array({"up"}), {1.0f});
    const Image up = g.render(w);
    REQUIRE(diff_images(flat, up, 1.0f / 255.0f).meanError > 1e-3);
    for (const int targets : {65, 256}) {
        CAPTURE(targets);
        const std::string key = "assets/morph_quad_" + std::to_string(targets) + ".gltf";
        // Only the last target moves the top corners up by 1.
        adopt_many_targets(g.renderer, key, targets, [targets](int t, int v, int c) {
            return t == targets - 1 && v >= 2 && c == 1 ? 1.0f : 0.0f;
        });
        const render::MeshAsset* mesh = RendererTestAccess::find_mesh(g.renderer, key);
        REQUIRE(mesh);
        REQUIRE(mesh->parts[0].morph);
        CHECK(mesh->parts[0].morph->targets == targets);
        w.get<MeshRenderer>(q)->mesh = key;
        set_weights(w, q, Json::array(), {});
        CHECK(diff_images(flat, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
        // By name, and by position in the model's own order.
        set_weights(w, q, Json::array({"t" + std::to_string(targets - 1)}), {1.0f});
        CHECK(diff_images(up, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
        std::vector<float> byPosition(std::size_t(targets), 0.0f);
        byPosition.back() = 1.0f;
        set_weights(w, q, Json::array(), byPosition);
        CHECK(diff_images(up, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
    }
}

TEST_CASE("3D morph targets: with more active than one draw blends, the strongest win and a tie goes by index (M119)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    set_weights(w, q, Json::array({"up"}), {1.0f});
    const Image up = g.render(w);
    set_weights(w, q, Json::array({"right"}), {1.0f});
    const Image right = g.render(w);
    // 70 targets: the first 64 each move the top corners up by 1/64, the last 6 move the right corners right by 1/6.
    adopt_many_targets(g.renderer, "assets/morph_quad_70.gltf", 70, [](int t, int v, int c) {
        if (t < 64) return v >= 2 && c == 1 ? 1.0f / 64.0f : 0.0f;
        return (v == 1 || v == 2) && c == 0 ? 1.0f / 6.0f : 0.0f;
    });
    w.get<MeshRenderer>(q)->mesh = "assets/morph_quad_70.gltf";
    // All 70 at the same weight: the 64 of the lowest index are blended (up by 1), the other 6 not at all.
    set_weights(w, q, Json::array(), std::vector<float>(70, 1.0f));
    CHECK(diff_images(up, g.render(w), 1.0f / 255.0f).meanError < 1e-5);
    // The last 6 weigh more: they are among the 64, and 6 of the weaker ones are not (up by 58/64 of 0.5, right by 1).
    std::vector<float> stronger(70, 0.5f);
    for (std::size_t t = 64; t < 70; ++t) stronger[t] = 1.0f;
    set_weights(w, q, Json::array(), stronger);
    const RedArea mixed = red_area(g.render(w));
    CHECK(mixed.meanX > red_area(up).meanX + 0.5 * (red_area(right).meanX - red_area(up).meanX));
    // A preset that blends one: of equal weights, the lowest index.
    render::QualityLimits limits;
    limits.maxActiveMorphTargets = 1;
    g.renderer.set_quality(limits);
    set_weights(w, q, Json::array({"t69", "t0"}), {1.0f, 1.0f});
    const Image one = g.render(w);
    set_weights(w, q, Json::array({"t0"}), {1.0f});
    const Image first = g.render(w);
    g.renderer.set_quality(render::QualityLimits{});
    CHECK(diff_images(first, one, 1.0f / 255.0f).meanError < 1e-5);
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
    RendererTestAccess::reset_morph_warnings(
        g.renderer);  // the renderer is shared: an earlier test may have used its one warning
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

namespace {

constexpr int kW = 320, kH = 180;

// A renderer of its own, so its histories start empty: `velocity` asks for the motion vectors, `gbuffer` for the thin G-buffer, `view`
// paints a counting debug view (each kept in a probe the test reads back).
struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    Own(Gfx& gx, bool velocity, bool gbuffer = false, DebugView view = DebugView::None) : g(gx) {
        RendererDesc d;
        d.designWidth = kW;
        d.designHeight = kH;
        d.sampleCount = 1;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
        if (!ok) return;
        RendererTestAccess::force_velocity(r, velocity);
        RendererTestAccess::force_gbuffer(r, gbuffer);
        if (view != DebugView::None) {
            RendererTestAccess::force_debug_probe(r, true);
            r.set_debug_view(view);
        }
        ensure_quads(r);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    void frame(World& w) {
        r.begin_frame();
        r.render_world(w, 0.0f);
        r.end_frame();
        g.gpu.end_frame();
    }
};

// One of the probes as floats: 0 the velocity image, 1 the G-buffer's albedo, 2 the debug view.
struct Probe {
    std::vector<float> px;
    int w = 0, h = 0;
    const float* at(int x, int y) const { return &px[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4]; }
    bool moved_none(int x, int y) const {
        return render::VelocityRef::is_none(at(x, y)[0]) || render::VelocityRef::is_none(at(x, y)[1]);
    }
};
Probe read_probe(Own& o, int which) {
    Probe p;
    std::string err;
    const bool ok = which == 0   ? RendererTestAccess::read_velocity(o.r, p.px, p.w, p.h, &err)
                    : which == 1 ? RendererTestAccess::read_gbuffer(o.r, 0, p.px, p.w, p.h, &err)
                                 : RendererTestAccess::read_debug_view(o.r, p.px, p.w, p.h, &err);
    INFO("probe " << which << ": " << err);
    REQUIRE(ok);
    REQUIRE(p.w == kW);
    REQUIRE(p.h == kH);
    REQUIRE(p.px.size() == std::size_t(kW) * std::size_t(kH) * 4);
    return p;
}
// The pixels a mesh covers in that probe: a vector, an albedo written (a = 1), a count of at least one.
int covered(Own& o, int which) {
    const Probe p = read_probe(o, which);
    int n = 0;
    for (int y = 0; y < p.h; ++y)
        for (int x = 0; x < p.w; ++x)
            n += which == 0 ? (p.moved_none(x, y) ? 0 : 1) : (p.at(x, y)[which == 1 ? 3 : 0] > 0.5f ? 1 : 0);
    return n;
}

// The uv (0..1 over the image, y down) of a world point in the picture of `vp`, and its pixel.
Vec2 uv_of(const Mat4& vp, Vec3 q) {
    const Vec4 c = vp * Vec4{q.x, q.y, q.z, 1.0f};
    return {c.x / c.w * 0.5f + 0.5f, 0.5f - c.y / c.w * 0.5f};
}
void pixel_of(const Mat4& vp, Vec3 at, int& x, int& y) {
    const Vec2 uv = uv_of(vp, at);
    x = int(std::floor(uv.x * float(kW)));
    y = int(std::floor(uv.y * float(kH)));
}

bool is_skinned(const char* mesh) { return std::string(mesh).find("_skin") != std::string::npos; }

// A quad of `mesh` facing the camera of morph_scene; a skinned one gets an Animator that keeps it where it is.
Entity add_test_quad(World& w, const char* mesh, Vec3 pos = {0, 0, 0}) {
    Entity q = add_quad(w, mesh, pos);
    if (is_skinned(mesh)) w.add<Animator>(q).palette = {Mat4::translate({0, 0, 0})};
    return q;
}

}  // namespace

TEST_CASE("3D morph targets: a part with alphaMode clip (glTF MASK) blends in the main pass too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    for (const char* mesh : {"assets/morph_quad_clip.gltf", "assets/morph_quad_clip_skin.gltf"}) {
        CAPTURE(mesh);
        World w;
        morph_scene(w);
        Entity q = add_test_quad(w, mesh);
        clear_recent_logs();
        const RedArea base = red_area(g.render(w));
        REQUIRE(base.count > 200);
        set_weights(w, q, Json::array({"up"}), {1.0f});
        const RedArea up = red_area(g.render(w));
        CHECK(error_count() == 0);
        CHECK(double(up.count) / base.count == doctest::Approx(2.0).epsilon(0.08));
        int warnings = 0;
        for (const LogEntry& e : recent_logs(200, LogLevel::Warn))
            if (e.message.find("morph") != std::string::npos) ++warnings;
        CHECK(warnings == 0);
    }
}

TEST_CASE("3D morph targets: a morphed mesh casts the shadow of its blended shape") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    for (const char* mesh : {"assets/morph_quad.gltf", "assets/morph_quad_skin.gltf", "assets/morph_quad_clip.gltf"}) {
        CAPTURE(mesh);
        // A camera looking down at a white floor; a sun at 50 degrees puts the shadow of the quad (2 m up, lying flat) 1.7 m to its side,
        // where the camera sees it next to the quad.
        World w;
        add_camera(w, {0, 8, 0.01f}, {0, 0, 0});
        Entity floor = make(w, "floor", {0, -0.1f, 0});
        w.get<Transform>(floor)->scale = {20, 0.2f, 20};
        auto& fm = w.add<MeshRenderer>(floor);
        fm.mesh = "cube";
        fm.color = Color::white();
        Entity sun = make(w, "sun", {0, 5, 0});
        w.get<Transform>(sun)->rotation = {-50, 0, 0};
        w.add<Light>(sun).type = LightType::Directional;
        w.get<Light>(sun)->intensity = 1.0f;
        Entity q = add_test_quad(w, mesh, {0, 2, 0});
        w.get<Transform>(q)->rotation = {-90, 0, 0};
        // The floor pixels the shadow darkens: the picture with the shadow against the one without.
        auto shadow_area = [&]() {
            w.get<Light>(sun)->castShadows = false;
            const Image lit = g.render(w);
            w.get<Light>(sun)->castShadows = true;
            const Image shaded = g.render(w);
            int n = 0;
            for (std::size_t i = 0; i + 3 < lit.rgba.size(); i += 4) {
                const int a = lit.rgba[i] + lit.rgba[i + 1] + lit.rgba[i + 2];
                const int b = shaded.rgba[i] + shaded.rgba[i + 1] + shaded.rgba[i + 2];
                if (a - b > 3 * 30) ++n;
            }
            return n;
        };
        clear_recent_logs();
        const int base = shadow_area();
        REQUIRE(base > 100);
        set_weights(w, q, Json::array({"right"}), {1.0f});  // twice as wide
        const int right = shadow_area();
        CHECK(error_count() == 0);
        CHECK(double(right) / base == doctest::Approx(2.0).epsilon(0.15));
    }
}

TEST_CASE(
    "3D morph targets: the motion vectors of a weight change, of a weight going back to 0, and the prepass's shape") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (const char* mesh : {"assets/morph_quad.gltf", "assets/morph_quad_skin.gltf", "assets/morph_quad_clip.gltf"}) {
        CAPTURE(mesh);
        Own o(g, true);
        REQUIRE_MESSAGE(o.ok, o.error);
        World w;
        const Entity cam = add_camera(w, {0, 0, 6}, {0, 0, 0});
        const Entity q = add_test_quad(w, mesh);
        clear_recent_logs();
        o.frame(w);  // the base shape
        const int baseCover = covered(o, 0);
        REQUIRE(baseCover > 200);
        Mat4 vp;
        REQUIRE(RendererTestAccess::prev_view_proj(o.r, cam, vp));
        // "far" at 0.05 moves every corner 0.5 m to the right: the quad's pixels hold uvPrev - uvCurr of that translation.
        const Vec3 d{0.5f, 0.0f, 0.0f};
        const Vec2 want{uv_of(vp, {0, 0, 0}).x - uv_of(vp, d).x, uv_of(vp, {0, 0, 0}).y - uv_of(vp, d).y};
        REQUIRE(std::fabs(want.x) > 0.02f);  // the case is not a still one
        auto motion_at = [&](Vec3 at) {
            int x = 0, y = 0;
            pixel_of(vp, at, x, y);
            const Probe p = read_probe(o, 0);
            REQUIRE_FALSE(p.moved_none(x, y));
            return Vec2{p.at(x, y)[0], p.at(x, y)[1]};
        };
        set_weights(w, q, Json::array({"far"}), {0.05f});
        o.frame(w);
        Vec2 got = motion_at(d);
        CHECK(got.x == doctest::Approx(want.x).epsilon(0.0).scale(1.0).epsilon(0.002));
        CHECK(std::fabs(got.y - want.y) < 2.0e-3f);
        // The same weight again: no motion.
        o.frame(w);
        got = motion_at(d);
        CHECK(std::fabs(got.x) < 5.0e-4f);
        CHECK(std::fabs(got.y) < 5.0e-4f);
        // Back to 0: the quad moved back, and the prepass still saw where it was.
        set_weights(w, q, Json::array({"far"}), {0.0f});
        o.frame(w);
        got = motion_at({0, 0, 0});
        CHECK(got.x == doctest::Approx(-want.x).epsilon(0.0).scale(1.0).epsilon(0.002));
        CHECK(std::fabs(got.y + want.y) < 2.0e-3f);
        o.frame(w);
        got = motion_at({0, 0, 0});
        CHECK(std::fabs(got.x) < 5.0e-4f);
        // The prepass draws the blended shape: "up" at 1 doubles what it covers.
        set_weights(w, q, Json::array({"up"}), {1.0f});
        o.frame(w);
        o.frame(w);
        CHECK(double(covered(o, 0)) / baseCover == doctest::Approx(2.0).epsilon(0.08));
        CHECK(error_count() == 0);
    }
}

TEST_CASE("3D morph targets: the thin G-buffer and the overdraw debug view hold the blended shape") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (const char* mesh : {"assets/morph_quad.gltf", "assets/morph_quad_skin.gltf", "assets/morph_quad_clip.gltf"}) {
        for (int which = 1; which <= 2; ++which) {
            CAPTURE(mesh);
            CAPTURE(which);
            Own o(g, false, which == 1, which == 2 ? DebugView::Overdraw : DebugView::None);
            REQUIRE_MESSAGE(o.ok, o.error);
            World w;
            add_camera(w, {0, 0, 6}, {0, 0, 0});
            const Entity q = add_test_quad(w, mesh);
            clear_recent_logs();
            o.frame(w);
            const int base = covered(o, which);
            REQUIRE(base > 200);
            set_weights(w, q, Json::array({"up"}), {1.0f});
            o.frame(w);
            CHECK(double(covered(o, which)) / base == doctest::Approx(2.0).epsilon(0.08));
            CHECK(error_count() == 0);
        }
    }
}

namespace {

// The pixels of `img` that differ from `bg` (a picture of the same view without the mesh).
int area_over(const Image& img, const Image& bg) {
    int n = 0;
    for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) {
        const int d = std::abs(int(img.rgba[i]) - int(bg.rgba[i])) +
                      std::abs(int(img.rgba[i + 1]) - int(bg.rgba[i + 1])) +
                      std::abs(int(img.rgba[i + 2]) - int(bg.rgba[i + 2]));
        if (d > 3 * 20) ++n;
    }
    return n;
}

}  // namespace

TEST_CASE("3D morph targets: a custom material blends in the main pass and the depth prepass, skinned or not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ensure_quads(g);
    for (const char* mesh : {"assets/morph_quad.gltf", "assets/morph_quad_skin.gltf"}) {
        for (const char* material : {"materials/glow.material.json", "materials/wave.material.json"}) {
            CAPTURE(mesh);
            CAPTURE(material);
            World empty;
            morph_scene(empty);
            const Image bg = g.render(empty);
            World w;
            morph_scene(w);
            const Entity q = add_test_quad(w, mesh);
            w.get<MeshRenderer>(q)->material = material;
            clear_recent_logs();
            const int base = area_over(g.render(w), bg);
            REQUIRE(base > 200);
            set_weights(w, q, Json::array({"up"}), {1.0f});
            const int up = area_over(g.render(w), bg);
            CHECK(double(up) / base == doctest::Approx(2.0).epsilon(0.08));
            // The depth prepass (and its motion vectors) of the same frame draw the blended shape too.
            Own o(g, true);
            REQUIRE_MESSAGE(o.ok, o.error);
            World w2;
            morph_scene(w2);
            const Entity q2 = add_test_quad(w2, mesh);
            w2.get<MeshRenderer>(q2)->material = material;
            o.frame(w2);
            const int baseCover = covered(o, 0);
            REQUIRE(baseCover > 200);
            set_weights(w2, q2, Json::array({"up"}), {1.0f});
            o.frame(w2);
            o.frame(w2);
            CHECK(double(covered(o, 0)) / baseCover == doctest::Approx(2.0).epsilon(0.08));
            int warnings = 0;
            for (const LogEntry& e : recent_logs(200, LogLevel::Warn))
                if (e.message.find("morph") != std::string::npos) ++warnings;
            CHECK(warnings == 0);
            CHECK(error_count() == 0);
        }
    }
}

TEST_CASE("3D morph targets: a custom material's motion vectors hold a weight change") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    for (const char* mesh : {"assets/morph_quad.gltf", "assets/morph_quad_skin.gltf"}) {
        CAPTURE(mesh);
        Own o(g, true);
        REQUIRE_MESSAGE(o.ok, o.error);
        World w;
        const Entity cam = add_camera(w, {0, 0, 6}, {0, 0, 0});
        const Entity q = add_test_quad(w, mesh);
        w.get<MeshRenderer>(q)->material = "materials/glow.material.json";
        clear_recent_logs();
        o.frame(w);
        REQUIRE(covered(o, 0) > 200);
        Mat4 vp;
        REQUIRE(RendererTestAccess::prev_view_proj(o.r, cam, vp));
        // "far" at 0.05 moves every corner 0.5 m to the right: the quad's pixels hold uvPrev - uvCurr of that translation.
        const Vec3 d{0.5f, 0.0f, 0.0f};
        const Vec2 want{uv_of(vp, {0, 0, 0}).x - uv_of(vp, d).x, uv_of(vp, {0, 0, 0}).y - uv_of(vp, d).y};
        REQUIRE(std::fabs(want.x) > 0.02f);
        set_weights(w, q, Json::array({"far"}), {0.05f});
        o.frame(w);
        int x = 0, y = 0;
        pixel_of(vp, d, x, y);
        const Probe p = read_probe(o, 0);
        REQUIRE_FALSE(p.moved_none(x, y));
        CHECK(p.at(x, y)[0] == doctest::Approx(want.x).epsilon(0.0).scale(1.0).epsilon(0.002));
        CHECK(std::fabs(p.at(x, y)[1] - want.y) < 2.0e-3f);
        // The same weight again: no motion.
        o.frame(w);
        const Probe still = read_probe(o, 0);
        REQUIRE_FALSE(still.moved_none(x, y));
        CHECK(std::fabs(still.at(x, y)[0]) < 5.0e-4f);
        CHECK(error_count() == 0);
    }
}

TEST_CASE(
    "3D morph targets: a custom material's shadow is the blended shape, with its own shadow program or the engine's") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ensure_quads(g);
    // glow has no shadow program of its own (the engine's morph shadow program casts it); wave has one (vertex()).
    for (const char* material : {"materials/glow.material.json", "materials/wave.material.json"}) {
        for (const char* mesh : {"assets/morph_quad.gltf", "assets/morph_quad_skin.gltf"}) {
            CAPTURE(material);
            CAPTURE(mesh);
            World w;
            add_camera(w, {0, 8, 0.01f}, {0, 0, 0});
            Entity floor = make(w, "floor", {0, -0.1f, 0});
            w.get<Transform>(floor)->scale = {20, 0.2f, 20};
            auto& fm = w.add<MeshRenderer>(floor);
            fm.mesh = "cube";
            fm.color = Color::white();
            Entity sun = make(w, "sun", {0, 5, 0});
            w.get<Transform>(sun)->rotation = {-50, 0, 0};
            w.add<Light>(sun).type = LightType::Directional;
            w.get<Light>(sun)->intensity = 1.0f;
            Entity q = add_test_quad(w, mesh, {0, 2, 0});
            w.get<Transform>(q)->rotation = {-90, 0, 0};
            w.get<MeshRenderer>(q)->material = material;
            auto shadow_area = [&]() {
                w.get<Light>(sun)->castShadows = false;
                const Image lit = g.render(w);
                w.get<Light>(sun)->castShadows = true;
                const Image shaded = g.render(w);
                int n = 0;
                for (std::size_t i = 0; i + 3 < lit.rgba.size(); i += 4) {
                    const int a = lit.rgba[i] + lit.rgba[i + 1] + lit.rgba[i + 2];
                    const int b = shaded.rgba[i] + shaded.rgba[i + 1] + shaded.rgba[i + 2];
                    if (a - b > 3 * 30) ++n;
                }
                return n;
            };
            clear_recent_logs();
            const int base = shadow_area();
            REQUIRE(base > 100);
            set_weights(w, q, Json::array({"right"}), {1.0f});  // twice as wide
            const int right = shadow_area();
            CHECK(error_count() == 0);
            CHECK(double(right) / base == doctest::Approx(2.0).epsilon(0.15));
        }
    }
}

TEST_CASE("3D morph targets: a mode full material has no morph variant: the base shape, one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ensure_quads(g);
    World empty;
    morph_scene(empty);
    const Image bg = g.render(empty);
    World w;
    morph_scene(w);
    const Entity q = add_test_quad(w, "assets/morph_quad.gltf");
    w.get<MeshRenderer>(q)->material = "materials/full_flat.material.json";
    RendererTestAccess::reset_morph_warnings(
        g.renderer);  // the renderer is shared: an earlier test may have used its one warning
    clear_recent_logs();
    const int base = area_over(g.render(w), bg);
    REQUIRE(base > 200);
    set_weights(w, q, Json::array({"up"}), {1.0f});
    g.render(w);
    CHECK(double(area_over(g.render(w), bg)) / base == doctest::Approx(1.0).epsilon(0.05));
    int warnings = 0;
    for (const LogEntry& e : recent_logs(200, LogLevel::Warn))
        if (e.message.find("no morph target variant") != std::string::npos) {
            ++warnings;
            CHECK(e.message.find("materials/full_flat.material.json") != std::string::npos);
        }
    CHECK(warnings == 1);
    CHECK(error_count() == 0);
}

namespace {
int warning_count(const char* needle) {
    int n = 0;
    for (const LogEntry& e : recent_logs(500, LogLevel::Warn))
        if (e.message.find(needle) != std::string::npos) ++n;
    return n;
}
}  // namespace

TEST_CASE("3D morph targets: the program variants of the subsurface, lod and prepass passes are made when asked for") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    render::Gpu* gpu = RendererTestAccess::gpu(g.renderer);
    REQUIRE(gpu);
    for (const bool skinned : {false, true}) {
        CAPTURE(skinned);
        // The subsurface variants are made on first use (sss_ready makes only the plain ones), then the pipelines take them.
        CHECK(gpu->sss_morph_ready(skinned));
        CHECK(gpu->device().state(gpu->sss_pipeline(false, skinned, true)) == gpu::ResourceState::Valid);
        CHECK(gpu->device().state(gpu->sss_pipeline(true, skinned, true)) == gpu::ResourceState::Valid);
        // The lod (dither) variants of the main and the prepass programs.
        CHECK(gpu->morph_ready(skinned, true));
        CHECK(gpu->device().state(gpu->mesh_pipeline(false, false, skinned, {}, {}, false, true, false, true)) ==
              gpu::ResourceState::Valid);
        CHECK(gpu->prepass_morph_ready(skinned, true));
        CHECK(gpu->device().state(gpu->prepass_pipeline(gpu->prepass_target_format(), false, skinned, {}, {}, false,
                                                        true, false, true)) == gpu::ResourceState::Valid);
    }
    CHECK(error_count() == 0);
}

TEST_CASE(
    "3D morph targets: the name map follows a change of MeshRenderer.mesh, and the cache drops what is not used in the "
    "last frames") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_quads(g);
    // A model whose targets have other names than the first one's.
    const char* other = "assets/morph_quad_other_names.gltf";
    if (!RendererTestAccess::find_mesh(g.renderer, other)) {
        render::PreparedMesh m = morph_quad({}, false, false);
        m.parts[0].morph = std::make_shared<render::MorphData>(*m.parts[0].morph);
        const_cast<render::MorphData&>(*m.parts[0].morph).names = {"x", "y", "z"};
        REQUIRE(RendererTestAccess::adopt_mesh(g.renderer, other, m));
    }
    World w;
    morph_scene(w);
    Entity q = add_quad(w, "assets/morph_quad.gltf", {0, 0, 0});
    const RedArea base = red_area(g.render(w));
    REQUIRE(base.count > 200);
    set_weights(w, q, Json::array({"up"}), {1.0f});
    CHECK(double(red_area(g.render(w)).count) / base.count == doctest::Approx(2.0).epsilon(0.08));
    // The same component on the other model: "up" names nothing there, so the quad is drawn plain.
    w.get<MeshRenderer>(q)->mesh = other;
    CHECK(double(red_area(g.render(w)).count) / base.count == doctest::Approx(1.0).epsilon(0.08));
    w.get<MeshRenderer>(q)->mesh = "assets/morph_quad.gltf";
    CHECK(double(red_area(g.render(w)).count) / base.count == doctest::Approx(2.0).epsilon(0.08));

    // The eviction: past the cap the maps not used this frame or the one before go, the others stay (a map that goes is made again on its use).
    std::map<int, render::MorphNameMap> cache;
    for (int i = 0; i < 10; ++i) cache[i].stamp = std::uint64_t(i);  // used in frame i
    render::morph_evict_names(cache, 9, 10);                         // at the cap: nothing goes
    CHECK(cache.size() == 10);
    render::morph_evict_names(cache, 9, 5);  // frame 9 (this one) and 8 (the one before) stay
    CHECK(cache.size() == 2);
    CHECK(cache.count(9) == 1);
    CHECK(cache.count(8) == 1);
    CHECK(cache.count(7) == 0);
    render::morph_evict_names(cache, 20, 5);  // under the cap: nothing goes, however old
    CHECK(cache.size() == 2);
}

TEST_CASE(
    "3D morph targets: when the palette image holds this frame's header but not the frame before's, the part blends "
    "and one warning names the limit") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own o(g, true);
    REQUIRE_MESSAGE(o.ok, o.error);
    World w;
    add_camera(w, {0, 0, 6}, {0, 0, 0});
    // A header of three targets takes 3 texels, this frame's and the frame before's 6: one row of 1024 texels holds 170 of them whole,
    // and the 171st has room for its own 3 texels (1020 + 3) but not for the 3 of the frame before.
    RendererTestAccess::set_palette_row_cap(o.r, 1);
    std::vector<Entity> quads;
    for (int i = 0; i < 171; ++i) quads.push_back(add_test_quad(w, "assets/morph_quad.gltf"));
    for (Entity q : quads) set_weights(w, q, Json::array({"up", "right", "far"}), {0.1f, 0.2f, 0.05f});
    clear_recent_logs();
    o.frame(w);
    for (Entity q : quads) set_weights(w, q, Json::array({"up", "right", "far"}), {0.4f, 0.2f, 0.05f});
    o.frame(w);
    o.frame(w);
    CHECK(error_count() == 0);
    CHECK(warning_count("morph motion is missing") == 1);
    CHECK(warning_count("Too many skinned and morphed meshes") ==
          0);  // every entity's own header fits: the shape blends
    CHECK(warning_count("1024 texels") == 1);
}

TEST_CASE("3D morph targets: past the palette image the part is drawn in its base shape, and the warning names the "
          "limit and how "
          "to raise it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own o(g, false);
    REQUIRE_MESSAGE(o.ok, o.error);
    World w;
    add_camera(w, {0, 0, 6}, {0, 0, 0});
    RendererTestAccess::set_palette_row_cap(o.r, 1);
    for (int i = 0; i < 400; ++i) {  // 2 texels each (one target): 512 fit one row of 1024
        const Entity q = add_test_quad(w, "assets/morph_quad.gltf");
        set_weights(w, q, Json::array({"up"}), {0.5f});
    }
    clear_recent_logs();
    o.frame(w);
    CHECK(warning_count("Too many skinned and morphed meshes") == 0);  // 400 x 2 texels fit
    for (int i = 0; i < 200; ++i) {
        const Entity q = add_test_quad(w, "assets/morph_quad.gltf");
        set_weights(w, q, Json::array({"up"}), {0.5f});
    }
    o.frame(w);
    o.frame(w);
    CHECK(warning_count("Too many skinned and morphed meshes") == 1);
    CHECK(warning_count("1024 texels") == 1);
    CHECK(error_count() == 0);
}

TEST_CASE("3D morph targets: a custom material holds no morph twin text; its first morphed draw reads the twin again") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ensure_quads(g);
    World empty;
    morph_scene(empty);
    const Image bg = g.render(empty);
    World w;
    morph_scene(w);
    const Entity q = add_test_quad(w, "assets/morph_quad.gltf");
    w.get<MeshRenderer>(q)->material = "materials/glow.material.json";
    clear_recent_logs();
    const int base = area_over(g.render(w), bg);
    REQUIRE(base > 200);
    // The material is built and drawn: only the slots its twin has morph programs for and a fingerprint stay, not the (hundreds of KB) text.
    CHECK(RendererTestAccess::material_morph_twin_bytes(g.renderer) < 256);
    const std::uint64_t reads = fs::disk_reads();
    set_weights(w, q, Json::array({"up"}), {1.0f});
    const int up = area_over(g.render(w), bg);
    CHECK(double(up) / base == doctest::Approx(2.0).epsilon(0.08));
    CHECK(fs::disk_reads() > reads);  // the twin file was read again for the morph program
    CHECK(RendererTestAccess::material_morph_twin_bytes(g.renderer) < 256);
    // The program is kept: more frames read nothing again.
    const std::uint64_t after = fs::disk_reads();
    g.render(w);
    CHECK(fs::disk_reads() == after);
    for (const LogEntry& e : recent_logs(200, LogLevel::Warn)) CHECK(e.message.find("morph") == std::string::npos);
    CHECK(error_count() == 0);
}

TEST_CASE("3D morph targets: a twin that changed on disk after the material loaded is not mixed with it: base shape, a "
          "warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ensure_quads(g);
    World empty;
    morph_scene(empty);
    const Image bg = g.render(empty);
    World w;
    morph_scene(w);
    const Entity q = add_test_quad(w, "assets/morph_quad.gltf");
    w.get<MeshRenderer>(q)->material = "materials/glow.material.json";
    const int base = area_over(g.render(w), bg);
    REQUIRE(base > 200);
    // Another build of the material (other textures) takes the file's place before the first morphed draw.
    const std::string file = "materials/glow.material.json." + g.renderer.shader_dialect() + ".shader";
    auto twin = load_json_file(file);
    REQUIRE(twin.ok());
    (*twin)["textures"] = Json::array({"someOtherTexture"});
    const std::string text = twin->dump();
    REQUIRE(fs::write_bytes(file, text.data(), text.size()).ok());
    clear_recent_logs();
    set_weights(w, q, Json::array({"up"}), {1.0f});
    g.render(w);
    CHECK(double(area_over(g.render(w), bg)) / base == doctest::Approx(1.0).epsilon(0.05));
    int warnings = 0;
    for (const LogEntry& e : recent_logs(200, LogLevel::Warn))
        if (e.message.find("changed after the material was loaded") != std::string::npos) ++warnings;
    CHECK(warnings >= 1);  // once per slot that tried (the main pass, and the prepass when it runs)
}
