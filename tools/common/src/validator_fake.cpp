// The `fake` store checker: accepts the receipts of the fake backend ("fake-receipt-N"), so a game's whole purchase path with
// the validator can be tried and tested without a store. It proves nothing about money: a receipt of this form is something
// anyone can write, so it is off unless validator.json says {"fake": {"enabled": true}}, and a server that serves real players
// must never turn it on.
#include "fa/core/strings.h"
#include "fa/tooling/validator_checker.h"

namespace fa {

namespace {

class FakeChecker final : public StoreChecker {
public:
    std::string store() const override { return "fake"; }

    Result<void> configure(const Json& section, const std::string& pointer) override {
        if (!section.is_object())
            return make_error(pointer + ": the section of the fake checker must be an object.",
                              "Write \"fake\": {\"enabled\": true} (or false).");
        static const std::vector<std::string> keys = {"enabled"};
        for (auto it = section.begin(); it != section.end(); ++it) {
            if (it.key() == "enabled") continue;
            return make_error(pointer + "/" + it.key() + ": unknown key of the fake checker.",
                              did_you_mean(it.key(), keys) + " The fake checker has one setting: \"enabled\".");
        }
        if (const auto it = section.find("enabled"); it != section.end()) {
            if (!it->is_boolean())
                return make_error(pointer + "/enabled: must be true or false, got " + it->dump() + ".",
                                  "Write \"enabled\": true to accept the fake backend's receipts (tests only).");
            enabled_ = it->get<bool>();
        }
        return {};
    }

    bool enabled() const override { return enabled_; }
    std::string describe() const override {
        return enabled_ ? "fake receipts of the fake backend are accepted: for tests only"
                        : "fake receipts are refused (set \"enabled\": true to try the fake backend)";
    }

    CheckOutcome check(const CheckContext& c) const override {
        if (!enabled_)
            return CheckOutcome::refused("store_disabled", "The fake store is switched off on this validator.",
                                         "Put {\"fake\": {\"enabled\": true}} in validator.json to try the fake backend (never on a "
                                         "server that serves real players).");
        if (!starts_with(c.receipt, "fake-receipt-") || c.transactionId.empty())
            return CheckOutcome::refused("invalid_receipt",
                                         "The receipt is not one the fake backend made (\"fake-receipt-<n>\").",
                                         "Only the fake backend's purchases are accepted by the fake checker.");
        CheckedPurchase p;
        p.store = "fake";
        p.productId = c.storeProductId.empty() ? c.productId : c.storeProductId;
        p.transactionId = c.transactionId;
        p.kind = purchase_kind_from_name(c.productType).value_or(PurchaseKind::Consumable);
        p.quantity = 1;
        if (p.kind == PurchaseKind::Subscription) p.expiresAtMs = c.nowMs + 30LL * 24 * 3600 * 1000;
        p.environment = "test";
        return CheckOutcome::granted(std::move(p));
    }

private:
    bool enabled_ = false;
};

}  // namespace

void register_fake_checker(ValidatorCheckers& checkers) {
    checkers.add_factory("fake", [] { return std::make_unique<FakeChecker>(); });
}

}  // namespace fa
