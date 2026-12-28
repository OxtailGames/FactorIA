// The eyedropper of the whole editor: what the colour pickers of the toolkit ask for the pixel under the pointer
// (docs/editor/EDITOR_PANELS.md, "Eyedropper").
#pragma once

#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/toolui/widgets/pickers.h"

#include <functional>
#include <memory>
#include <optional>
#include <vector>

namespace fa::editor {

// The colour of `picture`, drawn into the rectangle at `min` of `size`, under `at` (the same units); none outside it.
// What shows through nothing is read as opaque: it is what is on screen.
std::optional<Color> eyedrop_picture(const Image& picture, Vec2 min, Vec2 size, Vec2 at);

// A press of the eyedropper waits here until the editor answers it between two frames: the scene's picture cannot be
// read while the interface is built. Escape is the picker's: it gives up before anything is asked.
class Eyedropper {
public:
    // The host of a picker. `asked` is run when a press waits, so that the frame that answers it comes.
    toolui::ColorAt host(std::function<void()> asked) const;
    bool waiting() const { return !waiting_->empty(); }
    // Answers every waiting press with what `read` sees at it (a pixel of the window). Outside any build.
    void answer(const std::function<std::optional<Color>(Vec2 pixel)>& read);

private:
    struct Press {
        Vec2 pixel;
        toolui::ColorPicked picked;
    };
    std::shared_ptr<std::vector<Press>> waiting_ = std::make_shared<std::vector<Press>>();
};

}  // namespace fa::editor
