// The voxel tool (Voxel panel > Viewport tool): add, remove, paint, box and extrude on the open voxel document with clicks in the 3D
// viewport (docs/editor/EDITOR_MODELING.md, "Voxel panel"). The maths (where the document sits, the pick, the target cell, the box corners, the
// command of a stroke) is voxel_model.h; this file takes the mouse, the preview and the undo.
//
// A stroke is ONE command and ONE undo entry: add, remove and paint collect the cells under the mouse while the button is down and
// send one voxel.set at the release; box sends one voxel.box between the two corners, extrude one voxel.extrude_face. Editor::voxel_run
// runs the command and pushes {"$voxel": restore} on the editor's undo stack, so Ctrl+Z puts the file back. Esc, closing the panel,
// switching the tool off and starting the game drop a stroke that is open and send nothing.
//
// THE PREVIEW is drawn with the scene's overlay (SceneOverlay): the engine's renderer draws the scene's entities, and a document
// is a file, not an entity (a stand-in entity would end up in the saved scene). The greedy mesh of the visible layers of the shown
// frame is built when the document or the frame changes (VoxelUi::docVersion), kept as triangles and drawn back to front each
// frame, without a depth buffer: a big document is shown as its box only (voxel_model.h, kVoxelPreviewMaxTriangles).
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>

#include "brush_view.h"
#include "editor_internal.h"

