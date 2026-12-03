// game.integrity() on the web: the browser fetches and runs the code, so the game has nothing it could check about it.
#include <emscripten.h>

#include "fa/platform/integrity.h"

namespace fa {

std::filesystem::path running_executable_path() { return {}; }

CodeSignatureResult running_code_signature() { return {CodeSignature::Unavailable, "the browser serves the code"}; }

std::optional<ExecutableIntegrity> platform_executable_answer() {
    ExecutableIntegrity out;
    out.detail = "the browser serves the code of this page: there is no executable file to check";
    return out;
}

std::optional<InstallerIntegrity> installer_integrity() { return std::nullopt; }

// std::chrono::steady_clock reads performance.now() there, so the second clock is Date.now() (a step of the user's clock longer
// than a second is dropped by SpeedWatch like a sleep).
double platform_clock_seconds() { return emscripten_date_now() * 1e-3; }

}  // namespace fa
