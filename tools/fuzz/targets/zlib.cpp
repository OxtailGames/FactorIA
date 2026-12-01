// fa::zlib_decompress on any bytes (the zlib streams of a PSD channel, a storage value, the inflater behind it): every
// byte string is the stream it says or an error, never a read past the input, a write past the cap or a buffer larger
// than the cap. The input's first three bytes pick the output cap (in units of 64 bytes, up to 4 MiB) and the size hint
// (0 = unknown); the rest is the stream. A stream cut at a cap and read again with a larger one gives the same bytes or
// is cut again. What zlib_compress writes of the rest decodes back to the same bytes, at a cap of exactly its size, and
// is refused at a cap one byte lower.
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

#include "fa/core/compress.h"
#include "fa/core/import_limits.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size < 3) return 0;
    const std::uint64_t cap = (std::uint64_t(data[0]) | std::uint64_t(data[1]) << 8) * 64;
    const std::size_t hint = std::size_t(data[2]) * 100;  // 0: unknown
    const std::string_view stream = fa::fuzz::as_text(data + 3, size - 3);

    fa::ImportLimits small;
    small.maxDecompressedBytes = cap;
    const auto cut = fa::zlib_decompress(stream, hint, small, "fuzz.zlib");
    if (cut && cut.value().size() > cap) fa::fuzz::fail("zlib_decompress wrote more than maxDecompressedBytes");
    if (!cut && cut.error().message.empty()) fa::fuzz::fail("zlib_decompress failed without a message");

    // The same stream at a larger cap: what fitted before comes out identical, what did not fit is longer than the cap.
    fa::ImportLimits large;
    large.maxDecompressedBytes = cap * 2 + 4096;
    const auto wide = fa::zlib_decompress(stream, 0, large, "fuzz.zlib");
    if (wide && wide.value().size() > large.maxDecompressedBytes)
        fa::fuzz::fail("zlib_decompress wrote more than the larger maxDecompressedBytes");
    if (cut && !wide) fa::fuzz::fail("a stream that fits a small cap was refused at a larger one");
    if (cut && wide && cut.value() != wide.value()) fa::fuzz::fail("two caps decoded different bytes");
    if (!cut && hint == 0 && fa::is_import_limit_error(cut.error()) && wide && wide.value().size() <= cap)
        fa::fuzz::fail("a stream cut at the cap fits inside it at a larger cap");

    // The round trip of the input as data (small inputs; the compressor is not the thing under test).
    if (size <= (std::size_t(1) << 16)) {
        const std::string packed = fa::zlib_compress(stream);
        fa::ImportLimits exact;
        exact.maxDecompressedBytes = stream.size();
        const auto back = fa::zlib_decompress(packed, stream.size(), exact, "fuzz.zlib");
        if (!back) fa::fuzz::fail("zlib_compress wrote a stream that zlib_decompress refuses");
        if (back.value() != stream) fa::fuzz::fail("a zlib round trip changed the bytes");
        if (!stream.empty()) {
            exact.maxDecompressedBytes = stream.size() - 1;
            const auto over = fa::zlib_decompress(packed, 0, exact, "fuzz.zlib");
            if (over) fa::fuzz::fail("zlib_decompress ignored a cap one byte below the size");
            if (!fa::is_import_limit_error(over.error()))
                fa::fuzz::fail("a cap that cut the stream is not an import-limit error");
        }
    }
    return 0;
}
