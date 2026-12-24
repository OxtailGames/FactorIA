// The VRM importer's bones, spring bones, expressions, look-at and first-person flags (vrm_import.h;
// docs/assets/ASSETS_CHARACTERS.md, "VRM").
#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <set>

#include "fa/core/strings.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/skeleton.h"
#include "vrm_import.h"

namespace fa::vrm_detail {

namespace {

// Caps on what a file may ask for; each is far above any real character.
constexpr std::size_t kMaxExpressions = 256;
constexpr std::size_t kMaxBinds = 4096;  // per expression
constexpr std::size_t kMaxSprings = 1024;
constexpr std::size_t kMaxSpringJoints = 4096;  // per spring or bone group
constexpr std::size_t kMaxColliders = 128;      // every bone of every chain tests every collider

struct BoneRole {
    const char* vrm;
    const char* role;
    const char* side;
};

// VRM 1.0 humanoid bone -> the role the retarget reads. The jaw and the fingers have no role in the humanoid template.
constexpr BoneRole kBoneRoles[] = {{"hips", "root", ""},
                                   {"neck", "neck", ""},
                                   {"head", "head", ""},
                                   {"leftShoulder", "clavicle", "l"},
                                   {"rightShoulder", "clavicle", "r"},
                                   {"leftUpperArm", "arm_upper", "l"},
                                   {"rightUpperArm", "arm_upper", "r"},
                                   {"leftLowerArm", "arm_lower", "l"},
                                   {"rightLowerArm", "arm_lower", "r"},
                                   {"leftHand", "hand", "l"},
                                   {"rightHand", "hand", "r"},
                                   {"leftUpperLeg", "thigh", "l"},
                                   {"rightUpperLeg", "thigh", "r"},
                                   {"leftLowerLeg", "shin", "l"},
                                   {"rightLowerLeg", "shin", "r"},
                                   {"leftFoot", "foot", "l"},
                                   {"rightFoot", "foot", "r"},
                                   {"leftToes", "toe", "l"},
                                   {"rightToes", "toe", "r"}};

constexpr const char* kRequiredBones[] = {"hips",          "spine",        "head",          "leftUpperLeg",
                                          "rightUpperLeg", "leftLowerLeg", "rightLowerLeg", "leftFoot",
                                          "rightFoot",     "leftUpperArm", "rightUpperArm", "leftLowerArm",
                                          "rightLowerArm", "leftHand",     "rightHand"};

Json& object_of(std::vector<Json>& extras, int node) {
    Json& e = extras[std::size_t(node)];
    if (!e.is_object()) e = Json::object();
    return e;
}

Json triple(Vec3 v, int decimals) {
    return Json::array({rounded(v.x, decimals), rounded(v.y, decimals), rounded(v.z, decimals)});
}

// The longest column of the 3x3 part: what a length of the node's frame becomes, at most.
float largest_scale(const Mat4& m) {
    float out = 0.0f;
    for (int c = 0; c < 3; ++c) out = std::max(out, length(Vec3{m.at(c, 0), m.at(c, 1), m.at(c, 2)}));
    return out;
}

}  // namespace

std::map<std::string, int> read_humanoid(VrmFile& file) {
    std::map<std::string, int> out;
    std::set<int> taken;
    const std::size_t nodes = file.nodeNames.size();
    auto add = [&](const std::string& bone, const Json& node) {
        if (bone.empty()) return;
        const int n = index_of(node, nodes);
        if (n < 0) {
            file.warn("humanoid bone '" + bone + "' names a node the file does not have; it was left out.");
            return;
        }
        if (!taken.insert(n).second) {
            file.warn("humanoid bone '" + bone + "' names node '" + file.nodeNames[std::size_t(n)] +
                      "', which is already another bone; it was left out.");
            return;
        }
        out.emplace(bone, n);
    };
    const Json& bones = at(at(file.vrm, "humanoid"), "humanBones");
    if (file.v1 && bones.is_object()) {
        for (auto it = bones.begin(); it != bones.end() && out.size() < 64; ++it)
            add(text_of(Json(it.key()), 40), at(it.value(), "node"));
    } else if (!file.v1) {
        // 0.x names the thumb's three bones proximal, intermediate, distal; 1.0 metacarpal, proximal, distal.
        for (std::size_t i = 0; i < std::min<std::size_t>(size_of(bones), 256); ++i) {
            std::string bone = text_of(at(at(bones, i), "bone"), 40);
            for (const std::string side : {"left", "right"}) {
                if (bone == side + "ThumbProximal")
                    bone = side + "ThumbMetacarpal";
                else if (bone == side + "ThumbIntermediate")
                    bone = side + "ThumbProximal";
            }
            add(bone, at(at(bones, i), "node"));
        }
    }
    std::vector<std::string> missing;
    for (const char* bone : kRequiredBones)
        if (!out.count(bone)) missing.emplace_back(bone);
    if (!missing.empty())
        file.warn("The humanoid lacks " + join(missing, ", ") +
                  ": clips of other characters will not move those parts.");
    return out;
}

void tag_bones(const std::map<std::string, int>& bones, bool eyes, std::vector<Json>& extras) {
    auto tag = [&](int node, const char* role, int index, const char* side) {
        Json& e = object_of(extras, node);
        e["role"] = role;
        if (index) e["index"] = index;
        if (*side) e["side"] = side;
    };
    for (const BoneRole& r : kBoneRoles)
        if (const auto it = bones.find(r.vrm); it != bones.end()) tag(it->second, r.role, 0, r.side);
    // The spine is a chain: index 1..N from the hips up, none when there is one bone (as rig.bake writes it).
    std::vector<int> spine;
    for (const char* name : {"spine", "chest", "upperChest"})
        if (const auto it = bones.find(name); it != bones.end()) spine.push_back(it->second);
    for (std::size_t k = 0; k < spine.size(); ++k) tag(spine[k], "spine", spine.size() > 1 ? int(k) + 1 : 0, "");
    if (!eyes) return;
    if (const auto it = bones.find("leftEye"); it != bones.end()) tag(it->second, "eye", 0, "l");
    if (const auto it = bones.find("rightEye"); it != bones.end()) tag(it->second, "eye", 0, "r");
}

std::vector<Expression> read_expressions(VrmFile& file) {
    std::vector<Expression> out;
    std::map<std::string, int> used;
    const std::size_t nodes = file.nodeNames.size();
    const std::size_t meshes = file.data->meshes_count;

    auto binds_of = [&](const Json& list, Expression& e, const char* who, std::size_t of, float full) {
        for (std::size_t i = 0; i < std::min(size_of(list), kMaxBinds); ++i) {
            const Json& b = at(list, i);
            Expression::Bind bind;
            const int owner = index_of(at(b, who), of);
            (file.v1 ? bind.node : bind.mesh) = owner;
            bind.target = index_of(at(b, "index"), 100000);
            bind.weight = number(at(b, "weight"), full, 0.0f, full) / full;
            if (owner < 0 || bind.target < 0) {
                file.warn("expression '" + e.name + "' has a bind to a mesh or target the file does not have.");
                continue;
            }
            e.binds.push_back(bind);
        }
    };
    auto add = [&](const std::string& name, const Json& j) {
        if (out.size() >= kMaxExpressions) {
            file.warn(std::format("Only the first {} expressions were read.", kMaxExpressions));
            return;
        }
        Expression e;
        e.name = unique_name(name.empty() ? "expression" : name, used);
        if (file.v1) {
            binds_of(at(j, "morphTargetBinds"), e, "node", nodes, 1.0f);
            e.materialBinds = int(std::min<std::size_t>(
                size_of(at(j, "materialColorBinds")) + size_of(at(j, "textureTransformBinds")), 100000));
        } else {
            binds_of(at(j, "binds"), e, "mesh", meshes, 100.0f);
            e.materialBinds = int(std::min<std::size_t>(size_of(at(j, "materialValues")), 100000));
        }
        const Json& binary = at(j, "isBinary");
        e.binary = binary.is_boolean() && binary.get<bool>();
        for (const char* key : {"overrideBlink", "overrideLookAt", "overrideMouth"}) {
            const std::string mode = text_of(at(j, key), 10);  // "none", "block" or "blend"; 1.0 only
            if (file.v1 && !mode.empty() && mode != "none") e.overrides = true;
        }
        out.push_back(std::move(e));
    };

    if (file.v1) {
        const Json& expressions = at(file.vrm, "expressions");
        const Json& preset = at(expressions, "preset");
        for (const char* name : {"happy", "angry", "sad", "relaxed", "surprised", "aa", "ih", "ou", "ee", "oh", "blink",
                                 "blinkLeft", "blinkRight", "lookUp", "lookDown", "lookLeft", "lookRight", "neutral"})
            if (const Json& j = at(preset, name); j.is_object()) add(name, j);
        const Json& custom = at(expressions, "custom");
        if (custom.is_object())
            for (auto it = custom.begin(); it != custom.end() && out.size() < kMaxExpressions; ++it)
                add(text_of(Json(it.key()), 80), it.value());
    } else {
        // The 0.x preset names -> the 1.0 ones, which are what Face and LipSync read.
        constexpr std::array<std::array<const char*, 2>, 18> kPresets{{{"neutral", "neutral"},
                                                                       {"a", "aa"},
                                                                       {"i", "ih"},
                                                                       {"u", "ou"},
                                                                       {"e", "ee"},
                                                                       {"o", "oh"},
                                                                       {"blink", "blink"},
                                                                       {"blink_l", "blinkLeft"},
                                                                       {"blink_r", "blinkRight"},
                                                                       {"joy", "happy"},
                                                                       {"angry", "angry"},
                                                                       {"sorrow", "sad"},
                                                                       {"fun", "relaxed"},
                                                                       {"lookup", "lookUp"},
                                                                       {"lookdown", "lookDown"},
                                                                       {"lookleft", "lookLeft"},
                                                                       {"lookright", "lookRight"},
                                                                       {"surprised", "surprised"}}};
        const Json& groups = at(at(file.vrm, "blendShapeMaster"), "blendShapeGroups");
        const std::size_t count = std::min<std::size_t>(size_of(groups), kMaxExpressions * 2);
        std::set<std::string> presets;  // the presets some group names as such
        for (std::size_t i = 0; i < count; ++i) presets.insert(to_lower(text_of(at(at(groups, i), "presetName"), 40)));
        for (std::size_t i = 0; i < count; ++i) {
            const Json& g = at(groups, i);
            std::string preset = to_lower(text_of(at(g, "presetName"), 40));
            std::string name = text_of(at(g, "name"), 80);
            // A group of no preset ("unknown") is often called like one ("Surprised"): it is that one, unless a group
            // already has the preset.
            if (const std::string low = to_lower(name);
                !std::any_of(kPresets.begin(), kPresets.end(), [&](const auto& p) { return preset == p[0]; }) &&
                !presets.count(low))
                preset = low;
            for (const auto& [from, to] : kPresets)
                if (preset == from) name = to;
            add(name, g);
        }
    }
    return out;
}

Look read_look(VrmFile& file) {
    Look out;
    // Degrees; a range map's input is the angle to the target, its output what the eye does with it.
    auto field = [&](const Json& map, const char* key, float fallback) {
        return number(at(map, key), fallback, 0.0f, 180.0f);
    };
    if (file.v1) {
        const Json& look = at(file.vrm, "lookAt");
        out.bones = text_of(at(look, "type"), 20) != "expression";
        if (!look.is_object()) return out;
        const char* key = out.bones ? "outputScale" : "inputMaxValue";
        const Json& outer = at(look, "rangeMapHorizontalOuter");
        const float yaw = out.bones
                              ? std::max(field(at(look, "rangeMapHorizontalInner"), key, 0.0f), field(outer, key, 0.0f))
                              : field(outer, key, 0.0f);
        const float pitch = std::max(field(at(look, "rangeMapVerticalDown"), key, 0.0f),
                                     field(at(look, "rangeMapVerticalUp"), key, 0.0f));
        if (yaw > 0.0f) out.yawLimit = yaw;
        if (pitch > 0.0f) out.pitchLimit = std::min(pitch, 90.0f);
        return out;
    }
    const Json& fp = at(file.vrm, "firstPerson");
    out.bones = to_lower(text_of(at(fp, "lookAtTypeName"), 20)) != "blendshape";
    const char* key = out.bones ? "yRange" : "xRange";
    const Json& outer = at(fp, "lookAtHorizontalOuter");
    const float yaw = out.bones ? std::max(field(at(fp, "lookAtHorizontalInner"), key, 0.0f), field(outer, key, 0.0f))
                                : field(outer, key, 0.0f);
    const float pitch =
        std::max(field(at(fp, "lookAtVerticalDown"), key, 0.0f), field(at(fp, "lookAtVerticalUp"), key, 0.0f));
    if (yaw > 0.0f) out.yawLimit = yaw;
    if (pitch > 0.0f) out.pitchLimit = std::min(pitch, 90.0f);
    return out;
}

// ------------------------------------------------------------------------------------------------------ spring bones --

namespace {

struct ColliderSource {
    int node = -1;
    Vec3 offset{};  // in the node's frame, glTF's handedness
    float radius = 0.0f;
    bool capsule = false;
    Vec3 tail{};
};

// The settings of one chain, summed over its joints.
struct SpringSettings {
    double stiffness = 0.0, drag = 0.0, radius = 0.0;
    Vec3 gravity{};  // direction times power
    int joints = 0;
};

struct SpringBuilder {
    VrmFile& file;
    std::vector<Json>& extras;
    Springs out;
    Json chains = Json::array();
    std::vector<char> inChain;
    std::map<std::string, int> names;
    std::set<std::pair<int, int>> wanted;    // (group, collider in it), in no particular order
    std::vector<std::pair<int, int>> order;  // the same, as first referenced

