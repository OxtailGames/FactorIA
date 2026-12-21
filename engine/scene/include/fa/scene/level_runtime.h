// The runtime state of one LevelGeometry component (M113). 113.0 declares only the type the component's runtime slot points at, so
// the component struct (components.h) is complete; 113.1b fills it with the loaded document, the built cells (render mesh, collider and
// occluder ids per cell) and the jobs in flight, and writes the system that keeps it (engine/runtime/src/level_geometry_system.cpp).
#pragma once

#include <string>

namespace fa {

struct LevelRuntime {
    std::string loadedDocument;  // the `document` path this state was built from ("" = nothing yet)
};

}  // namespace fa
