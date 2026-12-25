// Draws the nodes a Ui left (flags, rect, clip, layer, order, text and Decor) into a DrawList. No GPU: the caller
// uploads and draws the frame.
//
//   icons.begin_frame();
//   glyphs.begin_frame();
//   list.begin(size, icons.white());
//   paint(ui, list, icons, glyphs, scratch);
//   icons.flush(painter);
//   glyphs.flush(painter);
//   list.resolve_pages([&](int page) { return glyphs.view(page); });  // pages made by this flush
//   painter.upload(list.frame());
#pragma once

#include <vector>

#include "fa/render/glyph_atlas.h"
#include "fa/toolui/draw_list.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

// Content goes to Layer::Content, overlays to Layer::Overlay. Nothing is drawn behind the window: clear it with the
// theme's Surface first. `scratch` is only working memory, kept by the caller so a frame allocates nothing.
void paint(const Ui& ui, DrawList& list, IconAtlas& icons, render::UiGlyphAtlas& glyphs,
           std::vector<render::UiGlyphQuad>& scratch);

}  // namespace fa::toolui
