// The level itself in the Inspector: what selecting its row of the Hierarchy shows. The row is not an entity (nothing
// to drag, rename, delete or count), so the selection it stands for is the empty one: `levelAt_` remembers that it was
// made by the row, and any other change of the selection leaves it. The two sections are drawn in
// scene_settings_panel.cpp and lightmap_panel.cpp.

#include <algorithm>
#include <cmath>
#include <functional>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/terrain.h"
#include "inspector_drawers.h"
#include "level_sections.h"
#include "fa/toolui/widgets/basic.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr int kRevealTries = 4;

void mix(std::size_t& into, std::size_t value) { into ^= value + 0x9E3779B9u + (into << 6) + (into >> 2); }

}  // namespace

const std::array<LevelSectionEntry, 6>& level_section_entries() {
    static const std::array<LevelSectionEntry, 6> entries{{
        {"sceneSettings", "editor.panel.sceneSettings"_k, "editor.sceneRow.settingsAbout"_k, toolui::Icon::Scene},
        {"lightmap", "editor.panel.lightmap"_k, "editor.sceneRow.lightmapAbout"_k, toolui::Icon::Light},
        {"postFx", "editor.panel.postFx"_k, "editor.postfx.about"_k, toolui::Icon::Light},
        {"cells", "editor.panel.cells"_k, "editor.cells.about"_k, toolui::Icon::Grid},
        {"levelGen", "editor.panel.levelGen"_k, "editor.levelgen.about"_k, toolui::Icon::Grid},
        {"worldMap", "editor.panel.worldMap"_k, "editor.worldmap.about"_k, toolui::Icon::Scene},
    }};
    return entries;
}

