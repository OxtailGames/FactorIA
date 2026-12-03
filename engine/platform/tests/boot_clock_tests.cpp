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
#if (defined(__linux__) && !defined(__ANDROID__)) || defined(__APPLE__)
    CHECK_FALSE(a.bootId.empty());  // the kernel (or macOS) names its boot
#endif
}

TEST_CASE("boot clock: the device reading carries the wall clock, the boot clock and a sane time zone") {
    const ClockReading r = device_clock_reading();
    CHECK(r.wallUtcMs > 1'700'000'000'000LL);  // after 2023
    CHECK(r.monotonicMs > 0);
    CHECK(r.utcOffsetMinutes >= -14 * 60);
    CHECK(r.utcOffsetMinutes <= 14 * 60);
}
