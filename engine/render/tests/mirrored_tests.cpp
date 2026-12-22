// A mesh under a mirroring transform (a negative determinant: scale -1 on one axis, or a mirrored parent) has its triangles wound the
// other way round on screen: the renderer takes the pipeline of the other front face for it, so it looks like the mirror image of the
// plain one. Every case draws a one-sided mesh that is not its own mirror image, and compares the picture of the mirrored scene with
// the flipped picture of the plain scene.
#include "test_util.h"

#include <cmath>
#include <cstdint>
#include <string>
#include <utility>
#include <vector>

#include "fa/scene/animation.h"
#include "fa/scene/postprocess.h"
#include "render_internal.h"
#include "render_scene.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr const char* kL = "assets/mirror_l.gltf";           // one-sided, opaque
constexpr const char* kLClip = "assets/mirror_l_clip.gltf";  // the same with alphaMode "clip" (glTF MASK)
constexpr const char* kNormal = "assets/mirror_normal.png";
constexpr const char* kHoles = "assets/mirror_holes.png";
constexpr const char* kRig = "assets/mirror_rig.gltf";

// An "L" that faces +Z, turned about Y (z = 0.4 x), with one front side only.
render::PreparedMesh one_sided_l(bool clip) {
    render::PreparedMesh m;
    render::PreparedPart part;
    const float len = std::sqrt(1.16f);
    const auto quad = [&](float x0, float x1, float y0, float y1) {
        const std::uint32_t base = std::uint32_t(part.verts.size());
        const float xy[4][2] = {{x0, y0}, {x1, y0}, {x1, y1}, {x0, y1}};
        for (const auto& p : xy) {
            render::MeshVertex v{};
            v.px = p[0];
            v.py = p[1];
            v.pz = 0.4f * p[0];
            v.nx = -0.4f / len;
            v.nz = 1.0f / len;
            v.u = p[0] + 0.6f;
            v.v = 0.8f - p[1];
            v.tx = 1.0f / len;
            v.tz = 0.4f / len;
            part.verts.push_back(v);
        }
        for (std::uint32_t i : {0u, 1u, 2u, 0u, 2u, 3u}) part.idx.push_back(base + i);
    };
    quad(-0.6f, -0.2f, -0.8f, 0.8f);
    quad(-0.2f, 0.6f, -0.8f, -0.4f);
    part.material.bmin = m.bmin = {-0.6f, -0.8f, -0.24f};
    part.material.bmax = m.bmax = {0.6f, 0.8f, 0.24f};
    part.material.hasUv = true;
    part.material.alphaClip = clip;
    m.parts.push_back(std::move(part));
    return m;
}

void prepare_assets(Gfx& g) {
    for (const auto& [key, clip] : {std::pair<const char*, bool>{kL, false}, {kLClip, true}}) {
        if (RendererTestAccess::find_mesh(g.renderer, key)) continue;
        render::PreparedMesh m = one_sided_l(clip);
        REQUIRE(RendererTestAccess::adopt_mesh(g.renderer, key, m));
    }
    Image normal, holes;
    normal.width = normal.height = holes.width = holes.height = 8;
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 8; ++x) {
            // a tilt along the tangent and the bitangent: both must mirror with the mesh
            normal.rgba.insert(normal.rgba.end(), {200, 190, 220, 255});
            const std::uint8_t a = (x < 3 && y < 3) ? 0 : 255;
            holes.rgba.insert(holes.rgba.end(), {255, 255, 255, a});
        }
    REQUIRE(save_png(normal, kNormal).ok());
    REQUIRE(save_png(holes, kHoles).ok());
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    const std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text(kRig, text).ok());
}

// How the things of a scene are turned around.
enum class Mirror {
    None,             // the plain scene at x
    Object,           // each thing at -x with scale -1
    Parent,           // each thing under one parent of scale -1
    Twice,            // at -x with scale -1 under a parent of scale -1: the plain thing again, at x
    Camera,           // the plain scene seen by a mirrored camera
    CameraAndObject,  // Object seen by a mirrored camera: the picture of the plain scene again
};

