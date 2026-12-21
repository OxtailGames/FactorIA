// The level document (M113, "Greybox levels"): `*.level.json`, a level made of BRUSHES (boxes, wedges, cylinders, stairs, arches and
// extruded polygons) that add solid or cut it away, in the order of the list. This file is plain data: it parses the document,
// checks it, writes it back (a parse of what a writer wrote is equal to the original) and answers the questions every tool asks of
// it (a brush's bounds, its face names, the cells it covers). It builds no mesh (that is level_brush.h and level_build.h), touches no
// World, no file but the ones load_level_doc / save_level_doc name, and uses no clock or random numbers.
//
// ---- the format ("factoria.level/1", schemas/level.schema.json) ----
//   {"format": "factoria.level/1",
//    "cellSize": 16,                 // metres: the level is built in columns of cellSize x cellSize on the XZ plane (default 16)
//    "gridSize": 0.25,               // metres: the snap step of the editor tools and of the commands' defaults (default 0.25)
//    "texelsPerMetre": 128,          // the texel density generated textures aim at (default 128; see "Materials")
//    "materials": {"default": {"color": "#b0b0b0", "metresPerTile": 2},
//                  "brick": {"texture": "assets/tex/brick.png", "metresPerTile": 1.5, "rotation": 90}},
//    "groups": [{"id": "g1", "name": "Hall", "parent": "", "visible": true, "locked": false}],
//    "brushes": [{"id": "b1", "kind": "box", "mode": "add", "position": [0, 1.5, 0], "size": [8, 3, 6],
//                 "material": "brick", "faceMaterials": {"+y": "default"}, "group": "g1"}],
//    "guides": {"jumpHeight": 1.2, "reach": 4,       // optional: what the character can do (the editor's guides, level.check);
//               "height": 1.8, "radius": 0.4,        // `height`, `radius`, `stepHeight` and `slopeLimit` are written only when set
//               "stepHeight": 0.3, "slopeLimit": 45},
//    "texturing": {...}, "kit": {...}}               // reserved sections of M113.3 and M113.4, kept exactly as they are
// Only "format" is required (an empty level). Numbers are written with at most 4 decimals (0.1 mm): a parse rounds every number to
// that, so parse_level_doc(level_doc_to_json(d)) == d for every document that came out of a parse (a document built by hand
// should keep its numbers to 4 decimals, as the commands do), and the same document is the same text on every machine.
//
// ---- a brush ----
// Every brush has the local frame of its BOUNDS: the box of `size` [x, y, z] metres centred on `position`, +X right, +Y up, -Z
// forward (the engine's). A point `p` of the brush's local solid is placed in the world as
//     world = position + R * flip(p),   R = Ry(yaw) * Rx(pitch) * Rz(roll)   (`rotation` = [pitch, yaw, roll] in degrees, the
//     convention of Transform and Mat4::rotate_euler_deg), flip(p) negates the axes listed in `flip` (a mirrored brush).
// level_brush_matrix() is that transform. Face names ("+x", "tread3") always name the brush's own face, so a flipped or rotated
// brush keeps its materials where they were. The kinds (their faces and every size rule are in level_brush.h and
// docs/modeling/MODELING_LEVELS.md):
//   box       the bounds themselves. params: none.
//   wedge     a ramp: the bounds cut by the plane from the low edge (y -, z +) to the high edge (y +, z -); the high end is a vertical
//             wall. params: none.
//   cylinder  an ellipse of semi-axes size.x / 2 and size.z / 2 on the XZ plane, `size.y` high. params: sides (3..64, default 16).
//   stairs    `steps` steps climbing towards -Z: the lowest step is at +Z. params: steps (1..128, default 8).
//   arch      a wall of the bounds with a doorway through it along Z, its top a half circle. params: segments (3..32, default 12),
//             openingWidth (default 1), openingHeight (from the bottom, default 1.8).
//   polygon   the outline `points` [[x, z], ...] (local metres, 3..64 points, a SIMPLE polygon: no crossing edges, an area, running
//             counter-clockwise seen from above) extruded along Y; `size` is [0, height, 0] (the outline gives the other sides).
// Optional on every brush: `flip`, `corners` (box and wedge: move a corner), `clips` (cut the brush with a plane), `name`, `tags`,
// `group`, `locked`, `material` and `faceMaterials` (a slot name of `materials`; "default" when absent).
// A brush with mode "subtract" cuts what the brushes before it made; the list order is the build order (docs: level_fold).
//
// ---- how the tools express their edits as changes to this document ----
//   draw a box on the grid, add a brush      push a LevelBrush (new id from level_new_brush_id)
//   drag a face                               change `position` and `size` (a face of a box, wedge, stairs, arch, cylinder), or the
//                                             `points` of a polygon (a side), by the drag
//   drag an edge or a vertex                  `corners` of a box or a wedge: the offset of the corner (moving one vertex bends the
//                                             three faces that meet there; the kernel triangulates a bent four-corner face along its
//                                             shorter diagonal and level.check warns)
//   move, rotate, scale                       `position`, `rotation`, `size` (a polygon: its points)
//   clip with a plane                         push a LevelClip to `clips` (a plane in the brush's local frame; the half space
//                                             dot(normal, p) <= offset stays); the new face is "clip<i>"
//   hollow a room                             a new "subtract" brush, inset by the wall thickness, in the same group
//   mirror                                    copies of the brushes with `flip` toggled and `position`/`rotation` mirrored
//   array (repeat N times along a step)       N copies, each its own id, in one group
//   group, lock                               `group` of the brushes, `groups`, `locked`
//   paint a face                              `faceMaterials` of the brush; the slots are the table `materials`
//   level.texture (M113.3)                    rewrites `materials` and keeps its recipe in `texturing`
//   greybox -> final (M113.4)                 reads everything, writes `kit` (the placed kit pieces) and a *.model.json
// So no tool needs a field this file does not have: a later package adds a face key or a command, never a key of the format.
//
// ---- materials ----
// A slot is a name and what a surface with that name looks like: a `material` (a *.material.json), or a `texture` plus a `color`
// and `roughness` / `metalness`, and how the texture is laid on the surface (level_world_uv in level_brush.h): `metresPerTile`
// metres of surface per repeat of the texture, then `scale` (a multiplier of that, per axis), `rotation` (degrees, around the face
// normal) and `offset` (metres). A slot's index (its place in `materials`, the order of the file) is the part id of the triangles
// that use it, so a built mesh has one submesh per slot. `texelsPerMetre` is not used for the UVs: level.texture makes each slot's
// texture metresPerTile x texelsPerMetre texels wide. The slot "default" always exists (a parse adds it at the end when the file has
// none).
//
// ---- the cells ----
// The built level is cut in columns of cellSize x cellSize metres on the XZ plane, full height (level_cell_range, level_cell_of). A
// level may cover at most kLevelMaxCells columns: the rectangle of columns that holds the bounds of every brush. A level that needs
// more is split into several documents, each on its own LevelGeometry entity.
//
// Errors are the engine's usual teaching errors: the file, the JSON pointer, what is wrong, how to fix it, and a "did you mean" for
// an unknown key, kind, mode, slot or group. Every limit is checked before the memory it protects is allocated.
//
// ---- everything M113 adds, and who owns it ("planned" until the file exists) ----
// This file, the face names, the brush kernel declarations (level_brush.h, bodies "not built yet"), the component LevelGeometry
//   (components.h; its runtime slot is level_runtime.h) and schemas/level.schema.json, docs/modeling/MODELING_LEVELS.md: 113.0 (done).
// The brush kernel (level_brush.cpp: brush_mesh, level_fold, level_world_uv): 113.1a, planned.
// The cell builder (engine/scene/include/fa/scene/level_build.h) and the live system of LevelGeometry (engine/runtime/src/
//   level_geometry_system.cpp: meshes, colliders, occluders per cell): 113.1b, planned.
// Document commands (write project files; tools/authoring/src/level_doc_commands.cpp, 113.1c, planned): level.create, level.info,
//   level.add_brush, level.set_brush, level.remove_brush, level.move, level.group, level.set_material, level.set_materials,
//   level.clip, level.hollow, level.mirror, level.array, level.restore; the shared edit operations (engine/scene level_ops.h);
//   the project hooks of the kind (validate, project graph; tools/common validate_level_docs.cpp).
// level.bake (the level to .glb cell files with lightmap UVs; tools/common/src/level_bake.cpp, 113.1d, planned).
// The editor's Level panel, the pure tool maths and the undo (tools/editor level_model, level_panel, 113.2a, planned); the viewport
//   tools (draw, drag, clip, hollow, groups; tools/editor/src/level_tool.cpp, 113.2b, planned); the character guides and "play from
//   here" (113.2c, planned); autotest sections L1, L2, L3.
// level.roles and the surface roles (engine/scene level_roles.h, 113.3a, planned); level.texture (tools/common/src/
//   level_texture.cpp, 113.3b).
// level.to_model (the greybox as a *.model.json; tools/common/src/level_to_model.cpp, 113.4a, planned); level.kit_fit (level_kit.h,
//   tools/authoring/src/level_kit_commands.cpp, 113.4b, planned); level.check (level_check.h, tools/authoring/src/
//   level_check_command.cpp, 113.4c).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr const char* kLevelFormat = "factoria.level/1";

