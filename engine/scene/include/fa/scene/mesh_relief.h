// The surface a displacement map makes (fa/scene/mesh_displacement.h), for the work done on it on the CPU: picking, the
// pointer through a render target, the probe bake and HLOD stand-ins. It is the cut of the pair within the file's error,
// read from the pair's cluster file when that is current and made here otherwise, and kept in memory (up to a total of
// triangles, the least recently asked for leaving first). Every function answers null for a MeshRenderer that draws its
// mesh flat: no map, a material with vertex(), or a pair that cannot be made (one warning says why). Main thread.
#pragma once

#include <memory>

namespace fa {

class World;
struct MeshRenderer;
struct MeshSurface;
struct MeshGeometry;

namespace clusters {
struct Source;
}

namespace displacement {

std::shared_ptr<const clusters::Source> relief_source(const World& world, const MeshRenderer& renderer);
std::shared_ptr<const MeshSurface> relief_surface(const World& world, const MeshRenderer& renderer);
std::shared_ptr<const MeshGeometry> relief_geometry(const World& world, const MeshRenderer& renderer);

}  // namespace displacement
}  // namespace fa
