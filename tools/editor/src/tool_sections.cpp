// The viewport tools in the Inspector: a section for each, shown when what it works on is selected, the menu entries and
// shortcuts that go to it, and when an armed tool is given up. What a tool does in the viewport is its own file
// (terrain_tool.cpp, foliage_tool.cpp, tilemap_tool.cpp, spline_tool.cpp, bone_tools.cpp, soft_body_tool.cpp).

#include "tool_sections.h"

#include "project_scene.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/scene/components.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_junction.h"
#include "fa/scene/spline_mesh.h"
#include "fa/scene/vehicle.h"
#include "inspector_drawers.h"
#include "inspector_view.h"
#include "shell.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr int kRevealTries = 16;  // builds in which a section asked for is looked for

std::size_t index_of(ToolKind kind) { return static_cast<std::size_t>(kind); }

bool mix(std::size_t& seed, std::size_t value) {
    seed ^= value + 0x9e3779b9u + (seed << 6) + (seed >> 2);
    return true;
}

bool mix(std::size_t& seed, float value) { return mix(seed, std::hash<float>{}(value)); }

bool mix(std::size_t& seed, const std::string& value) { return mix(seed, std::hash<std::string>{}(value)); }

}  // namespace

const std::array<ToolSectionEntry, kToolKinds>& tool_section_entries() {
    static const std::array<ToolSectionEntry, kToolKinds> entries{{
        {"terrainTool", "terrain", "editor.terrain.title"_k, "editor.terrain.about"_k, toolui::Icon::Link},
        {"foliageTool", "foliage", "editor.foliage.title"_k, "editor.foliage.about"_k, toolui::Icon::Duplicate},
        {"tilemapTool", "tilemap", "editor.tilemap.title"_k, "editor.tilemap.about"_k, toolui::Icon::Grid},
        {"splineTool", "spline", "editor.spline.title"_k, "editor.spline.about"_k, toolui::Icon::Link},
        {"boneTools", "bones", "editor.bone.title"_k, "editor.bone.about"_k, toolui::Icon::Move},
        {"vehicle", "vehicle", "editor.vehicle.title"_k, "editor.vehicle.about"_k, toolui::Icon::Settings},
        {"softTool", "softbody", "editor.softbody.title"_k, "editor.softbody.about"_k, toolui::Icon::Entity},
        {"dressup", "dressup", "editor.dressup.title"_k, "editor.dressup.about"_k, toolui::Icon::Image},
        {"scenePaint", "modelpaint", "editor.scenepaint.title"_k, "editor.scenepaint.about"_k, toolui::Icon::Image},
    }};
    return entries;
}

// ---- which component a tool works on, and arming -----------------------------------------------------------------------

bool Editor::tool_applies(ToolKind kind, Entity e) {
    if (!engine_ || e.is_null() || !world().alive(e)) return false;
    switch (kind) {
        case ToolKind::Terrain: return world().has<Terrain3D>(e);
        case ToolKind::Foliage: return world().has<Foliage>(e);
        case ToolKind::Tilemap: return world().has<Tilemap>(e);
        case ToolKind::Spline: return world().has<Spline>(e);
        case ToolKind::Bone: return bone_rig(e);
        case ToolKind::Vehicle: return !vehicle_of(e).is_null();
        case ToolKind::SoftBody: return world().has<SoftBody2D>(e);
        case ToolKind::ScenePaint: return world().has<MeshRenderer>(e);
        // (and an entity that wears nothing yet, when the section was opened by name for it)
        case ToolKind::DressUp:
            return world().has<CharacterAppearance>(e) ||
                   (toolSections_ && toolSections_->dressup.openedFor == world().id_of(e));
    }
    return false;
}

bool Editor::tool_armed(ToolKind kind) const {
    switch (kind) {
        case ToolKind::Terrain: return terrain_.mode != TerrainMode::Off;
        case ToolKind::Foliage: return foliage_.mode != FoliageMode::Off;
        case ToolKind::Tilemap: return tilemap_.mode != TilemapMode::Off;
        case ToolKind::Spline: return spline_.editing;
        case ToolKind::Bone: return bone_.tool != BoneTool::Off;
        case ToolKind::Vehicle: return false;
        case ToolKind::SoftBody: return softTool_.editing;
        case ToolKind::DressUp: return false;
        case ToolKind::ScenePaint: return scenePaint_.armed;
    }
    return false;
}

