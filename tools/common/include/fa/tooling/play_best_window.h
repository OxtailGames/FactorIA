// play.best_window: finds the most eventful stretch of a recorded play session and shows it as a grid of frames. A headless
// engine replays the session (one fixed step per recorded frame, the recorded input applied before it), measures what happens
// in every second of engine time, picks the window of `seconds` with the most activity (the earliest on a tie) and replays it
// again to capture the frames. The pure parts (the score and the choice of the window) are here for the tests; the command is
// registered with register_play_best_window_commands. docs/DEBUGGING.md, "The best stretch of a session".
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"

namespace fa {

void register_play_best_window_commands(CommandRegistry& registry, const std::string& projectDir);

namespace play_best_window {

// What the replay sees in one second of engine time. All counts are whole numbers, so the score never depends on the CPU.
struct Second {
    int inputs = 0;        // clicks, touches, key and action presses and Back presses that began in the second
    int spawned = 0;       // entities that exist at a sample and did not at the one before (10 samples per second)
    int destroyed = 0;     // entities that existed at the sample before and are gone
    int moved = 0;         // distinct entities whose world position moved more than kMovedDistance between two samples
    int stateChanges = 0;  // game.state keys the game adds (and `scene`) whose value changed (4 samples per second)
    int uiChanges =
        0;  // widgets (ui.state) that appeared, disappeared, or changed text or value (4 samples per second)
    int screenChange =
        0;          // sum over the second's pictures of the mean absolute difference to the one before, in 1/10000
    int marks = 0;  // the session's marks and phases whose time falls in the second
};

// The weights of the score, in thousandths per unit (screenChange: per 1/10000 of a full-screen change).
inline constexpr int kWeightInputs = 1000;
inline constexpr int kWeightSpawned = 1000;
inline constexpr int kWeightDestroyed = 1000;
inline constexpr int kWeightMoved = 500;
inline constexpr int kWeightStateChanges = 3000;
inline constexpr int kWeightUiChanges = 3000;
inline constexpr int kWeightScreenChange = 2;  // a picture that changed completely (10000) is 20 activity
inline constexpr int kWeightMarks = 5000;

// How far (design units) an entity must move between two samples to count as moved.
inline constexpr double kMovedDistance = 0.05;
// The longest session replayed, in seconds of engine time: a longer one is cut there and the result says so (complete: false).
inline constexpr int kMaxSessionSeconds = 1800;
inline constexpr int kDefaultSeconds = 5;
inline constexpr int kMaxWindowSeconds = 600;
inline constexpr int kDefaultFrames = 12;
inline constexpr int kMinFrames = 4;
inline constexpr int kMaxFrames = 36;

// The activity score of one second in thousandths (an integer: the same on every machine).
std::int64_t score_of(const Second& s);

struct Window {
    int from = 0;               // first second
    int to = 0;                 // one past the last second
    std::int64_t activity = 0;  // summed score of its seconds, thousandths
};

// The window of `length` seconds (clamped to 1..scores.size()) with the highest summed score; a tie goes to the earliest.
// An empty `scores` gives an empty window (from == to == 0).
Window best_window(const std::vector<std::int64_t>& scores, int length);

}  // namespace play_best_window
}  // namespace fa
