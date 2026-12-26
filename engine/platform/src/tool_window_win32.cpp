// Tool windows of Windows (tool_window.h, docs/design/TOOLUI_WINDOWS.md): windows of a class of our own on the app's
// thread, so sokol_app's message loop (PeekMessageW for every window of the thread) dispatches their messages to our
// procedure; sokol_app is not edited. Each has its DXGI swapchain on the renderer's one D3D11 device.
//
// Vsync: present(false) does not wait; the app's window, or else one tool window, paces the loop.
#include "fa/platform/tool_window.h"

#if defined(_WIN32) && defined(SOKOL_D3D11)

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <windowsx.h>
// <windows.h> leaves <imm.h> out under WIN32_LEAN_AND_MEAN.
#include <imm.h>

#include <d3d11.h>
#include <dxgi1_2.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <utility>

#include "app_keys.h"
#include "ime_text.h"
#include "sokol_app.h"
#include "sokol_gfx.h"
#include "sokol_window.h"

namespace fa {
namespace {

constexpr wchar_t kClass[] = L"FactorIAToolWindow";
constexpr DXGI_SWAP_EFFECT kFlipDiscard = static_cast<DXGI_SWAP_EFFECT>(4);  // older SDK headers lack the name
constexpr LONG kMaxCompositionBytes = 1 << 20;

class Win32ToolWindow;
using Registry = std::shared_ptr<std::vector<Win32ToolWindow*>>;

template <class T>
void release(T*& p) {
    if (p) p->Release();
    p = nullptr;
}

std::wstring wide(std::string_view utf8) {
    if (utf8.empty()) return {};
    const int bytes = static_cast<int>(std::min<std::size_t>(utf8.size(), 1u << 16));
    const int n = MultiByteToWideChar(CP_UTF8, 0, utf8.data(), bytes, nullptr, 0);
    std::wstring out(static_cast<std::size_t>(std::max(0, n)), L'\0');
    if (n > 0) MultiByteToWideChar(CP_UTF8, 0, utf8.data(), bytes, out.data(), n);
    return out;
}

std::string narrow(const wchar_t* text, int count) {
    if (count <= 0) return {};
    const int n = WideCharToMultiByte(CP_UTF8, 0, text, count, nullptr, 0, nullptr, nullptr);
    std::string out(static_cast<std::size_t>(std::max(0, n)), '\0');
    if (n > 0) WideCharToMultiByte(CP_UTF8, 0, text, count, out.data(), n, nullptr, nullptr);
    return out;
}

// What Windows 8.1 and 10 added, looked up so an older one still starts the program.
template <class Fn>
Fn proc(const wchar_t* dll, const char* name) {
    HMODULE module = GetModuleHandleW(dll);
    if (!module) module = LoadLibraryExW(dll, nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
    if (!module) return nullptr;
    return reinterpret_cast<Fn>(reinterpret_cast<void (*)()>(GetProcAddress(module, name)));
}

UINT system_dpi() {
    HDC dc = GetDC(nullptr);
    const int dpi = dc ? GetDeviceCaps(dc, LOGPIXELSX) : 96;
    if (dc) ReleaseDC(nullptr, dc);
    return dpi > 0 ? static_cast<UINT>(dpi) : 96u;
}

UINT window_dpi(HWND hwnd) {
    using Fn = UINT(WINAPI*)(HWND);
    static const Fn get = proc<Fn>(L"user32.dll", "GetDpiForWindow");
    const UINT dpi = get ? get(hwnd) : 0;
    return dpi ? dpi : system_dpi();
}

UINT monitor_dpi(HMONITOR monitor) {
    using Fn = HRESULT(WINAPI*)(HMONITOR, int, UINT*, UINT*);
    static const Fn get = proc<Fn>(L"shcore.dll", "GetDpiForMonitor");
    UINT x = 0, y = 0;
    if (get && SUCCEEDED(get(monitor, 0 /* MDT_EFFECTIVE_DPI */, &x, &y)) && x) return x;
    return system_dpi();
}

DesktopRect from_rect(const RECT& r) {
    return {static_cast<int>(r.left), static_cast<int>(r.top), static_cast<int>(r.right - r.left),
            static_cast<int>(r.bottom - r.top)};
}

DesktopRect client_on_desktop(HWND hwnd) {
    RECT client{};
    GetClientRect(hwnd, &client);
    POINT origin{0, 0};
    ClientToScreen(hwnd, &origin);
    return {static_cast<int>(origin.x), static_cast<int>(origin.y), static_cast<int>(client.right),
            static_cast<int>(client.bottom)};
}

// The frame around `content` for a window of these styles at this DPI.
RECT framed(const DesktopRect& content, DWORD style, DWORD exStyle, UINT dpi) {
    RECT r{content.x, content.y, content.x + content.width, content.y + content.height};
    using Fn = BOOL(WINAPI*)(LPRECT, DWORD, BOOL, DWORD, UINT);
    static const Fn adjust = proc<Fn>(L"user32.dll", "AdjustWindowRectExForDpi");
    if (!adjust || !adjust(&r, style, FALSE, exStyle, dpi)) AdjustWindowRectEx(&r, style, FALSE, exStyle);
    return r;
}

std::uint8_t held_modifiers() {
    std::uint8_t out = 0;
    if (GetKeyState(VK_SHIFT) & 0x8000) out |= modifier::Shift;
    if (GetKeyState(VK_CONTROL) & 0x8000) out |= modifier::Ctrl;
    if (GetKeyState(VK_MENU) & 0x8000) out |= modifier::Alt;
    if ((GetKeyState(VK_LWIN) | GetKeyState(VK_RWIN)) & 0x8000) out |= modifier::Super;
    return out;
}

HCURSOR cursor_of(AppCursor cursor) {
    LPCSTR id = IDC_ARROW;
    switch (cursor) {
        case AppCursor::Default:
        case AppCursor::Arrow: break;
        case AppCursor::Text: id = IDC_IBEAM; break;
        case AppCursor::Crosshair: id = IDC_CROSS; break;
        case AppCursor::Pointer:
        case AppCursor::Grab:
        case AppCursor::Grabbing: id = IDC_HAND; break;
        case AppCursor::ColumnResize: id = IDC_SIZEWE; break;
        case AppCursor::RowResize: id = IDC_SIZENS; break;
        case AppCursor::ResizeNWSE: id = IDC_SIZENWSE; break;
        case AppCursor::ResizeNESW: id = IDC_SIZENESW; break;
        case AppCursor::Move: id = IDC_SIZEALL; break;
        case AppCursor::NotAllowed: id = IDC_NO; break;
        case AppCursor::Hidden: return nullptr;
    }
    return LoadCursorA(nullptr, id);
}

LRESULT CALLBACK tool_window_proc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam);

class Win32ToolWindow final : public ToolWindow {
public:
    Win32ToolWindow(Registry registry, const sg_environment& env) : registry_(std::move(registry)), env_(env) {
        registry_->push_back(this);
    }

