#include "shell.h"
#include "app_strings.h"
#include "anim3d_view.h"
#include "anim_clips_panel.h"
#include "anim_graph_panel.h"
#include "dialogue_panel.h"
#include "devices_panel.h"
#include "export_panel.h"
#include "help_docs.h"
#include "level_panel.h"
#include "level_sections.h"
#include "music_panel.h"
#include "particle_panel.h"
#include "perf_panel.h"
#include "reports_panel.h"
#include "cells_ui.h"
#include "level_gen_ui.h"
#include "postfx_ui.h"
#include "settings_window.h"
#include "sound_panel.h"
#include "table_panel.h"
#include "tool_sections.h"
#include "timeline_panel.h"
#include "voxel_panel.h"
#include "world_map_ui.h"

#include <algorithm>
#include <utility>

#include "fa/core/log.h"
#include "fa/render/text_layout.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/widgets/dock.h"
#include "frame_strings.h"
#include "image_strings.h"
#include "material_graph_strings.h"
#include "modeler_strings.h"
#include "vector_strings.h"

namespace fa::editor {

using toolui::DockPlace;
using toolui::Icon;
using toolui::operator""_k;

namespace {

constexpr const char* kWindow = "editor";  // the toolkit's window: every id of it starts with this

std::string body_id(std::size_t i) { return std::string(kWindow) + "/dock/panel/" + shell_panels()[i].id; }

// The room the editor of one asset wants as a tab over the scene (logical pixels): in less, it opens maximized.
constexpr Vec2 kAssetRoom{600.0f, 440.0f};
// The Settings window turns its list of pages into a drop-down when it is narrow, so it stays in its place in much less.
constexpr Vec2 kSettingsRoom{420.0f, 300.0f};

// What each panel is for, in the order of shell_panels(): its group in the list of panels and the sentence over it.
struct PanelAbout {
    toolui::PanelGroup group;
    toolui::TextKey key;  // of the sentence
    const char* tip;
};
constexpr toolui::PanelGroup kAlways = toolui::PanelGroup::Always, kFile = toolui::PanelGroup::File,
                             kPublish = toolui::PanelGroup::Publish, kHelp = toolui::PanelGroup::Help;
#define FA_ABOUT(id, group, tip) {group, "editor.panelTip." id##_k, tip}
constexpr PanelAbout kAbout[kShellPanels] = {
    FA_ABOUT("viewport", kAlways, "The scene and the running game"),
    FA_ABOUT("hierarchy", kAlways, "The entities of the scene, as a tree"),
    FA_ABOUT("inspector", kAlways, "The components and fields of what is selected"),
    FA_ABOUT("console", kAlways, "What the game, the scripts and the editor say"),
    FA_ABOUT("project", kAlways,
             "The project's files: filter, search, drag onto the Inspector or the Viewport, open scenes"),
    FA_ABOUT("ai", kAlways, "Ask the AI to build or change the game"),
    FA_ABOUT("feedback", kHelp, "The documentation, and what the engine could not do"),
    FA_ABOUT(
        "profiler", kPublish,
        "Where the time of a frame goes: systems and scripts, threads, post-processing, GPU, memory and the network"),
    FA_ABOUT("animation", kFile,
             "The clips of the selected entity's Animator: dopesheet, curves, record mode, events and onion skin"),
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
    FA_ABOUT("graph", kFile,
             "Edit a material as a node graph (a *.material.json with a \"graph\"), with a live preview"),
    FA_ABOUT("settings", kHelp, "Every setting of the project, this computer and the editor, with a search"),
    FA_ABOUT("timeline", kFile,
             "The *.timeline.json of the selected entity's Timeline: tracks on one ruler, a playhead and Check"),
    FA_ABOUT("dialogue", kFile,
             "The *.dialogue files of the project as text, with their errors, nodes and list of issues"),
    FA_ABOUT("table", kFile,
             "A data table (*.table.json): one row per item, one typed column per field, CSV import and export"),
    FA_ABOUT("voxel", kFile,
             "Edit a voxel document (*.voxel.json): its palette, layers and frames, one slice of cells at a time"),
    FA_ABOUT("level", kFile, "Edit a greybox level document (*.level.json): brushes, groups and material slots"),
    FA_ABOUT("reports", kPublish, "What your play sessions and the AI's found, and the AI's reviews of the game"),
    FA_ABOUT("export", kPublish, "Package the game for Windows, macOS, Linux, Android, iOS or the web"),
    FA_ABOUT("devices", kPublish,
             "Run the game on a phone, an emulator or a simulator, and send it what you save while it runs"),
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
        {"feedback", "Help", "Help", "editor.panel.feedback"_k, Icon::Help, kCentre, 900, 640},
        {"profiler", "Performance", "Performance", "editor.panel.profiler"_k, Icon::Warning, kBottom, 640, 300},
        {"animation", "Animation", "Animation", "editor.panel.animation"_k, Icon::Step, kBottom, 980, 340},
        {"image", "Image", "Image", "editor.panel.image"_k, Icon::Image, kCentre, 720, 600},
        {"vector", "Vector", "Vector", "editor.panel.vector"_k, Icon::Link, kCentre, 900, 600},
        {"sound", "Sound", "Sound", "editor.panel.sound"_k, Icon::Sound, kCentre, 640, 600},
        {"music", "Music", "Music", "editor.panel.music"_k, Icon::Sound, kCentre, 720, 600},
        {"modeler", "Model", "Model", "editor.panel.modeler"_k, Icon::Model, kCentre, 720, 600},
        {"particle", "Particles", "Particles", "editor.panel.particle"_k, Icon::Image, kCentre, 520, 600},
        {"graph", "Graph", "Graph", "editor.panel.graph"_k, Icon::Script, kCentre, 720, 600},
        {"settings", "Settings", "Settings", "editor.panel.settings"_k, Icon::Settings, kCentre, 900, 640},
        {"timeline", "Timeline", "Timeline", "editor.panel.timeline"_k, Icon::Step, kBottom, 980, 420},
        {"dialogue", "Dialogue", "Dialogue", "editor.panel.dialogue"_k, Icon::Script, kBottom, 900, 460},
        {"table", "Table", "Table", "editor.panel.table"_k, Icon::Grid, kBottom, 900, 420},
        {"voxel", "Voxel", "Voxel", "editor.panel.voxel"_k, Icon::Model, kBeside, 640, 600},
        {"level", "Level", "Blockout", "editor.panel.level"_k, Icon::Scene, kBeside, 640, 600},
        {"reports", "Reports", "Reports", "editor.panel.reports"_k, Icon::Eye, kBottom, 720, 420},
        {"export", "Export", "Export", "editor.panel.export"_k, Icon::Export, kLower, 420, 520},
        {"devices", "Devices", "Devices", "editor.panel.devices"_k, Icon::Settings, kBottom, 560, 480},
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
    if (auto r = strings_.add("en", devices_panel_strings(), "tools/editor/src/devices_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", export_panel_strings(), "tools/editor/src/export_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", frame_strings(), "tools/editor/src/frame_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", image_strings(), "tools/editor/src/image_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", material_graph_strings(), "tools/editor/src/material_graph_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", model_panel_strings(), "tools/editor/src/modeler_strings.cpp"); !r)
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
    if (auto r = strings_.add("en", tool_section_strings(), "tools/editor/src/tool_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", level_section_strings(), "tools/editor/src/level_sections.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", postfx_strings(), "tools/editor/src/postfx_panel.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", level_gen_strings(), "tools/editor/src/level_gen_panel.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", cells_strings(), "tools/editor/src/cells_panel.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", world_map_strings(), "tools/editor/src/world_map_section.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", level_panel_strings(), "tools/editor/src/level_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", particle_panel_strings(), "tools/editor/src/particle_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", table_panel_strings(), "tools/editor/src/table_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", help_panel_strings(), "tools/editor/src/help_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", app_dialog_strings(), "tools/editor/src/app_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", timeline_panel_strings(), "tools/editor/src/timeline_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", dialogue_panel_strings(), "tools/editor/src/dialogue_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", settings_strings(), "tools/editor/src/settings_catalog.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", perf_strings(), "tools/editor/src/perf_strings.cpp"); !r)
        FA_WARN("editor", "{}", r.error().to_string());
    if (auto r = strings_.add("en", reports_strings(), "tools/editor/src/reports_strings.cpp"); !r)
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
                // A panel the saved layout has keeps the place it was left in: only one that opens now asks for room.
                const bool kept = dock.contains(id);
                dock.open(panels_, id);
                if (!kept && shell_panels()[i].place == DockPlace::Centre)
                    wants_[i] = std::string_view(id) == "settings" ? kSettingsRoom : kAssetRoom;
            } else
                dock.close(panels_, id, {}, true);
        } else {
            flag = dock.contains(id);
        }
        synced_[i] = flag;
    }
}

