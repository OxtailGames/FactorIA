// The Model panel's Draw mode: an outline drawn and edited on a front, side or top view of the model. The rules (what a
// click, a drag and each key do) are in outline_draw.h; here they get the mouse and the keys, each finished gesture is one
// model.edit, and the lines are drawn over the picture.
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace {

constexpr double kSteps[] = {0, 0.01, 0.05, 0.1, 0.25, 0.5, 1};
constexpr const char* kStepNames[] = {"Off", "1 cm", "5 cm", "10 cm", "25 cm", "50 cm", "1 m"};
constexpr const char* kViewNames[] = {"Front", "Side", "Top"};

constexpr ImU32 kOutline = IM_COL32(255, 200, 80, 255), kHole = IM_COL32(110, 210, 255, 255),
                kDraft = IM_COL32(245, 245, 245, 255), kCross = IM_COL32(255, 75, 55, 255),
                kGrid = IM_COL32(255, 255, 255, 22), kAxis = IM_COL32(255, 255, 255, 70);

void tip(const char* text) {
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) ImGui::SetTooltip("%s", text);
}

}  // namespace

void Editor::modeler_outline_sync(ModelerModel& m) {
    ModelerUi& u = modeler_;
    ModelerUi::Outline& d = u.outline;
    const std::string path = m.is_open() ? m.path() : std::string();
    if (!d.on || path != d.path) {
        d.tool.reset();
        d.path = path;
        d.framedNode.clear();
        d.framedView = -1;
        d.keepFrame = false;
    }
    if (!d.on || !m.doc()) return;
    std::optional<OutlineTarget> target;
    if (!u.selected.empty())
        if (const Json* written = m.node(u.selected)) target = outline_target(*m.doc(), u.selected, written);
    d.tool.set_target(std::move(target), m.doc_revision());
}

void Editor::modeler_outline_write(ModelerModel& m, const OutlineWrite& write) {
    ModelerUi& u = modeler_;
    const ModelerEditOutcome out = write.add ? m.add_node("", write.node, -1, write.label)
                                             : m.set_values(write.pointer, write.values, write.label);
    modeler_edited(out);
    if (!out.ok) return;  // the drawing stays, to be tried again
    u.outline.tool.committed();
    if (write.add && out.result.contains("edit") && out.result["edit"].contains("pointer")) {
        u.selected = out.result["edit"]["pointer"].get<std::string>();
        u.outline.keepFrame = true;
    }
}

void Editor::draw_modeler_outline_controls(ModelerModel& m) {
    ModelerUi& u = modeler_;
    ModelerUi::Outline& d = u.outline;
    OutlineDraw& t = d.tool;
    const bool canEdit = play_ == PlayState::Edit;
    std::optional<OutlineWrite> write;

    ImGui::SetNextItemWidth(ImGui::CalcTextSize("Front").x + ImGui::GetFrameHeight() * 2);
    int view = static_cast<int>(t.drawing() && !t.drawing_hole() ? t.draft_view() : d.view);
    ImGui::BeginDisabled(t.drawing() || t.pressed());
    if (ImGui::Combo("View", &view, kViewNames, 3)) d.view = static_cast<OutlineView>(view);
    ImGui::EndDisabled();
    at_track("mod:outline:view", !t.drawing());
    tip("Where you look from. A new outline is turned to face this view (a drawing in progress keeps it).");
    fit_same_line("[10 cm] Grid");
    ImGui::SetNextItemWidth(ImGui::CalcTextSize("10 cm").x + ImGui::GetFrameHeight() * 2);
    ImGui::Combo("Grid", &d.step, kStepNames, static_cast<int>(std::size(kStepNames)));
    at_track("mod:outline:grid");
    tip("Points land on this grid, in the outline's own plane.");
    fit_same_line("Frame");
    if (ImGui::Button("Frame")) d.framedView = -1;
    at_track("mod:outline:frame");
    tip("Centres the view on the outline, or on the model.");

    const bool canClose = canEdit && t.draft().size() >= 3;
    ImGui::BeginDisabled(!canClose);
    if (ImGui::Button("Close")) write = t.close();
    ImGui::EndDisabled();
    at_track("mod:outline:close", canClose);
    tip("Closes the drawing and writes it as one undo step (Enter, or a click on the first point).");
    fit_same_line("Cancel");
    ImGui::BeginDisabled(!t.drawing());
    if (ImGui::Button("Cancel")) t.cancel();
    ImGui::EndDisabled();
    at_track("mod:outline:cancel", t.drawing());
    tip("Drops the points drawn so far (Escape). Nothing was written yet.");
    fit_same_line("New outline");
    const bool canNew = t.editing() && !t.drawing();
    ImGui::BeginDisabled(!canNew);
    if (ImGui::Button("New outline")) {
        u.selected.clear();
        d.keepFrame = true;
    }
    ImGui::EndDisabled();
    at_track("mod:outline:new", canNew);
    tip("Lets go of this node, so the next clicks draw another outline.");
    fit_same_line("Add hole");
    const bool canHole = canEdit && t.editing() && !t.drawing() && !t.knob_points();
    ImGui::BeginDisabled(!canHole);
    if (ImGui::Button("Add hole")) t.start_hole();
    ImGui::EndDisabled();
    at_track("mod:outline:hole", canHole);
    tip("Draws a hole inside this outline; close it like the outline.");
    fit_same_line("Remove hole");
    const bool canRemove = canHole && t.picked() && t.picked()->loop > 0;
    ImGui::BeginDisabled(!canRemove);
    if (ImGui::Button("Remove hole")) write = t.remove_hole();
    ImGui::EndDisabled();
    at_track("mod:outline:remove_hole", canRemove);
    tip("Removes the hole of the picked point, as one step that Undo brings back.");

    ImGui::PushTextWrapPos(0);
    ImGui::TextDisabled(
        "Click or drag draws; the first point or Enter closes. Drag a point to move it, click an edge to "
        "add one, Backspace removes. Right drag pans, wheel zooms, Escape cancels.");
    ImGui::PopTextWrapPos();
    if (write) modeler_outline_write(m, *write);
}

