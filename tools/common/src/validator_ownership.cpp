// POST /v1/ownership: the validator judges a store's proof that this is the real app on a real device and that the player has it
// (docs/platform/PLATFORM_VALIDATOR.md, "Ownership proofs"). The judges are in validator_integrity.h.
#include <string>

#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/tooling/validator_integrity.h"
#include "fa/tooling/validator_journal.h"
#include "fa/tooling/validator_routes.h"

namespace fa {

namespace {

constexpr std::size_t kMaxKindBytes = 32;
constexpr std::size_t kMaxTokenBytes = 16 * 1024;

struct BadProof {
    std::string pointer, message;
};

// A string member of `object` (at `pointer`): missing or not a string or empty or longer than `most` is an error.
std::string required_text(const Json& object, const char* key, const std::string& pointer, std::size_t most) {
    const std::string at = pointer + "/" + key;
    const auto it = object.find(key);
    if (it == object.end() || it->is_null()) throw BadProof{at, "the field is missing"};
    if (!it->is_string()) throw BadProof{at, "must be a string"};
    const std::string& s = it->get_ref<const std::string&>();
    if (s.empty()) throw BadProof{at, "must not be empty"};
    if (s.size() > most)
        throw BadProof{at,
                       "is " + std::to_string(s.size()) + " bytes; at most " + std::to_string(most) + " are accepted"};
    return s;
}

ValidatorResponse ownership(const ValidatorRequest& req, ValidatorContext& ctx) {
    std::string kind, token;
    try {
        const auto it = req.body.find("proof");
        if (it == req.body.end() || it->is_null()) throw BadProof{"/proof", "the field is missing"};
        if (!it->is_object()) throw BadProof{"/proof", "must be an object {kind, token}"};
        kind = required_text(*it, "kind", "/proof", kMaxKindBytes);
        token = required_text(*it, "token", "/proof", kMaxTokenBytes);
    } catch (const BadProof& b) {
        return ctx.error(
            req, 400, "bad_request", "The ownership request's " + b.pointer + " " + b.message + ".",
            "POST /v1/ownership takes {v, gameId, nonce, proof: {kind, token}} (docs/platform/PLATFORM_VALIDATOR.md, "
            "\"Ownership proofs\").");
    }
    const ValidatorJudges& judges = ctx.checkers->judges();
    if (!judges.known(kind)) {
        const std::vector<std::string> names = judges.names();
        return ctx.error(req, 400, "unknown_proof_kind",
                         "The proof kind \"" + kind + "\" is not one this validator knows.",
                         did_you_mean(kind, names) + " Proof kinds: " + join(names, ", ") + ".");
    }
    const IntegrityJudge* judge = judges.find(kind);
    if (!judge)
        return ctx.error(req, 403, "proof_kind_not_configured",
                         "This validator has no \"" + kind +
                             "\" judge in the \"integrity\" section of its validator.json.",
                         "Add \"integrity\": {\"" + kind + "\": {...}} (docs/platform/PLATFORM_VALIDATOR_STORES.md).");

    // One proof, one use: a token that was accepted before (less than maxAgeSeconds ago) is refused, which also keeps a loop that
    // replays one token from filling ownership.jsonl. The claim is committed below, once the answer is made, so a request that
    // failed on the validator's side (the journal could not be written, or the store could not be asked) can be asked again with
    // the same token. That holds for what is undone: the App Attest judge stores its counter as soon as the assertion verifies, so
    // after a `journal_unavailable` the same appAttest token is an `assertion_replay`: the game makes a new one. The memory of
    // used tokens is per process.
    // A judge whose token is the same every time (appTransaction) is answered every time, but a token seen less than
    // maxAgeSeconds ago is not journaled again: replayed at the rate limit it would fill ownership.jsonl.
    const std::int64_t nowMs = ctx.nowMs();
    const std::string tokenHash = sha256_hex(token);
    ProofClaim claim = judges.claim_proof(tokenHash, nowMs);
    const bool repeat = !claim.held();
    if (repeat && judge->single_use()) {
        const CheckRefusal r = proof_reused_refusal();
        return ctx.error(req, r.httpStatus, r.code, r.message, r.hint, r.retryable);
    }
    IntegrityRequest request;
    request.token = token;
    request.expectedNonce = req.nonce;
    request.nowMs = nowMs;
    const IntegrityOutcome outcome = judge->judge(request);
    if (!outcome.ok())
        return ctx.error(req, outcome.refusal.httpStatus, outcome.refusal.code, outcome.refusal.message,
                         outcome.refusal.hint, outcome.refusal.retryable);
    const IntegrityVerdict& v = *outcome.verdict;

    // The journal line keeps who asked and what was found, never the proof itself (a token is a credential until it expires).
    if (!repeat) {
        Json line = Json::object();
        line["at"] = request.nowMs;
        line["gameId"] = ctx.signer->game_id();
        line["nonce"] = req.nonce;
        line["proofKind"] = kind;
        line["tokenHash"] = tokenHash;
        line["owned"] = v.owned;
        line["ownershipKind"] = v.ownershipKind;
        if (!v.dlc.empty()) line["dlc"] = v.dlc;
        line["verdict"] = v.to_json();
        if (auto r = ctx.journal->record_proof(line); !r.ok())
            return ctx.error(req, 503, "journal_unavailable",
                             "The validator could not record the verdict: " + r.error().message,
                             "Nothing was answered; ask again. " + r.error().hint, true);
        if (!judge->single_use()) claim.commit();  // journaled: the same token is answered but not journaled again
    }

    if (!v.valid)
        return ctx.error(
            req, 403, "proof_refused",
            "The \"" + kind + "\" proof is not valid for this app and this request (" + v.problem + ").",
            "The proof must be made for this app's package and for the nonce of this request, and be fresh: "
            "the game's platform.ownership() does it; the verdict is in the validator's ownership.jsonl.");
    claim.commit();
    Json fields = Json::object();
    fields["time"] = request.nowMs;
    fields["owned"] = v.owned;
    fields["ownershipKind"] = v.ownershipKind;
    fields["proofKind"] = kind;
    fields["dlc"] = v.dlc;
    fields["verdict"] = v.to_json();
    return ctx.ok(req, "ownership", std::move(fields));
}

}  // namespace

void register_ownership_route(ValidatorRoutes& routes) {
    routes.add({"POST", "/v1/ownership", ownership,
                "judges a store's proof that the player has the app and answers the signed verdict"});
}

}  // namespace fa
