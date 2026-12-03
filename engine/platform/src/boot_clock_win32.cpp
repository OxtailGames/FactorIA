// Windows: GetTickCount64 counts the time the machine slept or hibernated (10-16 ms steps). The boot id is the memory manager's boot
// counter (it is the same for the whole life of one kernel session and one more after the next boot); the system's boot TIME is
// not used because Windows moves it when the clock is set. UNTESTED here: compiled only by the Windows CI job.
#include <windows.h>

#include <string>

#include "fa/platform/boot_clock.h"

namespace fa {

BootClockReading boot_clock_now() {
    BootClockReading r;
    r.monotonicMs = std::int64_t(GetTickCount64());
    // The boot id does not change while the process runs: read it once. The key is absent when the prefetcher (SysMain) is off:
    // the id is then empty and only "not before the last time seen" can be checked after a restart.
    static const std::string bootId = [] {
        std::string id;
        HKEY key = nullptr;
        if (RegOpenKeyExW(HKEY_LOCAL_MACHINE,
                          L"SYSTEM\\CurrentControlSet\\Control\\Session Manager\\Memory Management\\PrefetchParameters",
                          0, KEY_QUERY_VALUE, &key) == ERROR_SUCCESS) {
            DWORD value = 0, size = sizeof value, type = 0;
            if (RegQueryValueExW(key, L"BootId", nullptr, &type, reinterpret_cast<LPBYTE>(&value), &size) ==
                    ERROR_SUCCESS &&
                type == REG_DWORD)
                id = "bootid-" + std::to_string(value);
            RegCloseKey(key);
        }
        return id;
    }();
    r.bootId = bootId;
    return r;
}

}  // namespace fa
