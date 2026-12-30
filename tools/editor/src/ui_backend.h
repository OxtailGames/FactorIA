// The editor's window on the renderer's public 2D painter (fa/render/ui_painter.h): the frame the shell composes, the
// pictures of the panels and reading the window back for screenshots. Its .cpp holds no sokol_gfx call.
#pragma once

#include <cstdint>
#include <functional>

#include "fa/platform/app.h"
#include "fa/render/ui_painter.h"

namespace fa::editor::ui {

// Call once a graphics context is open (the renderer or gfx_setup() opened it).
void setup();
// Frees the painter and with it every picture made by make_texture(): destroy the panels' pictures first.
void shutdown();
// What a frame draws, put together by the one who owns its lists.
using Compose = std::function<const render::UiFrame&()>;
void flush(const Compose& compose = {});  // outside any pass: uploads the vertices and indices (nothing without compose)
render::UiPainter* painter();             // null before setup() and after shutdown()
// Inside the window pass on `swapchain`: draws the frame flush() prepared.
void draw(const fa::GfxSwapchain& swapchain);
// Creates an RGBA8 texture; returns {image id, view id} packed in the out params. False when there is no UI or the
// device refuses the picture.
bool make_texture(int w, int h, const std::uint8_t* rgba, std::uint32_t& imageId, std::uint32_t& viewId);
// Frees a picture made by make_texture(); does nothing after shutdown() (the pictures went with the painter's device).
void destroy_texture(std::uint32_t imageId, std::uint32_t viewId);
// Tests without a painter: these take the place of make_texture() and destroy_texture(), so that a test can tell which
// pictures are alive (empty functions: the painter again).
void set_test_textures(std::function<bool(std::uint32_t& imageId, std::uint32_t& viewId)> make,
                       std::function<void(std::uint32_t imageId, std::uint32_t viewId)> destroy);

// The no-project state (no Renderer yet): opens / closes the graphics context (Renderer::open_context / close_context).
void gfx_setup();
void gfx_shutdown();

// Autotest screenshots of the whole window, top-down RGBA8. GL (Linux) and Metal (macOS); false elsewhere.
// - prepare_backbuffer_readback(): once the window exists (Metal: drawables are framebuffer-only by default, and macOS
//   gives a covered window none, so it also keeps the window above the others; see-through and out of the way of the
//   mouse and keyboard unless `showWindow`).
// - note_window_swapchain(): every frame, with the swapchain of the window pass (Metal reads that frame's drawable).
// - read_backbuffer(): after Renderer::commit_context(), before the frame callback returns (GL swaps after it; the
//   Metal drawable lives until then).
void prepare_backbuffer_readback(bool showWindow);
// The same for a picture asked for while a person uses the window (editor.ui.screenshot): the next drawables can be
// read, and the window is left where it is. A covered window on macOS then has nothing to read.
void allow_backbuffer_readback();
void note_window_swapchain(const fa::GfxSwapchain& swapchain);
bool read_backbuffer(int w, int h, std::uint8_t* rgbaTopDown);

}  // namespace fa::editor::ui
