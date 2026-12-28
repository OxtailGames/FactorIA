#include "shell.h"
#include "anim3d_view.h"
#include "anim_clips_panel.h"
#include "anim_graph_panel.h"
#include "dialogue_panel.h"
#include "level_panel.h"
#include "music_panel.h"
#include "particle_panel.h"
#include "settings_window.h"
#include "sound_panel.h"
#include "table_panel.h"
#include "timeline_panel.h"
#include "voxel_panel.h"

#include <imgui_internal.h>

#include <algorithm>
#include <utility>

#include "fa/core/log.h"
#include "fa/render/text_layout.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/widgets/dock.h"
#include "frame_strings.h"
#include "image_strings.h"
#include "material_graph_strings.h"
#include "vector_strings.h"

namespace fa::editor {

using toolui::DockPlace;
using toolui::Icon;
using toolui::operator""_k;

namespace {

constexpr const char* kWindow = "editor";  // the toolkit's window: every id of it starts with this

std::string body_id(std::size_t i) { return std::string(kWindow) + "/dock/panel/" + shell_panels()[i].id; }

// The room the editor of one asset wants as a tab over the scene (logical pixels): in less, it opens maximized.
const ImVec2 kAssetRoom(600.0f, 440.0f);

// What each panel is for, in the order of shell_panels(): its group in the list of panels and the sentence over it.
struct PanelAbout {
    toolui::PanelGroup group;
    toolui::TextKey key;  // of the sentence
    const char* tip;
};
constexpr toolui::PanelGroup kAlways = toolui::PanelGroup::Always, kFile = toolui::PanelGroup::File,
                             kPublish = toolui::PanelGroup::Publish, kHelp = toolui::PanelGroup::Help,
                             kSelection = toolui::PanelGroup::Selection, kLevel = toolui::PanelGroup::Level;
#define FA_ABOUT(id, group, tip) {group, "editor.panelTip." id##_k, tip}
constexpr PanelAbout kAbout[kShellPanels] = {
    FA_ABOUT("viewport", kAlways, "The scene and the running game"),
    FA_ABOUT("hierarchy", kAlways, "The entities of the scene, as a tree"),
    FA_ABOUT("inspector", kAlways, "The components and fields of what is selected"),
    FA_ABOUT("console", kAlways, "What the game, the scripts and the editor say"),
    FA_ABOUT("project", kAlways,
             "The project's files: filter, search, drag onto the Inspector or the Viewport, open scenes"),
    FA_ABOUT("ai", kAlways, "Ask the AI to build or change the game"),
    FA_ABOUT("feedback", kHelp, "What the engine could not do, kept for its makers"),
    FA_ABOUT("profiler", kPublish,
             "Where the time goes while the game plays: each engine system and script class, GPU time, memory"),
    FA_ABOUT("animation", kFile,
             "The clips of the selected entity's Animator: dopesheet, curves, record mode, events and onion skin"),
    FA_ABOUT("boneTools", kSelection,
             "Draw a bone chain in the viewport, bind a sprite to bones, paint weights and drag IK targets"),
    FA_ABOUT(
        "image", kFile,
        "Paint and edit an image document (*.image.json): layers, brushes, selections and effects; Save bakes the PNG"),
    FA_ABOUT("vector", kFile,
             "Draw and edit an SVG: pen, node editing, shape tools, boolean buttons, layers and an inspector"),
    FA_ABOUT("sound", kFile,
             "Look at and edit a sound: waveform, spectrogram, loudness, knobs, patches, loop points and variants"),
    FA_ABOUT("music", kFile,
             "Edit a song (*.song.json): a piano roll, a drum grid, the arrangement and a mixer; Save bakes the song"),
    FA_ABOUT(
        "modeler", kFile,
        "Edit a 3D model document (*.model.json): its operations and a live view of the mesh; Save bakes the .glb"),
    FA_ABOUT("particle", kFile,
             "Edit a particle effect (*.vfx.json) on a timeline, with a live preview, gradient and curve editors"),
    FA_ABOUT("levelGen", kSelection,
             "Make a level from a sample you drew: pick a seed, regenerate, preview it and keep the one you like"),
    FA_ABOUT("postFx", kSelection,
             "The post-processing stack of a camera: each effect, where every value comes from, looks to start from"),
    FA_ABOUT("graph", kFile,
             "Edit a material as a node graph (a *.material.json with a \"graph\"), with a live preview"),
    FA_ABOUT("sceneSettings", kLevel,
             "The settings of the whole scene: the sky, fog, ambient light, gravity, music and colour space"),
    FA_ABOUT("lightmap", kLevel, "Bake the scene's baked lights, its sky and its static meshes into lightmaps"),
    FA_ABOUT("terrainTool", kSelection,
             "Sculpt, paint and cut holes in the selected Terrain with a brush in the viewport"),
    FA_ABOUT("cells", kSelection,
             "Edit a streamed world cell by cell and save each one to its own file. Edit mode only"),
    FA_ABOUT("foliageTool", kSelection,
             "Paint or erase the instances of the selected Foliage with a brush on its terrain"),
    FA_ABOUT("settings", kHelp, "Every setting of the project, this computer and the editor, with a search"),
    FA_ABOUT("timeline", kFile,
             "The *.timeline.json of the selected entity's Timeline: tracks on one ruler, a playhead and Check"),
    FA_ABOUT("modelCompare", kFile,
             "Two models side by side from one camera, with the numbers of assets.compare_models"),
    FA_ABOUT("tilemapTool", kSelection,
             "Paint tiles or logic values on the selected Tilemap layer: brush, line, rectangle, fill, stamp"),
    FA_ABOUT("dialogue", kFile,
             "The *.dialogue files of the project as text, with their errors, nodes and list of issues"),
    FA_ABOUT("table", kFile,
             "A data table (*.table.json): one row per item, one typed column per field, CSV import and export"),
    FA_ABOUT("dressup", kSelection,
             "Dress the selected character slot by slot, and bake it to a sprite sheet or a prefab"),
    FA_ABOUT("splineTool", kSelection,
             "Edit the points and handles of the selected Spline in the viewport (P turns it on and off)"),
    FA_ABOUT("worldMap", kSelection,
             "Paint the elevation, the rainfall and a sculpt layer of a world map; the terrain follows"),
    FA_ABOUT("voxel", kFile,
             "Edit a voxel document (*.voxel.json): its palette, layers and frames, one slice of cells at a time"),
    FA_ABOUT("level", kFile, "Edit a greybox level document (*.level.json): brushes, groups and material slots"),
    FA_ABOUT("scenePaint", kSelection,
             "Paint on the selected model in the viewport, when its .glb was baked from a model document"),
    FA_ABOUT("softTool", kSelection,
             "Edit the points of the selected SoftBody2D's outline in the viewport (P turns it on and off)"),
    FA_ABOUT("devices", kPublish,
             "Run the game on a phone, an emulator or a simulator, and send it what you save while it runs"),
    FA_ABOUT("vehicle", kSelection,
             "Graphs, the grip of each wheel, engine and tyre curves, live tuning and a check of the vehicle"),
};
#undef FA_ABOUT

}  // namespace

Json frame_panel_strings(bool tips) {
    Json out = Json::object();
    for (std::size_t i = 0; i < kShellPanels; ++i)
        out[shell_panels()[i].id] = tips ? kAbout[i].tip : shell_panels()[i].name;
    return out;
}

const std::array<ShellPanel, kShellPanels>& shell_panels() {
    constexpr DockPlace kLeft = DockPlace::Left, kRight = DockPlace::Right, kLower = DockPlace::RightLower,
                        kBottom = DockPlace::Bottom, kBeside = DockPlace::BesideCentre,
                        kCentre =
                            DockPlace::Centre;  // the editors of one asset: a tab over the scene, with all its room
    static const std::array<ShellPanel, kShellPanels> panels{{
        {"viewport", "###Viewport", "Scene", "editor.panel.viewport"_k, Icon::Image, DockPlace::Centre, 800, 600},
        {"hierarchy", "Hierarchy", "Hierarchy", "editor.panel.hierarchy"_k, Icon::Entity, kRight, 300, 360},
        {"inspector", "Inspector", "Inspector", "editor.panel.inspector"_k, Icon::Settings, kLower, 340, 520},
        {"console", "Console", "Console", "editor.panel.console"_k, Icon::Console, kBottom, 720, 240},
        {"project", "Project", "Project", "editor.panel.project"_k, Icon::Folder, kBottom, 720, 240},
        {"ai", "AI Assistant", "AI Assistant", "editor.panel.ai"_k, Icon::Assistant, kLeft, 420, 600},
        {"feedback", "Engine Feedback", "Engine Feedback", "editor.panel.feedback"_k, Icon::Info, kBottom, 720, 240},
        {"profiler", "Profiler", "Profiler", "editor.panel.profiler"_k, Icon::Warning, kBottom, 640, 300},
        {"animation", "Animation", "Animation", "editor.panel.animation"_k, Icon::Step, kBottom, 980, 340},
        {"boneTools", "Bone tools", "Bone tools", "editor.panel.boneTools"_k, Icon::Move, kLower, 360, 520},
        {"image", "Image", "Image", "editor.panel.image"_k, Icon::Image, kCentre, 720, 600},
        {"vector", "Vector", "Vector", "editor.panel.vector"_k, Icon::Link, kCentre, 900, 600},
        {"sound", "Sound", "Sound", "editor.panel.sound"_k, Icon::Sound, kCentre, 640, 600},
        {"music", "Music", "Music", "editor.panel.music"_k, Icon::Sound, kCentre, 720, 600},
        {"modeler", "Model", "Model", "editor.panel.modeler"_k, Icon::Model, kCentre, 720, 600},
        {"particle", "Particles", "Particles", "editor.panel.particle"_k, Icon::Image, kCentre, 520, 600},
        {"levelGen", "Level generator", "Level generator", "editor.panel.levelGen"_k, Icon::Grid, kLower, 360, 520},
        {"postFx", "Post-processing", "Post-processing", "editor.panel.postFx"_k, Icon::Light, kLower, 460, 540},
        {"graph", "Graph", "Graph", "editor.panel.graph"_k, Icon::Script, kCentre, 720, 600},
        {"sceneSettings", "Scene settings", "Scene settings", "editor.panel.sceneSettings"_k, Icon::Scene, kLower, 360,
         520},
        {"lightmap", "Lightmap", "Lightmap", "editor.panel.lightmap"_k, Icon::Light, kLower, 360, 520},
        {"terrainTool", "Terrain tool", "Terrain tool", "editor.panel.terrainTool"_k, Icon::Link, kLower, 340, 520},
        {"cells", "Cells", "Cells", "editor.panel.cells"_k, Icon::Grid, kLower, 340, 460},
        {"foliageTool", "Foliage tool", "Foliage tool", "editor.panel.foliageTool"_k, Icon::Duplicate, kLower, 340,
         460},
        {"settings", "Settings", "Settings", "editor.panel.settings"_k, Icon::Settings, kCentre, 900, 640},
        {"timeline", "Timeline", "Timeline", "editor.panel.timeline"_k, Icon::Step, kBottom, 980, 420},
        {"modelCompare", "Model compare", "Model compare", "editor.panel.modelCompare"_k, Icon::Model, kCentre, 640,
         600},
        {"tilemapTool", "Tilemap tool", "Tilemap tool", "editor.panel.tilemapTool"_k, Icon::Grid, kLower, 340, 460},
        {"dialogue", "Dialogue", "Dialogue", "editor.panel.dialogue"_k, Icon::Script, kBottom, 900, 460},
        {"table", "Table", "Table", "editor.panel.table"_k, Icon::Grid, kBottom, 900, 420},
        {"dressup", "Dress-up", "Dress-up", "editor.panel.dressup"_k, Icon::Image, kBeside, 640, 600},
        {"splineTool", "Spline tool", "Spline tool", "editor.panel.splineTool"_k, Icon::Link, kLower, 340, 520},
        {"worldMap", "World Map", "World Map", "editor.panel.worldMap"_k, Icon::Scene, kLower, 470, 760},
        {"voxel", "Voxel", "Voxel", "editor.panel.voxel"_k, Icon::Model, kBeside, 640, 600},
        {"level", "Level", "Blockout", "editor.panel.level"_k, Icon::Scene, kBeside, 640, 600},
        {"scenePaint", "Model paint", "Model paint", "editor.panel.scenePaint"_k, Icon::Image, kLower, 340, 560},
        {"softTool", "Soft body tool", "Soft body tool", "editor.panel.softTool"_k, Icon::Entity, kLower, 340, 320},
        {"devices", "Devices", "Devices", "editor.panel.devices"_k, Icon::Settings, kBottom, 560, 480},
        {"vehicle", "Vehicle", "Vehicle", "editor.panel.vehicle"_k, Icon::Settings, kBottom, 640, 420},
    }};
    return panels;
}

std::size_t shell_panel_index(std::string_view id) {
    const auto& panels = shell_panels();
    for (std::size_t i = 0; i < kShellPanels; ++i)
        if (id == panels[i].id) return i;
    return kShellPanels;
}

std::size_t shell_window_index(std::string_view window) {
    const auto& panels = shell_panels();
    for (std::size_t i = 0; i < kShellPanels; ++i)
        if (window == panels[i].window) return i;
    return kShellPanels;
}

Shell::Shell(const std::filesystem::path& layoutFile, const std::filesystem::path& imguiIni,
             std::function<void(std::size_t)> onClose)
    : theme_(toolui::Theme::graphite()), ui_(kWindow, strings_) {
    for (std::size_t i = 0; i < kShellPanels; ++i) {
        bodyIds_[i] = body_id(i);
        areaIds_[i] = bodyIds_[i] + "/area";
    }
    ui_.set_font(render::UiFont::system(SystemFontRole::Interface));
    ui_.set_mono_font(render::UiFont::system(SystemFontRole::Monospace));
    toolui::InputSettings input = ui_.input_settings();
    input.pressTakesKeyboard = false;  // a key is the panels' or the game's, however the mouse was used on the frame
    ui_.set_input_settings(input);
    if (auto r = strings_.add("en", frame_strings(), "tools/editor/src/frame_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", image_strings(), "tools/editor/src/image_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", material_graph_strings(), "tools/editor/src/material_graph_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", vector_strings(), "tools/editor/src/vector_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", sound_panel_strings(), "tools/editor/src/sound_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", anim_panel_strings(), "tools/editor/src/anim_strings.cpp"); !r)
        FA_ERROR("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", anim3d_panel_strings(), "tools/editor/src/anim3d_strings.cpp"); !r)
        FA_ERROR("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", anim_graph_strings(), "tools/editor/src/anim_graph_strings.cpp"); !r)
        FA_ERROR("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", music_panel_strings(), "tools/editor/src/music_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", voxel_panel_strings(), "tools/editor/src/voxel_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", level_panel_strings(), "tools/editor/src/level_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", particle_panel_strings(), "tools/editor/src/particle_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", table_panel_strings(), "tools/editor/src/table_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", timeline_panel_strings(), "tools/editor/src/timeline_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", dialogue_panel_strings(), "tools/editor/src/dialogue_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", settings_strings(), "tools/editor/src/settings_catalog.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    const auto& panels = shell_panels();
    for (std::size_t i = 0; i < kShellPanels; ++i) {
        toolui::PanelDef def;
        def.id = panels[i].id;
        def.name = panels[i].key;
        def.icon = panels[i].icon;
        def.place = panels[i].place;
        def.group = kAbout[i].group;
        def.detail = kAbout[i].key;
        def.permanent = i == 0;
        def.openByDefault = i <= 2;  // the first start: the scene and the column on the right
        def.scrolls = false;         // each ImGui window scrolls by itself
        def.width = panels[i].width;
        def.height = panels[i].height;
        def.onClose = [onClose, i](const std::string&) {
            if (onClose) onClose(i);
        };
        if (auto r = panels_.add(std::move(def)); !r) FA_WARN("editor", "{}", r.error().to_string());
    }
    store_ = std::make_unique<toolui::LayoutStore>(panels_, layoutFile);
    const toolui::LayoutLoad load = store_->load(imguiIni);
    if (!load.message.empty()) FA_WARN("editor", "{}", load.message);
    // Audio was a panel of its own: a saved layout that has it gets the Console, which has it as a view.
    if (layout().contains("audio")) {
        layout().close(panels_, "audio", {}, true);
        layout().open(panels_, "console");
    }
    // So was Graphics, which is a page of the Settings window.
    if (layout().contains("graphics")) {
        layout().close(panels_, "graphics", {}, true);
        layout().open(panels_, "settings");
    }
}

