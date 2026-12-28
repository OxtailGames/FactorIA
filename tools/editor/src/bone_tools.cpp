// Bone tools (the Bone tools section of the Inspector, bone_section.cpp): draw a chain of bones by clicking points in the viewport (bones.create), bind a sprite to bones
// (skin.bind), see the weights of one bone as coloured dots on the sprite's mesh and paint them with a brush (skin.set_weights),
// and drag the targets of IK2D chains. Each edit is one command through edit_command, so it is on the undo stack, in the scene
// file and visible to an AI; a brush stroke or a handle drag shares one undo step.
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "gizmo_model.h"
#include "imgui_internal.h"
#include "inspector_drawers.h"
#include "shell.h"
#include "tool_sections.h"

namespace fa::editor {

namespace {

constexpr float kHandlePx = 9.0f;

// The viewport image <-> world mapping of this frame.
struct VpMap {
    Renderer* r = nullptr;
    ImVec2 imgMin{}, size{};
    Vec2 design(ImVec2 m) const {
        return Vec2{(m.x - imgMin.x) / size.x * float(r->target_width()),
                    (m.y - imgMin.y) / size.y * float(r->target_height())};
    }
    Vec3 to_world(ImVec2 m, float z) const { return r->view_screen_to_world(design(m), z); }
    ImVec2 to_screen(Vec3 w) const {
        const Vec2 d = r->view_world_to_screen(w);
        return ImVec2(imgMin.x + d.x / float(r->target_width()) * size.x,
                      imgMin.y + d.y / float(r->target_height()) * size.y);
    }
};

Vec2 local_point(const World& w, Entity e, Vec3 world) {
    const Vec3 v = w.world_matrix(e).inverse().transform_point(world);
    return Vec2{v.x, v.y};
}

bool grid_of(const World& w, Entity e, const SkinBox& box, int& cols, int& rows) {
    const Sprite* s = w.get<Sprite>(e);
    const SpriteSkin* k = w.get<SpriteSkin>(e);
    if (!s || !k) return false;
    if (k->outline) {
        skin_outline_dimensions(box, k->outlineDetail, cols, rows);
        return cols > 0 && rows > 0;
    }
    return sprite_mesh_grid(*s, cols, rows);
}

Vec2 vertex_local(const SkinBox& box, int cols, int rows, int r, int c) {
    return Vec2{box.x0 + (box.x1 - box.x0) * float(c) / float(cols),
                box.y1 + (box.y0 - box.y1) * float(r) / float(rows)};
}

// The weight of `bone` at each vertex (row-major from the top row); the automatic ones when the skin has not been painted yet.
std::vector<float> bone_weights(const World& w, Entity e, const SkinBox& box, int bone, std::size_t total) {
    std::vector<float> out(total, 0.0f);
    const SpriteSkin* skin = w.get<SpriteSkin>(e);
    if (!skin) return out;
    Json explicitWeights;
    if (skin->weights.is_array() && skin->weights.size() >= total) {
        explicitWeights = skin->weights;
    } else {
        auto automatic = skin_auto_weights(w, e, box);
        if (!automatic.ok()) return out;
        explicitWeights = *automatic;
    }
    for (std::size_t i = 0; i < total && i < explicitWeights.size(); ++i) {
        const Json& entry = explicitWeights[i];
        if (!entry.is_array()) continue;
        for (std::size_t k = 0; k + 1 < entry.size(); k += 2)
            if (entry[k].is_number() && entry[k + 1].is_number() && entry[k].get<int>() == bone)
                out[i] += entry[k + 1].get<float>();
    }
    return out;
}

ImU32 heat(float weight, int alpha) {
    const float t = std::clamp(weight, 0.0f, 1.0f);
    // blue (none) -> green -> red (full)
    const float r = t < 0.5f ? 0.0f : (t - 0.5f) * 2.0f, g = t < 0.5f ? t * 2.0f : 1.0f - (t - 0.5f) * 2.0f,
                b = t < 0.5f ? 1.0f - t * 2.0f : 0.0f;
    return IM_COL32(int(40 + 215 * r), int(60 + 195 * g), int(60 + 195 * b), alpha);
}

std::vector<Entity> all_bones(const World& w) {
    std::vector<Entity> out;
    for (Entity e : w.entities_with(TypeRegistry::global().of<Bone2D>())) out.push_back(e);
    return out;
}

// "hero/leg/thigh": the names from the top down, so two bones called alike can be told apart in a list.
std::string path_name(const World& w, Entity e) {
    std::string out = w.info(e).name;
    for (Entity p = w.parent(e); !p.is_null(); p = w.parent(p)) out = w.info(p).name + "/" + out;
    return out;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ the skin --
Entity Editor::bone_skin_entity() {
    if (!engine_) return kNullEntity;
    World& w = world();
    const Entity sel = selected();
    if (!sel.is_null() && w.has<Sprite>(sel) && w.has<SpriteSkin>(sel)) bone_.skinId = w.id_of(sel);
    if (bone_.skinId.empty()) return kNullEntity;
    const Entity e = w.find_by_id(bone_.skinId);
    if (e.is_null() || !w.alive(e) || !w.has<Sprite>(e) || !w.has<SpriteSkin>(e)) return kNullEntity;
    return e;
}

// ----------------------------------------------------------------------------------------------------------- the chain --
void Editor::bone_cancel_chain() {
    bone_.chain.clear();
    bone_.chainParent.clear();
}

void Editor::bone_finish_chain() {
    if (!engine_) return;
    World& w = world();
    if (bone_.chain.size() < 2) {
        bone_.error = "A chain needs at least two points: click where the first bone starts and where it ends.";
        return;
    }
    const Entity parent = w.find_by_id(bone_.chainParent);
    if (parent.is_null() || !w.alive(parent)) {
        bone_.error = "The entity the chain hangs from is gone. Select it and draw again.";
        bone_cancel_chain();
        return;
    }
    // Two bones with one name under one parent are refused (a clip finds a bone by name): pick the next free prefix.
    std::string prefix = bone_.chainPrefix.empty() ? "bone" : bone_.chainPrefix;
    const std::string base = prefix;
    for (int n = 2;; ++n) {
        bool taken = false;
        for (Entity c : w.children(parent)) taken = taken || w.info(c).name == prefix + "_1";
        if (!taken) break;
        prefix = base + std::to_string(n);
    }
    Json points = Json::array();
    for (const Vec2& p : bone_.chain)
        points.push_back(Json::array({std::round(p.x * 100.0f) / 100.0f, std::round(p.y * 100.0f) / 100.0f}));
    std::string err;
    const CommandResult r =
        edit_command("bone:chain:" + std::to_string(uiFrame_), "bones.create",
                     Json::object({{"parent", w.id_of(parent)}, {"points", points}, {"prefix", prefix}}), &err);
    if (!r.ok) {
        bone_.error = "bones.create: " + err;
        notify("Could not make the bones: " + err, 2);
        return;
    }
    bone_.error.clear();
    if (r.result.contains("bones") && !r.result["bones"].empty()) {
        const Entity first = w.find_by_id(r.result["bones"][0].value("id", std::string()));
        if (!first.is_null()) {
            select(first);
            if (toolSections_ && tool_armed(ToolKind::Bone))
                toolSections_->armedFor[static_cast<std::size_t>(ToolKind::Bone)] = w.id_of(first);
        }
        if (bone_.bindRoot.empty()) bone_.bindRoot = r.result["bones"][0].value("id", std::string());
    }
    notify(std::format("Made {} bone{} under '{}'.", bone_.chain.size() - 1, bone_.chain.size() == 2 ? "" : "s",
                       w.info(parent).name),
           0);
    bone_cancel_chain();
}

// -------------------------------------------------------------------------------------------------------------- bind --
bool Editor::bone_bind(std::string* error) {
    auto fail = [&](const std::string& m) {
        bone_.error = m;
        if (error) *error = m;
        return false;
    };
    if (!engine_) return fail("No project is open.");
    World& w = world();
    Entity sprite = selected();
    if (sprite.is_null() || !w.has<Sprite>(sprite)) {
        sprite = bone_.skinId.empty() ? kNullEntity : w.find_by_id(bone_.skinId);
        if (sprite.is_null() || !w.alive(sprite) || !w.has<Sprite>(sprite))
            return fail("Select the sprite to bind first (the entity with the Sprite).");
    }
    const Entity root = bone_.bindRoot.empty() ? kNullEntity : w.find_by_id(bone_.bindRoot);
    if (root.is_null() || !w.alive(root) || !w.has<Bone2D>(root))
        return fail("Pick the root bone: the bound bones are it and every bone below it.");
    std::string err;
    const CommandResult r = edit_command(
        "bone:bind:" + std::to_string(uiFrame_), "skin.bind",
        Json::object({{"entity", w.id_of(sprite)},
                      {"root", w.id_of(root)},
                      {"mesh", Json::array({std::max(1, bone_.meshColumns), std::max(1, bone_.meshRows)})}}),
        &err);
    if (!r.ok) return fail("skin.bind: " + err);
    bone_.error.clear();
    bone_.skinId = w.id_of(sprite);
    bone_.boneIndex = 0;
    if (r.result.contains("note") && r.result["note"].is_string()) notify(r.result["note"].get<std::string>(), 1);
    return true;
}

// ------------------------------------------------------------------------------------------------------------ painting --
bool Editor::bone_paint_at(Vec2 localPoint, bool firstOfStroke) {
    World& w = world();
    const Entity e = bone_skin_entity();
    if (e.is_null()) return false;
    const SkinBox box = sprite_local_box(e);
    int cols = 0, rows = 0;
    if (!grid_of(w, e, box, cols, rows)) {
        bone_.error = "The sprite has no mesh grid to paint: bind it with a mesh (columns x rows) first.";
        return false;
    }
    if (!firstOfStroke && bone_.hasDab) {  // a still mouse paints nothing more
        const float dx = localPoint.x - bone_.lastDab.x, dy = localPoint.y - bone_.lastDab.y;
        if (std::sqrt(dx * dx + dy * dy) < std::max(1.0f, bone_.radius * 0.25f)) return false;
    }
    Json vertices = Json::array();
    const float r2 = bone_.radius * bone_.radius;
    for (int r = 0; r <= rows; ++r)
        for (int c = 0; c <= cols; ++c) {
            const Vec2 v = vertex_local(box, cols, rows, r, c);
            const float dx = v.x - localPoint.x, dy = v.y - localPoint.y;
            if (dx * dx + dy * dy <= r2) vertices.push_back(r * (cols + 1) + c);
        }
    if (vertices.empty()) return false;
    static const char* modes[] = {"add", "set", "smooth"};
    const int mode = std::clamp(bone_.mode, 0, 2);
    Json args = Json::object({{"entity", w.id_of(e)},
                              {"vertices", vertices},
                              {"mode", modes[mode]},
                              {"weight", std::round(bone_.strength * 1000.0f) / 1000.0f}});
    if (mode != 2) args["bone"] = bone_.boneIndex;
    if (firstOfStroke || bone_.paintKey.empty()) {
        bone_.paintKey = "bone:paint:" + std::to_string(uiFrame_);
        bone_.gesture = {true, false, bone_.paintKey, redo_, dirty_};
    }
    if (lastEditKey_ == bone_.paintKey) lastEditTime_ = time_;  // one stroke, one undo step, however slowly it goes
    std::string err;
    const CommandResult res = edit_command(bone_.paintKey, "skin.set_weights", args, &err);
    if (!res.ok) {
        bone_.error = "skin.set_weights: " + err;
        return false;
    }
    bone_.error.clear();
    bone_.gesture.wrote = true;
    bone_.lastDab = localPoint;
    bone_.hasDab = true;
    ++bone_.strokes;
    return true;
}

// ------------------------------------------------------------------------------------------------------------ viewport --
bool Editor::bone_tools_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    if (!bone_tools_active() || !engine_ || r.target_width() <= 0) return false;
    World& w = world();
    ImGuiIO& io = ImGui::GetIO();
    const VpMap map{&r, imgMin, size};
    bone_.ikHandles = 0;
    if (bone_.gesture.active) {  // Esc takes the whole stroke or drag back; the release ends it
        if (ImGui::IsKeyPressed(ImGuiKey_Escape, false)) {
            bone_end_gesture(true);
            return true;
        }
        if (!io.MouseDown[0]) bone_end_gesture(false);
    }

    if (bone_.tool == BoneTool::Chain) {
        const bool keys = (vpHovered_ || vpFocused_) && !typing();
        if (keys && (ImGui::IsKeyPressed(ImGuiKey_Enter, false) || ImGui::IsKeyPressed(ImGuiKey_KeypadEnter, false)))
            bone_finish_chain();
        if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            Entity parent = bone_.chainParent.empty() ? selected() : w.find_by_id(bone_.chainParent);
            if (parent.is_null() || !w.alive(parent)) {
                bone_.error =
                    "Select the entity the bones hang from first (a character's root, or another bone to extend it).";
                notify(bone_.error, 1);
                return true;
            }
            bone_.chainParent = w.id_of(parent);
            const Vec2 p = local_point(w, parent, map.to_world(io.MousePos, w.world_position(parent).z));
            if (bone_.chain.empty() || std::hypot(p.x - bone_.chain.back().x, p.y - bone_.chain.back().y) > 0.5f)
                bone_.chain.push_back(p);
            bone_.error.clear();
            return true;
        }
        return false;
    }

