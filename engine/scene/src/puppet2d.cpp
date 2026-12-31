#include "fa/scene/puppet2d.h"

#include <algorithm>
#include <cmath>
#include <string>

#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/components.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

constexpr int kParamCount = 11;
constexpr float kMemberLimit = 1e9f;

float Puppet2D::* const kParams[kParamCount] = {&Puppet2D::headTurn,  &Puppet2D::headTilt,  &Puppet2D::eyeOpen,
                                                &Puppet2D::browRaise, &Puppet2D::mouthOpen, &Puppet2D::mouthSmile,
                                                &Puppet2D::breath,    &Puppet2D::lean,      &Puppet2D::mouthRound,
                                                &Puppet2D::lookX,     &Puppet2D::lookY};

bool number_of(const Json& j, float& out) {
    if (!j.is_number()) return false;
    out = float(std::clamp(j.get<double>(), -double(kMemberLimit), double(kMemberLimit)));
    return true;
}

bool vec2_of(const Json& j, Vec2& out) {
    if (!j.is_array() || j.size() != 2) return false;
    return number_of(j[0], out.x) && number_of(j[1], out.y);
}

// Why the bone cannot be deformed: a system that runs after Puppet2D writes it too, and would take the offset as the animated
// pose. Empty when it can.
std::string conflict_of(const World& w, Entity owner, Entity bone) {
    const std::string name = "bone '" + w.id_of(bone) + "'";
    for (Entity e : w.entities_with(&World::type_of<IK2D>())) {
        if (!w.alive(e) || !w.has<Bone2D>(e)) continue;
        const IK2D* ik = w.get<IK2D>(e);
        const int wanted = ik->solver == IKSolver::TwoBone ? 2 : std::max(1, ik->chainLength);
        Entity b = e;
        for (int n = 0; n < wanted && w.alive(b) && w.has<Bone2D>(b); ++n, b = w.parent(b))
            if (b == bone)
                return name + " is rotated by IK2D on '" + w.id_of(e) +
                       "'; deform its parent or move the IK target instead";
    }
    for (Entity e : w.entities_with(&World::type_of<SpringBones2D>())) {
        if (!w.alive(e)) continue;
        const SpringBones2D* sb = w.get<SpringBones2D>(e);
        Entity b = sb->root.empty() ? e : w.find(sb->root);
        for (int n = 0; n < 64 && w.alive(b) && w.has<Bone2D>(b); ++n) {
            if (b == bone)
                return name + " is swung by SpringBones2D on '" + w.id_of(e) +
                       "'; deform a bone outside the chain, or its parent";
            Entity next = kNullEntity;
            for (Entity c : w.children(b))
                if (w.alive(c) && w.has<Bone2D>(c)) {
                    next = c;
                    break;
                }
            b = next;
        }
    }
    for (Entity e : w.entities_with(&World::type_of<Puppet2D>())) {
        if (e == owner || !w.alive(e)) continue;
        const Puppet2D* other = w.get<Puppet2D>(e);
        if (!other || !other->rt || !other->rt->built) continue;  // a puppet that is off holds nothing
        for (const Puppet2DRuntime::Slot& s : other->rt->slots)
            if (s.bone == bone)
                return name + " is already deformed by the Puppet2D on '" + w.id_of(e) +
                       "'; put all its entries on one Puppet2D";
    }
    return {};
}

