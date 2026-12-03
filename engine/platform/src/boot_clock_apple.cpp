// macOS and iOS: mach_continuous_time counts the time the machine slept (mach_absolute_time does not).
// kern.bootsessionuuid is a uuid the system makes at each boot; kern.boottime is the fallback, but the system moves it
// when the clock is set, so it is used only without the uuid.
#include <mach/mach_time.h>
#include <sys/sysctl.h>
#include <sys/time.h>

#include <cstring>
#include <string>

#include "fa/platform/boot_clock.h"

namespace fa {

namespace {

// The tick ratio does not change while the process runs: ask once (numer 0 when the system refused).
const mach_timebase_info_data_t& timebase() {
    static const mach_timebase_info_data_t tb = [] {
        mach_timebase_info_data_t t{};
        if (mach_timebase_info(&t) != KERN_SUCCESS) t = {};
        return t;
    }();
    return tb;
}

}  // namespace

std::int64_t boot_clock_ms() {
    const mach_timebase_info_data_t& tb = timebase();
    if (tb.denom != 0) {
        // ticks * numer / denom nanoseconds, split so the product cannot overflow 64 bits after many days of uptime.
        const std::uint64_t ticks = mach_continuous_time();
        const std::uint64_t whole = ticks / tb.denom, rest = ticks % tb.denom;
        const std::uint64_t ns = whole * tb.numer + rest * tb.numer / tb.denom;
        return std::int64_t(ns / 1000000);
    }
    return 0;
}

BootClockReading boot_clock_now() {
    BootClockReading r;
    r.monotonicMs = boot_clock_ms();
    // The boot id does not change while the process runs: read it once.
    static const std::string bootId = [] {
        char uuid[64] = {};
        size_t size = sizeof uuid - 1;
        if (sysctlbyname("kern.bootsessionuuid", uuid, &size, nullptr, 0) == 0 && size > 1)
            return std::string(uuid, strnlen(uuid, size));
        timeval boot{};
        size = sizeof boot;
        int mib[2] = {CTL_KERN, KERN_BOOTTIME};
        if (sysctl(mib, 2, &boot, &size, nullptr, 0) == 0) return "boottime-" + std::to_string(boot.tv_sec);
        return process_session_id();
    }();
    r.bootId = bootId;
    return r;
}

}  // namespace fa
