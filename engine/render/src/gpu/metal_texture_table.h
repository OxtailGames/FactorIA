// The texture table of the sokol device on Metal (M125; gpu/device.h, "texture table"): an argument buffer of one
// MTLResourceID per slot that a compute kernel declares at buffer(kMslTextureTableIndex), written and bound by hand on
// sokol's compute encoder (sokol_gfx binds at most 32 views and knows no argument buffer). It needs argument buffers
// tier 2 (Apple6 and later, Mac2): an array of textures indexed by a number read at run time.
#pragma once

#include <cstdint>
#include <memory>
#include <span>
#include <string>

#include "gpu/device.h"

namespace fa::gpu {

class MetalTextureTable {
public:
    // Whether this MTLDevice (NativeDevice::device) and this OS can; false + one sentence in `why`.
    static bool supported(const void* mtlDevice, std::string* why);
    // Null when supported() is false.
    static std::unique_ptr<MetalTextureTable> create(const void* mtlDevice);
    ~MetalTextureTable();
    MetalTextureTable(const MetalTextureTable&) = delete;
    MetalTextureTable& operator=(const MetalTextureTable&) = delete;

    // The slot of a live texture view of a whole single-sampled 2D colour image, given on the first ask;
    // kNoBindlessIndex for anything else and when the table is full. `frame` is the device's commit count.
    std::uint32_t index(View view, std::uint64_t frame);
    // The view is gone: its slot is given out again only once no frame in flight can still read it.
    void forget_view(View view, std::uint64_t frame);
    // Writes this frame's argument buffer, binds it on sokol's open compute encoder and makes the textures of `used`
    // resident. False when there is no encoder or no memory for the buffer (the caller skips the dispatch).
    bool bind(std::span<const View> used, std::uint64_t frame);

private:
    MetalTextureTable();
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa::gpu
