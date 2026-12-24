// Platform services: achievements, stats, leaderboards, cloud saves, purchases, the store overlay, rich presence and
// integrity tokens behind ONE request interface that every store backend implements (docs/PLATFORM.md). The scripts'
// `platform` object, the `platform.*` commands and the native-plugin ABI v2 (fa_plugin.h) are all views of this module.
//
//   script:  platform.purchases.buy("gems_100")
//     PlatformServices::start(method, args)    checks ids and arguments against the catalog (factoria.json "platform"),
//          |                                   adds the store ids, counts the request; a mistake is an Error right here
//          v
//     PlatformBackend::request(id, method, args, sink)       the fake, "none", or a store plugin (fa_runtime)
//          |
//          v  sink.complete / sink.fail / sink.emit          now (same thread) or later (any thread)
//     PlatformServices::take_answers / take_events           on the game thread, once per frame (the script layer)
//
// A request is (method, args) -> ONE answer: a result (JSON) or an error {code, message, hint}. The methods, their
// arguments and results are listed in platform_methods() and in docs/PLATFORM.md; the arguments a backend receives
// are exactly the ones in that table (ids already checked, `storeId` filled in).
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/date.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/services/network.h"

namespace fa {

// ------------------------------------------------------------------------------------------------------- catalog --
// The "platform" section of factoria.json: what the game declares, so that ids are checked before a request leaves the
// game and each store gets its own id for the same achievement, stat, leaderboard or product.

struct PlatformEntry {
    std::string id;                          // the id scripts use: [A-Za-z0-9_.-]{1,64}, unique within its section
    std::map<std::string, std::string> ids;  // backend name -> the id that store uses ("steam": "ACH_WIN_ONE_GAME")
    // The id `backend` uses: its entry in `ids`, else `id`.
    const std::string& store_id(const std::string& backend) const;
};

struct PlatformAchievement : PlatformEntry {
    std::string name, description;
    std::string nameKey,
        descriptionKey;  // locale keys (locales/<language>.json); when set they win over the plain text
    bool hidden = false;
};
struct PlatformStat : PlatformEntry {
    std::string type = "int";  // "int" | "float"
};
struct PlatformLeaderboard : PlatformEntry {
    std::string name;
    std::string nameKey;               // locale key; when set it wins over the plain text
    std::string order = "descending";  // "descending": higher is better; "ascending": lower is better (times)
    // "allTime" (never starts over), "daily" (a board per calendar day of game.today()) or "weekly" (per week, Monday to Sunday).
    std::string period = "allTime";
    // How a score of this board is proved (docs/platform/PLATFORM_VALIDATOR.md, "Scores"): "none" (the default: the
    // store takes what the game submits), "replay" (the game sends the run's input recording and the validator plays it
    // again headless) or "limits" (the validator refuses scores the declared `limits` make impossible, without a
    // replay). A board that declares "replay" makes the engine record the run's input from the first frame.
    std::string proof = "none";
    // The impossible scores: a score above `maxScore` or below `minScore`, or a run shorter than `minTimeMs` (a number
    // for every level, or {"<level>": ms}), is refused. The validator reads them from ITS copy of the build, never from
    // the request.
    struct Limits {
        std::optional<long long> maxScore, minScore, minTimeMs;
        std::map<std::string, long long> minTimeMsByLevel;
        bool any() const { return maxScore || minScore || minTimeMs || !minTimeMsByLevel.empty(); }
        Json to_json() const;
    } limits;
};
// An ad placement ("platform.ads.placements"): a place where the game offers an ad. `ids` holds the ad unit id per network.
struct PlatformPlacement : PlatformEntry {
    std::string type = "rewarded";  // the only kind so far
    std::string description;        // what the player gets; for the developer, not shown by the engine
};
struct PlatformProduct : PlatformEntry {
    std::string type;  // "consumable" | "nonConsumable" | "subscription"
    std::string title, description;
    std::string titleKey, descriptionKey;  // locale keys; when set they win over the plain text
    double price = 0.0;                    // only the fake backend uses it: real stores give their own
    std::string currency = "USD";
};

struct PlatformCatalog {
    std::vector<PlatformAchievement> achievements;
    std::vector<PlatformStat> stats;
    std::vector<PlatformLeaderboard> leaderboards;
    std::vector<PlatformProduct> products;
    std::vector<PlatformPlacement> placements;  // platform.ads.placements