struct Look {
    std::string mesh = kL;
    Color color = Color::hex(0xd08040);
    float transmission = 0.0f;
    bool clip = false, rig = false, shadows = true, ssao = false;
    std::vector<float> xs{0.9f};
    std::vector<bool> flipped;  // per thing: whether `mirror` applies to it (all when empty)
};

void add_things(World& w, const Look& look, Mirror mirror) {
    const auto light = [&](LightType type, Vec3 pos, Vec3 rot, float intensity) {
        Entity e = make(w, "light", pos);
        w.get<Transform>(e)->rotation = rot;
        auto& l = w.add<Light>(e);
        l.type = type;
        l.intensity = intensity;
        l.range = 12;
        l.castShadows = look.shadows;
    };
    // every light is its own mirror image: at x = 0, with no yaw
    light(LightType::Directional, {0, 5, 0}, {-45, 0, 0}, 0.7f);
    light(LightType::Spot, {0, 2.5f, 2}, {-50, 0, 0}, 2.0f);
    light(LightType::Point, {0, 0.6f, 1.2f}, {0, 0, 0}, 0.6f);
    Entity cam = make(w, "cam", {0, 0.8f, 4});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Camera>(cam)->fov = 60;
    w.get<Transform>(cam)->rotation = {-10, 0, 0};
    if (mirror == Mirror::Camera || mirror == Mirror::CameraAndObject) w.get<Transform>(cam)->scale = {-1, 1, 1};
    Entity floor = make(w, "floor", {0, -1.0f, 0});
    w.get<Transform>(floor)->scale = {8, 1, 8};
    w.add<MeshRenderer>(floor).mesh = "plane";
    if (look.ssao) w.add<PostProcess>(make(w, "post")).ssaoEnabled = true;

    Entity parent = kNullEntity;
    if (mirror == Mirror::Parent || mirror == Mirror::Twice) {
        parent = make(w, "parent");
        w.get<Transform>(parent)->scale = {-1, 1, 1};
    }
    for (std::size_t i = 0; i < look.xs.size(); ++i) {
        const bool apply = look.flipped.empty() || look.flipped[i];
        const float x = look.xs[i];
        Entity e = make(w, "thing", {x, 0, 0});
        Transform& t = *w.get<Transform>(e);
        if ((mirror == Mirror::Object || mirror == Mirror::CameraAndObject) && apply) {
            t.position.x = -x;
            t.scale = {-1, 1, 1};
        } else if (mirror == Mirror::Twice) {
            t.scale = {-1, 1, 1};  // the parent mirrors the position back: at -x in the world
        }
        if (parent != kNullEntity) w.set_parent(e, parent);
        auto& mr = w.add<MeshRenderer>(e);
        mr.color = look.color;
        if (look.rig) {
            mr.mesh = kRig;
            w.add<Animator>(e).clip = "Bend";
        } else {
            mr.mesh = look.clip ? kLClip : look.mesh;
            mr.normalMap = kNormal;
            mr.transmission = look.transmission;
            if (look.clip) mr.texture = kHoles;
        }
    }
    if (look.rig) {
        update_animators(w, 0.0f);
        update_animators(w, 0.5f);
    }
}

Image draw(Gfx& g, const Look& look, Mirror mirror) {
    World w;
    add_things(w, look, mirror);
    return g.render(w);
}

Image flipped(const Image& in) {
    Image out = in;
    for (int y = 0; y < in.height; ++y)
        for (int x = 0; x < in.width; ++x)
            for (int c = 0; c < 4; ++c)
                out.rgba[(std::size_t(y) * in.width + x) * 4 + c] =
                    in.rgba[(std::size_t(y) * in.width + (in.width - 1 - x)) * 4 + c];
    return out;
}

// `a` and `b` show the same picture, up to the pixels of an edge that fall on the other side.
void check_same(const Image& a, const Image& b) {
    const ImageDiff d = diff_images(a, b, 8.0f / 255.0f);
    CHECK(d.sameSize);
    CHECK(d.meanError < 0.002);
    CHECK(d.differingPixels < std::size_t(a.width * a.height) / 200);
}

// The things of `look` are in the picture at all: it differs from the same scene without them.
void check_seen(Gfx& g, const Image& with, Look look) {
    look.xs.clear();
    look.rig = false;
    CHECK(diff_images(with, draw(g, look, Mirror::None), 8.0f / 255.0f).differingPixels > 600);
}

}  // namespace

