// Lossless compression.
//
// zlib (RFC 1950, deflate): used by `storage.set(key, value, {compress: true})` and PSD/PNG code. Raw deflate (RFC 1951)
// is read for zip entries and gzip files.
//
// Block codecs (M70.4, M77), FactorIA's own implementations of public formats, used by game.pak:
//   lz4   the LZ4 block format (no frame): very fast to decode (GB/s), modest ratio. For data read on the hot path
//         of a load where decode time matters more than size (scenes, meshes, scripts, raw images).
//   zstd  the Zstandard frame format (RFC 8878): slower to encode, still fast to decode, much better ratio. For
//         larger data that compresses well (text, JSON, fonts, uncompressed texture payloads).
//   gdeflate  the stream DirectStorage 1.1 decompresses on the GPU (Windows): Deflate64 cut into 64 KiB tiles, each
//         dealt to 32 lanes. About the ratio of zlib; on the CPU it decodes somewhat slower than zstd and about half
//         as fast as lz4 (test_gdeflate.cpp's "decode speed" case prints the three); a game.pak
//         uses it only so that the DirectStorage reader can hand its blocks to the GPU as they are (the layout is in
//         docs/design/ARCHITECTURE_FILES.md, "GDeflate").
//   store no compression (data that is compressed already: PNG, OGG, QOA, KTX2 with supercompression, MP4).
// No outside library: all are written for the engine and are byte-compatible with the reference tools (`lz4 -d` on
// our block wrapped in an LZ4 frame and `zstd -d` on our frames give the bytes back; our decoders read blocks and
// frames those tools write; tests check both ways with committed fixtures made by the reference tools).
//
// Decoders never trust their input: a damaged or hostile block is an error (no read or write out of bounds, no
// allocation beyond the caller's expected size), so a cut-short or tampered game.pak fails with a message. Everything
// here is pure and thread-safe (no global state), and the same input and options give the same bytes on every platform
// and compiler (a pack built on Windows is byte-identical to one built on macOS).
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

// The zlib stream of `data` (RFC 1950, deflate). Deterministic: the same bytes always give the same stream.
std::string zlib_compress(std::string_view data);
// The bytes of a zlib stream. `expectedSize` is a hint for the buffer (0 when unknown). An error names what is wrong
// (a truncated or damaged stream). A known `expectedSize` that is over limits.maxDecompressedBytes, or more than a deflate
// stream of that length can hold, is refused before the buffer exists. The inflater itself stops at
// limits.maxDecompressedBytes, so a stream that is bigger than it said, or one whose size is unknown (0), is refused the
// moment it reaches the limit, never after it has allocated what it asks for. `file` names the file in that error. The
// Adler-32 at the end of the stream is not checked. A cap that the computer cannot allocate (out of memory, or over what a
// string holds) is an error too, whose hint says to lower maxDecompressedBytes; it never ends the program.
Result<std::string> zlib_decompress(std::string_view stream, std::size_t expectedSize = 0,
                                    const ImportLimits& limits = {}, std::string_view file = {});

// The bytes of a raw deflate stream (RFC 1951, no zlib header: a zip entry, a gzip member), never more than `maxSize` of
// them. An error when the stream is damaged or cut short, would write byte maxSize + 1, or the memory for it cannot be
// had. Nothing past `stream` is read, bytes after its last block are ignored and no checksum is checked.
Result<std::string> deflate_decompress(std::string_view stream, std::uint64_t maxSize);

// ---- Block codecs (game.pak) ------------------------------------------------------------------------------------

enum class Codec : std::uint8_t {
    Store = 0,
    Lz4 = 1,
    Zstd = 2,
    GDeflate = 3,
};

// "store", "lz4", "zstd", "gdeflate": the names used in factoria.json and in pack reports.
std::string_view codec_name(Codec codec);
// Parses a name; an unknown one is an error with a "did you mean".
Result<Codec> parse_codec(std::string_view name);

// Level: lz4 1 (fast) .. 12 (high compression, same decoder); zstd 1 .. 19; gdeflate 1 (fast) .. 12 (same
// decoder). 0 = the codec's default (lz4 1, zstd 3, gdeflate 6).
// Out-of-range levels are clamped. Store ignores it.
struct CompressOptions {
    Codec codec = Codec::Lz4;
    int level = 0;
};

// Upper bound of compress()'s output for `size` input bytes (to reserve once).
std::size_t compress_bound(Codec codec, std::size_t size);

// Compresses `input` into one self-contained block (lz4: a raw block; zstd: one frame that records its content size;
// store: the bytes as they are). Never fails for valid options; an input over 1 GiB is an error (game.pak compresses
// in blocks of at most a few MiB).
Result<std::vector<std::uint8_t>> compress(std::span<const std::uint8_t> input, const CompressOptions& options);

// Decompresses one block into exactly `expectedSize` bytes. A block that decodes to another size, or is damaged, is
// an error naming what is wrong and where (offset in the block).
Result<std::vector<std::uint8_t>> decompress(Codec codec, std::span<const std::uint8_t> block,
                                             std::size_t expectedSize);
// Same, into a caller buffer of exactly `out.size()` bytes (memory-mapped packs decode in place). It makes no
// allocation proportional to the output; the zstd decoder still allocates its working state on every call (~14 KiB, plus
// up to 128 KiB of literals) and the gdeflate decoder its code tables (~10 KiB), which they free before returning.
Result<void> decompress_into(Codec codec, std::span<const std::uint8_t> block, std::span<std::uint8_t> out);

// One LZ4 block whose decoded size is not stored anywhere (file formats of other programs): decodes at most out.size()
// bytes into `out` and gives how many it wrote. A block that would write more, or is damaged, is an error. An LZ4 block
// decodes to less than 256 times its own size, so a caller that does not know the size needs no larger buffer.
Result<std::size_t> lz4_decompress_bounded(std::span<const std::uint8_t> block, std::span<std::uint8_t> out);

}  // namespace fa
