// The secret store on the web (secret_store_impl.h): WebCrypto keys kept in IndexedDB.
//
// A key is a non-extractable HMAC-SHA256 CryptoKey (crypto.subtle.generateKey, extractable false), stored as itself in the
// IndexedDB database "factoria-secret-store", object store "items", under "<app id>/key/<name>"; the page can ask the browser
// to sign with it, never to show it. A counter is the decimal text under "<app id>/counter/<name>", and the marks are the
// entries "<app id>/key-made/<name>" and "<app id>/counter-made/<name>" (SystemStatus::marksInStore). The browser keeps all of
// it per site (origin): clearing the site's data removes it, and so does a private window when it closes.
//
// IndexedDB and WebCrypto only answer asynchronously, so secret_store_prepare / secret_store_prepare_derive (system_prepare)
// load what an app needs into a PreparedStore (secret_store_parts.h) and the synchronous calls answer from it: a name or a
// (name, info) that was not loaded fails with Unavailable and a message that names the function to call. secret_store_prepare
// loads; secret_store_prepare_derive also makes the keys that do not exist yet (with the counter of the same name at 0 and the
// marks, in one readwrite transaction) and signs the infos. A counter raise or a mark changes the memory at once and reaches
// IndexedDB a moment later (a readwrite transaction that keeps the higher of the stored and the new value, so two tabs merge);
// an erase forgets the name at once and deletes its entries a moment later. IndexedDB runs transactions on one store in the
// order they were created, so a prepare that comes after a raise or an erase reads what they wrote. When a write fails the
// next message of the app says so (PreparedStore::last_failure).
//
// No file fallback, no record, no lock file: there is no folder. A page that is not a secure context (http:// other than
// localhost), a browser without WebCrypto or IndexedDB, or storage the browser refuses (private browsing in some browsers,
// storage blocked for the site, a full disk) gives Unavailable with the reason. Everything runs on the page's main thread.
#include <emscripten.h>

#include <cstdint>
#include <filesystem>
#include <functional>
#include <map>
#include <mutex>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "secret_store_impl.h"
#include "secret_store_parts.h"

// The JavaScript of EM_JS is not C++: clang-format must not touch it (it splits `===` into `== =`). Write the empty
// string as "" here: emscripten's clang warns "empty character constant" at a `''`.
// clang-format off
EM_JS(void, fa_web_secret_setup, (), {
    if (Module.faSecret) return;
    const S = (Module.faSecret = { results: {}, db: null });
    S.problem = () => {
        if (typeof globalThis.isSecureContext === "boolean" && !globalThis.isSecureContext)
            return "this page is not a secure context (WebCrypto needs https://, or http://localhost)";
        if (!globalThis.crypto || !globalThis.crypto.subtle) return "this browser has no WebCrypto (crypto.subtle)";
        if (!globalThis.indexedDB) return "this browser has no IndexedDB, or it is turned off for this page";
        return "";
    };
    S.why = (e) => (e && e.name ? e.name + (e.message ? ": " + e.message : "") : String(e));
    // Storage the browser refuses (private browsing, blocked for the site, a full disk) is "unavailable", not a bug.
    S.kind = (e) => {
        const n = e && e.name ? e.name : "";
        return n === "QuotaExceededError" || n === "SecurityError" || n === "InvalidStateError" || n === "UnknownError" ||
               n === "NotAllowedError" || n === "VersionError" ? "unavailable" : "system";
    };
    S.open = () => {
        if (S.db) return S.db;
        const opening = new Promise((resolve, reject) => {
            let r;
            try { r = indexedDB.open("factoria-secret-store", 1); } catch (e) { reject(e); return; }
            r.onupgradeneeded = () => {
                const db = r.result;
                if (!db.objectStoreNames.contains("items")) db.createObjectStore("items");
            };
            r.onsuccess = () => {
                const db = r.result;
                db.onversionchange = () => { db.close(); S.db = null; };
                db.onclose = () => { S.db = null; };
                resolve(db);
            };
            r.onerror = () => reject(r.error || new Error("IndexedDB refused to open the database"));
            r.onblocked = () => reject(new Error("another tab of this site keeps an older version of the database open"));
        });
        S.db = opening;
        opening.catch(() => { if (S.db === opening) S.db = null; });  // the next call tries again
        return opening;
    };
    S.fromHex = (h) => {
        const out = new Uint8Array(h.length >> 1);
        for (let i = 0; i < out.length; i++) out[i] = parseInt(h.substr(i * 2, 2), 16);
        return out;
    };
    S.toHex = (buffer) => Array.from(new Uint8Array(buffer), (x) => x.toString(16).padStart(2, "0")).join("");
    // The answer comes after a browser callback: the program may have stopped meanwhile (an abort, an exited runtime), and
    // calling into it then throws. The answer is dropped.
    S.stopped = () => (typeof ABORT !== "undefined" && ABORT) || (typeof runtimeExited !== "undefined" && runtimeExited);
    S.finish = (id, r) => {
        if (S.stopped()) return;
        S.results[id] = JSON.stringify(r);
        try { Module._fa_web_secret_done(id); } catch (e) { delete S.results[id]; if (!S.stopped()) throw e; }
    };
    S.fail = (id, e) => S.finish(id, { "ok": false, "kind": S.kind(e), "error": S.why(e) });
    // One readwrite transaction on "items" that runs `body(store)`; resolves when it is on disk.
    S.write = (body) => S.open().then((db) => new Promise((resolve, reject) => {
        const tx = db.transaction("items", "readwrite");
        body(tx.objectStore("items"));
        tx.oncomplete = () => resolve();
        tx.onerror = () => reject(tx.error);
        tx.onabort = () => reject(tx.error || new Error("the IndexedDB transaction was aborted"));
    }));
});

