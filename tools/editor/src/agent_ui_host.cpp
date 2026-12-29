// The editor's side of editor.ui.* (fa/editor/agent_ui.h): what the panels' widgets are while somebody asks, the
// windows' geometry, and the input events, which go the road of a person's (Editor::on_event).
#include <imgui.h>
#include <imgui_internal.h>
#include <sokol_app.h>

#include <chrono>
#include <utility>

#include "editor_internal.h"
#include "fa/editor/agent_ui.h"
#include "modeler_jobs.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

// The window's name as a person would say it: without what follows "##".
std::string window_label(const ImGuiWindow* window) {
    std::string name(window->Name);
    if (const std::size_t at = name.find("##"); at != std::string::npos) name.resize(at);
    return name.empty() ? std::string("a popup") : name;
}

bool inside(const ImGuiWindow* window, ImGuiID id) {
    for (; window; window = window->ParentWindow)
        if (window->ID == id) return true;
    return false;
}

double seconds_now() {
    return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

}  // namespace

struct Editor::AgentSide final : AgentHost {
    explicit AgentSide(Editor& editor) : ed(editor), jobs(*this) {}

    Editor& ed;
    std::map<std::string, PanelWidget> widgets;
    std::map<std::string, std::string> aliases;
    struct Secret {
        std::uint32_t item = 0;
        Rect rect;
        std::uint64_t frame = 0;
    };
    std::vector<Secret> secrets;
    std::string scrollTo;
    std::string lastRecorded;
    AgentUi jobs;  // last: it answers nothing while it goes

    toolui::Ui* window_ui() override { return ed.shell_ ? &ed.shell_->ui() : nullptr; }
    std::uint64_t frame() const override { return ed.uiFrame_; }
    const std::map<std::string, PanelWidget>& panel_widgets() const override { return widgets; }
    const std::map<std::string, std::string>& node_aliases() const override { return aliases; }

    bool secret_widget(const PanelWidget& widget) const override {
        return std::any_of(secrets.begin(), secrets.end(),
                           [&](const Secret& s) { return s.frame == ed.uiFrame_ && s.item == widget.item; });
    }
    std::vector<Rect> secret_rects() const override {
        std::vector<Rect> out;
        for (const Secret& s : secrets)
            if (s.frame == ed.uiFrame_) out.push_back(s.rect);
        return out;
    }

    std::string modal() const override {
        const ImGuiWindow* top = ImGui::GetTopMostPopupModal();
        return top ? window_label(top) : std::string();
    }
    bool in_modal(const PanelWidget& widget) const override {
        const ImGuiWindow* top = ImGui::GetTopMostPopupModal();
        return top && inside(ImGui::FindWindowByID(widget.window), top->ID);
    }

    ImGuiWindow* hovered_at(Vec2 at) const {
        ImGuiWindow *hovered = nullptr, *under = nullptr;
        ImGui::FindHoveredWindowEx(ImVec2(at.x / ed.dpi_, at.y / ed.dpi_), false, &hovered, &under);
        return hovered;
    }
    std::string panel_window_at(Vec2 at) const override {
        const ImGuiWindow* hovered = hovered_at(at);
        if (!hovered) return {};
        const std::string_view root = hovered->RootWindow->Name;
        if (shell_window_index(root) < kShellPanels || root == "##timebar") return {};
        return window_label(hovered->RootWindow);
    }
    std::string covering(const PanelWidget& widget, Vec2 at) const override {
        const ImGuiContext& g = *ImGui::GetCurrentContext();
        const ImGuiWindow* own = ImGui::FindWindowByID(widget.window);
        // A click beside an open menu or popup only closes it.
        if (!g.OpenPopupStack.empty() &&
            std::none_of(g.OpenPopupStack.begin(), g.OpenPopupStack.end(),
                         [&](const ImGuiPopupData& p) { return p.Window && inside(own, p.Window->ID); })) {
            const ImGuiWindow* open = g.OpenPopupStack.back().Window;
            return open ? window_label(open) : std::string("an open menu");
        }
        const ImGuiWindow* hovered = hovered_at(at);
        if (!hovered || hovered->RootWindow->ID == widget.window) return {};
        return window_label(hovered->RootWindow);
    }
    void scroll_to(const std::string& name) override { scrollTo = name; }
    std::string other_under(const PanelWidget& widget) const override {
        const ImGuiContext& g = *ImGui::GetCurrentContext();
        // Only where the record is of an item itself; a rectangle drawn inside a canvas names no item of its own.
        if (widget.item == 0 || !widget.ownRect || g.HoveredId == 0 || g.HoveredId == widget.item) return {};
        return "a widget that records no name";
    }
    std::string calling_run() const override { return ed.queue_.current_tag(); }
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
    bool has_keyboard(const PanelWidget& widget) const override {
        const ImGuiContext& g = *ImGui::GetCurrentContext();
        // A group (a field with step buttons) takes the id of what is active inside it, so no other field passes for it.
        return widget.item != 0 && g.ActiveId == widget.item && ImGui::GetInputTextState(g.ActiveId);
    }

