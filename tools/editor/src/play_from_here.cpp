// Play from here (M113, package 2c): Play with the player's character put where the mouse points. The viewport's right click opens a
// menu on the surface under the cursor (a level, a primitive, a model, a terrain); Play > "Play from here" and Shift+F5 use the surface
// at the middle of the view.
//
// It is the normal Play (Editor::play: the scene is snapshotted, instantiated fresh and run; Stop gives the edit scene back), plus ONE
// change before the first frame: the player's entity is set down on the point (its feet on it, for a CharacterController3D) and turned
// to face the way the camera looks. Nothing is written to the scene, so Stop leaves the player where the edit scene had it.
#include <cmath>
#include <cstdio>
#include <optional>

#include "brush_view.h"
#include "editor_internal.h"
#include "level_guides.h"
#include "surface_pick.h"

namespace fa::editor {

namespace {

constexpr float kFeetClearance = 0.02f;  // the character starts this far over the surface, so it never begins inside it

Vec3 unit3(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return l > 1.0e-9f ? v * (1.0f / l) : fallback;
}

struct SurfaceUnderMouse {
    Vec3 point{0, 0, 0};
    float yaw = 0.0f;
    bool partial =
        false;  // the scene has more meshes than the search takes (kMaxSurfaceItems): the surface may be a farther one
};

// The nearest surface of the scene's meshes and terrains under `mouse`, with the heading of the camera ray.
std::optional<SurfaceUnderMouse> surface_under(World& w, Renderer& r, Vec2 imgMin, Vec2 size, Vec2 mouse) {
    const ViewMap map{&r, imgMin, size};
    Vec3 o, d;
    r.view_screen_ray(map.design(mouse), o, d);
    d = unit3(d, Vec3{0, 0, -1});
    if (!std::isfinite(o.x + o.y + o.z + d.x + d.y + d.z)) return std::nullopt;
    float best = 1.0e30f;
    SurfaceUnderMouse out;
    bool found = false;
    // one click collects the whole scene (a mesh not read before is loaded here, once per process): no per-frame cost
    const SurfaceScene scene = collect_surface_scene(w, kNullEntity);
    out.partial = scene.truncated;
    if (const auto hit = cast_surface_scene(scene, o, d)) {
        best = hit->t;
        out.point = hit->point;
        found = true;
    }
    w.each<Terrain3D>([&](Entity e, Terrain3D&) {
        Vec3 hit;
        if (!terrain_under_mouse(w, e, map, mouse, hit)) return;
        const float t = length(hit - o);
        if (t < best) {
            best = t;
            out.point = hit;
            found = true;
        }
    });
    if (!found) return std::nullopt;
    out.yaw = level_yaw_for_direction(d);
    return out;
}

}  // namespace

// The entity that Play from here puts down: the guide entity of a LevelGeometry (the open document's first), then the first
// CharacterController3D of the scene, then the first active entity tagged "Player".
Entity Editor::play_character() {
    World& w = world();
    auto usable = [&](Entity e) { return !e.is_null() && w.alive(e) && w.active_in_hierarchy(e); };
    const Entity open = level_geometry_entity();
    if (!open.is_null())
        if (const LevelGeometry* g = w.get<LevelGeometry>(open))
            if (usable(g->guideEntity)) return g->guideEntity;
    Entity guide = kNullEntity, first = kNullEntity;
    w.each<LevelGeometry>([&](Entity, LevelGeometry& g) {
        if (guide.is_null() && usable(g.guideEntity)) guide = g.guideEntity;
    });
    if (!guide.is_null()) return guide;
    w.each<CharacterController3D>([&](Entity e, CharacterController3D&) {
        if (first.is_null() && usable(e)) first = e;
    });
    if (!first.is_null()) return first;
    for (const Entity e : w.find_by_tag("Player"))
        if (usable(e)) return e;
    return kNullEntity;
}

bool Editor::play_from(Vec3 point, float yaw) {
    if (!engine_) return false;
    if (play_ != PlayState::Edit) {
        notify("Play from here starts the game: stop it first.", 1);
        return false;
    }
    const Entity character = play_character();
    if (character.is_null()) {
        notify(
            "Play from here needs a player: add a CharacterController3D to the character (or give it the tag Player). "
            "Nothing was started.",
            1);
        return false;
    }
    const std::string id = world().id_of(character);
    float lift = 0.0f;  // from the entity's origin down to its feet
    if (const CharacterController3D* cc = world().get<CharacterController3D>(character)) {
        float sy = 1.0f;
        if (const Transform* t = world().get<Transform>(character)) sy = std::max(1.0e-4f, std::fabs(t->scale.y));
        lift = level_character_origin_height(cc->height, cc->center.y, sy);
    }
    play();
    if (play_ != PlayState::Playing) return false;  // the assistant is editing: play() said so
    const Entity e = world().find_by_id(id);
    if (e.is_null()) {
        notify("Play from here: the player is not in the running scene, so the game started where the scene starts it.",
               1);
        return true;
    }
    world().set_world_position(e, point + Vec3{0, lift + kFeetClearance, 0});
    if (Transform* t = world().get<Transform>(e)) {
        // `yaw` is the way to face in the WORLD (0 = +z, 90 = +x); the Transform holds the yaw relative to the parent, so take away
        // the parent's own yaw (a parent that is only turned about Y, the usual case, gives the exact result)
        float parentYaw = 0.0f;
        const Entity parent = world().parent(e);
        if (!parent.is_null()) {
            const Vec3 f = world().world_matrix(parent).transform_dir(Vec3{0, 0, 1});
            if (f.x * f.x + f.z * f.z > 1.0e-6f) parentYaw = std::atan2(f.x, f.z) * (180.0f / 3.14159265358979f);
        }
        t->rotation.y = yaw - parentYaw;
    }
    if (CharacterController3D* cc = world().get<CharacterController3D>(e)) cc->velocity = Vec3{0, 0, 0};
    return true;
}

bool Editor::play_from_viewport_centre() {
    if (!engine_ || play_ != PlayState::Edit) return false;
    Renderer* r = engine_->renderer();
    if (!r || r->target_width() <= 0 || vpImageSize_.x <= 0.0f) {
        notify("Play from here needs the viewport: there is no render target.", 1);
        return false;
    }
    const Vec2 centre{vpImageMin_.x + vpImageSize_.x * 0.5f, vpImageMin_.y + vpImageSize_.y * 0.5f};
    const auto s = surface_under(world(), *r, vpImageMin_, vpImageSize_, centre);
    if (!s) {
        notify("Play from here: there is no surface at the middle of the viewport. Right click a surface to start from "
               "it.",
               1);
        return false;
    }
    if (s->partial)
        notify("Play from here: the scene has more meshes than the search looks at, so this may not be the nearest "
               "surface.",
               1);
    return play_from(s->point, s->yaw);
}

// A right click (no drag) over the viewport in the edit state opens a menu on the surface under it.
void Editor::viewport_context_menu(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    if (!engine_ || play_ != PlayState::Edit) return;
    const ImGuiIO& io = ImGui::GetIO();
    const ImVec2 drag = ImGui::GetMouseDragDelta(ImGuiMouseButton_Right, 0.0f);
    if (hovered && !level_.gesture.active && ImGui::IsMouseReleased(ImGuiMouseButton_Right) &&
        drag.x * drag.x + drag.y * drag.y < 16.0f) {
        const auto s = surface_under(world(), r, vec2(imgMin), vec2(size), vec2(io.MousePos));
        playHere_.hasSurface = s.has_value();
        if (s) {
            playHere_.point = s->point;
            playHere_.yaw = s->yaw;
            if (s->partial)
                notify("The scene has more meshes than the search looks at: the surface may not be the nearest one.",
                       1);
        }
        ImGui::OpenPopup("##viewport_menu");
    }
    if (ImGui::BeginPopup("##viewport_menu")) {
        if (playHere_.hasSurface) {
            if (ImGui::MenuItem("Play from here")) play_from(playHere_.point, playHere_.yaw);
            if (ImGui::IsItemHovered())
                ImGui::SetTooltip("Play, with the player's character set down on this surface and facing the way the "
                                  "camera looks. Stop gives the "
                                  "scene back as it was.\nThe player is the Level's guide entity, else the first "
                                  "CharacterController3D, else the "
                                  "entity tagged Player.");
            char buf[96];
            std::snprintf(buf, sizeof buf, "%.2f, %.2f, %.2f", double(playHere_.point.x), double(playHere_.point.y),
                          double(playHere_.point.z));
            ImGui::TextDisabled("%s", buf);
        } else {
            ImGui::TextDisabled("No surface under the cursor.");
        }
        ImGui::EndPopup();
    }
}

}  // namespace fa::editor
