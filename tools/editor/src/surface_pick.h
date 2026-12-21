// Where a ray meets the MESHES of the scene, with the surface's normal (M113, package 2c): the point under the mouse for the Level
// guides and for "Play from here". The triangles are the ones the renderer draws (fa/scene/mesh_surface.h), so the point lies on what
// the user sees, a built level included (its cells are mesh entities under the LevelGeometry entity). World space throughout.
//
// A scene is collected ONCE (a frame, a click) and then cast against as often as needed: the world matrices and the surfaces are
// looked up at collection. Meshes that are not procedural (a primitive, a .glb) are read through load_mesh_surface, which is cached
// for the process; call from the main thread only.
#pragma once

#include <memory>
#include <optional>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/scene/mesh_surface.h"
#include "fa/scene/world.h"

namespace fa::editor {

struct SurfaceItem {
    Mat4 model, inverse;
    std::shared_ptr<const MeshSurface> surface;
    Vec3 lo{0, 0, 0}, hi{0, 0, 0};  // the bounds of the surface in its own space
    Entity entity = kNullEntity;
};

struct SurfaceScene {
    std::vector<SurfaceItem> items;
    bool skipped =
        false;  // a mesh could not be loaded (a broken or missing file): it is not in `items`, a later collect may succeed
    bool truncated = false;  // more meshes than `maxItems` were there: the ones past the cap are not in `items`
};

// The meshes of `root` and everything below it (the whole scene when `root` is null) that are active in the hierarchy, in scene
// order, at most `maxItems` (`truncated` says the cap left some out). The built cells of a LevelGeometry are always included (they are the engine's own entities, flagged
// streamedProxy); any other streamedProxy entity is the streamer's low detail copy and is left out.
SurfaceScene collect_surface_scene(World& world, Entity root, std::size_t maxItems = 4096);

struct ScenePick {
    Vec3 point{0, 0, 0};
    Vec3 normal{0, 1, 0};  // unit, turned to face the ray
    float t = 0.0f;        // along the ray, in the units of `dir`
    Entity entity = kNullEntity;
};

// The nearest surface the ray (`dir` need not be unit length) meets, or nullopt.
std::optional<ScenePick> cast_surface_scene(const SurfaceScene& scene, Vec3 origin, Vec3 dir);

}  // namespace fa::editor
