// What the spline tool (spline_tool.cpp; Panels > Spline tool) keeps between frames: the picked point, the drag in progress, the
// curves it built (one per spline entity, rebuilt when the component's data changes) and counters the autotest reads.
#pragma once

#include <cstdint>
#include <string>
#include <unordered_map>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/spline.h"
#include "spline_tool_model.h"
#include "undo_stack.h"

namespace fa::editor {

struct SplineUi {
    bool editing = false;           // the tool is on: it owns the viewport clicks while its Spline is selected
    int selected = -1;              // the picked point of the spline `selectedId` (-1: none)
    std::string selectedId;         // the entity id `selected` belongs to
    std::uint64_t pickedFrame = 0;  // Editor::uiFrame_ of the last frame the tool showed a picked point
    SplineHit hover;                // what the mouse is over (this frame)
    std::string note;  // why the selected spline cannot be edited here (shown in the section), empty when it can

    // The picked point index belongs to one spline: another entity (or none) has no picked point until one is picked.
    void select_owner(const std::string& id) { spline_select_owner(selected, selectedId, id); }

    // A drag of a point or a tangent handle, in the viewport or of a number of the section: ONE undo entry (every write
    // has the same key).
    struct Drag {
        bool active = false, wrote = false;
        SplineHitKind kind = SplineHitKind::None;
        int point = 0;
        std::string id, key;
        Json start;  // Spline.points at the press: a drag is recomputed from it on every frame, and Esc writes it back
        Json last;   // what the drag wrote last
        SplineHandles startHandles;
        Vec3 startWorld{}, planeStart{};
        Vec2 mouseStart{};
        bool twoD = false;
        UndoStack redoBefore;
        bool dirtyBefore = false;
    } drag, typed;          // `typed`: the number of the section being dragged or typed
    std::string typedWhat;  // which number of which point that is

    // A built curve per spline entity id. `points`, `closed`, `space`, `width` and `up` are what it was built from: a curve is reused
    // only while they are equal (a scene reload or an undo can give an entity the revision an older curve had).
    struct Cached {
        Json points;
        bool closed = false;
        SplineSpace space = SplineSpace::Space3D;
        float width = 0.0f;
        Vec3 up{};
        bool preview = false;   // built as SplineDetail::Preview: a gesture is moving it
        bool editable = false;  // spline_points_editable of `points`
        SplineCurve curve;
        SplinePolyline poly;
        std::uint64_t usedFrame = 0;
        std::uint64_t revision = 0;  // another value whenever the curve was built again
    };
    std::unordered_map<std::string, Cached> cache;
    std::uint64_t builds = 0;  // of curves: gives Cached::revision

    std::uint64_t serial = 0;  // makes the key of every one-step edit (insert, delete, mode) its own
    int drags = 0;             // drags finished (the autotest reads it)
    int edits = 0;             // insert / delete / mode / extend edits written
    int drawn = 0;             // curves drawn in the last frame
};

}  // namespace fa::editor
