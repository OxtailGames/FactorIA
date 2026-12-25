#include "frame_probe.h"

#include <cmath>
#include <cstdlib>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/platform/app.h"

namespace fa::editor {

namespace {
std::int64_t unix_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::system_clock::now().time_since_epoch())
        .count();
}
}  // namespace

std::unique_ptr<FrameProbe> FrameProbe::from_env() {
    const char* file = std::getenv("FA_EDITOR_PROBE");
    if (!file || !*file) return nullptr;
    auto probe = std::make_unique<FrameProbe>();
    probe->path_ = file;
    return probe;
}

void FrameProbe::begin_frame() { started_ = std::chrono::steady_clock::now(); }

void FrameProbe::end_frame() {
    const auto now = std::chrono::steady_clock::now();
    frameMsTotal_ += std::chrono::duration<double, std::milli>(now - started_).count();
    ++frames_;
    const bool first = frames_ == 1;
    if (first) firstFrameUnixMs_ = unix_ms();
    if (!first && now - lastWrite_ < std::chrono::milliseconds(400)) return;
    lastWrite_ = now;
    Json out = Json::object();
    out["firstFrameUnixMs"] = firstFrameUnixMs_;
    out["writtenUnixMs"] = unix_ms();
    out["frames"] = frames_;
    out["frameMsTotal"] = std::round(frameMsTotal_ * 1000.0) / 1000.0;
    out["skippedTurns"] = app_skipped_turns();
    out["onDemand"] = app_draws_on_demand();
    out["hidden"] = app_window_hidden();
    out["width"] = app_framebuffer_width();
    out["height"] = app_framebuffer_height();
    out["dpiScale"] = std::round(double(app_dpi_scale()) * 100.0) / 100.0;
    // A measurement that cannot be written is the script's to report (it finds no file).
    (void)fs::write_text(path_, out.dump());
}

}  // namespace fa::editor