// ---- limits (checked before the memory they protect is allocated) ----
inline constexpr int kLevelMaxBrushes = 8192;
inline constexpr int kLevelMaxGroups = 256;
inline constexpr int kLevelMaxMaterials = 64;      // slots of one document: a built mesh has one submesh per slot
inline constexpr int kLevelMinPolygonPoints = 3;   // `points` of a polygon
inline constexpr int kLevelMaxPolygonPoints = 64;  //
inline constexpr int kLevelMinSides = 3;           // `sides` of a cylinder
inline constexpr int kLevelMaxSides = 64;
inline constexpr int kLevelMaxSteps = 128;  // `steps` of stairs (1..)
inline constexpr int kLevelMinArchSegments = 3;
inline constexpr int kLevelMaxArchSegments = 32;
inline constexpr int kLevelMaxClips = 8;  // planes of one brush
inline constexpr int kLevelMaxTags = 16;  // per brush
inline constexpr int kLevelMaxNameLength = 64;
inline constexpr int kLevelMaxIdLength = 48;  // brush ids, group ids, slot names, tags
inline constexpr int kLevelMaxCells = 4096;   // columns of one level (the rectangle of cells that holds it)
inline constexpr std::int64_t kLevelMaxFileBytes = 32 << 20;  // the largest file load_level_doc reads
inline constexpr std::size_t kLevelMaxIssues = 64;            // level_doc_issues stops after this many
inline constexpr float kLevelDefaultCellSize = 16.0f;         // metres; allowed 1..1024
inline constexpr float kLevelDefaultGridSize = 0.25f;         // metres; allowed 0.001..100
inline constexpr float kLevelDefaultTexelsPerMetre = 128.0f;  // allowed 1..8192
inline constexpr float kLevelMaxPosition = 100000.0f;         // |position| and |points| components, metres
inline constexpr float kLevelMaxSize = 10000.0f;              // a side of a brush
inline constexpr float kLevelMinSize = 0.01f;                 // a side of a brush that is not a polygon's outline
inline constexpr float kLevelDefaultCharacterHeight = 1.8f;   // the CharacterController3D defaults
inline constexpr float kLevelDefaultCharacterRadius = 0.4f;
inline constexpr float kLevelDefaultCharacterStepHeight = 0.3f;
inline constexpr float kLevelDefaultCharacterSlopeLimit = 45.0f;
inline constexpr float kLevelBoundsEpsilon =
    1.0e-4f;  // metres: bounds this close to a cell border do not spill over it

