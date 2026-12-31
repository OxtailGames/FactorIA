#pragma once

// Who gets an event of the editor's window: the toolkit (the toolbar, the dock, its panels, menus and dialogs) or what
// lies under it and is not the toolkit's, the tools of the scene and the game of the Play view (docs/design/TOOLUI.md,
// "The editor's frame"). No window here: a test drives it with a Ui of its own.

#include <bitset>

#include "fa/toolui/tree.h"

namespace fa::editor {

// A tool of the viewport has something picked and the pointer is over its picture: these keys are the tool's even with
// the keyboard in a list of the toolkit's, which would take them too.
struct SceneKeys {
    bool toolDelete = false;
    bool toolBackspace = false;
};

struct Routed {
    bool toScene = false;     // the scene's tools and the game get the event
    bool leaveScene = false;  // they are told the pointer is gone (it is over something of the toolkit)
};

class FrameRouter {
public:
    Routed route(toolui::Ui& ui, const toolui::InputEvent& event, const SceneKeys& keys);

private:
    // The keys held whose press was the toolkit's alone: their repeats and their release go there too.
    std::bitset<std::size_t(toolui::UiKey::Count)> taken_;
};

}  // namespace fa::editor
