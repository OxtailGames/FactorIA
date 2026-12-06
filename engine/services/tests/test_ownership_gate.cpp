// platform.ownership() with a validator (docs/platform/PLATFORM_API.md, "Ownership"): PlatformServices gives the backend a nonce,
// holds an answer that carries a proof, hands it to the ownership gate and answers with its verdict. The gate is scripted here (no
// network, no signatures: those are in tools/common/tests/validator_ownership_client_test.cpp).
#include <doctest.h>

#include <functional>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>

#include "fa/services/fake_platform.h"
#include "fa/services/platform.h"

using namespace fa;

namespace {

class ScriptedOwnershipGate final : public OwnershipGate {
public:
    struct Held {
        OwnershipGateRequest request;
        std::function<void(OwnershipGateVerdict)> done;
    };
    void check(OwnershipGateRequest request, std::function<void(OwnershipGateVerdict)> done) override {
        std::lock_guard<std::mutex> lock(mutex);
        held.push_back({std::move(request), std::move(done)});
    }
    std::size_t waiting() {
        std::lock_guard<std::mutex> lock(mutex);
        return held.size() - answered;
    }
    OwnershipGateRequest answer(OwnershipGateVerdict verdict) {
        Held h;
        {
            std::lock_guard<std::mutex> lock(mutex);
            REQUIRE(held.size() > answered);
            h = held[answered++];
        }
        h.done(std::move(verdict));
        return h.request;
    }
    std::mutex mutex;
    std::vector<Held> held;
    std::size_t answered = 0;
};

struct Game {
    PlatformServices ps;
    std::shared_ptr<ScriptedOwnershipGate> gate = std::make_shared<ScriptedOwnershipGate>();
    Game() {
        auto c = load_platform_catalog(Json::parse(R"({ "validator": { "url": "https://validator.example.com" } })"));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ps.set_catalog(c.value());
        ps.set_backend(std::make_unique<FakeBackend>());
        ps.set_ownership_gate(gate);
        REQUIRE(ps.fake()
                    ->respond("ownership.get", Json::parse(R"({"result": {"owned": true, "kind": "free", "proof":
                                              {"kind": "appTransaction", "token": "jws.token.here"}}})"),
                              64)
                    .ok());
    }
    std::uint64_t start_held() {
        auto r = ps.start("ownership.get", Json::object());
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        CHECK_FALSE(r->answer.has_value());
        return r->id;
    }
    std::vector<PlatformAnswer> settle() {
        std::vector<PlatformAnswer> all;
        for (int i = 0; i < 3; ++i) {
            ps.frame();
            for (auto& a : ps.take_answers()) all.push_back(std::move(a));
        }
        return all;
    }
};

}  // namespace

TEST_CASE("ownership gate: the request carries the nonce, kind, token and source; the verdict becomes the answer") {
    Game g;
    const std::uint64_t id = g.start_held();
    g.ps.frame();
    REQUIRE(g.gate->waiting() == 1);
    CHECK(g.ps.pending() == 1);
    OwnershipGateVerdict v;
    v.ok = true;
    v.result = Json::parse(R"({"owned": true, "ownershipKind": "purchased", "dlc": [{"id": "a", "owned": false}]})");
    const OwnershipGateRequest sent = g.gate->answer(v);
    CHECK(sent.proofKind == "appTransaction");
    CHECK(sent.token == "jws.token.here");
    CHECK(sent.source == "fake");
    CHECK(sent.nonce == g.ps.fake()->state()["calls"].back()["args"]["nonce"].get<std::string>());
    CHECK(sent.nonce.size() == 43);
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["verified"] == true);
    CHECK(answers[0].result["kind"] == "purchased");  // the validator's, not the device's "free"
    CHECK(answers[0].result["dlc"].size() == 1);
    CHECK(g.ps.pending() == 0);
}

TEST_CASE("ownership gate: a failed verdict leaves the device's answer with a validatorError; the words are capped") {
    Game g;
    g.start_held();
    g.ps.frame();
    OwnershipGateVerdict v;
    v.code = "network";
    v.message = std::string(5000, 'x');
    v.hint = "Try later.";
    g.gate->answer(v);
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["verified"] == false);
    CHECK(answers[0].result["kind"] == "free");
    CHECK(answers[0].result["validatorError"]["code"] == "network");
    CHECK(answers[0].result["validatorError"]["message"].get<std::string>().size() <= 600);
    CHECK_FALSE(answers[0].result.contains("proof"));
}

TEST_CASE("ownership gate: proofs waiting for the validator are capped, the rest answer unverified at once") {
    Game g;
    for (std::size_t i = 0; i < kPlatformMaxOwnershipJobs; ++i) g.start_held();
    g.ps.frame();
    CHECK(g.gate->waiting() == kPlatformMaxOwnershipJobs);
    auto r = g.ps.start("ownership.get", Json::object());
    REQUIRE(r.ok());
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].result["verified"] == false);
    CHECK(answers[0].result["validatorError"]["code"] == "busy");
    CHECK(g.gate->waiting() == kPlatformMaxOwnershipJobs);
}

TEST_CASE("ownership gate: reset_session forgets a proof still waiting, and a late verdict is ignored") {
    Game g;
    g.start_held();
    g.ps.frame();
    REQUIRE(g.gate->waiting() == 1);
    g.ps.reset_session();
    CHECK(g.ps.pending() == 0);
    g.gate->answer(OwnershipGateVerdict{});
    CHECK(g.settle().empty());
}

namespace {
class ThrowingOwnershipGate final : public OwnershipGate {
public:
    void check(OwnershipGateRequest, std::function<void(OwnershipGateVerdict)>) override {
        throw std::runtime_error("the gate broke");
    }
};
}  // namespace

TEST_CASE("ownership gate: a gate that throws leaves the device's answer with a 'failed' validatorError") {
    Game g;
    g.ps.set_ownership_gate(std::make_shared<ThrowingOwnershipGate>());
    const std::uint64_t id = g.start_held();
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["verified"] == false);
    CHECK(answers[0].result["owned"] == true);
    CHECK(answers[0].result["validatorError"]["code"] == "failed");
    CHECK(answers[0].result["validatorError"]["message"].get<std::string>().find("the gate broke") !=
          std::string::npos);
    CHECK_FALSE(answers[0].result.dump().find("jws.token.here") != std::string::npos);
    CHECK(g.ps.pending() == 0);
}
