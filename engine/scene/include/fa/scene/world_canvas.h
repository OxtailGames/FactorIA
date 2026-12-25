// UI in the world: a WorldCanvas puts the widgets below its entity on a rectangle of the world (flat, or bent around a
// vertical axis). The widgets are ordinary ones: they are laid out in the pixels of the canvas as screen UI is in the
// pixels of the screen (anchor, pivot, Panel layout, ScrollList, ui.scale), and this file is the geometry between the
// two: canvas pixels <-> world points, rays and finger tips. Docs: docs/UI_WORLD.md.
#pragma once

#include <optional>

#include "fa/core/math.h"
#include "fa/scene/world.h"

namespace fa {

class TypeRegistry;

struct WorldCanvas {
    Vec2 size{0.8f, 0.6f};          // metres
    float pixelsPerMetre = 1000.0f;  // 1000: a UI pixel is a millimetre
    float curve = 0.0f;              // radius in metres of the vertical cylinder it is bent on; 0 = flat
    bool doubleSided = false;
    bool onTop = false;  // drawn over the scene instead of hidden by it
    bool lit = false;
    bool interactable = true;  // false: a display only, pointers and grabs go through it
    float pokeDepth = 0.004f;    // a finger tip presses when it gets this far past the surface
    float pokeRelease = 0.012f;  // and lets go when it comes back this far in front of it
};

void register_world_canvas_components(TypeRegistry& registry);

constexpr int kMaxCanvasSide = 4096;                       // pixels per side
constexpr long long kMaxCanvasPixels = 16LL * 1024 * 1024;  // all the canvases of a scene together

// The canvas `e` is laid out on: the nearest WorldCanvas ABOVE it (never its own), or none. Free when the world has no
// canvas at all.
Entity canvas_of(const World& w, Entity e);

// Pixels of the canvas image: size * pixelsPerMetre, rounded, each side in [1, kMaxCanvasSide].
Vec2 canvas_pixels(const WorldCanvas& c);
// The radius used: 0 = flat; never so tight that the two ends would meet.
float canvas_curve_radius(const WorldCanvas& c);

// Canvas pixel (x right, y down, from the top-left corner) -> the point of the surface in the entity's local space
// (x right, y up, the front faces +Z), and the unit normal of the front there.
Vec3 canvas_local_point(const WorldCanvas& c, Vec2 px);
Vec3 canvas_local_normal(const WorldCanvas& c, Vec2 px);
// The same point in the world; nullopt when `canvas` has no WorldCanvas.
std::optional<Vec3> canvas_world_point(const World& w, Entity canvas, Vec2 px);

struct CanvasHit {
    Vec2 px;               // canvas pixels
    float distance = 0.0f;  // world units along the ray
    bool front = true;      // false: the ray met the back of a doubleSided canvas
};
// Where the ray (origin, unit direction) meets the canvas, up to maxDistance. A canvas that is not doubleSided has no
// back: the ray goes through it.
std::optional<CanvasHit> canvas_raycast(const World& w, Entity canvas, Vec3 origin, Vec3 direction,
                                        float maxDistance);

struct CanvasProbe {
    Vec2 px;              // canvas pixels of the nearest point of the surface
    float front = 0.0f;   // world units in front of the surface; negative = behind it
    bool inside = false;  // over the rectangle
};
// Where a point is relative to the surface (a finger tip).
std::optional<CanvasProbe> canvas_probe(const World& w, Entity canvas, Vec3 point);

// How far a ray goes before an active canvas takes it (maxDistance when none does): what stands further is behind a
// panel, so a pointing hand does not take it.
float canvas_ray_limit(const World& w, Vec3 origin, Vec3 unitDir, float maxDistance);

// How tall one canvas pixel appears on screen, in screen pixels, at `distance` metres with a vertical field of view of
// `fovDegrees` and a viewport `viewportHeight` pixels tall; and the mip level a trilinear sampler picks for it (0 = the
// full picture, never negative).
float canvas_texel_size(float pixelsPerMetre, float distance, float fovDegrees, float viewportHeight);
float canvas_mip_level(float pixelsPerMetre, float distance, float fovDegrees, float viewportHeight);

}  // namespace fa
