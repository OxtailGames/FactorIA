#include <fa/platform/ime.h>

#include "ime_impl.h"

#include "sokol_app.h"

namespace fa {

namespace {
ImeState g_state;     // what the game asked for
ImeState g_tool;      // what the attached tool asked for
ImeState g_platform;  // what the backend was told
bool g_toolAttached = false;

bool same(const Rect& a, const Rect& b) { return a.x == b.x && a.y == b.y && a.w == b.w && a.h == b.h; }

void tell_enabled(bool enabled) {
    g_platform.enabled = enabled;
    if (!enabled) g_platform.caretRect = {};
    ime_backend_set_enabled(enabled);
}

void tell_caret(Rect r) {
    g_platform.caretRect = r;
    ime_backend_set_caret_rect(r);
}

void tell_cancel() {
    ++g_platform.cancels;
    ime_backend_cancel();
}

// Records a request in `s`; `owner` says whether the platform follows this client.
void set_enabled(ImeState& s, bool owner, bool enabled) {
    if (enabled == s.enabled) return;
    s.enabled = enabled;
    if (!enabled) s.caretRect = {};
    if (owner) tell_enabled(enabled);
}

void set_caret(ImeState& s, bool owner, Rect r) {
    if (!s.enabled || same(r, s.caretRect)) return;
    s.caretRect = r;
    if (owner) tell_caret(r);
}
}  // namespace

void ime_set_enabled(bool enabled) {
    const bool changed = enabled != g_state.enabled;
    set_enabled(g_state, !g_toolAttached, enabled);
    // A tool holds the input method and does not use it now. A backend that took the window's own one away (Windows) reads
    // ime_state() again and gives it back while the game types, so a field of the Play view still takes the system's text.
    if (changed && g_toolAttached && !g_platform.enabled) ime_backend_set_enabled(false);
}

void ime_set_caret_rect(Rect framebufferPixels) { set_caret(g_state, !g_toolAttached, framebufferPixels); }

void ime_cancel() {
    ++g_state.cancels;
    if (!g_toolAttached) tell_cancel();
}

ImeState ime_state() { return g_state; }

void ime_reset_state() {
    g_state = {};
    g_tool = {};
    g_platform = {};
    g_toolAttached = false;
}

void ime_tool_attach(Input* sink) {
    if (!sink && !g_toolAttached) return;
    tell_enabled(false);  // the previous client's composition ends
    g_tool = {};
    g_toolAttached = sink != nullptr;
    if (!sink) {
        ime_backend_attach(nullptr);
    } else if (sapp_isvalid()) {  // without a window there is nothing to attach to (tests)
        ime_backend_attach(sink);
        tell_enabled(false);  // a backend that attaches takes the game's request: not this client's
    }
}

void ime_tool_set_enabled(bool enabled) {
    if (g_toolAttached) set_enabled(g_tool, true, enabled);
}

void ime_tool_set_caret_rect(Rect framebufferPixels) {
    if (g_toolAttached) set_caret(g_tool, true, framebufferPixels);
}

void ime_tool_cancel() {
    if (!g_toolAttached) return;
    ++g_tool.cancels;
    tell_cancel();
}

ImeState ime_tool_state() { return g_tool; }
ImeState ime_platform_state() { return g_platform; }

}  // namespace fa
