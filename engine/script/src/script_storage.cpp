#include "script_storage.h"

#include <algorithm>
#include <cstdint>
#include <cstdio>

#include "fa/core/compress.h"
#include "fa/core/fs.h"
#include "fa/core/import_limits.h"
#include "fa/core/strings.h"

namespace fa::storage_files {

std::filesystem::path dir() { return fs::user_dir() / "storage"; }

namespace {
bool reserved_windows_name(const std::string& n) {
    static const char* const names[] = {"con", "prn", "aux", "nul"};
    for (const char* r : names)
        if (n == r) return true;
    if (n.size() == 4 && (n.compare(0, 3, "com") == 0 || n.compare(0, 3, "lpt") == 0) && n[3] >= '0' && n[3] <= '9')
        return true;
    return false;
}
std::uint64_t fnv1a(const std::string& s) {
    std::uint64_t h = 1469598103934665603ull;
    for (unsigned char c : s) {
        h ^= c;
        h *= 1099511628211ull;
    }
    return h;
}
}  // namespace

std::string file_name(const std::string& key) {
    std::string out;
    for (unsigned char c : key) {
        if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_' || c == '-') {
            out.push_back(static_cast<char>(c));
        } else {
            char buf[4];
            std::snprintf(buf, sizeof buf, "%%%02X", c);
            out += buf;
        }
    }
    if (out.size() > 100) {
        // Cut on a character boundary of the encoded text (never inside a %XX), then add the hash of the whole key.
        std::size_t cut = 90;
        while (cut > 0 && (out[cut - 1] == '%' || (cut >= 2 && out[cut - 2] == '%'))) --cut;
        char buf[24];
        std::snprintf(buf, sizeof buf, "~%016llx", static_cast<unsigned long long>(fnv1a(key)));
        out = out.substr(0, cut) + buf;
    }
    if (reserved_windows_name(out)) {
        char buf[4];
        std::snprintf(buf, sizeof buf, "%%%02X", static_cast<unsigned char>(out[0]));
        out = std::string(buf) + out.substr(1);
    }
    return out + ".json";
}

namespace {
constexpr const char* kEncName = "chacha20poly1305";
constexpr const char* kContext = "factoria.storage.v1:";
constexpr const char* kContextV2 = "factoria.storage.v2:";
constexpr const char* kContextV3 = "factoria.storage.v3:";
constexpr std::size_t kMinSecretSize = 16;  // a random secret is 64 hex characters; shorter is a typed word, not a key
}  // namespace

const char* reason_name(Reason reason) {
    switch (reason) {
        case Reason::None: return "";
        case Reason::KeyLost: return "keyLost";
        case Reason::CounterLost: return "counterLost";
        case Reason::RolledBack: return "rolledBack";
        case Reason::Unavailable: return "unavailable";
        case Reason::Busy: return "busy";
        case Reason::NotSignedIn: return "notSignedIn";
        case Reason::OtherAccount: return "otherAccount";
    }
    return "";
}

std::string counter_name(const std::string& key) {
    const crypto::Digest d = crypto::sha256(crypto::as_bytes(key));
    static const char* const hex = "0123456789abcdef";
    std::string out = "sv-";
    for (std::size_t i = 0; i < 16; ++i) {
        out.push_back(hex[d[i] >> 4]);
        out.push_back(hex[d[i] & 15]);
    }
    return out;
}

std::string cloud_name(const std::string& key) {
    bool plain = !key.empty() && key.size() <= 59;
    for (unsigned char c : key)
        if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '.' ||
              c == '-'))
            plain = false;
    if (plain) return "save." + key;
    const crypto::Digest d = crypto::sha256(crypto::as_bytes(key));
    static const char* const hex = "0123456789abcdef";
    std::string out = "save-";
    for (std::size_t i = 0; i < 16; ++i) {
        out.push_back(hex[d[i] >> 4]);
        out.push_back(hex[d[i] & 15]);
    }
    return out;
}

