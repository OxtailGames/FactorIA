// Named poses (anim3d_poses.h): head_down, arms_up, crouch, wings_open... Each pose is made on a copy of the rig's rest pose from the
// rig's own proportions (leg length, bone directions), so it reads right on any fitted rig; the keys are the rotation (and for a
// crouch, the root's translation) of the bones the pose touches. Only + - * / and fa::det trigonometry: the same call gives the same
// keys everywhere. Model axes: +y up, +z forward, +x the character's left; a positive pitch tips the top of a bone forward.
// Strength: 0 is the rest pose and 1 the pose in full; up to 1.5 the poses made of angles (head, lean, jaw, tail, crouch) go on
// growing, but the arm and wing poses point a bone at a direction and blend from its rest direction to that one, so they reach it
// at 1 and stay there above (`arm_to`, `wings`: the weight is clamped to 1).
#include "fa/scene/anim3d_poses.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "anim3d_gen_internal.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

using namespace anim3d_gen_detail;

struct Ctx {
    const Rig3D& rig;
    Pose pose;
    PoseFrame frame;
    std::set<int> touched;
    std::set<int> moved;  // nodes whose translation changes
    float k = 1.0f;       // the pose's strength
    int side = 0;         // 0 = the left, 1 = the right (the one-sided poses)
    explicit Ctx(const Rig3D& r) : rig(r), pose(r.rest), frame(pose_frame(*r.skeleton, r.rest)) {}
    void rot(int node, Vec3 euler) {
        set_euler(pose, node, euler);
        touched.insert(node);
    }
    void refresh() { refresh_frame(*rig.skeleton, pose, frame); }
};

struct PoseDef {
    const char* name;
    const char* doc;
    std::vector<std::string> templates;  // empty = any rig with the bones the pose needs
    bool sided;
    // What the pose needs and the rig lacks, as text; "" when it can be made.
    std::string (*problem)(const Rig3D&);
    void (*build)(Ctx&);
};

const std::vector<std::string> kHumanoid = {"humanoid"};
const std::vector<std::string> kLegged = {"humanoid", "quadruped", "bird"};
const std::vector<std::string> kBird = {"bird"};
const std::vector<std::string> kQuad = {"quadruped"};

int jaw_of(const Rig3D& rig) {
    const int j = rig.find_role("jaw", 0, "");
    return j >= 0 ? j : rig.find("jaw");
}
int head_of(const Rig3D& rig) { return rig.find_role("head", 0, ""); }

std::string need_head(const Rig3D& rig) {
    return head_of(rig) < 0 && rig.chain("neck", "").empty() ? "a head or neck bone" : "";
}
std::string need_spine(const Rig3D& rig) { return rig.chain("spine").empty() ? "a spine bone" : ""; }
std::string need_tail(const Rig3D& rig) { return rig.chain("tail").empty() ? "a tail bone" : ""; }
std::string need_jaw(const Rig3D& rig) { return jaw_of(rig) < 0 ? "a jaw bone (a joint named jaw)" : ""; }
std::string need_arms(const Rig3D& rig) {
    for (const char* side : {"l", "r"})
        if (first_of(rig, "arm_upper", side) < 0) return std::string("arm_upper_") + side + " (and arm_lower)";
    return "";
}
std::string need_legs(const Rig3D& rig) {
    if (rig.find_role("root", 0, "") < 0) return "a root bone";
    int legs = 0;
    for (const char* side : {"l", "r"})
        if (first_of(rig, "thigh", side) >= 0 && first_of(rig, "shin", side) >= 0 && first_of(rig, "foot", side) >= 0)
            ++legs;
    return legs < 2 ? "two legs (thigh, shin and foot on each side)" : "";
}
std::string no_problem(const Rig3D&) { return ""; }

// Spreads `degrees` of pitch (and yaw) over a chain.
void bend(Ctx& c, const std::vector<int>& chain, float degrees, float yaw = 0.0f) {
    if (chain.empty()) return;
    const float n = float(chain.size());
    for (int node : chain) c.rot(node, {degrees / n, yaw / n, 0.0f});
}

void head_tilt(Ctx& c, float pitch, float yaw) {
    const std::vector<int> neck = c.rig.chain("neck", "");
    const int head = head_of(c.rig);
    if (neck.empty() || head < 0) {
        const int only = head >= 0 ? head : neck.front();
        c.rot(only, {pitch, yaw, 0.0f});
        return;
    }
    bend(c, neck, 0.5f * pitch, 0.5f * yaw);
    c.rot(head, {0.5f * pitch, 0.5f * yaw, 0.0f});
}

