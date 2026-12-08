#include "fa/scene/anim3d_clean.h"

namespace fa {

Result<CleanResult> clean_anim3d(const Anim3DClip&, const Rig3D&, const CleanOptions&) {
    return make_error("cleaning clips is not built yet",
                      "Edit the keys by hand with anim3d.set_keys and anim3d.remove_keys until it exists.");
}

FootSkateReport foot_skate(const Anim3DClip&, const Rig3D&) { return {}; }

}  // namespace fa
