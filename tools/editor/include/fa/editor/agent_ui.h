// The editor's interface for agents (docs/editor/AGENT_INTERFACE.md): what is on screen as one list (the nodes of the
// toolkit, and what the panels still drawn with ImGui record, role "legacy") and the editor.ui.* commands that use it.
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

#include "fa/core/command.h"
#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {
class Ui;
}

namespace fa::editor {

// A widget of a panel still drawn with ImGui, as the panel recorded it in the last frame. Pixels of the framebuffer.
struct PanelWidget {
    std::string panel;  // the shell's panel id ("inspector"), or the window's title
    Rect rect;
    std::uint32_t item = 0;    // ImGuiID, 0 when the widget has none
    std::uint32_t window = 0;  // ImGuiID of its root window
    bool enabled = true;
    bool shown = false;  // its centre can be clicked: not scrolled out of its window
    std::uint64_t frame = 0;
};

enum class AgentPointer : std::uint8_t { Move, Down, Up };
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
    // The panels' side of the screen, which the toolkit knows nothing of.
    virtual std::string modal() const = 0;  // the title of a panel's dialog that waits for an answer, "" for none
    virtual bool in_modal(const PanelWidget& widget) const = 0;
    virtual std::string panel_window_at(Vec2 at) const = 0;  // the panel's window over a point of the toolkit, ""
    virtual std::string covering(const PanelWidget& widget, Vec2 at) const = 0;  // what covers it there, ""
    virtual void scroll_to(const std::string& name) = 0;  // the next builds scroll it into view; "" stops
    virtual bool has_keyboard(const PanelWidget& widget) const = 0;
    // What a panel's text field holds while it has the keyboard: the only time the panel tells. Nothing otherwise, and
    // nothing of a password field.
    virtual std::optional<std::string> keyboard_text(const PanelWidget& widget) const = 0;
    // Input, as the window's own events.
    virtual void pointer(AgentPointer type, Vec2 at, bool secondary) = 0;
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

// Why a press on this widget (a name a panel records, or a node's id) is the person's alone; null when it is not.
const char* agent_needs_person(std::string_view name);
// The same table for tests: every pattern of it (a trailing '*' stands for any rest).
std::vector<std::string> agent_needs_person_patterns();

class AgentUi {
public:
    using Reply = std::function<void(CommandResult)>;
    explicit AgentUi(AgentHost& host);
    ~AgentUi();

    // Around a registry call of a caller that can wait for frames: accept(true), call, accept(false), then launch() when
    // pending(). A command called any other way is refused with "unavailable".
    void accept(bool on);
    bool pending() const;
    void launch(Reply reply, double now);
    // The handler of every editor.ui command.
    Json invoke(const std::string& command, const Json& args);

    void step(double now);                          // after each build (and its picture)
    bool listening() const;                         // the panels record what they draw
    bool wants_frame() const;                       // something is under way: draw the next one
    std::optional<double> next_deadline() const;    // seconds on step()'s clock: a wait gives up then
    void abort(const std::string& why);             // answers everything that waits

private:
    struct Job;
    struct Target;
    std::optional<Target> resolve(const std::string& id) const;
    Json list(const Json& args) const;
    bool advance(Job& job, double now);  // true: it answered
    bool advance_action(Job& job);
    bool advance_wait(Job& job, double now);
    bool advance_screenshot(Job& job);
    std::optional<bool> aim(Job& job, Vec2& at, const Target& target);
    Json dialog() const;
    void finish(Job& job, Json result);
    void fail(Job& job, const std::string& code, const std::string& message, const std::string& hint);

    AgentHost& host_;
    bool accepting_ = false;
    std::unique_ptr<Job> pending_;
    std::deque<std::unique_ptr<Job>> actions_;  // press, type, set: one at a time, in order
    std::vector<std::unique_ptr<Job>> others_;  // list, wait, screenshot
};

// Registers editor.ui.list, press, type, set, wait and screenshot with their capabilities. `ui` null: they are
// described but refuse to run (there is no window).
void register_agent_ui_commands(CommandRegistry& registry, AgentUi* ui);

}  // namespace fa::editor