// Points the arm (upper, lower, hand) of `side` at elevation `deg` (0 hanging, 90 forward, 180 up), `bendDeg` more at the elbow;
// `weight` 0..1 blends each bone's direction from its rest direction (0) to that one.
void arm_to(Ctx& c, int side, float deg, float bendDeg, float weight) {
    const Rig3D& rig = c.rig;
    const char* name = side == 0 ? "l" : "r";
    const int up = first_of(rig, "arm_upper", name), low = first_of(rig, "arm_lower", name),
              hand = first_of(rig, "hand", name);
    if (up < 0) return;
    const float sgn = side == 0 ? 1.0f : -1.0f;
    const int parent = rig.skeleton->nodes[std::size_t(up)].parent;
    const Quat pr = parent >= 0 ? c.frame.rot[std::size_t(parent)] : Quat{};
    const float outRad = radians(8.0f);
    auto dir = [&](float d) {
        return pr.rotate(normalize(Vec3{sgn * det::sin(outRad), -det::cos(radians(d)), det::sin(radians(d))}));
    };
    const float w = clamp(weight, 0.0f, 1.0f);
    auto point = [&](int bone, float elevation) {
        c.touched.insert(bone);
        const Vec3 rest = rig.axis[std::size_t(bone)];
        const Vec3 target = dir(elevation);
        aim(rig, c.pose, c.frame, bone, length_sq(rest) < 0.5f ? target : normalize(rest * (1.0f - w) + target * w));
    };
    point(up, deg);
    if (low >= 0) point(low, deg + bendDeg);
    if (hand >= 0) point(hand, deg + bendDeg);
}

void build_head_down(Ctx& c) { head_tilt(c, 35.0f * c.k, 0.0f); }
void build_head_up(Ctx& c) { head_tilt(c, -30.0f * c.k, 0.0f); }
void build_look_left(Ctx& c) { head_tilt(c, 0.0f, 55.0f * c.k); }
void build_look_right(Ctx& c) { head_tilt(c, 0.0f, -55.0f * c.k); }
void build_arm_up(Ctx& c) { arm_to(c, c.side, 175.0f, 0.0f, c.k); }
void build_arms_up(Ctx& c) {
    arm_to(c, 0, 175.0f, 0.0f, c.k);
    arm_to(c, 1, 175.0f, 0.0f, c.k);
}
void build_arm_forward(Ctx& c) { arm_to(c, c.side, 90.0f, 0.0f, c.k); }
void build_reach_forward(Ctx& c) {
    bend(c, c.rig.chain("spine"), 10.0f * c.k);
    c.refresh();
    arm_to(c, 0, 90.0f, 0.0f, c.k);
    arm_to(c, 1, 90.0f, 0.0f, c.k);
}
void build_lean_forward(Ctx& c) {
    bend(c, c.rig.chain("spine"), 22.0f * c.k);
    bend(c, c.rig.chain("neck", ""), -8.0f * c.k);
}
void build_lean_back(Ctx& c) {
    bend(c, c.rig.chain("spine"), -20.0f * c.k);
    bend(c, c.rig.chain("neck", ""), 7.0f * c.k);
}
void build_jaw_open(Ctx& c) { c.rot(jaw_of(c.rig), {25.0f * c.k, 0.0f, 0.0f}); }
// Raises the tail by `degrees` (negative: lowers it), spread over its bones. The axis it turns about is the chain's own: the one
// that tips the way the tail points towards +y, so a tail that runs back (-z), forward, sideways or hangs works the same way. A
// tail that points straight up or down has no "towards up": it turns about +x.
void tail_raise(Ctx& c, float degrees) {
    const std::vector<int> chain = c.rig.chain("tail");
    if (chain.empty()) return;
    Vec3 dir{0, 0, 0};
    for (int node : chain) dir += c.rig.axis[std::size_t(node)];
    Vec3 turn = length_sq(dir) > 1e-8f ? cross(normalize(dir), Vec3{0, 1, 0}) : Vec3{0, 0, 0};
    turn = length_sq(turn) > 0.04f ? normalize(turn) : Vec3{1, 0, 0};
    // Each bone is aimed at its own rest direction turned by the share of the angle up to it (the bones before it add theirs).
    const float n = float(chain.size());
    for (std::size_t i = 0; i < chain.size(); ++i) {
        const int node = chain[i];
        if (length_sq(c.rig.axis[std::size_t(node)]) < 0.5f) continue;
        c.touched.insert(node);
        const Quat cumulative = Quat::axis_angle_deg(turn, degrees * float(i + 1) / n);
        aim(c.rig, c.pose, c.frame, node, cumulative.rotate(c.rig.axis[std::size_t(node)]));
    }
}
void build_tail_up(Ctx& c) { tail_raise(c, 40.0f * c.k); }
void build_tail_down(Ctx& c) { tail_raise(c, -35.0f * c.k); }

