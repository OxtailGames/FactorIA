// The engine's own frames on Android while a headset session exists (docs/design/XR.md, "The Android loop").
//
// sokol_app starts a frame only when the activity is resumed, focused and has a window, and paces it by that window:
// Choreographer (API 29+) or eglSwapBuffers. A headset paces with xrWaitFrame, shows no flat window it needs, and its
// runtime may take the focus or the surface away while the session goes on. The loop is in sokol's header, which the
// engine does not edit, so the engine adds a source to the same ALooper: a timer whose callback runs one frame on
// sokol's loop thread, between sokol's own messages (window, pause, input), which keep arriving as before.
#include <EGL/egl.h>
#include <android/looper.h>
#include <errno.h>
#include <sys/timerfd.h>
#include <unistd.h>

#include <cstdint>

#include "fa/core/log.h"

#include "headset_pacing.h"
#include "headset_pump.h"
#include "sokol_window.h"

namespace fa {
namespace {

struct Pump {
    int fd = -1;
    bool broken = false;  // said once: no timer, so the session only runs while sokol_app starts frames
    HeadsetFrames frames = HeadsetFrames::Off;
    std::int64_t armedNs = 0;
    bool inFrame = false;
};
Pump g_pump;  // sokol_app's loop thread only

void arm(std::int64_t ns) {
    if (g_pump.fd < 0 || ns == g_pump.armedNs) return;
    itimerspec spec{};
    spec.it_value.tv_sec = static_cast<time_t>(ns / 1'000'000'000);
    spec.it_value.tv_nsec = static_cast<long>(ns % 1'000'000'000);
    spec.it_interval = spec.it_value;
    if (timerfd_settime(g_pump.fd, 0, &spec, nullptr) == 0) g_pump.armedNs = ns;
}

HeadsetTick current_tick() {
    bool resumed = false, focused = false, surface = false;
    if (!fa_sapp_android_window_state(&resumed, &focused, &surface)) return {};  // the loop is ending
    return headset_tick(g_pump.frames, resumed, focused, surface);
}

// Sets the timer and the swap for `tick`.
void apply(const HeadsetTick& tick) {
    arm(tick.intervalNs);
    fa_sapp_android_hold_swap(tick.holdWindow);
}

int on_tick(int fd, int events, void*) {
    std::uint64_t expirations = 0;
    while (read(fd, &expirations, sizeof expirations) < 0 && errno == EINTR) {
    }
    if (events & (ALOOPER_EVENT_ERROR | ALOOPER_EVENT_HANGUP)) return 0;
    const HeadsetTick tick = current_tick();
    apply(tick);
    if (tick.runFrame && !g_pump.inFrame && fa_sapp_android_make_current()) {
        g_pump.inFrame = true;
        app_headset_frame();
        g_pump.inFrame = false;
    }
    return 1;
}

bool open_timer() {
    if (g_pump.fd >= 0) return true;
    if (g_pump.broken) return false;
    ALooper* looper = ALooper_forThread();
    const int fd = looper ? timerfd_create(CLOCK_MONOTONIC, TFD_NONBLOCK | TFD_CLOEXEC) : -1;
    if (fd < 0 || ALooper_addFd(looper, fd, ALOOPER_POLL_CALLBACK, ALOOPER_EVENT_INPUT, on_tick, nullptr) != 1) {
        if (fd >= 0) close(fd);
        g_pump.broken = true;
        FA_ERROR("xr",
                 "cannot make the headset's frame timer (errno {}): the headset gets frames only while the flat window "
                 "does",
                 errno);
        return false;
    }
    g_pump.fd = fd;
    return true;
}

}  // namespace

bool headset_pump_set(HeadsetFrames frames) {
    if (frames != HeadsetFrames::Off && !open_timer()) return false;
    g_pump.frames = frames;
    const HeadsetTick tick = current_tick();
    apply(tick);
    return tick.holdWindow;
}

bool headset_pump_pacing() { return g_pump.fd >= 0 && g_pump.frames == HeadsetFrames::Pacing; }

void headset_pump_stop() { headset_pump_set(HeadsetFrames::Off); }

}  // namespace fa