void Shell::sync(std::span<bool* const> flags) {
    toolui::DockLayout& dock = layout();
    for (std::size_t i = 0; i < kShellPanels && i < flags.size(); ++i) {
        const char* id = shell_panels()[i].id;
        bool& flag = *flags[i];
        if (i == 0) {  // the scene never closes
            flag = true;
        } else if (flag != synced_[i]) {
            if (flag) {
                dock.open(panels_, id);
                if (shell_panels()[i].place == DockPlace::Centre) wants_[i] = kAssetRoom;
            } else
                dock.close(panels_, id, {}, true);
        } else {
            flag = dock.contains(id);
        }
        synced_[i] = flag;
    }
}

void Shell::begin(int width, int height, float scale, float top) {
    frame_ = toolui::DrawSize{width, height, scale > 0.0f ? scale : 1.0f};
    stage_ = false;
    ui_.begin(frame_, theme_);
    if (top > 0.0f) {
        toolui::NodeDesc bar;
        bar.layout.height = top;
        bar.layout.shrink = 0.0f;
        ui_.open("menubar", bar);
        ui_.close();
    }
}

void Shell::declare_dock() {
    toolui::DockProps props;
    props.layout.grow = 1.0f;
    props.body = [this](const toolui::PanelTab& tab) {
        const std::size_t i = shell_panel_index(tab.panel);
        if (i >= kShellPanels) return;
        if (i == 0 && viewHeader_) viewHeader_();
        toolui::NodeDesc area;
        area.name = toolui::Text(shell_panels()[i].key);
        area.layout.grow = 1.0f;
        if (toolkitBodies_[i]) {
            area.kind = "panelBody";
            area.layout.minWidth = area.layout.minHeight = 0.0f;
            area.input.keepsKeyboard = bodyKeepsKeys_[i];
            ui_.open("area", area);
            toolkitBodies_[i]();
        } else {
            area.kind = "panelArea";
            area.input.foreign = true;
            area.input.focus = true;
            ui_.open("area", area);
        }
        ui_.close();
    };
    const toolui::DockResult r = toolui::dock(ui_, "dock", layout(), panels_, props);
    if (r.focusedPanel != dockFocus_) {
        dockFocus_ = r.focusedPanel;
        // A tab picked in the dock takes the keyboard to its panel, as a click on an ImGui tab did.
        const std::size_t i = shell_panel_index(dockFocus_);
        if (i < kShellPanels && toolkitBodies_[i]) {
            keysFor_ = i;
            ui_.invalidate();
            if (ImGui::GetCurrentContext() && !ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopup))
                ImGui::SetWindowFocus(nullptr);
        } else if (i < kShellPanels && ImGui::GetCurrentContext() &&
                   !ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopup)) {
            const ImGuiWindow* nav = ImGui::GetCurrentContext()->NavWindow;
            if (!nav || shell_window_index(nav->RootWindow->Name) != i) ImGui::SetWindowFocus(shell_panels()[i].window);
        }
    }
}

