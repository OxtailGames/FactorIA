// A command of the Model panel that only reads and writes project files (model.check, model.bake, model.paint.*), run
// on a thread of its own with a registry of its own, so the window never waits for it. What the editor does after a
// command (Editor::after_command) is for the caller, on the UI thread, when it takes the result.
#pragma once

#include <future>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/tooling/model_paint_session.h"

namespace fa::editor {

struct FileCommandDone {
    std::string name;
    Json args;
    CommandResult result;
    std::vector<PaintFileChange> files;  // what a model.paint command changed, for its undo step
};

// Runs `name` here, on the calling thread.
FileCommandDone run_file_command(const std::string& projectDir, const std::string& name, const Json& args);

// While one lives on a thread, a FileCommandJob started on it runs there and then instead of on a thread of its own: what
// holds an agent's press (its capabilities, the folder locks, the note of what its run wrote) belongs to the thread that
// feeds the press.
class FileCommandsHere {
public:
    FileCommandsHere();
    ~FileCommandsHere();
    FileCommandsHere(const FileCommandsHere&) = delete;
    FileCommandsHere& operator=(const FileCommandsHere&) = delete;
};

class FileCommandJob {
public:
    FileCommandJob() = default;
    FileCommandJob(const FileCommandJob&) = delete;
    FileCommandJob& operator=(const FileCommandJob&) = delete;
    ~FileCommandJob();  // waits: a command that writes is never left half way

    bool running() const { return future_.valid(); }  // until its result was taken
    // inline_: run it when the result is asked for, on the calling thread (tests, a project the VFS is not on).
    void start(const std::string& projectDir, const std::string& name, Json args, bool inline_ = false);
    // The result once the command has ended. Never waits (an inline one runs here).
    std::optional<FileCommandDone> take();
    // Waits for it (undo, a closing project).
    std::optional<FileCommandDone> finish();

private:
    std::future<FileCommandDone> future_;
};

}  // namespace fa::editor
