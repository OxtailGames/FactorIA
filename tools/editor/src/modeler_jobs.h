// A command of the Model panel (model.check, model.bake, model.paint.*), a cell of the Table panel (data.set) or an edit
// of a big Blockout level or voxel model, that only reads and writes project files, run on a thread of its own with a
// registry of its own, so the window never waits for it. What the editor does after a command (Editor::after_command) is for the caller, on the UI thread, when it takes
// the result.
#pragma once

#include <functional>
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

// What a caller runs around a command, on the command's own thread.
struct FileCommandHooks {
    std::function<std::string()> refuse;  // before it: a reason not to run it (it then fails with that message)
    std::function<void()> then;           // after a success: reads what the UI thread will ask for
};

// Runs `name` here, on the calling thread.
FileCommandDone run_file_command(const std::string& projectDir, const std::string& name, const Json& args,
                                 const FileCommandHooks& hooks = {});

// While one lives on a thread, a FileCommandJob started on it runs there and then instead of on a thread of its own: what
// holds an agent's press (its capabilities, the folder locks, the note of what its run wrote) belongs to the thread that
// feeds the press.
class FileCommandsHere {
public:
    FileCommandsHere();
    ~FileCommandsHere();
    FileCommandsHere(const FileCommandsHere&) = delete;
    FileCommandsHere& operator=(const FileCommandsHere&) = delete;
    static bool active();  // on the calling thread
};

class FileCommandJob {
public:
    FileCommandJob() = default;
    FileCommandJob(const FileCommandJob&) = delete;
    FileCommandJob& operator=(const FileCommandJob&) = delete;
    ~FileCommandJob();  // waits: a command that writes is never left half way

    bool running() const { return future_.valid(); }  // until its result was taken
    bool ready() const;                               // its result is there (never true for one that runs when asked)
    // inline_: run it when the result is asked for, on the calling thread (tests, a project the VFS is not on).
    void start(const std::string& projectDir, const std::string& name, Json args, bool inline_ = false,
               FileCommandHooks hooks = {});
    // The result once the command has ended. Never waits (an inline one runs here).
    std::optional<FileCommandDone> take();
    // Waits for it (undo, a closing project).
    std::optional<FileCommandDone> finish();

private:
    std::future<FileCommandDone> future_;
};

}  // namespace fa::editor