void Editor::disarm_tool(ToolKind kind) {
    switch (kind) {
        case ToolKind::Terrain:
            terrain_stroke_end();
            terrain_.mode = TerrainMode::Off;
            terrain_.pickingHeight = false;
            break;
        case ToolKind::Foliage:
            foliage_stroke_end();
            foliage_.mode = FoliageMode::Off;
            foliage_.clearArmed = false;
            break;
        case ToolKind::Tilemap:
            tilemap_stroke_end();
            tilemap_.mode = TilemapMode::Off;
            tilemap_.paletteDragFrom = tilemap_.paletteDragTo = -1;
            break;
        case ToolKind::Spline:
            spline_end_drag(false);
            spline_.editing = false;
            break;
        case ToolKind::Bone:
            bone_end_gesture(false);
            bone_cancel_chain();
            bone_.tool = BoneTool::Off;
            break;
        case ToolKind::Vehicle: break;
        case ToolKind::SoftBody:
            soft_tool_end_drag(false);
            softTool_.editing = false;
            break;
        case ToolKind::DressUp: break;
        case ToolKind::ScenePaint:  // a stroke already let go is still written (scene_paint_tick)
            if (scenePaint_.armed && modeler_.paint && modeler_.paint->stroking()) modeler_.paint->cancel();
            scenePaint_.armed = false;
            break;
    }
    if (toolSections_) toolSections_->armedFor[index_of(kind)].clear();
}

// One tool of the viewport at a time: the other sections' tools and the tools of the other panels are left.
void Editor::arm_tool(ToolKind kind) {
    for (const ToolKind other : kToolKindList)
        if (other != kind && tool_armed(other)) disarm_tool(other);
    if (voxel_.toolMode != VoxelToolMode::Off) {
        voxel_tool_cancel();
        voxel_.toolMode = VoxelToolMode::Off;
    }
    level_.toolMode = LevelToolMode::Off;
    worldMap_.paint3d = false;
    if (toolSections_) {
        toolSections_->armedFor[index_of(kind)] = selection_peek().primary();
        toolSections_->otherTools = other_viewport_tools();
    }
}

void Editor::disarm_scene_tools() {
    for (const ToolKind kind : kToolKindList)
        if (tool_armed(kind)) disarm_tool(kind);
    if (voxel_.toolMode != VoxelToolMode::Off) {
        voxel_tool_cancel();
        voxel_.toolMode = VoxelToolMode::Off;
    }
    level_.toolMode = LevelToolMode::Off;
    worldMap_.paint3d = false;
}

void Editor::release_scene_gestures() {
    if (projectWindows_) projectWindows_->scene().release();
}

std::uint32_t Editor::other_viewport_tools() {
    std::uint32_t bits = 0;
    if (voxel_.toolMode != VoxelToolMode::Off) bits |= 1u;
    if (level_.toolMode != LevelToolMode::Off) bits |= 2u;
    if (worldmap_tool_active()) bits |= 4u;
    return bits;
}

void Editor::end_edit_gesture(EditGesture& g, bool cancel) {
    const bool takeBack =
        g.active && g.wrote && cancel && play_ == PlayState::Edit && lastEditKey_ == g.key && !undo_.empty();
    g.active = false;
    if (!takeBack) return;
    step_scene(false);
    redo_ = std::move(g.redoBefore);
    dirty_ = g.dirtyBefore;
    lastEditKey_.clear();
}

void Editor::set_terrain_mode(TerrainMode mode) {
    terrain_stroke_end();
    if (mode == TerrainMode::Off) {
        disarm_tool(ToolKind::Terrain);
        return;
    }
    arm_tool(ToolKind::Terrain);
    terrain_.mode = terrain_.lastMode = mode;
    terrain_.pickingHeight = false;
}

void Editor::set_foliage_mode(FoliageMode mode) {
    foliage_stroke_end();
    if (mode == FoliageMode::Off) {
        disarm_tool(ToolKind::Foliage);
        return;
    }
    arm_tool(ToolKind::Foliage);
    foliage_.mode = foliage_.lastMode = mode;
    foliage_.clearArmed = false;
}

void Editor::set_tilemap_mode(TilemapMode mode) {
    tilemap_stroke_end();
    if (mode == TilemapMode::Off) {
        disarm_tool(ToolKind::Tilemap);
        return;
    }
    arm_tool(ToolKind::Tilemap);
    tilemap_.mode = tilemap_.lastMode = mode;
}

// A tile picked in the palette: a tool that paints with it stays, any other gives way to the brush.
void Editor::tilemap_palette_use_brush() {
    const TilemapMode m = tilemap_.mode;
    if (m == TilemapMode::Brush || m == TilemapMode::Line || m == TilemapMode::Rect || m == TilemapMode::Fill) return;
    set_tilemap_mode(TilemapMode::Brush);
}

// The line over the viewport that says which tool takes the mouse.
void draw_tool_status(SceneOverlay& dl, Vec2 imgMin, Vec2 size, const std::string& text) {
    const float wrap = std::max(120.0f, size.x - 16.0f);
    const Vec2 at{imgMin.x + 8.0f, imgMin.y + 8.0f};
    const Vec2 hs = dl.text_size(text, wrap);
    dl.rect_filled({at.x - 4, at.y - 3}, {at.x + hs.x + 4, at.y + hs.y + 3}, Color::rgba8(0, 0, 0, 140), 3.0f);
    dl.text(at, Color::rgba8(255, 235, 170), text, wrap);
}

bool Editor::tool_section_has_keys(std::string_view section) const {
    return shell_ && shell_->ui().focus().find("/section-" + std::string(section)) != std::string::npos;
}

// ---- every frame --------------------------------------------------------------------------------------------------------

