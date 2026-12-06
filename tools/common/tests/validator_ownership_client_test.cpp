// The game's side of verified ownership (fa/runtime/ownership_gate.h): the services ask the fake backend for ownership.get with a
// nonce, the backend's proof goes to POST /v1/ownership through the gate, and the game gets the validator's signed verdict (verified
// true) or its own device answer with a validatorError. The server is a scripted HTTP client that signs what the test says (the
// server's own cases are in validator_ownership_test.cpp when that route lands); signing needs fa_tooling, so these cases live with
// the validator's own tests.
#include <doctest.h>

#include <cstdint>
#include <functional>
#include <limits>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/platform/http.h"
#include "fa/runtime/ownership_gate.h"
#include "fa/runtime/validator_client.h"
#include "fa/services/fake_platform.h"
#include "fa/services/platform.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/validator_core.h"

using namespace fa;

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kOtherSeedHex = "4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb";
constexpr const char* kGame = "com.example.ownership";
constexpr const char* kToken = "SECRET-PROOF-TOKEN.abc.def";
constexpr std::int64_t kNow = 1800000000000LL;

Ed25519KeyPair key_of(const char* hex) {
    auto seed = seed_from_hex(hex);
    REQUIRE(seed.ok());
    return ed25519_keypair_from_seed(*seed);
}

class ScriptedHttp final : public HttpClient {
public:
    std::string name() const override { return "scripted"; }
    bool available() const override { return true; }
    void send(HttpRequest request, HttpDone done) override {
        requests.push_back(request);
        done(reply(request));
    }
    std::function<HttpResponse(const HttpRequest&)> reply;
    std::vector<HttpRequest> requests;
};

// A signed answer the way the server builds it. `overrides` replaces fields of the payload (nonce, time, owned...).
HttpResponse verdict(const HttpRequest& req, Json overrides = Json::object(), const char* seed = kSeedHex,
                     const char* kind = "ownership") {
    const Json body = Json::parse(req.body);
    Json payload = Json::object({{"kind", kind},
                                 {"gameId", kGame},
                                 {"nonce", body["nonce"]},
                                 {"issuedAt", kNow},
                                 {"time", kNow},
                                 {"owned", true},
                                 {"ownershipKind", "purchased"},
                                 {"proofKind", body["proof"]["kind"]},
                                 {"dlc", Json::array()},
                                 {"verdict", Json::object()}});
    for (auto it = overrides.begin(); it != overrides.end(); ++it) {
        if (it.value().is_null())
            payload.erase(it.key());
        else
            payload[it.key()] = it.value();
    }
    HttpResponse r;
    r.ok = true;
    r.status = 200;
    r.body = ValidatorSigner(key_of(seed), kGame).envelope(payload);
    return r;
}

