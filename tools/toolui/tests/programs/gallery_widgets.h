// The page of the gallery with every widget in every state.
#pragma once

#include "fa/toolui/tree.h"

namespace toolui_gallery {

constexpr int kWidgetsWidth = 1176;  // logical
constexpr int kWidgetsHeight = 900;

// Declares the page; the Ui's window must be called "widgets".
void widgets_page(fa::toolui::Ui& ui);
// The id of the field that is given the keyboard after the first build, so that its caret and selection show.
constexpr const char* kTypedIn = "widgets/grid/field/focused/w";

}  // namespace toolui_gallery
