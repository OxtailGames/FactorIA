// play.tune: bots tune a level. It tries every combination of the values of a few numbers of the game's own files (a scene's enemy
// health, a prefab's speed...) on a temporary copy of the project, lets play.auto play each combination with several seeds and reports
// the win rate and time to win of each, and the combination that fits the target. The project itself is never modified.
#pragma once

#include <functional>
#include <string>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/process.h"

namespace fa {

// How many combinations of knob values, and how many runs (combinations x seeds) one play.tune may ask for.
inline constexpr int kPlayTuneMaxCombinations = 64;
inline constexpr int kPlayTuneMaxRuns = 300;

// Plays one run: `projectDir` is the folder of the temporary copy, `args` the play.auto arguments; answers play.auto's result.
// The command's own runner is play_auto_in_child; tests give another one.
using PlayTuneRunner = std::function<Json(const std::string& projectDir, const Json& args, const CancelFlag* cancel)>;

// The command with a runner of your own (tests); `run_play_tune(args, dir, {})` uses play.auto in a child process.
Json run_play_tune(const Json& args, const std::string& projectDir, const PlayTuneRunner& runner);

void register_play_tune_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
