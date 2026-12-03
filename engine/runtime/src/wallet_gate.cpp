#include "fa/runtime/wallet_gate.h"

#include <string>
#include <utility>

namespace fa {

namespace {

class ValidatorWalletGate final : public WalletGate {
public:
    explicit ValidatorWalletGate(std::shared_ptr<ValidatorClient> client) : client_(std::move(client)) {}

    void call(WalletGateRequest request, std::function<void(WalletGateVerdict)> done) override {
        std::string why;
        if (!client_ || !client_->configured(&why)) {
            WalletGateVerdict v;
            v.code = "unavailable";
            v.message = "the validator is not set up: " + why;
            v.hint = "Set platform.validator.url in factoria.json (docs/platform/PLATFORM_VALIDATOR.md).";
            done(std::move(v));
            return;
        }
        const bool spend = request.method == "spend";
        Json fields = Json::object();
        if (!request.ticket.empty()) fields["ticket"] = request.ticket;
        if (!request.identity.empty()) fields["identity"] = request.identity;
        if (!request.playerId.empty()) fields["playerId"] = request.playerId;
        if (spend) {
            fields["currency"] = request.currency;
            fields["amount"] = request.amount;
            fields["key"] = request.key;
            if (!request.reason.empty()) fields["reason"] = request.reason;
        }
        client_->post(spend ? "/v1/wallet/spend" : "/v1/wallet/balance", std::move(fields),
                      spend ? "walletSpend" : "walletBalance",
                      [done = std::move(done), spend, currency = request.currency, amount = request.amount,
                       key = request.key](ValidatorResult r) {
                          WalletGateVerdict v;
                          if (r.ok) {
                              const Json& p = r.payload;
                              // A valid answer to another spend proves nothing about this one.
                              if (spend && (p.value("key", std::string()) != key ||
                                            p.value("currency", std::string()) != currency ||
                                            !p.contains("amount") || !p["amount"].is_number_integer() ||
                                            p["amount"].get<long long>() != amount)) {
                                  v.code = "bad_answer";
                                  v.message = "the validator's answer is not for this spend";
                                  done(std::move(v));
                                  return;
                              }
                              v.ok = true;
                              Json out = Json::object();
                              for (const char* name : {"balances", "balance", "duplicate", "verified", "player"})
                                  if (p.contains(name)) out[name] = p[name];
                              v.result = std::move(out);
                          } else if (r.failure == ValidatorFailure::Refused && !r.retryable) {
                              v.code = r.code;
                              v.message = r.message;
                              v.hint = r.hint;
                          } else {
                              v.code = "network";  // nothing is known: a spend asked again with the same key settles it
                              v.message = r.message;
                              v.hint = r.hint.empty() ? "Ask again later; a spend with the same key takes the amount once."
                                                      : r.hint;
                          }
                          done(std::move(v));
                      });
    }

private:
    std::shared_ptr<ValidatorClient> client_;
};

}  // namespace

std::shared_ptr<WalletGate> make_validator_wallet_gate(std::shared_ptr<ValidatorClient> client) {
    return std::make_shared<ValidatorWalletGate>(std::move(client));
}

}  // namespace fa
