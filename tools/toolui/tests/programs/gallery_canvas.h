// The page of the gallery with what is built on the canvas: a node graph, a timeline and a curve editor.
#pragma once

#include "fa/toolui/tree.h"

namespace toolui_gallery {

constexpr int kCanvasWidth = 1040;  // logical
constexpr int kCanvasHeight = 964;

// Declares the page; the Ui's window must be called "canvas". The pictures settle by the third build.
void canvas_page(fa::toolui::Ui& ui);

}  // namespace toolui_gallery
