#include "script_clock.h"

#include <algorithm>
#include <exception>
#include <filesystem>
#include <system_error>
#include <iterator>

#include "fa/core/fs.h"
#include "fa/core/log.h"

namespace fa {

namespace {
constexpr std::int64_t kSaveEveryMs =
    60 * 1000;  // the anchor file is rewritten at most once a minute of trusted time, or at a new boot

// An anchor that cannot be read (missing, a folder in its place, a read error) is no anchor: never throws (libstdc++'s
// filebuf throws from a read of a folder, which opens fine on Linux).
std::string read_text_file(const std::filesystem::path& file) {
    std::error_code ec;
    if (!std::filesystem::is_regular_file(file, ec)) return {};
    try {
        fa::fs::ReadStream f(file, std::ios::binary);
        if (!f) return {};
        return std::string(std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>());
    } catch (const std::exception&) {
        return {};
    }
}
}  // namespace

void ScriptClock::set_live(std::function<ClockReading()> reader) {
    live_ = std::move(reader);
    anchorLoaded_ = false;
    anchor_ = ClockAnchor{};
    saved_ = ClockAnchor{};
    savedKnown_ = false;
    writeFailed_ = false;
    writeFailedWarned_ = false;
    failedAtUtcMs_ = 0;
}

ClockReading ScriptClock::test_reading(const CalendarDate& date) const {
    ClockReading r;
    r.wallUtcMs = unix_ms_from_calendar_date(date);
    r.monotonicMs = testMonotonicMs_;
    r.bootId = "test-boot-" + std::to_string(testBoot_);
    r.utcOffsetMinutes = date.utcOffsetMinutes;
    return r;
}

void ScriptClock::start_test(const CalendarDate& date) {
    if (test_) return;
    test_ = true;
    testMonotonicMs_ = 0;
    testTrueUtcMs_ = unix_ms_from_calendar_date(date);
    anchor_ = ClockAnchor{};
    guard_clock(anchor_, test_reading(date));  // the device's clocks agree when the test starts to move them
}

void ScriptClock::test_advance(const CalendarDate& date, std::int64_t ms) {
    start_test(date);
    testMonotonicMs_ += ms;
    testTrueUtcMs_ += ms;
}

void ScriptClock::test_reboot(const CalendarDate& date) {
    start_test(date);
    ++testBoot_;
    testMonotonicMs_ = 0;
}

void ScriptClock::reset_test() {
    test_ = false;
    testMonotonicMs_ = 0;
    testTrueUtcMs_ = 0;
    testBoot_ = 1;
    if (!live_) anchor_ = ClockAnchor{};  // the invented device's anchor (a live clock keeps its own)
}

void ScriptClock::persist(const std::filesystem::path& saveFile) {
    if (saveFile.empty() || !anchor_.valid) return;
    // After a failed write the next try is a minute of trusted time later, whatever changed (a per-frame reader must not write, and
    // log, sixty times a second).
    const bool due = writeFailed_ ? anchor_.lastSeenUtcMs - failedAtUtcMs_ >= kSaveEveryMs
                                  : (!savedKnown_ || saved_.bootId != anchor_.bootId ||
                                     anchor_.lastSeenUtcMs - saved_.lastSeenUtcMs >= kSaveEveryMs);
    if (!due) return;
    const std::string text = clock_anchor_to_json(anchor_).dump();
    auto w = fs::write_bytes(fs::path_to_utf8(saveFile), text.data(), text.size());
    if (!w) {
        if (!writeFailedWarned_)  // said once, until a write works again
            log(LogLevel::Warn, "script",
                "the guarded clock could not keep its anchor in " + fs::path_to_utf8(saveFile) + ": " +
                    w.error().message +
                    ". It still answers, but a restart cannot compare with this run. It tries again every minute.");
        writeFailed_ = true;
        writeFailedWarned_ = true;
        failedAtUtcMs_ = anchor_.lastSeenUtcMs;
        return;
    }
    writeFailed_ = false;
    writeFailedWarned_ = false;
    saved_ = anchor_;
    savedKnown_ = true;
    fs::user_dir_changed();
}

TodayReading ScriptClock::read(ClockSource source, const CalendarDate& date, const std::filesystem::path& saveFile) {
    if (source == ClockSource::Device) return {date, "unchecked"};
    ClockReading reading;
    if (live_) {
        reading = live_();
        if (!anchorLoaded_) {
            anchorLoaded_ = true;
            if (!saveFile.empty()) {
                const std::string text = read_text_file(saveFile);
                if (!text.empty()) {
                    anchor_ = clock_anchor_from_json(parse_json_lenient(text));
                    saved_ = anchor_;
                    savedKnown_ = anchor_.valid;
                }
            }
        }
    } else if (test_) {
        reading = test_reading(date);
    } else {
        return {date, "ok"};  // fixed: the run's date
    }
    const GuardedTime g = guard_clock(anchor_, reading);
    if (live_) persist(saveFile);
    const char* verdict = clock_verdict_name(g.verdict);
    if (source == ClockSource::Guarded) return {calendar_date_from_unix_ms(g.utcMs, reading.utcOffsetMinutes), verdict};

    // The validator source.
    if (!live_) {  // a test: the time the validator would say is the device's real time, which setDate does not move
        return {calendar_date_from_unix_ms(testTrueUtcMs_, reading.utcOffsetMinutes), "ok"};
    }
    ValidatorTimeReading v;
    if (validator_) {
        v = validator_();
    } else {
        v.state = ValidatorTimeReading::State::Unavailable;
        v.message = "this game has no validator to ask for the time: set platform.validator.url in factoria.json "
                    "(docs/platform/PLATFORM_VALIDATOR.md)";
    }
    if (v.state != validatorState_) {  // said once per change, not on every read
        if (v.state == ValidatorTimeReading::State::Unavailable)
            log(LogLevel::Warn, "script",
                "game.today({ source: \"validator\" }) has no signed time: " + v.message +
                    ". It answers with the guarded clock until the validator does.");
        validatorState_ = v.state;
    }
    if (v.state == ValidatorTimeReading::State::Ok) {
        lastValidatorUtc_ = std::max(lastValidatorUtc_, v.utcMs);  // a refresh never moves the time back
        return {calendar_date_from_unix_ms(lastValidatorUtc_, reading.utcOffsetMinutes), "ok"};
    }
    return {calendar_date_from_unix_ms(g.utcMs, reading.utcOffsetMinutes),
            v.state == ValidatorTimeReading::State::Pending ? "pending" : "unavailable"};
}

}  // namespace fa
