// The high to low bake (fa/tooling/model_bake_high.h): the maps read back through the renderer's tangent frame, and a
// real render of the light mesh with them next to the detailed one.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <atomic>
#include <cmath>
#include <filesystem>
#include <functional>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/platform/app.h"
#include "fa/render/renderer.h"
#include "fa/scene/components.h"
#include "fa/scene/model_texture.h"
#include "fa/scene/world.h"
#include "fa/tooling/model_bake_high.h"

using namespace fa;

namespace {

MeshData built(const MeshInput& in) {
    auto r = build_mesh_data(in);
    REQUIRE(r.ok());
    return std::move(r).value();
}

void add_vertex(MeshInput& in, Vec3 p, Vec2 uv) {
    in.positions.insert(in.positions.end(), {p.x, p.y, p.z});
    in.uvs.insert(in.uvs.end(), {uv.x, uv.y});
}

// A height field over [x0, x1] x [-1, 1] facing +Z (or -Z when `flip`); the top row of the picture is +y.
void add_grid(MeshInput& in, int n, float x0, float x1, const std::function<float(float, float)>& z, bool flip = false,
              const std::function<float(float)>& u = {}) {
    const auto base = std::uint32_t(in.positions.size() / 3);
    for (int j = 0; j <= n; ++j)
        for (int i = 0; i <= n; ++i) {
            const float x = x0 + (x1 - x0) * float(i) / float(n), y = -1 + 2 * float(j) / float(n);
            add_vertex(in, {x, y, z(x, y)}, {u ? u(x) : (x + 1) / 2, (1 - y) / 2});
        }
    for (int j = 0; j < n; ++j)
        for (int i = 0; i < n; ++i) {
            const std::uint32_t a = base + std::uint32_t(j * (n + 1) + i), b = a + 1, d = a + std::uint32_t(n + 1),
                                c = d + 1;
            if (flip)
                in.indices.insert(in.indices.end(), {a, c, b, a, d, c});
            else
                in.indices.insert(in.indices.end(), {a, b, c, a, c, d});
        }
}

MeshData grid(int n, const std::function<float(float, float)>& z, float x0 = -1, float x1 = 1, bool flip = false) {
    MeshInput in;
    add_grid(in, n, x0, x1, z, flip);
    return built(in);
}

float flat(float, float) { return 0; }

// Two bumps placed without symmetry, so that a mirrored or swapped axis shows.
float bumps(float x, float y) {
    return 0.14f * std::exp(-((x - 0.45f) * (x - 0.45f) + (y - 0.3f) * (y - 0.3f)) / 0.05f) +
           0.12f * std::exp(-((x + 0.5f) * (x + 0.5f) + (y + 0.25f) * (y + 0.25f)) / 0.06f);
}
Vec3 bumps_normal(Vec3 p) {
    const float e = 1e-3f;
    return normalize(Vec3{-(bumps(p.x + e, p.y) - bumps(p.x - e, p.y)) / (2 * e),
                          -(bumps(p.x, p.y + e) - bumps(p.x, p.y - e)) / (2 * e), 1});
}

// Two quads side by side whose uvs run in opposite directions: the right half is mirrored.
MeshData mirrored_low() {
    MeshInput in;
    add_grid(in, 1, -1, 0, flat, false, [](float x) { return (x + 1) * 0.5f; });
    add_grid(in, 1, 0, 1, flat, false, [](float x) { return 1 - x * 0.5f; });
    return built(in);
}

// Both halves in the same place of the atlas.
MeshData mirrored_low_stacked() {
    MeshInput in;
    add_grid(in, 1, -1, 0, flat, false, [](float x) { return x + 1; });
    add_grid(in, 1, 0, 1, flat, false, [](float x) { return 1 - x; });
    return built(in);
}

// A unit sphere; `faceted` gives every triangle its own vertices and face normal.
MeshData sphere(int around, int down, bool faceted) {
    const auto point = [&](int i, int j) {
        if (j == 0) return Vec3{0, 1, 0};
        if (j == down) return Vec3{0, -1, 0};
        const float a = 2 * kPi * float(i % around) / float(around), b = kPi * float(j) / float(down);
        return Vec3{std::sin(b) * std::sin(a), std::cos(b), std::sin(b) * std::cos(a)};
    };
    MeshInput in;
    const auto corner = [&](int i, int j) {
        const Vec3 p = point(i, j);
        const auto at = std::uint32_t(in.positions.size() / 3);
        add_vertex(in, p, {float(i) / float(around), float(j) / float(down)});
        if (!faceted) in.normals.insert(in.normals.end(), {p.x, p.y, p.z});
        in.indices.push_back(at);
        return p;
    };
    const auto triangle = [&](std::array<std::array<int, 2>, 3> c) {
        std::array<Vec3, 3> p;
        for (std::size_t k = 0; k < 3; ++k) p[k] = corner(c[k][0], c[k][1]);
        if (!faceted) return;
        const Vec3 n = normalize(cross(p[1] - p[0], p[2] - p[0]));
        for (int k = 0; k < 3; ++k) in.normals.insert(in.normals.end(), {n.x, n.y, n.z});
    };
    for (int j = 0; j < down; ++j)
        for (int i = 0; i < around; ++i) {
            if (j != down - 1) triangle({{{i, j}, {i, j + 1}, {i + 1, j + 1}}});
            if (j != 0) triangle({{{i, j}, {i + 1, j + 1}, {i + 1, j}}});
        }
    return built(in);
}

BakeHighResult bake(const MeshData& low, const MeshData& high, const BakeHighOptions& o) {
    auto r = bake_high_to_low(low, high, o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().message));
    return std::move(r).value();
}