enum class LevelBrushKind : std::int32_t { Box, Wedge, Cylinder, Stairs, Arch, Polygon };
enum class LevelBrushMode : std::int32_t { Add, Subtract };

const char* level_kind_name(LevelBrushKind kind);  // "box", "wedge", "cylinder", "stairs", "arch", "polygon"
const char* level_mode_name(LevelBrushMode mode);  // "add", "subtract"
std::vector<std::string> level_kind_names();
std::vector<std::string> level_mode_names();

struct LevelColor {
    std::uint8_t r = 176, g = 176, b = 176, a = 255;  // a mid grey: a greybox level looks like one until it is textured
    friend bool operator==(const LevelColor&, const LevelColor&) = default;
};

// One slot of the material table.
struct LevelMaterial {
    std::string name;  // 1..48 characters of A-Z a-z 0-9 _ - . ; unique in the document
    std::string
        material;  // project path of a *.material.json, "" = none (then texture, color, roughness, metalness are used)
    std::string texture;  // project path of the base colour image, "" = none
    LevelColor color;
    float roughness = 0.8f;      // 0..1
    float metalness = 0.0f;      // 0..1
    float metresPerTile = 2.0f;  // 0.01..1000: metres of surface per repeat of the texture
    Vec2 offset{0, 0};           // metres along the surface's u and v, -100000..100000
    float rotation = 0.0f;       // degrees around the face normal, -360..360
    Vec2 scale{1, 1};  // multiplies metresPerTile along u and v; each component 0.01..100 or -100..-0.01 (a mirror)
    friend bool operator==(const LevelMaterial&, const LevelMaterial&) = default;
};

