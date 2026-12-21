// What every surface of a level is for (M113, package 3a): floor, wall, ceiling, step tread and riser, ground or trim, found from the
// geometry the brushes make, plus the analysis `level.texture` (what to texture), `level.kit_fit` (which pieces fit) and the trim
// placements build on: wall spans with their openings, floor regions, corners, the one texel density of the level and the strips
// (skirting, crown, outer-corner and door/window frames) that belong along the edges. Pure and deterministic like level_brush.h: no
// clock, no random numbers, lists in a fixed order (document order of the first triangle), sizes checked before allocating.
//
// ---- how a surface is found ----
// level_role_fold folds the document like the cell builder does, but every triangle carries the id of the brush face it came from
// (not the material slot): `LevelRoleMesh::faces[triParts[t]]` is {brush index, face key}. A SURFACE is a connected, coplanar run of
// triangles of one brush face (a wall face with a door cut out of it is one surface); a REGION or SPAN joins the coplanar, connected
// surfaces of one role across brushes (two brushes that make one long wall are one span).
//
// ---- roles (from the normal, with the character's slope limit; adjacency refines them) ----
//   floor    faces up and is walkable: normal.y >= cos(slopeLimitDeg) (kLevelRoleSlopeLimitDeg = 45, the CharacterController3D default,
//            so a ramp up to 45 degrees is a floor and a steeper wedge is a wall)
//   ceiling  faces down at least as much: normal.y <= -cos(slopeLimitDeg)
//   wall     everything steeper, including the reveals of a doorway and the underside of an overhang above the slope limit
//   riser    a wall at most stepMaxHeight (0.5 m) high whose bottom edge meets a floor and whose top edge meets a floor (a step's
//            front); the faces "riser<i>" of a stairs brush are risers when they are walls
//   tread    a floor that meets a riser at its edge; the faces "tread<i>" of a stairs brush
//   ground   a floor with open sky above it (nothing of the level over its middle): the outside, which a texture treats differently
//   trim     every surface of a brush tagged "trim" (the AI or the editor marks a hand-made strip or moulding with the tag)
// A surface also reports its height above the nearest floor (a wall that stands on a floor is 0), and whether it is next to an opening.
//
// ---- openings and trims ----
// A wall span's outline is walked edge by edge. An edge that meets a floor, a ceiling or another wall from inside (an inner corner) is
// a JOINT. A run of consecutive free (outer-corner) edges that turns clockwise seen from the front is the edge of an OPENING: a door
// when the run starts and ends on a joint (it is a notch from the floor up) and a window when it is a closed hole; a run that turns
// counter-clockwise is the span's own free edge (its top, its end). Trim strips are then data: skirting along the floor joints of a
// wall, crown along its ceiling joints, a corner strip on each outer vertical corner, and a frame strip along each side of an
// opening (a window also gets a sill strip). The walls that bound an opening (its jambs, sill and lintel: `reveal` spans) get no
// skirting, crown or corner strips and no `corners`: the frame strips already run along their edges. A strip is NOT brush geometry in the document: it is a derived placement list. `level.texture` makes geometry or Decal
// entities from it, so a trim never edits `brushes` and a level can be re-textured without trims piling up in the file.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/model_kernel.h"

