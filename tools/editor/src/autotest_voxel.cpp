// Autotest section V1: the Voxel panel's viewport tool (Panels > Voxel, voxel_tool.cpp). A 4 x 4 x 4 document made by voxel.create and
// opened in the panel. The tool is driven through its entry points with rays (voxel_tool_press / drag / release, the calls the mouse
// handler of the viewport makes): an Add stroke over two ground cells, a Paint, a Remove, a Box and an Extrude, each ONE undo entry and
// ONE command; the file is read again after each and compared with the cells the rays aim at. Undo and Redo give the same file back.
// An open stroke that is cancelled sends nothing, nothing starts while the game plays, and a ray that points at nothing says why. The
// ghost of the slice (the neighbouring layers) follows the document: a layer that is hidden leaves it (the 4a fix). Every mode is
// drawn for a few frames, panel and viewport overlay, and the panel is still there after them.
// The mouse itself is not injected: the rays are the ones the viewport would cast for those pixels.
#include <algorithm>
#include <memory>
#include <string>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/scene/voxel_doc.h"
#include "sokol_app.h"
#include "voxel_panel.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* kVoxelPath = "assets/voxels/v1.voxel.json";

// The document of the section: size 4, voxelSize 1, pivot (2, 0, 2): the cell (x, y, z) is the world box from (x - 2, y, z - 2) to
// (x - 1, y + 1, z - 1). A ray straight down over the middle of a column.
Vec3 above(int x, int z) { return Vec3{float(x) - 1.5f, 10.0f, float(z) - 1.5f}; }
const Vec3 kDown{0.0f, -1.0f, 0.0f};

// What the file says now, read from the disk (never from the panel's cache).
std::shared_ptr<VoxelDoc> read_doc(const std::string& file) {
    auto parsed = parse_voxel_doc(Json::parse(read_file(file), nullptr, false), file);
    if (!parsed.ok()) return nullptr;
    return std::make_shared<VoxelDoc>(std::move(*parsed));
}

int count_cells(const VoxelDoc& d, std::size_t layer = 0) {
    int n = 0;
    const VoxelGrid& g = d.grid(0, layer);
    for (int z = 0; z < d.size.z; ++z)
        for (int y = 0; y < d.size.y; ++y)
            for (int x = 0; x < d.size.x; ++x) n += g.get(x, y, z) != 0 ? 1 : 0;
    return n;
}

int cell_at(const VoxelDoc& d, int x, int y, int z, std::size_t layer = 0) {
    return int(d.grid(0, layer).get(x, y, z));
}

struct V1State {
    std::size_t undo0 = 0, depth = 0;
    std::shared_ptr<VoxelDoc> after;
};

}  // namespace