struct LevelGroup {
    std::string id;       // unique, same characters as a slot name
    std::string name;     // a label, at most 64 characters
    std::string parent;   // "" or the id of a group EARLIER in the list (so a group never contains itself)
    bool visible = true;  // the editor draws the group's brushes; the built level always has them all
    bool locked =
        false;  // the editor does not edit the brushes of the group (a file edit and the commands are not stopped)
    friend bool operator==(const LevelGroup&, const LevelGroup&) = default;
};

// A plane that cuts a brush: the part of the brush with dot(normal, p) <= offset stays (p in the brush's local frame, before `flip`).
struct LevelClip {
    Vec3 normal{0, 1, 0};  // unit length (0.999..1.001)
    float offset = 0.0f;   // metres, -100000..100000
    friend bool operator==(const LevelClip&, const LevelClip&) = default;
};

struct LevelBrush {
    std::string
        id;  // unique and stable: edits, commands and errors name a brush by it; 1..48 characters of A-Z a-z 0-9 _ - .
    std::string name;  // an optional label, at most 64 characters
    LevelBrushKind kind = LevelBrushKind::Box;
    LevelBrushMode mode = LevelBrushMode::Add;
    Vec3 position{0, 0, 0};                         // the centre of the bounds, metres
    Vec3 rotation{0, 0, 0};                         // [pitch, yaw, roll] degrees
    Vec3 size{1, 1, 1};                             // the bounds' x, y, z; for a polygon [0, height, 0]
    std::array<bool, 3> flip{false, false, false};  // mirrored along the local x, y, z (before the rotation)
    // The parameters of the kinds (only the ones of `kind` are read or written; the others stay at these values).
    std::int32_t sides = 16;     // cylinder
    std::int32_t steps = 8;      // stairs
    std::int32_t segments = 12;  // arch: segments of the half circle
    float openingWidth = 1.0f;   // arch: 0.01 .. size.x - 0.02
    float openingHeight = 1.8f;  // arch: from the bottom, openingWidth / 2 .. size.y - 0.01
    std::vector<Vec2> points;    // polygon: [x, z]
    // Box and wedge: the offset of each corner from where the bounds put it, indexed by level_corner_index (bit 0 = +x, bit 1 = +y,
    // bit 2 = +z), in the brush's local frame, each component -10000..10000. All zero = a plain box or wedge.
    std::array<Vec3, 8> corners{};
    std::vector<LevelClip> clips;      // at most kLevelMaxClips
    std::string material = "default";  // the slot of every face without an entry in faceMaterials
    std::vector<std::pair<std::string, std::string>>
        faceMaterials;              // face key (or wildcard) -> slot, in the order of the file
    std::string group;              // "" or the id of a group
    bool locked = false;            // the editor does not edit it
    std::vector<std::string> tags;  // at most 16 labels ("room", "door"): what level.check and level.kit_fit read
    friend bool operator==(const LevelBrush&, const LevelBrush&) = default;
};

