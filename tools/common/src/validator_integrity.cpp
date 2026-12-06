// The registry of integrity judges, the "integrity" section of validator.json and the judging of a purchase's integrity token
// (fa/tooling/validator_integrity.h).
#include "fa/tooling/validator_integrity.h"

#include <algorithm>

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

// ---- the "integrity" section ----

Result<void> read_integrity_section(const Json& section, const std::string& source, ValidatorCheckers& checkers,
                                    const Json& googleSection) {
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
    for (auto it = section.begin(); it != section.end(); ++it) {
        if (it.key() == "require" || it.key() == "maxAgeSeconds") continue;
        std::unique_ptr<IntegrityJudge> judge = judges.create(it.key());
        if (auto r = judge->configure(it.value(), pointer + "/" + it.key(), context); !r.ok())
            return make_error(source + " " + r.error().message, r.error().hint);
        judges.install(std::move(judge));
    }
    return {};
}

// ---- the kinds this build knows by name and cannot judge yet ----

namespace {

class UnsupportedJudge final : public IntegrityJudge {
public:
    explicit UnsupportedJudge(std::string kind) : kind_(std::move(kind)) {}
    std::string kind() const override { return kind_; }
    bool supported() const override { return false; }
    Result<void> configure(const Json&, const std::string& pointer, const IntegrityConfigContext&) override {
        return make_error(pointer + ": the proof kind \"" + kind_ + "\" is not supported by this validator build.",
                          "Remove the key; this build cannot judge " + kind_ + " proofs yet.");
    }
    std::string describe() const override { return kind_ + ": not supported by this validator build"; }
    IntegrityOutcome judge(const IntegrityRequest&) const override {
        return IntegrityOutcome::refused(
            {"proof_not_supported", "The proof kind \"" + kind_ + "\" is not supported by this validator build.",
             "Update the validator, or send no proof: the game then keeps the device's own answer.", false, 501});
    }

private:
    std::string kind_;
};

}  // namespace

void register_unsupported_proof_judges(ValidatorJudges& judges) {
    judges.add_factory("appTransaction", [] { return std::make_unique<UnsupportedJudge>("appTransaction"); });
    judges.add_factory("appAttest", [] { return std::make_unique<UnsupportedJudge>("appAttest"); });
}

// ---- a purchase's integrity token ----

PurchaseIntegrity judge_purchase_integrity(const ValidatorJudges& judges, const std::string& store,
                                           const std::string& token, const std::string& challenge, std::int64_t nowMs) {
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
    IntegrityRequest request;
    request.token = token;
    request.expectedNonce = challenge;
    request.nowMs = nowMs;
    const IntegrityOutcome outcome = judge->judge(request);
    if (!outcome.ok()) {
        out.record = Json::object({{"kind", judge->kind()}, {"judged", false}, {"error", outcome.refusal.code}});
        if (require) out.refusal = outcome.refusal;
        return out;
    }
    out.record = outcome.verdict->to_json();
    out.record["judged"] = true;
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
