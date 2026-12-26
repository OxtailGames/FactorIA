// What the colour picker, the gradient editor and the plots share: pictures made again only when what they show is
// another thing, and a pad that is dragged, pressed and stepped with the keys.
#pragma once

#include <array>
#include <cstddef>
#include <memory>
#include <string>
#include <utility>

#include "fa/scene/curve.h"
#include "fa/toolui/canvas.h"
#include "widgets/widget.h"

namespace fa::toolui::widget {

// What a picture was made for: the node's size, the scale, the theme and what the widget says.
using PictureKey = std::array<float, 16>;

struct Picture {
    std::shared_ptr<const Canvas> canvas;
    PictureKey made{};
};

// The picture of the node `id` (kept under `id` + "/~picture"): `paint(canvas, width, height)` runs when the size, the
// theme or a number of `what` is another one; else it is the one of the last time and nothing is allocated.
template <class Paint>
std::shared_ptr<const Canvas> picture(Ui& ui, const std::string& id, const std::array<float, 8>& what, Paint&& paint) {
    const Rect rect = ui.last_rect(id);
    const Color ink = ui.theme().color(ColorRole::Text), well = ui.theme().color(ColorRole::Sunken);
    PictureKey key{};
    key = {rect.w, rect.h, ui.scale(), ink.r, well.r, well.g, well.b, ink.b};
    for (std::size_t i = 0; i < what.size(); ++i) key[8 + i] = what[i];
    Picture& kept = ui.state<Picture>(id + "/~picture");
    if (!kept.canvas || kept.made != key) {
        auto made = std::make_shared<Canvas>();
        made->width = rect.w;
        made->height = rect.h;
        if (rect.w > 0.0f && rect.h > 0.0f) paint(*made, rect.w, rect.h);
        kept.canvas = std::move(made);
        kept.made = key;
    }
    return kept.canvas;
}

// A colour of the host with no NaN and no infinity (0 in their place): with one, no value ever equals itself.
Color finite_color(const Color& color);
// A colour in a form the engine reads back as it was: [r, g, b, a], or {"r": ..} when a channel is over 1 (the engine takes
// an array with one as 0 to 255).
Json color_json(const Color& color);
Json gradient_json(const Gradient& gradient);
// A colour in any form of the engine: color_json's, 0 to 255, hex or a name.
bool color_of(const Json& value, Color& out);
// The colour as a host that keeps 8 bits a channel gives it back.
Color in_bytes(const Color& color);
// Puts a colour somebody chose among the last used ones.
void remember_color(Ui& ui, const Color& color);

// The ring that marks a position on a ramp: light inside dark, so it shows on any colour.
void knob(Canvas& canvas, const Theme& theme, Vec2 centre, float radius, Color fill);
// Checkers behind `rect`, of the theme's colours for them.
void checkers(Canvas& canvas, const Theme& theme, float scale, const Rect& rect);

struct PadMove {
    bool moved = false;      // `at` is another place
    bool cancelled = false;  // a drag was given up: `at` is where it was
    bool ended = false;      // a drag or a press ended
};
// What the input of the pad `id` does to `at` (0 to 1 both ways, from the top left): a press goes there, a drag
// follows, the arrows step by `step` (Shift: a tenth), Home and End go to the ends. `flat`: it has one dimension.
PadMove pad_input(Ui& ui, const std::string& id, Vec2& at, bool flat, float step);
// The node of a pad: dragged, pressed and keyboard.
NodeDesc pad_desc(const Text& name, float height);

}  // namespace fa::toolui::widget
