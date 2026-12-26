// Reading back what a window of fa_toolui_windows shows. Only Metal for now; elsewhere there are no pictures.
#pragma once

#include "fa/core/image.h"

namespace toolui_demo {

#if defined(__APPLE__)
void allow_capture();  // every window of the program, from its next drawable
// After the frame's commit, within the same frame callback.
bool read_drawable(const void* drawable, const void* queue, fa::Image& out);
#else
inline void allow_capture() {}
inline bool read_drawable(const void*, const void*, fa::Image&) { return false; }
#endif

}  // namespace toolui_demo
