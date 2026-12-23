// A MikuMikuDance motion (.vmd) as read from the file: keyframes of bones and morphs by name, of the camera, and the IK
// switches, at 30 frames a second, in the program's left-handed space. Tooling only.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <map>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa::mmd {

inline constexpr int kVmdFps = 30;
// The longest motion that is read: 20 minutes.
inline constexpr std::uint32_t kMaxMotionFrames = 36000;

struct VmdBoneKey {
    std::uint32_t frame = 0;
    Vec3 translation;
    Quat rotation;
    // The Bezier control points of the segment that ends at this key: x1, y1, x2, y2 (0..127) for X, Y, Z and rotation.
    std::array<std::array<std::uint8_t, 4>, 4> curve{};
};

struct VmdMorphKey {
    std::uint32_t frame = 0;
    float weight = 0.0f;
};

struct VmdCameraKey {
    std::uint32_t frame = 0;
    float distance = 0.0f;
    Vec3 center, rotation;  // rotation in radians
    // x1, x2, y1, y2 (0..127) for X, Y, Z, rotation, distance and field of view.
    std::array<std::array<std::uint8_t, 4>, 6> curve{};
    float fov = 30.0f;  // degrees
    bool perspective = true;
};

// A name as the file holds it: a fixed field that cuts a longer one.
struct VmdName {
    std::string text;
    bool cut = false;  // the field is full: the model's name may go on
    bool operator<(const VmdName& o) const { return text != o.text ? text < o.text : cut < o.cut; }
};

struct Motion {
    std::string modelName;
    std::map<VmdName, std::vector<VmdBoneKey>> bones;    // each sorted by frame, one key a frame
    std::map<VmdName, std::vector<VmdMorphKey>> morphs;  // the same
    std::vector<VmdCameraKey> camera;                    // the same
    // frame -> the IK bones it switches on or off
    std::vector<std::pair<std::uint32_t, std::vector<std::pair<VmdName, bool>>>> ik;
    std::size_t lightKeys = 0, shadowKeys = 0;
    std::size_t lateKeys = 0;  // keys past kMaxMotionFrames, left out
    std::size_t badNumbers = 0, replacedText = 0;
};

Result<Motion> read_vmd(std::span<const std::uint8_t> bytes, std::string_view file, const ImportLimits& limits);

}  // namespace fa::mmd