std::optional<Error> check_secret(const KeyMaterial& material) {
    if (material.secret.empty())
        return Error{
            "this project has no storage encryption secret, so a value cannot be encrypted or decrypted",
            "Create it once with `factoria call project.create_storage_secret` (the same command runs from the editor "
            "console or MCP): it writes a random \"storage\": {\"encryptionSecret\"} into factoria.json. Commit that "
            "file "
            "and keep the secret: saves written with another one cannot be opened. "
            "docs/scripting/SCRIPTING_UI_SCENES.md, "
            "\"Encrypted saves\"."};
    if (material.secret.size() < kMinSecretSize)
        return Error{"storage.encryptionSecret in factoria.json is too short to be a key (" +
                         std::to_string(material.secret.size()) + " characters, at least 16 needed)",
                     "Do not write it by hand: delete the field and run `factoria call "
                     "project.create_storage_secret` for a random one (saves written with the old secret cannot "
                     "be opened afterwards)."};
    return std::nullopt;
}

namespace {
Result<crypto::Key> hkdf_key(const std::string& ikmText, const SecretBytes* storeBytes, const KeyMaterial& material,
                             const char* context, const std::string& key) {
    crypto::Bytes ikm(ikmText.begin(), ikmText.end());
    if (storeBytes) ikm.insert(ikm.end(), storeBytes->begin(), storeBytes->end());
    auto okm = crypto::hkdf_sha256(ikm, crypto::as_bytes(material.gameId), crypto::as_bytes(std::string(context) + key),
                                   crypto::kKeySize);
    crypto::secure_zero(ikm.data(), ikm.size());
    if (!okm) return okm.error();
    crypto::Key k{};
    std::copy(okm.value().begin(), okm.value().end(), k.begin());
    crypto::secure_zero(okm.value().data(), okm.value().size());
    return k;
}
}  // namespace

Result<crypto::Key> derive_key(const KeyMaterial& material, const std::string& key) {
    if (auto e = check_secret(material)) return *e;
    return hkdf_key(material.secret, nullptr, material, kContext, key);
}

Result<crypto::Key> derive_key_v2(const KeyMaterial& material, const std::string& key, const SecretBytes& storeBytes) {
    if (auto e = check_secret(material)) return *e;
    return hkdf_key(material.secret, &storeBytes, material, kContextV2, key);
}

Result<crypto::Key> derive_key_v3(const KeyMaterial& material, const std::string& key) {
    if (auto e = check_secret(material)) return *e;
    if (material.accountId.empty())
        return Error{"nobody is signed in to the platform, and this save is bound to the player's account",
                     "Sign in first (await platform.signIn(), or wait for platform.on(\"player\")), then try again."};
    // The 0 byte keeps "secret" + "account:..." from running into each other.
    std::string ikm = material.secret;
    ikm.push_back('\0');
    ikm += "account:" + material.accountId;
    auto k = hkdf_key(ikm, nullptr, material, kContextV3, key);
    crypto::secure_zero(ikm.data(), ikm.size());
    return k;
}

Problem problem_from_store(const Error& error, const std::string& what) {
    Problem p;
    const std::string detail = error.message + (error.hint.empty() ? "" : " " + error.hint);
    switch (secret_store_last_failure()) {
        case SecretStoreFailure::KeyLost:
            p.reason = Reason::KeyLost;
            p.message =
                "the secret store has lost this game's save key (it was removed in Keychain Access, the Credential "
                "Manager or the keyring, or a backup without it was restored), so the saves sealed with it cannot be "
                "opened on this device. Tell the player; the game can start fresh with storage.resetProtection() "
                "(a new key, the old files are kept aside), or the player can restore the backup that holds the key. "
                "(" +
                detail + ")";
            break;
        case SecretStoreFailure::CounterLost:
            p.reason = Reason::CounterLost;
            p.message = "the secret store has lost " + what +
                        ", which was made before: it was removed by hand or by a cleaner, so nothing can tell whether "
                        "this save is the latest one. Treat the save as suspicious; storage.resetProtection(key) "
                        "accepts it and starts counting again. (" +
                        detail + ")";
            break;
        case SecretStoreFailure::Busy:
            p.reason = Reason::Busy;
            p.message =
                "the secret store is busy (another copy of the game or another program holds it): try again in a "
                "moment. (" +
                detail + ")";
            break;
        default:
            p.reason = Reason::Unavailable;
            p.message = "the secret store does not answer: " + detail +
                        " If the system's keyring is locked, unlock it (the login or default keyring) and try again.";
            break;
    }
    return p;
}

