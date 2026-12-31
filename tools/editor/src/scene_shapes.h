#pragma once

// What the `draw(ctx)` of a tools/scene file returns (project_scene.h): the list read into world-space geometry, and that
// geometry painted on the scene view. The editor keeps the world points and projects them itself, so a camera that moves
// never asks the file again.

#include <array>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/toolui/theme.h"
#include "scene_world_layer.h"

namespace fa::editor {

class SceneOverlay;

// What one file may draw, and all the files of one view together. What does not fit is left out and the hint says so.
inline constexpr int kSceneShapesPerFile = 2000;
inline constexpr int kScenePointsPerFile = 20000;
inline constexpr int kSceneShapesPerFrame = 4000;
inline constexpr int kScenePointsPerFrame = 40000;
inline constexpr int kSceneLabelsPerFrame = 200;  // texts and icons
inline constexpr int kSceneHandlesPerFrame = 200;
inline constexpr std::size_t kSceneTextBytes = 200;  // of one text; the rest is cut

// How much of the frame's limits is left.
struct SceneShapeBudget {
    int shapes = kSceneShapesPerFrame;
    int points = kScenePointsPerFrame;
    int labels = kSceneLabelsPerFrame;
    int handles = kSceneHandlesPerFrame;
};

// A colour of the theme (read when painting, so a change of theme needs nothing) or a fixed one.
struct SceneColor {
    bool themed = true;
    toolui::ColorRole role = toolui::ColorRole::Text;
    Color fixed;
    float alpha = 1.0f;  // over the colour's own: the areas are see-through
    Color in(const toolui::Theme& theme) const;
};

struct SceneLine {
    std::uint32_t first = 0, count = 0;  // of SceneDrawing::points
    bool closed = false;
    float width = 1.0f;
    SceneColor color;
};
struct SceneFill {
    std::uint32_t first = 0, count = 0;  // a convex area
    SceneColor color;
};
struct SceneLabel {
    Vec3 at;
    SceneColor color;
    std::string text;
    int icon = -1;  // toolui::Icon, or -1: a text
    float size = 0.0f;
};

enum class HandleMove : std::uint8_t { Axis, Plane, Screen };
enum class HandleLook : std::uint8_t { Dot, Square, Diamond, Arrow };

struct SceneHandle {
    std::string id;      // as the file named it (with its entity, unique in the file)
    std::string on;      // the handler of `on`
    std::string entity;  // whose space `at` was written in ("": the world)
    Vec3 at;             // world
    HandleMove move = HandleMove::Screen;
    Vec3 axis{0, 1, 0};  // world, unit: the line of Axis, the normal of Plane
    HandleLook look = HandleLook::Dot;
    SceneColor color;
    bool surface = false;  // the drag lands on the meshes under the pointer
};

struct SceneDrawing {
    std::vector<Vec3> points;
    std::vector<SceneLine> lines;
    std::vector<SceneFill> fills;
    std::vector<SceneLabel> labels;
    std::vector<SceneHandle> handles;
    int shapes = 0;
    int leftOut = 0;  // shapes a limit kept out
};

// Where a shape's numbers are: the entity of `of` (or `primary`), or the world.
struct SceneSpace {
    std::string primary;                                           // "": no entity, so everything is in world space
    std::function<std::optional<Mat4>(const std::string&)> world;  // an entity's world matrix, nullopt: no such entity
    bool flat = false;  // the view is 2D: shapes lie in XY unless they say otherwise
};

// Reads the list `draw(ctx)` returned into `out`. Returns what is wrong ("draw(ctx)[3].radius: ..."), or "". A wrong
// shape keeps nothing of the list.
std::string resolve_scene_shapes(const Json& list, const SceneSpace& space, SceneShapeBudget& frame, SceneDrawing& out);

// The lines, areas, texts and icons of a drawing, seen by `camera` (design points).
void paint_scene_drawing(const SceneDrawing& drawing, const SceneProjector& camera, const toolui::Theme& theme,
                         SceneOverlay& into);

// Where a world point lands, nullopt behind the camera.
std::optional<Vec2> scene_on_screen(const SceneProjector& camera, Vec3 at);

// A handle at `at` (design points); `along`: the direction of its arrow on screen.
void paint_scene_handle(SceneOverlay& into, const toolui::Theme& theme, const SceneHandle& handle, Vec2 at, Vec2 along,
                        bool hot);

}  // namespace fa::editor
