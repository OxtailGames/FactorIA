// The secret store on Windows (secret_store_impl.h).
//
// Keys: a DPAPI blob (CryptProtectData in the current user's scope) in <folder>\<name>.dpapi, written like every private file
// (fs::write_private: owner-only DACL, temporary file + atomic replace). Only this Windows user on this machine (or a roaming
// profile of the same user) can open it, and the entropy binds it to its app id and name, so a blob copied to another name
// does not open. A key file is only ever created, never replaced.
//
// Counters: generic credentials of the Credential Manager, "FactorIA/<app id>/counter/<name>", kept on this machine
// (CRED_PERSIST_LOCAL_MACHINE). They live outside the game's folders, so restoring a copy of %LOCALAPPDATA%\<app id> (saves
// and key together) does not bring back an older counter: that is the point of the counter.
//
// Every path goes through the UTF-8 helpers of fa::fs and the wide Windows APIs; nothing passes through the ANSI code page.
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
// After windows.h (WIN32_LEAN_AND_MEAN leaves them out of it):
#include <wincred.h>
#include <wincrypt.h>

#include <cstdint>
#include <string>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/private_file.h"
#include "secret_store_impl.h"

namespace fa::secret_store_detail {

namespace {

// App ids and names are ASCII (secret_store.cpp checks them), so widening is a plain copy.
std::wstring widen_ascii(std::string_view text) {
    std::wstring out;
    out.reserve(text.size());
    for (char c : text) out.push_back(static_cast<wchar_t>(static_cast<unsigned char>(c)));
    return out;
}

std::wstring credential_target(std::string_view appId, std::string_view name) {
    return L"FactorIA/" + widen_ascii(appId) + L"/counter/" + widen_ascii(name);
}

std::string entropy_text(std::string_view appId, std::string_view name) {
    return "FactorIA secret store\n" + std::string(appId) + "\n" + std::string(name);
}

std::filesystem::path key_file(const Call& call, std::string_view name) {
    return call.folder / fs::path_from_utf8(std::string(name) + ".dpapi");
}

Error windows_error(const std::string& what, DWORD code, const char* hint) {
    return make_error(what + " (Windows error " + std::to_string(code) + ")", hint);
}

constexpr std::size_t kMaxBlob = 4096;  // a DPAPI blob of 32 bytes is about 250 bytes

}  // namespace

const SystemStatus& system_status() {
    static const SystemStatus status = [] {
        SystemStatus s;
        s.kind = SecretStoreKind::DpapiCredman;
        s.hardwareBacked = false;
        // A read of a credential that is not there answers ERROR_NOT_FOUND when the Credential Manager works for this user;
        // a service account or a session without a profile answers ERROR_NO_SUCH_LOGON_SESSION.
        PCREDENTIALW cred = nullptr;
        if (CredReadW(L"FactorIA/org.factoria.secret-store.probe/counter/probe", CRED_TYPE_GENERIC, 0, &cred)) {
            CredFree(cred);
            s.available = true;
        } else {
            const DWORD e = GetLastError();
            s.available = e == ERROR_NOT_FOUND;
            if (!s.available)
                s.detail = "the Credential Manager does not work in this session (Windows error " + std::to_string(e) +
                           "; a service account or a session without a user profile)";
        }
        if (s.available)
            s.detail = "DPAPI-protected key files (this Windows user) and counters in the Credential Manager";
        return s;
    }();
    return status;
}

std::filesystem::path system_app_data_base() { return env_path("LOCALAPPDATA"); }

std::string system_new_record() { return kind_new_record(); }

std::optional<std::string> system_record_status(std::string_view recorded) { return kind_record_status(recorded); }

Result<std::optional<std::string>> system_read(const Call& call, Item item, std::string_view name,
                                               SecretStoreFailure& why) {
    if (item == Item::Key) {
        const std::filesystem::path file = key_file(call, name);
        auto blob = read_small_file(file, kMaxBlob, why);
        if (!blob) return blob.error();
        if (!blob->has_value()) return std::optional<std::string>();
        const std::string entropy = entropy_text(call.appId, name);
        DATA_BLOB in{static_cast<DWORD>((*blob)->size()), reinterpret_cast<BYTE*>((*blob)->data())};
        DATA_BLOB ent{static_cast<DWORD>(entropy.size()), reinterpret_cast<BYTE*>(const_cast<char*>(entropy.data()))};
        DATA_BLOB out{};
        if (!CryptUnprotectData(&in, nullptr, &ent, nullptr, nullptr, CRYPTPROTECT_UI_FORBIDDEN, &out)) {
            const DWORD e = GetLastError();
            why = SecretStoreFailure::Damaged;
            return windows_error("DPAPI cannot open the key file '" + fs::path_to_utf8(file) +
                                     "': it was made by another Windows user or machine, renamed, or damaged",
                                 e,
                                 "It is never replaced by itself (whatever was sealed with it would be lost): restore "
                                 "the original file, or erase the key with secret_store_erase to start over.");
        }
        std::string key(reinterpret_cast<const char*>(out.pbData), out.cbData);
        SecureZeroMemory(out.pbData, out.cbData);
        LocalFree(out.pbData);
        return std::optional<std::string>(std::move(key));
    }
    PCREDENTIALW cred = nullptr;
    const std::wstring target = credential_target(call.appId, name);
    if (!CredReadW(target.c_str(), CRED_TYPE_GENERIC, 0, &cred)) {
        const DWORD e = GetLastError();
        if (e == ERROR_NOT_FOUND) return std::optional<std::string>();
        why = e == ERROR_NO_SUCH_LOGON_SESSION ? SecretStoreFailure::Unavailable : SecretStoreFailure::SystemError;
        return windows_error("The Credential Manager cannot read the counter '" + std::string(name) + "' of '" +
                                 std::string(call.appId) + "'",
                             e, "Check that the game runs as a normal user, in a session with a user profile.");
    }
    std::string value(reinterpret_cast<const char*>(cred->CredentialBlob), cred->CredentialBlobSize);
    CredFree(cred);
    return std::optional<std::string>(std::move(value));
}

Result<void> system_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                          SecretStoreFailure& why) {
    if (item == Item::Key) {
        const std::filesystem::path file = key_file(call, name);
        const std::string entropy = entropy_text(call.appId, name);
        std::string plain(bytes);
        DATA_BLOB in{static_cast<DWORD>(plain.size()), reinterpret_cast<BYTE*>(plain.data())};
        DATA_BLOB ent{static_cast<DWORD>(entropy.size()), reinterpret_cast<BYTE*>(const_cast<char*>(entropy.data()))};
        DATA_BLOB out{};
        const BOOL sealed =
            CryptProtectData(&in, L"FactorIA secret store", &ent, nullptr, nullptr, CRYPTPROTECT_UI_FORBIDDEN, &out);
        const DWORD e = GetLastError();
        crypto::secure_zero(plain.data(), plain.size());
        if (!sealed) {
            why = SecretStoreFailure::SystemError;
            return windows_error("DPAPI cannot protect a new key for '" + std::string(call.appId) + "'", e,
                                 "Check that the game runs as a normal user with a user profile.");
        }
        const std::string blob(reinterpret_cast<const char*>(out.pbData), out.cbData);
        LocalFree(out.pbData);
        // write_private_new: a key is created, never replaced; it fails when a file is already there.
        auto wrote = fs::write_private_new(fs::path_to_utf8(file), blob);
        if (!wrote) {
            why = SecretStoreFailure::Busy;
            return wrote.error();
        }
        return {};
    }
    const std::wstring target = credential_target(call.appId, name);
    std::string blob(bytes);
    CREDENTIALW cred{};
    cred.Type = CRED_TYPE_GENERIC;
    cred.TargetName = const_cast<LPWSTR>(target.c_str());
    cred.CredentialBlobSize = static_cast<DWORD>(blob.size());
    cred.CredentialBlob = reinterpret_cast<LPBYTE>(blob.data());
    cred.Persist = CRED_PERSIST_LOCAL_MACHINE;
    std::wstring user = L"FactorIA";
    cred.UserName = user.data();
    if (!CredWriteW(&cred, 0)) {
        const DWORD e = GetLastError();
        why = e == ERROR_NO_SUCH_LOGON_SESSION ? SecretStoreFailure::Unavailable : SecretStoreFailure::SystemError;
        return windows_error("The Credential Manager cannot store the counter '" + std::string(name) + "' of '" +
                                 std::string(call.appId) + "'",
                             e, "Check that the game runs as a normal user, in a session with a user profile.");
    }
    return {};
}