// Before the viewport's tools run: the button is let go with the focus, and they would end the stroke as a release.
void Editor::cancel_strokes_on_focus_loss() {
    if (!toolSections_ || toolSections_->focusLosses == focusLosses_) return;
    toolSections_->focusLosses = focusLosses_;
    if (terrain_stroke_active()) terrain_stroke_cancel();
    if (foliage_stroke_active()) foliage_stroke_cancel();
    if (tilemap_stroke_active()) tilemap_stroke_cancel();
    spline_end_drag(true);
    spline_type_end(false);
    soft_tool_end_drag(true);
    bone_end_gesture(true);
    vehicle_tune_end(false);
    if (scenePaint_.armed && modeler_.paint && modeler_.paint->stroking()) modeler_.paint->cancel();
    worldmap_stroke_cancel();
}

void Editor::update_tool_sections() {
    if (!toolSections_ || !engine_) return;
    ToolSections& s = *toolSections_;
    World& w = world();

    const std::uint32_t others = other_viewport_tools();
    const bool anotherTaken = (others & ~s.otherTools) != 0;
    s.otherTools = others;

    const bool strokeNow = terrain_stroke_active() || foliage_stroke_active() || tilemap_stroke_active() ||
                           spline_.drag.active || softTool_.drag.active || bone_.gesture.active ||
                           scene_paint_stroking() || worldMap_.stroke.active();
    const bool escape = sceneInput_.pressed(toolui::UiKey::Escape) && !typing() && !popup_open();

    const Selection& selection = selection_peek();
    for (const ToolKind kind : kToolKindList) {
        std::string& armed = s.armedFor[index_of(kind)];
        if (!tool_armed(kind)) {
            armed.clear();
            continue;
        }
        const std::string id = selection.size() == 1 ? selection.primary() : std::string();
        // The bone tools go along from one part of a rig to another.
        const bool fits = !id.empty() && (kind == ToolKind::Bone ? armed.empty() || armed == id ||
                                                                       bone_same_rig(w.find_by_id(armed), selected())
                                                                 : tool_applies(kind, selected()));
        // Closing the Inspector gives the tool up, as closing its window did (another tab on top does not).
        if (play_ != PlayState::Edit || !showInspector_ || anotherTaken || !fits ||
            (kind != ToolKind::Bone && !armed.empty() && armed != id)) {
            disarm_tool(kind);
            continue;
        }
        armed = id;
        if (escape && !strokeNow && !s.strokeSeen) {  // an Escape during a stroke only takes the stroke back
            if (kind == ToolKind::Terrain && terrain_.pickingHeight)
                terrain_.pickingHeight = false;
            else if (kind == ToolKind::Spline && spline_.selected >= 0)
                spline_.selected = -1;  // the first Escape lets go of the point
            else if (kind == ToolKind::SoftBody && softTool_.selected >= 0)
                softTool_.selected = -1;
            else if (kind == ToolKind::Bone && !bone_.chain.empty())
                bone_cancel_chain();  // the first Escape forgets the chain being drawn
            else if (kind == ToolKind::ScenePaint && (modeler_.paintPicking || modeler_.paintPlacing))
                modeler_.paintPicking = modeler_.paintPlacing = false;  // the first Escape lets go of the click
            else
                disarm_tool(kind);
        }
    }
    s.strokeSeen = terrain_stroke_active() || foliage_stroke_active() || tilemap_stroke_active() ||
                   spline_.drag.active || softTool_.drag.active || bone_.gesture.active || scene_paint_stroking() ||
                   worldMap_.stroke.active();
    note_foliage_instances();
    // A number of a point being typed or dragged ends with what it was for, and is one undo step however long it rests.
    if (spline_.typed.active) {
        if (play_ != PlayState::Edit || selection.primary() != spline_.typed.id)
            spline_type_end(false);
        else if (lastEditKey_ == spline_.typed.key)
            lastEditTime_ = time_;
    }
    if (vehiclePanel_.typed.active) {
        const Entity tuned = vehicle_of(selected());
        if (tuned.is_null() || w.id_of(tuned) != vehiclePanel_.vehicle)
            vehicle_tune_end(false);
        else if (lastEditKey_ == vehiclePanel_.typed.key)
            lastEditTime_ = time_;
    }
    update_vehicle_recording();
    vehicle_report_poll();
    update_dressup();
    if (!s.dressup.openedFor.empty() && selection.primary() != s.dressup.openedFor) s.dressup.openedFor.clear();

    // What the sections show and nothing else would build them again for.
    std::size_t shown = 0;
    const TerrainUi& t = terrain_;
    mix(shown, static_cast<std::size_t>(t.mode));
    mix(shown, static_cast<std::size_t>(t.sculpt));
    mix(shown, t.brush.radius);
    mix(shown, t.brush.strength);
    mix(shown, t.brush.falloff);
    mix(shown, t.flattenHeight);
    mix(shown, static_cast<std::size_t>((t.flattenAuto ? 1 : 0) | (t.pickingHeight ? 2 : 0) | (t.cut ? 4 : 0)));
    mix(shown, static_cast<std::size_t>(t.layer));
    mix(shown, static_cast<std::size_t>(t.strokes));
    mix(shown, t.error);
    const FoliageUi& f = foliage_;
    mix(shown, static_cast<std::size_t>(f.mode));
    mix(shown, f.brush.radius);
    mix(shown, f.density);
    mix(shown, static_cast<std::size_t>((f.ruleDensity ? 1 : 0) | (f.clearArmed ? 2 : 0)));
    mix(shown, static_cast<std::size_t>(f.mesh + 1));
    mix(shown, static_cast<std::size_t>(f.instances));
    mix(shown, f.error);
    const TilemapUi& m = tilemap_;
    mix(shown, static_cast<std::size_t>(m.mode));
    mix(shown, static_cast<std::size_t>(m.tile));
    mix(shown, static_cast<std::size_t>(m.logicValue));
    mix(shown, static_cast<std::size_t>(m.brushSize));
    mix(shown, static_cast<std::size_t>(m.terrain));
    mix(shown, static_cast<std::size_t>((m.editLogic ? 1 : 0) | (m.roundBrush ? 2 : 0) | (m.rectFilled ? 4 : 0) |
                                        (m.fillDiagonal ? 8 : 0) | (m.stampFlipX ? 16 : 0) | (m.stampFlipY ? 32 : 0) |
                                        (m.stampIsLogic ? 64 : 0) | (m.hasCell ? 128 : 0) | (m.cellInside ? 256 : 0)));
    if (m.hasCell) mix(shown, static_cast<std::size_t>(m.cell.col) * 1000003u + static_cast<std::size_t>(m.cell.row));
    mix(shown, static_cast<std::size_t>(m.stampTurns));
    mix(shown, static_cast<std::size_t>(m.stamp.w) * 1000003u + static_cast<std::size_t>(m.stamp.h));
    mix(shown, static_cast<std::size_t>(m.strokes));
    mix(shown, m.error);
    mix(shown, m.notice);
    const Entity e = selected();
    mix(shown, static_cast<std::size_t>(spline_.selected + 1));
    mix(shown, static_cast<std::size_t>(spline_.editing ? 1 : 0));
    mix(shown, static_cast<std::size_t>(spline_.edits + spline_.drags));
    mix(shown, spline_.note);
    mix(shown, static_cast<std::size_t>(softTool_.selected + 1));
    mix(shown, static_cast<std::size_t>(softTool_.editing ? 1 : 0));
    mix(shown, static_cast<std::size_t>(softTool_.edits + softTool_.drags));
    if (!e.is_null() && w.has<SoftBody2D>(e)) mix(shown, static_cast<std::size_t>(w.entity_revision(e)));
    if (!e.is_null() && (w.has<Spline>(e) || w.has<SplineMesh>(e) || w.has<SplineJunction>(e)))
        mix(shown, static_cast<std::size_t>(w.entity_revision(e)));
    if (selection.size() == 1 && !e.is_null() && w.has<Terrain3D>(e))
        if (const std::shared_ptr<TerrainHeights> h = w.terrain().find(e)) {
            mix(shown, h->undo_depth());
            mix(shown, static_cast<std::size_t>(h->any_unsaved() ? 1 : 0));
        }
    const BoneUi& b = bone_;
    mix(shown, static_cast<std::size_t>(b.tool));
    mix(shown, static_cast<std::size_t>(b.mode));
    mix(shown, static_cast<std::size_t>(b.boneIndex));
    mix(shown, static_cast<std::size_t>(b.strokes));
    mix(shown, b.chain.size());
    mix(shown, b.chainParent);
    mix(shown, b.bindRoot);
    mix(shown, b.skinId);
    mix(shown, b.radius);
    mix(shown, b.strength);
    mix(shown, b.error);
    mix(shown, s.armedFor[index_of(ToolKind::Bone)]);
    if (const Entity vehicle = vehicle_of(e); !vehicle.is_null()) {
        mix(shown, static_cast<std::size_t>(play_));
        mix(shown, static_cast<std::size_t>(w.entity_revision(vehicle)));
        mix(shown, scenePath_);
        for (const auto& [scene, edits] : vehiclePanel_.edits) {
            mix(shown, scene);
            mix(shown, edits.count());
        }
    }
    // What another panel or an Undo changed of the character.
    if (!e.is_null() && w.has<CharacterAppearance>(e)) {
        mix(shown, static_cast<std::size_t>(w.entity_revision(e)));
        mix(shown, static_cast<std::size_t>(files_revision()));
    }
    mix(shown, scene_paint_shown());
    const bool changed = shown != s.shown;
    s.shown = shown;

    const bool pictures = s.pictures.update();
    if (shell_ && shell_->shown("inspector")) {
        if (changed || pictures) {
            shell_->ui().invalidate();
            wake_in(0.0, "inspector");
        }
        if (s.pictures.busy()) wake_in(0.02, "inspector");
        // The palette's animations play only while it can be seen, in a window that has the focus.
        if (s.tilemap.palette().animating(shell_->ui())) preview_in(1.0 / 30.0);
    }
}

