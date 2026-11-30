// Zip archives: the reader of the examples download, the Office-style exports and every zip somebody else made
// (zip_entries, zip_entry_names, zip_each_entry with an entry limit). The reader works on files, so the input is written to
// a file in the target's own temporary folder; nothing is extracted. A corrupt central directory, a local header that
// disagrees with it, a size that lies and a bad CRC are errors.
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>

#include "export_zip.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), fa::fuzz::empty_project(), true);
    (void)once;
    const std::filesystem::path file = fa::fuzz::empty_project() / "input.zip";
    {
        std::ofstream out(file, std::ios::binary | std::ios::trunc);
        out.write(reinterpret_cast<const char*>(data), std::streamsize(size));
    }
    (void)fa::export_detail::zip_entries(file);
    (void)fa::export_detail::zip_entry_names(file);
    (void)fa::export_detail::zip_each_entry(
        file, std::uint64_t(1) << 20,
        [](const fa::export_detail::ZipEntryInfo&, std::string&&) -> fa::Result<void> { return {}; });
    return 0;
}
