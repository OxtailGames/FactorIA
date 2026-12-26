// What a ray hit of a custom material and the pass that runs its surface() agree on (docs/design/ARCHITECTURE_RT_SCENE.md,
// "Custom materials at a hit"). The kernels write one record per pixel (rt_custom.msli / .hlsli), the material's compute
// shader (tools/common/src/shaders_generate_rt.cpp) reads it and writes the surface back.
#pragma once

#include <cstdint>
#include <string_view>

namespace fa::render {

// A material twin with this suffix on its dialect ("metal_macos.rt") is the compute shader of its surface() at a hit;
// an export writes it as "<material>.<dialect>.rt.shader".
inline constexpr const char* kRtCustomDialectSuffix = ".rt";
// The twin's "rtSurface": a change of the record layout or of the bindings below bumps it.
inline constexpr int kRtCustomTwinVersion = 1;
// Words (uint) of one hit record. The hit buffer is `capacity` words with the material slot + 1 of each pixel (0 = no
// custom hit), `capacity` records of this many words, `capacity` words listing the pixels with a hit and the arguments
// of the indirect dispatches (rt_custom.hlsli, rt_custom_args_at).
inline constexpr std::uint32_t kRtCustomRecordWords = 26;
// The threads of a group of a material pass and of the resolve.
inline constexpr std::uint32_t kRtCustomGroupSize = 64;
// The most passes of a frame (maxCustomMaterials). The arguments are four words for the resolve, then four for each
// pass: thread groups x, y, z and, in the resolve's, the pixels listed.
inline constexpr std::uint32_t kRtCustomMaxSlots = 32;
inline constexpr std::uint32_t kRtCustomArgWords = 4;
// Where the limit ranks a material that had a pass in the last plan: a newcomer takes its place only when it is nearer
// than this, so two materials at about the same distance do not swap (and flicker) while the camera moves.
constexpr float rt_custom_rank(float distance, bool hadPass) {
    return hadPass ? distance * 0.8f - 0.5f : distance;
}
// The first word of the list and of the arguments of a buffer for `capacity` pixels.
constexpr std::uint64_t rt_custom_list_at(std::uint64_t capacity) {
    return capacity * (1 + std::uint64_t(kRtCustomRecordWords));
}
constexpr std::uint64_t rt_custom_args_at(std::uint64_t capacity) {
    return capacity * (2 + std::uint64_t(kRtCustomRecordWords));
}
// The byte offset of the dispatch arguments of `entry`: 0 the resolve, 1.. the passes.
constexpr std::uint64_t rt_custom_args_offset(std::uint64_t capacity, std::uint32_t entry) {
    return (rt_custom_args_at(capacity) + std::uint64_t(entry) * kRtCustomArgWords) * 4;
}
constexpr std::uint64_t rt_custom_hit_bytes(std::uint64_t capacity) {
    return (rt_custom_args_at(capacity) + std::uint64_t(kRtCustomMaxSlots + 1) * kRtCustomArgWords) * 4;
}
// The `_custom` kernels trace a band of image rows at a time, so the hit buffer holds no more than this.
inline constexpr std::uint64_t kRtCustomBandBytes = 32ull << 20;
// The constants of a band (rt_custom.hlsli and .msli, `// BEGIN RtCustomBand`).
struct RtCustomBand {
    std::uint32_t rowStart = 0;  // the first image row of the band
    std::uint32_t rowCount = 0;  // its rows: a multiple of 8 except in the last band
    std::uint32_t phase = 0;     // 2: empty the list, 0: trace and record, 1: light the records
    std::uint32_t capacity = 0;  // records of the buffer in use: width x rowCount
};
static_assert(sizeof(RtCustomBand) == 16);
inline constexpr std::string_view kRtCustomBandNames[] = {"rowStart", "rowCount", "phase", "capacity"};
// The rows of a band of an image `width` x `height`.
constexpr std::uint32_t rt_custom_band_rows(std::uint32_t width, std::uint32_t height) {
    const std::uint64_t recordBytes = (2 + std::uint64_t(kRtCustomRecordWords)) * 4;
    std::uint64_t rows = kRtCustomBandBytes / (recordBytes * (width ? width : 1)) / 8 * 8;
    rows = rows < 8 ? 8 : rows;
    return std::uint32_t(rows < height ? rows : height);
}

}  // namespace fa::render
