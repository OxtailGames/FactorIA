// The editor's side of editor.ui.* (fa/editor/agent_ui.h): what the panels draw on their canvases while somebody asks,
// the panels' geometry, and the input events, which go the road of a person's (Editor::on_event).
#include <sokol_app.h>

#include <chrono>
#include <utility>

#include "editor_internal.h"
#include "fa/editor/agent_ui.h"
#include "modeler_jobs.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

double seconds_now() {
    return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

}  // namespace

struct Editor::AgentSide final : AgentHost {
    explicit AgentSide(Editor& editor) : ed(editor), jobs(*this) {}

    Editor& ed;
    std::map<std::string, PanelWidget> widgets;
    std::map<std::string, std::string> aliases;
    std::map<std::string, std::uint64_t, std::less<>> replacing;  // node ids that write over a file, by the build
    std::string scrollTo;
    AgentUi jobs;  // last: it answers nothing while it goes

    toolui::Ui* window_ui() override { return ed.shell_ ? &ed.shell_->ui() : nullptr; }
    std::uint64_t frame() const override { return ed.uiFrame_; }
    const std::map<std::string, PanelWidget>& panel_widgets() const override { return widgets; }
    const std::map<std::string, std::string>& node_aliases() const override { return aliases; }

    // What a panel records here is a rectangle its canvas draws: no widget of its own, so none holds a secret, has the
    // keyboard or lies in a dialog. Dialogs, menus and secret fields are the toolkit's, which answers for them itself.
    bool secret_widget(const PanelWidget&) const override { return false; }
    std::vector<Rect> secret_rects() const override { return {}; }
    std::string modal() const override { return {}; }
    bool in_modal(const PanelWidget&) const override { return false; }
    std::string panel_window_at(Vec2) const override { return {}; }
    std::string covering(const PanelWidget&, Vec2) const override { return {}; }
    bool node_replaces(std::string_view node) const override {
        const auto it = replacing.find(node);
        return it != replacing.end() && it->second == ed.uiFrame_;
    }
    void scroll_to(const std::string& name) override { scrollTo = name; }
    std::string calling_run() const override { return ed.queue_.current_tag(); }
    void held(const CapabilitySet& caps, const std::string& run, const std::function<void()>& work) override {
        ed.agent_held(caps, run, work);
    }
    std::string locked_for(const std::string& run, const std::string& file) const override {
        std::optional<FolderLockHit> hit;
        if (file.empty()) {
            hit = ed.aiLocks_.held_by_other(run);
        } else {
            const std::string folder = lock_folder_of(project_relative(file, ed.projectDir_));
            const std::string holder = ed.aiLocks_.holder(folder);
            if (!holder.empty() && holder != run) hit = FolderLockHit{folder, holder};
        }
        if (!hit) return {};
        const AiChat* chat = ed.chat_.find(hit->holder);
        return folder_lock_message(chat ? chat->title : std::string(), hit->folder, "editor.ui");
    }
    bool has_keyboard(const PanelWidget&) const override { return false; }
    std::optional<std::string> keyboard_text(const PanelWidget&) const override { return std::nullopt; }

    void pointer(AgentPointer type, Vec2 at, bool secondary) override {
        if (type == AgentPointer::Cancel) {
            ed.sceneInput_.abandon();
            ed.inject_mouse(SAPP_EVENTTYPE_TOUCHES_CANCELLED, Vec2{at.x / ed.dpi_, at.y / ed.dpi_}, 0);
            return;
        }
        const sapp_event_type event = type == AgentPointer::Move   ? SAPP_EVENTTYPE_MOUSE_MOVE
                                      : type == AgentPointer::Down ? SAPP_EVENTTYPE_MOUSE_DOWN
                                                                   : SAPP_EVENTTYPE_MOUSE_UP;
        ed.inject_mouse(event, Vec2{at.x / ed.dpi_, at.y / ed.dpi_}, secondary ? 1 : 0);
    }
    void type_modifier(bool on) override {
        // On the events that follow: each says what is held.
        ed.atMods_ = !on ? 0u : menu::kApple ? std::uint32_t(SAPP_MODIFIER_SUPER) : std::uint32_t(SAPP_MODIFIER_CTRL);
    }
    void key(AgentKey which) override {
        const std::uint32_t held = ed.atMods_;
        const int code = which == AgentKey::Enter       ? SAPP_KEYCODE_ENTER
                         : which == AgentKey::Backspace ? SAPP_KEYCODE_BACKSPACE
                                                        : SAPP_KEYCODE_A;
        ed.atMods_ = which != AgentKey::SelectAll ? 0u
                     : menu::kApple               ? std::uint32_t(SAPP_MODIFIER_SUPER)
                                                  : std::uint32_t(SAPP_MODIFIER_CTRL);
        ed.inject_key(SAPP_EVENTTYPE_KEY_DOWN, code);
        ed.inject_key(SAPP_EVENTTYPE_KEY_UP, code);
        ed.atMods_ = held;
    }
    void character(char32_t c) override { ed.inject_char(unsigned(c)); }
    bool input_drained() const override { return !ed.sceneInput_.pending(); }

