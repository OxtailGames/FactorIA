// FA_EDITOR_PROBE=<file>: how the editor's window behaves, for scripts/editor-baseline.sh and .ps1. The file holds one
// JSON object, written again about twice a second while frames run:
//   firstFrameUnixMs  when the first frame ended
//   writtenUnixMs     when this object was written
//   frames, frameMsTotal  frames since the start and the time spent in them (waits for the display included)
//   skippedTurns      turns of the window's loop that ran no frame (draw on demand)
//   onDemand, hidden  draw on demand is on; the window is minimised or covered
//   width, height, dpiScale  the window's framebuffer and its scale
//   causes            frames since the start by why they ran, "<cause>:<who>" (FrameRecord)
//   wakes             calls of app_wake() since the start, by who called
//   input             with FA_EDITOR_PROBE_INPUT, the latency of the events it gave itself (InputProbe::results)
#pragma once

#include <chrono>
#include <cstdint>
#include <map>
#include <memory>
#include <string>

#include "fa/core/json.h"
#include "fa/platform/app.h"
#include "input_probe.h"

namespace fa::editor {

// Why the editor's frames ran (app_frame_cause()), counted since it started: what editor.frames and the probe report.
struct FrameRecord {
    std::uint64_t frames = 0;
    std::map<std::string, std::uint64_t> causes;  // "<cause>:<who>", as "deadline:caret" or "wake:command"
    std::string last;                             // the key of the latest frame
    void note(const AppFrameCause& cause);
    // {frames, last, causes, wakes, skippedTurns, onDemand, hidden}
    Json to_json() const;
};

class FrameProbe {
public:
    // Null without FA_EDITOR_PROBE: a normal editor measures nothing.
    static std::unique_ptr<FrameProbe> from_env();

    void begin_frame();
    void end_frame(const FrameRecord& record);
    // Writes the file now, however soon after the last time.
    void write(const FrameRecord& record);
    // Null without FA_EDITOR_PROBE_INPUT.
    InputProbe* input() { return input_.get(); }

private:
    std::string path_;
    std::chrono::steady_clock::time_point started_{}, lastWrite_{};
    std::int64_t frames_ = 0;
    std::int64_t firstFrameUnixMs_ = 0;
    double frameMsTotal_ = 0.0;
    std::unique_ptr<InputProbe> input_;
};

}  // namespace fa::editor
