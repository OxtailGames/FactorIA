// The editor's "Viewport view" (View button > Viewport view): which of the renderer's debug views (Renderer::set_debug_view: depth, normals,
// overdraw, shading cost, texel density...) the editor's viewport draws. Plain logic over the renderer's list (debug_view_infos): no
// window, no Editor, so tests call it directly.
//
// The view belongs to the viewport, not to the game: ViewportViewScope sets it only around the frame the editor draws for its own
// viewport and puts back what the renderer had. A capture (the toolbar's Screenshot, game.screenshot, render.inspect, a thumbnail)
// draws the frame again outside that scope, so it is the lit picture; render.debug_view, which sets the renderer's own view, is the
// one that reaches captures.
#pragma once

#include <string>

#include "fa/render/renderer.h"

namespace fa::editor {

// The view the viewport draws: the chosen one while the scene is being edited, the lit picture (None) while the game plays or is
// paused (the game's own picture is what Play is for). Choosing is kept: Stop applies it again.
DebugView viewport_view_effective(DebugView chosen, bool editing);

// The label in the viewport's corner: "View: Overdraw", plus the precision note when the counting views run on the RGBA8 fallback
// (DebugViewPrecision). Empty for None.
std::string viewport_view_label(DebugView shown, const DebugViewPrecision& precision);

// What the Viewport view menu item says it does, for its tooltip (one place for the menu and the docs).
const char* viewport_view_menu_tip();

// Sets `view` on the renderer for the scope and puts the previous one back. A None view, no renderer or an uninitialised one touches
// nothing (so a view an AI set with render.debug_view stays as it was). Main thread, like Renderer::set_debug_view.
class ViewportViewScope {
public:
    ViewportViewScope(Renderer* renderer, DebugView view);
    ~ViewportViewScope();
    ViewportViewScope(const ViewportViewScope&) = delete;
    ViewportViewScope& operator=(const ViewportViewScope&) = delete;

private:
    Renderer* renderer_ = nullptr;  // null: nothing was changed
    DebugView previous_ = DebugView::None;
};

}  // namespace fa::editor