struct Game {
    std::shared_ptr<ScriptedHttp> http = std::make_shared<ScriptedHttp>();
    PlatformServices ps;
    explicit Game(bool withGate = true) {
        auto c = load_platform_catalog(Json::parse(R"({ "validator": { "url": "https://validator.example.com" } })"));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ps.set_catalog(c.value());
        ps.set_backend(std::make_unique<FakeBackend>());
        ValidatorClientConfig vc;
        vc.url = "https://validator.example.com";
        vc.gameId = kGame;
        vc.hasPublicKey = true;
        vc.publicKey = key_of(kSeedHex).publicKey;
        vc.network.hosts = {"validator.example.com"};
        ps.set_network(vc.network);
        if (withGate)
            ps.set_ownership_gate(
                make_validator_ownership_gate(std::make_shared<ValidatorClient>(http, vc), [] { return kNow; }));
        http->reply = [](const HttpRequest& r) { return verdict(r); };
    }
    FakeBackend& fake() { return *ps.fake(); }
    // The store's answer: the device says owned, and the backend made a proof.
    void script_device(bool withProof = true, bool owned = true) {
        Json result = Json::object({{"owned", owned}, {"kind", "familyShared"}, {"dlc", Json::array()}});
        if (withProof) result["proof"] = Json::object({{"kind", "playIntegrity"}, {"token", kToken}});
        REQUIRE(fake().respond("ownership.get", Json::object({{"result", result}})).ok());
    }
    PlatformAnswer ask() {
        auto r = ps.start("ownership.get", Json::object());
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        if (r->answer) return *r->answer;
        for (int i = 0; i < 6; ++i) {
            ps.frame();
            for (auto& a : ps.take_answers())
                if (a.id == r->id) return a;
        }
        FAIL("ownership.get was never answered");
        return {};
    }
    std::string backend_nonce() { return fake().state()["calls"].back()["args"].value("nonce", std::string()); }
};

bool has(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("ownership client: the proof goes to the validator and the signed verdict is the answer") {
    Game g;
    g.script_device();
    g.http->reply = [](const HttpRequest& r) {
        return verdict(r, Json::parse(R"({"owned": true, "ownershipKind": "purchased",
                                          "dlc": [{"id": "dlc.one", "owned": true}]})"));
    };
    const PlatformAnswer a = g.ask();
    REQUIRE_MESSAGE(a.ok, a.error.message);
    // The server's words, not the device's: kind purchased (the device said familyShared), the server's DLC.
    CHECK(a.result == Json::parse(R"({"owned": true, "kind": "purchased", "dlc": [{"id": "dlc.one", "owned": true}],
                                      "verified": true, "source": "fake"})"));
    CHECK(a.proof.is_null());
    REQUIRE(g.http->requests.size() == 1);
    const HttpRequest& req = g.http->requests[0];
    CHECK(req.url == "https://validator.example.com/v1/ownership");
    const Json body = Json::parse(req.body);
    CHECK(body["proof"]["kind"] == "playIntegrity");
    CHECK(body["proof"]["token"] == kToken);
    // The nonce the backend was given is the one the validator got: 32 random bytes, unpadded base64url.
    const std::string nonce = g.backend_nonce();
    CHECK(nonce.size() == 43);
    CHECK(body["nonce"] == nonce);
    CHECK(nonce.find_first_not_of("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_") ==
          std::string::npos);
    // The token reaches neither the game's answer nor the call log scripts read.
    CHECK_FALSE(has(a.result.dump(), kToken));
    CHECK_FALSE(has(g.fake().state().dump(), kToken));
    CHECK(g.ps.pending() == 0);
    // Each call gets a fresh nonce.
    g.script_device();
    CHECK(g.ask().ok);
    CHECK(g.backend_nonce() != nonce);
}

TEST_CASE("ownership client: a verified 'not owned' is an answer, verified true") {
    Game g;
    g.script_device();
    g.http->reply = [](const HttpRequest& r) {
        return verdict(r, Json::parse(R"({"owned": false, "ownershipKind": "unknown"})"));
    };
    const PlatformAnswer a = g.ask();
    REQUIRE(a.ok);
    CHECK(a.result["owned"] == false);
    CHECK(a.result["verified"] == true);
    CHECK_FALSE(a.result.contains("validatorError"));
}

TEST_CASE(
    "ownership client: a verdict that cannot be believed leaves the device's answer, unverified, with the reason") {
    Game g;
    struct Case {
        const char* what;
        const char* code;
        std::function<HttpResponse(const HttpRequest&)> reply;
    };
    std::vector<Case> cases;
    cases.push_back({"signed by another key", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object(), kOtherSeedHex); }});
    cases.push_back({"another request's nonce", "bad_answer", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"nonce", "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"}}));
                     }});
    cases.push_back({"another kind", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object(), kSeedHex, "purchase"); }});
    cases.push_back({"a verdict dated long ago", "stale_answer", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"time", kNow - 2 * kOwnershipMaxClockSkewMs}}));
                     }});
    cases.push_back({"a verdict dated in the future", "stale_answer", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"time", kNow + 2 * kOwnershipMaxClockSkewMs}}));
                     }});
    cases.push_back({"a verdict about another kind of proof", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object({{"proofKind", "appTransaction"}})); }});
    cases.push_back({"a verdict that does not say which proof it judged", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object({{"proofKind", nullptr}})); }});
    cases.push_back({"a proofKind that is not a text", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object({{"proofKind", 7}})); }});
    // A time at the ends of the 64-bit range must be stale, not overflow the window.
    cases.push_back({"a time of INT64_MAX", "stale_answer", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"time", std::numeric_limits<std::int64_t>::max()}}));
                     }});
    cases.push_back({"a time of INT64_MIN", "stale_answer", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"time", std::numeric_limits<std::int64_t>::min()}}));
                     }});
    cases.push_back({"a time of UINT64_MAX", "stale_answer", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"time", std::numeric_limits<std::uint64_t>::max()}}));
                     }});
    cases.push_back({"a retryable refusal the server signed", "rate_limited", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"kind", "error"},
                                                         {"code", "rate_limited"},
                                                         {"message", "Too many proofs."},
                                                         {"hint", "Try again in a minute."},
                                                         {"retryable", true}}));
                     }});
    cases.push_back(
        {"no time", "bad_answer", [](const HttpRequest& r) { return verdict(r, Json::object({{"time", nullptr}})); }});
    cases.push_back({"no owned", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object({{"owned", nullptr}})); }});
    cases.push_back({"owned that is not a boolean", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object({{"owned", "yes"}})); }});
    cases.push_back({"a dlc list that is not one", "bad_answer",
                     [](const HttpRequest& r) { return verdict(r, Json::object({{"dlc", "all"}})); }});
    cases.push_back({"the validator is down", "network", [](const HttpRequest&) {
                         HttpResponse r;
                         r.error = "could not connect to validator.example.com";
                         return r;
                     }});
    cases.push_back({"a proxy's 502", "network", [](const HttpRequest&) {
                         HttpResponse r;
                         r.ok = true;
                         r.status = 502;
                         r.body = "<html>Bad gateway</html>";
                         return r;
                     }});
    cases.push_back({"a refusal the server signed", "proof_refused", [](const HttpRequest& r) {
                         return verdict(r, Json::object({{"kind", "error"},
                                                         {"code", "proof_refused"},
                                                         {"message", "The proof is not for this app."},
                                                         {"hint", "Check the package name."}}));
                     }});
    for (const Case& c : cases) {
        INFO(c.what);
        g.script_device();
        g.http->reply = c.reply;
        const PlatformAnswer a = g.ask();
        REQUIRE_MESSAGE(a.ok, a.error.message);  // the game still gets the device's answer
        CHECK(a.result["owned"] == true);
        CHECK(a.result["kind"] == "familyShared");
        CHECK(a.result["verified"] == false);
        REQUIRE(a.result.contains("validatorError"));
        CHECK(a.result["validatorError"]["code"] == c.code);
        CHECK_FALSE(a.result["validatorError"]["message"].get<std::string>().empty());
        CHECK_FALSE(has(a.result.dump(), kToken));
        CHECK_FALSE(a.result.contains("proof"));
    }
    CHECK(g.ps.pending() == 0);
}

