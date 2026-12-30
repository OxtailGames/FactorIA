#include "fa/scene/spring_bones.h"

#include <algorithm>
#include <cmath>
#include <string>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/component_features.h"
#include "fa/scene/components.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

// ------------------------------------------------------------------------------------------------------ SpringBones2D --
constexpr std::size_t kMaxChainBones2D = 64;  // bones a chain follows; a longer one is cut here
constexpr float kTeleportChains2D =
    10.0f;  // the root moved further than this many chain lengths in a step: not dragged

// An angle in degrees in (-180, 180]; fmod is exact, so the bits are the same everywhere.
float wrap_degrees(float a) {
    a = std::fmod(a, 360.0f);
    if (a > 180.0f)
        a -= 360.0f;
    else if (a <= -180.0f)
        a += 360.0f;
    return a;
}

bool finite2(Vec2 v) { return std::isfinite(v.x) && std::isfinite(v.y); }

bool read_json_number(const Json& obj, const char* key, float& out) {
    if (!obj.contains(key)) return true;
    const Json& v = obj[key];
    if (!v.is_number()) return false;
    const double d = v.get<double>();
    if (!std::isfinite(d)) return false;
    out = float(std::clamp(d, -1e9, 1e9));
    return true;
}

Entity first_bone_child(const World& w, Entity e) {
    for (Entity c : w.children(e))
        if (w.alive(c) && w.has<Bone2D>(c)) return c;
    return kNullEntity;
}

void warn_once(World& world, Entity e, SpringBones2D& sb, const std::string& what, const std::string& hint) {
    if (sb.rt.warned) return;
    sb.rt.warned = true;
    FA_WARN("animation", "SpringBones2D on '{}': {}. {}", world.id_of(e), what, hint);
}

// The Json is built again only when what it says changed (a chain that keeps swinging says the same every step).
void set_status(SpringBones2D& sb, std::size_t bones, bool active) {
    SpringBones2DRuntime& rt = sb.rt;
    if (rt.statusActive == int(active) && rt.statusBones == bones && sb.status.is_object() && !sb.status.empty())
        return;
    rt.statusBones = bones;
    rt.statusActive = int(active);
    sb.status = Json::object({{"bones", bones}, {"active", active}});
}

// Puts the bones back on the pose the clips gave them and forgets the state.
void release2d(World& world, SpringBones2D& sb) {
    SpringBones2DRuntime& rt = sb.rt;
    if (rt.started)
        for (std::size_t k = 0; k < rt.bones.size(); ++k) {
            if (!world.alive(rt.bones[k])) continue;
            Transform* t = world.get<Transform>(rt.bones[k]);
            if (t && t->rotation.z == rt.written[k]) t->rotation.z = rt.restAngle[k];
        }
    const bool warned = rt.warned;
    rt = {};
    rt.warned = warned;
    sb.status = Json::object();
}

bool layout_ok2d(const World& world, const SpringBones2D& sb) {
    const SpringBones2DRuntime& rt = sb.rt;
    if (!rt.layoutBuilt || rt.bones.empty() || rt.keyRoot != sb.root || rt.keyColliders != sb.colliders) return false;
    for (Entity b : rt.bones)
        if (!world.alive(b) || !world.has<Bone2D>(b) || !world.has<Transform>(b)) return false;
    return true;
}

