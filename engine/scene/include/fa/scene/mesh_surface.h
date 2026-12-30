// GPU-free mesh surface: the triangles of a built-in primitive or a .gltf/.glb model WITH their texture coordinates, and a
// ray test that answers where on the texture a ray lands. The pointer reaches a render target through it (a MeshRenderer
// whose texture is "target:<name>" shows that camera's picture; the point under the mouse is a UV, so a pixel of the
// picture). The vertices and UVs are the ones the renderer draws (fa_render assets.cpp), which a test keeps true.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

struct MeshSurface {
    std::vector<Vec3> positions;
    std::vector<Vec2> uvs;               // one per position (texcoord 0; (0, 0) for a model without any)
    std::vector<std::uint32_t> indices;  // three per triangle, indexing `positions`
    // The box of `positions`, filled for a primitive and a model file (a procedural mesh has it in MeshStore::Entry::data).
    Vec3 bmin{}, bmax{};
    // The box of each run of kRayRunTriangles triangles in `indices` order, so that a ray passes over the runs it misses
    // (build_ray_runs). Empty: every triangle is tested. Only worth it where neighbours in the list lie together.
    std::vector<std::pair<Vec3, Vec3>> runs;
};

inline constexpr std::size_t kRayRunTriangles = 64;
// Fills `surface.runs` from its triangles (again after they change). The hits of raycast_surface are the same either way.
void build_ray_runs(MeshSurface& surface);

// The surface of `mesh`: a primitive name ("cube", "sphere", "plane", "cylinder", "capsule", "cone", "quad") or a
// project-relative .gltf/.glb path (every mesh node, node transforms applied, triangle primitives only).
// Cached by name for the rest of the process, together with the limits the model was read under: asked again under other
// limits it is read again (so a model refused under low limits loads once they are raised, and one over the lowered limits is
// refused, also when it loaded before); under the same limits it stays cached even if the file changes, until
// forget_mesh_surface (the engine calls it when hot reload sees the file change, and Engine::reload_assets). A failed or
// refused load is not cached, so the next call reads it again. The cache has no lock: call from the main thread.
// Errors name the mesh and say what to use instead. A model over `limits` (the project's importLimits) is refused with
// the teaching message of check_import_limit.
Result<std::shared_ptr<const MeshSurface>> load_mesh_surface(const std::string& mesh, const ImportLimits& limits = {});

// Drops what load_mesh_surface remembers under this name (the file was written again), so the next call reads it.
void forget_mesh_surface(const std::string& mesh);

class MeshStore;
// The same for a mesh of a World: a procedural id ("mesh:N") is read from `store` (MeshStore::surface: the current triangles and uvs,
// rebuilt only after a mesh.update), anything else goes through load_mesh_surface(mesh). The pointer through a render target calls this
// every frame, so a page that bends every frame is hit-tested against the shape it is drawn with.
Result<std::shared_ptr<const MeshSurface>> load_mesh_surface(MeshStore& store, const std::string& mesh,
                                                             const ImportLimits& limits = {});

// Where a ray meets a surface.
struct SurfaceHit {
    float distance = 0.0f;       // along the ray, in the units of `dir` (world units when `dir` is normalized)
    Vec2 uv;                     // the texture coordinate at the hit
    std::uint32_t triangle = 0;  // index of the first of its three indices, divided by 3
};

// The nearest hit of the ray (`origin`, `dir` in world space) with the surface drawn with `model` (mesh space -> world).
// Both sides of a triangle count: a screen seen from behind still answers (mirrored, like it is drawn).
std::optional<SurfaceHit> raycast_surface(const MeshSurface& surface, const Mat4& model, Vec3 origin, Vec3 dir);

// The texture coordinate where the ray meets the PLANE of one triangle, which may lie outside the triangle (the
// coordinates are extended linearly). Used to keep a drag going while the pointer leaves the mesh. nullopt when the ray
// is parallel to the plane or the triangle has no area.
std::optional<Vec2> surface_uv_on_plane(const MeshSurface& surface, const Mat4& model, std::uint32_t triangle,
                                        Vec3 origin, Vec3 dir);

// The inverse of raycast_surface: the points of the surface drawn with `model` whose texture coordinate is `uv`, in world space. One
// per triangle that covers `uv` (a mesh that lays the picture out twice, or a cylinder's seam, answers more than one), at most `max`.
// Empty when no triangle covers it. This is how a tool aims the mouse at a place of the picture (game.click on a widget of a page).
struct SurfacePoint {
    Vec3 world;
    std::uint32_t triangle = 0;
};
std::vector<SurfacePoint> surface_points_at_uv(const MeshSurface& surface, const Mat4& model, Vec2 uv,
                                               std::size_t max = 8);

}  // namespace fa
