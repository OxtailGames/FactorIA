// Private helpers shared by layout.cpp and ui.cpp.
#pragma once

#include <array>
#include <functional>
#include <optional>
#include <vector>

#include "fa/ui/ui.h"

namespace fa::ui_detail {

// The UiControl part of a Button / Toggle / Slider / TextField (nullptr for anything else).
inline UiControl* control_of(World& w, Entity e) { return const_cast<UiControl*>(ui_control(w, e)); }
inline const UiControl* control_of(const World& w, Entity e) { return ui_control(w, e); }

// Number of ancestors of `e`.
inline int depth_of(const World& w, Entity e) {
    int d = 0;
    for (Entity p = w.parent(e); p; p = w.parent(p)) ++d;
    return d;
}

// Where an entity is on the screen for layout: a widget's rectangle, else the box around its screen-space Text / Sprite /
// Shape2D footprints (text measured through `measure`). nullopt for an entity with neither.
std::optional<Rect> screen_rect(const World& w, Entity e, Vec2 designSize, const VisualMeasure& measure);

// A widget the keyboard, the pad and the pointer can act on: a Button / Toggle / Slider / TextField (kind != None), or an
// Interactable (custom). Rectangles are in screen pixels.
struct Item {
    Entity e;
    UiKind kind = UiKind::None;
    Rect rect;  // custom: the bounding box of `quad`
    int layer = 0;
    bool interactable = true;
    bool inScope = true;  // false: outside the modal Panel that scopes the input (listed as not interactable)
    // Interactable only:
    bool oriented =
        false;  // a built-in widget whose Transform turns or scales it (or a parent's): `quad` is its hit area
    bool custom = false;
    bool world = false;          // projected through a camera (else in screen space, like a built-in widget)
    std::array<Vec2, 4> quad{};  // the hit area on the screen, a convex quad (an Interactable, or `oriented`)
    Vec2 trackA{}, trackB{};     // slider: the screen points of the minimum and the maximum end of the track
    bool surface = false;  // seen on a page (a render target shown on a mesh): `quad` and `at` are in the page's pixels
    Vec2 at{};             // the pointer in the space of `quad`: the mouse, or where it lands on the page
    Entity canvas;         // the WorldCanvas it is drawn on (kNullEntity: the screen); rect and quad are its pixels
};

// The modal Panel that scopes the widgets of a canvas (kNullEntity: none), like ui_modal_panel() does for the screen.
Entity canvas_modal(const World& w, Entity canvas);
// A widget of a VirtualKeyboard that types into a TextField of the modal Panel `modal`: the keyboard stands outside it,
// and its keys work like the rest of the modal.
bool keyboard_in_modal(const World& w, Entity e, Entity modal);
// Does a ScrollList have more content than it shows?
bool scrollable(const World& w, Entity e, Vec2 design, const VisualMeasure& measure);

using ProjectFn = UiProjectFn;

// The Interactable entities (active, not also a built-in widget), as items. `modal` scopes them like controls() does. `project` is
// the camera hook (empty: the orthographic maths of the scene's cameras). `pointer`: the pointer position, for the camera choice.
// `mask`: the Camera.showTags / hideTags of that camera: a world-space Interactable it does not draw is left out.
std::vector<Item> interactable_items(const World& w, Vec2 design, const VisualMeasure& measure, Entity modal,
                                     const ProjectFn& project, const Vec2* pointer, const CameraMask& mask);
bool item_contains(const Item& it, Vec2 p);

// True when `e` is an Interactable that is not a built-in widget as well (then the built-in wins).
bool is_custom(const World& w, Entity e);

// The value of an Interactable slider for the pointer at `p`: the fraction of the track the pointer's projection onto it covers.
float track_fraction(const Item& it, Vec2 p);

// A built-in widget as an item: `rect` is its bounding box on the screen (ui_rect), and a turned or scaled one also has its
// oriented quad, so a point in a corner of the box that the widget does not cover hits nothing.
Item widget_item(const World& w, Entity e, UiKind kind, Vec2 design, int layer, bool interactable, bool inScope);

// Snaps `v` into [lo, max(lo, hi)] on the grid `step` from lo (0 = no grid), like a Slider.
float snap_value(float v, float lo, float hi, float step);
float snap_slider(const Slider& s, float v);
float snap_slider(const Interactable& s, float v);
// The value of a built-in slider for a pointer at `at`, in the pixels of the surface it is drawn on.
float slider_value_at(const World& w, const Item& it, const Slider& s, Vec2 at, Vec2 design);

}  // namespace fa::ui_detail
