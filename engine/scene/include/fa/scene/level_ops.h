// The edit operations of a level document (M113.1c): what the `level.*` commands (tools/authoring/src/level_doc_commands.cpp) and the
// editor's Level tools (113.2) both do to a LevelDoc. Pure data edits: no mesh is built, no file touched, no clock or random number.
// Every operation
//   - changes the document only when it succeeds (a failure leaves `doc` exactly as it was),
//   - checks the result through level_doc_issues, the rules a parse applies (limits, polygon simplicity, slot and group names), so a
//     document an operation returns is one level_doc_to_json writes and parse_level_doc reads back equal,
//   - keeps every number to 4 decimals (the precision of the file),
//   - names the brush in its errors by id, says what is wrong and how to fix it. An error that comes from the rules of the document
//     starts with the document's JSON pointer ("/brushes/3/size/1: ..."), like the parse errors.
// Brushes are named by index (the place in `doc.brushes`, which is the build order); level_select_brushes turns ids and a group into
// indices.
//
// ---- the choices made here (docs/modeling/MODELING_LEVELS.md, "Editing a level") ----
//   clip     A clip is a plane stored on the brush (`clips`, see level_doc.h), exact for every kind of brush: nothing is converted, no
//            kind is refused. "both" keeps the two halves as two brushes (the second a copy with the plane turned round).
//   hollow   One new "subtract" brush, inset by the wall thickness, inserted right after the brush (it cuts what the brushes before it
//            made, as every subtract does). Boxes and cylinders only: the inner shape of the others is not their outline moved inward.
//   mirror   Copies with `flip` toggled on the mirrored axis and `position`/`rotation` mirrored; the face names stay on the same faces.
//   array    N copies appended at the end of the list, each the original moved (and turned) by k times a step, in one group when asked.
//   move     Translate, rotate (the editor's [pitch, yaw, roll]) and scale a set of brushes around a pivot. A scale that is not the same
//            on every axis needs brushes turned by multiples of 90 degrees around Y (otherwise the box would shear): refused with the
//            fix.
#pragma once

#include <cstddef>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/level_doc.h"