bool store_secret(const KeyMaterial& material, SecretBytes& out, Problem& problem) {
    if (material.cache && material.cache->secret) {
        out = *material.cache->secret;
        return true;
    }
    if (material.cache && material.cache->failure) {  // this load already asked: the answer is the same for every file
        problem = *material.cache->failure;
        return false;
    }
    if (material.appId.empty()) {
        problem = {Reason::Unavailable,
                   "this host has no secret store (a tool or test that runs the game without one), so a save sealed "
                   "with it cannot be opened here"};
        return false;
    }
    auto r = secret_store_derive(material.appId, kStoreKeyName, kStoreKeyInfo);
    if (!r) {
        problem = problem_from_store(r.error(), "the save key");
        if (material.cache && material.cache->cacheFailures) material.cache->failure = problem;
        return false;
    }
    out = r.value();
    if (material.cache) material.cache->secret = out;
    return true;
}

Result<SealPlan> plan_seal(const KeyMaterial& material, const std::string& key, bool rollback,
                           std::uint64_t plannedBefore, Reason& reason, bool account) {
    reason = Reason::None;
    if (auto e = check_secret(material)) return *e;
    SealPlan plan;
    Result<crypto::Key> k = Error{"no key", ""};
    if (account) {
        if (material.accountId.empty()) reason = Reason::NotSignedIn;
        k = derive_key_v3(material, key);
        if (!k) return k.error();
        plan.version = 3;
    } else {
        SecretBytes storeBytes{};
        Problem problem;
        if (!store_secret(material, storeBytes, problem)) {
            reason = problem.reason;
            return Error{problem.message, ""};
        }
        k = derive_key_v2(material, key, storeBytes);
        crypto::secure_zero(storeBytes.data(), storeBytes.size());
        if (!k) return k.error();
        plan.version = 2;
    }
    plan.key = KeyBox(new crypto::Key(k.value()));
    crypto::secure_zero(k.value());
    if (rollback) {
        plan.appId = material.appId;
        plan.counterName = counter_name(key);
        auto c = secret_store_counter(plan.appId, plan.counterName);
        if (!c) {
            const Problem p = problem_from_store(c.error(), "the rollback counter of storage key '" + key + "'");
            reason = p.reason;
            return Error{p.message, ""};
        }
        const std::uint64_t now = std::max(c.value().value_or(0), plannedBefore);
        plan.counter = now == UINT64_MAX ? now : now + 1;
    }
    return plan;
}

Result<SealPlan> plan_seal_v1(const KeyMaterial& material, const std::string& key, const std::string& note) {
    auto k = derive_key(material, key);
    if (!k) return k.error();
    SealPlan plan;
    plan.key = KeyBox(new crypto::Key(k.value()));
    crypto::secure_zero(k.value());
    plan.fallbackNote = note;
    return plan;
}

std::string ensure_migration_marker(const KeyMaterial& material) {
    if (material.appId.empty()) return "this host has no secret store";
    auto c = secret_store_counter(material.appId, kMigratedCounter);
    if (!c) return problem_from_store(c.error(), "the migration marker").message;
    if (c.value().value_or(0) == 0) {
        auto r = secret_store_raise_counter(material.appId, kMigratedCounter, 1);
        if (!r) return problem_from_store(r.error(), "the migration marker").message;
    }
    if (material.cache) material.cache->migrated = true;
    write_migrated_hint();
    return {};
}

bool migration_marker_set(const KeyMaterial& material, bool& answered) {
    answered = true;
    StoreCache* cache = material.cache;
    if (cache && cache->migrated) return *cache->migrated;
    auto marker = secret_store_counter(material.appId, kMigratedCounter);
    if (!marker) {
        // A marker that was made and is gone is as good as set (a v1 file is not trusted); any other failure says nothing.
        if (secret_store_last_failure() == SecretStoreFailure::CounterLost) return true;
        answered = false;
        if (cache && cache->cacheFailures) cache->counterDown = true;
        return false;
    }
    const bool set = marker.value().value_or(0) > 0;
    if (cache) cache->migrated = set;
    return set;
}

bool migrated_hint_exists() {
    std::error_code ec;
    return std::filesystem::exists(dir() / kMigratedHint, ec);
}

