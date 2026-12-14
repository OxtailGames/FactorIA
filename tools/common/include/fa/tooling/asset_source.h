// The "embedded source" of an asset file: the one JSON shape an asset carries inside itself, so a file copied alone still
// says who made it, under which licence and (for the files an offline maker produced) how to make it again.
//
//   {"factoria": "assetSource/1",
//    "provenance": {"origin": "generated", "ai": true, "licenseId": "CC0-1.0", ...},   // assets.json `provenance`, without
//                                                                                      // `recipe`, `extras` and `date`
//    "recipe": {"command": "assets.rasterize_svg", "args": {...}, "inputs": [...]}}    // optional; same as provenance.recipe
//
// Where each format keeps it:
//   PNG        an iTXt chunk with the keyword "factoria.source" (the "factoria.recipe" chunk of a baked picture stays as it is).
//   WAV        a RIFF `LIST` chunk of type `INFO` of its own, appended after the other chunks, with one sub-chunk `FSRC` that holds
//              the JSON (zero-terminated like every INFO string). `FSRC` is a private id on purpose: the standard `ICMT` comment is
//              written, shown and replaced by other programs (Audacity, ffmpeg), so a source in it could not be told from theirs.
//              The `LIST/INFO` chunks of other tools are never touched; a reader that does not know `FSRC` skips it.
//   OGG Vorbis the Vorbis comment `FACTORIA_SOURCE=<json>` of the comment header (packet 2). The header packets are paginated
//              again (the identification page and every audio page keep their bytes; the audio pages only get a new sequence
//              number and CRC when the page count of the headers changes). Ogg Opus (`OpusTags`) is NOT supported yet: the
//              functions answer with an error that says so. The engine writes Vorbis only.
//   glTF       `asset.extras.factoria` of the JSON (an object, not a string); other `extras` keys stay.
//   GLB        the same, in the JSON chunk (padded with spaces to 4 bytes, the total length updated); the BIN chunk and any other
//              chunk keep their bytes.
// Byte-exact round trip (write, then strip, gives back the file): PNG always; WAV when the RIFF size field is right (it is
// checked); OGG when the header pages were paginated like the engine's encoder does (whole packets per page, at most 255
// segments and 8000 bytes; a file from libvorbis has another layout and comes back decoding to the same samples, with its
// header pages laid out the engine's way); glTF and GLB when the JSON text is what Json::dump writes (compact, or indented by 2
// or 4 spaces) with the keys in file order, which holds for every file the engine writes; another layout comes back as the same
// JSON in the nearest of those layouts; a `"extras": {}` the file had before is gone after a write and strip.
// An export strips the embedded source from the files it ships unless `export.keepAssetSource` is true
// (fa/tooling/export_settings.h); assets.import and assets.set_provenance read it back (provenance_from_file). docs/ASSETS.md ("Provenance and store disclosure") describes the fields.
#pragma once

#include <cstdint>
#include <optional>
#include <filesystem>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr const char* kAssetSourceFormat = "assetSource/1";
inline constexpr const char* kPngSourceKey = "factoria.source";  // iTXt keyword of the embedded source in a PNG

// The embedded source of an asset: `provenance` (a copy of the assets.json record without `recipe`, `extras` and `date`: the
// project's own bookkeeping, and a day that would make the same asset made again on another day a different file) and `recipe` (null, or the recipe to store; when null a `recipe` inside `provenance` is used).
Json embedded_source_of(const Json& provenance, const Json* recipe = nullptr);

// Reads and checks the text of an embedded source: an object with "factoria": "assetSource/1", a "provenance" object whose
// licenseId, caption and attribution are valid (fa/tooling/licenses.h), an optional "recipe" object, and no other key.
// The error names the JSON pointer and how to fix it (unknown keys with a "did you mean").
Result<Json> parse_embedded_source(std::string_view text);