void Shell::begin(int width, int height, float scale, float top, const std::function<void(toolui::Ui&)>& declareBar) {
    frame_ = toolui::DrawSize{width, height, scale > 0.0f ? scale : 1.0f};
    stage_ = false;
    alone_ = kShellPanels;
    ui_.begin(frame_, theme_);
    if (top > 0.0f) {
        toolui::NodeDesc bar;
        bar.kind = "menubar";
        bar.layout.direction = toolui::Direction::Row;
        bar.layout.align = toolui::Align::Center;
        bar.layout.gap = toolui::Space::X2;
        bar.layout.paddingX = toolui::Space::X4;
        bar.layout.height = top;
        bar.layout.shrink = 0.0f;
        bar.input.group = toolui::FocusGroup::Horizontal;  // the arrows go from a menu to the next
        ui_.open("menubar", bar);
        if (declareBar) declareBar(ui_);
        ui_.close();
    }
}

void Shell::declare_dock() {
    toolui::DockProps props;
    props.layout.grow = 1.0f;
    props.unsaved = unsavedTab_;
    props.body = [this](const toolui::PanelTab& tab) {
        const std::size_t i = shell_panel_index(tab.panel);
        if (i >= kShellPanels) {
            const auto found = runTimeBodies_.find(tab.panel);
            const auto ofFile = fileBodies_.find(tab.panel);
            if (found == runTimeBodies_.end() && ofFile == fileBodies_.end()) return;
            toolui::NodeDesc area;
            area.name = toolui::Text::literal(ofFile != fileBodies_.end() ? tab.file : found->first);
            area.kind = "panelBody";
            area.layout.grow = 1.0f;
            area.layout.minWidth = area.layout.minHeight = 0.0f;
            area.input.keepsKeyboard = true;
            ui_.open("area", area);
            if (ofFile != fileBodies_.end())
                ofFile->second(tab.file);
            else
                found->second();
            ui_.close();
            return;
        }
        if (i == 0 && viewHeader_) viewHeader_();
        toolui::NodeDesc area;
        area.name = toolui::Text(shell_panels()[i].key);
        area.layout.grow = 1.0f;
        if (toolkitBodies_[i]) {
            area.kind = "panelBody";
            area.layout.minWidth = area.layout.minHeight = 0.0f;
            area.input.keepsKeyboard = bodyKeepsKeys_[i];
            if (sized_[i].x > 0.0f) {  // test_size()
                area.layout.maxWidth = sized_[i].x;
                area.layout.maxHeight = sized_[i].y;
                area.layout.alignSelf = toolui::Align::Start;
            }
            ui_.open("area", area);
            toolkitBodies_[i]();
        } else {
            area.kind = "panelArea";
            if (i == 0) area.role = toolui::Role::Canvas;  // what lies in the scene is listed under it (editor.ui.list)
            area.input.foreign = true;
            area.input.focus = true;
            if (i == 0) area.canvas = sceneCanvas_;
            ui_.open("area", area);
            if (i == 0 && sceneBuild_) sceneBuild_(ui_, areaIds_[0]);
        }
        ui_.close();
    };
    const toolui::DockResult r = toolui::dock(ui_, "dock", layout(), panels_, props);
    if (r.refused) {
        refusedClose_ = r.refused;
        ui_.invalidate();  // the question is declared after the dock
    }
    if (!r.focusedPanel.empty()) {
        if (fileBodies_.contains(r.focusedPanel))
            focusedFile_ = toolui::PanelTab{r.focusedPanel, r.focusedFile};
        else
            focusedFile_.reset();
    } else if (focusedFile_ && !r.pressedPanel.empty() &&
               (r.pressedPanel != focusedFile_->panel || r.pressedFile != focusedFile_->file)) {
        focusedFile_.reset();  // a press in another panel that took no keyboard: what had it may only have let go
    }
    if (focusedFile_ && !layout().contains(focusedFile_->panel, focusedFile_->file)) focusedFile_.reset();
    if (r.focusedPanel != dockFocus_) {
        dockFocus_ = r.focusedPanel;
        // A tab picked in the dock takes the keyboard to its panel. The view's own header (the buttons over the scene)
        // keeps it.
        const std::size_t i = shell_panel_index(dockFocus_);
        if (i < kShellPanels && toolkitBodies_[i]) {
            keysFor_ = i;
            ui_.invalidate();
        } else if (i == 0 && !ui_.focus().starts_with(bodyIds_[0] + "/")) {
            keysToView_ = true;
        }
    }
}

