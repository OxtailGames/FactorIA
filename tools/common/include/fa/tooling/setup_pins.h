// The table of everything `factoria setup` downloads (docs/exporting/EXPORTING_SETUP.md, "What setup downloads"): one
// entry per file (or per listing) with the version, the URL, the SHA-256 the download is checked against, and the licence.
// The installers (setup_*.cpp) read their URL from it and contain no download address of their own; a test walks the table
// (https, an allow-listed host, a version, a 64-hex hash, no duplicate id) and scans the installers for stray addresses.
//
// The versions and hashes that scripts and CI read with `sed` (the DXC, sokol-shdc and AppImage pins) stay in setup.h; the
// table is built from them at start-up, and a test keeps the two equal. Pins new in 0.40 (CMake, the Emscripten SDK
// installer) live here only.
#pragma once

#include <string>
#include <vector>

namespace fa {

// SetupPin::source
inline constexpr const char* kPinSourcePinned = "pinned";  // the file's SHA-256 is in `sha256`
inline constexpr const char* kPinSourceVendor =
    "vendor checksum";  // the vendor's own listing says it (checked at install)
// The packages are listed in the release's SHA256SUMS, signed with a FactorIA release key (fa/tooling/release_keys.h): `players`.
inline constexpr const char* kPinSourceSigned = "signed release manifest";
inline constexpr const char* kPinSourcePerFile = "per-file pins";  // no archive: every file has its hash in setup.h

struct SetupPin {
    std::string id;         // "cmake", "ffmpeg", "dxc"...: the same id can appear once per host and CPU
    std::string component;  // the `factoria setup` component that installs it ("cmake", "webplayer", "ffmpeg"...)
    std::string what;       // "CMake (Kitware's official release)"
    std::string version;
    std::string host;    // "windows" | "linux" | "macos"; "" = any
    std::string arch;    // "x64" | "aarch64"; "" = any
    std::string url;     // https://...; for a vendor-checksum entry the listing the install reads
    std::string sha256;  // 64 hex digits; "" unless source is "pinned"
    int sizeMb = 0;      // the download, approximately; 0 = unknown
    std::string licence;
    std::string source;  // kPinSource*
};

// Every pin, in a stable order.
const std::vector<SetupPin>& setup_pins();

// The pin `id` for this host and CPU ("" matches only an entry for any); nullptr when there is none.
const SetupPin* find_setup_pin(const std::string& id, const std::string& host = {}, const std::string& arch = {});

// "github.com" of "https://github.com/..."; "" when the address is not https.
std::string pin_url_host(const std::string& url);

// The hosts a pin may download from.
bool is_pin_host_allowed(const std::string& host);

// The file name at the end of a pin's URL ("cmake-3.31.6-macos-universal.tar.gz").
std::string pin_file_name(const SetupPin& pin);

}  // namespace fa
