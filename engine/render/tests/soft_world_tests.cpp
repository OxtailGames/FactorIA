// The CPU side of the software rays' world (soft_world.h): no GPU device is opened here.
#include <doctest.h>

#include <cmath>
#include <set>

#include "soft_world.h"

using namespace fa;
using namespace fa::render::soft;

namespace {

// A box of the world: the unit cube scaled to `size` at `at`.
Source box(std::uint64_t id, Vec3 at, Vec3 size, Vec3 albedo = Vec3{0.5f, 0.5f, 0.5f}) {
    Source s;
    s.id = id;
    s.shape = 1;
    s.model = Mat4::translate(at) * Mat4::scale(size);
    s.bmin = Vec3{-0.5f, -0.5f, -0.5f};
    s.bmax = Vec3{0.5f, 0.5f, 0.5f};
    s.albedo = albedo;
    return s;
}

// One frame with the boxes `list`, the camera at `eye`; frames repeat until nothing waits.
template <class List>
int settle(ClipWorld& world, const List& list, Vec3 eye = Vec3{0, 0, 0}, const DVec3& origin = DVec3{}) {
    for (int frame = 1; frame < 2000; ++frame) {
        world.begin(origin, eye);
        for (const Source& s : list) world.add(s);
        world.compose();
        if (world.counts().pending == 0) return frame;
    }
    return -1;
}

}  // namespace

TEST_CASE("soft world: pages only where there is surface, and a still scene does no work") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, -1, 0}, {10, 0.5f, 10}), box(2, {0, 1, -3}, {4, 3, 0.05f})};
    REQUIRE(settle(world, scene) > 0);
    const Counts first = world.counts();
    CHECK(first.instances == 2);
    CHECK(first.pages > 0);
    CHECK(first.pages < 800);  // of 16384 table entries
    CHECK(first.dropped == 0);
    world.begin(DVec3{}, Vec3{0.01f, 0, 0});  // the camera moved inside its page
    for (const Source& s : scene) world.add(s);
    world.compose();
    CHECK(world.counts().updated == 0);
    CHECK_FALSE(world.table_changed());
    CHECK_FALSE(world.instances_changed());
    CHECK(world.rewritten().empty());
    CHECK(world.fresh().empty());
}

TEST_CASE("soft world: a march never passes a wall 5 cm thick, and passes once it is gone") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, 0, -3}, {8, 8, 0.05f})};
    REQUIRE(settle(world, scene) > 0);
    int rays = 0, through = 0, wrong = 0;
    for (int i = -8; i <= 8; ++i)
        for (int j = -8; j <= 8; ++j) {
            const Vec3 from{float(i) * 0.11f, float(j) * 0.13f, 0.0f};
            const Vec3 dir = normalize(Vec3{float(j) * 0.02f, float(i) * 0.02f, -1.0f});
            float t = 0.0f;
            ++rays;
            if (!world.trace(from, dir, 20.0f, t))
                ++through;
            else if (std::fabs(from.z + dir.z * t + 3.0f) > 0.3f)
                ++wrong;  // about one voxel of level 0
        }
    CHECK(rays == 289);
    CHECK(through == 0);
    CHECK(wrong == 0);
    // Away from the wall nothing is hit.
    float t = 0.0f;
    CHECK_FALSE(world.trace(Vec3{0, 0, 0}, Vec3{0, 0, 1}, 50.0f, t));
    scene.clear();
    REQUIRE(settle(world, scene) > 0);
    CHECK_FALSE(world.trace(Vec3{0, 0, 0}, Vec3{0, 0, -1}, 50.0f, t));
    CHECK(world.counts().pages == 0);
    CHECK(world.counts().instances == 0);
}

