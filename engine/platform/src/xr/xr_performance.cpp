#include "xr_performance.h"

#include <algorithm>
#include <cmath>
#include <cstdint>

#include "fa/core/log.h"

namespace fa::xr {

using namespace openxr;

namespace {

// More rates than a display has: what a runtime that answers with a wild count may cost.
constexpr std::uint32_t kMaxRates = 64;

void tell(Info& info, const std::string& problem) {
    info.performanceProblem += (info.performanceProblem.empty() ? "" : "; ") + problem;
    FA_WARN("xr", "{}", problem);
}

std::string hertz(float rate) { return std::to_string(static_cast<long>(std::lround(rate))); }

void refresh_rate(Runtime& rt, XrSession session, float wanted, Info& info) {
    const bool enabled = std::find(rt.enabled.begin(), rt.enabled.end(), XR_FB_DISPLAY_REFRESH_RATE_EXTENSION_NAME) !=
                         rt.enabled.end();
    PFN_xrEnumerateDisplayRefreshRatesFB enumerate = nullptr;
    PFN_xrGetDisplayRefreshRateFB get = nullptr;
    PFN_xrRequestDisplayRefreshRateFB request = nullptr;
    if (enabled) {
        enumerate = reinterpret_cast<PFN_xrEnumerateDisplayRefreshRatesFB>(
            rt.lookup("xrEnumerateDisplayRefreshRatesFB"));
        get = reinterpret_cast<PFN_xrGetDisplayRefreshRateFB>(rt.lookup("xrGetDisplayRefreshRateFB"));
        request = reinterpret_cast<PFN_xrRequestDisplayRefreshRateFB>(rt.lookup("xrRequestDisplayRefreshRateFB"));
    }
    if (!enumerate || !get || !request) {
        if (wanted > 0.0f)
            tell(info, "the refresh rate stays the headset's: the OpenXR runtime " + rt.name +
                           " cannot set it (XR_FB_display_refresh_rate)");
        return;
    }
    std::uint32_t count = 0;
    if (succeeded(enumerate(session, 0, &count, nullptr)) && count > 0) {
        std::vector<float> rates(std::min(count, kMaxRates));
        std::uint32_t written = 0;
        if (succeeded(enumerate(session, static_cast<std::uint32_t>(rates.size()), &written, rates.data()))) {
            rates.resize(std::min<std::size_t>(written, rates.size()));
            for (float r : rates)
                if (std::isfinite(r) && r > 0.0f) info.refreshRates.push_back(r);
        }
    }
    if (wanted > 0.0f) {
        const auto found = std::find_if(info.refreshRates.begin(), info.refreshRates.end(),
                                        [&](float r) { return std::fabs(r - wanted) < 0.5f; });
        if (found == info.refreshRates.end()) {
            std::string offered;
            for (float r : info.refreshRates) offered += (offered.empty() ? "" : ", ") + hertz(r);
            tell(info, "the display has no refresh rate of " + hertz(wanted) + " Hz" +
                           (offered.empty() ? std::string() : " (it has " + offered + ")"));
        } else if (const XrResult r = request(session, *found); !succeeded(r)) {
            tell(info, rt.failure("xrRequestDisplayRefreshRateFB", r).message);
        }
    }
    float current = 0.0f;
    if (succeeded(get(session, &current)) && std::isfinite(current) && current > 0.0f) info.refreshRate = current;
}

void level(Runtime& rt, XrSession session, XrPerfSettingsDomainEXT domain, const std::string& wanted, const char* what,
           Info& info) {
    if (wanted.empty()) return;
    XrPerfSettingsLevelEXT value;
    if (wanted == "powerSavings")
        value = XR_PERF_SETTINGS_LEVEL_POWER_SAVINGS_EXT;
    else if (wanted == "sustainedLow")
        value = XR_PERF_SETTINGS_LEVEL_SUSTAINED_LOW_EXT;
    else if (wanted == "sustainedHigh")
        value = XR_PERF_SETTINGS_LEVEL_SUSTAINED_HIGH_EXT;
    else if (wanted == "boost")
        value = XR_PERF_SETTINGS_LEVEL_BOOST_EXT;
    else
        return tell(info, std::string("there is no ") + what + " level '" + wanted + "'");
    PFN_xrPerfSettingsSetPerformanceLevelEXT set = nullptr;
    if (std::find(rt.enabled.begin(), rt.enabled.end(), XR_EXT_PERFORMANCE_SETTINGS_EXTENSION_NAME) !=
        rt.enabled.end())
        set = reinterpret_cast<PFN_xrPerfSettingsSetPerformanceLevelEXT>(
            rt.lookup("xrPerfSettingsSetPerformanceLevelEXT"));
    if (!set)
        return tell(info, std::string("the ") + what + " level stays the headset's: the OpenXR runtime " + rt.name +
                              " cannot set it (XR_EXT_performance_settings)");
    if (const XrResult r = set(session, domain, value); !succeeded(r))
        tell(info, rt.failure("xrPerfSettingsSetPerformanceLevelEXT", r).message);
}

}  // namespace

void add_performance_extensions(std::vector<std::string>& extensions) {
    extensions.emplace_back(XR_FB_DISPLAY_REFRESH_RATE_EXTENSION_NAME);
    extensions.emplace_back(XR_EXT_PERFORMANCE_SETTINGS_EXTENSION_NAME);
}

void apply_performance(Runtime& rt, XrSession session, const SessionOptions& options, Info& info) {
    info.refreshRate = 0.0f;
    info.refreshRates.clear();
    info.performanceProblem.clear();
    refresh_rate(rt, session, options.refreshRate, info);
    level(rt, session, XR_PERF_SETTINGS_DOMAIN_CPU_EXT, options.cpuLevel, "CPU", info);
    level(rt, session, XR_PERF_SETTINGS_DOMAIN_GPU_EXT, options.gpuLevel, "GPU", info);
}

}  // namespace fa::xr
