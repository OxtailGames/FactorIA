#pragma once

// The tileset picture of a Tilemap as a canvas of the Tilemap section: only the tiles in view are drawn. The wheel
// moves it (with Ctrl, Cmd on a Mac, it zooms), a middle drag moves it too, a click picks a tile and a drag picks a
// block as the stamp. The tiles that animate, have shapes or are solid wear a mark; the animated ones play.

#include <cstdint>
#include <memory>
#include <optional>
#include <string>

#include "fa/toolui/canvas.h"
#include "fa/toolui/tree.h"
#include "image_picture.h"
#include "tilemap_ui.h"

namespace fa::editor {

struct TilemapHost;

// The tileset image of the selected map, as far as it is loaded.
struct ToolTileset {
    ImagePicture* picture = nullptr;  // null: none yet
    const Image* pixels = nullptr;    // what it was made from
    int width = 0, height = 0;        // of the image
    std::uint64_t serial = 0;         // another number: other pixels
    bool loading = false;
    std::string problem;  // why there is no picture
};

class TilemapPaletteView {
public:
    // The canvas, the grip under it that changes its height, and what is under the pointer.
    void declare(toolui::Ui& ui, const TilemapHost& host);

    // Where the middle of tile `index` is, logical units from the canvas's top left (a test presses there); nullopt
    // when it is not wholly in the picture.
    std::optional<Vec2> tile_middle(const TilemapHost& host, int index) const;
    const std::string& canvas_id() const { return canvasId_; }

    static constexpr int kDetailTiles = 4000;  // more in view than this: no outlines and no marks
    static constexpr float kMinHeight = 80.0f, kMaxHeight = 900.0f, kDefaultHeight = 250.0f;
    static constexpr float kMinZoom = 0.25f, kMaxZoom = 8.0f;

private:
    void input(toolui::Ui& ui, const TilemapHost& host, const toolui::Response& r, const TilesetCut& cut);
    int tile_at(const TilemapHost& host, const TilesetCut& cut, Vec2 at) const;
    void clamp_scroll(const TilemapHost& host);
    std::shared_ptr<const toolui::Canvas> paint(toolui::Ui& ui, const TilemapHost& host, const TilesetCut& cut);
    void declare_grip(toolui::Ui& ui, const TilemapHost& host);
    void declare_under(toolui::Ui& ui, const TilemapHost& host, const TilesetCut& cut);

    std::string canvasId_, shownFor_;
    Vec2 scroll_{};                       // logical units of the picture left of and above the view
    float width_ = 0.0f, height_ = 0.0f;  // of the canvas, logical units, from the last layout
    float dragHeight_ = 0.0f;
};

}  // namespace fa::editor
