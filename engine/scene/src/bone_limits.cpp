// The joint limits and mass share of each bone role, the frame of a joint, and the roles other programs' bone names
// stand for (fa/scene/bone_limits.h).
#include "fa/scene/bone_limits.h"

#include <algorithm>
#include <cctype>
#include <cmath>

#include "rig_templates.h"

namespace fa {

Creature creature_of(std::string_view rigTemplate) {
    if (rigTemplate == "humanoid") return Creature::Humanoid;
    if (rigTemplate == "quadruped") return Creature::Quadruped;
    if (rigTemplate == "bird") return Creature::Bird;
    if (rigTemplate == "tail" || rigTemplate == "chain") return Creature::Chain;
    return Creature::Generic;
}

namespace {

constexpr Vec3 kFront{0, 0, 1}, kBack{0, 0, -1}, kHigh{0, 1, 0};

BoneLimits ball(float swing, float swing2, float twist, float share, Vec3 flexTo = kFront) {
    BoneLimits l;
    l.known = true;
    l.swing = swing;
    l.swing2 = swing2;
    l.twist = twist;
    l.massShare = share;
    l.flexTo = flexTo;
    return l;
}

BoneLimits hinge(float flexion, float share, Vec3 flexTo) {
    BoneLimits l = ball(0, 0, 0, share, flexTo);
    l.hinge = true;
    l.flexion = flexion;
    return l;
}

BoneLimits merged(float swing, float share, Vec3 flexTo = kFront) {
    BoneLimits l = ball(swing, swing, 10, share, flexTo);
    l.body = false;
    return l;
}

}  // namespace

BoneLimits bone_limits(Creature creature, std::string_view role) {
    // Animals walk on the hand and the hock: those bend one way, like a knee.
    const bool animal = creature == Creature::Quadruped || creature == Creature::Bird;
    // Mass shares are those of a person (the trunk about half); the bodies made are scaled to add up to the whole.
    if (role == "root") return ball(20, 20, 15, 0.142f);
    if (role == "spine") return ball(20, 15, 15, 0.355f);
    if (role == "neck") return ball(35, 30, 35, 0.012f);
    if (role == "head") return ball(35, 30, 45, 0.069f);
    if (role == "clavicle") return merged(20, 0.02f);
    // A person's shoulder and hip turn about a pose that is neither arm out nor arm down: the models are drawn either way.
    auto from_neutral = [&](BoneLimits l, Vec3 neutral) {
        if (creature == Creature::Humanoid || creature == Creature::Generic) l.neutral = neutral;
        return l;
    };
    if (role == "arm_upper") return from_neutral(ball(80, 80, 60, 0.028f), {0.6f, -0.6f, 0.5f});  // down, out, ahead
    if (role == "arm_lower") return hinge(145, 0.016f, kFront);
    if (role == "hand") return animal ? hinge(90, 0.006f, kBack) : ball(60, 30, 20, 0.006f);
    if (role == "thigh") return from_neutral(ball(70, 35, 30, 0.1f), {0.0f, -0.866f, 0.5f});  // 30 degrees ahead
    if (role == "shin") return hinge(140, 0.0465f, kBack);
    if (role == "foot") return animal ? hinge(100, 0.0145f, kFront) : ball(30, 15, 10, 0.0145f, kHigh);
    if (role == "toe") return merged(30, 0.002f, kHigh);
    if (role == "tail") return ball(30, 30, 10, 0.03f, kHigh);
    if (role == "chain") {
        const bool whole = creature == Creature::Chain;
        BoneLimits l = ball(30, 30, 15, whole ? 1.0f : 0.02f);
        l.body = whole;
        return l;
    }
    BoneLimits l = ball(30, 30, 20, 0.02f);
    l.known = false;
    return l;
}

JointFrame joint_frame(const BoneLimits& limits, Vec3 bone, Vec3 parent, Vec3 flexTo, Vec3 up, Vec3 side) {
    const Vec3 u = length(bone) > 1e-9f ? normalize(bone) : Vec3{0, 1, 0};
    auto across = [&](Vec3 d) { return d - u * dot(d, u); };
    Vec3 toward = across(normalize(flexTo));
    if (length(toward) < 0.31f) toward = across(normalize(up));  // the flexion direction runs along the bone
    if (length(toward) < 0.31f) toward = across(normalize(side));
    if (length(toward) < 1e-4f) toward = across(std::fabs(u.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0});

    JointFrame f;
    f.y = u;
    f.x = normalize(cross(u, normalize(toward)));  // turning about +x takes +y toward the flexion side
    float bend = 0.0f;
    if (limits.hinge && length(parent) > 1e-9f) {
        const Vec3 pu = normalize(parent);
        const Vec3 normal = cross(pu, u);
        const float angle = degrees(det::atan2(length(normal), dot(pu, u)));
        if (angle > 15.0f && length(normal) > 1e-4f) {
            f.x = normalize(normal);  // the limb shows how it bends: go on that way
            bend = angle;
        } else {
            bend = degrees(det::atan2(dot(normal, f.x), dot(pu, u)));
        }
    }
    f.z = normalize(cross(f.x, f.y));
    if (limits.hinge) {
        const float bent = std::max(bend, 0.0f);
        f.lower = bent > 0.0f ? -bent : 0.0f;  // back to straight, never past it
        f.upper = std::max(limits.flexion - bent, 10.0f);
    }
    return f;
}

// A run of capitals is one word ("DEF-thigh.L" is "def", "thigh", "l"), and its last one starts the next when a small
// letter follows ("LArm" is "l", "arm"): rig_detail::name_tokens alone splits at every capital.
static std::string joined_capitals(std::string_view name) {
    std::string out(name);
    auto upper = [&](std::size_t i) { return std::isupper(static_cast<unsigned char>(name[i])) != 0; };
    for (std::size_t i = 1; i < name.size(); ++i) {
        const bool starts = i + 1 < name.size() && std::islower(static_cast<unsigned char>(name[i + 1])) != 0;
        if (upper(i) && upper(i - 1) && !starts) out[i] = char(std::tolower(static_cast<unsigned char>(name[i])));
    }
    return out;
}

NamedBone bone_from_name(std::string_view name) {
    char side = 0;
    const std::vector<std::string> words = rig_detail::name_tokens(joined_capitals(name), &side);
    NamedBone out;
    if (side) out.side = std::string(1, side);

    static constexpr std::string_view kPrefixes[] = {"mixamorig", "bip",        "def",  "org",     "j",  "c",
                                                     "b",         "m",          "x",    "rig",     "sk", "jnt",
                                                     "joint",     "valvebiped", "bone", "armature"};
    static constexpr std::string_view kHelpers[] = {
        "twist",  "roll",   "ik",     "pole",  "helper",  "end",   "nub",   "top",    "finger", "thumb",
        "index",  "middle", "ring",   "pinky", "little",  "eye",   "jaw",   "tongue", "brow",   "lid",
        "lip",    "cheek",  "nose",   "ear",   "hair",    "teeth", "tooth", "breast", "weapon", "socket",
        "attach", "prop",   "target", "ctrl",  "control", "sec",   "dummy"};
    std::string joined;
    for (const std::string& w : words) {
        if (std::ranges::find(kHelpers, std::string_view(w)) != std::end(kHelpers)) {
            out.helper = true;
            return out;
        }
        if (std::ranges::find(kPrefixes, std::string_view(w)) == std::end(kPrefixes)) joined += w;
    }

    struct Word {
        std::string_view text, role;
        bool limb;  // needs a side
    };
    static constexpr Word kWords[] = {{"hip", "root", false},
                                      {"pelvi", "root", false},  // "pelvis", without what reads as a plural
                                      {"spinebase", "root", false},
                                      {"spinemid", "spine", false},
                                      {"spineshoulder", "spine", false},
                                      {"spine", "spine", false},
                                      {"chest", "spine", false},
                                      {"upperchest", "spine", false},
                                      {"abdomen", "spine", false},
                                      {"waist", "spine", false},
                                      {"torso", "spine", false},
                                      {"neck", "neck", false},
                                      {"head", "head", false},
                                      {"tail", "tail", false},
                                      {"clavicle", "clavicle", true},
                                      {"shoulder", "clavicle", true},
                                      {"collar", "clavicle", true},
                                      {"collarbone", "clavicle", true},
                                      {"upperarm", "arm_upper", true},
                                      {"uparm", "arm_upper", true},
                                      {"arm", "arm_upper", true},
                                      {"bicep", "arm_upper", true},
                                      {"forearm", "arm_lower", true},
                                      {"lowerarm", "arm_lower", true},
                                      {"elbow", "arm_lower", true},
                                      {"hand", "hand", true},
                                      {"wrist", "hand", true},
                                      {"thigh", "thigh", true},
                                      {"upleg", "thigh", true},
                                      {"upperleg", "thigh", true},
                                      {"shin", "shin", true},
                                      {"calf", "shin", true},
                                      {"lowerleg", "shin", true},
                                      {"leg", "shin", true},
                                      {"knee", "shin", true},
                                      {"foot", "foot", true},
                                      {"ankle", "foot", true},
                                      {"toe", "toe", true},
                                      {"toebase", "toe", true},
                                      {"ball", "toe", true}};
    for (const Word& w : kWords) {
        if (joined != w.text) continue;
        if (w.limb && !side) break;
        out.role = std::string(w.role);
        out.word = joined;
        if (joined == "hip" && side) out.role = "thigh";  // "L_Hip" is the joint the thigh turns at
        // There is one pelvis: a bone of it with a side ("DEF-pelvis.L") only deforms one half, beside the real one.
        if (out.role == "root" && side) {
            out.role.clear();
            out.helper = true;
        }
        break;
    }
    return out;
}

}  // namespace fa
