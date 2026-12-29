// The windows a project makes (tools/windows/<id>.js, docs/PROJECT_WINDOWS.md) in the editor: the files are read
// off the main thread, each one is a panel of the dock, and each open one has a runtime of its own
// (fa/tooling/window_runtime.h). This host draws its tree, hands it what happened in it and runs the commands it asks for,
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
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/js_capability_scan.h"
#include "fa/tooling/window_runtime.h"

namespace fa::editor {

class Editor;
class MainThreadQueue;
class AiRun;

// What the person let run of each window of a project that asks for more than an agent gets: the key of its text (and of
// what it imports) as the editor first saw it, or as Allow was pressed on it. The editor keeps it, so opening the project
// again does not let a changed file in.
struct WindowAllowances {
    bool taken = false;                                    // the first look at the windows happened
    bool toolsTaken = false;                               // and at the tools (tool_forms.h)
    std::map<std::string, std::string, std::less<>> keys;  // by window id, and "tool:<name>" for a tool
};

// What the windows and the tools' forms (tool_forms.h) read alike.
inline constexpr std::uintmax_t kMaxProjectScript = std::uintmax_t(1) << 20;
using ScriptModules = std::map<std::string, std::string>;  // path from the project -> SHA-256 of its text
// What `text`, the file at `path` of the project, imports, and what those import.
ScriptModules project_imports(const std::filesystem::path& root, const std::string& path, const std::string& text,
                              const std::atomic<bool>& cancel);
// The key an allowance holds: of a file's text and of what it imports.
std::string script_key(const std::string& text, const ScriptModules& modules);

class ProjectWindows {
public:
    explicit ProjectWindows(Editor& editor);
    // Stops every window; none of their threads is inside the editor's queue when it returns.
    ~ProjectWindows();
    ProjectWindows(const ProjectWindows&) = delete;
    ProjectWindows& operator=(const ProjectWindows&) = delete;

    void frame();   // before the dock is declared: the files, the panels, what the runtimes say
    void events();  // after the build ended: what the person did in a window goes to it

    // "New window...": asks for its name, over the whole window (declared after the dock), writes the file with
    // project.new_window, opens its panel and, for the person, the file in their text editor.
    void ask_new();
    void declare_dialogs();
    static constexpr const char* kNewKey = "editor.newWindow";  // of its entry in the Panels list

    // The tag of the queue's calls that a window makes.
    static bool is_call_tag(std::string_view tag) { return tag.starts_with("window:"); }
    // False: the queue's ordinary way runs this command (those that go on over several frames).
    static bool takes(const std::string& name);
    // What a command of a window may do at the moment it runs, which is after the event that asked for it: the trust, the
    // allowance of the file and the run of the agent that pressed are looked at now.
    struct Admitted {
        CapabilitySet caps = CapabilitySet::all();  // narrows what the message was sent with
        std::shared_ptr<const CapabilityHintProvider> hint;
        std::string chat;  // of the agent's run that pressed: its locks and its record are the command's; "" = none
        std::uint64_t step = 0;
        std::optional<CommandResult> refused;
    };
    Admitted admit(const std::string& tag);
    CommandResult run_command(const std::string& tag, const std::string& name, const Json& args);

    // Tests: whether no file is being looked at and no window has a message to run; and a window's runtime (or null).
    bool idle() const;
    const WindowRuntime* runtime(std::string_view id) const;
    void look_again() { seen_ = kNever; }  // the trust changed, or tests with the watcher off
    // The person just trusted the project: its windows, as last read, run as their files say, and are loaded again.
    void let_run_what_is_there();

private:
    static constexpr std::uint64_t kNever = ~std::uint64_t(0);
    using Modules = std::map<std::string, std::string>;  // path from the project -> SHA-256 of its text

