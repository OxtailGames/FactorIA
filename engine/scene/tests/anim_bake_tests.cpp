#include <doctest.h>

#include <cstring>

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
