// Private declarations shared by the setup_*.cpp files (the public API is fa/tooling/setup.h).
//
//   setup.cpp          context defaults, status/install dispatch, JSON, commands, the helpers the export asks for
//   setup_core.cpp     downloading (curl), checksums, unpacking, moving into place, the install bookkeeping
//   setup_android.cpp  JDK + Android SDK
//   setup_players.cpp  factoria_player of the other OSes + prebuilt mobile libraries
//   setup_webplayer.cpp the web player built from the checkout (Emscripten)
//   setup_cmake.cpp    CMake for the iOS export
//   setup_xcode.cpp    Xcode: status and guidance
//   setup_appimage.cpp appimagetool + the AppImage runtime (Linux x86_64)
//   setup_shaders.cpp  sokol-shdc, the shader compiler of custom materials (and where it is looked for)
//   setup_ffmpeg.cpp   ffmpeg, which --record-video turns a recording into an .mp4 with
//   setup_directstorage.cpp the DirectStorage DLLs a Windows export puts next to the game
//   setup_dxc.cpp      DXC, the compiler of the engine's ray tracing kernels (a contributor's tool)
//   setup_vendor_sdks.cpp  the DLLs of NVIDIA Streamline, Intel XeSS and AMD FidelityFX a Windows export ships (and what a project can use)
//   setup_vscode.cpp   the VS Code extension of the script debugger (copied from the binary, nothing is downloaded)
//   setup_launcher.cpp the app that opens the editor with the FactorIA icon (macOS ~/Applications, Linux .desktop)
#pragma once

#include <chrono>
#include <filesystem>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/tooling/export.h"  // executable_dir()
#include "fa/tooling/setup.h"
#include "fa/tooling/setup_parse.h"
#include "fa/tooling/setup_pins.h"

namespace fa::setup_detail {

namespace stdfs = std::filesystem;

// A failed step: a stable code (see SetupResult::code) and the teaching error.
struct Fail {
    std::string code;
    Error error;
};

// "190 MB", "1.2 GB", "512 KB".
std::string format_bytes(std::uint64_t bytes);
// Whole megabytes, rounded up (for installSizeMb).
int megabytes(std::uint64_t bytes);

inline std::string exe_suffix(const std::string& hostOs) { return hostOs == "windows" ? ".exe" : ""; }

// The folder of the running factoria (where mobile/ and sokol-shdc are looked for), or the one a test set.
inline stdfs::path exe_dir(const SetupContext& ctx) {
    return ctx.executableDir.empty() ? executable_dir() : stdfs::path(ctx.executableDir);
}

bool is_file(const stdfs::path& p);
bool is_dir(const stdfs::path& p);

// ---- the install bookkeeping ---------------------------------------------------------------------------------------

// Collects the steps of one install, owns its staging folder (<home>/staging/<component>, emptied at the start and
// removed at the end, also when the install fails) and builds the result.
class Installer {
public:
    Installer(const SetupContext& ctx, std::string component);
    ~Installer();
    Installer(const Installer&) = delete;
    Installer& operator=(const Installer&) = delete;

    const SetupContext& ctx;
    SetupReport report;

    // The staging folder: created (and emptied of what a crashed run left) on the first use, so an install that has
    // nothing to download writes nothing.
    stdfs::path staging();
    // A fresh empty folder inside the staging folder.
    stdfs::path make_staging_subdir(const std::string& name);

    void add_step(SetupStep step);
    SetupResult fail(const Fail& f);
    SetupResult fail(std::string code, Error error);
    SetupResult finish();

    double elapsed() const;

