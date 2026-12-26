// The part of tool_window.h that is the same everywhere: where a saved window goes, and the platforms without windows.
#include "fa/platform/tool_window.h"

#include <algorithm>
#include <cmath>

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace fa {

namespace {

// Of the title bar, in logical units: how tall it is taken to be, and how much of it must be on a monitor.
constexpr float kTitleHeight = 28.0f;
constexpr float kHoldWidth = 100.0f;
constexpr float kHoldHeight = 10.0f;
// The widest and tallest a saved window is opened, in pixels: what graphics devices take for one image.
constexpr float kMaxSavedPixels = 16384.0f;

int units(float logical, float perLogical) { return static_cast<int>(std::lround(logical * perLogical)); }

bool can_be_held(const DesktopRect& window, const ToolMonitor& monitor) {
    const float u = std::max(monitor.unitsPerLogical, 0.5f);
    const long long title = units(kTitleHeight, u);
    const long long left = std::max<long long>(window.x, monitor.work.x);
    const long long right = std::min(static_cast<long long>(window.x) + window.width,
                                     static_cast<long long>(monitor.work.x) + monitor.work.width);
    const long long top = std::max(static_cast<long long>(window.y) - title, static_cast<long long>(monitor.work.y));
    const long long bottom =
        std::min(static_cast<long long>(window.y), static_cast<long long>(monitor.work.y) + monitor.work.height);
    return right - left >= units(kHoldWidth, u) && bottom - top >= units(kHoldHeight, u);
}

}  // namespace

DesktopRect tool_window_place(const DesktopRect& saved, std::string_view monitor, float savedUnits,
                              std::span<const ToolMonitor> monitors) {
    if (monitors.empty()) return saved;
    // A file may say any size, with a title bar that can be held: none opens larger than all the work areas together,
    // and no surface larger than a device makes is asked for.
    long long left = monitors.front().work.x, top = monitors.front().work.y, right = left, bottom = top;
    float mostUnits = kMaxSavedPixels;  // desktop units
    for (const ToolMonitor& m : monitors) {
        left = std::min<long long>(left, m.work.x);
        top = std::min<long long>(top, m.work.y);
        right = std::max(right, static_cast<long long>(m.work.x) + m.work.width);
        bottom = std::max(bottom, static_cast<long long>(m.work.y) + m.work.height);
        mostUnits = std::min(mostUnits,
                             kMaxSavedPixels * std::max(m.unitsPerLogical, 0.5f) / std::clamp(m.scale, 0.5f, 8.0f));
    }
    const long long most = static_cast<long long>(mostUnits);
    DesktopRect kept = saved;
    kept.width = static_cast<int>(std::min<long long>(saved.width, std::min(std::max(right - left, 1LL), most)));
    kept.height = static_cast<int>(std::min<long long>(saved.height, std::min(std::max(bottom - top, 1LL), most)));
    const ToolMonitor* target = nullptr;
    for (const ToolMonitor& m : monitors) {
        if (kept.width > 0 && kept.height > 0 && can_be_held(kept, m)) return kept;
        if (!target && !monitor.empty() && m.name == monitor) target = &m;
    }
    if (!target) {
        for (const ToolMonitor& m : monitors)
            if (!target || m.primary) target = &m;
    }
    const float u = std::max(target->unitsPerLogical, 0.5f);
    const float factor = u / (std::isfinite(savedUnits) ? std::clamp(savedUnits, 0.5f, 8.0f) : 1.0f);
    const int title = units(kTitleHeight, u);
    const int maxWidth = std::max(1, target->work.width);
    const int maxHeight = std::max(1, target->work.height - title);
    // In float: a saved size is whatever a file says.
    auto fit = [factor](int size, int most, int fallback) {
        const float wanted = size > 0 ? static_cast<float>(size) * factor : static_cast<float>(fallback);
        return static_cast<int>(std::clamp(wanted, 1.0f, static_cast<float>(most)));
    };
    DesktopRect out;
    out.width = fit(saved.width, maxWidth, units(640.0f, u));
    out.height = fit(saved.height, maxHeight, units(480.0f, u));
    out.x = target->work.x + (target->work.width - out.width) / 2;
    out.y = target->work.y + title + (maxHeight - out.height) / 2;
    return out;
}

#if !defined(_WIN32) && !(defined(__APPLE__) && TARGET_OS_OSX)
namespace detail {
std::unique_ptr<ToolWindowSystem> native_tool_windows(std::string& why) {
    why = "Panels stay docked here: windows of their own are for macOS and Windows.";
    return nullptr;
}
}  // namespace detail
#endif

std::unique_ptr<ToolWindowSystem> make_tool_window_system(std::string* why) {
    std::string reason;
    std::unique_ptr<ToolWindowSystem> system = detail::native_tool_windows(reason);
    if (why) *why = system ? std::string() : reason;
    return system;
}

}  // namespace fa