// Finds the bones of the chain and the entities of the colliders. False (and a warning) when there is no chain.
bool make_layout2d(World& world, Entity e, SpringBones2D& sb) {
    SpringBones2DRuntime& rt = sb.rt;
    release2d(world, sb);
    rt.keyRoot = sb.root;
    rt.keyColliders = sb.colliders;
    rt.layoutBuilt = true;
    Entity first = e;
    if (!sb.root.empty()) {
        first = world.find(sb.root);
        if (first.is_null() || !world.alive(first)) {
            warn_once(world, e, sb, "root '" + sb.root + "' is not an entity of the scene",
                      "Name the entity of the chain's first bone (its name or id), or leave root empty to use this "
                      "entity.");
            return false;
        }
    }
    if (!world.has<Bone2D>(first) || !world.has<Transform>(first)) {
        warn_once(world, e, sb, "the first bone '" + world.id_of(first) + "' has no Bone2D",
                  "Put SpringBones2D on the entity of the chain's first Bone2D, or set root to its name.");
        return false;
    }
    for (Entity b = first; !b.is_null() && rt.bones.size() < kMaxChainBones2D; b = first_bone_child(world, b))
        if (world.has<Transform>(b)) rt.bones.push_back(b);
    rt.restAngle.assign(rt.bones.size(), 0.0f);
    rt.written.assign(rt.bones.size(), 0.0f);
    rt.colliderEntities.clear();
    rt.sceneEntities = world.entity_count();
    rt.sinceLookup = 0.0f;
    if (!sb.colliders.is_array()) {
        warn_once(world, e, sb, "/colliders is not an array",
                  "Write [{\"entity\": \"head\", \"offset\": [0, 0], \"radius\": 12}] or [].");
    } else {
        for (std::size_t i = 0; i < sb.colliders.size(); ++i) {
            const Json& c = sb.colliders[i];
            Entity ce = kNullEntity;
            if (c.is_object() && c.contains("entity") && c["entity"].is_string())
                ce = world.find(c["entity"].get<std::string>());
            if (ce.is_null()) {
                warn_once(world, e, sb, "/colliders/" + std::to_string(i) + "/entity names no entity of the scene",
                          "Write {\"entity\": \"head\", \"radius\": 12} with the name or id of an entity.");
            }
            rt.colliderEntities.push_back(ce);
        }
    }
    return true;
}

