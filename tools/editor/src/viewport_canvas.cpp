// The selected WorldCanvas in the viewport (docs/UI_WORLD.md, "In the editor"): its outline and two handles, on the right
// and top edges, that set its size. The geometry is fa/scene/world_canvas.h.
#include <algorithm>
#include <cmath>
#include <cstdio>

#include "editor_internal.h"
#include "fa/render/renderer.h"
#include "fa/scene/world_canvas.h"
#include "gizmo_model.h"

namespace fa::editor {

namespace {
constexpr float kCanvasHitPx = 8.0f;
constexpr float kCanvasNear = 0.05f;
constexpr int kEdgeSegments = 24;  // enough for a curved canvas to read as a curve
constexpr float kMinSide = 0.05f;  // metres
const ImU32 kOutline = IM_COL32(255, 190, 70, 235);
const ImU32 kHandleHot = IM_COL32(255, 235, 120, 255);

struct CanvasView {
    Renderer* r;
    ImVec2 imgMin, size;
    float tw, th;
    Vec3 eye, forward;

    CanvasView(Renderer& renderer, ImVec2 min, ImVec2 sz)
        : r(&renderer), imgMin(min), size(sz), tw(float(renderer.target_width())), th(float(renderer.target_height())) {
        renderer.view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
    }
    bool seen(Vec3 p) const { return dot(p - eye, forward) > kCanvasNear; }
    Vec2 project(Vec3 p) const {
        const Vec2 d = r->view_world_to_screen(p);
        return {imgMin.x + d.x / tw * size.x, imgMin.y + d.y / th * size.y};
    }
};

// Where the handle of one side is: the middle of the right edge (width) or of the top edge (height).
Vec2 handle_pixel(const WorldCanvas& c, bool width) {
    const Vec2 px = canvas_pixels(c);
    return width ? Vec2{px.x, px.y * 0.5f} : Vec2{px.x * 0.5f, 0.0f};
}
}  // namespace

void Editor::canvas_end_drag(bool cancel) {
    CanvasDrag& d = canvasDrag_;
    if (!d.active) return;
    d.active = false;
    if (!cancel || !d.wrote || !engine_) return;
    if (d.recorded) {
        if (lastEditKey_ == d.key) anim_cancel_step();
        redo_ = std::move(d.redoBefore);
        return;
    }
    // Esc: the start size back, and no undo step or dirty scene left behind.
    if (lastEditKey_ == d.key) lastEditTime_ = time_;
    std::string err;
    edit_command(d.key, "scene.set_component",
                 Json::object({{"id", d.id},
                               {"component", "WorldCanvas"},
                               {"fields", Json::object({{"size", Json::array({d.start.x, d.start.y})}})}}),
                 &err);
    if (play_ == PlayState::Edit && !undo_.empty()) {
        undo_.pop_back();
        redo_ = std::move(d.redoBefore);
        dirty_ = d.dirtyBefore;
        lastEditKey_.clear();
    }
}

bool Editor::canvas_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    CanvasDrag& d = canvasDrag_;
    canvasHandles_ = uiFrame_;
    canvasHover_ = 0;
    if (!engine_ || r.target_width() <= 0 || r.target_height() <= 0 || !view_is_perspective()) {
        canvas_end_drag(false);
        return false;
    }
    World& w = world();
    const Entity e = selected();
    const WorldCanvas* c = e.is_null() ? nullptr : w.get<WorldCanvas>(e);
    if (d.active && (!c || w.id_of(e) != d.id)) canvas_end_drag(false);
    if (!c) return false;

    ImGuiIO& io = ImGui::GetIO();
    const Vec2 mouse{io.MousePos.x, io.MousePos.y};
    const CanvasView view(r, imgMin, size);
    const std::function<Vec2(Vec3)> project = [&view](Vec3 p) { return view.project(p); };

    bool tookClick = false;
    if (!d.active && hovered && !gizmoDrag_.active) {
        for (int side = 1; side <= 2; ++side) {
            const auto at = canvas_world_point(w, e, handle_pixel(*c, side == 1));
            if (!at || !view.seen(*at)) continue;
            const Vec2 p = view.project(*at);
            if (std::hypot(p.x - mouse.x, p.y - mouse.y) <= kCanvasHitPx) canvasHover_ = side;
        }
        if (canvasHover_)
            ImGui::SetItemTooltip("Drag to set the canvas %s (hold Ctrl to snap, Esc cancels)",
                                  canvasHover_ == 1 ? "width" : "height");
        if (canvasHover_ && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            const bool width = canvasHover_ == 1;
            const Vec2 px = handle_pixel(*c, width);
            const Vec2 inward{px.x - (width ? 1.0f : 0.0f), px.y + (width ? 0.0f : 1.0f)};
            const Vec3 local = canvas_local_point(*c, px) - canvas_local_point(*c, inward);
            const Vec3 step = w.world_matrix(e).transform_point(canvas_local_point(*c, px)) -
                              w.world_matrix(e).transform_point(canvas_local_point(*c, inward));
            const float scale = length(step) / std::max(length(local), 1e-6f);  // world metres per local metre
            if (scale > 1e-6f) {
                tookClick = true;
                d = CanvasDrag{};
                d.active = true;
                d.width = width;
                d.id = w.id_of(e);
                d.key = "canvas:" + d.id + ":" + std::to_string(uiFrame_);
                d.mouseStart = mouse;
                d.pivot = *canvas_world_point(w, e, px);
                d.axis = normalize(step);
                d.scale = scale;
                d.start = d.last = c->size;
                d.redoBefore = redo_;
                d.dirtyBefore = dirty_;
            }
        }
    }

