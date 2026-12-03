// A speed-up check: a "speed hack" tool makes the game's clocks run faster (or slower) than real time by hooking the
// functions a game reads time from. The tools usually hook the popular ones (QueryPerformanceCounter, GetTickCount,
// timeGetTime, clock_gettime on the monotonic clock) and miss one. SpeedWatch compares how far two independent
// monotonic clocks moved over a window of seconds and says "suspected" when one ran clearly faster than the other for
// long enough. The wall clock is a third voter: it only says which of the two it sides with (SpeedVerdict::voter, which
// the "tampered" event's detail repeats) and never decides, because the user or NTP can set it.
//
// It is a host-side observer, not simulation state: only the windowed player feeds it (fa_runtime's run_windowed with
// the samples of fa_platform's sample_clocks()); headless runs, tests and replays never do, so a simulation never
// depends on the machine's clocks. The class itself takes its samples as arguments and reads no clock, so it is
// tested with injected ones.
//
// What it does NOT count as a speed-up (each has a test): a sleep or suspend (the clocks disagree about the time spent
// asleep: any step longer than kMaxStep is dropped, not measured), a debugger break (same), a long frame hitch (both
// clocks run the same), the user setting the wall clock or NTP stepping it (the wall clock never decides), an app in
// the background (no frames, no samples), and a short burst: it takes two windows in a row beyond the threshold.
#pragma once

#include <cstdint>
#include <string>

namespace fa {

struct ClockSample {
    double steady = 0;    // seconds on the language runtime's monotonic clock (std::chrono::steady_clock)
    double platform = 0;  // seconds on another monotonic clock the platform offers (< 0: there is none here)
    double wall = 0;      // seconds on the system (wall) clock; may jump
    // false when `platform` reads the same source as `wall` (the web: both are Date.now()): the wall clock then cannot
    // vote, its vote would only repeat the platform clock's, so the voter is always "none".
    bool wallIsIndependent = true;
};

struct SpeedVerdict {
    bool suspected = false;
    double ratio = 1.0;  // steady / platform over the last full window (1 = they agree); > 1: the steady clock ran fast
    std::string voter;   // the clock the wall clock sided with in that window: "steady", "platform" or "none"
    std::uint64_t windows = 0;  // full windows measured so far (a window that reached kWindow seconds of valid steps)
};

class SpeedWatch {
public:
    static constexpr double kWindow = 10.0;     // seconds of valid steps per window
    static constexpr double kThreshold = 1.25;  // a window beyond this ratio (or below its inverse) is "off"
    static constexpr double kMaxStep =
        1.0;  // a step longer than this (either clock) is a sleep, a break or a stall: dropped
    static constexpr int kWindowsToSuspect = 2;  // consecutive "off" windows before suspected becomes true

    // Feeds the next sample. Returns true when the verdict CHANGED (suspected went from false to true or back, once).
    bool feed(const ClockSample& s);
    const SpeedVerdict& verdict() const { return verdict_; }
    // Forgets the window in progress (the app was suspended or resumed: the next step is not a step).
    void reset_window();

private:
    SpeedVerdict verdict_;
    bool havePrev_ = false;
    ClockSample prev_;
    double sumSteady_ = 0, sumPlatform_ = 0, sumWall_ = 0;
    int offWindows_ = 0;
};

}  // namespace fa
