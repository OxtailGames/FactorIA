// The Inspector's motion previews (fx_preview.h): UiMotion transitions and the reveal of a Text, played in the edit view.
#include <algorithm>
#include <cmath>

#include "editor_internal.h"
#include "fa/render/text_reveal.h"
#include "fa/ui/ui.h"
#include "fx_preview.h"

namespace fa::editor {

namespace {

constexpr const char* kTransitionNames[kUiMotionTransitions] = {"appear", "leave",    "hover",       "press",
                                                                "focus",  "disabled", "valueChanged"};
constexpr std::size_t kMaxPreviewEntities = 512;  // "Preview all" poses at most this many elements

void tip(const char* text) {
    if (!ImGui::BeginItemTooltip()) return;
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.0f);
    ImGui::TextUnformatted(text);
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

// The tooltip of a button that is greyed out (BeginItemTooltip stays silent on a disabled item).
void tip_disabled(const char* text) {
    if (!ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip) ||
        !ImGui::BeginTooltip())
        return;
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.0f);
    ImGui::TextUnformatted(text);
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

// `root` and the entities below it that have a UiMotion with a preset for `transition` (breadth first, at most kMaxPreviewEntities
// of them and kMaxPreviewEntities * 8 visited).
std::vector<Entity> motion_targets(const World& w, Entity root, int transition) {
    std::vector<Entity> out, queue{root};
    for (std::size_t i = 0; i < queue.size() && i < kMaxPreviewEntities * 8 && out.size() < kMaxPreviewEntities; ++i) {
        const Entity e = queue[i];
        if (ui_motion_preview_length(w, e, transition) > 0.0f) out.push_back(e);
        for (const Entity c : w.children(e)) queue.push_back(c);
    }
    return out;
}

// Whether `root` or anything below it has a preset for appear (has[0]) and for leave (has[1]); one walk for both.
void motion_has_targets(const World& w, Entity root, bool (&has)[2]) {
    std::vector<Entity> queue{root};
    for (std::size_t i = 0; i < queue.size() && i < kMaxPreviewEntities * 8 && !(has[0] && has[1]); ++i) {
        const Entity e = queue[i];
        for (int t = 0; t < 2; ++t) has[t] = has[t] || ui_motion_preview_length(w, e, t) > 0.0f;
        for (const Entity c : w.children(e)) queue.push_back(c);
    }
}

}  // namespace

int fx_motion_transition_of(const std::string& field) {
    for (int i = 0; i < kUiMotionTransitions; ++i)
        if (field == kTransitionNames[i]) return i;
    return -1;
}

const char* fx_motion_transition_name(int transition) {
    return transition >= 0 && transition < kUiMotionTransitions ? kTransitionNames[transition] : "";
}

void Editor::fx_preview_stop() {
    FxPreview& p = fxPreview_;
    if (p.kind == FxPreview::Kind::None) return;
    if (engine_) {
        // The scene may have been loaded again meanwhile (a script reload bumps the generation): a pose is cleared on any element
        // with the same id, and a Text is given back its values only while it still carries the preview's marker (a loaded Text
        // has revealSeen 0: its own values are the scene's).
        const bool sameWorld = p.generation == world().scene_generation();
        World& w = world();
        if (p.kind == FxPreview::Kind::Motion) {
            for (const std::string& id : p.ids)
                if (const Entity e = w.find_by_id(id); e && w.alive(e)) w.set_ui_motion_pose(e, {});
        } else if (const Entity e = w.find_by_id(p.id); e && w.alive(e)) {
            if (Text* t = w.get<Text>(e); t && (sameWorld || t->revealSeen != 0)) {
                t->revealElapsed = p.savedElapsed;
                t->revealSeen = p.savedSeen;
                t->revealEnded = p.savedEnded;
            }
        }
        scenePicture_
            .touch();  // the pose and the reveal are no edits: the key does not move, and the preview no longer does
    }
    p = FxPreview{};
}

void Editor::fx_preview_before_command(const std::string& name) {
    if (fxPreview_.kind == FxPreview::Kind::None || !engine_) return;
    const CommandInfo* ci = engine_->commands().info(name);
    const bool reads = name.rfind("scene.", 0) == 0 || name.rfind("entity.", 0) == 0 || name.rfind("prefab.", 0) == 0;
    if (!ci || !ci->readOnly || reads) fx_preview_stop();
}

