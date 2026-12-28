// modeler_jobs.h: a file command on a thread.
#include "modeler_jobs.h"

#include <chrono>
#include <exception>
#include <utility>

#include "fa/platform/app.h"
#include "fa/tooling/asset_import.h"

namespace fa::editor {

FileCommandDone run_file_command(const std::string& projectDir, const std::string& name, const Json& args) {
    FileCommandDone out{name, args, {}, {}};
    try {
        CommandRegistry registry;
        register_asset_commands(registry, projectDir);
        PaintRecorder recorder;
        out.result = registry.call(name, args);
        out.files = std::move(recorder.files());
    } catch (const std::exception& e) {
        out.result.ok = false;
        out.result.error = Json{{"message", name + " failed: " + e.what()}};
    }
    return out;
}

FileCommandJob::~FileCommandJob() {
    if (future_.valid()) future_.wait();
}

void FileCommandJob::start(const std::string& projectDir, const std::string& name, Json args, bool inline_) {
    future_ = std::async(inline_ ? std::launch::deferred : std::launch::async,
                         [projectDir, name, args = std::move(args)] {
                             const AppWakeOnExit wake("model command");
                             return run_file_command(projectDir, name, args);
                         });
}

std::optional<FileCommandDone> FileCommandJob::take() {
    if (!future_.valid() || future_.wait_for(std::chrono::seconds(0)) == std::future_status::timeout)
        return std::nullopt;
    return future_.get();
}

std::optional<FileCommandDone> FileCommandJob::finish() {
    if (!future_.valid()) return std::nullopt;
    return future_.get();
}

}  // namespace fa::editor