struct LevelGuides {
    float jumpHeight = 1.2f;  // metres: the highest ledge the character can jump onto (0..20)
    float reach = 4.0f;       // metres: the widest gap the character can jump across (0..100)
    // The body level.check fits the level to; empty = the CharacterController3D default (kLevelDefaultCharacter*).
    std::optional<float> height;      // metres: the character's height (0.01..100; default 1.8)
    std::optional<float> radius;      // metres: the capsule's radius (0.01..50; default 0.4)
    std::optional<float> stepHeight;  // metres: the highest step it walks up (0.01..50; default 0.3)
    std::optional<float> slopeLimit;  // degrees: the steepest slope it walks up (0.1..89; default 45)
    friend bool operator==(const LevelGuides&, const LevelGuides&) = default;
};

struct LevelDoc {
    float cellSize = kLevelDefaultCellSize;
    float gridSize = kLevelDefaultGridSize;
    float texelsPerMetre = kLevelDefaultTexelsPerMetre;
    std::vector<LevelMaterial> materials;  // 1..kLevelMaxMaterials; "default" is always there
    std::vector<LevelGroup> groups;        // at most kLevelMaxGroups
    std::vector<LevelBrush> brushes;       // at most kLevelMaxBrushes, in build order
    std::optional<LevelGuides> guides;
    // Reserved sections, parsed as JSON objects and written back exactly as they were (null = absent). `texturing` is the recipe of
    // level.texture (113.3b), `kit` the kit pieces of level.kit_fit (113.4b); nothing in this file reads their content.
    Json texturing;
    Json kit;
    std::string
        schemaRef;  // the file's "$schema" (editors use it for completion), kept and written back as it was; "" = none
    friend bool operator==(const LevelDoc&, const LevelDoc&) = default;
};

// What is wrong in a document, as a JSON pointer from the document's root ("/brushes/3/params/points/2"), what, and the fix.
struct LevelIssue {
    std::string pointer;
    std::string message;
    std::string hint;
};

// A document with no brush: the default material slot "default" and every default setting.
LevelDoc make_level_doc();

// Parses a document. `file` names it in errors (its path). The first problem is the error: its message starts with the file and the
// JSON pointer, its hint says how to fix it. Nothing is allocated before the counts have been checked against the limits.
Result<LevelDoc> parse_level_doc(const Json& json, std::string_view file);
// The canonical JSON of a document: every key in a fixed order, numbers rounded to 4 decimals. Equal documents give the same text.
Json level_doc_to_json(const LevelDoc& doc);

// Every problem of a document held in memory (a command builds one and asks before it writes), at most `maxIssues`, in document
// order. parse_level_doc runs this on what it read, so a document that parses has no issue and a command that keeps its edits to
// the rules of this file never makes one.
std::vector<LevelIssue> level_doc_issues(const LevelDoc& doc, std::size_t maxIssues = kLevelMaxIssues);
// The issue as the Error the rest of the engine reports: "<file>: <pointer>: <message>" with the hint.
Error level_issue_error(const LevelIssue& issue, std::string_view file);

// Reads and parses `path` (through fa::fs, so a packed game reads it too). A file larger than kLevelMaxFileBytes is refused before
// it is read. Not cached: the caller keeps the document and compares it.
Result<LevelDoc> load_level_doc(std::string_view path);
// Checks `doc` (level_doc_issues: an invalid document is not written, the first issue is the error) and writes it as canonical JSON
// text through fa::fs::write_text (a temporary file renamed over the target, parent folders made).
Result<void> save_level_doc(std::string_view path, const LevelDoc& doc);

// The JSON Schema of the format (schemas/level.schema.json is this, written by the test `level schema` when run with
// FA_REGENERATE_LEVEL_SCHEMA=1).
Json level_schema();

