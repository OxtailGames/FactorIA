// The page of the gallery with the views of many rows: a list, a tree, a table and a grid, a rename and a drag.
#pragma once

#include <cstdint>

#include "fa/toolui/tree.h"

namespace toolui_gallery {

constexpr int kViewsWidth = 1040;  // logical
constexpr int kViewsHeight = 640;

// Declares the page; the Ui's window must be called "views". `picture` is the view of a texture some tiles show.
void views_page(fa::toolui::Ui& ui, std::uint32_t picture);
// After the first build: starts the rename and the drag, so that the next builds show them.
void views_act(fa::toolui::Ui& ui);

}  // namespace toolui_gallery
