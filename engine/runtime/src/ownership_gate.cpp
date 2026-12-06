#include "fa/runtime/ownership_gate.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <limits>
#include <string>
#include <utility>

namespace fa {

namespace {

std::int64_t system_now_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::system_clock::now().time_since_epoch())
        .count();
}

// A proof kind as it goes into a message: quoted, printable ASCII, at most 32 characters.
std::string printable(const std::string& text) {
    std::string out = "\"";
    for (const char c : text.substr(0, 32)) out += (c >= 0x20 && c < 0x7f) ? c : '?';
    return out + "\"";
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
            [done = std::move(done), nowMs = nowMs_, sentKind = request.proofKind](ValidatorResult r) {
                OwnershipGateVerdict v;
                if (r.ok) {
                    const Json& p = r.payload;
                    const auto time = p.find("time");
                    if (time == p.end() || !time->is_number_integer()) {
                        v.code = "bad_answer";
                        v.message = "the validator's verdict has no \"time\"";
                        v.hint = "The server answering is not this version of the validator: update it.";
                    } else if (const auto pk = p.find("proofKind");
                               pk == p.end() || !pk->is_string() || pk->get_ref<const std::string&>() != sentKind) {
                        const std::string answered =
                            pk != p.end() && pk->is_string() ? pk->get<std::string>() : std::string();
                        // The signed verdict is about another kind of proof than the one this game sent.
                        v.code = "bad_answer";
                        v.message = "the validator judged a proof of kind " + printable(answered) +
                                    ", but this game sent " + printable(sentKind);
                        v.hint = "The server answering is not this version of the validator, or it is set up for "
                                 "another store: "
                                 "update it and check docs/platform/PLATFORM_VALIDATOR.md.";
                    } else {
                        // The window is compared with saturating bounds: a `time` near the ends of int64 cannot overflow.
                        const std::int64_t t =
                            time->is_number_unsigned()
                                ? static_cast<std::int64_t>(std::min<std::uint64_t>(
                                      time->get<std::uint64_t>(), std::numeric_limits<std::int64_t>::max()))
                                : time->get<std::int64_t>();
                        const std::int64_t now = nowMs();
                        constexpr std::int64_t kMax = kOwnershipMaxClockSkewMs;
                        const std::int64_t lowest = now < std::numeric_limits<std::int64_t>::min() + kMax
                                                        ? std::numeric_limits<std::int64_t>::min()
                                                        : now - kMax;
                        const std::int64_t highest = now > std::numeric_limits<std::int64_t>::max() - kMax
                                                         ? std::numeric_limits<std::int64_t>::max()
                                                         : now + kMax;
                        if (t < lowest || t > highest) {
                            const double minutes =
                                std::min(std::fabs(static_cast<double>(t) - static_cast<double>(now)) / 60000.0, 1e12);
                            v.code = "stale_answer";
                            v.message = "the validator's verdict is dated " +
                                        std::to_string(static_cast<std::int64_t>(minutes)) + " minutes " +
                                        (t < now ? "before" : "after") + " this device's clock";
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