const Json& level_section_strings() {
    static const Json table = Json::parse(R"json({"editor": {"panel": {
        "sceneSettings": "Scene settings", "lightmap": "Lightmap", "postFx": "Post-processing", "cells": "Cells",
        "levelGen": "Level generator"
    }, "sceneRow": {
        "settingsAbout": "The settings of the whole scene: the sky, fog, ambient light, gravity, music and colour space",
        "lightmapAbout": "Bake the scene's baked lights, its sky and its static meshes into lightmaps",
        "headerNote": "What belongs to the whole scene. Select an entity to see its components.",
        "settingsNote": "The settings of the whole scene. Every change is one undo step.",
        "playNote": "Game running: edits change the running game and are lost on Stop.",
        "changed": "Changed from the default.",
        "default": "The default.",
        "todTitle": "Time of day",
        "todTip": "Preview the day without changing the scene: the sun, the moon, the sky, the ambient light, the fog and the 2D tint of the viewport follow the hour. Nothing is saved or put on the undo stack until you press Set as start time. Hour events are not sent. The authored values are put back before a save; Play, Stop or leaving the section ends the preview.",
        "todPlaying": "Stop the game to preview the day: the game runs its own clock.",
        "hour": "Hour",
        "hourTip": "The hour of the day, 0 to 24 (6.5 = half past six in the morning). Moving it starts the preview.",
        "playDay": "Play the day",
        "playDayTip": "Advances the previewed hour at the speed below. The scene and its clock are not changed.",
        "speed": "Speed",
        "speedTip": "Game hours that pass in one real second while the day plays (1 = a day in 24 seconds).",
        "speedUnit": "h/s",
        "setStart": "Set as start time",
        "setStartTip": "Writes the previewed hour into TimeOfDay.time (the hour the game starts at): one undo step, the same as editing the field in the Inspector.",
        "stopPreview": "Stop preview",
        "stopPreviewTip": "Puts the scene's own values back (what is in the scene file).",
        "noPreview": "There is no preview yet: move the hour first.",
        "previewing": "Previewing: the scene itself is not changed.",
        "lmIntro": "Bakes the scene's baked lights, its sky and its lit meshes into lightmap pages next to the scene, and the light probes of its LightProbeGroups for the objects that move.",
        "lmRunning": "A bake is running: its options are fixed until it ends.",
        "lmTpm": "Texels per meter",
        "lmTpmTip": "Lightmap texels per meter of surface (times each MeshRenderer.lightmapScale). 16 is a good start; 64 gives sharp shadows with 16 times the texels and a longer bake.",
        "lmSamples": "Samples",
        "lmSamplesTip": "Gather rays per texel for the sky, emitters and bounced light: 16 is a draft, 64 is smooth.",
        "lmShadow": "Shadow samples",
        "lmShadowTip": "Shadow rays per light per texel: more makes softer, smoother shadows.",
        "lmPage": "Page size",
        "lmPageTip": "The longest side of a page in texels. More meshes than fit make more pages.",
        "lmSky": "Sky",
        "lmSkyAuto": "The environment map when the scene has one, else the scene's ambient light.",
        "lmSkyEnvironment": "The scene's environment map (SceneSettings.environmentMap), rotated and scaled like the renderer does.",
        "lmSkyGradient": "The scene's sky gradient colours.",
        "lmSkyAmbient": "A flat sky of the scene's ambient light colour.",
        "lmSkyNone": "No light from the sky: only the lights and emitters.",
        "lmDevice": "Device",
        "lmDeviceDoc": "What traces the texels: cpu (exact), gpu (a fast preview on the graphics card) or auto (the GPU when there is one, else the CPU).",
        "lmCpu": "The CPU baker: exact, the same bytes on every machine. Use it for a final bake.",
        "lmGpu": "A fast preview on the graphics card (ray queries). The bake fails with the reason when this machine's GPU cannot trace rays.",
        "lmAuto": "The GPU when this machine has one that traces rays, else the CPU; the result says which and why.",
        "lmManifest": "Manifest",
        "lmManifestTip": "Where the manifest is written, inside the project (.lightmap.json); the pages go next to it. Empty: next to the open scene.",
        "lmManifestHint": "next to the scene",
        "lmProbes": "Show probes",
        "lmProbesTip": "Draw the probes of every LightProbeGroup in the 3D viewport: a sphere coloured by the light it baked, grey before the first bake or after the group was edited, a red cross for a probe inside geometry. LightProbeGroup.showGizmo hides one group; View button > Show light probes is the same switch.",
        "lmStale": {"one": "{count} light probe group changed since the last bake (grey in the viewport): bake again to light moving objects with it.", "other": "{count} light probe groups changed since the last bake (grey in the viewport): bake again to light moving objects with them."},
        "lmStart": "Bake",
        "lmStartTip": "Bake on a job thread: the editor stays usable. A finished bake replaces the pages of the same manifest and sets SceneSettings.lightmaps (one undo step).",
        "lmStartRunning": "A bake is already running.",
        "lmStartPlaying": "Stop the game to bake: a bake reads the scene as it is saved.",
        "lmCancel": "Cancel",
        "lmCancelTip": "Stop the bake. No file is changed unless it was already writing them.",
        "lmCancelIdle": "No bake is running.",
        "lmProgress": "Baking",
        "lmStarting": "starting",
        "lmEta": "{phase}, about {time} left",
        "lmRays": "{rays} rays traced, {time}",
        "lmBaked": "Baked.",
        "lmSummary": "{pages} page(s), {texels} texels, {meshes} mesh(es), {rays} rays, {time}",
        "lmOnGpu": "Baked on the GPU{name}{process}",
        "lmOnCpu": "Baked on the CPU{name}{process}",
        "lmHelper": ", in a helper process",
        "lmProbeCount": "{count} light probe(s), {invalid} inside geometry (ignored)",
        "lmSkipped": "skipped {id}: {reason}"
    }}})json");
    return table;
}

LevelSections& Editor::level_state() {
    if (!levelSections_) levelSections_ = std::make_shared<LevelSections>();
    return *levelSections_;
}

