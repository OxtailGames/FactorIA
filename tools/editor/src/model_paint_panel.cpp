// The paint mode of the Model panel (docs/editor/EDITOR_MODELING.md, "Painting on a model"): the brush's controls in the right
// column, the strokes and the brush ring on the picture, and the glue to the editor's undo. The rules are in model_paint_tool.h.
// The controls, the button and drag, and the ring are also the scene viewport's (scene_paint_tool.cpp).
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_doc.h"
#include "imgui_stdlib.h"
#include "inspector_model.h"
#include "model_paint_tool.h"
#include "project_browser_model.h"

namespace fa::editor {

namespace {

constexpr ImVec4 kBad{1.0f, 0.45f, 0.4f, 1.0f};
constexpr ImVec4 kWarn{1.0f, 0.75f, 0.3f, 1.0f};
constexpr const char* kChannelLabels[] = {"Base colour", "Roughness", "Metal", "Height", "Emission"};

void tip(const char* text) {
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) ImGui::SetTooltip("%s", text);
}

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
    }
    return *u.paint;
}

void Editor::model_paint_tick(ModelerModel& m) {
    ModelerUi& u = modeler_;
    if (!u.paint || showScenePaint_) return;  // (the brush is in the viewport: scene_paint_tick runs the tool)
    ModelPaintTool& t = *u.paint;
    t.overwrite = u.overwriteBaked;
    if (!u.painting && t.stroking()) t.cancel();  // (a stroke already let go is still written)
    // While the panel's own evaluation runs, opening waits: it would evaluate and unwrap the same model twice at once.
    if (m.busy() && !t.loading() && !t.stroking() && !t.pending()) return;
    t.tick(m.is_open() && m.valid() ? m.path() : std::string(), m.doc_revision());
    if (const std::optional<ModelPaintOutcome> out = t.take_outcome()) model_paint_outcome(*out);
}