    if (d.active) canvasHover_ = d.width ? 1 : 2;
    if (d.active && !tookClick) {
        if (lastEditKey_ == d.key) lastEditTime_ = time_;  // one drag, one undo step
        if (!io.MouseDown[0]) {
            canvas_end_drag(false);
        } else if (ImGui::IsKeyPressed(ImGuiKey_Escape, false)) {
            canvas_end_drag(true);
        } else if (mouse.x != d.mouseStart.x || mouse.y != d.mouseStart.y || d.wrote) {
            // The canvas is centred on its entity: an edge that moves one metre changes that side by two.
            const float moved = axis_drag_distance(project, d.pivot, d.axis, d.mouseStart, mouse) / d.scale;
            Vec2 next = d.start;
            float& side = d.width ? next.x : next.y;
            side += 2.0f * moved;
            if (io.KeyCtrl) side = std::round(side / 0.05f) * 0.05f;
            const float most = float(kMaxCanvasSide) / std::max(c->pixelsPerMetre, 1.0f);
            side = std::clamp(side, kMinSide, std::max(most, kMinSide));
            side = std::round(side * 1000.0f) / 1000.0f;
            if (next.x != d.last.x || next.y != d.last.y) {
                std::string err;
                const CommandResult res =
                    edit_command(d.key, "scene.set_component",
                                 Json::object({{"id", d.id},
                                               {"component", "WorldCanvas"},
                                               {"fields", Json::object({{"size", Json::array({next.x, next.y})}})}}),
                                 &err);
                if (!res.ok) {
                    notify("Could not resize the canvas: " + err, 2);
                    d.active = false;
                } else {
                    d.last = next;
                    d.wrote = true;
                    d.recorded = lastEditRecorded_;
                }
            }
        }
    }
    return tookClick || d.active || canvasHover_ != 0;
}

void Editor::canvas_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size) {
    if (!engine_ || r.target_width() <= 0 || r.target_height() <= 0 || !view_is_perspective()) return;
    World& w = world();
    const Entity e = selected();
    const WorldCanvas* c = e.is_null() ? nullptr : w.get<WorldCanvas>(e);
    if (!c) return;
    const CanvasView view(r, imgMin, size);
    const Vec2 px = canvas_pixels(*c);
    const auto edge = [&](Vec2 from, Vec2 to) {
        std::optional<Vec3> last = canvas_world_point(w, e, from);
        for (int i = 1; i <= kEdgeSegments; ++i) {
            const float t = float(i) / float(kEdgeSegments);
            const auto at = canvas_world_point(w, e, {from.x + (to.x - from.x) * t, from.y + (to.y - from.y) * t});
            if (last && at && view.seen(*last) && view.seen(*at)) {
                const Vec2 a = view.project(*last), b = view.project(*at);
                dl->AddLine(ImVec2(a.x, a.y), ImVec2(b.x, b.y), kOutline, 1.5f);
            }
            last = at;
        }
    };
    edge({0, 0}, {px.x, 0});
    edge({px.x, 0}, {px.x, px.y});
    edge({px.x, px.y}, {0, px.y});
    edge({0, px.y}, {0, 0});
    if (canvasHandles_ != uiFrame_) return;  // a tool owns the clicks, or the game runs: the outline only
    for (int side = 1; side <= 2; ++side) {
        const auto at = canvas_world_point(w, e, handle_pixel(*c, side == 1));
        if (!at || !view.seen(*at)) continue;
        const Vec2 p = view.project(*at);
        const bool hot = canvasHover_ == side;
        dl->AddCircleFilled(ImVec2(p.x, p.y), hot ? 6.5f : 5.0f, hot ? kHandleHot : kOutline, 16);
        dl->AddCircle(ImVec2(p.x, p.y), hot ? 6.5f : 5.0f, IM_COL32(0, 0, 0, 220), 16, 1.0f);
        at_track_at(std::string("canvas:") + (side == 1 ? "width" : "height"), p, true);
    }
    if (canvasDrag_.active) {
        char text[64];
        std::snprintf(text, sizeof text, "%.2f x %.2f m", double(c->size.x), double(c->size.y));
        const ImVec2 mouse = ImGui::GetIO().MousePos;
        dl->AddText(ImVec2(mouse.x + 16.0f, mouse.y - 24.0f), IM_COL32(255, 255, 255, 235), text);
    }
}

}  // namespace fa::editor
