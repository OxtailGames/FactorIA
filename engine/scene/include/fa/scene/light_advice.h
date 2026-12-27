// What a scene's indirect light is set up to do and cannot (docs/rendering/RENDERING_PROBE_VOLUMES.md, "Advice"): read by
// project.validate and render.light_probes. It reads the scene and the header of its .probes file, no GPU.
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <vector>

#include "fa/scene/world.h"

namespace fa {

struct LightAdvice {
    std::string entity;  // its id
    std::string message;
    std::string hint;  // names the command that fixes it
};

// The probe blocks the largest graphics preset holds on the GPU: what project.validate measures a bake against.
inline constexpr std::uint64_t kProbeVolumeMostBlocks = 8192;

// The probes (one block of the GPU pool each) the volumes of the world's .probes file hold; 0 without a file.
std::uint64_t baked_probe_blocks(const World& world);

// Advice about the Light, ProbeVolume, RealtimeGI and TimeOfDay components of `world`, in a fixed order. `maxBlocks`: the
// probe blocks the GPU holds (the graphics preset's probeVolumeBlocks, or kProbeVolumeMostBlocks). A scene with nothing
// wrong, or with none of these components, gives an empty list. Fields a volume cannot be used with give one item.
// `placedProbes`: the probes the volumes hold, for a caller that already placed them (the renderer); without it a volume
// captured while the game runs is placed here, which walks the scene's geometry.
std::vector<LightAdvice> light_advice(World& world, std::uint64_t maxBlocks = kProbeVolumeMostBlocks,
                                      std::optional<std::uint64_t> placedProbes = std::nullopt);

}  // namespace fa
