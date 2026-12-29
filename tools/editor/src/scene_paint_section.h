#pragma once

// The Model paint section of the Inspector (of an entity with a MeshRenderer): what the brush in the scene viewport
// paints on. The brush itself is scene_paint_tool.cpp; its controls are the Model panel's.

#include <functional>
#include <string>
#include <vector>

#include "tool_parts.h"

namespace fa::editor {

// A line about the entity or the brush.
struct ScenePaintNote {
    const char* key;  // of its node
    toolui::Text text;
    bool warning = false;
};

struct ScenePaintHost {
    bool playing = false, armed = false;
    std::string name;      // of the entity
    std::string document;  // the model document its mesh was baked from; "": `why` says why there is none
    std::string why;
    std::vector<ScenePaintNote> notes;
    std::function<void(bool)> setArmed;
    std::function<void(toolui::Ui&)> controls;  // the brush, the channels, the stencil and the layers
    ToolNamed named;
};

class ScenePaintSection {
public:
    void declare(toolui::Ui& ui, const ScenePaintHost& host);
    void open() { open_ = true; }
    bool opened() const { return open_; }

private:
    bool open_ = false;  // every mesh has this section: it starts folded
};

}  // namespace fa::editor
