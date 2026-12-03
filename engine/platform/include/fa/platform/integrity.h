// game.integrity(): what the running game can tell about its own files, in one report (docs/platform/PLATFORM_API.md, "game.integrity()").
// The portable part (the pack's flags, the recorded player hashes, the decision "system / hash / none") is fa/core/integrity.h;
// this adds what only the operating system knows: the code signature of the running executable (macOS: SecStaticCodeCheckValidity,
// Windows: WinVerifyTrust) and, on Android, who installed the app and which certificates signed it.
//
// Cost. Nothing is read until the first integrity_report() (a game that never asks pays nothing: no hash at launch). That first
// request starts the check of the executable in a worker thread and waits for it: the system's signature check takes a few ms;
// where the system cannot check it (Linux, an unsigned Windows .exe) and the signed pack records a hash, the whole executable
// (tens of MB) is read and hashed with SHA-256, ~0.1 s on a desktop disk, ~1 s on a slow one. The answer is then cached for the
// mounted pack (a second call returns at once). A script that cares calls game.integrity() at a loading screen, not in the middle
// of play. The worker is detached and the cache is never destroyed, so replacing the pack or quitting never waits for it.
//
// WHAT IT IS NOT: the report comes from the program it describes; a modified client can lie (see fa/core/integrity.h).
#pragma once

#include <cstdint>
#include <filesystem>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/integrity.h"
#include "fa/core/json.h"
#include "fa/core/speed_watch.h"

namespace fa {

// Android only: who installed this app and which certificate(s) signed its APK, for a server to judge.
struct InstallerIntegrity {
    std::string packageName;
    std::string installerPackage;  // "com.android.vending" for Google Play; "" when the system names none (sideloaded)
    std::vector<std::string>
        signingCertSha256;  // lower-case hex SHA-256 of each APK signing certificate (DER), as `apksigner` prints it
    std::string detail;     // "" when everything was read, else what could not be
};

struct IntegrityReport {
    PackIntegrity pack;
    ExecutableIntegrity executable;
    std::optional<InstallerIntegrity> installer;  // Android only
};

// The report for the pack mounted now (fs::mounted_pack()); computed once per mounted pack, see "Cost" above.
IntegrityReport integrity_report();
// ---- The speed-up check (fa/core/speed_watch.h) -------------------------------------------------------------------------------
// A monotonic clock in seconds that is NOT std::chrono::steady_clock, on the source a speed tool usually leaves alone (macOS:
// mach_continuous_time, Windows: GetTickCount64, Linux and Android: CLOCK_BOOTTIME, the web: Date.now); < 0 when there is none.
double platform_clock_seconds();
// The three clocks now (steady, the platform's, the wall clock), for SpeedWatch::feed. Read only by the windowed player.
ClockSample sample_clocks();

// The script's object: { pack, executable, installer?, checkedAt: {frame, time} }. `frame` and `time` are the engine's, not the
// wall clock.
Json integrity_to_json(const IntegrityReport& report, std::uint64_t frame, double time);

// ---- What each platform file (integrity_<os>.cpp) provides ----------------------------------------------------------------

// The file of the running executable (a bundle's Contents/MacOS/<name> on macOS); empty when the platform has none to read.
std::filesystem::path running_executable_path();
// What the system says about the running program's code signature (CodeSignature::Unavailable where it has no check).
CodeSignatureResult running_code_signature();
// A platform that has its own answer about the executable and no file to hash (the web: the browser serves the code; Android: the
// system checked the APK when it installed it) returns it; the others return nothing.
std::optional<ExecutableIntegrity> platform_executable_answer();
// Android: the installer and the signing certificates; nothing elsewhere.
std::optional<InstallerIntegrity> installer_integrity();

}  // namespace fa
