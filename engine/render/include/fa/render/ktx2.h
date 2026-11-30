// KTX2 textures on the CPU (no GPU): what an export writes as the compressed twin of a texture (docs/ASSETS.md, "Textures").
#pragma once

#include <cstddef>
#include <cstdint>
#include <string_view>

#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

// Decodes the first (largest) mip level of a KTX2 file (Basis Universal, UASTC or ETC1S, one 2D texture) to RGBA8. The
// renderer transcodes to the block format the GPU samples instead; this is for tools, tests and anything that has to
// look at the pixels. Every damaged, truncated or unsupported file is an error that says so, and so is one whose header
// claims more than `limits` allow (maxImageSide, maxImagePixels, and maxDecompressedBytes for the bytes of its mip levels,
// fa/core/import_limits.h), checked before anything is allocated: never a crash. `file` names the texture in that error.
Result<Image> decode_ktx2(const std::uint8_t* data, std::size_t size, const ImportLimits& limits = {},
                          std::string_view file = {});

}  // namespace fa
