// game.integrity() on Windows: WinVerifyTrust answers whether the .exe carries an Authenticode signature that still verifies
// (a later signature of the export, by the developer's certificate). An unsigned .exe falls back to the hash in the signed pack.
// Only a chain this machine trusts (WinVerifyTrust returns 0) is "Valid", i.e. "system" and ok. A digest that does not match, a
// revoked certificate or one the user explicitly distrusts is "Invalid". A signature whose certificate is not trusted here (a
// self-signed one, an unknown root, no chain, expired) is "Untrusted": anyone can make such a signature, so it says nothing about
// who the file is from, and the hash the export recorded in the signed pack decides (judge_executable).
#include <windows.h>
#include <softpub.h>
#include <wintrust.h>
#include <wincrypt.h>

#include <cstdio>
#include <string>

#include "fa/platform/integrity.h"

// Older MinGW headers lack some of these (the values are the documented ones).
#ifndef WTD_REVOCATION_CHECK_NONE
#define WTD_REVOCATION_CHECK_NONE 0x00000010
#endif
#ifndef WTD_CACHE_ONLY_URL_RETRIEVAL
#define WTD_CACHE_ONLY_URL_RETRIEVAL 0x00001000
#endif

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

// The digest does not match: the file was changed after it was signed.
bool is_tampering(unsigned long code) {
    return code == static_cast<unsigned long>(TRUST_E_BAD_DIGEST) ||
           code == static_cast<unsigned long>(CRYPT_E_HASH_VALUE);
}

// The certificate was revoked, or the user (or an administrator) put it in the store of untrusted certificates.
bool is_distrusted(unsigned long code) {
    return code == static_cast<unsigned long>(CERT_E_REVOKED) ||
           code == static_cast<unsigned long>(TRUST_E_EXPLICIT_DISTRUST);
}

// There is a signature, but this machine has no chain of trust for its certificate. (No revocation code is listed: with
// WTD_REVOKE_NONE the check never looks at a revocation list, so CERT_E_REVOCATION_FAILURE and CRYPT_E_REVOCATION_OFFLINE cannot come.)
bool is_untrusted(unsigned long code) {
    static const unsigned long codes[] = {
        static_cast<unsigned long>(CERT_E_EXPIRED),
        static_cast<unsigned long>(CERT_E_UNTRUSTEDROOT),
        static_cast<unsigned long>(CERT_E_UNTRUSTEDCA),
        static_cast<unsigned long>(CERT_E_UNTRUSTEDTESTROOT),
        static_cast<unsigned long>(CERT_E_CHAINING),
        static_cast<unsigned long>(CERT_E_WRONG_USAGE),
        static_cast<unsigned long>(CERT_E_PURPOSE),
        static_cast<unsigned long>(CERT_E_ROLE),
        static_cast<unsigned long>(CERT_E_VALIDITYPERIODNESTING),
        static_cast<unsigned long>(TRUST_E_SUBJECT_NOT_TRUSTED),
    };
    for (unsigned long c : codes)
        if (c == code) return true;
    return false;
}

// The display name of the certificate that signed the file, "" when it cannot be read. `state` is the WinVerifyTrust state handle
// (WTD_STATEACTION_VERIFY not yet closed).
std::string signer_subject(HANDLE state) {
    if (!state) return {};
    CRYPT_PROVIDER_DATA* provider = WTHelperProvDataFromStateData(state);
    if (!provider) return {};
    CRYPT_PROVIDER_SGNR* signer = WTHelperGetProvSignerFromChain(provider, 0, FALSE, 0);
    if (!signer) return {};
    CRYPT_PROVIDER_CERT* cert = WTHelperGetProvCertFromChain(signer, 0);
    if (!cert || !cert->pCert) return {};
    const DWORD n = CertGetNameStringW(cert->pCert, CERT_NAME_SIMPLE_DISPLAY_TYPE, 0, nullptr, nullptr, 0);
    if (n <= 1) return {};
    std::wstring wide(n, L'\0');
    CertGetNameStringW(cert->pCert, CERT_NAME_SIMPLE_DISPLAY_TYPE, 0, nullptr, wide.data(), n);
    wide.resize(n - 1);
    const int bytes =
        WideCharToMultiByte(CP_UTF8, 0, wide.c_str(), static_cast<int>(wide.size()), nullptr, 0, nullptr, nullptr);
    if (bytes <= 0) return {};
    std::string out(static_cast<std::size_t>(bytes), '\0');
    WideCharToMultiByte(CP_UTF8, 0, wide.c_str(), static_cast<int>(wide.size()), out.data(), bytes, nullptr, nullptr);
    return out;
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
    const unsigned long code = static_cast<unsigned long>(status);
    // Who signed it (a server compares this with the certificate the publisher uses; docs: "What it does not prove").
    std::string subject;
    if (code != static_cast<unsigned long>(TRUST_E_NOSIGNATURE) &&
        code != static_cast<unsigned long>(TRUST_E_SUBJECT_FORM_UNKNOWN) &&
        code != static_cast<unsigned long>(TRUST_E_PROVIDER_UNKNOWN))
        subject = signer_subject(data.hWVTStateData);
    data.dwStateAction = WTD_STATEACTION_CLOSE;
    WinVerifyTrust(no_window, &action, &data);
    const std::string by = subject.empty() ? std::string() : ", signed by \"" + subject + "\"";
    if (status == ERROR_SUCCESS)
        return {CodeSignature::Valid,
                "the Authenticode signature of the executable is valid" + by + "; the system checked it", subject};
    if (code == static_cast<unsigned long>(TRUST_E_NOSIGNATURE) ||
        code == static_cast<unsigned long>(TRUST_E_SUBJECT_FORM_UNKNOWN) ||
        code == static_cast<unsigned long>(TRUST_E_PROVIDER_UNKNOWN))
        return {CodeSignature::Unsigned, "the executable has no Authenticode signature"};
    if (is_tampering(code))
        return {CodeSignature::Invalid,
                "the executable was changed after it was signed (WinVerifyTrust " + hex32(code) + ")", subject};
    if (is_distrusted(code))
        return {CodeSignature::Invalid,
                "the certificate that signed the executable was revoked or is explicitly distrusted (WinVerifyTrust " +
                    hex32(code) + ")" + by,
                subject};
    if (is_untrusted(code))
        return {CodeSignature::Untrusted,
                "the executable has a signature, but this machine does not trust its certificate (WinVerifyTrust " +
                    hex32(code) + ")" + by,
                subject};
    // Anything else (a system error, a format the provider cannot read): the system gave no verdict, the hash decides.
    return {CodeSignature::Unavailable,
            "the signature of the executable could not be checked (WinVerifyTrust " + hex32(code) + ")", subject};
}

std::optional<ExecutableIntegrity> platform_executable_answer() { return std::nullopt; }

std::optional<InstallerIntegrity> installer_integrity() { return std::nullopt; }

}  // namespace fa
