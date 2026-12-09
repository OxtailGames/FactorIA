// review.fix_step: one round of "make the game closer to the reference" (docs/ai-guide/AI_GUIDE_RECIPES_PRODUCTION.md, "Compare with a
// reference"): measure with review.compare, have the art critic word a fix for the biggest difference, let the artist apply it, measure
// again, and keep the change only when it wins a blind A/B (fa/ai/review_ab.h) against the picture before it.
#pragma once

#include <functional>
#include <string>

#include "fa/ai/commands.h"
#include "fa/ai/config.h"
#include "fa/core/command.h"

namespace fa::ai {

// Registers review.fix_step. It calls review.compare (tools/common) and ai.run (role artist) from `registry`, so both must be in it.
// The critic's calls use the artCritic role's model (the orchestrator's when artCritic is off); the artist run is a normal ai.run.
void register_review_fix_step(CommandRegistry& registry, std::function<Result<AiConfig>()> load,
                              std::function<std::string()> projectDir, const AiCommandOptions& options);

}  // namespace fa::ai