void Editor::at_section_V1(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<V1State>();
    // One stroke: press, a drag over more rays, release. The depth of the undo stack grows by one when `cells` says it must.
    auto stroke = [this, m](VoxelToolMode mode, bool opposite, int color, std::vector<Vec3> rays, std::size_t grows,
                            const char* what) {
        VoxelUi& u = voxel_;
        u.toolMode = mode;
        u.sel.color = color;
        const std::size_t before = undo_depth();
        at_check(!rays.empty() && voxel_tool_press(rays[0], kDown, opposite),
                 std::string(what) + ": the press starts a stroke: " + english(u.toolStatus));
        at_check(u.tool.active(), std::string(what) + ": the stroke is open while the button is down");
        at_check(undo_depth() == before, std::string(what) + ": an open stroke is not an undo step yet");
        for (std::size_t i = 1; i < rays.size(); ++i) voxel_tool_drag(rays[i], kDown);
        const bool sent = voxel_tool_release();
        at_check(sent == (grows > 0), std::string(what) + ": the release sends the stroke");
        at_check(!u.tool.active(), std::string(what) + ": ...and closes it");
        at_check(undo_depth() == before + grows,
                 std::string(what) + ": the stroke is ONE undo step: " + std::to_string(undo_depth() - before));
    };

    // ---- the document
    step(2, [this, m] {
        stop();
        voxel_forget_panel();
        const CommandResult c = engine_->commands().call(
            "voxel.create",
            Json::parse(std::string(R"({"path":")") + kVoxelPath +
                        R"(","size":[4,4,4],"voxelSize":1,"pivot":[2,0,2],"palette":["#ff0000","#00ff00"],)"
                        R"("overwrite":true})"));
        at_check(c.ok, "voxel.create makes the document of the section: " + c.error.dump());
        at_check(open_voxel_document(kVoxelPath), "the panel opens it");
        showVoxel_ = true;
        pendingFocus_ = "Voxel";
        dirty_ = false;
        m->undo0 = undo_depth();
    });
    step(4, [this] { pendingFocus_ = "Voxel"; });
    step(3, [this] {
        at_check(at_panel_rect("Voxel").has_value(), "the Voxel panel is drawn");
        at_check(voxel_.doc != nullptr && voxel_.doc->size.x == 4, "the panel holds the 4 x 4 x 4 document");
        at_check(!voxel_tool_active(),
                 "the tool is off until a mode is picked: the viewport selects entities as usual");
    });
    // The number keys pick the mode with the mouse over the viewport, also while the mode is Off (that is how the tool is turned on).
    step(3, [this] {
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE,
                     Vec2{vpImageMin_.x + vpImageSize_.x * 0.5f, vpImageMin_.y + vpImageSize_.y * 0.5f});
    });
    step(3, [this] {
        at_check(vpHovered_, "the mouse is over the viewport");
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_3);
    });
    step(2, [this] {
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_3);
        at_check(voxel_.toolMode == VoxelToolMode::Paint && voxel_tool_active(),
                 "the key 3 turns the tool on in Paint mode from Off");
        voxel_.sel.color = 2;
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_LEFT_BRACKET);
    });
    step(2, [this] {
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_BRACKET);
        at_check(voxel_.sel.color == 1, "[ steps the palette entry back");
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_1);
    });
    step(2, [this] {
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_1);
        at_check(voxel_.toolMode == VoxelToolMode::Add, "the key 1 picks Add");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE,
                     Vec2{2, 2});  // away from the viewport: the rest drives the tool by rays
    });
    step(3, [this] {
        at_check(voxel_tool_active(), "Add is on");
        showLevel_ = true;  // another panel comes to the front, in the Voxel panel's place
        pendingFocus_ = "Level";
    });
    step(3, [this] {
        // a panel nobody sees (a background tab) turns the tool off: the viewport selects entities again
        at_check(!voxel_tool_active(), "a Voxel panel behind another tab turns the tool off");
        showLevel_ = false;
        pendingFocus_ = "Voxel";
    });
    step(3, [this] { at_check(voxel_tool_active(), "...and on again when the panel is back in front"); });

    // ---- Add: two ground cells in one drag, (1, 0, 1) and (2, 0, 1), the second reached twice
    step(2, [this, stroke, project_file] {
        stroke(VoxelToolMode::Add, false, 1, {above(1, 1), above(1, 1), above(2, 1), above(2, 1)}, 1, "Add");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d != nullptr, "the file is a document after the stroke");
        if (!d) return;
        at_check(cell_at(*d, 1, 0, 1) == 1 && cell_at(*d, 2, 0, 1) == 1, "the file holds both cells with index 1");
        at_check(count_cells(*d) == 2, "...and nothing else: " + std::to_string(count_cells(*d)));
    });
    // Add on the top face of a voxel puts the new one on top of it.
    step(2, [this, stroke, project_file] {
        stroke(VoxelToolMode::Add, false, 2, {above(1, 1)}, 1, "Add on a face");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 1, 1, 1) == 2 && count_cells(*d) == 3,
                 "the new voxel sits on top of the one under the ray");
    });
    // Paint recolours and never adds: the ray over (1, 0, 1) hits the voxel at (1, 1, 1) now, so aim at the side of the column.
    step(2, [this, project_file] {
        const Vec3 side{-5.0f, 0.5f, -0.5f};  // a ray along +x at the row of the cell (1, 0, 1)
        VoxelUi& u = voxel_;
        u.toolMode = VoxelToolMode::Paint;
        u.sel.color = 2;
        const std::size_t before = undo_depth();
        at_check(voxel_tool_press(side, Vec3{1, 0, 0}, false),
                 "Paint: the press on a voxel starts a stroke: " + english(u.toolStatus));
        at_check(voxel_tool_release() && undo_depth() == before + 1, "Paint: one command, one undo step");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 1, 0, 1) == 2 && cell_at(*d, 2, 0, 1) == 1 && count_cells(*d) == 3,
                 "Paint changed the colour of the one voxel and added none");
    });
    // Remove takes the voxel under the ray: the top of the column (1, 1, 1).
    step(2, [this, stroke, project_file] {
        stroke(VoxelToolMode::Remove, false, 1, {above(1, 1)}, 1, "Remove");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 1, 1, 1) == 0 && cell_at(*d, 1, 0, 1) == 2 && count_cells(*d) == 2,
                 "Remove took the voxel under the ray, not the one below it");
    });
    // Shift (the opposite) turns Remove into Add: the cell in front of the face.
    step(2, [this, stroke, project_file] {
        stroke(VoxelToolMode::Remove, true, 1, {above(2, 1)}, 1, "Shift+Remove");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 2, 1, 1) == 1 && count_cells(*d) == 3, "Shift+Remove added in front of the face");
    });
    // Box: a row of four on the ground, from the corner (0, 0, 0) to (3, 0, 0), then a Box that carves it in the middle.
    step(2, [this, stroke, project_file] {
        stroke(VoxelToolMode::Box, false, 1, {above(0, 0), above(1, 0), above(3, 0)}, 1, "Box");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 0, 0, 0) == 1 && cell_at(*d, 3, 0, 0) == 1 && cell_at(*d, 1, 0, 0) == 1 &&
                     count_cells(*d) == 3 + 4,
                 "Box filled the four cells between its corners");
    });
    step(2, [this, stroke, project_file] {
        stroke(VoxelToolMode::Box, true, 1, {above(1, 0), above(2, 0)}, 1, "Shift+Box");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 1, 0, 0) == 0 && cell_at(*d, 2, 0, 0) == 0 && cell_at(*d, 3, 0, 0) == 1,
                 "Shift+Box carved the two cells between its corners");
    });
    // Extrude pushes the top face of (3, 0, 0) out by one layer.
    step(2, [this, stroke, project_file, m] {
        stroke(VoxelToolMode::Extrude, false, 1, {above(3, 0)}, 1, "Extrude");
        const auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 3, 1, 0) == 1, "Extrude grew the face by one layer");
        m->after = d;
        m->depth = undo_depth();
    });

    // ---- a stroke that is cancelled, a click on nothing, the game running
    step(2, [this] {
        VoxelUi& u = voxel_;
        const std::size_t before = undo_depth();
        u.toolMode = VoxelToolMode::Add;
        at_check(voxel_tool_press(above(0, 3), kDown, false) && u.tool.active(), "a stroke opens");
        voxel_tool_cancel();
        at_check(!u.tool.active() && !voxel_tool_release() && undo_depth() == before,
                 "cancelling an open stroke sends nothing and adds no undo step");
        at_check(!voxel_tool_press(Vec3{50, 10, 50}, kDown, false) && !u.toolStatus.empty(),
                 "a ray that points at nothing starts no stroke and the status says why: " + english(u.toolStatus));
        u.toolMode = VoxelToolMode::Remove;
        at_check(!voxel_tool_press(above(0, 3), kDown, false) && !u.toolStatus.empty() && undo_depth() == before,
                 "Remove on the empty ground has no target: " + english(u.toolStatus));
        u.toolMode = VoxelToolMode::Add;
        play_ = PlayState::Playing;
        at_check(!voxel_tool_active() && !voxel_tool_press(above(0, 3), kDown, false),
                 "the tool is read-only while the game plays");
        play_ = PlayState::Edit;
        at_check(voxel_tool_active(), "...and works again once it stopped");
    });

    // ---- Undo and Redo: each stroke goes back as one step and the file is the same as before
    step(2, [this, project_file, m] {
        undo();  // Extrude
        auto d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 3, 1, 0) == 0 && count_cells(*d) == count_cells(*m->after) - 1,
                 "Undo takes the Extrude back");
        at_check(voxel_.doc && cell_at(*voxel_.doc, 3, 1, 0) == 0, "...and the panel shows the file");
        redo();
        d = read_doc(project_file(kVoxelPath));
        at_check(d && cell_at(*d, 3, 1, 0) == 1 && count_cells(*d) == count_cells(*m->after), "Redo puts it back");
        at_check(undo_depth() == m->depth, "...on the same stack");
        while (undo_depth() > m->undo0) undo();
        d = read_doc(project_file(kVoxelPath));
        at_check(d && count_cells(*d) == 0,
                 "Undo of every stroke gives the empty document back: " + std::to_string(d ? count_cells(*d) : -1));
        while (undo_depth() < m->depth) redo();
        d = read_doc(project_file(kVoxelPath));
        bool same = d != nullptr;
        for (int z = 0; same && z < 4; ++z)
            for (int y = 0; same && y < 4; ++y)
                for (int x = 0; same && x < 4; ++x) same = cell_at(*d, x, y, z) == cell_at(*m->after, x, y, z);
        at_check(same, "Redo of every stroke gives the same cells as before");
    });

    // ---- the ghost of the slice follows the document: a hidden layer leaves it
    step(2, [this] {
        VoxelUi& u = voxel_;
        at_check(voxel_run("voxel.add_layer", voxel_add_layer_args(kVoxelPath, "top")), "a second layer");
        at_check(voxel_run("voxel.set", Json::parse(std::string(R"({"path":")") + kVoxelPath +
                                                    R"(","layer":1,"cells":[[3,3,3,2]]})")),
                 "a voxel on it");
        u.sel.layer = 0;
        u.sel.frame = 0;
        u.sel.sliceY = 3;
    });
    step(4, [this] {
        const VoxelUi& u = voxel_;
        const std::size_t i = 3 + 4 * 3;  // x + size.x * z of (3, 3, 3)
        at_check(u.ghostVersion == u.docVersion && u.ghost.size() == 16,
                 "the ghost was built from the document on screen");
        at_check(u.ghost.size() == 16 && int(u.ghost[i]) == 2, "the layer above shows in the ghost of layer 0");
        at_check(voxel_run("voxel.set_layer", voxel_set_layer_args(kVoxelPath, 1, "", 0)), "the layer is hidden");
    });
    step(4, [this] {
        const VoxelUi& u = voxel_;
        const std::size_t i = 3 + 4 * 3;
        at_check(u.ghostVersion == u.docVersion, "the ghost belongs to the document after the change");
        at_check(u.ghost.size() == 16 && int(u.ghost[i]) == 0, "a hidden layer is no longer in the ghost");
        // the selected layer is hidden: the tool refuses to start, with the reason (an Add could overwrite its cells)
        voxel_.sel.layer = 1;
        voxel_.toolMode = VoxelToolMode::Add;
        at_check(!voxel_tool_press(above(0, 0), kDown, false) &&
                     english(voxel_.toolStatus).find("hidden") != std::string::npos && !voxel_.tool.active(),
                 "a hidden selected layer starts no stroke and the status says so: " + english(voxel_.toolStatus));
        voxel_.sel.layer = 0;
        at_check(voxel_run("voxel.set_layer", voxel_set_layer_args(kVoxelPath, 1, "", 1)), "the layer is shown again");
    });
    step(4, [this] {
        const VoxelUi& u = voxel_;
        at_check(u.ghost.size() == 16 && int(u.ghost[3 + 4 * 3]) == 2 && u.ghostVersion == u.docVersion,
                 "shown again, it is back in the ghost");
    });

    // ---- every mode is drawn (panel and viewport overlay) and the window stays alive
    for (VoxelToolMode mode : {VoxelToolMode::Add, VoxelToolMode::Remove, VoxelToolMode::Paint, VoxelToolMode::Box,
                               VoxelToolMode::Extrude, VoxelToolMode::Off}) {
        step(3, [this, mode] {
            voxel_.toolMode = mode;
            voxel_.toolStatus = mode == VoxelToolMode::Paint ? toolui::literal_text("a status line") : toolui::Text();
            pendingFocus_ = "Voxel";
        });
    }
    step(3, [this] {
        voxel_.toolMode = VoxelToolMode::Add;
        voxel_.toolStatus = {};
        pendingFocus_ = "Voxel";
    });
    snap("editor_voxel_panel.png");
    step(3, [this] {
        const VoxelPanel* panel = voxel_panel();
        bool slice = false;
        if (panel != nullptr && shell_->shown("voxel"))
            for (const auto& [name, id] : panel->nodes())
                slice = slice || (name == "vox:canvas" && shell_->ui().find(id) != nullptr);
        at_check(slice, "the Voxel panel drew every mode");
        at_check(voxel_.preview.version == voxel_.docVersion || voxel_.preview.triangles() == 0 ||
                     voxel_.toolMode == VoxelToolMode::Off,
                 "the preview belongs to the document");
        voxel_forget_panel();
        showVoxel_ = false;
    });
}

}  // namespace fa::editor
