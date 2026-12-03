// The secret store on Linux (secret_store_impl.h): the freedesktop Secret Service (GNOME Keyring, KDE's ksecretd/KWallet
// bridge, KeePassXC) through libsecret, loaded with dlopen like libcurl (curl_library.cpp): nothing is linked, so a machine
// without libsecret, without a D-Bus session (a headless box, ssh) or without a keyring (Steam Deck's game mode) runs the
// game with the file fallback, and secret_store_info() says why.
//
// Items: schema "org.factoria.SecretStore" with the attributes app = <app id> and item = "factoria.key.<name>" /
// "factoria.counter.<name>", in the default collection (the login keyring). A Secret Service password is text, so a key is
// kept as 64 hex characters and a counter as its decimal text.
#include <dlfcn.h>

#include <cstdint>
#include <filesystem>
#include <string>
#include <system_error>

#include "fa/core/crypto.h"
#include "secret_store_impl.h"

namespace fa::secret_store_detail {

namespace {

// The few pieces of libsecret's and GLib's C API used here (stable since libsecret 0.7 / GLib 2.0).
struct SecretSchemaAttribute {
    const char* name;
    int type;  // SECRET_SCHEMA_ATTRIBUTE_STRING = 0
};
struct SecretSchema {
    const char* name;
    int flags;  // SECRET_SCHEMA_NONE = 0
    SecretSchemaAttribute attributes[32];
    int reserved;
    void* reserved1;
    void* reserved2;
    void* reserved3;
    void* reserved4;
    void* reserved5;
    void* reserved6;
    void* reserved7;
};
struct GError {
    std::uint32_t domain;
    int code;
    char* message;
};

using StoreFn = int (*)(const SecretSchema*, const char* collection, const char* label, const char* password,
                        void* cancellable, GError** error, ...);
using LookupFn = char* (*)(const SecretSchema*, void* cancellable, GError** error, ...);
using ClearFn = int (*)(const SecretSchema*, void* cancellable, GError** error, ...);
using PasswordFreeFn = void (*)(char*);
using ErrorFreeFn = void (*)(GError*);
// Whether the default collection is locked (system_confirm_gone): SecretService*, SecretCollection* and GObject's unref.
using ServiceGetFn = void* (*)(int flags, void* cancellable, GError** error);
using CollectionForAliasFn = void* (*)(void* service, const char* alias, int flags, void* cancellable, GError** error);
using CollectionLockedFn = int (*)(void* collection);
using ObjectUnrefFn = void (*)(void*);

struct Library {
    void* lib = nullptr;
    StoreFn store = nullptr;
    LookupFn lookup = nullptr;
    ClearFn clear = nullptr;
    PasswordFreeFn password_free = nullptr;
    ErrorFreeFn error_free = nullptr;
    // Optional (not every libsecret has them): without them a marked item not found is taken as gone.
    ServiceGetFn service_get = nullptr;
    CollectionForAliasFn collection_for_alias = nullptr;
    CollectionLockedFn collection_locked = nullptr;
    ObjectUnrefFn object_unref = nullptr;
    std::string reason;
};

const Library& library() {
    static const Library loaded = [] {
        Library k;
        for (const char* name : {"libsecret-1.so.0", "libsecret-1.so"})
            if ((k.lib = dlopen(name, RTLD_NOW | RTLD_LOCAL))) break;
        if (!k.lib) {
            k.reason = "libsecret is not installed on this computer";
            return k;
        }
        k.store = reinterpret_cast<StoreFn>(dlsym(k.lib, "secret_password_store_sync"));
        k.lookup = reinterpret_cast<LookupFn>(dlsym(k.lib, "secret_password_lookup_sync"));
        k.clear = reinterpret_cast<ClearFn>(dlsym(k.lib, "secret_password_clear_sync"));
        k.password_free = reinterpret_cast<PasswordFreeFn>(dlsym(k.lib, "secret_password_free"));
        k.error_free = reinterpret_cast<ErrorFreeFn>(dlsym(k.lib, "g_error_free"));  // GLib, loaded with libsecret
        k.service_get = reinterpret_cast<ServiceGetFn>(dlsym(k.lib, "secret_service_get_sync"));
        k.collection_for_alias =
            reinterpret_cast<CollectionForAliasFn>(dlsym(k.lib, "secret_collection_for_alias_sync"));
        k.collection_locked = reinterpret_cast<CollectionLockedFn>(dlsym(k.lib, "secret_collection_get_locked"));
        k.object_unref = reinterpret_cast<ObjectUnrefFn>(dlsym(k.lib, "g_object_unref"));  // GObject, loaded with it
        if (!k.store || !k.lookup || !k.clear || !k.password_free || !k.error_free) {
            dlclose(k.lib);
            k = Library{};
            k.reason = "the libsecret on this computer lacks functions the engine needs";
        }
        return k;
    }();
    return loaded;
}

const SecretSchema& schema() {
    static const SecretSchema s = [] {
        SecretSchema out{};
        out.name = "org.factoria.SecretStore";
        out.flags = 0;
        out.attributes[0] = {"app", 0};
        out.attributes[1] = {"item", 0};
        out.attributes[2] = {nullptr, 0};
        return out;
    }();
    return s;
}

// Takes the error's text and frees it.
std::string take_error(const Library& l, GError* error) {
    if (!error) return "no reason given";
    std::string text = error->message ? error->message : "no reason given";
    l.error_free(error);
    return text;
}

bool session_bus_present() {
    if (!env_path("DBUS_SESSION_BUS_ADDRESS").empty()) return true;
    const std::filesystem::path runtime = env_path("XDG_RUNTIME_DIR");
    std::error_code ec;
    return !runtime.empty() && std::filesystem::exists(runtime / "bus", ec);
}

constexpr const char* kHint =
    "Check that a keyring runs in this session (GNOME Keyring, KDE Wallet with its Secret Service, KeePassXC) and is "
    "unlocked.";

std::string hex_of(std::string_view bytes) { return crypto::hex_encode(crypto::as_bytes(bytes)); }

bool bytes_of_hex(const std::string& hex, std::string& out) {
    if (hex.size() % 2 != 0) return false;
    auto nibble = [](char c) -> int {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return c - 'a' + 10;
        if (c >= 'A' && c <= 'F') return c - 'A' + 10;
        return -1;
    };
    out.assign(hex.size() / 2, '\0');
    for (std::size_t i = 0; i < out.size(); ++i) {
        const int hi = nibble(hex[2 * i]), lo = nibble(hex[2 * i + 1]);
        if (hi < 0 || lo < 0) return false;
        out[i] = static_cast<char>((hi << 4) | lo);
    }
    return true;
}

}  // namespace

// The probe below is a blocking D-Bus call: where the Secret Service has to be started and hangs, it takes libsecret's D-Bus
// timeout (about 25 s). secret_store.cpp asks for the status before it takes its process lock, so only the callers that need
// the system store wait for it (the magic static makes them wait for the one probe), never one that only waits for the lock.
const SystemStatus& system_status() {
    static const SystemStatus status = [] {
        SystemStatus s;
        s.kind = SecretStoreKind::SecretService;
        s.hardwareBacked = false;
        if (!session_bus_present()) {
            s.detail =
                "there is no D-Bus session bus (a headless session, ssh, or a game mode without a desktop session)";
            return s;
        }
        const Library& l = library();
        if (!l.lib) {
            s.detail = l.reason;
            return s;
        }
        // A lookup of an item that is not there: answers at once where a Secret Service runs, fails where none does. It
        // never asks the player to unlock anything (there is nothing to unlock for a missing item).
        GError* error = nullptr;
        char* found = l.lookup(&schema(), nullptr, &error, "app", "org.factoria.secret-store.probe", "item", "probe",
                               static_cast<const char*>(nullptr));
        if (found) l.password_free(found);
        if (error) {
            s.detail = "no Secret Service answers in this session: " + take_error(l, error);
            return s;
        }
        s.available = true;
        s.detail = "the Secret Service of this desktop session (its default keyring)";
        return s;
    }();
    return status;
}

std::filesystem::path system_app_data_base() {
    const std::filesystem::path xdg = env_path("XDG_DATA_HOME");
    if (!xdg.empty() && xdg.is_absolute()) return xdg;  // the spec says a relative value is ignored
    const std::filesystem::path home = env_path("HOME");
    if (home.empty()) return {};
    return home / ".local" / "share";
}

std::string system_new_record() { return kind_new_record(); }

std::optional<std::string> system_record_status(std::string_view recorded) { return kind_record_status(recorded); }

Result<std::optional<std::string>> system_read(const Call& call, Item item, std::string_view name,
                                               SecretStoreFailure& why) {
    const Library& l = library();
    const std::string app(call.appId), account = item_account(item, name);
    GError* error = nullptr;
    char* found = l.lookup(&schema(), nullptr, &error, "app", app.c_str(), "item", account.c_str(),
                           static_cast<const char*>(nullptr));
    if (error) {
        if (found) l.password_free(found);
        why = SecretStoreFailure::Unavailable;
        return make_error("The Secret Service cannot read '" + account + "' of '" + app + "': " + take_error(l, error),
                          kHint);
    }
    if (!found) return std::optional<std::string>();
    std::string text(found);
    l.password_free(found);  // libsecret wipes it
    if (item != Item::Key) return std::optional<std::string>(std::move(text));
    std::string key;
    const bool ok = bytes_of_hex(text, key);
    crypto::secure_zero(text.data(), text.size());
    if (!ok) {
        crypto::secure_zero(key.data(), key.size());
        why = SecretStoreFailure::Damaged;
        return make_error("The Secret Service item '" + account + "' of '" + app + "' is not a key (not hex text)",
                          "It was edited in a keyring manager. It is never replaced by itself: remove it (or call "
                          "secret_store_erase) to start over; whatever was sealed with it is then lost.");
    }
    return std::optional<std::string>(std::move(key));
}

Result<void> system_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                          SecretStoreFailure& why) {
    const Library& l = library();
    const std::string app(call.appId), account = item_account(item, name);
    std::string text = item == Item::Key ? hex_of(bytes) : std::string(bytes);
    const std::string label = app + " (FactorIA secret store: " + account + ")";
    GError* error = nullptr;
    const int stored = l.store(&schema(), nullptr, label.c_str(), text.c_str(), nullptr, &error, "app", app.c_str(),
                               "item", account.c_str(), static_cast<const char*>(nullptr));
    crypto::secure_zero(text.data(), text.size());
    if (!stored || error) {
        why = SecretStoreFailure::Unavailable;
        return make_error("The Secret Service cannot store '" + account + "' of '" + app + "': " + take_error(l, error),
                          kHint);
    }
    return {};
}