// Builds the lists of `rt` from `pd.deformations`. Returns the problems (empty when the table is usable); an entry with a problem
// is left out, the others work.
std::vector<std::string> build(const World& w, Entity owner, Puppet2D& pd) {
    Puppet2DRuntime& rt = *pd.rt;
    std::vector<std::string> problems;
    rt.entries.clear();
    rt.slots.clear();
    const std::string label = "Puppet2D on '" + w.id_of(owner) + "'";
    const Json& table = pd.deformations;
    if (table.is_null()) return problems;
    if (!table.is_array()) {
        problems.push_back(
            label +
            ": /deformations must be an array of {param, bone, at: [{value, position, rotation, scale}]}; it is " +
            std::string(table.type_name()) + ".");
        return problems;
    }
    std::vector<std::string> boneNames;
    bool boneNamesBuilt = false;
    for (std::size_t i = 0; i < table.size(); ++i) {
        const Json& d = table[i];
        const std::string at = label + ": /deformations/" + std::to_string(i);
        if (!d.is_object()) {
            problems.push_back(at + " must be an object {param, bone, at: [...]}; it is " + std::string(d.type_name()) +
                               ".");
            continue;
        }
        Puppet2DRuntime::Entry entry;
        bool ok = true;
        // param
        if (!d.contains("param") || !d["param"].is_string()) {
            problems.push_back(at + "/param must be the name of a parameter, one of " +
                               join(puppet2d_param_names(), ", ") + ".");
            ok = false;
        } else {
            const std::string& name = d["param"].get_ref<const std::string&>();
            const auto& names = puppet2d_param_names();
            const auto it = std::find(names.begin(), names.end(), name);
            if (it == names.end()) {
                problems.push_back(at + "/param '" + name + "' is not a Puppet2D parameter. " +
                                   did_you_mean(name, names));
                ok = false;
            } else {
                entry.param = int(it - names.begin());
            }
        }
        // bone
        Entity bone = kNullEntity;
        if (!d.contains("bone") || !d["bone"].is_string()) {
            problems.push_back(at + "/bone must be the name, path or id of a Bone2D entity under the puppet.");
            ok = false;
        } else {
            const std::string& want = d["bone"].get_ref<const std::string&>();
            bone = find_bone2d(w, owner, want);
            if (bone.is_null()) {
                if (!boneNamesBuilt) {
                    boneNamesBuilt = true;
                    for (Entity b : w.entities_with(&World::type_of<Bone2D>())) {
                        const EntityInfo& info = w.info(b);
                        for (const std::string& s : {info.name, info.id})
                            if (!s.empty() && std::find(boneNames.begin(), boneNames.end(), s) == boneNames.end())
                                boneNames.push_back(s);
                    }
                }
                problems.push_back(
                    at + "/bone '" + want + "' matches no Bone2D entity (a name or path of names under '" +
                    w.id_of(owner) + "' or its parents, or an id). " +
                    (boneNames.empty() ? std::string("The scene has no Bone2D: add a Bone2D component to the bones.")
                                       : did_you_mean(want, boneNames)));
                ok = false;
            } else if (!w.has<Transform>(bone)) {
                problems.push_back(at + "/bone '" + want + "' has no Transform.");
                ok = false;
            } else if (const std::string why = conflict_of(w, owner, bone); !why.empty()) {
                problems.push_back(at + "/bone: " + why + ".");
                ok = false;
            }
        }
        // at
        if (!d.contains("at") || !d["at"].is_array() || d["at"].empty()) {
            problems.push_back(
                at + "/at must be an array of keys [{value, position: [x, y], rotation: degrees, scale: [x, y]}].");
            ok = false;
        } else {
            for (std::size_t k = 0; k < d["at"].size(); ++k) {
                const Json& j = d["at"][k];
                const std::string kat = at + "/at/" + std::to_string(k);
                Puppet2DKey key;
                bool keyOk = j.is_object() && j.contains("value") && number_of(j["value"], key.value);
                if (!keyOk) {
                    problems.push_back(
                        kat + " must be an object with a number `value` (the parameter value the key is for).");
                    ok = false;
                    continue;
                }
                if (j.contains("position") && !vec2_of(j["position"], key.position)) {
                    problems.push_back(
                        kat + "/position must be [x, y] (numbers, in world units: the unit of Transform.position).");
                    ok = false;
                }
                if (j.contains("rotation") && !number_of(j["rotation"], key.rotation)) {
                    problems.push_back(kat + "/rotation must be a number (degrees).");
                    ok = false;
                }
                if (j.contains("scale") && !vec2_of(j["scale"], key.scale)) {
                    problems.push_back(kat + "/scale must be [x, y] (a multiplier, 1 = unchanged).");
                    ok = false;
                }
                entry.keys.push_back(key);
            }
        }
        if (!ok) continue;
        std::stable_sort(entry.keys.begin(), entry.keys.end(),
                         [](const Puppet2DKey& a, const Puppet2DKey& b) { return a.value < b.value; });
        std::size_t slot = rt.slots.size();
        for (std::size_t s = 0; s < rt.slots.size(); ++s)
            if (rt.slots[s].bone == bone) slot = s;
        if (slot == rt.slots.size()) {
            Puppet2DRuntime::Slot s;
            s.bone = bone;
            rt.slots.push_back(s);
        }
        entry.slot = slot;
        rt.entries.push_back(std::move(entry));
    }
    return problems;
}

std::array<float, 5> read_slot(const Transform& t) {
    return {t.position.x, t.position.y, t.rotation.z, t.scale.x, t.scale.y};
}

