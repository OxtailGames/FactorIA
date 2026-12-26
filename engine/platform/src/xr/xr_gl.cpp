// The OpenGL context current on the thread: of WGL or GLX asked at run time (no link to either), of EGL on Android.
#include "fa/platform/xr_gl.h"

#if defined(_WIN32)
#if !defined(NOMINMAX)
#define NOMINMAX
#endif
#if !defined(WIN32_LEAN_AND_MEAN)
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#elif defined(__ANDROID__)
#include <EGL/egl.h>
#elif defined(__linux__)
#include <dlfcn.h>
#endif

namespace fa::xr {

using namespace openxr;

#if defined(_WIN32)

Result<const void*> gl_binding(GlBinding& storage) {
    const HMODULE gl = GetModuleHandleW(L"opengl32.dll");
    using GetDc = HDC(WINAPI*)();
    using GetContext = HGLRC(WINAPI*)();
    const auto getDc =
        gl ? reinterpret_cast<GetDc>(reinterpret_cast<void*>(GetProcAddress(gl, "wglGetCurrentDC"))) : nullptr;
    const auto getContext =
        gl ? reinterpret_cast<GetContext>(reinterpret_cast<void*>(GetProcAddress(gl, "wglGetCurrentContext")))
           : nullptr;
    const HDC dc = getDc ? getDc() : nullptr;
    const HGLRC context = getContext ? getContext() : nullptr;
    if (!dc || !context)
        return Error{"there is no OpenGL context on this thread to give the headset",
                     "a headset needs the game's window"};
    storage.win32 = {};
    storage.win32.type = XR_TYPE_GRAPHICS_BINDING_OPENGL_WIN32_KHR;
    storage.win32.hDC = dc;
    storage.win32.hGLRC = context;
    return static_cast<const void*>(&storage.win32);
}

#elif defined(__linux__) && !defined(__ANDROID__)

namespace {

// GLX, as far as it is used here: its Display, its handles and the two tokens (GLX/glx.h).
constexpr int kGlxFbconfigId = 0x8013;
constexpr int kGlxVisualId = 0x800B;
constexpr int kNone = 0;
constexpr int kGlxScreen = 0x800C;

template <typename F>
F glx(void* library, const char* name) {
    return reinterpret_cast<F>(dlsym(library, name));
}

}  // namespace

Result<const void*> gl_binding(GlBinding& storage) {
    const Error none{"there is no GLX context on this thread to give the headset",
                     "a headset needs the game's window on X11 (an EGL or Wayland context cannot be given to it)"};
    // RTLD_NOLOAD: a process that draws with GLX has the library already; nothing new is loaded.
    void* library = dlopen("libGL.so.1", RTLD_LAZY | RTLD_NOLOAD);
    if (!library) library = dlopen("libGLX.so.0", RTLD_LAZY | RTLD_NOLOAD);
    if (!library) return none;
    const auto display = glx<void* (*)()>(library, "glXGetCurrentDisplay");
    const auto drawable = glx<unsigned long (*)()>(library, "glXGetCurrentDrawable");
    const auto context = glx<void* (*)()>(library, "glXGetCurrentContext");
    const auto query = glx<int (*)(void*, void*, int, int*)>(library, "glXQueryContext");
    const auto choose = glx<void** (*)(void*, int, const int*, int*)>(library, "glXChooseFBConfig");
    const auto attribute = glx<int (*)(void*, void*, int, int*)>(library, "glXGetFBConfigAttrib");
    dlclose(library);  // the reference RTLD_NOLOAD took
    if (!display || !drawable || !context || !query || !choose || !attribute) return none;
    void* const dpy = display();
    void* const ctx = context();
    if (!dpy || !ctx) return none;
    int id = 0, screen = 0;
    if (query(dpy, ctx, kGlxFbconfigId, &id) != 0 || query(dpy, ctx, kGlxScreen, &screen) != 0) return none;
    const int wanted[] = {kGlxFbconfigId, id, kNone};
    int count = 0;
    void** configs = choose(dpy, screen, wanted, &count);
    if (!configs || count < 1) return none;
    // The array is Xlib's to free (XFree); it is a few pointers, once per session.
    void* const config = configs[0];
    if (void* x11 = dlopen("libX11.so.6", RTLD_LAZY | RTLD_NOLOAD)) {
        if (const auto xfree = glx<int (*)(void*)>(x11, "XFree")) xfree(configs);
        dlclose(x11);
    }
    int visual = 0;
    if (attribute(dpy, config, kGlxVisualId, &visual) != 0) return none;
    storage.xlib = {};
    storage.xlib.type = XR_TYPE_GRAPHICS_BINDING_OPENGL_XLIB_KHR;
    storage.xlib.xDisplay = dpy;
    storage.xlib.visualid = static_cast<std::uint32_t>(visual);
    storage.xlib.glxFBConfig = config;
    storage.xlib.glxDrawable = drawable();
    storage.xlib.glxContext = ctx;
    return static_cast<const void*>(&storage.xlib);
}

#elif defined(__ANDROID__)

Result<const void*> gl_binding(GlBinding& storage) {
    const EGLDisplay display = eglGetCurrentDisplay();
    const EGLContext context = eglGetCurrentContext();
    const Error none{"there is no OpenGL ES context on this thread to give the headset",
                     "a headset needs the game's window"};
    if (display == EGL_NO_DISPLAY || context == EGL_NO_CONTEXT) return none;
    // The context's config: its id, and the config of that id.
    EGLint id = 0;
    if (!eglQueryContext(display, context, EGL_CONFIG_ID, &id)) return none;
    const EGLint wanted[] = {EGL_CONFIG_ID, id, EGL_NONE};
    EGLConfig config = nullptr;
    EGLint count = 0;
    if (!eglChooseConfig(display, wanted, &config, 1, &count) || count < 1) return none;
    storage.android = {XR_TYPE_GRAPHICS_BINDING_OPENGL_ES_ANDROID_KHR, nullptr, display, config, context};
    return static_cast<const void*>(&storage.android);
}

#else

Result<const void*> gl_binding(GlBinding& storage) {
    (void)storage;
    return Error{"a headset session with OpenGL is not supported on this system",
                 "use it on Windows, Linux or Android"};
}

#endif

}  // namespace fa::xr