    ~Win32ToolWindow() override {
        std::erase(*registry_, this);
        release_views();
        release(swapchain_);
        if (hwnd_) {
            SetWindowLongPtrW(hwnd_, GWLP_USERDATA, 0);
            DestroyWindow(hwnd_);
        }
        if (icon_) DestroyIcon(icon_);
    }

    bool open(const ToolWindowDesc& desc, HWND main, std::string& error) {
        minWidth_ = desc.minWidth;
        minHeight_ = desc.minHeight;
        above_ = desc.aboveMain;
        const DWORD exStyle = above_ ? 0 : WS_EX_APPWINDOW;
        const std::wstring title = wide(desc.title);
        const bool placed = desc.rect.width > 0 && desc.rect.height > 0;
        // Made where it goes first, so that its DPI (which sizes the frame) is the one of that monitor.
        hwnd_ = CreateWindowExW(exStyle, kClass, title.c_str(), WS_OVERLAPPEDWINDOW,
                                placed ? desc.rect.x : CW_USEDEFAULT, placed ? desc.rect.y : CW_USEDEFAULT,
                                placed ? desc.rect.width : CW_USEDEFAULT, placed ? desc.rect.height : CW_USEDEFAULT,
                                above_ ? main : nullptr, nullptr, GetModuleHandleW(nullptr), nullptr);
        if (!hwnd_) {
            error = std::format("Windows made no window (CreateWindowExW failed with {})", GetLastError());
            return false;
        }
        SetWindowLongPtrW(hwnd_, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(this));
        ImmAssociateContextEx(hwnd_, nullptr, 0);  // until a text has the keyboard
        if (placed) set_rect(desc.rect);
        if (!make_swapchain(error)) return false;
        ShowWindow(hwnd_, desc.focus ? SW_SHOWNORMAL : SW_SHOWNOACTIVATE);
        return true;
    }

    HWND hwnd() const { return hwnd_; }

    ToolWindowState state() const override {
        ToolWindowState out;
        out.minimized = IsIconic(hwnd_) != 0;
        out.rect = client_on_desktop(hwnd_);
        out.scale = static_cast<float>(window_dpi(hwnd_)) / 96.0f;
        out.framebufferWidth = out.rect.width;
        out.framebufferHeight = out.rect.height;
        out.focused = GetFocus() == hwnd_;
        out.covered = out.minimized || !IsWindowVisible(hwnd_);
        return out;
    }

    std::vector<ToolEvent> take_events() override { return std::exchange(events_, {}); }