// libsecret's lookup answers "not found" (no error) for an item in a locked collection whose unlock prompt was dismissed: a
// marked item is only lost when the default collection (where system_write puts items) is unlocked. Only that collection is
// checked although secret_password_lookup_sync searches every collection: this store only ever writes to "default", so an
// item the player moved by hand to another keyring is found by the lookup; if that keyring is locked, the lookup misses it,
// the default one is unlocked, and it is reported gone (KeyLost / CounterLost) until the item is moved back or unlocked.
Result<void> system_confirm_gone(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    const Library& l = library();
    if (!l.service_get || !l.collection_for_alias || !l.collection_locked || !l.object_unref) return {};
    const std::string app(call.appId), account = item_account(item, name);
    const auto cannot_tell = [&](const std::string& reason) -> Result<void> {
        why = SecretStoreFailure::Unavailable;
        return make_error("The Secret Service does not find '" + account + "' of '" + app +
                              "', which was made, and cannot tell whether it is gone: " + reason,
                          "Unlock the keyring (the desktop asks for the login password; Seahorse or KDE Wallet "
                          "unlock it too) and try again. Nothing was changed.");
    };
    GError* error = nullptr;
    void* service = l.service_get(0, nullptr, &error);  // SECRET_SERVICE_NONE
    if (!service) return cannot_tell("the Secret Service does not answer: " + take_error(l, error));
    if (error) l.error_free(error);
    error = nullptr;
    void* collection = l.collection_for_alias(service, "default", 0, nullptr, &error);  // SECRET_COLLECTION_NONE
    l.object_unref(service);
    if (error) {
        if (collection) l.object_unref(collection);
        return cannot_tell("its default keyring cannot be opened: " + take_error(l, error));
    }
    if (!collection) return {};  // no default keyring any more: what was in it is gone
    const bool locked = l.collection_locked(collection) != 0;
    l.object_unref(collection);
    if (locked) return cannot_tell("the default keyring is locked (its unlock prompt was dismissed)");
    return {};
}

Result<void> system_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    const Library& l = library();
    const std::string app(call.appId), account = item_account(item, name);
    GError* error = nullptr;
    l.clear(&schema(), nullptr, &error, "app", app.c_str(), "item", account.c_str(), static_cast<const char*>(nullptr));
    if (error) {  // FALSE without an error: nothing matched, which is fine
        why = SecretStoreFailure::Unavailable;
        return make_error(
            "The Secret Service cannot remove '" + account + "' of '" + app + "': " + take_error(l, error), kHint);
    }
    return {};
}

}  // namespace fa::secret_store_detail