void wings(Ctx& c, bool open) {
    const float w = clamp(c.k, 0.0f, 1.0f);
    for (int s = 0; s < 2; ++s) {
        const char* side = s == 0 ? "l" : "r";
        const float sgn = s == 0 ? 1.0f : -1.0f;
        const Vec3 target =
            open ? normalize(Vec3{sgn * 1.0f, 0.35f, -0.05f}) : normalize(Vec3{sgn * 0.15f, -0.05f, -1.0f});
        for (const char* role : {"arm_upper", "arm_lower", "hand"}) {
            const int bone = first_of(c.rig, role, side);
            if (bone < 0) continue;
            c.touched.insert(bone);
            if (length_sq(c.rig.axis[std::size_t(bone)]) < 0.5f) continue;
            const Vec3 rest = c.rig.axis[std::size_t(bone)];
            aim(c.rig, c.pose, c.frame, bone, normalize(rest * (1.0f - w) + target * w));
        }
    }
}
void build_wings_open(Ctx& c) { wings(c, true); }
void build_wings_folded(Ctx& c) { wings(c, false); }

void build_crouch(Ctx& c) {
    const Rig3D& rig = c.rig;
    struct Leg {
        int a, b, e;
        float poleSign;
        Vec3 foot;
    };
    std::vector<Leg> legs;
    float total = 0.0f;
    auto add = [&](const char* upper, const char* mid, const char* end, const char* side, float poleSign) {
        const int a = first_of(rig, upper, side), b = first_of(rig, mid, side), e = first_of(rig, end, side);
        if (a < 0 || b < 0 || e < 0) return;
        if (rig.skeleton->nodes[std::size_t(b)].parent != a || rig.skeleton->nodes[std::size_t(e)].parent != b) return;
        legs.push_back({a, b, e, poleSign, rig.rest_head(e)});
        total += length(rig.rest_head(b) - rig.rest_head(a)) + length(rig.rest_head(e) - rig.rest_head(b));
    };
    add("thigh", "shin", "foot", "l", 1.0f);
    add("thigh", "shin", "foot", "r", 1.0f);
    if (rig.templateName == "quadruped") {
        add("arm_upper", "arm_lower", "hand", "l", -1.0f);
        add("arm_upper", "arm_lower", "hand", "r", -1.0f);
    }
    const float leg = total / float(std::max<std::size_t>(legs.size(), 1));
    const int root = rig.find_role("root", 0, "");
    const float drop = 0.28f * leg * c.k;
    bend(c, rig.chain("spine"), 14.0f * c.k);
    bend(c, rig.chain("neck", ""), -7.0f * c.k);
    c.pose.translation[std::size_t(root)].y -= drop;
    c.touched.insert(root);
    c.moved.insert(root);
    c.refresh();
    for (const Leg& l : legs) {
        const Vec3 pole = c.frame.pos[std::size_t(l.a)] + Vec3{0, 0, l.poleSign};
        (void)solve_two_bone(*rig.skeleton, c.pose, l.a, l.b, l.e, l.foot, pole, 1.0f, Quat{});
        c.refresh();
        c.touched.insert({l.a, l.b, l.e});
    }
}

void build_bite_ready(Ctx& c) {
    bend(c, c.rig.chain("spine"), 10.0f * c.k);
    bend(c, c.rig.chain("neck", ""), 32.0f * c.k);
    const int head = head_of(c.rig);
    if (head >= 0) c.rot(head, {12.0f * c.k, 0.0f, 0.0f});
    const int jaw = jaw_of(c.rig);
    if (jaw >= 0) c.rot(jaw, {20.0f * c.k, 0.0f, 0.0f});
}

void build_rest(Ctx& c) {
    for (int node : c.rig.bones) c.touched.insert(node);
}

const std::vector<PoseDef>& pose_defs() {
    static const std::vector<PoseDef> defs = {
        {"head_down", "Lower the head: neck and head tip forward and down.", kLegged, false, need_head,
         build_head_down},
        {"head_up", "Raise the head: neck and head tip back and up.", kLegged, false, need_head, build_head_up},
        {"look_left", "Turn the head to the character's left.", kLegged, false, need_head, build_look_left},
        {"look_right", "Turn the head to the character's right.", kLegged, false, need_head, build_look_right},
        {"arm_up", "One arm straight up (`side`: l or r, default l).", kHumanoid, true, need_arms, build_arm_up},
        {"arms_up", "Both arms straight up.", kHumanoid, false, need_arms, build_arms_up},
        {"arm_forward", "One arm straight out in front (`side`: l or r, default l).", kHumanoid, true, need_arms,
         build_arm_forward},
        {"reach_forward", "Both arms out in front with the spine leaning into the reach.", kHumanoid, false, need_arms,
         build_reach_forward},
        {"crouch", "Bend the knees and drop the body about a quarter of a leg, feet planted, spine leaning in.",
         kLegged, false, need_legs, build_crouch},
        {"lean_forward", "Lean the spine forward, the neck counter-tilting so the head keeps looking ahead.", kLegged,
         false, need_spine, build_lean_forward},
        {"lean_back", "Lean the spine back.", kLegged, false, need_spine, build_lean_back},
        {"jaw_open", "Open the mouth (the rig needs a joint named jaw).", {}, false, need_jaw, build_jaw_open},
        {"tail_up", "Raise the tail.", {}, false, need_tail, build_tail_up},
        {"tail_down", "Lower the tail.", {}, false, need_tail, build_tail_down},
        {"wings_open", "Spread both wings out to the sides.", kBird, false, need_arms, build_wings_open},
        {"wings_folded", "Fold both wings back along the body.", kBird, false, need_arms, build_wings_folded},
        {"bite_ready", "Head low and forward, spine leaning in, jaw open when the rig has one: the pose before a bite.",
         kQuad, false, need_head, build_bite_ready},
        {"rest", "Every bone back to the rig's rest pose.", {}, false, no_problem, build_rest},
    };
    return defs;
}