// The count the last foliage result reported stays with its entity; another one has none to show yet.
void Editor::note_foliage_instances() {
    if (foliage_.instances >= 0 && !foliage_.instancesOf.empty() &&
        world().find_by_id(foliage_.instancesOf).is_null()) {
        foliage_.instances = -1;
        foliage_.instancesOf.clear();
    }
}

// ---- opening a tool by its name ----------------------------------------------------------------------------------------

// What the menu entry, the command palette and the shortcut that opened the tool's window do: the Inspector, its section
// in sight and its last mode armed.
bool Editor::open_tool_section(std::string_view id) {
    const auto& entries = tool_section_entries();
    const auto found =
        std::find_if(entries.begin(), entries.end(), [&](const ToolSectionEntry& entry) { return id == entry.id; });
    if (found == entries.end()) return false;
    const auto kind = static_cast<ToolKind>(found - entries.begin());
    if (!engine_ || !toolSections_) return true;
    if (play_ != PlayState::Edit && kind != ToolKind::Vehicle && kind != ToolKind::DressUp) {
        const char* why = "Stop the game to paint tiles: the tool changes the scene.";
        if (kind == ToolKind::Bone) why = "Stop the game to edit bones: the tools change the scene.";
        if (kind == ToolKind::Terrain) why = "Stop the game to edit the terrain: the brush changes the scene.";
        if (kind == ToolKind::Foliage) why = "Stop the game to paint foliage: the brush changes the scene.";
        if (kind == ToolKind::Spline) why = "Stop the game to edit the spline: the tool changes the scene.";
        if (kind == ToolKind::SoftBody) why = "Stop the game to edit the outline: the tool changes the scene.";
        if (kind == ToolKind::ScenePaint) why = "Stop the game to paint: the brush is off while it runs.";
        notify(toolui::literal_text(why), 1);
        return true;
    }
    World& w = world();
    if (kind == ToolKind::Bone) {  // any entity: bones hang from whatever is selected
        if (selection_peek().size() != 1 || selected().is_null()) {
            notify("editor.tool_sections.say.selectTheEntityTheBones"_k, 1);
            return true;
        }
        bone_.openedFor = selection_peek().primary();
    }
    // One entity selected: it can be dressed, whether it wears anything or not.
    if (kind == ToolKind::DressUp && selection_peek().size() == 1 && !selected().is_null())
        toolSections_->dressup.openedFor = selection_peek().primary();
    if (selection_peek().size() != 1 || !tool_applies(kind, selected())) {
        std::vector<Entity> with;
        switch (kind) {
            case ToolKind::Terrain: w.each<Terrain3D>([&](Entity e, Terrain3D&) { with.push_back(e); }); break;
            case ToolKind::Foliage: w.each<Foliage>([&](Entity e, Foliage&) { with.push_back(e); }); break;
            case ToolKind::Tilemap: w.each<Tilemap>([&](Entity e, Tilemap&) { with.push_back(e); }); break;
            case ToolKind::Spline: w.each<Spline>([&](Entity e, Spline&) { with.push_back(e); }); break;
            case ToolKind::Bone: break;  // (every entity will do: it has one by now)
            case ToolKind::Vehicle: w.each<Vehicle>([&](Entity e, Vehicle&) { with.push_back(e); }); break;
            case ToolKind::SoftBody: w.each<SoftBody2D>([&](Entity e, SoftBody2D&) { with.push_back(e); }); break;
            case ToolKind::DressUp:
                w.each<CharacterAppearance>([&](Entity e, CharacterAppearance&) { with.push_back(e); });
                break;
            case ToolKind::ScenePaint: w.each<MeshRenderer>([&](Entity e, MeshRenderer&) { with.push_back(e); }); break;
        }
        if (with.size() != 1) {
            const char* what = "a Tilemap component (a layer of a map). The tool paints the selected layer in "
                               "the viewport.";
            if (kind == ToolKind::Terrain)
                what = "a Terrain3D component (terrain.create makes one). The brush works in the viewport on the "
                       "selected terrain.";
            if (kind == ToolKind::Foliage)
                what = "a Foliage component (a terrain with a Foliage on it works too). The brush works in the "
                       "viewport on the ground of the selected Foliage.";
            if (kind == ToolKind::Spline)
                what = "a Spline component (add one in the Inspector or with scene.add_component). The tool edits its "
                       "points in the viewport.";
            if (kind == ToolKind::Vehicle)
                what = "a Vehicle component (vehicle.create makes one, from a model or from nothing). Its section of "
                       "the Inspector graphs, tunes and checks it.";
            if (kind == ToolKind::SoftBody)
                what = "a SoftBody2D component (Hierarchy > Create soft body makes one). The tool edits its outline in "
                       "the viewport.";
            if (kind == ToolKind::DressUp)
                what = "a CharacterAppearance component. To dress another entity, select it and open Dress-up again.";
            if (kind == ToolKind::ScenePaint)
                what = "a MeshRenderer whose .glb was baked from a model document (model.create, then model.bake). The "
                       "brush works in the viewport on the selected model.";
            notify(toolui::Text("editor.tool_sections.say.selectWith"_k,
                                Json{{"empty", with.empty() ? "an entity" : "ONE of the entities"}, {"what", what}}),
                   1);
            return true;
        }
        select(with.front());
    }
    open_panel("inspector");
    ToolSections& s = *toolSections_;
    s.reveal = found->section;
    s.revealTries = kRevealTries;
    switch (kind) {
        case ToolKind::Terrain:
            s.terrain.open();
            set_terrain_mode(terrain_.lastMode);
            break;
        case ToolKind::Foliage:
            s.foliage.open();
            set_foliage_mode(foliage_.lastMode);
            break;
        case ToolKind::Tilemap:
            s.tilemap.open();
            set_tilemap_mode(tilemap_.lastMode);
            break;
        case ToolKind::Spline:
            s.spline.open();
            set_spline_editing(true);
            break;
        case ToolKind::Bone: s.bones.open(); break;  // no mode on its own: the three are unlike
        case ToolKind::Vehicle: s.vehicle.open(); break;
        case ToolKind::DressUp: s.dressup.section.open(); break;
        case ToolKind::SoftBody:
            s.softBody.open();
            set_soft_editing(true);
            break;
        case ToolKind::ScenePaint:
            s.scenePaint.open();
            set_scene_paint(true);
            break;
    }
    shell_->ui().invalidate();
    wake_in(0.0, "inspector");
    return true;
}

