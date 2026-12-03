// game.integrity() on Windows: WinVerifyTrust answers whether the .exe carries an Authenticode signature that still verifies
// (a later signature of the export, by the developer's certificate). An unsigned .exe falls back to the hash in the signed pack.
// Only a chain this machine trusts (WinVerifyTrust returns 0) is "Valid", i.e. "system" and ok. A digest that does not match, a
// certificate the system already knows as revoked or the user explicitly distrusts is "Invalid" (the check asks no revocation list,
// WTD_REVOKE_NONE: it needs no network, so a certificate revoked only on a list it never fetched is not found). A signature whose
// certificate is not trusted here (a self-signed one, an unknown root, no chain, expired) is "Untrusted": anyone can make such a
// signature, so it says nothing about who the file is from, and the hash the export recorded in the signed pack decides
// (judge_executable). What each result code means is fa::code_signature_from_win_trust (fa/core/integrity.h, tested there).
#include <windows.h>
#include <softpub.h>
#include <wintrust.h>
#include <wincrypt.h>

#include <cstdint>
#include <cstdio>
#include <string>
#include <utility>

#include "fa/core/hash.h"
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

// The certificate was revoked, or the user (or an administrator) put it in the store of untrusted certificates.
bool is_distrusted(unsigned long code) {
    return code == static_cast<unsigned long>(CERT_E_REVOKED) ||
           code == static_cast<unsigned long>(TRUST_E_EXPLICIT_DISTRUST);
}

