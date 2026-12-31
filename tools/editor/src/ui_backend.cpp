// The editor's window on the renderer's 2D painter (fa::render::UiPainter, which owns every GPU object): the frame the
// shell composes, the pictures of the panels and reading the window back. No sokol_gfx call lives here.
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#if defined(__linux__)
#include <dlfcn.h>
#endif
#if defined(__APPLE__)
#include "backbuffer_apple.h"
#endif

#include "fa/core/log.h"
#include "fa/render/renderer.h"
#include "fa/render/ui_painter.h"
#include "ui_backend.h"

namespace fa::editor::ui {

namespace {

using render::UiFrame;
using render::UiNativeHandles;
using render::UiPainter;
using render::UiTexture;

std::unique_ptr<UiPainter> g_painter;
UiNativeHandles g_native;  // this frame's Metal drawable and the queue / D3D11 device (read_backbuffer)

UiFrame g_frame;  // what flush() prepared and draw() draws: its pointers are into the lists of the composer
bool g_reportedBadFrame = false;  // one log line for a UI that cannot be drawn, not one per frame

void report_once(const std::string& error) {
    if (g_reportedBadFrame) return;
    g_reportedBadFrame = true;
    FA_ERROR("editor", "the editor's UI cannot be drawn: {}", error);
}

}  // namespace

void gfx_setup() {
    std::string error;
    if (!Renderer::open_context(app_gfx_environment(), &error))
        FA_ERROR("editor", "the graphics context could not be opened: {}", error);
}
void gfx_shutdown() { Renderer::close_context(); }

void setup() {
    std::string error;
    g_painter = UiPainter::create(&error);
    g_reportedBadFrame = false;
    if (!g_painter) report_once(error);
}

void shutdown() {
    g_frame = UiFrame{};
    g_native = UiNativeHandles{};
    g_painter.reset();
}

render::UiPainter* painter() { return g_painter.get(); }

void flush(const Compose& compose) {
    g_frame = UiFrame{};
    if (!g_painter || !compose) return;
    g_frame = compose();
    std::string error;
    if (!g_painter->upload(g_frame, &error)) report_once(error);
}

void draw(const fa::GfxSwapchain& swapchain) {
    if (g_painter && g_frame.listCount > 0) g_painter->draw(swapchain, g_frame);
}

namespace {
std::function<bool(std::uint32_t&, std::uint32_t&)> g_testMake;
std::function<void(std::uint32_t, std::uint32_t)> g_testDestroy;
}  // namespace

void set_test_textures(std::function<bool(std::uint32_t&, std::uint32_t&)> make,
                       std::function<void(std::uint32_t, std::uint32_t)> destroy) {
    g_testMake = std::move(make);
    g_testDestroy = std::move(destroy);
}

bool make_texture(int w, int h, const std::uint8_t* rgba, std::uint32_t& imageId, std::uint32_t& viewId) {
    if (g_testMake) return g_testMake(imageId, viewId);
    if (!g_painter) return false;
    const UiTexture t = g_painter->make_texture(w, h, rgba, nullptr);
    if (!t.valid()) return false;
    imageId = t.image;
    viewId = t.view;
    return true;
}
void destroy_texture(std::uint32_t imageId, std::uint32_t viewId) {
    if (g_testDestroy) return g_testDestroy(imageId, viewId);
    if (g_painter) g_painter->destroy_texture(UiTexture{imageId, viewId});
}

void prepare_backbuffer_readback(bool showWindow) {
#if defined(__APPLE__)
    metal_make_window_readable(showWindow);
#else
    (void)showWindow;
#endif
}

void allow_backbuffer_readback() {
#if defined(__APPLE__)
    metal_allow_readback();
#endif
}

void note_window_swapchain(const fa::GfxSwapchain& swapchain) { g_native = render::native_window_handles(swapchain); }

bool read_backbuffer(int w, int h, std::uint8_t* out) {
#if defined(__APPLE__)
    return metal_read_drawable(g_native.metalDrawable, g_native.metalQueue, w, h, out);
#elif defined(__linux__)
    // libGL is already loaded by sokol_app; resolve glReadPixels without linking GL.
    void* lib = dlopen("libGL.so.1", RTLD_LAZY | RTLD_NOLOAD);
    if (!lib) lib = dlopen("libGL.so.1", RTLD_LAZY);
    if (!lib) return false;
    using GetProc = void* (*)(const unsigned char*);
    auto getProc = reinterpret_cast<GetProc>(dlsym(lib, "glXGetProcAddressARB"));
    if (!getProc) getProc = reinterpret_cast<GetProc>(dlsym(lib, "glXGetProcAddress"));
    auto load = [&](const char* name) -> void* {
        void* p = getProc ? getProc(reinterpret_cast<const unsigned char*>(name)) : nullptr;
        return p ? p : dlsym(lib, name);
    };
    using BindFb = void (*)(unsigned, unsigned);
    using ReadBuf = void (*)(unsigned);
    using ReadPix = void (*)(int, int, int, int, unsigned, unsigned, void*);
    using PixStore = void (*)(unsigned, int);
    auto bindFb = reinterpret_cast<BindFb>(load("glBindFramebuffer"));
    auto readBuf = reinterpret_cast<ReadBuf>(load("glReadBuffer"));
    auto readPix = reinterpret_cast<ReadPix>(load("glReadPixels"));
    auto pixStore = reinterpret_cast<PixStore>(load("glPixelStorei"));
    if (!readPix) return false;
    if (bindFb) bindFb(0x8CA8 /*GL_READ_FRAMEBUFFER*/, 0);
    if (readBuf) readBuf(0x0405 /*GL_BACK*/);
    if (pixStore) pixStore(0x0D05 /*GL_PACK_ALIGNMENT*/, 1);
    std::vector<std::uint8_t> tmp(size_t(w) * size_t(h) * 4);
    readPix(0, 0, w, h, 0x1908 /*GL_RGBA*/, 0x1401 /*GL_UNSIGNED_BYTE*/, tmp.data());
    for (int y = 0; y < h; ++y)
        std::memcpy(out + size_t(y) * w * 4, tmp.data() + size_t(h - 1 - y) * w * 4, size_t(w) * 4);
    return true;
#elif defined(_WIN32)
    // D3D11: the window pass has resolved MSAA into the swapchain's buffer 0, and the flip model only changes buffers inside
    // Present(), which the platform runs after the frame callback returns: the platform's presenter copies that buffer.
    return fa::app_read_window_back_buffer(w, h, out);
#else
    (void)w;
    (void)h;
    (void)out;
    return false;
#endif
}

}  // namespace fa::editor::ui