// After a build: the section asked for is scrolled to as soon as it is in the tree.
void Editor::reveal_tool_section(const std::string& bodyId) {
    if (!toolSections_ || !shell_) return;
    ToolSections& s = *toolSections_;
    s.bodyId = bodyId;
    if (s.reveal.empty()) return;
    toolui::Ui& ui = shell_->ui();
    const std::string node = bodyId + "/section-" + s.reveal;
    bool done = false;
    if (const toolui::Node* at = ui.find(node); at && at->rect.h > 0.0f) {
        const bool seen =
            at->shown && at->clip.h > 0.0f && at->rect.y >= at->clip.y - 0.5f && at->rect.y < at->clip.y + at->clip.h;
        toolui::NodeIndex clipped = toolui::kNoNode;
        done = seen || (ui.scroll_into_view(node, &clipped) && clipped != toolui::kNoNode);
    }
    if (done || --s.revealTries <= 0) {
        s.reveal.clear();
        return;
    }
    ui.invalidate();
    wake_in(0.0, "inspector");
}

// ---- the sections -------------------------------------------------------------------------------------------------------

void Editor::add_tool_sections(InspectorDrawers& drawers) {
    toolSections_ = std::make_shared<ToolSections>();
    toolSections_->focusLosses = focusLosses_;
    toolSections_->pictures.store.retire = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});
    };
    const auto add = [&](const char* id, ToolKind kind,
                         std::function<void(toolui::Ui&, InspectorHost&, const InspectorSelection&)> draw) {
        InspectorSection section;
        section.id = id;
        // above the components; every mesh has the brush's, which goes after them
        section.order = kind == ToolKind::ScenePaint ? 1 : -1;
        section.applies = [this, kind](const InspectorSelection& selection) {
            if (selection.ids.size() != 1 || !engine_) return false;
            const Entity e = world().find_by_id(selection.ids.front());
            if (kind == ToolKind::Spline && !e.is_null() &&
                (world().has<SplineMesh>(e) || world().has<SplineJunction>(e)))
                return true;
            // (an armed bone tool stays offered wherever in its rig the selection went)
            if (kind == ToolKind::Bone && tool_armed(kind) && toolSections_ &&
                toolSections_->armedFor[index_of(kind)] == selection.ids.front())
                return !e.is_null();
            return tool_applies(kind, e);
        };
        section.draw = [draw = std::move(draw)](toolui::Ui& ui, InspectorHost& host,
                                                const InspectorSelection& selection) {
            // A press on any of its controls leaves the keyboard here: the brush keys work from it.
            toolui::NodeDesc keys;
            keys.kind = "toolSection";
            keys.input.focus = true;
            keys.input.keepsKeyboard = true;
            ui.open("tool-keys", keys);
            draw(ui, host, selection);
            ui.close();
        };
        drawers.add_section(std::move(section));
    };
    add("terrain", ToolKind::Terrain, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_terrain_section(ui, host, sel.ids.front(), sel.playing);
    });
    add("foliage", ToolKind::Foliage, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_foliage_section(ui, host, sel.ids.front(), sel.playing);
    });
    add("tilemap", ToolKind::Tilemap, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_tilemap_section(ui, host, sel.ids.front(), sel.playing);
    });
    // Also of what follows a spline: its points are another entity's.
    add("spline", ToolKind::Spline, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_spline_section(ui, host, sel.ids.front(), sel.playing);
    });
    add("bones", ToolKind::Bone, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_bone_section(ui, host, sel.ids.front(), sel.playing);
    });
    add("vehicle", ToolKind::Vehicle, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_vehicle_section(ui, host, sel.ids.front(), sel.playing);
    });
    add("softbody", ToolKind::SoftBody, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_soft_body_section(ui, host, sel.ids.front(), sel.playing);
    });
    add("dressup", ToolKind::DressUp, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_dressup_section(ui, host, sel.ids.front(), sel.playing);
    });
    add("modelpaint", ToolKind::ScenePaint, [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& sel) {
        declare_scene_paint_section(ui, host, sel.ids.front(), sel.playing);
    });
}

