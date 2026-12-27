// What the simulated runtime knows of controllers, hands and eyes (fake_input.inl).
#pragma once

#include <array>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "fa/platform/openxr_input.h"

namespace fa_xr_fake {

struct FakePose {
    float position[3] = {0, 0, 0};
    float yaw = 0;  // degrees around +Y
    float velocity[3] = {0, 0, 0};
    int flags = 0;  // 0 lost, 1 valid but not tracked, 2 tracked
};

struct FakeAction {
    std::string name;
    fa::openxr::XrActionType type = fa::openxr::XR_ACTION_TYPE_BOOLEAN_INPUT;
    std::set<fa::openxr::XrPath> subactions;
    std::uint64_t set = 0;
};

struct InputState {
    std::vector<std::string> paths;  // XrPath = index + 1
    std::map<std::uint64_t, FakeAction> actions;
    // Per profile: the actions and the paths they were suggested for.
    std::map<std::string, std::vector<std::pair<std::uint64_t, std::string>>> suggested;
    std::uint64_t attachedSet = 0;
    bool attached = false, synced = false;
    std::array<std::string, 2> profile;                                 // bound to each hand; "" none
    std::array<std::map<std::string, std::array<float, 2>>, 2> values;  // by component ("/input/trigger/value")
    std::array<FakePose, 3> poses;                                      // left hand, right hand, gaze
    std::array<std::vector<float>, 2> joints;                           // 26 x 3; empty: the hand is not seen
    std::string haptics;
};

}  // namespace fa_xr_fake