Result<void> system_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    if (item == Item::Key) {
        const std::filesystem::path file = key_file(call, name);
        std::error_code ec;
        fs::remove_file(fs::os_path(file), ec);  // waits about a second for a reader (an antivirus scan) to let go
        if (ec && ec != std::errc::no_such_file_or_directory) {
            why = fs::is_sharing_violation(ec) ? SecretStoreFailure::Busy : SecretStoreFailure::SystemError;
            return make_error("Cannot remove '" + fs::path_to_utf8(file) + "': " + ec_text(ec),
                              "Close any program that has it open and try again.");
        }
        return {};
    }
    const std::wstring target = credential_target(call.appId, name);
    if (!CredDeleteW(target.c_str(), CRED_TYPE_GENERIC, 0)) {
        const DWORD e = GetLastError();
        if (e == ERROR_NOT_FOUND) return {};
        why = e == ERROR_NO_SUCH_LOGON_SESSION ? SecretStoreFailure::Unavailable : SecretStoreFailure::SystemError;
        return windows_error("The Credential Manager cannot remove the counter '" + std::string(name) + "' of '" +
                                 std::string(call.appId) + "'",
                             e, "Check that the game runs as a normal user, in a session with a user profile.");
    }
    return {};
}

}  // namespace fa::secret_store_detail
