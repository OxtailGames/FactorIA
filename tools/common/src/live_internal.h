// What the files of the live link's commands share.
#pragma once

#include <string>

#include "fa/core/command.h"
#include "fa/runtime/play_auto.h"

namespace fa {

// Refuses in `factoria call`, which ends with the command, and the server with it.
void require_living_process(const std::string& command);

// The arguments of play.auto, checked (CommandError names the one that is wrong). `scene` is as given ("" = none).
struct PlayAutoCall {
    PlayAutoOptions options;
    std::string bot = "auto";
    std::string scene;
};
PlayAutoCall play_auto_arguments(const Json& args, const std::string& projectDir);

// Gives the commands of fa::live::device_commands() that the registry has a `device` argument, which runs them on a game
// linked to project.live. Called once, after they are registered.
void register_device_commands(CommandRegistry& registry, const std::string& projectDir);

// A picture of a play session as a file name: a-z, 0-9 and - before `.png`, so it names nothing outside the folder.
bool device_picture_name(const std::string& name);
// Takes out of a device's result (or error data) what would make this computer read a file or count a cost.
void scrub_device_answer(Json& answer);
// The session.json a device sent, rebuilt for the computer's readers: only the known fields, with their types, no path
// out of the session folder and no replay command. Throws CommandError when it is not a session or names another file.
Json session_from_device(const Json& sent);

}  // namespace fa
