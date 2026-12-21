// The character guides of the Level tool (M113, package 2c; docs/editor/EDITOR_MODELING.md, "Character guides"): which body the guides
// and the Check button measure the level with, and the maths of what the viewport draws with it (the capsule standing on the surface
// under the mouse and whether it fits under the ceiling there, the step height, the jump arc from a floor edge, the slope). Plain maths
// on numbers and on a ray function: no ImGui, no Engine, no World, so it is unit tested (tests/level_guides_tests.cpp).
//
// THE BODY comes, number by number, from the first of these that has it:
//   1. the document's `guides` (height, radius, stepHeight, slopeLimit when set; jumpHeight and reach whenever the document has
//      `guides`), the numbers level.check reads too;
//   2. the CharacterController3D of the entity LevelGeometry.guideEntity names;
//   3. the first CharacterController3D of the scene;
//   4. the defaults level.check uses (kLevelDefaultCharacter*; jump 1.2 m, reach 4 m).
// Each number remembers where it came from, so the panel can say it. level.check run as a command only sees the document, so it uses
// 1 and 4; the Check button of the panel passes the body this file picks, the same numbers whenever the document sets them.
//
// Positions and directions are in WORLD space (the guides are drawn on the built level, wherever its entity stands).
#pragma once

#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/level_check.h"
#include "fa/scene/level_doc.h"
#include "level_model.h"

namespace fa::editor {

// ------------------------------------------------------------------------------------------------------------- the body --
// What a CharacterController3D says about the body, in metres and degrees (already scaled by its entity's Transform).
struct LevelCharacterBody {
    std::string entity;  // the entity's name, for the panel's words
    float height = kLevelDefaultCharacterHeight;
    float radius = kLevelDefaultCharacterRadius;
    float stepHeight = kLevelDefaultCharacterStepHeight;
    float slopeLimit = kLevelDefaultCharacterSlopeLimit;
};

enum class LevelBodySource { Document, GuideEntity, FirstCharacter, Default };
const char* level_body_source_name(LevelBodySource source);  // "the document's guides", "the guide entity", ...

struct LevelBody {
    float height = kLevelDefaultCharacterHeight;          // limits as level.check takes them: 0.01..100
    float radius = kLevelDefaultCharacterRadius;          // 0.01..50
    float stepHeight = kLevelDefaultCharacterStepHeight;  // 0.01..50
    float slopeLimit = kLevelDefaultCharacterSlopeLimit;  // degrees, 0.1..89
    float jumpHeight = 1.2f;                              // 0..20
    float reach = 4.0f;                                   // 0..100
    LevelBodySource heightFrom = LevelBodySource::Default, radiusFrom = LevelBodySource::Default,
                    stepHeightFrom = LevelBodySource::Default, slopeLimitFrom = LevelBodySource::Default,
                    jumpHeightFrom = LevelBodySource::Default, reachFrom = LevelBodySource::Default;
    std::string
        guideEntity;  // the name of the entity of the numbers that came from the guide entity (or ""), for the panel
    std::string firstEntity;  // the same for the first CharacterController3D
};

// The body the guides and Check use. `guide` is the CharacterController3D of LevelGeometry.guideEntity (nullopt when it names none
// or the entity has no controller), `first` the first CharacterController3D of the scene.
LevelBody level_guide_body(const LevelDoc& doc, const std::optional<LevelCharacterBody>& guide,
                           const std::optional<LevelCharacterBody>& first);
// "1.8 m (the document's guides)", "0.4 m (CharacterController3D of Hero, the guide entity)" ...: where one number came from.
std::string level_body_source_text(const LevelBody& body, LevelBodySource source);
// The options of level_check for the body (every number inside the range the level.check command takes).
LevelCheckOptions level_check_options_for(const LevelBody& body);
// The document with `guides` changed for one number. `which` is "height", "radius", "stepHeight", "slopeLimit", "jumpHeight" or
// "reach"; the value is clamped to the range of the command, and `value` nullopt clears an optional number (height, radius,
// stepHeight, slopeLimit) so the scene's character gives it again. A document without `guides` gets them (jump 1.2, reach 4).
LevelDoc level_set_guide(const LevelDoc& doc, const std::string& which, std::optional<float> value);

// ---------------------------------------------------------------------------------------------------------------- rays --
// The distance along the unit direction to the nearest surface of the built level, or nullopt: what the viewport casts at the
// meshes of the level, and what the tests cast at a box document.
using LevelRayCast = std::function<std::optional<float>(Vec3 origin, Vec3 unitDir)>;

// ------------------------------------------------------------------------------------------------------------- capsule --
struct LevelCapsuleFit {
    bool fits = true;
    float headroom =
        0.0f;  // metres from the feet to the lowest ceiling over the capsule's footprint (the body's height when open)
    Vec3 blockedAt{0, 0, 0};  // the point of the ceiling that stops the capsule (when !fits)
};
// Whether the capsule of the body standing with its feet at `feet` fits under the ceiling: five rays up, from the middle and from
// four points a radius out, each from the floor under it (within a step of the feet).
LevelCapsuleFit level_capsule_fit(const LevelRayCast& cast, Vec3 feet, const LevelBody& body);
// The wireframe of the capsule standing with its feet at `feet`: two rings, the hemisphere arcs and the four side lines.
std::vector<LevelSegment> level_capsule_lines(Vec3 feet, float height, float radius, int segments = 16);

// ----------------------------------------------------------------------------------------------------------------- slope --
float level_slope_degrees(
    Vec3 normal);  // the angle from the horizontal: 0 on a floor, 90 on a wall, over 90 on a ceiling
bool level_slope_walkable(Vec3 normal, float slopeLimit);

// ------------------------------------------------------------------------------------------------------------- jump arc --
// The points of the jump from `edge` away along the horizontal unit direction `dir`: it peaks at `jumpHeight` halfway and lands
// `reach` metres away at the height it left from. segments + 1 points.
std::vector<Vec3> level_jump_arc(Vec3 edge, Vec3 dir, float jumpHeight, float reach, int segments = 24);

struct LevelFloorEdge {
    Vec3 point{0, 0, 0};    // the last floor the body can walk to before the floor ends, at the floor's height
    float distance = 0.0f;  // metres from the probe's start
};
// Walks from `from` (a point on a floor) along the horizontal unit direction `dir` in steps of `probe` metres and returns where the
// floor ends: the first place with no floor within `stepHeight` below (or `drop` of it when the floor falls away: a floor lower than
// that is gone), unless a wall stops the walk first (then nullopt). At most `maxDistance` metres, at most 400 steps.
std::optional<LevelFloorEdge> level_find_floor_edge(const LevelRayCast& cast, Vec3 from, Vec3 dir, float maxDistance,
                                                    float stepHeight, float probe = 0.2f);

// -------------------------------------------------------------------------------------------------------- play from here --
// The height of the entity's origin over the feet of a CharacterController3D: the capsule's bottom is at
// origin + (center.y - height / 2) * scaleY, so the origin stands at -(center.y - height / 2) * scaleY above the feet.
float level_character_origin_height(float height, float centerY, float scaleY);
// The yaw (degrees, rotation about Y as Transform.rotation.y) that turns a body's forward (-z) onto the horizontal part of the
// direction; `fallback` when the direction is (nearly) vertical.
float level_yaw_for_direction(Vec3 dir, float fallback = 0.0f);

}  // namespace fa::editor