BakeHighOptions quick(int size, int aoSamples = 0) {
    BakeHighOptions o;
    o.size = size;
    o.aoSamples = aoSamples;
    o.bleed = 2;
    return o;
}

Vec3 at3(const std::vector<float>& a, std::uint32_t i) { return {a[3 * i], a[3 * i + 1], a[3 * i + 2]}; }

struct Errors {
    float mean = 0, max = 0;  // degrees
};

// The normal the renderer would light each texel with (mesh_common.glsl fa_tangent_normal over the interpolated vertex
// frame), against the normal expected at that point of the light mesh.
Errors compare_normals(const MeshData& low, const Image& map, const std::function<Vec3(Vec3)>& expected) {
    auto texels = model_texel_map(low, map.width, 0);
    REQUIRE(texels.ok());
    Errors e;
    std::size_t n = 0;
    for (std::size_t i = 0; i < texels->triangle.size(); ++i) {
        if (!texels->has(i)) continue;
        const std::size_t t = std::size_t(texels->triangle[i]);
        const std::array<float, 3> w{1 - texels->b1[i] - texels->b2[i], texels->b1[i], texels->b2[i]};
        Vec3 p{}, gn{}, tangent{};
        float tw = 0;
        for (std::size_t k = 0; k < 3; ++k) {
            const std::uint32_t v = low.indices[3 * t + k];
            p += at3(low.positions, v) * w[k];
            gn += at3(low.normals, v) * w[k];
            tangent += Vec3{low.tangents[4 * v], low.tangents[4 * v + 1], low.tangents[4 * v + 2]} * w[k];
            tw += low.tangents[4 * v + 3] * w[k];
        }
        gn = normalize(gn);
        const Vec3 tu = normalize(tangent - gn * dot(gn, tangent));
        const Vec3 b = cross(gn, tu) * tw;
        const Vec3 m{float(map.rgba[4 * i]) / 255 * 2 - 1, float(map.rgba[4 * i + 1]) / 255 * 2 - 1,
                     float(map.rgba[4 * i + 2]) / 255 * 2 - 1};
        const Vec3 lit = normalize(tu * m.x + b * m.y + gn * m.z);
        const float angle = std::acos(std::clamp(dot(lit, expected(p)), -1.0f, 1.0f)) * 180 / kPi;
        e.mean += angle;
        e.max = std::max(e.max, angle);
        ++n;
    }
    REQUIRE(n > 0);
    e.mean /= float(n);
    return e;
}

