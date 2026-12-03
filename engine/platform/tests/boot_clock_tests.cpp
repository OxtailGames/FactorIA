#include <doctest.h>

#include <chrono>
#include <thread>

#include "fa/platform/boot_clock.h"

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
