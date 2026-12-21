// Autotest sections L1 and L2. L2 is at the end of this file.
//
// Autotest section L1: the Level panel (View > Level, level_panel.cpp) and its undo. A document made by level.create is opened in the
// panel, a LevelGeometry entity shows it, and a box is added the way the panel's Add brush button adds one (Editor::level_run with
// level_brush_args). The box must be listed by the panel, written to the file and built in the live LevelGeometry; it is ONE undo
// step: Undo takes it away from all three, Redo puts it back. Every wait is on state (the panel's document, the file, the live
// cache), never on a count of frames.
#include <cmath>
#include <memory>
#include <optional>
#include <string>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/runtime/internal/engine_impl.h"
#include "imgui.h"
#include "imgui_internal.h"
#include "level_model.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* kLevelPath = "assets/levels/l1.level.json";
const char* kLevelEntity = "l1level";

struct L1State {
    std::size_t undo0 = 0;
};

const char* kLevelPath2 = "assets/levels/l2.level.json";
const char* kLevelEntity2 = "l2level";

struct L2State {
    std::size_t undo0 = 0;
    std::shared_ptr<LevelDoc> before;  // the document before the edit that is being checked
};

bool near_f(float a, float b, float tol = 0.01f) { return std::fabs(a - b) <= tol; }

}  // namespace

void Editor::at_section_L1(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<L1State>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // What the level the entity shows has in it now: the live cache, the panel's document and the file.
    auto live_brushes = [this]() -> int {
        const Entity e = world().find_by_id(kLevelEntity);
        if (e.is_null() || !engine_) return -1;
        const LevelGeometryCache::State* st = engine_->runtime_impl().levelGeometry.find(e);
        return st && st->hasDoc && st->error.empty() ? int(st->doc.brushes.size()) : -1;
    };
    auto live_built = [this]() -> bool {
        const Entity e = world().find_by_id(kLevelEntity);
        const LevelGeometryCache::State* st =
            e.is_null() || !engine_ ? nullptr : engine_->runtime_impl().levelGeometry.find(e);
        return st && st->pendingCells() == 0 && !st->built.empty();
    };
    auto live_empty = [this]() -> bool {
        const Entity e = world().find_by_id(kLevelEntity);
        const LevelGeometryCache::State* st =
            e.is_null() || !engine_ ? nullptr : engine_->runtime_impl().levelGeometry.find(e);
        return st && st->pendingCells() == 0 && st->built.empty();
    };
    auto panel_brushes = [this]() -> int { return level_.doc ? int(level_.doc->brushes.size()) : -1; };
    auto file_brushes = [project_file]() -> int {
        auto d = load_level_doc(project_file(kLevelPath));
        return d.ok() ? int(d->brushes.size()) : -1;
    };

    // ---- the document, the entity and the panel
    step(2, [this, m] {
        stop();
        level_ = LevelUi{};
        const CommandResult c =
            engine_->commands().call("level.create", Json::object({{"path", kLevelPath}, {"overwrite", true}}));
        at_check(c.ok, "level.create makes the document of the section: " + c.error.dump());
        const CommandResult s = engine_->commands().call(
            "scene.spawn",
            Json::object(
                {{"name", kLevelEntity},
                 {"id", kLevelEntity},
                 {"components", Json::object({{"LevelGeometry", Json::object({{"document", kLevelPath}})}})}}));
        at_check(s.ok, "scene.spawn makes the entity that shows it: " + s.error.dump());
        at_check(open_level_document(kLevelPath), "the panel opens the document");
        showLevel_ = true;
        pendingFocus_ = "Level";
        dirty_ = false;
        m->undo0 = undo_depth();
    });
    wait_until([this, live_brushes] {
        ImGuiWindow* w = ImGui::FindWindowByName("Level");
        return w && w->Active && level_.doc && live_brushes() == 0;
    });
    step(1, [this, panel_brushes, file_brushes] {
        at_check(panel_brushes() == 0, "the panel holds the empty document");
        at_check(file_brushes() == 0, "the file holds no brush");
    });

    // ---- add a box the way the Add brush button does
    step(1, [this, m] {
        LevelBrush b = level_default_brush(LevelBrushKind::Box, LevelBrushMode::Add, level_.doc->gridSize);
        b.id = "box";
        at_check(level_run("level.add_brush", level_brush_args(level_.openPath, b)), "level.add_brush runs");
        at_check(undo_depth() == m->undo0 + 1,
                 "the added box is ONE undo step: " + std::to_string(undo_depth() - m->undo0));
        at_check(redo_depth() == 0, "an edit clears the redo steps");
    });
    wait_until([live_brushes, live_built] { return live_brushes() == 1 && live_built(); });
    step(1, [this, panel_brushes, file_brushes, live_brushes] {
        at_check(panel_brushes() == 1 && level_.doc->brushes[0].id == "box", "the panel lists the box");
        at_check(file_brushes() == 1, "the file holds the box");
        at_check(live_brushes() == 1, "the live LevelGeometry has built it");
    });

    // ---- Undo takes it away from the file, the panel and the live level
    step(1, [this] { undo(); });
    wait_until([live_brushes, live_empty] { return live_brushes() == 0 && live_empty(); });
    step(1, [this, m, panel_brushes, file_brushes] {
        at_check(panel_brushes() == 0, "Undo takes the box out of the panel's list");
        at_check(file_brushes() == 0, "...and out of the file");
        at_check(undo_depth() == m->undo0,
                 "...and the undo stack is back where it was: " + std::to_string(undo_depth()));
        at_check(redo_depth() == 1, "...with one step to redo");
    });

    // ---- Redo puts it back
    step(1, [this] { redo(); });
    wait_until([live_brushes, live_built] { return live_brushes() == 1 && live_built(); });
    step(1, [this, m, panel_brushes, file_brushes] {
        at_check(panel_brushes() == 1 && file_brushes() == 1, "Redo puts the box back in the panel and the file");
        at_check(undo_depth() == m->undo0 + 1 && redo_depth() == 0, "...as one undo step again");
        ImGuiWindow* w = ImGui::FindWindowByName("Level");
        at_check(w != nullptr && w->Active, "the Level window is still drawn");
    });

    step(2, [this] {
        level_ = LevelUi{};
        showLevel_ = false;
        engine_->commands().call("scene.destroy", Json::object({{"id", kLevelEntity}}));
        undo_.clear();
        redo_.clear();
        dirty_ = false;
    });
}