std::array<int, 3> pixel(const Image& img, int x, int y) {
    const std::size_t k = 4 * (std::size_t(y) * std::size_t(img.width) + std::size_t(x));
    return {img.rgba[k], img.rgba[k + 1], img.rgba[k + 2]};
}

Image flat_normals(int size) {
    Image img;
    img.width = img.height = size;
    for (int i = 0; i < size * size; ++i) img.rgba.insert(img.rgba.end(), {128, 128, 255, 255});
    return img;
}

}  // namespace

TEST_CASE("bake high to low: a faceted sphere takes the normals of a smooth one") {
    const MeshData low = sphere(20, 10, true), high = sphere(96, 48, false);
    const auto r = bake(low, high, quick(128));
    CHECK(r.report.missed == 0);
    CHECK(r.report.badFrames == 0);
    CHECK(r.occlusion.empty());
    CHECK(r.color.empty());  // a plain white original
    CHECK(r.report.cage > r.report.measuredDistance);
    CHECK(r.report.measuredDistance < 0.1f);
    const auto radial = [](Vec3 p) { return normalize(p); };
    const Errors baked = compare_normals(low, r.normal, radial);
    const Errors without = compare_normals(low, flat_normals(128), radial);
    CHECK(baked.mean < 1.5f);
    CHECK(baked.max < 8.0f);
    CHECK(without.mean > 4 * baked.mean);
}

TEST_CASE("bake high to low: bumps on a flat quad, also where the uvs are mirrored") {
    const MeshData high = grid(96, bumps);
    for (const MeshData& low : {grid(1, flat), mirrored_low()}) {
        const auto r = bake(low, high, quick(128));
        CHECK(r.report.missed == 0);
        CHECK(r.report.badFrames == 0);
        CHECK(r.report.overlapped == 0);
        const Errors e = compare_normals(low, r.normal, bumps_normal);
        CHECK(e.mean < 1.0f);
        CHECK(e.max < 6.0f);
        CHECK(compare_normals(low, flat_normals(128), bumps_normal).mean > 5 * e.mean);
    }
    // two halves on top of each other in the atlas are counted and reported
    const auto stacked = bake(mirrored_low_stacked(), high, quick(32));
    CHECK(stacked.report.overlapped > 400);
    REQUIRE(stacked.report.warnings.size() == 1);
    CHECK(stacked.report.warnings[0].find("two or more triangles") != std::string::npos);
    // the mirrored half has the other handedness
    const MeshData m = mirrored_low();
    CHECK(m.tangents[3] * m.tangents[m.tangents.size() - 1] < 0);
}

TEST_CASE("bake high to low: green is up in the picture") {
    const auto r = bake(grid(1, flat), grid(4, [](float, float y) { return -0.1f * y; }), quick(32));
    const auto c = pixel(r.normal, 16, 16);
    const float up = 0.1f / std::sqrt(1.01f);  // the slope faces +y
    CHECK(std::abs(c[0] - 128) <= 1);
    CHECK(std::abs(c[1] - int((up * 0.5f + 0.5f) * 255 + 0.5f)) <= 1);
}

TEST_CASE("bake high to low: a thin wall keeps each side") {
    MeshInput in;
    add_grid(in, 4, -1, 1, [](float, float) { return 0.01f; });
    add_grid(in, 4, -1, 1, [](float, float) { return -0.01f; }, true);
    MeshSubmesh front, back;
    front.material.color = {0, 1, 0, 1};
    front.count = back.start = std::uint32_t(in.indices.size() / 2);
    back.material.color = {1, 0, 0, 1};
    back.count = front.count;
    in.submeshes = {front, back};
    const MeshData wall = built(in);
    BakeHighOptions o = quick(32);
    o.cage = 0.1f;  // reaches through the wall from both sides
    const auto facing = bake(grid(1, flat), wall, o);
    CHECK(facing.report.missed == 0);
    CHECK(pixel(facing.color, 16, 16) == std::array<int, 3>{0, 255, 0});
    const auto behind = bake(grid(1, flat, -1, 1, true), wall, o);
    CHECK(behind.report.missed == 0);
    CHECK(pixel(behind.color, 16, 16) == std::array<int, 3>{255, 0, 0});
}