    bool acquire(GfxSwapchain& out) override {
        const ToolWindowState now = state();
        if (!swapchain_ || now.covered || now.framebufferWidth <= 0 || now.framebufferHeight <= 0) return false;
        if (now.framebufferWidth != width_ || now.framebufferHeight != height_) {
            release_views();
            if (FAILED(swapchain_->ResizeBuffers(0, static_cast<UINT>(now.framebufferWidth),
                                                 static_cast<UINT>(now.framebufferHeight), DXGI_FORMAT_UNKNOWN, 0)))
                return false;
        }
        if (!rtv_ && !make_views(now.framebufferWidth, now.framebufferHeight)) return false;
        sg_swapchain sc{};
        sc.width = width_;
        sc.height = height_;
        sc.sample_count = samples_;
        sc.color_format = env_.defaults.color_format;
        sc.depth_format = env_.defaults.depth_format;
        sc.d3d11.render_view = msaaRtv_ ? msaaRtv_ : rtv_;
        sc.d3d11.resolve_view = msaaRtv_ ? rtv_ : nullptr;
        sc.d3d11.depth_stencil_view = dsv_;
        static_assert(sizeof(sc) <= sizeof(out.storage));
        std::memcpy(out.storage, &sc, sizeof(sc));
        return true;
    }

    bool present(bool wait) override {
        // S_OK and nothing else: DXGI_STATUS_OCCLUDED returns at once.
        return swapchain_ && swapchain_->Present(wait ? 1u : 0u, 0) == S_OK && wait;
    }

    std::size_t surface_bytes() const override {
        const std::size_t pixels = static_cast<std::size_t>(width_) * static_cast<std::size_t>(height_);
        const std::size_t color = env_.defaults.color_format == SG_PIXELFORMAT_RGBA16F ? 8u : 4u;
        const std::size_t samples = static_cast<std::size_t>(samples_);
        std::size_t each = pixels * color * buffers_;
        if (msaaRtv_) each += pixels * color * samples;
        if (dsv_) each += pixels * 8u * samples;  // D32_FLOAT_S8X24
        return each;
    }

    void set_title(std::string_view utf8) override { SetWindowTextW(hwnd_, wide(utf8).c_str()); }

    void set_rect(const DesktopRect& content) override {
        // The asked rectangle wins over the one a change of DPI suggests (WM_DPICHANGED, sent from inside
        // SetWindowPos when the move goes to another monitor).
        asking_ = true;
        const UINT before = window_dpi(hwnd_);
        place(content, before);
        const UINT after = window_dpi(hwnd_);
        if (after != before) place(content, after);  // the frame has another size there
        asking_ = false;
    }

    void raise() override {
        if (IsIconic(hwnd_)) ShowWindow(hwnd_, SW_RESTORE);
        SetForegroundWindow(hwnd_);
    }

    void set_cursor(AppCursor cursor) override {
        cursor_ = cursor;
        POINT p{};
        if (GetCursorPos(&p) && WindowFromPoint(p) == hwnd_) SetCursor(cursor_of(cursor_));
    }

    void set_text_input(bool wanted, const Rect& caret, bool cancel) override {
        if ((cancel || !wanted) && composing_) {
            if (HIMC himc = ImmGetContext(hwnd_)) {
                composing_ = false;
                ImmNotifyIME(himc, NI_COMPOSITIONSTR, CPS_CANCEL, 0);
                ImmReleaseContext(hwnd_, himc);
            }
        }
        if (wanted != textWanted_) {
            textWanted_ = wanted;
            ImmAssociateContextEx(hwnd_, nullptr, wanted ? static_cast<DWORD>(IACE_DEFAULT) : static_cast<DWORD>(0));
        }
        if (!wanted) return;
        const LONG x = to_long(caret.x), y = to_long(caret.y);
        const LONG h = std::max<LONG>(1, to_long(caret.h));
        if (HIMC himc = ImmGetContext(hwnd_)) {
            COMPOSITIONFORM comp{};
            comp.dwStyle = CFS_POINT;
            comp.ptCurrentPos.x = x;
            comp.ptCurrentPos.y = y;
            ImmSetCompositionWindow(himc, &comp);
            CANDIDATEFORM cand{};
            cand.dwStyle = CFS_EXCLUDE;
            cand.ptCurrentPos.x = x;
            cand.ptCurrentPos.y = y + h;
            cand.rcArea.left = x;
            cand.rcArea.top = y;
            cand.rcArea.right = x + std::max<LONG>(1, to_long(caret.w));
            cand.rcArea.bottom = y + h;
            ImmSetCandidateWindow(himc, &cand);
            ImmReleaseContext(hwnd_, himc);
        }
    }

