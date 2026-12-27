// The distance field of a mesh (fa/scene/mesh_sdf.h): against the triangles themselves.
#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <vector>

#include <doctest.h>

#include "fa/scene/bvh.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_sdf.h"

using namespace fa;

namespace {

struct Soup {
    std::vector<Vec3> positions;
    std::vector<std::uint32_t> indices;
    void quad(Vec3 a, Vec3 b, Vec3 c, Vec3 d) {
        const std::uint32_t at = std::uint32_t(positions.size());
        for (Vec3 v : {a, b, c, d}) positions.push_back(v);
        for (std::uint32_t i : {0u, 1u, 2u, 0u, 2u, 3u}) indices.push_back(at + i);
    }
    // A closed box with its faces wound outwards.
    void box(Vec3 lo, Vec3 hi) {
        const auto v = [&](int k) { return Vec3{k & 1 ? hi.x : lo.x, k & 2 ? hi.y : lo.y, k & 4 ? hi.z : lo.z}; };
        quad(v(0), v(2), v(3), v(1));
        quad(v(4), v(5), v(7), v(6));
        quad(v(0), v(1), v(5), v(4));
        quad(v(2), v(6), v(7), v(3));
        quad(v(0), v(4), v(6), v(2));
        quad(v(1), v(3), v(7), v(5));
    }
};

Soup torus(float ring, float tube, int around, int across) {
    Soup s;
    const auto at = [&](int i, int j) {
        const float u = 6.2831853f * float(i % around) / float(around),
                    v = 6.2831853f * float(j % across) / float(across);
        const float r = ring + tube * std::cos(v);
        return Vec3{r * std::cos(u), tube * std::sin(v), r * std::sin(u)};
    };
    for (int i = 0; i < around; ++i)
        for (int j = 0; j < across; ++j) s.quad(at(i, j), at(i, j + 1), at(i + 1, j + 1), at(i + 1, j));
    return s;
}

Vec3 random_unit(Rng& rng) {
    for (;;) {
        const Vec3 v{rng.next_float() * 2 - 1, rng.next_float() * 2 - 1, rng.next_float() * 2 - 1};
        const float l = length(v);
        if (l > 0.1f && l <= 1.0f) return v * (1.0f / l);
    }
}

// Random rays through the mesh: the field's trace against the closest triangle hit.
void compare(const std::vector<Vec3>& positions, const std::vector<std::uint32_t>& indices, int rays,
             std::uint64_t seed) {
    const auto built = sdf::build(positions, indices);
    REQUIRE(built);
    const sdf::MeshSdf& field = *built;
    std::vector<Vec3> corners;
    for (std::uint32_t i : indices) corners.push_back(positions[i]);
    TriBvh bvh;
    REQUIRE(bvh.build(corners.data(), corners.size() / 3));
    const Vec3 lo = bvh.bounds_min(), hi = bvh.bounds_max();
    const Vec3 mid = (lo + hi) * 0.5f;
    const float radius = length(hi - lo);
    const float h = field.voxel;
    Rng rng(seed);
    int hits = 0, missed = 0, late = 0, far3 = 0, headOn = 0, wrongPlace = 0;
    for (int n = 0; n < rays; ++n) {
        const Vec3 from = mid + random_unit(rng) * radius;
        const Vec3 aim = mid + random_unit(rng) * (radius * 0.35f);
        const Vec3 dir = normalize(aim - from);
        RayHit ref;
        const bool truth = bvh.closest(from, dir, radius * 4, -1, ref);
        sdf::TraceHit hit;
        const bool traced = field.trace(from, dir, radius * 4, hit, 256);
        if (truth) {
            ++hits;
            if (!traced) ++missed;
            // A surface is never stepped over: the trace stops at the triangle's distance or before it.
            else if (hit.t > ref.t + 0.01f * h)
                ++late;
            if (traced) {
                const Vec3 a = corners[std::size_t(ref.tri) * 3], b = corners[std::size_t(ref.tri) * 3 + 1],
                           c = corners[std::size_t(ref.tri) * 3 + 2];
                const float facing = std::fabs(dot(normalize(cross(b - a, c - a)), dir));
                if (facing > 0.7f) {
                    ++headOn;
                    // Within two voxels in front of the triangle, unless something else was nearer the ray than that.
                    if (ref.t - hit.t > 2.5f * h) ++wrongPlace;
                }
            }
        }
        if (traced) {
            // Whatever the trace stopped at is within two voxels of a triangle.
            const Vec3 p = from + dir * hit.t;
            float nearest = 1e30f;
            for (int k = 0; k < 64 && nearest > 2.0f * h; ++k) {
                RayHit probe;
                Rng around(seed * 131 + std::uint64_t(k));
                const Vec3 d = k < 6 ? Vec3{k == 0   ? 1.0f
                                            : k == 1 ? -1.0f
                                                     : 0.0f,
                                            k == 2   ? 1.0f
                                            : k == 3 ? -1.0f
                                                     : 0.0f,
                                            k == 4   ? 1.0f
                                            : k == 5 ? -1.0f
                                                     : 0.0f}
                                     : random_unit(around);
                if (bvh.closest(p, d, 2.0f * h, -1, probe)) nearest = probe.t;
            }
            if (nearest > 2.0f * h && std::fabs(field.sample(p)) > 1.01f * h) ++far3;
        }
    }
    CHECK(hits > rays / 8);
    CHECK(missed == 0);
    CHECK(late == 0);
    CHECK(far3 == 0);
    // A head-on ray stops early only where it passes within a voxel of another part of the surface (a silhouette).
    CHECK(wrongPlace <= headOn / 20);
}

}  // namespace

