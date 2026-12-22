// What the device checks before an asset from the computer takes the place of the one it has.
#pragma once

#include <cstdint>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa::live {

// Reads `bytes` as the player would read a file called `path`: pictures, sounds, glTF models, fonts, compiled shaders and
// JSON assets are decoded whole; other kinds pass. A glTF with external buffers reads them through fa::fs, so put those
// in place first. `limits`: the project's importLimits.
Result<void> check_asset(std::string_view path, const std::vector<std::uint8_t>& bytes, const ImportLimits& limits);

}  // namespace fa::live
