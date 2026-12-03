// Android: the same as Linux. An app that may not read boot_id (SELinux) has an empty id.
#include <time.h>

#include <fstream>
#include <string>

#include "fa/platform/boot_clock.h"

namespace fa {

BootClockReading boot_clock_now() {
    BootClockReading r;
    timespec ts{};
    if (clock_gettime(CLOCK_BOOTTIME, &ts) == 0) r.monotonicMs = std::int64_t(ts.tv_sec) * 1000 + ts.tv_nsec / 1000000;
    std::ifstream f("/proc/sys/kernel/random/boot_id");
    std::string id;
    if (f && std::getline(f, id) && id.size() <= 64) r.bootId = id;
    return r;
}

}  // namespace fa