    void set_icon(std::span<const std::uint8_t> rgba, int width, int height) override {
        if (width <= 0 || height <= 0 || width > 512 || height > 512 ||
            rgba.size() < static_cast<std::size_t>(width) * static_cast<std::size_t>(height) * 4)
            return;
        BITMAPV5HEADER header{};
        header.bV5Size = sizeof(header);
        header.bV5Width = width;
        header.bV5Height = -height;  // rows top to bottom
        header.bV5Planes = 1;
        header.bV5BitCount = 32;
        header.bV5Compression = BI_BITFIELDS;
        header.bV5RedMask = 0x00ff0000;
        header.bV5GreenMask = 0x0000ff00;
        header.bV5BlueMask = 0x000000ff;
        header.bV5AlphaMask = 0xff000000;
        void* bits = nullptr;
        HDC dc = GetDC(nullptr);
        HBITMAP color = CreateDIBSection(dc, reinterpret_cast<BITMAPINFO*>(&header), DIB_RGB_COLORS, &bits, nullptr, 0);
        ReleaseDC(nullptr, dc);
        HBITMAP mask = CreateBitmap(width, height, 1, 1, nullptr);
        if (color && mask && bits) {
            auto* out = static_cast<std::uint8_t*>(bits);
            for (std::size_t i = 0; i < static_cast<std::size_t>(width) * static_cast<std::size_t>(height); ++i) {
                out[i * 4 + 0] = rgba[i * 4 + 2];
                out[i * 4 + 1] = rgba[i * 4 + 1];
                out[i * 4 + 2] = rgba[i * 4 + 0];
                out[i * 4 + 3] = rgba[i * 4 + 3];
            }
            ICONINFO info{};
            info.fIcon = TRUE;
            info.hbmMask = mask;
            info.hbmColor = color;
            if (HICON made = CreateIconIndirect(&info)) {
                SendMessageW(hwnd_, WM_SETICON, ICON_BIG, reinterpret_cast<LPARAM>(made));
                SendMessageW(hwnd_, WM_SETICON, ICON_SMALL, reinterpret_cast<LPARAM>(made));
                if (icon_) DestroyIcon(icon_);
                icon_ = made;
            }
        }
        if (color) DeleteObject(color);
        if (mask) DeleteObject(mask);
    }

    void set_above_main(bool above) override {
        if (above == above_) return;
        above_ = above;
        HWND main = main_window_handle();
        // The task bar reads WS_EX_APPWINDOW when a window is shown: hidden and shown again.
        const bool shown = IsWindowVisible(hwnd_) != 0;
        const bool active = GetForegroundWindow() == hwnd_;
        if (shown) ShowWindow(hwnd_, SW_HIDE);
        SetWindowLongPtrW(hwnd_, GWLP_HWNDPARENT, reinterpret_cast<LONG_PTR>(above ? main : nullptr));
        const LONG_PTR ex = GetWindowLongPtrW(hwnd_, GWL_EXSTYLE);
        const LONG_PTR inTaskbar = WS_EX_APPWINDOW;
        SetWindowLongPtrW(hwnd_, GWL_EXSTYLE, above ? (ex & ~inTaskbar) : (ex | inTaskbar));
        SetWindowPos(hwnd_, above ? HWND_TOP : nullptr, 0, 0, 0, 0,
                     SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_FRAMECHANGED | (above ? 0u : SWP_NOZORDER));
        if (shown) ShowWindow(hwnd_, SW_SHOWNA);
        if (active) SetForegroundWindow(hwnd_);  // it had the keyboard: hiding gave it to another
    }

    static HWND main_window_handle() {
        void* window = nullptr;
        void* display = nullptr;
        return fa_sapp_native_window(&window, &display) ? static_cast<HWND>(window) : nullptr;
    }

