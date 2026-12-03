// game.integrity() on Linux: the system verifies no code signature of an executable, so the executable is judged by its hash
// against the one the signed pack recorded (fa/core/integrity.h).
#include <string>
#include <system_error>

#include <time.h>

#include "fa/platform/integrity.h"

namespace fa {

std::filesystem::path running_executable_path() {
    std::error_code ec;
    std::filesystem::path self = std::filesystem::read_symlink("/proc/self/exe", ec);
    if (ec) return {};
    // A running program whose file was replaced or removed reads as "<path> (deleted)": this is the name of the file it was (the
    // name the export recorded its hash under). The bytes are not read from this path (a game updated while it runs has the new
    // version there, or nothing): integrity_report() hashes /proc/self/exe, the file this process runs, by passing it to
    // judge_executable as `read_from`; this path only names the executable.
    std::string text = self.generic_string();
    const std::string deleted = " (deleted)";
    if (text.size() > deleted.size() && text.compare(text.size() - deleted.size(), deleted.size(), deleted) == 0) {
        text.resize(text.size() - deleted.size());
        return std::filesystem::path(text);
    }
    return self;
}

CodeSignatureResult running_code_signature() {
    return {CodeSignature::Unavailable, "Linux does not verify the signature of an executable"};
}

std::optional<ExecutableIntegrity> platform_executable_answer() { return std::nullopt; }

std::optional<InstallerIntegrity> installer_integrity() { return std::nullopt; }

// CLOCK_BOOTTIME counts the time asleep too; std::chrono::steady_clock is CLOCK_MONOTONIC.
double platform_clock_seconds() {
    timespec ts{};
    if (clock_gettime(CLOCK_BOOTTIME, &ts) != 0) return -1.0;
    return double(ts.tv_sec) + double(ts.tv_nsec) * 1e-9;
}

}  // namespace fa
