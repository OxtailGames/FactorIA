// The motion matcher's search (motion_match.cpp, M115.5): the cost, the weights, the scale, ties and what a row may not be.
#include <doctest.h>

#include <cmath>
#include <limits>

#include "fa/scene/motion_match.h"

using namespace fa;

namespace {

// A database of `n` rows of one looping clip (10 s) whose features are made by `make`.
template <class F>
MotionDb make_db(std::size_t n, F make, bool loop = true) {
    MotionDb db;
    MotionDbClip clip;
    clip.path = "anim/test.anim.json";
    clip.duration = 10.0f;
    clip.loop = loop;
    db.clips.push_back(clip);
    for (std::size_t i = 0; i < n; ++i) {
        MotionDbEntry e;
        e.clip = 0;
        e.frame = std::uint32_t(i);
        db.entries.push_back(e);
        db.features.push_back(make(i));
    }
    return db;
}

// Row i: a trajectory that goes forward i / 10 metres per 0.2 s, feet and hips that grow with i / 7.
MotionFeature ramp(std::size_t i) {
    MotionFeature f;
    for (std::size_t k = 0; k < 3; ++k) {
        f.trajectory[4 * k + 1] = float(i) / 10.0f * float(k + 1);
        f.trajectory[4 * k + 3] = 1.0f;
    }
    for (std::size_t d = 0; d < f.feet.size(); ++d) f.feet[d] = float(i % 7) * 0.1f + float(d) * 0.01f;
    f.hips = {0.0f, 0.0f, float(i) / 10.0f};
    return f;
}

}  // namespace

TEST_CASE("motion match: a query equal to a row finds that row at cost 0, and reports the rows it weighed") {
    const MotionDb db = make_db(200, ramp);
    for (std::size_t want : {0u, 1u, 77u, 199u}) {
        const MotionMatch m = motion_match_search(db, db.features[want], {});
        CHECK(m.index == int(want));
        CHECK(m.total == doctest::Approx(0.0f).scale(1.0));
        CHECK(m.rows == 200);
    }
    const MotionMatch none = motion_match_search(MotionDb{}, MotionFeature{}, {});
    CHECK(none.index == -1);
    CHECK(none.rows == 0);
}

TEST_CASE("motion match: the cost is the weight times the mean squared difference of each part, divided by the scale") {
    MotionDb db = make_db(2, [](std::size_t i) {
        MotionFeature f;
        if (i == 1) {
            f.trajectory[0] = 2.0f;  // one of 12 dimensions, 2 away
            f.feet[0] = 3.0f;        // one of 12, 3 away
            f.hips[0] = 1.0f;        // one of 3, 1 away
        }
        return f;
    });
    const MotionMatch m = motion_match_search(db, db.features[1], {});
    CHECK(m.index == 1);
    // against row 0 (all zeros) the cost of row 1's own query is what row 0 would cost: weigh row 0 as the query.
    MotionSearchOptions options;
    options.current = 1;
    options.neighbourFrames = 0;
    const MotionMatch q = motion_match_search(db, MotionFeature{}, {1.0f, 1.0f, 1.0f}, options);
    CHECK(q.index == 0);
    CHECK(q.currentTotal == doctest::Approx(4.0f / 12.0f + 9.0f / 12.0f + 1.0f / 3.0f));
    MotionWeights w;
    w.trajectory = 3.0f;
    w.feet = 0.0f;
    w.hips = 0.0f;
    const MotionMatch only = motion_match_search(db, MotionFeature{}, w, options);
    CHECK(only.currentTotal == doctest::Approx(3.0f * 4.0f / 12.0f));
    // the scale divides the dimension before it is squared: 2 / 2 = 1
    db.scale[0] = 2.0f;
    const MotionMatch scaled = motion_match_search(db, MotionFeature{}, w, options);
    CHECK(scaled.currentTotal == doctest::Approx(3.0f * 1.0f / 12.0f));
}

