// Displacement maps (M129.5a, fa/scene/mesh_displacement.h): the drawn silhouette and shadow of a displaced mesh, with
// mesh clusters and with the plain mesh drawn without them. The silhouette is compared with that of a mesh this test
// builds itself from the height function.

#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <limits>
#include <utility>
#include <numbers>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/image.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/mesh_store.h"
#include "gpu/recording_device.h"
#include "renderer_test_access.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kPi = std::numbers::pi_v<float>;

// Bumps around the sphere, none near the poles: each triangle there has its own u at the pole, so the mesh made below
// would open where the height depends on u.
float bumps(float u, float v) {
    const float band = v > 0.2f && v < 0.8f ? std::sin(kPi * 3.0f * (v - 0.2f) / 0.6f) : 0.0f;
    return 0.5f + 0.4f * std::sin(2.0f * kPi * 5.0f * u) * band;
}

void write_picture(const std::string& path, int width, int height, float (*value)(float, float)) {
    Image img;
    img.width = width;
    img.height = height;
    img.rgba.assign(std::size_t(width * height) * 4, 255);
    for (int y = 0; y < height; ++y)
        for (int x = 0; x < width; ++x) {
            const float h = value((float(x) + 0.5f) / float(width), (float(y) + 0.5f) / float(height));
            img.rgba[std::size_t(y * width + x) * 4] = std::uint8_t(std::clamp(h * 255.0f + 0.5f, 0.0f, 255.0f));
        }
    REQUIRE(save_png(img, path).ok());
}

// The sphere with its relief, made here: each triangle of the primitive cut in `cuts` x `cuts`, each point moved along
// the sphere's normal by the height function at its uv.
std::string reference_sphere(World& w, float scale, int cuts) {
    const auto source = displacement::read_source("sphere", ImportLimits{});
    REQUIRE_MESSAGE(source.ok(), (source.ok() ? "" : source.error().message));
    MeshInput in;
    for (std::size_t t = 0; t + 2 < source->indices.size(); t += 3) {
        const std::uint32_t first = std::uint32_t(in.positions.size() / 3);
        const auto at = [&](int i, int j) { return first + std::uint32_t(i * (2 * cuts + 3 - i) / 2 + j); };
        for (int i = 0; i <= cuts; ++i)
            for (int j = 0; j <= cuts - i; ++j) {
                const float b = float(i) / float(cuts), c = float(j) / float(cuts), a = 1.0f - b - c;
                const std::uint32_t ia = source->indices[t], ib = source->indices[t + 1], ic = source->indices[t + 2];
                const Vec3 p = source->positions[ia] * a + source->positions[ib] * b + source->positions[ic] * c;
                const Vec2 uv{source->uv0[ia].x * a + source->uv0[ib].x * b + source->uv0[ic].x * c,
                              source->uv0[ia].y * a + source->uv0[ib].y * b + source->uv0[ic].y * c};
                const Vec3 n = normalize(p);
                const Vec3 moved = p + n * (scale * (bumps(uv.x, uv.y) - 0.5f));
                in.positions.insert(in.positions.end(), {moved.x, moved.y, moved.z});
                in.normals.insert(in.normals.end(), {n.x, n.y, n.z});
            }
        for (int i = 0; i < cuts; ++i)
            for (int j = 0; j < cuts - i; ++j) {
                in.indices.insert(in.indices.end(), {at(i, j), at(i + 1, j), at(i, j + 1)});
                if (j + 1 < cuts - i)
                    in.indices.insert(in.indices.end(), {at(i + 1, j), at(i + 1, j + 1), at(i, j + 1)});
            }
    }
    const auto id = w.meshes().create(in);
    REQUIRE_MESSAGE(id.ok(), (id.ok() ? "" : id.error().message));
    return *id;
}

Entity add_camera(World& w, Vec3 pos, Vec3 rotation = {}) {
    Entity cam = make(w, "cam", pos);
    w.get<Transform>(cam)->rotation = rotation;
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 40;
    // Magenta where no mesh is: the sky a perspective camera draws.
    w.settings().skyColor = w.settings().horizonColor = Color{1, 0, 1, 1};
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.35f, 1};
    return cam;
}

struct Restore {
    ~Restore() {
        gfx().renderer.set_mesh_clusters(false, 1.0f);
        gfx().renderer.set_gpu_driven(false);
        gfx().renderer.clear_asset_cache();
    }
};