TEST_CASE("mesh sdf: a closed mesh is negative inside and positive outside") {
    Soup s;
    s.box({-1, -1, -1}, {1, 1, 1});
    const auto field = sdf::build(s.positions, s.indices);
    REQUIRE(field);
    CHECK_FALSE(field->twoSided);
    CHECK(field->sample({0, 0, 0}) < 0);
    CHECK(field->sample({0.5f, 0.3f, -0.2f}) < 0);
    CHECK(field->sample({1.3f, 0, 0}) > 0.3f - 2 * field->voxel);
    CHECK(field->sample({1.3f, 0, 0}) < 0.3f + field->voxel);
    CHECK(field->sample({5, 0, 0}) > 2.0f);
    CHECK(field->sample({5, 0, 0}) <= 4.0f);
    const Vec3 up = field->gradient({0, 1.0f + field->voxel * 0.5f, 0});
    CHECK(up.y > 0.95f);
}

TEST_CASE("mesh sdf: a sample is never more than 0.87 voxels too far") {
    const auto mesh = load_mesh_geometry("sphere");
    REQUIRE(mesh);
    const auto field = sdf::build(**mesh);
    REQUIRE(field);
    CHECK_FALSE(field->twoSided);
    Rng rng(7);
    float worstOver = -1e30f;
    int wrongSide = 0;
    for (int n = 0; n < 4000; ++n) {
        const Vec3 p = random_unit(rng) * (rng.next_float() * 1.2f);
        // The facets of the primitive lie inside the sphere of radius 0.5 by less than 3 mm.
        const float truth = length(p) - 0.5f, v = field->sample(p);
        if (truth > 0) worstOver = std::max(worstOver, v - truth);
        if (std::fabs(truth) > 2 * field->voxel && (v < 0) != (truth < 0)) ++wrongSide;
    }
    CHECK(worstOver <= sdf::kErrorVoxels * field->voxel + 0.003f);
    CHECK(wrongSide == 0);
}

TEST_CASE("mesh sdf: random rays agree with the triangles") {
    SUBCASE("a sphere") {
        const auto mesh = load_mesh_geometry("sphere");
        REQUIRE(mesh);
        compare((*mesh)->positions, (*mesh)->indices, 600, 11);
    }
    SUBCASE("a torus") {
        const Soup s = torus(1.0f, 0.3f, 48, 24);
        compare(s.positions, s.indices, 600, 12);
    }
    SUBCASE("an open room of thin walls") {
        Soup s;
        s.quad({-2, 0, -2}, {-2, 0, 2}, {2, 0, 2}, {2, 0, -2});
        s.quad({-2, 0, -2}, {2, 0, -2}, {2, 2, -2}, {-2, 2, -2});
        s.quad({-2, 0, -2}, {-2, 2, -2}, {-2, 2, 2}, {-2, 0, 2});
        compare(s.positions, s.indices, 600, 13);
    }
}

TEST_CASE("mesh sdf: a wall one voxel thick is never stepped through") {
    Soup s;
    s.box({-4, 0, -0.025f}, {4, 3, 0.025f});  // 5 cm
    sdf::BuildParams params;
    params.maxCells = 64;  // voxels of 12.5 cm, far thicker than the wall
    const auto field = sdf::build(s.positions, s.indices, params);
    REQUIRE(field);
    CHECK(field->voxel > 0.1f);
    Rng rng(3);
    int through = 0;
    for (int n = 0; n < 2000; ++n) {
        const Vec3 from{rng.next_float() * 6 - 3, rng.next_float() * 2 + 0.5f, 1.0f + rng.next_float()};
        const Vec3 to{rng.next_float() * 6 - 3, rng.next_float() * 2 + 0.5f, -1.0f - rng.next_float()};
        sdf::TraceHit hit;
        const Vec3 dir = normalize(to - from);
        if (!field->trace(from, dir, length(to - from), hit, 256) || (from + dir * hit.t).z < -0.025f) ++through;
    }
    CHECK(through == 0);
}