namespace {

ToolNamed names_of(InspectorHost& host) {
    return [&host](std::string_view name, std::string_view node) { host.named(std::string(name), node, true); };
}

}  // namespace

void Editor::declare_terrain_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    World& w = world();
    const Entity e = w.find_by_id(id);
    const Terrain3D* tc = w.get<Terrain3D>(e);
    if (!tc) return;
    ToolSections& s = *toolSections_;
    TerrainHost h;
    h.state = &terrain_;
    h.playing = playing;
    h.name = w.info(e).name;
    h.layers = &tc->layers;
    std::string problem;
    std::shared_ptr<TerrainHeights> heights;
    if (!playing) heights = w.terrain().heights(w, e, &problem);
    if (!playing && !heights) {
        if (problem.empty()) problem = "no heightmap";
        h.problem = &problem;
    }
    if (heights) {
        h.maxRadius = terrain_max_radius(tc->size, terrain_edited_plane_side(terrain_.mode, *heights));
        h.samples = heights->samples;
        h.undoSteps = heights->undo_depth();
        h.unsaved = heights->any_unsaved();
    }
    h.setMode = [this](TerrainMode mode) { set_terrain_mode(mode); };
    h.thumbnail = [this, &s](const std::string& path) {
        return s.pictures.albedo(projectDir_, path, files_revision());
    };
    h.named = names_of(host);
    s.terrain.declare(ui, h);
}

