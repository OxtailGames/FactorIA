// The secret store on macOS and iOS (secret_store_impl.h): Keychain generic-password items. Service = the app id, account =
// "factoria.key.<name>" / "factoria.counter.<name>", data = the item's bytes; kSecAttrAccessibleAfterFirstUnlock (not
// ThisDeviceOnly: an encrypted backup or Migration Assistant carries them to the new device with the app's files, so restored
// saves still open), never synchronized to iCloud. Key and counter travel together: a restored device has both, an
// unencrypted backup neither (the marks in Application Support then say KeyLost / CounterLost).
//
// macOS has two keychains. The data protection keychain (the iOS one) needs an app signed with a keychain-access-groups (or
// application-identifier) entitlement; an ad hoc or unsigned build gets errSecMissingEntitlement there and uses the login
// keychain instead, whose items macOS ties to the code signature of the app that made them (an update with another signature
// makes macOS ask the player to allow access). The app's backend record says which one holds its items ("keychain-dp",
// "keychain-login"): calls look only there, and a build that cannot open the data protection keychain gets Unavailable for an
// app recorded there instead of a new key in the login keychain. An app without a record yet (its first item) looks in both.
#include <TargetConditionals.h>

#include <CoreFoundation/CoreFoundation.h>
#include <Security/Security.h>

#include <atomic>
#include <cstdint>
#include <string>
#include <vector>

#include "secret_store_impl.h"

