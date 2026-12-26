#include "fa/toolui/tool_windows_painter.h"

#include <algorithm>
#include <cstdint>
#include <utility>

#include "fa/platform/app.h"
#include "fa/render/renderer.h"

namespace fa::toolui {

struct ToolWindowsPainter::Surface {
    std::uint32_t id = 0;
    std::unique_ptr<render::UiPainter> painter;
    DrawList list;
    std::vector<render::UiGlyphQuad> scratch;
};

ToolWindowsPainter::ToolWindowsPainter(IconAtlas& icons, render::UiGlyphAtlas& glyphs)
    : icons_(icons), glyphs_(glyphs) {}

ToolWindowsPainter::~ToolWindowsPainter() = default;

void ToolWindowsPainter::release() {
    surfaces_.clear();
    atlases_.reset();
    drawn_.clear();
}

std::size_t ToolWindowsPainter::surface_bytes(const ToolWindows& windows) const {
    std::size_t out = 0;
    for (const std::unique_ptr<ToolPane>& pane : windows.panes()) out += pane->window->surface_bytes();
    return out;
}

bool ToolWindowsPainter::draw(ToolWindows& windows, double now, const Theme& theme, bool mainDrew,
                              std::string* error) {
    drawn_.clear();
    const std::vector<ToolPane*> due = windows.build_due(now, theme);
    std::erase_if(surfaces_, [&](const std::unique_ptr<Surface>& s) { return windows.pane(s->id) == nullptr; });
    if (due.empty()) return true;
    if (!atlases_) atlases_ = render::UiPainter::create(error);
    if (!atlases_) {
        for (ToolPane* pane : due) windows.missed(pane->id);
        return false;
    }

    bool ok = true;
    if (!mainDrew) {
        icons_.begin_frame();
        glyphs_.begin_frame();
    }
    const std::uint64_t dropped = glyphs_.dropped();
    std::vector<std::pair<ToolPane*, Surface*>> painted;
    for (ToolPane* pane : due) {
        Surface* surface = nullptr;
        for (const std::unique_ptr<Surface>& s : surfaces_)
            if (s->id == pane->id) surface = s.get();
        if (!surface) {
            auto made = std::make_unique<Surface>();
            made->id = pane->id;
            made->painter = render::UiPainter::create(error);
            if (!made->painter) {
                windows.missed(pane->id);
                ok = false;
                continue;
            }
            surface = made.get();
            surfaces_.push_back(std::move(made));
        }
        surface->list.begin(pane->size, icons_.white());
        paint(*pane->ui, surface->list, icons_, glyphs_, surface->scratch);
        painted.emplace_back(pane, surface);
    }

    // The atlases' new pixels, before any of the passes that sample them.
    ok = icons_.flush(*atlases_, error) && ok;
    ok = glyphs_.flush(*atlases_, error) && ok;
    ok = atlases_->upload(render::UiFrame{}, error) && ok;

    const bool full = icons_.full() || glyphs_.dropped() != dropped;
    for (const auto& [pane, surface] : painted) {
        surface->list.resolve_pages([&](int page) { return glyphs_.view(page); });
        GfxSwapchain swapchain;
        if (!pane->window->acquire(swapchain)) {
            windows.missed(pane->id);
            continue;
        }
        const render::UiFrame frame = surface->list.frame();
        ok = surface->painter->upload(frame, error) && ok;
        Renderer::begin_window_pass(swapchain, theme.color(ColorRole::Surface));
        surface->painter->draw(swapchain, frame);
        Renderer::end_window_pass();
        if (drawn) drawn(*pane, swapchain);
        drawn_.push_back(pane->window.get());
        if (full) pane->ui->invalidate();  // what found no room is drawn in the next frame
    }
    return ok;
}

int ToolWindowsPainter::present(bool mainDrew) {
    bool wait = !mainDrew;
    for (ToolWindow* window : drawn_) {
        window->present(wait);
        wait = false;
    }
    const int out = int(drawn_.size());
    // The app's own window shows what it showed: without a pass of its own its new surface would be shown empty.
    if (!mainDrew && out > 0) app_keep_window_picture();
    drawn_.clear();
    return out;
}

}  // namespace fa::toolui
