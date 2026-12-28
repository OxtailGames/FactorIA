// The Animation panel inside the editor: the switch between its three kinds, what runs once a frame, the room the views
// that still draw with ImGui take, and the names the autotest and the registry know its controls by.
#include "anim_clips_panel.h"
#include "anim_graph_ui.h"
#include "editor_internal.h"
#include "fa/toolui/widgets/basic.h"

namespace fa::editor {

using toolui::operator""_k;

AnimClipsPanel& Editor::anim_clips() {
    if (!animClips_) animClips_ = std::make_shared<AnimClipsPanel>(*this);
    return *animClips_;
}

void Editor::declare_animation_panel() {
    if (!engine_) return;
    toolui::Ui& ui = shell_->ui();
    AnimClipsPanel& panel = anim_clips();
    AnimGraphPanel& graph = anim_graph_panel();
    Anim3DUi& u = anim3d_;
    const bool keys = shell_->take_keys("animation");

    toolui::ChoiceProps mode;
    mode.name = "editor.anim.mode"_k;
    mode.choices = {{"2d", "editor.anim.mode2d"_k, {}, true, {}, "editor.anim.mode2dTip"_k},
                    {"3d", "editor.anim.mode3d"_k, {}, true, {}, "editor.anim.mode3dTip"_k},
                    {"graph", "editor.anim.graph"_k, {}, true, {}, "editor.anim.graphTip"_k}};
    mode.value = graph.shown ? "graph" : u.mode3d ? "3d" : "2d";
    mode.layout.alignSelf = toolui::Align::Start;
    mode.layout.shrink = 0.0f;
    mode.reportsEdits = false;
    animModesId_ = ui.child_id("mode");
    const auto picked = toolui::segmented(ui, "mode", mode);
    if (picked.changed) {
        if (picked.value == "graph") {
            graph.shown = graph.floatNext = true;
        } else {
            const bool three = picked.value == "3d";
            if (three && !u.mode3d) u.floatNext = true;
            u.mode3d = three;
            graph.shown = false;
        }
        ui.invalidate();
    }

    animImGui_ = graph.shown || u.mode3d;
    if (animImGui_) {
        // These two views draw with ImGui, in the room below the switch.
        toolui::NodeDesc room;
        room.kind = "panelArea";
        room.name = "editor.anim.mode"_k;
        room.layout.grow = 1.0f;
        room.input.foreign = true;
        room.input.focus = true;
        const std::string id = ui.child_id("views");
        ui.open("views", room);
        ui.close();
        shell_->set_panel_room("animation", id);
        if (keys && !ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopup)) ImGui::SetWindowFocus("Animation");
        return;
    }
    shell_->set_panel_room("animation", {});
    if (keys && !ui.focus().starts_with(ui.child_id(""))) panel.focus();
    panel.declare(ui);
}

void Editor::anim_show_autorig() {
    anim3d_.mode3d = false;
    anim_graph_panel().shown = false;
    showAnimation_ = true;
    open_panel("animation");
    anim_clips().show_rig();
    wake_in(0.0, "anim autorig");
}

// Once a frame.
void Editor::update_animation_panel() {
    if (!animClips_) return;
    if (!showAnimation_ || !shell_ || !shell_->shown("animation") || anim3d_.mode3d || anim_graph_panel().shown) return;
    animClips_->update(time_);
}

void Editor::draw_animation_bridge() {
    AnimGraphPanel& graph = anim_graph_panel();
    const bool imgui = graph.shown || anim3d_.mode3d;
    // Something but the switch changed the kind (a file opened): the toolkit declares the panel again.
    if (imgui != animImGui_) {
        shell_->ui().invalidate();
        wake_in(0.0, "anim mode");
    }
    if (!imgui) return;
    anim3d_prepare_window();
    graph.prepare_window();
    if (!begin_panel("animation", "Animation")) {
        ImGui::End();
        return;
    }
    if (graph.shown) {
        graph.draw();
    } else {
        draw_motion_debug_section(true);  // the selected entity's MotionMatcher, when it has one
        draw_animation_panel_3d();
    }
    ImGui::End();
}

void Editor::track_animation() {
    if (!at_recording() || !shell_ || !showAnimation_ || shell_->stage() || !animClips_) return;
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, choice] : {std::pair<const char*, const char*>{"a3:mode2d", "/2d"},
                                       {"a3:mode3d", "/3d"},
                                       {"a3:modegraph", "/graph"}})
        if (ui.find(animModesId_ + choice)) at_track_node(name, animModesId_ + choice);
    if (animImGui_) return;
    AnimClipsPanel& panel = *animClips_;
    for (const auto& [name, node] : panel.nodes())
        if (ui.find(node)) at_track_node(name, node);
    for (const auto& [prefix, list] : panel.lists()) {
        const toolui::Node* rows = ui.find(list + ".list/rows");  // drop_down's list
        if (!rows) continue;
        std::vector<std::pair<std::string, std::string>> found;
        for (toolui::NodeIndex i = rows->firstChild; i != toolui::kNoNode; i = ui.nodes()[i].nextSibling) {
            const std::string_view id = ui.nodes()[i].id;
            const std::size_t at = id.rfind("/o:");
            if (at != std::string_view::npos) found.emplace_back(prefix + std::string(id.substr(at + 3)), id);
        }
        for (const auto& [name, node] : found) at_track_node(name, node);
    }
    if (!panel.menu().empty()) at_track_menu(panel.menu());
    if (!panel.sheet_shown()) return;
    // What the sheet draws has no node of its own.
    AnimSheet& sheet = panel.sheet();
    const std::string node = sheet.node_id();
    std::vector<std::string> names = sheet.visible_names(500);
    if (!atScrollTo_.empty()) names.push_back(atScrollTo_);
    for (const std::string& name : names) {
        const bool wanted = name == atScrollTo_ || agent_wants_scroll(name);
        if (const auto rect = sheet.rect_of(name, wanted)) {
            at_track_rect(name, *rect, node);
        } else if (wanted) {
            ui.invalidate();  // the sheet scrolled to it, when it has it: recorded at the next frame
        }
    }
}

}  // namespace fa::editor
