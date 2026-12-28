#pragma once

// The Tilemap tool as a section of the Inspector (an entity with a Tilemap is selected): the layers of its map, the
// modes, the tileset palette or the logic values, the terrain brushes and the stamp, over the editor's own toolkit. The
// strokes in the viewport are tilemap_tool.cpp; the palette picture is tilemap_palette_view.cpp. What the section asks
// of the editor (or of a test) is TilemapHost.

#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/menus.h"
#include "tilemap_palette_view.h"
#include "tool_parts.h"

namespace fa::editor {

// One layer of the map of the selected entity, by draw order.
struct TilemapLayerRow {
    std::string id, label;
};

struct TilemapHost {
    TilemapUi* state = nullptr;  // what the user picked, shared with the viewport tool
    bool playing = false;
    bool flat = true;                     // the view looks at the 2D plane
    std::string_view id, name;            // of the selected entity (the layer the tool paints)
    const Tilemap* map = nullptr;         // its component
    std::uint64_t revision = 0;           // of the entity
    const std::vector<TilemapLayerRow>* layers = nullptr;
    const ToolTileset* tileset = nullptr;  // the picture of Tilemap.tileset; null: there is no path
    double nowMs = 0.0;                    // the clock the animated tiles play by
    float paletteHeight = 250.0f;          // logical units
    std::function<void(TilemapMode)> setMode;  // arms a mode, or gives the tool up (Off)
    std::function<void(bool logic)> setLogic;  // paint the logic layer or the tiles
    std::function<void(const std::string& id)> selectLayer;
    std::function<void(const std::string& id, bool locked)> setLocked;
    std::function<void()> useBrush;  // a tile was picked: a mode that paints
    std::function<void(int terrain)> pickTerrain;
    std::function<void(float)> setPaletteHeight;
    // One tile as it is drawn (turned and mirrored), for the preview, the terrain brushes and the frames.
    std::function<std::optional<ToolThumbnail>(int value)> tileImage;
    std::function<void(double seconds)> wake;  // build again then: an animated tile is in view
    ToolNamed named;
};

class TilemapSection {
public:
    void declare(toolui::Ui& ui, const TilemapHost& host);
    void open() { open_ = true; }
    TilemapPaletteView& palette() { return palette_; }

    static constexpr int kLogicRows = 256;  // named logic values listed; the others are typed
    static constexpr int kTerrainRows = 64;

private:
    void declare_layers(toolui::Ui& ui, const TilemapHost& host);
    void declare_modes(toolui::Ui& ui, const TilemapHost& host, bool hasTerrains);
    void declare_options(toolui::Ui& ui, const TilemapHost& host);
    void declare_tile(toolui::Ui& ui, const TilemapHost& host);
    void declare_logic(toolui::Ui& ui, const TilemapHost& host);
    void declare_stamp(toolui::Ui& ui, const TilemapHost& host);
    void declare_info(toolui::Ui& ui, const TilemapHost& host);

    bool open_ = true;
    TilemapPaletteView palette_;
    // read again when the entity's revision moves
    std::string listsOf_;
    std::uint64_t listsRevision_ = 0;
    std::vector<std::pair<int, std::string>> logicNames_;
    std::vector<toolui::DropOption> terrains_;
};

}  // namespace fa::editor