    // A constructor, not an aggregate: GCC's cleanup of a half-built aggregate reads members it has not built yet.
    SpringBuilder(VrmFile& f, std::vector<Json>& e) : file(f), extras(e), inChain(f.nodeNames.size(), 0) {}

    // The joint of a chain: {chain, chainIndex, axis, length}, the direction and length of the bone towards `next`.
    void bone(int node, const std::string& chain, Vec3 next, float& total) {
        const Vec3 d = next - file.position(node);
        const float len = length(d);
        Json& e = object_of(extras, node);
        e["chain"] = chain;
        e["chainIndex"] = 0;
        e["axis"] = triple(d / len, 6);
        e["length"] = rounded(len, 6);
        total += len;
        inChain[std::size_t(node)] = 1;
        out.nodes.push_back(node);
    }

    void add_chain(const std::string& name, const SpringSettings& s, float totalLength, int bones) {
        const double n = std::max(s.joints, 1);
        const double average = std::max(double(totalLength) / std::max(bones, 1), 1e-3);
        // A VRM joint moves stiffness/60 metres a 1/60 s towards its animated direction: the share of the bone's length
        // that is. SpringBones moves 0.3 s^2 + s^4 of the way a step for a stiffness s.
        const double share = s.stiffness / n / 60.0 / average;
        const double stiffness = std::sqrt((std::sqrt(0.09 + 4.0 * share) - 0.3) / 2.0);
        const Vec3 pull = s.gravity * float(60.0 / n);  // power/60 metres a step is power*60 m/s^2
        chains.push_back(Json::object({{"root", name},
                                       {"stiffness", rounded(std::clamp(stiffness, 0.02, 1.0), 4)},
                                       {"damping", rounded(std::clamp(s.drag / n, 0.0, 1.0), 4)},
                                       {"gravity", triple(pull, 4)},
                                       {"radius", rounded(s.radius / n, 4)}}));
        ++out.chains;
    }

