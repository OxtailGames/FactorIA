// The model of the Voxel panel (voxel_panel.cpp; Panels > Voxel): what the open voxel document's panel keeps, without widgets or an Engine,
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

#include "fa/toolui/text.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_ops.h"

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
// The cells voxel_ghost_slice reads for one Y: the slice's cells times the visible layers other than `layer` (64-bit: no overflow).
std::uint64_t voxel_ghost_cost(const VoxelDoc& doc, int layer);
// Above this many reads the panel does not rebuild the ghost on every frame of a drag of the Y slider (it shows none while the thumb is
// held and builds it when it is let go): 2^18 reads is a 512 x 512 slice over one other layer. A work count, never a time.
constexpr std::uint64_t kVoxelGhostDragCost = std::uint64_t{1} << 18;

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
// The arguments of the command an undo entry holds (voxel.restore, or voxel.set_layer, voxel.set_frame and voxel.set_info with the old
// values), or null when it is not one.
Json voxel_undo_args(const Json& entry);
// That command's name ("" when the entry is not one): undo and redo run it as it is and keep the restore it returns.
std::string voxel_undo_command(const Json& entry);
// The sentence the panel shows when a command result says its edit cannot be undone ("" when it can).
toolui::Text voxel_no_undo_note(const Json& commandResult);

// ======================================================================================================== the viewport tool ==
// The tool of the 3D viewport (voxel_tool.cpp; Voxel panel > Viewport tool). WHERE THE DOCUMENT SITS: at the world origin, no
// rotation or scale. Cell (x, y, z) is the box from ((x, y, z) - pivot) * voxelSize to ((x + 1, y + 1, z + 1) - pivot) * voxelSize,
// the same place voxel.bake puts the model and a VoxelVolume puts it at an entity at the origin.
// WHAT A CLICK HITS: the visible layers of the shown frame (what the preview draws), by the engine's own voxel_raycast. A ray that
// hits no cell (or hits one farther than the ground) lands on the GROUND, the plane y = 0 of the world (cell row floor(pivot.y)):
// an empty document is built on it. A target outside the grid is no target.
enum class VoxelToolMode { Off, Add, Remove, Paint, Box, Extrude };
// The mode the number key `n` (1 to 5) picks: Add, Remove, Paint, Box, Extrude; any other number is Off (no key).
VoxelToolMode voxel_tool_mode_for_key(int n);
// The palette entry `delta` steps from `color`, kept between 1 and `last` (the keys [ and ]).
int voxel_tool_step_color(int color, int delta, int last);
const char* voxel_tool_mode_name(VoxelToolMode m);    // "Off", "Add", "Remove", "Paint", "Box", "Extrude" (stable keys)
toolui::Text voxel_tool_mode_label(VoxelToolMode m);  // what a person reads
// What a mode does with Shift held ("opposite"): Add removes, Remove adds, Box carves, Extrude pushes the face in. Paint has none.
bool voxel_tool_has_opposite(VoxelToolMode m);

// What a ray found in the document.
struct VoxelPick {
    bool valid = false;
    bool ground = false;  // the ray hit the ground plane, not a cell
    VoxelCoord cell;      // the filled cell that was hit (ground: the cell of the ground row under the point)
    VoxelCoord
        normal;  // the face the ray entered through, a unit step (ground: +y); 0,0,0 when the ray started inside the cell
    VoxelCoord before;  // cell + normal: the empty cell in front of the face (ground: the same cell)
    friend bool operator==(const VoxelPick&, const VoxelPick&) = default;
};
// The pick of the world ray (origin, dir) in `grid` (the visible layers of a frame) placed as described above.
VoxelPick voxel_pick(const VoxelGrid& grid, float voxelSize, Vec3 pivot, Vec3 worldOrigin, Vec3 worldDir);
// The cell a mode writes at for a pick, or false when it has none there. A mode that fills (voxel_tool_fills) takes the empty cell in
// front of the face, and that cell must lie in the grid; every other mode takes the filled cell that was hit, and the ground has none.
bool voxel_pick_target(const VoxelPick& pick, VoxelToolMode mode, bool opposite, const VoxelGrid& grid,
                       VoxelCoord& out);
