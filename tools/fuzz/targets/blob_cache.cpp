// The on-disk blob cache (fa/core/blob_cache.h): a .facache file in the user's cache folder that anything may have written or
// cut short. The input is written as the file in the target's own temporary folder and loaded with a key; whatever it
// holds is a Hit (only when it is a valid file for this key), Stale, Damaged or Miss, never a crash or a read past the end.
// The input is also taken as a payload that is stored and loaded back (it must come back unchanged).
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <span>
#include <string>
#include <vector>

#include "fa/core/blob_cache.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), fa::fuzz::empty_project(), true);
    (void)once;
    const std::filesystem::path dir = fa::fuzz::empty_project() / "cache";
    std::error_code ec;
    std::filesystem::create_directories(dir, ec);
    fa::BlobCache cache(dir, "fuzz-key");
    {
        std::ofstream out(fa::fs::os_path(cache.file_for("input")), std::ios::binary | std::ios::trunc);
        out.write(reinterpret_cast<const char*>(data), std::streamsize(size));
    }
    std::vector<std::uint8_t> payload;
    (void)cache.load("input", payload);

    const std::span<const std::uint8_t> bytes(data, size);
    {
        std::ofstream out(fa::fs::os_path(cache.file_for("encoded")), std::ios::binary | std::ios::trunc);
        const auto file = fa::BlobCache::encode("fuzz-key", bytes);
        out.write(reinterpret_cast<const char*>(file.data()), std::streamsize(file.size()));
    }
    if (cache.load("encoded", payload) != fa::BlobCache::Status::Hit)
        fa::fuzz::fail("a file that encode wrote is not a Hit");
    if (payload.size() != size || (size && std::memcmp(payload.data(), data, size) != 0))
        fa::fuzz::fail("a cached payload does not come back unchanged");
    return 0;
}
