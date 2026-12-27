// The Inspector's previews of motion (docs/editor/EDITOR_ANIMATION.md, "Previews in the Inspector (UiMotion, Text reveal, SpriteFx)"): a UiMotion transition played on
// the selected element, and the reveal of a Text, both in the edit view, without entering Play. The state of the one preview that
// can run; Editor::fx_preview_* (fx_preview.cpp) advance it once a frame and put everything back when it ends.
//
// A preview is never part of the scene: a UiMotion transition is a World::ui_motion_pose (not saved, not snapshotted, not an undo
// entry), and a reveal writes Text.revealElapsed / revealSeen straight into the world and gives them back when it stops, before
// anything reads the scene (a save, a snapshot, Play, an undo step, an edit command). Neither marks the scene changed.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/scene/world.h"

namespace fa::editor {

struct FxPreview {
    enum class Kind { None, Motion, Reveal };
    Kind kind = Kind::None;
    std::string id;  // the entity the Preview button belongs to (the one that must stay selected)
    int transition =
        -1;  // Motion: 0..6, the order of UiMotion (appear, leave, hover, press, focus, disabled, valueChanged)
    bool all = false;              // Motion: "Preview all" (the element and the ones below it), not just this one
    std::vector<std::string> ids;  // Motion: the entities that are posed (`id`, and with "Preview all" its descendants)
    double t = 0.0;                // seconds since the preview started
    double length = 0.0;           // seconds it lasts
    std::uint64_t generation = 0;  // World::scene_generation() when it started: another world is not ours to put back
    // Reveal: what the Text held before the preview.
    float savedElapsed = 0.0f;
    std::uint64_t savedSeen = 0;
    bool savedEnded = false;
};

// Seconds the whole text is kept on screen after its last character is at rest, before the preview ends.
inline constexpr double kRevealPreviewTail = 0.4;
// The UiMotion field of each transition, in order (index = transition); -1 for any other field name.
int fx_motion_transition_of(const std::string& field);
// Whether `root` or anything below it has a preset for appear (has[0]) and for leave (has[1]).
void fx_motion_targets(const World& w, Entity root, bool (&has)[2]);
const char* fx_motion_transition_name(int transition);

}  // namespace fa::editor