    if (bone_.tool == BoneTool::Weights) {
        const Entity e = bone_skin_entity();
        if (e.is_null()) return false;
        if (bone_.painting && !io.MouseDown[0]) bone_end_gesture(false);  // (a stroke that has painted nothing)
        if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            bone_end_gesture(false);
            bone_.painting = true;
            const Vec2 p = local_point(w, e, map.to_world(io.MousePos, w.world_position(e).z));
            (void)bone_paint_at(p, true);
            return true;
        }
        if (bone_.painting && io.MouseDown[0]) {
            const Vec2 p = local_point(w, e, map.to_world(io.MousePos, w.world_position(e).z));
            (void)bone_paint_at(p, false);
            return true;
        }
        return false;
    }

    if (bone_.tool == BoneTool::Ik) {
        // Handles at the targets of the IK2D chains; dragging one moves the target entity and solves the chain.
        struct H {
            Entity ik, target;
            ImVec2 pos;
        };
        std::vector<H> handles;
        for (Entity ik : w.entities_with(TypeRegistry::global().of<IK2D>())) {
            const IK2D* c = w.get<IK2D>(ik);
            if (!c || c->target.is_null() || !w.alive(c->target)) continue;
            handles.push_back({ik, c->target, map.to_screen(w.world_position(c->target))});
        }
        bone_.ikHandles = int(handles.size());
        if (!bone_.ikTarget.empty()) {
            const Entity target = w.find_by_id(bone_.ikTarget);
            if (target.is_null() || !w.alive(target)) {
                bone_end_gesture(false);
                return false;
            }
            if (lastEditKey_ == bone_.ikKey) lastEditTime_ = time_;
            const Vec3 world = map.to_world(io.MousePos, w.world_position(target).z);
            const Entity parent = w.parent(target);
            Vec3 local = world;
            if (!parent.is_null()) local = w.world_matrix(parent).inverse().transform_point(world);
            const Transform* t = w.get<Transform>(target);
            if (t) {
                const Vec3 v{std::round(local.x * 100.0f) / 100.0f, std::round(local.y * 100.0f) / 100.0f,
                             t->position.z};
                if (v.x != t->position.x || v.y != t->position.y) {
                    std::string err;
                    const CommandResult res = edit_command(
                        bone_.ikKey, "scene.set_component",
                        field_edit_args(bone_.ikTarget, "Transform", "position", Json::array({v.x, v.y, v.z})), &err,
                        true);  // a snapshot: the solve below turns the bones too, which a command step would not undo
                    if (!res.ok)
                        bone_.error = "Could not move the target: " + err;
                    else {
                        bone_.gesture.wrote = true;
                        // the editor does not tick the engine: solve the IK now so the bones follow. The puppets are not
                        // run: this drag edits the rig's own pose, which the scene saves, and a puppet's offset is not
                        // part of it (it would be written into the bones' Transform and kept by a save).
                        update_ik2d(w);
                    }
                }
            }
            return true;
        }
        for (const H& h : handles) {
            at_track_at("bone:ik:" + w.info(h.target).name, Vec2{h.pos.x, h.pos.y});
        }
        if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            const H* best = nullptr;
            float bd = kHandlePx * 1.6f;
            for (const H& h : handles) {
                const float d = std::hypot(h.pos.x - io.MousePos.x, h.pos.y - io.MousePos.y);
                if (d < bd) {
                    bd = d;
                    best = &h;
                }
            }
            if (best) {
                bone_.ikTarget = w.id_of(best->target);
                bone_.ikKey = "bone:ik:" + bone_.ikTarget + ":" + std::to_string(uiFrame_);
                select(best->ik);
                bone_.gesture = {true, false, bone_.ikKey, redo_, dirty_};
                if (toolSections_)  // the tool goes along with its own selection
                    toolSections_->armedFor[static_cast<std::size_t>(ToolKind::Bone)] = w.id_of(best->ik);
                return true;
            }
        }
        return false;
    }
    return false;
}