    // What a scan read of one file.
    struct File {
        std::string id;
        std::shared_ptr<const std::string> text;  // null: it could not be read
        std::string problem;                      // and why
        WindowHead head;
        DeclaredCapabilities declared;
        std::string key;                         // of the text and of everything it imports
        std::shared_ptr<const Modules> modules;  // what it imports
    };
    // Who pressed, when it was an agent.
    struct Actor {
        CapabilitySet caps;
        std::string chat;  // "" = a caller with no run of the assistant
        const AiRun* run = nullptr;
        long long startMs = 0;
    };
    // The text one load of a window was made from, for the commands its code asks for.
    struct Loaded {
        CapabilitySet asks;
        std::string key;
        bool let = false;  // it was not waiting for Allow when it was loaded (its imports were then pinned)
    };
    struct Window {
        std::string id, panel, path;
        std::shared_ptr<const std::string> text;  // null: the file is not there
        std::string problem;
        WindowHead head;
        DeclaredCapabilities declared;
        CapabilitySet asks;  // of `declared`
        std::string key;
        std::shared_ptr<const Modules> modules;
        std::map<std::uint64_t, Loaded> loaded;   // by WindowSource::load: the loads that may still ask
        std::map<std::string, Actor> agentTyped;  // path -> the agent whose change there is not committed yet
        std::unique_ptr<WindowRuntime> runtime;
        std::shared_ptr<const Json> typed;  // kept while it has no runtime
        WindowState state;
        std::string node;  // the id of the node its tree is declared in
        double busySince = -1.0;
        std::uint64_t logged = 0;                       // the revision whose mistakes were written to the log
        std::uint64_t generation = 0;                   // of its runtimes
        std::map<std::string, std::uint64_t> gestures;  // path -> the Undo step of the edit that is going on
        Json title;                                     // the one the panel is registered with
    };
    // What a command of a window is run as, handed through the runtime with each message.
    struct Cause {
        CommandContext context;
        std::uint64_t step = 0;
        std::size_t actor = 0;  // 1 + its place in actors_; 0 = no run of an agent
        // The window's thread only: the trust as it was found for the files of `checked`.
        mutable std::uint64_t checked = 0;
        mutable bool trusted = false;
    };
    // The queue, for threads that may still be calling when this goes.
    struct Gate {
        std::mutex mutex;
        std::condition_variable left;
        MainThreadQueue* queue = nullptr;
        int inside = 0;
        std::atomic<std::uint64_t> revision{1};  // revision(), for the windows' threads
    };

    void create_new();
    void scan();
    void take(std::vector<File> files);
    void add_missing_from_layout();
    Window& window(const std::string& id);
    void show(Window& w);  // its panel is registered, or says what it says now
    void declare(const std::string& id);
    void start(Window& w);
    void close(Window& w);
    void log_mistakes(Window& w);
    bool verified() const;           // the project is known to be trusted
    std::uint64_t revision() const;  // another one when a file of the project may have changed; never 0
    // Its file changed, and it asks for more than an agent gets.
    bool needs_allow(const Window& w) const;
    void allow(Window& w);                // the person's press on the bar
    std::optional<Actor> acting() const;  // the agent whose press is being fed
    WindowSource source(Window& w);       // a new load, noted in w.loaded
    std::shared_ptr<const Cause> cause(const Window& w, std::uint64_t step, const std::optional<Actor>& by);

    Editor& editor_;
    std::shared_ptr<Gate> gate_;
    BackgroundJob<std::vector<File>> job_;
    bool scanning_ = false;
    std::uint64_t seen_ = kNever;  // revision() at the last scan
    double lookedAt_ = 0.0;
    std::uint64_t filesSeen_ = 0;  // of files_due()
    std::string verifiedFor_;      // trustVerifiedDir_ as it was last looked at
    std::vector<Actor> actors_;    // the runs that pressed
    std::map<std::string, Window, std::less<>> windows_;
    std::uint64_t steps_ = 0;  // the last Undo step given
    std::uint64_t loads_ = 0;  // the last WindowSource::load given
    struct Naming {
        bool open = false;
        std::string name, error;
    } naming_;              // of "New window..."
    std::string openSoon_;  // the panel to open once it is registered
};

}  // namespace fa::editor
