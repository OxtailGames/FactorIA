#include "frame_probe.h"

#include <cmath>
#include <cstdlib>

#include "fa/core/fs.h"
#include "fa/platform/frame_pacer.h"

namespace fa::editor {

namespace {
std::int64_t unix_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::system_clock::now().time_since_epoch())
        .count();
}
}  // namespace

void FrameRecord::note(const AppFrameCause& cause) {
    ++frames;
    last.assign(frame_cause_name(cause.cause));
    last += ':';
    last += cause.owner;
    ++causes[last];
}

Json FrameRecord::to_json() const {
    Json by = Json::object();
    for (const auto& [key, n] : causes) by[key] = n;
    Json wakes = Json::object();
    for (const auto& [who, n] : app_wake_counts()) wakes[who] = n;
    return Json::object({{"frames", frames},
                         {"last", last},
                         {"causes", std::move(by)},
                         {"wakes", std::move(wakes)},
                         {"skippedTurns", app_skipped_turns()},
                         {"onDemand", app_draws_on_demand()},
                         {"hidden", app_window_hidden()}});
}

std::unique_ptr<FrameProbe> FrameProbe::from_env() {
    const char* file = std::getenv("FA_EDITOR_PROBE");
    if (!file || !*file) return nullptr;
    auto probe = std::make_unique<FrameProbe>();
    probe->path_ = file;
    probe->input_ = InputProbe::from_env();
    return probe;
}

void FrameProbe::begin_frame() {
    started_ = std::chrono::steady_clock::now();
    if (input_) input_->frame_begins();
}

void FrameProbe::end_frame(const FrameRecord& record) {
    const auto now = std::chrono::steady_clock::now();
    frameMsTotal_ += std::chrono::duration<double, std::milli>(now - started_).count();
    ++frames_;
    const bool first = frames_ == 1;
    if (first) firstFrameUnixMs_ = unix_ms();
    if (input_) input_->frame_ends();
    if (!first && now - lastWrite_ < std::chrono::milliseconds(400)) return;
    write(record);
}

void FrameProbe::write(const FrameRecord& record) {
    lastWrite_ = std::chrono::steady_clock::now();
    Json out = Json::object();
    out["firstFrameUnixMs"] = firstFrameUnixMs_;
    out["writtenUnixMs"] = unix_ms();
    out["frames"] = frames_;
    out["frameMsTotal"] = std::round(frameMsTotal_ * 1000.0) / 1000.0;
    const Json why = record.to_json();
    for (const char* key : {"causes", "wakes", "skippedTurns", "onDemand", "hidden"}) out[key] = why.at(key);
    out["width"] = app_framebuffer_width();
    out["height"] = app_framebuffer_height();
    out["dpiScale"] = std::round(double(app_dpi_scale()) * 100.0) / 100.0;
    if (input_) out["input"] = input_->results();
    // A measurement that cannot be written is the script's to report (it finds no file).
    (void)fs::write_text(path_, out.dump());
}

}  // namespace fa::editor