TEST_CASE("mirrored: a mesh with a negative scale looks like the mirror image of the plain one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    prepare_assets(g);
    Look look;
    SUBCASE("opaque, shadows of a sun, a spot and a point light") {}
    SUBCASE("clip: the depth of its shadow and its holes") { look.clip = true; }
    SUBCASE("blended") { look.color.a = 0.6f; }
    SUBCASE("transmission") { look.transmission = 0.8f; }
    SUBCASE("with ambient occlusion, which reads the depth and normal prepass") { look.ssao = true; }
    SUBCASE("skinned") {
        look.rig = true;
        look.shadows = false;
    }
    const Image plain = draw(g, look, Mirror::None);
    check_seen(g, plain, look);
    const Image want = flipped(plain);
    CHECK(diff_images(plain, want, 8.0f / 255.0f).differingPixels > 600);  // the scene is not its own mirror image
    check_same(draw(g, look, Mirror::Object), want);
    check_same(draw(g, look, Mirror::Parent), want);
    // two mirrors cancel: a parent and a child of scale -1 show the plain mesh, on the parent's side
    Look moved = look;
    for (float& x : moved.xs) x = -x;
    check_same(draw(g, look, Mirror::Twice), draw(g, moved, Mirror::None));
}

TEST_CASE("mirrored: instances of one mesh are batched by the sign of their matrix, each drawn from outside") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    prepare_assets(g);
    Look look;
    look.xs = {-2.1f, -0.6f, 0.6f, 2.1f};
    const Image plain = draw(g, look, Mirror::None);
    CHECK(g.renderer.stats().meshBatches == 2);  // the floor and the four
    Look mirrored = look;
    check_same(draw(g, mirrored, Mirror::Object), flipped(plain));
    CHECK(g.renderer.stats().meshBatches == 2);

    // The two in the middle mirrored (each moves to the other's place), the two outside plain: two batches of the mesh, and each
    // column of the picture is that of the scene where everything, or nothing, is mirrored. No shadows: they would cross columns.
    look.shadows = false;
    Look mixed = look;
    mixed.flipped = {false, true, true, false};
    const Image half = draw(g, mixed, Mirror::Object);
    CHECK(g.renderer.stats().meshBatches == 3);
    CHECK(g.renderer.stats().meshes == 5);
    const Image none = draw(g, look, Mirror::None), every = draw(g, look, Mirror::Object);
    // the columns from x0 to x1 of the middle row of things
    const auto columns = [](const Image& img, int x0, int x1) {
        Image out;
        out.width = x1 - x0;
        out.height = img.height;
        for (int y = 0; y < img.height; ++y) {
            const std::uint8_t* row = &img.rgba[std::size_t(y) * img.width * 4];
            out.rgba.insert(out.rgba.end(), row + x0 * 4, row + x1 * 4);
        }
        return out;
    };
    check_same(columns(half, 107, 213), columns(every, 107, 213));
    check_same(columns(half, 0, 107), columns(none, 0, 107));
    check_same(columns(half, 213, 320), columns(none, 213, 320));
    CHECK(diff_images(columns(none, 107, 213), columns(every, 107, 213), 8.0f / 255.0f).differingPixels > 200);
}

TEST_CASE("mirrored: a mirrored camera shows the mirror image, and a mirrored mesh under it winds as a plain one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    prepare_assets(g);
    Look look;
    const Image plain = draw(g, look, Mirror::None);
    check_same(draw(g, look, Mirror::Camera), flipped(plain));
    check_same(draw(g, look, Mirror::CameraAndObject), plain);
}

TEST_CASE("mirrored: the pipelines of the other winding are cached like any other") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    prepare_assets(g);
    render::Gpu& gpu = *RendererTestAccess::gpu(g.renderer);
    Look look;
    look.ssao = true;
    draw(g, look, Mirror::None);
    draw(g, look, Mirror::Object);
    const std::uint64_t made = gpu.pipelines_made();
    draw(g, look, Mirror::None);
    draw(g, look, Mirror::Twice);
    draw(g, look, Mirror::Object);
    CHECK(gpu.pipelines_made() == made);
}
