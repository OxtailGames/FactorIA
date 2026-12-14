// Private to fa_tooling: what rig2d.create and rig2d.restore are made of (rig2d_create.cpp), declared apart so assets_rig2d.cpp,
// which registers the commands, stays the catalog and the schemas.
#pragma once

#include <string>

#include "fa/core/json.h"

namespace fa::assets_detail {

// The handlers of rig2d.create and rig2d.restore: they throw CommandError like every command handler.
Json rig2d_create_command(const std::string& projectDir, const Json& args);
Json rig2d_restore_command(const std::string& projectDir, const Json& args);

}  // namespace fa::assets_detail