TEST_CASE("motion match: the weights change the pick") {
    // Row 0 has the right trajectory and the wrong hips, row 1 the opposite.
    MotionDb db = make_db(2, [](std::size_t i) {
        MotionFeature f;
        if (i == 0) f.hips = {3.0f, 0.0f, 0.0f};
        if (i == 1) f.trajectory[1] = 3.0f;
        return f;
    });
    MotionFeature query;  // the trajectory of row 0 is 0 (right), the hips of row 1 are 0 (right)
    MotionWeights trajectoryMatters{10.0f, 1.0f, 1.0f};
    CHECK(motion_match_search(db, query, trajectoryMatters).index == 0);  // row 1 costs 9 / 12 x 10, row 0 9 / 3
    MotionWeights hipsMatter{1.0f, 1.0f, 10.0f};
    CHECK(motion_match_search(db, query, hipsMatter).index == 1);
    // A part with weight 0 is ignored; a weight that is not a number counts 1, a negative one counts 0, never a NaN cost.
    MotionWeights off{0.0f, 0.0f, 0.0f};
    const MotionMatch m = motion_match_search(db, query, off);
    CHECK(m.index == 0);  // all equal: the lowest
    CHECK(m.total == 0.0f);
    MotionWeights negative{-1.0f, -4.0f, -0.5f};  // a negative weight counts 0: the same as `off`
    const MotionMatch n = motion_match_search(db, query, negative);
    CHECK(n.index == m.index);
    CHECK(n.total == 0.0f);
    MotionWeights bad{std::numeric_limits<float>::quiet_NaN(), -4.0f, 1.0f};
    const MotionMatch b = motion_match_search(db, query, bad);
    CHECK(b.index >= 0);
    CHECK(std::isfinite(b.total));
}

TEST_CASE("motion match: the scale makes metres and speeds count alike") {
    // Dimension 0 (metres) differs by 1 over a spread of 100, dimension 24 (hips speed) differs by 0.5 over a spread of 0.1.
    MotionDb db = make_db(2, [](std::size_t i) {
        MotionFeature f;
        if (i == 0) f.trajectory[0] = 1.0f;
        if (i == 1) f.hips[0] = 0.5f;
        return f;
    });
    db.scale[0] = 100.0f;
    db.scale[24] = 0.1f;
    // Raw, row 0 is nearer (1 against 0.5 per dimension would pick row 1); the scale says row 0 is a tiny step and row 1 a big one.
    CHECK(motion_match_search(db, MotionFeature{}, {}).index == 0);
    MotionDb raw = db;
    raw.scale.fill(1.0f);
    CHECK(motion_match_search(raw, MotionFeature{}, {1.0f, 1.0f, 0.1f}).index == 1);
}

TEST_CASE("motion match: ties go to the lower index, and the row playing keeps a tie") {
    const MotionDb db = make_db(40, [](std::size_t) { return MotionFeature{}; });
    CHECK(motion_match_search(db, MotionFeature{}, {}).index == 0);
    MotionSearchOptions options;
    options.current = 25;
    CHECK(motion_match_search(db, MotionFeature{}, {}, options).index == 25);
    // A row beating the one playing by less than the stay factor does not win; by more it does.
    MotionDb two = make_db(20, [](std::size_t i) {
        MotionFeature f;
        f.hips[0] = i == 10 ? 1.0f : (i == 0 ? 0.9f : 5.0f);
        return f;
    });
    options.current = 10;
    options.stayFactor = 0.5f;  // row 10 counts half: it costs 1/3 x 0.5, row 0 0.81/3
    CHECK(motion_match_search(two, MotionFeature{}, {}, options).index == 10);
    options.stayFactor = 1.0f;
    CHECK(motion_match_search(two, MotionFeature{}, {}, options).index == 0);
}

