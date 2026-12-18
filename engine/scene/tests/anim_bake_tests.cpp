#include <doctest.h>

#include <atomic>
#include <cstring>
#include <thread>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/animation.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

const char* kModel = "engine/render/tests/data/skinned_two_bone.gltf";

struct Fixture {
    Fixture() {
        old = fs::project_root();
        fs::set_project_root(FA_REPO_ROOT);
    }
    ~Fixture() { fs::set_project_root(old); }
    std::filesystem::path old;
};

std::shared_ptr<const SkeletonAsset> model() {
    auto r = load_skeleton(kModel);
    REQUIRE(r.ok());
    return *r;
}

}  // namespace

TEST_CASE("bake: frames, texel layout and the pose of a frame equal the live palette at that time") {
    Fixture fx;
    auto sk = model();
    auto r = bake_named_clip(*sk, "Bend", 30, true);
    REQUIRE(r.ok());
    const BakedClip& b = **r;
    CHECK(b.frames == 30);        // 1 s at 30 fps, looping: the first pose is not repeated at the end
    CHECK(b.paletteTexels == 6);  // two joints, three texels each
    CHECK(b.texels.size() == std::size_t(30) * 6 * 4);
    for (int f : {0, 7, 29}) {
        Pose pose = rest_pose(*sk);
        sample_clip(*sk, sk->clips[0], b.frame_time(f), pose);
        const std::vector<Mat4> live = skin_palette(*sk, pose, 0);
        const float* t = b.frame_data(f);
        for (std::size_t j = 0; j < live.size(); ++j)
            for (int r3 = 0; r3 < 3; ++r3)
                for (int c = 0; c < 4; ++c)
                    CHECK(t[(j * 3 + std::size_t(r3)) * 4 + std::size_t(c)] == doctest::Approx(live[j].at(c, r3)));
    }
}

TEST_CASE("bake: the same inputs give the same bytes, a non-looping clip ends on its last pose") {
    Fixture fx;
    auto sk = model();
    auto a = bake_named_clip(*sk, "Bend", 24, false);
    auto b = bake_named_clip(*sk, "Bend", 24, false);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK((*a)->frames == 25);
    CHECK((*a)->texels == (*b)->texels);
    CHECK((*a)->frame_time((*a)->frames - 1) == doctest::Approx(1.0f));
    CHECK((*a)->frame_at_phase(1.0f) == 24);
    CHECK((*a)->frame_at_phase(-3.0f) == 0);
    auto loop = bake_named_clip(*sk, "Bend", 24, true);
    REQUIRE(loop.ok());
    CHECK((*loop)->frame_at_phase(1.25f) == 6);  // a looping clip wraps
}

TEST_CASE("bake: errors name the fix, and the size is checked before anything is allocated") {
    Fixture fx;
    auto sk = model();
    auto noClip = bake_named_clip(*sk, "Bnd", 30, true);
    REQUIRE_FALSE(noClip.ok());
    CHECK(noClip.error().to_string().find("Bend") != std::string::npos);
    CHECK_FALSE(bake_named_clip(*sk, "Bend", 0, true).ok());
    CHECK_FALSE(bake_named_clip(*sk, "Bend", 1000, true).ok());
    auto small = bake_named_clip(*sk, "Bend", 30, true, 100);  // 180 texels needed
    REQUIRE_FALSE(small.ok());
    CHECK(small.error().to_string().find("bakedAnimationTexels") != std::string::npos);
    CHECK(bake_texel_count(*sk, 30) == 180);
    CHECK(bake_texel_count(*sk, 1 << 30) == std::uint64_t(6) << 30);  // 64-bit
    CHECK(bake_frame_count(1000.0f, 120, true) == 0);
    CHECK(bake_frame_count(0.0f, 30, true) == 1);
}

TEST_CASE("bake cache: one entry per key, a generation that moves, unused entries dropped, a budget") {
    Fixture fx;
    auto sk = model();
    BakedClipCache cache;
    const std::uint64_t g0 = cache.generation();
    auto a = cache.get(sk, "Bend", 30, true);
    REQUIRE(a.ok());
    const std::uint64_t g1 = cache.generation();
    CHECK(g1 > g0);
    auto again = cache.get(sk, "Bend", 30, true);
    REQUIRE(again.ok());
    CHECK(again->get() == a->get());
    CHECK(cache.generation() == g1);
    CHECK(cache.size() == 1);
    CHECK(cache.texels() == 180);
    auto other = cache.get(sk, "Bend", 15, true);
    REQUIRE(other.ok());
    CHECK(cache.size() == 2);
    CHECK_FALSE(cache.get(sk, "Bend", 10, true, 200).ok());  // 180 + 60 > 200
    CHECK(cache.size() == 2);
    other = Result<std::shared_ptr<const BakedClip>>(make_error("x", "y"));
    again = Result<std::shared_ptr<const BakedClip>>(make_error("x", "y"));
    CHECK(cache.drop_unused());  // the 15 fps one: nobody holds it; the 30 fps one is held by `a`
    CHECK(cache.size() == 1);
    CHECK(cache.generation() > g1);
    a = Result<std::shared_ptr<const BakedClip>>(make_error("x", "y"));
    CHECK(cache.drop_unused());
    CHECK(cache.size() == 0);
    CHECK(cache.texels() == 0);
}

