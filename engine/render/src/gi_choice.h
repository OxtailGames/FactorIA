// Private: which per-pixel global illumination a camera draws (M126.4, SceneSettings.globalIllumination;
// docs/GLOBAL_ILLUMINATION.md, "Which wins"). Pure: the renderer asks it where it plans the post stack and the traced world.
#pragma once

#include "fa/render/graphics_preset.h"
#include "fa/scene/components.h"

namespace fa::render {

// What the machine and the camera can draw.
struct GiSupport {
    bool gather = false;  // compute shaders and written RGBA16F images (SoftRays::supported), 3D meshes and lighting
    bool screen = false;  // RGBA16F targets that blend (the screen-space GI)
};

struct GiChoice {
    // None: the other fields decide, as without the setting. Probes: no per-pixel technique of the screen's side. Screen:
    // the screen-space GI is on. Gather: the probes on the screen.
    GlobalIllumination technique = GlobalIllumination::None;
    GatherQuality quality = GatherQuality::Off;  // Gather only
};

// The chain: gather, then screen, then probes. `ssgiAllowed` is the preset's `ssgi` limit.
inline GiChoice choose_global_illumination(GlobalIllumination asked, GatherQuality cap, bool ssgiAllowed,
                                           GiSupport support) {
    GiChoice c;
    c.technique = asked;
    if (asked == GlobalIllumination::Gather) {
        if (support.gather && cap != GatherQuality::Off) {
            c.quality = cap;
            return c;
        }
        c.technique = GlobalIllumination::Screen;
    }
    if (c.technique == GlobalIllumination::Screen && !(support.screen && ssgiAllowed))
        c.technique = GlobalIllumination::Probes;
    return c;
}

}  // namespace fa::render
