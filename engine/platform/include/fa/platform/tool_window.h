// Windows of the operating system for a developer tool, beside the app's own window (docs/design/TOOLUI_WINDOWS.md).
// Desktop only, and only what a tool references is linked: a game's player has none of it.
//
// Desktop units are the system's own, with the origin at the top left corner of the primary monitor and y down: points on
// macOS, pixels of the device on Windows. ToolMonitor::unitsPerLogical says how many make one logical unit.
//
// Main thread only. A window's events are queued and read with take_events(); each one also wakes a loop that draws on
// demand (app_note_event).
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/platform/app.h"
#include "fa/platform/input.h"

namespace fa {

struct DesktopRect {
    int x = 0, y = 0, width = 0, height = 0;
    bool contains(int px, int py) const { return px >= x && py >= y && px < x + width && py < y + height; }
    friend bool operator==(const DesktopRect&, const DesktopRect&) = default;
};

struct ToolMonitor {
    std::string name;
    DesktopRect bounds;
    DesktopRect work;    // without the task bar, the menu bar and the Dock
    float scale = 1.0f;  // pixels of its framebuffer per logical unit
    float unitsPerLogical = 1.0f;
    bool primary = false;
};

// How a window is now.
struct ToolWindowState {
    DesktopRect rect;  // of what the program draws into, without the frame and the title bar
    int framebufferWidth = 0, framebufferHeight = 0;
    float scale = 1.0f;  // framebuffer pixels per logical unit
    bool focused = false;
    bool minimized = false;
    bool covered = false;  // minimized, hidden, or wholly behind other windows where the system says so
};

struct ToolEvent {
    enum class Type : std::uint8_t {
        PointerMove,
        PointerDown,
        PointerUp,
        PointerLeave,
        PointerCancel,  // the system took the pointer with a button held: its release will not come
        Wheel,
        KeyDown,
        KeyUp,
        Text,               // typed text (`text`, UTF-8)
        Composition,        // the input method's unfinished text (`text`; `caret`, `selection` in code points)
        CompositionCommit,  // what it ended as
        FocusIn,
        FocusOut,
        CloseRequest,  // its close button or the system's shortcut: the window stays until the program destroys it
        Changed,       // moved, resized, another scale, minimized, covered or shown again: read state()
    };
    Type type = Type::PointerMove;
    float x = 0.0f, y = 0.0f;    // the pointer, pixels of the framebuffer (may be outside while a button is held)
    float dx = 0.0f, dy = 0.0f;  // Wheel: positive dy is down
    bool precise = false;        // Wheel: logical units (a touchpad) rather than notches
    int button = 0;              // 0 left, 1 right, 2 middle
    std::uint8_t modifiers = 0;  // modifier:: bits
    Key key = Key::Unknown;
    bool menuKey = false;  // the context menu key of a PC keyboard, which Key does not have
    bool repeat = false;
    std::string text;
    int caret = 0, selection = 0;
};

struct ToolWindowDesc {
    std::string title;                    // UTF-8
    DesktopRect rect;                     // of the content; empty: the system chooses
    int minWidth = 240, minHeight = 160;  // of the content, logical units
    bool aboveMain = false;               // stays in front of the app's window
    bool focus = true;                    // takes the keyboard when it appears
};

// One window. Destroying it closes it.
class ToolWindow {
public:
    virtual ~ToolWindow() = default;
    virtual ToolWindowState state() const = 0;
    virtual std::vector<ToolEvent> take_events() = 0;

    // The surface of this frame, for Renderer::begin_window_pass. False: there is nothing to draw into (covered,
    // minimized, no size, or the system gives no image now); draw nothing and do not present.
    virtual bool acquire(GfxSwapchain& out) = 0;
    // After the frame's commit, for an acquired surface. `wait`: this present paces the loop (waits for the display);
    // only when the app's window presents nothing this frame. True when the loop needs no other wait this frame: it
    // waited, or it is paced otherwise (macOS, where `wait` is ignored). False too for a window the system shows
    // nothing of, whose present returns at once.
    virtual bool present(bool wait) = 0;
    // Bytes of graphics memory the surface takes now (its images and depth buffer).
    virtual std::size_t surface_bytes() const = 0;

    virtual void set_title(std::string_view utf8) = 0;
    virtual void set_rect(const DesktopRect& content) = 0;
    virtual void raise() = 0;  // in front, with the keyboard
    virtual void set_cursor(AppCursor cursor) = 0;
    // The input method: `wanted` while a text has the keyboard, `caret` where it is (framebuffer pixels), `cancel` to
    // drop an unfinished composition.
    virtual void set_text_input(bool wanted, const Rect& caret, bool cancel) = 0;
    // RGBA8, rows top to bottom. macOS windows have no icon of their own: nothing happens there.
    virtual void set_icon(std::span<const std::uint8_t> rgba, int width, int height) = 0;
    virtual void set_above_main(bool above) = 0;
};

// The windows of one app. A test drives the dock with its own.
class ToolWindowSystem {
public:
    virtual ~ToolWindowSystem() = default;
    // Null with `error` when the system refuses.
    virtual std::unique_ptr<ToolWindow> create(const ToolWindowDesc& desc, std::string& error) = 0;
    virtual std::vector<ToolMonitor> monitors() const = 0;
    // The app's own window: what it draws into, on the desktop.
    virtual ToolWindowState main_window() const = 0;
    // The pointer, desktop units. None: the system does not say.
    virtual std::optional<Vec2> pointer() const = 0;
    // Which window of this app is on top under the pointer: null for the app's own, a window made here for another;
    // none when it is over the desktop or another program's window.
    virtual std::optional<const ToolWindow*> window_under_pointer() const = 0;
    virtual void raise_main() = 0;
};

// Null where no other window can be opened, with `why` as a sentence to show: panels stay docked there.
std::unique_ptr<ToolWindowSystem> make_tool_window_system(std::string* why = nullptr);

// Where a window saved earlier is opened on the monitors there are now. `saved` is its content rect and `savedUnits` the
// desktop units per logical unit it was saved with. It stays where it was while enough of its title bar is on some
// monitor to be taken hold of; else it goes, no larger than the work area, to the middle of the monitor of the same name,
// or of the primary one. Its size is never larger than all the work areas together nor than 16,384 pixels, whatever
// `saved` says. Without monitors `saved` comes back.
DesktopRect tool_window_place(const DesktopRect& saved, std::string_view monitor, float savedUnits,
                              std::span<const ToolMonitor> monitors);

namespace detail {
// The platform's part of make_tool_window_system().
std::unique_ptr<ToolWindowSystem> native_tool_windows(std::string& why);
}  // namespace detail

}  // namespace fa