void Editor::model_paint_outcome(const ModelPaintOutcome& out) {
    if (!out.ok) {
        if (modeler_.paint) modeler_.paint->say(out.error);
        notify(out.error, 2);
        return;
    }
    for (const std::string& w : out.warnings) notify(w, 1);
    model_paint_reload(out.files);
    if (out.step > 0) {
        // (`scene`: painted in the viewport, so undoing it does not open the model in the Model panel)
        undo_.push_back(Json::object(
            {{"$modelpaint", Json::object({{"step", out.step}, {"scene", showScenePaint_ || scenePaint_.wasOpen}})}}));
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

// ------------------------------------------------------------------------------------------------------------- controls --
void Editor::draw_model_paint_params(ModelerModel& m) { draw_model_paint_controls(m.path()); }

void Editor::draw_model_paint_controls(const std::string& doc) {
    ModelerUi& u = modeler_;
    ModelPaintTool& t = model_paint_tool();
    ModelPaintSettings& s = t.settings;
    const bool canEdit = play_ == PlayState::Edit;

    ImGui::TextUnformatted("Paint");
    const bool here = t.session() && t.session()->path() == doc;
    if (!t.error().empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kBad);
        ImGui::TextWrapped("%s", t.error().c_str());
        ImGui::PopStyleColor();
        if (ImGui::SmallButton("Try again")) t.invalidate();
        tip("Reads the model and its painted files again.");
    } else if (t.pending()) {
        ImGui::TextColored(kWarn, "Painting...");
    } else if (!here || t.loading()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kWarn);
        ImGui::TextWrapped("Preparing the model for painting (it is evaluated and unwrapped)...");
        ImGui::PopStyleColor();
    } else if (!t.session()->textured()) {
        ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
        ImGui::TextWrapped("The first stroke gives the model its texture, which takes a few seconds.");
        ImGui::PopStyleColor();
    }
    if (!t.message().empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kWarn);
        ImGui::TextWrapped("%s", t.message().c_str());
        ImGui::PopStyleColor();
    }

    ImGui::BeginDisabled(!canEdit);
    const float labels = ImGui::CalcTextSize("Roughness ").x + ImGui::GetStyle().ItemInnerSpacing.x;

    // ---- the brush
    ImGui::SeparatorText("Brush");
    ImGui::PushItemWidth(-labels);
    ImGui::SliderFloat("Radius", &s.radius, 0.002f, 2.0f, "%.3f m",
                       ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp);
    at_track("mod:paint:radius", canEdit);
    tip("The brush's radius on the surface, in metres.");
    ImGui::SliderFloat("Hardness", &s.hardness, 0.0f, 1.0f, "%.2f", ImGuiSliderFlags_AlwaysClamp);
    tip("The part of the radius painted in full; the rest fades out.");
    ImGui::SliderFloat("Opacity", &s.opacity, 0.0f, 1.0f, "%.2f", ImGuiSliderFlags_AlwaysClamp);
    tip("How much one stroke covers. Going over a spot again in the same stroke adds nothing.");
    ImGui::PopItemWidth();
    ImGui::Checkbox("Eraser", &s.erase);
    at_track("mod:paint:erase", canEdit);
    tip("The ticked channels lose the paint of the layer instead of getting more.");
    fit_same_line("Pick value");
    if (ImGui::RadioButton("Pick value", u.paintPicking)) u.paintPicking = !u.paintPicking;
    at_track("mod:paint:pick", canEdit);
    tip("Click the model to take the colour or value the view shows there (Alt+click does the same).");

    // ---- what it paints
    ImGui::SeparatorText("Channels");
    for (std::size_t i = 0; i < kPaintChannels.size(); ++i) {
        const PaintChannel c = kPaintChannels[i];
        ImGui::PushID(int(i));
        ImGui::Checkbox("##on", &s.on[i]);
        at_track(std::string("mod:paint:on:") + paint_channel_name(c), canEdit);
        tip("Paint this channel.");
        ImGui::SameLine();
        ImGui::BeginDisabled(!s.on[i] || s.erase);
        if (paint_channel_is_grey(c)) {
            ImGui::SetNextItemWidth(-labels);
            ImGui::SliderFloat(kChannelLabels[i], &s.grey_value(c), 0.0f, 1.0f, "%.2f", ImGuiSliderFlags_AlwaysClamp);
        } else {
            std::array<float, 3>& colour = c == PaintChannel::Base ? s.baseColor : s.emissionColor;
            ImGui::ColorEdit3(kChannelLabels[i], colour.data(), ImGuiColorEditFlags_NoInputs);
        }
        ImGui::EndDisabled();
        ImGui::PopID();
    }

    ImGui::SeparatorText("Symmetry");
    ImGui::Checkbox("X", &s.mirrorX);
    at_track("mod:paint:mirror_x", canEdit);
    tip("Every stroke is mirrored across the plane x = 0 of the model.");
    ImGui::SameLine();
    ImGui::Checkbox("Y", &s.mirrorY);
    tip("Every stroke is mirrored across the plane y = 0 of the model.");
    ImGui::SameLine();
    ImGui::Checkbox("Z", &s.mirrorZ);
    tip("Every stroke is mirrored across the plane z = 0 of the model.");

    // ---- the stencil
    ImGui::SeparatorText("Stencil");
    if (ImGui::Checkbox("Use a stencil", &s.stencil) && !s.stencil) u.paintPlacing = false;
    at_track("mod:paint:stencil", canEdit);
    tip("A picture projected on the model: strokes reveal it, or Stamp paints all of it.");
    if (s.stencil) {
        ImGui::SetNextItemWidth(-ImGui::GetFrameHeight() - ImGui::GetStyle().ItemInnerSpacing.x);
        ImGui::InputTextWithHint("##stencil_image", "assets/logo.png", &s.stencilImage);
        at_track("mod:paint:stencil_image", canEdit);
        tip("A picture of the project (type its path, drop it from the Project panel or pick it).");
        if (ImGui::BeginDragDropTarget()) {
            const ImGuiPayload* live = ImGui::GetDragDropPayload();
            if (live && live->IsDataType(kAssetPayload) && live->Data) {
                const std::string dropped(static_cast<const char*>(live->Data));
                if (!asset_file_matches("texture", dropped))
                    ImGui::SetTooltip("This takes a picture (png, jpg, bmp or tga)");
                else if (ImGui::AcceptDragDropPayload(kAssetPayload))
                    s.stencilImage = dropped;
            }
            ImGui::EndDragDropTarget();
        }
        ImGui::SameLine(0, ImGui::GetStyle().ItemInnerSpacing.x);
        if (ImGui::BeginCombo("##stencil_pick", "", ImGuiComboFlags_NoPreview)) {
            auto& cache = assetFiles_["texture"];  // the inspector's list: refreshed at most every 2 s
            if (cache.first + 2.0 < time_ || cache.second.empty()) {
                cache.first = time_;
                cache.second = list_asset_choices(projectDir_, "texture");
            }
            for (const std::string& file : cache.second)
                if (ImGui::Selectable(file.c_str(), file == s.stencilImage)) s.stencilImage = file;
            if (cache.second.empty()) ImGui::TextDisabled("No pictures in the project.");
            ImGui::EndCombo();
        }
        ImGui::PushItemWidth(-labels);
        ImGui::SliderFloat("Size", &s.stencilSize, 0.01f, 5.0f, "%.3f m",
                           ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp);
        tip("The side of the square the picture is projected to, in metres.");
        ImGui::SliderFloat("Rotation", &s.stencilRotation, -180.0f, 180.0f, "%.0f deg", ImGuiSliderFlags_AlwaysClamp);
        tip("Turns the picture around the direction it is projected in, in degrees.");
        ImGui::PopItemWidth();
        ImGui::Checkbox("Tint with the colour", &s.stencilTint);
        tip("Off: the picture's own colours. On: they are multiplied by the channel's colour.");
        if (ImGui::RadioButton("Place", u.paintPlacing)) u.paintPlacing = !u.paintPlacing;
        at_track("mod:paint:place", canEdit);
        tip("Click the model to put the stencil there, facing out of the surface.");
        fit_same_line("Stamp");
        ImGui::BeginDisabled(!s.stencilPlaced || s.stencilImage.empty() || !t.ready());
        if (ImGui::Button("Stamp")) model_paint_outcome(t.stamp());
        at_track("mod:paint:stamp", canEdit && s.stencilPlaced && !s.stencilImage.empty() && t.ready());
        agent_replaces(u.overwriteBaked);
        ImGui::EndDisabled();
        tip("Paints the whole picture where it was placed.");
        if (!s.stencilPlaced) ImGui::TextDisabled("Not placed yet.");
    }

    // ---- the layers
    ImGui::SeparatorText("Layers");
    if (here) {
        const std::vector<PaintSessionLayer>& layers = t.session()->layers();
        const auto found =
            std::find_if(layers.begin(), layers.end(), [&](const PaintSessionLayer& l) { return l.name == s.layer; });
        const bool idle = canEdit && t.ready();
        // (while the session is read again its list is the old one: a layer just added is not in it yet)
        if (t.ready() && found == layers.end() && !layers.empty()) s.layer = layers.back().name;
        for (std::size_t i = layers.size(); i-- > 0;) {  // the top layer first
            const PaintSessionLayer& l = layers[i];
            ImGui::PushID(int(i));
            const std::string text =
                std::format("{}  ({}{:.0f}%, {})", l.name, l.visible ? "" : "hidden, ", l.opacity * 100, l.blend);
            if (ImGui::Selectable(text.c_str(), l.name == s.layer)) s.layer = l.name;
            at_track("mod:paint:layer:" + l.name, canEdit);
            ImGui::PopID();
        }
        const auto picked =
            std::find_if(layers.begin(), layers.end(), [&](const PaintSessionLayer& l) { return l.name == s.layer; });
        ImGui::BeginDisabled(!idle);
        ImGui::SetNextItemWidth(-ImGui::CalcTextSize("Add layer").x - ImGui::GetStyle().FramePadding.x * 2 -
                                ImGui::GetStyle().ItemSpacing.x);
        ImGui::InputTextWithHint("##new_layer", "name of a new layer", &u.paintNewLayer);
        at_track("mod:paint:new_layer", idle);
        ImGui::SameLine();
        if (ImGui::Button("Add layer") && !u.paintNewLayer.empty()) {
            const ModelPaintOutcome out = t.layer_edit(Json::object({{"op", "add"}, {"layer", u.paintNewLayer}}));
            if (out.ok) {
                s.layer = u.paintNewLayer;
                u.paintNewLayer.clear();
            }
            model_paint_outcome(out);
        }
        at_track("mod:paint:add_layer", idle);
        tip("Adds an empty layer above the others and picks it: the next stroke goes there.");
        if (picked != layers.end()) {
            const int index = int(picked - layers.begin());
            const std::string name = picked->name;
            ImGui::BeginDisabled(index + 1 >= int(layers.size()));
            if (ImGui::Button("Up"))
                model_paint_outcome(
                    t.layer_edit(Json::object({{"op", "order"}, {"layer", name}, {"index", index + 1}})));
            ImGui::EndDisabled();
            tip("Moves the layer up, over the one above it.");
            fit_same_line("Down");
            ImGui::BeginDisabled(index == 0);
            if (ImGui::Button("Down"))
                model_paint_outcome(
                    t.layer_edit(Json::object({{"op", "order"}, {"layer", name}, {"index", index - 1}})));
            ImGui::EndDisabled();
            tip("Moves the layer down, under the one below it.");
            fit_same_line("Fill");
            if (ImGui::Button("Fill")) {
                const Json brush = s.brush_args();
                Json args = Json::object({{"op", "fill"}, {"layer", name}, {"opacity", s.opacity}});
                for (const char* key : {"paint", "erase"})
                    if (brush.contains(key)) args[key] = brush[key];
                model_paint_outcome(t.layer_edit(std::move(args)));
            }
            at_track("mod:paint:fill", idle);
            tip("Puts the ticked channels on the whole layer (the Eraser clears them).");
            fit_same_line("Remove...");
            if (ImGui::Button("Remove...")) u.paintRemove = name;
            at_track("mod:paint:remove", idle);
            tip("Removes the layer and what is painted on it, after asking. Undo brings it back.");
            if (u.paintRemove == name) {
                ImGui::TextWrapped("Remove the layer '%s' and what is painted on it?", name.c_str());
                if (ImGui::Button("Yes, remove it")) {
                    u.paintRemove.clear();
                    model_paint_outcome(t.layer_edit(Json::object({{"op", "remove"}, {"layer", name}})));
                }
                at_track("mod:paint:remove_yes", idle);
                fit_same_line("Keep it");
                if (ImGui::Button("Keep it")) u.paintRemove.clear();
            }
            // The sliders write when they are let go: one command and one undo step per change.
            if (u.paintLayerName != name || !u.paintLayerEditing) {
                u.paintLayerName = name;
                u.paintLayerOpacity = picked->opacity;
            }
            ImGui::PushItemWidth(-labels);
            ImGui::SliderFloat("Layer##opacity", &u.paintLayerOpacity, 0.0f, 1.0f, "%.2f opacity",
                               ImGuiSliderFlags_AlwaysClamp);
            u.paintLayerEditing = ImGui::IsItemActive();
            const bool write = ImGui::IsItemDeactivatedAfterEdit();
            std::string blend;
            if (ImGui::BeginCombo("Blend", picked->blend.c_str())) {
                for (const std::string& mode : image_blend_names())
                    if (ImGui::Selectable(mode.c_str(), mode == picked->blend) && mode != picked->blend) blend = mode;
                ImGui::EndCombo();
            }
            ImGui::PopItemWidth();
            // (last: the commands replace the list the pointers above point into)
            if (write)
                model_paint_outcome(
                    t.layer_edit(Json::object({{"op", "opacity"}, {"layer", name}, {"opacity", u.paintLayerOpacity}})));
            else if (!blend.empty())
                model_paint_outcome(t.layer_edit(Json::object({{"op", "blend"}, {"layer", name}, {"blend", blend}})));
        }
        ImGui::EndDisabled();
    } else {
        ImGui::TextDisabled("...");
    }
    ImGui::Spacing();
    ImGui::Checkbox("Replace foreign file", &u.overwriteBaked);
    tip("Bake over a .glb that nothing of ours made (no recipe in assets.json). Off: the stroke stops with a message "
        "instead.");
    ImGui::EndDisabled();
}

// --------------------------------------------------------------------------------------------------------------- canvas --
void Editor::model_paint_input(const ModelViewCamera& camera, float x0, float y0, bool hovered) {
    ModelPaintTool& t = model_paint_tool();
    const PaintHitAt hit_at = [&](float x, float y) {
        Vec3 origin, direction;
        camera.ray(double(x - x0), double(y - y0), origin, direction);
        return t.raycast(origin, direction);
    };
    model_paint_stroke_input(hit_at, ImGui::IsItemActivated() && ImGui::IsMouseDown(ImGuiMouseButton_Left),
                             hovered || ImGui::IsItemActive());
}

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

void Editor::model_paint_overlay(const ModelViewCamera& camera, float x0, float y0) {
    const PaintToScreen project = [&](Vec3 point, float& x, float& y) {
        double sx = 0, sy = 0, depth = 0;
        if (!camera.project(point, sx, sy, depth)) return false;
        x = x0 + float(sx);
        y = y0 + float(sy);
        return true;
    };
    model_paint_draw_brush(project, x0, y0);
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
