// The editor's interface for agents (docs/editor/EDITOR_AGENT_INTERFACE.md): what is on screen as one list (the nodes of the
// toolkit, and the handles a panel's canvas records, role "legacy") and the editor.ui.* commands that use it.
// What they press and type goes in as input events, the same road as a person's. A command that needs frames answers
// later: the editor calls AgentUi::step() after each frame it builds.
#pragma once

#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {
class Ui;
}

namespace fa::editor {

class Editor;

// A named place a panel recorded in the last frame: something its canvas draws. Pixels of the framebuffer.
struct PanelWidget {
    std::string panel;  // the shell's panel id ("inspector"), or the window's title
    Rect rect;
    std::uint32_t item = 0;    // which one of the panel's it is, 0 when the host does not number them
    std::uint32_t window = 0;  // the same for places that may lie on one another
    bool enabled = true;
    bool shown = false;  // its centre can be clicked: not scrolled out of its window
    std::uint64_t frame = 0;
    bool takesText = false;  // text or a number can be typed into it: editor.ui.type touches nothing else
    bool ownRect = false;    // the rectangle is its item's own, not one drawn inside another
    bool replaces = false;   // pressed now it writes over a file, as the person set it up: theirs alone while so
};

// Cancel ends a press without clicking what is under it.
enum class AgentPointer : std::uint8_t { Move, Down, Up, Cancel };
enum class AgentKey : std::uint8_t { Enter, Backspace, SelectAll };

// What the interface needs from the window it works on. The editor implements it; a test can do it with a toolkit
// window alone.
class AgentHost {
public:
    virtual ~AgentHost() = default;
    virtual toolui::Ui* window_ui() = 0;      // the toolkit's tree of the last build, null before there is one
    virtual std::uint64_t frame() const = 0;  // counts the builds
    // What the panels recorded, by name, and the legacy names that are nodes of the toolkit (name -> node id).
    virtual const std::map<std::string, PanelWidget>& panel_widgets() const = 0;
    virtual const std::map<std::string, std::string>& node_aliases() const = 0;
    virtual bool secret_widget(const PanelWidget& widget) const = 0;
    virtual std::vector<Rect> secret_rects() const = 0;  // to paint over in a picture
    // Pressed now, the node writes over a file as the person set it up: theirs alone while so.
    virtual bool node_replaces(std::string_view /*nodeId*/) const { return false; }
    // The panels' side of the screen, which the toolkit knows nothing of.
    virtual std::string modal() const = 0;  // the title of a panel's dialog that waits for an answer, "" for none
    virtual bool in_modal(const PanelWidget& widget) const = 0;
    virtual std::string panel_window_at(Vec2 at) const = 0;  // the panel's window over a point of the toolkit, ""
    virtual std::string covering(const PanelWidget& widget, Vec2 at) const = 0;  // what covers it there, ""
    virtual void scroll_to(const std::string& name) = 0;  // the next builds scroll it into view; "" stops
    // After the pointer moved to `widget` and a frame was built: something else of the panels that is under it there
    // and would take the press, "" for nothing.
    virtual std::string other_under(const PanelWidget&) const { return {}; }
    // Folder locks: the run (chat) of the call being made now ("" outside one), and why `run` may not write `file` (""
    // for `file`: anything in the project) while another run holds a folder. "" when it may.
    virtual std::string calling_run() const { return {}; }
    // Runs `work` held to who asked for a press, for what an item does at once when it is given a value.
    virtual void held(const CapabilitySet& caps, const std::string& /*run*/, const std::function<void()>& work) {
        const CommandCapabilityScope scope(caps);
        work();
    }
    virtual std::string locked_for(const std::string& /*run*/, const std::string& /*file*/) const { return {}; }
    virtual bool has_keyboard(const PanelWidget& widget) const = 0;
    // What a panel's text field holds while it has the keyboard: the only time the panel tells. Nothing otherwise, and
    // nothing of a password field.
    virtual std::optional<std::string> keyboard_text(const PanelWidget& widget) const = 0;
    // Input, as the window's own events.
    virtual void pointer(AgentPointer type, Vec2 at, bool secondary) = 0;
    // Held: the key with which a click types into a slider or a dragged number (Ctrl; Command on a Mac).
    virtual void type_modifier(bool /*on*/) {}
    virtual void key(AgentKey key) = 0;
    virtual void character(char32_t codepoint) = 0;
    virtual bool input_drained() const = 0;  // everything sent has been taken
    // Pictures.
    virtual std::optional<Rect> panel_rect(const std::string& panel) const = 0;  // of a panel in sight
    virtual std::vector<std::string> panel_ids() const = 0;
    virtual float scale() const = 0;  // framebuffer pixels per logical unit
    virtual void prepare_capture() = 0;
    virtual bool capture(Image& out) = 0;  // the frame just drawn
};

// Who may use a control, by the name a panel records it by, or a node's id (agent_ui_person.cpp).
struct AgentAccess {
    bool classified = false;             // some rule covers the name
    const char* person = nullptr;        // why it is the person's alone; null: an agent's too
    Capability need = Capability::Read;  // a capability the caller needs for it beyond those of the command
};
// A name no rule covers is the person's.
AgentAccess agent_access(std::string_view name);
// The table's patterns for what is the person's (a test holds them to the names the panels record).
std::vector<std::string_view> agent_person_patterns();
// For a node of the toolkit or an item of one: `alias` is the older name it answers to ("" without), `pressable` a button,
// menu item or link (those are the person's unless a rule says otherwise; fields, rows, tabs and the like are not) and
// `danger` the look of what destroys.
AgentAccess agent_node_access(std::string_view id, std::string_view alias, bool pressable, bool danger);

class AgentUi {
public:
    using Reply = std::function<void(CommandResult)>;
    explicit AgentUi(AgentHost& host);
    ~AgentUi();

