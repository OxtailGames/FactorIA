// The page of the gallery with every widget in every state.
#pragma once

#include <cstdint>
#include <string>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/menus.h"

namespace toolui_gallery {

constexpr int kWidgetsWidth = 1176;  // logical
constexpr int kWidgetsHeight = 960;

// Declares the page; the Ui's window must be called "widgets".
void widgets_page(fa::toolui::Ui& ui);
// The id of the field that is given the keyboard after the first build, so that its caret and selection show.
constexpr const char* kTypedIn = "widgets/grid/field/focused/w";

// The page of the numbers, the tabs and the feedback widgets; the Ui's window must be called "controls". `picture` is
// the view of a small texture.
void controls_page(fa::toolui::Ui& ui, std::uint32_t picture);
// After the first build: starts the drag of a tab, so that the next one shows where it would go.
void controls_act(fa::toolui::Ui& ui);

// What opens over the window, one picture each: Ui's window "overlays", declared and driven kOverlayPasses times.
constexpr int kOverlaysWidth = 720, kOverlaysHeight = 440, kOverlayPasses = 9;
struct OverlayScene {
    enum class Scene { Menu, DropDown, Search, Panels, Dialog, TabMenu, StackedDialog };
    Scene scene = Scene::Menu;
    fa::toolui::Dialogs dialogs;
    std::string menuTab;  // the node of the tab whose menu is open (Scene::TabMenu)

    void declare(fa::toolui::Ui& ui);
    void drive(fa::toolui::Ui& ui, int pass);  // the events after build number `pass`
};

}  // namespace toolui_gallery