void Shell::set_panel_body(std::string_view id, std::function<void()> body, bool keepsKeyboard) {
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels) return;
    toolkitBodies_[i] = std::move(body);
    bodyKeepsKeys_[i] = keepsKeyboard;
}

bool Shell::take_keys(std::string_view id) {
    if (keysFor_ >= kShellPanels || keysFor_ != shell_panel_index(id)) return false;
    keysFor_ = kShellPanels;
    // The press that brought the keyboard to the panel may have put it where it belongs already: in a field, or in the
    // search of the list a right click opened.
    return !ui_.focus().starts_with(ui_.child_id(""));
}

void Shell::declare_stage() {
    stage_ = true;
    toolui::NodeDesc area;
    area.kind = "panelArea";
    area.name = toolui::Text(shell_panels()[0].key);
    area.layout.grow = 1.0f;
    area.input.foreign = true;
    area.input.focus = true;
    ui_.open("stage", area);
    ui_.close();
}

void Shell::end(std::span<bool* const> flags) {
    ui_.end();
    if (!reveal_.empty()) {
        ui_.scroll_into_view(reveal_);
        reveal_.clear();
    }
    if (keysToView_) {
        const std::string id = stage_ ? std::string(kStage) : bodyIds_[0];
        if (const toolui::Node* view = ui_.find(id); view && view->shown) {
            ui_.set_focus(id);
            keysToView_ = false;
        } else if (!stage_ && !layout().contains(shell_panels()[0].id)) {
            keysToView_ = false;  // there is no view to give them to
        }
    }
    const float scale = frame_.scale;
    for (std::size_t i = 0; i < kShellPanels; ++i) {
        Placed& at = placed_[i];
        const toolui::Node* body = nullptr;
        if (stage_) {
            if (i == 0) body = ui_.find(kStage);
        } else if (layout().contains(shell_panels()[i].id)) {
            body = ui_.find(areaIds_[i]);
        }
        at.front = body != nullptr && body->shown;
        if (!at.front) continue;
        at.pos = ImVec2(body->rect.x / scale, body->rect.y / scale);
        at.size = ImVec2(std::max(1.0f, body->rect.w / scale), std::max(1.0f, body->rect.h / scale));
    }
    for (std::size_t i = 1; i < kShellPanels; ++i) {
        if (!placed_[i].front || (wants_[i].x <= 0 && wants_[i].y <= 0)) continue;
        if (placed_[i].size.x < wants_[i].x || placed_[i].size.y < wants_[i].y) {
            layout().maximize(shell_panels()[i].id);
            ui_.invalidate();
            placed_[i].front = false;  // draws nothing yet: what it fits to its size sees the whole room
        }
        wants_[i] = ImVec2();
    }
    // What the dock changed while it was declared (a tab closed) reaches the flags before the panels draw. A flag a
    // button of the host switched while declaring stays as it is: the next sync() takes it to the dock.
    for (std::size_t i = 1; i < kShellPanels && i < flags.size(); ++i) {
        if (*flags[i] == synced_[i]) {
            *flags[i] = layout().contains(shell_panels()[i].id);
            synced_[i] = *flags[i];
        }
        if (!*flags[i]) sized_[i] = wants_[i] = ImVec2();
    }
}

