// The page file of a virtual texture (.fvt, docs/assets/ASSETS_VIRTUAL_TEXTURES.md): every mip level of one big picture cut
// into pages of 128 x 128 texels, each stored with a border of 4 texels of its neighbours (the picture repeats), a directory
// at the front so one page is one range read. Written by the dev cache and by exports, read by the renderer.
//
// Why a border of 4: a bilinear tap reaches half a texel out of the page and 4x anisotropy, whose level comes from the short
// axis, reaches 2 more; 4 covers both and keeps the page (136) a multiple of the 4x4 block of compressed formats.
//
// Layout (little-endian): "FAVT", u32 version, u32 width, u32 height, u32 encoding, u32 flags (1: sRGB), u32 noteLength,
// u32 pageCount; the note; pageCount entries of (u64 offset, u32 length), level 0 first, row-major inside a level; the pages.
#pragma once

#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/ktx2_file.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr int kVtPageSize = 128;                            // texels of the picture a page holds, each way
inline constexpr int kVtBorder = 4;                                // texels of the neighbours around them
inline constexpr int kVtPageTexels = kVtPageSize + 2 * kVtBorder;  // side of a stored page
inline constexpr std::size_t kVtPageBytes = std::size_t(kVtPageTexels) * kVtPageTexels * 4;  // one page as RGBA8
inline constexpr int kVtMaxSide = 32768;                                                     // of the whole picture
inline constexpr const char* kVirtualTextureExtension = ".fvt";

enum class VtEncoding : std::uint32_t {
    Rgba8Zstd = 0,  // RGBA8 pixels packed with zstd (the dev cache, and exports without texture compression)
    Ktx2 = 1,       // one small Basis Universal KTX2 file a page, transcoded to the GPU's block format when loaded
};

// The levels and pages of a picture: level L is max(1, side >> L) on each side (as mip_chain halves it); the last level is
// the first that fits in one page.
struct VtGeometry {
    int width = 0, height = 0;
    int levels() const;
    int level_width(int level) const { return width >> level > 1 ? width >> level : 1; }
    int level_height(int level) const { return height >> level > 1 ? height >> level : 1; }
    int pages_x(int level) const { return (level_width(level) + kVtPageSize - 1) / kVtPageSize; }
    int pages_y(int level) const { return (level_height(level) + kVtPageSize - 1) / kVtPageSize; }
    int first_page(int level) const;  // the index of page (0, 0) of a level
    int page_count() const { return first_page(levels()); }
    int page_index(int level, int x, int y) const { return first_page(level) + y * pages_x(level) + x; }
};

struct VtInfo : VtGeometry {
    VtEncoding encoding = VtEncoding::Rgba8Zstd;
    bool srgb = false;
    std::string source;  // what the file was made from (tells a stale cache file apart)
    struct Page {
        std::uint64_t offset = 0;
        std::uint32_t length = 0;
    };
    std::vector<Page> pages;  // page_count() of them
};

// The header, note and directory of a file of `fileSize` bytes. Every size and offset is checked against the file before
// anything is allocated for it. `name`: what the user knows the texture by.
Result<VtInfo> read_vt_info(const Ktx2Reader& read, std::uint64_t fileSize, std::string_view name);
// Page `index` of the file: kVtPageBytes of RGBA8 (Rgba8Zstd), or the bytes of its KTX2 file (Ktx2). Any thread.
Result<std::vector<std::uint8_t>> read_vt_page(const Ktx2Reader& read, const VtInfo& info, int index,
                                               std::string_view name);

// Row `y` of the picture (width * 4 bytes of RGBA8) into `out`; asked for once each, in order from 0.
using VtRowSource = std::function<Result<void>(int y, std::uint8_t* out)>;
// The bytes a page of kVtPageBytes of RGBA8 is stored as. Called from job threads.
using VtPageEncoder = std::function<Result<std::vector<std::uint8_t>>(const std::vector<std::uint8_t>& rgba)>;

struct VtWriteOptions {
    bool srgb = false;  // average the mips in linear light (mip_chain)
    std::string source;
    VtEncoding encoding = VtEncoding::Rgba8Zstd;
    VtPageEncoder encoder;  // for VtEncoding::Ktx2; empty: zstd of the pixels
    // Looked at as the rows go by: once set, the encoding stops with an error.
    const std::atomic<bool>* cancel = nullptr;
};
// Takes a page file piece by piece, in order: the header with the directory, then each page. `total`: the size of the whole
// file.
using VtSink = std::function<Result<void>(const std::uint8_t* data, std::size_t size, std::uint64_t total)>;

// A whole page file of a `width` x `height` picture, its mips as mip_chain makes them. Holds a few hundred rows of the
// picture at a time and the packed pages. The same rows and options give the same bytes.
Result<std::vector<std::uint8_t>> encode_virtual_texture(int width, int height, const VtRowSource& rows,
                                                         const VtWriteOptions& options = {});
// encode_virtual_texture handing the file to `sink` instead of returning it: one copy of the packed pages is held, each one
// freed once it is handed over.
Result<void> write_virtual_texture(int width, int height, const VtRowSource& rows, const VtWriteOptions& options,
                                   const VtSink& sink);
// The same, of a picture in memory.
Result<std::vector<std::uint8_t>> encode_virtual_texture(const Image& image, const VtWriteOptions& options = {});

// Level `level` of the picture put together from its pages (the whole texture of a device without virtual texturing, and
// the coarse copy shadows and rays read). Rgba8Zstd only.
Result<Image> assemble_vt_level(const Ktx2Reader& read, const VtInfo& info, int level, std::string_view name);
// The finest level whose sides are both at most `maxSide` (the last level when none is).
int vt_level_within(const VtGeometry& g, int maxSide);

// What a picture is cut from (the engine and exports decide the same way):

inline constexpr int kVtAutoSide = 8192;       // import "virtual": "auto" takes a picture with a side over this
inline constexpr int kVtAutoShortSide = 2048;  // ... and the other one at least this
inline constexpr int kVtMaxTileColumns = 10;   // name.1001 ... name.1010, then name.1011 starts the next row up
// The pictures a page file is made from (.png, .jpg, .jpeg, .bmp, .tga).
bool vt_source(std::string_view path);
// The tiles of the set `path` heads: rows of files ("" = one left out) for name.1001.png with others there, else {{path}}.
std::vector<std::vector<std::string>> vt_tile_set(const std::string& path,
                                                  const std::function<bool(const std::string&)>& exists);
// Whether a picture of `width` x `height` is large enough for the import setting "virtual" (who may draw it, and which
// files it is made of: virtual_texture_plan.h).
bool vt_wanted(std::string_view mode, int width, int height);
// The page file of a picture or of a tile set (every tile the same size), `load` giving each file's pixels.
Result<std::vector<std::uint8_t>>
encode_virtual_texture_tiles(const std::vector<std::vector<std::string>>& tiles,
                             const std::function<Result<Image>(const std::string&)>& load,
                             const VtWriteOptions& options);
Result<void> write_virtual_texture_tiles(const std::vector<std::vector<std::string>>& tiles,
                                         const std::function<Result<Image>(const std::string&)>& load,
                                         const VtWriteOptions& options, const VtSink& sink);

}  // namespace fa