void write_migrated_hint() {
    if (migrated_hint_exists()) return;
    static const char text[] = "this save folder moved to the secret store's keys\n";
    (void)fs::write_bytes((dir() / kMigratedHint).generic_string(), text, sizeof text - 1);
}

std::string raise_counter(const std::string& appId, const std::string& counterName, std::uint64_t value,
                          const std::string& key, Reason& reason, StoreCache* cache) {
    reason = Reason::None;
    // A load reads one counter per file only when some counter can exist: say so before the first one is made.
    if (auto flag = secret_store_raise_counter(appId, kRollbackCounter, 1); !flag) {
        const Problem p = problem_from_store(flag.error(), "the rollback marker");
        reason = p.reason;
        return p.message;
    }
    if (cache) cache->rollbackCounters = true;
    auto r = secret_store_raise_counter(appId, counterName, value);
    if (r) return {};
    if (secret_store_last_failure() == SecretStoreFailure::Refused) {
        reason = Reason::RolledBack;
        return "the save number " + std::to_string(value) + " of '" + key +
               "' is lower than the one the secret store holds, so another copy of the game saved a newer one in the "
               "meantime (" +
               r.error().message + "): this write is older than that save";
    }
    const Problem p = problem_from_store(r.error(), "the rollback counter of storage key '" + key + "'");
    reason = p.reason;
    return p.message;
}

std::string finish_sealed_write(const std::filesystem::path& file, const std::string& key, const std::string& valueText,
                                bool compress, Seal& seal, const std::string& appId, const std::string& counterName,
                                std::string& text, Reason& reason) {
    std::string message = raise_counter(appId, counterName, seal.counter, key, reason);
    if (message.empty() || reason != Reason::RolledBack) return message;
    // Another copy of the game saved number `seal.counter` or more while this file was being written, and this write is the
    // newest data: give it the number after the store's, so the next start does not take it for an older copy.
    auto c = secret_store_counter(appId, counterName);
    if (!c) return message;
    const std::uint64_t last = c.value().value_or(0);
    if (last == UINT64_MAX || last < seal.counter) return message;
    Seal again = seal;
    again.counter = last + 1;
    auto encoded = encode_sealed(key, valueText, compress, again);
    if (!encoded) return message;
    auto written = fs::write_bytes(file.generic_string(), encoded.value().data(), encoded.value().size());
    if (!written)
        return message + " (writing the save again with the next number failed: " + written.error().message + ")";
    seal.counter = again.counter;
    text = std::move(encoded.value());
    return raise_counter(appId, counterName, seal.counter, key, reason);
}

std::string too_deep_problem(const std::string& key, const std::string& valueText) {
    if (json_nesting_overflow(valueText, kMaxJsonDepth - 1) < 0) return {};
    int depth = 0, deepest = 0;
    bool inString = false;
    for (std::size_t i = 0; i < valueText.size(); ++i) {
        const char c = valueText[i];
        if (inString) {
            if (c == '\\')
                ++i;
            else if (c == '"')
                inString = false;
        } else if (c == '"') {
            inString = true;
        } else if (c == '[' || c == '{') {
            deepest = std::max(deepest, ++depth);
        } else if (c == ']' || c == '}') {
            --depth;
        }
    }
    return too_deep_message(key, std::to_string(deepest));
}

std::string too_deep_message(const std::string& key, const std::string& howDeep) {
    return "the value of '" + key + "' is nested " + howDeep + " levels deep, and a save may hold at most " +
           std::to_string(kMaxJsonDepth - 1) + " (the file wraps it in one more object, and a file deeper than " +
           std::to_string(kMaxJsonDepth) +
           " levels cannot be read back). Flatten the value: use ids or indexes to refer to other entries instead of "
           "nesting them.";
}

