// The model of the Voxel panel (voxel_panel.cpp; View > Voxel): what the open voxel document's panel keeps, without ImGui or an Engine,
// so the tests (tools/editor/tests/voxel_model_tests.cpp) can reach it. The panel never writes the file: every edit is a `voxel.*`
// command whose arguments this file builds, and the undo entry of an edit is {"$voxel": <the `restore` the command returned>}.
//
// The slice view shows one Y layer of the selected layer and frame as a grid of x (columns) by z (rows, z = 0 at the top, the way
// voxel.from_heightmap reads a picture). A drag stroke collects its cells here and is sent as ONE voxel.set when the button is
// released, so it is one undo entry.
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <unordered_set>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/voxel_doc.h"

namespace fa::editor {

// The cell of the slice grid under a screen point.
struct VoxelSliceHit {
    int x = 0;
    int z = 0;
    friend bool operator==(const VoxelSliceHit&, const VoxelSliceHit&) = default;
};

// Where the slice grid is on screen: the top left corner of cell (0, 0), the side of a cell in pixels and the grid's extent.
struct VoxelSliceGeom {
    float originX = 0.0f;
    float originY = 0.0f;
    float cellPx = 1.0f;
    int sx = 1;
    int sz = 1;
};

// The cell under (mx, my), or nothing outside the grid (or with a cell side of 0 or less).
std::optional<VoxelSliceHit> voxel_slice_hit(const VoxelSliceGeom& g, float mx, float my);
// The top left corner of a cell on screen.
void voxel_slice_cell_min(const VoxelSliceGeom& g, int x, int z, float& outX, float& outY);
// Every cell on the line from a to b, both included (Bresenham): a fast drag leaves no holes.
std::vector<VoxelSliceHit> voxel_line(VoxelSliceHit a, VoxelSliceHit b);

// What the user has picked in the open document. clamp() keeps it inside the document after the document changed.
struct VoxelSelection {
    int layer = 0;
    int frame = 0;
    int color = 1;   // the palette index the left button paints (1..255)
    int sliceY = 0;  // the Y slice shown
    void clamp(const VoxelDoc& doc);
};

// One cell written by a stroke.
struct VoxelStrokeCell {
    int x = 0;
    int y = 0;
    int z = 0;
    std::uint8_t color = 0;
};

// A drag on the slice: a left stroke paints `value`, a right one writes 0. A cell is listed once however often the mouse crossed it.
class VoxelStroke {
public:
    // The most cells a stroke keeps: the biggest slice (1024 x 1024), so no drag can grow it past the grid.
    static constexpr std::size_t kMaxCells = std::size_t{1} << 20;

    void begin(int layer, int frame, int sliceY, std::uint8_t value, VoxelSliceHit at, int sx, int sz);
    void add(VoxelSliceHit at);  // draws the line from the last cell to `at`
    void cancel();
    bool active() const { return active_; }
    bool empty() const { return cells_.empty(); }
    const std::vector<VoxelStrokeCell>& cells() const { return cells_; }
    std::uint8_t value() const { return value_; }
    int layer() const { return layer_; }
    int frame() const { return frame_; }
    // What the stroke wrote at (x, z) of its slice, or -1 when it did not touch that cell (the panel draws it as a preview).
    int preview_at(int x, int z) const;
    // The voxel.set arguments of the whole stroke ({path, layer, frame, cells: [[x, y, z, color], ...]}).
    Json args(const std::string& path) const;
    // Ends the stroke and gives its arguments (null when it touched no cell).
    Json finish(const std::string& path);

private:
    void put(int x, int z);
    bool active_ = false;
    int layer_ = 0, frame_ = 0, y_ = 0, sx_ = 1, sz_ = 1;
    std::uint8_t value_ = 0;
    VoxelSliceHit last_{};
    std::vector<VoxelStrokeCell> cells_;
    std::unordered_set<std::uint64_t> seen_;
};

// "#rrggbb" or "#rrggbbaa" (the alpha only when it is not 255), the same text voxel.set_palette writes.
std::string voxel_hex(VoxelColor c);
// How many palette entries to list: up to the last index whose colour or material differs from the default, at least 1.
int voxel_palette_count(const VoxelDoc& doc);

// The cells of `layer`'s neighbours at slice `y` of `frame`: the visible layers other than `layer`, drawn in order (a later layer wins
// where it holds a cell), as sx * sz palette indices with x + sx * z. The panel draws them dimmed under the layer being edited.
std::vector<std::uint8_t> voxel_ghost_slice(const VoxelDoc& doc, int frame, int layer, int y);

// ---- the arguments of the commands the panel calls (all of them take the document `path`)
Json voxel_palette_color_args(const std::string& path, int index, VoxelColor colour);
Json voxel_palette_material_args(const std::string& path, int index, const VoxelMaterial& m);
Json voxel_add_layer_args(const std::string& path, const std::string& name);       // "" = the command's default name
Json voxel_add_frame_args(const std::string& path, int copyFrom, float duration);  // copyFrom < 0: an empty frame
Json voxel_remove_layer_args(const std::string& path, int layer);                  // voxel.remove_layer
Json voxel_remove_frame_args(const std::string& path, int frame);                  // voxel.remove_frame
// voxel.set_layer: `name` "" leaves the name alone, `visible` < 0 leaves the visibility alone (0 hides, 1 shows).
Json voxel_set_layer_args(const std::string& path, int layer, const std::string& name, int visible);
Json voxel_set_frame_args(const std::string& path, int frame, float duration);  // voxel.set_frame
Json voxel_bake_args(const std::string& path);

// ---- undo
// The undo entry of a command result: {"$voxel": restore}, or nothing when the result has no usable `restore` (null on a dry run,
// when nothing changed, or when the command said `restoreSkipped`).
std::optional<Json> voxel_undo_entry(const Json& commandResult);
// The arguments of the voxel.restore call an undo entry holds, or null when it is not one.
Json voxel_undo_args(const Json& entry);
// The sentence the panel shows when a command result says its edit cannot be undone ("" when it can).
std::string voxel_no_undo_note(const Json& commandResult);

}  // namespace fa::editor
