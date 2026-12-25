#include "xr_performance_info.h"

#include <algorithm>
#include <cmath>

namespace fa {

int scaled_eye_side(u32 recommended, double scale, u32 most) {
    const u32 cap = std::min<u32>(most > 0 ? most : 8192u, 8192u);
    const double side = std::round(static_cast<double>(std::min<u32>(recommended, 8192u)) * scale);
    return static_cast<int>(std::clamp(side, 1.0, static_cast<double>(cap)));
}

void performance_json(const xr::Info& info, Json& out) {
    const auto hundredths = [](float v) { return std::round(static_cast<double>(v) * 100.0) / 100.0; };
    if (info.refreshRate > 0.0f) out["refreshRate"] = hundredths(info.refreshRate);
    if (!info.refreshRates.empty()) {
        Json rates = Json::array();
        for (float r : info.refreshRates) rates.push_back(hundredths(r));
        out["refreshRates"] = rates;
    }
    if (!info.performanceProblem.empty()) out["performanceProblem"] = info.performanceProblem;
}

}  // namespace fa