    // Around a registry call of a caller that can wait for frames: accept(true), call, accept(false), then launch() when
    // pending(). A command called any other way is refused with "unavailable".
    void accept(bool on);
    bool pending() const;
    // `cancelled` (may be empty) turns true when the caller gave the call up (Stop): nothing more of it is fed.
    void launch(Reply reply, double now, std::function<bool()> cancelled = {});
    void reap();  // answers the calls given up, without waiting for a frame
    // While a press, type or set is being fed: what its caller may do. The panels are built under it, so a command a
    // click runs is held to the caller's set.
    std::optional<CapabilitySet> acting_capabilities() const;
    // The run (chat) whose press that is; "" for a caller without one, or when nothing is being fed.
    std::string acting_run() const;
    // The handler of every editor.ui command.
    Json invoke(const std::string& command, const Json& args);

    void step(double now);                        // after each build (and its picture)
    bool listening() const;                       // the panels record what they draw
    bool wants_frame() const;                     // something is under way: draw the next one
    std::optional<double> next_deadline() const;  // seconds on step()'s clock: a wait gives up then
    void abort(const std::string& why);           // answers everything that waits

private:
    struct Job;
    struct Target;
    std::optional<Target> resolve(const std::string& id) const;
    Json list(const Json& args, const CapabilitySet& caps) const;
    bool advance(Job& job, double now);  // true: it answered
    bool advance_action(Job& job);
    bool advance_wait(Job& job, double now);
    bool advance_screenshot(Job& job);
    std::optional<bool> aim(Job& job, Vec2& at, const Target& target);
    // Why the caller may not use it now ("" when it may). The code of the refusal goes into `code`.
    std::string refusal(const Job& job, const AgentAccess& access, std::string& code) const;
    AgentAccess access_of(const Target& target, const std::string& id) const;
    bool allowed_under(Job& job, const Target& target);  // what the press would land on
    bool locked(Job& job);                               // another run holds a folder: answered
    bool type_step(Job& job, const Target* target);
    void release(Job& job);  // the button of the pointer goes up if this call left it down
    Json dialog() const;
    void finish(Job& job, Json result);
    void fail(Job& job, const std::string& code, const std::string& message, const std::string& hint);

    AgentHost& host_;
    bool accepting_ = false;
    std::unique_ptr<Job> pending_;
    std::deque<std::unique_ptr<Job>> actions_;  // press, type, set: one at a time, in order
    std::vector<std::unique_ptr<Job>> others_;  // list, wait, screenshot
};

// Registers editor.ui.list, press, type, set, wait and screenshot, and editor.extensions, with their capabilities.
// `ui` and `editor` null: they are described but refuse to run (there is no window).
void register_agent_ui_commands(CommandRegistry& registry, AgentUi* ui, Editor* editor = nullptr);
// editor.extensions (project_list.cpp).
void register_editor_extensions_command(CommandRegistry& registry, Editor* editor);

}  // namespace fa::editor
