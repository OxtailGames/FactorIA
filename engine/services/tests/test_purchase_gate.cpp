// The purchase gate of PlatformServices (platform.purchases.validate): with a gate set, a store purchase reaches the game only
// after the gate's verdict. The gate here is scripted (no network): the verdict is given by the test, when it chooses.
#include <doctest.h>

#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/services/fake_platform.h"
#include "fa/services/platform.h"

using namespace fa;

namespace {

const char* kCatalog = R"({
  "validator": { "url": "https://validator.example.com" },
  "purchases": { "validate": true },
  "products": [
    { "id": "gems_100", "type": "consumable", "title": "100 gems", "price": 0.99, "ids": { "fake": "com.studio.gems100" } },
    { "id": "remove_ads", "type": "nonConsumable", "title": "Remove ads", "price": 2.99 },
    { "id": "extra_levels", "type": "nonConsumable", "title": "Extra levels", "price": 1.99 },
    { "id": "bonus_pack", "type": "nonConsumable", "title": "Bonus pack", "price": 0.99 }
  ]
})";

// Keeps every request and its `done` until the test answers it.
class ScriptedGate final : public PurchaseGate {
public:
    struct Held {
        PurchaseGateRequest request;
        std::function<void(PurchaseGateVerdict)> done;
    };
    std::string challenge;  // "" = no integrity token
    std::string make_challenge() override { return challenge; }
    void check(PurchaseGateRequest request, std::function<void(PurchaseGateVerdict)> done) override {
        std::lock_guard<std::mutex> lock(mutex);
        held.push_back({std::move(request), std::move(done)});
    }
    std::size_t waiting() {
        std::lock_guard<std::mutex> lock(mutex);
        return held.size() - answered;
    }
    // Answers the oldest request that has no answer yet.
    PurchaseGateRequest answer(PurchaseGateVerdict verdict) {
        Held h;
        {
            std::lock_guard<std::mutex> lock(mutex);
            REQUIRE(held.size() > answered);
            h = held[answered++];
        }
        h.done(std::move(verdict));
        return h.request;
    }
    static PurchaseGateVerdict granted(const PurchaseGateRequest& r, int quantity = 1) {
        PurchaseGateVerdict v;
        v.outcome = PurchaseGateVerdict::Outcome::Granted;
        v.entitlement = Json::object({{"kind", "purchase"},
                                      {"store", r.store},
                                      {"productId", r.productId},
                                      {"transactionId", r.transactionId},
                                      {"quantity", quantity}});
        return v;
    }
    static PurchaseGateVerdict pending(const std::string& why) {
        PurchaseGateVerdict v;
        v.outcome = PurchaseGateVerdict::Outcome::Pending;
        v.code = "network";
        v.message = why;
        return v;
    }
    static PurchaseGateVerdict refused(const std::string& code, const std::string& why) {
        PurchaseGateVerdict v;
        v.outcome = PurchaseGateVerdict::Outcome::Refused;
        v.code = code;
        v.message = why;
        return v;
    }

    std::mutex mutex;
    std::vector<Held> held;
    std::size_t answered = 0;
};

struct Game {
    PlatformServices ps;
    std::shared_ptr<ScriptedGate> gate = std::make_shared<ScriptedGate>();
    explicit Game(bool withGate = true) {
        auto c = load_platform_catalog(Json::parse(kCatalog));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ps.set_catalog(c.value());
        ps.set_backend(std::make_unique<FakeBackend>());
        if (withGate) ps.set_purchase_gate(gate);
    }
    FakeBackend& fake() { return *ps.fake(); }

    // Starts a request that the gate holds back: no answer yet.
    std::uint64_t start_held(const std::string& method, const Json& args) {
        auto r = ps.start(method, args);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        CHECK_FALSE(r->answer.has_value());
        return r->id;
    }
    // A few frames: the gate is asked on the game thread, its verdict is taken on the next one.
    std::vector<PlatformAnswer> settle() {
        std::vector<PlatformAnswer> all;
        for (int i = 0; i < 4; ++i) {
            ps.frame();
            for (auto& a : ps.take_answers()) all.push_back(std::move(a));
        }
        return all;
    }
    PlatformAnswer finish(const std::string& transactionId) {
        auto r = ps.start("purchases.finish", Json::object({{"transactionId", transactionId}}));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        REQUIRE(r->answer.has_value());
        return *r->answer;
    }
};

const Json kBuy = Json::object({{"id", "gems_100"}});

}  // namespace