// Gives the bones of the old lists the pose they had without the offsets (only the fields still holding what was written).
void release(World& w, Puppet2DRuntime& rt) {
    for (const Puppet2DRuntime::Slot& s : rt.slots) {
        if (!w.alive(s.bone)) continue;
        const Transform* t = static_cast<const World&>(w).get<Transform>(s.bone);
        if (!t) continue;
        const std::array<float, 5> cur = read_slot(*t);
        Transform* m = nullptr;
        for (int k = 0; k < 5; ++k) {
            if (cur[k] != s.written[k] || cur[k] == s.base[k]) continue;
            if (!m) m = w.get<Transform>(s.bone);
            float* f[5] = {&m->position.x, &m->position.y, &m->rotation.z, &m->scale.x, &m->scale.y};
            *f[k] = s.base[k];
        }
    }
}

// The offsets of `keys` at parameter value `v`: linear between the two keys around it, the end key outside them.
void sample(const std::vector<Puppet2DKey>& keys, float v, Puppet2DKey& out) {
    if (keys.size() == 1 || v <= keys.front().value) {
        out = keys.front();
        return;
    }
    if (v >= keys.back().value) {
        out = keys.back();
        return;
    }
    std::size_t i = 0;
    while (i + 2 < keys.size() && v >= keys[i + 1].value) ++i;
    const Puppet2DKey& a = keys[i];
    const Puppet2DKey& b = keys[i + 1];
    const float t = (v - a.value) / (b.value - a.value);
    out.position = {a.position.x + (b.position.x - a.position.x) * t, a.position.y + (b.position.y - a.position.y) * t};
    out.rotation = a.rotation + (b.rotation - a.rotation) * t;
    out.scale = {a.scale.x + (b.scale.x - a.scale.x) * t, a.scale.y + (b.scale.y - a.scale.y) * t};
}

// How many of each system that writes bones after the puppets the world has: a change decides again which bones are free.
std::array<std::size_t, 3> system_counts(const World& w) {
    return {w.count(World::type_of_or_null<IK2D>()), w.count(World::type_of_or_null<SpringBones2D>()),
            w.count(World::type_of_or_null<Puppet2D>())};
}

void step_entity(World& w, Entity e, Puppet2D& pd, const Puppet2DStore& store,
                 const std::array<std::size_t, 3>& counts) {
    Puppet2DRuntime& rt = *pd.rt;
    // The conflicts are part of what the lists are built from: look at them again when an IK2D, a SpringBones2D or a
    // Puppet2D came or went, and (for a puppet that had to leave an entry out) when another puppet let go of its bones.
    bool rebuild = !rt.built || !(rt.key == pd.deformations) || rt.systemCounts != counts ||
                   (rt.hasProblems && rt.releases != store.releases);
    if (!rebuild)
        for (const Puppet2DRuntime::Slot& s : rt.slots)
            if (!w.alive(s.bone)) rebuild = true;
    if (rt.sinceBuild < 1000000) ++rt.sinceBuild;
    // a bone may have been spawned (or a system that made one a problem removed); looked up at most every 30 steps
    if (!rebuild && rt.hasProblems && rt.sinceBuild >= 30 && w.entity_count() != rt.sceneEntities) rebuild = true;
    if (rebuild) {
        release(w, rt);
        rt.key = pd.deformations;
        rt.built = true;
        rt.sinceBuild = 0;
        rt.sceneEntities = w.entity_count();
        rt.systemCounts = counts;
        rt.releases = store.releases;
        const std::vector<std::string> problems = build(w, e, pd);
        rt.hasProblems = !problems.empty();
        if (rt.hasProblems && !rt.warned) {
            rt.warned = true;
            for (const std::string& p : problems) FA_WARN("animation", "{}", p);
        }
        for (Puppet2DRuntime::Slot& s : rt.slots) {
            // `written` differing from every possible pose makes the first step take the current pose as the base
            s.written = {};
            s.base = {};
            s.written.fill(std::nanf(""));
        }
    }
    if (rt.slots.empty()) return;

    const World& ro = w;
    for (Puppet2DRuntime::Slot& s : rt.slots) {
        const std::array<float, 5> cur = read_slot(*ro.get<Transform>(s.bone));
        for (int k = 0; k < 5; ++k)
            if (!(cur[k] == s.written[k])) s.base[k] = cur[k];  // posed again (or the first step): the new base
        s.delta = {0, 0, 0, 1, 1};
    }
    for (const Puppet2DRuntime::Entry& en : rt.entries) {
        const float v = puppet2d_param(pd, en.param);
        if (!std::isfinite(v)) continue;
        Puppet2DKey k;
        sample(en.keys, v, k);
        Puppet2DRuntime::Slot& s = rt.slots[en.slot];
        s.delta[0] += k.position.x;
        s.delta[1] += k.position.y;
        s.delta[2] += k.rotation;
        s.delta[3] *= k.scale.x;
        s.delta[4] *= k.scale.y;
    }
    for (Puppet2DRuntime::Slot& s : rt.slots) {
        const std::array<float, 5> cur = read_slot(*ro.get<Transform>(s.bone));
        std::array<float, 5> next;
        for (int k = 0; k < 3; ++k) next[k] = s.base[k] + s.delta[k];
        for (int k = 3; k < 5; ++k) next[k] = s.base[k] * s.delta[k];
        for (int k = 0; k < 5; ++k)
            if (!std::isfinite(next[k])) next[k] = s.base[k];
        s.written = next;
        if (next == cur) continue;  // a write drops the cached world matrices of the bone and its children
        Transform* t = w.get<Transform>(s.bone);
        t->position.x = next[0];
        t->position.y = next[1];
        t->rotation.z = next[2];
        t->scale.x = next[3];
        t->scale.y = next[4];
    }
}

}  // namespace

