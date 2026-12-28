#pragma once

// The foliage tool as a section of the Inspector (an entity with a Foliage is selected): Add and Remove, the brush,
// Scatter all and Clear, over the editor's own toolkit. The strokes in the viewport are foliage_tool.cpp. What the
// section asks of the editor (or of a test) is FoliageHost.

#include <cstdint>
#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/scene/components.h"
#include "fa/toolui/widgets/menus.h"
#include "foliage_ui.h"
#include "tool_parts.h"

namespace fa::editor {

struct FoliageHost {
    FoliageUi* state = nullptr;  // the mode and brush, shared with the viewport tool
    bool playing = false;
    std::string_view id, name;                 // of the selected entity
    const Foliage* foliage = nullptr;          // its component
    std::uint64_t revision = 0;                // of the entity: its meshes are listed again when it moves
    bool hasGround = false;                    // a Terrain3D it grows on
    float maxRadius = kBrushMaxRadius;         // half the shorter side of that terrain
    bool hasRule = false;                      // a ScatterRule
    double ruleDensity = 0.1;                  // ... and its density (0.1 without one)
    std::function<void(FoliageMode)> setMode;  // arms a mode, or gives the tool up (Off)
    std::function<void()> scatter, clear;      // foliage.scatter and foliage.clear, one undo step each
    ToolNamed named;
};

class FoliageSection {
public:
    void declare(toolui::Ui& ui, const FoliageHost& host);
    void open() { open_ = true; }

    static constexpr int kMeshes = 16;  // the meshes the brush can be limited to

private:
    void declare_brush(toolui::Ui& ui, const FoliageHost& host);
    void declare_whole(toolui::Ui& ui, const FoliageHost& host);

    bool open_ = true;
    std::vector<toolui::DropOption> meshes_;
    std::string meshesOf_;
    std::uint64_t meshesRevision_ = 0;
};

}  // namespace fa::editor
