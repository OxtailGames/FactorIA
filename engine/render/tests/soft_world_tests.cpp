// The CPU side of the software rays' world (soft_world.h): no GPU device is opened here.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <set>

#include "../../audio/tests/alloc_counter.h"
#include "fa/scene/mesh_geometry.h"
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

// The field of the unit cube.
sdf::MeshSdf cube_field() {
    MeshGeometry mesh;
    for (int c = 0; c < 8; ++c)
        mesh.positions.push_back(Vec3{c & 1 ? 0.5f : -0.5f, c & 2 ? 0.5f : -0.5f, c & 4 ? 0.5f : -0.5f});
    const int faces[6][4] = {{0, 2, 3, 1}, {4, 5, 7, 6}, {0, 1, 5, 4}, {2, 6, 7, 3}, {0, 4, 6, 2}, {1, 3, 7, 5}};
    for (const auto& f : faces)
        for (const int i : {0, 1, 2, 0, 2, 3}) mesh.indices.push_back(std::uint32_t(f[i]));
    auto built = sdf::build(mesh);
    REQUIRE(built);
    return std::move(*built);
}

const std::uint32_t* row(const ClipWorld& world, int index) {
    return world.instance_words().data() + std::size_t(index) * kInstanceWords;
}

// The distance from the camera (at the origin) to the page of a lit point entry.
float distance_of(const CacheEntry& e) {
    const Vec3 lo{e.origin[0], e.origin[1], e.origin[2]};
    const Vec3 hi = lo + Vec3{1, 1, 1} * (e.voxel * float(kPageCells));
    return length(fa::max(lo, fa::min(Vec3{0, 0, 0}, hi)));
}

}  // namespace

TEST_CASE("soft world: a mesh whose field is not uploaded, or that is gone, is marked so that nothing reads it") {
    const sdf::MeshSdf field = cube_field();
    ClipWorld world;
    Source s = box(1, {0, 0, -3}, {2, 2, 2});
    s.field = &field;  // still waiting for its upload
    std::vector<Source> scene{s, box(2, {4, 0, -3}, {1, 1, 1})};
    REQUIRE(settle(world, scene) > 0);
    CHECK(row(world, 0)[29] == kInstanceAway);
    CHECK(row(world, 0)[12] == kNoField);
    CHECK(row(world, 1)[29] == kInstanceBox);
    const auto frame = [&] {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        for (const Source& one : scene) world.add(one);
        world.compose();
    };
    scene[0].fieldOffset = 64;
    frame();
    CHECK(world.instances_changed());
    CHECK(row(world, 0)[29] == kInstanceField);
    CHECK(row(world, 0)[12] == 64);
    scene[0].fieldOffset = kNoField;  // the field buffer is being packed again
    frame();
    CHECK(world.instances_changed());
    CHECK(row(world, 0)[29] == kInstanceAway);
    CHECK(row(world, 0)[12] == kNoField);
    scene[0].fieldOffset = 128;
    frame();
    scene.erase(scene.begin());
    frame();
    CHECK(world.instances_changed());
    CHECK(row(world, 0)[29] == kInstanceAway);
    CHECK(row(world, 0)[12] == kNoField);
    CHECK(row(world, 1)[29] == kInstanceBox);
}

TEST_CASE("soft world: a page that does not fit waits for room, and costs nothing meanwhile") {
    ClipWorld world(80);
    std::vector<Source> scene{box(1, {0, -1, 0}, {24, 0.5f, 24}), box(2, {0, 6, -30}, {4, 4, 0.5f})};
    REQUIRE(settle(world, scene) > 0);
    CHECK(world.counts().pages == 80);
    const int waiting = world.counts().dropped;
    REQUIRE(waiting > 0);
    for (int i = 0; i < 3; ++i) {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        for (const Source& s : scene) world.add(s);
        world.compose();
        CHECK(world.counts().updated == 0);
        CHECK(world.counts().pending == 0);
        CHECK(world.counts().dropped == waiting);
    }
    scene.erase(scene.begin());  // the floor goes: the wall's pages all fit
    REQUIRE(settle(world, scene) > 0);
    CHECK(world.counts().dropped == 0);
    CHECK(world.counts().pages > 0);
    CHECK(world.counts().pages < 80);
    float t = 0.0f;
    CHECK(world.trace(Vec3{0, 6, -20}, Vec3{0, 0, -1}, 30.0f, t));
}