    std::optional<Rect> panel_rect(const std::string& panel) const override {
        if (!ed.shell_) return std::nullopt;
        if (std::optional<Rect> rect = ed.shell_->panel_rect(panel)) {
            const float s = ed.dpi_;
            return Rect{rect->x * s, rect->y * s, rect->w * s, rect->h * s};
        }
        // A part of the frame that is no panel of the dock ("toolbar").
        if (const toolui::Node* node = ed.shell_->ui().find("editor/" + panel); node && node->visible())
            return node->rect;
        return std::nullopt;
    }
    std::vector<std::string> panel_ids() const override {
        std::vector<std::string> out;
        for (const ShellPanel& p : shell_panels())
            if (ed.shell_ && ed.shell_->shown(p.id)) out.emplace_back(p.id);
        if (ed.shell_)
            for (const toolui::PanelDef& def : ed.shell_->panels().all())  // those a project makes
                if ((def.id.starts_with("window.") || def.id.starts_with("project.") || def.id.starts_with("edit.")) &&
                    ed.shell_->shown(def.id))
                    out.push_back(def.id);
        return out;
    }
    float scale() const override { return ed.dpi_; }
    void prepare_capture() override {
        if (!ed.autotest_) ui::allow_backbuffer_readback();
    }
    bool capture(Image& img) override { return ed.capture_window(img); }

    // `node`: the toolkit node whose canvas draws it, which says which panel it is in.
    void record(const std::string& name, Vec2 min, Vec2 max, bool enabled, bool shown, std::string_view node) {
        PanelWidget& out = widgets[name];
        out = {};
        for (const ShellPanel& p : shell_panels())
            if (node.find("/panel/" + std::string(p.id) + "/") != std::string_view::npos) out.panel = p.id;
        const float s = ed.dpi_;
        out.rect = {min.x * s, min.y * s, (max.x - min.x) * s, (max.y - min.y) * s};
        out.window = std::uint32_t(std::hash<std::string>{}(out.panel));  // which others may lie on it
        out.enabled = enabled;
        out.shown = shown;
        out.frame = ed.uiFrame_;
    }
};

void Editor::agent_install() {
    if (!agent_) agent_ = std::make_shared<AgentSide>(*this);
    register_agent_ui_commands(engine_->commands(), &agent_->jobs, this);
}

bool Editor::agent_listening() const { return agent_ && agent_->jobs.listening(); }

bool Editor::agent_wants_scroll(const std::string& name) const { return agent_ && agent_->scrollTo == name; }

void Editor::agent_replaces(const std::string& alias, bool replaces) {
    if (!replaces || !agent_listening()) return;
    if (const auto it = agent_->aliases.find(alias); it != agent_->aliases.end())
        agent_->replacing[it->second] = uiFrame_;
}

void Editor::agent_record(const std::string& name, Vec2 min, Vec2 max, bool enabled, bool shown,
                          std::string_view node) {
    if (agent_listening()) agent_->record(name, min, max, enabled, shown, node);
}

std::optional<CapabilitySet> Editor::agent_acting() const {
    return agent_ ? agent_->jobs.acting_capabilities() : std::nullopt;
}

