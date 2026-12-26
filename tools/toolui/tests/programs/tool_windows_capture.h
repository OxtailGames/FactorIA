// Reading back what a window of fa_toolui_windows shows. Only Metal for now; elsewhere there are no pictures.
#pragma once

#include <cstdint>

#include "fa/core/image.h"

namespace toolui_demo {

#if defined(__APPLE__)
void allow_capture();  // every window of the program, from its next drawable
// After the frame's commit, within the same frame callback.
bool read_drawable(const void* drawable, const void* queue, fa::Image& out);
std::uint64_t gpu_bytes();   // what Metal counts as allocated by this process on the device
int system_windows();        // the windows AppKit still lists, closed ones it has not freed included
#else
inline void allow_capture() {}
inline bool read_drawable(const void*, const void*, fa::Image&) { return false; }
inline std::uint64_t gpu_bytes() { return 0; }
inline int system_windows() { return 0; }
#endif

}  // namespace toolui_demo