TEST_CASE("mesh sdf: open meshes are two-sided, closed ones with flipped faces still have an inside") {
    Soup open;
    open.quad({0, 0, 0}, {1, 0, 0}, {1, 1, 0}, {0, 1, 0});
    const auto sheet = sdf::build(open.positions, open.indices);
    REQUIRE(sheet);
    CHECK(sheet->twoSided);
    CHECK(sheet->sample({0.5f, 0.5f, 0.0f}) >= 0);
    CHECK(sheet->sample({0.5f, 0.5f, -0.06f}) >= 0);

    Soup s;
    s.box({-1, -1, -1}, {1, 1, 1});
    for (std::size_t i = 0; i < s.indices.size(); i += 3) std::swap(s.indices[i + 1], s.indices[i + 2]);
    const auto inside = sdf::build(s.positions, s.indices);
    REQUIRE(inside);
    CHECK(inside->sample({0, 0, 0}) < 0);
    CHECK(inside->sample({1.4f, 0, 0}) > 0);
}

TEST_CASE("mesh sdf: bad input, cancelling and the import setting") {
    CHECK_FALSE(sdf::build(std::vector<Vec3>{}, std::vector<std::uint32_t>{}));
    CHECK_FALSE(sdf::build({{0, 0, 0}, {1, 0, 0}, {2, 0, 0}}, {0, 1, 2}));         // no area
    CHECK_FALSE(sdf::build({{0, 0, 0}, {1, 0, 0}, {0, 1, 0}}, {0, 1, 3}));         // index out of range
    CHECK_FALSE(sdf::build({{0, 0, 0}, {INFINITY, 0, 0}, {0, 1, 0}}, {0, 1, 2}));  // not finite
    std::atomic<bool> stop{true};
    const Soup s = torus(1.0f, 0.3f, 16, 8);
    const auto cancelled = sdf::build(s.positions, s.indices, {}, &stop);
    REQUIRE_FALSE(cancelled);
    CHECK(cancelled.error().message.find("cancelled") != std::string::npos);

    CHECK(sdf::mode_of(Json::object()) == sdf::Mode::Auto);
    CHECK(sdf::mode_of(Json{{"distanceField", "on"}}) == sdf::Mode::On);
    CHECK(sdf::mode_of(Json{{"distanceField", "off"}}) == sdf::Mode::Off);
    std::string warning;
    CHECK(sdf::mode_of(Json{{"distanceField", "of"}}, &warning) == sdf::Mode::Auto);
    CHECK(warning.find("off") != std::string::npos);
}

TEST_CASE("mesh sdf: the same mesh gives the same file, and the file reads back") {
    const Soup s = torus(1.0f, 0.3f, 32, 16);
    const auto a = sdf::build(s.positions, s.indices), b = sdf::build(s.positions, s.indices);
    REQUIRE(a);
    REQUIRE(b);
    const std::string bytes = sdf::serialize(*a);
    CHECK(bytes == sdf::serialize(*b));
    const auto back = sdf::deserialize(bytes);
    REQUIRE(back);
    CHECK(back->index == a->index);
    CHECK(back->coarse == a->coarse);
    CHECK(back->data == a->data);
    CHECK(back->sample({1.0f, 0.4f, 0}) == a->sample({1.0f, 0.4f, 0}));
    // The cap on stored bricks is kept by taking larger voxels.
    sdf::BuildParams few;
    few.maxBricks = 40;
    const auto coarse = sdf::build(s.positions, s.indices, few);
    REQUIRE(coarse);
    CHECK(coarse->brick_count() <= 40);
    CHECK(coarse->voxel > a->voxel);
}

TEST_CASE("mesh sdf: a damaged file is refused") {
    const Soup s = torus(1.0f, 0.3f, 16, 8);
    const auto field = sdf::build(s.positions, s.indices);
    REQUIRE(field);
    const std::string good = sdf::serialize(*field);
    CHECK_FALSE(sdf::deserialize(""));
    CHECK_FALSE(sdf::deserialize(std::string_view(good).substr(0, 40)));
    CHECK_FALSE(sdf::deserialize(std::string_view(good).substr(0, good.size() - 1)));
    CHECK_FALSE(sdf::deserialize(good + "x"));
    const auto with = [&](std::size_t at, std::uint32_t value) {
        std::string bad = good;
        std::memcpy(bad.data() + at, &value, 4);
        return sdf::deserialize(bad);
    };
    CHECK_FALSE(with(0, 0));            // magic
    CHECK_FALSE(with(8, 99));           // version
    CHECK_FALSE(with(16, 0));           // voxel size
    CHECK_FALSE(with(36, 0x7fffffff));  // bricks along x
    CHECK_FALSE(with(36, 0));
    CHECK_FALSE(with(48, 0xffffffff));  // stored bricks
    CHECK_FALSE(with(52, 0x00ffffff));  // the first brick index
    CHECK_FALSE(with(52, 0xfffffff0));
}
