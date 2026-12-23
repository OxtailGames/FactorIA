// The body model the action kinds share (groups A and B): the legs, the spine, what a clip asks of the body at an
// instant (Ctl) and `pose_body`, which puts the feet back on the ground with the two-bone solver.
#pragma once

#include <initializer_list>
#include <utility>

#include "anim3d_gen_internal.h"

namespace fa::anim3d_gen_detail {

struct Leg {
    int a = -1, b = -1, c = -1;
    bool front = false;
    bool left = false;
    float poleSign = 1.0f;
    Vec3 restFoot{};
    float len = 0.0f;
    std::string name;
};

struct Body {
    const Rig3D* rig = nullptr;
    bool quad = false, bird = false, humanoid = false;
    int root = -1, head = -1;
    std::vector<int> spine, neck, tail;
    std::vector<Leg> legs;
    float L = 0.0f;  // the average leg length, hip to ankle
    float height = 0.0f;
    Vec3 rootRest{};
    float footZ = 0.0f;
    int arm[2][3]{{-1, -1, -1}, {-1, -1, -1}};  // per side (l, r): upper, lower, hand
};

struct Ctl {
    Vec3 root{};  // the pelvis offset from rest; y is a wish the planted legs may lower
    float rootPitch = 0, rootRoll = 0;
    float rootYaw = 0;  // degrees the whole body turns about the vertical axis through the root
    float spine = 0, spineYaw = 0, spineRoll = 0;  // degrees over the whole spine chain
    float neck = 0, head = 0, tail = 0;            // degrees over the neck chain, on the head, over the tail
    bool arms = false;  // humanoid arms: elevation (0 hanging, 90 forward, 180 up), elbow, outward
    float elev[2]{}, bend[2]{}, out[2]{8.0f, 8.0f};
    float wingOpen = 0, wingFold = 0;  // 0..1 from the rest wings towards open or folded
    bool plant = true;                 // legs reach their feet targets with the solver
    bool clampRoot = true;             // the pelvis never rises above what the planted legs reach
    std::vector<Vec3> foot;            // per leg: offset of the foot target from its rest position
    std::vector<float> footYaw;        // per leg: degrees the foot turns about the vertical axis (none = faces forward)
};

inline float curve(float x, std::initializer_list<std::pair<float, float>> keys) {
    const auto* it = keys.begin();
    if (x <= it->first) return it->second;
    for (const auto* n = it + 1; n != keys.end(); ++it, ++n)
        if (x <= n->first) {
            const float s = (x - it->first) / (n->first - it->first);
            return it->second + (n->second - it->second) * smooth(s);
        }
    return (keys.end() - 1)->second;
}

// The body of a rig for `kind`; the error names the templates that can make the kind (GenKind::templates).
Result<Body> make_body(const Rig3D& rig, const char* kind);
// Poses the body from `c`; planted legs reach their foot targets with the solver.
void pose_body(const Body& b, const Ctl& c, Pose& pose);
void add_contacts(Anim3DClip& clip, const Body& b, float from, float to);
void add_event(Anim3DClip& clip, const std::string& name, float t);
void finish_clip(Anim3DClip& clip, const char* kind, const Params& p, const std::string& doc, std::string summary);

}  // namespace fa::anim3d_gen_detail
