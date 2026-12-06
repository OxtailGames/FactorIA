// The integrity judges of the validator: what a store's proof of "this is the real app on a real device, and the player
// has it" is judged by (docs/platform/PLATFORM_VALIDATOR.md, "Ownership proofs"). One registry (kind -> judge), shared by
// POST /v1/ownership (the proof of platform.ownership()) and by POST /v1/purchase (the `integrityToken` of the game's
// platform.integrity.token). A judge is configured by its key in the "integrity" section of validator.json; a store adds one
// with a file that has an IntegrityJudge subclass and a `register_x_judge(ValidatorJudges&)` function, and one line in
// validator_builtin.cpp (Play Integrity: validator_play_integrity.cpp; the Apple kinds: validator_apple_judges.cpp).
//
// judge() may take a while (a call to the store's server): it runs on one of the server's worker threads and several run at the
// same time, so a judge keeps no unsynchronised state.
#pragma once

#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/validator_checker.h"

namespace fa {

// The settings every judge shares: the "integrity" section's own keys.
struct IntegritySettings {
    // "require": a purchase of a store that has a judge is refused when its token is missing or judged badly. false: the
    // verdict is recorded and answered, nothing is refused for it.
    bool require = false;
    // "maxAgeSeconds": how old a token may be when it is judged (and how far in the future).
    std::int64_t maxAgeMs = 300 * 1000;
};

// What a judge is asked about one proof.
struct IntegrityRequest {
    std::string token;
    // The nonce the token must be bound to: the ownership request's nonce, or the purchase's `integrityChallenge`. Empty: the
    // caller has none, and a judge that checks the nonce says "nonce_missing".
    std::string expectedNonce;
    std::int64_t nowMs = 0;
};

// What a judge found. `fields` is the store-specific part (journaled and signed); the rest is what the routes switch on.
struct IntegrityVerdict {
    std::string kind;      // the judge's kind ("playIntegrity")
    bool valid = false;    // the token is a proof for THIS app and THIS request: decoded, right package, nonce, fresh
    bool trusted = false;  // valid, and the store recognises the app and the device
    bool owned = false;    // trusted, and the store says the player has the app (Play: appLicensingVerdict LICENSED)
    std::string
        ownershipKind;  // owned: "purchased"; otherwise "unknown" (a store that can tell "familyShared" or "free" says so)
    // The first check that failed among package_mismatch, nonce_missing, nonce_mismatch, stale_token (not valid),
    // app_not_recognized, device_not_trusted (not trusted); "" when the token is valid and trusted.
    std::string problem;
    // Extra content the player has, [{id, owned}] (steamTicket: the DLC the judge was asked to look up); answered as the `dlc` of
    // POST /v1/ownership. Empty for the judges that cannot tell.
    Json dlc = Json::array();
    Json fields = Json::object();