void step_entity2d(World& world, Entity e, SpringBones2D& sb, float dt) {
    SpringBones2DRuntime& rt = sb.rt;
    if (!sb.enabled) {
        if (rt.started) release2d(world, sb);
        return;
    }
    if (!layout_ok2d(world, sb)) {
        const bool found = make_layout2d(world, e, sb);
        if (!found || rt.bones.empty()) {
            set_status(sb, 0, false);
            return;
        }
    }
    if (rt.bones.empty()) return;
    const std::size_t n = rt.bones.size();

    // What the clips and IK2D gave each bone: its angle, unless it is still the one this system wrote (then the pose did not
    // change and the rest angle is the one kept). Put the animated pose back for a moment to read where it puts the bones.
    // A write through the mutable `get` drops the cached world matrices of the bone and its children: only angles that differ are written.
    const World& readOnly = world;
    for (std::size_t k = 0; k < n; ++k) {
        const float now = readOnly.get<Transform>(rt.bones[k])->rotation.z;
        if (!rt.started || now != rt.written[k]) rt.restAngle[k] = now;
        if (now != rt.restAngle[k]) world.get<Transform>(rt.bones[k])->rotation.z = rt.restAngle[k];
    }
    SpringChainInput& in = rt.input;
    in.rest.resize(n);
    in.length.resize(n);
    const BoneSegment firstSeg = bone_world_segment(world, rt.bones[0]);
    in.root = {firstSeg.origin.x, firstSeg.origin.y, 0.0f};
    float total = 0.0f;
    for (std::size_t k = 0; k < n; ++k) {
        const BoneSegment seg = bone_world_segment(world, rt.bones[k]);
        in.rest[k] = {seg.tip.x, seg.tip.y, 0.0f};
        in.length[k] = length(seg.tip - seg.origin);
        total += in.length[k];
    }
    in.stiffness = sb.stiffness;
    in.damping = sb.damping;
    in.gravity = {finite2(sb.gravity) ? sb.gravity.x : 0.0f, finite2(sb.gravity) ? sb.gravity.y : 0.0f, 0.0f};
    in.wind = {};
    if (sb.sceneWind > 0.0f && std::isfinite(sb.sceneWind)) {
        // The pull of the scene's wind at the first bone, in world units per second squared (a metre is 100 units in 2D).
        const Vec3 w = scene_wind_field(world.settings(), world.time()).at_2d({in.root.x, in.root.y, 0.0f});
        in.wind = w * (kWindSpringAcceleration * std::min(sb.sceneWind, 10.0f));
    }
    in.radius = 0.0f;
    in.colliders.clear();
    // Looking a missing collider up by name walks the scene: do it when the scene gained or lost an entity, or once a second.
    rt.sinceLookup += dt;
    const std::size_t sceneEntities = world.entity_count();
    const bool lookAgain = rt.sinceLookup >= 1.0f || sceneEntities != rt.sceneEntities;
    if (lookAgain) {
        rt.sinceLookup = 0.0f;
        rt.sceneEntities = sceneEntities;
    }
    for (std::size_t i = 0; i < rt.colliderEntities.size(); ++i) {
        Entity ce = rt.colliderEntities[i];
        if (lookAgain && (ce.is_null() || !world.alive(ce)) && sb.colliders[i].is_object() &&
            sb.colliders[i].contains("entity") && sb.colliders[i]["entity"].is_string())
            ce = rt.colliderEntities[i] = world.find(sb.colliders[i]["entity"].get<std::string>());  // spawned since
        if (ce.is_null() || !world.alive(ce) || !sb.colliders[i].is_object()) continue;
        Vec2 offset{0, 0};
        float radius = 8.0f;
        const Json& c = sb.colliders[i];
        if (c.contains("offset") && c["offset"].is_array() && c["offset"].size() == 2 && c["offset"][0].is_number() &&
            c["offset"][1].is_number())
            offset = {float(std::clamp(c["offset"][0].get<double>(), -1e9, 1e9)),
                      float(std::clamp(c["offset"][1].get<double>(), -1e9, 1e9))};
        if (!read_json_number(c, "radius", radius) || !(radius > 0.0f)) radius = 8.0f;
        const Affine2 m = Affine2::from_mat4(world.world_matrix(ce));
        const Vec2 centre = m.apply(offset);
        in.colliders.push_back({Vec3{centre.x, centre.y, 0.0f}, radius * std::sqrt(std::fabs(m.determinant())), {}});
    }
    const Vec2 origin = firstSeg.origin;
    if (rt.started && length(origin - rt.lastOrigin) > std::max(kTeleportChains2D * total, 1.0f))
        rt.chain.started = false;
    step_spring_chain(rt.chain, in, dt);
    const bool settled = spring_chain_settled(rt.chain);

    // Turn the bones from the root down: each points from where its origin is now to its particle, the shortest way from the
    // animated angle, inside its limits.
    for (std::size_t k = 0; k < n; ++k) {
        const Transform* t = readOnly.get<Transform>(rt.bones[k]);
        const Bone2D* bone = readOnly.get<Bone2D>(rt.bones[k]);
        const Entity parent = world.parent(rt.bones[k]);
        const Affine2 parentWorld = parent.is_null() ? Affine2{} : Affine2::from_mat4(world.world_matrix(parent));
        bool invertible = true;
        const Affine2 inverse = parentWorld.inverse(&invertible);
        const Vec2 head = Affine2::from_mat4(world.world_matrix(rt.bones[k])).apply({0, 0});
        const Vec2 want = Vec2{rt.chain.position[k].x, rt.chain.position[k].y} - head;
        float z = rt.restAngle[k];
        if (invertible && length_sq(want) > 1e-12f) {
            const Vec2 local = inverse.apply_dir(want);
            float angle = degrees(det::atan2(local.y, local.x));
            if (t->scale.x < 0.0f) angle += 180.0f;
            z = rt.restAngle[k] + wrap_degrees(angle - rt.restAngle[k]);
        }
        const float wanted = z;
        z = bone_clamp_angle(*bone, z);
        if (!std::isfinite(z)) z = rt.restAngle[k];
        // A fresh mutable access: it drops the cached world matrix of the bone (and of its children), read just above. A bone
        // that already has the angle keeps its cached matrices.
        if (readOnly.get<Transform>(rt.bones[k])->rotation.z != z) world.get<Transform>(rt.bones[k])->rotation.z = z;
        rt.written[k] = z;
        if (z != wanted) {
            // The limit held the bone back: the particle goes to where the bone's tip really is, at rest there, so the next
            // bone and the next step start from the pose that is drawn.
            const BoneSegment real = bone_world_segment(world, rt.bones[k]);
            rt.chain.position[k] = rt.chain.previous[k] = {real.tip.x, real.tip.y, 0.0f};
        }
    }
    rt.lastOrigin = origin;
    rt.started = true;
    set_status(sb, n, !settled);
}

}  // namespace