    // platform.ads: the ad network's settings that are not per placement.
    //   adsAppIds    the network's app id per platform ("android": "ca-app-pub-...~..."): the export writes it into the manifest.
    //   adsAudience  who plays: "general" (the default), "children" (the whole game is for children) or "mixed" (ask the age
    //                first: platform.ads.setUnderAge, docs/PLATFORM.md, "Children and consent").
    //   adsBackend   the ads plugin to use when several load ("" = auto); adsBackendPointer is where factoria.json writes it.
    std::map<std::string, std::string> adsAppIds;
    std::string adsAudience = "general";
    //   adsTrackingPrompt  iOS: ask for App Tracking Transparency (the "Allow tracking" sheet) after the consent form; false by default
    //   adsTrackingDescription / adsTrackingDescriptionKey  the sentence of that sheet (NSUserTrackingUsageDescription): plain text, or a
    //                locale key that wins and is translated per language ("" = the default sentence)
    std::string adsBackend, adsBackendPointer;
    bool adsTrackingPrompt = false;
    std::string adsTrackingDescription, adsTrackingDescriptionKey;

    // The purchase validator (docs/platform/PLATFORM_VALIDATOR.md): platform.validator {url, timeoutMs} and
    // platform.purchases.validate. With validatePurchases on, a store purchase reaches the game as purchased only after
    // the validator's signed entitlement verifies.
    std::string validatorUrl;
    int validatorTimeoutMs = 10000;
    bool validatePurchases = false;

    // "backend": the plugin to use. `backend` is the plain string ("" = auto), `backendByPlatform` the per-platform
    // object ({"windows": "steam", "ios": "apple"}); the plugin names written in either are in `backendRefs` with their
    // JSON pointer, for the checks that need the project's plugins (`factoria validate`).
    std::string backend;
    std::map<std::string, std::string> backendByPlatform;
    struct BackendRef {
        std::string pointer, name;
    };
    std::vector<BackendRef> backendRefs;

    // Every locale key the catalog names (nameKey, descriptionKey, titleKey) with its JSON pointer, for `factoria validate`.
    struct TextKeyRef {
        std::string pointer, key;
    };
    std::vector<TextKeyRef> textKeyRefs;

    // The backend the file asks for on `platform` ("windows", "macos", ...): its entry, else the plain string; "" = auto.
    std::string backend_for(const std::string& platform) const;

