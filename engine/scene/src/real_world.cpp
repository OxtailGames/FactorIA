#include "fa/scene/real_world.h"

#include "fa/core/reflect.h"

namespace fa {

void register_real_world_components(TypeRegistry& r) {
    r.add<RealSurface>(
         "RealSurface",
         "Shows the real world where this entity's mesh is, for a headset that can see through (or xr.simulate): the "
         "mesh of its MeshRenderer is used as a shape only, its material is not seen. What is in front of it is drawn "
         "as usual and what is behind it is hidden, so it is a window out of a virtual room (show hole), or stands for "
         "a "
         "real table that hides what goes under it. show shadows lets the real floor through and darkens it where the "
         "scene's directional light is blocked. While nothing can see through, the mesh draws as usual. Set "
         "MeshRenderer.castShadows false on a surface that stands for a real one. docs/XR_MIXED_REALITY.md.",
         "XR")
        .enum_field("show", &RealSurface::show, {"hole", "shadows"},
                    "hole: the real world, as it is. shadows: the real world, darkened where virtual things cast a "
                    "shadow on this surface (needs a directional light with castShadows).")
        .field("shadowStrength", &RealSurface::shadowStrength,
               "show shadows: how dark a full shadow makes the real world, 0 (nothing) to 1 (black).")
        .range(0, 1);
}

}  // namespace fa
