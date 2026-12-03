// Web: performance.now (emscripten_get_now) is the page's clock. Several browsers stop it while the computer sleeps,
// and the page can not tell a reload from a resume it did not see, so the boot id is empty: the guarded clock checks
// only "not before the last time seen" (as after every reload) and a tab left open overnight is not called a jump.
// UNTESTED here: only compiled by CI (web job).
#include <emscripten.h>

#include "fa/platform/boot_clock.h"

namespace fa {

std::int64_t boot_clock_ms() { return std::int64_t(emscripten_get_now()); }

BootClockReading boot_clock_now() {
    BootClockReading r;
    r.monotonicMs = boot_clock_ms();
    return r;
}

}  // namespace fa
