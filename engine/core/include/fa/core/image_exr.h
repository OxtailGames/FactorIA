// OpenEXR (.exr) reader and writer (the engine's own code; docs/assets/ASSETS_EXR.md), on the float images of
// image_float.h, and the helpers that take "a float picture" as either a Radiance .hdr or an .exr.
//
// Read: scanline and tiled files (of a mip-mapped or rip-mapped file the full-size level), single-part and multi-part
// (one flat part), half, float and uint channels, compressions none, RLE, ZIPS, ZIP, PIZ and PXR24. B44, B44A, DWAA,
// DWAB, the newer codecs and deep data are refused with an error that says what to save as. Written: scanline files,
// half or float, ZIP, ZIPS, RLE or none, RGB or RGBA.
//
// A read gives the DISPLAY window (the picture): pixels of the data window outside it are cut off, pixels of the
// display window the file has no data for are 0 (with alpha: transparent). Values are linear light in Rec.709
// primaries (a file that states other chromaticities is converted), NaN reads as 0 and infinities are clamped to
// +-1e30. An .exr stores colour multiplied by alpha; a read with alpha divides it back (straight alpha, as PNG), a read
// without alpha keeps the stored colour (the picture over black). The writer does the reverse.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/image_float.h"
#include "fa/core/types.h"

namespace fa {

// The four bytes an OpenEXR file starts with (76 2F 31 01).
bool is_exr(const std::uint8_t* data, std::size_t size);

// The `compression` attribute of a file, in the order of the format.
enum class ExrCompression : std::uint8_t { None, Rle, Zips, Zip, Piz, Pxr24, B44, B44a, Dwaa, Dwab, Other };
// "none", "RLE", "ZIPS", "ZIP", "PIZ", "PXR24", "B44", "B44A", "DWAA", "DWAB", "unknown".
std::string_view exr_compression_name(ExrCompression compression);

struct ExrReadOptions {
    // Which picture of the file: empty = the R, G, B (and A) or Y channels without a layer name (or, when there are
    // none, the only layer that has colour; a multi-part file: its first flat part). "diffuse" = the channels
    // diffuse.R, diffuse.G... or the part of that name. A full channel name ("Z", "depth.Z") reads that one channel as
    // grey.
    std::string layer;
    // 0 = 4 channels when the picture has alpha, else 3. 3 or 4 = always that many (3 drops the alpha and keeps the
    // colour as stored, multiplied by it).
    int channels = 0;
    // The most memory the pixels of the result may take (as for decode_hdr), never above kMaxImageFloatBytes.
    std::uint64_t maxBytes = kMaxImageFloatBytes;
};

// What the header says about the picture `options` selects, without reading a pixel. Only the headers are needed.
struct ExrInfo {
    int width = 0, height = 0;  // the display window: the size decode_exr returns
    int channels = 3;           // as decode_exr returns
    ExrCompression compression = ExrCompression::None;
    bool tiled = false;
    std::string pixelType;            // "half", "float" or "uint" (of the first channel read)
    std::string layer;                // the layer read ("" = the channels without a layer name)
    std::vector<std::string> layers;  // every layer with colour ("" first when present), multi-part: "part" names too
    std::vector<std::string> otherParts;  // multi-part: the names of the parts this picture is not read from
    std::vector<std::string> notes;       // what a reader should know (cut data window, converted chromaticities...)
};
Result<ExrInfo> exr_info(const std::uint8_t* data, std::size_t size, const ExrReadOptions& options = {});

// The picture. A truncated or damaged file is an error that says what is wrong and where; every size is checked
// against the file and against `options.maxBytes` before memory is taken for it. A wrong or missing chunk offset
// table (a file that was cut while being written) is rebuilt from the chunks themselves.
Result<ImageF> decode_exr(const std::uint8_t* data, std::size_t size, const ExrReadOptions& options = {},
                          ExrInfo* info = nullptr);
// Through the engine's file layer (fs::read_bytes); the error names the file.
Result<ImageF> load_exr(std::string_view path, const ExrReadOptions& options = {});

enum class ExrPixelType : std::uint8_t { Half, Float };

struct ExrWriteOptions {
    ExrPixelType type = ExrPixelType::Half;
    ExrCompression compression = ExrCompression::Zip;  // None, Rle, Zips or Zip
    std::string comments;  // the `comments` attribute: what the picture holds (empty = not written)
};

// A scanline .exr of `image` (RGB, or RGBA with straight alpha: the colour is written multiplied by it). Half floats
// keep about 3 decimal digits and reach 65504: a larger value (and an infinity) is written as the largest one, NaN as
// 0, negative values are kept. Float keeps every finite value. Deterministic: the same pixels and options give the
// same bytes. An error for an empty image, a size the reader would refuse or a compression that is only read.
Result<std::vector<std::uint8_t>> encode_exr(const ImageF& image, const ExrWriteOptions& options = {});
// encode_exr through the file layer (fs::write_bytes: creates folders).
Result<void> save_exr(const ImageF& image, std::string_view path, const ExrWriteOptions& options = {});

// ---- A float picture that is a .hdr or an .exr (told apart by the first bytes, not by the name) --------------------
// Both give 3 channels (an .exr's alpha is dropped: its colour is stored multiplied by it, so this is the picture over
// black).
Result<ImageF> decode_float_picture(const std::uint8_t* data, std::size_t size,
                                    std::uint64_t maxBytes = kMaxImageFloatBytes);
// The size (and the EXPOSURE of a .hdr, 1 for an .exr) from the header. `data` may be the head of the file only: a
// .hdr header is within 16 KB, an .exr header usually is but has no limit, so give an .exr as much as you have.
Result<HdrInfo> float_picture_info(const std::uint8_t* data, std::size_t size,
                                   std::uint64_t maxBytes = kMaxImageFloatBytes);
Result<ImageF> load_float_picture(std::string_view path);
// Whether the extension of `path` is ".hdr" or ".exr" (any case).
bool is_float_picture_path(std::string_view path);

}  // namespace fa