void Editor::fx_preview_start_motion(Entity e, int transition, bool all) {
    fx_preview_stop();
    if (!engine_ || play_ != PlayState::Edit || !e) return;
    World& w = world();
    FxPreview p;
    p.kind = FxPreview::Kind::Motion;
    p.id = w.id_of(e);
    p.transition = transition;
    p.all = all;
    p.generation = w.scene_generation();
    const std::vector<Entity> targets = all ? motion_targets(w, e, transition) : std::vector<Entity>{e};
    for (const Entity t : targets) {
        p.ids.push_back(w.id_of(t));
        p.length = std::max(p.length, double(ui_motion_preview_length(w, t, transition)));
    }
    if (p.ids.empty() || !(p.length > 0.0)) return;
    fxPreview_ = std::move(p);
}

void Editor::fx_preview_start_reveal(Entity e) {
    fx_preview_stop();
    if (!engine_ || play_ != PlayState::Edit || !e) return;
    World& w = world();
    Text* t = w.get<Text>(e);
    if (!t || !(t->revealSpeed > 0.0f)) return;
    FxPreview p;
    p.kind = FxPreview::Kind::Reveal;
    p.id = w.id_of(e);
    p.generation = w.scene_generation();
    p.savedElapsed = t->revealElapsed;
    p.savedSeen = t->revealSeen;
    p.savedEnded = t->revealEnded;
    p.length = double(text_reveal_plan(*t).end) + kRevealPreviewTail;
    fxPreview_ = std::move(p);
    fx_preview_tick(0.0);  // the first frame already shows the first state: the text hidden, not whole
}

void Editor::fx_preview_tick(double dt) {
    FxPreview& p = fxPreview_;
    if (p.kind == FxPreview::Kind::None) return;
    if (!engine_) {
        p = FxPreview{};
        return;
    }
    if (p.generation !=
        world().scene_generation()) {  // the scene was loaded again (a script reload): stop, clearing what is left
        fx_preview_stop();
        return;
    }
    if (play_ != PlayState::Edit || selected_id() != p.id) {  // Play, or another element: the pose goes back
        fx_preview_stop();
        return;
    }
    World& w = world();
    p.t += std::max(0.0, dt);
    if (p.kind == FxPreview::Kind::Motion) {
        double length = 0.0;
        for (const std::string& id : p.ids) {
            const Entity e = w.find_by_id(id);
            if (!e || !w.alive(e)) continue;
            length = std::max(length, double(ui_motion_preview_length(w, e, p.transition)));
            w.set_ui_motion_pose(e, ui_motion_preview_pose(w, e, p.transition, float(p.t)));
        }
        if (p.t >= length) fx_preview_stop();  // the fields changed under it, or it is over
        return;
    }
    const Entity e = w.find_by_id(p.id);
    Text* t = e && w.alive(e) ? w.get<Text>(e) : nullptr;
    if (!t || !(t->revealSpeed > 0.0f)) {
        fx_preview_stop();
        return;
    }
    p.length = double(text_reveal_plan(*t).end) + kRevealPreviewTail;
    if (p.t >= p.length) {
        fx_preview_stop();
        return;
    }
    // text_reveal_draw_time: a Text no step has touched is drawn whole, so the preview marks it as seen.
    t->revealSeen = text_reveal_hash(t->text);
    t->revealEnded = false;
    t->revealElapsed = float(p.t);
}

