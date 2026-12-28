#pragma once

// The soft body tool as a section of the Inspector (an entity with a SoftBody2D is selected): the switch that gives it
// the viewport and the two things done to the whole outline, over the editor's own toolkit. The drags and clicks in the
// viewport are soft_body_tool.cpp. What the section asks of the editor (or of a test) is SoftBodyHost.

#include <cstddef>
#include <functional>
#include <string_view>

#include "soft_body_ui.h"
#include "tool_parts.h"

namespace fa::editor {

struct SoftBodyHost {
    SoftBodyUi* state = nullptr;  // the picked point and the switch, shared with the viewport tool
    bool playing = false;
    std::string_view id;      // of the selected entity
    int shape = 0;            // SoftBody2DShape
    std::size_t points = 0;   // of the outline as it is now
    bool hasSprite = false;   // "Outline from sprite alpha" is offered
    std::function<void(bool on)> setEditing;
    std::function<void()> removePoint;  // the picked one
    std::function<void()> fromSprite;   // replaces the outline with one traced around the Sprite's opaque pixels
    ToolNamed named;
};

class SoftBodySection {
public:
    void declare(toolui::Ui& ui, const SoftBodyHost& host);
    void open() { open_ = true; }

private:
    bool open_ = true;
};

}  // namespace fa::editor