    const PlatformAchievement* find_achievement(const std::string& id) const;
    const PlatformStat* find_stat(const std::string& id) const;
    const PlatformLeaderboard* find_leaderboard(const std::string& id) const;
    const PlatformProduct* find_product(const std::string& id) const;
    const PlatformPlacement* find_placement(const std::string& id) const;
    bool empty() const {
        return achievements.empty() && stats.empty() && leaderboards.empty() && products.empty() && placements.empty();
    }
    // {achievements: [id], stats: [id], leaderboards: [id], products: [id], placements: [id]}
    Json ids_json() const;
};

// One problem of the section. `pointer` is a JSON pointer into factoria.json ("/platform/products/1/type").
struct PlatformIssue {
    std::string pointer, message, hint;
    bool warning = false;  // unknown keys and the like: the catalog is still usable
    // "factoria.json#<pointer>: <message>" with the hint.
    Error to_error() const;
};

struct PlatformCatalogParse {
    PlatformCatalog catalog;  // everything that parsed; entries with an error are left out
    std::vector<PlatformIssue> issues;
    bool ok() const;  // no issue that is not a warning
};

// Parses the value of factoria.json "platform" (null / absent = an empty catalog). Reports EVERY problem, each with the
// field, what is wrong and how to fix it ("did you mean" for names). `factoria validate` uses this; the engine uses
// load_platform_catalog, which refuses a section with errors.
PlatformCatalogParse parse_platform_catalog(const Json& section);
// The catalog, or the first error.
Result<PlatformCatalog> load_platform_catalog(const Json& section);

// ------------------------------------------------------------------------------------------------------ protocol --

inline constexpr const char* kPlatformKey = "platform";  // the section of factoria.json

// The eleven services a backend may offer: "achievements", "stats", "leaderboards", "cloudSave", "purchases", "overlay",
// "presence", "integrity", "ads", "remotePlay", "ownership". `player.signIn` belongs to none: every backend answers it. An eleventh, "http"
// (http.fetch), is the engine's own: only the fake backend and the engine's HTTP client offer it (set_http_backend), never a plugin.
const std::vector<std::string>& platform_services_all();
// The events a backend sends: "purchase", "overlay", "player", "remotePlay".
const std::vector<std::string>& platform_events();
// The only error codes: "unavailable", "notSignedIn", "notAllowed", "unknownId", "network", "failed".
const std::vector<std::string>& platform_error_codes();

struct PlatformMethodInfo {
    std::string name;     // "purchases.buy"
    std::string service;  // "purchases"; "" for player.signIn
    std::string summary;
};
// Every method, in docs/PLATFORM.md order.
const std::vector<PlatformMethodInfo>& platform_methods();
const PlatformMethodInfo* find_platform_method(const std::string& name);

struct PlatformError {
    std::string code, message, hint;
};

// What the services make of a backend's ownership.get answer: {owned, kind, dlc, verified: false, source}, with the `proof` it
// carried (null when none) in `proof`, or the error that names the field when the answer cannot be read (no token in it). The fake
// backend's call log uses it to tell a rejected answer from a good one.
Result<Json> normalise_ownership_answer(const Json& in, const std::string& backendName, Json& proof);

// One answered http.fetch for a replay: the engine frame the request was made in and the answer in the shape of
// FakeBackend::respond ({"result": {status, headers, text}} or {"error": code, "message", "hint"}).
struct HttpLogEntry {
    std::uint64_t frame = 0;
    Json answer;
};

struct PlatformAnswer {
    std::uint64_t id = 0;
    std::string method;
    bool ok = true;
    Json result;          // when ok
    PlatformError error;  // when !ok
    // ownership.get only: the `proof` {kind: "playIntegrity" | "appTransaction" | "steamTicket", token} the backend's answer carried, null
    // when it had none. It is never in `result` (the script's copy): only the validator step may read it.
    Json proof;
};

struct PlatformEvent {
    std::string name;  // one of platform_events()
    Json data;
};

// How long a request may stay unanswered before the engine answers it itself (docs/PLATFORM.md, "Deadlines"): the answer is
// the error "network" ("no answer from the <backend> backend in <N> s"), and a late answer from the backend is ignored, except a
// late SUCCESSFUL purchases.buy / purchases.restore: money was taken, so it reaches the game as a `purchase` event instead.
inline constexpr double kPlatformDefaultTimeoutSeconds = 30.0;  // every method that does not wait for the player
inline constexpr double kPlatformInteractiveTimeoutSeconds =
    300.0;  // purchases.buy / .restore, ads.showRewarded / .privacyOptions, player.signIn
// ads.consent / ads.available / ads.setUnderAge: the ads plugins wait for the consent flow (a form the player fills in) up to 120 s, for
// as long as the player is busy with it, and then up to 30 s for an ad to load; the engine's deadline must stay above that.
inline constexpr double kPlatformAdsFlowTimeoutSeconds = 600.0;
// How many purchases.buy / .restore requests the engine gave up on are remembered, to deliver a late successful answer as an event.
inline constexpr std::size_t kPlatformMaxWatchedPurchases = 64;
// Purchases that may wait for the validator at once (a count): past it a purchase is answered "pending" at once.
inline constexpr std::size_t kPlatformMaxGatedJobs = 64;
// A purchase handed to the gate is closed as pending when no verdict came within the validator's timeoutMs plus this
// many seconds (a gate whose HTTP client never calls back must not leave buy() waiting for ever).
inline constexpr double kPlatformGateGraceSeconds = 15.0;
// Proof submits that may wait for the score gate at once (a count): past it a submit is rejected "network" at once.
inline constexpr std::size_t kPlatformMaxScoreJobs = 16;
// A score handed to the gate is closed as "network" when no verdict came within this many seconds (a replay takes the
// validator up to its wall limit, 30 s by default, and a busy one answers at once: the game must not wait for ever).
inline constexpr double kPlatformScoreGateSeconds = 150.0;
// Wallet calls that may wait for the validator at once (a count): past it a call is rejected "network" at once.
inline constexpr std::size_t kPlatformMaxWalletJobs = 16;
// A wallet call is closed as "network" when no verdict came within the validator's timeoutMs plus this many seconds.
inline constexpr double kPlatformWalletGraceSeconds = 15.0;
// Ownership proofs that may wait for the validator at once (a count): past it the answer is the device's own, with a
// validatorError "busy".
inline constexpr std::size_t kPlatformMaxOwnershipJobs = 8;
// An ownership proof is closed as "timeout" when no verdict came within the validator's timeoutMs plus this many seconds.
inline constexpr double kPlatformOwnershipGraceSeconds = 15.0;
inline constexpr double kPlatformHttpGraceSeconds =
    5.0;  // http.fetch: its own `timeout` argument (default 15 s) plus this
// The most events kept for the game between two take_events() calls: past it the OLDEST are dropped (counted, one warning), the
// overlay, player and remotePlay events before any `purchase` (a purchase is money: it goes only when nothing else is left to drop).
inline constexpr std::size_t kPlatformMaxQueuedEvents = 1024;
// The most answers kept for the game between two take_answers() calls: the oldest are dropped past it (the games' promises for them stay
// pending); one request needs a pending slot, so this only happens when a game starts thousands of requests in one frame and never
// takes the answers.
inline constexpr std::size_t kPlatformMaxQueuedAnswers = 4096;

// ------------------------------------------------------------------------------------------------------- backend --

// How a backend answers. A small copyable handle, safe to keep and to use from any thread, also after the
// PlatformServices it belongs to is gone (then every call does nothing). `complete`/`fail` answer request `id`; the first
// answer counts, a second one (or one for an unknown id) is ignored.
class PlatformSink {
public:
    PlatformSink() = default;
    void complete(std::uint64_t id, Json result) const;
    void fail(std::uint64_t id, PlatformError error) const;
    // Sends an event to the game: "purchase" {status, productId, transactionId, receipt}, "overlay" {open}, "player"
    // {id, name, signedIn}, "remotePlay" {status: "connected" | "disconnected", session}. An unknown event name is logged once and dropped.
    void emit(const std::string& event, Json data) const;
    bool alive() const;  // false once the PlatformServices (or its backend) is gone

