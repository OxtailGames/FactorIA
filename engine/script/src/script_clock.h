// The clock behind `game.today({ source })` (docs/scripting/SCRIPTING_RENDER_SERVICES.md, "The date"). Private to the script module.
//
// Three modes, decided by the host and never by the script:
//   fixed  (tests, headless runs, replays: EngineConfig::date): every source answers the run's date, "ok". Nothing reads a clock.
//   live   (a window with the player's real date: EngineConfig::liveClock): "guarded" reads the device's wall and boot clocks, runs the
//          rule of fa/core/guarded_clock.h and keeps its anchor in <save folder>/clock.json; "validator" asks the validator source.
//   test   (game.advanceClock / game.rebootClock called by a test): an invented device whose wall clock is the test's date, so a test
//          can set it back and see the verdict; reset when the test ends.
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <string>

#include "fa/core/date.h"
#include "fa/core/guarded_clock.h"
#include "fa/script/script.h"

namespace fa {

class ScriptClock {
public:
    void set_live(std::function<ClockReading()> reader);
    void set_validator(std::function<ValidatorTimeReading()> reader) { validator_ = std::move(reader); }
    bool live() const { return bool(live_); }

    // The answer of `source`. `date` is the run's date (the device source, and every source in fixed mode). `saveFile` is where the live
    // anchor is kept ("" = nowhere: a memory storage run).
    TodayReading read(ClockSource source, const CalendarDate& date, const std::filesystem::path& saveFile);

    // Test mode: `date` is the invented device's wall clock; these move its clocks. advance: the real time passes (wall and monotonic
    // clock together). reboot: the monotonic clock starts again from 0 under a new boot id.
    void test_advance(const CalendarDate& date, std::int64_t ms);
    void test_reboot(const CalendarDate& date);
    // The test ended: the invented device is gone and the next test starts from the run's date.
    void reset_test();

private:
    ClockReading test_reading(const CalendarDate& date) const;
    void start_test(const CalendarDate& date);
    void persist(const std::filesystem::path& saveFile);

    std::function<ClockReading()> live_;
    std::function<ValidatorTimeReading()> validator_;

    ClockAnchor anchor_;
    bool anchorLoaded_ = false;
    ClockAnchor saved_;  // what the file holds now (valid only after a save or a load)
    bool savedKnown_ = false;
    bool writeFailed_ = false;        // the last write of the anchor failed: retried a minute of trusted time later
    bool writeFailedWarned_ = false;  // the failure is logged once, until a write works again
    std::int64_t failedAtUtcMs_ = 0;
    std::int64_t lastValidatorUtc_ = 0;
    ValidatorTimeReading::State validatorState_ = ValidatorTimeReading::State::Pending;

    // Test mode
    bool test_ = false;
    std::int64_t testMonotonicMs_ = 0;
    std::int64_t testTrueUtcMs_ = 0;  // what the validator would say: moves only when time passes
    int testBoot_ = 1;
};

}  // namespace fa
