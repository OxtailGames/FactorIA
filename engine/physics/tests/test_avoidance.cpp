// AvoidanceSolver (fa/physics/avoidance.h): steering around neighbours, hard separation, determinism, the work it does and hostile input.
#include <doctest.h>

#include <cmath>
#include <limits>
#include <vector>

#include "fa/physics/avoidance.h"

using namespace fa;

namespace {

struct Crowd2 {
    std::vector<Vec2> pos, vel, pref, out;
    std::vector<float> rad;
    void add(Vec2 p, Vec2 v, Vec2 want, float r = 0.3f) {
        pos.push_back(p);
        vel.push_back(v);
        pref.push_back(want);
        rad.push_back(r);
        out.push_back({0, 0});
    }
    void solve(AvoidanceSolver& s, const AvoidanceParams& p) { s.solve(pos, vel, pref, rad, p, out); }
};

float dist(Vec2 a, Vec2 b) { return std::sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)); }

}  // namespace

TEST_CASE("avoidance: two agents that meet head on step aside and pass without touching") {
    AvoidanceSolver solver;
    AvoidanceParams params;
    params.strength = 0.8f;
    Crowd2 c;
    c.add({-5, 0}, {1.4f, 0}, {1.4f, 0});
    c.add({5, 0}, {-1.4f, 0}, {-1.4f, 0});
    float closest = 100.0f;
    for (int step = 0; step < 600; ++step) {
        c.solve(solver, params);
        for (std::size_t i = 0; i < 2; ++i) {
            c.vel[i] = c.out[i];
            c.pos[i] = c.pos[i] + c.vel[i] * (1.0f / 60.0f);
        }
        closest = std::min(closest, dist(c.pos[0], c.pos[1]));
        // They head for the far side again once past each other: the preferred velocity never changed.
    }
    CHECK(closest > 0.6f - 0.05f);  // two radii of 0.3 m
    CHECK(c.pos[0].x > 3.0f);
    CHECK(c.pos[1].x < -3.0f);
}

TEST_CASE("avoidance: strength 0 returns the preferred velocity, no neighbours too") {
    AvoidanceSolver solver;
    Crowd2 c;
    c.add({0, 0}, {1, 0}, {1.5f, 0.25f});
    c.add({0.5f, 0}, {-1, 0}, {-1, 0});
    AvoidanceParams p;
    p.strength = 0.0f;
    c.solve(solver, p);
    CHECK(c.out[0].x == doctest::Approx(1.5f));
    CHECK(c.out[0].y == doctest::Approx(0.25f));
    Crowd2 alone;
    alone.add({3, 3}, {0, 0}, {0.5f, 0.5f});
    alone.solve(solver, AvoidanceParams{});
    CHECK(alone.out[0].x == 0.5f);
    CHECK(alone.out[0].y == 0.5f);
}

TEST_CASE("avoidance: separate moves overlapping agents apart until none overlaps, and leaves the others alone") {
    AvoidanceSolver solver;
    std::vector<Vec2> pos;
    std::vector<float> rad;
    // A knot of 25 agents on 0.1 m, and one far away.
    for (int i = 0; i < 25; ++i) {
        pos.push_back({0.1f * float(i % 5), 0.1f * float(i / 5)});
        rad.push_back(0.3f);
    }
    pos.push_back({50, 50});
    rad.push_back(0.3f);
    AvoidanceParams p;
    p.maxNeighbours = 16;
    float first = 0.0f, last = 0.0f;
    for (int round = 0; round < 80; ++round) {
        const float deepest = solver.separate(pos, rad, p);
        if (round == 0) first = deepest;
        last = deepest;
    }
    CHECK(first > 0.4f);
    CHECK(last < 0.02f);
    CHECK(pos.back().x == 50.0f);
    CHECK(pos.back().y == 50.0f);
}

