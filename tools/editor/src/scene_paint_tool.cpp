// Painting on a model in the scene viewport (Panels > Model paint; docs/editor/EDITOR_MODELING.md, "Painting in the scene").
// The brush, the stroke, the command and the undo steps are the Model panel's (model_paint_tool.h, model_paint_panel.cpp): one
// tool, held by the viewport while the Model paint section of the selected entity has it armed (scene_paint_section.cpp).
// What is here is the entity: its transform against the model's space, what is in front of it, and what the section shows.

#include <algorithm>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <format>

#include "brush_view.h"
#include "inspector_drawers.h"
#include "inspector_model.h"
#include "editor_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/components_world.h"
#include "fa/tooling/model_paint_session.h"
#include "fa/tooling/project_fs.h"
#include "imgui_internal.h"
#include "model_paint_tool.h"
#include "tool_sections.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

float diagonal(const MeshData& mesh) { return length(mesh.bmax - mesh.bmin); }

// Whether the renderer draws this triangle for a ray going `direction` (in the model's space): it culls the side that
// faces away, unless the material is double sided. A mirrored entity is drawn from outside like any other, and in the
// model's space the side that faces the ray is the same.
bool drawn(const MeshData& mesh, int triangle, Vec3 direction) {
    if (triangle < 0 || std::size_t(triangle) * 3 + 2 >= mesh.indices.size()) return true;
    const std::uint32_t first = std::uint32_t(triangle) * 3;
    for (const MeshSubmesh& sub : mesh.submeshes)
        if (first >= sub.start && first - sub.start < sub.count && sub.material.doubleSided) return true;
    Vec3 p[3];
    for (int k = 0; k < 3; ++k) {
        const std::size_t v = std::size_t(mesh.indices[first + std::size_t(k)]) * 3;
        if (v + 2 >= mesh.positions.size()) return true;
        p[k] = {mesh.positions[v], mesh.positions[v + 1], mesh.positions[v + 2]};
    }
    return dot(cross(p[1] - p[0], p[2] - p[0]), direction) < 0;
}

std::string entity_label(World& w, Entity e) {
    const std::string name = w.info(e).name;
    return name.empty() ? std::string(w.id_of(e)) : name;
}

Vec3 axis_scales(const Mat4& world) {
    return {length(world.transform_dir({1, 0, 0})), length(world.transform_dir({0, 1, 0})),
            length(world.transform_dir({0, 0, 1}))};
}

}  // namespace

PaintPlacement PaintPlacement::of(const Mat4& world, Vec3 offset) {
    PaintPlacement out;
    out.world = world;
    out.offset = offset;
    const Vec3 x = world.transform_dir({1, 0, 0}), y = world.transform_dir({0, 1, 0}),
               z = world.transform_dir({0, 0, 1});
    const float det = dot(cross(x, y), z);
    const float size = length(x) * length(y) * length(z);
    out.flat = !(size > 1e-18f && std::abs(det) > 1e-6f * size);
    if (!out.flat) out.inverse = world.inverse();
    return out;
}

std::optional<ScenePaintHit> raycast_painted(const PaintCanvas& canvas, const MeshData& mesh,
                                             const PaintPlacement& placement, Vec3 origin, Vec3 direction) {
    if (placement.flat) return std::nullopt;
    const Vec3 from = placement.inverse.transform_point(origin) - placement.offset;
    const Vec3 along = placement.inverse.transform_dir(direction);
    const float scale = length(along);
    if (!(scale > 1e-20f)) return std::nullopt;
    const Vec3 unit = along * (1.0f / scale);
    const float step = diagonal(mesh) * 1e-5f + 1e-6f;
    float travelled = 0;
    for (int culled = 0; culled < 16; ++culled) {
        std::optional<PaintHit> hit = canvas.raycast(from + unit * travelled, unit);
        if (!hit) return std::nullopt;
        const float at = travelled + hit->distance;
        if (drawn(mesh, hit->triangle, unit)) {
            hit->distance = at;
            return ScenePaintHit{*hit, at / scale};
        }
        travelled = at + step;
    }
    return std::nullopt;
}

std::string paint_radius_note(const Mat4& world, float radius) {
    const Vec3 s = axis_scales(world);
    const float lo = std::min({s.x, s.y, s.z}), hi = std::max({s.x, s.y, s.z});
    if (std::abs(lo - 1.0f) < 1e-3f && std::abs(hi - 1.0f) < 1e-3f) return "";
    if (hi - lo <= 1e-3f * hi)
        return std::format("The radius is in metres of the model: on this entity (scale {:.3g}) it covers {:.3g} m.",
                           hi, radius * hi);
    return std::format("The radius is in metres of the model: on this entity (scale {:.3g}, {:.3g}, {:.3g}) the brush "
                       "is stretched with "
                       "it, as the ring shows.",
                       s.x, s.y, s.z);
}