    bool ok() const { return valid && trusted; }
    // `fields` plus kind, valid, trusted, ok and problem: what the journal keeps and the answers carry under "verdict".
    Json to_json() const;
};

// Either the verdict, or the refusal that says why there is none (the store could not be asked: retryable; the token cannot
// be read by the store at all: not retryable).
struct IntegrityOutcome {
    std::optional<IntegrityVerdict> verdict;
    CheckRefusal refusal;
    bool ok() const { return verdict.has_value(); }
    static IntegrityOutcome judged(IntegrityVerdict v);
    static IntegrityOutcome refused(CheckRefusal r);
};

// What configure() gets besides the judge's own section.
struct IntegrityConfigContext {
    IntegritySettings common;
    StoreEnvLookup env;  // where a secret is read from (the server's environment; tests set their own)
    // The "google" section of validator.json (null: none): the defaults of the Play Integrity judge's packageName and
    // serviceAccountEnv, so one service account and one package are written once.
    Json googleSection;
    // The "apple" section of validator.json (null: none): the appTransaction judge takes its bundleId and allowSandbox from it, so
    // the bundle id is written once.
    Json appleSection;
    // The store checkers, already configured (read_integrity_section runs after every store section): a judge that asks a store
    // through its checker (steamTicket) keeps this pointer; the judges live inside the checkers, so it outlives them.
    const ValidatorCheckers* checkers = nullptr;
};

// What start() gets: the server's data folder, once the judge's configuration is read and the folder exists.
struct IntegrityStartContext {
    std::string dataDir;                           // UTF-8
    std::vector<std::string>* warnings = nullptr;  // one sentence per thing the operator should look at (may be null)
};

class IntegrityJudge {
public:
    virtual ~IntegrityJudge() = default;
    // The name of the proof kind and of the key in the "integrity" section: "playIntegrity".
    virtual std::string kind() const = 0;
    // The store whose purchases this judge's token belongs to ("google"): the purchase route judges an `integrityToken` with the
    // judge of its store. "": the judge is only for POST /v1/ownership.
    virtual std::string store() const { return {}; }
    // True (the default): a token that was judged valid is accepted ONCE (the same token a second time is `proof_reused`), because
    // it was made for one request. False for a proof that is the same every time it is asked for (an AppTransaction: the App
    // Store signs it once per install): it is answered every time, but POST /v1/ownership journals a token it saw less than
    // maxAgeSeconds ago (in this process) only once, so a replayed token does not fill ownership.jsonl.
    virtual bool single_use() const { return true; }
    // Reads the judge's section of validator.json; every error says the pointer, what is wrong and how to fix it.
    virtual Result<void> configure(const Json& section, const std::string& pointer,
                                   const IntegrityConfigContext& context) = 0;
    // One line for the log: what this judge checks.
    virtual std::string describe() const = 0;
    // Called once, after configure() and before the first judge(), by ValidatorApp::create: a judge that keeps state on disk
    // opens it here. An Error stops the server. The default has nothing to open.
    virtual Result<void> start(const IntegrityStartContext& context) {
        (void)context;
        return {};
    }
    virtual IntegrityOutcome judge(const IntegrityRequest& request) const = 0;
};

using IntegrityJudgeFactory = std::function<std::unique_ptr<IntegrityJudge>()>;

// A token's single use: claimed before it is judged, committed once the answer that accepted it is made, released (by the
// destructor) when it was not. Move-only.
class ValidatorJudges;
class ProofClaim {
public:
    ProofClaim() = default;
    ProofClaim(ProofClaim&& other) noexcept;
    ProofClaim& operator=(ProofClaim&& other) noexcept;
    ProofClaim(const ProofClaim&) = delete;
    ProofClaim& operator=(const ProofClaim&) = delete;
    ~ProofClaim();
    bool held() const { return owner_ != nullptr; }
    // The token was accepted: it stays refused for the token's maximum age (IntegritySettings::maxAgeMs).
    void commit();

private:
    friend class ValidatorJudges;
    ProofClaim(const ValidatorJudges* owner, std::string hash) : owner_(owner), hash_(std::move(hash)) {}
    void release();
    const ValidatorJudges* owner_ = nullptr;
    std::string hash_;
};

class ValidatorJudges {
public:
    // The tokens of this many accepted proofs are remembered (the oldest forgotten first): a safety net, far above what the rate
    // limit lets through in `maxAgeSeconds`.
    static constexpr std::size_t kMaxRememberedProofs = 200000;

    void add_factory(const std::string& kind,
                     IntegrityJudgeFactory factory);  // a second one for a kind replaces the first
    std::vector<std::string> names() const;           // the kinds that exist, sorted
    bool known(const std::string& kind) const;
    std::unique_ptr<IntegrityJudge> create(const std::string& kind) const;  // null: unknown

    void install(std::unique_ptr<IntegrityJudge> judge);
    const IntegrityJudge* find(const std::string& kind) const;             // null: not configured
    const IntegrityJudge* find_for_store(const std::string& store) const;  // null: no configured judge for that store
    std::vector<std::string> installed() const;                            // sorted

    // Starts every installed judge (IntegrityJudge::start); the first Error is returned.
    Result<void> start(const IntegrityStartContext& context);

