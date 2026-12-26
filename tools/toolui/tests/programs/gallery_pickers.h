// The page of the gallery with the colour picker (open), the gradient editor and the three plots.
#pragma once

#include <vector>

#include "fa/toolui/widgets/pickers.h"
#include "fa/toolui/widgets/plot.h"

namespace toolui_gallery {

constexpr int kPickersWidth = 820;  // logical
constexpr int kPickersHeight = 640;
constexpr int kPickersPasses = 6;

struct PickersPage {
    fa::Color color{0.95f, 0.55f, 0.15f, 0.7f};
    fa::Gradient gradient;
    std::vector<std::vector<float>> samples;
    PickersPage();
    // Declares the page; the Ui's window must be called "pickers".
    void declare(fa::toolui::Ui& ui);
    // After build `pass`: opens the picker.
    void drive(fa::toolui::Ui& ui, int pass);
};

}  // namespace toolui_gallery