TEST_CASE("purchase gate: the game hears of a purchase only after the verdict, and can finish it only then") {
    Game g;
    const std::uint64_t id = g.start_held("purchases.buy", kBuy);
    CHECK(g.settle().empty());  // the gate was asked and has not answered
    REQUIRE(g.gate->waiting() == 1);
    CHECK(g.ps.pending() == 1);
    CHECK(g.ps.gated() == 1);
    // The store's transaction is unfinished and the game was not told: finishing it is refused.
    const PlatformAnswer early = g.finish("fake-1");
    CHECK_FALSE(early.ok);
    CHECK(early.error.code == "unknownId");

    const PurchaseGateRequest sent = g.gate->answer(ScriptedGate::granted(g.gate->held[0].request, 3));
    CHECK(sent.store == "fake");
    CHECK(sent.productId == "gems_100");
    CHECK(sent.storeProductId == "com.studio.gems100");
    CHECK(sent.productType == "consumable");
    CHECK(sent.transactionId == "fake-1");
    CHECK(sent.receipt == "fake-receipt-1");
    CHECK(sent.integrityToken.empty());

    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    CHECK(answers[0].result["status"] == "purchased");
    CHECK(answers[0].result["validated"] == true);
    CHECK(answers[0].result["transactionId"] == "fake-1");
    CHECK(answers[0].result["entitlement"]["quantity"] == 3);
    CHECK(g.ps.pending() == 0);
    CHECK(g.finish("fake-1").ok);
}

TEST_CASE("purchase gate: a validator that cannot be reached leaves the purchase pending and unfinished") {
    Game g;
    const std::uint64_t id = g.start_held("purchases.buy", kBuy);
    g.settle();
    g.gate->answer(ScriptedGate::pending("no connection to validator.example.com"));
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["status"] == "pending");
    CHECK(answers[0].result["reason"] == "no connection to validator.example.com");
    CHECK(answers[0].result["validated"] == false);
    CHECK(answers[0].result.contains("transactionId") == false);  // nothing to grant or to finish
    CHECK_FALSE(g.finish("fake-1").ok);
    CHECK(g.fake().state()["unfinished"].size() == 1);  // the store still holds it and delivers it again
}

TEST_CASE("purchase gate: a refusal is a failed purchase with the validator's words") {
    Game g;
    g.start_held("purchases.buy", kBuy);
    g.settle();
    g.gate->answer(ScriptedGate::refused("invalid_receipt", "The receipt is not one the store made."));
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.code == "failed");
    CHECK(answers[0].error.message.find("The receipt is not one the store made.") != std::string::npos);
    CHECK_FALSE(g.finish("fake-1").ok);
}

TEST_CASE("purchase gate: without a gate every store purchase stays pending with the reason (it fails closed)") {
    Game g(false);
    g.start_held("purchases.buy", kBuy);
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["status"] == "pending");
    CHECK(answers[0].result["validated"] == false);
    CHECK(answers[0].result["reason"].get<std::string>().find("validator") != std::string::npos);
}

TEST_CASE("purchase gate: a purchase event waits for the verdict; pending and refused events say why") {
    Game g;
    REQUIRE(g.fake()
                .emit("purchase", Json::parse(R"({"status":"purchased","productId":"gems_100","transactionId":"late-1",
                                                       "receipt":"fake-receipt-late-1"})"))
                .ok());
    g.settle();
    CHECK(g.ps.take_events().empty());
    REQUIRE(g.gate->waiting() == 1);
    g.gate->answer(ScriptedGate::granted(g.gate->held[0].request));
    g.settle();
    auto events = g.ps.take_events();
    REQUIRE(events.size() == 1);
    CHECK(events[0].name == "purchase");
    CHECK(events[0].data["status"] == "purchased");
    CHECK(events[0].data["validated"] == true);
    CHECK(events[0].data["entitlement"]["transactionId"] == "late-1");
    CHECK(g.finish("late-1").ok);

    REQUIRE(g.fake()
                .emit("purchase", Json::parse(R"({"status":"purchased","productId":"gems_100","transactionId":"late-2",
                                                       "receipt":"fake-receipt-late-2"})"))
                .ok());
    g.settle();
    g.gate->answer(ScriptedGate::pending("the validator timed out"));
    g.settle();
    events = g.ps.take_events();
    REQUIRE(events.size() == 1);
    CHECK(events[0].data["status"] == "pending");
    CHECK(events[0].data["reason"] == "the validator timed out");
    CHECK_FALSE(g.finish("late-2").ok);

    REQUIRE(g.fake()
                .emit("purchase", Json::parse(R"({"status":"purchased","productId":"gems_100","transactionId":"late-3",
                                                       "receipt":"fake-receipt-late-3"})"))
                .ok());
    g.settle();
    g.gate->answer(ScriptedGate::refused("invalid_receipt", "Not a receipt."));
    g.settle();
    events = g.ps.take_events();
    REQUIRE(events.size() == 1);
    CHECK(events[0].data["status"] == "failed");
    CHECK(events[0].data["message"] == "Not a receipt.");
    CHECK(events[0].data["code"] == "invalid_receipt");
    CHECK_FALSE(g.finish("late-3").ok);

    // A refund is not a purchase to check: it reaches the game as it is.
    REQUIRE(
        g.fake()
            .emit("purchase", Json::parse(R"({"status":"revoked","productId":"gems_100","transactionId":"late-1"})"))
            .ok());
    g.settle();
    events = g.ps.take_events();
    REQUIRE(events.size() == 1);
    CHECK(events[0].data["status"] == "revoked");
}