void Editor::bone_tools_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size) {
    bone_.weightDots = 0;
    if (!bone_tools_active() || !engine_ || r.target_width() <= 0) return;
    World& w = world();
    const VpMap map{&r, imgMin, size};
    const ImVec2 mouse = ImGui::GetIO().MousePos;
    const char* status = "Bones: click to place joints; Enter finishes, Esc cancels";
    if (bone_.tool == BoneTool::Weights) status = "Bones: drag over the sprite to paint weights; Esc leaves";
    if (bone_.tool == BoneTool::Ik) status = "Bones: drag the IK targets; Esc leaves";
    draw_tool_status(dl, imgMin, size, status);

    if (bone_.tool == BoneTool::Chain) {
        const Entity parent = bone_.chainParent.empty() ? kNullEntity : w.find_by_id(bone_.chainParent);
        std::vector<ImVec2> pts;
        if (!parent.is_null() && w.alive(parent)) {
            const Mat4 m = w.world_matrix(parent);
            for (const Vec2& p : bone_.chain) pts.push_back(map.to_screen(m.transform_point(Vec3{p.x, p.y, 0})));
        }
        for (std::size_t i = 0; i + 1 < pts.size(); ++i)
            dl->AddLine(pts[i], pts[i + 1], IM_COL32(255, 205, 60, 255), 2.5f);
        if (!pts.empty() && vpHovered_) dl->AddLine(pts.back(), mouse, IM_COL32(255, 205, 60, 120), 1.5f);
        for (const ImVec2& p : pts) {
            dl->AddCircleFilled(p, 5.0f, IM_COL32(255, 205, 60, 255));
            dl->AddCircle(p, 5.5f, IM_COL32(0, 0, 0, 200));
        }
        return;
    }

    if (bone_.tool == BoneTool::Weights) {
        const Entity e = bone_skin_entity();
        if (e.is_null()) return;
        const SkinBox box = sprite_local_box(e);
        int cols = 0, rows = 0;
        if (!grid_of(w, e, box, cols, rows)) return;
        const std::size_t total = std::size_t(cols + 1) * std::size_t(rows + 1);
        const std::vector<float> weights = bone_weights(w, e, box, bone_.boneIndex, total);
        const Mat4 m = w.world_matrix(e);
        for (int rr = 0; rr <= rows; ++rr)
            for (int c = 0; c <= cols; ++c) {
                const Vec2 v = vertex_local(box, cols, rows, rr, c);
                const ImVec2 p = map.to_screen(m.transform_point(Vec3{v.x, v.y, 0}));
                const float wt = weights[std::size_t(rr) * std::size_t(cols + 1) + std::size_t(c)];
                dl->AddCircleFilled(p, 3.0f + 3.5f * wt, heat(wt, 215));
                dl->AddCircle(p, 3.0f + 3.5f * wt, IM_COL32(0, 0, 0, 160));
                ++bone_.weightDots;
            }
        if (vpHovered_) {  // the brush
            const Vec3 c0 = m.transform_point(Vec3{0, 0, 0}), c1 = m.transform_point(Vec3{bone_.radius, 0, 0});
            const ImVec2 a = map.to_screen(c0), b = map.to_screen(c1);
            dl->AddCircle(mouse, std::max(3.0f, std::hypot(b.x - a.x, b.y - a.y)), IM_COL32(255, 255, 255, 220), 32,
                          1.5f);
        }
        return;
    }

    if (bone_.tool == BoneTool::Ik) {
        for (Entity ik : w.entities_with(TypeRegistry::global().of<IK2D>())) {
            const IK2D* c = w.get<IK2D>(ik);
            if (!c || c->target.is_null() || !w.alive(c->target)) continue;
            const ImVec2 p = map.to_screen(w.world_position(c->target));
            const ImVec2 tip = map.to_screen(
                Vec3{bone_world_segment(w, ik).tip.x, bone_world_segment(w, ik).tip.y, w.world_position(ik).z});
            const bool live = bone_.ikTarget == w.id_of(c->target);
            const bool hot = live || std::hypot(p.x - mouse.x, p.y - mouse.y) < kHandlePx * 1.6f;
            const ImU32 col = hot ? IM_COL32(255, 235, 120, 255) : IM_COL32(255, 140, 60, 255);
            if (w.has<Bone2D>(ik)) dl->AddLine(tip, p, IM_COL32(255, 140, 60, 120), 1.5f);
            dl->AddQuadFilled(ImVec2(p.x, p.y - kHandlePx), ImVec2(p.x + kHandlePx, p.y), ImVec2(p.x, p.y + kHandlePx),
                              ImVec2(p.x - kHandlePx, p.y), col);
            dl->AddQuad(ImVec2(p.x, p.y - kHandlePx), ImVec2(p.x + kHandlePx, p.y), ImVec2(p.x, p.y + kHandlePx),
                        ImVec2(p.x - kHandlePx, p.y), IM_COL32(0, 0, 0, 220), 1.5f);
            dl->AddText(ImVec2(p.x + kHandlePx + 3, p.y - 7), col, w.info(c->target).name.c_str());
        }
    }
}

