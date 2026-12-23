// Powered and partial ragdolls, hits and grabs (docs/animation/ANIMATION_RAGDOLL.md). Everything it keeps between steps
// is in Ragdoll.reactions, Joint3D and BoneAttachment.enabled, so a scene saved in the middle goes on after loading:
//   free    bone names of the bodies this system let go of
//   hits    the hits (and the blends back after letting go) in flight: {bone, t, time, fade, strength}
//   grabs   {bone, joint, own, to, point, strength}
//   muscles {bone: [motorHertz, motorDampingRatio, maxMotorTorque, targetRotation x, y, z, gravityScale]} as they were
//   at      the origin and id Ragdoll.anchor was taken with
//   aim     where the pelvis was wanted last step, in absolute coordinates
#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/physics/physics.h"
#include "fa/scene/bone_attachment.h"
#include "ragdoll_internal.h"

namespace fa::ragdoll_detail {
namespace {

constexpr float kMuscle = 4.0f;        // torque at full strength, in times what holds the limb out against gravity
constexpr float kFadeSeconds = 0.25f;  // a hit that has recovered: the blend from the bodies back to the animation
constexpr float kTeleport = 1.0f;      // meters in a step: the character was put somewhere else, the bodies go with it
constexpr int kBalanceRestSteps = 30;
constexpr float kGrabSpeed = 10.0f;  // m/s: how fast a grab follows a target that jumps

float clamp_length(Vec3& v, float most) {
    const float size = length(v);
    if (size > most && size > 0.0f) v = v * (most / size);
    return size;
}

double number(const Json& j, const char* key, double fallback) {
    const auto it = j.find(key);
    return it != j.end() && it->is_number() && std::isfinite(it->get<double>()) ? it->get<double>() : fallback;
}

Vec3 triple(const Json& j, std::size_t from = 0) {
    Vec3 out{};
    if (!j.is_array() || j.size() < from + 3) return out;
    for (std::size_t i = 0; i < 3; ++i)
        if (j[from + i].is_number()) out[int(i)] = float(j[from + i].get<double>());
    return out;
}

const Json* member(const Json& object, const char* key) {
    if (!object.is_object()) return nullptr;
    const auto it = object.find(key);
    return it == object.end() ? nullptr : &*it;
}

bool is_free(const World& world, const RagdollBody& b) {
    const BoneAttachment* att = world.get<BoneAttachment>(b.body);
    return att && !att->enabled;
}

const std::string& bone_name(const RagdollBodies& bodies, std::size_t i) {
    return bodies.skeleton->nodes[std::size_t(bodies.list[i].node)].name;
}

// Whether `node` is `top` or hangs from it.
bool under(const SkeletonAsset& sk, int node, int top) {
    for (std::size_t guard = 0; node >= 0 && guard <= sk.nodes.size(); ++guard) {
        if (node == top) return true;
        node = sk.nodes[std::size_t(node)].parent;
    }
    return false;
}

// The node of a bone a game wrote in the component; an unknown one is said once.
int bone_node(const World& world, Entity e, Ragdoll& r, const SkeletonAsset& sk, const std::string& name,
              const char* field) {
    const int node = find_bone_node(sk, name);
    const std::string said = "\n" + name + "\n";
    if (node < 0 && r.warnedBones.find(said) == std::string::npos && r.warnedBones.size() < 4096) {
        r.warnedBones += said;
        std::vector<std::string> names;
        for (const auto& n : sk.nodes) names.push_back(n.name);
        FA_WARN("animation", "entity '{}' Ragdoll.{}: the model has no bone '{}'. {}", world.id_of(e), field, name,
                did_you_mean(name, names));
    }
    return node;
}

// What each body is doing this step.
struct Part {
    bool wanted = false;  // physical
    float weight = 0.0f;  // how much of the bone the body gives (the rest is the animation)
    float muscle = 0.0f;  // the strength of its joint
    float yield = 1.0f;   // what a hit left of it (and of the balance)
    bool struck = false;  // a hit covers it
};

std::vector<Part> parts_of(const World& world, Entity e, Ragdoll& r, const RagdollBodies& bodies,
                           RagdollState physical) {
    const SkeletonAsset& sk = *bodies.skeleton;
    std::vector<Part> out(bodies.list.size());
    const float power = std::isfinite(r.power) ? std::clamp(r.power, 0.0f, 1.0f) : 0.0f;

    std::vector<float> factor(sk.nodes.size(), -1.0f);
    if (r.strengths.is_object())
        for (const auto& item : r.strengths.items()) {
            const int node = bone_node(world, e, r, sk, item.key(), "strengths");
            if (node >= 0 && item.value().is_number())
                factor[std::size_t(node)] = float(std::clamp(item.value().get<double>(), 0.0, 4.0));
        }
    std::vector<float> strength(bodies.list.size(), 1.0f);
    for (std::size_t i = 0; i < bodies.list.size(); ++i) {
        int node = bodies.list[i].node;
        for (std::size_t guard = 0; node >= 0 && guard <= sk.nodes.size(); ++guard) {
            if (factor[std::size_t(node)] >= 0.0f) {
                strength[i] = factor[std::size_t(node)];
                break;
            }
            node = sk.nodes[std::size_t(node)].parent;
        }
    }

    std::vector<char> byState(bodies.list.size(), physical == RagdollState::Ragdoll ? 1 : 0);
    if (r.physicalFrom.is_array())
        for (const Json& name : r.physicalFrom) {
            if (!name.is_string()) continue;
            const int top = bone_node(world, e, r, sk, name.get<std::string>(), "physicalFrom");
            if (top < 0) continue;
            for (std::size_t i = 0; i < bodies.list.size(); ++i)
                if (under(sk, bodies.list[i].node, top)) byState[i] = 1;
        }
    for (std::size_t i = 0; i < out.size(); ++i)
        if (byState[i]) out[i] = {true, 1.0f, power * strength[i], 1.0f};

    if (const Json* grabs = member(r.reactions, "grabs"))
        for (const Json& g : *grabs) {
            const int top = find_bone_node(sk, g.value("bone", std::string()));
            for (std::size_t i = 0; top >= 0 && i < out.size(); ++i) {
                if (byState[i] || !under(sk, bodies.list[i].node, top)) continue;
                const float muscle = float(number(g, "strength", 0.0)) * strength[i];
                out[i].muscle = out[i].wanted ? std::min(out[i].muscle, muscle) : muscle;
                out[i].wanted = true;
                out[i].weight = 1.0f;
            }
        }

    // Hits: the weakest and the most physical of those that cover a body.
    std::vector<float> weight(out.size(), 0.0f), yield(out.size(), 1.0f);
    std::vector<char> hit(out.size(), 0);
    if (const Json* hits = member(r.reactions, "hits"))
        for (const Json& h : *hits) {
            const int top = find_bone_node(sk, h.value("bone", std::string()));
            const double t = number(h, "t", 0.0), time = number(h, "time", 0.0);
            const double fade = number(h, "fade", double(kFadeSeconds));
            auto smooth = [](double x) {
                x = std::clamp(x, 0.0, 1.0);
                return x * x * (3.0 - 2.0 * x);
            };
            const double low = number(h, "strength", 1.0);
            const float left = t < time ? float(low + (1.0 - low) * smooth(t / time)) : 1.0f;
            const float w = t < time ? 1.0f : float(1.0 - smooth(fade > 0.0 ? (t - time) / fade : 1.0));
            for (std::size_t i = 0; top >= 0 && i < out.size(); ++i) {
                if (!under(sk, bodies.list[i].node, top)) continue;
                hit[i] = 1;
                weight[i] = std::max(weight[i], w);
                yield[i] = std::min(yield[i], left);
            }
        }
    for (std::size_t i = 0; i < out.size(); ++i) {
        if (!hit[i]) continue;
        if (!out[i].wanted) out[i] = {true, weight[i], strength[i], 1.0f};  // held by the animation until now
        out[i].muscle *= yield[i];
        out[i].yield = yield[i];
        out[i].struck = true;
    }
    return out;
}

std::set<std::string> freed(const Ragdoll& r) {
    std::set<std::string> out;
    if (const Json* list = member(r.reactions, "free"))
        for (const Json& name : *list)
            if (name.is_string()) out.insert(name.get<std::string>());
    return out;
}

void set_freed(Ragdoll& r, const std::set<std::string>& names) {
    if (names.empty()) {
        if (r.reactions.is_object()) r.reactions.erase("free");
        return;
    }
    if (!r.reactions.is_object()) r.reactions = Json::object();
    Json list = Json::array();
    for (const std::string& n : names) list.push_back(n);
    r.reactions["free"] = std::move(list);
}

RagdollBodies only(const RagdollBodies& bodies, std::size_t i) {
    RagdollBodies one;
    one.skeleton = bodies.skeleton;
    one.list = {bodies.list[i]};
    return one;
}

// A joint as it was before the muscles took it.
void restore_joint(World& world, Ragdoll& r, const std::string& bone, Entity body) {
    const Json* muscles = member(r.reactions, "muscles");
    const Json* was = muscles ? member(*muscles, bone.c_str()) : nullptr;
    if (!was || !was->is_array() || was->size() != 7) return;
    if (Joint3D* jt = world.get<Joint3D>(body)) {
        jt->motorHertz = float((*was)[0].get<double>());
        jt->motorDampingRatio = float((*was)[1].get<double>());
        jt->maxMotorTorque = float((*was)[2].get<double>());
        jt->targetRotation = triple(*was, 3);
    }
    if (RigidBody3D* rb = world.get<RigidBody3D>(body)) rb->gravityScale = float((*was)[6].get<double>());
    r.reactions["muscles"].erase(bone);
    if (r.reactions["muscles"].empty()) r.reactions.erase("muscles");
}

// The body at the top of what `i` hangs from: up the joints until one is missing or broken.
std::size_t top_of(const World& world, const RagdollBodies& bodies, std::size_t i) {
    for (std::size_t guard = 0; guard < bodies.list.size(); ++guard) {
        const Joint3D* jt = world.get<Joint3D>(bodies.list[i].body);
        if (!jt || jt->broken) break;
        std::size_t k = 0;
        while (k < bodies.list.size() && bodies.list[k].body != jt->connected) ++k;
        if (k == bodies.list.size()) break;
        i = k;
    }
    return i;
}

// Whether a broken joint cut the part `i` is on off the rest.
bool severed(const World& world, const RagdollBodies& bodies, std::size_t i) {
    const Joint3D* jt = world.get<Joint3D>(bodies.list[top_of(world, bodies, i)].body);
    return jt && jt->broken;
}

// Whether the joints above a body lead to one that the animation holds.
bool anchored(const World& world, const RagdollBodies& bodies, std::size_t i) {
    for (std::size_t guard = 0; guard <= bodies.list.size(); ++guard) {
        if (!is_free(world, bodies.list[i])) return true;
        const Joint3D* jt = world.get<Joint3D>(bodies.list[i].body);
        if (!jt || jt->broken) return false;
        std::size_t k = 0;
        while (k < bodies.list.size() && bodies.list[k].body != jt->connected) ++k;
        if (k == bodies.list.size()) return false;
        i = k;
    }
    return false;
}

// The joints' targets (the animation's local rotations) and how hard they pull towards them. A limb hanging from a held
// bone also has its weight carried: a joint's spring is only as stiff as the body next to it is heavy, so on its own it
// would droop under all that hangs further down.
void drive(World& world, Entity e, Ragdoll& r, const RagdollBodies& bodies, const std::vector<Part>& parts,
           const Pose& base) {
    const SkeletonAsset& sk = *bodies.skeleton;
    const std::vector<Mat4> now = pose_globals(sk, base);
    const std::vector<Mat4> rest = pose_globals(sk, rest_pose(sk));
    const float scale = length(column(world.world_matrix(e), 1));
    const float gravity = std::max(length(world.settings().gravity3D), 9.81f);
    float low = 0.0f, high = 0.0f;
    for (const RagdollBody& b : bodies.list) {
        const float y = rest[std::size_t(b.node)].translation().y;
        low = std::min(low, y);
        high = std::max(high, y);
    }
    for (std::size_t i = 0; i < bodies.list.size(); ++i) {
        const RagdollBody& b = bodies.list[i];
        const std::string& bone = bone_name(bodies, i);
        const Joint3D* jc = std::as_const(world).get<Joint3D>(b.body);
        if (!jc) continue;
        std::size_t parent = bodies.list.size();
        for (std::size_t k = 0; k < bodies.list.size(); ++k)
            if (bodies.list[k].body == jc->connected) parent = k;
        const float m = parts[i].muscle;
        const bool motor =
            jc->type == JointType3D::Ball || jc->type == JointType3D::Hinge || jc->type == JointType3D::SixDof;
        if (parent == bodies.list.size() || jc->broken || !motor || !is_free(world, b) || !(m > 1e-3f)) {
            restore_joint(world, r, bone, b.body);
            continue;
        }
        const float* ref = jc->reference.cdata();
        if (jc->reference.size() < 18 || jc->referenceBody != jc->connected) continue;  // made at the next step

        float carried = 0.0f;
        Vec3 weighted{};
        const std::size_t top = top_of(world, bodies, i);
        for (std::size_t k = 0; k < bodies.list.size(); ++k) {
            const RagdollBody& c = bodies.list[k];
            if (!under(sk, c.node, b.node) || top_of(world, bodies, k) != top) continue;  // past a broken joint
            const RigidBody3D* rb = std::as_const(world).get<RigidBody3D>(c.body);
            const float mass = rb ? std::max(rb->mass, 1e-4f) : 0.0f;
            carried += mass;
            weighted += (rest[std::size_t(c.node)] * c.attach).translation() * mass;
        }
        const float lever =
            carried > 0.0f ? length(weighted / carried - rest[std::size_t(b.node)].translation()) : 0.0f;
        const float torque = m * kMuscle * gravity * carried * (lever + 0.03f * (high - low)) * scale;

        const RagdollBody& p = bodies.list[parent];
        const Quat qa = rotation_of(now[std::size_t(b.node)] * b.attach);
        const Quat qb = rotation_of(now[std::size_t(p.node)] * p.attach);
        const Quat at_rest = normalize(Quat{ref[12], ref[13], ref[14], ref[15]});
        const Vec3 target = normalize(at_rest.conjugate() * (qb.conjugate() * qa)).to_euler_deg();

        Joint3D& jt = *world.get<Joint3D>(b.body);
        if (!r.reactions.is_object()) r.reactions = Json::object();
        Json& muscles = r.reactions["muscles"];
        if (!muscles.is_object()) muscles = Json::object();
        RigidBody3D* rb = world.get<RigidBody3D>(b.body);
        if (!muscles.contains(bone))
            muscles[bone] = Json::array({jt.motorHertz, jt.motorDampingRatio, jt.maxMotorTorque, jt.targetRotation.x,
                                         jt.targetRotation.y, jt.targetRotation.z, rb ? rb->gravityScale : 1.0f});
        if (rb) {
            const double was = muscles[bone][6].get<double>();
            const float scaled = anchored(world, bodies, i) ? float(was) * (1.0f - std::min(m, 1.0f)) : float(was);
            if (rb->gravityScale != scaled) rb->gravityScale = scaled;
        }
        jt.motorHertz = 3.0f + 27.0f * std::min(m, 1.0f);
        jt.motorDampingRatio = 1.0f;
        jt.maxMotorTorque = torque;
        jt.targetRotation = target;
    }
}

// The physical pelvis goes where the animation has it: one rigid change of speed to every physical body, its weight
// included, so the joints are not pulled against each other.
void balance(World& world, Physics& physics, Entity e, Ragdoll& r, const RagdollBodies& bodies,
             const std::vector<Part>& parts, const Pose& base, float dt) {
    const std::size_t pelvis = std::size_t(bodies.pelvis);
    float pull = std::isfinite(r.balance) ? std::clamp(r.balance, 0.0f, 1.0f) : 0.0f;
    // A blow to the pelvis staggers: the pull is what the hit leaves, then all of it.
    if (parts[pelvis].struck) pull = std::max(pull, parts[pelvis].yield);
    const RagdollBody& p = bodies.list[pelvis];
    const RigidBody3D* prb = std::as_const(world).get<RigidBody3D>(p.body);
    if (!(pull > 0.0f) || !prb || !is_free(world, p) || !(dt > 0.0f)) {
        if (r.reactions.is_object()) r.reactions.erase("aim"), r.reactions.erase("calm");
        return;
    }
    const std::vector<Mat4> globals = pose_globals(*bodies.skeleton, base);
    const Mat4 want = world.world_matrix(e) * globals[std::size_t(p.node)] * p.attach;
    const Mat4 have = world.world_matrix(p.body);
    const DVec3 origin = world.origin();
    const Vec3 to = want.translation(), at = have.translation();

    Vec3 moving{};
    Vec3 last = to;
    if (const Json* aim = member(r.reactions, "aim"); aim && aim->is_array() && aim->size() == 3) {
        last = {float((*aim)[0].get<double>() - origin.x), float((*aim)[1].get<double>() - origin.y),
                float((*aim)[2].get<double>() - origin.z)};
        if (length(to - last) < kTeleport) moving = (to - last) / dt;
    }
    Quat turn = rotation_of(want) * rotation_of(have).conjugate();
    if (turn.w < 0.0f) turn = {-turn.x, -turn.y, -turn.z, -turn.w};
    const Vec3 axis{turn.x, turn.y, turn.z};
    const float s = length(axis);
    Vec3 angle = s > 1e-6f ? axis * (2.0f * det::atan2(s, turn.w) / s) : axis * 2.0f;

    std::vector<Entity> physical;
    bool asleep = true, quiet = true;
    for (std::size_t i = 0; i < bodies.list.size(); ++i) {
        if (!is_free(world, bodies.list[i]) || severed(world, bodies, i)) continue;
        physical.push_back(bodies.list[i].body);
        asleep = asleep && physics.sleeping3d(bodies.list[i].body);
        const RigidBody3D* rb = std::as_const(world).get<RigidBody3D>(bodies.list[i].body);
        quiet = quiet && rb && length(rb->velocity) < 0.1f && length(rb->angularVelocity) < 30.0f;
    }
    // Asleep it stays so until the animation wants the pelvis somewhere else.
    if (asleep && length(to - last) < 0.005f) return;
    if (!r.reactions.is_object()) r.reactions = Json::object();
    r.reactions["aim"] = Json::array({origin.x + double(to.x), origin.y + double(to.y), origin.z + double(to.z)});

    const float height = length(column(world.world_matrix(e), 1));
    const bool there = quiet && length(to - at) < 0.03f * height && length(angle) < 0.08f && length(moving) < 0.01f;
    int calm = there ? int(number(r.reactions, "calm", 0.0)) + 1 : 0;
    calm = std::min(calm, kBalanceRestSteps);
    r.reactions["calm"] = calm;
    if (calm >= kBalanceRestSteps) {
        physics.put_to_sleep3d(world, physical);
        return;
    }

    const Vec3 gravity = world.settings().gravity3D * prb->gravityScale;
    const float pelvisScale = prb->gravityScale;
    Vec3 toward = (to - at) * 10.0f;
    clamp_length(toward, 5.0f);
    Vec3 dv = moving + toward - gravity * dt - prb->velocity;
    clamp_length(dv, pull * (length(gravity) + 60.0f) * dt);
    Vec3 spin = angle * 10.0f;
    clamp_length(spin, 10.0f);
    Vec3 dw = spin - prb->angularVelocity * kDegToRad;
    clamp_length(dw, pull * 200.0f * dt);
    for (const Entity body : physical)
        if (RigidBody3D* rb = world.get<RigidBody3D>(body)) {
            rb->velocity += dv + cross(dw, world.world_position(body) - at) +
                            world.settings().gravity3D * ((pelvisScale - rb->gravityScale) * dt);
            rb->angularVelocity += dw * kRadToDeg;
        }
}

// The blow of a hit: one rigid change of speed to the struck body and what hangs from it, with spin when it has a
// point, so a light hand does not leave at the speed its own mass would give it.
void strike(World& world, const RagdollBodies& bodies, Json& hit) {
    const auto impulse = hit.find("impulse");
    if (impulse == hit.end()) return;
    const Vec3 j = triple(*impulse);
    const int top = find_bone_node(*bodies.skeleton, hit.value("bone", std::string()));
    std::vector<Entity> struck;
    float mass = 0.0f;
    Vec3 centre{};
    std::size_t piece = bodies.list.size();  // the blow does not cross a broken joint
    for (std::size_t i = 0; i < bodies.list.size(); ++i) {
        const RagdollBody& b = bodies.list[i];
        const RigidBody3D* rb = std::as_const(world).get<RigidBody3D>(b.body);
        if (top < 0 || !rb || !is_free(world, b) || !under(*bodies.skeleton, b.node, top)) continue;
        if (piece == bodies.list.size()) piece = top_of(world, bodies, i);
        if (top_of(world, bodies, i) != piece) continue;
        struck.push_back(b.body);
        mass += std::max(rb->mass, 1e-4f);
        centre += world.world_position(b.body) * std::max(rb->mass, 1e-4f);
    }
    if (mass > 0.0f) {
        centre = centre / mass;
        Vec3 spin{};
        if (const auto point = hit.find("point"); point != hit.end()) {
            float inertia = 0.0f;
            for (const Entity body : struck) {
                const float m = std::max(std::as_const(world).get<RigidBody3D>(body)->mass, 1e-4f);
                inertia += m * (length_sq(world.world_position(body) - centre) + 0.01f);
            }
            spin = cross(triple(*point) - centre, j) / inertia;
            clamp_length(spin, 30.0f);
        }
        for (const Entity body : struck) {
            RigidBody3D& rb = *world.get<RigidBody3D>(body);
            rb.velocity += j / mass + cross(spin, world.world_position(body) - centre);
            rb.angularVelocity += spin * kRadToDeg;
        }
    }
    hit.erase("impulse");
    hit.erase("point");
}

// Grabs that broke or lost what held them go; the others' helpers head for their targets.
void follow_grabs(World& world, Entity e, Ragdoll& r, float dt) {
    if (!member(r.reactions, "grabs")) return;
    Json& grabs = r.reactions["grabs"];
    for (std::size_t i = 0; i < grabs.size();) {
        const Json& g = grabs[i];
        const Entity joint = world.find_by_id(g.value("joint", std::string()));
        const Joint3D* jt = joint.is_null() ? nullptr : std::as_const(world).get<Joint3D>(joint);
        const std::string to = g.value("to", std::string());
        const Entity target = to.empty() ? Entity{} : world.find_by_id(to);
        if (!jt || jt->broken || (!to.empty() && target.is_null())) {
            end_grab(world, e, g);
            grabs.erase(grabs.begin() + std::ptrdiff_t(i));
            continue;
        }
        if (!g.value("own", false) && dt > 0.0f) {
            const DVec3 origin = world.origin();
            const Json* point = member(g, "point");
            Vec3 goal{};
            if (!target.is_null())
                goal = world.world_position(target);
            else if (point && point->is_array() && point->size() == 3)
                goal = {float((*point)[0].get<double>() - origin.x), float((*point)[1].get<double>() - origin.y),
                        float((*point)[2].get<double>() - origin.z)};
            Vec3 speed = (goal - world.world_position(joint)) / dt;
            if (length(speed) * dt < 1e-4f) speed = {};
            clamp_length(speed, kGrabSpeed);
            if (RigidBody3D* rb = world.get<RigidBody3D>(joint); rb && rb->velocity != speed) rb->velocity = speed;
        }
        ++i;
    }
    if (grabs.empty()) r.reactions.erase("grabs");
}

// Nothing left to keep: the component reads as one that never reacted.
bool finished(const Ragdoll& r) {
    return !member(r.reactions, "free") && !member(r.reactions, "hits") && !member(r.reactions, "grabs") &&
           !member(r.reactions, "muscles");
}

}  // namespace

bool muscles_wanted(const Ragdoll& r, RagdollState physical) {
    if (r.reactions.is_object() && !r.reactions.empty()) return true;
    if (physical == RagdollState::Ragdoll) return r.power > 0.0f;
    return r.physicalFrom.is_array() && !r.physicalFrom.empty();
}

bool held_by_grab(const Ragdoll& r) {
    const Json* grabs = member(r.reactions, "grabs");
    return grabs && !grabs->empty();
}

std::vector<Entity> grab_helpers(const World& world, Entity e) {
    std::vector<Entity> out;
    const Ragdoll* r = world.get<Ragdoll>(e);
    if (!r) return out;
    if (const Json* grabs = member(r->reactions, "grabs"))
        for (const Json& g : *grabs) {
            if (g.value("own", false)) continue;
            const Entity joint = world.find_by_id(g.value("joint", std::string()));
            if (!joint.is_null() && world.parent(joint) == e) out.push_back(joint);
        }
    return out;
}

void muscles_apply(World& world, Entity e, Ragdoll& r, Animator& a, RagdollState physical, float dt,
                   const RagdollBodies* found) {
    clean_reactions(world, e, r);
    if (!muscles_wanted(r, physical)) {
        a.rt.ragdollPartial = false;
        return;
    }
    const RagdollBodies own = found ? RagdollBodies{} : ragdoll_bodies(world, e);
    const RagdollBodies& bodies = found ? *found : own;
    if (bodies.list.empty()) return;
    follow_grabs(world, e, r, dt);
    bool partial = false;
    if (physical == RagdollState::Animated) {
        // The free bodies stay where they are when the character walks: the joints and the balance bring them along. A
        // jump takes them with it.
        if (const Json* at = member(r.reactions, "at"); at && at->is_array() && at->size() == 4) {
            const DVec3 origin{(*at)[0].get<double>(), (*at)[1].get<double>(), (*at)[2].get<double>()};
            Mat4 was;
            if (moved_from_anchor(world, e, r, origin, (*at)[3].get<std::string>(), was) &&
                length(was.translation() - world.world_matrix(e).translation()) < kTeleport) {
                const Mat4 back = world.world_matrix(e).inverse() * was;
                for (const RagdollBody& b : bodies.list)
                    if (const Transform* t = std::as_const(world).get<Transform>(b.body); t && is_free(world, b))
                        set_local(world, b.body, back * Mat4::trs(t->position, t->rotation, t->scale));
            }
        }
        std::set<std::string> mine = freed(r);
        std::vector<Part> parts = parts_of(world, e, r, bodies, physical);
        // What nothing asks for any more (physicalFrom was changed) blends back before it is held again.
        const double blend = std::isfinite(r.blendTime) ? std::clamp(double(r.blendTime), 0.0, 10.0) : 0.0;
        for (std::size_t i = 0; i < bodies.list.size(); ++i) {  // parents come first: one blend covers its children
            if (parts[i].wanted || !mine.count(bone_name(bodies, i)) || !is_free(world, bodies.list[i])) continue;
            if (!r.reactions["hits"].is_array()) r.reactions["hits"] = Json::array();
            r.reactions["hits"].push_back(
                {{"bone", bone_name(bodies, i)}, {"t", 0.0}, {"time", 0.0}, {"fade", blend}, {"strength", 1.0}});
            parts = parts_of(world, e, r, bodies, physical);
        }
        for (std::size_t i = 0; i < bodies.list.size(); ++i) {
            if (parts[i].wanted && !is_free(world, bodies.list[i])) {
                release(world, e, only(bodies, i));
                mine.insert(bone_name(bodies, i));
            }
            partial = partial || is_free(world, bodies.list[i]);
        }
        set_freed(r, mine);
    } else {
        set_freed(r, {});
        if (r.reactions.is_object()) r.reactions.erase("at"), r.reactions.erase("aim"), r.reactions.erase("calm");
    }
    if (member(r.reactions, "hits"))
        for (Json& hit : r.reactions["hits"]) strike(world, bodies, hit);
    a.rt.ragdollPartial = partial;
}

void muscles_update(World& world, Physics& physics, Entity e, Ragdoll& r, Animator& a, RagdollState physical,
                    float dt, const RagdollBodies* found) {
    clean_reactions(world, e, r);
    if (!muscles_wanted(r, physical)) {
        a.rt.ragdollPartial = false;
        return;
    }
    const RagdollBodies own = found ? RagdollBodies{} : ragdoll_bodies(world, e);
    const RagdollBodies& bodies = found ? *found : own;
    if (bodies.list.empty()) return;

    if (member(r.reactions, "hits")) {
        Json& hits = r.reactions["hits"];
        for (std::size_t i = 0; i < hits.size();) {
            const double t = number(hits[i], "t", 0.0) + double(dt);
            const double end = number(hits[i], "time", 0.0) + number(hits[i], "fade", double(kFadeSeconds));
            if (t >= end - 1e-6) {
                hits.erase(hits.begin() + std::ptrdiff_t(i));
                continue;
            }
            hits[i]["t"] = t;
            ++i;
        }
        if (hits.empty()) r.reactions.erase("hits");
    }

    const std::vector<Part> parts = parts_of(world, e, r, bodies, physical);
    // The animation's pose: IK3D's when it ran this step, else the clip's (solvedPose may hold the bodies still).
    const Pose base = a.rt.baseSerial != a.rt.ragdollSerial && whole(a.rt.solvedPose, bodies.skeleton->nodes.size())
                          ? a.rt.solvedPose
                          : animated_pose(a);

    bool partial = false;
    if (physical == RagdollState::Animated) {
        std::set<std::string> mine = freed(r);
        for (std::size_t i = 0; i < bodies.list.size(); ++i) {
            if (parts[i].wanted || !mine.erase(bone_name(bodies, i))) continue;
            hold(world, only(bodies, i));
            restore_joint(world, r, bone_name(bodies, i), bodies.list[i].body);
        }
        set_freed(r, mine);
    }
    drive(world, e, r, bodies, parts, base);
    if (physical == RagdollState::Animated) {
        balance(world, physics, e, r, bodies, parts, base, dt);
        std::vector<float> weights(bodies.list.size(), 0.0f);
        for (std::size_t i = 0; i < bodies.list.size(); ++i) {
            if (!is_free(world, bodies.list[i])) continue;
            weights[i] = parts[i].weight;
            partial = true;
        }
        if (partial) {
            show(a, pose_of_bodies(world, e, base, bodies, &weights));
            DVec3 origin;
            std::string id;
            write_anchor(world, e, r, origin, id);
            if (!r.reactions.is_object()) r.reactions = Json::object();
            r.reactions["at"] = Json::array({origin.x, origin.y, origin.z, id});
        }
        if (finished(r)) {
            r.reactions = Json::object();
            r.anchor.assign(nullptr, 0);
        }
    }
    a.rt.ragdollPartial = partial;
}

void muscles_stop(World& world, Entity e, Ragdoll& r, Animator* a) {
    if (a) a->rt.ragdollPartial = false;
    clean_reactions(world, e, r);
    if (r.reactions.empty()) return;
    if (const Json* grabs = member(r.reactions, "grabs"))
        for (const Json& g : *grabs) end_grab(world, e, g);
    const RagdollBodies bodies = ragdoll_bodies(world, e);
    for (std::size_t i = 0; i < bodies.list.size(); ++i) {
        restore_joint(world, r, bone_name(bodies, i), bodies.list[i].body);
    }
    r.reactions = Json::object();
}

}  // namespace fa::ragdoll_detail
