// Puppet2D: named parameters (headTurn, eyeOpen, mouthOpen...) that blend keyed deformations of the Bone2D tree of a 2D puppet
// (docs/animation/ANIMATION_2D.md). The parameters are plain float fields, so clips, timelines and scripts drive them like any
// reflected float; the deformation table says what each parameter does to which bone. Deterministic: only + - * /.
#pragma once

#include <array>
#include <cstddef>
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
    Json key;                  // the `deformations` the lists above were built from
    bool built = false;
    bool hasProblems = false;  // some entry could not be resolved: looked up again when the scene gained or lost an entity
    bool warned = false;
    std::size_t sceneEntities = 0;
};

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
    Json deformations = Json::array();
    Puppet2DRuntime rt;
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
// they never pile up from step to step. The editor's views call it too, so what they show is what the game plays.
void update_puppets2d(World& world, float dt);

// Registers Puppet2D (components.cpp, next to the other component groups).
void register_puppet2d_components(TypeRegistry& registry);

}  // namespace fa
