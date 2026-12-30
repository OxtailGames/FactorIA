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

}  // namespace

// Whether `root` or anything below it has a preset for appear (has[0]) and for leave (has[1]); one walk for both.
void fx_motion_targets(const World& w, Entity root, bool (&has)[2]) {
    std::vector<Entity> queue{root};
    for (std::size_t i = 0; i < queue.size() && i < kMaxPreviewEntities * 8 && !(has[0] && has[1]); ++i) {
        const Entity e = queue[i];
        for (int t = 0; t < 2; ++t) has[t] = has[t] || ui_motion_preview_length(w, e, t) > 0.0f;
        for (const Entity c : w.children(e)) queue.push_back(c);
    }
}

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
    // Every command from the console, an agent or a panel passes here: one that may read or write a table waits for the
    // cells on their way to disk.
    bool tables = true;
    for (const char* other : {"entity.", "scene.", "tilemap.", "terrain.", "foliage."})
        tables = tables && !name.starts_with(other);
    if (tables) (void)finish_aside_writes();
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

}  // namespace fa::editor
