#include "eyedropper.h"

#include "editor_internal.h"
#include "image_panel.h"

#include <algorithm>
#include <cmath>
#include <utility>

namespace fa::editor {

std::optional<Color> eyedrop_picture(const Image& picture, Vec2 min, Vec2 size, Vec2 at) {
    if (picture.width <= 0 || picture.height <= 0 || size.x <= 0.0f || size.y <= 0.0f) return std::nullopt;
    const float u = (at.x - min.x) / size.x, v = (at.y - min.y) / size.y;
    if (!(u >= 0.0f && u < 1.0f && v >= 0.0f && v < 1.0f)) return std::nullopt;
    const int x = std::min(static_cast<int>(std::floor(u * static_cast<float>(picture.width))), picture.width - 1);
    const int y = std::min(static_cast<int>(std::floor(v * static_cast<float>(picture.height))), picture.height - 1);
    Color color = picture.pixel(x, y);
    color.a = 1.0f;
    return color;
}

toolui::ColorAt Eyedropper::host(std::function<void()> asked) const {
    return [waiting = waiting_, asked = std::move(asked)](Vec2 pixel, toolui::ColorPicked picked) {
        waiting->push_back({pixel, std::move(picked)});
        if (asked) asked();
    };
}

void Eyedropper::answer(const std::function<std::optional<Color>(Vec2 pixel)>& read) {
    std::vector<Press> presses;
    presses.swap(*waiting_);
    for (const Press& p : presses)
        if (p.picked) p.picked(read(p.pixel));
}

toolui::ColorAt Editor::color_dropper() {
    return eyedropper_.host([this] { wake_in(0.0, "eyedropper"); });
}

// Between two frames: the image canvas where it is under the press, else the scene's picture.
void Editor::answer_eyedropper() {
    if (!eyedropper_.waiting() || !shell_) return;
    Image scene;
    bool read = false;
    eyedropper_.answer([&](Vec2 pixel) -> std::optional<Color> {
        if (ImagePanel* panel = image_panel(); panel && image_ && shell_->shown("image"))
            if (std::optional<Color> c = panel->sample(shell_->ui(), *image_, pixel)) return c;
        // The viewport as the last frames drew it; one that is not in sight has no picture to read.
        if (!engine_ || !engine_->renderer() || vpImageFrame_ == 0 || vpImageFrame_ + 1 < uiFrame_)
            return std::nullopt;
        if (!read) {
            read = true;
            std::string error;
            if (!engine_->renderer()->capture(scene, &error)) scene = {};
        }
        const float dpi = dpi_ > 0 ? dpi_ : 1.0f;
        return eyedrop_picture(scene, Vec2{vpImageMin_.x, vpImageMin_.y}, Vec2{vpImageSize_.x, vpImageSize_.y},
                               Vec2{pixel.x / dpi, pixel.y / dpi});
    });
    wake_in(0.0, "eyedropper");  // the picker takes the answer at its next build
}

}  // namespace fa::editor
