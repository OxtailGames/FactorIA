// game.integrity(): what the running game can tell about its own files, in one report (docs/platform/PLATFORM_API.md,
// "game.integrity()"). The portable part (the pack's flags, the recorded player hashes, the decision "system / hash /
// none") is fa/core/integrity.h; this adds what only the operating system knows: the code signature of the running
// executable (macOS: SecStaticCodeCheckValidity, Windows: WinVerifyTrust) and, on Android, who installed the app and
// which certificates signed it.
//
// Cost. Nothing is read until the first integrity_report() (a game that never asks pays nothing: no hash at launch). The ONE
// exception is the signing-certificate check of an Android app (signing_report() below): the player makes it once at start, so a
// repacked APK raises the "tampered" event without the game having to ask; it is one PackageManager read, a few ms, cached.
// That first request starts the check of the executable in a worker thread and waits for it: the system's signature
// check takes a few ms; where the system cannot check it (Linux, an unsigned Windows .exe) and the signed pack records
// a hash, the whole executable (tens of MB) is read and hashed with SHA-256, ~0.1 s on a desktop disk, ~1 s on a slow
// one. The answer is then cached for the mounted pack (a second call returns at once). A script that cares calls
// game.integrity() at a loading screen, not in the middle of play. The worker is detached and the cache is never
// destroyed, so replacing the pack or quitting never waits for it.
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

// Does the app carry the signature its export recorded? Android only; "unknown" everywhere else.
struct SigningReport {
    SigningMatch state = SigningMatch::Unknown;
    std::string detail;  // one sentence: what was compared, or why nothing was
};

struct IntegrityReport {
    PackIntegrity pack;
    ExecutableIntegrity executable;
    std::optional<InstallerIntegrity> installer;  // Android only
    SigningReport signing;
};

// The decision, with its inputs given (so the tests need no device): the certificates `pack` recorded (only a pack whose
// signature verified has any) against the signers of the running app (`installer`, nothing off Android). Unknown, with the reason,
// when either side has none; else fa::judge_signing_certs.
SigningReport judge_signing(const PackIntegrity& pack, const std::optional<InstallerIntegrity>& installer);

// The check of the pack mounted now, once per mounted pack (cached; the PackageManager is read once for the whole process, also
// by integrity_report()). Cheap and safe to call on any thread; on a platform that is not Android it answers "unknown" without
// reading anything.
SigningReport signing_report();

// The report for the pack mounted now (fs::mounted_pack()); computed once per mounted pack, see "Cost" above.
IntegrityReport integrity_report();

// ---- The speed-up check (fa/core/speed_watch.h) ---------------------------------------------------------------------
// The three clocks now, for SpeedWatch::feed: std::chrono::steady_clock (what the game's own clock reads), a second
// monotonic clock the platform offers and the wall clock. Read only by the windowed player. The second clock is the
// boot clock of fa/platform/boot_clock.h, the one the guarded clock uses, because a speed tool usually hooks the clock
// a game reads and leaves another one alone:
//   macOS, iOS  mach_continuous_time          (steady_clock is CLOCK_UPTIME_RAW)
//   Windows     the interrupt time, read from the kernel's shared page (steady_clock is QueryPerformanceCounter; a hook
//               on GetTickCount64 does not see the page)
//   Linux       CLOCK_BOOTTIME                (steady_clock is CLOCK_MONOTONIC)
//   Android     CLOCK_BOOTTIME                (steady_clock is CLOCK_MONOTONIC)
//   Web         Date.now()                    (steady_clock reads performance.now(), which is the boot clock there;
//               the wall clock is Date.now() too, so there it never votes: the verdict's voter is always "none")
// `platform` is < 0 where the system gives no boot clock: SpeedWatch then compares nothing.
ClockSample sample_clocks();

// The script's object: { pack, executable, installer?, signature, signatureDetail, repacked, checkedAt: {frame, time} }. `frame` and `time` are the engine's, not the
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
