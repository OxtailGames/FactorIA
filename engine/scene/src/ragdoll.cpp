#include "fa/scene/ragdoll.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"
#include "fa/scene/animation.h"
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

std::string bone_of(const RagdollBodies& bodies, int body) {
    return bodies.skeleton->nodes[std::size_t(bodies.list[std::size_t(body)].node)].name;
}

Error no_body(const World& world, Entity e, const RagdollBodies& bodies, const char* what, std::string_view bone) {
    std::vector<std::string> names;
    for (std::size_t i = 0; i < bodies.list.size(); ++i) names.push_back(bone_of(bodies, int(i)));
    return make_error(std::format("{}: no body of '{}' is on or above the bone '{}'", what, world.id_of(e), bone),
                      did_you_mean(bone, names));
}

bool finite(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

Json numbers(Vec3 v) { return Json::array({v.x, v.y, v.z}); }

// The list `key` of Ragdoll.reactions, made when there is none.
Json& list_of(Ragdoll& r, const char* key) {
    if (!r.reactions.is_object()) r.reactions = Json::object();
    Json& out = r.reactions[key];
    if (!out.is_array()) out = Json::array();
    return out;
}

// Where a grab holds: the entity it follows, else a point that stays where it is when the floating origin moves.
void set_target(World& world, Json& record, const RagdollGrab& grab) {
    const DVec3 origin = world.origin();
    record["to"] = grab.to.is_null() ? std::string() : world.id_of(grab.to);
    record["point"] = Json::array(
        {origin.x + double(grab.point.x), origin.y + double(grab.point.y), origin.z + double(grab.point.z)});
}
}  // namespace

std::pair<Entity, std::string> ragdoll_of(const World& world, Entity e) {
    if (!world.alive(e) || world.get<Ragdoll>(e)) return {e, {}};
    const Entity parent = world.parent(e);
    if (parent.is_null() || !world.get<Ragdoll>(parent)) return {e, {}};
    const RagdollBodies bodies = ragdoll_bodies(world, parent);
    for (std::size_t i = 0; i < bodies.list.size(); ++i)
        if (bodies.list[i].body == e) return {parent, bone_of(bodies, int(i))};
    return {e, {}};
}

Result<RagdollHitResult> ragdoll_hit(World& world, Entity e, const RagdollHit& hit) {
    auto bodies = need_ragdoll(world, e, "ragdoll.hit");
    if (!bodies) return bodies.error();
    if (!finite(hit.impulse) || (hit.point && !finite(*hit.point)))
        return make_error("ragdoll.hit: `impulse` or `point` is not a finite number",
                          "Pass [x, y, z] in newton-seconds and world units.");
    if (hit.bone.empty() && !hit.point)
        return make_error("ragdoll.hit: it needs `bone` or `point` to know what was struck",
                          "Pass \"bone\" (\"head\", \"arm_upper_l\"), \"point\": [x, y, z], or the entity a "
                          "raycast hit as `entity`.");
    int struck = -1;
    if (!hit.bone.empty()) {
        struck = bodies->find(hit.bone);
        if (struck < 0) return no_body(world, e, *bodies, "ragdoll.hit", hit.bone);
    } else {
        float best = 0.0f;
        for (std::size_t i = 0; i < bodies->list.size(); ++i) {
            const float d = length_sq(world.world_position(bodies->list[i].body) - *hit.point);
            if (struck < 0 || d < best) struck = int(i), best = d;
        }
    }
    Ragdoll& r = *world.get<Ragdoll>(e);
    clean_reactions(r);
    RagdollHitResult out;
    out.bone = bone_of(*bodies, struck);
    out.knockedDown = r.fallImpulse > 0.0f && length(hit.impulse) >= r.fallImpulse;
    if (out.knockedDown && r.state != RagdollState::Ragdoll) {
        r.state = RagdollState::Ragdoll;
        r.impulse = hit.impulse;
        r.impulseBone.clear();
        return out;
    }
    if (r.state == RagdollState::GettingUp) {
        out.ignored = true;
        return out;
    }
    // Clamped before they are narrowed or saved: a duration of 1e30 would never end.
    Json record{{"bone", out.bone},
                {"t", 0.0},
                {"time", std::clamp(std::isfinite(hit.duration) ? double(hit.duration) : 0.6, 0.0, 60.0)},
                {"strength", std::clamp(std::isfinite(hit.strength) ? double(hit.strength) : 0.1, 0.0, 1.0)},
                {"impulse", numbers(hit.impulse)}};
    if (hit.point) record["point"] = numbers(*hit.point);
    Json& hits = list_of(r, "hits");
    hits.push_back(std::move(record));
    // A burst of fire keeps the newest: each record is work in every step.
    while (hits.size() > kRagdollMostHits) hits.erase(hits.begin());
    return out;
}

