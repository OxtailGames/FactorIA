// The paint mode of the Model panel (docs/editor/EDITOR_MODELING.md, "Painting on a model"): the strokes and the brush
// ring on the picture, and the glue to the editor's undo. The rules are in model_paint_tool.h, the controls in
// modeler_panel_more.cpp. The button and drag, and the ring, are also the scene viewport's (scene_paint_tool.cpp).
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_doc.h"
#include "inspector_model.h"
#include "model_paint_tool.h"
#include "project_browser_model.h"

namespace fa::editor {

namespace {

// The points of a circle of `radius` metres around `centre`, in the plane that faces `normal`, as screen points.
void draw_ring(const PaintToScreen& project, Vec3 centre, Vec3 normal, float radius, ImU32 colour, float thickness) {
    const Vec3 n = normalize(normal);
    const Vec3 ref = std::fabs(n.y) > 0.99f ? Vec3{0, 0, -1} : Vec3{0, 1, 0};
    const Vec3 a = normalize(cross(ref, n)), b = cross(n, a);
    constexpr int kSteps = 48;
    ImVec2 points[kSteps];
    for (int i = 0; i < kSteps; ++i) {
        const float angle = float(i) / kSteps * 6.2831853f;
        if (!project(centre + a * (std::cos(angle) * radius) + b * (std::sin(angle) * radius), points[i].x,
                     points[i].y))
            return;
    }
    ImGui::GetWindowDrawList()->AddPolyline(points, kSteps, colour, ImDrawFlags_Closed, thickness);
}

// The outline of the stencil's rectangle, with the frame model.paint.stroke gives it (a decal's).
void draw_stencil_outline(const PaintToScreen& project, const ModelPaintSettings& s, Vec3 position, Vec3 normal,
                          ImU32 colour) {
    const Vec3 n = normalize(normal);
    const Vec3 ref = std::fabs(n.y) > 0.99f ? Vec3{0, 0, -1} : Vec3{0, 1, 0};
    const Vec3 r = normalize(cross(ref, n)), u = cross(n, r);
    const float turn = s.stencilRotation * 0.017453293f;
    const Vec3 right = r * std::cos(turn) + u * std::sin(turn), up = u * std::cos(turn) - r * std::sin(turn);
    const float half = s.stencilSize * 0.5f;
    const Vec3 corners[4] = {position - right * half + up * half, position + right * half + up * half,
                             position + right * half - up * half, position - right * half - up * half};
    ImVec2 points[4];
    for (int i = 0; i < 4; ++i)
        if (!project(corners[i], points[i].x, points[i].y)) return;
    ImGui::GetWindowDrawList()->AddPolyline(points, 4, colour, ImDrawFlags_Closed, 1.5f);
    // the picture's top edge
    ImGui::GetWindowDrawList()->AddLine(points[0], points[1], colour, 3.5f);
}

}  // namespace

ModelPaintTool& Editor::model_paint_tool() {
    ModelerUi& u = modeler_;
    if (!u.paint) {
        u.paint = std::make_unique<ModelPaintTool>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            after_command(name, args, r);
            return r;
        });
        if (autotest_) u.paint->set_async(false);
        // the files are written on the tool's own thread; what the command changed is noted here
        u.paint->set_written([this](const std::string& name, const Json& args, const CommandResult& r) {
            after_command(name, args, r);
        });
        u.paint->set_held([this] { return modeler_baking(); });
    }
    return *u.paint;
}

void Editor::model_paint_tick(ModelerModel& m) {
    ModelerUi& u = modeler_;
    if (!u.paint || scenePaint_.armed) return;  // (the brush is in the viewport: scene_paint_tick runs the tool)
    if (modeler_baking()) return;               // a stroke is written once the bake has read the files
    ModelPaintTool& t = *u.paint;
    t.overwrite = u.overwriteBaked;
    if (!u.painting && t.stroking()) t.cancel();  // (a stroke already let go is still written)
    // While the panel's own evaluation runs, opening waits: it would evaluate and unwrap the same model twice at once.
    if (m.busy() && !t.loading() && !t.stroking() && !t.pending()) return;
    t.tick(m.is_open() && m.valid() ? m.path() : std::string(), m.doc_revision());
    if (const std::optional<ModelPaintOutcome> out = t.take_outcome()) model_paint_outcome(*out);
}

