#include "fa/runtime/ownership_gate.h"

#include <chrono>
#include <string>
#include <utility>

namespace fa {

namespace {

std::int64_t system_now_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::system_clock::now().time_since_epoch())
        .count();
}

class ValidatorOwnershipGate final : public OwnershipGate {
public:
    ValidatorOwnershipGate(std::shared_ptr<ValidatorClient> client, std::function<std::int64_t()> nowMs)
        : client_(std::move(client)), nowMs_(nowMs ? std::move(nowMs) : std::function<std::int64_t()>(system_now_ms)) {}

    void check(OwnershipGateRequest request, std::function<void(OwnershipGateVerdict)> done) override {
        std::string why;
        if (!client_ || !client_->configured(&why)) {
            OwnershipGateVerdict v;
            v.code = "not_configured";
            v.message = "the validator is not set up: " + why;
            v.hint = "Set platform.validator.url in factoria.json (docs/platform/PLATFORM_VALIDATOR.md).";
            done(std::move(v));
            return;
        }
        Json fields = Json::object({{"proof", Json::object({{"kind", request.proofKind}, {"token", request.token}})}});
        ValidatorClient::PostLimits limits;
        limits.nonce = request.nonce;  // the proof binds it: the server checks the proof against the request's nonce
        request.token.clear();         // sent: nothing keeps it
        client_->post(
            "/v1/ownership", std::move(fields), "ownership",
            [done = std::move(done), nowMs = nowMs_](ValidatorResult r) {
                OwnershipGateVerdict v;
                if (r.ok) {
                    const Json& p = r.payload;
                    const auto time = p.find("time");
                    if (time == p.end() || !time->is_number_integer()) {
                        v.code = "bad_answer";
                        v.message = "the validator's verdict has no \"time\"";
                        v.hint = "The server answering is not this version of the validator: update it.";
                    } else {
                        const std::int64_t skew = time->get<std::int64_t>() - nowMs();
                        if (skew > kOwnershipMaxClockSkewMs || skew < -kOwnershipMaxClockSkewMs) {
                            v.code = "stale_answer";
                            v.message = "the validator's verdict is dated " +
                                        std::to_string((skew < 0 ? -skew : skew) / 60000) + " minutes " +
                                        (skew < 0 ? "before" : "after") + " this device's clock";
                            v.hint = "Check the device's date and time, and the server's clock.";
                        } else {
                            v.ok = true;
                            for (const char* name : {"owned", "ownershipKind", "dlc"})
                                if (p.contains(name)) v.result[name] = p[name];
                            if (!v.result.is_object()) v.result = Json::object();
                        }
                    }
                } else if (r.failure == ValidatorFailure::BadAnswer) {
                    v.code = "bad_answer";
                    v.message = r.message;
                    v.hint = r.hint;
                } else {
                    // A refusal the server signed ("proof_refused", "rate_limited"...) keeps its code; no answer is "network".
                    v.code = r.code.empty() ? validator_failure_name(r.failure) : r.code;
                    v.message = r.message;
                    v.hint = r.failure == ValidatorFailure::Network
                                 ? "Check the connection and platform.validator.url; ask again later."
                                 : r.hint;
                }
                done(std::move(v));
            },
            limits);
    }

private:
    std::shared_ptr<ValidatorClient> client_;
    std::function<std::int64_t()> nowMs_;
};

}  // namespace

std::shared_ptr<OwnershipGate> make_validator_ownership_gate(std::shared_ptr<ValidatorClient> client,
                                                             std::function<std::int64_t()> nowMs) {
    return std::make_shared<ValidatorOwnershipGate>(std::move(client), std::move(nowMs));
}

}  // namespace fa
