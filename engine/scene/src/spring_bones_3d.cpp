// SpringBones (3D): the pure step of one chain of particles and the system that runs it on the skinned models of the Animators
// (docs/animation/ANIMATION_3D.md, "Spring bones"). Everything is deterministic: IEEE + - * / sqrt, fa::det::f64::pow for the
// frame-rate scaling, the engine's fixed step, no wall clock and no random numbers.
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <format>
#include <limits>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/components.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

// How hard the spring term pulls a particle to its animated place at stiffness 1, per step squared (60 Hz): the particle's
// acceleration is kSpring * stiffness^2 * (rest - position). The "follow" share that makes stiffness 1 rigid is on top of it.
constexpr float kSpring = 0.3f;
// A chain whose entity moves further than this many chain lengths in one step is teleported, not dragged: the chain is put back on
// the animated pose instead of whipping.
constexpr float kTeleportChains = 10.0f;
constexpr float kTeleportMin = 2.0f;  // world units

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
bool finite3(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

// base^steps in double through the deterministic pow; base 0 gives 0 for steps > 0.
float power_per_step(float base, float steps) {
    if (base <= 0.0f) return steps > 0.0f ? 0.0f : 1.0f;
    return float(det::f64::pow(double(base), double(steps)));
}

}  // namespace

bool spring_chain_settled(const SpringChainState& state, float epsilon) {
    if (!state.started || state.position.size() != state.previous.size()) return false;
    // The tolerance is relative to the chain, and never finer than a few ULP of the largest coordinate: far from the origin a float
    // cannot tell a still particle from one that moves 1e-5 units, but a particle that moves a few millimetres is not still.
    float maxCoord = 0.0f, chain = 0.0f;
    for (std::size_t i = 0; i < state.position.size(); ++i) {
        const Vec3 p = state.position[i];
        maxCoord = std::max({maxCoord, std::fabs(p.x), std::fabs(p.y), std::fabs(p.z)});
        if (i > 0) chain += length(p - state.position[i - 1]);
    }
    const float ulp = std::nextafter(maxCoord, std::numeric_limits<float>::infinity()) - maxCoord;
    const float tolerance = std::max(epsilon * std::max(1.0f, chain), 16.0f * ulp);
    const float limit = tolerance * tolerance;
    for (std::size_t i = 0; i < state.position.size(); ++i)
        if (length_sq(state.position[i] - state.previous[i]) > limit) return false;
    return true;
}

namespace {
// The direction a particle that sits exactly on a collider's centre (or a capsule's segment) leaves by: towards its rest place
// (`towards`, from the centre), else up. A capsule pushes it across its axis, never along it.
Vec3 way_out(const SpringColliderShape& c, Vec3 towards) {
    Vec3 axis{};
    if (c.tail) axis = normalize(*c.tail - c.centre);
    const bool capsule = length_sq(axis) > 0.5f;
    if (capsule) towards = towards - axis * dot(towards, axis);
    Vec3 away = normalize(towards);
    if (length_sq(away) > 0.5f) return away;
    if (!capsule) return Vec3{0, 1, 0};
    away = normalize(cross(axis, std::fabs(axis.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0}));
    return away;
}
}  // namespace

