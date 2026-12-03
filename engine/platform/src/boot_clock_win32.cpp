// Windows: GetTickCount64 is the interrupt time since the system started; the documentation counts the time the machine
// slept or hibernated (10-16 ms steps). UNTESTED here: compiled only by the Windows CI job; check on a Windows machine
// that a sleep and a hibernation add to it. The boot id is the process session id, not the registry's
// PrefetchParameters BootId: that counter belongs to the prefetcher, may be absent or stop counting with it (SysMain)
// off, and a stale id would make two boots one. The system's boot time is not used either: Windows moves it when the
// clock is set.
#include <windows.h>

#include "fa/platform/boot_clock.h"

namespace fa {

BootClockReading boot_clock_now() {
    BootClockReading r;
    r.monotonicMs = std::int64_t(GetTickCount64());
    r.bootId = process_session_id();
    return r;
}

}  // namespace fa