    // A download of the pin table whose SHA-256 (or the vendor's checksum) matched: finish() writes it to
    // <home>/tools/sources/<component>.json, which `setup.status` reads back as the component's origin.
    // `release` is for the `players` pin: the tag of the release the packages came from. `check` says how the download
    // was checked ("signed manifest", "GitHub digest", "SHA-1 of Google's listing..."); setup.status shows both.
    // `pin.version` is what the record keeps as the version: pass a copy of the pin with the version that was really
    // installed.
    void record_pin(const SetupPin& pin, bool hashChecked, std::string release = {}, std::string check = {});

private:
    struct RecordedPin {
        SetupPin pin;
        bool hashChecked = false;
        std::string release, check;
    };
    std::vector<RecordedPin> pins_;
    stdfs::path staging_;
    bool staged_ = false;
    std::chrono::steady_clock::time_point start_;
};

// Stopwatch for one step.
class StepTimer {
public:
    StepTimer() : start_(std::chrono::steady_clock::now()) {}
    double seconds() const { return std::chrono::duration<double>(std::chrono::steady_clock::now() - start_).count(); }

private:
    std::chrono::steady_clock::time_point start_;
};

// ---- network ---------------------------------------------------------------------------------------------------------

// Downloads `url` to `destination` through ctx.fetch with progress lines ("Downloading <what> (190 MB): 40%"). `bytes`
// receives the size of the file when it is not null. `maxBytes` (0 = none) refuses a bigger file and `githubReleaseOnly`
// one that did not end on a GitHub release address (DownloadRequest). A file over `maxBytes` (curl's limit, or the size
// of the file that arrived) fails with code `checksum_mismatch`, and nothing is kept.
std::optional<Fail> download_file(const SetupContext& ctx, const std::string& url, const stdfs::path& destination,
                                  const std::string& what, std::uint64_t expectedBytes, std::uint64_t* bytes = nullptr,
                                  const std::vector<std::string>& headers = {}, std::uint64_t maxBytes = 0,
                                  bool githubReleaseOnly = false);

// Downloads a small text (a JSON or XML listing) into memory. `httpStatus` receives the server's status on an HTTP
// error (404...). The temporary file lives in the staging folder `scratch`. A reply over `maxBytes` (0: 4 MB) fails with
// code `checksum_mismatch` (as download_file does over its `maxBytes`), and its hint names `url` and says to try again later.
std::optional<Fail> fetch_text(const SetupContext& ctx, const std::string& url, const std::string& what,
                               const stdfs::path& scratch, std::string& out, int* httpStatus = nullptr,
                               const std::vector<std::string>& headers = {}, std::uint64_t maxBytes = 0);

// "sha1" or "sha256" of `file` against `expected` (hex, case-insensitive). The Error names the file and both values.
std::optional<Fail> verify_checksum(const stdfs::path& file, const std::string& type, const std::string& expected,
                                    const std::string& what);

// The hash a pin is checked against: the table's, or the one a test put in the SetupTestSeams of the context under the
// pin's id.
std::string pin_sha256(const SetupContext& ctx, const SetupPin& pin);

// Where the install of `component` records its pins, and what `setup.status` shows from it.
stdfs::path pin_record_path(const SetupContext& ctx, const std::string& component);
// The origin of an installed component: the pins of the table for this host, with what the install recorded (hashChecked
// is "unknown" when no record exists: an install by an older factoria, or by hand).
std::vector<SetupOrigin> component_origin(const SetupContext& ctx, const std::string& component);

// ---- files ----------------------------------------------------------------------------------------------------------

// Unpacks a .zip, .tar.gz or .tgz into `destination` (created). macOS and Windows use the system bsdtar
// (/usr/bin/tar, %SystemRoot%\System32\tar.exe), Linux `tar` and `unzip`. `only`, when not empty, lists the archive entries
// to unpack (exact names, no wildcards: the tools read `*`, `?` and `[` in them as patterns); nothing else is written, so a
// release with hundreds of files, some nested deeper than Windows' MAX_PATH, unpacks only what the caller keeps. An entry
// the archive does not hold fails the unpack and the Error says so.
std::optional<Fail> extract_archive(const SetupContext& ctx, const stdfs::path& archive, const stdfs::path& destination,
                                    const std::vector<std::string>& only = {});

// Moves `from` to `to`, replacing what is there: the old folder is renamed aside first and removed once the new one is in
// place; when the move fails the old one is put back.
std::optional<Fail> replace_dir(const stdfs::path& from, const stdfs::path& to);

// The id of this process (the `.old-<pid>-<n>` folder replace_dir makes belongs to the process that made it, for as long as it runs).
int current_process_id();

// The folder that holds the one top-level folder of an unpacked archive (cmake-3.31.6-.../, FactorIA/...): `root` itself
// when it holds several entries or none.
stdfs::path single_child_dir(const stdfs::path& root);

// Adds the execute bits to `file` (POSIX).
void make_executable(const stdfs::path& file);
void make_tree_executable(const stdfs::path& dir);  // every regular file of <dir> (cmdline-tools/bin)

// ---- components -----------------------------------------------------------------------------------------------------

SetupComponent android_status(const SetupContext& ctx, bool fetchLicenses);
SetupResult android_install(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent players_status(const SetupContext& ctx);
std::string installed_player_path(const SetupContext& ctx, const std::string& platform);  // "" when not installed
std::string installed_mobile_path(const SetupContext& ctx);                               // "" when not installed
SetupResult players_install(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent webplayer_status(const SetupContext& ctx);
SetupResult webplayer_install(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent cmake_status(const SetupContext& ctx);
std::string find_cmake_path(const SetupContext& ctx);  // the first CMake 3.24+ found, "" when none
SetupResult cmake_install(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent xcode_status(const SetupContext& ctx);
SetupResult xcode_install(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent appimage_status(const SetupContext& ctx);
AppImageTools installed_appimage_path(const SetupContext& ctx);  // both empty when not installed
SetupResult appimage_install(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent shaders_status(const SetupContext& ctx);
SetupResult shaders_install(const SetupContext& ctx, const SetupInstallOptions& options);
// The install of one given binary entry (tests pass one whose hash matches their fake download; null = unsupported).
SetupResult shaders_install_binary(const SetupContext& ctx, const SetupInstallOptions& options,
                                   const SokolShdcBinary* bin);

SetupComponent ffmpeg_status(const SetupContext& ctx);
SetupResult ffmpeg_install(const SetupContext& ctx, const SetupInstallOptions& options);
// The install of one given binary entry (tests pass one whose hash matches their fake download; null = unsupported).
SetupResult ffmpeg_install_binary(const SetupContext& ctx, const SetupInstallOptions& options, const FfmpegBinary* bin);

SetupComponent directstorage_status(const SetupContext& ctx);
SetupResult directstorage_install(const SetupContext& ctx, const SetupInstallOptions& options);
// The install of one given package (tests pass one whose hash matches their fake download, and its `url`; "" = NuGet's).
SetupResult directstorage_install_package(const SetupContext& ctx, const SetupInstallOptions& options,
                                          const DirectStoragePackage& package, const std::string& url);

SetupComponent dxc_status(const SetupContext& ctx);
SetupResult dxc_install(const SetupContext& ctx, const SetupInstallOptions& options);
// The install of one given build (tests pass one whose hash matches their fake download, and its `url`; "" = GitHub's;
// null = unsupported).
SetupResult dxc_install_build(const SetupContext& ctx, const SetupInstallOptions& options, const DxcBuild* build,
                              const std::string& url);

// streamline, xess and fidelityfx (fa/tooling/setup.h, VendorSdk). The install of one given SDK (tests pass one whose hashes
// match their fake downloads).
SetupComponent vendor_sdk_status(const SetupContext& ctx, const VendorSdk& sdk, bool fetchLicenses);
SetupResult vendor_sdk_install(const SetupContext& ctx, const SetupInstallOptions& options, const VendorSdk& sdk);
SetupComponent vendor_sdk_status_by_id(const SetupContext& ctx, const std::string& id, bool fetchLicenses);
SetupResult vendor_sdk_install_by_id(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent vscode_status(const SetupContext& ctx);
SetupResult vscode_install(const SetupContext& ctx, const SetupInstallOptions& options);

SetupComponent launcher_status(const SetupContext& ctx);
SetupResult launcher_install(const SetupContext& ctx, const SetupInstallOptions& options);

// What the three installers and the status share about Java and the SDK folders.
bool jdk_usable(const std::string& dir);              // bin/java + bin/javac + Java 17 or newer
bool sdk_looks_ok(const std::string& dir);            // platform-tools/, platforms/ or licenses/
stdfs::path find_sdkmanager(const stdfs::path& sdk);  // cmdline-tools/<latest|version>/bin/sdkmanager[.bat], or empty
bool sdk_license_accepted(const stdfs::path& sdk);    // licenses/android-sdk-license exists and is not empty

// The repository listing of the Android SDK (cached in ctx.cache for a few minutes when there is one).
std::optional<Fail> fetch_sdk_repository(const SetupContext& ctx, const stdfs::path& scratch, SdkRepositoryInfo& out);

}  // namespace fa::setup_detail