void Editor::modeler_outline_view(const ModelerModel& m, ModelViewOptions& o) {
    ModelerUi::Outline& d = modeler_.outline;
    const OutlineDraw& t = d.tool;
    std::string node;
    if (t.editing()) node = t.target()->key;
    bool reframe = d.framedView < 0;
    if (node != d.framedNode) {
        if (!d.keepFrame) {
            reframe = true;
            if (!node.empty()) d.view = outline_facing_view(t.target()->plane);
        }
        d.framedNode = node;
        d.keepFrame = false;
    }
    if (d.framedView >= 0 && d.framedView != static_cast<int>(d.view)) reframe = true;
    d.framedView = static_cast<int>(d.view);
    if (reframe) {
        d.zoom = 1;
        const ModelerBuildPtr build = m.build();
        if (t.editing() && !t.loops()[0].empty()) {
            Vec3 lo = t.plane().at(t.loops()[0][0]), hi = lo;
            for (const OutlinePoint& p : t.loops()[0]) lo = min(lo, t.plane().at(p)), hi = max(hi, t.plane().at(p));
            d.center = (lo + hi) * 0.5f;
            d.radius = std::max(0.3f, length(hi - lo) * 0.7f);
        } else if (build && build->stats.triangles > 0) {
            d.center = (build->stats.bmin + build->stats.bmax) * 0.5f;
            d.radius = std::max(1.5f, length(build->stats.bmax - build->stats.bmin) * 0.65f);
        } else {
            d.center = d.view == OutlineView::Top ? Vec3{} : Vec3{0, 1, 0};
            d.radius = 1.5f;
        }
    }
    const OutlineView view = t.drawing() && !t.drawing_hole() ? t.draft_view() : d.view;
    // A new outline lies on a plane through the origin: looking from the model's depth could leave it behind the eye.
    if (!t.editing()) d.center = outline_view_center(d.center, view);
    const OutlineViewInfo& info = outline_view_info(view);
    o.yawDeg = static_cast<double>(info.yaw);
    o.pitchDeg = static_cast<double>(info.pitch);
    o.orthographic = true;
    o.ground = false;  // the drawing has its own grid
    o.center = d.center;
    o.radius = static_cast<double>(d.radius);
    o.zoom = static_cast<double>(d.zoom);
}

