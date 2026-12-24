#include "fa/runtime/ragdoll.h"

#include <algorithm>
#include <cmath>
#include <optional>

#include "fa/core/asset_manifest.h"
#include "fa/core/det_math.h"
#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/ragdoll.h"
#include "ragdoll_internal.h"

namespace fa {

namespace {

constexpr int kRestSteps = 15;          // slow for this long, a ragdoll is at rest for the budget
constexpr float kRestSpeed = 0.5f;      // m/s: no body of it is faster then
constexpr int kMostSteps = 1000000;     // of a settle interval
constexpr float kStillDrift = 0.05f;    // m: a body that stays this near where it was is lying still
constexpr int kStillSteps = 30;         // steps, however short settleTime is: more than a body at the top of a throw
constexpr float kTrembleSpin = 360.0f;  // deg/s: a body turning faster than this is really moving

// What the system keeps in Ragdoll.progress while the character is not animated: saved and hashed with the scene.
struct Progress {
    RagdollState applied = RagdollState::Animated;  // the state the system last acted on
    std::string id;                                 // the entity it was written for (a copy starts its own)
    std::int64_t order = 0;                         // when it went physical, against the other ragdolls
    int slow = 0;                                   // steps the pelvis has been slow
    int calm = 0;                                   // steps every body has stayed where `at` says
    std::vector<Vec3> at;                           // where the bodies were when `calm` started
    float follow = 0.0f;                            // how far under the pelvis the entity is kept while there is room
    DVec3 origin;                                   // World::origin() when `anchor` was written
    bool waiting = false;                           // it could not stand up: it tries again
    int retry = 0;                                  // steps until then
    std::string clip;                               // the get-up clip playing ("" = none)
    double time = 0.0;                              // seconds into getting up
    bool resumed = false;                           // Ragdoll.resumeState was written
};

const char* name_of(RagdollState s) {
    return s == RagdollState::Ragdoll ? "ragdoll" : s == RagdollState::GettingUp ? "gettingUp" : "animated";
}

// A saved file may hold anything: every value is read with its type and its range.
double number(const Json& j, const char* key, double lowest, double highest) {
    const auto it = j.find(key);
    if (it == j.end() || !it->is_number()) return 0.0;
    const double v = it->get<double>();
    return std::isfinite(v) ? std::clamp(v, lowest, highest) : 0.0;
}

std::string text(const Json& j, const char* key) {
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

bool flag(const Json& j, const char* key) {
    const auto it = j.find(key);
    return it != j.end() && it->is_boolean() && it->get<bool>();
}

Progress read_progress(const Json& j) {
    Progress p;
    if (!j.is_object()) return p;
    const std::string applied = text(j, "applied");
    p.applied = applied == "ragdoll"     ? RagdollState::Ragdoll
                : applied == "gettingUp" ? RagdollState::GettingUp
                                         : RagdollState::Animated;
    p.id = text(j, "id");
    p.order = std::int64_t(number(j, "order", 0.0, 1e15));
    p.slow = int(number(j, "slow", 0.0, kMostSteps));
    p.calm = int(number(j, "calm", 0.0, kMostSteps));
    if (const auto a = j.find("at"); a != j.end() && a->is_array() && a->size() % 3 == 0 && a->size() <= 3 * 512) {
        auto part = [&](std::size_t i) {
            const double v = (*a)[i].is_number() ? (*a)[i].get<double>() : 0.0;
            return std::isfinite(v) ? float(std::clamp(v, -1e9, 1e9)) : 0.0f;
        };
        for (std::size_t i = 0; i < a->size(); i += 3) p.at.push_back({part(i), part(i + 1), part(i + 2)});
    }
    p.follow = float(number(j, "follow", 0.0, 1e6));
    if (const auto o = j.find("origin"); o != j.end() && o->is_array() && o->size() == 3) {
        auto at = [&](std::size_t i) { return (*o)[i].is_number() ? (*o)[i].get<double>() : 0.0; };
        p.origin = {at(0), at(1), at(2)};
    }
    p.waiting = flag(j, "waiting");
    p.retry = int(number(j, "retry", 0.0, kMostSteps));
    p.clip = text(j, "clip");
    p.time = number(j, "time", 0.0, 1e9);
    p.resumed = flag(j, "resumed");
    return p;
}

Json write_progress(const Progress& p) {
    if (p.applied == RagdollState::Animated) return Json::object();
    Json j = {{"applied", name_of(p.applied)},
              {"id", p.id},
              {"order", p.order},
              {"slow", p.slow},
              {"calm", p.calm},
              {"follow", p.follow},
              {"origin", Json::array({p.origin.x, p.origin.y, p.origin.z})}};
    if (!p.at.empty()) {
        Json at = Json::array();
        for (const Vec3& v : p.at)
            for (const float part : {v.x, v.y, v.z}) at.push_back(part);
        j["at"] = std::move(at);
    }
    if (p.waiting) {
        j["waiting"] = true;
        j["retry"] = p.retry;
    }
    if (p.applied == RagdollState::GettingUp) {
        j["clip"] = p.clip;
        j["time"] = p.time;
        j["resumed"] = p.resumed;
    }
    return j;
}

void save(Ragdoll& r, const Progress& p) {
    Json j = write_progress(p);
    if (j != r.progress) r.progress = std::move(j);
}

void emit(World& world, Entity e, RagdollState state, RagdollState previous, const std::string& clip = {},
          const char* blocked = nullptr) {
    Json data = {{"id", world.id_of(e)}, {"state", name_of(state)}, {"previous", name_of(previous)}};
    if (!clip.empty()) data["clip"] = clip;
    if (blocked) data["blocked"] = blocked;
    world.events().game.push_back(GameEvent{"ragdoll.state", std::move(data), e});
}

// The entities with a Ragdoll, in the order of their ids: the same after a load as before the save.
std::vector<Entity> ragdolls(World& world, bool active = true) {
    std::vector<Entity> out = world.entities_with<Ragdoll>();
    std::erase_if(out, [&](Entity e) {
        return !world.alive(e) || world.pending_destroy(e) || world.active_in_hierarchy(e) != active;
    });
    std::sort(out.begin(), out.end(), [&](Entity a, Entity b) { return world.id_of(a) < world.id_of(b); });
    return out;
}

}  // namespace

namespace ragdoll_detail {

Vec3 column(const Mat4& m, int c) { return {m.at(c, 0), m.at(c, 1), m.at(c, 2)}; }

namespace {
Quat quat_of_axes(Vec3 x, Vec3 y, Vec3 z) {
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

}  // namespace

Quat rotation_of(const Mat4& m, Vec3 scale) {
    auto unscaled = [](Vec3 v, float s) { return std::fabs(s) > 1e-6f ? v / s : v; };
    const Vec3 x = normalize(unscaled(column(m, 0), scale.x));
    Vec3 y = unscaled(column(m, 1), scale.y);
    y = normalize(y - x * dot(x, y));
    return quat_of_axes(x, y, cross(x, y));
}

Quat rotation_of(const Mat4& m) {
    return rotation_of(m, {length(column(m, 0)), length(column(m, 1)), length(column(m, 2))});
}

void set_local(World& world, Entity e, const Mat4& m) {
    if (Transform* t = world.get<Transform>(e)) decompose_trs(m, t->position, t->rotation, t->scale);
}

bool whole(const Pose& p, std::size_t nodes) {
    return p.translation.size() == nodes && p.rotation.size() == nodes && p.scale.size() == nodes;
}

Pose animated_pose(const Animator& a) {
    return whole(a.rt.pose, a.rt.skeleton->nodes.size()) ? a.rt.pose : rest_pose(*a.rt.skeleton);
}

namespace {
Mat4 local_of(const Pose& p, int n) {
    return Mat4::translate(p.translation[std::size_t(n)]) * Mat4::from_quat(p.rotation[std::size_t(n)]) *
           Mat4::scale(p.scale[std::size_t(n)]);
}

}  // namespace

// A bone with a body is where the body is, the others keep their local pose of the animation.
Pose pose_of_bodies(const World& world, Entity e, const Pose& base, const RagdollBodies& bodies,
                    const std::vector<float>* weights) {
    const SkeletonAsset& sk = *bodies.skeleton;
    Pose out = base;
    const Mat4 toModel = world.world_matrix(e).inverse();
    std::vector<int> on(sk.nodes.size(), -1);
    for (std::size_t i = 0; i < bodies.list.size(); ++i)
        if (std::size_t(bodies.list[i].node) < on.size()) on[std::size_t(bodies.list[i].node)] = int(i);
    std::vector<Mat4> globals(sk.nodes.size(), Mat4::identity());
    for (int n : sk.order) {
        const int parent = sk.nodes[std::size_t(n)].parent;
        const Mat4 above = parent < 0 ? Mat4::identity() : globals[std::size_t(parent)];
        const int i = on[std::size_t(n)];
        const float w = i < 0 ? 0.0f : (weights ? (*weights)[std::size_t(i)] : 1.0f);
        if (w > 0.0f) {
            const RagdollBody& b = bodies.list[std::size_t(i)];
            const Mat4 local = above.inverse() * (toModel * world.world_matrix(b.body) * b.attach.inverse());
            Vec3& at = out.translation[std::size_t(n)];
            Quat& turn = out.rotation[std::size_t(n)];
            const Quat of_body = rotation_of(local, out.scale[std::size_t(n)]);
            at = w >= 1.0f ? local.translation() : at + (local.translation() - at) * w;
            turn = w >= 1.0f ? of_body : slerp(turn, of_body, w);
        }
        globals[std::size_t(n)] = above * local_of(out, n);
    }
    return out;
}

void show(Animator& a, const Pose& pose) {
    a.rt.solvedPose = pose;
    animator_apply_pose(a, pose);
    a.rt.ragdollSerial = a.rt.baseSerial;
    a.rt.palettePending = false;
}

void write_anchor(World& world, Entity e, Ragdoll& r, DVec3& origin, std::string& id) {
    const Mat4 m = world.world_matrix(e);
    r.anchor.assign(m.data(), 16);
    origin = world.origin();
    id = world.id_of(e);
}

// Whether something other than the ragdoll moved the character since write_anchor (a script, a parent that moves). `was` is
// where the anchor says it was, in today's origin.
bool moved_from_anchor(World& world, Entity e, const Ragdoll& r, const DVec3& taken, const std::string& id, Mat4& was) {
    if (id != world.id_of(e) || r.anchor.size() != 16) return false;
    was = Mat4::identity();
    for (int c = 0; c < 4; ++c)
        for (int row = 0; row < 4; ++row) was.at(c, row) = r.anchor[std::size_t(c * 4 + row)];
    const DVec3 origin = world.origin();
    was.at(3, 0) += float(taken.x - origin.x);
    was.at(3, 1) += float(taken.y - origin.y);
    was.at(3, 2) += float(taken.z - origin.z);
    const Mat4 now = world.world_matrix(e);
    bool moved = false;
    for (int c = 0; c < 4; ++c)
        for (int row = 0; row < 3; ++row)
            moved = moved || std::fabs(was.at(c, row) - now.at(c, row)) > (c == 3 ? 1e-4f : 1e-5f);
    return moved;
}

void release(World& world, Entity e, const RagdollBodies& bodies) {
    const Mat4 toLocal = world.world_matrix(e).inverse();
    for (const RagdollBody& b : bodies.list) {
        BoneAttachment* att = world.get<BoneAttachment>(b.body);
        if (!att || !att->enabled) continue;
        const Mat4 at = world.world_matrix(b.body);
        att->enabled = false;
        world.clear_bone_frame(b.body);
        set_local(world, b.body, toLocal * at);
    }
}

void hold(World& world, const RagdollBodies& bodies) {
    for (const RagdollBody& b : bodies.list)
        if (BoneAttachment* att = world.get<BoneAttachment>(b.body)) att->enabled = true;
}

}  // namespace ragdoll_detail

using namespace ragdoll_detail;

namespace {

// While physical the bodies are independent of the character: what moved it did not move them.
void keep_bodies(World& world, Entity e, const Ragdoll& r, const Progress& p, const RagdollBodies& bodies) {
    Mat4 was;
    if (!moved_from_anchor(world, e, r, p.origin, p.id, was)) return;
    const Mat4 back = world.world_matrix(e).inverse() * was;
    auto stay = [&](Entity body) {
        if (const Transform* t = std::as_const(world).get<Transform>(body))
            set_local(world, body, back * Mat4::trs(t->position, t->rotation, t->scale));
    };
    for (const RagdollBody& b : bodies.list) stay(b.body);
    for (const Entity helper : grab_helpers(world, e)) stay(helper);
}

void forget(Ragdoll& r, Animator* a) {
    r.state = RagdollState::Animated;
    r.settled = false;
    r.impulse = {};
    r.impulseBone.clear();
    r.progress = Json::object();
    r.fromPose.assign(nullptr, 0);
    r.anchor.assign(nullptr, 0);
    if (!a) return;
    a->rt.ragdollPose = false;
    a->rt.palettePending = true;  // the animation's pose again, at once
}

void give_impulse(World& world, Ragdoll& r, const RagdollBodies& bodies) {
    const Vec3 j = r.impulse;
    const bool finite = std::isfinite(j.x) && std::isfinite(j.y) && std::isfinite(j.z);
    if (finite && j != Vec3{}) {
        const int only = r.impulseBone.empty() ? -1 : bodies.find(r.impulseBone);
        float mass = 0.0f;
        for (std::size_t i = 0; i < bodies.list.size(); ++i)
            if (only < 0 || std::size_t(only) == i)
                if (const RigidBody3D* rb = std::as_const(world).get<RigidBody3D>(bodies.list[i].body);
                    rb && rb->type == BodyType::Dynamic)
                    mass += std::max(rb->mass, 1e-4f);
        for (std::size_t i = 0; mass > 0.0f && i < bodies.list.size(); ++i)
            if (only < 0 || std::size_t(only) == i)
                if (RigidBody3D* rb = world.get<RigidBody3D>(bodies.list[i].body); rb && rb->type == BodyType::Dynamic)
                    rb->velocity += j / mass;
    }
    r.impulse = {};
    r.impulseBone.clear();
}

// Moves the character's entity by `delta` in the world, its free bodies staying where they are.
void move_keeping_bodies(World& world, Entity e, Entity root, const RagdollBodies& bodies, Vec3 delta) {
    if (length_sq(delta) < 1e-10f) return;
    world.set_world_position(root, world.world_position(root) + delta);
    const Vec3 local = world.world_matrix(e).inverse().transform_dir(delta);
    for (const RagdollBody& b : bodies.list)
        if (Transform* t = world.get<Transform>(b.body)) t->position = t->position - local;
    for (const Entity helper : grab_helpers(world, e))
        if (Transform* t = world.get<Transform>(helper)) t->position = t->position - local;
}

RaycastOptions around(World& world, Entity root) {
    RaycastOptions o;
    if (const CharacterController3D* cc = std::as_const(world).get<CharacterController3D>(root)) o.mask = cc->mask;
    o.ignore = root;  // and everything that hangs from it: its bodies, what it holds
    o.ignoreTriggers = true;
    return o;
}

// The entity goes where the pelvis is: over it and `follow` under it, never under the ground.
void follow_pelvis(World& world, Physics& physics, Entity e, const Progress& p, const RagdollBodies& bodies) {
    const Entity root = ragdoll_character_root(world, e);
    const Vec3 pelvis = world.world_position(bodies.list[std::size_t(bodies.pelvis)].body);
    Vec3 to{pelvis.x, pelvis.y - p.follow, pelvis.z};
    if (auto hit = physics.raycast3d(world, pelvis, {0, -1, 0}, p.follow + 0.05f, around(world, root)))
        to.y = std::max(to.y, hit->point.y);
    move_keeping_bodies(world, e, root, bodies, to - world.world_position(root));
}

bool bodies_sleeping(const Physics& physics, const RagdollBodies& bodies) {
    return std::all_of(bodies.list.begin(), bodies.list.end(),
                       [&](const RagdollBody& b) { return physics.sleeping3d(b.body); });
}

// Every body is near where it was when the window started, and none moves fast.
bool lies_still(const World& world, const RagdollBodies& bodies, const std::vector<Vec3>& at) {
    if (at.size() != bodies.list.size()) return false;
    for (std::size_t i = 0; i < at.size(); ++i) {
        const RigidBody3D* rb = world.get<RigidBody3D>(bodies.list[i].body);
        if (!rb || length(rb->velocity) >= kRestSpeed || length(rb->angularVelocity) >= kTrembleSpin) return false;
        if (length(world.world_position(bodies.list[i].body) - at[i]) > kStillDrift) return false;
    }
    return true;
}

// Counts how long it has been at rest. A heavy head on a light neck can tremble on the floor for ever, too much for the
// solver's own sleep: bodies that all stay where they are for the settle time are put to sleep (never without gravity,
// where a slow drift is real motion).
void count_rest(World& world, Physics& physics, Ragdoll& r, Progress& p, const RagdollBodies& bodies, float dt) {
    const RigidBody3D* rb = std::as_const(world).get<RigidBody3D>(bodies.list[std::size_t(bodies.pelvis)].body);
    const float time = std::isfinite(r.settleTime) ? std::clamp(r.settleTime, 0.0f, 60.0f) : 1.0f;
    const int steps = std::clamp(int(std::min(time / std::max(dt, 1e-6f), float(kMostSteps)) + 0.5f), 1, kMostSteps);
    p.slow = rb && length(rb->velocity) < r.settleSpeed ? std::min(p.slow + 1, steps) : 0;
    r.settled = p.slow >= steps;
    if (length(world.settings().gravity3D) < 1.0f || bodies_sleeping(physics, bodies)) {
        p.calm = 0;
        p.at.clear();
        return;
    }
    if (!lies_still(world, bodies, p.at)) {
        p.calm = 0;
        p.at.clear();
        for (const RagdollBody& b : bodies.list) p.at.push_back(world.world_position(b.body));
        return;
    }
    const int window = std::max(steps, kStillSteps);
    p.calm = std::min(p.calm + 1, window);
    if (p.calm < window) return;
    std::vector<Entity> all;
    for (const RagdollBody& b : bodies.list) all.push_back(b.body);
    physics.put_to_sleep3d(world, all);
}

int retry_steps(const Ragdoll& r, float dt) {
    const float time = std::isfinite(r.settleTime) ? std::clamp(r.settleTime, 0.1f, 60.0f) : 1.0f;
    return std::clamp(int(std::min(time / std::max(dt, 1e-6f), float(kMostSteps)) + 0.5f), 1, kMostSteps);
}

float model_height(const SkeletonAsset& sk) {
    const std::vector<Mat4> globals = pose_globals(sk, rest_pose(sk));
    float low = 0.0f, high = 0.0f;
    bool any = false;
    for (const SkelSkin& s : sk.skins)
        for (int j : s.joints) {
            if (j < 0 || std::size_t(j) >= globals.size()) continue;
            const float y = globals[std::size_t(j)].translation().y;
            low = any ? std::min(low, y) : y;
            high = any ? std::max(high, y) : y;
            any = true;
        }
    return high - low;
}

// Where it can stand: the ground under the pelvis and room above it. `why`: "air" or "room".
std::optional<float> standing_ground(World& world, Physics& physics, Entity e, const SkeletonAsset& sk,
                                     const RagdollBodies& bodies, const char*& why) {
    const Entity root = ragdoll_character_root(world, e);
    const CharacterController3D* cc = std::as_const(world).get<CharacterController3D>(root);
    const float scale = length(column(world.world_matrix(root), 1));
    const float height =
        std::max(cc ? cc->height * scale : model_height(sk) * length(column(world.world_matrix(e), 1)), 0.01f);
    const Vec3 pelvis = world.world_position(bodies.list[std::size_t(bodies.pelvis)].body);
    const RaycastOptions options = around(world, root);
    why = "air";
    const auto ground =
        physics.raycast3d(world, pelvis + Vec3{0, 0.1f * height, 0}, {0, -1, 0}, 0.85f * height, options);
    if (!ground) return std::nullopt;
    why = "room";
    const float floor = ground->point.y;
    const Vec3 above{pelvis.x, floor + 0.02f * height, pelvis.z};
    if (physics.raycast3d(world, above, {0, 1, 0}, 0.98f * height, options)) return std::nullopt;
    CastShape ball;
    ball.radius = std::clamp(cc ? cc->radius * scale : 0.15f * height, 0.001f, 0.3f * height);
    const Vec3 from{pelvis.x, floor + ball.radius + 0.02f * height, pelvis.z};
    const Vec3 to{pelvis.x, floor + height - ball.radius, pelvis.z};
    if (physics.shape_cast3d(world, ball, from, to, options)) return std::nullopt;
    return floor;
}

struct GetUp {
    const AnimClip* clip = nullptr;
    std::string name;
    float yaw = 0.0f;  // radians about +Y from the character's heading now
    float miss = 0.0f;
};

// The get-up clip whose first pose is nearest to how the body lies, and the turn about +Y that brings it there. Compared
// by the joints that have a body, from the pelvis, in the world, each weighted with the mass of its body: the trunk and
// the thighs say whether it lies on its front or its back, wherever the hands ended up.
GetUp nearest_clip(World& world, Entity e, const Ragdoll& r, const Animator& a, const RagdollBodies& bodies,
                   const std::vector<Mat4>& lying) {
    const SkeletonAsset& sk = *a.rt.skeleton;
    std::vector<std::string> names;
    if (r.getUpClips.is_array())
        for (const Json& n : r.getUpClips)
            if (n.is_string() && names.size() < 64) names.push_back(n.get<std::string>());
    const bool own = !names.empty();
    if (!own) names = {"get_up_front", "get_up_back"};
    const Mat4 toWorld = world.world_matrix(e);
    const int pelvis = bodies.list[std::size_t(bodies.pelvis)].node;
    auto from_pelvis = [&](const std::vector<Mat4>& g, int n) {
        return toWorld.transform_dir(g[std::size_t(n)].translation() - g[std::size_t(pelvis)].translation());
    };
    std::vector<float> weight;
    for (const RagdollBody& b : bodies.list) {
        const RigidBody3D* rb = std::as_const(world).get<RigidBody3D>(b.body);
        weight.push_back(rb && std::isfinite(rb->mass) ? std::clamp(rb->mass, 1e-4f, 1e6f) : 1e-4f);
    }
    GetUp best;
    for (const std::string& name : names) {
        const AnimClip* clip = animator_clip(a, name);
        if (!clip) {
            if (own)
                FA_WARN("animation", "entity '{}' Ragdoll: the Animator has no clip '{}' (Ragdoll.getUpClips)",
                        world.id_of(e), name);
            continue;
        }
        Pose first = rest_pose(sk);
        sample_clip(sk, *clip, 0.0f, first);
        const std::vector<Mat4> g = pose_globals(sk, first);
        float along = 0.0f, across = 0.0f;
        for (std::size_t i = 0; i < bodies.list.size(); ++i) {
            const Vec3 p = from_pelvis(lying, bodies.list[i].node), q = from_pelvis(g, bodies.list[i].node);
            along += weight[i] * (p.x * q.x + p.z * q.z);
            across += weight[i] * (p.x * q.z - p.z * q.x);
        }
        const float yaw = det::atan2(across, along), c = det::cos(yaw), s = det::sin(yaw);
        float miss = 0.0f;
        for (std::size_t i = 0; i < bodies.list.size(); ++i) {
            const Vec3 p = from_pelvis(lying, bodies.list[i].node), q = from_pelvis(g, bodies.list[i].node);
            miss += weight[i] * length_sq(p - Vec3{c * q.x + s * q.z, q.y, -s * q.x + c * q.z});
        }
        if (!best.clip || miss < best.miss) best = {clip, name, yaw, miss};
    }
    return best;
}

constexpr std::size_t kNodeFloats = 7;  // translation and rotation of a node in Ragdoll.fromPose

void pack(Ragdoll& r, const Pose& pose) {
    std::vector<float> data;
    data.reserve(pose.translation.size() * kNodeFloats);
    for (std::size_t n = 0; n < pose.translation.size(); ++n) {
        const Vec3 t = pose.translation[n];
        const Quat q = pose.rotation[n];
        data.insert(data.end(), {t.x, t.y, t.z, q.x, q.y, q.z, q.w});
    }
    r.fromPose.assign(data.data(), data.size());
}

Pose unpack(const Ragdoll& r, const Pose& like) {
    Pose out = like;
    if (r.fromPose.size() != like.translation.size() * kNodeFloats) return out;
    for (std::size_t n = 0; n < out.translation.size(); ++n) {
        const std::size_t at = n * kNodeFloats;
        out.translation[n] = {r.fromPose[at], r.fromPose[at + 1], r.fromPose[at + 2]};
        out.rotation[n] = {r.fromPose[at + 3], r.fromPose[at + 4], r.fromPose[at + 5], r.fromPose[at + 6]};
    }
    return out;
}

// Turns and places the character as it lies, on `floor`, and starts the blend from the pose of the bodies.
void stand_up(World& world, Entity e, Ragdoll& r, Progress& p, Animator& a, const RagdollBodies& bodies, float floor) {
    const SkeletonAsset& sk = *a.rt.skeleton;
    Pose lying = pose_of_bodies(world, e, animated_pose(a), bodies);
    const std::vector<Mat4> was = pose_globals(sk, lying);
    const GetUp up = nearest_clip(world, e, r, a, bodies, was);
    Pose target = up.clip ? rest_pose(sk) : animated_pose(a);
    if (up.clip) sample_clip(sk, *up.clip, 0.0f, target);
    const std::vector<Mat4> aim = pose_globals(sk, target);

    const Entity root = ragdoll_character_root(world, e);
    const int pelvis = bodies.list[std::size_t(bodies.pelvis)].node;
    const Vec3 at = world.world_position(bodies.list[std::size_t(bodies.pelvis)].body);
    const Mat4 before = world.world_matrix(e);
    if (up.yaw != 0.0f)
        if (Transform* t = world.get<Transform>(root)) {
            const Quat turned = Quat{0.0f, det::sin(up.yaw * 0.5f), 0.0f, det::cos(up.yaw * 0.5f)} *
                                rotation_of(world.world_matrix(root));
            const Entity parent = world.parent(root);
            const Quat above = parent.is_null() ? Quat{} : rotation_of(world.world_matrix(parent));
            t->rotation = normalize(above.conjugate() * turned).to_euler_deg();
        }
    const CharacterController3D* cc = std::as_const(world).get<CharacterController3D>(root);
    const float feet = cc ? (cc->center.y - cc->height * 0.5f) * length(column(world.world_matrix(root), 1)) : 0.0f;
    const Vec3 lands = world.world_matrix(e).transform_point(aim[std::size_t(pelvis)].translation());
    const Vec3 rootAt = world.world_position(root);
    world.set_world_position(root, {rootAt.x + at.x - lands.x, floor - feet, rootAt.z + at.z - lands.z});

    // The pose of the bodies as seen from the new place: what is above the pelvis takes the target's values, the pelvis
    // and the rest stay where they are in the world.
    const Mat4 moved = world.world_matrix(e).inverse() * before;
    std::vector<bool> above(sk.nodes.size(), false);
    for (int n = sk.nodes[std::size_t(pelvis)].parent; n >= 0 && !above[std::size_t(n)];
         n = sk.nodes[std::size_t(n)].parent)
        above[std::size_t(n)] = true;
    std::vector<Mat4> globals(sk.nodes.size(), Mat4::identity());
    for (int n : sk.order) {
        const int parent = sk.nodes[std::size_t(n)].parent;
        const Mat4 base = parent < 0 ? Mat4::identity() : globals[std::size_t(parent)];
        if (above[std::size_t(n)]) {
            lying.translation[std::size_t(n)] = target.translation[std::size_t(n)];
            lying.rotation[std::size_t(n)] = target.rotation[std::size_t(n)];
        } else {
            const Mat4 local = base.inverse() * (moved * was[std::size_t(n)]);
            lying.translation[std::size_t(n)] = local.translation();
            lying.rotation[std::size_t(n)] = rotation_of(local, lying.scale[std::size_t(n)]);
        }
        globals[std::size_t(n)] = base * local_of(lying, n);
    }
    pack(r, lying);

    hold(world, bodies);
    world.interp_teleport(root);
    world.interp_teleport(e);
    for (const RagdollBody& b : bodies.list) world.interp_teleport(b.body);
    p.applied = RagdollState::GettingUp;
    p.clip = up.clip ? up.name : std::string();
    p.time = 0.0;
    p.resumed = false;
    p.waiting = false;
    p.slow = 0;
    r.state = RagdollState::GettingUp;
    r.settled = false;
    r.anchor.assign(nullptr, 0);
    if (!up.clip) {
        if (!r.resumeState.empty()) a.state = r.resumeState;
        p.resumed = true;
    }
    show(a, lying);
    emit(world, e, RagdollState::GettingUp, RagdollState::Ragdoll, p.clip);
}

float smooth(double x) {
    const float t = float(std::clamp(x, 0.0, 1.0));
    return t * t * (3.0f - 2.0f * t);
}

// One step of getting up: from the captured pose into the clip, through it, and into the animation.
void rise(World& world, Entity e, Ragdoll& r, Progress& p, Animator& a, float dt) {
    const SkeletonAsset& sk = *a.rt.skeleton;
    p.time += double(dt);
    const double blend = std::isfinite(r.blendTime) ? std::clamp(double(r.blendTime), 0.0, 10.0) : 0.0;
    const Pose now = animated_pose(a);
    const Pose from = unpack(r, now);
    const AnimClip* clip = p.clip.empty() ? nullptr : animator_clip(a, p.clip);
    Pose out;
    bool done = false;
    if (clip) {
        const double length = std::max(double(clip->duration), 0.0);
        const double back = std::max(length, blend);  // when the blend into the animation starts
        Pose at = rest_pose(sk);
        sample_clip(sk, *clip, float(std::min(p.time, length)), at);
        if (p.time < blend)
            out = blend_poses(from, at, smooth(p.time / blend));
        else if (p.time < back)
            out = std::move(at);
        else
            out = blend_poses(at, now, smooth(blend > 0.0 ? (p.time - back) / blend : 1.0));
        if (p.time >= back && !p.resumed) {
            if (!r.resumeState.empty()) a.state = r.resumeState;
            p.resumed = true;
        }
        done = p.time >= back + blend - 1e-6;
    } else {
        out = blend_poses(from, now, smooth(blend > 0.0 ? p.time / blend : 1.0));
        done = p.time >= blend - 1e-6;
    }
    show(a, out);
    if (done) {
        forget(r, &a);
        p = {};
        emit(world, e, RagdollState::Animated, RagdollState::GettingUp);
    }
}

// Over SceneSettings.ragdollBudget, the oldest ragdolls at rest sleep at once: by age and rest, never by camera or clock.
// `found` holds, per entry of `all`, the bodies this step has collected already (an empty list: collect them here).
void keep_budget(World& world, Physics& physics, const std::vector<Entity>& all,
                 const std::vector<RagdollBodies>& found) {
    const int budget = world.settings().ragdollBudget;
    if (budget <= 0) return;
    // Within the budget whatever their bodies do: nothing to look at.
    int limp = 0;
    for (Entity e : all) {
        const Ragdoll* r = std::as_const(world).get<Ragdoll>(e);
        if (r && read_progress(r->progress).applied == RagdollState::Ragdoll) ++limp;
    }
    if (limp <= budget) return;
    struct Awake {
        std::int64_t order;
        std::string id;
        std::vector<Entity> bodies;
        bool resting;
    };
    std::vector<Awake> awake;
    for (std::size_t i = 0; i < all.size(); ++i) {
        const Entity e = all[i];
        const Ragdoll* r = std::as_const(world).get<Ragdoll>(e);
        if (!r) continue;
        const Progress p = read_progress(r->progress);
        if (p.applied != RagdollState::Ragdoll) continue;
        const RagdollBodies own = found[i].list.empty() ? ragdoll_bodies(world, e) : RagdollBodies{};
        const RagdollBodies& bodies = found[i].list.empty() ? own : found[i];
        if (bodies.list.empty() || bodies_sleeping(physics, bodies)) continue;
        Awake one{p.order, world.id_of(e), {}, p.slow >= kRestSteps || r->settled};
        for (const RagdollBody& b : bodies.list) {
            one.bodies.push_back(b.body);
            const RigidBody3D* rb = std::as_const(world).get<RigidBody3D>(b.body);
            one.resting = one.resting && rb && length(rb->velocity) < kRestSpeed;
        }
        awake.push_back(std::move(one));
    }
    if (awake.size() <= std::size_t(budget)) return;
    std::sort(awake.begin(), awake.end(),
              [](const Awake& a, const Awake& b) { return a.order != b.order ? a.order < b.order : a.id < b.id; });
    std::size_t over = awake.size() - std::size_t(budget);
    for (const Awake& one : awake) {
        if (over == 0) break;
        if (!one.resting) continue;
        physics.put_to_sleep3d(world, one.bodies);
        --over;
    }
}

bool possible() {
    return feature_on(player_features(), Feature::Mesh3D) && feature_on(player_features(), Feature::Physics3D);
}

}  // namespace

void ragdoll_let_go(World& world, Entity e) {
    Ragdoll* r = world.get<Ragdoll>(e);
    if (!r || r->reactions.empty()) return;
    const bool partial = read_progress(r->progress).applied == RagdollState::Animated;
    muscles_stop(world, e, *r, world.get<Animator>(e));
    if (!partial) return;
    hold(world, ragdoll_bodies(world, e));
    r->anchor.assign(nullptr, 0);
}

void ragdoll_apply(World& world, Physics& physics, float dt) {
    (void)physics;
    if (!possible() || world.count<Ragdoll>() == 0) return;
    const assets::VersionHold once;  // every character's bodies ask for its model's sockets
    // A character made inactive lets go of everything: nothing runs for it until it is back.
    for (Entity e : ragdolls(world, false))
        if (!world.get<Ragdoll>(e)->reactions.empty()) ragdoll_let_go(world, e);
    const std::vector<Entity> all = ragdolls(world);
    std::int64_t latest = 0;
    for (Entity e : all) latest = std::max(latest, read_progress(world.get<Ragdoll>(e)->progress).order);
    for (Entity e : all) {
        Ragdoll& r = *world.get<Ragdoll>(e);
        clean_reactions(world, e, r);
        Progress p = read_progress(r.progress);
        Animator* a = world.get<Animator>(e);
        if (r.state == RagdollState::Animated) {
            if (p.applied == RagdollState::Animated) {
                if (a) muscles_apply(world, e, r, *a, p.applied, dt);
                continue;
            }
            muscles_stop(world, e, r, a);
            const RagdollBodies bodies = ragdoll_bodies(world, e);
            hold(world, bodies);
            update_bone_attachments(world);
            for (const RagdollBody& b : bodies.list) world.interp_teleport(b.body);
            forget(r, a);
            emit(world, e, RagdollState::Animated, p.applied);
            continue;
        }
        const RagdollBodies bodies = ragdoll_bodies(world, e);
        if (!a || !a->rt.skeleton || bodies.list.empty()) {
            // The first step of a scene: the Animator reads its model after this.
            if (a && !bodies.list.empty()) {
                a->rt.ragdollPose = true;
                if (r.state == RagdollState::Ragdoll && p.applied == RagdollState::Animated) continue;
                keep_bodies(world, e, r, p, bodies);
                continue;
            }
            FA_WARN("animation",
                    "entity '{}' Ragdoll: it needs an Animator with a skinned model and bodies (ragdoll.create makes "
                    "them), so it stays animated",
                    world.id_of(e));
            forget(r, a);
            continue;
        }
        a->rt.ragdollPose = true;
        if (r.state == RagdollState::Ragdoll && p.applied != RagdollState::Ragdoll) {
            const RagdollState previous = p.applied;
            const Entity root = ragdoll_character_root(world, e);
            release(world, e, bodies);
            p = {};
            p.applied = RagdollState::Ragdoll;
            p.order = ++latest;
            p.follow = std::max(0.0f, world.world_position(bodies.list[std::size_t(bodies.pelvis)].body).y -
                                          world.world_position(root).y);
            r.settled = false;
            r.fromPose.assign(nullptr, 0);
            write_anchor(world, e, r, p.origin, p.id);
            emit(world, e, RagdollState::Ragdoll, previous);
        } else if (r.state == RagdollState::GettingUp && p.applied == RagdollState::Animated) {
            forget(r, a);  // nothing to get up from
            continue;
        }
        if (p.applied == RagdollState::Ragdoll) {
            keep_bodies(world, e, r, p, bodies);
            give_impulse(world, r, bodies);
            muscles_apply(world, e, r, *a, p.applied, dt, &bodies);
        }
        save(r, p);
    }
}

void ragdoll_update(World& world, Physics& physics, float dt) {
    if (!possible() || world.count<Ragdoll>() == 0) return;
    const assets::VersionHold once;
    const std::vector<Entity> all = ragdolls(world);
    std::vector<RagdollBodies> found(all.size());  // for the budget: a character's bodies are collected once
    for (std::size_t i = 0; i < all.size(); ++i) {
        const Entity e = all[i];
        Ragdoll& r = *world.get<Ragdoll>(e);
        clean_reactions(world, e, r);
        Progress p = read_progress(r.progress);
        Animator* a = world.get<Animator>(e);
        if (p.applied == RagdollState::Animated && r.state == RagdollState::Animated) {
            if (a && a->rt.skeleton) muscles_update(world, physics, e, r, *a, p.applied, dt);
            continue;
        }
        if (p.applied == RagdollState::Animated || r.state == RagdollState::Animated || !a || !a->rt.skeleton) continue;
        a->rt.ragdollPose = true;
        if (p.applied == RagdollState::GettingUp) {
            if (r.state == RagdollState::GettingUp) rise(world, e, r, p, *a, dt);
            save(r, p);
            continue;
        }
        const RagdollBodies& bodies = found[i] = ragdoll_bodies(world, e);
        if (bodies.list.empty()) continue;
        const bool asleep = bodies_sleeping(physics, bodies);
        // Asleep it is already there, unless something moved the character.
        if (Mat4 was; !asleep || moved_from_anchor(world, e, r, p.origin, p.id, was))
            follow_pelvis(world, physics, e, p, bodies);
        count_rest(world, physics, r, p, bodies, dt);
        bool attempt = r.state == RagdollState::GettingUp;
        const bool asked = attempt && !p.waiting;
        // Held, the retry waits too: standing up would tear it from the hand.
        if (!attempt && p.waiting && !held_by_grab(r)) attempt = --p.retry <= 0;
        if (!attempt && !p.waiting) attempt = r.autoGetUp && r.settled && !held_by_grab(r);
        if (attempt) {
            const char* why = "";
            if (const auto floor = standing_ground(world, physics, e, *a->rt.skeleton, bodies, why)) {
                muscles_stop(world, e, r, a);
                stand_up(world, e, r, p, *a, bodies, *floor);
                save(r, p);
                continue;
            }
            const bool told = p.waiting;
            r.state = RagdollState::Ragdoll;
            p.waiting = true;
            p.retry = retry_steps(r, dt);
            if (asked || !told) emit(world, e, RagdollState::Ragdoll, RagdollState::Ragdoll, {}, why);
        }
        muscles_update(world, physics, e, r, *a, p.applied, dt, &bodies);
        if (!asleep || a->rt.baseSerial != a->rt.ragdollSerial)
            show(*a, pose_of_bodies(world, e, animated_pose(*a), bodies));
        write_anchor(world, e, r, p.origin, p.id);
        save(r, p);
    }
    keep_budget(world, physics, all, found);
}

}  // namespace fa