TEST_CASE("purchase gate: restore checks every entry, grants nothing when one cannot be checked, and leaves out a "
          "refused one") {
    Game g;
    g.start_held("purchases.buy", Json::object({{"id", "remove_ads"}}));
    g.settle();
    g.gate->answer(ScriptedGate::granted(g.gate->held[0].request));
    REQUIRE(g.settle().size() == 1);

    const std::uint64_t id = g.start_held("purchases.restore", Json::object());
    g.settle();
    REQUIRE(g.gate->waiting() == 1);
    g.gate->answer(ScriptedGate::pending("the validator is down"));
    auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.code == "network");
    CHECK(answers[0].error.message.find("the validator is down") != std::string::npos);

    g.start_held("purchases.restore", Json::object());
    g.settle();
    g.gate->answer(ScriptedGate::granted(g.gate->held[g.gate->answered].request));
    answers = g.settle();
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    REQUIRE(answers[0].result.size() == 1);
    CHECK(answers[0].result[0]["productId"] == "remove_ads");

    g.start_held("purchases.restore", Json::object());
    g.settle();
    g.gate->answer(ScriptedGate::refused("invalid_receipt", "Not a receipt."));
    answers = g.settle();
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result.empty());
}

TEST_CASE("purchase gate: the integrity token of the backend rides along with the request") {
    Game g;
    g.gate->challenge = "AAAAAAAAAAAAAAAAAAAAAA";
    g.start_held("purchases.buy", kBuy);
    g.settle();
    REQUIRE(g.gate->waiting() == 1);
    const PurchaseGateRequest sent = g.gate->held[0].request;
    CHECK_FALSE(sent.integrityToken.empty());
    CHECK(sent.integrityChallenge == "AAAAAAAAAAAAAAAAAAAAAA");
    // The token request was the engine's own: the game got no answer for it.
    CHECK(g.ps.take_answers().empty());
    g.gate->answer(ScriptedGate::granted(sent));
    CHECK(g.settle().size() == 1);
}

TEST_CASE(
    "purchase gate: a restore asks one integrity token per purchase and sends the purchases one after the other") {
    Game g;
    g.gate->challenge = "AAAAAAAAAAAAAAAAAAAAAA";
    for (const char* id : {"remove_ads", "extra_levels"}) {
        g.start_held("purchases.buy", Json::object({{"id", id}}));
        g.settle();
        g.gate->answer(ScriptedGate::granted(g.gate->held[g.gate->answered].request));
        REQUIRE(g.settle().size() == 1);
    }
    const std::size_t before = g.gate->held.size();

    // A token is used once (a Play Integrity token, an App Attest assertion with its counter): the restore must not send one
    // token with every entry, and the entries go in order, so a counter rises in the order the validator sees it.
    const std::uint64_t id = g.start_held("purchases.restore", Json::object());
    g.settle();
    REQUIRE(g.gate->waiting() == 1);
    const PurchaseGateRequest first = g.gate->answer(ScriptedGate::granted(g.gate->held[before].request));
    CHECK(g.ps.take_answers().empty());  // the restore waits for the second entry
    g.settle();
    REQUIRE(g.gate->held.size() == before + 2);
    REQUIRE(g.gate->waiting() == 1);
    const PurchaseGateRequest second = g.gate->held[before + 1].request;
    CHECK_FALSE(first.integrityToken.empty());
    CHECK_FALSE(second.integrityToken.empty());
    CHECK(first.integrityToken != second.integrityToken);
    CHECK(first.integrityChallenge == "AAAAAAAAAAAAAAAAAAAAAA");
    CHECK(second.integrityChallenge == "AAAAAAAAAAAAAAAAAAAAAA");
    CHECK(first.transactionId != second.transactionId);
    g.gate->answer(ScriptedGate::granted(second));
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result.size() == 2);
}

namespace {

// Three purchases that the store still holds unfinished, so a restore has three entries (the middle one is the one the cases
// below break). Returns the number of gate requests made so far.
std::size_t buy_three(Game& g) {
    for (const char* id : {"remove_ads", "extra_levels", "bonus_pack"}) {
        g.start_held("purchases.buy", Json::object({{"id", id}}));
        g.settle();
        g.gate->answer(ScriptedGate::granted(g.gate->held[g.gate->answered].request));
        REQUIRE(g.settle().size() == 1);
    }
    return g.gate->held.size();
}

}  // namespace