bool Shell::begin_panel(std::string_view id, const char* title, ImGuiWindowFlags flags) {
    const std::size_t i = shell_panel_index(id);
    const Placed at = i < kShellPanels ? placed_[i] : Placed{};
    flags |= ImGuiWindowFlags_NoTitleBar | ImGuiWindowFlags_NoResize | ImGuiWindowFlags_NoMove |
             ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoDocking | ImGuiWindowFlags_NoBringToFrontOnFocus;
    if (at.front) {
        ImGui::SetNextWindowPos(at.pos, ImGuiCond_Always);
        const ImVec2 test = i < kShellPanels ? sized_[i] : ImVec2();
        const ImVec2 size = test.x > 0 ? ImVec2(std::min(test.x, at.size.x), std::min(test.y, at.size.y)) : at.size;
        ImGui::SetNextWindowSize(size, ImGuiCond_Always);
    } else {
        // Out of sight, as a tab that is behind: it keeps its place in ImGui and draws nothing.
        ImGui::SetNextWindowPos(ImVec2(-30000.0f, -30000.0f), ImGuiCond_Always);
        ImGui::SetNextWindowSize(ImVec2(400.0f, 300.0f), ImGuiCond_Appearing);
        flags |= ImGuiWindowFlags_NoInputs | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoFocusOnAppearing;
    }
    ImGui::PushStyleVar(ImGuiStyleVar_WindowRounding, 0.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
    const bool open = ImGui::Begin(title, nullptr, flags);
    ImGui::PopStyleVar(2);
    return open && at.front;
}

void Shell::after_panels() {
    ImGuiContext& g = *ImGui::GetCurrentContext();
    const std::string_view nav = g.NavWindow ? g.NavWindow->RootWindow->Name : "";
    const std::size_t i = shell_window_index(nav);
    if (stage_) {
        // Keys must not reach a panel that is out of sight.
        if (i > 0 && i < kShellPanels && !ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopup))
            ImGui::SetWindowFocus(shell_panels()[0].window);
    } else if (i < kShellPanels && !placed_[i].front && layout().contains(shell_panels()[i].id)) {
        if (nav != navWindow_) {
            layout().activate(shell_panels()[i].id);  // the code asked for this window: its tab comes forward
        } else {
            ImGui::SetWindowFocus(nullptr);  // its tab went behind another: it lets go of the keyboard
        }
        ui_.invalidate();
    }
    navWindow_ = nav;
}

