// Engine updates for the downloaded packages (docs/GETTING_STARTED.md, "Updates").
//
// The editor checks GitHub Releases when it opens (unless the user turned that off: update_check_enabled) and, when a newer
// version is published, shows its release notes with Update / Not now. Update downloads this OS's package and replaces the
// files of the folder factoria runs from, after checking it:
//   1. every address (the package, SHA256SUMS, SHA256SUMS.sig) is https on github.com, and after the redirects on a
//      githubusercontent.com host;
//   2. SHA256SUMS carries a valid signature of a FactorIA release key (fa/tooling/release_keys.h);
//   3. the package has the size GitHub lists and the SHA-256 the signed list gives for its name;
//   4. macOS: every Mach-O file of the package passes `codesign --verify --strict` and carries the Team ID of the running
//      factoria. (Windows: Authenticode is future work, it needs the code-signing certificate of the Windows milestone M8.)
// A release without SHA256SUMS (older than 0.40.0) is shown but never installed. Any failed check leaves the installation
// as it was. Builds from source have no update repository (FA_UPDATE_REPO is empty, see CMakeLists.txt) and never update.
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/ai/http.h"
#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct UpdateInfo {
    std::string current;            // this build's version (FA_ENGINE_VERSION)
    std::string latest;             // newest published release newer than `current`; "" = up to date
    std::string packageUrl;         // download of this OS's package in that release
    std::uint64_t packageSize = 0;  // bytes (0 = unknown)
    std::string notes;              // Markdown: the notes of every release newer than `current`, newest first
    // The signed list of checksums of that release and its signature (assets SHA256SUMS and SHA256SUMS.sig); "" = the release
    // has none (it is older than 0.40.0): it is offered with a link to the Releases page, never installed.
    std::string manifestUrl, signatureUrl;
    std::string releasesUrl;  // the Releases page of the repository, where a refused update is downloaded by hand
    bool available() const { return !latest.empty(); }
    // True when install_update can check the download (the release has its signed list).
    bool verifiable() const { return !manifestUrl.empty() && !signatureUrl.empty(); }
};

// What install_update trusts. Tests pass their own; the editor passes nothing.
struct UpdateTrust {
    // The keys SHA256SUMS may be signed with; empty = the compiled-in release keys (fa/tooling/release_keys.h).
    std::vector<crypto::Ed25519PublicKey> releaseKeys;
    // macOS: the Team ID the package's executables must carry; none = the Team ID of the running factoria.
    std::optional<std::string> teamId;
};

// GitHub "owner/repo" this build updates from; "" when updates are off (builds from source, and the Linux AppImage,
// which is a read-only mount).
std::string update_repo();
// Name of this OS's release package: FactorIA-windows-x64.zip, FactorIA-macos-universal.tar.gz,
// FactorIA-linux-x64.tar.gz.
std::string update_package_name();
// True when version `a` is newer than `b` ("1.10.0" > "1.9.2"; a leading "v" is ignored).
bool version_newer(std::string_view a, std::string_view b);

// Reads a GitHub "list releases" reply (drafts and pre-releases are skipped).
Result<UpdateInfo> parse_releases(const Json& releases, std::string_view current);
// Asks GitHub for the releases of update_repo(). Up to date (or updates off) => !available().
Result<UpdateInfo> check_for_update(const ai::HttpTransport& http = ai::http_request);

// Downloads the package, checks it (the list above) and replaces the files and folders (mobile/, the prebuilt Android and iOS
// players) of `installDir` with the ones in it. A replaced file or folder is kept as <name>.old, since Windows cannot overwrite
// a running exe (it can rename it); a failure while swapping puts the old ones back. A check that fails returns an error that
// names what was wrong (which file, the value expected and the one found) and the Releases page, deletes the download folder
// and changes nothing in `installDir`. `progress` gets 0..1 while downloading.
Result<void> install_update(const UpdateInfo& info, const std::filesystem::path& installDir,
                            const std::function<void(double)>& progress = {},
                            const ai::HttpTransport& http = ai::http_request, const UpdateTrust& trust = {});

// True when `url` is an address an update may be downloaded from: https on github.com or a githubusercontent.com host (no
// user name, no port other than 443).
bool update_url_allowed(std::string_view url);

// The Mach-O files (executables, libraries, universal binaries) under `root`, by their first bytes, relative paths sorted.
std::vector<std::filesystem::path> find_macho_files(const std::filesystem::path& root);
// macOS: every Mach-O file under `root` passes `codesign --verify --strict` and carries the Team ID `expectedTeamId` (empty =
// the running factoria's). Other systems: nothing to check (Authenticode is future work), returns success.
Result<void> check_code_signatures(const std::filesystem::path& root, const std::string& expectedTeamId = {});

// "https://github.com/<owner>/<repo>/releases" of update_repo() (of FactorIA's repository when updates are off).
std::string update_releases_url();

// The editor's own setting "check for updates when the editor opens": a file with one key, `checkAtStart`
// ({"checkAtStart": false}), in the user config folder (fa/tooling/user_config.h). Default on, also for a missing, unreadable
// or malformed file. Turning it off does not stop the manual Help > Check for Updates.
std::string update_settings_file();
bool update_check_enabled(const std::string& file);
Result<void> set_update_check_enabled(const std::string& file, bool enabled);
// Deletes the <name>.old files and folders and the download folder a previous install_update left in `installDir`.
void remove_update_leftovers(const std::filesystem::path& installDir);

// Starts `factoria editor [projectDir]` from executable_dir() as a new process (the restart after an update).
Result<void> start_editor_process(const std::string& projectDir);

}  // namespace fa
