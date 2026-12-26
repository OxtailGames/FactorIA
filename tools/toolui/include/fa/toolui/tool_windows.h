// The windows of a dock layout beside the app's own (docs/design/TOOLUI_WINDOWS.md): one window of the system for each
// other window of the layout, each with a Ui of its own; their events, the tab dragged from one window to another, the
// keys that are the whole program's and when each must be drawn again. Nothing here touches the GPU
// (fa/toolui/tool_windows_painter.h draws them). Main thread only.
//
// One turn of the app's loop:
//   events of its own window    -> feed_main(event), instead of main.feed(event)
//   FrameRequest for the loop   -> pump(now), then request_frames(now, request) beside what the app asks itself
//   in the frame                -> ToolWindowsPainter::draw() and, after the commit, present()
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/platform/frame_pacer.h"
#include "fa/platform/tool_window.h"
#include "fa/toolui/dock_layout.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

inline constexpr std::string_view kDockDrag = "dockTab";  // DragData::kind of a dragged panel: {"panel", "file"}
// The key of LayoutStore::settings() a host keeps "other windows stay above the main one" under (off without it).
inline constexpr std::string_view kAboveMainSetting = "toolWindowsAboveMain";

struct ToolWindowsHooks {
    // Declares another window, between begin() and end() of its Ui: as a rule dock() with DockProps::window = `window`
    // and canFloat. A DockResult::floatAsked goes to float_out(), a `refused` is the host's to ask about.
    std::function<void(Ui& ui, std::uint32_t window)> declare;
    // A new window's Ui, before its first build: fonts, settings, the clipboard.
    std::function<void(Ui& ui)> setup;
    // The close button of a window was pressed and these panels have work that would be lost: they stayed, in it.
    std::function<void(std::uint32_t window, const std::vector<PanelTab>& refused)> refused;
    // Input of another window that a foreign node owns (InputResult::host, or the node the pointer just left): the
    // game's view in a window of its own.
    std::function<void(std::uint32_t window, const InputEvent& event, const InputResult& result)> host;
    // The system gave no window: its panels are back in the main one.
    std::function<void(const std::string& why)> failed;
};

// One window beside the main one.
struct ToolPane {
    std::uint32_t id = 0;  // DockWindow::id
    std::unique_ptr<ToolWindow> window;
    std::unique_ptr<Ui> ui;
    DrawSize size;      // of the last build
    DockWindow placed;  // where the system's window was last put or said to be (its root is not used)
    std::string title;
    std::uint64_t cancels = 0;  // TextInputState::cancels, as told to the window
    bool build = false;         // due: describe it again
    bool draw = false;          // due: paint it again
    bool missed = false;        // the last draw had no surface to go to
    std::uint64_t stamp = 0;    // of what it shows
};

// The ToolEvent of a window as the event a Ui takes; none for what is not input (close, changed).
std::optional<InputEvent> tool_input(const ToolEvent& event, double now);

class ToolWindows {
public:
    // `layout`, `panels`, `strings` and `main` (the Ui of the app's own window) outlive it. A null `system` (a platform
    // without other windows) folds the layout's windows into the main one, and keeps doing so.
    ToolWindows(DockLayout& layout, const PanelRegistry& panels, const Strings& strings, Ui& main,
                std::unique_ptr<ToolWindowSystem> system, ToolWindowsHooks hooks);
    ~ToolWindows();  // closes the windows; the layout keeps them
    ToolWindows(const ToolWindows&) = delete;
    ToolWindows& operator=(const ToolWindows&) = delete;

    bool supported() const { return system_ != nullptr; }

    // Opens, closes, places and names the windows the layout has now. pump() and request_frames() call it.
    void sync();
    // Gives the events of the other windows to their Ui.
    void pump(double now);
    // An event of the app's own window, instead of main.feed(): a tab dragged out of it goes on to the others, and let go
    // over the desktop it becomes a window there.
    InputResult feed_main(const InputEvent& event);

    // "Open in its own window" of a tab's menu in window `from` (DockResult::floatAsked). False: it cannot be.
    bool float_out(std::string_view panel, std::string_view file, std::uint32_t from);
    // The Ui of the window a panel is in (the main one's when it is not open): to invalidate() when what the panel shows
    // changed. invalidate() does it for every window.
    Ui* ui_showing(std::string_view panel, std::string_view file = {});
    void invalidate();
    // Brings a panel to the front, and its window with it (a quit that finds unsaved work, a search). May be called from
    // a build or a hook: the windows are then opened, closed and raised once none of them is being walked.
    bool reveal(std::string_view panel, std::string_view file = {});

    void set_above_main(bool above);
    bool above_main() const { return aboveMain_; }
    // The icon of the windows (RGBA8, rows top to bottom), where the system has one for each window.
    void set_icon(std::vector<std::uint8_t> rgba, int width, int height);

    // Adds to the app's own request what the other windows need. A window that did not change asks for nothing, and one
    // that is minimized or covered never does.
    void request_frames(double now, FrameRequest& request);
    // Builds the windows that are due and gives the ones to paint. A caller that cannot show one says missed().
    std::vector<ToolPane*> build_due(double now, const Theme& theme);
    void missed(std::uint32_t id);

    const std::vector<std::unique_ptr<ToolPane>>& panes() const { return panes_; }
    ToolPane* pane(std::uint32_t id);

private:
    Ui* ui_of(std::uint32_t id);
    ToolWindowState state_of(std::uint32_t id);
    bool open_pane(const DockWindow& window, bool focus);
    void text_input(ToolPane& pane);
    void changed(ToolPane& pane);
    InputEvent route_drag(std::uint32_t source, const InputEvent& event);
    void end_visit();
    void escape_visit(std::uint32_t window, const InputEvent& event);
    DockWindow placement_near(std::string_view panel, float x, float y) const;  // desktop units

    DockLayout& layout_;
    const PanelRegistry& panels_;
    const Strings& strings_;
    Ui& main_;
    std::unique_ptr<ToolWindowSystem> system_;
    ToolWindowsHooks hooks_;
    std::vector<std::unique_ptr<ToolPane>> panes_;
    std::vector<std::uint8_t> icon_;
    int iconWidth_ = 0, iconHeight_ = 0;
    std::uint64_t serial_ = 0, strings_generation_ = 0, mainStamp_ = 0;
    std::optional<std::uint32_t> visiting_;  // the window a drag of another is over
    std::uint32_t source_ = 0;               // whose drag that is
    std::vector<std::uint32_t> waiting_;     // windows of the layout none of whose panels is registered yet
    std::optional<PanelTab> revealed_;       // whose window the next sync raises
    int walking_ = 0;                        // the panes are being walked: a sync asked for now waits
    bool aboveMain_ = false;
    bool started_ = false;  // the windows of a loaded layout do not take the keyboard
};

}  // namespace fa::toolui