    // The window procedure's work. True with `result`: handled here.
    bool handle(UINT message, WPARAM wparam, LPARAM lparam, LRESULT& result) {
        result = 0;
        switch (message) {
            case WM_CLOSE: push(ToolEvent::Type::CloseRequest); return true;
            case WM_SIZE:
            case WM_MOVE:
            case WM_SHOWWINDOW: push(ToolEvent::Type::Changed); return false;
            case WM_PAINT:
                ValidateRect(hwnd_, nullptr);
                push(ToolEvent::Type::Changed);
                return true;
            case WM_DPICHANGED: {
                const RECT* to = reinterpret_cast<const RECT*>(lparam);
                if (!asking_)
                    SetWindowPos(hwnd_, nullptr, static_cast<int>(to->left), static_cast<int>(to->top),
                                 static_cast<int>(to->right - to->left), static_cast<int>(to->bottom - to->top),
                                 SWP_NOZORDER | SWP_NOACTIVATE);
                push(ToolEvent::Type::Changed);
                return true;
            }
            case WM_GETMINMAXINFO: {
                const UINT dpi = window_dpi(hwnd_);
                const RECT r = framed(
                    {0, 0, MulDiv(minWidth_, static_cast<int>(dpi), 96), MulDiv(minHeight_, static_cast<int>(dpi), 96)},
                    WS_OVERLAPPEDWINDOW, 0, dpi);
                auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
                info->ptMinTrackSize.x = r.right - r.left;
                info->ptMinTrackSize.y = r.bottom - r.top;
                return true;
            }
            case WM_SETFOCUS: push(ToolEvent::Type::FocusIn); return false;
            case WM_KILLFOCUS: push(ToolEvent::Type::FocusOut); return false;
            case WM_ERASEBKGND: result = 1; return true;
            case WM_SETCURSOR:
                if (LOWORD(lparam) != HTCLIENT) return false;
                SetCursor(cursor_of(cursor_));
                result = TRUE;
                return true;
            case WM_MOUSEMOVE: {
                if (!tracking_) {
                    TRACKMOUSEEVENT track{sizeof(track), TME_LEAVE, hwnd_, 0};
                    tracking_ = TrackMouseEvent(&track) != 0;
                }
                pointer(ToolEvent::Type::PointerMove, lparam, 0);
                return true;
            }
            case WM_MOUSELEAVE:
                tracking_ = false;
                if (buttons_ == 0) push(ToolEvent::Type::PointerLeave);
                return true;
            case WM_LBUTTONDOWN:
            case WM_LBUTTONDBLCLK: button(0, true, lparam); return true;
            case WM_LBUTTONUP: button(0, false, lparam); return true;
            case WM_RBUTTONDOWN:
            case WM_RBUTTONDBLCLK: button(1, true, lparam); return true;
            case WM_RBUTTONUP: button(1, false, lparam); return true;
            case WM_MBUTTONDOWN:
            case WM_MBUTTONDBLCLK: button(2, true, lparam); return true;
            case WM_MBUTTONUP: button(2, false, lparam); return true;
            case WM_CAPTURECHANGED:
                // Taken away with a button held (a system dialog): the release will not come.
                // A release would be somewhere: a number dragged would jump there, and a tab would be dropped.
                if (buttons_ != 0) push(ToolEvent::Type::PointerCancel);
                buttons_ = 0;
                return true;
            case WM_MOUSEWHEEL:
            case WM_MOUSEHWHEEL: {
                POINT p{GET_X_LPARAM(lparam), GET_Y_LPARAM(lparam)};  // of the desktop
                ScreenToClient(hwnd_, &p);
                ToolEvent event;
                event.type = ToolEvent::Type::Wheel;
                event.x = static_cast<float>(p.x);
                event.y = static_cast<float>(p.y);
                const float notches = static_cast<float>(GET_WHEEL_DELTA_WPARAM(wparam)) / WHEEL_DELTA;
                if (message == WM_MOUSEWHEEL)
                    event.dy = -notches;
                else
                    event.dx = notches;
                event.modifiers = held_modifiers();
                push(std::move(event));
                return true;
            }
            case WM_KEYDOWN:
            case WM_SYSKEYDOWN: key(true, wparam, lparam); return message == WM_KEYDOWN;  // Alt+F4 stays the system's
            case WM_KEYUP:
            case WM_SYSKEYUP: key(false, wparam, lparam); return message == WM_KEYUP;
            case WM_SYSCOMMAND:
                // Alt or F10 alone would open a menu the window does not have and take the next key.
                return (wparam & 0xfff0) == SC_KEYMENU;
            case WM_CHAR: typed(static_cast<wchar_t>(wparam)); return true;
            case WM_IME_SETCONTEXT:  // the field draws the composition at its caret
                result =
                    DefWindowProcW(hwnd_, message, wparam, lparam & ~static_cast<LPARAM>(ISC_SHOWUICOMPOSITIONWINDOW));
                return true;
            case WM_IME_STARTCOMPOSITION: composing_ = true; return true;
            case WM_IME_COMPOSITION: composition(lparam); return true;
            case WM_IME_ENDCOMPOSITION:
                if (composing_) {
                    composing_ = false;
                    push(ToolEvent::Type::Composition);  // an empty one: dropped
                }
                return true;
            default: return false;
        }
    }

private:
    void place(const DesktopRect& content, UINT dpi) {
        const RECT r = framed(content, static_cast<DWORD>(GetWindowLongPtrW(hwnd_, GWL_STYLE)),
                              static_cast<DWORD>(GetWindowLongPtrW(hwnd_, GWL_EXSTYLE)), dpi);
        SetWindowPos(hwnd_, nullptr, static_cast<int>(r.left), static_cast<int>(r.top),
                     static_cast<int>(r.right - r.left), static_cast<int>(r.bottom - r.top),
                     SWP_NOZORDER | SWP_NOACTIVATE);
    }

    static LONG to_long(float v) {
        if (!std::isfinite(v)) return 0;
        return static_cast<LONG>(std::lround(std::clamp(v, -1.0e7f, 1.0e7f)));
    }

    void push(ToolEvent event) {
        const bool replaces = event.type == ToolEvent::Type::PointerMove || event.type == ToolEvent::Type::Changed;
        if (replaces && !events_.empty() && events_.back().type == event.type)
            events_.back() = std::move(event);
        else
            events_.push_back(std::move(event));
        app_note_event("toolwindow");
    }

    void push(ToolEvent::Type type) {
        ToolEvent event;
        event.type = type;
        push(std::move(event));
    }