// The selected entity, and the model document its mesh was baked from (asked again when assets.json changes).
void Editor::scene_paint_target() {
    ScenePaintUi& s = scenePaint_;
    ModelerUi& u = modeler_;
    World& w = world();
    const Entity e = selected();
    const MeshRenderer* mr = e.is_null() ? nullptr : w.get<MeshRenderer>(e);
    const std::string target = mr ? w.id_of(e) : std::string();
    const std::string mesh = mr ? mr->mesh : std::string();
    if (target != s.target || mesh != s.mesh || scenePath_ != s.scene) {
        if (s.armed && u.paint && u.paint->stroking()) u.paint->cancel();
        s.target = target;
        s.mesh = mesh;
        s.scene = scenePath_;
        s.doc.clear();
        s.why.clear();
        s.behind.clear();
        s.manifestTime = -1;
        s.collectedAt = -1.0;
        s.place.reset();
        u.paintHit.reset();
        u.paintArmed = false;
    }
    if (s.target.empty()) return;
    std::int64_t time = 0;
    if (const auto path = resolve_project_path(projectDir_, assets::kManifestFile); path.ok()) {
        std::error_code ec;
        const auto written = std::filesystem::last_write_time(*path, ec);
        if (!ec) time = std::int64_t(written.time_since_epoch().count());
    }
    if (time != s.manifestTime) {
        s.manifestTime = time;
        const Result<std::string> doc = paint_model_of_mesh(projectDir_, s.mesh);
        s.doc = doc.ok() ? *doc : std::string();
        s.why = doc.ok() ? std::string() : doc.error().message + " " + doc.error().hint;
    }
}

void Editor::scene_paint_tick() {
    ScenePaintUi& s = scenePaint_;
    ModelerUi& u = modeler_;
    // one brush: arming this one takes it from the Model panel, and turning Paint on there gives this one up
    if (s.armed) {
        if (!s.wasArmed)
            u.painting = false;
        else if (u.painting && !s.modelerWasPainting)
            disarm_tool(ToolKind::ScenePaint);
    }
    s.modelerWasPainting = u.painting;
    if (!s.armed) {
        if (!s.wasArmed) return;
        if (u.paint) {
            // given up: the stroke under the mouse is dropped, one already let go is still written
            if (u.paint->stroking()) u.paint->cancel();
            u.paintHit.reset();
            u.paintArmed = false;
            if (!showModeler_) {  // (else the Model panel ticks the tool from here on)
                if (play_ != PlayState::Edit) return;
                u.paint->tick({}, 0);
                if (const auto out = u.paint->take_outcome()) model_paint_outcome(*out);
                if (u.paint->pending() || u.paint->writing() || u.paint->loading() || u.paint->session()) {
                    wake_in(0.03, "model paint");
                    return;
                }
            }
        }
        s.wasArmed = false;
        return;
    }
    s.wasArmed = true;
    if (play_ != PlayState::Edit) return;  // (update_tool_sections gives the tool up)

    scene_paint_target();
    // (a stroke whose release the viewport never saw: it was closed or hidden under another tab mid-drag)
    if (u.paint && u.paint->stroking() && uiFrame_ - s.frameSeen > 1) u.paint->cancel();

    World& w = world();
    if (!s.doc.empty()) {
        // the meshes that may stand in front of the model are read a few per frame, never all at the first click
        const auto began = std::chrono::steady_clock::now();
        s.ready = true;
        const ImportLimits limits = w.import_limits();
        for (const Entity other : w.entities()) {
            const MeshRenderer* m = w.get<MeshRenderer>(other);
            if (!m || m->mesh.empty() || MeshStore::is_id(m->mesh) || s.warmed.contains(m->mesh)) continue;
            if (!autotest_ && std::chrono::steady_clock::now() - began > std::chrono::milliseconds(4)) {
                s.ready = false;
                break;
            }
            (void)load_mesh_surface(w.meshes(), m->mesh, limits);
            s.warmed.insert(m->mesh);
        }
        if (!s.ready) wake_in(0.0, "scene paint");  // the rest is read in the next frames
    }

    if (s.doc.empty() && !u.paint) return;
    ModelPaintTool& t = model_paint_tool();
    t.overwrite = u.overwriteBaked;
    t.tick(s.doc, 0);
    if (const std::optional<ModelPaintOutcome> out = t.take_outcome()) model_paint_outcome(*out);
    if (t.loading() || t.pending() || t.writing() || t.stroking()) wake_in(0.03, "model paint");
}

