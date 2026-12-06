// The integrity judges of the validator: what a store's proof of "this is the real app on a real device, and the player
// has it" is judged by (docs/platform/PLATFORM_VALIDATOR.md, "Ownership proofs"). One registry (kind -> judge), shared by
// POST /v1/ownership (the proof of platform.ownership()) and by POST /v1/purchase (the `integrityToken` of the game's
// platform.integrity.token). A judge is configured by its key in the "integrity" section of validator.json; a store adds one
// with a file that has an IntegrityJudge subclass and a `register_x_judge(ValidatorJudges&)` function, and one line in
// validator_builtin.cpp (Play Integrity: validator_play_integrity.cpp; the Apple kinds are registered as "not supported by this
// validator build" until their judges exist, and a real judge registered under the same kind replaces the stub).
//
// judge() may take a while (a call to the store's server): it runs on one of the server's worker threads and several run at the
// same time, so a judge keeps no unsynchronised state.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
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
};

class IntegrityJudge {
public:
    virtual ~IntegrityJudge() = default;
    // The name of the proof kind and of the key in the "integrity" section: "playIntegrity".
    virtual std::string kind() const = 0;
    // The store whose purchases this judge's token belongs to ("google"): the purchase route judges an `integrityToken` with the
    // judge of its store. "": the judge is only for POST /v1/ownership.
    virtual std::string store() const { return {}; }
    // False for a kind this build knows by name but cannot judge yet: the ownership route answers 501 for it.
    virtual bool supported() const { return true; }
    // Reads the judge's section of validator.json; every error says the pointer, what is wrong and how to fix it.
    virtual Result<void> configure(const Json& section, const std::string& pointer,
                                   const IntegrityConfigContext& context) = 0;
    // One line for the log: what this judge checks.
    virtual std::string describe() const = 0;
    virtual IntegrityOutcome judge(const IntegrityRequest& request) const = 0;
};

using IntegrityJudgeFactory = std::function<std::unique_ptr<IntegrityJudge>()>;

class ValidatorJudges {
public:
    void add_factory(const std::string& kind,
                     IntegrityJudgeFactory factory);  // a second one for a kind replaces the first
    std::vector<std::string> names() const;           // the kinds that exist, sorted
    bool known(const std::string& kind) const;
    std::unique_ptr<IntegrityJudge> create(const std::string& kind) const;  // null: unknown

    void install(std::unique_ptr<IntegrityJudge> judge);
    const IntegrityJudge* find(const std::string& kind) const;             // null: not configured
    const IntegrityJudge* find_for_store(const std::string& store) const;  // null: no configured judge for that store
    std::vector<std::string> installed() const;                            // sorted

    const IntegritySettings& settings() const { return settings_; }
    void set_settings(IntegritySettings settings) { settings_ = settings; }

private:
    std::map<std::string, IntegrityJudgeFactory> factories_;
    std::map<std::string, std::unique_ptr<IntegrityJudge>> installed_;
    IntegritySettings settings_;
};

// Reads the "integrity" section of validator.json into `checkers.judges()`: `require`, `maxAgeSeconds` and one key per judge
// kind. `source` names the file in errors; `googleSection` is the "google" section (null when there is none).
Result<void> read_integrity_section(const Json& section, const std::string& source, ValidatorCheckers& checkers,
                                    const Json& googleSection);

// The judges of this build (validator_builtin.cpp calls these).
void register_play_integrity_judge(ValidatorJudges& judges);      // validator_play_integrity.cpp
void register_unsupported_proof_judges(ValidatorJudges& judges);  // the Apple kinds, until PV2b

// What judging a purchase's `integrityToken` came to: `record` is what goes in the journal and the answer (null: nothing was
// judged: the store has no judge, or there was no token and nothing requires one), `refusal` the answer to give instead of
// the grant.
struct PurchaseIntegrity {
    Json record;
    std::optional<CheckRefusal> refusal;
};
// Judges `token` with the judge of `store` (the nonce it must be bound to is the game's `challenge`). The verdict is only a
// record unless the "integrity" section says `require`: then a missing token, a verdict that is not ok and a store that
// cannot be asked refuse the purchase.
PurchaseIntegrity judge_purchase_integrity(const ValidatorJudges& judges, const std::string& store,
                                           const std::string& token, const std::string& challenge, std::int64_t nowMs);

// The signed `integrity` of a purchase answer for a record kept in the journal: what the journal keeps in memory is the summary
// (kind, judged, ok, problem).
Json integrity_summary(const Json& record);

}  // namespace fa