LevelRowResult level_row(toolui::Ui& ui, std::string_view name, bool unsaved, bool selected) {
    LevelRowResult out;
    out.node = ui.child_id("level");
    const toolui::Response response = ui.response(out.node);

    toolui::NodeDesc row;
    row.kind = "row";
    row.role = toolui::Role::TreeItem;
    row.name = toolui::literal_text(unsaved ? std::string(name) + " *" : std::string(name));
    row.tooltip = "editor.hierarchy.levelTip"_k;
    row.selected = selected;
    row.decor.skin = toolui::Skin::Row;
    row.decor.cursor = ui.focus() == out.node && ui.focus_visible();
    row.input.click = row.input.focus = row.input.arrows = row.input.hover = true;
    row.layout.direction = toolui::Direction::Row;
    row.layout.height = ui.theme().size(toolui::Size::Control);
    row.layout.paddingX = toolui::Space::X8;
    row.layout.gap = toolui::Space::X8;
    row.layout.align = toolui::Align::Center;
    row.layout.shrink = 0.0f;
    ui.open("level", row);
    toolui::NodeDesc icon;
    icon.kind = "icon";
    icon.decor.icon = toolui::Icon::Scene;
    icon.layout.width = icon.layout.height = 16.0f;
    icon.layout.shrink = 0.0f;
    ui.leaf("icon", icon);
    toolui::LabelProps label;
    label.text = row.name;
    label.bold = true;
    label.layout.grow = 1.0f;
    label.layout.minWidth = 0.0f;
    toolui::label(ui, "name", label);
    ui.close();

    out.pressed = response.clicked();
    if (out.pressed) ui.set_focus(out.node);  // a press gives it the keyboard: the editor's frame does not by itself
    for (const toolui::FieldInput& input : response.input)
        if (input.kind == toolui::FieldInput::Kind::Key && input.modifiers == 0 && input.key == toolui::UiKey::Down)
            out.down = true;
    return out;
}

std::string Editor::level_name() const {
    const std::string file = fs::path_to_utf8(fs::path_from_utf8(scenePath_).filename());
    constexpr std::string_view kSuffix = ".scene.json";
    if (file.size() > kSuffix.size() && file.ends_with(kSuffix)) return file.substr(0, file.size() - kSuffix.size());
    return fs::path_to_utf8(fs::path_from_utf8(file).stem());
}

void Editor::select_level() {
    selection_.clear();
    levelAt_ = selection_.revision();
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "inspector");
}

bool Editor::open_level_section(std::string_view id) {
    const auto& entries = level_section_entries();
    const auto found =
        std::find_if(entries.begin(), entries.end(), [&](const LevelSectionEntry& entry) { return id == entry.id; });
    if (found == entries.end()) return false;
    if (!engine_) return true;
    LevelSections& s = level_state();
    if (id == "postFx") {
        // A selected camera or volume keeps the selection: it has the section of its own.
        if (selection_.size() != 1 || !postfx_fits(selected())) select_level();
        postFx_.sectionOpen = true;
    } else if (id == "cells") {
        if (selection_.size() != 1 || !cells_fits(selected())) select_level();
        cellsUi_.sectionOpen = true;
    } else if (id == "levelGen") {
        if (selection_.size() != 1 || !level_gen_fits(selected())) select_level();
        levelGenUi_.sectionOpen = true;
    } else if (id == "worldMap") {
        const bool terrain = selection_.size() == 1 && !selected().is_null() && world().has<Terrain3D>(selected());
        if (!terrain) select_level();
        worldMap_.sectionOpen = true;
    } else {
        select_level();
        (id == "sceneSettings" ? s.settingsOpen : s.lightmapOpen) = true;
    }
    open_panel("inspector");
    s.reveal = found->id;
    s.revealTries = kRevealTries;
    return true;
}