EM_JS(int, fa_web_secret_problem_length, (), { return lengthBytesUTF8(Module.faSecret.problem()); });
EM_JS(void, fa_web_secret_problem_copy, (char* out, int capacity), { stringToUTF8(Module.faSecret.problem(), out, capacity); });

// Every key of the JSON that crosses between this JavaScript and the C++ below is written quoted ({ "ok": true }, req["names"]):
// Closure Compiler (the web-playable preset) renames the keys that are not, and the C++ reads them by name.
// The request: { names: [{ name, key, keyMark, counter, counterMark }] (the IndexedDB keys), makeKeys, derivations:
// [{ i, name, info (hex) }] }. The result: { ok, kind, error } or { ok: true, names: { <name>: { key, keyMark, counter (text
// or null), counterMark } }, derived: [{ i, mac (hex) }] }.
EM_JS(void, fa_web_secret_prepare, (int id, const char* requestJson), {
    const S = Module.faSecret;
    const req = JSON.parse(UTF8ToString(requestJson));
    const problem = S.problem();
    if (problem) { setTimeout(() => S.finish(id, { "ok": false, "kind": "unavailable", "error": problem }), 0); return; }
    (async () => {
        const db = await S.open();
        // Candidate keys first, for the names that have neither a key nor its mark (a transaction closes when it waits for
        // anything that is not IndexedDB, so the keys cannot be generated inside it). A name another tab gives a key in the
        // meantime keeps that key; one whose key appears missing only later gets none in this prepare.
        const candidates = {};
        if (req["makeKeys"]) {
            const missing = await new Promise((resolve, reject) => {
                const tx = db.transaction("items", "readonly");
                const store = tx.objectStore("items");
                const out = [];
                for (const n of req["names"]) {
                    let left = 2, key, mark;
                    const done = () => { if (--left === 0 && key === undefined && mark === undefined) out.push(n["name"]); };
                    const rk = store.get(n["key"]);
                    rk.onsuccess = () => { key = rk.result; done(); };
                    const rm = store.get(n["keyMark"]);
                    rm.onsuccess = () => { mark = rm.result; done(); };
                }
                tx.oncomplete = () => resolve(out);
                tx.onerror = () => reject(tx.error);
                tx.onabort = () => reject(tx.error || new Error("the IndexedDB transaction was aborted"));
            });
            for (const name of missing)
                candidates[name] = await crypto.subtle.generateKey({ name: "HMAC", hash: "SHA-256", length: 256 }, false, ["sign"]);
        }
        const state = await new Promise((resolve, reject) => {
            const tx = db.transaction("items", req["makeKeys"] ? "readwrite" : "readonly");
            const store = tx.objectStore("items");
            const names = {}, keys = {};
            let damaged = "";
            const decide = (n, got) => {
                const out = { "key": got["key"] !== undefined, "keyMark": got["keyMark"] !== undefined,
                              "counter": got["counter"] === undefined ? null : String(got["counter"]),
                              "counterMark": got["counterMark"] !== undefined };
                if (out["key"] && !(got["key"] instanceof CryptoKey)) damaged = damaged || n["name"];
                if (req["makeKeys"]) {
                    if (!out["key"] && !out["keyMark"] && candidates[n["name"]]) {
                        // A new key: its counter at 0 when it was never made, then the key and its mark.
                        if (out["counter"] === null && !out["counterMark"]) {
                            store.put("0", n["counter"]);
                            store.put(1, n["counterMark"]);
                            out["counter"] = "0";
                            out["counterMark"] = true;
                        } else if (out["counter"] !== null && !out["counterMark"]) {
                            store.put(1, n["counterMark"]);
                            out["counterMark"] = true;
                        }
                        store.put(candidates[n["name"]], n["key"]);
                        store.put(1, n["keyMark"]);
                        out["key"] = true;
                        out["keyMark"] = true;
                        keys[n["name"]] = candidates[n["name"]];
                    } else if (out["key"]) {
                        if (!out["keyMark"]) { store.put(1, n["keyMark"]); out["keyMark"] = true; }
                        if (out["counter"] !== null && !out["counterMark"]) { store.put(1, n["counterMark"]); out["counterMark"] = true; }
                        keys[n["name"]] = got["key"];
                    }
                    // A mark without its key: lost, never made again here (secret_store_derive reports KeyLost).
                } else if (out["key"]) {
                    keys[n["name"]] = got["key"];
                }
                names[n["name"]] = out;
            };
            for (const n of req["names"]) {
                const got = {};
                let left = 4;
                for (const part of ["key", "keyMark", "counter", "counterMark"]) {
                    const r = store.get(n[part]);
                    r.onsuccess = () => {
                        got[part] = r.result;
                        if (--left === 0) decide(n, got);
                    };
                }
            }
            tx.oncomplete = () => resolve({ "names": names, "keys": keys, "damaged": damaged });
            tx.onerror = () => reject(tx.error);
            tx.onabort = () => reject(tx.error || new Error("the IndexedDB transaction was aborted"));
        });
        if (state["damaged"]) {
            S.finish(id, { "ok": false, "kind": "damaged", "error": "the entry of the key '" + state["damaged"] + "' is not a CryptoKey" });
            return;
        }
        const derived = [];
        for (const d of req["derivations"]) {
            const key = state["keys"][d["name"]];
            if (!key) continue;  // not there: the synchronous derive reports why
            derived.push({ "i": d["i"], "mac": S.toHex(await crypto.subtle.sign("HMAC", key, S.fromHex(d["info"]))) });
        }
        S.finish(id, { "ok": true, "names": state["names"], "derived": derived });
    })().catch((e) => S.fail(id, e));
});