TEST_CASE("avoidance: the same input gives the same output, and agents on one point part deterministically") {
    AvoidanceSolver a, b;
    auto make = [] {
        Crowd2 c;
        for (int i = 0; i < 300; ++i) {
            const float x = float((i * 37) % 23) * 0.5f, y = float((i * 11) % 17) * 0.5f;
            c.add({x, y}, {1, 0}, {float(i % 3) - 1.0f, 0.5f});
        }
        c.add({2, 2}, {0, 0}, {1, 0});  // two on exactly one point
        c.add({2, 2}, {0, 0}, {1, 0});
        return c;
    };
    Crowd2 c1 = make(), c2 = make();
    AvoidanceParams p;
    p.neighbourRadius = 2.0f;
    c1.solve(a, p);
    c2.solve(b, p);
    for (std::size_t i = 0; i < c1.out.size(); ++i) {
        REQUIRE(c1.out[i].x == c2.out[i].x);
        REQUIRE(c1.out[i].y == c2.out[i].y);
    }
    const std::size_t last = c1.out.size() - 1;
    CHECK((c1.out[last].x != c1.out[last - 1].x || c1.out[last].y != c1.out[last - 1].y));
}

TEST_CASE("avoidance: the work is a count of candidates near each agent, not of all agents, and a warm call grows "
          "no scratch array") {
    AvoidanceSolver solver;
    Crowd2 c;
    // 2000 agents on a 45 x 45 lattice of 1 m (about one per square metre).
    for (int i = 0; i < 2000; ++i) c.add({float(i % 45), float(i / 45)}, {0, 0}, {1, 0});
    AvoidanceParams p;
    p.neighbourRadius = 2.0f;
    c.solve(solver, p);
    // Nine cells of 2 m hold about 36 agents: far below the 2000 an all-pairs search would test per agent.
    CHECK(solver.agents() == 2000);
    CHECK(solver.candidates() < 2000ull * 60ull);
    solver.reset_counters();
    CHECK(solver.candidates() == 0);
    const std::size_t warm = solver.scratch_capacity();
    CHECK(warm > 0);
    c.solve(solver, p);
    CHECK(solver.candidates() < 2000ull * 60ull);
    // The same agents again: no scratch array grew (a vector that reallocates changes its capacity), for solve and for separate.
    CHECK(solver.scratch_capacity() == warm);
    solver.separate(c.pos, c.rad, p);
    const std::size_t warmSeparate = solver.scratch_capacity();
    solver.separate(c.pos, c.rad, p);
    CHECK(solver.scratch_capacity() == warmSeparate);
    c.solve(solver, p);
    CHECK(solver.scratch_capacity() == warmSeparate);
}

TEST_CASE("avoidance: hostile input never reads out of bounds and never returns NaN for a finite preferred velocity") {
    AvoidanceSolver solver;
    const float nan = std::numeric_limits<float>::quiet_NaN();
    const float inf = std::numeric_limits<float>::infinity();
    Crowd2 c;
    c.add({0, 0}, {1, 0}, {1, 0});
    c.add({nan, 0}, {1, 0}, {1, 0});
    c.add({1e38f, -1e38f}, {0, 0}, {1, 0});
    c.add({0.2f, 0}, {nan, inf}, {1, 0}, nan);
    c.add({0.3f, 0}, {0, 0}, {nan, 1}, -5.0f);
    AvoidanceParams p;
    p.neighbourRadius = nan;
    p.maxNeighbours = 1000;
    p.strength = 7.0f;
    p.timeHorizon = -1.0f;
    p.maxSpeed = inf;
    c.solve(solver, p);
    for (std::size_t i = 0; i < c.out.size(); ++i) {
        CHECK(std::isfinite(c.out[i].x));
        CHECK(std::isfinite(c.out[i].y));
    }
    // Spans of different sizes: the shortest count is used.
    std::vector<Vec2> out(2);
    solver.solve(c.pos, c.vel, c.pref, c.rad, AvoidanceParams{}, out);
    std::vector<Vec2> pos = c.pos;
    std::vector<float> rad(1, 0.3f);
    CHECK(solver.separate(pos, rad, AvoidanceParams{}) == 0.0f);
    // Empty input is a no-op.
    solver.solve({}, {}, {}, {}, AvoidanceParams{}, {});
}

TEST_CASE("avoidance: a huge spread of positions keeps the grid small") {
    AvoidanceSolver solver;
    Crowd2 c;
    c.add({-1.0e6f, -1.0e6f}, {0, 0}, {1, 0});
    c.add({1.0e6f, 1.0e6f}, {0, 0}, {1, 0});
    c.add({0, 0}, {0, 0}, {1, 0});
    AvoidanceParams p;
    p.neighbourRadius = 0.01f;
    c.solve(solver, p);  // 2e8 x 2e8 cells of 1 cm would never fit: the cells widen instead
    CHECK(c.out[2].x == doctest::Approx(1.0f));
}