void step_spring_chain(SpringChainState& state, const SpringChainInput& in, float dt) {
    const std::size_t n = in.rest.size();
    if (n == 0) return;
    if (!state.started || state.position.size() != n || state.previous.size() != n) {
        state.position = in.rest;
        state.previous = in.rest;
        state.started = true;
        return;
    }
    if (!(dt > 0.0f)) return;
    const float steps =
        std::min(dt * 60.0f, 6.0f);  // a step of 1/60 s = 1; longer steps are capped so a hitch cannot explode it
    const float stiffness = clamp(finite_or(in.stiffness, 0.5f), 0.0f, 1.0f);
    const float damping = clamp(finite_or(in.damping, 0.2f), 0.0f, 1.0f);
    const float keep = power_per_step(1.0f - damping, steps);
    const float s2 = stiffness * stiffness;
    // Verlet is stable while the spring term stays below 4 (the pull of a particle on its rest place, per step squared); 1 keeps it
    // well inside, so a long step (a hitch, time.scale 4) cannot make the chain oscillate with growing swings.
    const float spring = std::min(kSpring * s2 * steps * steps, 1.0f);
    const float follow = stiffness >= 1.0f ? 1.0f : 1.0f - power_per_step(1.0f - s2 * s2, steps);
    const float stepSeconds = std::min(dt, 6.0f / 60.0f);  // the same cap as `steps`
    const Vec3 fall = (in.gravity + in.wind) * (stepSeconds * stepSeconds);

    auto rest_length = [&](std::size_t i) {
        if (i < in.length.size() && in.length[i] > 0.0f) return in.length[i];
        return length(in.rest[i] - (i == 0 ? in.root : in.rest[i - 1]));
    };
    float longest = 0.0f;
    for (std::size_t i = 0; i < n; ++i) longest = std::max(longest, rest_length(i));
    const float fastest = std::max(longest * 2.0f, 1e-4f);  // no particle moves further than two bones in a step

    for (std::size_t i = 0; i < n; ++i) {
        const Vec3 p = state.position[i];
        Vec3 v = (p - state.previous[i]) * keep;
        const float speed = length(v);
        if (speed > fastest) v = v * (fastest / speed);
        Vec3 next = p + v + (in.rest[i] - p) * spring + fall;
        if (follow >= 1.0f)
            next = in.rest[i];
        else
            next = next + (in.rest[i] - next) * follow;
        state.previous[i] = p;
        state.position[i] = next;
    }

    // Keep the bones' lengths from the root down and the particles out of the colliders; the last pass ends with the colliders, so a
    // particle never rests inside one.
    for (int pass = 0; pass < 2; ++pass) {
        Vec3 anchor = in.root;
        for (std::size_t i = 0; i < n; ++i) {
            Vec3 x = state.position[i];
            const Vec3 d = x - anchor;
            const float l = length(d);
            x = l > 1e-9f ? anchor + d * (rest_length(i) / l) : in.rest[i];
            for (const SpringColliderShape& c : in.colliders) {
                Vec3 centre = c.centre;  // of a capsule: the point of its segment nearest the particle
                Vec3 across{};           // the segment's direction, set while that point is between the two ends
                if (c.tail) {
                    const Vec3 axis = *c.tail - c.centre;
                    const float axisSq = length_sq(axis);
                    if (axisSq > 1e-12f) {
                        const float t = clamp(dot(x - c.centre, axis) / axisSq, 0.0f, 1.0f);
                        centre = c.centre + axis * t;
                        if (t > 0.0f && t < 1.0f) across = axis * (1.0f / std::sqrt(axisSq));
                    }
                }
                const float reach = c.radius + in.radius;
                Vec3 out = x - centre;
                float dist = length(out);
                if (dist >= reach) continue;
                float onIt = 1e-9f;  // closer than this to the centre, there is no direction to leave by
                if (length_sq(across) > 0.0f) {
                    // Beside a segment the way out is across it: what rounding leaves along it must not steer the push.
                    out = out - across * dot(out, across);
                    dist = length(out);
                    onIt = 1e-6f;
                }
                if (dist > onIt)
                    x = centre + out * (reach / dist);
                else
                    x = centre + way_out(c, in.rest[i] - centre) * reach;
            }
            state.position[i] = x;
            anchor = x;
        }
    }
    for (std::size_t i = 0; i < n; ++i)
        if (!finite3(state.position[i]) || !finite3(state.previous[i])) {  // never let a bad number stay in the state
            state.position = in.rest;
            state.previous = in.rest;
            break;
        }
}

