#include "fa/scene/anim3d_poses.h"

namespace fa {

Json named_pose_catalog() { return Json::array(); }

Result<std::vector<Anim3DPoseKey>> named_pose_keys(const Rig3D&, std::string_view pose, const PoseOptions&) {
    return make_error("named poses are not built yet: cannot make pose '" + std::string(pose) + "'",
                      "Key the bones by hand with anim3d.set_keys until named poses exist.");
}

}  // namespace fa