namespace fa {

inline constexpr float kLevelRoleSlopeLimitDeg = 45.0f;        // matches CharacterController3D::slopeLimit's default
inline constexpr float kLevelRoleStepMaxHeight = 0.5f;         // metres: the tallest riser
inline constexpr float kLevelRoleMinEdgeLength = 0.05f;        // metres: edges shorter than this are not adjacency
inline constexpr std::size_t kLevelRoleMaxTriangles = 300000;  // the analysed mesh (a teaching error above it)
inline constexpr const char* kLevelTrimTag = "trim";           // a brush with this tag has the role "trim"
inline constexpr float kLevelDensityTolerance = 0.1f;          // a slot within 10 % of the wanted texel density is fine

enum class LevelRole : std::int32_t { Floor, Wall, Ceiling, Tread, Riser, Ground, Trim };
const char* level_role_name(LevelRole role);  // "floor", "wall", "ceiling", "tread", "riser", "ground", "trim"
std::vector<std::string> level_role_names();

struct LevelRoleOptions {
    float slopeLimitDeg = kLevelRoleSlopeLimitDeg;  // 0..89
    float stepMaxHeight = kLevelRoleStepMaxHeight;  // metres, 0..2
};

// The brush face a triangle of the role mesh came from.
struct LevelFaceRef {
    std::size_t brushIndex = 0;
    std::string faceKey;  // the key of level_face_keys(), e.g. "+y", "tread3", "clip0"
};
// The folded level with `triParts` = an index into `faces` (not a material slot).
struct LevelRoleMesh {
    ModelMesh mesh;
    std::vector<LevelFaceRef> faces;
};
// Folds the whole document (the same fold as the cell builder) with a face id on every triangle. Errors are level_fold's: they name
// "/brushes/<n>" and say why.
Result<LevelRoleMesh> level_role_fold(const LevelDoc& doc);

struct LevelSurface {
    LevelRole role = LevelRole::Wall;
    std::size_t brushIndex = 0;  // the brush this surface is a face of
    std::string brushId;
    std::string faceKey;  // the face of that brush: the key `faceMaterials` takes
    std::string slot;     // the material slot that face uses now
    double area = 0;      // square metres
    std::size_t triangles = 0;
    Vec3 normal{0, 1, 0};  // unit, area weighted
    Vec3 bmin{}, bmax{};
    std::optional<double>
        heightAboveFloor;      // metres from the surface's lowest point to the floor below it; empty when there is none
    bool nearOpening = false;  // a wall of a span that has an opening, or a reveal of one
    int region = -1;           // index into LevelRoles::regions (non-wall roles) or -1
    int span = -1;             // index into LevelRoles::spans (wall role) or -1
};

// A coplanar, connected run of surfaces of one role that is not a wall (a floor, a ceiling, the treads of a flight...).
struct LevelRegion {
    LevelRole role = LevelRole::Floor;
    std::vector<std::size_t> surfaces;  // indices into LevelRoles::surfaces
    double area = 0;
    Vec3 normal{0, 1, 0};
    Vec3 bmin{}, bmax{};
};

// A hole or notch in a wall span, in the span's own frame: u runs along the wall from `origin`, y is the height above
// `origin.y` (the lowest point of the span), so a door that starts at the floor has yMin 0.
struct LevelOpening {
    bool door = false;  // true: a notch that starts at a floor joint; false: a window (a closed hole)
    double uMin = 0, uMax = 0, yMin = 0, yMax = 0;
    double width() const { return uMax - uMin; }
    double height() const { return yMax - yMin; }
};

// A straight run of wall: one coplanar connected piece of wall seen from the front (its `normal`).
struct LevelWallSpan {
    std::vector<std::size_t> surfaces;
    Vec3 normal{0, 0, 1};  // facing, unit, from the area weighted normal
    Vec3 along{1, 0, 0};   // unit, horizontal: u grows to the right seen from the front
    Vec3 origin{};         // the point of the plane at u = 0 (the span's left end) and the lowest y
    bool reveal =
        false;  // the side of an opening (jamb, sill, lintel): framed by the opening's strips, not skirted or cornered
    double length = 0;  // metres along `along`
    double height = 0;  // metres, bottom to top of the outline
    double area = 0;
    Vec3 bmin{}, bmax{};
    std::vector<LevelOpening> openings;
};

enum class LevelCornerKind : std::int32_t { Inner, Outer };
// Where two wall spans meet along a vertical edge.
struct LevelCorner {
    LevelCornerKind kind = LevelCornerKind::Inner;
    Vec3 base{};                       // the lower end of the edge
    double height = 0;                 // metres
    std::size_t spanA = 0, spanB = 0;  // spanA < spanB
};

enum class LevelTrimKind : std::int32_t { Skirting, Crown, OuterCorner, OpeningFrame };
const char* level_trim_kind_name(LevelTrimKind kind);  // "skirting", "crown", "outerCorner", "openingFrame"
// One strip along an edge, as data (see the header: not brush geometry).
struct LevelTrim {
    LevelTrimKind kind = LevelTrimKind::Skirting;
    Vec3 start{}, end{};   // the run, start to end (skirting and crown: left to right seen from the room)
    double length = 0;     // metres
    Vec3 facing{0, 0, 1};  // unit and horizontal: the way the strip's front looks (into the room)
    std::size_t span = 0;  // the wall span it runs along (the first one of an outer corner)
    int otherSpan = -1;    // the second span of an outer corner
    int opening = -1;      // index into the span's openings (frames only)
};

// The roles of one brush face: how much of it is left in the folded level and what it became. A face whose area is 0 is hidden
// (inside another brush or cut away), so there is nothing to texture.
struct LevelFaceRole {
    std::size_t brushIndex = 0;
    std::string brushId;
    std::string faceKey;
    std::string slot;
    double area = 0;
    std::size_t surfaces = 0;
    std::optional<LevelRole> role;  // the role with the most area (ties: the lower enum value); empty when hidden
    std::vector<std::pair<LevelRole, double>> areaByRole;  // every role the face has, in the enum order
};

struct LevelRoles {
    LevelRoleOptions options;
    std::size_t triangles = 0;
    std::vector<LevelSurface> surfaces;
    std::vector<LevelRegion> regions;
    std::vector<LevelWallSpan> spans;
    std::vector<LevelCorner> corners;
    std::vector<LevelTrim> trims;
    std::vector<std::string> notes;  // what the analysis could not do (e.g. no ground test), never an error
};

// Classifies the surfaces of a folded level. `faces` of `mesh` index `triParts`. Errors: more than kLevelRoleMaxTriangles triangles,
// options out of range, a triParts entry that is not a face.
Result<LevelRoles> level_analyze_roles(const LevelDoc& doc, const LevelRoleMesh& mesh,
                                       const LevelRoleOptions& options = {});
// level_role_fold + level_analyze_roles.
Result<LevelRoles> level_surface_roles(const LevelDoc& doc, const LevelRoleOptions& options = {});

// Every face key of every brush (level_face_keys), with what it is now; the order of the document and of the keys.
std::vector<LevelFaceRole> level_face_roles(const LevelDoc& doc, const LevelRoles& roles);

// ---- texel density: one rule for the level ----
// The density the level aims at, in texels per metre: LevelDoc::texelsPerMetre when the document sets it (it differs from the
// default 128), else `styleGuide` (the project's StyleGuide.texelsPerUnit, when the caller has one), else the default.
float level_texel_target(const LevelDoc& doc, std::optional<double> styleGuide = std::nullopt);

struct LevelTextureSize {
    int width = 0, height = 0;
};
// The pixel size of a slot's texture, or nothing (a colour-only slot, a *.material.json, a texture that is not there).
using LevelTextureSizeOf = std::function<std::optional<LevelTextureSize>(const LevelMaterial&)>;

// The scale (LevelMaterial::scale, magnitudes 0.01..100, the sign of the current one kept) that gives `texture` exactly
// `texelsPerMetre` along u and v with the slot's current metresPerTile.
Vec2 level_density_scale(const LevelMaterial& slot, LevelTextureSize texture, float texelsPerMetre);
// The metresPerTile that gives a square-scale slot the density: texture.width / texelsPerMetre (0.01..1000).
float level_density_metres_per_tile(LevelTextureSize texture, float texelsPerMetre);

struct LevelDensityIssue {
    std::size_t slotIndex = 0;
    std::string slot;
    double texelsU = 0, texelsV = 0;   // what the slot has now: pixels per metre along u and v
    double wanted = 0;                 // the target
    Vec2 suggestedScale{1, 1};         // keeps metresPerTile and changes `scale`
    float suggestedMetresPerTile = 0;  // keeps `scale` at 1
    std::string message, hint;
};
// The slots whose density along u or v differs from `texelsPerMetre` by more than `tolerance` (a fraction). A slot with no
// texture size is skipped.
std::vector<LevelDensityIssue> level_density_issues(const LevelDoc& doc, const LevelTextureSizeOf& sizeOf,
                                                    float texelsPerMetre, float tolerance = kLevelDensityTolerance);

}  // namespace fa