    const IntegritySettings& settings() const { return settings_; }
    void set_settings(IntegritySettings settings) { settings_ = settings; }

    // One use per proof: the claim on the SHA-256 (hex) of `token` at `nowMs`, or an empty claim (held() false) when that token was
    // accepted less than maxAgeSeconds ago or another request is judging it right now. Thread-safe.
    ProofClaim claim_proof(const std::string& tokenHash, std::int64_t nowMs) const;

    // A store that could not be asked (a retryable `store_unavailable`) is not asked again for this long by the purchases that do
    // not require a verdict: a purchase would otherwise wait for the store's time-out every time while it is down.
    static constexpr std::int64_t kUnavailableMemoryMs = 5000;
    void note_unavailable(const std::string& kind, std::int64_t nowMs) const;
    bool recently_unavailable(const std::string& kind, std::int64_t nowMs) const;

private:
    friend class ProofClaim;
    struct ProofUse {
        std::int64_t untilMs = 0;
        std::uint64_t sequence = 0;
        bool committed = false;
    };
    void commit_proof(const std::string& hash) const;
    void release_proof(const std::string& hash) const;
    mutable std::mutex proofMutex_;
    mutable std::unordered_map<std::string, ProofUse> proofs_;
    mutable std::deque<std::pair<std::string, std::uint64_t>> proofOrder_;  // committed ones, oldest first
    mutable std::uint64_t proofSequence_ = 0;
    mutable std::map<std::string, std::int64_t> unavailableUntilMs_;  // by judge kind, under proofMutex_
    mutable std::int64_t proofClockMs_ = 0;  // the `nowMs` of the last claim: commit() stamps the expiry with it
    std::map<std::string, IntegrityJudgeFactory> factories_;
    std::map<std::string, std::unique_ptr<IntegrityJudge>> installed_;
    IntegritySettings settings_;
};

// Reads the "integrity" section of validator.json into `checkers.judges()`: `require`, `maxAgeSeconds` and one key per judge
// kind. `source` names the file in errors; `googleSection` and `appleSection` are the "google" and "apple" sections (null when
// there is none). `require: true` with no judge of a store installed is an error (nothing could ever satisfy it).
Result<void> read_integrity_section(const Json& section, const std::string& source, ValidatorCheckers& checkers,
                                    const Json& googleSection, const Json& appleSection = Json());

// The judges of this build (validator_builtin.cpp calls these).
void register_play_integrity_judge(ValidatorJudges& judges);  // validator_play_integrity.cpp
void register_apple_judges(ValidatorJudges& judges);          // validator_apple_judges.cpp: appTransaction, appAttest
void register_steam_ticket_judge(ValidatorJudges& judges);    // validator_steam_ownership.cpp

// The refusal of a token that was accepted before (`proof_reused`, 403): one proof, one use.
CheckRefusal proof_reused_refusal();

// What judging a purchase's `integrityToken` came to: `record` is what goes in the journal and the answer (null: nothing was
// judged: the store has no judge, or there was no token and nothing requires one), `refusal` the answer to give instead of
// the grant.
struct PurchaseIntegrity {
    Json record;
    std::optional<CheckRefusal> refusal;
    // Held while the token is judged valid: the route commits it once the purchase was answered, so a purchase that failed (the
    // journal could not be written) can be asked again with the same token.
    ProofClaim claim;
};
// Judges `token` with the judge of `store` (the nonce it must be bound to is the game's `challenge`). The verdict is only a
// record unless the "integrity" section says `require`: then a missing token, a verdict that is not ok and a store that
// cannot be asked refuse the purchase.
// `singleUse` false (a transaction that was granted before is asked again) judges the token without claiming it.
PurchaseIntegrity judge_purchase_integrity(const ValidatorJudges& judges, const std::string& store,
                                           const std::string& token, const std::string& challenge, std::int64_t nowMs,
                                           bool singleUse = true);

// The signed `integrity` of a purchase answer for a record kept in the journal: what the journal keeps in memory is the summary
// (kind, judged, ok, problem).
Json integrity_summary(const Json& record);

}  // namespace fa
