// Autotest sections L1, L2 and L5. L2 and L5 follow L1 in this file.
//
// Autotest section L1: the Blockout panel (Panels > Blockout, level_panel.cpp) and its undo. A document made by level.create is opened in the
// panel, a LevelGeometry entity shows it, and a box is added the way the panel's Add brush button adds one (Editor::level_run with
// level_brush_args). The box must be listed by the panel, written to the file and built in the live LevelGeometry; it is ONE undo
// step: Undo takes it away from all three, Redo puts it back. Every wait is on state (the panel's document, the file, the live
// cache), never on a count of frames.
#include <cmath>
#include <filesystem>
#include <memory>
#include <optional>
#include <string>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/runtime/internal/engine_impl.h"
#include "level_guides.h"
#include "level_model.h"
#include "level_panel.h"
#include "sokol_app.h"
#include "surface_pick.h"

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
    float turnW = 0.0f, turnD = 0.0f;  // the width and depth of the brush before the rotation
};

const char* kLevelPath5 = "assets/levels/l5.level.json";
const char* kLevelEntity5 = "l5level";
const char* kHeroEntity5 = "l5hero";
const char* kPivotEntity5 = "l5pivot";

struct L5State {
    std::size_t undo0 = 0;
    int finding = -1;          // the leak the section focuses
    std::uint64_t fixed0 = 0;  // the fixed step the game was at when Play from here started
    int reads = 0, pictures = 0;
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
        level_forget_panel();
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
    wait_until([this, live_brushes] { return at_panel_rect("Level") && level_.doc && live_brushes() == 0; });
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
        at_check(at_panel_rect("Level").has_value(), "the Blockout panel is still drawn");
    });

    // ---- the panel's other edits are ONE step each; a command that fails is no step; kit_fit is an edit of the scene only with apply "scene"
    step(1, [this, m] {
        const std::size_t u0 = undo_depth();
        level_.selected.clear();
        at_check(level_run("level.group", Json::object({{"path", level_.openPath},
                                                        {"group", "g1"},
                                                        {"ids", Json::array({level_.doc->brushes[0].id})}})),
                 "level.group (the Group button) runs");
        at_check(undo_depth() == u0 + 1, "...as ONE undo step");
        const std::size_t u1 = undo_depth();
        at_check(!level_run("level.group",
                            Json::object(
                                {{"path", level_.openPath}, {"group", "g2"}, {"ids", Json::array({"no-such-brush"})}})),
                 "a group of a brush that does not exist is refused");
        at_check(undo_depth() == u1, "...and a refused command pushes no undo step");
        at_check(!command_edits_scene("level.kit_fit", Json::object({{"apply", "none"}})) &&
                     !command_edits_scene("level.kit_fit", Json::object()),
                 "level.kit_fit without apply:scene writes no scene, so it is no scene edit");
        at_check(command_edits_scene("level.kit_fit", Json::object({{"apply", "scene"}})),
                 "level.kit_fit with apply:scene is a scene edit");
        // What only says what it would make leaves no Undo step either.
        at_check(!command_edits_scene("ragdoll.create", Json::object({{"entity", "hero"}, {"dryRun", true}})),
                 "ragdoll.create with dryRun is no scene edit");
        at_check(command_edits_scene("ragdoll.create", Json::object({{"entity", "hero"}})) &&
                     command_edits_scene("ragdoll.create", Json::object({{"entity", "hero"}, {"dryRun", false}})),
                 "ragdoll.create that makes the bodies is a scene edit");
        (void)m;
    });
    step(1, [this, project_file] {
        // the file goes away under the panel: the next edit says so instead of writing a half document
        std::error_code ec;
        std::filesystem::remove(std::filesystem::path(project_file(kLevelPath)), ec);
        const std::size_t u0 = undo_depth();
        LevelDoc d = *level_.doc;
        d.gridSize = 0.5f;
        at_check(!level_run_from("level.restore", level_replace_args(level_.openPath, d), *level_.doc),
                 "an edit of a level file that is gone is refused");
        at_check(undo_depth() == u0, "...and pushes no undo step");
        at_check(!level_.toolStatus.empty() || !toasts_.empty(), "...and says what happened");
    });

    step(2, [this] {
        level_forget_panel();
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
        level_forget_panel();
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
    wait_until(
        [this, live_synced] { return at_panel_rect("Level") && level_.doc && live_synced() && level_tool_active(); });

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
                 "the click commits the box: " + english(level_.toolStatus));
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
        at_check(level_tool_press(a.o, a.d),
                 "a press on the +x face starts a face drag: " + english(level_.toolStatus));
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
        at_check(level_tool_press(a.o, a.d), "the first click of the clip: " + english(level_.toolStatus));
        at_check(level_tool_press(b.o, b.d), "the second click of the clip: " + english(level_.toolStatus));
        at_check(level_.gesture.active && level_.gesture.stage == 2, "the plane is set");
        at_check(level_.gesture.preview != nullptr, "the preview shows what stays: " + level_.gesture.error);
        level_tool_flip();
        at_check(level_.gesture.keep == LevelClipKeep::Above && level_.gesture.preview != nullptr,
                 "Tab keeps the other side");
        level_tool_flip();
        at_check(level_.gesture.keep == LevelClipKeep::Below, "Tab again keeps the first side");
        at_check(undo_depth() == undo1, "nothing was written yet");
        at_check(level_tool_confirm(), "Enter cuts: " + english(level_.toolStatus));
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
        at_check(level_tool_confirm(), "Enter hollows the selected box: " + english(level_.toolStatus));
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

    // ---- Edge and Vertex aimed at the middle of a face say to aim at the edge or the corner; a real miss says there is no brush
    step(1, [this, down] {
        const Ray mid = down(2.0f, 2.5f), away = down(8.0f, 8.0f);
        level_.pixelWorld = level_.pixelAngle =
            0.0f;  // no camera numbers: the grab distance is 0.08 m, not pixels of the test's view
        level_.gesture = LevelGesture{};
        level_.toolMode = LevelToolMode::Edge;
        at_check(!level_tool_press(mid.o, mid.d) &&
                     english(level_.toolStatus).find("Aim at an edge") != std::string::npos,
                 "Edge mode on the middle of a face says to aim at an edge: " + english(level_.toolStatus));
        level_.toolMode = LevelToolMode::Vertex;
        at_check(!level_tool_press(mid.o, mid.d) &&
                     english(level_.toolStatus).find("Aim at a corner") != std::string::npos,
                 "Vertex mode on the middle of a face says to aim at a corner: " + english(level_.toolStatus));
        at_check(!level_tool_press(away.o, away.d) && english(level_.toolStatus).find("no brush") != std::string::npos,
                 "...and a ray that meets nothing says there is no brush: " + english(level_.toolStatus));
    });

    // ---- Move: the selected brush follows the mouse on the plane of the grabbed point, as ONE step
    step(1, [this, m, file_doc, down] {
        m->before = std::make_shared<LevelDoc>(*file_doc());
        m->undo0 = undo_depth();
        level_.toolMode = LevelToolMode::Move;
        level_.selected.clear();
        const Ray a = down(2.0f, 2.5f), b = down(4.0f, 2.5f);  // the top of the box, then 2 m along +x
        at_check(level_tool_press(a.o, a.d), "a press on the box starts a move: " + english(level_.toolStatus));
        level_tool_move(b.o, b.d);
        at_check(level_.gesture.preview != nullptr, "the move has a preview: " + level_.gesture.error);
        at_check(level_tool_release(), "the release writes the move: " + english(level_.toolStatus));
        at_check(undo_depth() == m->undo0 + 1, "the move is ONE undo step");
    });
    wait_until([live_synced, this] {
        return live_synced() && level_.doc && level_brush_bounds(level_.doc->brushes[0]).min.x > 2.5f;
    });
    step(1, [this, file_doc] {
        const auto f = file_doc();
        at_check(f && f->brushes.size() == 1, "the file holds the moved brush");
        if (!f || f->brushes.size() != 1) return;
        const LevelBounds bb = level_brush_bounds(f->brushes[0]);
        at_check(near_f(bb.min.x, 3.0f) && near_f(bb.max.x, 5.0f),
                 "the box moved 2 m along +x: " + std::to_string(bb.min.x));
        at_check(near_f(bb.min.y, 0.0f) && near_f(bb.min.z, 1.0f), "...and stayed on the ground and in z");
    });

    // ---- a file that changed between the press and the release is never overwritten (single brush: level.set_brush)
    step(1, [this, m, file_doc, down] {
        const auto before = file_doc();
        if (!before || before->brushes.size() != 1) {
            at_check(false, "the file holds the box before the stale drag");
            return;
        }
        m->before = std::make_shared<LevelDoc>(*before);
        m->undo0 = undo_depth();
        level_.toolMode = LevelToolMode::Move;
        const Ray a = down(4.0f, 2.5f), b = down(2.0f, 2.5f);
        at_check(level_tool_press(a.o, a.d), "a press on the moved box: " + english(level_.toolStatus));
        level_tool_move(b.o, b.d);
        // somebody else (the Console, an AI, another program) edits the file while the mouse button is down
        LevelBrush other = before->brushes[0];
        other.size.y += 1.0f;
        const CommandResult c =
            engine_->commands().call("level.set_brush", level_set_brush_args(level_.openPath, other));
        at_check(c.ok, "the other writer's edit runs: " + c.error.dump());
        at_check(!level_tool_release(), "the release is refused: the file is not the one the drag started from");
        at_check(undo_depth() == m->undo0, "...no undo step was pushed");
    });
    step(1, [this, m, file_doc] {
        const auto f = file_doc();
        at_check(f && f->brushes.size() == 1 && near_f(level_brush_bounds(f->brushes[0]).min.x, 3.0f) &&
                     f->brushes[0].size.y > m->before->brushes[0].size.y + 0.5f,
                 "the file keeps the other writer's edit and the drag's was not written");
    });
    wait_until([live_synced, this] { return live_synced() && level_.doc && level_.doc->brushes.size() == 1; });

    // ---- Rotate: a quarter turn about Y round the brush's centre, with the straight down rays of a top view
    step(1, [this, m, file_doc, down] {
        const auto before = file_doc();
        if (!before || before->brushes.size() != 1) {
            at_check(false, "the file holds the box before the rotation");
            return;
        }
        m->undo0 = undo_depth();
        const LevelBounds b0 = level_brush_bounds(before->brushes[0]);
        const float cx = (b0.min.x + b0.max.x) * 0.5f, cz = (b0.min.z + b0.max.z) * 0.5f;
        const float w0 = b0.max.x - b0.min.x, d0 = b0.max.z - b0.min.z;
        level_.toolMode = LevelToolMode::Rotate;
        level_.modAxis = -1;
        level_.selected.clear();
        const Ray a = down(cx + 1.0f, cz), b = down(cx, cz + 1.0f);
        at_check(level_tool_press(a.o, a.d), "a press on the brush starts a rotation: " + english(level_.toolStatus));
        level_tool_move(b.o, b.d);
        at_check(level_.gesture.preview != nullptr, "the rotation has a preview: " + level_.gesture.error);
        at_check(level_tool_release(), "the release writes the rotation: " + english(level_.toolStatus));
        at_check(undo_depth() == m->undo0 + 1, "the rotation is ONE undo step");
        m->before = std::make_shared<LevelDoc>(*before);
        m->turnW = w0;
        m->turnD = d0;
    });
    wait_until([live_synced, this, m] {
        if (!live_synced() || !level_.doc || level_.doc->brushes.size() != 1) return false;
        const LevelBounds bb = level_brush_bounds(level_.doc->brushes[0]);
        return std::fabs((bb.max.x - bb.min.x) - m->turnW) > 0.2f;
    });
    step(1, [this, m] {
        const LevelBounds bb = level_brush_bounds(level_.doc->brushes[0]);
        at_check(near_f(bb.max.x - bb.min.x, m->turnD, 0.05f) && near_f(bb.max.z - bb.min.z, m->turnW, 0.05f),
                 "a quarter turn swaps the width and the depth of the brush");
        undo();
    });
    wait_until(
        [live_synced, this, m] { return live_synced() && level_.doc && level_.doc->brushes == m->before->brushes; });

    // ---- the tool is off when the mode is Off and when the game runs
    step(1, [this] {
        level_.toolMode = LevelToolMode::Off;
        at_check(!level_tool_active(), "mode Off: the viewport is not the tool's");
        at_check(!level_tool_press(Vec3{2, 10, 2}, Vec3{0, -1, 0}), "...and a press does nothing");
    });

    step(2, [this] {
        level_forget_panel();
        showLevel_ = false;
        engine_->commands().call("scene.destroy", Json::object({{"id", kLevelEntity2}}));
        undo_.clear();
        redo_.clear();
        dirty_ = false;
    });
}

