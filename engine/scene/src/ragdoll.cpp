#include "fa/scene/ragdoll.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/world.h"

namespace fa {

namespace {
constexpr std::string_view kGroup = "ragdoll:";

std::shared_ptr<const SkeletonAsset> skeleton_of(const World& world, Entity e) {
    if (const Animator* a = world.get<Animator>(e); a && a->rt.skeleton) return a->rt.skeleton;
    const std::string path = skinned_model_path(world, e);
    if (path.empty()) return nullptr;
    auto r = load_skeleton(path, world.import_limits());
    return r ? *r : nullptr;
}
}  // namespace

int RagdollBodies::find(std::string_view bone) const {
    if (!skeleton) return -1;
    int node = find_bone_node(*skeleton, bone);
    for (std::size_t guard = 0; node >= 0 && guard <= skeleton->nodes.size(); ++guard) {
        for (std::size_t i = 0; i < list.size(); ++i)
            if (list[i].node == node) return int(i);
        node = skeleton->nodes[std::size_t(node)].parent;
    }
    return -1;
}

Entity ragdoll_character_root(const World& world, Entity e) {
    for (Entity p = e; !p.is_null(); p = world.parent(p))
        if (world.get<CharacterController3D>(p)) return p;
    return e;
}

RagdollBodies ragdoll_bodies(const World& world, Entity e) {
    RagdollBodies out;
    if (!world.alive(e)) return out;
    std::vector<std::pair<Entity, const BoneAttachment*>> found;
    for (Entity c : world.children(e)) {
        const BoneAttachment* a = world.get<BoneAttachment>(c);
        if (!a || world.pending_destroy(c) || !world.get<RigidBody3D>(c)) continue;
        const Collider3D* col = world.get<Collider3D>(c);
        if (!col || !col->noCollideGroup.starts_with(kGroup)) continue;
        if (!a->target.is_null() && a->target != e) continue;
        found.emplace_back(c, a);
    }
    if (found.empty()) return out;
    out.skeleton = skeleton_of(world, e);
    if (!out.skeleton) return out;
    const SkeletonAsset& sk = *out.skeleton;
    const std::vector<ModelSocket> sockets = model_sockets(skinned_model_path(world, e));
    std::vector<RagdollBody> at(sk.nodes.size());
    for (const auto& [c, a] : found) {
        const auto point = find_attach_point(sk, sockets, a->bone);
        if (!point || !at[std::size_t(point->node)].body.is_null()) continue;  // no such bone, or it has its body
        at[std::size_t(point->node)] = {c, point->node, point->local * Mat4::trs(a->offset, a->rotation, a->scale)};
    }
    for (int n : sk.order)
        if (!at[std::size_t(n)].body.is_null()) out.list.push_back(at[std::size_t(n)]);
    if (out.list.empty()) return out;
    out.pelvis = 0;
    if (const Ragdoll* r = world.get<Ragdoll>(e); r && !r->rootBone.empty()) {
        const int node = find_bone_node(sk, r->rootBone);
        for (std::size_t i = 0; i < out.list.size(); ++i)
            if (out.list[i].node == node) out.pelvis = int(i);
    }
    return out;
}

namespace {
Result<RagdollBodies> need_ragdoll(World& world, Entity e, const char* what) {
    if (!world.alive(e)) return make_error(std::format("{}: the entity does not exist", what));
    if (!world.get<Ragdoll>(e))
        return make_error(std::format("{}: entity '{}' has no Ragdoll component", what, world.id_of(e)),
                          "Run ragdoll.create {\"entity\": \"" + world.id_of(e) +
                              "\"} on a character with a skeleton: it makes the bodies and adds the Ragdoll.");
    RagdollBodies bodies = ragdoll_bodies(world, e);
    if (bodies.list.empty())
        return make_error(std::format("{}: entity '{}' has a Ragdoll and no bodies", what, world.id_of(e)),
                          "Its bodies are its direct children with a BoneAttachment, a RigidBody3D and a Collider3D "
                          "whose noCollideGroup starts with \"ragdoll:\": make them with ragdoll.create.");
    return bodies;
}
}  // namespace

Result<void> ragdoll_activate(World& world, Entity e, Vec3 impulse, std::string_view bone) {
    auto bodies = need_ragdoll(world, e, "ragdoll.activate");
    if (!bodies) return bodies.error();
    if (!std::isfinite(impulse.x) || !std::isfinite(impulse.y) || !std::isfinite(impulse.z))
        return make_error("ragdoll.activate: `impulse` is not a finite number", "Pass [x, y, z] in newton-seconds.");
    if (!bone.empty() && bodies->find(bone) < 0) {
        std::vector<std::string> names;
        for (const RagdollBody& b : bodies->list) names.push_back(bodies->skeleton->nodes[std::size_t(b.node)].name);
        return make_error(std::format("ragdoll.activate: no body of '{}' is on or above the bone '{}'", world.id_of(e),
                                      bone),
                          did_you_mean(bone, names));
    }
    Ragdoll& r = *world.get<Ragdoll>(e);
    r.state = RagdollState::Ragdoll;
    r.impulse = impulse;
    r.impulseBone = std::string(bone);
    return {};
}

Result<void> ragdoll_recover(World& world, Entity e) {
    auto bodies = need_ragdoll(world, e, "ragdoll.recover");
    if (!bodies) return bodies.error();
    Ragdoll& r = *world.get<Ragdoll>(e);
    if (r.state == RagdollState::Animated)
        return make_error(std::format("ragdoll.recover: '{}' is animated, there is nothing to get up from",
                                      world.id_of(e)),
                          "Let it fall first: ragdoll.activate, or Ragdoll.state = \"ragdoll\".");
    r.state = RagdollState::GettingUp;
    return {};
}

}  // namespace fa
