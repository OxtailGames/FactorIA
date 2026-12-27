// What the soft body tool (soft_body_tool.cpp; Panels > Soft body tool) keeps between frames: the picked point, the drag in
// progress and counters the autotest reads.
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/components.h"
#include "soft_body_tool_model.h"
#include "undo_stack.h"

namespace fa::editor {

// The entity as it was before an edit of its outline: what the edit moves to keep the rest in place starts from here.
struct SoftToolStart {
    std::string id;
    std::vector<Vec2> points;  // SoftBody2D.points (or the ready outline), the order as written
    Transform transform;
    bool hasSprite = false;
    Vec2 pivot{}, spriteSize{};
    std::vector<std::pair<std::string, Vec3>> children;  // id, Transform.position
};

struct SoftBodyUi {
    bool editing =
        true;  // the tool owns the viewport clicks while the panel is open and a SoftBody2D is selected (P gives them back)
    int selected = -1;              // the picked point of the body `selectedId` (-1: none)
    std::string selectedId;         // the entity id `selected` belongs to
    std::uint64_t pickedFrame = 0;  // Editor::uiFrame_ of the last frame the tool showed a picked point
    SoftToolHit hover;              // what the mouse is over (this frame)

    // The picked point index belongs to one body: another entity (or none) has no picked point until one is picked.
    void select_owner(const std::string& id) {
        if (id != selectedId) selected = -1, selectedId = id;
    }

    // The drag of a point: ONE undo entry (every write has the same key).
    struct Drag {
        bool active = false, wrote = false;
        int point = 0;
        std::string key;
        SoftToolStart start;
        std::vector<Vec2> last;     // the points the drag wrote last
        Mat4 inverse;               // world -> the entity's local space, at the press
        Vec2 mouseStart{}, grab{};  // panel pixels; grab: from the mouse to the point
        UndoStack redoBefore;
        bool dirtyBefore = false;
    } drag;

    std::uint64_t serial = 0;  // numbers the keys of one-step edits
    int edits = 0, drags = 0;  // edits of one step and finished drags (autotest)
};

}  // namespace fa::editor