    struct State;
    PlatformSink(std::weak_ptr<State> state, std::uint64_t generation)
        : state_(std::move(state)), generation_(generation) {}

private:
    std::weak_ptr<State> state_;
    std::uint64_t generation_ = 0;
};

// Implemented by the fake, "none" and the plugin adapter of fa_runtime.
class PlatformBackend {
public:
    virtual ~PlatformBackend() = default;
    virtual std::string name() const = 0;                   // "fake", "none", or the plugin backend's name ("steam")
    virtual std::vector<std::string> services() const = 0;  // the subset of platform_services_all() it offers
    // Called when the backend is set. Backends that send events on their own keep the sink.
    virtual void attach(const PlatformSink& sink) { (void)sink; }
    // Starts one request. Answer with sink.complete / sink.fail exactly once: now (same thread) or later (any thread).
    virtual void request(std::uint64_t id, const std::string& method, const Json& args, const PlatformSink& sink) = 0;
    virtual void frame() {}  // once per engine frame, on the game thread, before scripts run
    // The engine gave up on request `id` (its deadline passed, PlatformServices::request_timeout): stop working on it if you can. Its answer, if
    // it still comes, is ignored (a successful purchases.buy / .restore becomes a `purchase` event). Called on the game thread; the
    // default does nothing. A backend that keeps per-request state must release it here.
    virtual void cancel(std::uint64_t id) { (void)id; }
};

// The backend of a game with no store: offers no service; player.signIn answers "not signed in".
std::unique_ptr<PlatformBackend> make_none_backend();

class FakeBackend;

// ------------------------------------------------------------------------------------------------- purchase gate --
// With `platform.purchases.validate` on, a store purchase reaches the game only after a validator (the developer's
// server, docs/platform/PLATFORM_VALIDATOR.md) confirmed it:
// PlatformServices holds the `purchased` answer of purchases.buy, the entries of purchases.restore and the `purchase`
// events back, hands each to the gate, and delivers it with `validated: true` and the signed `entitlement` once the
// gate says Granted. The transaction is remembered (so the game can finish it) only then. The gate lives in the runtime
// (it needs an HTTP client and the project's key); the services only know this interface.
struct PurchaseGateRequest {
    std::string store;           // the backend's name ("fake", "steam", "apple", "google"...)
    std::string productId;       // the catalog id
    std::string storeProductId;  // the store's id for it (the catalog id when the catalog has none for this store)
    std::string productType;  // "consumable" | "nonConsumable" | "subscription" ("" when the catalog lacks the product)
    std::string transactionId;
    std::string receipt;
    std::string playerId;            // the signed-in player's id, "" when unknown
    std::string integrityToken;      // platform.integrity.token's answer when the backend offers it, else ""
    std::string integrityChallenge;  // the challenge that token was made for
};

struct PurchaseGateVerdict {
    enum class Outcome {
        Granted,  // `entitlement` is the signed payload the validator answered (a JSON object)
        Pending,  // the validator could not be reached or could not decide yet: the transaction stays unfinished
        Refused   // the validator said no: `code` and `message` are its words
    };
    Outcome outcome = Outcome::Pending;
    Json entitlement;
    std::string code, message;
};

class PurchaseGate {
public:
    virtual ~PurchaseGate() = default;
    // A fresh challenge for platform.integrity.token (16 to 500 URL-safe Base64 characters); "" = do not ask for a
    // token.
    virtual std::string make_challenge() { return {}; }
    // Verifies one purchase. `done` is called exactly once, on any thread, also inside check(); never block the caller.
    virtual void check(PurchaseGateRequest request, std::function<void(PurchaseGateVerdict)> done) = 0;
};

// ------------------------------------------------------------------------------------------------- score gate --
// A leaderboards.submit with a proof ({proof: "replay"} or {proof: "limits"}, docs/platform/PLATFORM_VALIDATOR.md,
// "Scores") does not go to the store from the game: PlatformServices holds it, hands it to the score gate (the
// runtime's client of the validator's POST /v1/score, which adds the build identity and the run's input recording) and
// acts on the verdict:
//   Accepted + forwarded   the validator put the score on the store's board itself: the game's answer says so and nothing is sent
//                          to the store from here;
//   Accepted               the game submits the score to the store as it always did (the same request, after the signed accept);
//   Refused                the validator said no: the submit rejects with its words, nothing reaches the store;
//   Pending                the validator could not be reached or was busy ("try later"): the submit rejects with code "network".
// With no gate set the proof submit rejects with "unavailable" (it fails closed: an unproved score never passes for a
// proved one).
struct ScoreGateRequest {
    std::string store;         // the backend's name ("fake", "steam", ...)
    std::string boardId;       // the catalog id
    std::string storeBoardId;  // the store's id for it (the catalog id when the catalog has none for this store)
    long long score = 0;
    std::string proof;  // "replay" | "limits"
    std::string level;  // "" = none
    std::optional<long long> timeMs;
    std::string order, period, periodKey;
    std::string playerId;  // the signed-in player's id, "" when unknown
    // Steam: the session ticket (platform.integrity.token) and the challenge it was made for, "" when the game sent none; the
    // validator asks Steam who the player is from them and ignores `playerId`.
    std::string ticket, identity;
    std::uint64_t frame = 0;  // the engine frame the game called submit in (the replay runs up to it)
};

struct ScoreGateVerdict {
    enum class Outcome { Accepted, Pending, Refused };
    Outcome outcome = Outcome::Pending;
    bool forwarded = false;  // Accepted: the validator submitted it to the store already
    bool verified = true;    // false: nobody checked it (a headless run's local gate)
    Json info;               // Accepted: the signed payload's useful fields (best, rank...), an object or null
    std::string code, message;
};

class ScoreGate {
public:
    virtual ~ScoreGate() = default;
    // Judges one score. `done` is called exactly once, on any thread, also inside submit(); never block the caller.
    virtual void submit(ScoreGateRequest request, std::function<void(ScoreGateVerdict)> done) = 0;
};

// ------------------------------------------------------------------------------------------------- wallet gate --
// platform.wallet.balance and platform.wallet.spend (docs/platform/PLATFORM_VALIDATOR.md, "Currency kept on the
// server") are not store services: the balance lives on the developer's validator.
// PlatformServices hands each call to the wallet gate (the runtime's client of POST /v1/wallet/balance and
// /v1/wallet/spend) and answers the game with its verdict. With no gate set the calls reject "unavailable".
struct WalletGateRequest {
    std::string method;    // "balance" | "spend"
    std::string currency;  // spend
    long long amount = 0;  // spend
    std::string key;       // spend: the idempotency key
    std::string reason;    // spend: free text for the journal, may be ""
    std::string
        playerId;  // the signed-in player's id, "" when unknown (what an unverified wallet keeps the balance under)
    std::string ticket;  // the store's proof of who the player is (a Steam session ticket), "" when the game sent none
    std::string identity;  // the challenge the ticket was made for
};

struct WalletGateVerdict {
    bool ok = false;
    Json result;  // ok: the signed payload's fields the game reads (balances, balance, duplicate...)
    std::string code, message, hint;  // not ok: the validator's words; code "network" when it could not be reached
};

class WalletGate {
public:
    virtual ~WalletGate() = default;
    // `done` is called exactly once, on any thread, also inside call(); never block the caller.
    virtual void call(WalletGateRequest request, std::function<void(WalletGateVerdict)> done) = 0;
};

// ------------------------------------------------------------------------------------------------- ownership gate --
// platform.ownership() (docs/platform/PLATFORM_API.md, "Ownership"). With a gate set (the game has a validator) the services
// ask the backend for ownership.get with a fresh `nonce` (32 CSPRNG bytes as unpadded base64url) that a backend able to make a
// proof binds into it. An answer that carries a proof is held and handed to the gate (the runtime's client of POST /v1/ownership),
// and the game gets the validator's signed verdict with verified true; any failure leaves the device's own answer with verified
// false and a validatorError. An answer without a proof is the game's answer as it is (verified false). The token never reaches
// a script or a log.
struct OwnershipGateRequest {
    std::string nonce;      // the one the backend bound into the proof; the validator must echo it
    std::string proofKind;  // "playIntegrity" | "appTransaction" | "steamTicket"
    std::string token;      // the proof: a credential until it expires, never logged
    std::string source;     // the backend that made it
};

struct OwnershipGateVerdict {
    bool ok = false;
    // ok: the signed payload's {owned, ownershipKind, dlc} (the services normalise it like a backend's answer).
    Json result;
    std::string code, message,
        hint;  // not ok: why the verdict could not be had ("network", "bad_answer", "stale_answer", ...)
};

class OwnershipGate {
public:
    virtual ~OwnershipGate() = default;
    // `done` is called exactly once, on any thread, also inside check(); never block the caller.
    virtual void check(OwnershipGateRequest request, std::function<void(OwnershipGateVerdict)> done) = 0;
};

class PlatformServices {
public:
    PlatformServices();
    ~PlatformServices();
    PlatformServices(const PlatformServices&) = delete;
    PlatformServices& operator=(const PlatformServices&) = delete;

