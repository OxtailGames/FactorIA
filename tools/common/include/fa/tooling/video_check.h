// video.check and play.check: what is wrong with a game recording or a play session, found without watching it
// (docs/DEBUGGING.md, "Checking a recording"). The analysis is the library tools/common/src/video_check.h;
// this registers the two commands that run it on a file (an .avi directly, any other video through ffmpeg) and on the pictures
// of a play session (optionally replaying its input to a recording first).
#pragma once

#include <string>

#include "fa/core/command.h"

namespace fa {

void register_video_check_commands(CommandRegistry& registry, const std::string& projectDir);

// For tests: the ffmpeg video.check and play.check use for a video that is not an .avi (the path of an executable, or "" for
// "none installed"); nullptr = look for it as the rest of the tooling does (find_ffmpeg).
void set_video_check_ffmpeg(const std::string* path);

}  // namespace fa
