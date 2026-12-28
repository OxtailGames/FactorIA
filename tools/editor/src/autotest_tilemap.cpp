// Autotest section TM: the Tilemap tool (Panels > Tilemap tool, tilemap_tool.cpp) and its palette (tilemap_palette.cpp). A 2D scene with a
// map of three layers under one parent (a ground layer with a tileset picture, a logic layer whose rules dress its own tiles, an
// isometric layer); the mouse is injected over the viewport at the screen points of cells, so the tool finds the cell the way a user's
// mouse does. A brush stroke, a line, a rectangle, a flood fill, a stamp copied from the map and turned, the eraser and the picker each
// change exactly the cells they should, and are ONE undo step whose Undo and Redo give back the tiles exactly; a locked layer is not
// painted (but can be copied); Esc drops a stroke, also with Ctrl held; a logic stroke is dressed by the rules in the same frame (the
// editor's own hook after the command, no manual update) and undoes in one step; a stroke on an isometric map lands on the cells under
// the mouse; the palette cuts the tileset picture, a click picks a tile, a drag picks a block as a stamp, and it names the marked tiles.
#include <algorithm>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "autotest_common.h"
#include "brush_view.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "fa/scene/tilemap.h"
#include "imgui.h"
#include "imgui_internal.h"
#include "shell.h"
#include "sokol_app.h"
#include "tool_sections.h"

namespace fa::editor {

using namespace at_support;

namespace {

std::string flat_tiles(int count) {
    std::string s = "[";
    for (int i = 0; i < count; ++i) s += (i ? ",-1" : "-1");
    return s + "]";
}

std::string tm_scene() {
    return std::string(R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "tm_camera", "components": { "Transform": { "position": [0, 0, 0] },
        "Camera": { "projection": "orthographic", "orthoSize": 100, "primary": true } } },
    { "id": "tm_world", "components": { "Transform": { "position": [0, 0, 0] } }, "children": [
      { "id": "tm_ground", "name": "Ground", "components": { "Transform": { "position": [-120, 80, 0] }, "Tilemap": {
          "tileset": "assets/tm_tiles.png", "tileSize": [16, 16], "width": 8, "height": 4, "layer": 0,
          "tiles": )") +
           flat_tiles(32) + R"(,
          "solidTiles": [2], "tileShapes": [ { "tile": 4, "shapes": [ { "rect": [0, 0, 16, 8] } ] } ],
          "tileAnimations": [ { "tile": 3, "frames": [ { "tile": 3, "ms": 200 }, { "tile": 7, "ms": 200 } ] } ] } } },
      { "id": "tm_logic", "name": "Logic", "components": { "Transform": { "position": [-120, -10, 0] }, "Tilemap": {
          "tileset": "assets/tm_tiles.png", "tileSize": [16, 16], "width": 8, "height": 4, "layer": 1,
          "tiles": )" +
           flat_tiles(32) + R"(,
          "rules": { "values": { "ground": 1, "wall": 2 }, "seed": 1, "auto": true,
                     "rules": [ { "name": "wall", "pattern": ["wall"], "tiles": [5] } ] } } } },
      { "id": "tm_iso", "name": "Iso", "components": { "Transform": { "position": [60, 40, 0] }, "Tilemap": {
          "tileset": "assets/tm_tiles.png", "tileSize": [32, 16], "projection": "isometric", "width": 4, "height": 4, "layer": 2,
          "tiles": )" +
           flat_tiles(16) + R"( } } }
    ] }
  ]
})";
}

struct TmState {
    std::vector<int> before, after;  // the tiles (or logic values) of the layer under test around one stroke
    std::size_t undo0 = 0;
    int strokes0 = 0, picks0 = 0, size0 = 0;
};

}  // namespace

