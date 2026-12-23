#include "fa/scene/bone_constraints.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/spring_bones.h"

namespace fa {

namespace {

const std::vector<std::string> kTypes{"roll", "aim", "rotation"};

// Who is above whom in a skeleton, answered in constant time (the entry and exit times of a walk of the tree).
struct Tree {
    std::vector<int> in, out;
    explicit Tree(const SkeletonAsset& sk) : in(sk.nodes.size(), 0), out(sk.nodes.size(), 0) {
        std::vector<std::vector<int>> children(sk.nodes.size());
        std::vector<int> stack;
        for (std::size_t i = 0; i < sk.nodes.size(); ++i) {
            const int p = sk.nodes[i].parent;
            if (p < 0)
                stack.push_back(int(i));
            else
                children[std::size_t(p)].push_back(int(i));
        }
        int clock = 0;
        std::vector<char> entered(sk.nodes.size(), 0);
        while (!stack.empty()) {
            const std::size_t n = std::size_t(stack.back());
            if (entered[n]) {
                out[n] = clock++;
                stack.pop_back();
                continue;
            }
            entered[n] = 1;
            in[n] = clock++;
            for (int c : children[n]) stack.push_back(c);
        }
    }
    bool above(int a, int b) const {  // a is a proper ancestor of b
        return a != b && in[std::size_t(a)] < in[std::size_t(b)] && out[std::size_t(a)] > out[std::size_t(b)];
    }
};

// `b` reads what `a` writes, so `a` is solved first. roll and rotation read the source's own rotation; aim reads where the
// source and the bone are, which every bone above them moves.
bool reads(const Tree& tree, const BoneConstraint& a, const BoneConstraint& b) {
    if (b.type != BoneConstraintType::Aim) return a.bone == b.source;
    return tree.above(a.bone, b.source) || tree.above(a.bone, b.bone);
}

struct Entry {
    BoneConstraint c;
    std::string bone, source;
};

bool read_numbers(const Json& v, float* out, std::size_t count) {
    if (!v.is_array() || v.size() != count) return false;
    for (std::size_t i = 0; i < count; ++i) {
        if (!v[i].is_number()) return false;
        const double d = v[i].get<double>();
        if (!std::isfinite(d)) return false;
        out[i] = float(std::clamp(d, -1e9, 1e9));
    }
    return true;
}

// Reads one entry. False when it cannot be used; every reason is added to `issues`.
bool parse_entry(const Json& j, const std::string& at, const SkeletonAsset* sk, const Rig3D& rig,
                 const std::vector<std::string>& names, Entry& out, std::vector<BoneConstraintIssue>& issues) {
    const auto err = [&](const std::string& key, std::string message, std::string hint) {
        issues.push_back({at + (key.empty() ? "" : "/" + key), std::move(message), std::move(hint)});
        return false;
    };
    const std::string example = R"({"type": "roll", "bone": "forearmTwist_l", "source": "hand_l", "axis": "x"})";
    if (!j.is_object())
        return err("", std::format("a constraint must be an object, got {}", describe_json_value(j)),
                   "Write " + example + ".");
    const auto type = j.find("type");
    if (type == j.end() || !type->is_string() ||
        std::find(kTypes.begin(), kTypes.end(), type->get<std::string>()) == kTypes.end())
        return err("type",
                   type == j.end() ? std::string("missing 'type'")
                                   : std::format("unknown constraint type {}", describe_json_value(*type)),
                   type != j.end() && type->is_string() && !did_you_mean(type->get<std::string>(), kTypes).empty()
                       ? did_you_mean(type->get<std::string>(), kTypes)
                       : std::string("Use \"roll\", \"aim\" or \"rotation\"."));
    const std::string t = type->get<std::string>();
    BoneConstraint& c = out.c;
    c.type = t == "roll"  ? BoneConstraintType::Roll
             : t == "aim" ? BoneConstraintType::Aim
                          : BoneConstraintType::Rotation;

    bool ok = true;
    std::vector<std::string> allowed{"type", "bone", "source", "weight"};
    if (c.type != BoneConstraintType::Rotation) allowed.push_back("axis");
    if (c.type != BoneConstraintType::Aim) allowed.push_back("sourceFrame");
    for (auto it = j.begin(); it != j.end(); ++it)
        if (std::find(allowed.begin(), allowed.end(), it.key()) == allowed.end()) {
            const std::string near_name = did_you_mean(it.key(), allowed);
            ok = err(it.key(), "unknown key '" + it.key() + "' for a " + t + " constraint",
                     near_name.empty() ? "Remove it." : near_name);
        }

    const auto bone = [&](const char* key, std::string& name, int& node) {
        const auto it = j.find(key);
        if (it == j.end() || !it->is_string() || it->get<std::string>().empty()) {
            ok = err(key,
                     it == j.end()
                         ? std::format("missing '{}'", key)
                         : std::format("'{}' must be the name of a bone, got {}", key, describe_json_value(*it)),
                     "Write " + example + ".");
            return;
        }
        name = it->get<std::string>();
        if (!sk) return;
        node = sk->find_node(name);
        if (node < 0) node = rig.find(name);
        if (node < 0) {
            const std::string near_name = did_you_mean(name, names);
            ok = err(key, std::format("the model has no bone '{}'", name),
                     near_name.empty() ? "Name a bone of the model (rig.info of the model lists them)." : near_name);
        }
    };
    bone("bone", out.bone, c.bone);
    bone("source", out.source, c.source);
    const bool same = sk ? c.bone >= 0 && c.bone == c.source : !out.bone.empty() && out.bone == out.source;
    if (same)
        ok = err("source", std::format("'{}' cannot follow itself: 'bone' and 'source' are the same", out.bone),
                 "Name the bone to follow as 'source'.");

    if (c.type != BoneConstraintType::Rotation) {
        const auto it = j.find("axis");
        Vec3 axis{};
        bool good = false;
        if (it != j.end() && it->is_string()) {
            good = parse_axis_name(it->get<std::string>(), axis);
        } else if (it != j.end()) {
            float v[3] = {};
            if (read_numbers(*it, v, 3)) {
                axis = {v[0], v[1], v[2]};
                good = length_sq(axis) > 1e-6f;
            }
        }
        if (good)
            c.axis = normalize(axis);
        else
            ok = err("axis",
                     it == j.end() ? std::format("a {} constraint needs an 'axis'", t)
                                   : std::format("'axis' is not a direction: {}", describe_json_value(*it)),
                     "Write \"x\", \"+y\", \"-z\"... or a direction [x, y, z] of the bone at rest.");
    }
    if (const auto it = j.find("sourceFrame"); it != j.end() && c.type != BoneConstraintType::Aim) {
        float v[4] = {};
        const bool good = read_numbers(*it, v, 4) && v[0] * v[0] + v[1] * v[1] + v[2] * v[2] + v[3] * v[3] > 1e-6f;
        if (good)
            c.sourceFrame = normalize(Quat{v[0], v[1], v[2], v[3]});
        else
            ok = err("sourceFrame", std::format("'sourceFrame' is not a rotation: {}", describe_json_value(*it)),
                     "Write a quaternion [x, y, z, w], or leave it out.");
    }
    if (const auto it = j.find("weight"); it != j.end()) {
        const double w = it->is_number() ? it->get<double>() : -1.0;
        if (std::isfinite(w) && w >= 0.0 && w <= 1.0)
            c.weight = float(w);
        else
            ok = err("weight", std::format("'weight' must be a number from 0 to 1, got {}", describe_json_value(*it)),
                     "Use 0 for the bone's own rotation and 1 for the constrained one.");
    }
    if (ok && sk && c.type == BoneConstraintType::Aim) {
        for (int p = sk->nodes[std::size_t(c.source)].parent; p >= 0; p = sk->nodes[std::size_t(p)].parent)
            if (p == c.bone)
                return err("source",
                           std::format("'{}' hangs from '{}', so turning '{}' moves what it aims at", out.source,
                                       out.bone, out.bone),
                           "Aim at a bone that is not below the constrained one.");
    }
    return ok;
}

// The twist of `q` about the unit vector `axis`: what is left after removing the shortest arc from `axis` to q * axis.
Quat twist_about(Quat q, Vec3 axis) {
    const float d = q.x * axis.x + q.y * axis.y + q.z * axis.z;
    const Quat t{axis.x * d, axis.y * d, axis.z * d, q.w};
    return dot(t, t) > 1e-12f ? normalize(t) : Quat{};
}

// Position and rotation of `node` in model space, walking down from the root. The position takes the scale of every bone
// above, as pose_globals does; the rotation takes none.
void global_of(const SkeletonAsset& sk, const Pose& pose, int node, std::vector<int>& path, Vec3& pos, Quat& rot) {
    path.clear();
    for (int n = node; n >= 0; n = sk.nodes[std::size_t(n)].parent) path.push_back(n);
    Mat4 above;
    rot = {};
    for (std::size_t k = path.size(); k-- > 0;) {
        const std::size_t u = std::size_t(path[k]);
        if (k == 0) pos = above.transform_point(pose.translation[u]);
        above = above * Mat4::translate(pose.translation[u]) * Mat4::from_quat(pose.rotation[u]) *
                Mat4::scale(pose.scale[u]);
        rot = normalize(rot * pose.rotation[u]);
    }
}

bool whole(const Pose& p, std::size_t nodes) {
    return p.translation.size() == nodes && p.rotation.size() == nodes && p.scale.size() == nodes;
}

void build_layout(const std::string& entity, BoneConstraints& bc, const std::shared_ptr<const SkeletonAsset>& sk) {
    BoneConstraintsRuntime& rt = bc.rt;
    rt.skeleton = sk;
    rt.source = bc.constraints;
    rt.built = true;
    const std::vector<BoneConstraintIssue> issues = bone_constraints_check(bc.constraints, sk.get(), &rt.layout);
    bc.status = Json::array();
    if (bc.constraints.is_array()) {
        const std::size_t count = std::min(bc.constraints.size(), kMaxBoneConstraints);
        std::vector<char> used(count, 0);
        for (const BoneConstraint& c : rt.layout) used[c.index] = 1;
        for (std::size_t i = 0; i < count; ++i) {
            const Json& j = bc.constraints[i];
            Json s = Json::object();
            if (j.is_object())
                for (const char* key : {"type", "bone", "source"})
                    if (const auto it = j.find(key); it != j.end() && it->is_string()) s[key] = *it;
            s["used"] = used[i] != 0;
            const std::string prefix = "/" + std::to_string(i);
            for (const BoneConstraintIssue& issue : issues)
                if (issue.pointer == prefix || issue.pointer.starts_with(prefix + "/")) {
                    s["problem"] = issue.message;
                    break;
                }
            bc.status.push_back(std::move(s));
        }
    }
    // Said once: a script that moves a `weight` every step builds this again every step.
    std::string wrong;
    for (const BoneConstraintIssue& issue : issues) wrong += issue.pointer + '\n';
    if (wrong == rt.reported) return;
    rt.reported = std::move(wrong);
    constexpr std::size_t kLogged = 8;
    for (std::size_t i = 0; i < issues.size() && i < kLogged; ++i)
        FA_WARN("animation", "BoneConstraints on '{}': constraints{}: {}. {}", entity, issues[i].pointer,
                issues[i].message, issues[i].hint);
    if (issues.size() > kLogged)
        FA_WARN("animation", "BoneConstraints on '{}': {} more problems (factoria validate lists them all)", entity,
                issues.size() - kLogged);
}

}  // namespace

std::vector<BoneConstraintIssue> bone_constraints_check(const Json& constraints, const SkeletonAsset* skeleton,
                                                        std::vector<BoneConstraint>* out) {
    std::vector<BoneConstraintIssue> issues;
    if (out) out->clear();
    if (constraints.is_null()) return issues;
    if (!constraints.is_array()) {
        issues.push_back({"", std::format("'constraints' must be an array, got {}", describe_json_value(constraints)),
                          R"(Write [{"type": "rotation", "bone": "eye_r", "source": "eye_l"}].)"});
        return issues;
    }
    Rig3D rig;
    std::vector<std::string> names;
    if (skeleton) {
        rig = make_rig3d(*skeleton, 0);
        names = rig.bone_names();
        if (names.empty())
            for (const SkelNode& n : skeleton->nodes) names.push_back(n.name);
    }
    if (constraints.size() > kMaxBoneConstraints)
        issues.push_back({"",
                          std::format("'constraints' has {} entries; only the first {} are used", constraints.size(),
                                      kMaxBoneConstraints),
                          "Remove the rest."});

    const Tree tree(skeleton ? *skeleton : SkeletonAsset{});
    std::vector<Entry> accepted;
    std::vector<std::vector<std::size_t>> after;  // after[i]: the accepted entries that read what i writes
    const std::size_t count = std::min(constraints.size(), kMaxBoneConstraints);
    for (std::size_t i = 0; i < count; ++i) {
        const std::string at = "/" + std::to_string(i);
        Entry e;
        e.c.index = i;
        if (!parse_entry(constraints[i], at, skeleton, rig, names, e, issues)) continue;
        const auto taken = std::find_if(accepted.begin(), accepted.end(), [&](const Entry& a) {
            return skeleton ? a.c.bone == e.c.bone : a.bone == e.bone;
        });
        if (taken != accepted.end()) {
            issues.push_back(
                {at + "/bone",
                 std::format("'{}' already has a constraint (constraints/{}); a bone has one", e.bone, taken->c.index),
                 "Remove one of the two, or constrain a child bone with the second."});
            continue;
        }
        if (!skeleton) {
            accepted.push_back(std::move(e));
            after.emplace_back();
            continue;
        }
        // Would it close a circle: is one of the entries this one reads among those that (through others) read it?
        const std::size_t n = accepted.size();
        std::vector<char> downstream(n, 0), upstream(n, 0);
        std::vector<std::size_t> queue, writesAfter;
        for (std::size_t k = 0; k < n; ++k) {
            upstream[k] = reads(tree, accepted[k].c, e.c) ? 1 : 0;
            if (reads(tree, e.c, accepted[k].c)) {
                writesAfter.push_back(k);
                queue.push_back(k);
                downstream[k] = 1;
            }
        }
        for (std::size_t q = 0; q < queue.size(); ++q)
            for (std::size_t k : after[queue[q]])
                if (!downstream[k]) {
                    downstream[k] = 1;
                    queue.push_back(k);
                }
        const auto loop = std::find_if(queue.begin(), queue.end(), [&](std::size_t k) { return upstream[k] != 0; });
        if (loop != queue.end()) {
            issues.push_back(
                {at,
                 std::format("the constraint of '{}' closes a circle: it follows '{}', which depends on it "
                             "(constraints/{}), so it is skipped",
                             e.bone, accepted[*loop].bone, accepted[*loop].c.index),
                 "Change its 'source', or remove one of the constraints of the circle."});
            continue;
        }
        for (std::size_t k = 0; k < n; ++k)
            if (upstream[k]) after[k].push_back(n);
        accepted.push_back(std::move(e));
        after.push_back(std::move(writesAfter));
    }
    if (!out || !skeleton) return issues;

    // The order of solving: each after what it reads, else the order of the array.
    std::vector<std::size_t> waiting(accepted.size(), 0);
    for (const auto& list : after)
        for (std::size_t k : list) ++waiting[k];
    std::vector<char> done(accepted.size(), 0);
    out->reserve(accepted.size());
    while (out->size() < accepted.size()) {
        std::size_t next = 0;
        while (next < accepted.size() && (done[next] || waiting[next])) ++next;
        if (next == accepted.size()) break;  // unreachable: the accepted entries have no circle
        done[next] = 1;
        out->push_back(accepted[next].c);
        for (std::size_t k : after[next]) --waiting[k];
    }
    return issues;
}

void apply_bone_constraints(const SkeletonAsset& skeleton, const std::vector<BoneConstraint>& layout, Pose& pose) {
    const std::size_t nodes = skeleton.nodes.size();
    if (!whole(pose, nodes)) return;
    std::vector<int> path;
    for (const BoneConstraint& c : layout) {
        if (c.bone < 0 || c.source < 0 || std::size_t(c.bone) >= nodes || std::size_t(c.source) >= nodes) continue;
        if (!(c.weight > 0.0f)) continue;
        const std::size_t b = std::size_t(c.bone), s = std::size_t(c.source);
        const Quat own = pose.rotation[b];
        const Quat restBone = normalize(skeleton.nodes[b].rotation);
        const Quat restSource = normalize(skeleton.nodes[s].rotation);
        const Quat frame = c.sourceFrame;
        Quat target = own;
        switch (c.type) {
            case BoneConstraintType::Roll: {
                // The source's turn since rest, seen in its parent's space, then in the bone's rest space.
                const Quat turned = frame * (pose.rotation[s] * restSource.conjugate()) * frame.conjugate();
                const Quat delta = normalize(restBone.conjugate() * turned * restBone);
                target = restBone * twist_about(delta, c.axis);
                break;
            }
            case BoneConstraintType::Rotation: {
                const Quat delta = restSource.conjugate() * pose.rotation[s];
                target = restBone * (frame * delta * frame.conjugate());
                break;
            }
            case BoneConstraintType::Aim: {
                Vec3 parentPos{}, bonePos{}, sourcePos{};
                Quat parent{}, unused{};
                const int p = skeleton.nodes[b].parent;
                if (p >= 0) global_of(skeleton, pose, p, path, parentPos, parent);
                global_of(skeleton, pose, c.bone, path, bonePos, unused);
                global_of(skeleton, pose, c.source, path, sourcePos, unused);
                const Vec3 to = sourcePos - bonePos;
                if (!(length_sq(to) > 1e-10f)) break;  // the source sits on the bone: there is no direction
                const Vec3 from = (parent * own).rotate(c.axis);
                target = parent.conjugate() * rotation_between(from, to) * parent * own;
                break;
            }
        }
        pose.rotation[b] = normalize(c.weight < 1.0f ? slerp(own, target, c.weight) : target);
    }
}

const Pose* bone_constraints_pose(const BoneConstraints& constraints, const Animator& animator,
                                  const SpringBones* springs) {
    const BoneConstraintsRuntime& rt = constraints.rt;
    if (!rt.started || !animator.rt.skeleton || rt.skeleton != animator.rt.skeleton ||
        !whole(rt.pose, rt.skeleton->nodes.size()))
        return nullptr;
    if (rt.serial == animator.rt.poseSerial) return &rt.pose;
    if (springs && springs->rt.started && springs->rt.serial == animator.rt.poseSerial &&
        springs->rt.input == rt.serial)
        return &rt.pose;
    return nullptr;
}

void update_bone_constraints(World& world) {
    if (!player_features().has(Feature::Mesh3D)) return;  // the playable player has no 3D skeleton (core/features.h)
    for (Entity e : world.entities_with<BoneConstraints>()) {
        if (!world.alive(e)) continue;
        BoneConstraints* bc = world.get<BoneConstraints>(e);
        Animator* an = world.get<Animator>(e);
        if (!bc || !an || !an->rt.skeleton) continue;
        const SkeletonAsset& sk = *an->rt.skeleton;
        // The pose without constraints: what IK3D and the eyes left, else the clip's.
        const Pose& base = whole(an->rt.solvedPose, sk.nodes.size()) ? an->rt.solvedPose : an->rt.pose;
        if (!whole(base, sk.nodes.size())) continue;
        BoneConstraintsRuntime& rt = bc->rt;
        const SpringBones* springs = world.get<SpringBones>(e);
        const bool wanted = bc->enabled && world.active_in_hierarchy(e);
        bool changed = false;
        if (wanted && (!rt.built || rt.skeleton != an->rt.skeleton || rt.source != bc->constraints)) {
            build_layout(world.id_of(e), *bc, an->rt.skeleton);
            changed = true;
        }
        if (!wanted || rt.layout.empty()) {
            // Give the pose back (a still Animator would keep the constrained palettes).
            if (rt.started && (changed || bone_constraints_pose(*bc, *an, springs)))
                animator_apply_pose(*an, base, true);
            rt.started = false;
            continue;
        }
        // Nobody rewrote the palettes since: the base is the same and so is the result (a pose rateByDistance left alone
        // costs nothing here).
        if (!changed && bone_constraints_pose(*bc, *an, springs)) continue;
        rt.pose = base;
        apply_bone_constraints(sk, rt.layout, rt.pose);
        animator_apply_pose(*an, rt.pose, true);
        rt.serial = an->rt.poseSerial;
        rt.started = true;
    }
}

}  // namespace fa
