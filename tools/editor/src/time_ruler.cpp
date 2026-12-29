// The wheel zoom of a time axis, which the Animation panel (anim_panel.cpp) and the Timeline panel (timeline_panel.cpp) share.
#include <algorithm>
#include <cmath>

#include "anim_ui.h"

namespace fa::editor {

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