TEST_CASE("bake cache: a model read again under the same path bakes its clips again") {
    Fixture fx;
    auto sk = model();
    BakedClipCache cache;
    auto a = cache.get(sk, "Bend", 30, true);
    REQUIRE(a.ok());
    CHECK(cache.get(sk, "Bend", 30, true)->get() == a->get());
    // The same path, another object (the file was written again): its clip is baked again, and the stale one leaves the budget count.
    auto changed = std::make_shared<SkeletonAsset>(*sk);
    for (AnimClip& c : changed->clips) c.duration *= 2.0f;
    auto b = cache.get(changed, "Bend", 30, true);
    REQUIRE(b.ok());
    CHECK(b->get() != a->get());
    CHECK((*b)->frames == 60);
    CHECK((*a)->frames == 30);  // the holder of the old one still reads it
    CHECK(cache.size() == 1);
    CHECK(cache.texels() == 360);
    CHECK(cache.get(changed, "Bend", 30, true)->get() == b->get());
    // A budget the stale entry filled does not refuse its replacement.
    BakedClipCache tight;
    REQUIRE(tight.get(sk, "Bend", 30, true, 200).ok());
    CHECK(tight.get(sk, "Bend", 30, true, 200).ok());
    auto same = std::make_shared<SkeletonAsset>(*sk);
    CHECK(tight.get(same, "Bend", 30, true, 200).ok());
    CHECK(tight.texels() == 180);
}

TEST_CASE("bake cache: threads asking for the same clips share one bake each") {
    Fixture fx;
    auto sk = model();
    BakedClipCache cache;
    constexpr int kThreads = 4;
    std::vector<std::shared_ptr<const BakedClip>> got(kThreads * 2);
    std::atomic<int> failed{0};
    std::vector<std::thread> threads;
    for (int t = 0; t < kThreads; ++t)
        threads.emplace_back([&, t] {
            for (int round = 0; round < 20; ++round) {
                auto x = cache.get(sk, "Bend", 30, true);
                auto y = cache.get(sk, "Bend", 15, false);
                if (!x || !y) {
                    ++failed;
                    return;
                }
                got[std::size_t(t) * 2] = *x;
                got[std::size_t(t) * 2 + 1] = *y;
            }
        });
    for (std::thread& th : threads) th.join();
    CHECK(failed.load() == 0);
    CHECK(cache.size() == 2);
    for (int t = 1; t < kThreads; ++t) {
        CHECK(got[std::size_t(t) * 2] == got[0]);
        CHECK(got[std::size_t(t) * 2 + 1] == got[1]);
    }
    CHECK(cache.texels() == 180 + (*got[1]).texels.size() / 4);
}

TEST_CASE("bake cache: threads asking for clips while another drops the unused ones, as end_frame does every frame") {
    Fixture fx;
    auto sk = model();
    BakedClipCache cache;
    constexpr int kThreads = 3;
    std::atomic<int> failed{0};
    std::atomic<bool> stop{false};
    std::thread dropper([&] {
        while (!stop.load()) {
            cache.drop_unused();
            std::this_thread::yield();
        }
    });
    std::vector<std::thread> threads;
    for (int t = 0; t < kThreads; ++t)
        threads.emplace_back([&] {
            for (int round = 0; round < 30; ++round) {
                auto x = cache.get(sk, "Bend", 30, true);
                auto y = cache.get(sk, "Bend", 15, false);
                // a clip a thread holds stays valid while the cache drops its entry
                if (!x || !y || !*x || !*y || (*x)->texels.empty() || (*y)->texels.empty()) {
                    ++failed;
                    return;
                }
            }
        });
    for (std::thread& th : threads) th.join();
    stop = true;
    dropper.join();
    CHECK(failed.load() == 0);
    cache.drop_unused();
    CHECK(cache.size() == 0);
    CHECK(cache.texels() == 0);
}
