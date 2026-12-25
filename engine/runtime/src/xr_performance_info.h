// What the runtime layer does with a headset's performance settings (factoria.json xr.renderScale, refreshRate,
// cpuLevel, gpuLevel).
#pragma once

#include "fa/core/json.h"
#include "fa/platform/xr.h"

namespace fa {

// One side of an eye's image: the headset's recommendation by `scale`, never above `most` (0: the headset gave none)
// or 8192.
int scaled_eye_side(u32 recommended, double scale, u32 most);

// "refreshRate", "refreshRates" and "performanceProblem" of xr.info, each only when the session knows it.
void performance_json(const xr::Info& info, Json& out);

}  // namespace fa
