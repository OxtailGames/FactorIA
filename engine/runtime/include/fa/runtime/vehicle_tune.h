// vehicle.tune_report: what is wrong with how a vehicle is set up, in words, with the field to change. It reads the
// components and test-drives a copy of the vehicle on a flat road in a World and a Physics of its own.
// docs/VEHICLES.md, "Tune report".
#pragma once

#include <functional>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/world.h"

namespace fa {

struct VehicleTuneSettings {
    float step = 1.0f / 60.0f;      // the project's fixed step, s
    float pixelsPerMeter = 100.0f;  // of the project's physics
};

// {entity, ok, findings: [{severity, code, message, field, entity}], measured, notes}. `world` is only read. `surfaces`
// is the "surfaces" section of factoria.json. The same vehicle gives the same report on the same machine.
Json vehicle_tune_report(const World& world, Entity vehicle, const Json& surfaces, const VehicleTuneSettings& settings);

// The same report in two halves, for a caller that cannot hold its thread for the test drives. This one reads `world` (on
// the thread that owns it) and gives back the rest of the work, which holds copies only and may run on another thread.
// Call what it gives back once.
std::function<Json()> vehicle_tune_prepare(const World& world, Entity vehicle, const Json& surfaces,
                                           const VehicleTuneSettings& settings);

}  // namespace fa