    std::optional<std::string> keyboard_text(const PanelWidget& widget) const override {
        if (!has_keyboard(widget)) return std::nullopt;
        const ImGuiInputTextState* state = ImGui::GetInputTextState(ImGui::GetCurrentContext()->ActiveId);
        if (!state || (state->Flags & ImGuiInputTextFlags_Password)) return std::nullopt;
        return std::string(state->TextA.Data, std::size_t(state->TextLen));
    }

    void pointer(AgentPointer type, Vec2 at, bool secondary) override {
        if (type == AgentPointer::Cancel) {
            // ImGui first: what is pressed is let go of before anything can read a release over it. Then the toolkit.
            agent_cancel_imgui_press(secondary);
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
        // To ImGui at once (a press's own modifiers reach it after the press), and on the events that follow, which
        // would let go of it otherwise.
        ImGui::GetIO().AddKeyEvent(menu::kApple ? ImGuiMod_Super : ImGuiMod_Ctrl, on);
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
    bool input_drained() const override {
        return ImGui::GetCurrentContext()->InputEventsQueue.Size == 0 && !ed.sceneInput_.pending();
    }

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
                if ((def.id.starts_with("window.") || def.id.starts_with("project.")) && ed.shell_->shown(def.id))
                    out.push_back(def.id);
        return out;
    }
    float scale() const override { return ed.dpi_; }
    void prepare_capture() override {
        if (!ed.autotest_) ui::allow_backbuffer_readback();
    }
    bool capture(Image& img) override { return ed.capture_window(img); }

    void record(const std::string& name, Vec2 min, Vec2 max, bool enabled, bool shown) {
        const ImGuiContext& g = *ImGui::GetCurrentContext();
        const ImGuiWindow* window = g.CurrentWindow;
        lastRecorded = name;
        PanelWidget& out = widgets[name];
        const float s = ed.dpi_;
        out.rect = {min.x * s, min.y * s, (max.x - min.x) * s, (max.y - min.y) * s};
        out.item = g.LastItemData.ID;
        out.window = window->RootWindow->ID;
        const char* root = window->RootWindowPopupTree->Name;
        const std::size_t panel = shell_window_index(root);
        out.panel =
            panel < kShellPanels ? std::string(shell_panels()[panel].id) : window_label(window->RootWindowPopupTree);
        out.enabled = enabled;
        out.shown = shown;
        out.frame = ed.uiFrame_;
        out.replaces = false;
        const ImRect& last = g.LastItemData.Rect;
        out.ownRect = last.Min.x == min.x && last.Min.y == min.y && last.Max.x == max.x && last.Max.y == max.y;
        out.takesText = out.ownRect && (g.LastItemData.ItemFlags & ImGuiItemFlags_Inputable) != 0;
    }
};

void agent_cancel_imgui_press(bool secondary) {
    ImGuiIO& io = ImGui::GetIO();
    ImGui::ClearActiveID();                   // a button clicks on a release only while it is the active one
    io.AddMousePosEvent(-FLT_MAX, -FLT_MAX);  // a menu's item clicks on a release over it
    io.AddMouseButtonEvent(secondary ? 1 : 0, false);
}

void Editor::agent_install() {
    if (!agent_) agent_ = std::make_shared<AgentSide>(*this);
    register_agent_ui_commands(engine_->commands(), &agent_->jobs);
}

bool Editor::agent_listening() const { return agent_ && agent_->jobs.listening(); }

bool Editor::agent_wants_scroll(const std::string& name) const { return agent_ && agent_->scrollTo == name; }

void Editor::agent_replaces(bool replaces) {
    if (!replaces || !agent_listening()) return;
    const auto it = agent_->widgets.find(agent_->lastRecorded);
    if (it != agent_->widgets.end() && it->second.frame == uiFrame_) it->second.replaces = true;
}

void Editor::agent_record(const std::string& name, Vec2 min, Vec2 max, bool enabled, bool shown) {
    if (agent_listening()) agent_->record(name, min, max, enabled, shown);
}

void Editor::agent_record_number() {
    if (!agent_listening()) return;
    for (auto& [name, widget] : agent_->widgets)
        if (name == agent_->lastRecorded && widget.frame == uiFrame_) widget.takesText = true;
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
        build_ui();
        return;
    }
    agent_held(*caps, agent_->jobs.acting_run(), [this] { build_ui(); });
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

void Editor::secret_item() {
    if (!at_recording()) return;
    const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
    if (!agent_) return;
    AgentSide::Secret secret{
        ImGui::GetItemID(), {a.x * dpi_, a.y * dpi_, (b.x - a.x) * dpi_, (b.y - a.y) * dpi_}, uiFrame_};
    std::vector<AgentSide::Secret>& all = agent_->secrets;
    std::erase_if(all, [&](const AgentSide::Secret& s) { return s.frame != uiFrame_ || s.item == secret.item; });
    all.push_back(secret);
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
