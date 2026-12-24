// The sounds vehicle.create synthesizes for a new vehicle, so that it is heard with no asset (private to authoring).
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"

namespace fa::authoring {

struct VehicleSound {
    std::string path;      // project-relative .wav
    const char* field;     // the VehicleEffects field it goes in; "engineLoops" for the engine's
    float rpm = 0.0f;      // engine loops only
    Json patch;            // the sfx patch it is rendered from
    float overlap = 0.0f;  // seconds crossfaded to make it loop (0 = a one-shot)
    bool noise = false;    // a noise loop crossfades at equal power
};

// The set of a vehicle of `preset` whose engine turns up to `maxRpm`: two engine loops of its own and the sounds every
// vehicle shares.
std::vector<VehicleSound> vehicle_sounds(const std::string& preset, float maxRpm);

// The WAV bytes of one of them; a loop's last sample leads into its first.
std::vector<std::uint8_t> render_vehicle_sound(const VehicleSound& sound);

}  // namespace fa::authoring
