// The coarse geometry rays trace for a model drawn as clusters (M129.4b2, ray_proxy.h). The raster is the same in every
// picture compared (the meshes are drawn whole: no render.gpuDriven), so what differs is what the rays hit.

#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/jobs.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"
#include "ray_proxy.h"
#include "render_internal.h"
#include "renderer_test_access.h"
#include "rt_scene.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr int kCells = 200;  // 80,000 triangles: four times what its proxy may hold

// A floor of 12 x 12 m with bumps of `bump` metres, as a glTF with its cluster file; returns the asset's path.
std::string write_floor(float bump = 0.01f, const std::string& name = "rp_floor") {
    std::vector<float> pos, nrm;
    std::vector<std::uint32_t> indices;
    for (int z = 0; z <= kCells; ++z)
        for (int x = 0; x <= kCells; ++x) {
            const float u = float(x) / float(kCells) * 12.0f - 6.0f, v = float(z) / float(kCells) * 12.0f - 6.0f;
            const float h = bump * std::sin(u * 9.0f) * std::sin(v * 7.0f);
            const Vec3 n = normalize(Vec3{-9.0f * bump * std::cos(u * 9.0f) * std::sin(v * 7.0f), 1.0f,
                                          -7.0f * bump * std::sin(u * 9.0f) * std::cos(v * 7.0f)});
            pos.insert(pos.end(), {u, h, v});
            nrm.insert(nrm.end(), {n.x, n.y, n.z});
        }
    const std::uint32_t row = kCells + 1;
    for (std::uint32_t z = 0; z < kCells; ++z)
        for (std::uint32_t x = 0; x < kCells; ++x) {
            const std::uint32_t a = z * row + x, b = a + row;
            indices.insert(indices.end(), {a, b, a + 1, a + 1, b, b + 1});
        }
    const std::size_t positionBytes = pos.size() * 4, normalBytes = nrm.size() * 4, indexBytes = indices.size() * 4;
    std::string bin(reinterpret_cast<const char*>(pos.data()), positionBytes);
    bin.append(reinterpret_cast<const char*>(nrm.data()), normalBytes);
    bin.append(reinterpret_cast<const char*>(indices.data()), indexBytes);
    const std::size_t vertices = pos.size() / 3;
    const Json views =
        Json::array({Json{{"buffer", 0}, {"byteOffset", 0}, {"byteLength", positionBytes}},
                     Json{{"buffer", 0}, {"byteOffset", positionBytes}, {"byteLength", normalBytes}},
                     Json{{"buffer", 0}, {"byteOffset", positionBytes + normalBytes}, {"byteLength", indexBytes}}});
    Json accessors =
        Json::array({Json{{"bufferView", 0}, {"componentType", 5126}, {"count", vertices}, {"type", "VEC3"}},
                     Json{{"bufferView", 1}, {"componentType", 5126}, {"count", vertices}, {"type", "VEC3"}},
                     Json{{"bufferView", 2}, {"componentType", 5125}, {"count", indices.size()}, {"type", "SCALAR"}}});
    accessors[0]["min"] = {-6.0, -double(bump), -6.0};
    accessors[0]["max"] = {6.0, double(bump), 6.0};
    const Json primitive{{"attributes", Json{{"POSITION", 0}, {"NORMAL", 1}}}, {"indices", 2}, {"material", 0}};
    const Json gltf{
        {"asset", Json{{"version", "2.0"}}},
        {"scene", 0},
        {"scenes", Json::array({Json{{"nodes", {0}}}})},
        {"nodes", Json::array({Json{{"mesh", 0}}})},
        {"materials", Json::array({Json{{"pbrMetallicRoughness", Json{{"baseColorFactor", {0.8, 0.8, 0.75, 1}},
                                                                      {"metallicFactor", 0},
                                                                      {"roughnessFactor", 0.9}}}}})},
        {"meshes", Json::array({Json{{"primitives", Json::array({primitive})}}})},
        {"buffers", Json::array({Json{{"byteLength", bin.size()}, {"uri", name + ".bin"}}})},
        {"bufferViews", views},
        {"accessors", accessors}};
    const std::string path = "assets/" + name + ".gltf";
    REQUIRE(fs::write_text("assets/" + name + ".bin", bin).ok());
    REQUIRE(fs::write_text(path, gltf.dump()).ok());
    auto made = clusters::cluster_model(path, clusters::Mode::On, ImportLimits{});
    REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
    REQUIRE_MESSAGE(!made->file.empty(), made->why);
    return path;
}

