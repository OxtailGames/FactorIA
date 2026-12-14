// The "embedded source" of an asset file: the one JSON shape an asset carries inside itself, so a file copied alone still
// says who made it, under which licence and (for the files an offline maker produced) how to make it again.
//
//   {"factoria": "assetSource/1",
//    "provenance": {"origin": "generated", "ai": true, "licenseId": "CC0-1.0", ...},   // assets.json `provenance`, without
//                                                                                      // `recipe` and `extras`
//    "recipe": {"command": "assets.rasterize_svg", "args": {...}, "inputs": [...]}}    // optional; same as provenance.recipe
//
// A PNG keeps it in an iTXt chunk with the keyword "factoria.source" (the "factoria.recipe" chunk of a baked picture stays
// as it is). Other formats (WAV, OGG, glTF) get their writers in a later package: each adds its functions here. An export
// strips the embedded source from the files it ships unless `export.keepAssetSource` is true (fa/tooling/export_settings.h).
// docs/ASSETS.md ("Provenance and store disclosure") describes the fields.
#pragma once

#include <cstdint>
#include <optional>
#include <span>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr const char* kAssetSourceFormat = "assetSource/1";
inline constexpr const char* kPngSourceKey = "factoria.source";  // iTXt keyword of the embedded source in a PNG

// The embedded source of an asset: `provenance` (a copy of the assets.json record without `recipe`, `extras`: the
// project's own bookkeeping) and `recipe` (null, or the recipe to store; when null a `recipe` inside `provenance` is used).
Json embedded_source_of(const Json& provenance, const Json* recipe = nullptr);

// Reads and checks the text of an embedded source: an object with "factoria": "assetSource/1", a "provenance" object whose
// licenseId, caption and attribution are valid (fa/tooling/licenses.h), an optional "recipe" object, and no other key.
// The error names the JSON pointer and how to fix it (unknown keys with a "did you mean").
Result<Json> parse_embedded_source(std::string_view text);

// The provenance record to keep in assets.json for a file that carries `embedded` (the whole embedded source, or just its
// provenance object): every field of `existing` stays (an explicit field in assets.json wins over the embedded one), the
// fields only the file has are added, and the file's recipe is used when `existing` has none. `existing` may be null or
// not an object (nothing recorded yet). The result is not validated.
Json merge_embedded_into_provenance(const Json& existing, const Json& embedded);

// PNG. All of them take the bytes of a whole PNG file.
// Writes `source` (an embedded source, as embedded_source_of makes it) under "factoria.source", replacing an earlier one;
// every other chunk, the "factoria.recipe" one included, and the pixels are left alone. An error, and `png` unchanged, for
// bytes that are not a PNG or a `source` that parse_embedded_source would refuse.
Result<void> write_png_source(std::vector<std::uint8_t>& png, const Json& source);
// The embedded source of a PNG: nullopt when it has none, an Error when it has one that parse_embedded_source refuses.
Result<std::optional<Json>> read_png_source(std::span<const std::uint8_t> png);
// Removes the "factoria.source" chunk (the rest of the file stays byte for byte). True when there was one. An error, and
// `png` unchanged, for bytes that are not a whole PNG.
Result<bool> strip_png_source(std::vector<std::uint8_t>& png);

}  // namespace fa
