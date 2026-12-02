// game.integrity() on Linux: the system verifies no code signature of an executable, so the executable is judged by its hash
// against the one the signed pack recorded (fa/core/integrity.h).
#include <system_error>

#include "fa/platform/integrity.h"

namespace fa {

std::filesystem::path running_executable_path() {
    std::error_code ec;
    std::filesystem::path self = std::filesystem::read_symlink("/proc/self/exe", ec);
    return ec ? std::filesystem::path() : self;
}

CodeSignatureResult running_code_signature() {
    return {CodeSignature::Unavailable, "Linux does not verify the signature of an executable"};
}

std::optional<ExecutableIntegrity> platform_executable_answer() { return std::nullopt; }

std::optional<InstallerIntegrity> installer_integrity() { return std::nullopt; }

}  // namespace fa
