// level.texture (M113.3b): dresses a greybox level (`*.level.json`) with generated textures and materials, one per surface role,
// following the roles of fa/scene/level_roles.h. Two calls: without `plan` it reads the level and returns a skeleton for the calling
// AI (roles, presets, trim places, a filled example plan); with `plan` it builds. The command resolves no natural language.
// It lives in the tooling module (not authoring) because it calls assets.generate_texture, material.graph.generate and review.sheet.
#pragma once

#include <string>

#include "fa/core/command.h"
#include "fa/tooling/review.h"

namespace fa {

// meta.kind of the review sheets level.texture makes with `options`: review.pick on one of them rewrites the slot of the chosen role.
inline constexpr const char* kLevelTextureSheetKind = "levelTexture";

// "level.texture". Capability writes_project. Needs assets.generate_texture, material.graph.generate and review.sheet in `registry`.
void register_level_texture_commands(CommandRegistry& registry, const std::string& projectDir);

// The change a pick of a levelTexture sheet makes with the pick (review.pick installs it): the chosen look becomes the slot of its
// role in the level and the `texturing` record of the level says so. Undo puts the level text back.
ReviewPickStep level_texture_pick_step(const std::string& projectDir);

}  // namespace fa