// What a file's embedded source adds to the record an importer builds from its arguments.
struct SourceFromFile {
    Json provenance;                    // the record to keep: the explicit fields, then the ones only the file has
    std::vector<std::string> fromFile;  // the keys of `provenance` that came from the file, in the file's order
    bool carried = false;               // the file has an embedded source
    bool recipeLeftOut = false;  // it has a recipe, which is not recorded (its paths and inputs are another project's)
    // What the file claims and was not taken (null when there is nothing): `origin` (the file's, when it is not "imported"; the
    // record says "imported" unless the caller passed an origin) and `notCopied`, the keys left out so that the caller's licence
    // and origin decide (licence fields when the caller passed a licence, attribution when it passed an author, generation
    // fields when the origin is not "generated").
    Json claimed;
    std::string warning;  // not empty: the file has a source that could not be read; `provenance` is `explicitFields`
};
// Reads the embedded source of `bytes` (the whole file at `path`: the extension picks the format) and merges it under
// `explicitFields`: what the caller passed explicitly wins, the file fills in the rest, except what would change how the asset is
// treated: a caller's licence (license or licenseId) replaces the file's licence, id and attribution together, a caller's author its
// attribution, the origin is "imported" unless the caller passed one (the file's claim is in `claimed`), and the generation
// fields (prompt, model, provider...) are taken only for the origin "generated". The file's date and recipe are never taken. A file without a source, or of a format
// that cannot carry one, gives `explicitFields` back. A malformed source is no error: `warning` says why it was left out.
SourceFromFile provenance_from_file(std::string_view path, std::span<const std::uint8_t> bytes,
                                    const Json& explicitFields);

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

// ---- WAV --------------------------------------------------------------------------------------------------------------
// All of them take the bytes of a whole RIFF/WAVE file (RF64 and files over 4 GB are refused with an error that says so).
Result<void> write_wav_source(std::vector<std::uint8_t>& wav, const Json& source);
Result<std::optional<Json>> read_wav_source(std::span<const std::uint8_t> wav);
Result<bool> strip_wav_source(std::vector<std::uint8_t>& wav);

// ---- OGG Vorbis -------------------------------------------------------------------------------------------------------
inline constexpr const char* kOggSourceKey =
    "FACTORIA_SOURCE";  // the Vorbis comment key (compared without regard to case)
Result<void> write_ogg_source(std::vector<std::uint8_t>& ogg, const Json& source);
Result<std::optional<Json>> read_ogg_source(std::span<const std::uint8_t> ogg);
Result<bool> strip_ogg_source(std::vector<std::uint8_t>& ogg);

// ---- glTF (.gltf, the bytes of the JSON text) and GLB ------------------------------------------------------------------
Result<void> write_gltf_source(std::vector<std::uint8_t>& gltf, const Json& source);
Result<std::optional<Json>> read_gltf_source(std::span<const std::uint8_t> gltf);
Result<bool> strip_gltf_source(std::vector<std::uint8_t>& gltf);
Result<void> write_glb_source(std::vector<std::uint8_t>& glb, const Json& source);
Result<std::optional<Json>> read_glb_source(std::span<const std::uint8_t> glb);
Result<bool> strip_glb_source(std::vector<std::uint8_t>& glb);

// ---- By file name ----------------------------------------------------------------------------------------------------
// The formats that can carry a source, picked by the extension (case-insensitive).
enum class SourceFormat { None, Png, Wav, Ogg, Gltf, Glb };
SourceFormat source_format_for(std::string_view pathOrExtension);
// The three functions above for the format of `path`'s extension. A format without support (.mp3, .fbx...) is not an error:
// write does nothing and returns false, read answers nullopt, strip returns false. True from write: the bytes carry the source now.
Result<bool> write_source_for(std::string_view path, std::vector<std::uint8_t>& bytes, const Json& source);
Result<std::optional<Json>> read_source_for(std::string_view path, std::span<const std::uint8_t> bytes);
Result<bool> strip_source_for(std::string_view path, std::vector<std::uint8_t>& bytes);

// Whether the file at `file` (a PNG, WAV, Ogg, glTF or GLB; any other format answers false) may carry an embedded source, found
// from its structure without reading the whole file: the PNG chunk list, the RIFF chunks, the pages of the Ogg headers, the JSON
// of a glTF/GLB. False is certain; true means "read it and ask read_source_for", and is also the answer for a file whose structure
// is damaged (the full read then says what is wrong). An error only when the file cannot be opened.
Result<bool> file_may_carry_source(const std::filesystem::path& file);

// What a maker of an asset file calls right after writing it: puts the source of `provenance` (the assets.json record; its
// `recipe` goes along unless `recipe` is given) into the file at `file`, replacing an earlier one. Does nothing, and is no error,
// for a format without support (false). The file is written again only when its bytes change. An error (file unreadable, over
// 1 GiB, not a whole file of its format, a provenance that parse_embedded_source refuses) leaves the file as it was: a maker
// keeps its file, which is good without the note, and may report the error.
Result<bool> embed_source_for(const std::filesystem::path& file, const Json& provenance, const Json* recipe = nullptr);
// Same on bytes already in memory (a maker that has not written the file yet, or writes through fa::fs): `path` picks the format.
Result<bool> embed_source_in_bytes(std::string_view path, std::vector<std::uint8_t>& bytes, const Json& provenance,
                                   const Json* recipe = nullptr);

}  // namespace fa