    void set_catalog(PlatformCatalog catalog);
    // How a locale key of the catalog becomes text in the current language (nullopt: no table has it). Without one, or for
    // a key it does not know, the plain text of the entry is used, else the key itself.
    using Translator = std::function<std::optional<std::string>(const std::string& key)>;
    void set_translator(Translator translator);
    // Where "today" comes from, for leaderboards with a period (the engine passes game.today(): the simulation's date, never
    // the wall clock). Without one the date is kDefaultDate.
    using DateSource = std::function<CalendarDate()>;
    void set_date_source(DateSource source);
    // True in a shipped game (platform.release in scripts), false in development runs, tests and the MCP server: a game
    // uses it to switch off what is only for development, such as a test-ad stub.
    void set_release(bool release);
    bool release() const;
    const PlatformCatalog& catalog() const;
    // Replaces the backend (the default is "none"): requests still pending on the old one (and on the ads backend) are dropped. `why` says in a
    // sentence why this backend runs (the `platform.*` commands quote it when they refuse to act on a real store).
    void set_backend(std::unique_ptr<PlatformBackend> backend, std::string why = {});
    PlatformBackend& backend() const;
    const std::string& backend_why() const { return why_; }
    // A second backend that serves only the "ads" requests (an ads plugin such as admob next to the store's plugin): `ads.*`
    // goes to it, everything else to the store backend. Kept when set_backend replaces the store backend. nullptr removes it.
    // Without one the store backend serves ads, if it offers them (the fake does).
    void set_ads_backend(std::unique_ptr<PlatformBackend> backend, std::string why = {});
    PlatformBackend* ads_backend() const;  // nullptr when there is none
    // Why ads.* goes where it goes, in a sentence (platform.state's adsWhy).
    std::string ads_why() const;
    // The hosts http.fetch may call (factoria.json "network"): a request to any other host, or to a plain http:// address that is not
    // loopback, is a mistake (an Error from start()) before anything is sent.
    void set_network(NetworkPolicy network);
    const NetworkPolicy& network() const;
    // A third backend that serves only the "http" request (http.fetch): the engine's HTTP client in windowed runs and shipped games.
    // `http.fetch` goes to it whenever one is set, so a client that cannot run on this computer (Linux without libcurl) answers
    // "unavailable" instead of falling back to the fake. Without one, the store backend serves it if it offers "http" (the fake does:
    // it answers what game.platform.respond scripted and never touches the network). Kept when set_backend replaces the store backend.
    // `why` is the sentence quoted when the client is unavailable. nullptr removes it. "http" is not one of platform_services_all(): a
    // plugin cannot offer it.
    void set_http_backend(std::unique_ptr<PlatformBackend> backend, std::string why = {});
    PlatformBackend* http_backend() const;  // nullptr when there is none
    // Recording for replays (editor play sessions): while on, every answered http.fetch is kept, in the order the requests were made,
    // with the frame of the request, until take_http_log(). An answer that comes later than the ones requested after it waits for its
    // turn there, so a replay that plays them back in this order matches each answer to its request. `frame` is read when the request
    // starts: pass the engine's frame counter (null = frame 0).
    void set_frame_clock(const std::uint64_t* frame);
    void log_http(bool on);
    std::vector<HttpLogEntry> take_http_log();
    const std::string& http_why() const { return httpWhy_; }  // platform.state's httpWhy
    // Re-reads the backend's name and services (the fake changes them with set_none and reset).
    void refresh_backend();
    FakeBackend* fake() const;  // the backend when it is the fake, else nullptr
    bool has_service(const std::string& service) const;

