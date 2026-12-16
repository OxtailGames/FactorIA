// Impostors (M75-P1c, docs/BIG_WORLDS_LOD.md "Impostors"): the file `model.bake_impostor` writes (`<model>.impostor.json`), the layout of its atlas
// and the maths that picks and blends its frames. Pure and GPU-free: the bake (tools), the renderer and the tests all use these functions, and
// shaders/impostor.glsl is the GLSL twin of impostor_direction, impostor_basis and impostor_pick (a test compares the CPU side with the drawn
// pixels).
//
// The atlas is `views` x `views` frames. Frame (i, j) sits at column i, row j (row 0 at the top of the picture) and shows the model from the
// direction impostor_direction(mode, views, i, j) (a unit vector from the model towards the camera, in the model's space), orthographically,
// framed on the square of side 2 * radius around `center` (the sphere that holds the whole mesh, so every direction needs the same frame).
// The two modes map a direction to the atlas with an octahedral projection: `octahedral` covers the whole sphere, `hemiOctahedral` the
// upper hemisphere only (y >= 0: for what is seen from above, trees and rocks; twice the angular resolution for the same size).
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

enum class ImpostorMode { Octahedral, HemiOctahedral };
const char* impostor_mode_name(ImpostorMode m);  // "octahedral" or "hemiOctahedral"
bool impostor_mode_from_name(const std::string& s, ImpostorMode& out);

inline constexpr int kImpostorMinViews = 2, kImpostorMaxViews = 32;
inline constexpr int kImpostorMinFrame = 8;     // pixels: a smaller frame has no picture worth drawing
inline constexpr int kImpostorMaxAtlas = 4096;  // pixels per side
inline constexpr const char* kImpostorFormat = "factoria.impostor/1";
inline constexpr int kImpostorMaxCutBudget = 32;  // vertices of one frame's polygon (and of the card cut from them)
// How far the card's axes may be turned about the view axis from the axes of the frames (degrees) for the cut card to be drawn: the polygon
// is grown for it (impostor_card_cut), and a card turned more than that (a camera or a model with roll) is drawn as the whole quad.
inline constexpr float kImpostorCutRollDegrees = 5.0f;
// How far the model may be from the camera's view axis (degrees) for the cut card to be drawn: the card faces the camera's plane while a frame is
// the picture seen along the line to the model, so away from the axis the card shows the frame stretched by 1 / cos(angle) (and a little turned);
// the polygon is grown for this angle (impostor_card_cut) and a model further off axis (a wide field of view, near its edge) draws the whole quad.
inline constexpr float kImpostorCutTiltDegrees = 12.0f;

// The contents of a `*.impostor.json`.
struct ImpostorAtlas {
    ImpostorMode mode = ImpostorMode::Octahedral;
    int views = 8;        // frames per side of the atlas
    int frameSize = 0;    // pixels of one frame's side
    std::string albedo;   // project-relative PNG: base colour (straight alpha: the silhouette)
    std::string normal;   // project-relative PNG: the model-space normal * 0.5 + 0.5
    Vec3 center{};        // the model-space point every frame looks at
    float radius = 1.0f;  // the frames show the square 2 * radius wide around `center`
    std::string source;   // the model the atlas was baked from (for people and tools; the renderer does not read it)
    // The silhouette of every frame (M111.4b, `model.bake_impostor` cutBudget): 0 = none, the card is the whole quad (a file baked before
    // this existed). Otherwise `cut` has views * views entries, frame (i, j) at j * views + i, each the convex polygon that holds every
    // pixel of that frame whose alpha is at least 0.5, as u, v pairs in the frame (0..1, v downwards; at most cutBudget vertices; empty
    // for a frame with nothing visible).
    int cutBudget = 0;
    std::vector<std::vector<float>> cut;
    int atlasSize() const { return views * frameSize; }
};

// Parses and checks `j` (the file `name`): every problem names the JSON pointer, what is wrong and how to fix it.
Result<ImpostorAtlas> impostor_from_json(const Json& j, const std::string& name);
Json impostor_to_json(const ImpostorAtlas& a);

// The direction frame (i, j) looks from (unit, model space). i, j in 0 .. views - 1.
Vec3 impostor_direction(ImpostorMode mode, int views, int i, int j);
// The octahedral coordinates of a unit direction, each in -1..1 (the inverse of impostor_direction before the grid). In hemiOctahedral mode a
// direction below the horizon counts as the one on the horizon under it.
void impostor_encode(ImpostorMode mode, Vec3 direction, float& u, float& v);
// The picture plane of a frame looking from `direction`: `right` and `up`, unit, perpendicular to it and to each other. up is world +y
// projected on the plane (-z within 8 degrees of the poles, where +y has no direction on the plane).
void impostor_basis(Vec3 direction, Vec3& right, Vec3& up);

// The three frames nearest to `direction` and how much each weighs (the weights add up to 1): the corners of the triangle of the grid
// that holds the direction. Indices are j * views + i.
struct ImpostorPick {
    int frame[3]{};
    float weight[3]{};
};
ImpostorPick impostor_pick(ImpostorMode mode, int views, Vec3 direction);

// The polygon of frame (i, j) of an RGBA8 atlas picture (`size` x `size`, `frameSize` pixels a frame, row 0 on top): the convex hull of
// what fa::cut_card (M111.4a) keeps of the frame's pixels with alpha >= 128, reduced to `budget` vertices (kCardCutMinBudget..
// kImpostorMaxCutBudget) by steps that only add area, so no visible pixel is cut. u, v pairs in the frame, rounded to 1e-4; empty when the
// frame has no visible pixel. Deterministic.
std::vector<float> impostor_frame_polygon(const std::uint8_t* rgba, int size, int frameSize, int i, int j, int budget);

// The one polygon every card of `atlas` is drawn with instead of the quad. The shader blends the three frames nearest to the camera, each
// read at the card's own position, so the polygon is not one frame's: it is the hull of every frame's polygon, grown (1) by a pixel and a
// half mip texel (the filtering and the mip levels spread the edge), (2) by the amount the card's axes and a frame's axes can differ for
// a camera between frames (computed by sampling the grid: a coarse grid grows it more), by kImpostorCutRollDegrees of roll and by the stretch of
// a model kImpostorCutTiltDegrees off the view axis, then clipped
// to the card and reduced to cutBudget vertices (steps that only add area). x, y pairs in the card's units (-1..1, y up), counter-clockwise.
// Draw the whole quad where |direction.y| >= maxUp, where the card's axes are turned from the frames' by more than
// kImpostorCutRollDegrees and where the model is more than kImpostorCutTiltDegrees off the camera's view axis. Empty (draw the whole quad) when the atlas has no cut, or the polygon would cover 97% of the quad or more, so it saves nothing.
struct ImpostorCardCut {
    std::vector<float> polygon;
    float areaFraction = 1.0f;  // of the quad (1 when polygon is empty)
    float growth = 0.0f;        // the relative growth of (2): 0 = frames and card are the same plane
    // The polygon is made for cameras whose direction from the model has |y| below this (model space): nearer the vertical the frames'
    // axes turn from one to the next (impostor_basis) and the card is the whole quad. 1 = no limit.
    float maxUp = 1.0f;
};
ImpostorCardCut impostor_card_cut(const ImpostorAtlas& atlas);

}  // namespace fa
