// The manifest of an OpenXR runtime (xr::parse_manifest): a JSON file another program installed, which names the
// library the engine loads. Whatever is accepted must keep what the loader of the library relies on.
#include <cstddef>
#include <cstdint>
#include <filesystem>

#include "fuzz_support.h"
#include "xr/xr_discovery.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::filesystem::path file(u8"/opt/runtime/active_runtime.json");
    const fa::Result<fa::xr::Manifest> manifest = fa::xr::parse_manifest(fa::fuzz::as_text(data, size), file);
    if (!manifest.ok()) return 0;
    const fa::xr::Manifest& m = *manifest;
    if (m.library.empty()) fa::fuzz::fail("a manifest without a library");
    if (m.bareName && m.library.has_parent_path()) fa::fuzz::fail("a bare library name with a folder");
    if (m.negotiateFunction.empty() || m.negotiateFunction.find('\0') != std::string::npos)
        fa::fuzz::fail("a function name the system cannot look up");
    if (m.name.size() > 256) fa::fuzz::fail("a runtime name longer than its limit");
    return 0;
}