bool Shell::show_window(std::string_view window) {
    const std::size_t i = shell_window_index(window);
    if (i >= kShellPanels) return false;
    if (!layout().contains(shell_panels()[i].id)) return false;  // showing is not opening
    layout().activate(shell_panels()[i].id);
    ui_.invalidate();
    return true;
}

void Shell::test_size(std::string_view id, ImVec2 size) {
    const std::size_t i = shell_panel_index(id);
    if (i < kShellPanels) sized_[i] = size;
}

void Shell::enlarge(std::string_view id, float minHeight) {
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels) return;
    wants_[i] = ImVec2(wants_[i].x, minHeight);  // end() looks once the panel has a place: it may be opening now
    ui_.invalidate();
}

bool Shell::shown(std::string_view id) const {
    const std::size_t i = shell_panel_index(id);
    return i < kShellPanels && placed_[i].front;
}

std::optional<Rect> Shell::panel_rect(std::string_view id) const {
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels || !placed_[i].front) return std::nullopt;
    const Placed& at = placed_[i];
    return Rect{at.pos.x, at.pos.y, at.size.x, at.size.y};
}

const render::UiFrame& Shell::compose(std::span<const render::UiDrawList> imgui, render::UiPainter& painter,
                                      std::string* error) {
    // Every filled shape is drawn with a texel of the icon page: it has to be there before the list is made.
    icons_.create(painter, error);
    icons_.begin_frame();
    glyphs_.begin_frame();
    list_.begin(frame_, icons_.white());
    toolui::paint(ui_, list_, icons_, glyphs_, scratch_);
    icons_.flush(painter, error);
    glyphs_.flush(painter, error);
    list_.resolve_pages([this](int page) { return glyphs_.view(page); });
    return list_.frame(imgui, toolui::Layer::Content);
}

void Shell::device_lost() {
    icons_.device_lost();
    glyphs_.device_lost();
}

}  // namespace fa::editor
