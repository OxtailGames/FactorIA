// Linux: CLOCK_BOOTTIME counts the time the machine slept; the kernel's boot_id names this start (without it, the
// process session id does).
#include <time.h>

#include <fstream>
#include <string>

#include "fa/platform/boot_clock.h"

namespace fa {

std::int64_t boot_clock_ms() {
    timespec ts{};
    if (clock_gettime(CLOCK_BOOTTIME, &ts) == 0) return std::int64_t(ts.tv_sec) * 1000 + ts.tv_nsec / 1000000;
    return 0;
}

BootClockReading boot_clock_now() {
    BootClockReading r;
    r.monotonicMs = boot_clock_ms();
    // The boot id does not change while the process runs: read it once.
    static const std::string bootId = [] {
        std::ifstream f("/proc/sys/kernel/random/boot_id");
        std::string id;
        if (f && std::getline(f, id) && id.size() <= 64) return id;
        return process_session_id();  // no boot id (an app that may not read it): the session of this process
    }();
    r.bootId = bootId;
    return r;
}

}  // namespace fa