// A counter's new value: kept when it is higher than the stored one (another tab may have stored a higher one).
EM_JS(void, fa_web_secret_put_counter, (int id, const char* keyText, const char* valueText), {
    const S = Module.faSecret;
    const k = UTF8ToString(keyText), v = UTF8ToString(valueText);
    const digits = (t) => typeof t === "string" && t.length > 0 && t.length <= 20 && t.split("").every((c) => c >= "0" && c <= "9");
    S.write((store) => {
        const r = store.get(k);
        r.onsuccess = () => {
            let keep = false;
            if (digits(r.result)) { try { keep = BigInt(r.result) > BigInt(v); } catch (e) {} }
            if (!keep) store.put(v, k);
        };
    }).then(() => S.finish(id, { "ok": true }), (e) => S.fail(id, e));
});

EM_JS(void, fa_web_secret_put_mark, (int id, const char* keyText), {
    const S = Module.faSecret;
    const k = UTF8ToString(keyText);
    S.write((store) => store.put(1, k)).then(() => S.finish(id, { "ok": true }), (e) => S.fail(id, e));
});

EM_JS(void, fa_web_secret_delete, (int id, const char* keysJson), {
    const S = Module.faSecret;
    const keys = JSON.parse(UTF8ToString(keysJson));
    S.write((store) => { for (const k of keys) store.delete(k); }).then(() => S.finish(id, { "ok": true }), (e) => S.fail(id, e));
});

