// SpeedWatch (fa/core/speed_watch.h): the clock comparison with injected clocks.
#include <doctest.h>

#include <cmath>

#include "fa/core/speed_watch.h"

using namespace fa;

namespace {

// Drives `watch` for `seconds` of real time in steps of `dt`, on clocks that run at the given rates (1 = real time).
struct Rig {
    SpeedWatch watch;
    double real = 1000.0;  // the true elapsed time
    double steady = 5000.0, platform = 90000.0, wall = 1.7e9;
    int changes = 0;
    bool wallIndependent = true;
    void sample() {
        if (watch.feed({steady, platform, wall, wallIndependent})) ++changes;
    }
    void run(double seconds, double dt, double rateSteady = 1, double ratePlatform = 1, double rateWall = 1) {
        const int n = int(seconds / dt + 0.5);
        for (int i = 0; i < n; ++i) {
            real += dt;
            steady += dt * rateSteady;
            platform += dt * ratePlatform;
            wall += dt * rateWall;
            sample();
        }
    }
};

}  // namespace

TEST_CASE("speed watch: honest clocks are never suspected") {
    Rig r;
    r.sample();
    r.run(120, 1.0 / 60.0);
    CHECK_FALSE(r.watch.verdict().suspected);
    CHECK(r.watch.verdict().windows >= 10);
    CHECK(r.watch.verdict().ratio == doctest::Approx(1.0).epsilon(0.001));
    CHECK(r.changes == 0);
}

TEST_CASE("speed watch: one clock running fast is found after two windows, and clears when it stops") {
    Rig r;
    r.sample();
    r.run(10, 1.0 / 60.0);
    r.run(6, 1.0 / 60.0, 2.0, 1.0, 1.0);       // a tool doubles the steady clock only: one window (10 s on it) is off
    CHECK_FALSE(r.watch.verdict().suspected);  // one window is not enough
    r.run(6, 1.0 / 60.0, 2.0, 1.0, 1.0);
    CHECK(r.watch.verdict().suspected);
    CHECK(r.watch.verdict().ratio == doctest::Approx(2.0).epsilon(0.01));
    CHECK(r.watch.verdict().voter == "platform");  // the wall clock sides with the one that ran at real time
    CHECK(r.changes == 1);
    r.run(25, 1.0 / 60.0);
    CHECK_FALSE(r.watch.verdict().suspected);
    CHECK(r.changes == 2);
}

TEST_CASE("speed watch: a slowed clock is found too, and the platform clock may be the fast one") {
    Rig r;
    r.sample();
    r.run(30, 1.0 / 30.0, 1.0, 1.6, 1.0);
    CHECK(r.watch.verdict().suspected);
    CHECK(r.watch.verdict().ratio == doctest::Approx(1.0 / 1.6).epsilon(0.01));
    CHECK(r.watch.verdict().voter == "steady");
}

TEST_CASE("speed watch: a wall clock that reads the platform clock's source never votes (the web)") {
    Rig r;
    r.wallIndependent = false;
    r.sample();
    r.run(30, 1.0 / 30.0, 1.0, 1.6, 1.6);  // the wall clock repeats the platform clock, as Date.now() does on the web
    CHECK(r.watch.verdict().suspected);
    CHECK(r.watch.verdict().voter == "none");
}

TEST_CASE("speed watch: a ratio under the threshold is not suspected") {
    Rig r;
    r.sample();
    r.run(60, 1.0 / 60.0, 1.1, 1.0, 1.0);
    CHECK_FALSE(r.watch.verdict().suspected);
}

TEST_CASE("speed watch: a sleep or a debugger break is not a speed-up") {
    Rig r;
    r.sample();
    r.run(5, 1.0 / 60.0);
    // The laptop sleeps for an hour: the platform clock (which counts the sleep) jumps, the steady one barely moves.
    r.platform += 3600;
    r.wall += 3600;
    r.sample();
    r.run(60, 1.0 / 60.0);
    // A debugger break of 40 s: every clock but the monotonic steady one on this OS moves, or only one of them does.
    r.steady += 40;
    r.sample();
    r.run(60, 1.0 / 60.0);
    r.platform += 40;
    r.sample();
    r.run(60, 1.0 / 60.0);
    CHECK_FALSE(r.watch.verdict().suspected);
    CHECK(r.changes == 0);
}

TEST_CASE("speed watch: a long frame hitch and a backgrounded app are not a speed-up") {
    Rig r;
    r.sample();
    r.run(5, 1.0 / 60.0);
    r.run(0.9, 0.9);  // a 0.9 s hitch: both clocks advance together
    r.run(20, 1.0 / 60.0);
    // The app is in the background for ten minutes: no frames, no samples; only the first sample after it comes.
    r.steady += 600;
    r.platform += 600;
    r.wall += 600;
    r.sample();
    r.run(30, 1.0 / 60.0);
    CHECK_FALSE(r.watch.verdict().suspected);
    CHECK(r.watch.verdict().ratio == doctest::Approx(1.0).epsilon(0.002));
}

TEST_CASE("speed watch: the wall clock being set or stepped by NTP changes nothing") {
    Rig r;
    r.sample();
    r.run(10, 1.0 / 60.0);
    r.wall += 7200;  // the user sets the clock two hours ahead
    r.sample();
    r.run(10, 1.0 / 60.0);
    r.wall -= 90;  // NTP steps it back
    r.sample();
    r.run(40, 1.0 / 60.0);
    CHECK_FALSE(r.watch.verdict().suspected);
    CHECK(r.watch.verdict().ratio == doctest::Approx(1.0).epsilon(0.002));
}

TEST_CASE("speed watch: a platform without a second clock is never suspected, and reset_window forgets the step") {
    SpeedWatch w;
    for (int i = 0; i < 2000; ++i) CHECK_FALSE(w.feed({i * 0.02, -1.0, 1.0e9 + i * 0.02}));
    CHECK(w.verdict().windows == 0);
    SpeedWatch v;
    v.feed({0, 0, 0});
    v.reset_window();
    CHECK_FALSE(v.feed({0.5, 5000.0, 0.5}));  // the first sample after a reset is a baseline, not a step
    CHECK(v.verdict().windows == 0);
}

TEST_CASE("speed watch: coarse platform ticks (15 ms) do not make a false ratio") {
    Rig r;
    r.sample();
    const double dt = 1.0 / 144.0;
    for (int i = 0; i < 144 * 60; ++i) {
        r.real += dt;
        r.steady += dt;
        r.wall += dt;
        r.platform = std::floor(r.real / 0.015625) * 0.015625;
        r.sample();
    }
    CHECK_FALSE(r.watch.verdict().suspected);
    CHECK(r.watch.verdict().ratio == doctest::Approx(1.0).epsilon(0.01));
}