void Editor::modeler_outline_input(ModelerModel& m, const ModelViewCamera& camera, float x0, float y0, bool hovered) {
    ModelerUi& u = modeler_;
    ModelerUi::Outline& d = u.outline;
    OutlineDraw& t = d.tool;
    const ImGuiIO& io = ImGui::GetIO();
    const bool canEdit = play_ == PlayState::Edit;
    const bool activated = ImGui::IsItemActivated(), active = ImGui::IsItemActive();
    modeler_outline_sync(m);
    t.set_view(camera, d.view, kSteps[std::clamp(d.step, 0, static_cast<int>(std::size(kSteps)) - 1)]);
    const double x = static_cast<double>(io.MousePos.x - x0), y = static_cast<double>(io.MousePos.y - y0);
    std::optional<OutlineWrite> write;

    // A window that loses the focus reports a release from nowhere.
    const bool there = ImGui::IsMousePosValid();
    if (canEdit && there && activated && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) t.press(x, y);
    if (t.pressed()) {
        if (!canEdit || !there)
            t.abandon();  // (Play started under a drag, or the pointer is gone: nothing is written)
        else if (ImGui::IsMouseDown(ImGuiMouseButton_Left))
            t.drag(x, y);
        else
            write = t.release(x, y);
    }
    // The right and middle buttons move the view, the wheel zooms.
    if (active && (ImGui::IsMouseDown(ImGuiMouseButton_Right) || ImGui::IsMouseDown(ImGuiMouseButton_Middle))) {
        const float scale = 1.0f / static_cast<float>(camera.focal);
        d.center = d.center - camera.right * (io.MouseDelta.x * scale) + camera.up * (io.MouseDelta.y * scale);
    }
    if (hovered && io.MouseWheel != 0.0f) d.zoom = std::clamp(d.zoom * std::pow(1.1f, io.MouseWheel), 0.2f, 20.0f);

    // The keys need the panel focused (Delete over it would also reach a focused Hierarchy). ImGui closes a popup on
    // Escape before the panel runs, so the frame after one was open ignores the keys too.
    const bool popup = ImGui::IsPopupOpen("", ImGuiPopupFlags_AnyPopup);
    const bool keys = canEdit && u.focused && !io.WantTextInput && !io.KeyCtrl && !io.KeyAlt && !io.KeySuper &&
                      !popup && !d.popupWasOpen;
    d.popupWasOpen = popup;
    if (keys && !write) {
        if (ImGui::IsKeyPressed(ImGuiKey_Enter, false) || ImGui::IsKeyPressed(ImGuiKey_KeypadEnter, false))
            write = t.close();
        else if (ImGui::IsKeyPressed(ImGuiKey_Backspace, false) || ImGui::IsKeyPressed(ImGuiKey_Delete, false))
            write = t.erase();
        else if (ImGui::IsKeyPressed(ImGuiKey_Escape, false) && !t.cancel())
            d.on = false;  // nothing left to cancel: leave Draw mode
    }
    if (write) modeler_outline_write(m, *write);
}