EM_JS(void, fa_web_secret_later, (int id), { setTimeout(() => Module.faSecret.finish(id, { "ok": false, "kind": "early" }), 0); });

EM_JS(int, fa_web_secret_result_length, (int id), { return lengthBytesUTF8(Module.faSecret.results[id] || ""); });
EM_JS(void, fa_web_secret_result_copy, (int id, char* out, int capacity), {
    stringToUTF8(Module.faSecret.results[id] || "", out, capacity);
    delete Module.faSecret.results[id];
});
// clang-format on

namespace fa::secret_store_detail {

void web_secret_finish(int id);

namespace {

PreparedStore& prepared() {
    static PreparedStore store;
    return store;
}

void js_setup() {
    static const bool done = [] {
        fa_web_secret_setup();
        return true;
    }();
    (void)done;
}

std::string js_problem() {
    js_setup();
    const int length = fa_web_secret_problem_length();
    if (length <= 0) return {};
    std::string text(static_cast<std::size_t>(length) + 1, '\0');
    fa_web_secret_problem_copy(text.data(), length + 1);
    text.resize(static_cast<std::size_t>(length));
    return text;
}

// The IndexedDB key of an item: "<app id>/key/<name>", ".../counter/...", ".../key-made/...", ".../counter-made/...".
std::string db_key(std::string_view appId, Item item, std::string_view name) {
    const char* part = "key";
    switch (item) {
        case Item::Key: break;
        case Item::Counter: part = "counter"; break;
        case Item::KeyMark: part = "key-made"; break;
        case Item::CounterMark: part = "counter-made"; break;
    }
    return std::string(appId) + "/" + part + "/" + std::string(name);
}

// What a callback from JavaScript finishes.
struct Pending {
    bool prepare = false;
    std::string appId;
    std::map<std::string, std::uint64_t> generations;  // the names, as they were when the prepare began
    std::vector<SecretDerivation> derivations;
    std::function<void(Result<void>, SecretStoreFailure)> done;
    std::optional<Error> early;  // a failure found before JavaScript was asked (`done` still runs on a later frame)
    SecretStoreFailure earlyWhy = SecretStoreFailure::None;
    std::string what;  // a write: what it stores, for the message of a failure
};

std::mutex& pending_mutex() {
    static std::mutex m;
    return m;
}
std::map<int, Pending>& pending() {
    static std::map<int, Pending> p;
    return p;
}
int add_pending(Pending p) {
    static int lastId = 0;
    std::lock_guard<std::mutex> guard(pending_mutex());
    const int id = ++lastId;
    pending().emplace(id, std::move(p));
    return id;
}

Error not_loaded(const Call& call, std::string_view name, bool key, SecretStoreFailure& why) {
    why = SecretStoreFailure::Unavailable;
    const std::string last = prepared().last_failure(call.appId);
    const std::string fn = key ? "secret_store_prepare_derive" : "secret_store_prepare";
    return make_error(
        "The secret store " + std::string(key ? "key" : "counter") + " '" + std::string(name) + "' of '" +
            std::string(call.appId) +
            "' is not loaded on this page: the browser's stores answer asynchronously, so the "
            "synchronous calls use what " +
            fn + " loaded" + (last.empty() ? std::string() : " (the last one failed: " + last + ")"),
        "Call " + fn + "(appId, " +
            (key ? "{secret_derivation(\"" + std::string(name) + "\", info)}" : "{\"" + std::string(name) + "\"}") +
            ", done) when the game loads, and make this call after `done` reported success.");
}

void write_async(const Call& call, Item item, std::string_view name, const std::string& text) {
    Pending p;
    p.appId = std::string(call.appId);
    p.what = "the " + std::string(item == Item::Counter ? "counter" : "mark") + " '" + std::string(name) + "'";
    const int id = add_pending(std::move(p));
    const std::string key = db_key(call.appId, item, name);
    if (item == Item::Counter)
        fa_web_secret_put_counter(id, key.c_str(), text.c_str());
    else
        fa_web_secret_put_mark(id, key.c_str());
}

std::optional<SecretBytes> from_hex(std::string_view hex) {
    SecretBytes out{};
    if (hex.size() != out.size() * 2) return std::nullopt;
    const auto nibble = [](char c) -> int {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return c - 'a' + 10;
        if (c >= 'A' && c <= 'F') return c - 'A' + 10;
        return -1;
    };
    for (std::size_t i = 0; i < out.size(); ++i) {
        const int hi = nibble(hex[i * 2]), lo = nibble(hex[i * 2 + 1]);
        if (hi < 0 || lo < 0) return std::nullopt;
        out[i] = static_cast<std::uint8_t>(hi * 16 + lo);
    }
    return out;
}

std::string read_result(int id) {
    const int length = fa_web_secret_result_length(id);
    std::string text(static_cast<std::size_t>(length > 0 ? length : 0) + 1, '\0');
    fa_web_secret_result_copy(id, text.data(), static_cast<int>(text.size()));
    text.resize(static_cast<std::size_t>(length > 0 ? length : 0));
    return text;
}

// The prepare's outcome, stored into the PreparedStore. Never called with a lock held: `done` may call the store again.
std::pair<Result<void>, SecretStoreFailure> take_prepare(const Pending& p, const Json& result) {
    const auto failed = [&](SecretStoreFailure why, std::string message, std::string hint) {
        prepared().set_last_failure(p.appId, message);
        return std::pair<Result<void>, SecretStoreFailure>(make_error(std::move(message), std::move(hint)), why);
    };
    if (!result.is_object() || !result.value("ok", false)) {
        const std::string kind = result.is_object() ? result.value("kind", std::string()) : std::string();
        const std::string error = result.is_object() ? result.value("error", std::string()) : std::string("no answer");
        if (kind == "unavailable")
            return failed(SecretStoreFailure::Unavailable,
                          "The secret store of '" + p.appId + "' is not available in this browser: " + error,
                          "The browser refuses this page the storage the store needs (private browsing, storage "
                          "blocked for the site, a full disk, or a page that is not https://). Keep sealed saves and "
                          "rollback counters off here, or allow the site's storage and call the prepare again.");
        if (kind == "damaged")
            return failed(SecretStoreFailure::Damaged, "The secret store of '" + p.appId + "' is damaged: " + error,
                          "Something other than the engine wrote into the site's IndexedDB database "
                          "\"factoria-secret-store\". Erase the name with secret_store_erase to start over.");
        return failed(SecretStoreFailure::SystemError,
                      "The browser failed to load the secret store of '" + p.appId + "': " + error,
                      "Try again; if it keeps failing, clear the site's data (whatever was sealed is lost).");
    }
    // The derivations this page does not keep yet must fit, or none is kept.
    const Json& derived = result.contains("derived") ? result["derived"] : Json::array();
    std::size_t fresh = 0;
    for (const Json& d : derived) {
        const auto i = d.value("i", std::size_t{0});
        if (i < p.derivations.size() &&
            !prepared().derived(p.appId, p.derivations[i].name, p.derivations[i].info).has_value())
            ++fresh;
    }
    if (!prepared().has_room(fresh))
        return failed(SecretStoreFailure::InvalidArgument,
                      "The page keeps at most " + std::to_string(kSecretStoreMaxPreparedDerivations) +
                          " prepared derivations, and this prepare would go past it (" +
                          std::to_string(prepared().derived_count()) + " kept, " + std::to_string(fresh) + " more)",
                      "Prepare what the next loads and saves need, not every slot; secret_store_erase forgets a "
                      "name's derivations.");
    bool erasedMeanwhile = false;
    const Json& names = result.contains("names") ? result["names"] : Json::object();
    for (const auto& [name, generation] : p.generations) {
        if (!names.contains(name)) continue;
        const Json& n = names[name];
        PreparedName stored;
        stored.key = n.value("key", false);
        stored.keyMark = n.value("keyMark", false);
        stored.counterMark = n.value("counterMark", false);
        if (n.contains("counter") && n["counter"].is_string()) stored.counter = n["counter"].get<std::string>();
        if (!prepared().loaded(p.appId, name, std::move(stored), generation)) erasedMeanwhile = true;
    }
    for (const Json& d : derived) {
        const auto i = d.value("i", std::size_t{0});
        if (i >= p.derivations.size()) continue;
        const SecretDerivation& sd = p.derivations[i];
        const auto mac = from_hex(d.value("mac", std::string()));
        if (!mac)
            return failed(SecretStoreFailure::SystemError,
                          "WebCrypto returned an HMAC of the wrong size for the key '" + sd.name + "'",
                          "This is a bug of the browser or the engine: please report it.");
        const auto gen = p.generations.find(sd.name);
        if (gen == p.generations.end() || !prepared().put_derived(p.appId, sd.name, sd.info, *mac, gen->second))
            erasedMeanwhile = true;
    }
    if (erasedMeanwhile)
        return failed(SecretStoreFailure::Busy,
                      "A name of '" + p.appId + "' was erased while it was being prepared; what was read is dropped",
                      "Prepare it again after the erase.");
    prepared().set_last_failure(p.appId, {});
    return {Result<void>(), SecretStoreFailure::None};
}

}  // namespace

void web_secret_finish(int id) {
    Pending p;
    {
        std::lock_guard<std::mutex> guard(pending_mutex());
        const auto it = pending().find(id);
        if (it == pending().end()) return;
        p = std::move(it->second);
        pending().erase(it);
    }
    const std::string text = read_result(id);
    if (p.early) {
        if (p.done) p.done(*p.early, p.earlyWhy);
        return;
    }
    auto parsed = parse_json(text, "<secret store>");
    const Json result = parsed ? *parsed : Json();
    if (!p.prepare) {
        if (!result.is_object() || !result.value("ok", false)) {
            const std::string error =
                result.is_object() ? result.value("error", std::string("no answer")) : std::string("no answer");
            prepared().set_last_failure(p.appId, "IndexedDB did not store " + p.what + ": " + error);
        }
        return;
    }
    auto [outcome, why] = take_prepare(p, result);
    if (p.done) p.done(std::move(outcome), why);
}

const SystemStatus& system_status() {
    static const SystemStatus status = [] {
        SystemStatus s;
        s.kind = SecretStoreKind::WebCrypto;
        s.derivesItself = true;
        s.makesKeysInPrepare = true;
        s.marksInStore = true;
        s.fileFallback = false;
        const std::string problem = js_problem();
        s.available = problem.empty();
        s.detail = problem.empty()
                       ? "WebCrypto keys the page cannot read, kept by the browser in this site's IndexedDB "
                         "(\"factoria-secret-store\"); not secure hardware, and the site's data can be "
                         "cleared by the player"
                       : problem;
        return s;
    }();
    return status;
}

std::filesystem::path system_app_data_base() { return {}; }

std::string system_new_record() { return kind_new_record(); }

std::optional<std::string> system_record_status(std::string_view recorded) { return kind_record_status(recorded); }

void system_prepare(std::string appId, std::vector<std::string> names, bool makeKeys,
                    std::vector<SecretDerivation> derivations,
                    std::function<void(Result<void>, SecretStoreFailure)> done) {
    js_setup();
    Pending p;
    p.prepare = true;
    p.appId = std::move(appId);
    p.done = std::move(done);
    Json request = Json::object();
    request["makeKeys"] = makeKeys;
    Json list = Json::array();
    for (const std::string& name : names) {
        p.generations[name] = prepared().generation(p.appId, name);
        list.push_back({{"name", name},
                        {"key", db_key(p.appId, Item::Key, name)},
                        {"keyMark", db_key(p.appId, Item::KeyMark, name)},
                        {"counter", db_key(p.appId, Item::Counter, name)},
                        {"counterMark", db_key(p.appId, Item::CounterMark, name)}});
    }
    request["names"] = std::move(list);
    Json ds = Json::array();
    std::size_t fresh = 0;
    for (std::size_t i = 0; i < derivations.size(); ++i) {
        const SecretDerivation& d = derivations[i];
        if (!prepared().derived(p.appId, d.name, d.info)) ++fresh;
        ds.push_back({{"i", i}, {"name", d.name}, {"info", crypto::hex_encode(crypto::ByteView(d.info))}});
    }
    request["derivations"] = std::move(ds);
    if (!prepared().has_room(fresh)) {
        // Fails on a later frame, as every outcome of a prepare does on the web.
        p.earlyWhy = SecretStoreFailure::InvalidArgument;
        p.early = make_error("The page keeps at most " + std::to_string(kSecretStoreMaxPreparedDerivations) +
                                 " prepared derivations, and this prepare would go past it (" +
                                 std::to_string(prepared().derived_count()) + " kept, " + std::to_string(fresh) +
                                 " more); nothing was loaded",
                             "Prepare what the next loads and saves need, not every slot; secret_store_erase forgets a "
                             "name's derivations.");
        const int id = add_pending(std::move(p));
        fa_web_secret_later(id);
        return;
    }
    p.derivations = std::move(derivations);
    const int id = add_pending(std::move(p));
    const std::string text = request.dump();
    fa_web_secret_prepare(id, text.c_str());
}

Result<std::optional<SecretBytes>> system_derive(const Call& call, std::string_view name,
                                                 std::span<const std::uint8_t> info, bool create,
                                                 SecretStoreFailure& why) {
    if (!create) {
        if (auto bytes = prepared().derived(call.appId, name, info)) return std::optional<SecretBytes>(*bytes);
    }
    why = SecretStoreFailure::Unavailable;
    const std::string last = prepared().last_failure(call.appId);
    return make_error("The secret store key '" + std::string(name) + "' of '" + std::string(call.appId) +
                          "' was not prepared for this info on this page: WebCrypto signs asynchronously, so "
                          "secret_store_derive returns what secret_store_prepare_derive computed" +
                          (last.empty() ? std::string() : " (the last prepare failed: " + last + ")"),
                      "Call secret_store_prepare_derive(appId, {secret_derivation(\"" + std::string(name) +
                          "\", info)}, done) with the same info, and derive after `done` reported success.");
}

Result<std::optional<std::string>> system_read(const Call& call, Item item, std::string_view name,
                                               SecretStoreFailure& why) {
    const auto known = prepared().name(call.appId, name);
    if (!known) return not_loaded(call, name, item == Item::Key || item == Item::KeyMark, why);
    switch (item) {
        case Item::Key: return known->key ? std::optional<std::string>(std::string()) : std::nullopt;
        case Item::KeyMark: return known->keyMark ? std::optional<std::string>("1") : std::nullopt;
        case Item::Counter: return known->counter;
        case Item::CounterMark: return known->counterMark ? std::optional<std::string>("1") : std::nullopt;
    }
    return std::optional<std::string>();
}

Result<void> system_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                          SecretStoreFailure& why) {
    if (item == Item::Key) {
        why = SecretStoreFailure::SystemError;
        return make_error("WebCrypto keys are made by secret_store_prepare_derive; nothing writes one",
                          "This is a bug of the engine: please report it.");
    }
    auto known = prepared().name(call.appId, name);
    if (!known) return not_loaded(call, name, item == Item::KeyMark, why);
    std::string text(bytes);
    while (!text.empty() && (text.back() == '\n' || text.back() == '\r' || text.back() == ' ')) text.pop_back();
    if (item == Item::Counter) {
        prepared().counter_written(call.appId, name, text);
    } else if (item == Item::CounterMark) {
        prepared().counter_marked(call.appId, name);
    } else {
        PreparedName marked;
        marked.keyMark = true;
        prepared().loaded(call.appId, name, std::move(marked), prepared().generation(call.appId, name));
    }
    write_async(call, item, name, text);
    return {};
}

Result<void> system_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure&) {
    // secret_store_erase erases the key mark first: everything of the name goes then, from memory at once and from IndexedDB
    // a moment later. The other items have nothing left to do.
    if (item != Item::KeyMark) return {};
    prepared().erased(call.appId, name);
    Pending p;
    p.appId = std::string(call.appId);
    p.what = "the erase of '" + std::string(name) + "'";
    const int id = add_pending(std::move(p));
    const Json keys = Json::array({db_key(call.appId, Item::KeyMark, name), db_key(call.appId, Item::CounterMark, name),
                                   db_key(call.appId, Item::Key, name), db_key(call.appId, Item::Counter, name)});
    const std::string text = keys.dump();
    fa_web_secret_delete(id, text.c_str());
    return {};
}

}  // namespace fa::secret_store_detail

extern "C" EMSCRIPTEN_KEEPALIVE void fa_web_secret_done(int id) { fa::secret_store_detail::web_secret_finish(id); }