// ------------------------------------------------------------------------------------------------------------------ L2 --
// The Level tool (level_tool.cpp): the entry points are driven with rays like the viewport casts (level space, the entity sits at the
// origin), the way section V1 drives the voxel tool. A box is drawn (rectangle, then height), a face is dragged, a plane clips and a
// room is hollowed: each is ONE command and ONE undo step, the file and the live LevelGeometry hold the result and Undo gives the
// document back exactly. A drag that would make an invalid brush says why and writes nothing, a cancelled gesture writes nothing, and
// a brush in a hidden group is not picked. Waits are on state, never on a count of frames.
void Editor::at_section_L2(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<L2State>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // The live LevelGeometry has read the panel's document and built it.
    auto live_synced = [this]() -> bool {
        const Entity e = world().find_by_id(kLevelEntity2);
        if (e.is_null() || !engine_ || !level_.doc) return false;
        const LevelGeometryCache::State* st = engine_->runtime_impl().levelGeometry.find(e);
        return st && st->hasDoc && st->error.empty() && st->doc == *level_.doc && st->pendingCells() == 0;
    };
    auto file_doc = [project_file]() -> std::optional<LevelDoc> {
        auto d = load_level_doc(project_file(kLevelPath2));
        if (!d.ok()) return std::nullopt;
        return std::move(d.value());
    };
    // A ray straight down at (x, z) and a horizontal one along -x or -z at height y: how the camera of the test looks at the level.
    struct Ray {
        Vec3 o, d;
    };
    const auto down = [](float x, float z) { return Ray{Vec3{x, 10.0f, z}, Vec3{0, -1, 0}}; };

    // ---- the document, the entity and the panel, the tool on in Draw box mode
    step(2, [this, m] {
        stop();
        level_ = LevelUi{};
        const CommandResult c =
            engine_->commands().call("level.create", Json::object({{"path", kLevelPath2}, {"overwrite", true}}));
        at_check(c.ok, "level.create makes the document of the section: " + c.error.dump());
        const CommandResult s = engine_->commands().call(
            "scene.spawn",
            Json::object(
                {{"name", kLevelEntity2},
                 {"id", kLevelEntity2},
                 {"components", Json::object({{"LevelGeometry", Json::object({{"document", kLevelPath2}})}})}}));
        at_check(s.ok, "scene.spawn makes the entity that shows it: " + s.error.dump());
        at_check(open_level_document(kLevelPath2), "the panel opens the document");
        showLevel_ = true;
        pendingFocus_ = "Level";
        level_.toolMode = LevelToolMode::Box;
        dirty_ = false;
        undo_.clear();
        redo_.clear();
        m->undo0 = undo_depth();
    });
    wait_until([this, live_synced] {
        ImGuiWindow* w = ImGui::FindWindowByName("Level");
        return w && w->Active && level_.doc && live_synced() && level_tool_active();
    });

    // ---- Esc takes a gesture back: nothing is written
    step(1, [this, down, file_doc] {
        const Ray a = down(1.0f, 1.0f), b = down(3.0f, 4.0f);
        at_check(level_tool_press(a.o, a.d), "a press on the ground starts the rectangle");
        at_check(level_.gesture.active && level_.gesture.mode == LevelToolMode::Box, "the Box gesture is open");
        level_tool_move(b.o, b.d);
        level_tool_cancel();
        at_check(!level_.gesture.active, "Esc drops the gesture");
        const auto f = file_doc();
        at_check(f && f->brushes.empty() && undo_depth() == 0, "...and nothing was written or pushed");
    });

    // ---- draw a box: the rectangle (1,1)-(3,4) on the ground, then the height 2
    step(1, [this, m, down] {
        const Ray a = down(1.0f, 1.0f), b = down(3.0f, 4.0f);
        at_check(level_tool_press(a.o, a.d), "a press on the ground starts the rectangle");
        level_tool_move(b.o, b.d);
        at_check(level_tool_release(), "the release of the rectangle goes on to the height");
        at_check(level_.gesture.active && level_.gesture.stage == 2, "the height stage is open");
        // a horizontal ray at y = 2 from +x: it comes closest to the line up from the middle of the rectangle at y = 2
        level_tool_move(Vec3{10.0f, 2.0f, 2.5f}, Vec3{-1, 0, 0});
        at_check(level_.gesture.brush.has_value(), "the preview is a box: " + level_.gesture.error);
        at_check(undo_depth() == m->undo0, "nothing is written before the click");
        at_check(level_tool_press(Vec3{10.0f, 2.0f, 2.5f}, Vec3{-1, 0, 0}),
                 "the click commits the box: " + level_.toolStatus);
        at_check(!level_.gesture.active, "the gesture ended");
        at_check(undo_depth() == m->undo0 + 1,
                 "the drawn box is ONE undo step: " + std::to_string(undo_depth() - m->undo0));
        at_check(level_.selected.size() == 1, "the new brush is selected");
    });
    wait_until([live_synced] { return live_synced(); });
    step(1, [this, m, file_doc] {
        const auto f = file_doc();
        at_check(f && f->brushes.size() == 1, "the file holds the box");
        if (!f || f->brushes.size() != 1) return;
        const LevelBounds bb = level_brush_bounds(f->brushes[0]);
        at_check(near_f(bb.min.x, 1.0f) && near_f(bb.max.x, 3.0f) && near_f(bb.min.z, 1.0f) && near_f(bb.max.z, 4.0f) &&
                     near_f(bb.min.y, 0.0f) && near_f(bb.max.y, 2.0f),
                 "the box is the rectangle with the height: x " + std::to_string(bb.min.x) + ".." +
                     std::to_string(bb.max.x) + " y " + std::to_string(bb.min.y) + ".." + std::to_string(bb.max.y) +
                     " z " + std::to_string(bb.min.z) + ".." + std::to_string(bb.max.z));
        m->before = std::make_shared<LevelDoc>(*f);
        level_.toolMode = LevelToolMode::Face;
    });

    // ---- drag the +x face from x = 3 to x = 5: ONE level.set_brush, the file and the live level change
    step(1, [this] {
        const Ray a{Vec3{10.0f, 1.0f, 2.5f}, Vec3{-1, 0, 0}};
        at_check(level_tool_press(a.o, a.d), "a press on the +x face starts a face drag: " + level_.toolStatus);
        at_check(level_.gesture.active && level_.gesture.pick.face == "+x", "the pick is the +x face");
        // from z = 10 looking along -z: the ray comes closest to the face's normal line 2 m further along +x
        level_tool_move(Vec3{5.0f, 1.0f, 10.0f}, Vec3{0, 0, -1});
        at_check(level_.gesture.preview != nullptr, "the drag has a preview: " + level_.gesture.error);
        at_check(level_tool_release(), "the release writes the edit");
    });
    wait_until([live_synced, this] {
        return live_synced() && level_.doc && level_brush_bounds(level_.doc->brushes[0]).max.x > 4.0f;
    });
    step(1, [this, m, file_doc] {
        const auto f = file_doc();
        at_check(f && f->brushes.size() == 1, "the file still holds one brush");
        if (!f || f->brushes.size() != 1) return;
        const LevelBounds bb = level_brush_bounds(f->brushes[0]);
        at_check(near_f(bb.min.x, 1.0f) && near_f(bb.max.x, 5.0f),
                 "the face moved to x = 5 and the opposite one stayed: " + std::to_string(bb.min.x) + ".." +
                     std::to_string(bb.max.x));
        at_check(undo_depth() == m->undo0 + 2, "the drag is ONE undo step: " + std::to_string(undo_depth() - m->undo0));
        at_check(level_.lastResult.is_object() && level_.lastResult.contains("fields"),
                 "a drag of one brush is level.set_brush (the rest of the file is kept)");
    });

    // ---- a drag into an invalid brush says why and writes nothing
    step(1, [this, m, file_doc] {
        const Ray a{Vec3{10.0f, 1.0f, 2.5f}, Vec3{-1, 0, 0}};
        at_check(level_tool_press(a.o, a.d), "a press on the moved +x face (x = 5)");
        level_tool_move(Vec3{-5.0f, 1.0f, 10.0f}, Vec3{0, 0, -1});  // 10 m back: the box would turn inside out
        at_check(level_.gesture.preview == nullptr && !level_.gesture.error.empty(),
                 "the model says why the brush would be invalid: " + level_.gesture.error);
        at_check(!level_tool_release(), "the release writes nothing");
        at_check(!level_.toolStatus.empty(), "...and the tool shows the teaching error");
        at_check(undo_depth() == m->undo0 + 2, "no undo step was pushed");
        const auto f = file_doc();
        at_check(f && level_brush_bounds(f->brushes[0]).max.x > 4.9f, "the file is as it was");
    });

    // ---- Undo gives the document before the drag back, byte for byte in the model's terms
    step(1, [this] { undo(); });
    wait_until([live_synced, this, m] { return live_synced() && level_.doc && *level_.doc == *m->before; });
    step(1, [this, m, file_doc] {
        const auto f = file_doc();
        at_check(f && *f == *m->before, "Undo puts the file back to the box before the drag");
        level_.toolMode = LevelToolMode::Clip;
    });

    // ---- clip: two clicks on the ground make the plane x = 2 (it contains the view direction, straight down)
    step(1, [this, m, down] {
        const std::size_t undo1 = undo_depth();
        level_.camForward = Vec3{0, -1, 0};  // the viewport sets it every frame; the press reads it in this same step
        const Ray a = down(2.0f, 0.0f), b = down(2.0f, 8.0f);
        at_check(level_tool_press(a.o, a.d), "the first click of the clip: " + level_.toolStatus);
        at_check(level_tool_press(b.o, b.d), "the second click of the clip: " + level_.toolStatus);
        at_check(level_.gesture.active && level_.gesture.stage == 2, "the plane is set");
        at_check(level_.gesture.preview != nullptr, "the preview shows what stays: " + level_.gesture.error);
        level_tool_flip();
        at_check(level_.gesture.keep == LevelClipKeep::Above && level_.gesture.preview != nullptr,
                 "Tab keeps the other side");
        level_tool_flip();
        at_check(level_.gesture.keep == LevelClipKeep::Below, "Tab again keeps the first side");
        at_check(undo_depth() == undo1, "nothing was written yet");
        at_check(level_tool_confirm(), "Enter cuts: " + level_.toolStatus);
        at_check(undo_depth() == undo1 + 1, "the cut is ONE undo step");
        at_check(level_.doc && !(*level_.doc == *m->before), "the document changed");
    });
    wait_until([live_synced] { return live_synced(); });
    step(1, [this] { undo(); });
    wait_until([live_synced, this, m] { return live_synced() && level_.doc && *level_.doc == *m->before; });
    step(1, [this, m, file_doc] {
        const auto f = file_doc();
        at_check(f && *f == *m->before, "Undo of the clip gives the box back");
        level_.toolMode = LevelToolMode::Hollow;
        level_.hollowThickness = 0.25f;
        level_.hollowOpenTop = false;
        level_.selected.clear();
        level_.selected.push_back(level_.doc->brushes[0].id);
        m->undo0 = undo_depth();
    });

    // ---- hollow: the selected box becomes a room
    step(1, [this, m] {
        at_check(level_tool_confirm(), "Enter hollows the selected box: " + level_.toolStatus);
        at_check(undo_depth() == m->undo0 + 1, "the hollow is ONE undo step");
        at_check(level_.doc && level_.doc->brushes.size() > 1, "the room has more brushes than the box");
    });
    wait_until([live_synced] { return live_synced(); });
    step(1, [this] { undo(); });
    wait_until([live_synced, this, m] { return live_synced() && level_.doc && *level_.doc == *m->before; });

    // ---- a brush in a hidden group is not picked, and a locked one is not either
    step(1, [this] {
        level_.toolMode = LevelToolMode::Select;
        level_.selected.clear();
        const Ray a{Vec3{2.0f, 10.0f, 2.5f}, Vec3{0, -1, 0}};
        at_check(level_tool_press(a.o, a.d) && level_.selected.size() == 1, "a click on the box selects it");
        at_check(level_run("level.group", Json::object({{"path", level_.openPath},
                                                        {"group", "hid"},
                                                        {"ids", Json::array({level_.doc->brushes[0].id})},
                                                        {"visible", false}})),
                 "the box goes into a hidden group");
        level_.selected.clear();
        at_check(!level_tool_pick(a.o, a.d, LevelToolMode::Select).has_value(), "the hidden brush is not picked");
        level_tool_press(a.o, a.d);
        at_check(level_.selected.empty(), "a click on it selects nothing");
        at_check(
            level_run("level.group",
                      Json::object({{"path", level_.openPath}, {"group", "hid"}, {"visible", true}, {"locked", true}})),
            "the group is shown and locked");
        at_check(!level_tool_pick(a.o, a.d, LevelToolMode::Select).has_value(), "a locked brush is not picked");
        at_check(
            level_run("level.group", Json::object({{"path", level_.openPath}, {"group", "hid"}, {"locked", false}})),
            "the group is unlocked");
        at_check(level_tool_pick(a.o, a.d, LevelToolMode::Select).has_value(), "and it is picked again");
    });

    // ---- the tool is off when the mode is Off and when the game runs
    step(1, [this] {
        level_.toolMode = LevelToolMode::Off;
        at_check(!level_tool_active(), "mode Off: the viewport is not the tool's");
        at_check(!level_tool_press(Vec3{2, 10, 2}, Vec3{0, -1, 0}), "...and a press does nothing");
    });

    step(2, [this] {
        level_ = LevelUi{};
        showLevel_ = false;
        engine_->commands().call("scene.destroy", Json::object({{"id", kLevelEntity2}}));
        undo_.clear();
        redo_.clear();
        dirty_ = false;
    });
}

}  // namespace fa::editor
