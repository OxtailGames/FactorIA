#include "xr_hand_look.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstddef>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/log.h"
#include "fa/core/math.h"
#include "fa/core/strings.h"
#include "fa/platform/xr_hands.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_origin.h"

namespace fa {
namespace {

constexpr int kWristJoint = 1;
constexpr int kMiddleFinger = 2;
constexpr int kSides = 6;  // around a capsule

// The wrist, and every joint as the entity that stands at the wrist sees it.
std::array<Vec3, xr::kHandJoints> from_wrist(const xr::HandJoints& joints) {
    const xr::Joint& wrist = joints.joints[kWristJoint];
    const Quat back = normalize(wrist.orientation).conjugate();
    std::array<Vec3, xr::kHandJoints> out;
    for (std::size_t i = 0; i < out.size(); ++i) out[i] = back.rotate(joints.joints[i].position - wrist.position);
    return out;
}

float radius_of(const xr::Joint& joint) {
    return std::isfinite(joint.radius) && joint.radius > 0.0f ? std::clamp(joint.radius, 0.002f, 0.05f) : 0.01f;
}

// A capsule from a to b, a different radius at each end: a pole, two rings at each end, a pole.
void add_capsule(MeshInput& mesh, Vec3 a, Vec3 b, float radiusA, float radiusB) {
    Vec3 axis = b - a;
    axis = length(axis) > 1e-5f ? normalize(axis) : Vec3{0, 0, -1};
    const Vec3 u = normalize(cross(std::fabs(axis.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0}, axis));
    const Vec3 v = cross(axis, u);  // u x v = axis
    const auto first = static_cast<std::uint32_t>(mesh.positions.size() / 3);
    const auto put = [&mesh](const Vec3& p) { mesh.positions.insert(mesh.positions.end(), {p.x, p.y, p.z}); };
    const auto ring = [&](const Vec3& centre, float radius) {
        for (int k = 0; k < kSides; ++k) {
            const float angle = 2.0f * kPi * static_cast<float>(k) / static_cast<float>(kSides);
            put(centre + (u * det::cos(angle) + v * det::sin(angle)) * radius);
        }
    };
    constexpr float kHalf = 0.70710678f;
    put(a - axis * radiusA);
    ring(a - axis * (radiusA * kHalf), radiusA * kHalf);
    ring(a, radiusA);
    ring(b, radiusB);
    ring(b + axis * (radiusB * kHalf), radiusB * kHalf);
    put(b + axis * radiusB);
    constexpr std::uint32_t n = kSides;
    constexpr std::uint32_t kRings = 4;
    const auto at = [first](std::uint32_t r, std::uint32_t k) { return first + 1 + r * n + k % n; };
    const std::uint32_t end = first + 1 + kRings * n;
    for (std::uint32_t k = 0; k < n; ++k) {
        mesh.indices.insert(mesh.indices.end(), {first, at(0, k + 1), at(0, k)});
        for (std::uint32_t r = 0; r + 1 < kRings; ++r)
            mesh.indices.insert(mesh.indices.end(),
                                {at(r, k), at(r, k + 1), at(r + 1, k + 1), at(r, k), at(r + 1, k + 1), at(r + 1, k)});
        mesh.indices.insert(mesh.indices.end(), {end, at(kRings - 1, k), at(kRings - 1, k + 1)});
    }
}

MeshInput capsule_hand(const std::array<Vec3, xr::kHandJoints>& at, const xr::HandJoints& joints) {
    MeshInput mesh;
    const auto bone = [&](int a, int b) {
        const auto i = static_cast<std::size_t>(a), j = static_cast<std::size_t>(b);
        add_capsule(mesh, at[i], at[j], radius_of(joints.joints[i]), radius_of(joints.joints[j]));
    };
    for (int f = 0; f < xr::kFingers; ++f) {
        int from = kWristJoint;
        for (int k = 0; k < xr::finger_joint_count(f); ++k) {
            const int to = xr::finger_first_joint(f) + k;
            bone(from, to);
            from = to;
        }
    }
    for (int f = 1; f + 1 < xr::kFingers; ++f)  // across the knuckles, which closes the palm
        bone(xr::finger_first_joint(f) + 1, xr::finger_first_joint(f + 1) + 1);
    mesh.hasIndices = true;
    MeshSubmesh all;
    all.count = kSubmeshToEnd;
    mesh.submeshes.push_back(std::move(all));
    return mesh;
}

// ---- which node of a rig is which joint ----

// "RightHandIndex1", "index_01_r", "f_index.01.R" -> lower case words and numbers, without a "name:" prefix.
std::vector<std::string> words_of(std::string_view name) {
    if (const auto colon = name.rfind(':'); colon != std::string_view::npos) name.remove_prefix(colon + 1);
    std::vector<std::string> out;
    std::string word;
    int kind = 0;  // 1 letters, 2 digits
    bool lower = false;
    const auto cut = [&] {
        if (!word.empty()) out.push_back(std::move(word));
        word.clear();
    };
    for (const char c : name) {
        const auto u = static_cast<unsigned char>(c);
        const int now = std::isalpha(u) ? 1 : std::isdigit(u) ? 2 : 0;
        if (now != kind || (now == 1 && lower && std::isupper(u))) cut();
        kind = now;
        lower = now == 1 && std::islower(u);
        if (now != 0) word += static_cast<char>(std::tolower(u));
    }
    cut();
    return out;
}

struct NamedJoint {
    int joint = -1;
    int side = -1;  // 0 left, 1 right, -1 the name does not say
};

NamedJoint joint_of(const SkelNode& node) {
    NamedJoint out;
    const std::vector<std::string> words = words_of(node.name);
    int finger = -1, segment = -1, number = -1;
    bool wrist = false, hand = false;
    for (const std::string& w : words) {
        if (w == "left" || w == "l")
            out.side = 0;
        else if (w == "right" || w == "r")
            out.side = 1;
        else if (w == "wrist")
            wrist = true;
        else if (w == "hand")
            hand = true;
        else if (finger < 0 && w == "thumb")
            finger = 0;
        else if (finger < 0 && w == "index")
            finger = 1;
        else if (finger < 0 && (w == "middle" || w == "mid"))
            finger = 2;
        else if (finger < 0 && w == "ring")
            finger = 3;
        else if (finger < 0 && (w == "little" || w == "pinky" || w == "pinkie"))
            finger = 4;
        else if (w == "metacarpal")
            segment = 0;
        else if (w == "proximal")
            segment = 1;
        else if (w == "intermediate" || (w == "middle" && finger >= 0))
            segment = 2;
        else if (w == "distal")
            segment = 3;
        else if (w == "tip" || w == "end")
            segment = 4;
        else if (std::isdigit(static_cast<unsigned char>(w[0])) && w.size() <= 3)
            number = std::stoi(w);
    }
    if (out.side < 0 && node.side == "l") out.side = 0;
    if (out.side < 0 && node.side == "r") out.side = 1;
    if (finger < 0) {
        // "hand", "hand_r", "RightHand", a rig's hand bone; not "handle" or a "hand twist" helper.
        const bool only = std::all_of(words.begin(), words.end(), [](const std::string& w) {
            return w == "wrist" || w == "hand" || w == "left" || w == "right" || w == "l" || w == "r";
        });
        if (node.role == "hand" || ((wrist || hand) && only)) out.joint = kWristJoint;
        return out;
    }
    int offset = -1;  // along the finger's chain
    if (finger == 0) {
        // metacarpal, proximal, distal, tip; numbered 1 to 4.
        if (segment >= 0)
            offset = segment == 0 ? 0 : segment == 1 ? 1 : segment == 4 ? 3 : 2;
        else if (number >= 1 && number <= 4)
            offset = number - 1;
    } else {
        // metacarpal, proximal, intermediate, distal, tip; numbered from the knuckle: 1 is the proximal.
        if (segment >= 0)
            offset = segment;
        else if (number >= 0 && number <= 4)
            offset = number;
    }
    if (offset >= 0) out.joint = xr::finger_first_joint(finger) + offset;
    return out;
}

// The rotation that takes +X, +Y and +Z to x, y and z (unit and square to each other).
Quat from_axes(Vec3 x, Vec3 y, Vec3 z) {
    Quat q;
    if (const float trace = x.x + y.y + z.z; trace > 0) {
        const float s = std::sqrt(trace + 1.0f) * 2.0f;
        q = {(y.z - z.y) / s, (z.x - x.z) / s, (x.y - y.x) / s, 0.25f * s};
    } else if (x.x > y.y && x.x > z.z) {
        const float s = std::sqrt(1.0f + x.x - y.y - z.z) * 2.0f;
        q = {0.25f * s, (y.x + x.y) / s, (z.x + x.z) / s, (y.z - z.y) / s};
    } else if (y.y > z.z) {
        const float s = std::sqrt(1.0f + y.y - x.x - z.z) * 2.0f;
        q = {(y.x + x.y) / s, 0.25f * s, (z.y + y.z) / s, (z.x - x.z) / s};
    } else {
        const float s = std::sqrt(1.0f + z.z - x.x - y.y) * 2.0f;
        q = {(z.x + x.z) / s, (z.y + y.z) / s, 0.25f * s, (x.y - y.x) / s};
    }
    return normalize(q);
}

// A frame that runs along `along`, turned about it as `reference` says. False: the two are (nearly) the same line.
bool frame_of(Vec3 along, Vec3 reference, Quat& out) {
    if (!(length(along) > 1e-6f)) return false;
    const Vec3 x = normalize(along);
    Vec3 z = reference - x * dot(reference, x);
    if (!(length(z) > 0.1f * length(reference)) || !(length(z) > 1e-6f)) return false;
    z = normalize(z);
    out = from_axes(x, cross(z, x), z);
    return true;
}

// Writes into `pose` (a rest or clip pose of the skeleton) what turns its hand into the tracked one. `at`: the joints
// as the entity sees them. The model keeps its own bone lengths.
bool pose_hand(const SkeletonAsset& skeleton, const std::array<int, xr::kHandJoints>& map,
               const std::array<Vec3, xr::kHandJoints>& at, Pose& pose) {
    const std::size_t n = skeleton.nodes.size();
    const Pose rest = rest_pose(skeleton);
    const std::vector<Mat4> restGlobals = pose_globals(skeleton, rest);
    std::vector<Quat> restTurn(n);
    for (const int i : skeleton.order) {
        const auto u = static_cast<std::size_t>(i);
        const int p = skeleton.nodes[u].parent;
        restTurn[u] = normalize(p < 0 ? rest.rotation[u] : restTurn[static_cast<std::size_t>(p)] * rest.rotation[u]);
    }
    const auto place = [&](int node) { return restGlobals[static_cast<std::size_t>(node)].translation(); };
    const int wrist = map[kWristJoint];
    if (wrist < 0) return false;
    // The first joint past the metacarpal the model has, of a finger.
    const auto knuckle = [&](int finger) {
        const int first = xr::finger_first_joint(finger);
        return map[static_cast<std::size_t>(first + 1)] >= 0 ? first + 1
               : map[static_cast<std::size_t>(first)] >= 0   ? first
                                                             : -1;
    };
    int inner = -1, outer = -1, forward = knuckle(kMiddleFinger);
    for (int f = 1; f < xr::kFingers; ++f) {
        const int j = knuckle(f);
        if (j < 0) continue;
        if (inner < 0) inner = j;
        outer = j;
    }
    if (inner < 0 || inner == outer) return false;  // two fingers say which way the palm faces
    if (forward < 0) forward = inner;
    const auto node_of = [&map](int joint) { return map[static_cast<std::size_t>(joint)]; };
    const auto joint_at = [&at](int joint) { return at[static_cast<std::size_t>(joint)]; };
    const Vec3 restAcross = place(node_of(outer)) - place(node_of(inner));
    const Vec3 across = joint_at(outer) - joint_at(inner);
    const Vec3 restNormal = cross(place(node_of(inner)) - place(wrist), place(node_of(outer)) - place(wrist));
    const Vec3 normal = cross(joint_at(inner) - joint_at(kWristJoint), joint_at(outer) - joint_at(kWristJoint));

    std::vector<Quat> delta(n);
    std::vector<bool> moved(n, false);
    const auto aim = [&](int node, Vec3 restAlong, Vec3 along, Vec3 restReference, Vec3 reference) {
        Quat from, to;
        if (!frame_of(restAlong, restReference, from) || !frame_of(along, reference, to)) return;
        delta[static_cast<std::size_t>(node)] = normalize(to * from.conjugate());
        moved[static_cast<std::size_t>(node)] = true;
    };
    aim(wrist, place(node_of(forward)) - place(wrist), joint_at(forward) - joint_at(kWristJoint), restNormal, normal);
    for (int f = 0; f < xr::kFingers; ++f) {
        const int first = xr::finger_first_joint(f);
        for (int k = 0; k + 1 < xr::finger_joint_count(f); ++k) {  // the tip points nowhere
            const int joint = first + k;
            const int node = node_of(joint);
            if (node < 0) continue;
            // Where the model's bone runs to: the next joint's node, else its first child, else on from its parent.
            int child = node_of(joint + 1);
            for (std::size_t i = 0; child < 0 && i < n; ++i)
                if (skeleton.nodes[i].parent == node) child = static_cast<int>(i);
            const int parent = skeleton.nodes[static_cast<std::size_t>(node)].parent;
            if (child < 0 && parent < 0) continue;
            const Vec3 restAlong = child >= 0 ? place(child) - place(node) : place(node) - place(parent);
            const Vec3 along = joint_at(joint + 1) - joint_at(joint);
            // Fingers bend about the line across the knuckles; a bone that runs along it takes the palm's normal.
            const bool sideways = std::fabs(dot(normalize(restAlong), normalize(restAcross))) > 0.7f;
            aim(node, restAlong, along, sideways ? restNormal : restAcross, sideways ? normal : across);
        }
    }

    std::vector<Quat> turn(n);
    std::vector<Mat4> globals(n);
    for (const int i : skeleton.order) {
        const auto u = static_cast<std::size_t>(i);
        const int p = skeleton.nodes[u].parent;
        const Quat above = p < 0 ? Quat{} : turn[static_cast<std::size_t>(p)];
        const Mat4 parent = p < 0 ? Mat4::identity() : globals[static_cast<std::size_t>(p)];
        if (moved[u]) pose.rotation[u] = normalize(above.conjugate() * (delta[u] * restTurn[u]));
        if (i == wrist) pose.translation[u] = parent.inverse().transform_point({0, 0, 0});
        turn[u] = normalize(above * pose.rotation[u]);
        globals[u] = parent * Mat4::translate(pose.translation[u]) * Mat4::from_quat(pose.rotation[u]) *
                     Mat4::scale(pose.scale[u]);
    }
    return true;
}

}  // namespace

bool xr_hand_joints(const xr::Tracking& tracking, const XRHand& hand, xr::HandJoints& out) {
    const int side = hand.hand == XrSide::Left ? 0 : 1;
    const xr::HandState& state = tracking.hands[static_cast<std::size_t>(side)];
    if (state.source == xr::HandSource::None) return false;
    // Joints a runtime estimates from a held controller are no hand the headset sees: `controllers` answers for them too.
    if (state.source == xr::HandSource::Controller && !hand.controllers) return false;
    if (state.joints.active) {
        out = state.joints;
        return true;
    }
    if (!hand.controllers || !state.grip.pose.positionValid || !state.grip.pose.orientationValid) return false;
    const float grip = state.controls.grip, trigger = state.controls.trigger;
    out = xr::make_hand(side == 0 ? xr::Hand::Left : xr::Hand::Right, state.grip.pose,
                        grip >= trigger ? xr::Gesture::Fist : xr::Gesture::Pinch, std::max(grip, trigger));
    return true;
}

void xr_shape_hand(World& world, Entity entity, const xr::HandJoints& joints) {
    const std::array<Vec3, xr::kHandJoints> at = from_wrist(joints);
    std::vector<float> laid;
    laid.reserve(at.size() * 4);
    for (std::size_t i = 0; i < at.size(); ++i)
        laid.insert(laid.end(), {at[i].x, at[i].y, at[i].z, radius_of(joints.joints[i])});

    XRHand* hand = world.get<XRHand>(entity);
    if (!hand) return;
    const std::string id = MeshStore::keyed_id(entity.index);
    const MeshStore::Entry* entry = world.meshes().find(id);
    // Built again when a joint moved by more than a tenth of a millimetre, or the mesh is not the one this laid.
    const bool same = entry && entry->version == hand->meshVersion && hand->laid.size() == laid.size() &&
                      std::equal(laid.begin(), laid.end(), hand->laid.begin(),
                                 [](float a, float b) { return std::fabs(a - b) < 1e-4f; });
    if (!same) {
        auto made = world.meshes().put_hidden(entity.index, capsule_hand(at, joints));
        if (!made) {
            if (!hand->warned) FA_WARN("xr", "XRHand '{}': {}", world.id_of(entity), made.error().message);
            hand->warned = true;
            return;
        }
        hand->laid = std::move(laid);
        hand->meshVersion = world.meshes().find(id)->version;
    }
    const MeshRenderer* shown = std::as_const(world).get<MeshRenderer>(entity);
    if (shown && shown->mesh == id) return;
    // What the entity had is remembered, so no file keeps this look (xr_own_mesh, xr_added_component).
    hand->madeRenderer = !shown;
    hand->ownMesh = shown ? shown->mesh : std::string();
    if (!shown)
        world.unedited([&] {
            MeshRenderer& added = world.add<MeshRenderer>(entity);
            added.color = {0.85f, 0.68f, 0.56f, 1.0f};
            added.roughness = 0.7f;
        });
    world.get<MeshRenderer>(entity)->mesh = id;
}

void xr_release_hand(World& world, Entity entity) {
    // The look the entity had before: its own mesh, or none in the MeshRenderer this added.
    const XRHand* hand = std::as_const(world).get<XRHand>(entity);
    const MeshRenderer* shown = std::as_const(world).get<MeshRenderer>(entity);
    if (hand && shown && shown->mesh == MeshStore::keyed_id(entity.index))
        world.get<MeshRenderer>(entity)->mesh = hand->ownMesh;
    const std::string id = MeshStore::keyed_id(entity.index);
    if (world.meshes().find(id)) (void)world.meshes().destroy(id);
}

std::array<int, xr::kHandJoints> xr_hand_bones(const SkeletonAsset& skeleton, const Json& overrides, int side,
                                               std::vector<std::string>* problems) {
    std::array<int, xr::kHandJoints> out;
    out.fill(-1);
    std::array<bool, xr::kHandJoints> sided{};
    for (std::size_t i = 0; i < skeleton.nodes.size(); ++i) {
        const NamedJoint named = joint_of(skeleton.nodes[i]);
        if (named.joint < 0 || (named.side >= 0 && named.side != side)) continue;
        const auto j = static_cast<std::size_t>(named.joint);
        // The first node that says a joint keeps it, unless a later one says the side too.
        if (out[j] >= 0 && (sided[j] || named.side < 0)) continue;
        out[j] = static_cast<int>(i);
        sided[j] = named.side >= 0;
    }
    if (!overrides.is_object()) return out;
    for (const auto& [name, value] : overrides.items()) {
        int joint = 0;
        while (joint < xr::kHandJoints && xr::hand_joint_name(joint) != name) ++joint;
        if (joint == xr::kHandJoints) {
            if (!problems) continue;
            std::vector<std::string> joints;
            for (int j = 0; j < xr::kHandJoints; ++j) joints.emplace_back(xr::hand_joint_name(j));
            problems->push_back("bones: '" + name + "' is no joint of a hand. " + did_you_mean(name, joints));
            continue;
        }
        const std::string bone = value.is_string() ? value.get<std::string>() : std::string();
        if (const int node = find_bone_node(skeleton, bone); node >= 0) {
            out[static_cast<std::size_t>(joint)] = node;
        } else if (problems) {
            std::vector<std::string> nodes;
            for (const SkelNode& n : skeleton.nodes) nodes.push_back(n.name);
            problems->push_back("bones: '" + name + "' names " + (value.is_string() ? "'" + bone + "'" : value.dump()) +
                                ", which the model '" + skeleton.path + "' has no bone called. " +
                                did_you_mean(bone, nodes));
        }
    }
    return out;
}

void xr_pose_hands(World& world, const xr::Tracking& tracking) {
    if (tracking.state == xr::SessionState::Off || !std::as_const(world).any<XRHand>()) return;
    const Entity origin = xr_active_origin(world);
    if (origin == kNullEntity) return;
    for (const Entity e : world.entities_with<XRHand>()) {
        XRHand* hand = world.get<XRHand>(e);
        Animator* animator = world.get<Animator>(e);
        if (!hand || !animator || !animator->rt.skeleton || !world.active_in_hierarchy(e)) continue;
        bool under = false;
        for (Entity p = world.parent(e); p != kNullEntity; p = world.parent(p)) under = under || p == origin;
        xr::HandJoints joints;
        if (!under || !xr_hand_joints(tracking, *hand, joints)) continue;
        const SkeletonAsset& skeleton = *animator->rt.skeleton;
        // What is wrong with `bones` is said once for each value of it.
        const bool unchecked = hand->bones != hand->checkedBones;
        std::vector<std::string> problems;
        const auto map =
            xr_hand_bones(skeleton, hand->bones, hand->hand == XrSide::Left ? 0 : 1, unchecked ? &problems : nullptr);
        if (unchecked) hand->checkedBones = hand->bones;
        for (const std::string& problem : problems) FA_WARN("xr", "XRHand '{}': {}", world.id_of(e), problem);
        Pose pose =
            animator->rt.pose.rotation.size() == skeleton.nodes.size() ? animator->rt.pose : rest_pose(skeleton);
        if (pose_hand(skeleton, map, from_wrist(joints), pose)) {
            animator->rt.pose = std::move(pose);
            animator_apply_pose(*animator, animator->rt.pose, true);
        } else if (!hand->warned) {
            hand->warned = true;
            FA_WARN("xr",
                    "XRHand '{}': the model '{}' has no wrist and two fingers the engine can tell by their names; say "
                    "them in XRHand.bones, e.g. {{\"wrist\": \"Hand_R\", \"indexProximal\": \"Index1\"}}",
                    world.id_of(e), skeleton.path);
        }
    }
}

}  // namespace fa