TEST_CASE("bake high to low: rays that find nothing are counted and filled") {
    MeshInput in;
    add_grid(in, 4, -1, 0, flat);
    MeshSubmesh red;
    red.material.color = {1, 0, 0, 1};
    red.count = std::uint32_t(in.indices.size());
    in.submeshes = {red};
    const MeshData half = built(in);
    BakeHighOptions o = quick(32, 4);
    o.cage = 0.05f;
    const auto r = bake(grid(1, flat), half, o);
    CHECK(r.report.texels == 32 * 32);
    CHECK(r.report.missed == 32 * 16);
    CHECK(r.report.backFaceOnly == 0);
    REQUIRE(r.report.warnings.size() == 1);
    CHECK(r.report.warnings[0].find("found no surface") != std::string::npos);
    CHECK(pixel(r.normal, 28, 16) == std::array<int, 3>{128, 128, 255});
    CHECK(pixel(r.color, 28, 16) == std::array<int, 3>{255, 0, 0});  // from the hits next to the hole
    CHECK(pixel(r.occlusion, 28, 16) == std::array<int, 3>{255, 255, 255});

    const auto apart = bake_high_to_low(grid(1, flat), grid(4, [](float, float) { return 5.0f; }), o);
    REQUIRE_FALSE(apart.ok());
    CHECK(apart.error().message.starts_with("/cage: no ray"));
    const auto inside_out = bake_high_to_low(grid(1, flat), grid(4, flat, -1, 1, true), o);
    REQUIRE_FALSE(inside_out.ok());
    CHECK(inside_out.error().message.find("only from behind") != std::string::npos);
    // a loose part far above and measured: the automatic cage stops at a tenth of the original and says so
    MeshInput loose;
    add_grid(loose, 4, -1, 1, flat);
    add_grid(loose, 1, -0.1f, 0.1f, [](float, float) { return 2.0f; });
    const MeshData parts = built(loose);
    const auto capped = bake(grid(1, flat), parts, quick(32));
    CHECK(capped.report.missed == 0);
    CHECK(capped.report.measuredDistance == doctest::Approx(2.0f));
    CHECK(capped.report.cage == doctest::Approx(0.1f * length(parts.bmax - parts.bmin)));
    REQUIRE(capped.report.warnings.size() == 1);
    CHECK(capped.report.warnings[0].find("limited") != std::string::npos);
}

TEST_CASE("bake high to low: occlusion comes from the original") {
    const MeshData pit = grid(64, [](float x, float y) { return -0.2f * std::exp(-(x * x + y * y) / 0.03f); });
    BakeHighOptions o = quick(48, 32);
    o.aoDistance = 0.5f;
    const auto r = bake(grid(1, flat), pit, o);
    CHECK(r.report.missed == 0);
    CHECK(pixel(r.occlusion, 2, 2)[0] >= 250);
    CHECK(pixel(r.occlusion, 24, 24)[0] < 225);
}

TEST_CASE("bake high to low: the colour is composed as the renderer composes it") {
    MeshInput in;
    add_grid(in, 2, -1, 1, flat);
    MeshSubmesh s;
    s.material.color = {0.5f, 1, 1, 1};
    s.material.texture = "assets/stone.png";
    s.count = std::uint32_t(in.indices.size());
    in.submeshes = {s};
    for (std::size_t i = 0; i < in.positions.size() / 3; ++i)
        in.colors.insert(in.colors.end(), {1.0f, 0.5f, 1.0f, 1.0f});
    const MeshData high = built(in);
    BakeHighOptions o = quick(16);
    int loads = 0;
    o.loadTexture = [&](std::string_view path) -> Result<Image> {
        ++loads;
        CHECK(path == "assets/stone.png");
        Image img;
        img.width = img.height = 2;
        for (int i = 0; i < 4; ++i) img.rgba.insert(img.rgba.end(), {200, 100, 50, 255});
        return img;
    };
    const auto near_rgb = [](std::array<int, 3> a, std::array<int, 3> b) {
        return std::abs(a[0] - b[0]) <= 1 && std::abs(a[1] - b[1]) <= 1 && std::abs(a[2] - b[2]) <= 1;
    };
    CHECK(near_rgb(pixel(bake(grid(1, flat), high, o).color, 8, 8), {100, 50, 50}));
    o.linearColor = true;
    CHECK(near_rgb(pixel(bake(grid(1, flat), high, o).color, 8, 8), {146, 71, 50}));
    CHECK(loads == 2);
    o.color = false;
    CHECK(bake(grid(1, flat), high, o).color.empty());
    CHECK(loads == 2);
    o.color = true;
    o.loadTexture = [](std::string_view) -> Result<Image> { return make_error("no such file", ""); };
    const auto missing = bake_high_to_low(grid(1, flat), high, o);
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message == "/high/submeshes/0/material/texture: no such file");
}