TEST_CASE("soft world: something that never stops moving does not starve the coarse levels") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, 0, -3}, {6, 6, 6})};
    REQUIRE(settle(world, scene) > 0);
    scene.push_back(box(2, {0, 0, -50}, {4, 4, 4}));  // beyond level 0 and 1
    for (int frame = 0; frame < 200; ++frame) {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        scene[0] = box(1, {0.02f * float(frame % 50), 0, -3}, {6, 6, 6});
        for (const Source& s : scene) world.add(s);
        world.compose(8);
    }
    float distance = 0.0f;
    int level = 0;
    REQUIRE(world.sample(Vec3{0, 0, -47.8f}, distance, level));
    CHECK(level >= 2);
    CHECK(std::fabs(distance) < 1.0f);
}

TEST_CASE("soft world: something moving far away leaves the lit points by the camera at rest") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, -1, 0}, {8, 0.5f, 8}), box(2, {70, 0, 0}, {1, 1, 1})};
    const Light lamp{9, Vec3{0, 1, 0}, 6.0f, Vec3{1, 1, 1}};
    const Vec3 sun = normalize(Vec3{0.2f, 1.0f, 0.1f});
    int near_lit = 0, far_lit = 0;
    for (int frame = 0; frame < 600; ++frame) {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        scene[1] = box(2, {70, 0.05f * float(frame % 40), 0}, {1, 1, 1});
        for (const Source& s : scene) world.add(s);
        world.set_lights({&lamp, 1}, sun, Vec3{1, 1, 1});
        world.compose();
        const auto list = world.light_pages();
        if (frame < 400) continue;
        for (const CacheEntry& e : list) ++(distance_of(e) < 6.0f ? near_lit : far_lit);
    }
    CHECK(near_lit == 0);
    CHECK(far_lit > 0);  // those round what moves do change
    // The same thing moving by the camera lights the pages there again.
    for (int frame = 0; frame < 3; ++frame) {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        scene[1] = box(2, {2, 0.05f * float(frame), 0}, {1, 1, 1});
        for (const Source& s : scene) world.add(s);
        world.set_lights({&lamp, 1}, sun, Vec3{1, 1, 1});
        world.compose();
        for (const CacheEntry& e : world.light_pages()) near_lit += distance_of(e) < 6.0f ? 1 : 0;
    }
    CHECK(near_lit > 0);
}

TEST_CASE("soft world: the pages far from a change get the light that bounces off it, and rest again") {
    ClipWorld world;
    std::vector<Source> scene{box(1, {0, -1, 0}, {8, 0.5f, 8}), box(2, {70, 0, 0}, {1, 1, 1})};
    std::vector<Light> lamps{Light{9, Vec3{70, 3, 0}, 6.0f, Vec3{1, 1, 1}}};
    // How many of the pages by the camera, which neither the lamp nor the box reaches, a frame lights.
    const auto frame = [&] {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        for (const Source& s : scene) world.add(s);
        world.set_lights(lamps, Vec3{0, 1, 0}, Vec3{0, 0, 0});
        world.compose();
        int near_lit = 0;
        for (const CacheEntry& e : world.light_pages()) near_lit += distance_of(e) < 6.0f ? 1 : 0;
        return near_lit;
    };
    // The frames until nothing is left to do, and what they lit by the camera.
    const auto settle = [&](int& near_lit) {
        int frames = 0;
        near_lit = 0;
        do near_lit += frame();
        while (++frames < 3000 && (world.counts().unsettled > 0 || world.counts().pending > 0));
        return frames;
    };
    int lit = 0;
    REQUIRE(settle(lit) < 3000);
    CHECK(frame() == 0);

    SUBCASE("a box that moved: once it stands still") {
        scene[1] = box(2, {70, 0.5f, 0}, {1, 1, 1});
        CHECK(settle(lit) < 3000);
        CHECK(lit > 0);
    }
    SUBCASE("a lamp that went: with something else always moving") {
        lamps.clear();
        lit = 0;
        for (int i = 0; i < 200; ++i) {
            scene[1] = box(2, {70, 0.05f * float(i % 40), 0}, {1, 1, 1});
            lit += frame();
        }
        CHECK(lit > 0);
    }
    SUBCASE("something that never stops: now and then") {
        lit = 0;
        for (int i = 0; i < kFarFrames + 200; ++i) {
            scene[1] = box(2, {70, 0.05f * float(i % 40), 0}, {1, 1, 1});
            const int now = frame();
            lit += now;
            if (i < kFarFrames - 1) CHECK(now == 0);
        }
        CHECK(lit > 0);
    }
    int after = 0;
    CHECK(settle(after) < 3000);
    CHECK(frame() == 0);
}

