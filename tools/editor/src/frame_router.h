#pragma once

// Who gets an event while the editor's window holds two interfaces: the tools' own toolkit (toolbar, dock, status line)
// and the panels still drawn with ImGui, which lie in the dock's rectangles (docs/design/TOOLUI.md, "The editor's
// frame"). The toolkit is drawn below ImGui, its menus and tooltips above it. No ImGui and no window here: a test drives
// it with a Ui and a PanelSide of its own.

#include <bitset>
#include <optional>

#include "fa/platform/app.h"
#include "fa/toolui/tree.h"

namespace fa::editor {

// What the ImGui side says when an event comes.
struct PanelSide {
    bool popupOpen = false;   // a popup, a menu or a modal of ImGui is open
    bool textActive = false;  // an ImGui text field has the keyboard
    bool over = false;        // an ImGui window that is not a docked panel, or the menu bar, is under the pointer
    // A tool of the viewport has something picked and the pointer is over its picture: these keys are the tool's even
    // with the keyboard in a list of the toolkit's, which would take them too.
    bool toolDelete = false;
    bool toolBackspace = false;
};

struct Routed {
    bool toPanels = false;        // ImGui gets the event
    bool leavePanels = false;     // ImGui is told the pointer is gone (it is over something of the toolkit)
    bool dropPanelFocus = false;  // the press was the toolkit's: an ImGui field being typed in lets go
};

class FrameRouter {
public:
    Routed route(toolui::Ui& ui, const toolui::InputEvent& event, const PanelSide& panels);

    // A button that went down on the ImGui side is still held: everything goes there until it is let go.
    bool panels_hold() const { return held_ != 0; }

    // The toolkit's shape for the pointer, nothing while it is ImGui's to choose.
    std::optional<AppCursor> cursor(const toolui::Ui& ui) const { return held_ ? std::nullopt : ui.cursor(); }

private:
    unsigned held_ = 0;  // bits of toolui::PointerButton
    // The keys held whose press was the toolkit's alone: their repeats and their release go there too.
    std::bitset<std::size_t(toolui::UiKey::Count)> taken_;
};

}  // namespace fa::editor
