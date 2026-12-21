// The runtime state of one LevelGeometry component (M113). 113.0 declares only the type the component's runtime slot points at, so
// the component struct (components.h) is complete; the live system (engine/runtime/src/level_geometry_system.cpp) keeps the built columns in its own cache, LevelGeometryCache, like
// SplineMesh, so this slot stays small.
#pragma once

#include <string>

namespace fa {

struct LevelRuntime {
    std::string loadedDocument;  // the `document` path this state was built from ("" = nothing yet)
};

}  // namespace fa