void Shell::set_panel_body(std::string_view id, std::function<void()> body, bool keepsKeyboard) {
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels) return;
    toolkitBodies_[i] = std::move(body);
    bodyKeepsKeys_[i] = keepsKeyboard;
}

void Shell::set_run_time_panel(toolui::PanelDef def, std::function<void()> body) {
    const std::string id = def.id;
    if (shell_panel_index(id) < kShellPanels) return;
    if (const Result<void> set = panels_.set(std::move(def)); !set) return;
    runTimeBodies_[id] = std::move(body);
}

void Shell::drop_run_time_panel(std::string_view id) {
    const bool there = runTimeBodies_.contains(id) || fileBodies_.contains(id);
    if (!there || layout().contains(id)) return;
    if (const auto found = runTimeBodies_.find(id); found != runTimeBodies_.end()) runTimeBodies_.erase(found);
    if (const auto found = fileBodies_.find(id); found != fileBodies_.end()) fileBodies_.erase(found);
    panels_.remove(id);
}

void Shell::set_file_panel(toolui::PanelDef def, std::function<void(const std::string&)> body) {
    const std::string id = def.id;
    if (shell_panel_index(id) < kShellPanels) return;
    if (const Result<void> set = panels_.set(std::move(def)); !set) return;
    fileBodies_[id] = std::move(body);
}

