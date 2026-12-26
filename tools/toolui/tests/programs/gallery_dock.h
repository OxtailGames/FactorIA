// The page of the gallery with the docked panels: three groups around the centre, and a tab on its way to another.
#pragma once

#include <map>
#include <string>

#include "fa/toolui/widgets/dock.h"

namespace toolui_gallery {

constexpr int kDockWidth = 1040;  // logical
constexpr int kDockHeight = 640;
constexpr int kDockPasses = 6;

struct DockPage {
    fa::toolui::PanelRegistry panels;
    fa::toolui::DockLayout layout;
    DockPage();
    // Declares the page; the Ui's window must be called "dock".
    void declare(fa::toolui::Ui& ui);
    // After build `pass`: takes a tab and leaves it over another group, so that the next builds show where it would go.
    void drive(fa::toolui::Ui& ui, int pass);
};

}  // namespace toolui_gallery