void Editor::declare_foliage_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    World& w = world();
    const Entity e = w.find_by_id(id);
    const Foliage* fc = w.get<Foliage>(e);
    if (!fc) return;
    const Entity ground = foliage_ground(w, e);
    const ScatterRule* rule = w.get<ScatterRule>(e);
    FoliageHost h;
    h.state = &foliage_;
    h.playing = playing;
    h.id = id;
    h.name = w.info(e).name;
    h.foliage = fc;
    h.revision = w.entity_revision(e);
    h.hasGround = !ground.is_null();
    if (h.hasGround) h.maxRadius = foliage_max_brush(*w.get<Terrain3D>(ground));
    h.hasRule = rule != nullptr;
    if (rule) h.ruleDensity = static_cast<double>(rule->density);
    h.setMode = [this](FoliageMode mode) { set_foliage_mode(mode); };
    h.scatter = [this, id] { foliage_whole("foliage.scatter", id); };
    h.clear = [this, id] { foliage_whole("foliage.clear", id); };
    h.named = names_of(host);
    toolSections_->foliage.declare(ui, h);
}

// Scatter all and Clear: the whole Foliage, one command and one undo step.
void Editor::foliage_whole(const std::string& command, const std::string& id) {
    FoliageUi& t = foliage_;
    foliage_stroke_end();
    t.clearArmed = false;
    if (play_ != PlayState::Edit) return;
    std::string error;
    const CommandResult res =
        edit_command(command + ":" + std::to_string(uiFrame_), command, Json::object({{"entity", id}}), &error);
    if (!res.ok) {
        t.error = command + ": " + error;
        notify(toolui::literal_text(t.error), 2);
        return;
    }
    t.error.clear();
    if (res.result.is_object() && res.result.contains("instances") && res.result["instances"].is_number_integer()) {
        t.instances = res.result["instances"].get<long long>();
        t.instancesOf = id;
    }
}

