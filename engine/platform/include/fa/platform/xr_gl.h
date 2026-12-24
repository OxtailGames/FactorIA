// What a headset session needs to know of the OpenGL context current on this thread (XR_KHR_opengl_enable): the
// XrGraphicsBindingOpenGL* structure of the window system.
#pragma once

#include "fa/core/types.h"
#include "fa/platform/openxr_graphics.h"

namespace fa::xr {

struct GlBinding {
    openxr::XrGraphicsBindingOpenGLWin32KHR win32{};
    openxr::XrGraphicsBindingOpenGLXlibKHR xlib{};
};

// The binding of the current context, filled into `storage` (which has to live as long as the session): on Windows the
// device context and the context of WGL, on Linux those of GLX. An error on other systems, without a current context,
// and with an EGL context (only X11's GLX has a binding here).
Result<const void*> gl_binding(GlBinding& storage);

}  // namespace fa::xr
