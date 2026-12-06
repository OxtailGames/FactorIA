// The registry of integrity judges, the "integrity" section of validator.json and the judging of a purchase's integrity token
// (fa/tooling/validator_integrity.h).
#include "fa/tooling/validator_integrity.h"

#include <algorithm>

#include "fa/core/hash.h"
#include "fa/core/strings.h"

namespace fa {

Json IntegrityVerdict::to_json() const {
    Json j = fields.is_object() ? fields : Json::object();
    j["kind"] = kind;
    j["valid"] = valid;
    j["trusted"] = trusted;
    j["ok"] = ok();
    if (!problem.empty()) j["problem"] = problem;
    return j;
}

IntegrityOutcome IntegrityOutcome::judged(IntegrityVerdict v) {
    IntegrityOutcome o;
    o.verdict = std::move(v);
    return o;
}

IntegrityOutcome IntegrityOutcome::refused(CheckRefusal r) {
    IntegrityOutcome o;
    o.refusal = std::move(r);
    return o;
}

// ---- the registry ----

void ValidatorJudges::add_factory(const std::string& kind, IntegrityJudgeFactory factory) {
    factories_[kind] = std::move(factory);
}

std::vector<std::string> ValidatorJudges::names() const {
    std::vector<std::string> out;
    for (const auto& [name, f] : factories_) out.push_back(name);
    return out;
}

bool ValidatorJudges::known(const std::string& kind) const { return factories_.count(kind) != 0; }

std::unique_ptr<IntegrityJudge> ValidatorJudges::create(const std::string& kind) const {
    const auto it = factories_.find(kind);
    return it == factories_.end() ? nullptr : it->second();
}

void ValidatorJudges::install(std::unique_ptr<IntegrityJudge> judge) {
    const std::string kind = judge->kind();
    installed_[kind] = std::move(judge);
}

const IntegrityJudge* ValidatorJudges::find(const std::string& kind) const {
    const auto it = installed_.find(kind);
    return it == installed_.end() ? nullptr : it->second.get();
}

const IntegrityJudge* ValidatorJudges::find_for_store(const std::string& store) const {
    for (const auto& [kind, judge] : installed_)
        if (judge->store() == store && !store.empty()) return judge.get();
    return nullptr;
}

std::vector<std::string> ValidatorJudges::installed() const {
    std::vector<std::string> out;
    for (const auto& [name, j] : installed_) out.push_back(name);
    return out;
}

Result<void> ValidatorJudges::start(const IntegrityStartContext& context) {
    for (const auto& [kind, judge] : installed_)
        if (auto r = judge->start(context); !r.ok()) return r;
    return {};
}

// ---- one use per proof ----

ProofClaim::ProofClaim(ProofClaim&& other) noexcept : owner_(other.owner_), hash_(std::move(other.hash_)) {
    other.owner_ = nullptr;
}

ProofClaim& ProofClaim::operator=(ProofClaim&& other) noexcept {
    if (this != &other) {
        release();
        owner_ = other.owner_;
        hash_ = std::move(other.hash_);
        other.owner_ = nullptr;
    }
    return *this;
}

ProofClaim::~ProofClaim() { release(); }

void ProofClaim::release() {
    if (owner_) owner_->release_proof(hash_);
    owner_ = nullptr;
}

void ProofClaim::commit() {
    if (owner_) owner_->commit_proof(hash_);
    owner_ = nullptr;
}

ProofClaim ValidatorJudges::claim_proof(const std::string& tokenHash, std::int64_t nowMs) const {
    std::lock_guard<std::mutex> lock(proofMutex_);
    proofClockMs_ = std::max(proofClockMs_, nowMs);
    // Forget what is old enough: the front of the queue is the oldest accepted proof (a clock that steps back only keeps one longer).
    while (!proofOrder_.empty()) {
        const auto it = proofs_.find(proofOrder_.front().first);
        if (it != proofs_.end() && it->second.sequence == proofOrder_.front().second && it->second.untilMs > nowMs)
            break;
        if (it != proofs_.end() && it->second.sequence == proofOrder_.front().second) proofs_.erase(it);
        proofOrder_.pop_front();
    }
    const auto it = proofs_.find(tokenHash);
    if (it != proofs_.end()) {
        if (!it->second.committed || it->second.untilMs > nowMs) return {};
        proofs_.erase(it);  // accepted long ago: free again
    }
    ProofUse use;
    use.sequence = ++proofSequence_;
    proofs_[tokenHash] = use;  // in flight: a second request for it is refused while this one is judged
    return ProofClaim(this, tokenHash);
}

void ValidatorJudges::commit_proof(const std::string& hash) const {
    std::lock_guard<std::mutex> lock(proofMutex_);
    const auto it = proofs_.find(hash);
    if (it == proofs_.end()) return;
    it->second.committed = true;
    it->second.untilMs = proofClockMs_ + settings_.maxAgeMs;
    it->second.sequence = ++proofSequence_;
    proofOrder_.emplace_back(hash, it->second.sequence);
    while (proofOrder_.size() > kMaxRememberedProofs) {  // the oldest is forgotten, never refused
        const auto old = proofs_.find(proofOrder_.front().first);
        if (old != proofs_.end() && old->second.sequence == proofOrder_.front().second) proofs_.erase(old);
        proofOrder_.pop_front();
    }
}

void ValidatorJudges::note_unavailable(const std::string& kind, std::int64_t nowMs) const {
    std::lock_guard<std::mutex> lock(proofMutex_);
    unavailableUntilMs_[kind] = nowMs + kUnavailableMemoryMs;
}

bool ValidatorJudges::recently_unavailable(const std::string& kind, std::int64_t nowMs) const {
    std::lock_guard<std::mutex> lock(proofMutex_);
    const auto it = unavailableUntilMs_.find(kind);
    // A clock that stepped back far enough to make the memory longer than it was made is ignored.
    return it != unavailableUntilMs_.end() && it->second > nowMs && it->second - nowMs <= kUnavailableMemoryMs;
}

void ValidatorJudges::release_proof(const std::string& hash) const {
    std::lock_guard<std::mutex> lock(proofMutex_);
    const auto it = proofs_.find(hash);
    if (it != proofs_.end() && !it->second.committed) proofs_.erase(it);
}

// ---- the "integrity" section ----

Result<void> read_integrity_section(const Json& section, const std::string& source, ValidatorCheckers& checkers,
                                    const Json& googleSection, const Json& appleSection) {
    const std::string pointer = "/integrity";
    ValidatorJudges& judges = checkers.judges();
    const std::vector<std::string> kinds = judges.names();
    if (!section.is_object())
        return make_error(
            source + " " + pointer + ": the integrity section must be an object.",
            "Write \"integrity\": {\"require\": false, \"playIntegrity\": {}} (docs/platform/PLATFORM_VALIDATOR.md, "
            "\"Ownership proofs\").");
    std::vector<std::string> keys = {"require", "maxAgeSeconds"};
    keys.insert(keys.end(), kinds.begin(), kinds.end());
    IntegritySettings settings;
    for (auto it = section.begin(); it != section.end(); ++it) {
        if (it.key() == "require") {
            if (!it.value().is_boolean())
                return make_error(
                    source + " " + pointer + "/require: must be true or false, got " + it.value().dump().substr(0, 40) +
                        ".",
                    "true refuses a purchase whose integrity token is missing or judged bad (only for stores that "
                    "have a judge); false (the default) records the verdict and answers it.");
            settings.require = it.value().get<bool>();
        } else if (it.key() == "maxAgeSeconds") {
            if (!it.value().is_number_integer() || it.value().get<long long>() < 10 ||
                it.value().get<long long>() > 3600)
                return make_error(
                    source + " " + pointer + "/maxAgeSeconds: must be a whole number from 10 to 3600, got " +
                        it.value().dump().substr(0, 40) + ".",
                    "It is how old a token may be when the validator judges it (default 300: five minutes).");
            settings.maxAgeMs = it.value().get<long long>() * 1000;
        } else if (!judges.known(it.key())) {
            return make_error(source + " " + pointer + "/" + it.key() + ": unknown key of the integrity section.",
                              did_you_mean(it.key(), keys) +
                                  " The keys are \"require\", \"maxAgeSeconds\" and the proof kinds (" +
                                  join(kinds, ", ") + ").");
        }
    }
    judges.set_settings(settings);
    IntegrityConfigContext context;
    context.common = settings;
    context.env = checkers.environment();
    context.googleSection = googleSection;
    context.appleSection = appleSection;
    context.checkers = &checkers;
    for (auto it = section.begin(); it != section.end(); ++it) {
        if (it.key() == "require" || it.key() == "maxAgeSeconds") continue;
        std::unique_ptr<IntegrityJudge> judge = judges.create(it.key());
        if (auto r = judge->configure(it.value(), pointer + "/" + it.key(), context); !r.ok())
            return make_error(source + " " + r.error().message, r.error().hint);
        judges.install(std::move(judge));
    }
    if (settings.require) {
        // "require" refuses the purchases of a store that has a judge: with none it would refuse nothing, and the operator would
        // believe purchases are checked.
        bool storeJudge = false;
        for (const std::string& kind : judges.installed())
            storeJudge = storeJudge || !judges.find(kind)->store().empty();
        if (!storeJudge)
            return make_error(source + " " + pointer +
                                  "/require: true, but no judge of a store's integrity token is configured.",
                              "Add \"playIntegrity\" (Google Play purchases) or \"appAttest\" (Apple purchases) to the "
                              "integrity section, or "
                              "write \"require\": false. (\"appTransaction\" and \"steamTicket\" judge ownership "
                              "proofs, not purchases.)");
    }
    return {};
}

// ---- a purchase's integrity token ----

CheckRefusal proof_reused_refusal() {
    return CheckRefusal{"proof_reused", "This token was accepted for an earlier request.",
                        "A token is made for one request: ask the store's plugin for a new one "
                        "(platform.integrity.token / platform.ownership()) for each request.",
                        false, 403};
}

PurchaseIntegrity judge_purchase_integrity(const ValidatorJudges& judges, const std::string& store,
                                           const std::string& token, const std::string& challenge, std::int64_t nowMs,
                                           bool singleUse) {
    PurchaseIntegrity out;
    const IntegrityJudge* judge = judges.find_for_store(store);
    if (!judge) return out;  // this store has no judge: the token stays what it was, a stored text
    const bool require = judges.settings().require;
    if (token.empty()) {
        if (require)
            out.refusal = CheckRefusal{
                "integrity_required",
                "This validator requires an integrity token with a " + store + " purchase, and the request has none.",
                "The game's backend offers platform.integrity.token: send its token as integrityToken (with "
                "integrityChallenge, the nonce it was made for).",
                false, 403};
        return out;
    }
    // A store that was just found down is not asked again at once when nothing depends on its answer (a purchase waits for the
    // store's time-out each time, and the verdict is only a record).
    if (!require && judges.recently_unavailable(judge->kind(), nowMs)) {
        out.record = Json::object({{"kind", judge->kind()}, {"judged", false}, {"error", "store_unavailable"}});
        return out;
    }
    // One use per proof: a token judged valid for an earlier purchase is not a proof for this one.
    ProofClaim claim;
    if (singleUse && judge->single_use()) {
        claim = judges.claim_proof(sha256_hex(token), nowMs);
        if (!claim.held()) {
            const CheckRefusal reused = proof_reused_refusal();
            out.record = Json::object({{"kind", judge->kind()}, {"judged", false}, {"error", reused.code}});
            if (require) out.refusal = reused;
            return out;
        }
    }
    IntegrityRequest request;
    request.token = token;
    request.expectedNonce = challenge;
    request.nowMs = nowMs;
    const IntegrityOutcome outcome = judge->judge(request);
    if (!outcome.ok()) {
        out.record = Json::object({{"kind", judge->kind()}, {"judged", false}, {"error", outcome.refusal.code}});
        if (!require && outcome.refusal.code == "store_unavailable") judges.note_unavailable(judge->kind(), nowMs);
        if (require) out.refusal = outcome.refusal;
        return out;
    }
    out.record = outcome.verdict->to_json();
    out.record["judged"] = true;
    if (outcome.verdict->valid) out.claim = std::move(claim);  // the route commits it when the purchase is answered
    if (require && !outcome.verdict->ok())
        out.refusal =
            CheckRefusal{"integrity_refused",
                         "The integrity token of this purchase was judged bad (" + outcome.verdict->problem + ").",
                         "A purchase of the real app on a device the store trusts passes: check the verdict in the "
                         "validator's journal, or set \"integrity\": {\"require\": false} to record verdicts only.",
                         false, 403};
    return out;
}

Json integrity_summary(const Json& record) {
    if (!record.is_object()) return Json();
    Json j = Json::object();
    for (const char* key : {"kind", "judged", "ok", "problem", "error"})
        if (const auto it = record.find(key); it != record.end()) j[key] = *it;
    return j;
}

}  // namespace fa