    struct StartInfo {
        std::uint64_t id = 0;
        // Set when the request is already answered: the backend answered inside request(), or the engine did (a service
        // the backend does not offer). It is not queued for take_answers.
        std::optional<PlatformAnswer> answer;
    };
    // Checks the request and hands it to the backend. A programmer's mistake (unknown method, an id that is not in the
    // catalog, a wrong argument) is an Error with a hint and a "did you mean": nothing reached the backend. Runtime
    // failures come back as answers. Game thread only.
    Result<StartInfo> start(const std::string& method, const Json& args);

    // Once per engine frame, before scripts: backend->frame() (the fake releases delayed answers there), then every request past its
    // deadline is answered with the error "network" (request_timeout) and its backend is told through cancel(). The deadline is IO, not
    // simulation: it reads a monotonic clock (set_clock), and a request served by the fake backend has none (its answers are scripted).
    void frame();
    // Seconds `method` may stay unanswered: kPlatformDefaultTimeoutSeconds, kPlatformInteractiveTimeoutSeconds for the methods that wait for
    // the player, or what set_request_timeout gave. http.fetch adds kPlatformHttpGraceSeconds to the request's own `timeout`
    // (pass it as `args`; default 15 s).
    double request_timeout(const std::string& method, const Json& args = Json::object()) const;
    // Overrides the deadline of one method (for http.fetch: the grace added to the request's `timeout`). seconds <= 0 removes the override.
    void set_request_timeout(const std::string& method, double seconds);
    // The monotonic clock the deadlines read, in seconds (any origin). Default: std::chrono::steady_clock. Tests pass their own.
    using Clock = std::function<double()>;
    void set_clock(Clock clock);
    // Events dropped because the queue was full (kPlatformMaxQueuedEvents) and answers dropped for the same reason, since the last reset_session().
    std::uint64_t dropped_events() const;
    std::uint64_t dropped_answers() const;
    // Requests the engine gave up on since the last reset_session().
    std::uint64_t timed_out() const;
    // Answers and events that arrived since the last call, in the order they came (the script layer settles promises and
    // calls listeners at the start of a frame).
    std::vector<PlatformAnswer> take_answers();
    std::vector<PlatformEvent> take_events();