std::string join_templates(const std::vector<std::string>& t) {
    std::string out;
    for (const std::string& s : t) out += (out.empty() ? "" : ", ") + s;
    return out;
}

bool template_ok(const PoseDef& d, const Rig3D& rig) {
    return d.templates.empty() || rig.templateName.empty() ||
           std::find(d.templates.begin(), d.templates.end(), rig.templateName) != d.templates.end();
}

std::string possible_poses(const Rig3D& rig) {
    std::string out;
    for (const PoseDef& d : pose_defs())
        if (template_ok(d, rig) && d.problem(rig).empty()) out += (out.empty() ? "" : ", ") + std::string(d.name);
    return out;
}

}  // namespace

Json named_pose_catalog() {
    Json out = Json::array();
    for (const PoseDef& d : pose_defs()) {
        Json t = Json::array();
        for (const std::string& s : d.templates) t.push_back(s);
        out.push_back(Json::object({{"name", d.name}, {"doc", d.doc}, {"templates", t}, {"sided", d.sided}}));
    }
    return out;
}

Result<std::vector<NamedPoseKey>> named_pose_keys(const Rig3D& rig, std::string_view poseName,
                                                  const PoseOptions& options) {
    if (!rig.skeleton || rig.bones.empty())
        return make_error("the rig has no bones to pose", "Bake the model with rig.create and pass the .rig.glb.");
    if (!std::isfinite(options.strength) || options.strength < 0.0f || options.strength > 1.5f)
        return make_error(std::format("pose strength {} is outside 0 to 1.5", options.strength),
                          "0 is the rest pose, 1 the pose in full, up to 1.5 an exaggerated one (the arm and wing "
                          "poses are in full at 1: "
                          "they point at a direction, so more strength does not turn them further).");
    const PoseDef* def = nullptr;
    for (const PoseDef& d : pose_defs())
        if (poseName == d.name) def = &d;
    if (!def) {
        std::vector<std::string> names;
        for (const PoseDef& d : pose_defs()) names.push_back(d.name);
        return make_error(std::format("unknown pose '{}'", poseName),
                          did_you_mean(poseName, names) + " The poses are: " + join(names, ", ") + ".");
    }
    if (!template_ok(*def, rig))
        return make_error(std::format("pose '{}' is made for {} rigs, and this rig is a {}", def->name,
                                      join_templates(def->templates), rig.templateName),
                          std::format("A {} rig can be given: {}.", rig.templateName, possible_poses(rig)));
    if (const std::string why = def->problem(rig); !why.empty())
        return make_error(std::format("pose '{}' needs {}, and the rig has none", def->name, why),
                          "This rig can be given: " + possible_poses(rig) + ".");
    Ctx c(rig);
    c.k = options.strength;
    c.side = options.mirror ? 1 : 0;
    def->build(c);
    std::vector<NamedPoseKey> keys;
    for (int node : rig.bones) {
        if (!c.touched.count(node)) continue;
        const std::size_t i = std::size_t(node);
        NamedPoseKey k;
        k.bone = rig.skeleton->nodes[i].name;
        k.channel = Anim3DChannel::Rotation;
        const Vec3 e = normalize(rig.rest.rotation[i].conjugate() * c.pose.rotation[i]).to_euler_deg();
        k.value[0] = e.x;
        k.value[1] = e.y;
        k.value[2] = e.z;
        keys.push_back(k);
        if (c.moved.count(node)) {
            NamedPoseKey t;
            t.bone = k.bone;
            t.channel = Anim3DChannel::Translation;
            const Vec3 d = c.pose.translation[i] - rig.rest.translation[i];
            t.value[0] = d.x;
            t.value[1] = d.y;
            t.value[2] = d.z;
            keys.push_back(t);
        }
    }
    return keys;
}

}  // namespace fa
