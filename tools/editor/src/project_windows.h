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
#include <functional>
#include <map>
#include <span>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <condition_variable>
#include <string>
#include <string_view>
#include <vector>

#include "background_job.h"
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/js_capability_scan.h"
#include "fa/tooling/window_runtime.h"
#include "fa/toolui/menu_model.h"
#include "project_extensions.h"
#include "project_file_editors.h"

namespace fa::editor {

class Editor;
class MainThreadQueue;
class AiRun;
class InspectorModel;
class ProjectScene;
struct InspectorRow;
struct InspectorBlock;

// The Inspector as the project's controls use it (tools/inspector/<name>.js, docs/EXTENDING_EDITOR.md).
class ControlSurface {
public:
    virtual ~ControlSurface() = default;
    virtual InspectorModel& control_model() = 0;
    // The Inspector's own edit of a field of the selection; all the writes of one `key` are one step of Undo. `prop`:
    // one property of a map (a script's), "": the field whole. Returns why it was refused, "": done.
    virtual std::string control_write(const std::string& key, const std::string& component, const std::string& field,
                                      const std::string& prop, const Json& value) = 0;
    // The same edit of entities that are no longer the selection, as a step of its own; one that is gone is left out.
    virtual std::string control_write_to(const std::vector<std::string>& ids, const std::string& key,
                                         const std::string& component, const std::string& field,
                                         const std::string& prop, const Json& value) = 0;
    virtual std::string control_gesture() const = 0;  // the key of the edit under way, "": none
    // The gesture of `key` is over; `cancel`: what it wrote goes back to what it was.
    virtual void control_done(const std::string& key, bool cancel) = 0;
    // A part of a control the autotest and the agents find by `name`: the node `node`.
    virtual void control_named(const std::string& name, const std::string& node) = 0;
};

// What the person let run of each window of a project that asks for more than an agent gets: the key of its text (and of
// what it imports) as the editor first saw it, or as Allow was pressed on it. The editor keeps it, so opening the project
// again does not let a changed file in.
struct WindowAllowances {
    bool taken = false;                                    // the first look at the windows happened
    bool toolsTaken = false;                               // and at the tools (tool_forms.h)
    std::map<std::string, std::string, std::less<>> keys;  // by window id, and "tool:<name>" for a tool
};

// What one of the project's actions (tools/actions/<name>.js) is offered for and run on.
struct ActionTarget {
    std::vector<std::string> ids;    // entities
    std::vector<std::string> paths;  // files, relative to the project
    bool files = false;              // asked over files: `when.count` is of them
};
// What the windows and the tools' forms (tool_forms.h) read alike.
inline constexpr std::uintmax_t kMaxProjectScript = std::uintmax_t(1) << 20;
using ScriptModules = std::map<std::string, std::string>;  // path from the project -> SHA-256 of its text
// What `text`, the file at `path` of the project, imports, and what those import.
ScriptModules project_imports(const std::filesystem::path& root, const std::string& path, const std::string& text,
                              const std::atomic<bool>& cancel);
// The key an allowance holds: of a file's text and of what it imports.
std::string script_key(const std::string& text, const ScriptModules& modules);
// The bytes of a file; nothing: it is not there. `tooBig` is set for one larger than `most`.
std::optional<std::string> read_bytes_of(const std::filesystem::path& file, std::uintmax_t most, bool& tooBig);
// Whether `file` is in the project's folder `root` once its links are followed.
bool inside_project(const std::filesystem::path& file, const std::filesystem::path& root);

class ProjectWindows {
public:
    explicit ProjectWindows(Editor& editor);
    // Stops every window; none of their threads is inside the editor's queue when it returns.
    ~ProjectWindows();
    ProjectWindows(const ProjectWindows&) = delete;
    ProjectWindows& operator=(const ProjectWindows&) = delete;

    void frame();   // before the dock is declared: the files, the panels, what the runtimes say
    void events();  // after the build ended: what the person did in a window goes to it
    ProjectScene& scene() { return *scene_; }  // tools/scene, in the scene view (project_scene.h)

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

