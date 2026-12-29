// The JavaScript of one window a project makes (tools/windows/<id>.js, docs/PROJECT_WINDOWS.md): a QuickJS
// runtime on a thread of its own, apart from the game's. It is told what happens by messages, runs commands through the
// function its host gives it, and answers with the window's tree as data. Nothing here touches the editor or the toolkit:
// the editor hosts it in a panel, window_test.* (fa/tooling/window_test.h) without the editor.
#pragma once

#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

namespace fa {

// What one window may use. Every number is far above normal use.
struct WindowLimits {
    double cpuSeconds = 5.0;  // of the window's thread for one message; waiting for a command does not count
    std::size_t memoryBytes = std::size_t(128) << 20;
    std::size_t treeBytes = std::size_t(4) << 20;  // the tree as JSON text
    std::size_t nodes = 5000;
    int depth = 32;                                 // nodes inside nodes
    std::size_t textBytes = std::size_t(64) << 10;  // one string of the tree
    std::size_t callsPerMessage = 100000;           // commands
    std::size_t rowsPerRange = 1000;                // of a list that gives its "count"
    std::size_t typedValues = 1000;                 // values kept by widget, the typed text of the person
    std::size_t typedBytes = std::size_t(1) << 20;  // and all of them together
    std::size_t queued = 1000;                      // messages that wait; a "commit" is kept past it
    std::size_t posts = 100000;                     // ctx.post in a row, each from the one before
    std::size_t postsPerMessage = 16;               // different ids posted while one message runs
};

// Why a window stopped.
struct WindowFault {
    std::string where;  // "tools/windows/x.js:12:5", or the path of a widget
    std::string message, hint;
    bool stoppedByPerson = false;
    std::string text() const;  // "where: message. hint"
};

struct WindowReply {
    bool ok = false;
    Json result;
    std::string message, hint;  // of a refusal
};
// Runs a command for the window and waits for it. `cause` is the one of the message that runs. It returns soon after
// `cancel` turns true.
using WindowCall =
    std::function<WindowReply(const std::string& name, const Json& args, const std::shared_ptr<const void>& cause,
                              std::uint64_t load, std::atomic<bool>& cancel)>;

// What the file is: a window draws a tree, a control draws one in the Inspector from a context it is given (it writes
// with ctx.set), an action has no tree and runs once, a file editor draws a document and changes it with ctx.edit
// (docs/EXTENDING_EDITOR.md).
// A scene file (tools/scene) draws in the scene view from the same kind of context as a control: draw(ctx) gives the
// list of shapes, which is published as the tree, and its handles and brush are events of `on`.
enum class SourceKind : std::uint8_t { Window, Control, Action, Editor, Scene };

// The document of a file editor, as its thread gets it: `base` with every one of `ops` (file_document.h).
struct WindowDocument {
    std::shared_ptr<const Json> base;
    std::vector<std::shared_ptr<const Json>> ops;
    std::uint64_t seq = 0;  // another one after every change
    Json file;              // ctx.file: {"path", "name", "readOnly"}
    Json errors;            // ctx.errors: [{"pointer", "message"}] of the schema
};

struct WindowSource {
    SourceKind kind = SourceKind::Window;
    // A control's: what it starts with: {seq, component, values, mixed, ids, schema, gesture}. A newer one is sent as
    // the event "context".
    std::shared_ptr<const Json> context;
    std::shared_ptr<const WindowDocument> document;  // a file editor's; a newer one is sent as the event "doc"
    std::string path;                                // "tools/windows/x.js", UTF-8, from the project
    std::string text;                                // what the file holds
    std::filesystem::path root;                      // the project's folder, for its imports
    // Whether the project is trusted, asked on the window's thread. Empty: it is not.
    std::function<bool()> trusted;
    // Set: only these files may be imported, holding this text (path from the project -> SHA-256).
    std::shared_ptr<const std::map<std::string, std::string>> modules;
    // Which load of the host this is, never lower than an earlier one: every command says which its code came with.
    std::uint64_t load = 0;
};

// Whether `id` can be a window's: the name of its file without ".js" (letters, digits, "_", "-" and ".", at most 64).
bool window_id_ok(std::string_view id);

// Where in a window's file what a tree error is about is most likely written: a line, from 1; 0: it cannot be told.
// `pointer` is toolui::UiError::pointer, into `tree`.
int window_error_line(std::string_view source, const Json& tree, std::string_view pointer);

// The text of a file a window runs, as it is run and hashed: its bytes without a UTF-8 BOM.
std::string window_module_text(std::string bytes);

// The file of the project that `spec` imported from `base` names, as a path from the project; nothing: it is not relative,
// or it leaves the project.
std::optional<std::string> window_import_path(std::string_view base, std::string_view spec);

// What happened in the window: an event of the toolkit's data tree, its path under the window ("form/apply").
struct WindowEvent {
    std::string path, event;
    Json value;
    bool secret = false;                // of a password: handed to the code, never kept
    std::shared_ptr<const void> cause;  // who did it, for the commands it leads to
    // Of a control, for what was done in the tree of a selection that is gone: the context the code handles it with, and
    // the one it has again after it.
    std::shared_ptr<const Json> about, then;
    // Of "doc": the whole document anew; without it, `value` says {"seq", "ops"?, "errors"?, "file"?}.
    std::shared_ptr<const WindowDocument> document = nullptr;
};

struct WindowState {
    std::uint64_t serial = 0;    // another one whenever anything here changed
    std::uint64_t revision = 0;  // of the tree; an equal tree keeps it
    std::shared_ptr<const Json> tree;
    std::shared_ptr<const Json> typed;  // {path: value}: what the person typed, for a restart or a reload
    Json title;                         // of the module: a text or {"en", "es"}; null: not said
    std::optional<std::array<float, 2>> minSize;
    std::optional<WindowFault> fault;   // the window stopped; reload() starts it again
    bool busy = false;                  // a message runs
    std::uint64_t ran = 0;              // messages run to their end
    std::uint64_t context = 0;          // of a control: the "seq" of the context its tree was made from
    std::vector<std::string> handlers;  // the keys of `on`, when it is not one function
    // What looks like a mistake without stopping the window: a handler whose key matches no widget. At most a few, each
    // said once.
    std::vector<std::string> warnings;
};

class WindowRuntime {
public:
    // Starts the thread, which loads `source`. `wake` is called from that thread when the state changed.
    WindowRuntime(WindowSource source, std::shared_ptr<const Json> typed, WindowCall call, std::function<void()> wake,
                  std::shared_ptr<const void> cause, WindowLimits limits = {});
    // Stops what runs and ends the thread; waits 100 ms at most for it.
    ~WindowRuntime();
    WindowRuntime(const WindowRuntime&) = delete;
    WindowRuntime& operator=(const WindowRuntime&) = delete;

    void send(WindowEvent event);
    // Another runtime with `source` and the values typed until now. Of what waited, the commits go to it.
    void reload(WindowSource source, std::shared_ptr<const void> cause);
    // The person's Stop: what runs is interrupted and the window stops.
    void stop();

    std::uint64_t serial() const;  // cheap
    WindowState state() const;
    bool idle() const;                     // nothing waits and nothing runs
    bool wait_idle(double seconds) const;  // tests
    std::size_t memory_bytes() const;      // of the QuickJS heap after the last message
    std::uint64_t loaded() const;          // WindowSource::load of the code it has now: no earlier one runs again

private:
    struct Shared;
    std::shared_ptr<Shared> s_;
};

// The title and minimum size a window file says, read without running it (the list of panels needs them before any
// window is open). Null and nothing: not said, or not as literals.
struct WindowHead {
    Json title;
    std::optional<std::array<float, 2>> minSize;
};
WindowHead scan_window_head(const std::string& source);

}  // namespace fa