namespace fa {

inline constexpr int kLevelMaxArrayCount = 256;  // copies of one array call

// ---- numbers ----
// Rounds every number of the brush to 4 decimals (what a file keeps). The operations do it themselves; a tool that builds a brush by
// hand calls it before level_add_brush.
void level_round_brush(LevelBrush& brush);

// ---- selecting ----
// The indices of the brushes named by `ids`, plus those of group `group` and its child groups (when not empty), in document order,
// each once. An id or group that does not exist is an error with a "did you mean".
Result<std::vector<std::size_t>> level_select_brushes(const LevelDoc& doc, std::span<const std::string> ids,
                                                      std::string_view group = {});

// ---- brushes ----
// Adds `brush` at index `at` (the end when `at` is -1 or past the end). An empty id gets level_new_brush_id. Returns its index.
Result<std::size_t> level_add_brush(LevelDoc& doc, LevelBrush brush, long long at = -1);
// Replaces the brush at `index` (its id may change only to one nobody uses).
Result<void> level_replace_brush(LevelDoc& doc, std::size_t index, LevelBrush brush);
// Removes the brushes at `indices` (each once, any order).
Result<void> level_remove_brushes(LevelDoc& doc, std::span<const std::size_t> indices);

// ---- moving ----
// The new place of a brush: p' = pivot + Rop * (S * (p - pivot)) + translate, applied to the position; the brush's own rotation is
// composed with Rop. `rotate` is [pitch, yaw, roll] degrees (the brush convention), `scale` is per axis and positive.
struct LevelTransform {
    Vec3 translate{0, 0, 0};
    Vec3 rotate{0, 0, 0};
    Vec3 scale{1, 1, 1};
    Vec3 pivot{0, 0, 0};
};
// One brush transformed (no document involved: the editor's drag preview, level_array_brushes).
Result<LevelBrush> level_transformed_brush(const LevelBrush& brush, const LevelTransform& transform);
// The brushes at `indices` transformed.
Result<void> level_transform_brushes(LevelDoc& doc, std::span<const std::size_t> indices,
                                     const LevelTransform& transform);

// ---- clip, hollow, mirror, array ----
enum class LevelClipKeep { Below, Above, Both };
// Cuts brush `index` with the WORLD plane dot(normal, p) = offset (unit normal): "below" keeps dot <= offset, "above" keeps dot >=
// offset, "both" keeps both halves as two brushes. Returns the indices of the resulting brushes (the brush, then the new half). An
// error when the plane misses the brush, leaves nothing of it, or the brush has all kLevelMaxClips planes already.
Result<std::vector<std::size_t>> level_clip_brush(LevelDoc& doc, std::size_t index, Vec3 normal, float offset,
                                                  LevelClipKeep keep);

struct LevelHollowOptions {
    float thickness = 0.25f;  // metres of wall; the inner shape is the brush's inset by this on every closed side
    std::vector<std::string>
        open;  // sides left open: "+y" "-y" (every kind that can be hollowed) and "+x" "-x" "+z" "-z" (box)
};
// Makes brush `index` a room: adds the inner "subtract" brush right after it. Returns the new brush's index.
Result<std::size_t> level_hollow_brush(LevelDoc& doc, std::size_t index, const LevelHollowOptions& options);

// One brush mirrored across the world plane `axis` (0 = x, 1 = y, 2 = z) = `at`.
Result<LevelBrush> level_mirrored_brush(const LevelBrush& brush, int axis, float at);
// Mirrors the brushes at `indices` across the plane. `copy`: appends the mirrored copies (new ids, same groups) and returns their
// indices; otherwise the brushes are replaced in place and their indices returned.
Result<std::vector<std::size_t>> level_mirror_brushes(LevelDoc& doc, std::span<const std::size_t> indices, int axis,
                                                      float at, bool copy);

// Appends `count` copies (1..kLevelMaxArrayCount) of the brushes at `indices`: copy k (1-based) is each brush transformed by `step`
// applied k times (translate, rotate and scale accumulate: k * translate, k * rotate, scale^k, around step.pivot). With `group` not
// empty the copies go to that group (made when it does not exist, under the group of the originals when they share one). Returns the
// indices of the copies.
Result<std::vector<std::size_t>> level_array_brushes(LevelDoc& doc, std::span<const std::size_t> indices, int count,
                                                     const LevelTransform& step, std::string_view group = {});

// ---- groups ----
struct LevelGroupEdit {
    std::string id;
    std::optional<std::string> name, parent;
    std::optional<bool> visible, locked;
};
// Makes or updates the group `edit.id` (a new group goes at the end of the list, so its parent, which must exist, is before it; an
// existing group may only get a parent listed before it) and puts the brushes at `assign` in it. Returns true when the group is new.
Result<bool> level_edit_group(LevelDoc& doc, const LevelGroupEdit& edit, std::span<const std::size_t> assign = {});
// Dissolves a group: its brushes and its child groups move up to its parent.
Result<void> level_ungroup(LevelDoc& doc, std::string_view id);

// ---- materials ----
// Sets the slot of faces of brush `index`. `faces` are face keys or wildcards of the brush (level_face_keys, level_face_wildcards);
// empty = the whole brush (its `material`, which clears the face entries too). `slot` empty removes the entries of `faces` (they
// fall back to the brush's material).
Result<void> level_assign_face_material(LevelDoc& doc, std::size_t index, std::span<const std::string> faces,
                                        std::string_view slot);
// Adds the slot (at the end of the table) or replaces the slot of that name.
Result<void> level_set_material_slot(LevelDoc& doc, const LevelMaterial& slot);
// Removes a slot: every face that used it uses `replacement` (empty = refuse when the slot is in use; "default" cannot be removed).
Result<void> level_remove_material_slot(LevelDoc& doc, std::string_view name, std::string_view replacement = {});
// Renames a slot and every use of it.
Result<void> level_rename_material_slot(LevelDoc& doc, std::string_view from, std::string_view to);

}  // namespace fa