    // ---- the Inspector's controls (project_controls.cpp)
    // Draws a row by the default drawers; `keys` set: of a map, only the keys it accepts.
    using DrawRow = std::function<void(InspectorRow&, const std::function<bool(std::string_view)>& keys)>;
    // Declares the rows of a component when the project has a control for it: the control and, under it, what it does
    // not draw. False: it has none, and the caller draws the rows.
    bool inspector_rows(ControlSurface& surface, InspectorBlock& block, std::span<InspectorRow* const> rows,
                        const DrawRow& draw);
    // What the menu of a component offers: "plain" (show the plain fields), "project" (show the control), "": neither.
    std::string control_menu(ControlSurface& surface, InspectorBlock& block) const;
    // Kept for the person, in the editor's settings, not in the project.
    void show_plain(const std::string& component, bool plain);

    // ---- the project's actions (project_actions.cpp)
    // A menu entry for each action of the project offered at `where` ("hierarchy", "files", "scene", "search").
    std::vector<toolui::menus::Item> action_items(std::string_view where, const ActionTarget& target);
    ActionTarget selection_target() const;  // the selected entities and the selected file
    // Runs it with the rights of whoever is pressing; all it does is one step of Undo.
    void run_action(const std::string& id, ActionTarget target);
    void declare_actions_status();  // in the status bar: what is still running, and what asks to be allowed

    // ---- the project's file editors (project_file_editors.cpp, docs/EXTENDING_EDITOR.md)
    // Shows `path` (from the project) in a tab of the editor <name>; false: there is no such editor.
    bool open_file(const std::string& name, const std::string& path);
    // The editors that start a new file: {name, what one of its files is called}.
    std::vector<std::pair<std::string, std::string>> new_files() const;
    // Writes a new file of the editor in `folder` (from the project) and opens it. Returns why not, "": done.
    std::string create_file(const std::string& name, const std::string& folder);
    // Ctrl/Cmd+S, Undo and Redo for the tab that has the keyboard; false: none has it.
    bool save_focused();
    bool undo_focused(bool redo);
    // Whether that tab has something to take back; nothing: no tab has the keyboard.
    std::optional<bool> focused_can_undo(bool redo) const;
    struct DirtyTab {
        std::string id, file;
    };
    std::vector<DirtyTab> dirty_tabs() const;
    bool has_unsaved(std::string_view file) const;  // a tab of it holds changes
    std::uint64_t unsaved_revision() const { return unsavedRevision_; }
    // The files with changes; unsaved_revision() is another number when that set changes.
    const std::set<std::string, std::less<>>& unsaved_files() const { return unsaved_; }
    bool save_tab(const std::string& id);     // now, on this thread; false: it was not saved
    void discard_tab(const std::string& id);  // its changes go, and the tab with them
    void finish_saves();                      // waits for the files being written
    // Files were moved: `to` says where one is now, "": it was not moved.
    void follow_moved(const std::function<std::string(const std::string&)>& to);
    bool declare_close_ask();  // a tab with changes is being closed
    const FileTab* tab_of(std::string_view file) const;

