// The time bar of the toolbar: takes a running game back (docs/REWIND.md, "In the editor"). What it shows and what a
// drag asks for is timebar_model.cpp; this file draws it, passes the clicks on and carries the requests out.
#include <algorithm>
#include <cfloat>

#include "editor_internal.h"
#include "imgui_internal.h"

namespace fa::editor {
namespace {

constexpr float kSliderMin = 110.0f, kSliderMax = 360.0f, kPopupSlider = 280.0f;
constexpr const char* kPopup = "##timebar_popup";

float button_width(const char* label) {
    return ImGui::CalcTextSize(label, nullptr, true).x + ImGui::GetStyle().FramePadding.x * 2;
}

float when_width() { return ImGui::CalcTextSize("-000.0 s").x; }

}  // namespace

// ------------------------------------------------------------------------------------------
// Carrying out

void Editor::timebar_host() {
    if (!engine_) return;
    std::optional<ProjectSettings::RewindSettings> host;
    if (play_ != PlayState::Edit && timebarPrefs_.keep) {
        host.emplace();
        host->present = true;
        host->seconds = timebarPrefs_.seconds;
        host->memoryMB = timebarPrefs_.memoryMB;
    }
    const bool looking = play_ != PlayState::Edit && timebar_.looking_back();
    engine_->set_host_rewind(host);
    if (!looking || host) return;
    timebar_read();                       // the engine went to the newest moment before it dropped the past
    if (timebar_.looking_back()) return;  // (a project's own ring stays)
    notify("Back at the newest moment: the past is not kept any more.", 0);
    timebar_moved();
}

void Editor::timebar_read() {
    if (!engine_ || play_ == PlayState::Edit) return;
    timebar_.update(engine_->rewind_status(), engine_->fixed_dt());
    if (const std::string note = timebar_.take_note(); !note.empty()) notify(note, 0);
}

// The moment on screen changed under the editor.
void Editor::timebar_moved() {
    sync_scene_path();
    // What was selected when Play started stays in the set even while the moment on screen has no such entity: Stop
    // gives the scene back with it. Anything else that does not exist at this moment is deselected.
    World& w = world();
    selection_.prune([this, &w](const std::string& id) {
        const Entity e = w.find_by_id(id);
        return (!e.is_null() && w.alive(e)) ||
               std::find(timebarSelected_.begin(), timebarSelected_.end(), id) != timebarSelected_.end();
    });
    if (const std::string note = timebar_.jumped(); !note.empty()) notify(note, 0);
}

void Editor::timebar_apply() {
    if (!engine_ || play_ == PlayState::Edit) return;
    const std::optional<TimebarRequest> ask = timebar_.take();
    if (ask) {
        Json args = Json::object({{"keepLater", true}});
        if (ask->byName)
            args["name"] = ask->name;
        else
            args["step"] = ask->step;
        const CommandResult r = engine_->commands().call("play.restore", args);
        if (!r.ok) {
            // One message per drag, not one per frame of it.
            if (!(timebarDragging_ && timebarFailed_)) notify("Could not go there: " + command_error_text(r.error), 2);
            timebarFailed_ = timebarDragging_;
            return;
        }
        timebar_read();
        timebar_moved();
        timebarJumped_ = true;
    }
    if (!timebarDragging_) timebarFailed_ = false;
    // One console line per jump, once the drag ends: not one per frame of it.
    if (timebarJumped_ && !timebarDragging_) {
        timebarJumped_ = false;
        FA_INFO("rewind", "showing step {} ({}). The steps played again to get there log nothing and are not profiled.",
                timebar_.now(), timebar_.when(timebar_.now()));
    }
}

void Editor::timebar_step_back() {
    if (!engine_ || play_ == PlayState::Edit) return;
    pause();
    if (timebar_.ask_step_back()) return;
    if (timebar_.other_run())
        notify("This moment is of another run of events: there is no step before it here.", 0);
    else
        notify(timebar_.why().empty() ? std::string("Nothing older is kept.") : timebar_.why(), 0);
}

void Editor::timebar_toggle_keep() {
    timebarPrefs_.keep = !timebarPrefs_.keep;
    ImGui::MarkIniSettingsDirty();  // the preference lives in the layout file
}

void Editor::timebar_keep_moment() {
    if (!engine_ || play_ == PlayState::Edit) return;
    const std::string name = timebar_.free_name();
    const CommandResult r = engine_->commands().call("play.snapshot", Json::object({{"name", name}}));
    if (!r.ok) {
        notify("Could not keep this moment: " + command_error_text(r.error), 2);
        return;
    }
    timebar_read();
    timebar_.kept_moment();
    notify("Kept as \"" + name + "\".", 0);
}

// ------------------------------------------------------------------------------------------
// Drawing

bool Editor::draw_timebar_slider(float width) {
    const float h = ImGui::GetFrameHeight();
    const std::string& why = timebar_.why();
    if (!timebar_.draggable() || (!why.empty() && play_ == PlayState::Playing)) {
        // Why there is no bar to drag, in one line, cut at its width; the tooltip has all of it.
        const ImVec2 at = ImGui::GetCursorScreenPos();
        ImGui::Dummy(ImVec2(width, h));
        at_track("timebar:why");
        ImDrawList* dl = ImGui::GetWindowDrawList();
        dl->PushClipRect(at, ImVec2(at.x + width, at.y + h), true);
        dl->AddText(ImVec2(at.x, at.y + ImGui::GetStyle().FramePadding.y), ImGui::GetColorU32(ImGuiCol_TextDisabled),
                    why.c_str());
        dl->PopClipRect();
        ImGui::SetItemTooltip("%s", why.c_str());
        return false;
    }
    float v = timebar_.at_step(timebar_.now());
    ImGui::SetNextItemWidth(width);
    ImGui::SetNextItemAllowOverlap();  // the marks sit on top of it and take their own clicks
    const bool moved = ImGui::SliderFloat("##timebar", &v, 0.0f, 1.0f, "");
    at_track("timebar:bar");
    const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
    // Where the slider's grab travels: its value 0 and 1.
    const float inset = 2.0f + ImGui::GetStyle().GrabMinSize * 0.5f;
    const float x0 = a.x + inset, x1 = b.x - inset;
    at_track_at("timebar:oldest", Vec2{x0, (a.y + b.y) * 0.5f});
    at_track_at("timebar:middle", Vec2{(x0 + x1) * 0.5f, (a.y + b.y) * 0.5f});
    at_track_at("timebar:newest", Vec2{x1, (a.y + b.y) * 0.5f});
    if (ImGui::IsItemActivated()) pause();  // a drag stops the game at what it shows
    const bool active = ImGui::IsItemActive();
    if (active) timebarDragging_ = true;
    if (moved) timebar_.ask_step(timebar_.step_at(v));
    // Let go at the right end while looking back: the newest moment, also when the knob never left the end.
    if (ImGui::IsItemDeactivated() && timebar_.looking_back() && timebar_.step_at(v) == timebar_.latest())
        timebar_.ask_step(timebar_.latest());
    ImGui::SetItemTooltip("%s%s%s\nDrag to take the game back (F8: one step).", why.c_str(), why.empty() ? "" : "\n",
                          timebar_.reach_text().c_str());

    ImDrawList* dl = ImGui::GetWindowDrawList();
    const std::vector<TimebarMark> marks = timebar_.marks();  // a popup below may forget one
    for (const TimebarMark& m : marks) {
        if (m.otherRun) continue;  // no place on this run's bar: "Moments" lists it
        const float x = x0 + (x1 - x0) * m.at;
        // A moment at the step on screen sits on the knob: only its upper part takes the mouse, the knob still drags.
        const float hit = m.step == timebar_.now() ? (b.y - a.y) * 0.35f : b.y - a.y;
        dl->AddRectFilled(ImVec2(x - 1.5f, a.y + 1), ImVec2(x + 1.5f, b.y - 1), ImGui::GetColorU32(kStatusWarn));
        ImGui::PushID(m.name.c_str());
        ImGui::SetCursorScreenPos(ImVec2(x - 4.0f, a.y));
        if (ImGui::InvisibleButton("##mark", ImVec2(8.0f, hit))) {
            pause();
            timebar_.ask_mark(m.name);
        }
        at_track("timebar:mark:" + m.name);
        ImGui::SetItemTooltip("%s (%s)\nClick to go there; right click to rename or forget it.", m.name.c_str(),
                              timebar_.when(m.step).c_str());
        // The right button drags nothing: it takes the mark's whole height, also under the knob.
        if (ImGui::IsWindowHovered() && ImGui::IsMouseReleased(ImGuiMouseButton_Right) &&
            ImGui::IsMouseHoveringRect(ImVec2(x - 4.0f, a.y), ImVec2(x + 4.0f, b.y)))
            ImGui::OpenPopup("##mark_menu");
        if (ImGui::BeginPopup("##mark_menu")) {
            draw_timebar_mark_row(m, true);
            ImGui::EndPopup();
        }
        ImGui::PopID();
    }
    // The line goes on after the slider, not after the last mark.
    ImGui::SetCursorScreenPos(a);
    ImGui::Dummy(ImVec2(b.x - a.x, b.y - a.y));
    return active;
}

void Editor::draw_timebar_mark_row(const TimebarMark& m, bool inMenu) {
    // (a mark's menu and the list can both show the row: the autotest tells them apart)
    const std::string tag = inMenu ? "timebar:menu-" : "timebar:";
    timebarRowDrawn_ = true;
    ImGui::PushID(m.name.c_str());
    if (timebarRename_ == m.name) {
        ImGui::SetNextItemWidth(180.0f);
        const bool enter = ImGui::InputText("##name", timebarRenameText_, sizeof timebarRenameText_,
                                            ImGuiInputTextFlags_EnterReturnsTrue);
        at_track(tag + "rename-text");
        ImGui::SameLine();
        const bool ok = ImGui::Button("OK");
        at_track(tag + "rename-ok");
        ImGui::SameLine();
        if (ImGui::Button("Cancel")) timebarRename_.clear();
        if (enter || ok) {
            const CommandResult r = engine_->commands().call(
                "play.rename", Json::object({{"name", m.name}, {"to", std::string(timebarRenameText_)}}));
            if (r.ok)
                timebarRename_.clear();
            else
                notify("Could not rename it: " + command_error_text(r.error), 2);
            timebar_read();
        }
    } else {
        ImGui::AlignTextToFramePadding();
        const std::string when = m.otherRun ? std::string("another run of events") : timebar_.when(m.step);
        ImGui::Text("%s  (%s)", m.name.c_str(), when.c_str());
        const char* forget = timebarForget_ == m.name ? "Really forget?" : "Forget";
        fit_same_line("Go");
        if (ImGui::Button("Go")) {
            pause();
            timebar_.ask_mark(m.name);
        }
        at_track(tag + "go:" + m.name);
        fit_same_line("Rename");
        if (ImGui::Button("Rename")) {
            timebarRename_ = m.name;
            timebarForget_.clear();
            std::snprintf(timebarRenameText_, sizeof timebarRenameText_, "%s", m.name.c_str());
        }
        at_track(tag + "rename:" + m.name);
        fit_same_line(forget);
        if (ImGui::Button(forget)) {
            if (timebarForget_ == m.name) {  // the second click: a forgotten moment cannot be had back
                timebarForget_.clear();
                const CommandResult r = engine_->commands().call("play.forget", Json::object({{"name", m.name}}));
                if (!r.ok) notify("Could not forget it: " + command_error_text(r.error), 2);
                timebar_read();
            } else {
                timebarForget_ = m.name;
            }
        }
        at_track(tag + "forget:" + m.name);
    }
    ImGui::PopID();
}

void Editor::draw_timebar_popup(bool withBar) {
    ImGui::SetNextWindowSizeConstraints(ImVec2(380, 0), ImVec2(420, FLT_MAX));
    if (!ImGui::BeginPopup(kPopup)) return;
    if (withBar) {
        if (ImGui::Button("Keep this moment")) timebar_keep_moment();
        at_track("timebar:keep");
        draw_timebar_slider(kPopupSlider);
        ImGui::SameLine();
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(timebar_.when(timebar_.now()).c_str());
    }
    ImGui::PushTextWrapPos(0.0f);
    if (!timebar_.why().empty()) ImGui::TextDisabled("%s", timebar_.why().c_str());
    if (timebar_.kept()) ImGui::TextDisabled("%s", timebar_.reach_text().c_str());
    ImGui::PopTextWrapPos();

    ImGui::SeparatorText("Kept moments");
    const std::vector<TimebarMark> marks = timebar_.marks();  // a row may forget one
    if (marks.empty()) ImGui::TextDisabled("None yet: \"Keep this moment\" adds one.");
    if (!marks.empty()) {
        const float row = ImGui::GetFrameHeightWithSpacing();
        ImGui::BeginChild("##moments", ImVec2(0, row * static_cast<float>(std::min<std::size_t>(marks.size(), 6)) + 4));
        for (const TimebarMark& m : marks) draw_timebar_mark_row(m, false);
        ImGui::EndChild();
    }

    ImGui::SeparatorText("Keeping the past");
    if (ImGui::Checkbox("Keep the past while playing", &timebarPrefs_.keep)) ImGui::MarkIniSettingsDirty();
    at_track("timebar:keep-past");
    bool changed = false;
    ImGui::SetNextItemWidth(100.0f);
    changed |=
        ImGui::InputDouble("Seconds", &timebarPrefs_.seconds, 0.0, 0.0, "%.0f", ImGuiInputTextFlags_EnterReturnsTrue);
    ImGui::SetNextItemWidth(100.0f);
    changed |= ImGui::InputDouble("Memory limit (MB)", &timebarPrefs_.memoryMB, 0.0, 0.0, "%.0f",
                                  ImGuiInputTextFlags_EnterReturnsTrue);
    if (changed) {
        timebarPrefs_ = timebar_clamped(timebarPrefs_);
        ImGui::MarkIniSettingsDirty();
    }
    ImGui::PushTextWrapPos(0.0f);
    const ProjectSettings::RewindSettings& own = engine_->project().rewind;
    if (own.seconds > 0.0)
        ImGui::TextDisabled("This project's runtime.rewind decides here: %g s, %g MB.", own.seconds, own.memoryMB);
    ImGui::TextDisabled("Kept in this editor only: factoria.json and the exported game do not change.");
    ImGui::PopTextWrapPos();
    ImGui::EndPopup();
}

void Editor::draw_timebar() {
    const ImGuiStyle& st = ImGui::GetStyle();
    const float fixed =
        button_width("Keep this moment") + button_width("Moments") + when_width() + 3 * st.ItemSpacing.x;
    // What the toolbar draws after the bar (measured last frame) keeps its place.
    // (kept while dragging: a jump may deselect and so change what comes after, which would move the slider under
    // the mouse)
    const float slider = timebarDragW_ > 0.0f && ImGui::IsMouseDown(ImGuiMouseButton_Left)
                             ? timebarDragW_
                             : std::min(ImGui::GetContentRegionAvail().x - timebarRestW_ - fixed, kSliderMax);
    timebarRowDrawn_ = false;
    const bool compact = slider < kSliderMin;
    bool open = false;
    if (compact) {
        if (ImGui::Button("Time bar")) open = true;
        at_track("toolbar:timebar");
        ImGui::SetItemTooltip("Take the running game back (F8: one step)\n%s",
                              timebar_.why().empty() ? timebar_.reach_text().c_str() : timebar_.why().c_str());
    } else {
        if (ImGui::Button("Keep this moment")) timebar_keep_moment();
        at_track("timebar:keep");
        ImGui::SetItemTooltip("Keep the game as it is now under a name, to come back to it");
        ImGui::SameLine();
        timebarDragW_ = draw_timebar_slider(slider) ? slider : 0.0f;
        ImGui::SameLine();
        const float x = ImGui::GetCursorPosX();
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(timebar_.when(timebar_.now()).c_str());
        ImGui::SameLine(x + when_width() + st.ItemSpacing.x);
        if (ImGui::Button("Moments")) open = true;
        at_track("toolbar:timebar-moments");
        ImGui::SetItemTooltip("The moments kept by name, and how much of the past is kept");
    }
    if (open) ImGui::OpenPopup(kPopup);
    // While the toolbar has its own bar, the popup does not repeat it.
    draw_timebar_popup(compact);
    // A rename or a first "Forget" ends with the menu it was in: the popup or a mark's right click.
    if (!timebarRowDrawn_) {
        timebarRename_.clear();
        timebarForget_.clear();
    }
}

}  // namespace fa::editor
