#include "fa/scene/motion_match.h"

namespace fa {

// The bodies below are the stubs of M115 package P0; the motion matching package (M115.5) replaces them.

MotionMatch motion_match_search(const MotionDb&, const MotionFeature&, const MotionWeights&, std::optional<int>) {
    return {};
}

void update_motion_matchers(World&, float) {}

}  // namespace fa