void Shell::open_file_panel(std::string_view id, const std::string& file) {
    layout().open(panels_, id, file);
    layout().activate(id, file);
    ui_.invalidate();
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
    area.canvas = sceneCanvas_;
    ui_.open("stage", area);
    ui_.close();
}

const toolui::Node* Shell::scene_node() const {
    const toolui::Node* node = ui_.find(stage_ ? std::string_view(kStage) : std::string_view(areaIds_[0]));
    return node && node->shown ? node : nullptr;
}

void Shell::declare_alone(std::string_view id, const std::function<void()>& header) {
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels || !toolkitBodies_[i]) return;
    alone_ = i;
    toolui::NodeDesc page;
    page.decor.skin = toolui::Skin::Panel;
    page.layout.direction = toolui::Direction::Column;
    page.layout.grow = 1.0f;
    page.layout.minHeight = 0.0f;
    ui_.open("alone", page);
    if (header) header();
    toolui::NodeDesc area;
    area.kind = "panelBody";
    area.name = toolui::Text(shell_panels()[i].key);
    area.layout.grow = 1.0f;
    area.layout.minWidth = area.layout.minHeight = 0.0f;
    area.input.keepsKeyboard = bodyKeepsKeys_[i];
    aloneArea_ = ui_.child_id("area");
    ui_.open("area", area);
    toolkitBodies_[i]();
    ui_.close();
    ui_.close();
}