Result<Entity> ragdoll_grab(World& world, Entity e, const RagdollGrab& grab) {
    auto bodies = need_ragdoll(world, e, "ragdoll.grab");
    if (!bodies) return bodies.error();
    if (grab.bone.empty())
        return make_error("ragdoll.grab: it needs `bone`, the part to hold", "For example \"hand_r\" or \"pelvis\".");
    const int held = bodies->find(grab.bone);
    if (held < 0) return no_body(world, e, *bodies, "ragdoll.grab", grab.bone);
    if (!grab.to.is_null() && !world.alive(grab.to))
        return make_error("ragdoll.grab: the entity `to` does not exist", "Pass a living entity id, or [x, y, z].");
    if (!grab.to.is_null() && (grab.to == e || world.parent(grab.to) == e))
        return make_error(std::format("ragdoll.grab: `to` is '{}' itself or one of its bodies", world.id_of(e)),
                          "Name a world point, or something else to hold it: the hand of another character.");
    if (grab.to.is_null() && !finite(grab.point))
        return make_error("ragdoll.grab: `to` is not a finite point", "Pass [x, y, z] in world units.");
    const Entity body = bodies->list[std::size_t(held)].body;
    const std::string bone = bone_of(*bodies, held);
    Ragdoll& r = *world.get<Ragdoll>(e);
    const float breakForce = std::isfinite(grab.breakForce) ? std::max(grab.breakForce, 0.0f) : 0.0f;
    const double strength = std::clamp(std::isfinite(grab.strength) ? double(grab.strength) : 0.0, 0.0, 1.0);
    // A dynamic body with no joint of its own is tied both ways; anything else is followed by a helper.
    const RigidBody3D* other = grab.to.is_null() ? nullptr : std::as_const(world).get<RigidBody3D>(grab.to);
    const bool loose = other && other->type == BodyType::Dynamic && std::as_const(world).get<Collider3D>(grab.to) &&
                       !std::as_const(world).get<Joint3D>(grab.to);

    clean_reactions(r);
    Json& grabs = list_of(r, "grabs");
    for (std::size_t i = 0; i < grabs.size(); ++i) {
        Json& g = grabs[i];
        if (g.value("bone", std::string()) != bone) continue;
        const Entity joint = world.find_by_id(g.value("joint", std::string()));
        Joint3D* jt = joint.is_null() ? nullptr : world.get<Joint3D>(joint);
        // The same kind of hold goes on with the same joint, moved: a script drags by calling this every step.
        const bool own = g.value("own", false);
        if (jt && !jt->broken && (own ? grab.to == joint : !loose && joint != grab.to)) {
            jt->breakForce = breakForce;
            g["strength"] = strength;
            set_target(world, g, grab);
            return joint;
        }
        drop_grab(world, g);
        grabs.erase(grabs.begin() + std::ptrdiff_t(i));
        break;
    }
    if (grabs.size() >= kRagdollMostHits)
        return make_error("ragdoll.grab: it is held in too many places", "Let go of some with ragdoll.release.");

    // The body may have been `loose` only now that the joint lent to it was taken back.
    const bool own = other && other->type == BodyType::Dynamic && std::as_const(world).get<Collider3D>(grab.to) &&
                     !std::as_const(world).get<Joint3D>(grab.to);
    Entity joint = grab.to;
    if (!own) {
        joint = world.create("grab " + bone);
        world.set_parent(joint, e);
        RigidBody3D& rb = world.add<RigidBody3D>(joint);
        rb.type = BodyType::Kinematic;
        Collider3D& col = world.add<Collider3D>(joint);
        col.shape = ColliderShape3D::Sphere;
        col.radius = 0.01f;
        col.isTrigger = true;
        col.mask = 0;
        col.noCollideGroup = "grab";
        const Vec3 at = grab.to.is_null() ? grab.point : world.world_position(grab.to);
        world.set_world_position(joint, at);
        world.interp_teleport(joint);
    }
    // The hold is on the bone named, wherever it is in its body: a hand held by the body of the forearm.
    Vec3 at_bone{};
    const int node = find_bone_node(*bodies->skeleton, grab.bone);
    const Pose* shown = animator_final_pose(world, e);
    if (node >= 0 && shown) {
        const Mat4 there = world.world_matrix(e) * pose_globals(*bodies->skeleton, *shown)[std::size_t(node)];
        at_bone = world.world_matrix(body).inverse().transform_point(there.translation());
    }
    Joint3D& jt = world.add<Joint3D>(joint);
    jt.type = JointType3D::Ball;
    jt.connected = body;
    jt.connectedAnchor = at_bone;
    jt.autoAnchor = false;
    jt.swingLimit = 180.0f;
    jt.breakForce = breakForce;
    Json record{{"bone", bone}, {"joint", world.id_of(joint)}, {"own", own}, {"strength", strength}};
    set_target(world, record, grab);
    grabs.push_back(std::move(record));
    const int pelvis = bodies->pelvis;
    if (held == pelvis || r.state == RagdollState::GettingUp) r.state = RagdollState::Ragdoll;
    return joint;
}

