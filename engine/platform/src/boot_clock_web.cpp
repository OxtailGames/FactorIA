// Web: performance.now (emscripten_get_now) is the page's clock; every page load starts it again, so the boot id is the page's
// performance.timeOrigin. UNTESTED here: only compiled by CI (web job).
#include <emscripten.h>

#include <cstdio>
#include <string>

#include "fa/platform/boot_clock.h"

namespace fa {

BootClockReading boot_clock_now() {
    BootClockReading r;
    r.monotonicMs = std::int64_t(emscripten_get_now());
    const double origin = EM_ASM_DOUBLE(
        { return typeof performance != = 'undefined' && performance.timeOrigin ? performance.timeOrigin : 0; });
    if (origin > 0) {
        char buf[48];
        std::snprintf(buf, sizeof buf, "page-%.0f", origin);
        r.bootId = buf;
    }
    return r;
}

}  // namespace fa