void update_spring_bones2d(World& world, float dt) {
    if (!(dt > 0.0f)) return;
    for (Entity e : world.entities_with(&World::type_of<SpringBones2D>())) {
        if (!world.alive(e)) continue;
        SpringBones2D* sb = world.get<SpringBones2D>(e);
        if (!sb) continue;
        if (!world.active_in_hierarchy(e)) {
            // A deactivated entity gives the bones (which may stay active through `root`) their animated angle back.
            if (sb->rt.started) release2d(world, *sb);
            continue;
        }
        step_entity2d(world, e, *sb, dt);
    }
}

// Feature::Mesh3D: SpringBones drives a skinned 3D skeleton.
static void register_spring_bones3d(TypeRegistry& r) {
    r.add<SpringBones>(
         "SpringBones",
         "Secondary motion for the skinned model of the Animator on the same entity "
         "(docs/animation/ANIMATION_3D.md): the chains of bones the skeleton marks (hair, a tail, a cape, a skirt, "
         "ears, made by rig.add_chain or the tail and chain templates of rig.create) swing after the body without a "
         "clip. Every fixed "
         "step, after the Animator and IK3D have posed the bones, each chain is simulated as a string of particles: a "
         "bone's tail is pulled back to where the animated pose puts it (stiffness), loses speed (damping), falls "
         "(gravity), keeps the bone's length and stays out of the colliders; the bones are turned to follow and the "
         "model is drawn with the result, also while the clip is still. The entity's own motion makes the chains lag "
         "and swing. Deterministic; the animated pose is never changed, the springs start from it every step.",
         "3D")
        .field("enabled", &SpringBones::enabled, "false: the animated pose is drawn untouched.")
        .field("stiffness", &SpringBones::stiffness,
               "0 to 1. How hard a chain returns to the pose the animation gives it: 0 hangs loose, 1 is rigid. A "
               "chain of `chains` can set its own.")
        .range(0, 1)
        .field("damping", &SpringBones::damping,
               "0 to 1. The share of its speed a bone loses in 1/60 of a second: 0 swings for a long time, 1 stops "
               "at once. A chain of `chains` can set its own.")
        .range(0, 1)
        .field("gravity", &SpringBones::gravity,
               "World acceleration of the chains, units per second squared. The default is the pull of the earth "
               "(0, -9.8, 0); a stiff chain barely sags under it, a loose one hangs. (0, 0, 0) = chains that do not "
               "sag. A chain of `chains` can set its own.")
        .field("sceneWind", &SpringBones::sceneWind,
               "How much the scene's wind (SceneSettings.wind, with its gusts) pulls the chains: 1 (default) = the "
               "wind pulls a chain with 0.6 m/s^2 for every m/s of wind (10 m/s = 6 m/s^2, a little over half the "
               "weight of the chain's gravity), read at the entity's position and the game clock. 0 = the chains "
               "ignore the wind, 2 = twice as hard (at most 10). A chain in the wind never goes to sleep. With no wind "
               "in the scene nothing changes. docs/OUTDOORS.md, \"Wind\".")
        .range(0, 10)
        .field(
            "chains", &SpringBones::chains,
            "Which chains spring and how. An array of objects {root, stiffness, damping, gravity, radius}: `root` "
            "is the chain's name (the \"chain\" of the skeleton's bones, e.g. \"hair\", \"tail\") or the name of its "
            "first bone; `stiffness`, `damping` and `gravity` (an [x, y, z] array) override the component's; "
            "`radius` (model units, default 0) is how far from a collider a bone's tail stays. An empty array = "
            "every chain the skeleton marks, with the component's values. A chain not listed does not spring when "
            "the array has entries.")
        .elements("object")
        .field(
            "colliders", &SpringBones::colliders,
            "Spheres and capsules the chains stay out of, so hair does not go through the head or a skirt through "
            "the legs. An array of objects {bone, offset, radius, tail}: the collider is fixed to `bone` (canonical "
            "rig.bake name), its centre `offset` ([x, y, z], model units, in the bone's own frame) from the bone's "
            "head, `radius` in model units (default 0.05). With `tail` (like `offset`) it is a capsule from `offset` "
            "to `tail`; without it, a sphere.")
        .elements("object")
        .field("status", &SpringBones::status,
               "Runtime state: one object per simulated chain, {name, bones, active}. Empty while there is no skinned "
               "model or the skeleton marks no chain.")
        .runtime_only()
        .read_only();
}