void clean_reactions(Ragdoll& r) {
    if (!r.reactions.is_object()) {
        r.reactions = Json::object();
        return;
    }
    auto is = [](const Json& record, const char* key, bool (Json::*of)() const noexcept) {
        const auto it = record.find(key);
        return it != record.end() && ((*it).*of)();
    };
    auto list = [&](const char* key, auto&& good) {
        const auto it = r.reactions.find(key);
        if (it == r.reactions.end()) return;
        if (it->is_array())
            for (std::size_t i = 0; i < it->size();) {
                if (i < kRagdollMostHits * 4 && good((*it)[i]))
                    ++i;
                else
                    it->erase(it->begin() + std::ptrdiff_t(i));
            }
        if (!it->is_array() || it->empty()) r.reactions.erase(key);
    };
    list("free", [](const Json& name) { return name.is_string(); });
    list("hits", [&](const Json& h) { return h.is_object() && is(h, "bone", &Json::is_string); });
    list("grabs", [&](const Json& g) {
        return g.is_object() && is(g, "bone", &Json::is_string) && is(g, "joint", &Json::is_string) &&
               is(g, "to", &Json::is_string) && is(g, "own", &Json::is_boolean);
    });
    if (const auto m = r.reactions.find("muscles"); m != r.reactions.end()) {
        bool good = m->is_object();
        if (good)
            for (const auto& item : m->items()) {
                good = good && item.value().is_array() && item.value().size() == 7;
                if (good)
                    for (const Json& v : item.value()) good = good && v.is_number();
            }
        if (!good) r.reactions.erase("muscles");
    }
}

void drop_grab(World& world, const Json& grab) {
    const Entity joint = world.find_by_id(grab.value("joint", std::string()));
    if (joint.is_null() || !world.alive(joint)) return;
    if (grab.value("own", false))
        world.remove<Joint3D>(joint);  // the body is the game's: only the joint was ours
    else
        world.destroy(joint);
}

Result<int> ragdoll_release(World& world, Entity e, std::string_view bone) {
    auto bodies = need_ragdoll(world, e, "ragdoll.release");
    if (!bodies) return bodies.error();
    std::string only;
    if (!bone.empty()) {
        const int i = bodies->find(bone);
        if (i < 0) return no_body(world, e, *bodies, "ragdoll.release", bone);
        only = bone_of(*bodies, i);
    }
    Ragdoll& r = *world.get<Ragdoll>(e);
    clean_reactions(r);
    if (!r.reactions.contains("grabs")) return 0;
    Json& grabs = list_of(r, "grabs");
    int count = 0;
    for (std::size_t i = 0; i < grabs.size();) {
        if (!only.empty() && grabs[i].value("bone", std::string()) != only) {
            ++i;
            continue;
        }
        drop_grab(world, grabs[i]);
        grabs.erase(grabs.begin() + std::ptrdiff_t(i));
        ++count;
    }
    return count;
}

Result<void> ragdoll_activate(World& world, Entity e, Vec3 impulse, std::string_view bone) {
    auto bodies = need_ragdoll(world, e, "ragdoll.activate");
    if (!bodies) return bodies.error();
    if (!std::isfinite(impulse.x) || !std::isfinite(impulse.y) || !std::isfinite(impulse.z))
        return make_error("ragdoll.activate: `impulse` is not a finite number", "Pass [x, y, z] in newton-seconds.");
    if (!bone.empty() && bodies->find(bone) < 0) return no_body(world, e, *bodies, "ragdoll.activate", bone);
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
        return make_error(
            std::format("ragdoll.recover: '{}' is animated, there is nothing to get up from", world.id_of(e)),
            "Let it fall first: ragdoll.activate, or Ragdoll.state = \"ragdoll\".");
    r.state = RagdollState::GettingUp;
    return {};
}

}  // namespace fa
