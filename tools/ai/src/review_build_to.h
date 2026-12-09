// review.build_to: build or change a scene towards a reference picture or video (docs/ai-guide/AI_GUIDE_RECIPES_PRODUCTION.md, "Compare
// with a reference"). It runs review.fix_step in a loop, every step behind its own checkpoint and blind A/B, under a budget of steps and
// money, until the measured differences stop falling.
#pragma once

#include <functional>
#include <string>

#include "fa/ai/commands.h"
#include "fa/ai/config.h"
#include "fa/core/command.h"

namespace fa::ai {

// Registers review.build_to. It calls review.fix_step (registered by register_review_fix_step) from `registry`.
void register_review_build_to(CommandRegistry& registry, std::function<Result<AiConfig>()> load,
                              std::function<std::string()> projectDir, const AiCommandOptions& options);

}  // namespace fa::ai