TEST_CASE("soft world: of more lights than fit, those by the camera stay, whatever order they come in") {
    ClipWorld world;
    std::vector<Light> lights;
    for (int i = 0; i < 100; ++i)  // the first ones are the farthest
        lights.push_back(Light{std::uint64_t(i + 1), Vec3{float(100 - i) * 3.0f, 1, 0}, 4.0f, Vec3{1, 1, 1}});
    const auto frame = [&] {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        world.set_lights(lights, Vec3{0, 1, 0}, Vec3{0, 0, 0});
        world.compose();
    };
    frame();
    REQUIRE(int(world.lights().size()) == kMaxLights);
    CHECK(world.lights().front().id == 37);
    CHECK(world.lights().back().id == 100);
    std::reverse(lights.begin(), lights.end());
    frame();
    CHECK_FALSE(world.lights_changed());
}

TEST_CASE("soft world: only a light or a glowing mesh that comes, goes or jumps is a big change") {
    ClipWorld world;
    world.set_follow(true);
    std::vector<Light> lights{Light{1, Vec3{0, 2, 0}, 8.0f, Vec3{2, 2, 2}}};
    std::vector<Source> scene{box(1, {0, 0, -3}, {4, 4, 0.5f})};
    const auto big = [&] {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        for (const Source& s : scene) world.add(s);
        world.set_lights(lights, Vec3{0, 1, 0}, Vec3{0, 0, 0});
        world.compose();
        return world.big_change();
    };
    CHECK(big());  // the lamp is new
    CHECK_FALSE(big());
    lights[0].color = Vec3{2.6f, 2.6f, 2.6f};  // a flicker
    CHECK_FALSE(big());
    lights[0].position.x = 0.5f;
    CHECK_FALSE(big());
    scene.push_back(box(2, {4, 0, -3}, {1, 1, 1}));  // a mesh that does not glow
    CHECK_FALSE(big());
    scene[1].model = Mat4::translate(Vec3{5, 0, -3});
    CHECK_FALSE(big());
    Source glow = box(3, {2, 1, 0}, {0.5f, 0.5f, 0.5f});
    glow.emissive = Vec3{8, 8, 8};
    scene.push_back(glow);
    CHECK(big());  // a glowing mesh comes
    scene[2].emissive = Vec3{9, 9, 9};
    CHECK_FALSE(big());
    scene[2].emissive = Vec3{0, 0, 0};
    CHECK(big());  // and goes out
    lights.clear();
    CHECK(big());
}

TEST_CASE("soft world: a still frame allocates nothing") {
    ClipWorld world;
    std::vector<Source> scene;
    for (std::uint64_t i = 0; i < 400; ++i)
        scene.push_back(box(i + 1, {float(i % 20), 0, float(i / 20)}, {0.5f, 0.5f, 0.5f}));
    std::vector<Light> lamps;
    for (std::uint64_t i = 0; i < 8; ++i)
        lamps.push_back(Light{i + 1, {float(i), 2, 0}, 6.0f, {1, 1, 1}, 0, {0, -1, 0}, -1.0f, -1.0f});
    const auto frame = [&] {
        world.begin(DVec3{}, Vec3{0, 0, 0});
        for (const Source& s : scene) world.add(s);
        world.set_lights(lamps, Vec3{0, -1, 0}, Vec3{1, 1, 1});
        world.compose();
        world.light_pages();
    };
    for (int i = 0; i < 2000; ++i) {
        frame();
        if (world.counts().pending == 0 && world.counts().unsettled == 0) break;
    }
    REQUIRE(world.counts().unsettled == 0);
    frame();
    const audio_test::AllocCounter::Scope scope;
    frame();
    const std::size_t allocations = scope.count();
    if constexpr (audio_test::AllocCounter::available) CHECK(allocations == 0);
}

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
    const Light lamp{1, Vec3{0, 1, 0}, 5.0f, Vec3{1, 1, 1}};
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
        const Light lamp{1, Vec3{0.01f * float(frame), 1, 0}, 100.0f, Vec3{1, 1, 1}};  // moves every frame
        world.begin(DVec3{}, Vec3{0, 0, 0});
        world.add(scene[0]);
        world.set_lights({&lamp, 1}, Vec3{0, 1, 0}, Vec3{0, 0, 0});
        world.compose();
        for (const CacheEntry& e : world.light_pages()) lit.insert(e.slot);
    }
    CHECK(int(lit.size()) == pages);
}
