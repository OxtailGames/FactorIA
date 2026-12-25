// The look, sound and rumble of the vehicles (M122): skid marks and sprays (kept in World::ground_fx()), looped and
// one-shot sounds, and the player's gamepad. Presentation only: it reads what the vehicle step wrote and writes nothing
// the simulation or the state hash reads. docs/VEHICLES.md, "Feel".
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <map>
#include <string>

#include "fa/scene/surface.h"
#include "fa/scene/world.h"

namespace fa {

class Audio;
class Input;
class Physics;

class VehiclePresentation {
public:
    // After the vehicles' after_step. `firstEvent` is world.events().game.size() from before it. `audio` may be null.
    void step(World& world, Physics& physics, Input& input, Audio* audio, const SurfaceTable& surfaces,
              std::size_t firstEvent, float dt);
    // Once a frame: the loops fall silent while the game is paused.
    void frame(Audio* audio, bool paused);
    // A scene load: stops the sounds. (World::clear() forgets the marks and sprays.)
    void clear(Audio* audio);

private:
    friend class EngineSnapshot;              // fa/runtime/snapshot.h
    static constexpr std::size_t kLoops = 7;  // 4 engine loops, squeal, gravel, wind
    struct Loop {
        std::uint32_t voice = 0;  // an audio VoiceId (0 = silent)
        std::string clip;
        double retryAt = 0.0;
        double silentSince = -1.0;  // the time it fell silent, -1 while it sounds
    };
    struct Car {  // what one vehicle keeps between steps
        std::array<Loop, kLoops> loops;
        bool seen = false;
        float low = 0.0f, high = 0.0f;
        double rumbledAt = -1.0;
    };
    std::map<std::uint64_t, Car> cars_;           // by Entity::bits() of the vehicle
    std::map<std::uint64_t, float> compression_;  // by Entity::bits() of the wheel
};

}  // namespace fa