namespace fa::editor {

namespace {

constexpr int kMaxDragSteps = 64;             // rays cast between the mouse of the last frame and this one
constexpr float kDragStepPx = 6.0f;           // pixels between two of them
constexpr std::size_t kMaxDrawnCells = 2000;  // pending cells drawn as boxes

Color with_alpha(Color c, int a) { return Color{c.r, c.g, c.b, float(std::clamp(a, 0, 255)) / 255.0f}; }

}  // namespace

// The tool may work: the Voxel window was drawn visible this frame or the one before (a panel in a background tab or collapsed shows no
// mode to turn off, so the viewport must go back to selecting), a document is open, the game is not running and no bake reads the file.
bool Editor::voxel_tool_available(std::string* why) {
    const VoxelUi& u = voxel_;
    if (!engine_ || !showVoxel_ || !u.doc || play_ != PlayState::Edit) return false;
    if (!shell_ || !shell_->shown("voxel")) return false;  // its panel is closed or behind another
    if (voxelBakeJob_.running()) {
        if (why) *why = "A bake is running and reads this document: the tool waits until it ends (or Cancel bake).";
        return false;
    }
    return true;
}

bool Editor::voxel_tool_active() { return voxel_.toolMode != VoxelToolMode::Off && voxel_tool_available(); }

// 1 to 5 pick the mode and [ and ] the palette entry while the mouse is over the viewport, whatever the mode is now (Off included): that is
// how the tool is turned on from the keyboard. Not while a stroke is open or while a text field has the keyboard.
void Editor::voxel_tool_keys() {
    VoxelUi& u = voxel_;
    if (!voxel_tool_available() || u.tool.active()) return;
    if (!(vpHovered_ || vpFocused_) || typing() || sceneInput_.ctrl || sceneInput_.alt || sceneInput_.super) return;
    static const toolui::UiKey modeKeys[] = {toolui::UiKey::Num1, toolui::UiKey::Num2, toolui::UiKey::Num3,
                                             toolui::UiKey::Num4, toolui::UiKey::Num5};
    for (int i = 0; i < 5; ++i)
        if (sceneInput_.pressed(modeKeys[i])) {
            u.toolMode = voxel_tool_mode_for_key(i + 1);
            u.toolStatus = {};
        }
    const int last = std::min(255, voxel_palette_count(*u.doc));
    if (sceneInput_.pressed(toolui::UiKey::LeftBracket, true))
        u.sel.color = voxel_tool_step_color(u.sel.color, -1, last);
    if (sceneInput_.pressed(toolui::UiKey::RightBracket, true))
        u.sel.color = voxel_tool_step_color(u.sel.color, 1, last);
}

void Editor::voxel_tool_refresh() {
    VoxelUi& u = voxel_;
    if (!u.doc) return;
    const int frame = std::clamp(u.sel.frame, 0, std::max(0, int(u.doc->frames.size()) - 1));
    if (u.preview.version == u.docVersion && u.preview.frame == frame) return;
    u.preview = voxel_preview_build(*u.doc, frame, u.docVersion);
}

VoxelPick Editor::voxel_tool_pick(Vec3 origin, Vec3 dir) {
    VoxelUi& u = voxel_;
    if (!u.doc) return {};
    voxel_tool_refresh();
    return voxel_pick(u.preview.visible, u.doc->voxelSize, u.doc->pivot, origin, dir);
}

// The cell `mode` writes at for `pick` and whether the selected layer lets it: a mode that takes a filled cell needs the selected
// layer to hold it (the pick sees every visible layer, an edit goes to one).
bool Editor::voxel_tool_resolve(const VoxelPick& pick, VoxelToolMode mode, bool opposite, VoxelCoord& at,
                                toolui::Text* why) {
    const VoxelUi& u = voxel_;
    if (!u.doc || mode == VoxelToolMode::Off) return false;
    const VoxelDoc& doc = *u.doc;
    if (!voxel_pick_target(pick, mode, opposite, u.preview.visible, at)) {
        if (why) {
            if (!pick.valid)
                *why = toolui::Text("editor.voxel_tool.say.pointsAtNothing"_k);
            else if (voxel_tool_fills(mode, opposite))
                *why = toolui::Text("editor.voxel_tool.say.cellOutside"_k);
            else
                *why = mode == VoxelToolMode::Paint ? toolui::Text("editor.voxel_tool.say.nothingToPaint"_k)
                                                    : toolui::Text("editor.voxel_tool.say.nothingToChange"_k);
        }
        return false;
    }
    const bool needsFilled = !voxel_tool_fills(mode, opposite) && mode != VoxelToolMode::Box;
    if (needsFilled) {
        const int frame = std::clamp(u.sel.frame, 0, std::max(0, int(doc.frames.size()) - 1));
        const int layer = std::clamp(u.sel.layer, 0, std::max(0, int(doc.layers.size()) - 1));
        if (doc.grid(std::size_t(frame), std::size_t(layer)).get(at.x, at.y, at.z) == 0) {
            if (why) *why = toolui::Text("editor.voxel_tool.say.otherLayer"_k);
            return false;
        }
    }
    if (mode == VoxelToolMode::Extrude && voxel_face_name(pick.normal).empty()) {
        if (why) *why = toolui::Text("editor.voxel_tool.say.aimOutside"_k);
        return false;
    }
    return true;
}

bool Editor::voxel_tool_press(Vec3 origin, Vec3 dir, bool opposite) {
    VoxelUi& u = voxel_;
    if (!voxel_tool_active() || u.tool.active()) return false;
    u.toolStatus = {};
    if (!u.doc->layers.empty() &&
        !u.doc->layers[std::size_t(std::clamp(u.sel.layer, 0, int(u.doc->layers.size()) - 1))].visible) {
        // The pick sees the visible layers and an edit goes to the selected one: on a hidden layer an Add could overwrite its cells.
        u.toolStatus = toolui::Text("editor.voxel_tool.say.hiddenLayer"_k);
        return false;
    }
    const VoxelPick pick = voxel_tool_pick(origin, dir);
    u.pick = pick;
    VoxelCoord at;
    if (!voxel_tool_resolve(pick, u.toolMode, opposite, at, &u.toolStatus)) return false;
    u.tool.begin(u.toolMode, opposite, u.sel.layer, u.sel.frame, std::uint8_t(std::clamp(u.sel.color, 1, 255)));
    switch (u.toolMode) {
        case VoxelToolMode::Add:
        case VoxelToolMode::Remove:
        case VoxelToolMode::Paint: u.tool.add_cell(at); break;
        case VoxelToolMode::Box: u.tool.set_corner_a(at); break;
        case VoxelToolMode::Extrude: u.tool.set_face(at, pick.normal); break;
        case VoxelToolMode::Off: break;
    }
    return u.tool.active();
}

void Editor::voxel_tool_drag(Vec3 origin, Vec3 dir) {
    VoxelUi& u = voxel_;
    if (!u.tool.active() || !voxel_tool_active()) return;
    const VoxelPick pick = voxel_tool_pick(origin, dir);
    u.pick = pick;
    VoxelCoord at;
    if (!voxel_tool_resolve(pick, u.tool.mode(), u.tool.opposite(), at, nullptr)) return;
    switch (u.tool.mode()) {
        case VoxelToolMode::Add:
        case VoxelToolMode::Remove:
        case VoxelToolMode::Paint: u.tool.add_cell(at); break;
        case VoxelToolMode::Box: u.tool.set_corner_b(at); break;
        case VoxelToolMode::Extrude:  // one click: the face is the one that was pressed
        case VoxelToolMode::Off: break;
    }
}

bool Editor::voxel_tool_release() {
    VoxelUi& u = voxel_;
    if (!u.tool.active()) return false;
    const VoxelToolCall c = u.tool.finish(u.openPath);
    if (c.command.empty()) return false;
    return voxel_run(c.command.c_str(), c.args);
}

void Editor::voxel_tool_cancel() { voxel_.tool.cancel(); }

// ------------------------------------------------------------------------------------------------------------------ viewport --
bool Editor::voxel_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered) {
    VoxelUi& u = voxel_;
    if (!engine_ || r.target_width() <= 0 || !u.doc) {
        u.hasPick = false;
        return false;
    }
    voxel_tool_refresh();
    const ViewMap map{&r, imgMin, size};

    // Esc takes a stroke back (the mode keys are voxel_tool_keys, which also runs while the mode is Off).
    const bool keys = (vpHovered_ || vpFocused_) && !typing();
    if (u.tool.active() && (sceneInput_.abandoned || (keys && sceneInput_.pressed(toolui::UiKey::Escape)))) {
        voxel_tool_cancel();
        return true;
    }

    const bool opposite = sceneInput_.shift && voxel_tool_has_opposite(u.toolMode);
    Vec3 o, d;
    r.view_screen_ray(map.design(sceneInput_.mouse), o, d);
    u.hasPick = hovered || u.tool.active();
    if (u.hasPick) {
        u.pick = voxel_tool_pick(o, d);
        const VoxelToolMode m = u.tool.active() ? u.tool.mode() : u.toolMode;
        u.hasTarget = voxel_tool_resolve(u.pick, m, u.tool.active() ? u.tool.opposite() : opposite, u.target, nullptr);
    } else {
        u.hasTarget = false;
    }

    if (u.tool.active()) {
        if (!sceneInput_.down[0]) {
            voxel_tool_release();
            return true;
        }
        // The mouse can move a long way in one frame: rays are cast along its path so the stroke leaves no holes.
        const float dx = sceneInput_.mouse.x - u.lastMouseX, dy = sceneInput_.mouse.y - u.lastMouseY;
        const int steps = std::clamp(int(std::ceil(std::hypot(dx, dy) / kDragStepPx)), 1, kMaxDragSteps);
        for (int i = 1; i <= steps; ++i) {
            const float t = float(i) / float(steps);
            Vec3 so, sd;
            r.view_screen_ray(map.design(Vec2(u.lastMouseX + dx * t, u.lastMouseY + dy * t)), so, sd);
            voxel_tool_drag(so, sd);
        }
        u.lastMouseX = sceneInput_.mouse.x;
        u.lastMouseY = sceneInput_.mouse.y;
        return true;
    }
    if (hovered && sceneInput_.clicked[0]) {
        if (sceneInput_
                .alt) {  // the eyedropper: the colour of the voxel under the mouse becomes the selected palette entry
            if (u.pick.valid && !u.pick.ground) {
                const std::uint8_t v = u.preview.visible.get(u.pick.cell.x, u.pick.cell.y, u.pick.cell.z);
                if (v != 0) u.sel.color = int(v);
            }
            return true;
        }
        voxel_tool_press(o, d, opposite);
        u.lastMouseX = sceneInput_.mouse.x;
        u.lastMouseY = sceneInput_.mouse.y;
        return true;
    }
    return false;
}

