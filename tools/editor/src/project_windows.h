// The windows a project makes (tools/windows/<id>.js, docs/PROJECT_WINDOWS.md) in the editor: the files are read
// off the main thread, each one is a panel of the dock, and each open one has a runtime of its own
// (project_windows_runtime.h). This host draws its tree, hands it what happened in it and runs the commands it asks for,
// with the capabilities of a tool and as one step of Undo for each event.
//
// Everything here runs on the main thread. One lives as long as the project's frame (Shell).
#pragma once

#include <atomic>
#include <cstdint>
#include <filesystem>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <condition_variable>
#include <string>
#include <string_view>
#include <vector>

#include "background_job.h"
#include "fa/core/command.h"
#include "fa/core/js_capability_scan.h"
#include "project_windows_runtime.h"

namespace fa::editor {

class Editor;
class MainThreadQueue;

class ProjectWindows {
public:
    explicit ProjectWindows(Editor& editor);
    // Stops every window; none of their threads is inside the editor's queue when it returns.
    ~ProjectWindows();
    ProjectWindows(const ProjectWindows&) = delete;
    ProjectWindows& operator=(const ProjectWindows&) = delete;

    void frame();   // before the dock is declared: the files, the panels, what the runtimes say
    void events();  // after the build ended: what the person did in a window goes to it

    // The tag of the queue's calls that a window makes.
    static bool is_call_tag(std::string_view tag) { return tag.starts_with("window:"); }
    // False: the queue's ordinary way runs this command (those that go on over several frames).
    static bool takes(const std::string& name);
    CommandResult run_command(const std::string& tag, const std::string& name, const Json& args);

    // Tests: whether no file is being looked at and no window has a message to run; and a window's runtime (or null).
    bool idle() const;
    const WindowRuntime* runtime(std::string_view id) const;
    void look_again() { seen_ = kNever; }  // tests, with the watcher off

private:
    static constexpr std::uint64_t kNever = ~std::uint64_t(0);

    // What a scan read of one file.
    struct File {
        std::string id;
        std::shared_ptr<const std::string> text;  // null: it could not be read
        std::string problem;                      // and why
        WindowHead head;
        DeclaredCapabilities declared;
    };
    struct Window {
        std::string id, panel, path;
        std::shared_ptr<const std::string> text;  // null: the file is not there
        std::string problem;
        WindowHead head;
        DeclaredCapabilities declared;
        std::unique_ptr<WindowRuntime> runtime;
        std::shared_ptr<const Json> typed;  // kept while it has no runtime
        WindowState state;
        std::string node;  // the id of the node its tree is declared in
        double busySince = -1.0;
        std::uint64_t logged = 0;                        // the revision whose mistakes were written to the log
        std::uint64_t generation = 0;                    // of its runtimes
        std::map<std::string, std::uint64_t> gestures;  // path -> the Undo step of the edit that is going on
        Json title;                                   // the one the panel is registered with
    };
    // What a command of a window is run as, handed through the runtime with each message.
    struct Cause {
        CommandContext context;
        std::uint64_t step = 0;
    };
    // The queue, for threads that may still be calling when this goes.
    struct Gate {
        std::mutex mutex;
        std::condition_variable left;
        MainThreadQueue* queue = nullptr;
        int inside = 0;
    };

    void scan();
    void take(std::vector<File> files);
    void add_missing_from_layout();
    Window& window(const std::string& id);
    void show(Window& w);  // its panel is registered, or says what it says now
    void declare(const std::string& id);
    void start(Window& w);
    void close(Window& w);
    void log_mistakes(Window& w);
    bool verified() const;  // the project is known to be trusted
    WindowSource source(const Window& w) const;
    std::shared_ptr<const Cause> cause(const Window& w, std::uint64_t step) const;

    Editor& editor_;
    std::shared_ptr<Gate> gate_;
    BackgroundJob<std::vector<File>> job_;
    bool scanning_ = false;
    std::uint64_t seen_ = kNever;  // files_revision() + the browser's, at the last scan
    double lookedAt_ = 0.0;
    std::uint64_t filesSeen_ = 0;  // of files_due()
    std::string verifiedFor_;      // trustVerifiedDir_ as it was last looked at
    bool verified_ = false;
    std::map<std::string, Window, std::less<>> windows_;
    std::uint64_t steps_ = 0;  // the last Undo step given
};

}  // namespace fa::editor