// A box standing on the floor, a low sun to its side and a mirror behind it.
void build_scene(World& w, const std::string& floor) {
    const auto mesh = [&](const char* name, const std::string& asset, Vec3 pos, Vec3 scale, Color color) {
        const Entity e = make(w, name, pos);
        w.get<Transform>(e)->scale = scale;
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = asset;
        m.color = color;
        return e;
    };
    mesh("floor", floor, {0, 0, 0}, {1, 1, 1}, Color::white());
    mesh("box", "cube", {0, 0.5f, 0}, {1, 1, 1}, Color::hex(0xd04030));
    const Entity mirror = mesh("mirror", "cube", {0, 0.9f, -2.0f}, {5, 1.8f, 0.2f}, Color::hex(0xe0e0e0));
    w.get<MeshRenderer>(mirror)->metallic = 1.0f;
    w.get<MeshRenderer>(mirror)->roughness = 0.02f;

    const Entity cam = make(w, "cam", {0.5f, 2.6f, 3.4f});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 50;
    w.get<Transform>(cam)->rotation = {-34, 6, 0};
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-35, 55, 0};
    auto& light = w.add<Light>(sun);
    light.type = LightType::Directional;
    light.castShadows = true;
    w.settings().ambientLight = Color{0.25f, 0.25f, 0.3f, 1};
}

render::RayTracingSettings hard_rays() {
    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    rt.reflections = true;
    return rt;
}

// Pixels of `got` darker (or, `brighter`, brighter) than every pixel of `want` at most one away, by more than `by`.
int beyond(const Image& want, const Image& got, int by, bool brighter) {
    int n = 0;
    for (int y = 0; y < got.height; ++y)
        for (int x = 0; x < got.width; ++x) {
            const auto luma = [](const Image& img, int u, int v) {
                const std::uint8_t* p = &img.rgba[std::size_t(v * img.width + u) * 4];
                return int(p[0]) + int(p[1]) + int(p[2]);
            };
            const int value = luma(got, x, y);
            int lo = 1000, hi = 0;
            for (int dy = -1; dy <= 1; ++dy)
                for (int dx = -1; dx <= 1; ++dx) {
                    const int other =
                        luma(want, std::clamp(x + dx, 0, got.width - 1), std::clamp(y + dy, 0, got.height - 1));
                    lo = std::min(lo, other);
                    hi = std::max(hi, other);
                }
            n += (brighter ? value - hi : lo - value) > 3 * by ? 1 : 0;
        }
    return n;
}

}  // namespace

