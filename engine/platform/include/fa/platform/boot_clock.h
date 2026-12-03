// The device's boot-relative clock: milliseconds since the device started, counting the time it slept, and a name for
// this start of the device. The player cannot set either (the wall clock is what they can set), so the guarded clock
// (fa/core/guarded_clock.h, `game.today({ source: "guarded" })`) compares the two. Like local_date.h, this is a place
// where the engine reads the real time: only a host with a window installs it (EngineConfig::liveClock); tests and
// headless runs never call it.
//
// What each platform gives (monotonic clock, boot id; precision is what the system's clock steps by):
//   Linux      CLOCK_BOOTTIME (counts suspend; 1 ms); /proc/sys/kernel/random/boot_id
//   Android    CLOCK_BOOTTIME (counts suspend; 1 ms); /proc/sys/kernel/random/boot_id, or the process session id when
//              the app may not read it
//   macOS/iOS  mach_continuous_time (counts sleep; 1 ms); sysctl kern.bootsessionuuid (kern.boottime when the system
//              has no uuid)
//   Windows    the interrupt time read from KUSER_SHARED_DATA (0x7FFE0008, 100 ns units, updated by the kernel at each
//              clock tick: up to 15.6 ms steps), which an API hook on GetTickCount64 or QueryPerformanceCounter does not
//              see; GetTickCount64 only when that page reads 0; the process session id. That the interrupt time keeps
//              counting across sleep and hibernation is what its documentation says; it is NOT verified here (check
//              it on a Windows machine, with a sleep and a hibernation). The registry's PrefetchParameters BootId is not
//              used: it belongs to the prefetcher, may be absent, may stop updating with the prefetcher (SysMain)
//              off, and a stale id would call two boots one, which hides a forward step. A per-run id costs only
//              that every new run is "another boot" (status unknown, "not before the last time seen" checked). Fast
//              startup continues the kernel's session, so a "shutdown" with it on keeps the tick count too.
//   Web        emscripten_get_now (performance.now: the page's clock, which a hidden tab or a sleeping computer may
//              stop; 1 ms or coarser); no boot id, not even a session one (several browsers stop that clock in
//              sleep, so a long sleep would look like a jump). Every read checks only "not before the last time
//              seen" and says unknown, never ok. A web game that needs more uses the validator source.
//
// The boot id names one start of the device. Where the system gives none, the PROCESS SESSION ID
// (process_session_id(): random, made once per process) stands in: checks within one run work (ok, jumped,
// wentBack) and every new process counts as another boot, so only "not before the last time seen" is checked between
// two runs. An empty id (the web only) means "cannot tell boots apart at all": the guarded clock then checks only
// "not before the last time seen", at every read.
#pragma once

#include <cstdint>
#include <string>

#include "fa/core/guarded_clock.h"

namespace fa {

struct BootClockReading {
    std::int64_t monotonicMs = 0;
    std::string bootId;
};

// A name for this run of the program: "process-" and 16 hex digits of random bytes, made once. The boot id where the
// system has none.
const std::string& process_session_id();

// The monotonic clock alone, in milliseconds: boot_clock_now().monotonicMs without copying the boot id (a string), for
// code that reads it every frame (sample_clocks()). Reads 0 where the system gives no such clock.
std::int64_t boot_clock_ms();

// The monotonic clock and the boot id now. Never fails: a clock the system does not give reads 0; the id is never empty
// except on the web.
BootClockReading boot_clock_now();

// The device's clocks now, for the guarded clock: the wall clock in UTC milliseconds, the boot clock, and the time zone
// offset of local_calendar_date().
ClockReading device_clock_reading();

}  // namespace fa