// ------------------------------------------------------------------------------------------------------ the layout --
namespace {

struct Defaults {
    float stiffness = 0.5f, damping = 0.2f;
    Vec3 gravity{0.0f, -9.8f, 0.0f};
};

using Kids = std::vector<std::vector<int>>;

Kids children_of(const SkeletonAsset& sk) {
    Kids kids(sk.nodes.size());
    for (std::size_t i = 0; i < sk.nodes.size(); ++i)
        if (const int p = sk.nodes[i].parent; p >= 0) kids[std::size_t(p)].push_back(int(i));
    return kids;
}

// The bone paths of the chain `chain`: one per strand. A strand is the bones of the chain that share a `chainIndex` (a model baked
// before the extra existed has 0 everywhere, so its strands are found by the parent links alone). A path starts at a bone whose
// parent is not of its strand (or has several children of it) and goes down while the bone has exactly one child of the strand.
void strands_of_chain(const SkeletonAsset& sk, const Kids& kids, const std::string& chain,
                      std::vector<std::vector<int>>& out) {
    auto same_strand = [&](int a, int b) {
        const SkelNode& na = sk.nodes[std::size_t(a)];
        const SkelNode& nb = sk.nodes[std::size_t(b)];
        return na.chain == chain && nb.chain == chain && na.chainIndex == nb.chainIndex;
    };
    auto strand_kids = [&](int node, int& only) {
        int count = 0;
        for (int k : kids[std::size_t(node)])
            if (same_strand(node, k)) {
                only = k;
                ++count;
            }
        return count;
    };
    for (int i : sk.order) {
        if (sk.nodes[std::size_t(i)].chain != chain) continue;
        const int p = sk.nodes[std::size_t(i)].parent;
        int unused = -1;
        if (p >= 0 && same_strand(p, i) && strand_kids(p, unused) == 1) continue;
        std::vector<int> path;
        int cur = i;
        for (;;) {
            path.push_back(cur);
            int next = -1;
            if (strand_kids(cur, next) != 1) break;
            cur = next;
        }
        out.push_back(std::move(path));
    }
}

// The path that starts at `node` and goes down while the bone has exactly one child.
std::vector<int> strand_from(const Kids& kids, int node) {
    std::vector<int> path;
    int cur = node;
    for (;;) {
        path.push_back(cur);
        if (kids[std::size_t(cur)].size() != 1) break;
        cur = kids[std::size_t(cur)][0];
    }
    return path;
}

int find_bone(const SkeletonAsset& sk, const Rig3D& rig, const std::string& name) {
    int n = sk.find_node(name);
    if (n < 0) n = rig.find(name);
    return n;
}

// Fills localDir and tipLength from the rest pose; an empty string when the path is usable, else what is wrong.
std::string fill_strand(const SkeletonAsset& sk, const PoseFrame& rest, SpringStrand& s) {
    const std::size_t n = s.nodes.size();
    s.localDir.assign(n, Vec3{0, 1, 0});
    Vec3 lastGlobal{0, 1, 0};
    float lastLength = 0.0f;
    for (std::size_t k = 0; k + 1 < n; ++k) {
        const std::size_t a = std::size_t(s.nodes[k]), b = std::size_t(s.nodes[k + 1]);
        const Vec3 d = rest.pos[b] - rest.pos[a];
        const float len = length(d);
        if (len < 1e-6f)
            return std::format(
                "the bones '{}' and '{}' of the chain sit at the same place at rest, so the bone has no direction",
                sk.nodes[a].name, sk.nodes[b].name);
        lastGlobal = d / len;
        lastLength = len;
        s.localDir[k] = rest.rot[a].conjugate().rotate(lastGlobal);
    }
    const std::size_t tip = std::size_t(s.nodes[n - 1]);
    const SkelNode& sn = sk.nodes[tip];
    Vec3 tipGlobal = lastGlobal;
    s.tipLength = lastLength;
    if (sn.length > 1e-6f && length_sq(sn.axis) > 0.5f) {
        tipGlobal = normalize(sn.axis);
        s.tipLength = sn.length;
    } else if (n < 2) {
        return std::format(
            "the bone '{}' has no stored length or direction (a rig.bake .glb keeps them), and a chain of one bone has "
            "nothing to take them from",
            sn.name);
    }
    s.localDir[n - 1] = rest.rot[tip].conjugate().rotate(tipGlobal);
    return {};
}

bool read_number(const Json& j, const char* key, float& out) {
    if (!j.contains(key)) return true;
    const Json& v = j[key];
    if (!v.is_number()) return false;
    const double d = v.get<double>();
    if (!std::isfinite(d)) return false;
    out = float(std::clamp(d, -1e9, 1e9));
    return true;
}

bool read_vec3(const Json& v, Vec3& out) {
    if (!v.is_array() || v.size() != 3) return false;
    float c[3];
    for (std::size_t i = 0; i < 3; ++i) {
        if (!v[i].is_number()) return false;
        const double d = v[i].get<double>();
        if (!std::isfinite(d)) return false;
        c[i] = float(std::clamp(d, -1e9, 1e9));
    }
    out = {c[0], c[1], c[2]};
    return true;
}

std::vector<std::string> bone_candidates(const SkeletonAsset& sk, const Rig3D& rig) {
    std::vector<std::string> names = rig.bone_names();
    if (names.empty())
        for (const SkelNode& n : sk.nodes) names.push_back(n.name);
    return names;
}

std::vector<std::string> chain_names(const SkeletonAsset& sk) {
    std::vector<std::string> names;
    for (int i : sk.order) {
        const std::string& c = sk.nodes[std::size_t(i)].chain;
        if (!c.empty() && std::find(names.begin(), names.end(), c) == names.end()) names.push_back(c);
    }
    return names;
}

// Reads `chains` and `colliders` against the skeleton (null: only their shape). Strands and collider bindings are filled when the
// output pointers are given. Every problem becomes an issue; a chain entry with a problem is skipped.
void build_layout(const SkeletonAsset* sk, const Defaults& defaults, const Json& chains, const Json& colliders,
                  std::vector<SpringStrand>* strandsOut, std::vector<SpringColliderBinding>* collidersOut,
                  std::vector<SpringIssue>& issues) {
    Kids kids;
    Rig3D rig;
    PoseFrame rest;
    std::vector<std::string> chainList, bones;
    if (sk) {
        kids = children_of(*sk);
        rig = make_rig3d(*sk, 0);
        rest = pose_frame(*sk, rest_pose(*sk));
        chainList = chain_names(*sk);
        bones = bone_candidates(*sk, rig);
    }
    std::vector<int> used;  // first nodes of the strands already taken (a bone belongs to one entry)
    auto add_strand = [&](std::vector<int> nodes, const std::string& label, const SpringStrand& base,
                          const std::string& pointer) {
        if (nodes.empty() || !sk) return;
        if (std::find(used.begin(), used.end(), nodes[0]) != used.end()) return;
        SpringStrand s = base;
        s.chain = label;
        s.nodes = std::move(nodes);
        const std::string why = fill_strand(*sk, rest, s);
        if (!why.empty()) {
            issues.push_back(
                {pointer, "the chain '" + label + "' cannot spring: " + why,
                 "Bake the model again with rig.bake (the `tail` and `chain` templates and rig.add_chain write the "
                 "length and direction of every bone), or give the chain at least two bones."});
            return;
        }
        used.push_back(s.nodes[0]);
        if (strandsOut) strandsOut->push_back(std::move(s));
    };

    SpringStrand base;
    base.stiffness = defaults.stiffness;
    base.damping = defaults.damping;
    base.gravity = defaults.gravity;

    if (!chains.is_null() && !chains.is_array()) {
        issues.push_back({"/chains", "`chains` must be an array of objects, got " + describe_json_value(chains),
                          "Write [{\"root\": \"hair\", \"stiffness\": 0.6}], or [] for every chain the model marks."});
    } else if (chains.is_array() && !chains.empty()) {
        for (std::size_t i = 0; i < chains.size(); ++i) {
            const std::string at = "/chains/" + std::to_string(i);
            const Json& e = chains[i];
            if (!e.is_object()) {
                issues.push_back({at,
                                  "a chain must be an object {root, stiffness, damping, gravity, radius}, got " +
                                      describe_json_value(e),
                                  "Write {\"root\": \"hair\"}."});
                continue;
            }
            SpringStrand entry = base;
            bool ok = true;
            auto bad = [&](const char* key, const char* what) {
                issues.push_back(
                    {at + "/" + key, std::string(key) + " must be " + what,
                     std::string("Write \"") + key + "\": " + (key[0] == 'g' ? "[0, -9.8, 0]" : "0.5") + "."});
                ok = false;
            };
            if (!e.contains("root") || !e["root"].is_string() || e["root"].get<std::string>().empty()) {
                issues.push_back({at + "/root", "a chain needs a `root`: the name of the chain or of its first bone",
                                  chainList.empty()
                                      ? "Mark the chain with rig.add_chain, or use the `tail` or `chain` template of "
                                        "rig.create."
                                      : "Use one of the model's chains: " + did_you_mean("", chainList)});
                continue;
            }
            const std::string root = e["root"].get<std::string>();
            for (const char* key : {"stiffness", "damping"}) {
                float v = key[0] == 's' ? entry.stiffness : entry.damping;
                if (!read_number(e, key, v) || v < 0.0f || v > 1.0f) {
                    bad(key, "a number from 0 to 1");
                    continue;
                }
                (key[0] == 's' ? entry.stiffness : entry.damping) = v;
            }
            if (!read_number(e, "radius", entry.radius) || entry.radius < 0.0f)
                bad("radius", "a number of model units, 0 or more");
            if (e.contains("gravity") && !read_vec3(e["gravity"], entry.gravity))
                bad("gravity", "an [x, y, z] array of numbers");
            if (!ok || !sk) continue;
            std::vector<std::vector<int>> paths;
            std::string label = root;
            if (std::find(chainList.begin(), chainList.end(), root) != chainList.end()) {
                strands_of_chain(*sk, kids, root, paths);
            } else if (const int node = find_bone(*sk, rig, root); node >= 0) {
                paths.push_back(strand_from(kids, node));
                if (!sk->nodes[std::size_t(node)].chain.empty()) label = sk->nodes[std::size_t(node)].chain;
            } else {
                std::vector<std::string> all = chainList;
                all.insert(all.end(), bones.begin(), bones.end());
                issues.push_back(
                    {at + "/root", "'" + root + "' is neither a chain nor a bone of the model",
                     did_you_mean(root, all) +
                         (chainList.empty() ? " The model marks no chain bones: rig.add_chain or the `tail` and "
                                              "`chain` templates of rig.create make them."
                                            : " The chains it marks: " + did_you_mean("", chainList))});
                continue;
            }
            for (std::vector<int>& p : paths) add_strand(std::move(p), label, entry, at + "/root");
        }
    } else if (sk) {
        if (chainList.empty())
            issues.push_back(
                {"/chains", "the model marks no chain bones, so there is nothing to spring",
                 "Add a chain with rig.add_chain (hair, a cape, ears) or use the `tail` or `chain` template of "
                 "rig.create, bake the rig again, or name a bone in `chains`."});
        for (const std::string& name : chainList) {
            std::vector<std::vector<int>> paths;
            strands_of_chain(*sk, kids, name, paths);
            for (std::vector<int>& p : paths) add_strand(std::move(p), name, base, "/chains");
        }
    }

    if (colliders.is_null()) return;
    if (!colliders.is_array()) {
        issues.push_back({"/colliders",
                          "`colliders` must be an array of objects, got " + describe_json_value(colliders),
                          "Write [{\"bone\": \"head\", \"offset\": [0, 0.05, 0], \"radius\": 0.11}]."});
        return;
    }
    for (std::size_t i = 0; i < colliders.size(); ++i) {
        const std::string at = "/colliders/" + std::to_string(i);
        const Json& e = colliders[i];
        if (!e.is_object() || !e.contains("bone") || !e["bone"].is_string()) {
            issues.push_back({at, "a collider must be an object {bone, offset, radius, tail} with the name of a bone",
                              "Write {\"bone\": \"head\", \"radius\": 0.11}."});
            continue;
        }
        SpringColliderBinding b;
        bool ok = true;
        if (!read_number(e, "radius", b.radius) || b.radius <= 0.0f) {
            issues.push_back(
                {at + "/radius", "radius must be a number above 0 (model units)", "Write \"radius\": 0.1."});
            ok = false;
        }
        if (e.contains("offset") && !read_vec3(e["offset"], b.offset)) {
            issues.push_back({at + "/offset", "offset must be an [x, y, z] array of numbers (model units)",
                              "Write \"offset\": [0, 0.05, 0]."});
            ok = false;
        }
        if (e.contains("tail")) {
            Vec3 tail;
            if (read_vec3(e["tail"], tail))
                b.tail = tail;
            else {
                issues.push_back(
                    {at + "/tail",
                     "tail must be an [x, y, z] array of numbers (model units): the other end of a capsule",
                     "Write \"tail\": [0, 0.2, 0], or leave it out for a sphere."});
                ok = false;
            }
        }
        const std::string bone = e["bone"].get<std::string>();
        if (sk) {
            b.node = find_bone(*sk, rig, bone);
            if (b.node < 0) {
                issues.push_back(
                    {at + "/bone", "'" + bone + "' is not a bone of the model", did_you_mean(bone, bones)});
                ok = false;
            }
        }
        if (ok && collidersOut && sk) collidersOut->push_back(b);
    }
}

// ------------------------------------------------------------------------------------------------------- the system --
void node_frame(const SkeletonAsset& sk, const Pose& pose, PoseFrame& f, int node) {
    const std::size_t u = std::size_t(node);
    const int p = sk.nodes[u].parent;
    if (p < 0) {
        f.pos[u] = pose.translation[u];
        f.rot[u] = pose.rotation[u];
        return;
    }
    const std::size_t pu = std::size_t(p);
    const Vec3 s = pose.scale[pu];
    const Vec3 t = pose.translation[u];
    f.pos[u] = f.pos[pu] + f.rot[pu].rotate(Vec3{t.x * s.x, t.y * s.y, t.z * s.z});
    f.rot[u] = normalize(f.rot[pu] * pose.rotation[u]);
}

bool same_matrix(const Mat4& a, const Mat4& b) {
    for (int i = 0; i < 16; ++i)
        if (a.m[i] != b.m[i]) return false;
    return true;
}

void refresh_status(SpringBones& sb) {
    SpringBonesRuntime& rt = sb.rt;
    Json status = Json::array();
    std::vector<std::string> seen;
    for (const SpringStrand& s : rt.strands) {
        if (std::find(seen.begin(), seen.end(), s.chain) != seen.end()) continue;
        seen.push_back(s.chain);
        std::size_t bones = 0;
        for (const SpringStrand& o : rt.strands)
            if (o.chain == s.chain) bones += o.nodes.size();
        status.push_back(Json::object({{"name", s.chain}, {"bones", bones}, {"active", !rt.asleep}}));
    }
    sb.status = std::move(status);
}

bool layout_is_current(const SpringBones& sb, const std::shared_ptr<const SkeletonAsset>& skeleton) {
    const SpringBonesRuntime& rt = sb.rt;
    return rt.layoutBuilt && rt.skeleton == skeleton && rt.keyStiffness == sb.stiffness &&
           rt.keyDamping == sb.damping && rt.keyGravity.x == sb.gravity.x && rt.keyGravity.y == sb.gravity.y &&
           rt.keyGravity.z == sb.gravity.z && rt.keyChains == sb.chains && rt.keyColliders == sb.colliders;
}

void make_layout(const std::string& owner, SpringBones& sb, const std::shared_ptr<const SkeletonAsset>& skeleton) {
    SpringBonesRuntime& rt = sb.rt;
    Defaults d;
    d.stiffness = clamp(finite_or(sb.stiffness, 0.5f), 0.0f, 1.0f);
    d.damping = clamp(finite_or(sb.damping, 0.2f), 0.0f, 1.0f);
    d.gravity = finite3(sb.gravity) ? sb.gravity : Vec3{0, 0, 0};
    // The particles survive a change of the parameters alone (a slider dragged in the editor): they are kept when the same strands
    // of the same model come out again.
    std::vector<std::vector<int>> oldNodes;
    for (const SpringStrand& s : rt.strands) oldNodes.push_back(s.nodes);
    const bool sameModel = rt.skeleton == skeleton && rt.layoutBuilt;
    rt.strands.clear();
    rt.colliderBindings.clear();
    std::vector<SpringIssue> issues;
    build_layout(skeleton.get(), d, sb.chains, sb.colliders, &rt.strands, &rt.colliderBindings, issues);
    bool sameStrands = sameModel && oldNodes.size() == rt.strands.size() && rt.chains.size() == rt.strands.size();
    for (std::size_t i = 0; sameStrands && i < oldNodes.size(); ++i) sameStrands = oldNodes[i] == rt.strands[i].nodes;
    rt.skeleton = skeleton;
    rt.layoutBuilt = true;
    rt.keyStiffness = sb.stiffness;
    rt.keyDamping = sb.damping;
    rt.keyGravity = sb.gravity;
    rt.keyChains = sb.chains;
    rt.keyColliders = sb.colliders;
    if (!sameStrands) rt.chains.assign(rt.strands.size(), SpringChainState{});
    rt.chainNames.clear();
    for (const SpringStrand& s : rt.strands) rt.chainNames.push_back(s.chain);
    rt.asleep = false;
    if (!issues.empty() && !rt.warned) {
        rt.warned = true;
        const SpringIssue& is = issues.front();
        FA_WARN("animation", "SpringBones on '{}': {}: {}. {}{}", owner, is.pointer, is.message, is.hint,
                issues.size() > 1 ? std::format(" ({} more problems)", issues.size() - 1) : "");
    }
    refresh_status(sb);
}

// Draws the solved pose again (the springs are off or have nothing to move) and forgets the state.
void release(Animator& an, const Pose& solved, SpringBones& sb) {
    if (sb.rt.started) animator_apply_pose(an, solved, true);
    const bool warned = sb.rt.warned;
    sb.rt = {};
    sb.rt.warned = warned;
    sb.status = Json::array();
}

// How much a matrix scales a length (the mean of its three axes).
float matrix_scale(const Mat4& m) {
    return (length(m.transform_dir({1, 0, 0})) + length(m.transform_dir({0, 1, 0})) +
            length(m.transform_dir({0, 0, 1}))) /
           3.0f;
}

// The colliders bound to `frame` (the model's pose) in world space.
void place_colliders(const std::vector<SpringColliderBinding>& bindings, const PoseFrame& frame, const Mat4& toWorld,
                     float scale, std::vector<SpringColliderShape>& out) {
    out.clear();
    for (const SpringColliderBinding& c : bindings) {
        const std::size_t u = std::size_t(c.node);
        SpringColliderShape s;
        s.centre = toWorld.transform_point(frame.pos[u] + frame.rot[u].rotate(c.offset));
        s.radius = c.radius * scale;
        if (c.tail) s.tail = toWorld.transform_point(frame.pos[u] + frame.rot[u].rotate(*c.tail));
        out.push_back(s);
    }
}

// One step of every strand of `rt` on the solved pose `solved` of the model `sk`, the entity at `toWorld`: the swung pose is left in
// `rt.pose`. `moved` says something changed since the last step, `settled` that every chain hangs still. False (nothing done) when the
// entity's scale is not usable.
bool simulate_strands(SpringBonesRuntime& rt, const SkeletonAsset& sk, const Pose& solved, const Mat4& toWorld,
                      float dt, bool& moved, bool& settled) {
    const Mat4 toModel = toWorld.inverse();
    const float scale = matrix_scale(toWorld);
    if (!(scale > 1e-6f) || !std::isfinite(scale)) return false;

    moved =
        !rt.started || !same_matrix(rt.world, toWorld) || length_sq(rt.windAccel) > 0.0f;  // a wind keeps them swinging
    const Vec3 origin = toWorld.translation();
    const Vec3 motion = rt.started ? origin - rt.lastOrigin : Vec3{0, 0, 0};

    refresh_frame(sk, solved,
                  rt.frame);  // the animated pose's global frames: where the chains and the colliders are meant to be
    rt.pose = solved;         // the pose that gets the chains' rotations (capacity kept between steps)

    place_colliders(rt.colliderBindings, rt.frame, toWorld, scale, rt.worldColliders);

    settled = true;
    for (std::size_t si = 0; si < rt.strands.size(); ++si) {
        SpringStrand& s = rt.strands[si];
        SpringChainState& state = rt.chains[si];
        SpringChainInput& in = s.input;
        const std::size_t n = s.nodes.size();
        in.rest.resize(n);
        in.length.resize(n);
        in.root = toWorld.transform_point(rt.frame.pos[std::size_t(s.nodes[0])]);
        Vec3 before = in.root;
        float total = 0.0f;
        for (std::size_t k = 0; k < n; ++k) {
            const std::size_t u = std::size_t(s.nodes[k]);
            const Vec3 tail = k + 1 < n ? rt.frame.pos[std::size_t(s.nodes[k + 1])]
                                        : rt.frame.pos[u] + rt.frame.rot[u].rotate(s.localDir[k]) * s.tipLength;
            const Vec3 w = toWorld.transform_point(tail);
            if (w.x != in.rest[k].x || w.y != in.rest[k].y || w.z != in.rest[k].z) moved = true;
            in.rest[k] = w;
            in.length[k] = length(w - before);
            total += in.length[k];
            before = w;
        }
        in.stiffness = s.stiffness;
        in.damping = s.damping;
        in.gravity = s.gravity;
        in.wind = rt.windAccel;
        in.radius = s.radius * scale;
        in.colliders = rt.worldColliders;
        if (state.started && length(motion) > std::max(kTeleportChains * total, kTeleportMin)) state.started = false;
        step_spring_chain(state, in, dt);
        if (!spring_chain_settled(state)) settled = false;

        // The bones follow the particles, root to tip: each is turned the shortest way from where the animated pose points it to
        // where its tail went, so the twist of the animated pose stays.
        for (std::size_t k = 0; k < n; ++k) {
            const int node = s.nodes[k];
            const std::size_t u = std::size_t(node);
            node_frame(sk, rt.pose, rt.frame, node);
            const Vec3 now = rt.frame.rot[u].rotate(s.localDir[k]);
            const Vec3 want = toModel.transform_point(state.position[k]) - rt.frame.pos[u];
            if (length_sq(want) < 1e-12f) continue;
            const Quat turned = normalize(rotation_between(now, want) * rt.frame.rot[u]);
            const int p = sk.nodes[u].parent;
            rt.pose.rotation[u] = p < 0 ? turned : normalize(rt.frame.rot[std::size_t(p)].conjugate() * turned);
            rt.frame.rot[u] = turned;
        }
    }
    rt.world = toWorld;
    rt.lastOrigin = origin;
    rt.started = true;
    return true;
}

const Pose& solved_pose(const Animator& an) {
    const std::size_t nodes = an.rt.skeleton->nodes.size();
    return an.rt.solvedPose.rotation.size() == nodes ? an.rt.solvedPose : an.rt.pose;
}

// What the chains start from: the pose with the BoneConstraints of the entity, when it has one that applies, else the
// solved pose. `input` names the constraint write it came from.
const Pose& spring_input(const World& world, Entity e, const SpringBones& sb, const Animator& an,
                         std::uint64_t& input) {
    input = 0;
    if (const BoneConstraints* bc = world.get<BoneConstraints>(e))
        if (const Pose* constrained = bone_constraints_pose(*bc, an, &sb)) {
            input = bc->rt.serial;
            return *constrained;
        }
    return solved_pose(an);
}

void step_entity(World& world, Entity e, SpringBones& sb, Animator& an, float dt) {
    SpringBonesRuntime& rt = sb.rt;
    const SkeletonAsset& sk = *an.rt.skeleton;
    const std::size_t nodes = sk.nodes.size();
    std::uint64_t input = 0;
    const Pose& solved = spring_input(world, e, sb, an, input);
    if (solved.rotation.size() != nodes || solved.translation.size() != nodes || solved.scale.size() != nodes ||
        nodes == 0)
        return;
    if (!sb.enabled) {
        if (rt.started) release(an, solved, sb);
        return;
    }
    if (!layout_is_current(sb, an.rt.skeleton)) make_layout(world.id_of(e), sb, an.rt.skeleton);
    if (rt.strands.empty()) {
        if (rt.started) release(an, solved, sb);
        return;
    }
    const Mat4 toWorld = world.world_matrix(e);
    // Nothing changed since the chains settled and nobody rewrote the palettes: the last write is still right.
    // The scene's wind pulls the chains, gusts included: read at the entity, so a chain in a gust is not asleep.
    rt.windAccel = {};
    if (sb.sceneWind > 0.0f && std::isfinite(sb.sceneWind)) {
        const Vec3 w = scene_wind_at(world.settings(), toWorld.translation(), world.time());
        rt.windAccel = w * (kWindSpringAcceleration * std::min(sb.sceneWind, 10.0f));
    }
    if (rt.asleep && rt.started && rt.serial == an.rt.poseSerial && same_matrix(rt.world, toWorld) &&
        length_sq(rt.windAccel) == 0.0f)
        return;

    bool moved = false, settled = true;
    if (!simulate_strands(rt, sk, solved, toWorld, dt, moved, settled)) return;
    animator_apply_pose(an, rt.pose, true);
    rt.serial = an.rt.poseSerial;
    rt.input = input;
    const bool wasAsleep = rt.asleep;
    rt.asleep = settled && !moved;
    if (rt.asleep != wasAsleep) refresh_status(sb);
}

}  // namespace