void Shell::end(std::span<bool* const> flags) {
    ui_.end();
    if (!reveal_.empty()) {
        ui_.scroll_into_view(reveal_);
        reveal_.clear();
    }
    if (keysToView_) {
        const std::string id = stage_ ? std::string(kStage) : areaIds_[0];  // the node that is the game's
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
        if (alone_ < kShellPanels) {
            if (i == alone_) body = ui_.find(aloneArea_);
        } else if (stage_) {
            if (i == 0) body = ui_.find(kStage);
        } else if (layout().contains(shell_panels()[i].id)) {
            body = ui_.find(areaIds_[i]);
        }
        at.front = body != nullptr && body->shown;
        if (!at.front) continue;
        at.pos = {body->rect.x / scale, body->rect.y / scale};
        at.size = {std::max(1.0f, body->rect.w / scale), std::max(1.0f, body->rect.h / scale)};
    }
    for (std::size_t i = 1; i < kShellPanels; ++i) {
        if (!placed_[i].front || (wants_[i].x <= 0 && wants_[i].y <= 0)) continue;
        if (placed_[i].size.x < wants_[i].x || placed_[i].size.y < wants_[i].y) {
            layout().maximize(shell_panels()[i].id);
            ui_.invalidate();
            placed_[i].front = false;  // draws nothing yet: what it fits to its size sees the whole room
        }
        wants_[i] = {};
    }
    // What the dock changed while it was declared (a tab closed) reaches the flags before the panels draw. A flag a
    // button of the host switched while declaring stays as it is: the next sync() takes it to the dock.
    for (std::size_t i = 1; i < kShellPanels && i < flags.size(); ++i) {
        if (*flags[i] == synced_[i]) {
            *flags[i] = layout().contains(shell_panels()[i].id);
            synced_[i] = *flags[i];
        }
        if (!*flags[i]) sized_[i] = wants_[i] = {};
    }
}

bool Shell::show_window(std::string_view window) {
    const std::size_t i = shell_window_index(window);
    if (i >= kShellPanels) return false;
    if (!layout().contains(shell_panels()[i].id)) return false;  // showing is not opening
    layout().activate(shell_panels()[i].id);
    ui_.invalidate();
    return true;
}

void Shell::test_size(std::string_view id, Vec2 size) {
    const std::size_t i = shell_panel_index(id);
    if (i < kShellPanels) sized_[i] = size;
}

void Shell::enlarge(std::string_view id, float minHeight) {
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels) return;
    wants_[i] = {wants_[i].x, minHeight};  // end() looks once the panel has a place: it may be opening now
    ui_.invalidate();
}

bool Shell::shown(std::string_view id) const { return panel_rect(id).has_value(); }

std::optional<Rect> Shell::panel_rect(std::string_view id) const {
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels) {
        const toolui::Node* body = nullptr;
        if (runTimeBodies_.contains(id)) {
            body = ui_.find(std::string(kWindow) + "/dock/panel/" + std::string(id) + "/area");
        } else if (fileBodies_.contains(id)) {
            // A panel of files has one body per file, "<id>@<file's key>": the first that is in sight.
            const std::string start = std::string(kWindow) + "/dock/panel/" + std::string(id) + "@";
            for (const toolui::Node& node : ui_.nodes())
                if (node.shown && node.id.starts_with(start) && node.id.ends_with("/area") &&
                    node.id.find('/', start.size()) == node.id.size() - 5) {
                    body = &node;
                    break;
                }
        }
        if (!body || !body->shown) return std::nullopt;
        const float s = frame_.scale;
        return Rect{body->rect.x / s, body->rect.y / s, body->rect.w / s, body->rect.h / s};
    }
    if (!placed_[i].front) return std::nullopt;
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
