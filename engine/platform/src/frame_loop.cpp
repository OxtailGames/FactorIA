// The window's loop when the app draws on demand. What each system does with a turn that runs no frame:
//  - Windows (D3D11): sokol_app presents nothing by itself, so the turn just sleeps inside the callback on a wake or a
//    window message. Not inside the modal move/size loop, which would stop the window.
//  - Linux (GLX): sokol_app swaps after every callback, so its swap is held back, and the turn sleeps inside the callback
//    on the X connection and a wake.
//  - macOS (Metal): the callback comes from a display link (a timer while the window is covered), so the source of
//    callbacks is paused and resumed by an event, a wake or a timer.
#include "frame_loop.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <utility>

#include "d3d11_present.h"
#include "fa/platform/app.h"
#include "fa/platform/loop_waker.h"
#include "sokol_app.h"
#include "sokol_window.h"

namespace fa {

namespace frame_loop {
namespace {

struct State {
    std::function<FrameRequest()> needs;
    FramePacer pacer;
    bool sleeping = false;   // the last turn ran no frame
    bool inFrame = false;    // a frame is running (a nested run loop of a system dialog must not start another)
    bool slept = false;      // a turn ran no frame since the last one that did
    double lastFrame = 0.0;  // seconds, when the last frame started
    std::uint64_t skipped = 0;
};
State g_loop;
std::atomic<bool> g_on{false};  // app_wake() reads it from any thread

double seconds() {
    static const auto origin = std::chrono::steady_clock::now();
    return std::chrono::duration<double>(std::chrono::steady_clock::now() - origin).count();
}

// Whether a wake should start a frame at once, where the display's callbacks are stopped (macOS).
bool frame_wanted() { return g_on.load() && g_loop.sleeping && !g_loop.inFrame; }

void event_at(double now) {
    g_loop.pacer.event(now);
#if defined(__APPLE__)
    if (g_loop.sleeping) fa_sapp_loop_resume();
#endif
}

}  // namespace

void start(std::function<FrameRequest()> needs, const FramePacerSettings& settings) {
    g_loop = State{};
    g_on = false;
    if (!needs || !fa_sapp_loop_can_sleep()) return;
    g_loop.needs = std::move(needs);
    g_loop.pacer = FramePacer(settings);
    g_loop.pacer.event(seconds());  // the first frames of a new window
    g_on = true;
}

void stop() {
    g_on = false;
    g_loop.needs = nullptr;
}

bool begin_turn(double& dt) {
    if (!g_on.load()) return true;
    // A frame inside a frame: the system's own nested loop. Nothing to decide, and nothing to sleep on there.
    if (g_loop.inFrame) return false;
    LoopWaker& waker = app_loop_waker();
    double now = seconds();
    if (fa_sapp_take_expose()) g_loop.pacer.event(now);
    const bool woken = waker.take();
    const FrameRequest request = g_loop.needs();
    const bool hidden = !request.always && fa_sapp_window_hidden();
    const FramePacer::Step step = g_loop.pacer.step(now, request, woken, hidden);
    if (step.draw) {
        fa_sapp_loop_hold_present(false);
        if (g_loop.slept) dt = now - g_loop.lastFrame;
        g_loop.slept = false;
        g_loop.sleeping = false;
        g_loop.lastFrame = now;
        g_loop.inFrame = true;
        return true;
    }
    g_loop.slept = true;
    g_loop.sleeping = true;
    ++g_loop.skipped;
#if defined(__APPLE__)
    fa_sapp_loop_pause(step.wait);
#else
    fa_sapp_loop_hold_present(true);
#if defined(FA_D3D11_PRESENTER)
    if (!d3d11::in_modal_move_size_loop()) waker.wait(step.wait);
#else
    // Events Xlib has read already are not seen on the descriptor: no sleep with some waiting.
    if (!fa_sapp_input_pending()) waker.wait(step.wait, fa_sapp_display_fd());
    // sokol_app drops Expose: a window uncovered without a compositor is drawn again.
    if (fa_sapp_take_expose()) g_loop.pacer.event(seconds());
#endif
#endif
    return false;
}

void end_frame() { g_loop.inFrame = false; }

}  // namespace frame_loop

void app_wake() {
    if (!app_loop_waker().wake()) return;  // one is pending already: its frame is on the way
    if (frame_loop::g_on.load()) fa_sapp_loop_kick(frame_loop::frame_wanted);
}

void app_note_event() {
    if (frame_loop::g_on.load()) frame_loop::event_at(frame_loop::seconds());
}

bool app_draws_on_demand() { return frame_loop::g_on.load(); }

std::uint64_t app_skipped_turns() { return frame_loop::g_loop.skipped; }

bool app_window_hidden() { return sapp_isvalid() && fa_sapp_window_hidden(); }

}  // namespace fa