namespace {
// The associated data of a sealed blob: "zlib" or "json" for a v1 file (as always), and for a v2 file also its version and its
// save number, so a changed "keyVersion" or "counter" field (neither is otherwise authenticated) fails to open.
std::string blob_aad(bool zlibbed, int version, std::uint64_t counter) {
    const char* format = zlibbed ? "zlib" : "json";
    if (version < 2) return format;
    return "factoria.save.v" + std::to_string(version) + ";" + format +
           ";counter=" + (counter ? std::to_string(counter) : "none");
}

// A sealed file that carries no save number, once it has authenticated: it is refused when
//  - the store holds a counter for its key (the key was written with rollback protection: this is an older copy, or a file made
//    from the project's secret alone, which skips the counter), or
//  - it is a v1 file and this device has moved to v2 keys (the migration marker): a v1 file needs only the secret that ships in
//    the game, so after the move none is accepted.
// A store that cannot be asked changes nothing (the file opens, as before the store existed); a counter that was made and is gone
// is counterLost. Needs a store (`material.appId`).
Problem counterless_problem(const KeyMaterial& material, const std::string& key, int keyVersion) {
    StoreCache* cache = material.cache;
    if (cache && cache->counterDown) return {};
    // Whether any key has a counter on this device is read once per load: with none, the per-file counter read is skipped (the
    // flag is raised before the first counter is made, in raise_counter), so N files do not mean N store calls.
    bool counters = true;
    if (cache && cache->rollbackCounters) {
        counters = *cache->rollbackCounters;
    } else {
        auto flag = secret_store_counter(material.appId, kRollbackCounter);
        if (flag) {
            counters = flag.value().value_or(0) > 0;
            if (cache) cache->rollbackCounters = counters;
        } else if (secret_store_last_failure() != SecretStoreFailure::CounterLost) {
            if (cache && cache->cacheFailures) cache->counterDown = true;  // do not ask once per file
            return {};
        }  // a flag that was made and is gone: any key may have a counter, ask for each
    }
    if (counters) {
        auto c = secret_store_counter(material.appId, counter_name(key));
        if (!c) {
            const Problem p = problem_from_store(c.error(), "the rollback counter of storage key '" + key + "'");
            if (p.reason == Reason::CounterLost) return p;
            if (cache && cache->cacheFailures) cache->counterDown = true;
            return {};
        }
        if (c.value().value_or(0) > 0)
            return {Reason::RolledBack,
                    "this file has no save number, but this device counted the saves of '" + key + "' (up to number " +
                        std::to_string(*c.value()) +
                        "): it is an older copy from before the key was rollback-protected, or a file made from the "
                        "project's secret alone. The game can accept it with storage.resetProtection('" +
                        key + "')"};
    }
    if (keyVersion == 1 && !(material.acceptV1 && material.acceptV1->count(key))) {
        bool answered = true;
        if (migration_marker_set(material, answered))
            return {
                Reason::RolledBack,
                "this is a v1 save (sealed with the project's secret alone), and this device has moved to the secret "
                "store's key: it is an older copy or a downgraded file, and it stays where it is. The game can accept "
                "it "
                "with storage.resetProtection('" +
                    key + "') or drop it with storage.remove('" + key + "')"};
    }
    return {};
}
}  // namespace

Result<std::string> encode(const std::string& key, const std::string& valueText, bool compress,
                           const crypto::Key* sealKey) {
    Seal seal;
    seal.key = sealKey;
    return encode_sealed(key, valueText, compress, seal);
}

Result<std::string> encode_sealed(const std::string& key, const std::string& valueText, bool compress,
                                  const Seal& seal) {
    if (const std::string deep = too_deep_problem(key, valueText); !deep.empty())
        return make_error("cannot save: " + deep, "Flatten the value.");
    const std::string keyText = Json(key).dump(-1, ' ', false, Json::error_handler_t::replace);
    if (!seal.key) {
        if (!compress) return "{\"key\": " + keyText + ", \"value\": " + valueText + "}\n";
        const std::string z = zlib_compress(valueText);
        return "{\"key\": " + keyText + ", \"z\": \"zlib\", \"n\": " + std::to_string(valueText.size()) +
               ", \"data\": \"" + base64_encode(z.data(), z.size()) + "\"}\n";
    }
    const std::string body = compress ? zlib_compress(valueText) : valueText;
    const std::string aad = blob_aad(compress, seal.version, seal.counter);
    auto blob = crypto::seal_blob(*seal.key, crypto::as_bytes(aad), body);
    if (!blob) return blob.error();
    std::string out = "{\"key\": " + keyText + ", \"enc\": \"" + kEncName + "\"";
    if (seal.version >= 2) {
        out += ", \"keyVersion\": " + std::to_string(seal.version);
        if (seal.counter) out += ", \"counter\": " + std::to_string(seal.counter);
    }
    if (compress) out += ", \"z\": \"zlib\", \"n\": " + std::to_string(valueText.size());
    out += ", \"data\": \"" + base64_encode(blob.value().data(), blob.value().size()) + "\"}\n";
    return out;
}

