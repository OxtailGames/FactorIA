// design.review: grades recorded play sessions (play.auto or the editor) against a table of design rules. Each rule names the
// section of docs/GAME_DESIGN.md it comes from. Read-only: it reads .factoria/sessions/<name>/session.json and writes nothing.
// The pure parts (the rule table and the grading of already-parsed sessions) are here for the tests.
#pragma once

#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"

namespace fa {

void register_design_review_commands(CommandRegistry& registry, const std::string& projectDir);

namespace design_review {

struct Rule {
    const char* id;        // "D05"
    const char* name;      // "slow-first-stage"
    const char* severity;  // "error", "warning" or "info"
    const char* section;   // a heading of docs/GAME_DESIGN.md or one of its pages
    const char* fix;       // what to change
};

// The rule table, in the order of the ids.
const std::vector<Rule>& rules();

// The numbers the rules compare against.
inline constexpr double kFirstStageSeconds = 30;   // the first stage change should come within this much game time
inline constexpr double kLopsidedFactor = 4;       // a phase this many times the median phase is out of proportion...
inline constexpr double kLopsidedMinSeconds = 20;  // ...when it also lasts at least this long
inline constexpr double kP95FrameMs = 33.3;
inline constexpr double kMaxFrameMs = 200;
inline constexpr std::size_t kMinSetSessions = 3;  // too easy / too hard need at least this many play.auto sessions
inline constexpr std::size_t kMaxSessions = 30;

// Grades parsed session.json objects (with their folder names) and returns the result of the command.
Json grade(const std::vector<std::pair<std::string, Json>>& sessions);

}  // namespace design_review
}  // namespace fa
