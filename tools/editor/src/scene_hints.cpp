// What the toolkit opens over the scene: the hint of what is under the pointer and the menu of the right button
// (Play from here). Both are declared with the toolbar over the scene, so agents and the keyboard reach them.
#include <cstdio>
#include <string>
#include <utility>

#include "editor_internal.h"
#include "project_windows.h"
#include "fa/toolui/widgets/menus.h"
#include "shell.h"

namespace fa::editor {

using toolui::operator""_k;

// The hint appears once the pointer has rested, then follows it, as the toolkit's tooltips do. `sceneTipSays_` is what
// the tools asked for in this frame.
void Editor::update_scene_tooltip() {
    SceneTip& tip = sceneTip_;
    const Vec2 at = sceneInput_.mouse;
    const double now = clock_now();
    const bool moved = at.x != tip.at.x || at.y != tip.at.y;
    const bool other = sceneTipSays_ != tip.text;
    bool changed = false;
    if (other) {
        changed = tip.shown;
        tip.shown = false;
        tip.text = sceneTipSays_;
        tip.since = now;
    } else if (moved && !tip.shown) {
        tip.since = now;
    } else if (moved) {
        changed = true;
    }
    tip.at = at;
    if (!tip.text.empty() && !tip.shown) {
        if (now - tip.since >= toolui::kTooltipDelay)
            tip.shown = changed = true;
        else
            wake_in(toolui::kTooltipDelay - (now - tip.since) + 0.001, "scene tooltip");
    }
    if (changed && shell_) {
        shell_->ui().invalidate();
        wake_in(0.0, "scene tooltip");
    }
}

void Editor::declare_scene_popups() {
    toolui::Ui& ui = shell_->ui();
    const float scale = dpi_ > 0.0f ? dpi_ : 1.0f;

    const auto say = [&ui](toolui::TextKey key) { return std::string(ui.strings().resolve(key)); };
    PlayHere& here = playHere_;
    // The surface is of the scene it was looked for in.
    if (here.open && (!engine_ || play_ != PlayState::Edit || here.scene != world().scene_generation()))
        here.open = false;
    if (here.open) {
        toolui::PopupMenuProps menu;
        menu.name = "editor.view.sceneMenu"_k;
        menu.keyboard = here.keyboard;
        menu.where.rect = here.at;
        toolui::menus::Item play;
        play.key = "playFromHere";
        play.label = say("editor.view.playHere"_k);
        play.atName = "menu:play-from-here";
        play.tooltip = say("editor.view.playHereTip"_k);
        play.enabled = here.hasSurface;
        if (!here.hasSurface) play.reason = say("editor.view.noSurface"_k);
        play.action = [this] { play_from(playHere_.point, playHere_.yaw); };
        menu.items.push_back(std::move(play));
        toolui::menus::Item where;
        where.key = "surface";
        where.enabled = false;
        if (here.hasSurface) {
            char text[96];
            std::snprintf(text, sizeof text, "%.2f, %.2f, %.2f", double(here.point.x), double(here.point.y),
                          double(here.point.z));
            where.label = text;
            where.reason = say("editor.view.surfaceTip"_k);
        } else {
            where.label = say("editor.view.noSurface"_k);
        }
        menu.items.push_back(std::move(where));
        if (projectWindows_) {  // the project's own (tools/actions)
            std::vector<toolui::menus::Item> own = projectWindows_->action_items("scene", {selection_.ids(), {}});
            if (!own.empty()) menu.items.push_back(toolui::menus::separator());
            std::move(own.begin(), own.end(), std::back_inserter(menu.items));
        }
        sceneMenuItems_ = menu.items;  // the autotest's handles (track_view_header)
        if (toolui::popup_menu(ui, "sceneMenu", menu).closed) {
            here.open = false;
            ui.invalidate();
        }
    }

    const SceneTip& tip = sceneTip_;
    if (!tip.shown || tip.text.empty() || here.open || vpImageFrame_ + 1 < uiFrame_) return;
    toolui::Overlay where;
    where.rect = Rect{tip.at.x * scale, tip.at.y * scale, 1.0f, 18.0f * scale};  // under the pointer's arrow
    where.offset = toolui::Space::X4;
    toolui::NodeDesc panel;
    panel.kind = "tooltip";
    panel.role = toolui::Role::Tooltip;
    panel.overlay = where;
    panel.input.passThrough = true;
    panel.layout.paddingX = toolui::Space::X8;
    panel.layout.paddingY = toolui::Space::X6;
    panel.layout.maxWidth = ui.theme().size(toolui::Size::Field) * 4.0f;
    panel.decor.skin = toolui::Skin::Popup;
    ui.open("sceneTip", panel);
    toolui::NodeDesc line;
    line.kind = "text";
    line.role = toolui::Role::Text;
    line.text = toolui::literal_text(tip.text);
    line.look.wrap = true;
    line.decor.ink = toolui::ColorRole::Text;
    ui.leaf("text", line);
    ui.close();
}

}  // namespace fa::editor