TEST_CASE("ray proxies: the cut of a budget") {
    Gfx g;
    REQUIRE_MESSAGE(g.ok, g.error);
    const std::string path = write_floor();
    const std::string file = clusters::cache_path(path);
    const auto size = fs::file_size(file);
    REQUIRE(size > 0);
    const auto info = clusters::read_cluster_info(
        [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(file, offset, n); }, std::uint64_t(size),
        file);
    REQUIRE(info.ok());
    const auto triangles = [&](float error) {
        std::uint64_t n = 0;
        for (const std::uint32_t c : render::ray_cut(*info, error)) n += info->clusters[c].triangleCount;
        return n;
    };
    CHECK(info->sourceTriangles == std::uint64_t(kCells) * kCells * 2);
    CHECK(triangles(0.0f) == info->sourceTriangles);
    CHECK(render::ray_cut_error(*info, info->sourceTriangles, 0.05f) == 0.0f);
    const float error = render::ray_cut_error(*info, 20'000, 0.05f);
    CHECK(error > 0.0f);
    CHECK(error < 0.05f);
    CHECK(triangles(error) <= 20'000);
    CHECK(triangles(error) > 2'000);
    CHECK(render::ray_cut_error(*info, 40'000, 0.05f) <= error);
    CHECK(render::ray_cut_error(*info, 1, 0.001f) == 0.001f);  // the error asked for is never passed
}

TEST_CASE("ray proxies: a box on a dense floor casts the shadow and the reflection the whole floor gives") {
    {
        Gfx probe;
        REQUIRE_MESSAGE(probe.ok, probe.error);
        if (!RendererTestAccess::device(probe.renderer)->features().rayQuery) {
            MESSAGE("skipped: no ray queries here");
            return;
        }
    }
    // A renderer each: rays keep a history that only a new renderer clears.
    const auto draw = [](float detail, bool rays, render::RtSceneStats& stats) {
        Gfx g;
        REQUIRE_MESSAGE(g.ok, g.error);
        const std::string floor = write_floor();
        if (rays) g.renderer.set_ray_tracing(hard_rays());
        g.renderer.set_mesh_clusters(true, 1.0f, detail);
        World w;
        build_scene(w, floor);
        // Without rays the sun casts nothing: what the picture with them darkens is what they hit.
        if (!rays) w.each<Light>([](Entity, Light& l) { l.castShadows = false; });
        Image img;
        for (int i = 0; i < 8; ++i) img = g.render(w);
        if (rays) stats = RendererTestAccess::rt_scene(g.renderer)->stats();
        return img;
    };
    render::RtSceneStats whole, coarse, unused;
    const Image want = draw(1.0f, true, whole);
    const Image got = draw(0.05f, true, coarse);
    const Image none = draw(1.0f, false, unused);

    CHECK(whole.proxyInstances == 0);
    CHECK(whole.instances == 3);
    CHECK(coarse.instances == 3);
    CHECK(coarse.proxyInstances == 1);
    CHECK(coarse.proxySourceTriangles == std::uint64_t(kCells) * kCells * 2);
    CHECK(coarse.proxyTriangles <= 20'000);
    CHECK(coarse.proxyError > 0.0f);
    CHECK(coarse.proxyError <= 0.05f);
    CHECK(coarse.blasBytes < whole.blasBytes);

    CHECK(beyond(none, want, 20, false) > 500);  // the rays do darken this picture
    const int pixels = want.width * want.height;
    CHECK(beyond(want, got, 12, true) <= pixels / 500);   // no light leaks in at the contact
    CHECK(beyond(want, got, 12, false) <= pixels / 500);  // and the floor does not shadow itself
}

TEST_CASE("ray proxies: the path tracer, a detail of 1 and a released model trace the whole mesh") {
    Gfx g;
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!RendererTestAccess::device(g.renderer)->features().rayQuery) {
        MESSAGE("skipped: no ray queries here");
        return;
    }
    const std::string floor = write_floor();
    g.renderer.set_ray_tracing(hard_rays());
    g.renderer.set_mesh_clusters(true, 1.0f);
    World w;
    build_scene(w, floor);
    const auto proxied = [&] {
        for (int i = 0; i < 3; ++i) g.render(w);
        return RendererTestAccess::rt_scene(g.renderer)->stats().proxyInstances;
    };
    CHECK(proxied() == 1);
    render::PathTracerSettings pt;
    pt.enabled = true;
    g.renderer.set_path_tracer(pt);
    CHECK(proxied() == 0);
    g.renderer.set_path_tracer({});
    CHECK(proxied() == 1);
    g.renderer.set_mesh_clusters(true, 1.0f, 1.0f);
    CHECK(proxied() == 0);
    g.renderer.set_mesh_clusters(true, 1.0f);
    CHECK(proxied() == 1);
    g.renderer.clear_asset_cache();
    CHECK(proxied() == 1);
    g.renderer.set_ray_tracing({});
    g.render(w);
    g.renderer.set_ray_tracing(hard_rays());
    CHECK(proxied() == 1);
    // Drawn as clusters by the GPU and traced as a proxy, in the same frames.
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, 1.0f);
    for (int i = 0; i < 3000 && g.renderer.stats().clusterInstances == 0; ++i) {
        g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(g.renderer.stats().clusterInstances == 1);
    CHECK(proxied() == 1);
    g.renderer.set_mesh_clusters(false, 1.0f);
    CHECK(proxied() == 0);
}

TEST_CASE("ray proxies: an instance whose cut would be over 10 cm from what is drawn is traced whole") {
    Gfx g;
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!RendererTestAccess::device(g.renderer)->features().rayQuery) {
        MESSAGE("skipped: no ray queries here");
        return;
    }
    const std::string floor = write_floor(0.1f);  // bumps of 10 cm: the cut is some 4 cm from them
    g.renderer.set_ray_tracing(hard_rays());
    g.renderer.set_mesh_clusters(true, 1.0f);
    World w;
    build_scene(w, floor);
    const Entity floors = w.find("floor");
    const auto traced = [&](Vec3 scale) {
        w.get<Transform>(floors)->scale = scale;
        for (int i = 0; i < 3; ++i) g.render(w);
        return RendererTestAccess::rt_scene(g.renderer)->stats();
    };
    const render::RtSceneStats one = traced({1, 1, 1});
    REQUIRE(one.proxyInstances == 1);
    REQUIRE(one.proxyError > 0.01f);
    REQUIRE(one.proxyError <= 0.05f);
    // Ten times the size, on every axis or on one: the cut would be 40 cm off, past what a ray may be lifted.
    for (const Vec3 scale : {Vec3{10, 10, 10}, Vec3{1, 10, 1}, Vec3{10, 1, 1}}) {
        CAPTURE(scale.x);
        CAPTURE(scale.y);
        const render::RtSceneStats big = traced(scale);
        CHECK(big.proxyInstances == 0);
        CHECK(big.proxyError == 0.0f);
        CHECK(big.instances == 3);
    }
    // Twice the size it is within the limit; a far bigger one beside it is traced whole and lifts no ray.
    const render::RtSceneStats two = traced({1, 2, 1});
    CHECK(two.proxyInstances == 1);
    CHECK(two.proxyError == doctest::Approx(2.0f * one.proxyError).epsilon(0.01));
    const Entity giant = make(w, "giant", {0, -40, 0});
    w.get<Transform>(giant)->scale = {20, 20, 20};
    w.add<MeshRenderer>(giant).mesh = floor;
    const render::RtSceneStats both = traced({1, 2, 1});
    CHECK(both.proxyInstances == 1);
    CHECK(both.proxyError == doctest::Approx(two.proxyError).epsilon(0.001));
    // The same from the records of the GPU scene, which share what one group of them is made of.
    g.renderer.set_gpu_driven(true);
    const render::RtSceneStats records = traced({1, 2, 1});
    CHECK(records.proxyInstances == 1);
    CHECK(records.proxyError == doctest::Approx(two.proxyError).epsilon(0.001));
    CHECK(records.instances == 4);
    CHECK(records.proxyError <= 0.1f);
}

TEST_CASE("ray proxies: the cut is made on the job threads, and a model waits for it") {
    Gfx g;
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!RendererTestAccess::device(g.renderer)->features().rayQuery) {
        MESSAGE("skipped: no ray queries here");
        return;
    }
    const bool threads = jobs::threads_supported();
    if (threads) REQUIRE(jobs::start(jobs::Settings::threads(2)).ok());
    struct Stop {
        bool on;
        ~Stop() {
            if (on) jobs::stop();
        }
    } stop{threads};
    const std::string floor = write_floor();
    g.renderer.set_ray_tracing(hard_rays());
    g.renderer.set_mesh_clusters(true, 1.0f);
    World w;
    build_scene(w, floor);
    const auto frame = [&] {
        g.render(w);
        return RendererTestAccess::rt_scene(g.renderer)->stats();
    };
    const auto settled = [&] {
        g.renderer.wait_clusters_loaded();
        return frame();
    };
    // The frame that asks does not make it: the floor has no structure yet, so no ray sees it until then.
    const render::RtSceneStats first = frame();
    CHECK(first.proxyInstances == 0);
    CHECK(first.instances == 2);
    CHECK(g.renderer.clusters_loading());
    CHECK(g.renderer.cluster_streaming_pending());
    const render::RtSceneStats ready = settled();
    CHECK(ready.proxyInstances == 1);
    CHECK(ready.instances == 3);
    CHECK_FALSE(g.renderer.clusters_loading());

    // The path tracer traces the whole mesh and keeps the cut: it is there in the first frame after it.
    render::PathTracerSettings pt;
    pt.enabled = true;
    g.renderer.set_path_tracer(pt);
    CHECK(frame().proxyInstances == 0);
    CHECK_FALSE(g.renderer.clusters_loading());
    g.renderer.set_path_tracer({});
    CHECK(frame().proxyInstances == 1);
    CHECK_FALSE(g.renderer.clusters_loading());

    // Released while the job runs: what it made is dropped, and the model that comes back is asked for again.
    g.renderer.clear_asset_cache();
    CHECK(frame().proxyInstances == 0);
    g.renderer.clear_asset_cache();
    CHECK(frame().proxyInstances == 0);
    CHECK(g.renderer.clusters_loading());
    const render::RtSceneStats again = settled();
    CHECK(again.proxyInstances == 1);
    CHECK(again.proxySourceTriangles == std::uint64_t(kCells) * kCells * 2);

    // A model whose structure exists already is traced whole until the cut is there.
    g.renderer.set_mesh_clusters(true, 1.0f, 1.0f);
    CHECK(frame().proxyInstances == 0);
    g.renderer.set_mesh_clusters(true, 1.0f);
    const render::RtSceneStats meanwhile = frame();
    CHECK(meanwhile.proxyInstances == 0);
    CHECK(meanwhile.instances == 3);
    CHECK(g.renderer.clusters_loading());
    CHECK(settled().proxyInstances == 1);
}

TEST_CASE("ray proxies: what one frame uploads of the cuts is bounded") {
    Gfx g;
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!RendererTestAccess::device(g.renderer)->features().rayQuery) {
        MESSAGE("skipped: no ray queries here");
        return;
    }
    // No job threads: the three cuts are made in the frame that asks, and are all there for the next one to upload.
    World w;
    build_scene(w, write_floor());
    for (const char* name : {"rp_second", "rp_third"}) {
        const Entity e = make(w, name, {0, -1, 0});
        w.add<MeshRenderer>(e).mesh = write_floor(0.01f, name);
    }
    g.renderer.set_ray_tracing(hard_rays());
    g.renderer.set_mesh_clusters(true, 1.0f);
    const auto proxied = [&] {
        g.render(w);
        return RendererTestAccess::rt_scene(g.renderer)->stats().proxyInstances;
    };
    CHECK(proxied() == 0);
    CHECK(proxied() == 2);  // the second starts under the budget, the third would be over it
    CHECK(g.renderer.clusters_loading());
    CHECK(proxied() == 3);
    CHECK_FALSE(g.renderer.clusters_loading());
}

TEST_CASE("ray proxies: a model whose cluster file was bad gets its cut when the file changes") {
    Gfx g;
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!RendererTestAccess::device(g.renderer)->features().rayQuery) {
        MESSAGE("skipped: no ray queries here");
        return;
    }
    const std::string floor = write_floor();
    const std::string beside = floor + clusters::kClusterExtension;
    REQUIRE(fs::write_text(beside, "not a cluster file").ok());
    g.renderer.set_ray_tracing(hard_rays());
    g.renderer.set_mesh_clusters(true, 1.0f);
    World w;
    build_scene(w, floor);
    const auto proxied = [&](int frames) {
        for (int i = 0; i < frames; ++i) {
            g.renderer.wait_clusters_loaded();
            g.render(w);
        }
        return RendererTestAccess::rt_scene(g.renderer)->stats().proxyInstances;
    };
    CHECK(proxied(3) == 0);
    CHECK(RendererTestAccess::rt_scene(g.renderer)->stats().instances == 3);
    const auto good = fs::read_bytes(clusters::cache_path(floor));
    REQUIRE(good.ok());
    std::this_thread::sleep_for(std::chrono::milliseconds(40));  // another file time on every system
    REQUIRE(fs::write_bytes(beside, good->data(), good->size()).ok());
    CHECK(proxied(int(render::kRayProxyWatchFrames) + 3) == 1);
}