// Frames until the relief is made and, with clusters, on the GPU with the pages the view asks for.
Image settled(Gfx& g, World& w, bool clusters) {
    g.renderer.set_gpu_driven(clusters);
    g.renderer.set_mesh_clusters(clusters, 0.5f);
    Image img = g.render(w);
    g.renderer.wait_displacements();
    REQUIRE_FALSE(g.renderer.displacements_loading());
    for (int i = 0; i < 3000; ++i) {
        img = g.render(w);
        if (!clusters || g.renderer.stats().clusterInstances > 0) break;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    g.renderer.begin_cluster_capture();
    for (int round = 0; round < 64 && g.renderer.complete_mesh_clusters() > 0; ++round) img = g.render(w);
    g.renderer.end_cluster_capture();
    for (int i = 0; i < 3; ++i) img = g.render(w);
    return img;
}

bool background(const Image& img, int x, int y) {
    const std::uint8_t* p = &img.rgba[std::size_t(y * img.width + x) * 4];
    return p[0] > 200 && p[1] < 60 && p[2] > 200;
}

// Pixels of one picture's surface further than one pixel from any pixel of the other's, both ways.
int apart(const Image& a, const Image& b) {
    int n = 0;
    for (const auto& [from, to] : {std::pair(&a, &b), std::pair(&b, &a)})
        for (int y = 1; y + 1 < from->height; ++y)
            for (int x = 1; x + 1 < from->width; ++x) {
                if (background(*from, x, y) == background(*to, x, y)) continue;
                bool near1 = false;
                for (int dy = -1; dy <= 1; ++dy)
                    for (int dx = -1; dx <= 1; ++dx)
                        near1 = near1 || background(*to, x + dx, y + dy) == background(*from, x, y);
                n += near1 ? 0 : 1;
            }
    return n;
}

int surface(const Image& img) {
    int n = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) n += background(img, x, y) ? 0 : 1;
    return n;
}

float brightness(const Image& img, int x, int y) {
    const std::uint8_t* p = &img.rgba[std::size_t(y * img.width + x) * 4];
    return float(p[0]) + float(p[1]) + float(p[2]);
}

// A ridge along the middle of the picture.
float ridge(float u, float) { return std::max(0.0f, 1.0f - std::fabs(u - 0.5f) / 0.03f) * 0.5f + 0.5f; }

}  // namespace

TEST_CASE(
    "displacement: the silhouette of a displaced sphere is that of the height function, with and without clusters") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    const Restore restore;
    g.renderer.clear_asset_cache();
    write_picture("assets/dp_bumps.png", 512, 256, bumps);
    const float scale = 0.3f;

    World want;
    add_camera(want, {0, 0, 2.2f});
    const Entity ref = make(want, "ref", {0, 0, 0});
    auto& rm = want.add<MeshRenderer>(ref);
    rm.mesh = reference_sphere(want, scale, 12);
    g.renderer.set_gpu_driven(false);
    g.renderer.set_mesh_clusters(false, 1.0f);
    Image expected;
    for (int i = 0; i < 3; ++i) expected = g.render(want);

    World w;
    add_camera(w, {0, 0, 2.2f});
    const Entity ball = make(w, "ball", {0, 0, 0});
    auto& m = w.add<MeshRenderer>(ball);
    m.mesh = "sphere";
    Image flat;
    for (int i = 0; i < 3; ++i) flat = g.render(w);
    REQUIRE(background(flat, 0, 0));
    CHECK(apart(expected, flat) > 100);  // the relief shows in the reference's silhouette
    m.displacementMap = "assets/dp_bumps.png";
    m.displacementScale = scale;
    m.displacementError = 0.002f;

    const Image plain = settled(g, w, false);
    CHECK(g.renderer.stats().clusterInstances == 0);
    CHECK(surface(plain) > 0);
    CHECK(apart(expected, plain) == 0);

    const gpu::Features features = RendererTestAccess::device(g.renderer)->features();
    if (!features.compute || !features.drawIndirect) {
        MESSAGE("no compute or indirect draws here: the clusters are not drawn");
        return;
    }
    const Image clustered = settled(g, w, true);
    CHECK(g.renderer.stats().clusterInstances > 0);
    CHECK(apart(expected, clustered) == 0);
}