// ---- looking things up ----
int level_material_index(const LevelDoc& doc, std::string_view name);  // the slot named `name`, -1 when there is none
int level_group_index(const LevelDoc& doc, std::string_view id);       // -1 when there is none
int level_brush_index(const LevelDoc& doc, std::string_view id);       // -1 when there is none
// "b<N>" with N one more than the largest number in the ids of the form "b<digits>" (b1 for an empty level): the id a command gives
// a new brush. Deterministic: the same document gives the same id.
std::string level_new_brush_id(const LevelDoc& doc);

// ---- face names (level_brush.h has the geometry of each face) ----
// The faces of a brush, by key, in the order of this list: box +x -x +y -y +z -z; wedge slope -z -y +x -x; cylinder +y -y side0..;
// stairs -y -z +x -x tread0.. riser0..; arch +z -z +y -y +x -x inner; polygon +y -y side0..; then clip0.. for every clip.
std::vector<std::string> level_face_keys(const LevelBrush& brush);
// The wildcards `faceMaterials` accepts besides the face keys: "side" (every sideN), "tread", "riser", "clip" (every clipN) for the
// kinds that have those faces.
std::vector<std::string> level_face_wildcards(const LevelBrush& brush);
// The slot name of the face `key` (a face key of the brush): the entry of faceMaterials with exactly that key, else the entry of its
// wildcard, else brush.material.
std::string level_face_material(const LevelBrush& brush, std::string_view key);

// ---- corners of a box or a wedge ----
// The key of corner `index` 0..7: the sign of x, y and z, e.g. "+x-y+z" (bit 0 = +x, bit 1 = +y, bit 2 = +z).
std::string level_corner_key(int index);
int level_corner_index(std::string_view key);  // -1 when `key` is not one of the eight
// A wedge has six corners: the ones with y + and z + are cut away (the slope). Every corner of a box is valid.
bool level_corner_valid(LevelBrushKind kind, int index);

// ---- geometry the tools share ----
struct LevelBounds {
    Vec3 min{0, 0, 0}, max{0, 0, 0};
};
// The world transform of the brush's local frame (the formula in the header comment); a flip makes it a mirror (negative
// determinant), which ModelMesh::transform handles by turning the triangles round.
Mat4 level_brush_matrix(const LevelBrush& brush);
// The axis-aligned box that holds the brush in the world: its bounds with the corner offsets, flipped, rotated and moved (the clips
// are ignored, so it may be larger than the solid). Computed in double precision.
LevelBounds level_brush_bounds(const LevelBrush& brush);

// The columns that hold the bounds of every brush: [x0, x1] x [z0, z1], inclusive; `empty` for a level with no brush. A bound within
// kLevelBoundsEpsilon of a cell border belongs to the cell it touches from inside (so a 16 m wall on a 16 m grid is one column
// whichever way it is turned).
struct LevelCellRange {
    bool empty = true;
    std::int32_t x0 = 0, z0 = 0, x1 = 0, z1 = 0;
    std::int64_t count() const { return empty ? 0 : std::int64_t(x1 - x0 + 1) * std::int64_t(z1 - z0 + 1); }
    friend bool operator==(const LevelCellRange&, const LevelCellRange&) = default;
};
LevelCellRange level_cell_range(const LevelDoc& doc);
LevelCellRange level_brush_cell_range(const LevelBrush& brush, float cellSize);
// The column that holds the world point (x, z): floor(x / cellSize) along each axis.
void level_cell_of(float cellSize, float x, float z, std::int32_t& cx, std::int32_t& cz);

// ---- polygons ----
// What is wrong with the outline of a polygon brush, or nothing. `index` is the point to blame (the one the edge starts at).
struct LevelPolygonProblem {
    std::size_t index = 0;
    std::string message;
    std::string hint;
};
std::optional<LevelPolygonProblem> level_polygon_check(std::span<const Vec2> points);
// The area in square metres, positive when the points run counter-clockwise seen from above (from +Y looking down, +X to the right and
// +Z towards the bottom of the picture: [0, 0], [0, 3], [4, 3], [4, 0] is counter-clockwise), negative when clockwise. Computed from the points rounded to 0.1 mm, so every machine gives the same number.
double level_polygon_area(std::span<const Vec2> points);

}  // namespace fa