    void use_colliders(const Json& spring, const Json& groups) {
        const Json& used = at(spring, "colliderGroups");
        for (std::size_t i = 0; i < std::min<std::size_t>(size_of(used), 1024); ++i) {
            const int g = index_of(at(used, i), size_of(groups));
            if (g < 0) {
                file.warn("A spring names a collider group the file does not have.");
                continue;
            }
            const Json& group = at(groups, std::size_t(g));
            const std::size_t count = std::min<std::size_t>(size_of(at(group, "colliders")), 4096);
            for (std::size_t c = 0; c < count && order.size() <= kMaxColliders * 4; ++c)
                if (wanted.insert({g, int(c)}).second) order.push_back({g, int(c)});
        }
    }
};

constexpr const char* kCentre =
    "A spring has a \"center\" node: SpringBones simulates in the world, so it was ignored.";

// VRM 1.0 (VRMC_springBone): each spring is a list of joints from the root down; the last one only ends the tail.
void read_springs_1(SpringBuilder& b, const Json& spring, std::size_t index) {
    VrmFile& file = b.file;
    const Json& joints = at(spring, "joints");
    const std::size_t nodes = file.nodeNames.size();
    std::vector<int> path;              // every node from the first joint to the last
    std::vector<const Json*> settings;  // the joint entry of each path node that has one
    for (std::size_t i = 0; i < std::min(size_of(joints), kMaxSpringJoints); ++i) {
        const int n = index_of(at(at(joints, i), "node"), nodes);
        if (n < 0) {
            file.warn(std::format("Spring {} has a joint on a node the file does not have.", index));
            break;
        }
        if (!path.empty()) {
            std::vector<int> between;
            int cur = file.parents[std::size_t(n)];
            while (cur >= 0 && cur != path.back() && between.size() <= nodes) {
                between.push_back(cur);
                cur = file.parents[std::size_t(cur)];
            }
            if (cur != path.back()) {
                file.warn(
                    std::format("Spring {}: joint '{}' is not below the joint before it, so the chain ends there.",
                                index, file.nodeNames[std::size_t(n)]));
                break;
            }
            for (auto it = between.rbegin(); it != between.rend(); ++it) {
                path.push_back(*it);
                settings.push_back(nullptr);
            }
        }
        path.push_back(n);
        settings.push_back(&at(joints, i));
    }
    std::string label = text_of(at(spring, "name"), 60);
    if (path.size() < 2) {
        file.warn(std::format("Spring {} has fewer than two joints in a row, so it was left out.", index));
        return;
    }
    if (label.empty()) label = file.nodeNames[std::size_t(path.front())];
    if (!at(spring, "center").is_null()) file.warn(kCentre);
    // The bones are every node but the last, which is the tip of the last bone.
    std::size_t count = 0;
    while (count + 1 < path.size() && !b.inChain[std::size_t(path[count])] &&
           length(file.position(path[count + 1]) - file.position(path[count])) >= 1e-5f)
        ++count;
    if (count + 1 < path.size())
        file.warn(std::format("Spring {} stops at '{}': the bone is in another spring or has no length.", index,
                              file.nodeNames[std::size_t(path[count])]));
    if (count == 0) return;
    const std::string name = unique_name(label, b.names);
    SpringSettings s;
    float total = 0.0f;
    for (std::size_t k = 0; k < count; ++k) {
        b.bone(path[k], name, file.position(path[k + 1]), total);
        if (!settings[k]) continue;
        const Json& j = *settings[k];
        s.stiffness += number(at(j, "stiffness"), 1.0f, 0.0f, 1000.0f);
        s.drag += number(at(j, "dragForce"), 0.5f, 0.0f, 1.0f);
        s.radius += number(at(j, "hitRadius"), 0.0f, 0.0f, 100.0f);
        const Vec3 dir = vector3(at(j, "gravityDir"), {0.0f, -1.0f, 0.0f});
        s.gravity = s.gravity + file.turn(dir) * number(at(j, "gravityPower"), 0.0f, -100.0f, 100.0f);
        ++s.joints;
    }
    b.add_chain(name, s, total, int(count));
}

// VRM 0.x (secondaryAnimation.boneGroups): each bone of a group is the root of a tree that swings.
void read_springs_0(SpringBuilder& b, const Json& group, std::size_t index) {
    VrmFile& file = b.file;
    const Json& roots = at(group, "bones");
    const std::size_t nodes = file.nodeNames.size();
    std::vector<int> members;
    std::vector<char> seen(nodes, 0);
    int first = -1;
    for (std::size_t i = 0; i < std::min(size_of(roots), kMaxSpringJoints); ++i) {
        const int root = index_of(at(roots, i), nodes);
        if (root < 0) {
            file.warn(std::format("Bone group {} names a node the file does not have.", index));
            continue;
        }
        std::vector<int> stack{root};
        while (!stack.empty()) {
            const int n = stack.back();
            stack.pop_back();
            if (seen[std::size_t(n)] || b.inChain[std::size_t(n)]) continue;
            seen[std::size_t(n)] = 1;
            members.push_back(n);
            const std::vector<int>& kids = file.children[std::size_t(n)];
            for (auto it = kids.rbegin(); it != kids.rend(); ++it) stack.push_back(*it);
        }
        if (first < 0) first = root;
    }
    if (members.empty()) return;
    if (index_of(at(group, "center"), nodes) >= 0) file.warn(kCentre);
    std::string label = text_of(at(group, "comment"), 60);
    if (label.empty()) label = file.nodeNames[std::size_t(first)];
    const std::string name = unique_name(label, b.names);
    float total = 0.0f;
    int bones = 0;
    for (int n : members) {
        const Vec3 head = file.position(n);
        Vec3 next{};
        bool found = false;
        for (int c : file.children[std::size_t(n)])
            if (length(file.position(c) - head) >= 1e-5f) {
                next = file.position(c);
                found = true;
                break;
            }
        if (!found) {
            // The end of a branch: VRM 0.x adds 7 cm past it, along the way it came.
            const int p = file.parents[std::size_t(n)];
            if (p < 0 || length(head - file.position(p)) < 1e-5f) continue;
            next = head + normalize(head - file.position(p)) * 0.07f;
        }
        b.bone(n, name, next, total);
        ++bones;
    }
    if (bones == 0) return;
    SpringSettings s;
    const Json& stiffness = at(group, "stiffiness");  // the format's own spelling
    s.stiffness = number(stiffness.is_null() ? at(group, "stiffness") : stiffness, 1.0f, 0.0f, 1000.0f);
    s.drag = number(at(group, "dragForce"), 0.4f, 0.0f, 1.0f);
    s.radius = number(at(group, "hitRadius"), 0.02f, 0.0f, 100.0f);
    Vec3 dir = vector3(at(group, "gravityDir"), {0.0f, -1.0f, 0.0f});
    dir.z = -dir.z;  // 0.x writes it left-handed
    s.gravity = file.turn(dir) * number(at(group, "gravityPower"), 0.0f, -100.0f, 100.0f);
    s.joints = 1;
    b.add_chain(name, s, total, bones);
}

ColliderSource collider_of(VrmFile& file, const Json& groups, int group, int index) {
    ColliderSource out;
    const std::size_t nodes = file.nodeNames.size();
    const Json& g = at(groups, std::size_t(group));
    const Json& entry = at(at(g, "colliders"), std::size_t(index));
    if (!file.v1) {
        out.node = index_of(at(g, "node"), nodes);
        out.offset = vector3(at(entry, "offset"), {});
        out.offset.z = -out.offset.z;  // VRM 0.x writes collider offsets left-handed
        out.radius = number(at(entry, "radius"), 0.0f, 0.0f, 100.0f);
        return out;
    }
    const Json& all = at(at(at(file.gltf, "extensions"), "VRMC_springBone"), "colliders");
    const int c = index_of(entry, size_of(all));
    if (c < 0) return out;
    const Json& collider = at(all, std::size_t(c));
    if (at(at(collider, "extensions"), "VRMC_springBone_extended_collider").is_object()) {
        file.warn("Inside and plane colliders (VRMC_springBone_extended_collider) have no SpringBones equivalent.");
        return out;
    }
    const Json& shape = at(collider, "shape");
    const Json& capsule = at(shape, "capsule");
    const Json& s = capsule.is_object() ? capsule : at(shape, "sphere");
    if (!s.is_object()) return out;
    out.node = index_of(at(collider, "node"), nodes);
    out.offset = vector3(at(s, "offset"), {});
    out.radius = number(at(s, "radius"), 0.0f, 0.0f, 100.0f);
    out.capsule = capsule.is_object();
    if (out.capsule) out.tail = vector3(at(s, "tail"), {});
    return out;
}

}  // namespace

Springs read_springs(VrmFile& file, std::vector<Json>& extras) {
    SpringBuilder b(file, extras);
    const Json& extension =
        file.v1 ? at(at(file.gltf, "extensions"), "VRMC_springBone") : at(file.vrm, "secondaryAnimation");
    const Json& springs = at(extension, file.v1 ? "springs" : "boneGroups");
    const Json& groups = at(extension, "colliderGroups");
    if (size_of(springs) > kMaxSprings) file.warn(std::format("Only the first {} springs were read.", kMaxSprings));
    for (std::size_t i = 0; i < std::min(size_of(springs), kMaxSprings); ++i) {
        const int before = b.out.chains;
        if (file.v1)
            read_springs_1(b, at(springs, i), i);
        else
            read_springs_0(b, at(springs, i), i);
        if (b.out.chains > before) b.use_colliders(at(springs, i), groups);
    }

    Json list = Json::array();
    for (const auto& [group, index] : b.order) {
        const ColliderSource c = collider_of(file, groups, group, index);
        if (c.node < 0 || !(c.radius > 0.0f)) {
            file.warn("A collider without a node, a shape or a radius above 0 was left out.");
            continue;
        }
        if (list.size() >= kMaxColliders) {
            file.warn(std::format("Only the first {} colliders were kept (every chain tests every collider).",
                                  kMaxColliders));
            break;
        }
        // The bone's frame after the import is the model's axes at the bone: the node's turn and scale go into the offset.
        const Mat4& m = file.world[std::size_t(c.node)];
        Json entry = Json::object({{"bone", file.nodeNames[std::size_t(c.node)]},
                                   {"offset", triple(file.turn(m.transform_dir(c.offset)), 5)},
                                   {"radius", rounded(std::max(c.radius * largest_scale(m), 1e-4f), 5)}});
        if (c.capsule) entry["tail"] = triple(file.turn(m.transform_dir(c.tail)), 5);
        list.push_back(std::move(entry));
    }
    b.out.colliders = int(list.size());
    if (b.out.chains > 0) {
        b.out.component = Json::object({{"chains", std::move(b.chains)}});
        if (!list.empty()) b.out.component["colliders"] = std::move(list);
    }
    return std::move(b.out);
}

// --------------------------------------------------------------------------------------------- node constraints --

namespace {

// How a node is turned at rest in model space: its axes without their scale, mirrored back when the node mirrors (a
// rotation seen through a mirrored frame is the same as through the frame with every axis negated).
Quat rest_rotation(const VrmFile& file, int node) {
    if (node < 0) return file.v1 ? Quat{} : Quat{0.0f, 1.0f, 0.0f, 0.0f};  // the model's own turn to the front
    const Mat4& m = file.world[std::size_t(node)];
    Vec3 x = file.turn(m.transform_dir({1, 0, 0})), y = file.turn(m.transform_dir({0, 1, 0}));
    if (dot(cross(x, y), file.turn(m.transform_dir({0, 0, 1}))) < 0.0f) {
        x = -x;
        y = -y;
    }
    if (length_sq(x) < 1e-20f) return Quat{};
    x = normalize(x);
    y = y - x * dot(x, y);
    if (length_sq(y) < 1e-20f) return Quat{};
    y = normalize(y);
    const Vec3 z = cross(x, y);
    // The rotation with x, y and z as its columns (Shepperd's method).
    const float trace = x.x + y.y + z.z;
    Quat q;
    if (trace > 0.0f) {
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

// "X" | "Y" | "Z" (roll), "PositiveX" | "NegativeX" ... (aim).
bool constraint_axis(const Json& j, bool signedName, Vec3& out) {
    std::string name = text_of(j, 16);
    float sign = 1.0f;
    if (signedName) {
        if (starts_with(name, "Negative"))
            sign = -1.0f;
        else if (!starts_with(name, "Positive"))
            return false;
        name.erase(0, 8);
    }
    if (name == "X")
        out = {sign, 0, 0};
    else if (name == "Y")
        out = {0, sign, 0};
    else if (name == "Z")
        out = {0, 0, sign};
    else
        return false;
    return true;
}

// One node's constraint as a BoneConstraints entry. "" when it was read, else what is wrong with it.
std::string constraint_of(const VrmFile& file, const Json& extension, int node, Json& entry, int& source) {
    const Json& constraint = at(extension, "constraint");
    const char* type = nullptr;
    int types = 0;
    for (const char* key : {"roll", "aim", "rotation"})
        if (!at(constraint, key).is_null()) {
            type = key;
            ++types;
        }
    if (types != 1 || !at(constraint, type).is_object())
        return "`constraint` must hold one object: `roll`, `aim` or `rotation`";
    const Json& c = at(constraint, type);
    const std::size_t nodes = file.nodeNames.size();
    source = index_of(at(c, "source"), nodes);
    if (source < 0) return std::format("`{}.source` is not a node of the file", type);
    if (source == node) return std::format("`{}.source` is the node itself", type);
    float weight = 1.0f;
    if (const Json& w = at(c, "weight"); !w.is_null()) {
        const double d = w.is_number() ? w.get<double>() : -1.0;
        if (!(d >= 0.0 && d <= 1.0)) return std::format("`{}.weight` is not a number from 0 to 1", type);
        weight = float(d);
    }
    entry = Json::object(
        {{"type", type}, {"bone", file.nodeNames[std::size_t(node)]}, {"source", file.nodeNames[std::size_t(source)]}});
    const std::string_view kind = type;
    if (kind != "rotation") {
        const char* key = kind == "roll" ? "rollAxis" : "aimAxis";
        Vec3 axis{};
        if (!constraint_axis(at(c, key), kind == "aim", axis))
            return std::format("`{}.{}` is missing or is not an axis", type, key);
        // The axis of the node at rest, as a direction of the model: the frame of the bone after the import.
        axis = file.turn(file.world[std::size_t(node)].transform_dir(axis));
        if (length_sq(axis) < 1e-20f) return "the node has a zero scale, so its axis points nowhere";
        entry["axis"] = triple(normalize(axis), 6);
    }
    if (kind != "aim") {
        // How the source's rotation reads for this bone: between the two rest rotations (rotation), or between the two
        // parents' (roll, which the source's turn reaches through its parent).
        const bool roll = kind == "roll";
        const int a = roll ? file.parents[std::size_t(node)] : node;
        const int b = roll ? file.parents[std::size_t(source)] : source;
        Quat frame = normalize(rest_rotation(file, a) * rest_rotation(file, b).conjugate());
        if (frame.w < 0.0f) frame = {-frame.x, -frame.y, -frame.z, -frame.w};
        if (frame.w < 1.0f - 1e-6f)
            entry["sourceFrame"] =
                Json::array({rounded(frame.x, 6), rounded(frame.y, 6), rounded(frame.z, 6), rounded(frame.w, 6)});
    }
    if (weight != 1.0f) entry["weight"] = rounded(weight, 6);
    return {};
}

}  // namespace

Constraints read_constraints(VrmFile& file) {
    Constraints out;
    const Json& nodes = at(file.gltf, "nodes");
    const std::size_t count = file.nodeNames.size();
    Json list = Json::array();
    std::vector<std::pair<int, int>> pairs;  // the bone and the source of each entry of `list`
    for (std::size_t i = 0; i < count; ++i) {
        const Json& extension = at(at(at(nodes, i), "extensions"), "VRMC_node_constraint");
        if (extension.is_null()) continue;
        if (list.size() >= kMaxBoneConstraints) {
            file.warn(std::format("Only the first {} node constraints were read.", kMaxBoneConstraints));
            break;
        }
        Json entry;
        int source = -1;
        const std::string problem = constraint_of(file, extension, int(i), entry, source);
        if (!problem.empty()) {
            file.warn(std::format("The node constraint of '{}' (/nodes/{}) was left out: {}.", file.nodeNames[i], i,
                                  problem));
            continue;
        }
        list.push_back(std::move(entry));
        pairs.emplace_back(int(i), source);
    }
    if (list.empty()) return out;

    // What depends on the tree (circles, an aim at its own child) is the component's own check.
    SkeletonAsset tree;
    tree.nodes.resize(count);
    for (std::size_t i = 0; i < count; ++i) {
        tree.nodes[i].name = file.nodeNames[i];
        tree.nodes[i].parent = file.parents[i];
        if (file.parents[i] < 0) tree.order.push_back(int(i));
    }
    for (std::size_t head = 0; head < tree.order.size(); ++head)
        for (const int child : file.children[std::size_t(tree.order[head])]) tree.order.push_back(child);
    std::vector<BoneConstraint> usable;
    for (const BoneConstraintIssue& issue : bone_constraints_check(list, &tree, &usable)) {
        std::string message = issue.message;
        // The check numbers the entries it was given, which are no place in the file.
        if (const std::size_t found = message.find(" (constraints/"); found != std::string::npos)
            message.erase(found, message.find(')', found) + 1 - found);
        file.warn("A node constraint was left out: " + message + ".");
    }
    std::vector<char> keep(list.size(), 0);
    for (const BoneConstraint& c : usable) keep[c.index] = 1;
    Json kept = Json::array();
    for (std::size_t k = 0; k < list.size(); ++k) {
        if (!keep[k]) continue;
        kept.push_back(std::move(list[k]));
        out.nodes.push_back(pairs[k].first);
        out.nodes.push_back(pairs[k].second);
    }
    out.count = int(kept.size());
    if (out.count > 0) out.component = Json::object({{"constraints", std::move(kept)}});
    return out;
}

Json read_first_person(VrmFile& file, std::vector<Json>& extras) {
    Json out = Json::array();
    const Json& notes = at(at(file.vrm, "firstPerson"), "meshAnnotations");
    const std::size_t nodes = file.nodeNames.size();
    for (std::size_t i = 0; i < std::min<std::size_t>(size_of(notes), 4096); ++i) {
        const Json& a = at(notes, i);
        // 1.0 says "type" and 0.x "firstPersonFlag"; some exporters write the other version's.
        std::string type = text_of(at(a, file.v1 ? "type" : "firstPersonFlag"), 40);
        if (type.empty()) type = text_of(at(a, file.v1 ? "firstPersonFlag" : "type"), 40);
        const std::string low = to_lower(type);
        if (type.empty() || low == "auto" || low == "both") continue;
        std::vector<int> targets;
        if (file.v1) {
            if (const int n = index_of(at(a, "node"), nodes); n >= 0) targets.push_back(n);
        } else if (const int m = index_of(at(a, "mesh"), file.data->meshes_count); m >= 0) {
            for (std::size_t n = 0; n < nodes; ++n)
                if (file.data->nodes[n].mesh == &file.data->meshes[m]) targets.push_back(int(n));
        }
        for (int n : targets) {
            if (out.size() >= 4096) return out;
            object_of(extras, n)["vrmFirstPerson"] = type;
            out.push_back(Json::object({{"node", file.nodeNames[std::size_t(n)]}, {"type", type}}));
        }
    }
    return out;
}

}  // namespace fa::vrm_detail