TEST_CASE("soft world: something that moves rewrites the pages it left and the pages it reached") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, 0, -4}, {1, 1, 1}), box(2, {6, 0, -4}, {1, 1, 1})};
    REQUIRE(settle(world, scene) > 0);
    float t = 0.0f;
    REQUIRE(world.trace(Vec3{0, 0, 0}, Vec3{0, 0, -1}, 20.0f, t));
    CHECK(t == doctest::Approx(3.5f).epsilon(0.08));
    scene[0] = box(1, {0, 3, -4}, {1, 1, 1});
    REQUIRE(settle(world, scene) > 0);
    CHECK_FALSE(world.trace(Vec3{0, 0, 0}, Vec3{0, 0, -1}, 20.0f, t));
    CHECK(world.trace(Vec3{0, 3, 0}, Vec3{0, 0, -1}, 20.0f, t));
}

TEST_CASE("soft world: a camera that travels and a floating origin keep the world where it is") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, 0, -3}, {4, 4, 0.5f}), box(2, {90, 0, -3}, {4, 4, 0.5f})};
    REQUIRE(settle(world, scene) > 0);
    const int here = world.counts().pages;
    // 90 m along x: level 0's window (32 m) leaves the first wall and takes the second.
    REQUIRE(settle(world, scene, Vec3{90, 0, 0}) > 0);
    float t = 0.0f;
    REQUIRE(world.trace(Vec3{90, 0, 0}, Vec3{0, 0, -1}, 20.0f, t));
    CHECK(t == doctest::Approx(2.75f).epsilon(0.1));
    REQUIRE(settle(world, scene) > 0);
    CHECK(world.counts().pages == here);
    // The origin moves 1024 m: the same scene in new local coordinates rewrites nothing.
    for (Source& s : scene) s.model = Mat4::translate(Vec3{-1024, 0, 0}) * s.model;
    world.begin(DVec3{1024, 0, 0}, Vec3{-1024, 0, 0});
    for (const Source& s : scene) world.add(s);
    world.compose();
    CHECK(world.counts().updated == 0);
    CHECK(world.counts().pending == 0);
    CHECK(world.instances_changed());  // the local matrices did change
    REQUIRE(world.trace(Vec3{-1024, 0, 0}, Vec3{0, 0, -1}, 20.0f, t));
    CHECK(t == doctest::Approx(2.75f).epsilon(0.1));
}

TEST_CASE("soft world: lit points are computed a bounded number of pages per frame and then rest") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, -1, 0}, {12, 0.5f, 12})};
    REQUIRE(settle(world, scene) > 0);
    const int pages = world.counts().pages;
    REQUIRE(pages > 0);
    int frames = 0, total = 0;
    for (; frames < 10000; ++frames) {
        const auto list = world.light_pages();
        if (list.empty()) break;
        CHECK(int(list.size()) <= kCachePagesPerFrame);
        total += int(list.size());
    }
    CHECK(total == pages * kCacheUpdates);
    CHECK(world.counts().unsettled == 0);
    // A light that appears lights them again.
    const Light lamp{Vec3{0, 1, 0}, 5.0f, Vec3{1, 1, 1}};
    world.begin(DVec3{}, Vec3{0, 0, 0});
    world.add(scene[0]);
    world.set_lights({&lamp, 1}, Vec3{0, 1, 0}, Vec3{0, 0, 0});
    world.compose();
    CHECK(world.lights_changed());
    CHECK_FALSE(world.headers().empty());
    CHECK_FALSE(world.light_pages().empty());
}

TEST_CASE("soft world: a world that keeps changing lights every page in turn") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, -1, 0}, {40, 0.5f, 40})};
    REQUIRE(settle(world, scene) > 0);
    const int pages = world.counts().pages;
    REQUIRE(pages > 3 * kCachePagesPerFrame);
    std::set<std::uint32_t> lit;
    const int round = (pages + kCachePagesPerFrame - 1) / kCachePagesPerFrame;
    for (int frame = 0; frame < round; ++frame) {
        const Light lamp{Vec3{0.01f * float(frame), 1, 0}, 100.0f, Vec3{1, 1, 1}};  // moves every frame
        world.begin(DVec3{}, Vec3{0, 0, 0});
        world.add(scene[0]);
        world.set_lights({&lamp, 1}, Vec3{0, 1, 0}, Vec3{0, 0, 0});
        world.compose();
        for (const CacheEntry& e : world.light_pages()) lit.insert(e.slot);
    }
    CHECK(int(lit.size()) == pages);
}
