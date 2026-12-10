// The time ruler and the wheel zoom that the Animation panel (anim_panel.cpp) and the Timeline panel (timeline_panel.cpp) share.
#include <algorithm>
#include <cmath>
#include <format>

#include "anim_ui.h"
#include "imgui.h"

namespace fa::editor {

void draw_time_ruler(ImDrawList* dl, const TimeAxis& ax, float yTop, float yTicks, float yBottom, int fps,
                     double length) {
    dl->PushClipRect(ImVec2(ax.x0, yTop), ImVec2(ax.x1, yBottom), true);
    static const double nice[] = {0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0, 30.0, 60.0};
    double major = 60.0;
    for (double n : nice)
        if (n * double(ax.pps) >= 70.0) {
            major = n;
            break;
        }
    const double frame = 1.0 / double(std::max(1, fps));
    if (frame * double(ax.pps) >= 5.0) {
        const long long f0 = std::max(0LL, (long long)std::floor(ax.to_time(ax.x0) / frame));
        for (long long f = f0; f * frame <= ax.to_time(ax.x1); ++f) {
            const float x = ax.to_x(double(f) * frame);
            dl->AddLine(ImVec2(x, yTicks - 5), ImVec2(x, yTicks), IM_COL32(110, 110, 120, 255));
        }
    }
    const long long m0 = std::max(0LL, (long long)std::floor(ax.to_time(ax.x0) / major));
    for (long long m = m0; double(m) * major <= ax.to_time(ax.x1) + major; ++m) {
        const double t = double(m) * major;
        const float x = ax.to_x(t);
        dl->AddLine(ImVec2(x, yTop + 8), ImVec2(x, yTicks), IM_COL32(170, 170, 180, 255));
        dl->AddText(ImVec2(x + 3, yTop + 1), IM_COL32(190, 190, 200, 255), std::format("{:g}s", t).c_str());
    }
    const float xe = ax.to_x(length);
    dl->AddRectFilled(ImVec2(xe, yTop), ImVec2(ax.x1, yBottom), IM_COL32(0, 0, 0, 70));
    dl->AddLine(ImVec2(xe, yTop), ImVec2(xe, yBottom), IM_COL32(120, 160, 255, 200));
    dl->PopClipRect();
}

bool time_axis_wheel(TimeAxis& ax, float mouseX, float wheel, bool ctrl, bool shift) {
    if (wheel == 0.0f) return false;
    if (ctrl) {
        const double at = ax.to_time(mouseX);
        ax.pps = std::clamp(ax.pps * std::pow(1.15f, wheel), 8.0f, 4000.0f);
        ax.start = at - double(mouseX - ax.x0) / double(ax.pps);
        return true;
    }
    if (shift) {
        ax.start -= double(wheel) * 40.0 / double(ax.pps);
        return true;
    }
    return false;
}

}  // namespace fa::editor
