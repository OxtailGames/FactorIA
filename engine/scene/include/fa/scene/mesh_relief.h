// The surface a displacement map makes (fa/scene/mesh_displacement.h), for the work done on it on the CPU: picking, the
// pointer through a render target, the probe bake and HLOD stand-ins. It is the cut of the pair within the file's error,
// read from the pair's cluster file when that is current and made the same way in memory otherwise (so it is the same
// with and without a cache), and kept in memory (up to a total of triangles, the least recently asked for leaving
// first). Every function answers null for a MeshRenderer that draws its mesh flat: no map, a material with vertex(), or
// a pair that cannot be made (one warning says why). Main thread.
#pragma once

#include <cstdint>
#include <memory>
#include <optional>

#include "fa/scene/mesh_cluster_file.h"

namespace fa {

class World;
struct MeshRenderer;
struct MeshSurface;
struct MeshGeometry;

namespace displacement {

// What a world asked for with Wait::Later and is being made (mesh_relief.cpp); its World holds it.
struct ReliefQueue;

// What a call does when the answer is not made yet.
enum class Wait {
    Block,  // makes it now, on this thread: a determinate answer (tools, commands, replays, headless runs)
    Later,  // answers null ("flat for now") and has a job make it: for the main thread of a game being played
};

std::shared_ptr<const clusters::Source> relief_source(World& world, const MeshRenderer& renderer, Wait wait);
std::shared_ptr<const MeshSurface> relief_surface(World& world, const MeshRenderer& renderer, Wait wait);
std::shared_ptr<const MeshGeometry> relief_geometry(World& world, const MeshRenderer& renderer, Wait wait);
// What the surface is made from, as a hash: the settings, the mesh, the picture and the triangle limit, never the
// triangles (in a package without them, what its file says). Nullopt for a flat mesh and, with Later, while unknown.
std::optional<clusters::Key> relief_key(World& world, const MeshRenderer& renderer, Wait wait);

// Takes what a job of this world finished and starts the next (one at a time). True while something asked with Later
// has not arrived. What was asked for before a scene or a project change is dropped.
bool reliefs_pending(World& world);
// The engine calls it once a frame: the triangles kept for every world have a budget, and what was asked for in this
// frame or the one before is never dropped to make room.
void next_relief_frame();
// For tests: the budget of triangles kept (0 = the default); returns the one before.
std::uint64_t set_relief_budget(std::uint64_t triangles);
// How many answers of this world so far were "flat for now".
std::uint64_t reliefs_missed(const World& world);
// Cancels the job of this world and forgets what waits (the engine, before it waits for its jobs).
void cancel_reliefs(World& world);

}  // namespace displacement
}  // namespace fa
