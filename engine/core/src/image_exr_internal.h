// What the files of the OpenEXR codec share (image_exr.cpp, image_exr_codecs.cpp, image_exr_write.cpp).
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <vector>

namespace fa::exr {

inline constexpr std::uint32_t kMagic = 20000630u;

// The flags of the version field (the low byte is the version, 2).
inline constexpr std::uint32_t kFlagTiled = 0x200;
inline constexpr std::uint32_t kFlagLongNames = 0x400;
inline constexpr std::uint32_t kFlagDeep = 0x800;
inline constexpr std::uint32_t kFlagMultipart = 0x1000;

enum PixelType : int { kUint = 0, kHalf = 1, kFloat = 2 };
inline int bytes_of(int pixelType) { return pixelType == kHalf ? 2 : 4; }

// One channel of one chunk, in file order: `nx` samples on each of its `ny` lines; a line holds it only when its y is a
// multiple of `ySampling`.
struct ChunkChannel {
    int type = kHalf;
    int nx = 0;
    int ny = 0;
    int ySampling = 1;
};

// The layout of an uncompressed chunk: `lines` lines from y = firstY, each the samples of every channel that has that
// line, little-endian.
struct ChunkShape {
    std::span<const ChunkChannel> channels;
    int firstY = 0;
    int lines = 0;
};

// The decoders write exactly out.size() bytes (the size of the uncompressed chunk, which the caller has computed from
// `shape` and capped) or return false with a short reason in `why`. They never read past `data`.
bool rle_decode(const std::uint8_t* data, std::size_t size, std::span<std::uint8_t> out, std::string& why);
bool zip_decode(const std::uint8_t* data, std::size_t size, std::span<std::uint8_t> out, std::string& why);
bool pxr24_decode(const std::uint8_t* data, std::size_t size, const ChunkShape& shape, std::span<std::uint8_t> out,
                  std::string& why);
bool piz_decode(const std::uint8_t* data, std::size_t size, const ChunkShape& shape, std::span<std::uint8_t> out,
                std::string& why);
// RLE and ZIP store the bytes split in two halves (the even ones, then the odd ones) as differences; these two do and
// undo that step.
std::vector<std::uint8_t> predict(std::span<const std::uint8_t> raw);
void unpredict(std::span<const std::uint8_t> filtered, std::span<std::uint8_t> out);
std::vector<std::uint8_t> rle_encode(std::span<const std::uint8_t> data);

float half_to_float(std::uint16_t half);
// Round to nearest, ties to even. NaN gives 0; a value too big for a half (and an infinity) the largest half.
std::uint16_t float_to_half(float value);

inline std::uint32_t load_u32(const std::uint8_t* p) {
    return std::uint32_t(p[0]) | (std::uint32_t(p[1]) << 8) | (std::uint32_t(p[2]) << 16) | (std::uint32_t(p[3]) << 24);
}
inline std::uint16_t load_u16(const std::uint8_t* p) { return std::uint16_t(p[0] | (p[1] << 8)); }

}  // namespace fa::exr
