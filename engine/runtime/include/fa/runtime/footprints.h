// The marks of Footprints (fa/scene/footprints.h, docs/outdoors/OUTDOORS_WEATHER.md, "Footprints"): the runtime system.
//
// update_footprints() runs once per fixed step, right after the weather and its cover map. For every enabled Footprints of a world a
// Weather drives, it follows the entity over the ground and, every `stride` metres of horizontal travel, leaves a mark when the
// ground is snowy (snowCover >= minSnow) or wet (wetness >= minWetness), else none. 3D (a perspective camera, or none): a Decal turned
// to the normal of the ground found by a ray cast down from the entity's feet (no ground, no mark). 2D (an orthographic camera): a
// Sprite under the entity's own layer. Marks are derived entities (streamedProxy: never saved, never listed). Each fades with its
// age against `lifetime` and with the snow that falls on it (weather_output().precipitation while it snows) and is destroyed when
// it has faded. The oldest mark of a component is reused past `maxMarks`, the oldest of the world past kFootprintMaxMarksTotal.
// Marks of an entity that lost its component (or is disabled), of a world with no Weather and of a world that was cleared are removed.
// No Footprints in the world: nothing happens. No clock, no rand(): the same steps give the same marks.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/physics/physics.h"
#include "fa/runtime/character_appearance.h"
#include "fa/scene/footprints.h"
#include "fa/scene/world.h"

namespace fa {

// What the system keeps between steps (never serialized) and the pictures it made through the texture host.
class FootprintCache {
public:
    struct Mark {
        Entity entity = kNullEntity;
        std::uint64_t seq = 0;  // creation order across the whole world: the smallest is the oldest
        float age = 0.0f;       // seconds
        float buried = 0.0f;    // 0..1: how much snowfall has covered it
        float opacity = 1.0f;   // at the start
        bool snow = false;      // snow print (else mud)
    };
    struct State {
        Entity owner = kNullEntity;
        std::vector<Mark> marks;  // a ring: the oldest first
        Vec2 last{0, 0};          // horizontal position at the end of the last step
        Vec2 dir{0, -1};          // the last direction of travel (horizontal)
        float acc = 0.0f;         // metres since the last mark
        bool hasLast = false;
        bool left = false;           // the next foot is the left one
        bool is3D = true;            // the form of the last step: a change starts the path again
        const char* skip = nullptr;  // why the last mark was not made ("no ground"), null when it was
        std::uint64_t rebase = 0;
    };

    explicit FootprintCache(CharacterTextureHost* host = nullptr) : host_(host) {}
    ~FootprintCache();
    FootprintCache(const FootprintCache&) = delete;
    FootprintCache& operator=(const FootprintCache&) = delete;

    // The marks of one owner (null when it has none), for tools and tests.
    const State* find(Entity owner) const;
    int total_marks() const;
    const std::vector<State>& states() const { return states_; }

private:
    friend struct FootprintSystem;
    friend class EngineSnapshot;  // fa/runtime/snapshot.h
    friend void update_footprints(World& world, Physics& physics, FootprintCache& cache, float dt);
    CharacterTextureHost* host_ = nullptr;
    std::string textures_[2];                // the built-in pictures once made (shoe, tread)
    bool textureTried_[2] = {false, false};  // a failure (no renderer) is not tried again for every mark
    std::vector<State> states_;
    std::uint64_t nextSeq_ = 1;
};

void update_footprints(World& world, Physics& physics, FootprintCache& cache, float dt);

}  // namespace fa
