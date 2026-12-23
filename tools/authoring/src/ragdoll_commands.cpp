// ragdoll.create: the bodies and joints of a character with a skeleton, as child entities the user sees and edits
// (docs/animation/ANIMATION_RAGDOLL.md). One capsule or box per bone that matters, fitted to the vertices it moves
// (ragdoll_fit.h), joined with the limits of its role (fa/scene/bone_limits.h) and held on its bone by a BoneAttachment.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <format>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/bone_limits.h"
#include "fa/scene/components.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"
#include "ragdoll_fit.h"

namespace fa {

namespace {

constexpr float kFlesh = 985.0f;  // kg per cubic metre, what a body weighs without `mass`
constexpr std::string_view kGroup = "ragdoll:";
constexpr std::size_t kMaxBodies = 128;
constexpr float kThinnest = 0.002f;  // metres of radius the solver still holds (it lets bodies sink 1 mm)
constexpr double kLightest = 1e-4, kHeaviest = 1e6;  // the range of RigidBody3D.mass

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void refuse(const std::string& message, const std::string& hint, Json data = nullptr) {
    throw CommandError("invalid_argument", message, hint, std::move(data));
}

// Five significant digits: what a mass or a length is worth, the same on every CPU.
double tidy(double v) {
    if (v == 0.0 || !std::isfinite(v)) return 0.0;
    const int digit = int(std::floor(std::log10(std::fabs(v)))) - 4;
    const double p = std::pow(10.0, std::abs(digit));  // a whole number, so the result prints short
    return digit < 0 ? std::round(v * p) / p : std::round(v / p) * p;
}

enum class Override { None, Skip, Box, Capsule };

// One joint of the model's skins.
struct Bone {
    int node = -1;
    std::string name, role, side, word;
    bool helper = false;
    Override forced = Override::None;
};

struct Body {
    std::size_t bone = 0;  // index in the bone list
    int parent = -1;       // body index; -1 = the root body
    BoneLimits limits;
    JointFrame frame;
    ragdoll_fit::Placed place;
    Vec3 head{}, tail{};
    float scale = 1.0f;  // world size of the bone in the model
    float share = 0.0f, mass = 0.0f;
    Quat rest{}, neutral{};    // model space: the body in the rest pose, and in the middle of its joint's range
    std::vector<Vec3> points;  // body frame
    std::vector<std::string> merged;
    std::string name;  // of the entity
};

bool in_chain(const std::string& role) {
    return role == "spine" || role == "neck" || role == "tail" || role == "chain";
}

// The joints of every skin, parents first.
std::vector<Bone> bones_of(const SkeletonAsset& sk) {
    std::vector<char> joint(sk.nodes.size(), 0);
    for (const SkelSkin& skin : sk.skins)
        for (int n : skin.joints)
            if (n >= 0 && std::size_t(n) < joint.size()) joint[std::size_t(n)] = 1;
    std::vector<Bone> out;
    for (int n : sk.order)
        if (joint[std::size_t(n)]) {
            Bone b;
            b.node = n;
            b.name = sk.nodes[std::size_t(n)].name;
            out.push_back(std::move(b));
        }
    return out;
}

bool below(const SkeletonAsset& sk, int node, int ancestor) {
    for (int p = sk.nodes[std::size_t(node)].parent; p >= 0; p = sk.nodes[std::size_t(p)].parent)
        if (p == ancestor) return true;
    return false;
}

// Roles from the rig, or, for a skeleton made by another program, from the names of the bones.
bool read_roles(const SkeletonAsset& sk, std::vector<Bone>& bones) {
    const bool rigged =
        std::ranges::any_of(bones, [&](const Bone& b) { return !sk.nodes[std::size_t(b.node)].role.empty(); });
    for (Bone& b : bones) {
        const SkelNode& n = sk.nodes[std::size_t(b.node)];
        const NamedBone named = bone_from_name(n.name);
        if (rigged) {
            b.role = n.role;
            b.side = n.side;
            // A rig of its own bone names (the generic template) says which are bones; its names, which are small.
            b.helper = n.role.empty() || (!bone_limits(Creature::Generic, n.role).known && named.helper);
        } else {
            b.role = named.role;
            b.side = named.side;
            b.word = named.word;
            b.helper = named.role.empty();
        }
    }
    if (rigged) return true;
    // "shoulder" is the collar bone only over an arm bone of its own; "hip" (a thigh) only when no thigh is under it.
    auto other = [&](const Bone& b, const char* role) {
        return [&bones, &b, role](const auto& also) {
            return std::ranges::any_of(bones, [&](const Bone& o) {
                return o.role == role && o.side == b.side && o.word != b.word && also(o);
            });
        };
    };
    for (Bone& b : bones) {
        if (b.word == "shoulder" && !b.side.empty()) {
            const bool armed = other(b, "arm_upper")([&](const Bone& arm) {
                return std::ranges::any_of(bones, [&](const Bone& o) {
                    return o.role == "arm_lower" && o.side == b.side && below(sk, o.node, arm.node);
                });
            });
            if (!armed) b.role = "arm_upper";
        }
        if (b.word == "hip" && b.role == "thigh" &&
            other(b, "thigh")([&](const Bone& o) { return below(sk, o.node, b.node); })) {
            b.role.clear();
            b.helper = true;
        }
    }
    // A leg named thigh-less ("LeftLeg" then "LeftKnee"): the upper of two shins is the thigh.
    for (const char* side : {"l", "r"}) {
        if (std::ranges::any_of(bones, [&](const Bone& b) { return b.role == "thigh" && b.side == side; })) continue;
        std::vector<Bone*> shins;
        for (Bone& b : bones)
            if (b.role == "shin" && b.side == side) shins.push_back(&b);
        if (shins.size() >= 2 && below(sk, shins[1]->node, shins[0]->node)) shins[0]->role = "thigh";
    }
    // One bone per limb segment and one pelvis: a second one goes with the first. A "foot" under the foot (an "ankle"
    // over a "foot") is the toe.
    std::map<std::string, int> taken;
    for (Bone& b : bones) {
        if (b.role.empty() || in_chain(b.role)) continue;
        const auto [first, fresh] = taken.emplace(b.role + "_" + b.side, b.node);
        if (fresh) continue;
        if (b.role == "foot" && below(sk, b.node, first->second) && taken.emplace("toe_" + b.side, b.node).second) {
            b.role = "toe";
        } else {
            b.role.clear();
            b.helper = true;
        }
    }
    return false;
}

void read_overrides(const Json& args, std::vector<Bone>& bones) {
    if (!args.contains("bones") || args["bones"].is_null()) return;
    if (!args["bones"].is_object())
        refuse("/bones: expected an object", "Write {\"bones\": {\"hand\": \"skip\", \"Tentacle_01\": \"capsule\"}}.");
    std::vector<std::string> names;
    for (const Bone& b : bones) {
        names.push_back(b.name);
        if (!b.role.empty()) names.push_back(b.role);
    }
    std::sort(names.begin(), names.end());
    names.erase(std::unique(names.begin(), names.end()), names.end());
    std::map<std::size_t, Override> byRole, byName;
    for (const auto& [key, value] : args["bones"].items()) {
        const std::string text = value.is_string() ? value.get<std::string>() : std::string();
        Override o = text == "skip"      ? Override::Skip
                     : text == "box"     ? Override::Box
                     : text == "capsule" ? Override::Capsule
                                         : Override::None;
        if (o == Override::None)
            refuse("/bones/" + key + ": expected \"skip\", \"box\" or \"capsule\"",
                   "Say what that bone gets: no body, a box or a capsule." +
                       did_you_mean(text, std::vector<std::string>{"skip", "box", "capsule"}));
        bool found = false;
        for (std::size_t i = 0; i < bones.size(); ++i) {
            if (bones[i].name == key) byName[i] = o, found = true;
            if (bones[i].role == key) byRole[i] = o, found = true;
        }
        if (!found)
            refuse("/bones/" + key + ": the model has no bone and no role of that name",
                   "Name a bone or a role of the model." + did_you_mean(key, names, 40));
    }
    for (auto [i, o] : byRole) bones[i].forced = o;
    for (auto [i, o] : byName) bones[i].forced = o;  // a bone's own name wins over its role
}

bool gets_body(const Bone& b, Creature creature) {
    if (b.forced != Override::None) return b.forced != Override::Skip;
    if (b.helper || b.role.empty()) return false;
    return bone_limits(creature, b.role).body;  // an unknown role of a rig is a body
}

// The plan of the rig's template; a skeleton without one is a person when it has arms and legs, and a chain when chain
// bones are all it has.
Creature creature_from(const SkeletonAsset& sk, const std::vector<Bone>& bones) {
    const Creature named = creature_of(sk.skins.front().rigTemplate);
    if (named != Creature::Generic) return named;
    auto has = [&](const char* role) {
        return std::ranges::any_of(bones, [&](const Bone& b) { return b.role == role; });
    };
    if (has("arm_upper") && has("thigh")) return Creature::Humanoid;
    const bool chains = std::ranges::all_of(
        bones, [](const Bone& b) { return b.role.empty() || b.role == "root" || b.role == "chain"; });
    return chains && has("chain") ? Creature::Chain : Creature::Generic;
}

float scale_of(const Mat4& m) {
    return (length(m.transform_dir({1, 0, 0})) + length(m.transform_dir({0, 1, 0})) +
            length(m.transform_dir({0, 0, 1}))) /
           3.0f;
}

Quat quat_of_basis(Vec3 x, Vec3 y, Vec3 z) {
    const float trace = x.x + y.y + z.z;
    if (trace > 0.0f) {
        const float s = std::sqrt(trace + 1.0f) * 2.0f;
        return normalize(Quat{(y.z - z.y) / s, (z.x - x.z) / s, (x.y - y.x) / s, 0.25f * s});
    }
    if (x.x > y.y && x.x > z.z) {
        const float s = std::sqrt(1.0f + x.x - y.y - z.z) * 2.0f;
        return normalize(Quat{0.25f * s, (y.x + x.y) / s, (z.x + x.z) / s, (y.z - z.y) / s});
    }
    if (y.y > z.z) {
        const float s = std::sqrt(1.0f + y.y - x.x - z.z) * 2.0f;
        return normalize(Quat{(y.x + x.y) / s, 0.25f * s, (z.y + y.z) / s, (z.x - x.z) / s});
    }
    const float s = std::sqrt(1.0f + z.z - x.x - y.y) * 2.0f;
    return normalize(Quat{(z.x + x.z) / s, (z.y + y.z) / s, 0.25f * s, (x.y - y.x) / s});
}

struct Model {
    std::shared_ptr<const SkeletonAsset> skeleton;
    std::vector<std::vector<Vec3>> positions;
    std::vector<Mat4> globals;  // rest pose
    std::string path;
};

Model load_model(const World& w, Entity e) {
    Model m;
    m.path = skinned_model_path(w, e);
    if (m.path.empty())
        refuse("'" + w.id_of(e) + "' has no glTF model, so it has no skeleton",
               "Set its Animator.model to a .gltf/.glb with a skin (rig.create makes one from a model without).");
    auto skeleton = load_skeleton(m.path, w.import_limits());
    if (!skeleton) refuse(skeleton.error().message, skeleton.error().hint);
    m.skeleton = *skeleton;
    auto positions = load_skin_positions(m.path, w.import_limits());
    if (!positions) refuse(positions.error().message, positions.error().hint);
    m.positions = std::move(*positions);
    const auto& parts = m.skeleton->skinVertices;
    bool same = m.positions.size() == parts.size();
    for (std::size_t i = 0; same && i < parts.size(); ++i) same = m.positions[i].size() == parts[i].joints.size();
    if (!same) throw CommandError("failed", "'" + m.path + "' changed while it was being read", "Run it again.");
    m.globals = pose_globals(*m.skeleton, rest_pose(*m.skeleton));
    return m;
}

struct Plan {
    std::vector<Bone> bones;
    std::vector<Body> bodies;  // parents before children
    Creature creature = Creature::Generic;
    std::vector<std::string> warnings;
    std::vector<std::string> skipped;  // chain bones (hair, cape, skirt) left without a body
};

// Which bones get a body and which body holds which.
void choose_bodies(const Model& m, const Json& args, Plan& plan) {
    const SkeletonAsset& sk = *m.skeleton;
    plan.bones = bones_of(sk);
    if (plan.bones.empty())
        refuse("'" + m.path + "' has no skin, so it has no bones",
               "rig.create makes a skeleton and weights for a model without one.");
    const bool rigged = read_roles(sk, plan.bones);
    read_overrides(args, plan.bones);
    plan.creature = creature_from(sk, plan.bones);

    std::vector<std::size_t> chosen;
    for (std::size_t i = 0; i < plan.bones.size(); ++i) {
        const Bone& b = plan.bones[i];
        if (gets_body(b, plan.creature))
            chosen.push_back(i);
        else if (b.role == "chain" && b.forced == Override::None)
            plan.skipped.push_back(b.name);
    }
    if (!plan.skipped.empty())
        plan.warnings.push_back(std::to_string(plan.skipped.size()) +
                                " chain bones (hair, a cape, a skirt: see `skipped`) got no body and go with the bone "
                                "they hang from; give them one with {\"bones\": {\"chain\": \"capsule\"}}");
    const bool forced = std::ranges::any_of(
        plan.bones, [](const Bone& b) { return b.forced == Override::Box || b.forced == Override::Capsule; });
    if (chosen.empty() || (!rigged && !forced && chosen.size() < 3)) {
        std::string unplaced;
        std::size_t listed = 0;
        Json names = Json::array();
        for (const Bone& b : plan.bones) {
            if (!b.role.empty()) continue;
            names.push_back(b.name);
            if (listed++ < 30) unplaced += (unplaced.empty() ? "" : ", ") + b.name;
        }
        if (listed > 30) unplaced += ", ...";
        const std::string first = names.empty() ? plan.bones.front().name : names.front().get<std::string>();
        refuse("cannot tell which bones of '" + m.path +
                   "' are the body: it has no rig roles and these names say "
                   "nothing known: " +
                   (unplaced.empty() ? "(none)" : unplaced),
               "Say which bones get a body: {\"bones\": {\"" + first +
                   "\": \"capsule\"}}, one entry per bone "
                   "(\"capsule\" or \"box\"); or give the model a rig with rig.create.",
               Json::object({{"unplaced", names}}));
    }
    if (chosen.size() > kMaxBodies)
        refuse("the ragdoll would have " + std::to_string(chosen.size()) + " bodies, over the " +
                   std::to_string(kMaxBodies) + " one character may have",
               "Leave the small bones out: {\"bones\": {\"<bone or role>\": \"skip\"}}.");

    // A BoneAttachment finds its bone by name, where a socket or an earlier node of that name comes first.
    const std::vector<ModelSocket> sockets = model_sockets(m.path);
    for (std::size_t i : chosen) {
        const Bone& b = plan.bones[i];
        const std::string how = b.role.empty() ? b.name : b.role;
        if (b.name.empty())
            refuse("a bone of '" + m.path + "' (" + (b.role.empty() ? std::string("no role") : "role " + b.role) +
                       ") has no name, so no BoneAttachment can follow it",
                   "Name it in the model" + (b.role.empty()
                                                 ? std::string(".")
                                                 : ", or leave it out: {\"bones\": {\"" + how + "\": \"skip\"}}."));
        const bool socket = std::ranges::any_of(sockets, [&](const ModelSocket& s) { return s.name == b.name; });
        const auto found = find_attach_point(sk, sockets, b.name);
        if (socket || !found || found->node != b.node)
            refuse("the name '" + b.name + "' of a bone of '" + m.path + "' stands for " +
                       (socket ? "a socket" : "another node of the model") +
                       " first, so a BoneAttachment would not follow the bone",
                   std::string(socket ? "Rename the socket (the asset's import settings, rig.add_socket)"
                                      : "Give the two nodes different names in the model") +
                       ", or leave the bone out: {\"bones\": {\"" + b.name + "\": \"skip\"}}.");
    }

    std::map<int, std::size_t> chosenNode;
    for (std::size_t i : chosen) chosenNode[plan.bones[i].node] = i;
    auto parent_node = [&](int n) {
        for (int p = sk.nodes[std::size_t(n)].parent; p >= 0; p = sk.nodes[std::size_t(p)].parent)
            if (chosenNode.contains(p)) return p;
        return -1;
    };
    // The root: the pelvis among the bodies with no body above them, else the first of those.
    std::size_t root = chosen.front();
    bool rootFound = false;
    for (std::size_t i : chosen) {
        if (parent_node(plan.bones[i].node) >= 0) continue;
        if (!rootFound || plan.bones[i].role == "root") root = i;
        rootFound = true;
        if (plan.bones[i].role == "root") break;
    }
    std::map<int, int> bodyNode;
    auto add = [&](std::size_t bone, int parent) {
        Body b;
        b.bone = bone;
        b.parent = parent;
        b.name = "ragdoll_" + plan.bones[bone].name;
        bodyNode[plan.bones[bone].node] = int(plan.bodies.size());
        plan.bodies.push_back(std::move(b));
    };
    add(root, -1);
    for (std::size_t i : chosen) {
        if (i == root) continue;
        const int up = parent_node(plan.bones[i].node);
        add(i, up >= 0 ? bodyNode.at(up) : 0);  // `chosen` is in the skeleton's order: parents first
    }
}

// The bone a body points at: the next one of its limb or chain.
int next_bone(const SkeletonAsset& sk, const Plan& plan, const Bone& b) {
    static const std::map<std::string, std::vector<std::string>> kNext = {
        {"root", {"spine"}},         {"spine", {"spine", "neck"}}, {"neck", {"neck", "head"}},
        {"clavicle", {"arm_upper"}}, {"arm_upper", {"arm_lower"}}, {"arm_lower", {"hand"}},
        {"thigh", {"shin"}},         {"shin", {"foot"}},           {"foot", {"toe"}},
        {"tail", {"tail"}},          {"chain", {"chain"}}};
    const auto it = kNext.find(b.role);
    if (it == kNext.end()) return -1;
    for (const std::string& role : it->second)
        for (const Bone& o : plan.bones)
            if (o.role == role && (o.side == b.side || b.role == "root" || b.side.empty()) && below(sk, o.node, b.node))
                return o.node;
    return -1;
}

// A trunk rigged as one rigid piece leaves some of its bones without vertices while another holds them all: then each
// vertex of the pelvis and spine goes to the segment it is nearest to.
void spread_trunk(const SkeletonAsset& sk, const Plan& plan, const std::vector<Mat4>& globals,
                  std::vector<std::vector<Vec3>>& cloud) {
    std::vector<std::size_t> trunk;
    bool bare = false;
    for (std::size_t i = 0; i < plan.bodies.size(); ++i) {
        const std::string& role = plan.bones[plan.bodies[i].bone].role;
        if (role != "root" && role != "spine") continue;
        trunk.push_back(i);
        bare = bare || cloud[i].size() < 4;
    }
    if (!bare || trunk.size() < 2) return;
    auto head_of = [&](int n) { return globals[std::size_t(n)].transform_point({0, 0, 0}); };
    std::vector<std::pair<Vec3, Vec3>> segments;
    for (std::size_t i : trunk) {
        const Bone& bone = plan.bones[plan.bodies[i].bone];
        const int next = next_bone(sk, plan, bone);
        const SkelNode& node = sk.nodes[std::size_t(bone.node)];
        const Vec3 head = head_of(bone.node);
        segments.emplace_back(head, next >= 0 ? head_of(next) : head + node.axis * node.length);
    }
    std::vector<Vec3> all;
    for (std::size_t i : trunk) {
        all.insert(all.end(), cloud[i].begin(), cloud[i].end());
        cloud[i].clear();
    }
    for (const Vec3& p : all) {
        std::size_t best = 0;
        float near = 0.0f;
        for (std::size_t s = 0; s < segments.size(); ++s) {
            const Vec3 a = segments[s].first, ab = segments[s].second - a;
            const float t = clamp(dot(p - a, ab) / std::max(length_sq(ab), 1e-12f), 0.0f, 1.0f);
            const float d = length_sq(p - (a + ab * t));
            if (s == 0 || d < near) best = s, near = d;
        }
        cloud[trunk[best]].push_back(p);
    }
}

void fit_bodies(const Model& m, Plan& plan) {
    const SkeletonAsset& sk = *m.skeleton;
    auto head_of = [&](int n) { return m.globals[std::size_t(n)].transform_point({0, 0, 0}); };

    // Which body each node's vertices go to: its own, or the nearest above.
    std::vector<int> owner(sk.nodes.size(), -1);
    for (std::size_t i = 0; i < plan.bodies.size(); ++i)
        owner[std::size_t(plan.bones[plan.bodies[i].bone].node)] = int(i);
    std::vector<char> own(sk.nodes.size(), 0);
    for (const Body& b : plan.bodies) own[std::size_t(plan.bones[b.bone].node)] = 1;
    // Hair, a cape or a skirt without bodies does not shape the body it hangs from.
    std::vector<char> loose(sk.nodes.size(), 0);
    if (plan.creature != Creature::Chain)
        for (const Bone& b : plan.bones)
            if (b.role == "chain") loose[std::size_t(b.node)] = 1;
    for (int n : sk.order) {
        if (own[std::size_t(n)]) {
            loose[std::size_t(n)] = 0;
            continue;
        }
        const int p = sk.nodes[std::size_t(n)].parent;
        owner[std::size_t(n)] = p >= 0 && owner[std::size_t(p)] >= 0 ? owner[std::size_t(p)] : 0;
        if (p >= 0 && loose[std::size_t(p)]) loose[std::size_t(n)] = 1;
    }

    // The vertices of each body in the bind pose (model space): the body that moves most of each one.
    std::vector<std::vector<Vec3>> cloud(plan.bodies.size());
    const Pose rest = rest_pose(sk);
    std::vector<std::vector<Mat4>> palettes;
    for (std::size_t s = 0; s < sk.skins.size(); ++s) palettes.push_back(skin_palette(sk, rest, int(s)));
    Vec3 low{}, high{};
    bool any = false;
    for (std::size_t part = 0; part < sk.skinVertices.size(); ++part) {
        const SkinVertices& sv = sk.skinVertices[part];
        if (sv.skin < 0 || std::size_t(sv.skin) >= sk.skins.size()) continue;
        const std::vector<int>& joints = sk.skins[std::size_t(sv.skin)].joints;
        const std::vector<Mat4>& palette = palettes[std::size_t(sv.skin)];
        for (std::size_t v = 0; v < m.positions[part].size(); ++v) {
            Vec3 at{};
            float total = 0.0f;
            std::array<std::pair<int, float>, kSkinMaxInfluences> held{};
            int used = 0;
            for (int k = 0; k < sv.influence_count(); ++k) {
                const float w = sv.weight(v, k);
                const std::size_t j = sv.joint(v, k);
                if (!(w > 0.0f) || j >= palette.size() || j >= joints.size() || joints[j] < 0) continue;
                at = at + palette[j].transform_point(m.positions[part][v]) * w;
                total += w;
                if (loose[std::size_t(joints[j])]) continue;
                const int body = owner[std::size_t(joints[j])];
                int slot = 0;
                while (slot < used && held[std::size_t(slot)].first != body) ++slot;
                if (slot == used) held[std::size_t(used++)] = {body, 0.0f};
                held[std::size_t(slot)].second += w;
            }
            if (total <= 0.0f) continue;
            at = at * (1.0f / total);
            if (!std::isfinite(at.x + at.y + at.z)) continue;
            int best = 0;
            for (int i = 1; i < used; ++i)
                if (held[std::size_t(i)].second > held[std::size_t(best)].second) best = i;
            if (used) cloud[std::size_t(held[std::size_t(best)].first)].push_back(at);
            low = any ? min(low, at) : at;
            high = any ? max(high, at) : at;
            any = true;
        }
    }
    spread_trunk(sk, plan, m.globals, cloud);
    for (const Bone& b : plan.bones) {
        const Vec3 h = head_of(b.node);
        low = any ? min(low, h) : h;
        high = any ? max(high, h) : h;
        any = true;
    }
    const float size = std::max(length(high - low), 1e-4f);
    const float smallest = size * 0.004f;

    // The character's own axes from its rest pose: up, and left from where the bones of each side are.
    const Vec3 up{0, 1, 0};
    Vec3 sum[2]{};
    int count[2]{};
    for (const Bone& b : plan.bones) {
        if (b.side != "l" && b.side != "r") continue;
        const int s = b.side == "l" ? 0 : 1;
        sum[s] = sum[s] + head_of(b.node);
        ++count[s];
    }
    Vec3 left{1, 0, 0};
    if (count[0] && count[1]) {
        Vec3 d = sum[0] * (1.0f / float(count[0])) - sum[1] * (1.0f / float(count[1]));
        d.y = 0.0f;
        if (length(d) > size * 0.01f) left = normalize(d);
    }
    const Vec3 forward = cross(left, up);

    // The way up the trunk, from the pelvis to the neck or head: what the neutral poses of shoulders and hips stand on.
    Vec3 trunkUp = up;
    const Bone* pelvis = nullptr;
    const Bone* top = nullptr;
    for (const Bone& b : plan.bones) {
        if (b.role == "root" && !pelvis) pelvis = &b;
        if (b.role == "neck" || b.role == "head") top = top ? top : &b;
    }
    if (pelvis && top) {
        Vec3 d = head_of(top->node) - head_of(pelvis->node);
        d = d - left * dot(d, left);
        if (length(d) > size * 0.01f && normalize(d).y > 0.5f) trunkUp = normalize(d);
    }
    const Vec3 ahead = cross(left, trunkUp);

    for (std::size_t i = 0; i < plan.bodies.size(); ++i) {
        Body& body = plan.bodies[i];
        const Bone& bone = plan.bones[body.bone];
        const SkelNode& node = sk.nodes[std::size_t(bone.node)];
        body.head = head_of(bone.node);
        body.scale = scale_of(m.globals[std::size_t(bone.node)]);
        body.limits = bone_limits(plan.creature, bone.role);

        const int next = next_bone(sk, plan, bone);
        Vec3 children{};
        int childCount = 0;
        for (const Bone& o : plan.bones)
            if (sk.nodes[std::size_t(o.node)].parent == bone.node) children = children + head_of(o.node), ++childCount;
        Vec3 middle{};
        for (const Vec3& p : cloud[i]) middle = middle + p;
        if (!cloud[i].empty()) middle = middle * (1.0f / float(cloud[i].size()));
        // The segment before this one: from the nearest ancestor node that is not at the same place, whether it has a
        // body or not.
        Vec3 along{};
        for (int p = node.parent; p >= 0 && length(along) < smallest; p = sk.nodes[std::size_t(p)].parent)
            along = body.head - head_of(p);

        if (next >= 0)
            body.tail = head_of(next);
        else if (length(node.axis) > 0.5f && node.length > 0.0f)
            body.tail = body.head + node.axis * node.length;
        else if (childCount)
            body.tail = children * (1.0f / float(childCount));
        else if (!cloud[i].empty() && length(middle - body.head) > smallest)
            body.tail = body.head + (middle - body.head) * 2.0f;
        else
            body.tail = body.head + along * 0.5f;
        if (length(body.tail - body.head) < smallest) body.tail = body.head + up * (smallest * 2.0f);

        const Vec3 f = body.limits.flexTo;
        body.frame = joint_frame(body.limits, body.tail - body.head, body.parent >= 0 ? along : Vec3{},
                                 left * f.x + up * f.y + forward * f.z, up, left);
        body.place = {body.head, body.frame.x, body.frame.y, body.frame.z, {}};
        body.rest = body.neutral = quat_of_basis(body.frame.x, body.frame.y, body.frame.z);
        const Vec3 mid = body.limits.neutral;
        if (length_sq(mid) > 0.0f && (bone.side == "l" || bone.side == "r")) {
            const Vec3 out = bone.side == "l" ? left : left * -1.0f;
            const JointFrame middleOfRange =
                joint_frame(body.limits, out * mid.x + trunkUp * mid.y + ahead * mid.z, Vec3{}, ahead, trunkUp, left);
            body.neutral = quat_of_basis(middleOfRange.x, middleOfRange.y, middleOfRange.z);
        }

        body.points.reserve(cloud[i].size());
        for (const Vec3& p : cloud[i]) {
            const Vec3 d = p - body.head;
            body.points.push_back({dot(d, body.frame.x), dot(d, body.frame.y), dot(d, body.frame.z)});
        }
        using ragdoll_fit::Choice;
        const Choice choice = bone.forced == Override::Box                  ? Choice::Box
                              : bone.forced == Override::Capsule            ? Choice::Capsule
                              : bone.role == "hand" || bone.role == "foot"  ? Choice::Box
                              : bone.role == "root" || bone.role == "spine" ? Choice::ShapeOfBlock
                                                                            : Choice::Capsule;
        body.place.shape = ragdoll_fit::fit(body.points, length(body.tail - body.head), choice, smallest);
    }

    // A piece of the trunk whose own vertices do not show how wide it is (none, or only a flat slice) is as wide as the
    // nearest one that does.
    auto trunk = [&](std::size_t i) {
        const std::string& role = plan.bones[plan.bodies[i].bone].role;
        return role == "root" || role == "spine";
    };
    std::vector<char> wide(plan.bodies.size(), 0);
    for (std::size_t i = 0; i < plan.bodies.size(); ++i) {
        const Vec3 half = plan.bodies[i].place.shape.half;
        wide[i] = cloud[i].size() >= 4 && std::min(half.x, half.z) >= 0.25f * std::max(half.x, half.z);
    }
    for (std::size_t i = 0; i < plan.bodies.size(); ++i) {
        if (!trunk(i) || wide[i]) continue;
        Body& body = plan.bodies[i];
        int donor = -1;
        float nearest = 0.0f;
        for (std::size_t k = 0; k < plan.bodies.size(); ++k) {
            const float d = length_sq(plan.bodies[k].head - body.head);
            if (trunk(k) && wide[k] && (donor < 0 || d < nearest)) donor = int(k), nearest = d;
        }
        if (donor < 0) continue;
        const ragdoll_fit::Shape& from = plan.bodies[std::size_t(donor)].place.shape;
        ragdoll_fit::Shape& s = body.place.shape;
        const float half = std::max(length(body.tail - body.head) * 0.5f, smallest);
        s.box = plan.bones[body.bone].forced == Override::Capsule ? false : from.box;
        s.center = {from.center.x, half, from.center.z};
        s.radius = from.box ? std::min(from.half.x, from.half.z) : from.radius;
        s.half = from.box ? Vec3{from.half.x, half, from.half.z} : Vec3{s.radius, half, s.radius};
        s.height = std::max(half * 2.0f, s.radius * 2.0f);
    }

    std::vector<ragdoll_fit::Placed> parts;
    std::vector<std::pair<int, int>> joined;
    for (std::size_t i = 0; i < plan.bodies.size(); ++i) {
        parts.push_back(plan.bodies[i].place);
        if (plan.bodies[i].parent >= 0) joined.emplace_back(plan.bodies[i].parent, int(i));
    }
    for (auto [a, b] : ragdoll_fit::separate(parts, joined, size * 0.001f))
        plan.warnings.push_back("'" + plan.bodies[std::size_t(a)].name + "' and '" + plan.bodies[std::size_t(b)].name +
                                "' still overlap in the bind pose (they do not collide with each other); edit a "
                                "Collider3D if it matters");
    for (std::size_t i = 0; i < parts.size(); ++i) plan.bodies[i].place = parts[i];

    // Mass shares: each bone brings its role's share to the body that carries it.
    std::map<std::string, int> links;
    for (const Bone& b : plan.bones)
        if (in_chain(b.role)) ++links[b.role];
    for (const Bone& b : plan.bones) {
        const int body = owner[std::size_t(b.node)];
        if (b.role.empty()) {
            if (own[std::size_t(b.node)])
                plan.bodies[std::size_t(body)].share += bone_limits(plan.creature, "").massShare;
        } else {
            const float share = bone_limits(plan.creature, b.role).massShare;
            plan.bodies[std::size_t(body)].share += in_chain(b.role) ? share / float(links[b.role]) : share;
        }
        if (!own[std::size_t(b.node)]) plan.bodies[std::size_t(body)].merged.push_back(b.name);
    }
    for (Body& b : plan.bodies) b.share = std::max(b.share, 0.005f);
}

// The direct children of `e` this command made.
std::vector<Entity> own_bodies(const World& w, Entity e) {
    std::vector<Entity> out;
    for (Entity c : w.children(e)) {
        const Collider3D* col = w.get<Collider3D>(c);
        if (col && col->noCollideGroup.starts_with(kGroup) && w.get<BoneAttachment>(c) && w.get<RigidBody3D>(c) &&
            !w.pending_destroy(c))
            out.push_back(c);
    }
    return out;
}

Json run(Engine::Impl& I, const char* name, const Json& args) {
    CommandResult r = I.commands.call(name, args);
    if (!r.ok) {
        auto text = [&](const char* k) {
            return r.error.is_object() && r.error.contains(k) && r.error[k].is_string() ? r.error[k].get<std::string>()
                                                                                        : std::string();
        };
        throw CommandError(text("code"), text("message") + " (in " + name + ")", text("hint"));
    }
    return r.result;
}

Json line(const char* command, Json args) { return Json::object({{"command", command}, {"args", std::move(args)}}); }

Json numbers(Vec3 v) { return Json::array({tidy(v.x), tidy(v.y), tidy(v.z)}); }

// What the user hung from a body the command made (a weapon, an effect).
struct Hung {
    std::string id, body, bone;
    bool attached = false;  // by its own BoneAttachment, so its Transform is not what places it
    Json transform;         // as it was, to put back exactly
};

// "'post'", or the id of an entity without a name: what a warning calls it.
std::string called(const World& w, Entity e) {
    const std::string& name = w.info(e).name;
    return "'" + (name.empty() ? w.id_of(e) : name) + "'";
}

// A field somewhere in the scene that names an old body: it names the new body of the same bone afterwards.
struct Pointer {
    std::string owner, component, field, body, bone;
    std::string ownerCalled, bodyCalled;  // as a warning names them
    bool set = false;                     // it names a new body now
};

// Every Entity field outside the old bodies that names one of them (a Joint3D tied to a hand, a script's target).
std::vector<Pointer> pointers_to(const World& w, const std::vector<Entity>& old) {
    std::vector<Pointer> out;
    if (old.empty()) return out;
    for (Entity e : w.entities()) {
        if (w.pending_destroy(e) || std::ranges::find(old, e) != old.end()) continue;
        for (const TypeInfo* type : TypeRegistry::global().all()) {
            const void* obj = w.get(e, *type);
            if (!obj) continue;
            for (const FieldInfo& f : type->fields) {
                if (f.kind != FieldKind::Entity || !f.serialized || f.readOnly) continue;
                const Entity to = *static_cast<const Entity*>(f.ptr(obj));
                if (std::ranges::find(old, to) == old.end()) continue;
                out.push_back({w.id_of(e), type->name, f.name, w.id_of(to), w.get<BoneAttachment>(to)->bone,
                               called(w, e), called(w, to)});
            }
        }
    }
    return out;
}

// Destroys the old bodies and spawns the new ones, moving what hangs from them and what names them; all or nothing.
void swap_bodies(Engine::Impl& I, Entity e, const std::vector<Entity>& old, const Plan& plan, std::vector<Json>& specs,
                 Json& out) {
    const std::string id = I.world.id_of(e);
    std::vector<Hung> hung;
    Json oldIds = Json::array();
    for (Entity c : old) {
        oldIds.push_back(I.world.id_of(c));
        for (Entity k : I.world.children(c)) {
            if (I.world.pending_destroy(k)) continue;
            Hung h{I.world.id_of(k), I.world.id_of(c), I.world.get<BoneAttachment>(c)->bone};
            const BoneAttachment* own = I.world.get<BoneAttachment>(k);
            h.attached = own && own->enabled;
            if (const Transform* t = I.world.get<Transform>(k))
                h.transform = {{"position", {t->position.x, t->position.y, t->position.z}},
                               {"rotation", {t->rotation.x, t->rotation.y, t->rotation.z}},
                               {"scale", {t->scale.x, t->scale.y, t->scale.z}}};
            hung.push_back(std::move(h));
        }
    }
    std::vector<Pointer> pointers = pointers_to(I.world, old);
    // A joint the user put on a body ties that body to something else: it goes with the body it is on.
    for (Entity c : old) {
        const Joint3D* joint = I.world.get<Joint3D>(c);
        if (joint && !joint->connected.is_null() && I.world.alive(joint->connected) &&
            std::ranges::find(old, joint->connected) == old.end())
            out["warnings"].push_back("the Joint3D of " + called(I.world, c) + " to " +
                                      called(I.world, joint->connected) +
                                      " is not carried over: add it to the new body");
    }
    auto name_it = [](const Pointer& p, const std::string& body) {
        return line("scene.set_component",
                    {{"id", p.owner}, {"component", p.component}, {"fields", {{p.field, body}}}});
    };
    auto move = [](const std::string& what, const std::string& to, bool keepWorld) {
        return Json{{"id", what}, {"parent", to}, {"keepWorldTransform", keepWorld}};
    };

    Json saved;
    std::vector<std::string> made;
    bool added = false;  // the Ragdoll component
    // The calls that take back what was done so far.
    auto take_back = [&] {
        Json calls = Json::array();
        for (const Hung& h : hung) calls.push_back(line("scene.set_parent", move(h.id, id, false)));
        for (const std::string& m : made) calls.push_back(line("scene.destroy", {{"id", m}}));
        if (added) calls.push_back(line("scene.remove_component", {{"id", id}, {"component", "Ragdoll"}}));
        if (saved.is_object())
            calls.push_back(line("scene.paste_entities", {{"text", saved["text"]}, {"keepParents", true}}));
        for (const Hung& h : hung) {
            calls.push_back(line("scene.set_parent", move(h.id, h.body, false)));
            if (h.transform.is_object())
                calls.push_back(
                    line("scene.set_component", {{"id", h.id}, {"component", "Transform"}, {"fields", h.transform}}));
        }
        for (const Pointer& p : pointers)
            if (saved.is_object()) calls.push_back(name_it(p, p.body));
        return calls;
    };
    auto call = [&](const Json& c) { return run(I, c["command"].get_ref<const std::string&>().c_str(), c["args"]); };

    // What hangs from a body waits under the character, where it keeps its place in the world.
    update_bone_attachments(I.world);
    std::size_t lifted = 0;
    try {
        for (; lifted < hung.size(); ++lifted)
            run(I, "scene.set_parent", move(hung[lifted].id, id, !hung[lifted].attached));
        if (!old.empty()) {
            saved = run(I, "scene.copy_entities", {{"ids", oldIds}});
            for (const Json& oldId : oldIds) run(I, "scene.destroy", {{"id", oldId}});
        }
        std::map<std::string, std::string> byBone;
        for (std::size_t i = 0; i < specs.size(); ++i) {
            const int parent = plan.bodies[i].parent;
            if (parent >= 0) {
                Json& joint = specs[i]["components"]["Joint3D"];
                joint["connected"] = joint["referenceBody"] = made[std::size_t(parent)];
            }
            made.push_back(run(I, "scene.spawn", specs[i])["id"].get<std::string>());
            out["bodies"][i]["id"] = made.back();
            byBone[plan.bones[plan.bodies[i].bone].name] = made.back();
        }
        // What makes the character able to go limp; one it already has keeps its settings.
        if (!std::as_const(I.world).get<Ragdoll>(e)) {
            const Animator* animator = std::as_const(I.world).get<Animator>(e);
            Json fields = Json::object();
            if (animator && !animator->state.empty()) fields["resumeState"] = animator->state;
            run(I, "scene.set_component", {{"id", id}, {"component", "Ragdoll"}, {"fields", fields}});
            added = true;
        }
        if (!hung.empty()) {
            update_bone_attachments(I.world);
            Json kept = Json::array();
            for (const Hung& h : hung) {
                const auto to = byBone.find(h.bone);
                if (to != byBone.end()) run(I, "scene.set_parent", move(h.id, to->second, !h.attached));
                kept.push_back({{"id", h.id}, {"parent", to != byBone.end() ? to->second : id}});
            }
            out["kept"] = std::move(kept);
        }
        for (Pointer& p : pointers) {
            const auto to = byBone.find(p.bone);
            if (to == byBone.end()) {
                out["warnings"].push_back(p.component + "." + p.field + " of " + p.ownerCalled + " named " +
                                          p.bodyCalled + ", and bone '" + p.bone +
                                          "' has no body now: it names nothing");
                continue;
            }
            const Json c = name_it(p, to->second);
            run(I, "scene.set_component", c["args"]);
            p.set = true;
        }
    } catch (const CommandError&) {  // all or nothing: the scene goes back to what it held
        hung.resize(std::min(hung.size(), lifted));
        for (const Json& c : take_back()) call(c);
        throw;
    }
    out["replaced"] = std::move(oldIds);
    out["undo"] = take_back();
}

Json ragdoll_create(Engine::Impl& I, const Json& a) {
    const Entity e = need_entity(I.world, a, "entity");
    const std::string id = I.world.id_of(e);
    const bool replace = a.value("replace", false), dryRun = a.value("dryRun", false);
    double wanted = 0.0;
    if (a.contains("mass") && !a["mass"].is_null()) {
        wanted = a["mass"].is_number() ? a["mass"].get<double>() : 0.0;
        if (!(wanted > 0.0) || wanted > kHeaviest)
            refuse("/mass: expected a mass in kilograms over 0 and up to 1000000",
                   "Leave it out to have it from the size.");
    }
    const std::vector<Entity> old = own_bodies(I.world, e);
    if (const Ragdoll* r = std::as_const(I.world).get<Ragdoll>(e);
        r && r->state != RagdollState::Animated && !old.empty() && !dryRun)
        refuse("'" + id + "' is limp or getting up: its bodies cannot be swapped now",
               "Set Ragdoll.state to \"animated\" (or let it get up) and run it again.");
    if (!old.empty() && !replace && !dryRun)
        refuse("'" + id + "' already has a ragdoll (" + std::to_string(old.size()) + " bodies)",
               "Pass \"replace\": true to make it again: only the bodies this command made are swapped.");

    const Mat4 world = I.world.world_matrix(e);
    if (dot(cross(world.transform_dir({1, 0, 0}), world.transform_dir({0, 1, 0})), world.transform_dir({0, 0, 1})) <
        0.0f)
        refuse("'" + id + "' is mirrored (a negative scale, its own or a parent's): physics bodies cannot be mirrored",
               "Give it and its parents a positive Transform.scale; to mirror the character, mirror the model file.");
    const Vec3 size{length(world.transform_dir({1, 0, 0})), length(world.transform_dir({0, 1, 0})),
                    length(world.transform_dir({0, 0, 1}))};
    if (!(size.x > 1e-6f && size.y > 1e-6f && size.z > 1e-6f))
        refuse("'" + id + "' has a world scale of 0, so its bodies would have no size", "Set Transform.scale first.");
    if (std::max({size.x, size.y, size.z}) > 1.01f * std::min({size.x, size.y, size.z}))
        refuse(std::format("'{}' is not scaled the same on every axis ({:.3g}, {:.3g}, {:.3g}): the capsules of its "
                           "bodies would not fit it",
                           id, size.x, size.y, size.z),
               "Give its Transform.scale (and its parents') one value on x, y and z; to make a model wider or taller, "
               "change the model file.");

    const Model model = load_model(I.world, e);
    Plan plan;
    choose_bodies(model, a, plan);
    fit_bodies(model, plan);

    const Animator* animator = std::as_const(I.world).get<Animator>(e);
    if (!animator)
        plan.warnings.push_back("'" + id +
                                "' has no Animator, so its bodies are hit boxes only and it cannot go limp: "
                                "add an Animator with its model");

    // Masses: what was asked, or the fitted volumes in the world as flesh.
    double volume = 0.0, shares = 0.0;
    const float thinner = std::min({size.x, size.y, size.z});
    const bool tiny = std::ranges::any_of(plan.bodies, [&](const Body& b) {
        const ragdoll_fit::Shape& s = b.place.shape;
        return (s.box ? std::min({s.half.x, s.half.y, s.half.z}) : s.radius) * thinner < kThinnest;
    });
    if (tiny)
        plan.warnings.push_back(
            "some bodies are under 4 mm thick in the world, too small for the physics solver to hold "
            "their joint limits when they fall: check '" +
            id + "' Transform.scale");
    for (const Body& b : plan.bodies) {
        const float v = ragdoll_fit::volume(b.place.shape);
        volume += double(v) * double(size.x) * double(size.y) * double(size.z);
        shares += double(b.share);
    }
    const double total = wanted > 0.0 ? wanted : std::max(0.1, double(kFlesh) * volume);
    double given = 0.0;
    bool capped = false;
    for (Body& b : plan.bodies) {
        const double mass = total * double(b.share) / shares;
        capped = capped || mass > kHeaviest;
        b.mass = float(tidy(std::clamp(mass, kLightest, kHeaviest)));
        given += double(b.mass);
    }
    if (capped) plan.warnings.push_back("a body is capped at 1000000 kg, the most RigidBody3D.mass holds");

    const std::string group = std::string(kGroup) + id;
    Json bodies = Json::array(), joints = Json::array(), merged = Json::object();
    std::vector<Json> specs;
    for (std::size_t i = 0; i < plan.bodies.size(); ++i) {
        const Body& b = plan.bodies[i];
        const Bone& bone = plan.bones[b.bone];
        const ragdoll_fit::Shape& s = b.place.shape;
        const float unit = 1.0f / std::max(b.scale, 1e-6f);  // model units -> the entity's own

        const Mat4& g = model.globals[std::size_t(bone.node)];
        const Vec3 bx = normalize(g.transform_dir({1, 0, 0})), by = normalize(g.transform_dir({0, 1, 0})),
                   bz = normalize(g.transform_dir({0, 0, 1}));
        auto in_bone = [&](Vec3 v) { return Vec3{dot(v, bx), dot(v, by), dot(v, bz)}; };
        // Under a mirrored bone the turn is still a rotation, and the attachment mirrors the body back.
        const bool mirrored = dot(cross(bx, by), bz) < 0.0f;
        const Vec3 tx = in_bone(b.frame.x), ty = in_bone(b.frame.y);
        const Vec3 turn = quat_of_basis(tx, ty, cross(tx, ty)).to_euler_deg();
        const Vec3 pose = b.rest.to_euler_deg();

        Json collider = {
            {"shape", s.box ? "box" : "capsule"}, {"offset", numbers(s.center * unit)}, {"noCollideGroup", group}};
        Json info = {{"name", b.name},
                     {"bone", bone.name},
                     {"role", bone.role},
                     {"side", bone.side},
                     {"shape", s.box ? "box" : "capsule"},
                     {"mass", tidy(b.mass)}};
        if (s.box) {
            collider["size"] = numbers(s.half * (2.0f * unit));
            info["size"] = collider["size"];
        } else {
            collider["radius"] = tidy(s.radius * unit);
            collider["height"] = tidy(s.height * unit);
            info["radius"] = collider["radius"];
            info["height"] = collider["height"];
        }
        bodies.push_back(info);

        Json components = {{"Transform",
                            {{"position", numbers(b.head)},
                             {"rotation", numbers(pose)},
                             {"scale", numbers({b.scale, b.scale, b.scale})}}},
                           {"RigidBody3D", {{"type", "dynamic"}, {"mass", tidy(b.mass)}, {"chainDrag", 0}}},
                           {"Collider3D", std::move(collider)},
                           {"BoneAttachment", {{"bone", bone.name}, {"rotation", numbers(turn)}}}};
        if (!I.world.get<Animator>(e)) components["BoneAttachment"]["target"] = id;
        if (mirrored) components["BoneAttachment"]["scale"] = Json::array({1, 1, -1});

        if (b.parent >= 0) {
            const Body& p = plan.bodies[std::size_t(b.parent)];
            const Vec3 d = b.head - p.head;
            const Vec3 at =
                Vec3{dot(d, p.frame.x), dot(d, p.frame.y), dot(d, p.frame.z)} * (1.0f / std::max(p.scale, 1e-6f));
            Json joint = {{"type", b.limits.hinge ? "hinge" : "ball"},
                          {"anchor", Json::array({0, 0, 0})},
                          {"autoAnchor", false},
                          {"connectedAnchor", numbers(at)}};
            if (b.limits.hinge) {
                joint["axis"] = Json::array({1, 0, 0});
                joint["useLimits"] = true;
                joint["lowerLimit"] = tidy(b.frame.lower);
                joint["upperLimit"] = tidy(b.frame.upper);
            } else {
                joint["axis"] = Json::array({0, 1, 0});
                joint["swingAxis"] = Json::array({1, 0, 0});
                joint["swingLimit"] = b.limits.swing;
                joint["swingLimit2"] = b.limits.swing2;
                joint["twistLowerLimit"] = -b.limits.twist;
                joint["twistUpperLimit"] = b.limits.twist;
            }
            Json row = joint;
            row["name"] = b.name;
            row["connected"] = p.name;
            row.erase("anchor");
            row.erase("autoAnchor");
            joints.push_back(std::move(row));
            // The pose angles and limits are measured from (the layout of Joint3D.reference), taken from the rest pose and
            // not from whatever pose the character is first let go in.
            const Quat q = normalize(p.rest.conjugate() * b.neutral);
            auto fine = [](float v) { return std::round(double(v) * 1e6) / 1e6; };
            const Json& a3 = joint["axis"];
            const Json& c3 = joint["connectedAnchor"];
            joint["reference"] =
                Json::array({1, int(b.limits.hinge ? JointType3D::Hinge : JointType3D::Ball), a3[0], a3[1], a3[2], 0, 0,
                             0, c3[0], c3[1], c3[2], 0, fine(q.x), fine(q.y), fine(q.z), fine(q.w), 0, 0});
            components["Joint3D"] = std::move(joint);
        }
        specs.push_back({{"name", b.name}, {"parent", id}, {"components", std::move(components)}});
        if (!b.merged.empty()) merged[bone.name] = b.merged;
    }

    Json out = {{"entity", id},
                {"model", model.path},
                {"dryRun", dryRun},
                {"bodies", std::move(bodies)},
                {"joints", std::move(joints)},
                {"totalMass", tidy(given)},
                {"merged", std::move(merged)},
                {"warnings", plan.warnings}};
    if (!plan.skipped.empty()) out["skipped"] = plan.skipped;
    if (dryRun) return out;
    swap_bodies(I, e, old, plan, specs, out);
    return out;
}

}  // namespace

void register_ragdoll_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"ragdoll.create", "Give a character with a skeleton its ragdoll: bodies and joints on its bones.",
         "Adds one child entity per bone that matters, named ragdoll_<bone>, with RigidBody3D, a capsule or box "
         "Collider3D fitted to the vertices the bone moves, a Joint3D to the body above it with the limits of its role "
         "(knees and elbows are hinges that do not bend backwards) and a BoneAttachment, so the bodies follow the "
         "animation as kinematic hit boxes. They do not collide with each other. The entity also gets a Ragdoll "
         "component (one it has keeps its settings), so ragdoll.activate makes it go limp and ragdoll.recover gets "
         "it up. A rig.create skeleton is read by its roles; other skeletons by their bone names. Chain bones (hair, a "
         "cape, a skirt) get no body unless `bones` asks for one. `bones` overrides by "
         "role or bone name: \"skip\", \"box\" or \"capsule\". Without `mass` it comes from the size. A second run "
         "needs `replace`, which keeps what you hung from the old bodies (`kept`). The result lists bodies, joints, "
         "masses, merged bones and warnings; `undo` holds the calls "
         "that take it back. Example: ragdoll.create {\"entity\": \"hero\", \"mass\": 75, \"bones\": {\"hand\": "
         "\"skip\"}}" FA_COMMAND_DETAILS "",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a skinned glTF model: its Animator model or MeshRenderer mesh."},
               "mass":{"type":"number","description":"Mass of the whole body in kg. Default: the volume of the fitted shapes, in world size, as flesh (985 kg/m3)."},
               "bones":{"type":"object","description":"Per role (\"hand\", \"spine\") or bone name: \"skip\" (no body, it goes with its parent), \"box\" or \"capsule\". A bone name wins over its role."},
               "replace":{"type":"boolean","description":"Swap the bodies an earlier ragdoll.create made; other children stay, and what hangs from an old body moves to the new body of its bone (or to the entity) without moving in the world. Default false."},
               "dryRun":{"type":"boolean","description":"Only say what it would make."}}})"),
         false, "scene"},
        [&I](const Json& a) { return ragdoll_create(I, a); });
    declare_command_capabilities(I.commands, {{"ragdoll.create", capability_sets::changes_state()}});
}

}  // namespace fa
