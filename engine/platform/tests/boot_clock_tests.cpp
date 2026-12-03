#include <doctest.h>

#include <chrono>
#include <cstdint>
#include <thread>

#include "fa/platform/boot_clock.h"

#if defined(_WIN32)
#include <windows.h>
#endif

using namespace fa;

TEST_CASE("boot clock: the monotonic clock moves with time, never goes back and the boot id stays") {
    const BootClockReading a = boot_clock_now();
    std::this_thread::sleep_for(std::chrono::milliseconds(60));
    const BootClockReading b = boot_clock_now();
    CHECK(a.monotonicMs > 0);
    CHECK(b.monotonicMs >= a.monotonicMs);
    CHECK(b.monotonicMs - a.monotonicMs < 60 * 1000);  // a safety net far above a 60 ms sleep on a loaded machine
    CHECK(a.bootId == b.bootId);
#if !defined(__EMSCRIPTEN__)
    CHECK_FALSE(a.bootId.empty());  // the system names its boot, or the process session id stands in
#endif
}

TEST_CASE("boot clock: boot_clock_ms and boot_clock_now read the same clock") {
    const std::int64_t before = boot_clock_ms();
    const BootClockReading r = boot_clock_now();
    const std::int64_t after = boot_clock_ms();
    CHECK(before > 0);
    CHECK(r.monotonicMs >= before);
    CHECK(after >= r.monotonicMs);
    CHECK(after - before <
          60 * 1000);  // the two reads are a few microseconds apart; the bound is a net for a stalled VM
#if defined(_WIN32)
    // Catches a wrong address or unit in the read of the kernel's shared page: GetTickCount64 counts the same time
    // (both step at the clock tick, up to 15.6 ms; a hook on it is not what this test runs under).
    // The two reads are a few microseconds apart, but a loaded VM can pause this thread between them: the closest of a few
    // tries is compared, with a margin that still tells a wrong unit (seconds, 100 ns ticks) from the right one.
    std::int64_t closest = INT64_MAX;
    for (int i = 0; i < 20 && closest >= 100; ++i) {
        const std::int64_t tick = std::int64_t(GetTickCount64());
        const std::int64_t now = boot_clock_ms();
        const std::int64_t gap = now > tick ? now - tick : tick - now;
        if (gap < closest) closest = gap;
    }
    CHECK(closest < 100);
#endif
}

TEST_CASE("boot clock: the process session id is made once and looks like one") {
    const std::string& a = process_session_id();
    CHECK(a.rfind("process-", 0) == 0);
    CHECK(a.size() == 8 + 16);
    CHECK(&process_session_id() == &a);
#if defined(_WIN32)
    CHECK(boot_clock_now().bootId == a);  // Windows uses it as the boot id
#endif
}

TEST_CASE("boot clock: the device reading carries the wall clock, the boot clock and a sane time zone") {
    const ClockReading r = device_clock_reading();
    CHECK(r.wallUtcMs > 1'700'000'000'000LL);  // after 2023
    CHECK(r.monotonicMs > 0);
    CHECK(r.utcOffsetMinutes >= -14 * 60);
    CHECK(r.utcOffsetMinutes <= 14 * 60);
}