    void pointer(ToolEvent::Type type, LPARAM lparam, int which) {
        ToolEvent event;
        event.type = type;
        event.x = static_cast<float>(GET_X_LPARAM(lparam));
        event.y = static_cast<float>(GET_Y_LPARAM(lparam));
        event.button = which;
        event.modifiers = held_modifiers();
        push(std::move(event));
    }

    // While a button is held the window keeps the pointer, so a drag that leaves it still reports.
    void button(int which, bool down, LPARAM lparam) {
        if (down) {
            if (buttons_ == 0) SetCapture(hwnd_);
            buttons_ |= 1u << which;
            pointer(ToolEvent::Type::PointerDown, lparam, which);
        } else {
            buttons_ &= ~(1u << which);
            pointer(ToolEvent::Type::PointerUp, lparam, which);
            if (buttons_ == 0) ReleaseCapture();
        }
    }

    void key(bool down, WPARAM wparam, LPARAM lparam) {
        if (wparam == VK_PROCESSKEY) return;  // the input method's
        const int code = fa_sapp_native_key(static_cast<int>(HIWORD(lparam) & 0x1FF));
        ToolEvent event;
        event.type = down ? ToolEvent::Type::KeyDown : ToolEvent::Type::KeyUp;
        event.key = key_from_sapp(code);
        event.menuKey = code == SAPP_KEYCODE_MENU;
        event.repeat = down && (lparam & 0x40000000) != 0;
        event.modifiers = held_modifiers();
        if (event.key != Key::Unknown || event.menuKey) push(std::move(event));
    }

    void typed(wchar_t unit) {
        if (unit >= 0xD800 && unit <= 0xDBFF) {
            highSurrogate_ = unit;
            return;
        }
        wchar_t units[2] = {unit, 0};
        int count = 1;
        if (unit >= 0xDC00 && unit <= 0xDFFF) {
            if (!highSurrogate_) return;
            units[0] = highSurrogate_;
            units[1] = unit;
            count = 2;
        }
        highSurrogate_ = 0;
        if (units[0] < 32 || units[0] == 127) return;  // control characters are keys
        ToolEvent event;
        event.type = ToolEvent::Type::Text;
        event.text = narrow(units, count);
        push(std::move(event));
    }

    std::wstring composition_string(HIMC himc, DWORD which) const {
        const LONG bytes = ImmGetCompositionStringW(himc, which, nullptr, 0);
        if (bytes <= 0 || bytes > kMaxCompositionBytes) return {};
        std::wstring out(static_cast<std::size_t>(bytes) / sizeof(wchar_t), L'\0');
        if (out.empty()) return out;
        const LONG got =
            ImmGetCompositionStringW(himc, which, out.data(), static_cast<DWORD>(out.size() * sizeof(wchar_t)));
        out.resize(got > 0 ? std::min(out.size(), static_cast<std::size_t>(got) / sizeof(wchar_t)) : 0);
        return out;
    }

    void composition(LPARAM flags) {
        HIMC himc = ImmGetContext(hwnd_);
        if (!himc) return;
        if (flags & GCS_RESULTSTR) {
            const std::wstring result = composition_string(himc, GCS_RESULTSTR);
            ToolEvent event;
            event.type = ToolEvent::Type::CompositionCommit;
            event.text = narrow(result.data(), static_cast<int>(result.size()));
            composing_ = false;
            push(std::move(event));
        }
        if (flags & GCS_COMPSTR) {
            const std::wstring text = composition_string(himc, GCS_COMPSTR);
            const LONG cursor = ImmGetCompositionStringW(himc, GCS_CURSORPOS, nullptr, 0);
            const std::u16string units16(text.begin(), text.end());
            ToolEvent event;
            event.type = ToolEvent::Type::Composition;
            event.text = narrow(text.data(), static_cast<int>(text.size()));
            event.caret =
                ime_text::utf16_range_to_cp(units16, static_cast<std::size_t>(std::max<LONG>(0, cursor)), 0).start;
            composing_ = !text.empty();
            push(std::move(event));
        }
        ImmReleaseContext(hwnd_, himc);
    }