    // Lobbies (net.lobby, docs/MULTIPLAYER.md) go to the backend as messages: the request "lobby.send" {message}, of a
    // backend that offers the service "lobbies", and what comes back as the event "lobby" (fa/services/lobby.h says what
    // the messages are). Neither reaches take_answers or take_events: the engine's lobby client reads them.
    Result<void> lobby_send(const Json& message);
    std::vector<Json> take_lobby_messages();

    // {backend, adsBackend, release, services, audience, underAge, player: {id, name, signedIn}, pending, droppedEvents, timedOut} (adsBackend: the
    // backend that answers ads.*, "none" when no backend offers ads; audience: the catalog's platform.ads.audience; underAge:
    // what platform.ads.setUnderAge said, true for a children's game, null before any answer; player: what the last signIn
    // answer or `player` event said; signedIn false before any).
    Json info() const;
    Json player() const;
    std::size_t pending() const;
    // Forgets requests, answers, events and transactions, and resets the fake (a new test file starts like this).
    void reset_session();
    // The gate that checks store purchases when the catalog's `validatePurchases` is on. With it on and no gate set,
    // every purchase stays "pending" with the reason (it fails closed: nothing is granted without a check).
    void set_purchase_gate(std::shared_ptr<PurchaseGate> gate);
    // Purchases handed to the gate whose verdict has not come yet (they count in pending() too).
    std::size_t gated() const;
    // The gate that judges leaderboards.submit calls with a proof (see ScoreGate). Without one they reject
    // "unavailable".
    void set_score_gate(std::shared_ptr<ScoreGate> gate);
    // The gate that answers platform.wallet.* (see WalletGate). Without one they reject "unavailable";
    // platform.has("wallet") is true while one is set.
    void set_wallet_gate(std::shared_ptr<WalletGate> gate);
    // The gate that judges the proof of an ownership.get answer (see OwnershipGate). Without one (no validator) the
    // backend gets no nonce and the answer is the device's own, verified false.
    void set_ownership_gate(std::shared_ptr<OwnershipGate> gate);
    // Proof submits that wait for the gate or for the store after an accept (they count in pending() too).
    std::size_t scoring() const;
    // Forgets the answer of ads.setUnderAge (platform.reset does, so tests that share a session can ask again).
    void forget_under_age();
    // The sink the backend got in attach(): for code that sends events on a backend's behalf.
    PlatformSink sink() const;

private:
    void pump_gate();  // frame(): hands held purchases to the gate (game thread)
    void
    pump_scores();  // frame(): hands held proof submits to the score gate, and sends the accepted ones to the store
    void pump_wallet();     // frame(): hands wallet calls to the wallet gate
    void pump_ownership();  // frame(): hands ownership proofs to the ownership gate
    std::shared_ptr<PlatformSink::State> state_;
    std::unique_ptr<PlatformBackend> backend_;
    std::string why_;
    std::unique_ptr<PlatformBackend> adsBackend_;
    std::string adsWhy_;
    std::unique_ptr<PlatformBackend> httpBackend_;
    std::string httpWhy_;
};

}  // namespace fa
