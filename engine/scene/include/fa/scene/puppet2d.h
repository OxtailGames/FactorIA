// Puppet2D: named parameters (headTurn, eyeOpen, mouthOpen...) that blend keyed deformations of the Bone2D tree of a 2D puppet
// (docs/animation/ANIMATION_2D.md). The parameters are plain float fields, so clips, timelines and scripts drive them like any
// reflected float; the deformation table says what each parameter does to which bone. Deterministic: only + - * /.
#pragma once

#include <array>
#include <cstddef>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {

// One key of a deformation, after parsing. The offsets are the bone's change at `value` of the parameter.
struct Puppet2DKey {
    float value = 0.0f;
    Vec2 position{0, 0};
    float rotation = 0.0f;
    Vec2 scale{1, 1};
};

// What update_puppets2d keeps per Puppet2D. Never serialized.
struct Puppet2DRuntime {
    struct Entry {
        int param = 0;
        std::size_t slot = 0;
        std::vector<Puppet2DKey> keys;  // ascending by value
    };
    // A bone the table moves: x, y, rotation.z, scale.x, scale.y as the animated pose left them (`base`) and as this system
    // wrote them (`written`). A field that no longer equals `written` was posed again by a clip or a script: it is the new base.
    struct Slot {
        Entity bone = kNullEntity;
        std::array<float, 5> base{}, written{};
        std::array<float, 5> delta{};
    };
    std::vector<Entry> entries;
    std::vector<Slot> slots;
    Json key;  // the `deformations` the lists above were built from
    bool built = false;
    bool hasProblems =
        false;           // some entry could not be resolved: looked up again when the scene gained or lost an entity
    int sinceBuild = 0;  // steps since the lists were built (a problem is looked up again after 30 at the earliest)
    bool warned = false;
    bool registered = false;  // listed in the store of the World (update_puppets2d)
    std::size_t sceneEntities = 0;
    // What the conflict check of the last build saw: how many IK2D, SpringBones2D and Puppet2D the world had (any change
    // builds the lists again, since a bone may have become, or stopped being, one that another system writes) and the
    // store's `releases` count when a puppet that has problems last looked (a puppet that went away may free a bone).
    std::array<std::size_t, 3> systemCounts{};
    std::size_t releases = 0;
};

// The runtime state of every Puppet2D of one World (World::clear() empties it), so a puppet whose component was removed is
// noticed and its bones get their pose back. Owned by the World; only update_puppets2d uses it.
class Puppet2DStore {
public:
    std::vector<std::shared_ptr<Puppet2DRuntime>> all;
    std::size_t releases = 0;  // times a puppet stopped holding its bones (deactivated, or its component removed)
    void clear() {
        all.clear();
        releases = 0;
    }
};
// The store of `world`. Internal to update_puppets2d (and its tests); nothing else needs it.
Puppet2DStore& puppet2d_store(World& world);
const Puppet2DStore& puppet2d_store(const World& world);

// A 2D puppet. Put it on the root entity of the Bone2D tree (the bones named by `deformations` are looked up below it, as
// SpriteSkin.bones is). Reflected as "Puppet2D".
struct Puppet2D {
    float headTurn = 0.0f;
    float headTilt = 0.0f;
    float eyeOpen = 1.0f;
    float browRaise = 0.0f;
    float mouthOpen = 0.0f;
    float mouthSmile = 0.0f;
    float breath = 0.0f;
    float lean = 0.0f;
    float mouthRound = 0.0f;
    float lookX = 0.0f;
    float lookY = 0.0f;
    Json deformations = Json::array();
    // The state of the system, shared with the table of the World (update_puppets2d): a copy of the component starts without one.
    std::shared_ptr<Puppet2DRuntime> rt = std::make_shared<Puppet2DRuntime>();

    Puppet2D() = default;
    Puppet2D(const Puppet2D& o)
        : headTurn(o.headTurn), headTilt(o.headTilt), eyeOpen(o.eyeOpen), browRaise(o.browRaise),
          mouthOpen(o.mouthOpen), mouthSmile(o.mouthSmile), breath(o.breath), lean(o.lean), mouthRound(o.mouthRound),
          lookX(o.lookX), lookY(o.lookY), deformations(o.deformations) {}
    Puppet2D& operator=(const Puppet2D& o) {
        headTurn = o.headTurn;
        headTilt = o.headTilt;
        eyeOpen = o.eyeOpen;
        browRaise = o.browRaise;
        mouthOpen = o.mouthOpen;
        mouthSmile = o.mouthSmile;
        breath = o.breath;
        lean = o.lean;
        mouthRound = o.mouthRound;
        lookX = o.lookX;
        lookY = o.lookY;
        deformations = o.deformations;
        return *this;  // the state stays the one of this component: the table is rebuilt when it differs
    }
    Puppet2D(Puppet2D&&) = default;
    Puppet2D& operator=(Puppet2D&&) = default;
};

// The parameter names, in the order the deformations are applied: "headTurn", "headTilt", "eyeOpen", ...
const std::vector<std::string>& puppet2d_param_names();
// The current value of parameter `index` of puppet2d_param_names().
float puppet2d_param(const Puppet2D& p, int index);

// What is wrong with the deformation table of the Puppet2D on `e`: one teaching sentence per problem (JSON pointer, what is
// wrong, how to fix it, did-you-mean over the parameter and bone names). Empty = the table is usable.
std::vector<std::string> puppet2d_problems(const World& world, Entity e);

// Runs on the engine's fixed step after update_animators and before update_ik2d: every Puppet2D adds the offsets its parameters
// give to the animated local transform of the bones in its table. The offsets are applied on top of the pose the clips left, so
// they never pile up from step to step. A puppet that is deactivated, or whose component was removed, gives its bones their
// pose back.
// Limit: the systems that run after it write the bone again, so an entry whose bone is rotated by an IK2D chain, swung by a
// SpringBones2D chain or deformed by another Puppet2D is a problem (puppet2d_problems) and is left out; deform the parent of
// the chain, or move the IK target.
void update_puppets2d(World& world, float dt);
// The same for the Puppet2D components on `root` and its descendants only (a pose of one character that must not change the
// others: anim.pose, anim.filmstrip, the editor's ghosts). Puppets that were removed are not looked for.
void update_puppets2d(World& world, float dt, Entity root);
// The bones the Puppet2D components on `root` and its descendants deform (a bone outside the subtree is possible: a bone is
// looked up under the puppet and its parents). A caller that poses and puts the pose back saves their Transform first.
std::vector<Entity> puppet2d_bones(const World& world, Entity root);
// How many Puppet2D states `world` keeps (0 after World::clear()).
std::size_t puppet2d_state_count(const World& world);

// Registers Puppet2D (components.cpp, next to the other component groups).
void register_puppet2d_components(TypeRegistry& registry);

}  // namespace fa
