#include "viewport_view.h"

namespace fa::editor {

DebugView viewport_view_effective(DebugView chosen, bool editing) { return editing ? chosen : DebugView::None; }

std::string viewport_view_label(DebugView shown, const DebugViewPrecision& precision) {
    if (shown == DebugView::None) return {};
    std::string label = "View: ";
    for (const DebugViewInfo& i : debug_view_infos())
        if (i.view == shown) label += i.label;
    if (!precision.floatCounts &&
        (shown == DebugView::Overdraw || shown == DebugView::Cost || shown == DebugView::UvDensity)) {
        label += shown == DebugView::UvDensity
                     ? " (RGBA8 fallback: stops at 8 texels per pixel)"
                     : " (RGBA8 fallback: counts stop at " + std::to_string(precision.countCap) + ")";
    }
    return label;
}

const char* viewport_view_menu_tip() {
    return "Draws the viewport with one of the renderer's debug views instead of the lit picture: depth, normals, "
           "overdraw, "
           "shading cost, texel density and the others render.debug_view lists. Only the editor's viewport while you "
           "edit: "
           "Play shows the game as it is, a screenshot, a thumbnail or an export is the lit picture, and the choice "
           "comes back "
           "on Stop. An AI that wants the view in a screenshot sets render.debug_view itself. Some views need a 3D "
           "camera "
           "that draws opaque meshes and otherwise show the game";
}

ViewportViewScope::ViewportViewScope(Renderer* renderer, DebugView view) {
    if (!renderer || !renderer->initialized() || view == DebugView::None) return;
    renderer_ = renderer;
    previous_ = renderer->debug_view();
    renderer->set_debug_view(view);
}

ViewportViewScope::~ViewportViewScope() {
    if (renderer_) renderer_->set_debug_view(previous_);
}

}  // namespace fa::editor
