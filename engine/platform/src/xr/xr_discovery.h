// Finding the active OpenXR runtime ("Runtime Discovery" of the loader specification): the manifest, a JSON file that
// names the runtime's library. The engine does this itself; it ships no loader.
//
// Everything the search reads of the machine is in Environment, so a test walks the Linux, Windows or Android search
// on any host with files in a temporary folder.
#pragma once

#include <cstddef>
#include <filesystem>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "xr/xr_broker.h"

namespace fa::xr {

inline constexpr std::size_t kMaxManifestBytes = 64 * 1024;
inline constexpr std::size_t kMaxManifestPathBytes = 4096;  // of runtime.library_path

struct Manifest {
    std::filesystem::path file;     // the manifest itself, links resolved
    std::filesystem::path library;  // a full path, or a file name when bareName
    bool bareName = false;          // the system searches for it
    std::string name;               // runtime.name, optional
    std::string negotiateFunction;  // the export to negotiate with (runtime.functions may rename it)
    // Android: the export xrInitializeLoaderKHR when the runtime names it here; "" asks its xrGetInstanceProcAddr.
    std::string initFunction;
    std::vector<Manifest> others;  // Android: further libraries the broker names, tried when this one does not load
};

// Reads the text of a manifest; `file` is where it is (a relative library_path starts at its folder). The manifest is
// input from another program: sizes are capped and every member is checked.
Result<Manifest> parse_manifest(std::string_view text, const std::filesystem::path& file);
Result<Manifest> read_manifest(const std::filesystem::path& file);

// The name of an exported C function: what a manifest or a broker may rename a function to.
bool exported_name(std::string_view name);

// The runtime one broker's answer names; no value when it names none. An error when it could not be asked, or when
// none of what it named can be used.
Result<std::optional<Manifest>> broker_manifest(const BrokerReply& reply);

enum class Os { Linux, Windows, Android, MacOs, Other };

struct Environment {
    Os os = Os::Other;
    std::string arch;       // of active_runtime.<arch>.json: "x86_64", "aarch64", "armv7a-vfp", "i686"...
    bool elevated = false;  // environment variables are not read
    std::function<std::optional<std::filesystem::path>(const char*)> variable;
    std::filesystem::path root = "/";  // /etc, /product... are under it (a test's own folder)
    std::function<std::optional<std::filesystem::path>()> registry;  // Windows
    // Android: what the OpenXR brokers (content providers) answer, in the order they are asked, before the folders.
    std::function<std::vector<BrokerReply>()> broker;

    static Environment system();
};

struct Discovery {
    std::optional<Manifest> manifest;
    std::optional<Error> problem;  // something names a runtime that cannot be used
    std::string source;            // "XR_RUNTIME_JSON", "registry", "broker", "active_runtime", "given"
    std::filesystem::path file;    // the manifest looked at, also when it is bad
};

// The active runtime: `given` when it is not empty, else what the machine names. Nothing at all when no runtime is
// installed. The first manifest found is the answer: a broken one is reported, never skipped for another runtime.
Discovery discover(const Environment& environment, const std::filesystem::path& given = {});

}  // namespace fa::xr