void Editor::add_level_sections(InspectorDrawers& drawers) {
    using Declare = void (Editor::*)(toolui::Ui&, InspectorHost&, const InspectorDrawers&);
    const auto add = [&](const LevelSectionEntry& entry, int order, Declare declare) {
        InspectorSection section;
        section.id = entry.id;
        section.order = order;
        section.applies = [this](const InspectorSelection& selection) {
            return selection.ids.empty() && level_selected();
        };
        section.draw = [this, declare, &drawers](toolui::Ui& ui, InspectorHost& host, const InspectorSelection&) {
            ui.edit_target("level:" + std::to_string(world().scene_generation()));  // no draft passes to another scene
            (this->*declare)(ui, host, drawers);
        };
        drawers.add_section(std::move(section));
    };
    add(level_section_entries()[0], -2, &Editor::declare_scene_settings_section);
    add(level_section_entries()[1], -1, &Editor::declare_lightmap_section);

    InspectorSection post;  // of the level (the main camera's stack), of a camera and of a volume
    post.id = level_section_entries()[2].id;
    post.order = -1;
    post.applies = [this](const InspectorSelection& selection) {
        if (selection.ids.empty()) return level_selected();
        return selection.ids.size() == 1 && postfx_fits(world().find_by_id(selection.ids.front()));
    };
    post.draw = [this, &drawers](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& selection) {
        declare_postfx_section(ui, host, drawers, selection.ids.empty() ? std::string() : selection.ids.front());
    };
    drawers.add_section(std::move(post));

    InspectorSection cells;  // of the level (its StreamedWorld), of that entity and of anything in a loaded cell
    cells.id = level_section_entries()[3].id;
    cells.order = 1;  // under the components of an entity that lives in a cell
    cells.applies = [this](const InspectorSelection& selection) {
        if (selection.ids.empty()) return level_selected();
        return selection.ids.size() == 1 && cells_fits(world().find_by_id(selection.ids.front()));
    };
    cells.draw = [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& selection) {
        declare_cells_section(ui, host, selection.ids.empty() ? std::string() : selection.ids.front());
    };
    drawers.add_section(std::move(cells));

    InspectorSection levelGen;  // of the level and of a Tilemap: its sample is the selected one
    levelGen.id = level_section_entries()[4].id;
    levelGen.order = 1;
    levelGen.applies = [this](const InspectorSelection& selection) {
        if (selection.ids.empty()) return level_selected();
        return selection.ids.size() == 1 && level_gen_fits(world().find_by_id(selection.ids.front()));
    };
    levelGen.draw = [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection&) {
        declare_level_gen_section(ui, host);
    };
    drawers.add_section(std::move(levelGen));

    InspectorSection worldMap;  // of the level and of a Terrain3D: the map that builds it
    worldMap.id = level_section_entries()[5].id;
    worldMap.order = 1;
    worldMap.applies = [this](const InspectorSelection& selection) {
        if (selection.ids.empty()) return level_selected();
        if (selection.ids.size() != 1) return false;
        const Entity e = world().find_by_id(selection.ids.front());
        return !e.is_null() && world().has<Terrain3D>(e);
    };
    worldMap.draw = [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& selection) {
        ui.edit_target("worldmap:" + (selection.ids.empty() ? std::string() : selection.ids.front()));
        declare_world_map_section(ui, host);
    };
    drawers.add_section(std::move(worldMap));
}

