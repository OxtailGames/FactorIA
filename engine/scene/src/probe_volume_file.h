// The volume part of a version 2 .probes file (light_probes.cpp writes and reads the rest; docs/rendering/RENDERING_PROBE_VOLUMES.md
// describes the layout).
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/scene/probe_volume.h"

namespace fa::probe_file {

// Appends the directory of the volumes and then their chunks to `out`, and writes the size of everything before the first chunk
// as a little-endian u64 at `out[headerSizeAt]`. A volume that is not consistent() is left out, and counted out of the u32 at
// `out[countAt]`.
void write_volumes(std::vector<std::uint8_t>& out, const std::vector<ProbeVolumeData>& volumes, std::size_t countAt,
                   std::size_t headerSizeAt);

// Reads `count` volumes whose directory starts at `at`; their chunks fill a file of `fileBytes` from `headerBytes` to its
// end. `data` holds `size` bytes of it: the whole file, or with `directoryOnly` at least the first `headerBytes`, and then
// the volumes come with their chunk list and no brick or probe.
Result<std::vector<ProbeVolumeData>> read_volumes(const std::uint8_t* data, std::size_t size, std::size_t at,
                                                  std::uint32_t count, std::uint64_t headerBytes,
                                                  std::uint64_t fileBytes, bool directoryOnly, const std::string& file);

}  // namespace fa::probe_file
