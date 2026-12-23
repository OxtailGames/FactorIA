// The rigid bodies and joints of a MikuMikuDance model as SpringBones (mmd_import.h). The program runs a rigid body
// simulation; what hangs from a bone by dynamic bodies (hair, a skirt, a tail) becomes chains of particles here, and the
// bodies that follow bones become the spheres and capsules they stay out of. Collision groups, mass, friction and the
// joints' limits have no equivalent: the raw values are kept for a faithful version.
#include <algorithm>
#include <cmath>
#include <format>
#include <numeric>

#include "fa/scene/skeleton.h"  // kSkinMaxJoints
#include "mmd_import.h"
#include "vrm_import.h"  // rounded

namespace fa::mmd {

namespace {

using vrm_detail::rounded;

constexpr std::size_t kMaxColliders = 128;  // every bone of every chain tests every collider
constexpr std::size_t kMaxChains = 128;

Json triple(Vec3 v, int digits = 5) {
    return Json::array({rounded(v.x, digits), rounded(v.y, digits), rounded(v.z, digits)});
}

Vec3 mirrored(Vec3 v, float scale) { return {v.x * scale, v.y * scale, -v.z * scale}; }

float radius_of(const RigidBody& b) {
    if (b.shape == 1) return std::min({std::abs(b.size.x), std::abs(b.size.y), std::abs(b.size.z)});
    return std::abs(b.size.x);
}

Json raw_values(const Model& model) {
    Json bodies = Json::array(), joints = Json::array();
    for (const RigidBody& b : model.bodies)
        bodies.push_back(Json::object({{"name", b.name},
                                       {"bone", b.bone},
                                       {"group", b.group},
                                       {"mask", b.mask},
                                       {"shape", b.shape},
                                       {"size", triple(b.size)},
                                       {"position", triple(b.position)},
                                       {"rotation", triple(b.rotation)},
                                       {"mass", rounded(b.mass, 5)},
                                       {"moveDamping", rounded(b.moveDamping, 5)},
                                       {"turnDamping", rounded(b.turnDamping, 5)},
                                       {"restitution", rounded(b.restitution, 5)},
                                       {"friction", rounded(b.friction, 5)},
                                       {"mode", b.mode}}));
    for (const Joint& j : model.joints)
        joints.push_back(Json::object({{"name", j.name},
                                       {"type", j.type},
                                       {"a", j.a},
                                       {"b", j.b},
                                       {"position", triple(j.position)},
                                       {"rotation", triple(j.rotation)},
                                       {"positionMin", triple(j.positionMin)},
                                       {"positionMax", triple(j.positionMax)},
                                       {"rotationMin", triple(j.rotationMin)},
                                       {"rotationMax", triple(j.rotationMax)},
                                       {"positionSpring", triple(j.positionSpring)},
                                       {"rotationSpring", triple(j.rotationSpring)}}));
    return Json::object({{"bodies", std::move(bodies)}, {"joints", std::move(joints)}});
}

}  // namespace

std::vector<int> roots_of(const Model& model, const std::vector<char>& marked) {
    std::vector<char> seen(model.bones.size(), 0);
    std::vector<int> roots;
    for (std::size_t i = 0; i < marked.size(); ++i) {
        if (!marked[i]) continue;
        for (int b = int(i); b >= 0 && !seen[std::size_t(b)]; b = model.bones[std::size_t(b)].parent) {
            seen[std::size_t(b)] = 1;
            if (model.bones[std::size_t(b)].parent < 0) roots.push_back(b);
        }
    }
    return roots;
}

Physics read_physics(const Model& model, const std::vector<std::string>& nodes, const std::set<int>& keep,
                     const std::vector<double>& weight, float scale, std::vector<Json>& extras) {
    Physics out;
    if (model.bodies.empty()) return out;
    out.raw = raw_values(model);
    const std::size_t bones = model.bones.size();
    std::vector<int> body(bones, -1);  // the dynamic body that moves each bone
    for (std::size_t i = 0; i < model.bodies.size(); ++i) {
        const RigidBody& b = model.bodies[i];
        if (b.mode != 0 && b.bone >= 0 && !keep.count(b.bone) && body[std::size_t(b.bone)] < 0)
            body[std::size_t(b.bone)] = int(i);
    }
    std::vector<std::vector<int>> children(bones);
    for (std::size_t i = 0; i < bones; ++i)
        if (const int p = model.bones[i].parent; p >= 0) children[std::size_t(p)].push_back(int(i));
    // The joint that holds each body: how far it lets it turn, and whether a spring pulls it back.
    std::vector<float> freedom(model.bodies.size(), -1.0f);
    std::vector<char> sprung(model.bodies.size(), 0);
    for (const Joint& j : model.joints) {
        const std::size_t held = std::size_t(j.b);
        const Vec3 range = j.rotationMax - j.rotationMin;
        freedom[held] = std::max({std::abs(range.x), std::abs(range.y), std::abs(range.z)});
        const Vec3 s = j.rotationSpring;
        sprung[held] = s.x > 0.0f || s.y > 0.0f || s.z > 0.0f ? 1 : 0;
    }

    // Two bones at one place give a chain no direction there (SpringBones refuses the whole chain).
    const auto apart = [&](int a, int b) {
        return fa::length(model.bones[std::size_t(b)].position - model.bones[std::size_t(a)].position) * scale > 1e-4f;
    };

    // A chain starts at a moving bone whose parent does not move; where it forks, and at a bone that sits where its
    // parent does, a chain of its own starts.
    std::vector<int> starts;
    for (std::size_t i = 0; i < bones; ++i)
        if (body[i] >= 0 && (model.bones[i].parent < 0 || body[std::size_t(model.bones[i].parent)] < 0))
            starts.push_back(int(i));
    std::vector<std::vector<int>> paths;
    std::size_t left = 0;
    for (std::size_t s = 0; s < starts.size(); ++s) {
        std::vector<int> path{starts[s]};
        for (;;) {
            int next = -1;
            for (const int k : children[std::size_t(path.back())]) {
                if (body[std::size_t(k)] < 0) continue;
                if (next < 0 && apart(path.back(), k))
                    next = k;
                else
                    starts.push_back(k);
            }
            if (next < 0) break;
            path.push_back(next);
        }
        if (paths.size() >= kMaxChains)
            ++left;
        else
            paths.push_back(std::move(path));
    }

    // The joints the skin has whatever happens, and what each chain adds to them.
    std::vector<char> fixed(bones, 0), weighted(bones, 0);
    for (std::size_t i = 0; i < bones; ++i) {
        fixed[i] = keep.count(int(i)) ? 1 : 0;
        weighted[i] = weight[i] > 0.0 ? 1 : 0;
    }
    // A root takes the weight of the bones under it that do not fit (choose_joints).
    for (const int root : roots_of(model, weighted)) fixed[std::size_t(root)] = 1;
    std::size_t joints = std::size_t(std::count(fixed.begin(), fixed.end(), char(1)));
    std::vector<std::size_t> adds(paths.size(), 0);
    std::vector<double> held_weight(paths.size(), 0.0);
    for (std::size_t p = 0; p < paths.size(); ++p)
        for (const int bone : paths[p]) {
            adds[p] += fixed[std::size_t(bone)] ? 0u : 1u;
            held_weight[p] += weight[std::size_t(bone)];
        }
    joints += std::accumulate(adds.begin(), adds.end(), std::size_t{0});
    std::vector<char> still(paths.size(), 0);
    std::size_t stilled = 0;
    if (joints > std::size_t(kSkinMaxJoints)) {
        std::vector<std::size_t> order(paths.size());
        std::iota(order.begin(), order.end(), std::size_t{0});
        // Each chain has a first bone of its own, so the order is total.
        std::sort(order.begin(), order.end(), [&](std::size_t a, std::size_t b) {
            return held_weight[a] != held_weight[b] ? held_weight[a] < held_weight[b]
                                                    : paths[a].front() < paths[b].front();
        });
        for (std::size_t k = 0; k < order.size() && joints > std::size_t(kSkinMaxJoints); ++k) {
            if (adds[order[k]] == 0) continue;
            joints -= adds[order[k]];
            still[order[k]] = 1;
            ++stilled;
        }
    }

    Json chains = Json::array();
    for (std::size_t p = 0; p < paths.size(); ++p) {
        if (still[p]) continue;
        const std::vector<int>& path = paths[p];
        const std::string chain = nodes[std::size_t(path.front())];
        float radius = 0.0f, drag = 0.0f, range = 0.0f, spring = 0.0f;
        Vec3 direction{0.0f, -1.0f, 0.0f};
        float length = 0.1f;
        for (std::size_t k = 0; k < path.size(); ++k) {
            const int bone = path[k];
            const Bone& at = model.bones[std::size_t(bone)];
            const RigidBody& held = model.bodies[std::size_t(body[std::size_t(bone)])];
            // Where the bone ends: the next of the chain, else a child bone elsewhere, else as far past its body as the
            // body is.
            Vec3 end = at.position + (held.position - at.position) * 2.0f;
            if (k + 1 < path.size()) {
                end = model.bones[std::size_t(path[k + 1])].position;
            } else {
                for (const int child : children[std::size_t(bone)])
                    if (apart(bone, child)) {
                        end = model.bones[std::size_t(child)].position;
                        break;
                    }
            }
            const Vec3 d = mirrored(end - at.position, scale);
            const float len = fa::length(d);
            if (len > 1e-4f) {
                direction = d / len;
                length = len;
            }
            Json& e = extras[std::size_t(bone)];
            if (!e.is_object()) e = Json::object();
            e["chain"] = chain;
            e["chainIndex"] = 0;
            e["axis"] = triple(direction, 6);
            e["length"] = rounded(length, 6);
            out.bones.push_back(bone);
            radius += radius_of(held) * scale;
            drag += std::clamp(held.moveDamping, 0.0f, 1.0f);
            const std::size_t index = std::size_t(body[std::size_t(bone)]);
            range += freedom[index] < 0.0f ? 1.0f : std::min(freedom[index], 3.1416f);
            spring += sprung[index] ? 1.0f : 0.0f;
        }
        const float n = float(path.size());
        // Ours, not the program's: a narrow joint or a sprung one returns harder, a damped body loses speed faster.
        const float stiffness = std::clamp(0.5f - range / n * 0.13f + spring / n * 0.2f, 0.05f, 0.8f);
        const float damping = std::clamp(drag / n * 0.4f, 0.05f, 0.6f);
        chains.push_back(Json::object({{"root", chain},
                                       {"stiffness", rounded(stiffness, 4)},
                                       {"damping", rounded(damping, 4)},
                                       {"gravity", triple({0.0f, -2.0f, 0.0f}, 4)},
                                       {"radius", rounded(radius / n, 4)}}));
        ++out.chains;
    }
    if (left)
        out.warnings.push_back(std::format("Only {} chains were made: {} more were left still.", kMaxChains, left));
    if (stilled)
        out.warnings.push_back(std::format("With every chain the skin would have more than {} joints: {} chains with "
                                           "the least weight were left still.",
                                           kSkinMaxJoints, stilled));
    if (out.chains == 0) return out;

    Json colliders = Json::array();
    std::size_t over = 0, boxes = 0;
    for (const RigidBody& b : model.bodies) {
        if (b.mode != 0 || b.bone < 0 || !(radius_of(b) > 0.0f)) continue;
        if (colliders.size() >= kMaxColliders) {
            ++over;
            continue;
        }
        const Vec3 from = model.bones[std::size_t(b.bone)].position;
        Vec3 centre = b.position;
        Json entry = Json::object({{"bone", nodes[std::size_t(b.bone)]}});
        if (b.shape == 2 && b.size.y > 0.0f) {
            const Quat turn =
                Quat::from_euler_deg({degrees(b.rotation.x), degrees(b.rotation.y), degrees(b.rotation.z)});
            const Vec3 half = turn.rotate({0.0f, b.size.y * 0.5f, 0.0f});
            entry["offset"] = triple(mirrored(centre - half - from, scale));
            entry["tail"] = triple(mirrored(centre + half - from, scale));
        } else {
            entry["offset"] = triple(mirrored(centre - from, scale));
        }
        boxes += b.shape == 1 ? 1u : 0u;
        entry["radius"] = rounded(std::max(radius_of(b) * scale, 1e-4f), 5);
        colliders.push_back(std::move(entry));
    }
    out.colliders = colliders.size();
    out.component = Json::object({{"chains", std::move(chains)}});
    if (!colliders.empty()) out.component["colliders"] = std::move(colliders);
    out.warnings.push_back(
        std::format("The rigid bodies became {} SpringBones chains and {} colliders: an approximation (no collision "
                    "groups, mass or "
                    "joint limits; its stiffness and gravity are not the program's). Tune SpringBones in the prefab.",
                    out.chains, out.colliders));
    if (boxes) out.warnings.push_back(std::format("{} box colliders became spheres of their thinnest side.", boxes));
    if (over)
        out.warnings.push_back(std::format("Only {} colliders were kept: {} more were left out.", kMaxColliders, over));
    return out;
}

}  // namespace fa::mmd