TEST_CASE("purchase gate: a restore whose middle entry has no token sends it without and goes on with the next") {
    Game g;
    g.gate->challenge = "AAAAAAAAAAAAAAAAAAAAAA";
    const std::size_t before = buy_three(g);
    const std::uint64_t id = g.start_held("purchases.restore", Json::object());
    g.settle();
    REQUIRE(g.gate->held.size() == before + 1);
    // The first entry had its token; the second entry's token request fails.
    REQUIRE(g.fake().respond("integrity.token", Json::object({{"error", "failed"}})).ok());
    const PurchaseGateRequest first = g.gate->answer(ScriptedGate::granted(g.gate->held[before].request));
    g.settle();
    REQUIRE(g.gate->held.size() == before + 2);
    const PurchaseGateRequest second = g.gate->held[before + 1].request;
    CHECK_FALSE(first.integrityToken.empty());
    CHECK(second.integrityToken.empty());  // sent without a token: nothing rides along
    CHECK(second.integrityChallenge.empty());
    g.gate->answer(ScriptedGate::granted(second));
    g.settle();
    REQUIRE(g.gate->held.size() == before + 3);  // the sequence went on
    const PurchaseGateRequest third = g.gate->held[before + 2].request;
    CHECK_FALSE(third.integrityToken.empty());
    CHECK(third.transactionId != second.transactionId);
    g.gate->answer(ScriptedGate::granted(third));
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    CHECK(answers[0].ok);
}

TEST_CASE("purchase gate: a restore entry that times out in Sent leaves the next one to ask for its own token") {
    Game g;
    double now = 1000.0;
    g.ps.set_clock([&now] { return now; });
    g.gate->challenge = "AAAAAAAAAAAAAAAAAAAAAA";
    const std::size_t before = buy_three(g);
    const std::uint64_t id = g.start_held("purchases.restore", Json::object());
    g.settle();
    REQUIRE(g.gate->held.size() == before + 1);
    g.gate->answer(ScriptedGate::granted(g.gate->held[before].request));
    g.settle();
    REQUIRE(g.gate->held.size() == before + 2);  // the middle entry is with the gate, which never answers
    const PurchaseGateRequest middle = g.gate->held[before + 1].request;
    now += 10.0 + kPlatformGateGraceSeconds + 1.0;  // timeoutMs 10000 in the catalog
    CHECK(g.settle().empty());                      // the restore is not over: the last entry is still to be judged
    REQUIRE(g.gate->held.size() == before + 3);     // the last entry asked its token and was sent
    const PurchaseGateRequest last = g.gate->held[before + 2].request;
    CHECK_FALSE(last.integrityToken.empty());
    CHECK(last.integrityToken != middle.integrityToken);
    CHECK(last.transactionId != middle.transactionId);
    // The gate answers the middle request late (nothing changes), then the last one.
    g.gate->answer(ScriptedGate::granted(middle));
    CHECK(g.settle().empty());
    g.gate->answer(ScriptedGate::granted(last));
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
}

TEST_CASE("purchase gate: a gate that is replaced or a session that is reset drops the purchases waiting for it") {
    Game g;
    g.start_held("purchases.buy", kBuy);
    g.settle();
    REQUIRE(g.gate->waiting() == 1);
    g.ps.reset_session();
    CHECK(g.ps.gated() == 0);
    // The late verdict of the old session finds nothing to deliver.
    g.gate->answer(ScriptedGate::granted(g.gate->held[0].request));
    CHECK(g.settle().empty());
    CHECK(g.ps.take_events().empty());
}

TEST_CASE("purchase gate: a gate that never calls back leaves the purchase pending after the validator's timeout plus "
          "a grace") {
    Game g;
    double now = 1000.0;
    g.ps.set_clock([&now] { return now; });
    g.start_held("purchases.buy", kBuy);
    CHECK(g.settle().empty());
    REQUIRE(g.gate->waiting() == 1);
    now += 10.0 + kPlatformGateGraceSeconds - 1.0;  // timeoutMs 10000 in the catalog
    CHECK(g.settle().empty());
    CHECK(g.ps.gated() == 1);
    now += 2.0;
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["status"] == "pending");
    CHECK(answers[0].result["validated"] == false);
    CHECK(answers[0].result["reason"].get<std::string>().find("did not answer") != std::string::npos);
    CHECK(g.ps.gated() == 0);
    CHECK(g.fake().state()["unfinished"].size() == 1);  // the store still has it
    // A verdict that comes after the timeout changes nothing.
    g.gate->answer(ScriptedGate::granted(g.gate->held[0].request));
    CHECK(g.settle().empty());
}