// Does the mode, with the Shift state, write into the empty cell in front of a face (Add, Remove with Shift, Box that fills)?
bool voxel_tool_fills(VoxelToolMode mode, bool opposite);
// The face name voxel.extrude_face takes ("+x", "-x", "+y", "-y", "+z", "-z") of a unit step, "" for anything else.
std::string voxel_face_name(VoxelCoord normal);
// Cells in the box between two corners (both inclusive, any order), saturated at 2^62.
std::uint64_t voxel_box_cell_count(VoxelCoord a, VoxelCoord b);

// The command of a finished stroke.
struct VoxelToolCall {
    std::string command;  // "" = nothing to send
    Json args;
};
// One stroke of the tool: add, remove and paint collect their cells (a cell once however often the mouse crossed it) and send ONE
// voxel.set; box keeps two corners and sends one voxel.box; extrude keeps a cell and a face and sends one voxel.extrude_face.
class VoxelToolStroke {
public:
    static constexpr std::size_t kMaxCells = std::size_t{1} << 20;  // a drag cannot grow past this
    void begin(VoxelToolMode mode, bool opposite, int layer, int frame, std::uint8_t color);
    bool add_cell(VoxelCoord c);  // true when the cell is new (false: listed already, past the cap, or not a cell mode)
    void set_corner_a(VoxelCoord c);
    void set_corner_b(VoxelCoord c);
    void set_face(VoxelCoord cell, VoxelCoord normal);
    void cancel();
    bool active() const { return active_; }
    VoxelToolMode mode() const { return mode_; }
    bool opposite() const { return opposite_; }
    int layer() const { return layer_; }
    int frame() const { return frame_; }
    std::uint8_t color() const { return color_; }
    const std::vector<VoxelCoord>& cells() const { return cells_; }
    bool has_corner_b() const { return hasB_; }
    VoxelCoord corner_a() const { return a_; }
    VoxelCoord corner_b() const { return b_; }
    // True when the stroke has nothing to send: no cell listed (add, remove, paint), no corner (box), no face (extrude).
    bool empty() const;
    // The call of the whole stroke, without ending it.
    VoxelToolCall call(const std::string& path) const;
    // Ends the stroke and gives its call (an empty command when it touched nothing).
    VoxelToolCall finish(const std::string& path);

private:
    bool active_ = false;
    VoxelToolMode mode_ = VoxelToolMode::Off;
    bool opposite_ = false;
    int layer_ = 0, frame_ = 0;
    std::uint8_t color_ = 0;
    VoxelCoord a_, b_, faceCell_, faceNormal_;
    bool hasA_ = false, hasB_ = false, hasFace_ = false;
    std::vector<VoxelCoord> cells_;
    std::unordered_set<std::uint64_t> seen_;
};

// The preview: the greedy mesh of the visible layers of one frame, as the triangles the viewport overlay draws. Built when the
// document (VoxelUi::docVersion) or the frame changes, never per frame.
struct VoxelPreview {
    std::uint64_t version = ~std::uint64_t{0};  // the docVersion it was built from
    int frame = -1;
    VoxelGrid visible;                   // the visible layers of the frame flattened: what the pick walks
    std::vector<Vec3> positions;         // world space
    std::vector<std::uint32_t> indices;  // three per triangle
    std::vector<Vec3> normals;           // one per triangle
    std::vector<VoxelColor> colors;      // one per triangle
    Vec3 boundsMin{}, boundsMax{};       // the document's box in world space
    bool tooBig = false;                 // the mesh was not built (see kMaxTriangles, kMaxCells): only the box is drawn
    std::size_t triangles() const { return indices.size() / 3; }
};
// Documents above this many cells, or meshes above this many triangles, are shown as their box only (the overlay draws triangles
// one by one, without a depth buffer).
constexpr std::size_t kVoxelPreviewMaxCells = std::size_t{1} << 22;
constexpr std::size_t kVoxelPreviewMaxTriangles = 12000;
VoxelPreview voxel_preview_build(const VoxelDoc& doc, int frame, std::uint64_t version);
// The palette index a mesh uv (voxel_palette_uv) names.
int voxel_index_of_uv(Vec2 uv);

}  // namespace fa::editor