// While an agent's press is being fed, what the panels run is held to that agent's capabilities, and what they write is its
// run's: a command is held to the folder locks and noted like one the run sent, and so are the files a panel writes itself
// and an edit of the open scene, so Revert of that chat takes them back and another chat's leaves them. A caller without a
// chat (a script, an outside client) has no run to note them for. A command that would go to a thread runs here.
void Editor::agent_build_ui() {
    const std::optional<CapabilitySet> caps = agent_acting();
    if (!caps) {
        build_ui(sapp_width(), sapp_height());
        return;
    }
    agent_held(*caps, agent_->jobs.acting_run(), [this] { build_ui(sapp_width(), sapp_height()); });
}

void Editor::agent_held(const CapabilitySet& caps, const std::string& run, const std::function<void()>& work) {
    const CommandCapabilityScope held(caps);
    const FileCommandsHere here;  // on a thread of its own a command would be held by none of this
    // Who is acting, for what is run later for this press (a window of the project).
    struct Acting {
        Editor& editor;
        std::optional<CapabilitySet> caps;
        std::string run;
        ~Acting() {
            editor.heldCaps_ = caps;
            editor.heldRun_ = std::move(run);
        }
    } before{*this, std::exchange(heldCaps_, caps), std::exchange(heldRun_, run)};
    if (!ai_run_of(run)) {
        work();
        return;
    }
    CommandWatch watch;
    watch.before = [this, &run](std::string_view name, const Json& args) {
        return ai_folder_lock_check(run, std::string(name), args);
    };
    watch.after = [this, &run](std::string_view name, const Json& args, const CommandResult& result) {
        ai_note_command(run, std::string(name), args, result);
    };
    std::vector<std::filesystem::path> written;
    const std::uint64_t edits = sceneEdits_;
    {
        const CommandWatchScope watched(watch);
        const fs::WriteLog log(written);
        work();
    }
    aiSceneEdits_ += sceneEdits_ - edits;
    AiRun* r = ai_run_of(run);
    if (!r) return;
    std::vector<std::string> files;
    for (const std::filesystem::path& p : written) {
        std::string name = fs::path_to_utf8(p);
        // The form Windows takes a long path in (fs::os_path) is not the one the project's folder is written in.
        if (name.starts_with("//?/") || name.starts_with("\\\\?\\")) name.erase(0, 4);
        std::string rel = project_relative(name, projectDir_);
        // .factoria holds the editor's own state: no checkpoint takes it, and no run owns it.
        if (!rel.empty() && !rel.starts_with("..") && !rel.starts_with(".factoria/")) files.push_back(std::move(rel));
    }
    if (sceneEdits_ != edits) {
        r->sceneEdited = true;
        if (std::string rel = project_relative(command_scene_path(), projectDir_); !rel.empty())
            files.push_back(std::move(rel));
    }
    ai_note_files(run, files);
}

void Editor::agent_reap() {
    if (agent_) agent_->jobs.reap();
}

void Editor::agent_record_node(const std::string& name, const std::string& nodeId) {
    if (agent_listening()) agent_->aliases[name] = nodeId;
}

// An editor.ui.* call from the queue: what it answers comes after later frames, so the queue's promise is kept.
std::optional<CommandResult> Editor::agent_run(const std::string& name, const Json& args) {
    const std::shared_ptr<std::atomic<bool>> abandoned = queue_.current_abandoned();
    agent_->jobs.accept(true);
    CommandResult r = engine_->commands().call(name, args);
    agent_->jobs.accept(false);
    if (!r.ok || !agent_->jobs.pending()) return r;
    agent_->jobs.launch(
        [promise = queue_.take_current()](CommandResult result) { promise->set_value(std::move(result)); },
        seconds_now(), [abandoned] { return abandoned && abandoned->load(); });
    return std::nullopt;
}

// After the window's frame was committed (its picture can be read back): the calls in flight move on a step.
void Editor::agent_after_frame() {
    if (!agent_) return;
    if (!agent_->jobs.listening()) {
        agent_->widgets.clear();
        agent_->aliases.clear();
        agent_->replacing.clear();
        agent_->scrollTo.clear();
        return;
    }
    const double now = seconds_now();
    agent_->jobs.step(now);
    if (agent_->jobs.wants_frame())
        wake_in(0.0, "agent");
    else if (const std::optional<double> deadline = agent_->jobs.next_deadline())
        wake_in(std::max(0.0, *deadline - now), "agent");
    else
        cancel_wake("agent");
}

void Editor::agent_abort(const std::string& why) {
    if (agent_) agent_->jobs.abort(why);
}

}  // namespace fa::editor