void Editor::draw_motion_preview_button(Entity e, const std::string& id, int transition) {
    const FxPreview& p = fxPreview_;
    const bool playing = p.kind == FxPreview::Kind::Motion && p.id == id && p.transition == transition && !p.all;
    const bool editing = play_ == PlayState::Edit;
    const bool can = editing && ui_motion_preview_length(world(), e, transition) > 0.0f;
    const std::string name = fx_motion_transition_name(transition);
    bool presetSet = false;  // the row's preset is not "none": a preview that cannot play then has no time to play in
    if (const TypeInfo* mt = TypeRegistry::global().find("UiMotion"))
        if (const FieldInfo* pf = mt->field(name))
            if (const UiMotion* m = world().get<UiMotion>(e)) {
                const Json v = field_to_json(*pf, m);
                presetSet = v.is_string() && v.get<std::string>() != "none";
            }
    ImGui::BeginDisabled(!can && !playing);
    if (ImGui::SmallButton(((playing ? "Stop preview##" : "Preview##") + name).c_str())) {
        if (playing)
            fx_preview_stop();
        else
            fx_preview_start_motion(e, transition, false);
    }
    ImGui::EndDisabled();
    at_track("insp:motion:preview:" + name, can || playing);
    if (!can && !playing)
        tip_disabled((!editing    ? std::string("The game is running: Stop it to preview.")
                      : presetSet ? "The preset has no time to play: its duration and delay are 0. Set " + name +
                                        "Duration above 0."
                                  : std::string("Pick a preset for this transition first."))
                         .c_str());
    else
        tip(playing ? "Stops the preview and puts the element back."
                    : "Plays this transition on the selected element here in the edit view (no Play). The scene is not "
                      "changed and nothing goes into the undo history. A second click, another selection or Play stops "
                      "it.");
}

void Editor::draw_motion_preview_all(Entity e, const std::string& id) {
    const FxPreview& p = fxPreview_;
    const bool editing = play_ == PlayState::Edit;
    bool has[2] = {false, false};  // one walk below the element for both transitions, once per frame
    if (editing) motion_has_targets(world(), e, has);
    for (int transition = 0; transition < 2; ++transition) {  // appear, leave
        const bool playing = p.kind == FxPreview::Kind::Motion && p.id == id && p.transition == transition && p.all;
        const bool can = editing && has[transition];
        const std::string name = fx_motion_transition_name(transition);
        if (transition == 1) {
            // Both buttons on one line while the Inspector is wide enough for the second, else the second goes to a new line.
            const std::string next = "Preview all leave";
            const float need = ImGui::CalcTextSize(next.c_str()).x + ImGui::GetStyle().FramePadding.x * 2.0f +
                               ImGui::GetStyle().ItemSpacing.x;
            if (ImGui::GetContentRegionAvail().x >= need) ImGui::SameLine();
        }
        ImGui::BeginDisabled(!can && !playing);
        if (ImGui::SmallButton(
                (playing ? "Stop preview##all" + name : "Preview all " + name + "##all" + name).c_str())) {
            if (playing)
                fx_preview_stop();
            else
                fx_preview_start_motion(e, transition, true);
        }
        ImGui::EndDisabled();
        at_track("insp:motion:previewall:" + name, can || playing);
        if (!can && !playing)
            tip_disabled(editing ? "Neither this element nor anything below it has a preset for this transition."
                                 : "The game is running: Stop it to preview.");
        else
            tip(playing ? "Stops the preview and puts the elements back."
                        : "Plays this transition on this element and on every element below it that has a UiMotion, "
                          "together, with the stagger of the parents (appear). Nothing is saved or added to the undo "
                          "history.");
    }
}

void Editor::draw_reveal_preview_button(Entity e, const std::string& id, bool revealing) {
    const FxPreview& p = fxPreview_;
    const bool playing = p.kind == FxPreview::Kind::Reveal && p.id == id;
    const bool editing = play_ == PlayState::Edit;
    const bool can = editing && revealing;
    ImGui::BeginDisabled(!can && !playing);
    if (ImGui::Button(playing ? "Stop preview##reveal" : "Preview reveal##reveal")) {
        if (playing)
            fx_preview_stop();
        else
            fx_preview_start_reveal(e);
    }
    ImGui::EndDisabled();
    at_track("insp:text:previewreveal", can || playing);
    if (!can && !playing)
        tip_disabled(
            editing ? "Set revealSpeed above 0 first: it is how many characters (or words, or lines) appear per second."
                    : "The game is running: Stop it to preview.");
    else
        tip(playing
                ? "Stops the preview and shows the whole text again."
                : "Types the text out here in the edit view with the reveal fields above, then shows the whole text "
                  "again. Text.revealElapsed is not written into the scene and nothing goes into the undo history.");
}

}  // namespace fa::editor