void Editor::modeler_outline_overlay(const ModelViewCamera& camera, float x0, float y0, float w, float h) {
    ModelerUi::Outline& d = modeler_.outline;
    const OutlineDraw& t = d.tool;
    ImDrawList* list = ImGui::GetWindowDrawList();
    list->PushClipRect(ImVec2(x0, y0), ImVec2(x0 + w, y0 + h), true);
    const auto at = [&](OutlinePoint p, ImVec2& out) {
        double sx = 0, sy = 0;
        if (!t.screen(p, sx, sy)) return false;
        out = ImVec2(x0 + static_cast<float>(sx), y0 + static_cast<float>(sy));
        return true;
    };
    const auto line = [&](OutlinePoint a, OutlinePoint b, ImU32 color, float thick) {
        ImVec2 pa, pb;
        if (at(a, pa) && at(b, pb)) list->AddLine(pa, pb, color, thick);
    };
    const auto text = [&](float x, float y, ImU32 color, const std::string& s) {
        const float wrap = std::max(40.0f, w - 12);
        const ImVec2 size = ImGui::CalcTextSize(s.c_str(), nullptr, false, wrap);
        const ImVec2 p(x0 + x, y0 + (y < 0 ? h + y - size.y : y));
        list->AddRectFilled(ImVec2(p.x - 3, p.y - 1), ImVec2(p.x + size.x + 3, p.y + size.y + 1),
                            IM_COL32(20, 20, 24, 210));
        list->AddText(ImGui::GetFont(), ImGui::GetFontSize(), p, color, s.c_str(), nullptr, wrap);
    };

    // The grid of the outline's plane, over what the picture shows of it.
    OutlinePoint lo{}, hi{};
    int corners = 0;
    for (const auto& [cx, cy] : {std::pair{0.0f, 0.0f}, std::pair{w, 0.0f}, std::pair{0.0f, h}, std::pair{w, h}}) {
        Vec3 origin, direction;
        camera.ray(static_cast<double>(cx), static_cast<double>(cy), origin, direction);
        OutlinePoint p;
        if (!t.plane().hit(origin, direction, p)) break;
        for (std::size_t k = 0; k < 2; ++k)
            lo[k] = corners ? std::min(lo[k], p[k]) : p[k], hi[k] = corners ? std::max(hi[k], p[k]) : p[k];
        ++corners;
    }
    if (corners == 4) {
        double step = kSteps[std::clamp(d.step, 0, static_cast<int>(std::size(kSteps)) - 1)];
        if (step <= 0) step = 0.1;
        while (step * camera.focal * static_cast<double>(length(t.plane().u)) < 8 && step < 1e6) step *= 10;
        for (std::size_t k = 0; k < 2; ++k) {
            const double first = std::ceil(lo[k] / step), last = std::floor(hi[k] / step);
            for (int i = 0; i < 400 && first + i <= last; ++i) {
                const double v = (first + i) * step;
                const OutlinePoint a = k == 0 ? OutlinePoint{v, lo[1]} : OutlinePoint{lo[0], v},
                                   b = k == 0 ? OutlinePoint{v, hi[1]} : OutlinePoint{hi[0], v};
                line(a, b, std::abs(v) < step / 2 ? kAxis : kGrid, 1);
            }
        }
    } else {
        text(6, 6, kCross, "This view sees the outline edge-on: pick another view.");
    }

    // The edited node's loops; an edge of the picked point that passes through another is red.
    const OutlineLoops& loops = t.loops();
    const std::optional<OutlinePick> picked = t.picked();
    for (std::size_t l = 0; l < loops.size(); ++l) {
        const ModelOutlineLoop& loop = loops[l];
        const std::size_t n = loop.size();
        for (std::size_t i = 0; i < n; ++i) {
            const bool moving =
                t.pressed() && picked && picked->loop == l && (picked->index == i || picked->index == (i + 1) % n);
            const bool bad = moving && t.crosses(loop[i], loop[(i + 1) % n]);
            line(loop[i], loop[(i + 1) % n], bad ? kCross : l == 0 ? kOutline : kHole, bad ? 3.0f : 2.0f);
        }
        for (std::size_t i = 0; i < n; ++i) {
            ImVec2 p;
            if (!at(loop[i], p)) continue;
            const bool mine = picked && picked->loop == l && picked->index == i;
            list->AddCircleFilled(p, mine ? 5.5f : 3.5f, mine ? kDraft : l == 0 ? kOutline : kHole);
        }
    }

    // The drawing: its edges, the first point to close on, and the edge to where the mouse is.
    const ModelOutlineLoop& draft = t.draft();
    const std::vector<bool>& crossed = t.draft_crossings();
    for (std::size_t i = 0; i + 1 < draft.size(); ++i)
        line(draft[i], draft[i + 1], crossed[i] ? kCross : kDraft, crossed[i] ? 3.0f : 2.0f);
    const bool closeCrosses = draft.size() >= 3 && t.crosses(draft.back(), draft.front());
    if (draft.size() >= 3) line(draft.back(), draft.front(), closeCrosses ? kCross : IM_COL32(245, 245, 245, 70), 1);
    for (std::size_t i = 0; i < draft.size(); ++i) {
        ImVec2 p;
        if (!at(draft[i], p)) continue;
        list->AddCircleFilled(p, 3.5f, kDraft);
        if (i == 0) list->AddCircle(p, 8, kDraft, 0, 1.5f);
    }
    const ImVec2 mouse = ImGui::GetIO().MousePos;
    OutlinePoint cursor{};
    const bool over = mouse.x >= x0 && mouse.y >= y0 && mouse.x < x0 + w && mouse.y < y0 + h &&
                      t.point_at(static_cast<double>(mouse.x - x0), static_cast<double>(mouse.y - y0), cursor);
    if (over) {
        if (!draft.empty()) line(draft.back(), cursor, t.crosses(draft.back(), cursor) ? kCross : kDraft, 1);
        ImVec2 p;
        if (at(cursor, p)) list->AddCircle(p, 4, kDraft);
        text(6, 6, kDraft, std::format("x {}, y {} m", cursor[0], cursor[1]));
    }
    std::string status = t.message();
    if (status.empty() && closeCrosses) status = "Closing here would make the outline cross itself.";
    if (status.empty() && t.drawing_hole()) status = "Drawing a hole: close it like the outline.";
    if (status.empty() && t.knob_points()) status = "These points are written with a knob: they are not edited here.";
    if (!status.empty()) text(6, -6, kOutline, status);
    list->PopClipRect();
}

}  // namespace fa::editor