void Editor::declare_tilemap_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    World& w = world();
    const Entity e = w.find_by_id(id);
    const Tilemap* tm = w.get<Tilemap>(e);
    if (!tm) return;
    ToolSections& s = *toolSections_;
    TilemapUi& t = tilemap_;

    // What is wrong in this map's rules: tilemap.check_rules, run again only when the entity changed (never mid-stroke).
    const bool hasRules = tm->rules.is_object() && !tm->rules.empty();
    const std::uint64_t revision = w.entity_revision(e);
    if (!hasRules) {
        t.rulesWarning.clear();
        t.rulesChecked = false;
    } else if (!playing && !t.stroke.active &&
               (!t.rulesChecked || t.rulesCheckId != id || t.rulesCheckRevision != revision)) {
        const CommandResult res = engine_->commands().call("tilemap.check_rules", Json::object({{"id", id}}));
        t.rulesWarning = tilemap_rules_warning(res.ok ? res.result : Json());
        t.rulesCheckId = id;
        t.rulesCheckRevision = revision;
        t.rulesChecked = true;
    }

    s.layers.clear();
    for (const Entity layer : tilemap_layer_entities(w, e)) {
        const Tilemap* other = w.get<Tilemap>(layer);
        s.layers.push_back(
            {w.id_of(layer), std::format("{} (layer {})", w.info(layer).name, other ? other->layer : 0)});
    }
    TilemapHost h;
    h.state = &t;
    h.playing = playing;
    h.flat = view_is_flat();
    h.id = id;
    h.name = w.info(e).name;
    h.map = tm;
    h.revision = revision;
    h.layers = &s.layers;
    h.tileset = s.pictures.tileset(projectDir_, tm->tileset, files_revision());
    h.nowMs = time_ * 1000.0;
    if (shell_) {
        const Json& settings = shell_->store().settings();
        if (settings.is_object() && settings.contains("tilePaletteHeight") && settings["tilePaletteHeight"].is_number())
            h.paletteHeight = static_cast<float>(std::clamp(settings["tilePaletteHeight"].get<double>(), 80.0, 900.0));
    }
    h.setMode = [this](TilemapMode mode) { set_tilemap_mode(mode); };
    h.setLogic = [this](bool logic) {
        tilemap_stroke_end();
        tilemap_.editLogic = logic;
    };
    h.selectLayer = [this](const std::string& layer) {
        tilemap_stroke_end();
        const bool armed = tool_armed(ToolKind::Tilemap);
        select_id(layer);
        if (armed && toolSections_)
            toolSections_->armedFor[index_of(ToolKind::Tilemap)] = layer;  // the tool goes along
        shell_->ui().invalidate();
    };
    h.setLocked = [this](const std::string& layer, bool locked) {
        tilemap_stroke_end();
        if (locked)
            tilemap_.locked.insert(layer);
        else
            tilemap_.locked.erase(layer);
    };
    h.useBrush = [this] { tilemap_palette_use_brush(); };
    h.pickTerrain = [this](int terrain) {
        set_tilemap_mode(TilemapMode::Terrain);
        tilemap_.terrain = terrain;
    };
    h.setPaletteHeight = [this](float height) {
        if (shell_) shell_->store().set_setting("tilePaletteHeight", Json(std::round(height)));
    };
    // The current pick changes with every click: it has a cell of its own and does not fill the atlas.
    h.tileImage = [this, &s, tm](int value) { return s.pictures.tile(*tm, value, value == tilemap_.tile); };
    h.named = names_of(host);
    s.tilemap.declare(ui, h);
    if (s.pictures.busy()) wake_in(0.02, "inspector");
}

void Editor::set_spline_editing(bool on) {
    if (!on) {
        disarm_tool(ToolKind::Spline);
        return;
    }
    arm_tool(ToolKind::Spline);
    spline_.editing = true;
}

void Editor::declare_spline_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    if (!toolSections_) return;
    World& w = world();
    const Entity e = w.find_by_id(id);
    if (e.is_null()) return;
    SplineHost h;
    h.state = &spline_;
    h.playing = playing;
    h.id = id;
    h.name = w.info(e).name;
    if (const Spline* sp = w.get<Spline>(e)) {
        spline_.select_owner(id);
        const SplineUi::Cached* built = spline_cached(e);
        h.spline = sp;
        h.curve = &built->curve;
        h.revision = built->revision;
        spline_.note = built->editable ? std::string() : spline_not_editable_text();
    } else {
        const auto use = [&](Entity of) {
            if (!of.is_null() && w.has<Spline>(of)) h.uses.push_back({w.id_of(of), w.info(of).name});
        };
        if (const SplineMesh* mesh = w.get<SplineMesh>(e)) use(mesh->spline);
        if (const SplineJunction* junction = w.get<SplineJunction>(e); junction && junction->arms.is_array())
            for (const Json& arm : junction->arms)
                if (arm.is_object() && arm.contains("spline") && arm["spline"].is_string())
                    use(w.find(arm["spline"].get_ref<const std::string&>()));
    }
    // The lambdas run during this build, while `id` stands.
    h.points = [this, &id]() -> const Json& {
        static const Json none = Json::array();
        const Spline* now = world().get<Spline>(world().find_by_id(id));
        return now ? now->points : none;
    };
    h.setEditing = [this](bool on) {
        set_spline_editing(on);
        shell_->ui().invalidate();
    };
    h.setField = [this, &id](const char* field, const Json& value) {
        std::string err;
        if (edit_command(spline_edit_key(id, field), "scene.set_component", field_edit_args(id, "Spline", field, value),
                         &err)
                .ok)
            ++spline_.edits;
        else
            notify(toolui::Text("editor.tool_sections.say.couldNotChange"_k, Json{{"field", field}, {"err", err}}), 2);
        shell_->ui().invalidate();
    };
    h.setPoints = [this, &id](const char* what, const Json& points) {
        std::string err;
        const bool done = spline_write(id, spline_edit_key(id, what), points, &err);
        if (done) ++spline_.edits;
        shell_->ui().invalidate();
        return done;
    };
    h.typePoints = [this, &id](const char* what, const Json& points) { spline_type_points(id, what, points); };
    h.typeEnd = [this](bool cancel) { spline_type_end(cancel); };
    h.show = [this](const std::string& other) {
        select_id(other);
        shell_->ui().invalidate();
    };
    h.named = names_of(host);
    toolSections_->spline.declare(ui, h);
}

}  // namespace fa::editor
