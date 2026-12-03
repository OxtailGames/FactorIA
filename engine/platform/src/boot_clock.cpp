#include "fa/platform/boot_clock.h"

#include "fa/core/date.h"
#include "fa/platform/local_date.h"

namespace fa {

ClockReading device_clock_reading() {
    ClockReading r;
    r.wallUtcMs = unix_time_ms_now();
    r.utcOffsetMinutes = local_calendar_date().utcOffsetMinutes;
    const BootClockReading boot = boot_clock_now();
    r.monotonicMs = boot.monotonicMs;
    r.bootId = boot.bootId;
    return r;
}

}  // namespace fa
