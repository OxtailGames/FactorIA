// app_set_cursor: sokol_app's shapes, and two hands bound to its first custom slots at their first use.
#include <algorithm>
#include <cstdint>
#include <vector>

#include "fa/platform/app.h"
#include "sokol_app.h"

namespace fa {

namespace {

constexpr int kSide = 16;
// 'X' black, '.' white, ' ' nothing.
const char* const kGrab[kSide] = {"                ", "       XX       ", "   XX X..XXX    ", "  X..XX..X..X   ",
                                  "  X..XX..X..X X ", "   X..X..X..XX.X", "   X..X..X..X..X", " XX X.......X..X",
                                  "X..XX..........X", "X...X.........X ", " X............X ", "  X...........X ",
                                  "  X..........X  ", "   X.........X  ", "    X.......X   ", "    X.......X   "};
const char* const kGrabbing[kSide] = {"                ", "                ", "                ", "                ",
                                      "    XX XX XX    ", "   X..X..X..XX  ", "   X........X.X ", "    X.........X ",
                                      "   XX.........X ", "  X...........X ", "  X..........X  ", "  X..........X  ",
                                      "   X........X   ", "    X.......X   ", "    X.......X   ", "                "};

// The system's cursor is drawn in points on macOS and in pixels elsewhere: the art grows there by whole steps of the scale.
void bind_hand(sapp_mouse_cursor slot, const char* const* art) {
#if defined(__APPLE__)
    const int zoom = 1;
#else
    const int zoom = std::clamp(static_cast<int>(sapp_dpi_scale() + 0.5f), 1, 4);
#endif
    const int side = kSide * zoom;
    std::vector<std::uint8_t> rgba(static_cast<std::size_t>(side) * static_cast<std::size_t>(side) * 4, 0);
    for (int y = 0; y < side; ++y) {
        for (int x = 0; x < side; ++x) {
            const char c = art[y / zoom][x / zoom];
            if (c == ' ') continue;
            const std::size_t at =
                (static_cast<std::size_t>(y) * static_cast<std::size_t>(side) + static_cast<std::size_t>(x)) * 4;
            const std::uint8_t value = c == '.' ? 255 : 0;
            rgba[at] = rgba[at + 1] = rgba[at + 2] = value;
            rgba[at + 3] = 255;
        }
    }
    sapp_image_desc image{};
    image.width = side;
    image.height = side;
    image.cursor_hotspot_x = side / 2;
    image.cursor_hotspot_y = side / 2;
    image.pixels.ptr = rgba.data();
    image.pixels.size = rgba.size();
    sapp_bind_mouse_cursor_image(slot, &image);
}

}  // namespace

void app_set_cursor(AppCursor cursor) {
    if (!sapp_isvalid()) return;
    static bool hidden = false;
    static bool bound = false;
    if (cursor == AppCursor::Hidden) {
        hidden = true;
        sapp_show_mouse(false);
        return;
    }
    if (hidden) sapp_show_mouse(true);
    hidden = false;
    sapp_mouse_cursor shape = SAPP_MOUSECURSOR_DEFAULT;
    switch (cursor) {
        case AppCursor::Default:
        case AppCursor::Hidden: break;
        case AppCursor::Arrow: shape = SAPP_MOUSECURSOR_ARROW; break;
        case AppCursor::Text: shape = SAPP_MOUSECURSOR_IBEAM; break;
        case AppCursor::Crosshair: shape = SAPP_MOUSECURSOR_CROSSHAIR; break;
        case AppCursor::Pointer: shape = SAPP_MOUSECURSOR_POINTING_HAND; break;
        case AppCursor::ColumnResize: shape = SAPP_MOUSECURSOR_RESIZE_EW; break;
        case AppCursor::RowResize: shape = SAPP_MOUSECURSOR_RESIZE_NS; break;
        case AppCursor::ResizeNWSE: shape = SAPP_MOUSECURSOR_RESIZE_NWSE; break;
        case AppCursor::ResizeNESW: shape = SAPP_MOUSECURSOR_RESIZE_NESW; break;
        case AppCursor::Move: shape = SAPP_MOUSECURSOR_RESIZE_ALL; break;
        case AppCursor::NotAllowed: shape = SAPP_MOUSECURSOR_NOT_ALLOWED; break;
        case AppCursor::Grab:
        case AppCursor::Grabbing:
            if (!bound) {
                bound = true;
                bind_hand(SAPP_MOUSECURSOR_CUSTOM_0, kGrab);
                bind_hand(SAPP_MOUSECURSOR_CUSTOM_1, kGrabbing);
            }
            shape = cursor == AppCursor::Grab ? SAPP_MOUSECURSOR_CUSTOM_0 : SAPP_MOUSECURSOR_CUSTOM_1;
            break;
    }
    sapp_set_mouse_cursor(shape);
}

}  // namespace fa
