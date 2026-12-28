// The Animation panel inside the editor: the switch between its three kinds, what runs once a frame, the room the node
// graph (still drawn with ImGui) takes, and the names the autotest and the registry know its controls by.
#include "anim3d_view.h"
#include "anim_clips_panel.h"
#include "anim_graph_ui.h"
#include "editor_internal.h"
#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/basic.h"

namespace fa::editor {

using toolui::operator""_k;

AnimClipsPanel& Editor::anim_clips() {
    if (!animClips_) animClips_ = std::make_shared<AnimClipsPanel>(*this);
    return *animClips_;
}

Anim3DView& Editor::anim_view3d() {
    if (!anim3dView_) anim3dView_ = std::make_shared<Anim3DView>(*this);
    return *anim3dView_;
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

    animImGui_ = graph.shown;
    if (animImGui_) {
        // The graph draws with ImGui, in the room below the switch.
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
    const bool away = keys && !ui.focus().starts_with(ui.child_id(""));
    if (u.mode3d) {
        Anim3DView& view = anim_view3d();
        if (away) view.focus();
        view.declare(ui);
    } else {
        if (away) panel.focus();
        panel.declare(ui);
    }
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
    anim3d_prepare_window();  // the first time the 3D mode shows, the panel leaves its dock and grows
    const bool shown = showAnimation_ && shell_ && shell_->shown("animation") && !anim_graph_panel().shown;
    if (anim3dView_ && (!shown || !anim3d_.mode3d)) anim3dView_->cancel();
    if (!shown) return;
    if (anim3d_.mode3d) {
        if (anim3dView_) anim3dView_->update(time_);
    } else if (animClips_) {
        animClips_->update(time_);
    }
}

void Editor::draw_animation_bridge() {
    AnimGraphPanel& graph = anim_graph_panel();
    // Something but the switch changed the kind (a file opened): the toolkit declares the panel again.
    if (graph.shown != animImGui_) {
        shell_->ui().invalidate();
        wake_in(0.0, "anim mode");
    }
    if (!graph.shown) return;
    graph.prepare_window();
    if (begin_panel("animation", "Animation")) graph.draw();
    ImGui::End();
}

// The named widgets of a view, and the rows of its drop downs while their lists are open. `plainKeys`: the keys of
// the options are names; else they are file paths, escaped to fit in an id.
void Editor::track_anim_nodes(const std::vector<std::pair<std::string, std::string>>& nodes,
                              const std::vector<std::pair<std::string, std::string>>& lists, bool plainKeys) {
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, node] : nodes)
        if (ui.find(node)) at_track_node(name, node);
    for (const auto& [prefix, list] : lists) {
        const toolui::Node* rows = ui.find(list + ".list/rows");  // drop_down's list
        if (!rows) continue;
        std::vector<std::pair<std::string, std::string>> found;
        for (toolui::NodeIndex i = rows->firstChild; i != toolui::kNoNode; i = ui.nodes()[i].nextSibling) {
            const std::string_view id = ui.nodes()[i].id;
            const std::size_t at = id.rfind("/o:");
            if (at == std::string_view::npos) continue;
            std::string key(id.substr(at + 3));
            if (!plainKeys) {
                for (std::size_t p = key.find("%2F"); p != std::string::npos; p = key.find("%2F", p + 1))
                    key.replace(p, 3, "/");
                for (std::size_t p = key.find("%25"); p != std::string::npos; p = key.find("%25", p + 1))
                    key.replace(p, 3, "%");
            }
            found.emplace_back(prefix + key, id);
        }
        for (const auto& [name, node] : found) at_track_node(name, node);
    }
}

void Editor::track_animation() {
    if (!at_recording() || !shell_ || !showAnimation_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, choice] :
         {std::pair<const char*, const char*>{"a3:mode2d", "/2d"}, {"a3:mode3d", "/3d"}, {"a3:modegraph", "/graph"}})
        if (ui.find(animModesId_ + choice)) at_track_node(name, animModesId_ + choice);
    if (animImGui_) return;
    AnimSheet* shown = nullptr;  // the key sheet of the view, when it is on screen
    if (anim3d_.mode3d) {
        if (!anim3dView_) return;
        Anim3DView& view = *anim3dView_;
        track_anim_nodes(view.nodes(), view.lists(), false);
        for (const auto& [name, node] : view.bone_rows())
            if (ui.find(node)) at_track_node(name, node);
        // A bone far down the list has no row yet: the list scrolls to it, and it is recorded at the next frame.
        if (atScrollTo_.starts_with("a3:bone:") && !view.bone_list().empty() &&
            std::none_of(view.bone_rows().begin(), view.bone_rows().end(),
                         [this](const auto& row) { return row.first == atScrollTo_; })) {
            ui.reveal(view.bone_list(), "b:" + toolui::menus::escaped_key(atScrollTo_.substr(8)));
            ui.invalidate();
        }
        for (const Anim3DView::Mark& m : view.marks()) at_track_rect(m.name, m.px, m.node);
        if (view.sheet_shown()) shown = &view.sheet();
    } else {
        if (!animClips_) return;
        AnimClipsPanel& panel = *animClips_;
        track_anim_nodes(panel.nodes(), panel.lists(), true);
        if (!panel.menu().empty()) at_track_menu(panel.menu());
        if (panel.sheet_shown()) shown = &panel.sheet();
    }
    if (!shown) return;
    // What the sheet draws has no node of its own.
    AnimSheet& sheet = *shown;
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
