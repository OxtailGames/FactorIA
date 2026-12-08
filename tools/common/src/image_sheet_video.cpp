// Video -> sprite sheet (M81 P5a builds this file: sheet_from_video and the loop choice). `best_loop` is a placeholder until then.
#include "fa/tooling/sheet_tools.h"
#include "image_edit.h"

namespace fa {

LoopChoice best_loop(std::span<const Image> frames, int) {
    return LoopChoice{0, frames.empty() ? 0 : int(frames.size()) - 1, 0};
}

}  // namespace fa

namespace fa::imgedit {

void register_sheet_video_commands(CommandRegistry&, const std::string&) {}

}  // namespace fa::imgedit