// --------------------------------------------------------------------------------------------------------- the section --
bool Editor::bone_rig(Entity e) {
    if (!engine_ || e.is_null() || !world().alive(e)) return false;
    World& w = world();
    if (w.has<Sprite>(e) || w.has<SpriteSkin>(e) || w.has<Bone2D>(e) || w.has<IK2D>(e)) return true;
    for (const Entity c : w.children(e))
        if (w.has<Bone2D>(c)) return true;
    return !bone_.openedFor.empty() && w.id_of(e) == bone_.openedFor;
}

// One above the other, or both of the skin whose weights are shown: the tool follows the selection from one to the other.
bool Editor::bone_same_rig(Entity a, Entity b) {
    World& w = world();
    if (a.is_null() || b.is_null() || !w.alive(a) || !w.alive(b)) return false;
    for (Entity p = a; !p.is_null(); p = w.parent(p))
        if (p == b) return true;
    for (Entity p = b; !p.is_null(); p = w.parent(p))
        if (p == a) return true;
    const Entity skinned = bone_.skinId.empty() ? kNullEntity : w.find_by_id(bone_.skinId);
    if (skinned.is_null() || !w.alive(skinned) || !w.has<SpriteSkin>(skinned)) return false;
    const SkinBones bones = skin_resolve_bones(w, skinned, *w.get<SpriteSkin>(skinned));
    const auto member = [&](Entity e) {  // the sprite, a bone of its skin, or what a bone hangs from
        if (e == skinned) return true;
        for (const Entity bone : bones.entities)
            for (Entity p = bone; !p.is_null() && w.alive(p); p = w.parent(p))
                if (p == e) return true;
        return false;
    };
    return member(a) && member(b);
}

