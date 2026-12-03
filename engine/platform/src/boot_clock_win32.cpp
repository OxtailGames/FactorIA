// Windows: the interrupt time since the system started, which counts the time the machine slept or hibernated (the
// documentation of the interrupt time says so). It is read from the kernel's shared page (KUSER_SHARED_DATA, always
// mapped read-only at 0x7FFE0000 in every process, 32 and 64 bit and on ARM64; InterruptTime is at +8, in 100 ns
// units, updated at each clock tick: up to 15.6 ms steps), not through GetTickCount64 or QueryPerformanceCounter:
// the popular speed tools hook those functions, and a hook does not see a plain memory read, so this clock keeps its
// real speed and the guarded clock and the speed check (fa/core/speed_watch.h) can tell. GetTickCount64 is only the
// fallback when the page reads 0 or does not settle (the read gives up after 32 tries, each one a few nanoseconds, so a
// kernel that keeps writing the field is not waited for; a system that does not fill it: never seen, kept so the clock
// never reads 0 by a surprise).
// UNTESTED here: compiled only by the Windows CI job; check on a Windows machine that a sleep and a hibernation add to
// it. The boot id is the process session id, not the registry's PrefetchParameters BootId: that counter belongs to the
// prefetcher, may be absent or stop counting with it (SysMain) off, and a stale id would make two boots one. The
// system's boot time is not used either: Windows moves it when the clock is set.
#include <windows.h>

#include <atomic>
#include <cstdint>

#include "fa/platform/boot_clock.h"

namespace fa {

namespace {

// KSYSTEM_TIME: the kernel writes High2Time, then LowPart, then High1Time, so a reader that sees both highs equal has
// a LowPart that belongs to them.
struct KSystemTime {
    ULONG lowPart;
    LONG high1Time;
    LONG high2Time;
};

constexpr std::uintptr_t kInterruptTimeAddress = 0x7FFE0008;

// The interrupt time in 100 ns units, 0 when it does not settle in a few reads (the kernel is writing it each time).
std::uint64_t read_interrupt_time_100ns() {
    const volatile KSystemTime* t = reinterpret_cast<const volatile KSystemTime*>(kInterruptTimeAddress);
    for (int attempt = 0; attempt < 32; ++attempt) {
        const LONG high1 = t->high1Time;
        std::atomic_thread_fence(std::memory_order_acquire);  // the reads below must not move before the first one
        const ULONG low = t->lowPart;
        std::atomic_thread_fence(std::memory_order_acquire);
        const LONG high2 = t->high2Time;
        if (high1 == high2) return (std::uint64_t(std::uint32_t(high1)) << 32) | std::uint64_t(low);
    }
    return 0;
}

}  // namespace

std::int64_t boot_clock_ms() {
    const std::uint64_t t100ns = read_interrupt_time_100ns();
    if (t100ns > 0) return std::int64_t(t100ns / 10000);
    return std::int64_t(GetTickCount64());
}

BootClockReading boot_clock_now() {
    BootClockReading r;
    r.monotonicMs = boot_clock_ms();
    r.bootId = process_session_id();
    return r;
}

}  // namespace fa