TEST_CASE("motion match: the neighbourhood of the playing row, clip ends and mirrored rows are not candidates") {
    MotionDb db = make_db(100, ramp);
    // current = 50: the rows 47..53 are skipped except 50 itself; the query is row 52's feature, so the best other row is far.
    MotionSearchOptions options;
    options.current = 50;
    options.neighbourFrames = 3;
    const MotionMatch near = motion_match_search(db, db.features[52], {}, options);
    CHECK(near.index != 52);
    CHECK(near.index != 51);
    CHECK(near.rows == 100 - 6);  // 47, 48, 49, 51, 52, 53 skipped
    options.neighbourFrames = 0;
    CHECK(motion_match_search(db, db.features[52], {}, options).index == 52);

    // A clip that does not loop: rows with less than `playableSeconds` left (frames 80..99 of 100 at 30 Hz of a 10 s clip are all
    // playable, so shorten the clip to 3 s: frames from 3 - 1 s = 60 on are not).
    MotionDb once = make_db(100, ramp, false);
    once.clips[0].duration = 3.0f;
    MotionSearchOptions end;
    end.playableSeconds = 1.0f;
    const MotionMatch late = motion_match_search(once, once.features[95], {}, end);
    CHECK(late.index <= 60);  // frame 60 = 2.0 s; 1.0 s remain
    CHECK(late.rows == 61);
    // The same clip looping may be entered anywhere.
    once.clips[0].loop = true;
    CHECK(motion_match_search(once, once.features[95], {}, end).index == 95);

    // Mirrored rows are left out when asked.
    MotionDb mirror = make_db(10, ramp);
    mirror.entries[4].mirrored = true;
    MotionSearchOptions side;
    side.allowMirrored = false;
    const MotionMatch m = motion_match_search(mirror, mirror.features[4], {}, side);
    CHECK(m.index != 4);
    CHECK(motion_match_search(mirror, mirror.features[4], {}).index == 4);
}

TEST_CASE("motion match: hostile input gives an answer, never a read outside the database") {
    MotionDb db = make_db(8, ramp);
    db.entries[3].clip = 9;  // names a clip the database does not have: never chosen
    MotionFeature q = db.features[3];
    CHECK(motion_match_search(db, q, {}).index != 3);
    q.trajectory[2] = std::numeric_limits<float>::quiet_NaN();  // a query value that is not a number counts 0
    q.hips[1] = std::numeric_limits<float>::infinity();
    const MotionMatch m = motion_match_search(db, q, {});
    CHECK(m.index >= 0);
    CHECK(std::isfinite(m.total));
    db.features.resize(5);  // fewer rows of features than entries: the search stays inside both
    CHECK(motion_match_search(db, db.features[2], {}).index == 2);
    CHECK(motion_match_search(db, db.features[2], {}, std::optional<int>(7)).index == 2);  // `current` outside: ignored
    CHECK(motion_match_search(db, db.features[2], {}, std::optional<int>(-4)).index == 2);
    db.scale[5] = 0.0f;
    db.scale[6] = -1.0f;
    CHECK(std::isfinite(motion_match_search(db, db.features[2], {}).total));
}

TEST_CASE("motion match: the same search twice gives the same answer") {
    const MotionDb db = make_db(500, ramp);
    MotionFeature q = ramp(123);
    q.trajectory[1] += 0.013f;
    const MotionMatch a = motion_match_search(db, q, {1.0f, 0.5f, 2.0f}, 40);
    const MotionMatch b = motion_match_search(db, q, {1.0f, 0.5f, 2.0f}, 40);
    CHECK(a.index == b.index);
    CHECK(a.total == b.total);
    CHECK(a.rows == b.rows);
}

TEST_CASE("motion match: the bone on the other side of the body, in any case and any common naming") {
    CHECK(motion_other_side_name("arm_l") == "arm_r");
    CHECK(motion_other_side_name("arm_r") == "arm_l");
    CHECK(motion_other_side_name("Arm_L") == "Arm_R");
    CHECK(motion_other_side_name("ARM_L") == "ARM_R");
    CHECK(motion_other_side_name("Arm.R") == "Arm.L");
    CHECK(motion_other_side_name("hand-l") == "hand-r");
    CHECK(motion_other_side_name("Hand_Left") == "Hand_Right");
    CHECK(motion_other_side_name("hand_right") == "hand_left");
    CHECK(motion_other_side_name("LeftArm") == "RightArm");
    CHECK(motion_other_side_name("left_arm") == "right_arm");
    CHECK(motion_other_side_name("mixamorig:RightLeg") == "mixamorig:LeftLeg");
    // Names that only look like a side, and bones on the middle plane, have no partner.
    CHECK(motion_other_side_name("spine").empty());
    CHECK(motion_other_side_name("pelvis").empty());
    CHECK(motion_other_side_name("l").empty());
    CHECK(motion_other_side_name("_l").empty());
    CHECK(motion_other_side_name("leftover").empty());
    CHECK(motion_other_side_name("shell").empty());
    CHECK(motion_other_side_name("").empty());
}
