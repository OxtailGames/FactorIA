// The page of the gallery with the editor of several lines and the text area.
#pragma once

#include "fa/toolui/tree.h"

namespace toolui_gallery {

constexpr int kTextWidth = 1176;  // logical
constexpr int kTextHeight = 760;

// Declares the page; the Ui's window must be called "text".
void text_page(fa::toolui::Ui& ui);
// Builds the page until it shows what it should: the find bar of one editor open on a word, the keyboard in the other.
void text_page_states(fa::toolui::Ui& ui, const fa::toolui::Theme& theme, int width, int height, float scale);

}  // namespace toolui_gallery