// fa::code_signature_from_win_trust writes the result codes as numbers (core includes no Windows header): keep them equal to the
// ones of this SDK. (HRESULT values are negative as LONG; the cast to uint32_t wraps to the unsigned value winerror.h prints.)
#define FA_ASSERT_WIN_CODE(name, value)                                                                                \
    static_assert(static_cast<std::uint32_t>(name) == static_cast<std::uint32_t>(value),                               \
                  #name " differs from engine/core/src/integrity.cpp")
FA_ASSERT_WIN_CODE(TRUST_E_NOSIGNATURE, 0x800B0100u);
FA_ASSERT_WIN_CODE(TRUST_E_SUBJECT_FORM_UNKNOWN, 0x800B0003u);
FA_ASSERT_WIN_CODE(TRUST_E_PROVIDER_UNKNOWN, 0x800B0001u);
FA_ASSERT_WIN_CODE(TRUST_E_BAD_DIGEST, 0x80096010u);
FA_ASSERT_WIN_CODE(CRYPT_E_HASH_VALUE, 0x80091007u);
FA_ASSERT_WIN_CODE(CERT_E_REVOKED, 0x800B010Cu);
FA_ASSERT_WIN_CODE(TRUST_E_EXPLICIT_DISTRUST, 0x800B0111u);
FA_ASSERT_WIN_CODE(CERT_E_EXPIRED, 0x800B0101u);
FA_ASSERT_WIN_CODE(CERT_E_UNTRUSTEDROOT, 0x800B0109u);
FA_ASSERT_WIN_CODE(CERT_E_UNTRUSTEDCA, 0x800B0112u);
FA_ASSERT_WIN_CODE(CERT_E_UNTRUSTEDTESTROOT, 0x800B010Du);
FA_ASSERT_WIN_CODE(CERT_E_CHAINING, 0x800B010Au);
FA_ASSERT_WIN_CODE(CERT_E_WRONG_USAGE, 0x800B0110u);
FA_ASSERT_WIN_CODE(CERT_E_PURPOSE, 0x800B0106u);
FA_ASSERT_WIN_CODE(CERT_E_ROLE, 0x800B0103u);
FA_ASSERT_WIN_CODE(CERT_E_VALIDITYPERIODNESTING, 0x800B0102u);
FA_ASSERT_WIN_CODE(TRUST_E_SUBJECT_NOT_TRUSTED, 0x800B0004u);
#undef FA_ASSERT_WIN_CODE

struct SignerCertificate {
    std::string subject;  // the display name, UTF-8; "" when it cannot be read
    std::string sha256;   // SHA-256 of the DER certificate, lower-case hex; "" when it cannot be read
};

// The certificate that signed the file (the first of the signer's chain). `state` is the WinVerifyTrust state handle
// (WTD_STATEACTION_VERIFY not yet closed).
SignerCertificate signer_certificate(HANDLE state) {
    SignerCertificate out;
    if (!state) return out;
    CRYPT_PROVIDER_DATA* provider = WTHelperProvDataFromStateData(state);
    if (!provider) return out;
    CRYPT_PROVIDER_SGNR* signer = WTHelperGetProvSignerFromChain(provider, 0, FALSE, 0);
    if (!signer) return out;
    CRYPT_PROVIDER_CERT* cert = WTHelperGetProvCertFromChain(signer, 0);
    if (!cert || !cert->pCert) return out;
    // The hash of the DER bytes of the certificate: what `certutil -hashfile` and the certificate's "Thumbprint (sha256)" show.
    if (cert->pCert->pbCertEncoded && cert->pCert->cbCertEncoded > 0)
        out.sha256 = sha256_hex(cert->pCert->pbCertEncoded, static_cast<std::size_t>(cert->pCert->cbCertEncoded));
    const DWORD n = CertGetNameStringW(cert->pCert, CERT_NAME_SIMPLE_DISPLAY_TYPE, 0, nullptr, nullptr, 0);
    if (n <= 1) return out;
    std::wstring wide(n, L'\0');
    CertGetNameStringW(cert->pCert, CERT_NAME_SIMPLE_DISPLAY_TYPE, 0, nullptr, wide.data(), n);
    wide.resize(n - 1);
    const int bytes =
        WideCharToMultiByte(CP_UTF8, 0, wide.c_str(), static_cast<int>(wide.size()), nullptr, 0, nullptr, nullptr);
    if (bytes <= 0) return out;
    std::string text(static_cast<std::size_t>(bytes), '\0');
    WideCharToMultiByte(CP_UTF8, 0, wide.c_str(), static_cast<int>(wide.size()), text.data(), bytes, nullptr, nullptr);
    out.subject = std::move(text);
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
    const CodeSignature state = code_signature_from_win_trust(static_cast<std::uint32_t>(code));
    // Who signed it (a server compares this with the certificate the publisher uses; docs: "What it does not prove").
    SignerCertificate who;
    // Only a result that names a signer has a certificate to read: Valid, Invalid (the signature does not match the
    // file) and Untrusted (signed, but the chain is not trusted here). Unsigned, Unavailable and the rest have none.
    if (state == CodeSignature::Valid || state == CodeSignature::Invalid || state == CodeSignature::Untrusted)
        who = signer_certificate(data.hWVTStateData);
    data.dwStateAction = WTD_STATEACTION_CLOSE;
    WinVerifyTrust(no_window, &action, &data);
    const std::string by = who.subject.empty() ? std::string() : ", signed by \"" + who.subject + "\"";
    switch (state) {
        case CodeSignature::Valid:
            return {CodeSignature::Valid,
                    "the Authenticode signature of the executable is valid" + by + "; the system checked it",
                    who.subject, who.sha256};
        case CodeSignature::Unsigned: return {CodeSignature::Unsigned, "the executable has no Authenticode signature"};
        case CodeSignature::Invalid:
            if (is_distrusted(code))
                return {
                    CodeSignature::Invalid,
                    "the certificate that signed the executable is marked as revoked or explicitly distrusted on this "
                    "machine (WinVerifyTrust " +
                        hex32(code) + ")" + by,
                    who.subject, who.sha256};
            return {CodeSignature::Invalid,
                    "the executable was changed after it was signed (WinVerifyTrust " + hex32(code) + ")", who.subject,
                    who.sha256};
        case CodeSignature::Untrusted:
            return {CodeSignature::Untrusted,
                    "the executable has a signature, but this machine does not trust its certificate (WinVerifyTrust " +
                        hex32(code) + ")" + by,
                    who.subject, who.sha256};
        case CodeSignature::Unavailable: break;
    }
    // Anything else (a system error, a format the provider cannot read): the system gave no verdict, the hash decides.
    return {CodeSignature::Unavailable,
            "the signature of the executable could not be checked (WinVerifyTrust " + hex32(code) + ")", who.subject,
            who.sha256};
}

std::optional<ExecutableIntegrity> platform_executable_answer() { return std::nullopt; }

std::optional<InstallerIntegrity> installer_integrity() { return std::nullopt; }

// GetTickCount64 counts milliseconds since boot (it includes the time asleep), from the system's interrupt time, a source the
// tools that hook QueryPerformanceCounter (std::chrono::steady_clock) often leave alone.
double platform_clock_seconds() { return double(GetTickCount64()) * 1e-3; }

}  // namespace fa