TEST_CASE("displacement: a ridge casts its shadow, with and without clusters") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    const Restore restore;
    g.renderer.clear_asset_cache();
    write_picture("assets/dp_ridge.png", 256, 16, ridge);

    World w;
    add_camera(w, {0, 0, 6}, {0, 0, 0});
    const Entity sun = make(w, "sun", {0, 0, 4});
    w.get<Transform>(sun)->rotation = {0, 75, 0};  // from the right, 15 degrees above the wall
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
    // A wall facing the camera: a cube 4 x 4 x 0.2.
    const Entity wall = make(w, "wall", {0, 0, 0});
    w.get<Transform>(wall)->scale = {4, 4, 0.2f};
    auto& m = w.add<MeshRenderer>(wall);
    m.mesh = "cube";
    m.color = Color{0.8f, 0.8f, 0.8f, 1};

    const Image flat = settled(g, w, false);
    // Left of the ridge, where its shadow falls: the sun comes from the right.
    const int x = flat.width / 2 - flat.height / 12, lit = flat.width / 2 + flat.height / 4, y = flat.height / 2;
    REQUIRE(background(flat, 0, 0));
    REQUIRE_FALSE(background(flat, x, y));
    CHECK(std::fabs(brightness(flat, x, y) - brightness(flat, lit, y)) < 30.0f);

    m.displacementMap = "assets/dp_ridge.png";
    m.displacementScale = 1.6f;  // of the cube's own size: 0.16 m after the wall's 0.2 of depth
    m.displacementError = 0.004f;
    const Image plain = settled(g, w, false);
    CHECK(brightness(plain, x, y) < brightness(flat, x, y) * 0.7f);
    CHECK(brightness(plain, lit, y) > brightness(flat, lit, y) * 0.85f);

    const gpu::Features features = RendererTestAccess::device(g.renderer)->features();
    if (!features.compute || !features.drawIndirect) return;
    const Image clustered = settled(g, w, true);
    CHECK(g.renderer.stats().clusterInstances > 0);
    CHECK(brightness(clustered, x, y) < brightness(flat, x, y) * 0.7f);
    CHECK(brightness(clustered, lit, y) > brightness(flat, lit, y) * 0.85f);
}

// The traced world is made of distance fields, which a mesh with no file to read gets from the triangles of its own job.
// The debug view shows the light the surfaces give back, so the sun's shadow there is the software one.
TEST_CASE("displacement: the software rays see the relief, and its ridge shades the light they give back") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!g.renderer.supports("softwareRays")) {
        MESSAGE("skipped: this backend does not run softwareRays (render.supports)");
        return;
    }
    const Restore restore;
    struct View {
        ~View() { gfx().renderer.set_debug_view(DebugView::None); }
    } const view;
    g.renderer.clear_asset_cache();
    write_picture("assets/dp_ridge.png", 256, 16, ridge);

    World w;
    add_camera(w, {0, 0, 6}, {0, 0, 0});
    w.settings().ambientLight = w.settings().skyColor = w.settings().horizonColor = Color{0, 0, 0, 1};
    w.settings().softwareRays = SoftwareRays::On;
    const Entity sun = make(w, "sun", {0, 0, 4});
    w.get<Transform>(sun)->rotation = {0, 75, 0};  // from the right, 15 degrees above the wall
    w.add<Light>(sun).type = LightType::Directional;
    const Entity wall = make(w, "wall", {0, 0, 0});
    w.get<Transform>(wall)->scale = {4, 4, 0.2f};
    auto& m = w.add<MeshRenderer>(wall);
    m.mesh = "cube";
    m.color = Color{0.8f, 0.8f, 0.8f, 1};

    g.renderer.set_debug_view(DebugView::SoftwareCache);
    const auto traced = [&] {
        Image img = g.render(w);
        g.renderer.wait_displacements();
        for (int i = 0; i < 90; ++i) img = g.render(w);
        return img;
    };
    const Image flat = traced();
    const int y = flat.height / 2, x = flat.width / 2 - flat.height / 6, lit = flat.width / 2 + flat.height / 4;
    MESSAGE("flat: " << brightness(flat, x, y) << " beside " << brightness(flat, lit, y));
    REQUIRE(brightness(flat, lit, y) > 100.0f);
    CHECK(brightness(flat, x, y) > brightness(flat, lit, y) * 0.85f);

    m.displacementMap = "assets/dp_ridge.png";
    m.displacementScale = 3.2f;  // of the cube's own size: 0.32 m over the wall's face
    m.displacementError = 0.004f;
    const Image moved = traced();
    MESSAGE("relief: " << brightness(moved, x, y) << " beside " << brightness(moved, lit, y));
    CHECK(brightness(moved, x, y) < brightness(flat, x, y) * 0.5f);
    CHECK(brightness(moved, lit, y) > brightness(flat, lit, y) * 0.85f);
    CHECK(g.renderer.software_rays_stats().fields == 1);
}