void Editor::set_scene_paint(bool armed) {
    if (!armed) {
        disarm_tool(ToolKind::ScenePaint);
        return;
    }
    arm_tool(ToolKind::ScenePaint);
    scenePaint_.armed = true;
}

bool Editor::scene_paint_stroking() const {
    const ModelerUi& u = modeler_;
    return scenePaint_.armed && u.paint && (u.paint->stroking() || u.paint->pending() || u.paintArmed);
}

bool Editor::scene_paint_active() {
    const ScenePaintUi& s = scenePaint_;
    if (!s.armed || play_ != PlayState::Edit || s.doc.empty() || !modeler_.paint) return false;
    const Entity e = selected();
    return !e.is_null() && world().id_of(e) == s.target;
}

// What the section shows and nothing else would build it again for.
std::size_t Editor::scene_paint_shown() {
    const ScenePaintUi& s = scenePaint_;
    std::size_t h = s.armed ? 2 : 1;
    const auto mix = [&h](std::size_t value) { h ^= value + 0x9e3779b9u + (h << 6) + (h >> 2); };
    const auto text = [&](const std::string& value) { mix(std::hash<std::string>{}(value)); };
    const auto number = [&](float value) { mix(std::hash<float>{}(value)); };
    const Entity e = selected();
    if (toolSections_ && toolSections_->scenePaint.opened() && !e.is_null() && world().has<MeshRenderer>(e)) {
        mix(static_cast<std::size_t>(world().entity_revision(e)));
        mix(static_cast<std::size_t>(files_revision()));
    }
    if (!s.armed) return h;
    const ModelerUi& u = modeler_;
    text(s.doc);
    text(s.why);
    text(s.behind);
    mix(static_cast<std::size_t>((s.ready ? 1 : 0) | (u.paintPicking ? 2 : 0) | (u.paintPlacing ? 4 : 0)));
    ModelPaintTool* const t = u.paint.get();
    if (!t) return h;
    mix(static_cast<std::size_t>((t->pending() ? 1 : 0) | (t->writing() ? 2 : 0) | (t->loading() ? 4 : 0) |
                                 (t->ready() ? 8 : 0)));
    text(t->error());
    text(t->message());
    if (const ModelPaintSession* session = t->session()) {
        text(session->path());
        mix(session->textured() ? 1u : 2u);
        for (const PaintSessionLayer& layer : session->layers()) {
            text(layer.name);
            text(layer.blend);
            number(layer.opacity);
            mix(layer.visible ? 1u : 2u);
        }
    }
    // (a click in the viewport picks a value or places the stencil)
    const ModelPaintSettings& p = t->settings;
    for (const float value : p.baseColor) number(value);
    for (const float value : p.emissionColor) number(value);
    for (std::size_t i = 0; i < kPaintChannels.size(); ++i)
        if (paint_channel_is_grey(kPaintChannels[i])) number(t->settings.grey_value(kPaintChannels[i]));
    number(p.radius);
    mix(p.stencilPlaced ? 1u : 2u);
    return h;
}

void Editor::declare_scene_paint_section(toolui::Ui& ui, InspectorHost& inspector, const std::string& id,
                                         bool playing) {
    World& w = world();
    const Entity e = w.find_by_id(id);
    const MeshRenderer* mr = w.get<MeshRenderer>(e);
    if (!mr) return;
    ScenePaintUi& s = scenePaint_;
    ScenePaintSection& section = toolSections_->scenePaint;
    ScenePaintHost h;
    h.playing = playing;
    h.armed = s.armed;
    h.name = entity_label(w, e);
    if (section.opened() && !playing) {  // a folded section reads nothing
        scene_paint_target();
        h.document = s.doc;
        h.why = s.why;
        const auto note = [&](const char* key, const toolui::Text& text, bool warning) {
            h.notes.push_back({key, text, warning});
        };
        if (!h.document.empty()) {
            if (!mr->texture.empty()) note("texture", "editor.scenepaint.texture"_k, true);
            if (!mr->material.empty()) note("material", "editor.scenepaint.material"_k, true);
            const auto white = [](const Color& c) { return c.r >= 0.999f && c.g >= 0.999f && c.b >= 0.999f; };
            if (!white(mr->color) || !white(mr->tint)) note("color", "editor.scenepaint.color"_k, false);
            const PaintPlacement place = PaintPlacement::of(w.world_matrix(e), {});
            if (place.flat) note("flat", "editor.scenepaint.flat"_k, true);
            const float radius = modeler_.paint ? modeler_.paint->settings.radius : ModelPaintSettings{}.radius;
            if (const std::string scaled = paint_radius_note(place.world, radius); !scaled.empty() && !place.flat)
                note("scale", toolui::literal_text(scaled), false);
            if (w.has<Animator>(e)) note("animator", "editor.scenepaint.animator"_k, false);
            if (s.armed && !s.ready) note("preparing", "editor.scenepaint.preparing"_k, false);
            if (s.armed && !s.behind.empty())
                note("behind", toolui::Text("editor.scenepaint.behind"_k, Json{{"name", s.behind}}), false);
        }
    }
    h.setArmed = [this](bool armed) {
        set_scene_paint(armed);
        shell_->ui().invalidate();
        wake_in(0.0, "inspector");
    };
    const std::string document = h.document;
    h.controls = [this, &inspector, document](toolui::Ui& into) { declare_scene_brush(into, document, inspector); };
    h.named = [&inspector](std::string_view name, std::string_view node) {
        inspector.named(std::string(name), node, true);
    };
    section.declare(ui, h);
}