void Editor::set_bone_tool(BoneTool tool) {
    if (tool == BoneTool::Off) {
        disarm_tool(ToolKind::Bone);
        return;
    }
    bone_end_gesture(false);
    if (tool != BoneTool::Chain) bone_cancel_chain();
    arm_tool(ToolKind::Bone);
    bone_.tool = tool;
    bone_.boneFollowed.clear();
}

void Editor::bone_end_gesture(bool cancel) {
    BoneUi::Gesture& g = bone_.gesture;
    const bool takeBack =
        g.active && g.wrote && cancel && play_ == PlayState::Edit && lastEditKey_ == g.key && !undo_.empty();
    g.active = false;
    bone_.painting = false;
    bone_.hasDab = false;
    bone_.paintKey.clear();
    bone_.ikTarget.clear();
    bone_.ikKey.clear();
    if (!takeBack) return;
    undo();
    redo_ = std::move(g.redoBefore);
    dirty_ = g.dirtyBefore;
    lastEditKey_.clear();
}

void Editor::declare_bone_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    if (!toolSections_) return;
    World& w = world();
    const Entity e = w.find_by_id(id);
    if (e.is_null()) return;
    BoneHost h;
    h.state = &bone_;
    h.playing = playing;
    h.flat = view_is_flat();
    bool boneChild = false;
    for (const Entity c : w.children(e)) boneChild = boneChild || w.has<Bone2D>(c);
    h.rig = !w.has<Sprite>(e) || w.has<SpriteSkin>(e) || w.has<Bone2D>(e) || w.has<IK2D>(e) || boneChild ||
            bone_.openedFor == id || tool_armed(ToolKind::Bone);
    h.boneSelected = w.has<Bone2D>(e);
    const auto name_of = [&](Entity of) {
        return of.is_null() || !w.alive(of) ? std::string() : std::string(w.info(of).name);
    };
    h.parentName = name_of(bone_.chainParent.empty() ? e : w.find_by_id(bone_.chainParent));
    Entity sprite = e;
    if (!w.has<Sprite>(sprite)) sprite = bone_.skinId.empty() ? kNullEntity : w.find_by_id(bone_.skinId);
    if (!sprite.is_null() && w.alive(sprite) && w.has<Sprite>(sprite)) h.spriteName = name_of(sprite);
    if (!playing && h.flat) {
        for (const Entity bone : all_bones(w)) h.bones.push_back({w.id_of(bone), path_name(w, bone)});
        if (const Entity skinned = bone_skin_entity(); !skinned.is_null()) {
            h.skinName = name_of(skinned);
            const SkinBones resolved = skin_resolve_bones(w, skinned, *w.get<SpriteSkin>(skinned));
            const int count = static_cast<int>(resolved.entities.size());
            // A bone of the skin that was just selected is the one shown.
            if (!bone_.painting && bone_.boneFollowed != id) {
                for (int i = 0; i < count; ++i)
                    if (resolved.entities[static_cast<std::size_t>(i)] == e) bone_.boneIndex = i;
                bone_.boneFollowed = id;
            }
            bone_.boneIndex = std::clamp(bone_.boneIndex, 0, std::max(0, count - 1));
            for (int i = 0; i < count; ++i)
                if (const Entity bone = resolved.entities[static_cast<std::size_t>(i)]; !bone.is_null())
                    h.skinBones.push_back({std::to_string(i), name_of(bone)});
        }
        if (bone_.tool == BoneTool::Ik)
            for (const Entity ik : w.entities_with(TypeRegistry::global().of<IK2D>())) {
                const IK2D* c = w.get<IK2D>(ik);
                if (c && !c->target.is_null() && w.alive(c->target))
                    h.chains.push_back(name_of(ik) + " -> " + name_of(c->target));
            }
    }
    const auto rebuild = [this] {
        if (shell_) shell_->ui().invalidate();
    };
    h.setTool = [this, rebuild](BoneTool tool) {
        set_bone_tool(tool);
        rebuild();
    };
    h.finish = [this, rebuild] {
        bone_finish_chain();
        rebuild();
    };
    h.cancel = [this, rebuild] {
        bone_cancel_chain();
        rebuild();
    };
    h.useSelected = [this, id, rebuild] {
        bone_.bindRoot = id;
        rebuild();
    };
    h.bind = [this, rebuild] {
        std::string err;
        if (!bone_bind(&err)) notify(err, 1);
        rebuild();
    };
    h.autoWeights = [this, rebuild] {
        const Entity skinned = bone_skin_entity();
        if (skinned.is_null()) return;
        std::string err;
        const CommandResult r = edit_command("bone:autoweights:" + std::to_string(uiFrame_), "skin.auto_weights",
                                             Json::object({{"entity", world().id_of(skinned)}}), &err);
        if (!r.ok) notify("skin.auto_weights: " + err, 1);
        rebuild();
    };
    h.autorig = [this] { anim_show_autorig(); };
    h.named = [&host](std::string_view name, std::string_view node) { host.named(std::string(name), node, true); };
    toolSections_->bones.declare(ui, h);
}

}  // namespace fa::editor