namespace {

// The 8 corners of the box of cells [lo, hi] (inclusive) in world space.
void box_corners(const VoxelDoc& doc, VoxelCoord lo, VoxelCoord hi, Vec3 out[8]) {
    const float vs = doc.voxelSize;
    for (int i = 0; i < 8; ++i)
        out[i] = Vec3{(float(i & 1 ? hi.x + 1 : lo.x) - doc.pivot.x) * vs,
                      (float(i & 2 ? hi.y + 1 : lo.y) - doc.pivot.y) * vs,
                      (float(i & 4 ? hi.z + 1 : lo.z) - doc.pivot.z) * vs};
}

}  // namespace

void Editor::voxel_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size) {
    VoxelUi& u = voxel_;
    if (!engine_ || r.target_width() <= 0 || !showVoxel_ || !u.doc || !u.showPreview || play_ != PlayState::Edit)
        return;
    voxel_tool_refresh();
    const VoxelDoc& doc = *u.doc;
    const VoxelPreview& pv = u.preview;
    const ViewMap map{&r, imgMin, size};

    Vec3 eye, forward;
    r.view_screen_ray(Vec2{float(r.target_width()) * 0.5f, float(r.target_height()) * 0.5f}, eye, forward);
    const bool ortho = !view_is_perspective();

    // ---- the mesh, back to front
    if (!pv.tooBig && !pv.indices.empty()) {
        std::vector<Vec2> screen(pv.positions.size());
        std::vector<char> front(pv.positions.size());
        for (std::size_t i = 0; i < pv.positions.size(); ++i) {
            front[i] = r.view_in_front(pv.positions[i]) ? 1 : 0;
            if (front[i]) screen[i] = map.to_screen(pv.positions[i]);
        }
        struct Item {
            float depth;
            std::uint32_t tri;
        };
        std::vector<Item> items;
        items.reserve(pv.triangles());
        for (std::uint32_t t = 0; t < pv.triangles(); ++t) {
            const std::uint32_t i0 = pv.indices[t * 3], i1 = pv.indices[t * 3 + 1], i2 = pv.indices[t * 3 + 2];
            if (!front[i0] || !front[i1] || !front[i2]) continue;
            const Vec3 c = (pv.positions[i0] + pv.positions[i1] + pv.positions[i2]) * (1.0f / 3.0f);
            const Vec3 toEye = ortho ? Vec3{-forward.x, -forward.y, -forward.z} : eye - c;
            if (dot(pv.normals[t], toEye) <= 0.0f) continue;  // a face turned away
            items.push_back({ortho ? dot(c - eye, forward) : length_sq(eye - c), t});
        }
        std::sort(items.begin(), items.end(),
                  [](const Item& a, const Item& b) { return a.depth != b.depth ? a.depth > b.depth : a.tri < b.tri; });
        const Vec3 light = normalize(Vec3{0.4f, 0.8f, 0.45f});
        for (const Item& it : items) {
            const VoxelColor c = pv.colors[it.tri];
            const float shade = 0.5f + 0.5f * std::max(0.0f, dot(pv.normals[it.tri], light));
            const Color col = Color::rgba8(std::uint8_t(float(c.r) * shade), std::uint8_t(float(c.g) * shade),
                                           std::uint8_t(float(c.b) * shade), 255);
            dl.triangle_solid(screen[pv.indices[it.tri * 3]], screen[pv.indices[it.tri * 3 + 1]],
                              screen[pv.indices[it.tri * 3 + 2]], col);  // no seam between a quad's two
        }
    }

    // ---- the box of the document, and a note when only that is drawn
    auto edges = [&](const Vec3 c[8], Color col, float width) {
        static const int e[12][2] = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3},
                                     {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
        for (const auto& pair : e) {
            if (!r.view_in_front(c[pair[0]]) || !r.view_in_front(c[pair[1]])) continue;
            dl.line(map.to_screen(c[pair[0]]), map.to_screen(c[pair[1]]), col, width);
        }
    };
    Vec3 docBox[8];
    box_corners(doc, {0, 0, 0}, {doc.size.x - 1, doc.size.y - 1, doc.size.z - 1}, docBox);
    edges(docBox, Color::rgba8(150, 150, 170, 110), 1.0f);
    if (pv.tooBig)
        dl.text(Vec2(imgMin.x + 8, imgMin.y + 8), Color::rgba8(255, 200, 100, 255),
                "Voxel preview: the document is too big to draw, only its box is shown.");

    // ---- the tool: pending cells, the box being dragged and the target under the mouse
    if (voxel_tool_active()) {
        const VoxelToolStroke& s = u.tool;
        const VoxelToolMode mode = s.active() ? s.mode() : u.toolMode;
        const bool opp = s.active() ? s.opposite() : (sceneInput_.shift && voxel_tool_has_opposite(mode));
        const bool fills = voxel_tool_fills(mode, opp);
        const Color col = fills ? Color::rgba8(110, 235, 110, 255)
                                : (mode == VoxelToolMode::Paint     ? Color::rgba8(90, 190, 255, 255)
                                   : mode == VoxelToolMode::Extrude ? Color::rgba8(255, 210, 70, 255)
                                                                    : Color::rgba8(255, 100, 90, 255));
        auto cube = [&](VoxelCoord lo, VoxelCoord hi, Color c, float w) {
            Vec3 b[8];
            box_corners(doc, lo, hi, b);
            edges(b, Color::rgba8(0, 0, 0, 170), w + 2.0f);
            edges(b, c, w);
        };
        if (s.active() && !s.cells().empty()) {
            const std::size_t n = std::min(s.cells().size(), kMaxDrawnCells);
            for (std::size_t i = 0; i < n; ++i) cube(s.cells()[i], s.cells()[i], with_alpha(col, 200), 1.0f);
        }
        if (s.active() && mode == VoxelToolMode::Box) {
            const VoxelCoord a = s.corner_a(), b = s.corner_b();
            const VoxelCoord lo{std::min(a.x, b.x), std::min(a.y, b.y), std::min(a.z, b.z)},
                hi{std::max(a.x, b.x), std::max(a.y, b.y), std::max(a.z, b.z)};
            cube(lo, hi, col, 1.6f);
            char text[96];
            std::snprintf(text, sizeof text, "%d x %d x %d", hi.x - lo.x + 1, hi.y - lo.y + 1, hi.z - lo.z + 1);
            const Vec2 mp = sceneInput_.mouse;
            dl.text(Vec2(mp.x + 14, mp.y + 14), col, u.cursor.c_str());
        } else if (u.hasPick && u.hasTarget && !s.active()) {
            cube(u.target, u.target, col, 1.6f);
            if (mode == VoxelToolMode::Extrude && !u.pick.ground) {  // the face that would be pushed
                const VoxelCoord c = u.pick.cell, n = u.pick.normal;
                Vec3 b[8];
                box_corners(doc, c, c, b);
                const int axis = n.x != 0 ? 0 : (n.y != 0 ? 1 : 2);
                const int sign = (n.x + n.y + n.z) > 0 ? 1 : 0;
                int idx[4], k = 0;
                for (int i = 0; i < 8; ++i)
                    if (((i >> axis) & 1) == sign) idx[k++] = i;
                if (k == 4) {
                    Vec2 q[4] = {map.to_screen(b[idx[0]]), map.to_screen(b[idx[1]]), map.to_screen(b[idx[3]]),
                                 map.to_screen(b[idx[2]])};
                    float area = 0.0f;  // the polygon wants one winding
                    for (int i = 0; i < 4; ++i) area += q[i].x * q[(i + 1) % 4].y - q[(i + 1) % 4].x * q[i].y;
                    if (area < 0.0f) std::swap(q[1], q[3]);
                    bool all = true;
                    for (int i = 0; i < 4; ++i) all = all && r.view_in_front(b[idx[i]]);
                    if (all) dl.convex_filled(q, with_alpha(col, 90));
                }
            }
            const std::uint64_t language = menu_words().generation();
            std::uint64_t key = static_cast<std::uint64_t>(mode) * 2 + (u.pick.ground ? 1 : 0);
            for (const int v : {u.target.x, u.target.y, u.target.z})
                key = key * 1000003u + static_cast<std::uint32_t>(v);
            if (u.cursorLanguage != language || u.cursorKey != key) {
                u.cursorLanguage = language;
                u.cursorKey = key;
                const Json at{
                    {"mode", voxel_tool_mode_label(mode)}, {"x", u.target.x}, {"y", u.target.y}, {"z", u.target.z}};
                u.cursor =
                    menu_words().resolve(u.pick.ground ? toolui::Text("editor.voxel_tool.say.cursorOnGround"_k, at)
                                                       : toolui::Text("editor.voxel_tool.say.cursor"_k, at));
            }
            const Vec2 mp = sceneInput_.mouse;
            dl.text(Vec2(mp.x + 14, mp.y + 14), col, u.cursor.c_str());
        }
        if (!u.toolStatus.empty()) {
            const std::uint64_t language = menu_words().generation();
            if (u.saidLanguage != language || !(u.saidStatus == u.toolStatus)) {
                u.saidLanguage = language;
                u.saidStatus = u.toolStatus;
                u.said = menu_words().resolve(u.toolStatus);
            }
            dl.text(Vec2(imgMin.x + 8, imgMin.y + size.y - 24), Color::rgba8(255, 200, 100, 255), u.said.c_str());
        }
    }
}

}  // namespace fa::editor