    // ---- all of the project's extensions (project_list.cpp, docs/EXTENDING_EDITOR.md, "The list, and two for one")
    struct Listed {
        std::string id, path, title;  // "windows/course", "tools/windows/course.js"
        std::string state;            // "on", "off", "failed", "untrusted", "needsAllow", "replaced"
        std::string problem;          // of "failed"
        SourceKind kind = SourceKind::Window;
        std::vector<std::string> targets, rights;  // what it is for, and what its file asks to do
    };
    // Two files for one thing. `group` and `key` are those of factoria.json editor.chosenExtensions.
    struct Conflict {
        std::string group, key, used;
        std::vector<std::string> names;   // the files, by name
        bool chosen = false;              // `used` is what factoria.json names
        std::vector<std::string> places;  // of actions: where these files are offered at once
    };
    std::vector<Listed> listed() const;
    std::vector<Conflict> conflicts() const;  // among the files that are on
    bool verified() const;                    // the project is known to be trusted
    // Another one when what listed() or conflicts() says may have changed: the files, on and off, the choices, a
    // failure, the trust, an Allow or the language.
    std::uint64_t list_revision() const;
    // Both, for a panel that asks at every build: made again only when list_revision() moves.
    struct Overview {
        std::vector<Listed> files;
        std::vector<Conflict> conflicts;
    };
    const Overview& overview();
    // The endings two or more of the file editors that are on open, each with their names, kept until a file, on and
    // off or a choice changes.
    const std::map<std::string, std::vector<std::string>, std::less<>>& contested_endings();
    // What this person turned off, kept in the editor's settings, not in the project.
    bool off(std::string_view id) const;
    toolui::Text set_off(const std::string& id, bool off);  // why not, empty: done
    // The one rule of every door that turns on again what the person turned off (set_off, "show the control",
    // "all drawings"): an agent needs writeAnywhere. "": whoever acts now may.
    toolui::Text why_not_turn_on() const;
    // Writes the choice to factoria.json; false: it was not (and a message says why).
    bool choose(const std::string& group, const std::string& key, const std::string& name);
    void reload_file(const std::string& id);    // read again and run from the start
    void open_source(const std::string& path);  // in the person's text editor; an agent gets nothing opened

