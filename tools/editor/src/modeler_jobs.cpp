// modeler_jobs.h: a file command on a thread.
#include "modeler_jobs.h"

#include <chrono>
#include <exception>
#include <utility>

#include "fa/authoring/authoring.h"
#include "fa/platform/app.h"
#include "fa/tooling/asset_import.h"

namespace fa::editor {

FileCommandDone run_file_command(const std::string& projectDir, const std::string& name, const Json& args,
                                 const FileCommandHooks& hooks) {
    FileCommandDone out{name, args, {}, {}};
    try {
        CommandRegistry registry;
        register_asset_commands(registry, projectDir);
        authoring::register_table_set_command(registry, [] {});  // the Table panel's cells (table_editor.cpp)
        authoring::register_document_commands(registry);                  // a big level or voxel model (aside_writes.cpp)
        if (const std::string why = hooks.refuse ? hooks.refuse() : std::string(); !why.empty()) {
            out.result.ok = false;
            out.result.error = Json{{"message", why}};
            return out;
        }
        PaintRecorder recorder;
        out.result = registry.call(name, args);
        out.files = std::move(recorder.files());
        if (out.result.ok && hooks.then) hooks.then();
    } catch (const std::exception& e) {
        out.result.ok = false;
        out.result.error = Json{{"message", name + " failed: " + e.what()}};
    }
    return out;
}

namespace {
thread_local int t_commandsHere = 0;  // FileCommandsHere
}

FileCommandsHere::FileCommandsHere() { ++t_commandsHere; }
FileCommandsHere::~FileCommandsHere() { --t_commandsHere; }
bool FileCommandsHere::active() { return t_commandsHere > 0; }

bool FileCommandJob::ready() const {
    return future_.valid() && future_.wait_for(std::chrono::seconds(0)) == std::future_status::ready;
}

FileCommandJob::~FileCommandJob() {
    if (future_.valid()) future_.wait();
}

void FileCommandJob::start(const std::string& projectDir, const std::string& name, Json args, bool inline_,
                           FileCommandHooks hooks) {
    if (t_commandsHere > 0) {
        const AppWakeOnExit wake("model command");  // the result waits for a frame to take it
        std::promise<FileCommandDone> done;
        future_ = done.get_future();
        done.set_value(run_file_command(projectDir, name, args, hooks));
        return;
    }
    future_ = std::async(inline_ ? std::launch::deferred : std::launch::async,
                         [projectDir, name, args = std::move(args), hooks = std::move(hooks)] {
                             const AppWakeOnExit wake("model command");
                             return run_file_command(projectDir, name, args, hooks);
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
