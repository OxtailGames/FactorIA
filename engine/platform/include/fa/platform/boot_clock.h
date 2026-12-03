// The device's boot-relative clock: milliseconds since the device started, counting the time it slept, and a name for this start of the
// device. The player cannot set either (the wall clock is what they can set), so the guarded clock (fa/core/guarded_clock.h,
// `game.today({ source: "guarded" })`) compares the two. Like local_date.h, this is a place where the engine reads the real time:
// only a host with a window installs it (EngineConfig::liveClock); tests and headless runs never call it.
//
// What each platform gives (monotonic clock, boot id; precision is what the system's clock steps by):
//   Linux     CLOCK_BOOTTIME (counts suspend; 1 ms);                   /proc/sys/kernel/random/boot_id
//   Android   CLOCK_BOOTTIME (counts suspend; 1 ms);                   /proc/sys/kernel/random/boot_id (empty when the app may not read it)
//   macOS/iOS mach_continuous_time (counts sleep; 1 ms);              sysctl kern.bootsessionuuid (kern.boottime when the system has no uuid)
//   Windows   GetTickCount64 (counts sleep and hibernation; 10-16 ms);  the boot counter of the memory manager in the registry
//             (HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters, BootId); empty when it
//             cannot be read (the key is absent when the
//             prefetcher, SysMain, is off: then a restart only checks "not before the last time seen"). Fast startup continues the kernel's session, so a "shutdown" with it on is not a new boot, as the
//             tick count says too.
//   Web       emscripten_get_now (performance.now: the page's clock, which a hidden tab or a sleeping computer may stop; 1 ms or
//             coarser); no boot id (several browsers stop that clock in sleep, so a page cannot tell a long sleep from a reload):
//             only "not before the last time seen" is checked, as after each reload.
// An empty boot id means "this platform cannot tell boots apart": the guarded clock then checks only "not before the last time seen".
#pragma once

#include <cstdint>
#include <string>

#include "fa/core/guarded_clock.h"

namespace fa {

struct BootClockReading {
    std::int64_t monotonicMs = 0;
    std::string bootId;
};

// The monotonic clock and the boot id now. Never fails: a clock the system does not give reads 0 and an id it does not give is "".
BootClockReading boot_clock_now();

// The device's clocks now, for the guarded clock: the wall clock in UTC milliseconds, the boot clock, and the time zone offset of
// local_calendar_date().
ClockReading device_clock_reading();

}  // namespace fa
