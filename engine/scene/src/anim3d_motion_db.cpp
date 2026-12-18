#include "fa/scene/anim3d_motion_db.h"

namespace fa {

// The bodies below are the stubs of M115 package P0; the motion database package (M115.4) replaces them.

Result<MotionDb> build_motion_db(const SkeletonAsset&, const std::vector<MotionDbSource>&, const MotionDbOptions&) {
    return make_error("build_motion_db: not implemented yet (M115.4)",
                      "the motion database builder arrives with the `anim3d.motion_db` command");
}

Json motion_db_to_json(const MotionDb&) { return Json(); }

Result<MotionDb> motion_db_from_json(const Json&, std::string_view file) {
    return make_error("motion_db_from_json: not implemented yet (M115.4) for '" + std::string(file) + "'",
                      "the motion database reader arrives with the `anim3d.motion_db` command");
}

std::vector<MotionDbHole> find_motion_db_holes(const MotionDb&) { return {}; }

}  // namespace fa
