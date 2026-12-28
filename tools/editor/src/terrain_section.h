#pragma once

// The terrain tool as a section of the Inspector (an entity with a Terrain3D is selected): the modes, the brush, the
// layers and the holes, over the editor's own toolkit. The strokes in the viewport are terrain_tool.cpp. What the
// section asks of the editor (or of a test) is TerrainHost.

#include <cstddef>
#include <functional>
#include <optional>
#include <string>
#include <string_view>

#include "brush.h"
#include "terrain_ui.h"
#include "tool_parts.h"

namespace fa::editor {

struct TerrainHost {
    TerrainUi* state = nullptr;  // the mode and brush, shared with the viewport tool
    bool playing = false;
    std::string_view name;                 // of the selected entity
    const std::string* problem = nullptr;  // why its heights cannot be used; null: they can
    const Json* layers = nullptr;          // Terrain.layers
    float maxRadius = kBrushMaxRadius;     // of the plane the mode edits (terrain_max_radius)
    int samples = 0;                       // a side of the height grid
    std::size_t undoSteps = 0;
    bool unsaved = false;
    std::function<void(TerrainMode)> setMode;  // arms a mode, or gives the tool up (Off)
    std::function<std::optional<ToolThumbnail>(const std::string& path)> thumbnail;  // of a layer's albedo
    ToolNamed named;
};

class TerrainSection {
public:
    void declare(toolui::Ui& ui, const TerrainHost& host);
    void open() { open_ = true; }

    static constexpr int kLayers = 8;  // the layers a Terrain may have

private:
    void declare_sculpt(toolui::Ui& ui, const TerrainHost& host);
    void declare_layers(toolui::Ui& ui, const TerrainHost& host);
    void declare_brush(toolui::Ui& ui, const TerrainHost& host);

    bool open_ = true;
};

// The file name of a layer's albedo, the way the Inspector lists it ("grass" for "assets/terrain/grass.png").
std::string terrain_layer_name(const Json& layer, int index);

}  // namespace fa::editor
