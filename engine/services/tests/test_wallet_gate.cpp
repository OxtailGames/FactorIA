// platform.wallet.* (docs/platform/PLATFORM_VALIDATOR.md, "Currency kept on the server"): PlatformServices hands each call to the wallet
// gate and answers with its verdict. The gate is scripted (no network): the test gives the verdict when it chooses.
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

const char* kCatalog = R"({ "validator": { "url": "https://validator.example.com" } })";

class ScriptedWalletGate final : public WalletGate {
public:
    struct Held {
        WalletGateRequest request;
        std::function<void(WalletGateVerdict)> done;
    };
    void call(WalletGateRequest request, std::function<void(WalletGateVerdict)> done) override {
        std::lock_guard<std::mutex> lock(mutex);
        held.push_back({std::move(request), std::move(done)});
    }
    std::size_t waiting() {
        std::lock_guard<std::mutex> lock(mutex);
        return held.size() - answered;
    }
    WalletGateRequest answer(WalletGateVerdict verdict) {
        Held h;
        {
            std::lock_guard<std::mutex> lock(mutex);
            REQUIRE(held.size() > answered);
            h = held[answered++];
        }
        h.done(std::move(verdict));
        return h.request;
    }
    static WalletGateVerdict ok(Json result) {
        WalletGateVerdict v;
        v.ok = true;
        v.result = std::move(result);
        return v;
    }
    static WalletGateVerdict failed(const std::string& code, const std::string& message) {
        WalletGateVerdict v;
        v.code = code;
        v.message = message;
        v.hint = "a hint";
        return v;
    }
    std::mutex mutex;
    std::vector<Held> held;
    std::size_t answered = 0;
};

bool offers_wallet(const PlatformServices& ps) {
    const Json info = ps.info();
    for (const Json& s : info["services"])
        if (s == "wallet") return true;
    return false;
}

struct Game {
    PlatformServices ps;
    std::shared_ptr<ScriptedWalletGate> gate = std::make_shared<ScriptedWalletGate>();
    explicit Game(bool withGate = true) {
        auto c = load_platform_catalog(Json::parse(kCatalog));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ps.set_catalog(c.value());
        ps.set_backend(std::make_unique<FakeBackend>());
        if (withGate) ps.set_wallet_gate(gate);
    }
    std::uint64_t start_held(const std::string& method, const Json& args) {
        auto r = ps.start(method, args);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        CHECK_FALSE(r->answer.has_value());
        return r->id;
    }
    std::vector<PlatformAnswer> settle() {
        std::vector<PlatformAnswer> all;
        for (int i = 0; i < 4; ++i) {
            ps.frame();
            for (auto& a : ps.take_answers()) all.push_back(std::move(a));
        }
        return all;
    }
};

}  // namespace

TEST_CASE("wallet gate: balance goes to the gate and the game gets the verdict's fields") {
    Game g;
    CHECK(offers_wallet(g.ps));
    const std::uint64_t id = g.start_held("wallet.balance", Json::object({{"ticket", "AB12"}, {"identity", "chal"}}));
    g.ps.frame();
    REQUIRE(g.gate->waiting() == 1);
    const WalletGateRequest sent = g.gate->answer(
        ScriptedWalletGate::ok(Json::object({{"balances", Json::object({{"gems", 70}})}, {"verified", true}})));
    CHECK(sent.method == "balance");
    CHECK(sent.ticket == "AB12");
    CHECK(sent.identity == "chal");
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    CHECK(answers[0].result["balances"]["gems"] == 70);
    CHECK(g.ps.pending() == 0);
}

TEST_CASE("wallet gate: spend carries the key and amount; a refusal keeps the validator's code and hint") {
    Game g;
    g.start_held("wallet.spend",
                 Json::object({{"currency", "gems"}, {"amount", 30}, {"key", "shop-1"}, {"reason", "sword"}}));
    g.ps.frame();
    const WalletGateRequest sent = g.gate->answer(ScriptedWalletGate::failed("insufficient_funds", "has 10, not 30"));
    CHECK(sent.method == "spend");
    CHECK(sent.currency == "gems");
    CHECK(sent.amount == 30);
    CHECK(sent.key == "shop-1");
    CHECK(sent.reason == "sword");
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.code == "insufficient_funds");
    CHECK(answers[0].error.hint == "a hint");
}

TEST_CASE("wallet gate: without a gate the calls reject unavailable and has() is false") {
    Game g(false);
    CHECK_FALSE(offers_wallet(g.ps));
    auto r = g.ps.start("wallet.balance", Json::object());
    REQUIRE(r.ok());
    REQUIRE(r->answer.has_value());
    CHECK_FALSE(r->answer->ok);
    CHECK(r->answer->error.code == "unavailable");
}

TEST_CASE("wallet gate: a spend with a bad amount, currency or key is refused before the gate") {
    Game g;
    const Json base = Json::object({{"currency", "gems"}, {"amount", 5}, {"key", "k1"}});
    for (const auto& [field, value] : std::vector<std::pair<std::string, Json>>{{"amount", 0},
                                                                                {"amount", 1.5},
                                                                                {"amount", 2000000000},
                                                                                {"currency", "bad name"},
                                                                                {"key", "has space"},
                                                                                {"key", ""}}) {
        Json args = base;
        args[field] = value;
        auto r = g.ps.start("wallet.spend", args);
        CHECK_MESSAGE(!r.ok(), field);
    }
    g.ps.frame();
    CHECK(g.gate->waiting() == 0);
}

TEST_CASE("wallet gate: calls waiting for the validator are capped") {
    Game g;
    for (std::size_t i = 0; i < kPlatformMaxWalletJobs; ++i) g.start_held("wallet.balance", Json::object());
    auto r = g.ps.start("wallet.balance", Json::object());
    REQUIRE(r.ok());
    REQUIRE(r->answer.has_value());
    CHECK_FALSE(r->answer->ok);
    CHECK(r->answer->error.code == "network");
}