bool decode(const std::string& text, Decoded& out, std::string& problem, const KeyMaterial* material) {
    Json j = parse_json_lenient(text);
    if (!j.is_object()) {
        problem = "it is not a JSON object";
        return false;
    }
    if (!j.contains("key") || !j["key"].is_string() || j["key"].get<std::string>().empty()) {
        problem = "it has no \"key\" string";
        return false;
    }
    out.key = j["key"].get<std::string>();
    const bool zlibbed = j.contains("z");
    if (zlibbed && (!j["z"].is_string() || j["z"].get<std::string>() != "zlib")) {
        problem = "its \"z\" is not \"zlib\"";
        return false;
    }
    if (!zlibbed && !j.contains("enc")) {
        if (!j.contains("value")) {
            problem = "it has no \"value\"";
            return false;
        }
        out.value = std::move(j["value"]);
        out.compressed = false;
        return true;
    }
    if (!j.contains("data") || !j["data"].is_string()) {
        problem = zlibbed ? "its compressed value is not {\"z\": \"zlib\", \"data\": \"<base64>\"}"
                          : "its encrypted value has no \"data\" string";
        return false;
    }
    std::vector<unsigned char> raw = base64_decode(j["data"].get<std::string>());
    std::string body(reinterpret_cast<const char*>(raw.data()), raw.size());
    const bool encrypted = j.contains("enc");
    if (encrypted) {
        if (!j["enc"].is_string() || j["enc"].get<std::string>() != kEncName) {
            problem = "its \"enc\" is not \"" + std::string(kEncName) +
                      "\" (a save from a newer engine version, or a hand edit)";
            return false;
        }
        if (!material) {
            problem = "it is encrypted and this reader has no key";
            return false;
        }
        int keyVersion = 1;
        if (j.contains("keyVersion")) {
            const std::int64_t v = j["keyVersion"].is_number_integer() ? j["keyVersion"].get<std::int64_t>() : 0;
            if (v != 2 && v != 3) {
                problem = "its \"keyVersion\" is not 2 or 3 (a save from a newer engine version, or a hand edit)";
                return false;
            }
            keyVersion = static_cast<int>(v);
        }
        std::uint64_t counter = 0;
        if (j.contains("counter")) {
            if (keyVersion < 2 || !j["counter"].is_number_unsigned() || j["counter"].get<std::uint64_t>() == 0) {
                problem = "its \"counter\" is not a save number of at least 1 next to \"keyVersion\": 2 or 3";
                return false;
            }
            counter = j["counter"].get<std::uint64_t>();
        }
        crypto::Key key{};
        if (keyVersion == 3) {
            auto k = derive_key_v3(*material, out.key);
            if (!k) {
                if (!material->secret.empty() && material->accountId.empty()) out.reason = Reason::NotSignedIn;
                problem = "it is bound to the platform account and cannot be opened now: " + k.error().message + " " +
                          k.error().hint;
                return false;
            }
            key = k.value();
            crypto::secure_zero(k.value());
        } else if (keyVersion == 2) {
            SecretBytes storeBytes{};
            Problem why;
            if (!store_secret(*material, storeBytes, why)) {
                out.reason = why.reason;
                problem = "it is sealed with the secret store of the device and cannot be opened now: " + why.message;
                return false;
            }
            auto k = derive_key_v2(*material, out.key, storeBytes);
            crypto::secure_zero(storeBytes.data(), storeBytes.size());
            if (!k) {
                problem = "it is encrypted and cannot be opened: " + k.error().message + " " + k.error().hint;
                return false;
            }
            key = k.value();
            crypto::secure_zero(k.value());
        } else {
            auto k = derive_key(*material, out.key);
            if (!k) {
                problem = "it is encrypted and cannot be opened: " + k.error().message + " " + k.error().hint;
                return false;
            }
            key = k.value();
            crypto::secure_zero(k.value());
        }
        const std::string aad = blob_aad(zlibbed, keyVersion, counter);
        auto opened = crypto::open_blob(key, crypto::as_bytes(aad), body);
        crypto::secure_zero(key);
        if (!opened) {
            if (keyVersion ==
                3) {  // not damaged as far as anyone can tell: the file stays, another account may open it
                out.reason = Reason::OtherAccount;
                problem =
                    "it is bound to a platform account, and it does not open with the one signed in now (" +
                    material->accountId +
                    "): it was saved by another account on this device, or copied from one, or it was changed, or the "
                    "project's secret or game id changed. It stays where it is: sign in with the account that saved "
                    "it, or restore it from the cloud copy of this account with storage.restoreFromCloud('" +
                    out.key + "')";
                return false;
            }
            problem =
                "its encrypted value failed authentication: the save was modified or damaged, or it was written with "
                "another storage.encryptionSecret or another game id (\"id\" in factoria.json), or it was copied from "
                "another storage key" +
                std::string(keyVersion == 2 ? " or from another machine (a v2 save is sealed with a key of the secret "
                                              "store of the device that wrote it)"
                                            : "") +
                " (" + opened.error().message + ")";
            return false;
        }
        if (counter &&
            material->ignoreCounter) {  // storage.peekCloud: what the file holds, not whether this device accepts it
            out.counter = counter;
        } else if (counter) {  // a save number: an older copy than the store's last write was put back
            auto c = secret_store_counter(material->appId, counter_name(out.key));
            if (!c) {
                const Problem p =
                    problem_from_store(c.error(), "the rollback counter of storage key '" + out.key + "'");
                out.reason = p.reason;
                problem = p.message;
                return false;
            }
            const std::optional<std::uint64_t>& last = c.value();
            if (last && counter < *last) {
                out.reason = Reason::RolledBack;
                problem = "an older copy of this save was put back: the file holds save number " +
                          std::to_string(counter) + " of '" + out.key + "', and this device last wrote number " +
                          std::to_string(*last) +
                          ". The newer save is gone from this folder; the game can accept the old one with "
                          "storage.resetProtection('" +
                          out.key + "') or ask the player to restore the newer file";
                return false;
            }
            if (!last || counter > *last) out.raiseTo = counter;
            out.counter = counter;
        } else if (!material->appId.empty() && !material->ignoreCounter) {
            const Problem p = counterless_problem(*material, out.key, keyVersion);
            if (p.reason != Reason::None) {
                out.reason = p.reason;
                problem = p.message;
                return false;
            }
        }
        out.keyVersion = keyVersion;
        body = std::move(opened.value());
    }
    std::string plain;
    if (zlibbed) {
        // "n" is only a buffer-size hint, and in an encrypted file it is not authenticated: a hand-edited huge value must not
        // make a big allocation, so a sealed value lets the decoder grow its buffer from the (authenticated) body.
        const std::size_t n =
            !encrypted && j.contains("n") && j["n"].is_number_unsigned() ? j["n"].get<std::size_t>() : 0;
        // A save is not a project import: its size bound is a FIXED one (the default maxDecompressedBytes, 1 GiB; a save is
        // JSON text of a game's state, never near it), not the project's importLimits. A project that lowers importLimits
        // for its art must not stop reading its players' saves, and a message that said "raise importLimits in
        // factoria.json" would send a player's problem to the developer's settings. So the error names the save key.
        static const ImportLimits kSaveLimits;
        const auto tooBig = [&](const std::string& what) {
            return "the compressed value of '" + out.key + "' " + what +
                   ", which no valid save is (a save holds at most " +
                   std::to_string(kSaveLimits.maxDecompressedBytes) +
                   " bytes, and compressed data cannot expand more than 1032 times): the file is damaged or was edited "
                   "by hand. Remove this key (storage.remove) or restore a backup of the file";
        };
        if (n > 0 && !check_inflate_size(kSaveLimits, n, body.size(), out.key).ok()) {
            problem = tooBig("claims to expand to " + std::to_string(n) + " bytes");
            return false;
        }
        auto z = zlib_decompress(body, n, kSaveLimits, out.key);
        if (!z) {
            problem = is_import_limit_error(z.error())
                          ? tooBig("expands to more than that")
                          : "the compressed value of '" + out.key + "' is damaged or cut short";
            return false;
        }
        plain = std::move(z.value());
    } else {
        plain = std::move(body);
    }
    out.value = parse_json_lenient(plain);
    if (out.value.is_discarded()) {
        problem =
            zlibbed ? "its compressed value does not parse as JSON" : "its encrypted value does not parse as JSON";
        return false;
    }
    out.compressed = zlibbed;
    out.encrypted = encrypted;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------

Writer::~Writer() {
    drain();
    {
        std::lock_guard<std::mutex> lock(mutex_);
        stop_ = true;
    }
    wake_.notify_all();
    if (worker_.joinable()) worker_.join();
}

void Writer::run(Job& job) {
    if (job.encrypt && !job.sealKey) {  // never write a value in plain that was meant to be sealed
        job.ok = false;
        job.error = "no encryption key was given for an encrypted write";
        return;
    }
    Seal seal;
    seal.key = job.encrypt ? job.sealKey.get() : nullptr;
    seal.version = job.keyVersion;
    seal.counter = job.counter;
    auto encoded = encode_sealed(job.key, job.valueText, job.compress, seal);
    if (!encoded) {
        job.sealKey.reset();  // zeroes the key
        job.ok = false;
        job.error = encoded.error().message;
        return;
    }
    std::string text = std::move(encoded.value());
    job.bytes = text.size();
    if (!job.persist) {
        job.sealKey.reset();
        return;
    }
    auto r = fs::write_bytes(job.file.generic_string(), text.data(), text.size());  // temporary file, then rename
    if (!r) {
        job.sealKey.reset();
        job.ok = false;
        job.error = r.error().message;
        return;
    }
    // The counter follows the file: a write that fails leaves the store where it was, so the older file that stays is not
    // taken for a rolled back one. A crash in between leaves a file numbered above the store's, which the next load accepts.
    // The key stays until here: a number that another copy took meanwhile gets the next one and the file is written again.
    if (job.counter) {
        const std::string why = finish_sealed_write(job.file, job.key, job.valueText, job.compress, seal,
                                                    job.counterApp, job.counterName, text, job.reason);
        job.counter = seal.counter;
        job.bytes = text.size();
        if (!why.empty()) {
            job.ok = false;
            job.error = why;
        }
    }
    job.sealKey.reset();
}

void Writer::submit(Job job, bool threaded) {
#if defined(__EMSCRIPTEN__)
    threaded = false;
#endif
    {
        std::lock_guard<std::mutex> lock(mutex_);
        queue_.push_back(std::move(job));
        if (threaded && !worker_.joinable()) {
            workerMode_ = true;
            worker_ = std::thread([this] { worker_main(); });
        }
    }
    wake_.notify_one();
}

void Writer::worker_main() {
    std::unique_lock<std::mutex> lock(mutex_);
    for (;;) {
        wake_.wait(lock, [this] { return stop_ || !queue_.empty(); });
        if (queue_.empty()) {
            if (stop_) return;
            continue;
        }
        Job job = std::move(queue_.front());
        queue_.pop_front();
        busy_ = true;
        lock.unlock();
        run(job);
        lock.lock();
        done_.push_back(std::move(job));
        busy_ = false;
        idleCv_.notify_all();
    }
}

void Writer::pump() {
    for (;;) {
        Job job;
        {
            std::lock_guard<std::mutex> lock(mutex_);
            if (workerMode_ || queue_.empty()) return;
            job = std::move(queue_.front());
            queue_.pop_front();
        }
        run(job);
        std::lock_guard<std::mutex> lock(mutex_);
        done_.push_back(std::move(job));
    }
}

void Writer::drain() {
    pump();
    std::unique_lock<std::mutex> lock(mutex_);
    idleCv_.wait(lock, [this] { return queue_.empty() && !busy_; });
}

std::vector<Job> Writer::take_done() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::vector<Job> out;
    out.swap(done_);
    return out;
}

bool Writer::idle() {
    std::lock_guard<std::mutex> lock(mutex_);
    return queue_.empty() && !busy_ && done_.empty();
}

}  // namespace fa::storage_files