namespace fa::secret_store_detail {

namespace {

struct CF {
    CFTypeRef ref = nullptr;
    CF() = default;
    explicit CF(CFTypeRef r) : ref(r) {}
    CF(const CF&) = delete;
    CF& operator=(const CF&) = delete;
    ~CF() {
        if (ref) CFRelease(ref);
    }
};

CFStringRef cf_string(std::string_view text) {
    return CFStringCreateWithBytes(nullptr, reinterpret_cast<const UInt8*>(text.data()), static_cast<CFIndex>(text.size()),
                                   kCFStringEncodingUTF8, false);
}

std::string status_text(OSStatus status) {
    std::string text = "error " + std::to_string(static_cast<long>(status));
    CF message(SecCopyErrorMessageString(status, nullptr));
    if (message.ref) {
        char buffer[512];
        if (CFStringGetCString(static_cast<CFStringRef>(message.ref), buffer, sizeof(buffer), kCFStringEncodingUTF8))
            text = std::string(buffer) + " (" + text + ")";
    }
    return text;
}

// Where an item is looked for or made.
enum class Where { DataProtection, Login };

// The base query of one item. `where` matters on macOS only (iOS has one keychain).
CFMutableDictionaryRef item_query(std::string_view appId, const std::string& account, Where where) {
    CFMutableDictionaryRef q =
        CFDictionaryCreateMutable(nullptr, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(q, kSecClass, kSecClassGenericPassword);
    CF service(cf_string(appId));
    CF acct(cf_string(account));
    CFDictionarySetValue(q, kSecAttrService, service.ref);
    CFDictionarySetValue(q, kSecAttrAccount, acct.ref);
#if TARGET_OS_OSX
    if (where == Where::DataProtection) CFDictionarySetValue(q, kSecUseDataProtectionKeychain, kCFBooleanTrue);
#else
    (void)where;
#endif
    return q;
}

#if TARGET_OS_OSX
// Set when an add to the data protection keychain answered errSecMissingEntitlement after all.
std::atomic<bool> g_dataProtectionRefused{false};
#endif

// Where the last system_read of this thread found its item, or the last system_write put it; reset by each of them. Every
// call runs under secret_store.cpp's process lock and writes the record right after the read or write of the app's item on
// the same thread, so system_new_record names the keychain that holds the item (an old login-keychain item of an app that
// had no record yet is recorded as "keychain-login", not as where a new item would go).
enum class Placed { Unknown, DataProtection, Login };
thread_local Placed t_placed = Placed::Unknown;
Placed placed_of(Where where) { return where == Where::DataProtection ? Placed::DataProtection : Placed::Login; }

// Whether this process may use the data protection keychain. iOS: always. macOS: when the running program is signed with an
// entitlement that names a keychain access group (keychain-access-groups, or the application identifier a provisioning
// profile gives). A read cannot tell: without the entitlement it answers "not found", and only an add says what is missing.
// Only macOS calls it (and the two records below): iOS always uses the data protection keychain.
[[maybe_unused]] bool data_protection_usable() {
#if TARGET_OS_OSX
    static const bool entitled = [] {
        SecTaskRef task = SecTaskCreateFromSelf(nullptr);
        if (!task) return false;
        bool found = false;
        for (const char* name : {"keychain-access-groups", "com.apple.application-identifier"}) {
            CF entitlement(cf_string(name));
            CF value(SecTaskCopyValueForEntitlement(task, static_cast<CFStringRef>(entitlement.ref), nullptr));
            if (value.ref) found = true;
        }
        CFRelease(task);
        return found;
    }();
    return entitled && !g_dataProtectionRefused.load();
#else
    return true;
#endif
}

[[maybe_unused]] constexpr const char* kRecordDataProtection = "keychain-dp";
[[maybe_unused]] constexpr const char* kRecordLogin = "keychain-login";

// Where the items of the app are looked for, from its record (secret_store_impl.h, Call::record).
std::vector<Where> places(const Call& call) {
#if TARGET_OS_OSX
    if (call.record == kRecordDataProtection) return {Where::DataProtection};
    if (call.record == kRecordLogin) return {Where::Login};
    if (data_protection_usable()) return {Where::DataProtection, Where::Login};
    return {Where::Login};
#else
    (void)call;
    return {Where::DataProtection};
#endif
}

SecretStoreFailure failure_of(OSStatus status) {
    switch (status) {
        case errSecInteractionNotAllowed:  // locked, and no prompt may be shown (iOS before the first unlock)
        case errSecNotAvailable:           // no keychain at all
        case errSecUserCanceled:           // the player said no to the access prompt
        case errSecAuthFailed:
        case errSecMissingEntitlement:  // the recorded data protection keychain, from a build without the entitlement
            return SecretStoreFailure::Unavailable;
        default:
            return SecretStoreFailure::SystemError;
    }
}

Error keychain_error(const char* what, std::string_view appId, const std::string& account, OSStatus status) {
    std::string hint = "Check that the keychain is unlocked and that the game may use it.";
    if (status == errSecUserCanceled || status == errSecAuthFailed)
        hint = "macOS asked whether this game may use its keychain item and the answer was no (an update with another "
               "signature asks again): start the game again and choose Allow.";
    else if (status == errSecInteractionNotAllowed)
        hint = "The keychain is locked: unlock the device (or log in) and try again.";
    else if (status == errSecMissingEntitlement)
        hint = "The app's items are in the data protection keychain, which only a build signed with the "
               "keychain-access-groups entitlement opens: sign this build like the one that made them.";
    return make_error(std::string("The keychain refused to ") + what + " the item '" + account + "' of '" +
                          std::string(appId) + "': " + status_text(status),
                      hint);
}

}  // namespace

const SystemStatus& system_status() {
    static const SystemStatus status = [] {
        SystemStatus s;
        s.kind = SecretStoreKind::Keychain;
        s.available = true;
#if TARGET_OS_OSX
        s.hardwareBacked = false;
        s.detail = data_protection_usable()
                       ? "the data protection keychain of this Mac (carried by encrypted backups, never synchronized)"
                       : "the login keychain of this Mac: the app has no keychain-access-groups entitlement (an ad hoc or "
                         "unsigned build), so macOS may ask the player to allow access after an update with another "
                         "signature";
#else
        s.hardwareBacked = true;
        s.detail = "the iOS Keychain (carried by encrypted backups, never synchronized)";
#endif
        return s;
    }();
    return status;
}

std::filesystem::path system_app_data_base() {
    const std::filesystem::path home = env_path("HOME");
    if (home.empty()) return {};
    return home / "Library" / "Application Support";
}

std::string system_new_record() {
#if TARGET_OS_OSX
    // Called right after the app's item was read or stored (t_placed); else where a new item goes.
    if (t_placed == Placed::DataProtection) return kRecordDataProtection;
    if (t_placed == Placed::Login) return kRecordLogin;
    return data_protection_usable() ? kRecordDataProtection : kRecordLogin;
#else
    return "keychain";
#endif
}

std::optional<std::string> system_record_status(std::string_view recorded) {
    t_placed = Placed::Unknown;  // see system_erase
#if TARGET_OS_OSX
    if (recorded == kRecordLogin) return std::string();
    if (recorded == kRecordDataProtection) {
        if (data_protection_usable()) return std::string();
        return std::string("this build cannot open the data protection keychain that holds the app's keys (it is not "
                           "signed with the keychain-access-groups entitlement of the build that made them)");
    }
    return std::nullopt;
#else
    if (recorded == "keychain") return std::string();
    return std::nullopt;
#endif
}

Result<std::optional<std::string>> system_read(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    const std::string account = item_account(item, name);
    t_placed = Placed::Unknown;
    for (Where where : places(call)) {
        CF q(item_query(call.appId, account, where));
        CFDictionarySetValue((CFMutableDictionaryRef)q.ref, kSecReturnData, kCFBooleanTrue);
        CFDictionarySetValue((CFMutableDictionaryRef)q.ref, kSecMatchLimit, kSecMatchLimitOne);
        CFTypeRef out = nullptr;
        const OSStatus status = SecItemCopyMatching(static_cast<CFDictionaryRef>(q.ref), &out);
        CF data(out);
        if (status == errSecItemNotFound) continue;
        // Without the entitlement the data protection keychain cannot be searched: "not there" only for an app that has no
        // record yet (it then looks in the login keychain); an app recorded there gets Unavailable, never "absent".
        if (status == errSecMissingEntitlement && call.record.empty()) continue;
        if (status != errSecSuccess) {
            why = failure_of(status);
            return keychain_error("read", call.appId, account, status);
        }
        if (!data.ref || CFGetTypeID(data.ref) != CFDataGetTypeID()) {
            why = SecretStoreFailure::Damaged;
            return make_error("The keychain item '" + account + "' of '" + std::string(call.appId) + "' holds no data",
                              "Remove it with Keychain Access (or secret_store_erase) to start over; whatever was "
                              "sealed with it is then lost.");
        }
        const auto bytes = static_cast<CFDataRef>(data.ref);
        t_placed = placed_of(where);
        return std::optional<std::string>(
            std::string(reinterpret_cast<const char*>(CFDataGetBytePtr(bytes)), static_cast<std::size_t>(CFDataGetLength(bytes))));
    }
    return std::optional<std::string>();
}

Result<void> system_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                          SecretStoreFailure& why) {
    const std::string account = item_account(item, name);
    CF data(CFDataCreate(nullptr, reinterpret_cast<const UInt8*>(bytes.data()), static_cast<CFIndex>(bytes.size())));
    t_placed = Placed::Unknown;
    // Replace the item where it already is (an item of the login keychain stays there).
    for (Where where : places(call)) {
        CF q(item_query(call.appId, account, where));
        CF change(CFDictionaryCreateMutable(nullptr, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks));
        CFDictionarySetValue((CFMutableDictionaryRef)change.ref, kSecValueData, data.ref);
        const OSStatus status = SecItemUpdate(static_cast<CFDictionaryRef>(q.ref), static_cast<CFDictionaryRef>(change.ref));
        if (status == errSecSuccess) {
            t_placed = placed_of(where);
            return {};
        }
        if (status == errSecItemNotFound || (status == errSecMissingEntitlement && call.record.empty())) continue;
        why = failure_of(status);
        return keychain_error("update", call.appId, account, status);
    }
    for (;;) {
        const Where where = places(call).front();
        CF q(item_query(call.appId, account, where));
        auto add = (CFMutableDictionaryRef)q.ref;
        CFDictionarySetValue(add, kSecValueData, data.ref);
        CF label(cf_string(std::string(call.appId) + " (FactorIA secret store)"));
        CFDictionarySetValue(add, kSecAttrLabel, label.ref);
        if (where == Where::DataProtection) {
            // Readable once the device was unlocked after a start, carried by encrypted backups, never synchronized. The login
            // keychain of macOS has neither attribute: its items follow the Mac's lock and its user folder.
            CFDictionarySetValue(add, kSecAttrAccessible, kSecAttrAccessibleAfterFirstUnlock);
            CFDictionarySetValue(add, kSecAttrSynchronizable, kCFBooleanFalse);
        }
        const OSStatus status = SecItemAdd(add, nullptr);
        if (status == errSecSuccess) {
            t_placed = placed_of(where);
            return {};
        }
#if TARGET_OS_OSX
        // The entitlement was there but does not open the data protection keychain (a group of another team): the login
        // keychain then, for this item and every later one of this process.
        if (status == errSecMissingEntitlement && where == Where::DataProtection && call.record.empty()) {
            g_dataProtectionRefused = true;
            continue;
        }
#endif
        why = failure_of(status);
        return keychain_error("add", call.appId, account, status);
    }
}

Result<void> system_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    const std::string account = item_account(item, name);
    t_placed = Placed::Unknown;  // system_new_record only trusts the keychain this thread's last read or write used
    for (Where where : places(call)) {
        CF q(item_query(call.appId, account, where));
        const OSStatus status = SecItemDelete(static_cast<CFDictionaryRef>(q.ref));
        if (status == errSecSuccess || status == errSecItemNotFound ||
            (status == errSecMissingEntitlement && call.record.empty()))
            continue;
        why = failure_of(status);
        return keychain_error("delete", call.appId, account, status);
    }
    return {};
}

}  // namespace fa::secret_store_detail