// ------------------------------------------------------------------------------------------------------------------ L5 --
// The character guides, Check and Play from here (level_guides_ui.cpp, play_from_here.cpp). A 10 x 4 x 10 block with a 9 x 3 x 9 room
// cut out of it and a 0.5 m doorway in the +x wall is shown by a LevelGeometry whose guide entity is a CharacterController3D (height 2,
// radius 0.5). The guides read that body; the document's own guides win and "Clear" gives it back; the capsule cast at the BUILT cells
// fits under the 3 m ceiling with height 2 and does not with height 3.5; Check runs on its own thread, lists the leak the doorway makes
// and goes stale when the document changes; Focus selects the finding's brushes; Play from here sets the player down where asked and
// Stop puts the edit scene back; with no player it says so and does not start. Waits are on state, never on a count of frames.
void Editor::at_section_L5(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<L5State>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto built = [this]() -> bool {
        const Entity e = world().find_by_id(kLevelEntity5);
        if (e.is_null() || !engine_ || !level_.doc) return false;
        const LevelGeometryCache::State* st = engine_->runtime_impl().levelGeometry.find(e);
        return st && st->hasDoc && st->error.empty() && st->doc == *level_.doc && st->pendingCells() == 0 &&
               !st->built.empty();
    };
    // The capsule of the current body standing at (x, z) on the floor of the room, cast at the cells the viewport shows.
    struct Fit {
        bool found = false, fits = false;
        float floorY = 0.0f, headroom = 0.0f;
    };
    auto fit_at = [this](float x, float z) {
        Fit out;
        const Entity lg = level_geometry_entity();
        if (lg.is_null()) return out;
        const SurfaceScene scene = collect_surface_scene(world(), lg);
        const LevelRayCast cast = [&scene](Vec3 o, Vec3 d) -> std::optional<float> {
            if (const auto h = cast_surface_scene(scene, o, d)) return h->t;
            return std::nullopt;
        };
        const auto floor = cast_surface_scene(scene, Vec3{x, 0.0f, z}, Vec3{0, -1, 0});  // from inside the room
        if (!floor) return out;
        const LevelCapsuleFit f = level_capsule_fit(cast, floor->point, level_body());
        out.found = true;
        out.fits = f.fits;
        out.floorY = floor->point.y;
        out.headroom = f.headroom;
        return out;
    };

    // ---- the document, the level entity, the guide entity and the panel
    step(2, [this, m] {
        stop();
        level_forget_panel();
        const CommandResult c =
            engine_->commands().call("level.create", Json::object({{"path", kLevelPath5}, {"overwrite", true}}));
        at_check(c.ok, "level.create makes the document of the section: " + c.error.dump());
        at_check(open_level_document(kLevelPath5), "the panel opens the document");
        auto add = [&](const char* id, Vec3 pos, Vec3 size, LevelBrushMode mode) {
            LevelBrush b = level_default_brush(LevelBrushKind::Box, mode, 0.25f);
            b.id = id;
            b.position = pos;
            b.size = size;
            at_check(level_run("level.add_brush", level_brush_args(level_.openPath, b)), std::string("add ") + id);
        };
        add("block", Vec3{0, 0, 0}, Vec3{10, 4, 10}, LevelBrushMode::Add);
        add("room", Vec3{0, 0, 0}, Vec3{9, 3, 9}, LevelBrushMode::Subtract);
        add("door", Vec3{4.75f, -0.4f, 0}, Vec3{1.5f, 2.2f, 0.5f}, LevelBrushMode::Subtract);
        const CommandResult s = engine_->commands().call(
            "scene.spawn",
            Json::object(
                {{"name", kLevelEntity5},
                 {"id", kLevelEntity5},
                 {"components", Json::object({{"LevelGeometry", Json::object({{"document", kLevelPath5}})}})}}));
        at_check(s.ok, "scene.spawn makes the entity that shows it: " + s.error.dump());
        const CommandResult h = engine_->commands().call(
            "scene.spawn",
            Json::object(
                {{"name", kHeroEntity5},
                 {"id", kHeroEntity5},
                 {"components", Json::object({{"CharacterController3D", Json::object({{"height", 2.0},
                                                                                      {"radius", 0.5},
                                                                                      {"stepOffset", 0.25},
                                                                                      {"slopeLimit", 40.0}})}})}}));
        at_check(h.ok, "scene.spawn makes the character: " + h.error.dump());
        const Entity hero = world().find_by_id(kHeroEntity5), lg = world().find_by_id(kLevelEntity5);
        at_check(!hero.is_null() && !lg.is_null(), "both entities exist");
        if (hero.is_null() || lg.is_null()) return;
        // the character hangs under a parent turned a quarter about Y, so Play from here must turn the world yaw into a local one
        const CommandResult pv =
            engine_->commands().call("scene.spawn", Json::object({{"name", kPivotEntity5}, {"id", kPivotEntity5}}));
        at_check(pv.ok, "scene.spawn makes the turned parent: " + pv.error.dump());
        const Entity pivot = world().find_by_id(kPivotEntity5);
        at_check(!pivot.is_null(), "the turned parent exists");
        if (pivot.is_null()) return;
        world().get<Transform>(pivot)->rotation.y = 90.0f;
        world().set_parent(hero, pivot);
        world().set_world_position(hero, Vec3{3.0f, -0.5f, 3.0f});
        world().get<LevelGeometry>(lg)->guideEntity = hero;
        showLevel_ = true;
        pendingFocus_ = "Level";
        dirty_ = false;
        m->undo0 = undo_depth();
    });
    wait_until([this, built] { return at_panel_rect("Level") && level_.doc && built(); });
    // the section starts closed and its header opens it: only then does the panel read the body for what it draws
    wait_until([this] { return at_visible("lev:guides"); });
    for (const auto type : {SAPP_EVENTTYPE_MOUSE_MOVE, SAPP_EVENTTYPE_MOUSE_DOWN, SAPP_EVENTTYPE_MOUSE_UP})
        step(3, [this, type] {
            const LevelPanel* panel = level_panel();
            if (panel != nullptr && !panel->guides_shown()) inject_mouse(type, at_widget("lev:guides"));
        });
    step(1, [this] {
        const LevelPanel* panel = level_panel();
        at_check(panel != nullptr && panel->guides_shown(), "a press on the header opens the guides");
    });

    // ---- the body: the guide entity gives it, the capsule fits under the 3 m ceiling
    step(1, [this, fit_at] {
        const LevelBody b = level_body();
        at_check(near_f(b.height, 2.0f) && b.heightFrom == LevelBodySource::GuideEntity,
                 "the height is the guide entity's");
        at_check(near_f(b.radius, 0.5f) && b.radiusFrom == LevelBodySource::GuideEntity,
                 "the radius is the guide entity's");
        at_check(near_f(b.stepHeight, 0.25f) && near_f(b.slopeLimit, 40.0f),
                 "the step and the slope are the guide entity's");
        at_check(near_f(b.jumpHeight, 1.2f) && b.jumpHeightFrom == LevelBodySource::Default, "the jump is the default");
        at_check(play_character() == world().find_by_id(kHeroEntity5), "Play from here would move the guide entity");
        const Fit f = fit_at(0.0f, 0.0f);
        at_check(f.found && near_f(f.floorY, -1.5f, 0.02f), "the cast finds the floor of the room at y = -1.5");
        at_check(f.fits && f.headroom > 2.9f && f.headroom < 3.1f,
                 "a 2 m body fits under the 3 m ceiling: headroom " + std::to_string(f.headroom));
    });

    // ---- the document's own guides win; Clear gives the scene's body back; each is ONE undo step
    step(1, [this, m] {
        LevelGuides g;
        g.height = 3.5f;
        LevelDoc d = *level_.doc;
        d.guides = g;
        at_check(level_run("level.restore", level_replace_args(level_.openPath, d)), "the guides are written");
        at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step: " + std::to_string(undo_depth() - m->undo0));
    });
    wait_until([this, built] {
        return built() && level_.doc && level_.doc->guides && level_.doc->guides->height.has_value();
    });
    step(1, [this, fit_at] {
        const LevelBody b = level_body();
        at_check(near_f(b.height, 3.5f) && b.heightFrom == LevelBodySource::Document, "the document's height wins");
        at_check(near_f(b.radius, 0.5f) && b.radiusFrom == LevelBodySource::GuideEntity,
                 "a number the document does not set still comes from the guide entity");
        const Fit f = fit_at(0.0f, 0.0f);
        at_check(f.found && !f.fits,
                 "a 3.5 m body does not fit under the 3 m ceiling: headroom " + std::to_string(f.headroom));
        const LevelDoc cleared = level_set_guide(*level_.doc, "height", std::nullopt);
        at_check(level_run("level.restore", level_replace_args(level_.openPath, cleared)),
                 "Clear takes the height out");
    });
    wait_until([this, built] { return built() && level_.doc && level_.doc->guides && !level_.doc->guides->height; });
    step(1, [this, fit_at] {
        const LevelBody b = level_body();
        at_check(near_f(b.height, 2.0f) && b.heightFrom == LevelBodySource::GuideEntity,
                 "Clear gives the guide entity's height back");
        const Fit f = fit_at(0.0f, 0.0f);
        at_check(f.found && f.fits, "...and the capsule fits again");
    });

    // ---- Check runs on its own thread and finds the doorway's leak
    step(1, [this] {
        at_check(!level_check_running() && !level_.checkJob, "no check has run yet");
        level_check_start();
        at_check(level_.checkJob != nullptr, "Check starts a job");
    });
    wait_until([this] { return level_.checkJob && !level_check_running(); });
    step(1, [this, m] {
        const LevelCheckJob* job = level_.checkJob.get();
        at_check(job && job->ok, "the check ran: " + (job ? job->error : std::string("no job")));
        if (!job || !job->ok) return;
        at_check(near_f(job->body.radius, 0.5f) && near_f(job->options.radius, 0.5f),
                 "it measured with the body the guides show");
        int leaks = 0;
        for (std::size_t i = 0; i < job->report.findings.size(); ++i)
            if (job->report.findings[i].kind == LevelCheckKind::Leak) {
                ++leaks;
                if (m->finding < 0) m->finding = int(i);
            }
        at_check(leaks >= 1, "the doorway narrower than the body is a leak: " +
                                 std::to_string(job->report.findings.size()) + " findings");
        at_check(!level_check_stale(), "the result is current");
        if (m->finding < 0) return;
        level_.selected.clear();
        level_focus_finding(m->finding);
        at_check(level_.checkFocus == m->finding, "Focus marks the finding");
        at_check(!level_.selected.empty(), "...and selects the brushes it names");
        at_check(undo_depth() == m->undo0 + 2, "a check writes nothing: " + std::to_string(undo_depth() - m->undo0));
    });
    // an edit makes the result stale
    step(1, [this] {
        LevelDoc d = level_set_guide(*level_.doc, "reach", 5.0f);
        at_check(level_run("level.restore", level_replace_args(level_.openPath, d)), "the reach is edited");
    });
    wait_until([this] { return level_.doc && level_.doc->guides && level_.doc->guides->reach > 4.5f; });
    step(1, [this] { at_check(level_check_stale(), "a changed document marks the result out of date"); });

    // ---- The menu of the right button and the hint over the scene are the toolkit's
    step(2, [this] {
        atMouse_ = Vec2{vpImageMin_.x + vpImageSize_.x * 0.5f, vpImageMin_.y + vpImageSize_.y * 0.5f};
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_);
    });
    // Shown, and in the toolkit's tree (the frame after).
    wait_until([this] { return sceneTip_.shown && !shell_->ui().find(toolui::Role::Tooltip, "").empty(); });
    step(2, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, atMouse_, 1); });
    step(3, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, atMouse_, 1); });
    wait_until([this] { return at_visible("menu:play-from-here"); });
    step(1, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
    step(1, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    wait_until([this] { return !playHere_.open; });
    // A still scene keeps the outlines it has: nothing is read from the world or worked out again.
    step(3, [this, m] {
        at_check(showColliders_, "the outlines of the colliders are on");
        m->reads = worldLayer_.reads();
        m->pictures = worldLayer_.pictures();
    });
    step(20, [this, m] {
        at_check(
            worldLayer_.reads() == m->reads && worldLayer_.pictures() == m->pictures,
            "a still scene is neither read nor worked out again: " + std::to_string(worldLayer_.reads() - m->reads) +
                " reads, " + std::to_string(worldLayer_.pictures() - m->pictures) + " pictures in 20 frames");
    });
    // An orbit around a selection moves the camera only: the outlines are put on the screen again, never read again.
    step(2, [this] {
        select_ids({kHeroEntity5}, kHeroEntity5);
        atMods_ = SAPP_MODIFIER_ALT;
        atMouse_ = Vec2{vpImageMin_.x + vpImageSize_.x * 0.3f, vpImageMin_.y + vpImageSize_.y * 0.3f};
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_LEFT_ALT);
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_);
    });
    step(3, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, atMouse_); });
    step(3, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_ + Vec2{30, 6}); });
    step(3, [this, m] {
        m->reads = worldLayer_.reads();
        m->pictures = worldLayer_.pictures();
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_ + Vec2{60, 12});
    });
    step(3, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, atMouse_ + Vec2{90, 18}); });
    step(3, [this, m] {
        at_check(worldLayer_.pictures() > m->pictures && worldLayer_.reads() == m->reads,
                 "an orbit reads nothing again: " + std::to_string(worldLayer_.reads() - m->reads) + " reads, " +
                     std::to_string(worldLayer_.pictures() - m->pictures) + " pictures");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, atMouse_ + Vec2{90, 18});
    });
    step(3, [this] {
        atMods_ = 0;
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_ALT);
        view_camera_set_free(false);
        select_ids({}, "");
    });

    // ---- Play from here: the character is set down where asked, Stop gives the edit scene back
    step(1, [this, m] {
        undo_.clear();
        redo_.clear();
        at_check(play_from(Vec3{0, -1.5f, 0}, 90.0f), "Play from here starts");
        at_check(play_ == PlayState::Playing, "the game is running");
        const Entity hero = world().find_by_id(kHeroEntity5);
        at_check(!hero.is_null(), "the character is in the running scene");
        if (hero.is_null()) return;
        const Vec3 p = world().world_position(hero);
        at_check(near_f(p.x, 0.0f, 0.02f) && near_f(p.z, 0.0f, 0.02f),
                 "it stands at the point: x " + std::to_string(p.x) + " z " + std::to_string(p.z));
        at_check(near_f(p.y, -1.5f + 1.0f + 0.02f, 0.02f),
                 "its feet are on the floor (origin 1 m over them): y " + std::to_string(p.y));
        // the yaw is asked in the WORLD: a parent that is turned must not change where the character faces
        const Vec3 fwd = world().world_matrix(hero).transform_dir(Vec3{0, 0, 1});
        at_check(near_f(fwd.x, 1.0f, 0.02f) && near_f(fwd.z, 0.0f, 0.02f),
                 "it faces the asked way (yaw 90 is +x): " + std::to_string(fwd.x) + ", " + std::to_string(fwd.z));
        m->fixed0 = engine_->fixed_step_index();
    });
    // the character stays on the floor once the physics has run (not after an arbitrary number of frames)
    wait_until([this, m] { return engine_ && engine_->fixed_step_index() >= m->fixed0 + 30; });
    step(1, [this] {
        const Entity hero = world().find_by_id(kHeroEntity5);
        at_check(!hero.is_null(), "the character is still in the running scene");
        if (hero.is_null()) return;
        const Vec3 p = world().world_position(hero);
        at_check(p.y > -1.5f + 0.5f && p.y < -1.5f + 1.6f,
                 "the character stands on the floor after 30 physics steps: y " + std::to_string(p.y));
    });
    step(2, [this] {
        stop();
        at_check(play_ == PlayState::Edit, "Stop ends the game");
        const Entity hero = world().find_by_id(kHeroEntity5);
        at_check(!hero.is_null(), "the character is back in the edit scene");
        if (hero.is_null()) return;
        const Vec3 p = world().world_position(hero);
        at_check(near_f(p.x, 3.0f) && near_f(p.y, -0.5f) && near_f(p.z, 3.0f), "...where the edit scene had it");
    });

    // ---- no player: it says so and does not start
    step(2, [this] {
        engine_->commands().call("scene.destroy", Json::object({{"id", kHeroEntity5}}));
        at_check(play_character().is_null(), "no character is left");
        at_check(!play_from(Vec3{0, -1.5f, 0}, 0.0f), "Play from here without a player does nothing");
        at_check(play_ == PlayState::Edit, "...and the game did not start");
        at_check(!toasts_.empty() && english(toasts_.back().text).find("player") != std::string::npos,
                 "...and says what to add");
    });

    step(2, [this] {
        stop();
        level_forget_panel();
        showLevel_ = false;
        engine_->commands().call("scene.destroy", Json::object({{"id", kLevelEntity5}}));
        engine_->commands().call("scene.destroy", Json::object({{"id", kPivotEntity5}}));
        undo_.clear();
        redo_.clear();
        dirty_ = false;
    });
}

}  // namespace fa::editor