TEST_CASE("bake high to low: the same bytes with any number of threads") {
    const MeshData low = sphere(12, 8, true), high = sphere(48, 24, false);
    const BakeHighOptions o = quick(96, 8);
    REQUIRE(jobs::start(jobs::Settings::inline_jobs()).ok());
    const auto serial = bake(low, high, o);
    jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::threads(4)).ok());
    const auto threaded = bake(low, high, o);
    jobs::stop();
    CHECK(serial.normal.rgba == threaded.normal.rgba);
    CHECK(serial.occlusion.rgba == threaded.occlusion.rgba);
    CHECK(serial.report.cage == threaded.report.cage);

    const std::atomic<bool> stop{true};
    const CommandCancelScope scope(&stop);
    const auto cancelled = bake_high_to_low(low, high, o);
    REQUIRE_FALSE(cancelled.ok());
    CHECK(cancelled.error().message.starts_with("Cancelled"));
}

TEST_CASE("bake high to low: hostile input is refused with where it is wrong") {
    const MeshData quad = grid(1, flat);
    const auto refused = [&](const MeshData& low, const MeshData& high, const BakeHighOptions& o,
                             const std::string& starts) {
        const auto r = bake_high_to_low(low, high, o);
        REQUIRE_FALSE(r.ok());
        CHECK_MESSAGE(r.error().message.starts_with(starts), r.error().message);
    };
    BakeHighOptions o = quick(32);
    const auto with = [&](auto&& change) {
        MeshData m = quad;
        change(m);
        return m;
    };
    refused(quad, MeshData{}, o, "/high: the mesh is empty");
    refused(MeshData{}, quad, o, "/low: the mesh is empty");
    refused(with([](MeshData& m) { m.indices[1] = 99; }), quad, o, "/low/indices/1:");
    refused(quad, with([](MeshData& m) { m.indices.pop_back(); }), o, "/high/indices:");
    refused(quad, with([](MeshData& m) { m.positions[4] = std::numeric_limits<float>::quiet_NaN(); }), o,
            "/high/positions/4:");
    refused(quad, with([](MeshData& m) { m.positions[0] = 1e30f; }), o, "/high/positions/0:");
    refused(quad, with([](MeshData& m) { m.normals.resize(3); }), o, "/high/normals:");
    refused(with([](MeshData& m) { m.tangents.clear(); }), quad, o, "/low/tangents:");
    refused(with([](MeshData& m) { m.hasUvs = false; }), quad, o, "/low/uvs: the mesh has no uvs");
    refused(with([](MeshData& m) { m.uvs[0] = 1e30f; }), quad, o, "/low/uvs/0:");
    refused(with([](MeshData& m) {
                for (float& v : m.uvs) v = 2;
            }),
            quad, o, "/low/uvs: no triangle");
    refused(quad, with([](MeshData& m) { m.submeshes[0].count = 3000; }), o, "/high/submeshes/0:");
    refused(quad, with([](MeshData& m) { m.submeshes.push_back(m.submeshes[0]); }), o, "/high/submeshes/1:");
    refused(quad, with([](MeshData& m) {
                for (float& v : m.positions) v = 0;
            }),
            o, "/high: every triangle is degenerate");
    BakeHighOptions bad = o;
    bad.size = 1 << 20;
    refused(quad, quad, bad, "/size:");
    bad = o;
    bad.bleed = -1;
    refused(quad, quad, bad, "/bleed:");
    bad = o;
    bad.aoSamples = 100000;
    refused(quad, quad, bad, "/aoSamples:");
    bad = o;
    bad.cage = std::numeric_limits<float>::infinity();
    refused(quad, quad, bad, "/cage:");
    bad = o;
    bad.aoDistance = -1;
    refused(quad, quad, bad, "/aoDistance:");
    // thousands of triangles covering the whole atlas: refused before rasterising them
    MeshData stacked = quad;
    for (int i = 0; i < 40000; ++i)
        stacked.indices.insert(stacked.indices.end(), quad.indices.begin(), quad.indices.begin() + 3);
    stacked.submeshes[0].count = std::uint32_t(stacked.indices.size());
    bad = o;
    bad.size = 256;
    refused(stacked, quad, bad, "/low/uvs: the uv triangles");
}