const Pose& spring_bones_step_pose(SpringBones& sb, const std::shared_ptr<const SkeletonAsset>& skeleton,
                                   const Pose& solved, const Mat4& toWorld, float dt) {
    SpringBonesRuntime& rt = sb.rt;
    const std::size_t nodes = skeleton->nodes.size();
    if (solved.rotation.size() != nodes || solved.translation.size() != nodes || solved.scale.size() != nodes ||
        !(dt > 0.0f)) {
        rt.pose = solved;
        return rt.pose;
    }
    if (!layout_is_current(sb, skeleton)) make_layout("spring_bones_step_pose", sb, skeleton);
    bool moved = false, settled = true;
    if (rt.strands.empty() || !simulate_strands(rt, *skeleton, solved, toWorld, dt, moved, settled)) {
        rt.pose = solved;
    } else {
        const bool wasAsleep = rt.asleep;
        rt.asleep = settled && !moved;
        if (rt.asleep != wasAsleep) refresh_status(sb);
    }
    return rt.pose;
}

std::vector<SpringColliderShape> spring_bones_world_colliders(World& world, Entity e) {
    std::vector<SpringColliderShape> out;
    if (!player_features().has(Feature::Mesh3D) || !world.alive(e)) return out;
    const SpringBones* sb = world.get<SpringBones>(e);
    if (!sb || !sb->colliders.is_array() || sb->colliders.empty()) return out;
    std::shared_ptr<const SkeletonAsset> skeleton;
    const Animator* an = world.get<Animator>(e);
    if (an) skeleton = an->rt.skeleton;
    if (!skeleton) {
        std::string path = an ? an->model : std::string();
        if (path.empty())
            if (const MeshRenderer* mr = world.get<MeshRenderer>(e)) path = mr->mesh;
        if (!(path.ends_with(".glb") || path.ends_with(".gltf")) || !fs::exists(path)) return out;
        auto loaded = load_skeleton(path, world.import_limits());
        if (!loaded) return out;
        skeleton = *loaded;
    }
    std::vector<SpringColliderBinding> bindings;
    std::vector<SpringIssue> issues;
    build_layout(skeleton.get(), Defaults{}, Json::array(), sb->colliders, nullptr, &bindings, issues);
    if (bindings.empty()) return out;
    std::uint64_t input = 0;
    const Pose* solved = an && an->rt.skeleton == skeleton ? &spring_input(world, e, *sb, *an, input) : nullptr;
    const Mat4 toWorld = world.world_matrix(e);
    const float scale = matrix_scale(toWorld);
    if (!(scale > 1e-6f) || !std::isfinite(scale)) return out;
    const bool posed = solved && solved->rotation.size() == skeleton->nodes.size();
    place_colliders(bindings, pose_frame(*skeleton, posed ? *solved : rest_pose(*skeleton)), toWorld, scale, out);
    return out;
}

std::vector<SpringIssue> spring_bones_check(const Json& chains, const Json& colliders, const SkeletonAsset* skeleton) {
    std::vector<SpringIssue> issues;
    build_layout(skeleton, Defaults{}, chains, colliders, nullptr, nullptr, issues);
    return issues;
}

void update_spring_bones(World& world, float dt) {
    if (!(dt > 0.0f)) return;
    if (!player_features().has(Feature::Mesh3D)) return;  // the playable player has no 3D skeleton (core/features.h)
    for (Entity e : world.entities_with<SpringBones>()) {
        if (!world.alive(e)) continue;
        SpringBones* sb = world.get<SpringBones>(e);
        Animator* an = world.get<Animator>(e);
        if (!sb || !an || !an->rt.skeleton) continue;
        if (!world.active_in_hierarchy(e)) {
            // A deactivated entity gives the animated pose back (its Animator may be still, and would keep the swung palette).
            std::uint64_t input = 0;
            const Pose& solved = spring_input(world, e, *sb, *an, input);
            if (sb->rt.started && solved.rotation.size() == an->rt.skeleton->nodes.size()) release(*an, solved, *sb);
            continue;
        }
        step_entity(world, e, *sb, *an, dt);
    }
}

}  // namespace fa