void Editor::model_paint_outcome(const ModelPaintOutcome& out) {
    if (out.later) return;  // its command runs on the tool's thread: take_outcome() gives the result
    if (!out.ok) {
        if (modeler_.paint) modeler_.paint->say(out.error);
        notify(out.error, 2);
        return;
    }
    for (const std::string& w : out.warnings) notify(w, 1);
    model_paint_reload(out.files);
    if (out.step > 0) {
        // (`scene`: painted in the viewport, so undoing it does not open the model in the Model panel)
        undo_.push_back(
            Json::object({{"$modelpaint",
                           Json::object({{"step", out.step}, {"scene", scenePaint_.armed || scenePaint_.wasArmed}})}}));
        redo_.clear();
        lastEditKey_.clear();
        model_paint_collect_steps();
    }
    project_files_changed();
    if (modeler_.model) modeler_.model->poll_external();  // the first stroke names the texture in the document
}

// The scene draws the pictures and the model that were just written: read them now. The hot reload poll would see most of
// them a quarter of a second later, but not a second write within one step of the file system's clock.
void Editor::model_paint_reload(const std::vector<std::string>& files) {
    if (play_ != PlayState::Edit) return;  // (a running game is left to its own hot reload)
    std::vector<std::string> drawn;
    for (const std::string& file : files) {
        const std::string name = to_lower(file);
        if (name.ends_with(".png") || name.ends_with(".glb") || name.ends_with(".gltf")) drawn.push_back(file);
    }
    if (drawn.empty()) return;
    engine_->reload_assets(drawn);
    scenePicture_.touch();
}

void Editor::model_paint_collect_steps() {
    if (!modeler_.paint) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$modelpaint") && e["$modelpaint"].is_object() &&
                e["$modelpaint"].value("step", 0) > 0)
                keep.insert(e["$modelpaint"]["step"].get<int>());
    modeler_.paint->retain_steps(keep);
}

void Editor::model_paint_apply_undo(const Json& entry, bool forward) {
    ModelerUi& u = modeler_;
    const int id = entry["$modelpaint"].value("step", 0);
    if (!u.paint || !u.paint->has_step(id)) {
        notify("That paint edit is no longer remembered.", 1);
        return;
    }
    if (play_ != PlayState::Edit) {
        notify("Stop the game before undoing a paint edit.", 1);
        (forward ? redo_ : undo_).push_back(entry);
        return;
    }
    const std::string doc = u.paint->step_document(id);
    const bool fromScene = entry["$modelpaint"].value("scene", false);
    if (!fromScene && !doc.empty() && (!u.model || doc != u.model->path())) open_model_document(doc);
    const ModelPaintOutcome out = u.paint->apply_step(id, forward);
    if (!out.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") + " the paint edit: " + out.error, 2);
        return;
    }
    for (const std::string& w : out.warnings) notify(w, 1);
    model_paint_reload(out.files);
    (forward ? undo_ : redo_).push_back(entry);
    project_files_changed();
    if (u.model) u.model->poll_external();
}

