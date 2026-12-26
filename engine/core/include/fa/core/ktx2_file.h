// KTX2 files read a level at a time (texture streaming, docs/assets/ASSETS_STREAMING.md): the header and level index of a
// file, the levels of an uncompressed one, the writer of those, and a smaller Basis file that holds only the levels asked
// for. No Basis Universal code here: transcoding is fa/render/ktx2.h.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

// Gives the `size` bytes at `offset` of one file (any thread). Fewer bytes than asked means the file ends there.
using Ktx2Reader = std::function<Result<std::vector<std::uint8_t>>(std::uint64_t offset, std::uint64_t size)>;
// A reader of a project file (fs::read_range: loose files and packs) and one over bytes already in memory.
Ktx2Reader ktx2_file_reader(std::string path);
Ktx2Reader ktx2_memory_reader(const std::uint8_t* data, std::size_t size);

struct Ktx2Info {
    struct Level {
        std::uint64_t offset = 0, length = 0, unpacked = 0;
    };
    int width = 0, height = 0;
    std::uint32_t vkFormat = 0;  // 0: Basis Universal (UASTC, ETC1S); 37 / 43: RGBA8 (43 = sRGB)
    std::uint32_t scheme = 0;    // supercompression: 0 none, 1 BasisLZ, 2 zstd
    std::uint64_t fileSize = 0;
    std::vector<Level> levels;  // largest first
    std::uint32_t dfdOffset = 0, dfdLength = 0;
    std::uint64_t sgdOffset = 0, sgdLength = 0;
    std::string source;  // the value of the "faSource" key, when there is one
    bool raw() const { return vkFormat == 37 || vkFormat == 43; }
    bool srgb() const { return vkFormat == 43; }
};

// The levels of an uncompressed file as RGBA8 pixels, largest first; `width` x `height` is the size of levels[0].
struct Ktx2Pixels {
    int width = 0, height = 0;
    std::vector<std::vector<std::uint8_t>> levels;
    Image smallest;  // the last of them when it is at most 64 pixels on a side (for the average colour), else empty
};
// The levels of a whole mip chain of a picture, as mip_chain makes it.
inline int full_mip_levels(int width, int height) {
    int levels = 1;
    for (int side = width > height ? width : height; side > 1 && levels < 16; side /= 2) ++levels;
    return levels;
}
// True for bytes that start as an uncompressed RGBA8 KTX2 file does (identifier and vkFormat).
bool is_raw_ktx2(const std::uint8_t* data, std::size_t size);
// True when the player can read the twin `file`: it exists, and it is uncompressed RGBA8 (no Basis code needed) or the
// player has Feature::KTX2. Safe from any thread.
bool usable_texture_twin(const std::string& file);
// The whole picture (level 0) of an uncompressed file in memory.
Result<Image> decode_raw_ktx2(const std::uint8_t* data, std::size_t size, const ImportLimits& limits,
                              std::string_view name);
// The header, level index and note of a file of `fileSize` bytes. Every size and offset is checked against the file and
// the import limits before anything is allocated for it. `name`: what the user knows the texture by.
Result<Ktx2Info> read_ktx2_info(const Ktx2Reader& read, std::uint64_t fileSize, const ImportLimits& limits,
                                std::string_view name);
// Levels [first, end) of an uncompressed file as RGBA8 pixels of the size of level `first` (info.levels and on).
Result<Ktx2Pixels> read_raw_levels(const Ktx2Reader& read, const Ktx2Info& info, int first,
                                          const ImportLimits& limits, std::string_view name);
// A whole KTX2 file that holds only levels [first, end) of a Basis file: what transcode_ktx2_as reads.
Result<std::vector<std::uint8_t>> slice_ktx2(const Ktx2Reader& read, const Ktx2Info& info, int first,
                                             std::string_view name);

struct RawKtx2Options {
    bool srgb = false;   // the pixels are sRGB encoded colours (vkFormat R8G8B8A8_SRGB, else UNORM)
    bool zstd = true;    // each level packed with zstd (KTX2 supercompression scheme 2)
    std::string source;  // stored as the "faSource" key, to tell what the file was made from
};
// A KTX2 file of RGBA8 pixels holding `chain` (a mip_chain: level i is half level i-1).
Result<std::vector<std::uint8_t>> encode_ktx2_rgba(const std::vector<Image>& chain, const RawKtx2Options& options = {});
// The file that holds the picture at `path`: `path` itself when it exists, else its uncompressed KTX2 twin when an
// export replaced it by one, else `path` (so the caller reports it missing under its own name). Safe from any thread.
std::string picture_file(std::string_view path);

}  // namespace fa
