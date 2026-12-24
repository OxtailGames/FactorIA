// The clock of a GeometryCache, without a file (playing and drawing one: tools/common/tests/geo_cache_play_test.cpp).
#include <doctest.h>

#include <algorithm>
#include <string>

#include "fa/scene/geo_cache_player.h"

using namespace fa;

TEST_CASE("geo cache clock: once stops at the end of its range and says so once") {
    GeometryCache c;
    c.loop = GeometryCacheLoop::Once;
    CHECK_FALSE(geometry_cache_advance(c, 1.0, 0.75f));
    CHECK(c.time == 0.75f);
    CHECK(geometry_cache_advance(c, 1.0, 0.75f));
    CHECK(c.time == 1.0f);
    CHECK_FALSE(c.playing);
    CHECK_FALSE(geometry_cache_advance(c, 1.0, 0.75f));
    CHECK(c.time == 1.0f);

    // backwards, down to startTime
    c.playing = true;
    c.speed = -1.0f;
    c.startTime = 0.25f;
    CHECK(geometry_cache_advance(c, 1.0, 2.0f));
    CHECK(c.time == 0.25f);
}

TEST_CASE("geo cache clock: loop and ping-pong at the ends of the range") {
    GeometryCache c;
    c.startTime = 0.5f;
    c.endTime = 1.5f;
    c.time = 1.25f;
    geometry_cache_advance(c, 4.0, 0.5f);
    CHECK(c.time == 0.75f);
    c.speed = -1.0f;
    geometry_cache_advance(c, 4.0, 0.5f);
    CHECK(c.time == 1.25f);

    c.speed = 1.0f;
    c.loop = GeometryCacheLoop::PingPong;
    geometry_cache_advance(c, 4.0, 0.5f);  // past the end by 0.25
    CHECK(c.time == 1.25f);
    CHECK(c.backwards);
    geometry_cache_advance(c, 4.0, 1.0f);  // past the start by 0.25
    CHECK(c.time == 0.75f);
    CHECK_FALSE(c.backwards);

    // a time outside the range starts from the nearest end of it
    c.loop = GeometryCacheLoop::Loop;
    c.time = 0.0f;
    geometry_cache_advance(c, 4.0, 0.25f);
    CHECK(c.time == 0.75f);
}

TEST_CASE("geo cache clock: paused, frozen and empty ranges") {
    GeometryCache c;
    c.time = 0.5f;
    c.playing = false;
    CHECK_FALSE(geometry_cache_advance(c, 1.0, 0.25f));
    c.playing = true;
    c.speed = 0.0f;
    CHECK_FALSE(geometry_cache_advance(c, 1.0, 0.25f));
    CHECK(c.time == 0.5f);
    c.speed = 1.0f;
    CHECK_FALSE(geometry_cache_advance(c, 0.0, 0.25f));  // one frame
    CHECK(c.time == 0.0f);
    c.loop = GeometryCacheLoop::Once;
    CHECK(geometry_cache_advance(c, 0.0, 0.25f));
    CHECK_FALSE(c.playing);

    const GeoCacheRange whole = geometry_cache_range(c, 2.0);
    CHECK((whole.start == 0.0f && whole.end == 2.0f));
    c.startTime = 3.0f;
    c.endTime = 1.0f;
    const GeoCacheRange empty = geometry_cache_range(c, 2.0);
    CHECK((empty.start == 2.0f && empty.end == 2.0f));
}

TEST_CASE("geo cache component: contradictions in its data") {
    GeometryCache c;
    c.startTime = 2.0f;
    c.endTime = 1.0f;
    c.materials = Json::object({{"skin", 3}});
    const auto problems = geometry_cache_problems(c);
    auto at = [&](const std::string& pointer) {
        return std::any_of(problems.begin(), problems.end(),
                           [&](const WorldProblem& p) { return p.pointer == pointer; });
    };
    CHECK(at("/endTime"));
    CHECK(at("/materials/skin"));
    CHECK(at("/cache"));
}
