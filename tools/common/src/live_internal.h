// What the files of the live link's commands share.
#pragma once

#include <string>

#include "fa/core/command.h"

namespace fa {

// Refuses in `factoria call`, which ends with the command, and the server with it.
void require_living_process(const std::string& command);

// Gives the commands of fa::live::device_commands() that the registry has a `device` argument, which runs them on a game
// linked to project.live. Called once, after they are registered.
void register_device_commands(CommandRegistry& registry);

}  // namespace fa