    // Tests: whether no file is being looked at and no window has a message to run; and a window's runtime (or null).
    bool idle() const;
    const WindowRuntime* runtime(std::string_view id) const;
    void look_again();  // the trust changed, or tests with the watcher off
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
        SourceKind kind = SourceKind::Window;
        std::shared_ptr<const ExtensionHead> extension;  // of a control or an action
        std::shared_ptr<const EditorHead> editor;        // of a file editor
    };
    // What one look at the project's files found.
    struct Found {
        std::vector<File> windows, extensions;      // the ids of the latter are "inspector/<name>", "actions/<name>"
        std::vector<File> editors;                  // "editors/<name>"
        std::map<std::string, std::string> chosen;  // factoria.json editor.chosenExtensions: "group/key" -> file name
    };
    // The actions offered in one place, worked out when what `key` stands for changed.
    struct Offered {
        std::uint64_t key = 0;
        std::vector<std::string> ids;
        std::map<std::string, std::vector<std::string>> rivals;  // by id: the names of others with its title, to choose
    };
    // One control as it is shown: a file for one component (or a field of it). It keeps its runtime while the selection
    // moves between entities that have the component.
    struct ControlState {
        std::string component, target;        // the block, and the text of `for` it answers
        bool script = false;                  // `target` is a script's: ctx.values are its properties
        std::string field;                    // the one field or property it is for, "": all
        std::string previewKey;               // of the edit ctx.preview keeps open, "": none
        std::string wroteKey;                 // of its last write
        std::shared_ptr<const Json> context;  // the last one sent
        std::shared_ptr<const Json> schema;
        std::string of;                // InspectorModel::target() the context is of
        std::vector<std::string> ids;  // of the entities the context is of
        std::uint64_t sent = 0;        // "seq" of `context`
        std::uint64_t since = 0;       // of the first context of this selection: an older tree or write is of another
        std::uint64_t signature = 0;   // of what `context` was built from
        bool resend = false;           // the next build sends the context even if nothing moved
        double pendingSince = -1.0;    // since no tree answers this selection
        double usedAt = 0.0;           // Editor::time_ when the Inspector last declared it
        std::shared_ptr<const Json> shown;  // the last tree made for a selection of this component
        std::uint64_t shownRevision = 0, shownContext = 0;
        std::uint64_t cancelled = 0;  // a step the person cancelled: what it still asks to write is not written
        bool agentPreview = false;    // an agent opened `previewKey`
        bool previewOver = false;     // the drag that previewed ended: with no write after it, the preview goes
        // The selection before this one, while its tree may still be on screen: what was typed there is committed when
        // the press on another entity takes the keyboard away, and is of these.
        struct Before {
            std::vector<std::string> ids;
            std::shared_ptr<const Json> context;
            std::string scene;
            std::uint64_t since = 0;
        } before;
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
    // A panel of a window, or one running control or action (kind).
    struct Window {
        std::string id, panel, path;
        SourceKind kind = SourceKind::Window;
        std::string file;  // the File::id its allowance is kept by
        std::unique_ptr<ControlState> control;
        std::shared_ptr<const Json> sceneContext;  // of a scene file: what it was told last
        std::shared_ptr<const std::string> text;   // null: the file is not there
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
        double ranAt = 0.0;                             // of an action: when it was last run
        std::uint64_t logged = 0;                       // the revision whose mistakes were written to the log
        std::uint64_t generation = 0;                   // of its runtimes
        std::map<std::string, std::uint64_t> gestures;  // path -> the Undo step of the edit that is going on
        Json title;                                     // the one the panel is registered with
        std::unique_ptr<FileTab> tab;                   // of a file editor: the file it holds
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
    void take(Found found);
    // Gives `w` what the file holds now; true: its text or what it imports is another.
    bool apply(Window& w, File& f);
    void take_extensions(std::vector<File> files);
    // project_file_editors.cpp
    void take_editors(std::vector<File> files);
    void register_editor_kinds();  // the files of each editor in the table of kinds
    void remove_editor_kinds();
    void show_editor(const std::string& name);  // the panel of its tabs
    Window& tab_window(const std::string& name, const std::string& file);
    Window* window_of_tab(std::string_view name, std::string_view file);
    const Window* focused_tab() const;
    Window* focused_tab();
    void tabs_frame();
    void take_tab_jobs(Window& w);
    void declare_file(const std::string& name, const std::string& file);
    void declare_strips(Window& w);
    void declare_fields(Window& w);
    // One change of the person or of the editor to the document; the script is told. Returns why it was refused.
    std::string change_document(Window& w, const Json& ops, std::uint64_t step, const std::string& gesture);
    void send_document(Window& w, const DocumentOps* ops);                        // null: the document anew
    CommandResult edit_command(Window& w, std::uint64_t step, const Json& args);  // ctx.edit and ctx.replace
    std::shared_ptr<const WindowDocument> snapshot(const FileTab& tab) const;
    bool save(Window& w, bool force, bool wait);
    void finish_save(Window& w, DocumentSaved done);
    void undo_tab(Window& w, bool redo);
    std::string may_write(const Actor& by, const std::string& path);
    void close_tab(const std::string& id);
    void note_unsaved();
    void reload(Window& w, const std::optional<Actor>& by);    // its runtime, with what it has now
    std::shared_ptr<const Cause> load_cause(const Window& w);  // what a load is run with
    // project_controls.cpp
    // The control files that answer a component of the selection, by the text of `for`, each list sorted by name.
    using Candidates = std::map<std::string, std::vector<const File*>>;
    using DrawField = std::function<void(std::string_view name)>;  // the default drawer of a field or a property
    Candidates controls_of(ControlSurface& surface, InspectorBlock& block) const;
    bool plain(const std::string& component) const;
    void controls_frame();
    CommandResult control_command(Window& w, std::uint64_t step, std::size_t actor, const Json& args);
    // What the person did in the tree of a control; false: it is not for the code.
    bool control_event(Window& w, const std::string& path, const std::string& event);
    void end_control_gesture(Window& w);  // its code is gone: a preview goes back, what it wrote stays
    // True: its tree stands in the place of what it covers.
    bool control_declare(ControlSurface& surface, InspectorBlock& block, Window& w, const DrawField& field);
    void control_context(ControlSurface& surface, InspectorBlock& block, Window& w);
    Window& control_for(const std::string& component, const std::string& target, bool script,
                        const std::vector<const File*>& files);
    // project_list.cpp
    // The file among `names` (sorted) that answers `key`: the one factoria.json names, or the first.
    std::string winner(std::string_view group, std::string_view key, const std::vector<std::string>& names) const;
    bool choice_made(std::string_view group, std::string_view key, const std::vector<std::string>& names) const;
    // In the place where it is seen: which is used and a "Use <name>" button for each other, while none is chosen.
    void declare_choice(const std::string& group, const std::string& key, const std::vector<std::string>& names,
                        const toolui::Text& says);
    static std::string title_key(const File& file);  // what two actions or two drawings may not share
    bool usable(const File& file) const;             // it loads, and it is not turned off
    // The names of the usable scene files, actions or editors that answer `key` (a title, an ending).
    std::vector<std::string> claimants(std::string_view group, std::string_view key) const;
    void reconcile();  // what was turned off, asked to reload or chosen: at the start of a frame
    // project_actions.cpp
    const std::vector<std::string>& offered(std::string_view where, const ActionTarget& target);
    std::string action_title(const Window& w) const;
    void actions_frame();
    void add_missing_from_layout();
    Window& window(const std::string& id);
    void show(Window& w);  // its panel is registered, or says what it says now
    void declare(const std::string& id);
    void start(Window& w);
    void close(Window& w);
    void log_mistakes(Window& w);
    std::uint64_t revision() const;  // another one when a file of the project may have changed; never 0
    // Its file changed, and it asks for more than an agent gets.
    bool needs_allow(const Window& w) const;
    void allow(Window& w);  // the person's press on the bar
    void declare_allow(Window& w);
    std::optional<Actor> acting() const;  // the agent whose press is being fed
    WindowSource source(Window& w);       // a new load, noted in w.loaded
    std::shared_ptr<const Cause> cause(const Window& w, std::uint64_t step, const std::optional<Actor>& by);