// The point of the bake: lit by the renderer, the light mesh with the map looks like the detailed one, on both halves of a
// mirrored unwrap.
TEST_CASE("bake high to low: the renderer lights the baked quad like the detailed mesh") {
    const auto dir = fs::make_temp_dir_until_exit("fa_bake_high").value();
    const std::filesystem::path previousRoot = fs::project_root();
    fs::set_project_root(dir);
    std::filesystem::create_directories(dir / "assets");
    HeadlessGpu gpu;
    Renderer renderer;
    std::string error;
    RendererDesc desc;
    desc.designWidth = desc.designHeight = 128;
    desc.sampleCount = 1;
    desc.headless = true;
    const bool ready = gpu.init(&error) && renderer.init(desc, gpu.environment(), &error);
    REQUIRE_MESSAGE(ready, error);

    const MeshData high = grid(96, bumps);
    MeshData low = mirrored_low();
    const auto baked = bake(low, high, quick(256));
    REQUIRE(save_png(baked.normal, "assets/normal.png").ok());

    const auto write = [](const MeshData& mesh, const std::string& path) {
        auto bytes = mesh_to_glb(mesh, path);
        REQUIRE(bytes.ok());
        REQUIRE(fs::write_bytes(path, bytes->data(), bytes->size()).ok());
    };
    write(high, "assets/high.glb");
    write(low, "assets/flat.glb");
    for (MeshSubmesh& s : low.submeshes) s.material.normalTexture = "assets/normal.png";
    write(low, "assets/mapped.glb");

    const auto render = [&](const std::string& mesh) {
        World world;
        const Entity cam = world.create("cam");
        world.get<Transform>(cam)->position = {0, 0, 4};
        auto& c = world.add<Camera>(cam);
        c.orthoSize = 1.05f;
        const Entity sun = world.create("sun");
        world.get<Transform>(sun)->rotation = {-50, 35, 0};
        auto& light = world.add<Light>(sun);
        light.type = LightType::Directional;
        light.castShadows = false;
        const Entity e = world.create("mesh");
        auto& m = world.add<MeshRenderer>(e);
        m.mesh = mesh;
        m.roughness = 1;
        renderer.begin_frame();
        renderer.render_world(world, 0);
        renderer.end_frame();
        gpu.end_frame();
        Image img;
        std::string err;
        REQUIRE_MESSAGE(renderer.capture(img, &err), err);
        return img;
    };
    const Image detailed = render("assets/high.glb");
    const auto difference = [&](const Image& img) {
        // the middle of the picture, inside the quad; the mean difference in 8-bit levels
        double sum = 0;
        for (int y = 16; y < 112; ++y)
            for (int x = 16; x < 112; ++x)
                for (int k = 0; k < 3; ++k)
                    sum += std::abs(pixel(img, x, y)[std::size_t(k)] - pixel(detailed, x, y)[std::size_t(k)]);
        return sum / (96 * 96 * 3);
    };
    const double with = difference(render("assets/mapped.glb")), without = difference(render("assets/flat.glb"));
    MESSAGE("mean difference from the detailed mesh: with the map " << with << ", without " << without);
    CHECK(without > 2.0);
    CHECK(with < 1.0);
    renderer.shutdown();
    gpu.shutdown();
    fs::set_project_root(previousRoot);
}