const std::vector<std::string>& puppet2d_param_names() {
    static const std::vector<std::string> names = {"headTurn",   "headTilt",   "eyeOpen", "browRaise",
                                                   "mouthOpen",  "mouthSmile", "breath",  "lean",
                                                   "mouthRound", "lookX",      "lookY"};
    return names;
}

float puppet2d_param(const Puppet2D& p, int index) {
    return index >= 0 && index < kParamCount ? p.*kParams[index] : 0.0f;
}

std::vector<std::string> puppet2d_problems(const World& world, Entity e) {
    const Puppet2D* pd = world.get<Puppet2D>(e);
    if (!pd) return {};
    Puppet2D scratch;  // the runtime of the real component is left alone
    scratch.deformations = pd->deformations;
    return build(world, e, scratch);
}

Puppet2DStore& puppet2d_store(World& world) { return *world.puppets2d_; }
const Puppet2DStore& puppet2d_store(const World& world) { return *world.puppets2d_; }

std::size_t puppet2d_state_count(const World& world) { return puppet2d_store(world).all.size(); }

namespace {

bool in_subtree(const World& w, Entity e, Entity root) {
    for (Entity a = e; !a.is_null(); a = w.parent(a))
        if (a == root) return true;
    return false;
}

// `root` null = every puppet of the world (and the states of removed components are cleaned up).
void run_puppets(World& world, float dt, Entity root) {
    Puppet2DStore& store = puppet2d_store(world);
    if (root.is_null()) {
        // A state only the store holds belongs to a component that was removed (or whose entity went): give its bones their
        // pose back.
        for (std::size_t i = 0; i < store.all.size();) {
            if (store.all[i].use_count() > 1) {
                ++i;
                continue;
            }
            release(world, *store.all[i]);
            store.all.erase(store.all.begin() + std::ptrdiff_t(i));
            ++store.releases;
        }
    }
    if (!(dt > 0.0f)) return;
    const std::array<std::size_t, 3> counts = system_counts(world);
    for (Entity e : world.entities_with(&World::type_of<Puppet2D>())) {
        if (!world.alive(e)) continue;
        if (!root.is_null() && !in_subtree(world, e, root)) continue;
        Puppet2D* pd = world.get<Puppet2D>(e);
        if (!pd) continue;
        if (!pd->rt) pd->rt = std::make_shared<Puppet2DRuntime>();
        if (!pd->rt->registered) {
            pd->rt->registered = true;
            store.all.push_back(pd->rt);
        }
        if (!world.active_in_hierarchy(e)) {
            // a deactivated puppet gives its bones the animated pose back, and builds its lists again when it wakes
            if (pd->rt->built) {
                release(world, *pd->rt);
                pd->rt->built = false;
                ++store.releases;
            }
            continue;
        }
        step_entity(world, e, *pd, store, counts);
    }
}

}  // namespace

void update_puppets2d(World& world, float dt) { run_puppets(world, dt, kNullEntity); }

void update_puppets2d(World& world, float dt, Entity root) {
    if (root.is_null() || !world.alive(root)) return;
    run_puppets(world, dt, root);
}