    friend class ProjectScene;  // the files of tools/scene, run here and shown by project_scene.cpp
    std::unique_ptr<ProjectScene> scene_;
    Editor& editor_;
    std::shared_ptr<Gate> gate_;
    BackgroundJob<Found> job_;
    bool scanning_ = false;
    std::uint64_t seen_ = kNever;  // revision() at the last scan
    double lookedAt_ = 0.0;
    std::uint64_t filesSeen_ = 0;  // of files_due()
    std::string verifiedFor_;      // trustVerifiedDir_ as it was last looked at
    std::vector<Actor> actors_;    // the runs that pressed
    std::map<std::string, Window, std::less<>> windows_;
    std::map<std::string, File, std::less<>> extensions_;  // by File::id
    std::map<std::string, File, std::less<>> editors_;     // by File::id
    std::vector<std::string> kinds_;                       // the ids of the kinds of file added
    std::string kindsKey_;                                 // of what they say
    std::uint64_t tabIds_ = 0;
    std::map<std::string, std::string> kindProblems_;          // of an editor whose ending is taken, by File::id
    std::map<std::string, std::vector<std::string>> claimed_;  // the endings each editor opens, by File::id
    std::vector<std::pair<std::string, std::string>> reopen_;  // {tab, editor}: another editor was chosen for it
    std::vector<std::string> closing_;                         // tabs that go at the next frame
    std::string askClose_;                                     // the tab whose close is being asked, "": none
    std::set<std::string, std::less<>> unsaved_;               // the files with changes
    std::uint64_t unsavedRevision_ = 1;
    std::map<std::string, std::string> chosen_;  // editor.chosenExtensions, "group/key" -> name
    bool reconcile_ = false;
    std::vector<std::string> reload_;                      // the ids of Listed to run again
    std::map<std::string, Offered, std::less<>> offered_;  // by `where`
    std::set<std::string> ask_;                            // actions that ran and ask for more than an agent gets
    std::uint64_t extensionsRevision_ = 0;                 // another one when a control or an action changed
    Overview overview_;
    std::optional<std::uint64_t> overviewAt_;  // the list_revision() of overview_
    std::map<std::string, std::vector<std::string>, std::less<>> contested_;
    std::optional<std::uint64_t> contestedAt_;  // the extensionsRevision_ of contested_
    std::uint64_t contexts_ = 0;                // the last "seq" given
    std::uint64_t steps_ = 0;                   // the last Undo step given
    std::uint64_t loads_ = 0;                   // the last WindowSource::load given
    struct Naming {
        bool open = false;
        std::string name, error;
    } naming_;              // of "New window..."
    std::string openSoon_;  // the panel to open once it is registered
};

}  // namespace fa::editor