void Editor::at_section_TM(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<TmState>();
    // The tiles (or the logic values) of a layer, row by row.
    auto grid = [this](const std::string& id, bool logic = false) {
        std::vector<int> out;
        const Tilemap* tm = world().get<Tilemap>(world().find_by_id(id));
        if (!tm) return out;
        const TilemapSize sz = tilemap_size(*tm);
        for (int r = 0; r < sz.height; ++r)
            for (int c = 0; c < sz.width; ++c)
                out.push_back(logic ? tilemap_logic_at(*tm, sz, c, r) : tilemap_tile_at(*tm, sz, c, r));
        return out;
    };
    auto at_cell = [](const std::vector<int>& g, int col, int row, int width = 8) {
        return g[std::size_t(row) * std::size_t(width) + std::size_t(col)];
    };
    // Where the middle of cell (col, row) of a layer is in the window.
    auto cell_pt = [this](const std::string& id, int col, int row) {
        const Entity e = world().find_by_id(id);
        const Tilemap* tm = world().get<Tilemap>(e);
        const Vec2 c = tilemap_cell_center(*tm, col, row);
        const ImVec2 p = ViewMap{engine_->renderer(), vpImageMin_, vpImageSize_}.to_screen(
            world().world_matrix(e).transform_point(Vec3{c.x, c.y, 0.0f}));
        // Layers that reach past the viewport image make a click land on the toolbar or the panel: say so instead of failing later.
        at_check(p.x >= vpImageMin_.x && p.y >= vpImageMin_.y && p.x <= vpImageMin_.x + vpImageSize_.x &&
                     p.y <= vpImageMin_.y + vpImageSize_.y,
                 "cell " + std::to_string(col) + "," + std::to_string(row) + " of '" + id +
                     "' is inside the viewport image (at " + std::to_string(int(p.x)) + "," + std::to_string(int(p.y)) +
                     "; the window needs an aspect of 1.2 or wider)");
        return Vec2{p.x, p.y};
    };
    auto key = [this, &step](int code) {
        step(2, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, code); });
        step(3, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_UP, code); });
    };
    auto hold_ctrl = [this, &step](bool down) {
        step(2, [this, down] {
#if defined(__APPLE__)
            atMods_ = down ? SAPP_MODIFIER_SUPER : 0;
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_SUPER);
#else
            atMods_ = down ? SAPP_MODIFIER_CTRL : 0;
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_CONTROL);
#endif
        });
    };
    // The mouse down on a cell, dragged to another and let go (the same cell: a click).
    auto drag = [this, &step, cell_pt](const std::string& id, int c0, int r0, int c1, int r1, bool live = true) {
        step(2, [this, cell_pt, id, c0, r0] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, cell_pt(id, c0, r0)); });
        step(3, [this, c0, r0] {
            at_check(vpHovered_, "the mouse is over the viewport (no panel covers it)");
            at_check(tilemap_tool_active() && tilemap_.hasCell && tilemap_.cell == CellPos{c0, r0},
                     "the tool finds the cell under the mouse (" + std::to_string(c0) + ", " + std::to_string(r0) +
                         "): tool " + (tilemap_tool_active() ? "on" : "off") + ", cell " +
                         std::to_string(tilemap_.cell.col) + ", " + std::to_string(tilemap_.cell.row));
        });
        step(2, [this, cell_pt, id, c0, r0] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, cell_pt(id, c0, r0)); });
        step(3, [this, cell_pt, id, c1, r1] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, cell_pt(id, c1, r1)); });
        step(3, [this, cell_pt, id, c1, r1] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, cell_pt(id, c1, r1)); });
        step(2, [this, live] {
            if (!live) return;  // the picker and a locked layer start no stroke
            at_check(tilemap_.stroke.active, "the stroke is live while the button is down");
            at_check(tilemap_.ghostCells > 0 || tilemap_.mode == TilemapMode::Select,
                     "the ghost tiles of the stroke are drawn");
        });
        step(2, [this, cell_pt, id, c1, r1] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, cell_pt(id, c1, r1)); });
        step(4, [] {});
    };
    auto begin_stroke_check = [this, m, grid](const std::string& id, bool logic = false) {
        m->before = grid(id, logic);
        m->undo0 = undo_depth();
        m->strokes0 = tilemap_.strokes;
    };
    // After a stroke: one more stroke, ONE undo step, and Undo and Redo give the tiles back exactly.
    auto undo_redo = [this, &step, m, grid](const std::string& id, const std::string& what, bool logic = false) {
        step(3, [this, m, grid, id, what, logic] {
            m->after = grid(id, logic);
            at_check(tilemap_.strokes == m->strokes0 + 1, what + ": the stroke was sent");
            at_check(undo_depth() == m->undo0 + 1, what + ": it is ONE undo step (" + std::to_string(undo_depth()) +
                                                       " from " + std::to_string(m->undo0) + ")");
            at_check(m->after != m->before, what + ": it changed the map");
            undo();
        });
        step(3, [this, m, grid, id, what, logic] {
            at_check(grid(id, logic) == m->before, what + ": Undo gives back the exact cells");
            at_check(undo_depth() == m->undo0 && redo_depth() == 1, what + ": ...and the redo stack holds the stroke");
            redo();
        });
        step(3, [this, m, grid, id, what, logic] {
            at_check(grid(id, logic) == m->after, what + ": Redo gives the same cells");
            at_check(undo_depth() == m->undo0 + 1 && redo_depth() == 0,
                     what + ": ...and the undo stack holds it again");
        });
    };

    // Where the middle of tile `index` of the palette is in the window: the picture of the section is 4 x 2 tiles.
    auto tile_pt = [this](int index) {
        const Tilemap* tm = world().get<Tilemap>(world().find_by_id("tm_ground"));
        ToolTileset set;
        set.width = 64;
        set.height = 32;
        TilemapHost host;
        host.state = &tilemap_;
        host.map = tm;
        host.tileset = &set;
        const TilemapPaletteView& view = toolSections_->tilemap.palette();
        const std::optional<Vec2> at = tm ? view.tile_middle(host, index) : std::nullopt;
        const toolui::Node* node = shell_->ui().find(view.canvas_id());
        at_check(at && node, "tile " + std::to_string(index) + " is in the palette's picture");
        if (!at || !node) return Vec2{-100, -100};
        const float scale = shell_->ui().scale();
        const Vec2 p{node->rect.x + at->x * scale, node->rect.y + at->y * scale};
        const bool shown = node->shown && p.y >= node->clip.y && p.y < node->clip.y + node->clip.h;
        // What a pick shows above the palette pushes it down: scrolled back, then the step runs again (as at_widget).
        if (!shown && atInStep_ && atScrollTo_ != "tm:palette") {
            atScrollTo_ = "tm:palette";
            atStepRetry_ = true;
            toolui::NodeIndex clipped = toolui::kNoNode;
            if (shell_->ui().scroll_into_view(view.canvas_id(), &clipped) && clipped == toolui::kNoNode)
                shell_->ui().invalidate();
            return Vec2{-100, -100};
        }
        at_check(shown, "tile " + std::to_string(index) + " of the palette is on screen");
        return Vec2{p.x / dpi_, p.y / dpi_};
    };
    auto click_tile = [this, &step, tile_pt](int index) {
        step(2, [this, tile_pt, index] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, tile_pt(index)); });
        step(2, [this, tile_pt, index] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, tile_pt(index)); });
        step(2, [this, tile_pt, index] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, tile_pt(index)); });
    };

    // ---- the scene: three layers under one parent, a tileset picture of 4 x 2 tiles of 16 pixels
    step(2, [this, project_file] {
        stop();
        Image pic;
        pic.width = 64;
        pic.height = 32;
        pic.rgba.assign(std::size_t(64) * 32 * 4, 255);
        for (int y = 0; y < 32; ++y)
            for (int x = 0; x < 64; ++x) {
                const int tile = (y / 16) * 4 + x / 16;
                std::uint8_t* p = &pic.rgba[(std::size_t(y) * 64 + std::size_t(x)) * 4];
                p[0] = std::uint8_t(40 + tile * 25);
                p[1] = std::uint8_t(((x % 16) < 8) == ((y % 16) < 8) ? 200 : 90);
                p[2] = std::uint8_t(220 - tile * 25);
                p[3] = 255;
            }
        const Result<void> saved = save_png(pic, project_file("assets/tm_tiles.png"));
        at_check(saved.ok(), "the tileset picture of the section is written");
        write_file(project_file(scenePath_), tm_scene());
        reload_scene_from_disk();
        select_id("tm_ground");
        tilemap_ = TilemapUi{};
        open_panel("inspector");                               // the tool is a section of it
        shell_->store().set_setting("tilePaletteHeight", 80);  // the whole picture stays in a low window
        dirty_ = false;
    });
    step(4, [] {});
    step(3, [this] { at_check(at_visible("tm:section"), "the Inspector shows the Tilemap tool section"); });
    snap("editor_tilemap_section.png");
    step(3, [this] {
        at_check(at_visible("tm:mode:brush") && at_visible("tm:mode:line") && at_visible("tm:mode:fill") &&
                     at_visible("tm:layer:0") && at_visible("tm:layer:2") && at_visible("tm:lock:0") &&
                     at_visible("tm:eye:0"),
                 "the section lists the modes and the three layers with their eyes and locks");
        at_check(!tilemap_tool_active() && tilemap_.mode == TilemapMode::Off,
                 "no mode is on yet: the viewport keeps the gizmo");
        const TilemapPaletteMarks& marks = tilemap_.paletteMarks;
        at_check(marks.animations.size() == 1 && marks.solid.count(2) == 1 && marks.shapes.count(4) == 1,
                 "the palette read the animated, solid and shaped tiles");
    });
    // The section is longer than the Inspector: the palette is scrolled into view first (at_widget scrolls to what it names).
    step(2, [this] { (void)at_widget("tm:palette"); });
    step(4, [this] { at_check(at_shown("tm:palette"), "the palette shows the tileset picture"); });
    // its animated tile plays only in a window that has the focus
    step(2, [this] {
        for (const sapp_event_type type : {SAPP_EVENTTYPE_FOCUSED, SAPP_EVENTTYPE_UNFOCUSED, SAPP_EVENTTYPE_FOCUSED}) {
            sapp_event ev{};
            ev.type = type;
            on_event(&ev);
            cancel_wake("preview");
            update_tool_sections();
            const bool focused = type == SAPP_EVENTTYPE_FOCUSED;
            at_check(wakes_.asked("preview") == focused,
                     focused ? "the palette's animation asks for its next frame" : "...and not without the focus");
        }
    });

    // ---- the palette: a click picks a tile, a drag picks a block, the flips are set next to it
    step(2, [this, m] { m->picks0 = tilemap_.palettePicks; });
    click_tile(5);
    step(4, [this, m] {
        at_check(tilemap_.tile == 5 && tilemap_.palettePicks == m->picks0 + 1,
                 "a click on tile 5 of the palette picks it (tile " + std::to_string(tilemap_.tile) + ")");
        at_check(tilemap_.mode == TilemapMode::Brush && tilemap_tool_active(), "...and a mode that paints is on");
    });
    step(2, [this, tile_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, tile_pt(6)); });
    step(4, [this] {
        at_check(tilemap_.paletteHover == 6,
                 "the palette reports the tile under the mouse (" + std::to_string(tilemap_.paletteHover) + ")");
    });
    step(2, [this, tile_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, tile_pt(1)); });
    step(2, [this, tile_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, tile_pt(1)); });
    step(3, [this, tile_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, tile_pt(6)); });
    step(3, [this, tile_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, tile_pt(6)); });
    step(2, [this, tile_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, tile_pt(6)); });
    step(4, [this] {
        at_check(tilemap_.stamp.w == 2 && tilemap_.stamp.h == 2 &&
                     tilemap_.stamp.tiles == std::vector<int>({1, 2, 5, 6}),
                 "a drag from tile 1 to tile 6 picks a block of 2 x 2 tiles as the stamp");
        at_check(tilemap_.mode == TilemapMode::Stamp, "...and the Stamp mode is on");
    });
    click_tile(5);
    step(4, [this] {
        at_check(tilemap_.mode == TilemapMode::Brush && tilemap_.tile == 5,
                 "a click on a tile after a block goes back to the brush");
        at_check(!vpHovered_ && !vpFocused_, "the keyboard is on the section, not on the viewport");
    });
    key(SAPP_KEYCODE_X);
    step(2, [this] {
        at_check(tilemap_.tile != 5 && tile_index(tilemap_.tile) == 5,
                 "X after a press on the palette mirrors the tile");
    });
    key(SAPP_KEYCODE_X);
    step(2, [this] { at_check(tilemap_.tile == 5, "...and X again mirrors it back"); });
    key(SAPP_KEYCODE_RIGHT);
    key(SAPP_KEYCODE_ENTER);
    step(3, [this] {
        at_check(tilemap_.tile == 6, "an arrow and Enter after a press on the palette pick the next tile (tile " +
                                         std::to_string(tilemap_.tile) + ")");
    });
    key(SAPP_KEYCODE_LEFT);
    key(SAPP_KEYCODE_ENTER);
    step(3, [this] { at_check(tilemap_.tile == 5, "...and back again"); });
    click("tm:turn");
    step(4, [this] {
        at_check(tile_index(tilemap_.tile) == 5 && tile_flags(tilemap_.tile) != 0,
                 "Turn turns the current tile (its flip bits change)");
    });
    click("tm:turn");
    click("tm:turn");
    click("tm:turn");
    step(4, [this, m] {
        at_check(tilemap_.tile == 5, "four quarter turns give the tile back as it was");
        m->size0 = tilemap_.brushSize;
    });
    key(SAPP_KEYCODE_RIGHT_BRACKET);
    step(2, [this, m] {
        at_check(tilemap_.brushSize == m->size0 + 1, "] after a press on a section button grows the brush");
    });
    key(SAPP_KEYCODE_LEFT_BRACKET);
    step(2, [this, m] { at_check(tilemap_.brushSize == m->size0, "...and [ shrinks it"); });

    // ---- a brush stroke
    step(2, [begin_stroke_check] { begin_stroke_check("tm_ground"); });
    drag("tm_ground", 1, 1, 4, 1);
    undo_redo("tm_ground", "brush");
    step(3, [this, m, at_cell] {
        bool ok = true;
        for (int c = 1; c <= 4; ++c) ok = ok && at_cell(m->after, c, 1) == 5;
        at_check(ok && std::count(m->after.begin(), m->after.end(), 5) == 4,
                 "the brush painted tile 5 on the four cells it crossed and no other");
    });

    // ---- the real Ctrl+Z (Cmd+Z) key undoes the stroke, Redo gives it back
    hold_ctrl(true);
    key(SAPP_KEYCODE_Z);
    hold_ctrl(false);
    step(3,
         [this, m, grid] { at_check(grid("tm_ground") == m->before, "Ctrl+Z undoes the whole stroke in one press"); });
    step(2, [this] { redo(); });

    // ---- a line, a rectangle and a flood fill
    click("tm:mode:line");
    step(2, [begin_stroke_check] { begin_stroke_check("tm_ground"); });
    drag("tm_ground", 0, 3, 7, 3);
    undo_redo("tm_ground", "line");
    step(3, [this, m, at_cell] {
        bool ok = true;
        for (int c = 0; c < 8; ++c) ok = ok && at_cell(m->after, c, 3) == 5;
        at_check(ok, "the line covers the whole bottom row");
    });
    click("tm:mode:rect");
    step(2, [begin_stroke_check] { begin_stroke_check("tm_ground"); });
    drag("tm_ground", 5, 0, 7, 2);
    undo_redo("tm_ground", "rectangle");
    step(3, [this, m, at_cell] {
        bool ok = true;
        for (int r = 0; r <= 2; ++r)
            for (int c = 5; c <= 7; ++c) ok = ok && at_cell(m->after, c, r) == 5;
        at_check(ok, "the filled rectangle covers its 3 x 3 cells");
    });
    click("tm:mode:fill");
    step(2, [begin_stroke_check] { begin_stroke_check("tm_ground"); });
    drag("tm_ground", 0, 0, 0, 0);
    undo_redo("tm_ground", "flood fill");
    step(3, [this, m, at_cell] {
        // The empty region the click found: every empty cell reachable from (0, 0), here the cells the strokes above left empty.
        bool ok = at_cell(m->after, 0, 0) == 5 && at_cell(m->after, 0, 2) == 5 && at_cell(m->after, 4, 2) == 5;
        at_check(ok && std::count(m->after.begin(), m->after.end(), -1) == 0,
                 "the flood fill filled the empty region around the click");
    });

    // ---- the eraser
    click("tm:mode:eraser");
    step(2, [begin_stroke_check] { begin_stroke_check("tm_ground"); });
    drag("tm_ground", 1, 1, 2, 1);
    undo_redo("tm_ground", "eraser");
    step(3, [this, m, at_cell] {
        at_check(at_cell(m->after, 1, 1) == -1 && at_cell(m->after, 2, 1) == -1 &&
                     std::count(m->after.begin(), m->after.end(), -1) == 2,
                 "the eraser emptied exactly the two cells");
    });

    // ---- the picker
    click("tm:mode:picker");
    step(2, [this] { tilemap_.tile = 0; });
    drag("tm_ground", 0, 3, 0, 3, false);
    step(3, [this] {
        at_check(tilemap_.tile == 5,
                 "the picker made the tile under the click the current one (" + std::to_string(tilemap_.tile) + ")");
    });

    // ---- a block copied from the map and stamped turned a quarter turn
    click("tm:mode:brush");
    step(2, [this] { tilemap_.tile = 1; });
    drag("tm_ground", 0, 0, 2,
         0);  // row 0 of the block is tile 1; the cells (1,1) and (2,1) are empty (the eraser above), (0,1) is 5
    step(3, [this] { tilemap_.mode = TilemapMode::Select; });
    drag("tm_ground", 0, 0, 2, 1, false);  // 3 x 2 block: 1 1 1 / 5 -1 -1
    step(4, [this] {
        at_check(tilemap_.mode == TilemapMode::Stamp && tilemap_.stamp.w == 3 && tilemap_.stamp.h == 2 &&
                     tilemap_.stamp.tiles == std::vector<int>({1, 1, 1, 5, -1, -1}),
                 "Select copied a 3 x 2 block and switched to Stamp");
    });
    click("tm:stamp:rotate");
    step(3, [this, m, grid] {
        at_check(tilemap_.stampTurns == 1, "the Rotate button turned the stamp a quarter turn");
        m->before = grid("tm_ground");
        m->undo0 = undo_depth();
        m->strokes0 = tilemap_.strokes;
    });
    drag("tm_ground", 6, 1, 6, 1);
    step(4, [this, m, grid] {
        m->after = grid("tm_ground");
        const TileBlock turned = tilemap_stamp_preview(tilemap_.stamp, 1, false, false, false);
        const CellPos origin = tilemap_stamp_origin({6, 1}, turned.w, turned.h);
        bool ok = turned.w == 2 && turned.h == 3 && tilemap_.strokes == m->strokes0 + 1 &&
                  undo_depth() == m->undo0 + 1 && m->after != m->before;
        for (int j = 0; ok && j < turned.h; ++j)
            for (int i = 0; ok && i < turned.w; ++i) {
                const int c = origin.col + i, r = origin.row + j,
                          v = turned.tiles[std::size_t(j) * std::size_t(turned.w) + std::size_t(i)];
                if (c < 0 || r < 0 || c >= 8 || r >= 4 || v < 0)
                    continue;  // a -1 of the block leaves the cell as it is
                ok = (m->after[std::size_t(r) * 8 + std::size_t(c)] == v);
            }
        at_check(ok, "the stamp wrote the block turned a quarter turn, centred on the click, as ONE undo step");
        undo();
    });
    step(3, [this, m, grid] {
        at_check(grid("tm_ground") == m->before, "Undo of the stamp gives back the exact cells");
        redo();
    });
    step(3, [this, m, grid] { at_check(grid("tm_ground") == m->after, "Redo of the stamp gives the same cells"); });

    // ---- a locked layer is not painted, but can be copied; Esc drops a stroke, also with Ctrl held
    click("tm:lock:0");
    click("tm:mode:brush");
    step(2, [this, begin_stroke_check] {
        begin_stroke_check("tm_ground");
        tilemap_.error.clear();
    });
    drag("tm_ground", 0, 0, 0, 0, false);
    step(3, [this, m, grid] {
        at_check(tilemap_.strokes == m->strokes0 && undo_depth() == m->undo0 && grid("tm_ground") == m->before,
                 "a locked layer is not painted");
        at_check(tilemap_.error.find("locked") != std::string::npos,
                 "...and the section says why (" + tilemap_.error + ")");
        tilemap_.mode = TilemapMode::Select;
        tilemap_.stamp = TileBlock{};
    });
    drag("tm_ground", 0, 0, 1, 1, false);
    step(3, [this] {
        at_check(tilemap_.stamp.w == 2 && tilemap_.stamp.h == 2,
                 "a locked layer can still be copied (Select only reads)");
    });
    click("tm:lock:0");
    step(3, [this] {
        at_check(tilemap_.locked.empty(), "the lock check box unlocks the layer");
        tilemap_.mode = TilemapMode::Brush;
    });

    // ---- the eye check box hides a layer in the viewport only: nothing saved, nothing for a capture, picking still finds it
    click("tm:eye:0");
    step(3, [this] {
        const Entity ground = world().find_by_id("tm_ground");
        const auto bits = tilemap_hidden_bits(world(), tilemap_.hidden, true);
        at_check(tilemap_.hidden.count("tm_ground") == 1 && bits.size() == 1 && bits.count(ground.bits()) == 1,
                 "the eye check box hides the layer (" + std::to_string(tilemap_.hidden.size()) + " hidden)");
        at_check(tilemap_hidden_bits(world(), tilemap_.hidden, false).empty(),
                 "...but not while the game plays or is paused");
        at_check(engine_->renderer() && engine_->renderer()->editor_hidden().empty(),
                 "...and the renderer holds the set for the editor's own frame only (a capture draws every layer)");
        at_check(world().find_by_id("tm_ground") == ground && world().get<Tilemap>(ground) != nullptr,
                 "...and the layer is still there for picking and the outline");
        tilemap_.hidden.insert("no_such_layer");
        (void)tilemap_hidden_bits(world(), tilemap_.hidden, true);
        at_check(tilemap_.hidden.count("no_such_layer") == 0, "an id whose entity is gone is dropped");
    });
    click("tm:eye:0");
    step(3, [this] {
        at_check(tilemap_.hidden.empty(), "the eye check box shows the layer again");
        tilemap_.mode = TilemapMode::Brush;
    });
    step(2, [begin_stroke_check] { begin_stroke_check("tm_ground"); });
    for (int ctrl = 0; ctrl < 2; ++ctrl) {
        step(2, [this, cell_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, cell_pt("tm_ground", 3, 2)); });
        step(2, [this, cell_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, cell_pt("tm_ground", 3, 2)); });
        step(3, [this, cell_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, cell_pt("tm_ground", 4, 2)); });
        step(3, [this] { at_check(tilemap_.stroke.active, "a stroke is live"); });
        if (ctrl == 1) hold_ctrl(true);
        key(SAPP_KEYCODE_ESCAPE);
        if (ctrl == 1) hold_ctrl(false);
        step(3, [this, m, grid, ctrl] {
            at_check(!tilemap_.stroke.active, std::string("Esc ends the stroke") + (ctrl ? " with Ctrl held" : ""));
            at_check(grid("tm_ground") == m->before && undo_depth() == m->undo0 && tilemap_.strokes == m->strokes0,
                     "...and nothing was sent: no cell changed, no undo step");
        });
        step(2, [this, cell_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, cell_pt("tm_ground", 4, 2)); });
        step(3, [this, m, grid] {
            at_check(grid("tm_ground") == m->before, "...and letting go afterwards paints nothing");
        });
    }

    // ---- in the middle of a stroke: the window losing the focus gives the stroke up, Play ends it and drops the tool
    for (int with_play = 0; with_play < 2; ++with_play) {
        step(2, [this, begin_stroke_check, cell_pt] {
            begin_stroke_check("tm_ground");
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, cell_pt("tm_ground", 3, 2));
        });
        step(2, [this, cell_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, cell_pt("tm_ground", 3, 2)); });
        step(3, [this, cell_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, cell_pt("tm_ground", 4, 2)); });
        step(3, [this, with_play] {
            at_check(tilemap_.stroke.active, "a stroke is live");
            if (with_play) {
                play();
            } else {
                sapp_event lost{};
                lost.type = SAPP_EVENTTYPE_UNFOCUSED;
                on_event(&lost);
            }
        });
        step(6, [this, m, grid, with_play] {
            at_check(!tilemap_.stroke.active, with_play ? "Play ends the stroke" : "losing the focus ends the stroke");
            if (with_play) {
                at_check(!tilemap_tool_active() && tilemap_.mode == TilemapMode::Off, "...and gives the tool up");
                stop();
                return;
            }
            at_check(grid("tm_ground") == m->before && undo_depth() == m->undo0 && tilemap_tool_active(),
                     "...and nothing was painted; the tool stays on");
            sapp_event back{};
            back.type = SAPP_EVENTTYPE_FOCUSED;
            on_event(&back);
        });
        step(2, [this, cell_pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, cell_pt("tm_ground", 4, 2)); });
        step(6, [] {});
    }
    step(2, [this] {
        reload_scene_from_disk();  // what Play left of the stroke goes
        select_id("tm_ground");
        set_tilemap_mode(TilemapMode::Brush);
        dirty_ = false;
    });
    step(4, [] {});

    // ---- the layer list switches the selection
    click("tm:layer:1");
    step(4, [this] { at_check(selected_id() == "tm_logic", "a click on a layer of the list selects its entity"); });

    // ---- the logic layer: the palette lists the named values; a stroke is dressed by the rules in the same frame
    click("tm:edit:logic");
    step(2, [this] { (void)at_widget("tm:logicnumber"); });  // below the list: scrolls the whole list into view
    step(4, [this] {
        at_check(tilemap_.editLogic, "the Logic switch edits the logic layer");
        at_check(at_visible("tm:logic:0") && at_visible("tm:logic:1") && at_visible("tm:logic:2"),
                 "the palette lists the values of rules.values (and 0, empty)");
    });
    click("tm:logic:2");
    step(4, [this] { at_check(tilemap_.logicValue == 2, "a click on 'wall' in the palette picks the logic value 2"); });
    step(2, [this, m, grid] {
        tilemap_.mode = TilemapMode::Brush;
        m->before = grid("tm_logic", true);
        m->undo0 = undo_depth();
        m->strokes0 = tilemap_.strokes;
        const std::vector<int> tiles = grid("tm_logic");
        at_check(std::count(tiles.begin(), tiles.end(), 5) == 0, "the output layer starts with no wall tile");
    });
    drag("tm_logic", 1, 1, 3, 1);
    step(3, [this, m, grid, at_cell] {
        m->after = grid("tm_logic", true);
        const std::vector<int> tiles = grid("tm_logic");
        at_check(at_cell(m->after, 1, 1) == 2 && at_cell(m->after, 3, 1) == 2 &&
                     std::count(m->after.begin(), m->after.end(), 2) == 3,
                 "the logic stroke wrote the value 2 on three cells");
        at_check(at_cell(tiles, 1, 1) == 5 && at_cell(tiles, 2, 1) == 5 && at_cell(tiles, 3, 1) == 5 &&
                     std::count(tiles.begin(), tiles.end(), 5) == 3,
                 "...and the rules dressed the output layer with tile 5 in the same frame (the editor's hook, no "
                 "manual update)");
        at_check(tilemap_.strokes == m->strokes0 + 1 && undo_depth() == m->undo0 + 1, "...as ONE undo step");
        undo();
    });
    step(3, [this, m, grid] {
        const std::vector<int> tiles = grid("tm_logic");
        at_check(grid("tm_logic", true) == m->before, "Undo gives back the logic values");
        at_check(std::count(tiles.begin(), tiles.end(), 5) == 0,
                 "...and the output layer is undressed again in the same step");
        redo();
    });
    step(3, [this, m, grid] {
        const std::vector<int> tiles = grid("tm_logic");
        at_check(grid("tm_logic", true) == m->after && std::count(tiles.begin(), tiles.end(), 5) == 3,
                 "Redo gives the logic values and the dressed tiles back");
    });
    click("tm:edit:tiles");

    // ---- the rules check: no line while the rules are fine, a line with the first problem after a bad tile, none again after the fix
    step(3, [this] {
        at_check(tilemap_.rulesChecked && tilemap_.rulesWarning.empty(),
                 "the rules of the logic layer are fine: no warning line (checked " +
                     std::to_string(tilemap_.rulesChecked) + ", line '" + tilemap_.rulesWarning + "')");
        const CommandResult r = engine_->commands().call(
            "scene.set_component",
            Json::parse(
                R"({"id":"tm_logic","component":"Tilemap","fields":{"rules":{"values":{"ground":1,"wall":2},"seed":1,
                "auto":true,"rules":[{"name":"wall","pattern":["wall"],"tiles":[999]}]}}})"));
        at_check(r.ok, "scene.set_component: a rule with a tile outside the tileset");
    });
    step(3, [this] {
        at_check(tilemap_.rulesWarning.starts_with("Rules: 1 error") &&
                     tilemap_.rulesWarning.find("/rules/rules/0") != std::string::npos,
                 "the section shows the error of the rule: " + tilemap_.rulesWarning);
        const CommandResult r = engine_->commands().call(
            "scene.set_component",
            Json::parse(
                R"({"id":"tm_logic","component":"Tilemap","fields":{"rules":{"values":{"ground":1,"wall":2},"seed":1,
                "auto":true,"rules":[{"name":"wall","pattern":["wall"],"tiles":[5]}]}}})"));
        at_check(r.ok, "scene.set_component: the rule is fixed");
    });
    step(3, [this] { at_check(tilemap_.rulesWarning.empty(), "...and the warning line is gone"); });

    // ---- an isometric map: the stroke lands on the cells under the mouse
    click("tm:layer:2");
    step(4, [this, m, grid] {
        at_check(selected_id() == "tm_iso", "the third layer is the isometric map");
        tilemap_.tile = 2;  // the isometric map's tiles are 32 x 16: its picture holds 2 x 2 tiles
        tilemap_.mode = TilemapMode::Brush;
        m->before = grid("tm_iso");
        m->undo0 = undo_depth();
        m->strokes0 = tilemap_.strokes;
    });
    drag("tm_iso", 1, 1, 2, 2);
    step(3, [this, m, grid, at_cell] {
        m->after = grid("tm_iso");
        at_check(at_cell(m->after, 1, 1, 4) == 2 && at_cell(m->after, 2, 2, 4) == 2 &&
                     std::count(m->after.begin(), m->after.end(), 2) == 2,
                 "the isometric stroke painted the two diamonds under the mouse and no other");
        at_check(tilemap_.strokes == m->strokes0 + 1 && undo_depth() == m->undo0 + 1, "...as ONE undo step");
        undo();
    });
    step(3, [this, m, grid] {
        at_check(grid("tm_iso") == m->before, "Undo gives the isometric map back");
        redo();
    });
    step(3, [this, m, grid] { at_check(grid("tm_iso") == m->after, "Redo paints it again"); });

    // ---- leave the fixture the next sections expect
    step(2, [this, project_file] {
        std::error_code ec;
        std::filesystem::remove(project_file("assets/tm_tiles.png"),
                                ec);  // later sections list the assets: the tileset is not left in them
        tilemap_ = TilemapUi{};
        write_file(project_file(scenePath_), kFixtureScene);
        reload_scene_from_disk();
        select_id("");
        dirty_ = false;
    });
}

}  // namespace fa::editor
