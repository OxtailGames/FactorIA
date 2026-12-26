// Draws the windows of ToolWindows with the graphics device of the app's own window: one painter for each, the atlases
// shared. In the frame callback, with the graphics context open:
//
//   the app paints and draws its own window, or leaves it as it is (mainDrew)
//   painter.draw(windows, now, theme, mainDrew, &error)
//   Renderer::commit_context()
//   painter.present(mainDrew)
#pragma once

#include <cstddef>
#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "fa/toolui/paint.h"
#include "fa/toolui/tool_windows.h"

namespace fa::toolui {

class ToolWindowsPainter {
public:
    // The atlases are the ones the app paints its own window with; they outlive this.
    ToolWindowsPainter(IconAtlas& icons, render::UiGlyphAtlas& glyphs);
    ~ToolWindowsPainter();  // before the graphics context closes
    ToolWindowsPainter(const ToolWindowsPainter&) = delete;
    ToolWindowsPainter& operator=(const ToolWindowsPainter&) = delete;

    // Called after a window's pass ended, before the commit: a screenshot reads the surface from here.
    std::function<void(const ToolPane& pane, const GfxSwapchain& swapchain)> drawn;

    // Builds and paints the windows that are due, each into its own surface. Outside any pass. `mainDrew`: the app painted
    // its own window this frame, so the atlases had their begin_frame(). False with `error` when the device refused
    // something; the other windows are still drawn.
    bool draw(ToolWindows& windows, double now, const Theme& theme, bool mainDrew, std::string* error = nullptr);
    // After the commit: puts the pictures on screen. Only one presentation waits for the display in a frame: the app's
    // own when it drew, else the first of these. Returns how many windows were presented.
    int present(bool mainDrew);
    // Frees what the device holds (the context is going, or was lost). draw() makes it again.
    void release();

    // The pictures of the windows' surfaces, in bytes: what one more window costs beside its tree.
    std::size_t surface_bytes(const ToolWindows& windows) const;

private:
    struct Surface;
    IconAtlas& icons_;
    render::UiGlyphAtlas& glyphs_;
    std::unique_ptr<render::UiPainter> atlases_;  // only writes the atlases' new pixels
    std::vector<std::unique_ptr<Surface>> surfaces_;
    std::vector<ToolWindow*> drawn_;
};

}  // namespace fa::toolui
