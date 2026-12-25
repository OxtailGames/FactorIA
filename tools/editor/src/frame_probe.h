// FA_EDITOR_PROBE=<file>: how the editor's window behaves, for scripts/editor-baseline.sh and .ps1. The file holds one
// JSON object, written again about twice a second while frames run:
//   firstFrameUnixMs  when the first frame ended
//   writtenUnixMs     when this object was written
//   frames, frameMsTotal  frames since the start and the time spent in them (waits for the display included)
//   skippedTurns      turns of the window's loop that ran no frame (draw on demand)
//   onDemand, hidden  draw on demand is on; the window is minimised or covered
//   width, height, dpiScale  the window's framebuffer and its scale
#pragma once

#include <chrono>
#include <cstdint>
#include <memory>
#include <string>

namespace fa::editor {

class FrameProbe {
public:
    // Null without FA_EDITOR_PROBE: a normal editor measures nothing.
    static std::unique_ptr<FrameProbe> from_env();

    void begin_frame();
    void end_frame();

private:
    std::string path_;
    std::chrono::steady_clock::time_point started_{}, lastWrite_{};
    std::int64_t frames_ = 0;
    std::int64_t firstFrameUnixMs_ = 0;
    double frameMsTotal_ = 0.0;
};

}  // namespace fa::editor