static void register_spring_bones2d(TypeRegistry& r) {
    r.add<SpringBones2D>(
         "SpringBones2D",
         "Secondary motion for a chain of Bone2D entities (docs/ANIMATION.md, \"Bones and IK\"): a tail, a scarf, "
         "hair or an antenna swings after the character without a clip. Put it on the entity of the chain's first "
         "bone; the bones below it (the first Bone2D child of each) follow the same rules as SpringBones: pulled back "
         "to the pose the clips and IK2D gave them (stiffness), losing speed (damping), falling (gravity), keeping "
         "their length. The result is written to each bone's Transform.rotation.z within its Bone2D minAngle and "
         "maxAngle, every fixed step after IK2D. The editor's bone tools do not run it. Deterministic.",
         "2D")
        .field("enabled", &SpringBones2D::enabled, "false: the bones keep the pose the clips and IK2D gave them.")
        .field("root", &SpringBones2D::root,
               "The first bone of the chain: the name or id of a Bone2D entity. Empty = the entity this component is "
               "on.")
        .field("stiffness", &SpringBones2D::stiffness,
               "0 to 1. How hard the chain returns to the animated pose: 0 hangs loose, 1 is rigid.")
        .range(0, 1)
        .field("damping", &SpringBones2D::damping,
               "0 to 1. The share of its speed a bone tip loses in 1/60 of a second: 0 swings for a long time, 1 "
               "stops at once.")
        .range(0, 1)
        .field("gravity", &SpringBones2D::gravity,
               "World acceleration of the chain, units per second squared (pixels for 2D; the default, (0, -980), is "
               "the scene's own gravity2D). (0, 0) = a chain that does not sag.")
        .field("sceneWind", &SpringBones2D::sceneWind,
               "How much the scene's wind (SceneSettings.wind, x and y, with its gusts) pulls the chain: 1 (default) "
               "= 0.6 per second of the wind in world units (the scene counts 1 m/s of wind as 100 units a second, "
               "so a wind of 10 pulls the chain with 600 units/s^2, against the 980 of gravity), read at the first "
               "bone and the game clock. 0 = the chain ignores the wind, 2 = twice as hard (at most 10). With no "
               "wind in the scene nothing changes. docs/OUTDOORS.md, \"Wind\".")
        .range(0, 10)
        .field("colliders", &SpringBones2D::colliders,
               "Circles the chain stays out of, so a scarf does not go through the head. An array of objects {entity, "
               "offset, radius}: the circle is fixed to the entity (name or id), its centre `offset` ([x, y], in the "
               "entity's own frame) from its origin, `radius` in the entity's world units (default 8).")
        .elements("object")
        .field("status", &SpringBones2D::status,
               "Runtime state: {bones, active}: how many Bone2D entities the chain has and whether it is springing.")
        .runtime_only()
        .read_only();
}

void register_spring_bones_components(TypeRegistry& r, FeatureSet fs) {
    if (feature_on(fs, Feature::Mesh3D))
        register_spring_bones3d(r);
    else
        mark_feature_components_unavailable(r, Feature::Mesh3D);
    register_spring_bones2d(r);
}

}  // namespace fa