TEST_CASE("ownership client: no proof, or no validator, keeps the device's answer as it was") {
    {  // a backend that made no proof (Steam): the validator is not asked and nothing is wrong
        Game g;
        g.script_device(false);
        const PlatformAnswer a = g.ask();
        REQUIRE(a.ok);
        CHECK(a.result["verified"] == false);
        CHECK_FALSE(a.result.contains("validatorError"));
        CHECK(g.http->requests.empty());
        CHECK(g.backend_nonce().size() == 43);  // the backend was still given a nonce to bind, in case it can
    }
    {  // no validator: no nonce, no request, a proof the backend made is dropped
        Game g(false);
        g.script_device();
        const PlatformAnswer a = g.ask();
        REQUIRE(a.ok);
        CHECK(a.result["verified"] == false);
        CHECK_FALSE(a.result.contains("validatorError"));
        CHECK(g.http->requests.empty());
        CHECK(g.fake().state()["calls"].back()["args"] == Json::object());
    }
}

TEST_CASE("ownership client: a validator that never answers is closed as a timeout, with the device answer") {
    Game g;
    g.script_device();
    // The scripted client keeps the callback and never calls it: the engine gives up by itself.
    std::vector<HttpDone> held;
    struct Holding final : HttpClient {
        std::vector<HttpDone>* held;
        std::string name() const override { return "holding"; }
        bool available() const override { return true; }
        void send(HttpRequest, HttpDone done) override { held->push_back(std::move(done)); }
    };
    auto holding = std::make_shared<Holding>();
    holding->held = &held;
    ValidatorClientConfig vc;
    vc.url = "https://validator.example.com";
    vc.gameId = kGame;
    vc.hasPublicKey = true;
    vc.publicKey = key_of(kSeedHex).publicKey;
    vc.network.hosts = {"validator.example.com"};
    g.ps.set_ownership_gate(make_validator_ownership_gate(std::make_shared<ValidatorClient>(holding, vc)));
    double clock = 0.0;
    g.ps.set_clock([&clock] { return clock; });
    auto r = g.ps.start("ownership.get", Json::object());
    REQUIRE(r.ok());
    g.ps.frame();
    g.ps.frame();
    CHECK(held.size() == 1);
    CHECK(g.ps.pending() == 1);
    clock = 1000.0;  // far past timeoutMs + the grace
    g.ps.frame();
    const auto answers = g.ps.take_answers();
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["verified"] == false);
    CHECK(answers[0].result["validatorError"]["code"] == "timeout");
    CHECK(g.ps.pending() == 0);
}

TEST_CASE("ownership client: a time at the edge of the window is accepted, one past it is stale") {
    for (const auto& [time, accepted] :
         std::vector<std::pair<std::int64_t, bool>>{{kNow - kOwnershipMaxClockSkewMs, true},
                                                    {kNow + kOwnershipMaxClockSkewMs, true},
                                                    {kNow - kOwnershipMaxClockSkewMs - 1, false},
                                                    {kNow + kOwnershipMaxClockSkewMs + 1, false}}) {
        INFO("time " << time);
        Game g;
        g.script_device();
        g.http->reply = [time = time](const HttpRequest& r) { return verdict(r, Json::object({{"time", time}})); };
        const PlatformAnswer a = g.ask();
        REQUIRE(a.ok);
        CHECK(a.result["verified"] == accepted);
        if (!accepted) CHECK(a.result["validatorError"]["code"] == "stale_answer");
    }
}

TEST_CASE(
    "ownership client: a gate whose validator is not set up answers not_configured and keeps the device's answer") {
    Game g;
    g.script_device();
    ValidatorClientConfig empty;  // no url: configured() says why not
    g.ps.set_ownership_gate(make_validator_ownership_gate(std::make_shared<ValidatorClient>(g.http, empty)));
    const PlatformAnswer a = g.ask();
    REQUIRE(a.ok);
    CHECK(a.result["verified"] == false);
    CHECK(a.result["owned"] == true);
    CHECK(a.result["validatorError"]["code"] == "not_configured");
    CHECK(has(a.result["validatorError"]["message"].get<std::string>(), "the validator is not set up"));
    CHECK(g.http->requests.empty());
}