// Every frame: what ends with the section (the preview of the time of day), and when it must be built again.
void Editor::update_level_sections() {
    if (!engine_) return;
    LevelSections& s = level_state();
    const bool inSight = level_selected() && showInspector_;
    if (todUi_.active || todPreview_.posed()) {
        const bool left = !inSight || !s.settingsOpen || !s.timeOfDayOpen ||
                          todUi_.generation != world().scene_generation() ||
                          TimeOfDayPreview::driver(world()).is_null();
        if (left) tod_close();  // the authored values come back
    }
    if (todUi_.active && todUi_.play) {
        // "Play the day": the hour moves by the time that passed, at most a quarter of a second for one frame.
        if (s.playedAt >= 0.0) {
            const double passed = std::clamp(time_ - s.playedAt, 0.0, 0.25);
            const double hour = todUi_.hour + passed * static_cast<double>(todUi_.speed);
            todUi_.hour = hour - 24.0 * std::floor(hour / 24.0);
            if (passed > 0.0) todUi_.dirtyPose = true;
        }
        s.playedAt = time_;
        preview_in(1.0 / 30.0);
    } else {
        s.playedAt = -1.0;
    }
    // Posed again after a step of the day, or a save or an edit that took the pose away.
    if (todUi_.active && (todUi_.dirtyPose || !todPreview_.posed())) {
        std::string err;
        if (!tod_preview(todUi_.hour, &err)) notify(err, 1);
    }
    if (!inSight || !shell_) return;

    // A change of what the sections show builds them again.
    std::size_t shown = 0;
    mix(shown, static_cast<std::size_t>(world().revision()));
    mix(shown, static_cast<std::size_t>(world().scene_generation()));
    mix(shown, static_cast<std::size_t>(sceneEdits_));
    mix(shown, static_cast<std::size_t>(undo_depth()));
    mix(shown, static_cast<std::size_t>(files_revision()));
    mix(shown, static_cast<std::size_t>(play_));
    mix(shown, static_cast<std::size_t>((todUi_.active ? 1 : 0) | (todUi_.play ? 2 : 0)));
    mix(shown, std::hash<double>{}(todUi_.active ? std::floor(todUi_.hour * 100.0) : -1.0));
    mix(shown, inspErrors_.size());
    mix(shown, std::hash<std::string>{}(lightmap_.state));
    mix(shown, std::hash<std::string>{}(lightmap_.phase));
    mix(shown, std::hash<std::string>{}(lightmap_.note));
    mix(shown, std::hash<std::string>{}(lightmap_.error));
    mix(shown, std::hash<double>{}(std::floor(lightmap_.progress * 1000.0)));
    mix(shown, std::hash<double>{}(std::floor(lightmap_.elapsed * 10.0)));
    mix(shown, static_cast<std::size_t>(lightmap_.rays));
    mix(shown, static_cast<std::size_t>(showProbes_));
    // While the game runs a script may change the settings with no edit: looked at twice a second.
    if (play_ == PlayState::Playing) mix(shown, static_cast<std::size_t>(std::floor(time_ * 2.0)));
    if (shown != s.shown) {
        s.shown = shown;
        shell_->ui().invalidate();
        wake_in(0.0, "inspector");
    }
}

// After a build: the section asked for is scrolled to as soon as it is in the tree.
void Editor::reveal_level_section(const std::string& bodyId) {
    if (!levelSections_ || !shell_ || levelSections_->reveal.empty()) return;
    LevelSections& s = *levelSections_;
    toolui::Ui& ui = shell_->ui();
    const std::string node = bodyId + "/section-" + s.reveal;
    bool done = false;
    if (const toolui::Node* at = ui.find(node); at && at->rect.h > 0.0f) {
        const bool seen =
            at->shown && at->clip.h > 0.0f && at->rect.y >= at->clip.y - 0.5f && at->rect.y < at->clip.y + at->clip.h;
        toolui::NodeIndex clipped = toolui::kNoNode;
        done = seen || (ui.scroll_into_view(node, &clipped) && clipped != toolui::kNoNode);
    }
    const bool levelOnly = s.reveal == "sceneSettings" || s.reveal == "lightmap";
    if (done || --s.revealTries <= 0 || (levelOnly && !level_selected())) {
        s.reveal.clear();
        return;
    }
    ui.invalidate();
    wake_in(0.0, "inspector");
}

}  // namespace fa::editor