    bool make_swapchain(std::string& error) {
        auto* device = static_cast<ID3D11Device*>(const_cast<void*>(env_.d3d11.device));
        IDXGIDevice* dxgi = nullptr;
        IDXGIAdapter* adapter = nullptr;
        IDXGIFactory2* factory = nullptr;
        if (SUCCEEDED(device->QueryInterface(__uuidof(IDXGIDevice), reinterpret_cast<void**>(&dxgi))) &&
            SUCCEEDED(dxgi->GetAdapter(&adapter)))
            adapter->GetParent(__uuidof(IDXGIFactory2), reinterpret_cast<void**>(&factory));
        HRESULT hr = E_NOINTERFACE;
        if (factory) {
            const DesktopRect client = client_on_desktop(hwnd_);
            DXGI_SWAP_CHAIN_DESC1 desc{};
            desc.Width = static_cast<UINT>(std::max(1, client.width));
            desc.Height = static_cast<UINT>(std::max(1, client.height));
            desc.Format = env_.defaults.color_format == SG_PIXELFORMAT_RGBA16F   ? DXGI_FORMAT_R16G16B16A16_FLOAT
                          : env_.defaults.color_format == SG_PIXELFORMAT_RGB10A2 ? DXGI_FORMAT_R10G10B10A2_UNORM
                                                                                 : DXGI_FORMAT_B8G8R8A8_UNORM;
            desc.SampleDesc.Count = 1;
            desc.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
            desc.BufferCount = 2;
            desc.Scaling = DXGI_SCALING_STRETCH;
            desc.SwapEffect = kFlipDiscard;
            buffers_ = 2;
            hr = factory->CreateSwapChainForHwnd(device, hwnd_, &desc, nullptr, nullptr, &swapchain_);
            if (FAILED(hr)) {  // before Windows 10
                desc.SwapEffect = DXGI_SWAP_EFFECT_DISCARD;
                desc.BufferCount = 1;
                buffers_ = 1;
                hr = factory->CreateSwapChainForHwnd(device, hwnd_, &desc, nullptr, nullptr, &swapchain_);
            }
            if (SUCCEEDED(hr)) factory->MakeWindowAssociation(hwnd_, DXGI_MWA_NO_ALT_ENTER | DXGI_MWA_NO_PRINT_SCREEN);
        }
        release(factory);
        release(adapter);
        release(dxgi);
        if (FAILED(hr)) {
            error = std::format("D3D11 made no swapchain for the window (0x{:08x})", static_cast<unsigned>(hr));
            return false;
        }
        return true;
    }

    bool make_views(int width, int height) {
        auto* device = static_cast<ID3D11Device*>(const_cast<void*>(env_.d3d11.device));
        ID3D11Texture2D* back = nullptr;
        if (FAILED(swapchain_->GetBuffer(0, __uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&back)))) return false;
        bool ok = SUCCEEDED(device->CreateRenderTargetView(back, nullptr, &rtv_));
        D3D11_TEXTURE2D_DESC desc{};
        back->GetDesc(&desc);
        release(back);
        samples_ = std::max(1, env_.defaults.sample_count);
        desc.SampleDesc.Count = static_cast<UINT>(samples_);
        desc.SampleDesc.Quality = samples_ > 1 ? static_cast<UINT>(D3D11_STANDARD_MULTISAMPLE_PATTERN) : 0u;
        desc.BindFlags = D3D11_BIND_RENDER_TARGET;
        desc.MiscFlags = 0;
        if (ok && samples_ > 1) {
            ID3D11Texture2D* msaa = nullptr;
            ok = SUCCEEDED(device->CreateTexture2D(&desc, nullptr, &msaa)) &&
                 SUCCEEDED(device->CreateRenderTargetView(msaa, nullptr, &msaaRtv_));
            release(msaa);  // the view holds it
        }
        if (ok && env_.defaults.depth_format != SG_PIXELFORMAT_NONE) {
            desc.Format = env_.defaults.depth_format == SG_PIXELFORMAT_DEPTH ? DXGI_FORMAT_D32_FLOAT
                                                                             : DXGI_FORMAT_D32_FLOAT_S8X24_UINT;
            desc.BindFlags = D3D11_BIND_DEPTH_STENCIL;
            ID3D11Texture2D* depth = nullptr;
            ok = SUCCEEDED(device->CreateTexture2D(&desc, nullptr, &depth)) &&
                 SUCCEEDED(device->CreateDepthStencilView(depth, nullptr, &dsv_));
            release(depth);
        }
        width_ = width;
        height_ = height;
        if (!ok) release_views();
        return ok;
    }

    // Nothing may hold the buffers when they are resized.
    void release_views() {
        if (env_.d3d11.device_context && rtv_) {
            auto* context = static_cast<ID3D11DeviceContext*>(const_cast<void*>(env_.d3d11.device_context));
            context->OMSetRenderTargets(0, nullptr, nullptr);
        }
        release(rtv_);
        release(msaaRtv_);
        release(dsv_);
        width_ = height_ = 0;
    }

    Registry registry_;
    sg_environment env_{};
    std::vector<ToolEvent> events_;
    HWND hwnd_ = nullptr;
    HICON icon_ = nullptr;
    IDXGISwapChain1* swapchain_ = nullptr;
    ID3D11RenderTargetView* rtv_ = nullptr;
    ID3D11RenderTargetView* msaaRtv_ = nullptr;
    ID3D11DepthStencilView* dsv_ = nullptr;
    int width_ = 0, height_ = 0, samples_ = 1;
    unsigned buffers_ = 2;
    int minWidth_ = 240, minHeight_ = 160;
    unsigned buttons_ = 0;
    wchar_t highSurrogate_ = 0;
    AppCursor cursor_ = AppCursor::Arrow;
    bool tracking_ = false;
    bool textWanted_ = false;
    bool composing_ = false;
    bool above_ = false;
    bool asking_ = false;  // set_rect is moving the window
};

LRESULT CALLBACK tool_window_proc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
    auto* window = reinterpret_cast<Win32ToolWindow*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
    LRESULT result = 0;
    if (window && window->handle(message, wparam, lparam, result)) return result;
    return DefWindowProcW(hwnd, message, wparam, lparam);
}

