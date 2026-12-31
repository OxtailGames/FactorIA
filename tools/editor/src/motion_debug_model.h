// The motion matching debug view without widgets: the text rows of the Animation panel's "Motion matching" section and the paths the
// viewport draws, both read from the JSON of motion_match_debug (anim3d.motion_debug), so a test needs no window. The panel and the
// overlay are in motion_debug.cpp; motion_debug_tests.cpp covers this.
#pragma once

#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa::editor {

// The rows of the section, top to bottom. `ready` false gives the reason (the hint or the error of the JSON) and nothing else about
// the row. Rows are plain text, at most about 100 characters.
std::vector<std::string> motion_debug_lines(const Json& debug);

// The last jumps, newest first, one row each ("step 120: idle row 5 -> walk row 17, cost 0.31 (staying 0.52)").
std::vector<std::string> motion_debug_jump_lines(const Json& debug);

// A path the viewport draws: the entity's position, then the three samples (0.2, 0.4 and 0.6 s ahead), in world space, and the
// facing of each sample in degrees. Empty when the JSON has none.
struct MotionDebugPath {
    std::vector<Vec3> points;
    std::vector<float> facing;
};
// which: "desired" (the path the matcher asked for) or "matched" (the path of the row playing).
MotionDebugPath motion_debug_path(const Json& debug, const char* which);

}  // namespace fa::editor