// --------------------------------------------------------------------------------------------------------------- canvas --
void Editor::model_paint_stroke_input(const PaintHitAt& hit_at, bool pressed, bool watching) {
    ModelerUi& u = modeler_;
    ModelPaintTool& t = model_paint_tool();
    const ImGuiIO& io = ImGui::GetIO();
    const ImVec2 mouse = io.MousePos;
    u.paintHit.reset();
    if (watching) u.paintHit = hit_at(mouse.x, mouse.y);
    if (play_ != PlayState::Edit) return;

    if (pressed) {
        u.paintArmed = false;
        if (u.paintPicking || io.KeyAlt) {
            if (u.paintHit && t.pick(*u.paintHit)) u.paintPicking = false;
        } else if (u.paintPlacing) {
            if (u.paintHit) {
                t.settings.stencilPosition = u.paintHit->point;
                t.settings.stencilNormal = u.paintHit->normal;
                t.settings.stencilPlaced = true;
                u.paintPlacing = false;
            }
        } else {
            u.paintArmed = true;
        }
    }
    const bool down = ImGui::IsMouseDown(ImGuiMouseButton_Left);
    if ((t.stroking() || t.pending() || u.paintArmed) && ImGui::IsKeyPressed(ImGuiKey_Escape, false)) {
        t.cancel();
        u.paintArmed = false;
    }
    // A drag that starts beside the model begins its stroke where it reaches it.
    if (u.paintArmed && down && u.paintHit) {
        u.paintArmed = false;
        if (t.begin(u.paintHit->point)) {
            u.paintLastX = mouse.x;
            u.paintLastY = mouse.y;
        }
    }
    if (!down) u.paintArmed = false;
    if (!t.stroking()) return;
    // The mouse may move far in one frame: the surface is read along its way, so the stroke follows the model.
    const float dx = mouse.x - u.paintLastX, dy = mouse.y - u.paintLastY;
    const int steps = 1 + int(std::min(std::sqrt(dx * dx + dy * dy) / 6.0f, 31.0f));
    if (dx != 0 || dy != 0)
        for (int i = 1; i <= steps; ++i) {
            const float f = float(i) / float(steps);
            if (const auto hit = hit_at(u.paintLastX + dx * f, u.paintLastY + dy * f)) t.add(hit->point);
        }
    u.paintLastX = mouse.x;
    u.paintLastY = mouse.y;
    if (!down) t.release();
}

void Editor::model_paint_draw_brush(const PaintToScreen& project, float x0, float y0) {
    ModelerUi& u = modeler_;
    ModelPaintTool& t = model_paint_tool();
    const ModelPaintSettings& s = t.settings;
    const ImVec2 p0(x0, y0);
    ImDrawList* dl = ImGui::GetWindowDrawList();
    if (s.stencil && s.stencilPlaced)
        draw_stencil_outline(project, s, s.stencilPosition, s.stencilNormal, IM_COL32(120, 200, 255, 220));
    if (u.paintHit) {
        const PaintHit& hit = *u.paintHit;
        if (u.paintPlacing) {
            draw_stencil_outline(project, s, hit.point, hit.normal, IM_COL32(255, 220, 120, 255));
        } else {
            draw_ring(project, hit.point, hit.normal, s.radius, IM_COL32(0, 0, 0, 200), 3.0f);
            draw_ring(project, hit.point, hit.normal, s.radius, IM_COL32(255, 255, 255, 255), 1.0f);
            for (int mirror = 1; mirror < 8; ++mirror) {
                const bool mx = mirror & 1, my = mirror & 2, mz = mirror & 4;
                if ((mx && !s.mirrorX) || (my && !s.mirrorY) || (mz && !s.mirrorZ)) continue;
                const Vec3 flip{mx ? -1.0f : 1.0f, my ? -1.0f : 1.0f, mz ? -1.0f : 1.0f};
                draw_ring(project, {hit.point.x * flip.x, hit.point.y * flip.y, hit.point.z * flip.z},
                          {hit.normal.x * flip.x, hit.normal.y * flip.y, hit.normal.z * flip.z}, s.radius,
                          IM_COL32(255, 255, 255, 110), 1.0f);
            }
        }
    }
    const char* busy = t.pending() ? "Painting..." : (!t.session() && t.error().empty()) ? "Preparing..." : nullptr;
    if (busy) {
        const ImVec2 size = ImGui::CalcTextSize(busy);
        dl->AddRectFilled(ImVec2(p0.x + 6, p0.y + 6), ImVec2(p0.x + 18 + size.x, p0.y + 14 + size.y),
                          IM_COL32(0, 0, 0, 180), 4.0f);
        dl->AddText(ImVec2(p0.x + 12, p0.y + 10), IM_COL32(255, 210, 120, 255), busy);
    }
}

}  // namespace fa::editor