class Win32ToolWindowSystem final : public ToolWindowSystem {
public:
    explicit Win32ToolWindowSystem(HWND main) : main_(main) {}

    std::unique_ptr<ToolWindow> create(const ToolWindowDesc& desc, std::string& error) override {
        const sg_environment env = app_gfx_environment().get();
        if (!env.d3d11.device) {
            error = "there is no Direct3D 11 device to draw a second window with";
            return nullptr;
        }
        auto window = std::make_unique<Win32ToolWindow>(registry_, env);
        if (!window->open(desc, main_, error)) return nullptr;
        return window;
    }

    std::vector<ToolMonitor> monitors() const override {
        std::vector<ToolMonitor> out;
        EnumDisplayMonitors(
            nullptr, nullptr,
            [](HMONITOR monitor, HDC, LPRECT, LPARAM data) -> BOOL {
                MONITORINFOEXW info{};
                info.cbSize = sizeof(info);
                if (!GetMonitorInfoW(monitor, &info)) return TRUE;
                ToolMonitor m;
                m.name = narrow(info.szDevice, static_cast<int>(wcsnlen(info.szDevice, CCHDEVICENAME)));
                m.bounds = from_rect(info.rcMonitor);
                m.work = from_rect(info.rcWork);
                m.scale = static_cast<float>(monitor_dpi(monitor)) / 96.0f;
                m.unitsPerLogical = m.scale;
                m.primary = (info.dwFlags & MONITORINFOF_PRIMARY) != 0;
                reinterpret_cast<std::vector<ToolMonitor>*>(data)->push_back(std::move(m));
                return TRUE;
            },
            reinterpret_cast<LPARAM>(&out));
        return out;
    }

    ToolWindowState main_window() const override {
        ToolWindowState out;
        out.minimized = IsIconic(main_) != 0;
        out.rect = client_on_desktop(main_);
        out.framebufferWidth = sapp_width();
        out.framebufferHeight = sapp_height();
        out.scale = sapp_dpi_scale();
        out.focused = GetFocus() == main_;
        out.covered = out.minimized || !IsWindowVisible(main_);
        return out;
    }

    std::optional<Vec2> pointer() const override {
        POINT p{};
        if (!GetCursorPos(&p)) return std::nullopt;
        return Vec2{static_cast<float>(p.x), static_cast<float>(p.y)};
    }

    std::optional<const ToolWindow*> window_under_pointer() const override {
        POINT p{};
        if (!GetCursorPos(&p)) return std::nullopt;
        HWND under = WindowFromPoint(p);
        if (under) under = GetAncestor(under, GA_ROOT);
        if (under == main_) return static_cast<const ToolWindow*>(nullptr);
        for (const Win32ToolWindow* w : *registry_)
            if (w->hwnd() == under) return static_cast<const ToolWindow*>(w);
        return std::nullopt;
    }

    void raise_main() override {
        if (IsIconic(main_)) ShowWindow(main_, SW_RESTORE);
        SetForegroundWindow(main_);
    }

private:
    HWND main_;
    Registry registry_ = std::make_shared<std::vector<Win32ToolWindow*>>();
};

}  // namespace

namespace detail {

std::unique_ptr<ToolWindowSystem> native_tool_windows(std::string& why) {
    HWND main = sapp_isvalid() ? Win32ToolWindow::main_window_handle() : nullptr;
    if (!main) {
        why = "Panels stay docked: there is no window to open others beside.";
        return nullptr;
    }
    if (app_window_presenter() == WindowPresenter::Device) {
        why = "Panels stay docked: windows of their own need the Direct3D 11 renderer.";
        return nullptr;
    }
    WNDCLASSEXW wc{};
    wc.cbSize = sizeof(wc);
    wc.style = CS_DBLCLKS;
    wc.lpfnWndProc = tool_window_proc;
    wc.hInstance = GetModuleHandleW(nullptr);
    wc.lpszClassName = kClass;
    if (!RegisterClassExW(&wc) && GetLastError() != ERROR_CLASS_ALREADY_EXISTS) {
        why = "Panels stay docked: Windows registered no window class for them.";
        return nullptr;
    }
    return std::make_unique<Win32ToolWindowSystem>(main);
}

}  // namespace detail
}  // namespace fa

#else

namespace fa::detail {
std::unique_ptr<ToolWindowSystem> native_tool_windows(std::string& why) {
    why = "Panels stay docked: windows of their own need the Direct3D 11 renderer.";
    return nullptr;
}
}  // namespace fa::detail

#endif