std::vector<Entity> puppet2d_bones(const World& world, Entity root) {
    std::vector<Entity> out;
    if (root.is_null() || !world.alive(root)) return out;
    for (Entity e : world.entities_with(&World::type_of<Puppet2D>())) {
        if (!world.alive(e) || !in_subtree(world, e, root)) continue;
        const Puppet2D* pd = world.get<Puppet2D>(e);
        if (!pd) continue;
        Puppet2D scratch;  // the runtime of the real component is left alone
        scratch.deformations = pd->deformations;
        (void)build(world, e, scratch);
        for (const Puppet2DRuntime::Slot& s : scratch.rt->slots)
            if (std::find(out.begin(), out.end(), s.bone) == out.end()) out.push_back(s.bone);
    }
    return out;
}

void register_puppet2d_components(TypeRegistry& r) {
    r.add<Puppet2D>(
         "Puppet2D",
         "A 2D puppet: named parameters (headTurn, eyeOpen, mouthOpen...) that blend keyed deformations of its Bone2D "
         "tree. Put it on the root entity of the bones. The parameters are plain numbers: an animation clip animates "
         "Puppet2D.headTurn like any field and a script sets entity.puppet2D.mouthOpen = 0.8. `deformations` says what "
         "each parameter does: for a bone, keys of the "
         "parameter value with the offsets the bone gets there. Every fixed step, after the clips and before IK2D, "
         "the offsets of all parameters are added on top of the bone's animated local transform (they never pile up "
         "from step to step; a deactivated puppet, or one whose component is removed, gives the bones their pose "
         "back). A bone that IK2D rotates, that a SpringBones2D swings or that another Puppet2D deforms cannot be "
         "deformed (those write the bone after the puppet): deform its parent instead. Deterministic.",
         "2D")
        .field("headTurn", &Puppet2D::headTurn,
               "-1 = the head looks to the left (away from the viewer's right), 0 = straight ahead, 1 = looks to the "
               "right. Values outside -1..1 extrapolate to the end keys.")
        .field("headTilt", &Puppet2D::headTilt,
               "-1 = the head tilts to the left, 0 = upright, 1 = tilts to the right (roll, keyed by the rotation of "
               "the head bone).")
        .field("eyeOpen", &Puppet2D::eyeOpen,
               "0 = the eyes are closed, 1 = fully open (the default). Animate it 1, 0, 1 for a blink.")
        .field("browRaise", &Puppet2D::browRaise, "-1 = brows lowered (frown), 0 = neutral, 1 = brows raised.")
        .field("mouthOpen", &Puppet2D::mouthOpen,
               "0 = the mouth is closed, 1 = fully open (the jaw drop of a vowel such as 'a').")
        .field("mouthSmile", &Puppet2D::mouthSmile,
               "-1 = the corners of the mouth go down (sad), 0 = neutral, 1 = a full smile.")
        .field("breath", &Puppet2D::breath,
               "0 = the chest at rest (breathed out), 1 = fully breathed in. Animate it in a loop for an idle breath.")
        .field("lean", &Puppet2D::lean,
               "-1 = the body leans back (to the left), 0 = upright, 1 = leans forward (to the right).")
        .field("mouthRound", &Puppet2D::mouthRound,
               "0 = the lips are relaxed, 1 = rounded and pushed forward (the mouth of 'o' and 'u'). LipSync "
               "writes it from the visemes.")
        .field("lookX", &Puppet2D::lookX,
               "-1 = the eyes look to the left, 0 = straight ahead, 1 = look to the right. Face writes it when it "
               "looks at something.")
        .field("lookY", &Puppet2D::lookY, "-1 = the eyes look down, 0 = straight ahead, 1 = look up.")
        .field("deformations", &Puppet2D::deformations,
               "What each parameter does to the bones: an array of {param, bone, at}. `param` is one of headTurn, "
               "headTilt, eyeOpen, browRaise, mouthOpen, mouthSmile, breath, lean, mouthRound, lookX, lookY. `bone` is "
               "a Bone2D entity under "
               "the puppet, written as in SpriteSkin.bones (a name, a path of names such as \"hip/head\", or an id). "
               "`at` is a list of keys {value, position: [x, y], rotation: degrees, scale: [x, y]}: the parameter "
               "value the key is for and the offset the bone has there (defaults: position [0, 0], rotation 0, "
               "scale [1, 1]). Between two keys the offsets are blended linearly; outside the first and last key the "
               "end key holds. The offsets are added to the bone's animated local position and rotation and the "
               "scales multiplied; several entries on one bone combine the same way. An entry that names an unknown "
               "parameter or a missing bone, or a bone of an IK2D or SpringBones2D chain or of another Puppet2D, is "
               "left out and logs one warning that says why.")
        .elements("object");
}

}  // namespace fa