TEST_CASE("displacement on a GPU: a value that keeps changing bakes nothing, keeps the last surface and is forgotten") {
    Gfx& g = gfx();
    Restore restore;
    write_picture("assets/dp_bumps.png", 128, 128, bumps);
    World w;
    add_camera(w, {0, 0, 2.6f});
    const Entity ball = make(w, "ball", {0, 0, 0});
    auto& m = w.add<MeshRenderer>(ball);
    m.mesh = "sphere";
    const Image flat = settled(g, w, false);
    m.displacementMap = "assets/dp_bumps.png";
    m.displacementScale = 0.3f;
    const Image first = settled(g, w, false);
    REQUIRE(apart(flat, first) > 20);

    // As a slider being dragged: another value in every frame.
    const std::uint64_t bakes = g.renderer.displacement_bakes();
    Image dragged;
    for (int i = 1; i <= 60; ++i) {
        w.get<MeshRenderer>(ball)->displacementScale = 0.3f + 0.0001f * float(i);
        dragged = g.render(w);
        if (i == 1 || i == 60) CHECK(apart(first, dragged) == 0);  // the surface it had, not the flat mesh
    }
    CHECK(g.renderer.displacement_bakes() == bakes);
    CHECK(g.renderer.displacement_entries() > 60);
    g.renderer.wait_displacements();
    for (int i = 0; i < 700; ++i) g.render(w);
    CHECK(g.renderer.displacement_entries() == 2);  // the pair drawn and what asked for it

    // Not a number: drawn flat, and asked once however many frames pass.
    w.get<MeshRenderer>(ball)->displacementScale = std::numeric_limits<float>::quiet_NaN();
    for (int i = 0; i < 700; ++i) g.render(w);
    CHECK(g.renderer.displacement_entries() == 1);
    CHECK(apart(flat, g.render(w)) == 0);
}

TEST_CASE("displacement on a GPU: a finished mesh goes up a piece a frame and is switched to when it is whole") {
    Gfx& g = gfx();
    Restore restore;
    struct Budget {
        ~Budget() {
            gfx().renderer.set_displacement_upload_budget(4u << 20);
            gfx().renderer.set_geometry_pool(false);
        }
    } const budget;
    write_picture("assets/dp_bumps.png", 128, 128, bumps);
    for (const bool pool : {false, true}) {
        CAPTURE(pool);
        g.renderer.clear_asset_cache();
        g.renderer.set_geometry_pool(pool);
        g.renderer.set_displacement_upload_budget(4u << 20);
        World w;
        add_camera(w, {0, 0, 2.6f});
        const Entity ball = make(w, "ball", {0, 0, 0});
        w.add<MeshRenderer>(ball).mesh = "sphere";
        const Image flat = settled(g, w, false);
        const std::uint32_t alone = g.renderer.geometry_pool_stats().meshes;  // the flat meshes
        CHECK((alone > 0) == pool);
        w.get<MeshRenderer>(ball)->displacementMap = "assets/dp_bumps.png";
        w.get<MeshRenderer>(ball)->displacementScale = 0.3f;
        const Image moved = settled(g, w, false);
        REQUIRE(apart(flat, moved) > 20);
        CHECK(g.renderer.geometry_pool_stats().meshes == (pool ? alone + 1 : 0));

        g.renderer.clear_asset_cache();
        g.renderer.set_displacement_upload_budget(4u << 10);
        int frames = 0, flatFrames = 0;
        Image img = g.render(w);
        for (; g.renderer.displacements_loading() && frames < 5000; ++frames) {
            img = g.render(w);
            // Never half a mesh: the flat one, or a whole displaced one.
            const bool stillFlat = apart(flat, img) == 0;
            flatFrames += stillFlat ? 1 : 0;
            if (!stillFlat) REQUIRE(apart(moved, img) == 0);
        }
        // The upload took frames: many of them, in pieces no larger than the budget, in the pool's pages and in
        // buffers of the mesh's own alike.
        CHECK(flatFrames >= 20);
        CHECK(frames > flatFrames);
        CHECK(apart(moved, g.render(w)) == 0);

        // Given up halfway: nothing asks for it any more, and what was up goes.
        g.renderer.clear_asset_cache();
        for (int i = 0; i < 2; ++i) g.render(w);
        REQUIRE(g.renderer.displacements_loading());
        w.get<MeshRenderer>(ball)->displacementMap.clear();
        for (int i = 0; i < 60; ++i) g.render(w);
        CHECK(g.renderer.geometry_pool_stats().meshes == alone);
        // Dropped halfway: the flat mesh it takes its materials from is loaded again.
        w.get<MeshRenderer>(ball)->displacementMap = "assets/dp_bumps.png";
        for (int i = 0; i < 2; ++i) g.render(w);
        g.renderer.set_geometry_pool(!pool);
        CHECK(apart(flat, g.render(w)) == 0);
        g.renderer.wait_displacements();
        CHECK(apart(moved, g.render(w)) == 0);
    }
}
