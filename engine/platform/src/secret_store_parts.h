// The plain C++ parts of the Android and web secret stores (secret_store_android.cpp, secret_store_web.cpp), compiled on every
// platform so the host's tests run them (engine/platform/tests/secret_store_tests.cpp): Android's signed counter record, and
// the web's memory of what secret_store_prepare and secret_store_prepare_derive loaded.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <mutex>
#include <optional>
#include <span>
#include <string>
#include <string_view>

#include "fa/platform/secret_store.h"

namespace fa::secret_store_detail {

// ---- Android: a counter file signed with a Keystore key ------------------------------------------------------------------
// The file holds "factoria-counter 1\n<value>\n<HMAC-SHA256 in lower-case hex>\n". The HMAC covers
// counter_mac_message(appId, name, value), so a value edited by hand, or a file copied from another counter or another app,
// fails the check. A copy of the same counter's older file passes it: that rollback needs the whole app data folder put back.

// The bytes the counter's HMAC covers: "factoria-counter-mac 1", the app id, the name and the value, NUL-separated.
std::string counter_mac_message(std::string_view appId, std::string_view name, std::string_view valueText);
// The file's text for `valueText` (decimal digits, no line end) and its HMAC.
std::string counter_record(std::string_view valueText, const SecretBytes& mac);

struct CounterRecord {
    std::string valueText;  // the decimal digits, as written
    SecretBytes mac{};
};
// The record in `text` (a trailing CR before each line end is accepted), or nothing when the text has any other form.
std::optional<CounterRecord> parse_counter_record(std::string_view text);

// A counter's decimal text ("0" to "18446744073709551615", trailing line ends and spaces ignored) as a number; nothing when
// it is not one.
std::optional<std::uint64_t> counter_value(std::string_view text);

// ---- The web: what the asynchronous prepares loaded --------------------------------------------------------------------------
// Thread safe (its own mutex), though the web runs it on the page's one thread. Keys are never in it: only the bytes derived
// from them (32 bytes per (app id, name, info); `info` is kept as its SHA-256), whether each key and mark is there, and
// counter texts.

// What the page knows of the items of one name.
struct PreparedName {
    bool key = false;                    // the key is there
    bool keyMark = false;                // the key was made once
    std::optional<std::string> counter;  // the counter's stored text; nothing when it is not there
    bool counterMark = false;            // the counter was made once
};

class PreparedStore {
public:
    // Bumped by erased(): a prepare that began before an erase of the same name does not store what it read.
    std::uint64_t generation(std::string_view appId, std::string_view name) const;

    // The bytes a prepare computed for (appId, name, info), or nothing.
    std::optional<SecretBytes> derived(std::string_view appId, std::string_view name,
                                       std::span<const std::uint8_t> info) const;
    std::size_t derived_count() const;
    // Whether `more` derivations not kept yet fit under kSecretStoreMaxPreparedDerivations.
    bool has_room(std::size_t more) const;
    // Keeps a derivation computed by a prepare that began at `generation`. False (nothing kept) when the name was erased
    // since or the store is full.
    bool put_derived(std::string_view appId, std::string_view name, std::span<const std::uint8_t> info,
                     const SecretBytes& bytes, std::uint64_t generation);

    // What the page knows of `name`; nothing when no prepare loaded it and it was not erased on this page.
    std::optional<PreparedName> name(std::string_view appId, std::string_view name) const;
    // What a prepare that began at `generation` read from IndexedDB. Dropped (false) when the name was erased since. When
    // the page knows the name already the two merge: an item or mark either saw stays, and of two valid counters the higher
    // stays (another tab may have raised it, or this page raised it after the prepare read it); a stored text that is not a
    // number replaces only an absent counter.
    bool loaded(std::string_view appId, std::string_view name, PreparedName stored, std::uint64_t generation);
    // A counter this page raised (secret_store_raise_counter), or a mark it wrote. The name must be known.
    void counter_written(std::string_view appId, std::string_view name, std::string text);
    void counter_marked(std::string_view appId, std::string_view name);
    // Every item of `name` erased: its derivations forgotten, everything known to be absent, its generation bumped.
    void erased(std::string_view appId, std::string_view name);

    // Why the last prepare of `appId` failed ("" after a success), for the messages of the synchronous calls.
    void set_last_failure(std::string_view appId, std::string text);
    std::string last_failure(std::string_view appId) const;

    // Forgets everything (tests).
    void clear();

private:
    mutable std::mutex mutex_;
    std::map<std::string, SecretBytes, std::less<>> derived_;        // "<app>\n<name>\n<sha256(info) hex>"
    std::map<std::string, PreparedName, std::less<>> names_;         // "<app>\n<name>"
    std::map<std::string, std::uint64_t, std::less<>> generations_;  // "<app>\n<name>"
    std::map<std::string, std::string, std::less<>> lastFailure_;    // app id
};

}  // namespace fa::secret_store_detail