bool Editor::scene_paint_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    ScenePaintUi& s = scenePaint_;
    ModelerUi& u = modeler_;
    ModelPaintTool& t = model_paint_tool();
    World& w = world();
    const Entity e = selected();
    s.frameSeen = uiFrame_;
    s.behind.clear();
    s.place.reset();
    u.paintHit.reset();
    const ModelPaintSession* session = t.session();
    if (!s.ready || !session || session->path() != s.doc || !w.active_in_hierarchy(e)) return false;

    const ImGuiIO& io = ImGui::GetIO();
    const ViewMap map{&r, imgMin, size};
    const CameraMask mask = CameraMask::of(w, r.view_camera_at(map.design(io.MousePos)));
    if (!mask.draws(w, e)) return false;  // the camera of the viewport does not draw it
    s.place = PaintPlacement::of(w.world_matrix(e), session->origin_offset());

    if (!hovered && !t.stroking()) {
        s.collectedAt = -1.0;
    } else if (s.collectedAt < 0.0 || (!t.stroking() && time_ - s.collectedAt >= 0.15)) {
        // what can be in front: kept while a stroke lasts
        s.occluders = collect_surface_scene(w, kNullEntity);
        std::erase_if(s.occluders.items,
                      [&](const SurfaceItem& item) { return item.entity == e || !mask.draws(w, item.entity); });
        s.collectedAt = time_;
    }

    std::string behind;
    const PaintHitAt hit_at = [&](float x, float y) -> std::optional<PaintHit> {
        behind.clear();
        Vec3 origin, direction;
        r.view_screen_ray(map.design(ImVec2(x, y)), origin, direction);
        const auto mine = raycast_painted(session->canvas(), session->mesh(), *s.place, origin, direction);
        if (!mine) return std::nullopt;
        const float nearer = mine->t * (1.0f - 1e-4f);
        if (const auto front = cast_surface_scene(s.occluders, origin, direction); front && front->t < nearer) {
            if (w.alive(front->entity)) behind = entity_label(w, front->entity);
            return std::nullopt;
        }
        for (const Entity ground : w.entities()) {
            if (ground == e || !w.has<Terrain3D>(ground) || !w.active_in_hierarchy(ground) || !mask.draws(w, ground))
                continue;
            Vec3 point;
            if (terrain_under_mouse(w, ground, map, ImVec2(x, y), point) &&
                dot(point - origin, direction) / dot(direction, direction) < nearer) {
                behind = entity_label(w, ground);
                return std::nullopt;
            }
        }
        return mine->hit;
    };

    const bool over = hovered && hit_at(io.MousePos.x, io.MousePos.y).has_value();
    s.behind = behind;
    bool pressed = hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left);
    if (pressed && !over) {
        // a press beside the model may be dragged onto it; a press on another entity selects that one
        const Entity other = pick_at(map.design(io.MousePos));
        pressed = other.is_null() || other == e;
    }
    model_paint_stroke_input(hit_at, pressed, hovered || t.stroking());
    return over || t.stroking();
}

void Editor::scene_paint_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size) {
    if (!scene_paint_active() || !scenePaint_.place) return;
    const PaintPlacement place = *scenePaint_.place;
    const ViewMap map{&r, imgMin, size};
    const PaintToScreen project = [&](Vec3 point, float& x, float& y) {
        const Vec3 at = place.to_world(point);
        if (!r.view_in_front(at)) return false;
        const ImVec2 screen = map.to_screen(at);
        x = screen.x;
        y = screen.y;
        return true;
    };
    dl->PushClipRect(imgMin, ImVec2(imgMin.x + size.x, imgMin.y + size.y), true);
    model_paint_draw_brush(project, imgMin.x, imgMin.y);
    dl->PopClipRect();
}

}  // namespace fa::editor
