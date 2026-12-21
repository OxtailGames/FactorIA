// Autotest section L1: the Level panel (View > Level, level_panel.cpp) and its undo. A document made by level.create is opened in the
// panel, a LevelGeometry entity shows it, and a box is added the way the panel's Add brush button adds one (Editor::level_run with
// level_brush_args). The box must be listed by the panel, written to the file and built in the live LevelGeometry; it is ONE undo
// step: Undo takes it away from all three, Redo puts it back. Every wait is on state (the panel's document, the file, the live
// cache), never on a count of frames.
#include <memory>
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
            "scene.spawn", Json::object({{"name", kLevelEntity},
                                         {"id", kLevelEntity},
                                         {"components", Json::object({{"LevelGeometry",
                                                                       Json::object({{"document", kLevelPath}})}})}}));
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
        at_check(undo_depth() == m->undo0 + 1, "the added box is ONE undo step: " + std::to_string(undo_depth() - m->undo0));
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
        at_check(undo_depth() == m->undo0, "...and the undo stack is back where it was: " + std::to_string(undo_depth()));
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

}  // namespace fa::editor
