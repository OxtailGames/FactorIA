// Uncompressed KTX2 levels (fa/core/ktx2_file.h) as the texture the renderer uploads.
#pragma once

#include <utility>

#include "fa/core/ktx2_file.h"
#include "render_internal.h"

namespace fa::render {

inline Result<TranscodedTexture> read_raw_texture(const Ktx2Reader& read, const Ktx2Info& info, int first,
                                                  const ImportLimits& limits, std::string_view name) {
    auto pixels = read_raw_levels(read, info, first, limits, name);
    if (!pixels) return pixels.error();
    TranscodedTexture out;
    out.width = pixels->width;
    out.height = pixels->height;
    out.format = gpu::PixelFormat::Rgba8;
    out.levels = std::move(pixels->levels);
    out.smallest = std::move(pixels->smallest);
    return out;
}

}  // namespace fa::render
