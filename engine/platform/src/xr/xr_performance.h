// The display refresh rate and the processor levels of a headset (XR_FB_display_refresh_rate,
// XR_EXT_performance_settings). Private to fa_platform.
#pragma once

#include <string>
#include <vector>

#include "fa/platform/xr.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

// The two extensions, to enable where the runtime has them.
void add_performance_extensions(std::vector<std::string>& extensions);

// Asks for what `options` say and reads what the display offers into `info`; what is refused or missing is told in
// info.performanceProblem and in the log, and the session goes on.
void apply_performance(Runtime& rt, openxr::XrSession session, const SessionOptions& options, Info& info);

}  // namespace fa::xr
