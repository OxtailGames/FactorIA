// game.integrity() on Windows: WinVerifyTrust answers whether the .exe carries an Authenticode signature that still verifies
// (a later signature of the export, by the developer's certificate). An unsigned .exe falls back to the hash in the signed pack.
#include <windows.h>
#include <softpub.h>
#include <wintrust.h>

#include <cstdio>
#include <string>

#include "fa/platform/integrity.h"

namespace fa {

std::filesystem::path running_executable_path() {
    std::wstring buffer(512, L'\0');
    for (int attempt = 0; attempt < 8; ++attempt) {
        const DWORD n = GetModuleFileNameW(nullptr, buffer.data(), static_cast<DWORD>(buffer.size()));
        if (n == 0) return {};
        if (n < buffer.size()) {
            buffer.resize(n);
            return std::filesystem::path(buffer);
        }
        buffer.resize(buffer.size() * 2);
    }
    return {};
}

namespace {

std::string hex32(unsigned long v) {
    char text[16];
    std::snprintf(text, sizeof text, "0x%08lX", v);
    return text;
}

}  // namespace

CodeSignatureResult running_code_signature() {
    const std::filesystem::path exe = running_executable_path();
    if (exe.empty()) return {CodeSignature::Unavailable, "the path of the executable is not known"};
    const std::wstring wide = exe.wstring();
    WINTRUST_FILE_INFO file{};
    file.cbStruct = sizeof file;
    file.pcwszFilePath = wide.c_str();
    WINTRUST_DATA data{};
    data.cbStruct = sizeof data;
    data.dwUIChoice = WTD_UI_NONE;
    // No revocation lists and no downloads: the check must not wait for a network, and what it answers is "was the file changed
    // after it was signed", which the digest settles.
    data.fdwRevocationChecks = WTD_REVOKE_NONE;
    data.dwUnionChoice = WTD_CHOICE_FILE;
    data.pFile = &file;
    data.dwStateAction = WTD_STATEACTION_VERIFY;
    data.dwProvFlags = WTD_CACHE_ONLY_URL_RETRIEVAL | WTD_REVOCATION_CHECK_NONE;
    // INVALID_HANDLE_VALUE as the window: no user interface (the documented value for a check that must not show any).
    const HWND no_window = reinterpret_cast<HWND>(INVALID_HANDLE_VALUE);
    GUID action = WINTRUST_ACTION_GENERIC_VERIFY_V2;
    const LONG status = WinVerifyTrust(no_window, &action, &data);
    data.dwStateAction = WTD_STATEACTION_CLOSE;
    WinVerifyTrust(no_window, &action, &data);
    const unsigned long code = static_cast<unsigned long>(status);
    if (status == ERROR_SUCCESS) return {CodeSignature::Valid, "the Authenticode signature of the executable is valid"};
    if (code == static_cast<unsigned long>(TRUST_E_NOSIGNATURE) ||
        code == static_cast<unsigned long>(TRUST_E_SUBJECT_FORM_UNKNOWN) ||
        code == static_cast<unsigned long>(TRUST_E_PROVIDER_UNKNOWN))
        return {CodeSignature::Unsigned, "the executable has no Authenticode signature"};
    if (code == static_cast<unsigned long>(TRUST_E_BAD_DIGEST))
        return {CodeSignature::Invalid, "the executable was changed after it was signed (WinVerifyTrust " + hex32(code) + ")"};
    return {CodeSignature::Invalid, "the Authenticode signature of the executable does not verify (WinVerifyTrust " + hex32(code) + ")"};
}

std::optional<ExecutableIntegrity> platform_executable_answer() { return std::nullopt; }

std::optional<InstallerIntegrity> installer_integrity() { return std::nullopt; }

}  // namespace fa
