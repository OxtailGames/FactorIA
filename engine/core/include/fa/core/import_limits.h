// The size limits every importer and decoder of an asset checks BEFORE it allocates what the file asks for (M151.2).
//
// A few bytes of a hostile or damaged file can claim 60000 x 60000 pixels, four million glTF nodes or a 40 GB deflate
// stream. Every limit lives in ONE table (import_limit_table), has a default generous enough for any real asset, and is
// raised or lowered by the project: factoria.json, "importLimits": {"maxImagePixels": 268435456, ...} (docs/assets/ASSETS_IMPORT.md,
// "Import limits"). The tools read the project's values and pass them to the importers; the engine's decoders take an
// ImportLimits parameter (default-constructed = the defaults) and read no global.
//
// A file over a limit is refused with ONE phrasing (check_import_limit): the file, what was measured and its value, the
// limit (name, value, what it measures) and the project setting that raises it.
#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <string_view>

#include "fa/core/types.h"

namespace fa {

struct ImportLimits {
    // Longest side, in pixels, of a picture (a texture, a PSD or Aseprite canvas, a layer).
    std::uint64_t maxImageSide = 32768;
    // Width x height of one picture or layer (RGBA8 is 4 bytes of each: the default is 512 MB). 16384 x 8192 passes.
    std::uint64_t maxImagePixels = std::uint64_t(1) << 27;
    // Layers of a PSD or Aseprite file, and frames of an Aseprite file.
    std::uint64_t maxLayers = 4096;
    // Nodes, meshes, materials, images and buffers of a glTF file; objects of an OBJ file.
    std::uint64_t maxNodes = 200000;
    // Vertices of a model: the positions of a glTF file or of an OBJ file.
    std::uint64_t maxVertices = 50000000;
    // Bytes one compressed stream may expand to (zlib in a PSD or an Aseprite cel, a PNG, a KTX2 level).
    std::uint64_t maxDecompressedBytes = std::uint64_t(1) << 30;
    // Bytes of a source file an importer reads.
    std::uint64_t maxFileBytes = std::uint64_t(512) << 20;

    bool operator==(const ImportLimits&) const = default;
};

enum class ImportLimit { ImageSide, ImagePixels, Layers, Nodes, Vertices, DecompressedBytes, FileBytes };

struct ImportLimitInfo {
    ImportLimit id;
    const char* name;      // the factoria.json key under "importLimits"
    const char* measures;  // what it counts, for the error and the docs
    bool bytes;            // the value is a byte count (printed with a unit)
    std::uint64_t ImportLimits::* field;
};

// The seven limits, in the order of ImportLimits.
std::span<const ImportLimitInfo> import_limit_table();
const ImportLimitInfo& import_limit_info(ImportLimit which);
std::uint64_t import_limit_value(const ImportLimits& limits, ImportLimit which);

// Ok when `asked` (the size the file asks for) is within the limit. Otherwise an error whose message says
// "<file>: <detail or the number> (<short form>) is over the import limit <name> = <limit> (<what it measures>)." and whose
// hint names the setting: Raise "importLimits.<name>" in factoria.json. `detail` is what was measured, e.g. "40000 x 30000
// pixels"; empty = just the number. `file` is the name the user knows the file by.
Result<void> check_import_limit(const ImportLimits& limits, ImportLimit which, std::uint64_t asked, std::string_view file,
                                std::string_view detail = {});

// True for an error check_import_limit made: a caller that wraps decoder errors keeps these as they are.
bool is_import_limit_error(const Error& error);

// width x height against maxImageSide and maxImagePixels, in that order, 64-bit (no overflow in 32 bits).
Result<void> check_image_size(const ImportLimits& limits, std::int64_t width, std::int64_t height,
                              std::string_view file);

// A deflate stream cannot expand more than 1032 times (plus a header): `expected` bytes out of `compressed` bytes in is a
// damaged or hostile header, refused before the buffer exists. Also checked against maxDecompressedBytes.
Result<void> check_inflate_size(const ImportLimits& limits, std::uint64_t expected, std::uint64_t compressed,
                                std::string_view file, std::string_view detail = {});

}  // namespace fa
