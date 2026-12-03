#include "fa/platform/boot_clock.h"

#include <chrono>
#include <cstdio>
#include <span>

#include "fa/core/crypto.h"
#include "fa/core/date.h"
#include "fa/platform/local_date.h"

namespace fa {

const std::string& process_session_id() {
    static const std::string id = [] {
        std::uint8_t bytes[8] = {};
        std::uint64_t v = 0;
        if (crypto::random_bytes(std::span<std::uint8_t>(bytes, sizeof bytes))) {
            for (std::uint8_t b : bytes) v = (v << 8) | b;
        } else {  // the system refused random bytes: the start time and an address still tell two runs apart
            v = std::uint64_t(std::chrono::steady_clock::now().time_since_epoch().count()) ^
                (std::uint64_t(unix_time_ms_now()) << 20) ^ std::uint64_t(reinterpret_cast<std::uintptr_t>(&v));
        }
        char buf[40];
        std::snprintf(buf, sizeof buf, "process-%016llx", static_cast<unsigned long long>(v));
        return std::string(buf);
    }();
    return id;
}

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
