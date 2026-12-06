// The game's side of the purchase validator (fa/runtime/validator_client.h): the answer's checks, the client over a scripted HTTP
// client, and the whole path with the fake backend against a validator on an ephemeral port. Signing needs fa_tooling, so these
// cases live with the validator's own tests.
#include <doctest.h>

#include <atomic>
#include <chrono>
#include <cstdlib>
#include <filesystem>
#include <functional>
#include <fstream>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/platform/http.h"
#include "fa/runtime/validator_client.h"
#include "fa/runtime/validator_clock.h"
#include "fa/services/fake_platform.h"
#include "fa/services/platform.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/net.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_core.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kOtherSeedHex = "4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb";
constexpr const char* kGame = "com.example.clienttest";
constexpr const char* kNonce = "0123456789abcdef0123456789abcdef";

Ed25519KeyPair key_of(const char* hex) {
    auto seed = seed_from_hex(hex);
    REQUIRE(seed.ok());
    return ed25519_keypair_from_seed(*seed);
}

crypto::Ed25519PublicKey public_of(const char* hex) { return key_of(hex).publicKey; }

std::string answer(const char* seedHex, Json payload) {
    ValidatorSigner signer(key_of(seedHex), kGame);
    return signer.envelope(payload);
}

Json good_payload(const std::string& kind = "purchase") {
    return Json::object({{"kind", kind},
                         {"gameId", kGame},
                         {"nonce", kNonce},
                         {"issuedAt", 1700000000000LL},
                         {"transactionId", "fake-1"},
                         {"productId", "gems_100"},
                         {"quantity", 1}});
}

ValidatorResult check(const std::string& text, const char* publicSeed = kSeedHex, const char* kind = "purchase",
                      const char* nonce = kNonce, const char* game = kGame) {
    return validator_verify_answer(text, public_of(publicSeed), kind, nonce, game);
}

}  // namespace

TEST_CASE("validator client: an answer signed by the project's key for this request verifies") {
    const auto r = check(answer(kSeedHex, good_payload()));
    REQUIRE_MESSAGE(r.ok, r.message);
    CHECK(r.payload["transactionId"] == "fake-1");
    CHECK(r.failure == ValidatorFailure::None);
}

TEST_CASE("validator client: an answer signed with another key is refused") {
    const auto r = check(answer(kOtherSeedHex, good_payload()));
    CHECK_FALSE(r.ok);
    CHECK(r.failure == ValidatorFailure::BadAnswer);
    CHECK_FALSE(r.message.empty());
}

TEST_CASE("validator client: an answer to another request (nonce) is refused, so an old answer cannot be replayed") {
    const auto r = check(answer(kSeedHex, good_payload()), kSeedHex, "purchase", "ffffffffffffffffffffffffffffffff");
    CHECK_FALSE(r.ok);
    CHECK(r.failure == ValidatorFailure::BadAnswer);
    CHECK(r.message.find("nonce") != std::string::npos);
}

TEST_CASE("validator client: an answer of another kind is refused; an error answer is a refusal, not a bad answer") {
    auto r = check(answer(kSeedHex, good_payload("time")));
    CHECK_FALSE(r.ok);
    CHECK(r.failure == ValidatorFailure::BadAnswer);
    CHECK(r.message.find("time") != std::string::npos);

    Json err = good_payload("error");
    err["code"] = "invalid_receipt";
    err["message"] = "Not a receipt.";
    err["hint"] = "Buy it again.";
    err["retryable"] = true;
    r = check(answer(kSeedHex, err));
    CHECK_FALSE(r.ok);
    CHECK(r.failure == ValidatorFailure::Refused);
    CHECK(r.code == "invalid_receipt");
    CHECK(r.message == "Not a receipt.");
    CHECK(r.hint == "Buy it again.");
    CHECK(r.retryable);
    // An error signed by another key is not a refusal of this validator.
    CHECK(check(answer(kOtherSeedHex, err)).failure == ValidatorFailure::BadAnswer);
}

TEST_CASE("validator client: another game's answer is refused") {
    Json p = good_payload();
    p["gameId"] = "com.example.other";
    const auto r = check(answer(kSeedHex, p));
    CHECK_FALSE(r.ok);
    CHECK(r.failure == ValidatorFailure::BadAnswer);
    CHECK(r.message.find("game") != std::string::npos);
}

TEST_CASE("validator client: a tampered payload, signature or key id is refused") {
    const std::string good = answer(kSeedHex, good_payload());
    Json env = Json::parse(good);
    REQUIRE(check(good).ok);

    // One digit of the payload text: the signature no longer matches.
    Json tamperedPayload = env;
    std::string text = tamperedPayload["payload"].get<std::string>();
    const std::size_t at = text.find("\"quantity\":1");
    REQUIRE(at != std::string::npos);
    text[at + 11] = '9';
    tamperedPayload["payload"] = text;
    auto r = check(tamperedPayload.dump());
    CHECK_FALSE(r.ok);
    CHECK(r.failure == ValidatorFailure::BadAnswer);

    // The same payload with a different amount of white space is different bytes: it does not verify either.
    Json spaced = env;
    spaced["payload"] = Json::parse(env["payload"].get<std::string>()).dump(1);
    CHECK_FALSE(check(spaced.dump()).ok);

    // A signature with one bit changed.
    Json badSig = env;
    std::string sig = badSig["sig"].get<std::string>();
    sig[0] = sig[0] == '0' ? '1' : '0';
    badSig["sig"] = sig;
    CHECK_FALSE(check(badSig.dump()).ok);

    // A key id that is not the project's.
    Json badKey = env;
    badKey["keyId"] = "0000000000000000";
    CHECK_FALSE(check(badKey.dump()).ok);

    // Pieces missing, wrong types, not JSON, a protocol version that is not 1.
    for (const char* key : {"payload", "sig", "keyId", "v"}) {
        Json missing = env;
        missing.erase(key);
        CHECK_FALSE(check(missing.dump()).ok);
    }
    Json v2 = env;
    v2["v"] = 2;
    CHECK_FALSE(check(v2.dump()).ok);
    CHECK_FALSE(check("not json").ok);
    CHECK_FALSE(check("[]").ok);
    CHECK_FALSE(check("").ok);
    CHECK_FALSE(check(std::string(kValidatorMaxAnswerBytes + 1, ' ')).ok);
}

TEST_CASE("validator client: a payload that is not an object, or has no nonce, is refused even when signed") {
    ValidatorSigner signer(key_of(kSeedHex), kGame);
    CHECK_FALSE(check(signer.envelope_of_text("[1,2]")).ok);
    CHECK_FALSE(check(signer.envelope_of_text("not json")).ok);
    Json noNonce = good_payload();
    noNonce.erase("nonce");
    CHECK_FALSE(check(signer.envelope(noNonce)).ok);
}

// ---- the client over an HTTP client that answers what the test says ---------------------------------------------------

namespace {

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

ValidatorClientConfig config(const std::string& url = "https://validator.example.com", bool withKey = true) {
    ValidatorClientConfig c;
    c.url = url;
    c.gameId = kGame;
    c.hasPublicKey = withKey;
    c.publicKey = public_of(kSeedHex);
    c.timeoutMs = 5000;
    c.network.hosts = {"validator.example.com", "127.0.0.1"};
    return c;
}

// An answer the way the server builds it, for the nonce the client put in the request.
HttpResponse signed_reply(const HttpRequest& req, const char* seedHex, const std::string& kind,
                          Json extra = Json::object(), int status = 200) {
    const Json body = Json::parse(req.body);
    Json payload = Json::object({{"kind", kind}, {"gameId", kGame}, {"nonce", body["nonce"]}, {"issuedAt", 1}});
    for (auto it = extra.begin(); it != extra.end(); ++it) payload[it.key()] = it.value();
    HttpResponse r;
    r.ok = true;
    r.status = status;
    r.body = answer(seedHex, payload);
    return r;
}

ValidatorResult post_sync(ValidatorClient& client, const std::string& route, Json fields, const std::string& kind) {
    ValidatorResult out;
    bool called = false;
    client.post(route, std::move(fields), kind, [&](ValidatorResult r) {
        out = std::move(r);
        called = true;
    });
    REQUIRE(called);  // the scripted client answers inside send()
    return out;
}

}  // namespace

TEST_CASE("validator client: post sends v, gameId and a fresh nonce, and returns the verified payload") {
    auto http = std::make_shared<ScriptedHttp>();
    http->reply = [](const HttpRequest& req) {
        return signed_reply(req, kSeedHex, "time", Json::object({{"utcMs", 42}}));
    };
    ValidatorClient client(http, config());
    std::string why;
    CHECK(client.configured(&why));
    const auto a = post_sync(client, "/v1/time", Json::object(), "time");
    const auto b = post_sync(client, "/v1/time", Json::object(), "time");
    REQUIRE_MESSAGE(a.ok, a.message);
    CHECK(a.payload["utcMs"] == 42);
    REQUIRE(http->requests.size() == 2);
    const HttpRequest& first = http->requests[0];
    CHECK(first.method == "POST");
    CHECK(first.url == "https://validator.example.com/v1/time");
    const Json body = Json::parse(first.body);
    CHECK(body["v"] == 1);
    CHECK(body["gameId"] == kGame);
    CHECK(body["nonce"].get<std::string>().size() == 32);
    CHECK(body["nonce"] != Json::parse(http->requests[1].body)["nonce"]);  // fresh for each request
    CHECK(first.maxResponseBytes <= kValidatorMaxAnswerBytes);
}

TEST_CASE("validator client: a missing url, key or allowed host sends nothing and says what to set") {
    auto http = std::make_shared<ScriptedHttp>();
    http->reply = [](const HttpRequest& req) { return signed_reply(req, kSeedHex, "time"); };
    for (const ValidatorClientConfig& c :
         {config(""), config("https://validator.example.com", false), config("http://validator.example.com"),
          config("https://other.example.org")}) {
        ValidatorClient client(http, c);
        std::string why;
        CHECK_FALSE(client.configured(&why));
        CHECK_FALSE(why.empty());
        const auto r = post_sync(client, "/v1/time", Json::object(), "time");
        CHECK_FALSE(r.ok);
        CHECK(r.failure == ValidatorFailure::NotConfigured);
        CHECK_FALSE(r.hint.empty());
    }
    CHECK(http->requests.empty());
    // Plain http is fine on this computer.
    ValidatorClient local(http, config("http://127.0.0.1:8787"));
    CHECK(local.configured());
}

TEST_CASE("validator client: a caller's nonce is checked before anything is sent (bad_nonce)") {
    auto http = std::make_shared<ScriptedHttp>();
    http->reply = [](const HttpRequest& req) { return signed_reply(req, kSeedHex, "time"); };
    ValidatorClient client(http, config());
    const auto post_with = [&](const std::string& nonce) {
        ValidatorResult out;
        bool called = false;
        ValidatorClient::PostLimits limits;
        limits.nonce = nonce;
        client.post(
            "/v1/time", Json::object(), "time",
            [&](ValidatorResult r) {
                out = std::move(r);
                called = true;
            },
            limits);
        REQUIRE(called);
        return out;
    };
    for (const std::string& bad :
         {std::string(15, 'a'), std::string(129, 'a'), std::string(16, 'a') + "+", std::string(16, 'a') + " ",
          std::string(16, 'a') + "/", std::string(16, 'a') + "=", std::string("0123456789abcdef\n")}) {
        INFO(bad);
        const auto r = post_with(bad);
        CHECK_FALSE(r.ok);
        CHECK(r.failure == ValidatorFailure::NotConfigured);
        CHECK(r.code == "bad_nonce");
        CHECK_FALSE(r.hint.empty());
    }
    CHECK(http->requests.empty());
    // The bounds themselves, and the characters of base64url, are accepted and reach the server unchanged.
    for (const std::string& good : {std::string(16, 'a'), std::string(128, 'Z'), std::string("AZaz09-_AZaz09-_")}) {
        INFO(good);
        const auto r = post_with(good);
        CHECK_MESSAGE(r.ok, r.message);
    }
    REQUIRE(http->requests.size() == 3);
    CHECK(Json::parse(http->requests[2].body)["nonce"] == "AZaz09-_AZaz09-_");
}

TEST_CASE("validator client: the key id and the error of an answer that is not verified yet are printable and short") {
    // The key id is the server's word before its signature is checked: it never reaches a message whole.
    Json env = Json::parse(answer(kSeedHex, good_payload()));
    env["keyId"] = std::string("EVIL\x01\x1b[31m ") + std::string(400, 'k');
    const auto r = check(env.dump());
    CHECK_FALSE(r.ok);
    CHECK(r.failure == ValidatorFailure::BadAnswer);
    CHECK(r.message.find("signed by key EVIL??[31m kkkkk...") != std::string::npos);
    CHECK(r.message.find(std::string(40, 'k')) == std::string::npos);
    for (const char c : r.message) CHECK((c >= 0x20 && c < 0x7f));
    // The same for what a failing HTTP client says.
    auto http = std::make_shared<ScriptedHttp>();
    http->reply = [](const HttpRequest&) {
        HttpResponse out;
        out.error = std::string("boom\x1b[2J") + std::string(1000, 'e');
        return out;
    };
    ValidatorClient client(http, config());
    const auto n = post_sync(client, "/v1/time", Json::object(), "time");
    CHECK(n.failure == ValidatorFailure::Network);
    CHECK(n.message.find("boom?[2J") != std::string::npos);
    CHECK(n.message.size() < 500);
    for (const char c : n.message) CHECK((c >= 0x20 && c < 0x7f));
}

TEST_CASE("validator client: no answer or an unsigned 5xx is a network failure; a signed error is a refusal") {
    auto http = std::make_shared<ScriptedHttp>();
    ValidatorClient client(http, config());
    http->reply = [](const HttpRequest&) {
        HttpResponse r;
        r.ok = false;
        r.error = "could not connect to validator.example.com";
        return r;
    };
    auto r = post_sync(client, "/v1/time", Json::object(), "time");
    CHECK(r.failure == ValidatorFailure::Network);
    CHECK(r.message.find("could not connect") != std::string::npos);

    http->reply = [](const HttpRequest&) {
        HttpResponse r;
        r.ok = true;
        r.status = 502;
        r.body = "<html>Bad gateway</html>";
        return r;
    };
    CHECK(post_sync(client, "/v1/time", Json::object(), "time").failure == ValidatorFailure::Network);

    // A 200 that is not an answer of this validator is a bad answer, not a network problem.
    http->reply = [](const HttpRequest&) {
        HttpResponse r;
        r.ok = true;
        r.status = 200;
        r.body = "<html>captive portal</html>";
        return r;
    };
    CHECK(post_sync(client, "/v1/time", Json::object(), "time").failure == ValidatorFailure::BadAnswer);

    http->reply = [](const HttpRequest& req) {
        return signed_reply(
            req, kSeedHex, "error",
            Json::object({{"code", "rate_limited"}, {"message", "Slow down."}, {"hint", "Wait."}, {"retryable", true}}),
            429);
    };
    r = post_sync(client, "/v1/time", Json::object(), "time");
    CHECK(r.failure == ValidatorFailure::Refused);
    CHECK(r.code == "rate_limited");
    CHECK(r.retryable);

    // An answer signed by someone else (a server that is not the game's validator).
    http->reply = [](const HttpRequest& req) { return signed_reply(req, kOtherSeedHex, "time"); };
    CHECK(post_sync(client, "/v1/time", Json::object(), "time").failure == ValidatorFailure::BadAnswer);
}

TEST_CASE("validator client: the purchase gate grants only an entitlement for the very purchase it asked about") {
    auto http = std::make_shared<ScriptedHttp>();
    auto gate = make_validator_purchase_gate(std::make_shared<ValidatorClient>(http, config()));
    PurchaseGateRequest req;
    req.store = "fake";
    req.productId = "gems_100";
    req.storeProductId = "com.studio.gems100";
    req.productType = "consumable";
    req.transactionId = "fake-1";
    req.receipt = "fake-receipt-1";
    req.playerId = "player-7";
    req.integrityToken = "token";
    req.integrityChallenge = "challenge-0123456789";
    const auto ask = [&] {
        PurchaseGateVerdict out;
        bool called = false;
        gate->check(req, [&](PurchaseGateVerdict v) {
            out = std::move(v);
            called = true;
        });
        REQUIRE(called);
        return out;
    };
    using Outcome = PurchaseGateVerdict::Outcome;

    http->reply = [](const HttpRequest& r) {
        return signed_reply(r, kSeedHex, "purchase",
                            Json::object({{"store", "fake"}, {"transactionId", "fake-1"}, {"productId", "gems_100"}}));
    };
    auto v = ask();
    CHECK(v.outcome == Outcome::Granted);
    CHECK(v.entitlement["transactionId"] == "fake-1");
    const Json sent = Json::parse(http->requests.back().body);
    CHECK(sent["store"] == "fake");
    CHECK(sent["productId"] == "gems_100");
    CHECK(sent["storeProductId"] == "com.studio.gems100");
    CHECK(sent["transactionId"] == "fake-1");
    CHECK(sent["receipt"] == "fake-receipt-1");
    CHECK(sent["playerId"] == "player-7");
    CHECK(sent["integrityToken"] == "token");
    CHECK(sent["integrityChallenge"] == "challenge-0123456789");
    CHECK(sent["nonce"] == sent["integrityChallenge"]);  // the server refuses a challenge that is not the request nonce

    // A valid answer for another store is no proof for this one.
    http->reply = [](const HttpRequest& r) {
        return signed_reply(r, kSeedHex, "purchase",
                            Json::object({{"store", "steam"}, {"transactionId", "fake-1"}, {"productId", "gems_100"}}));
    };
    CHECK(ask().outcome == Outcome::Pending);

    // A valid answer for another transaction is no proof for this one.
    http->reply = [](const HttpRequest& r) {
        return signed_reply(r, kSeedHex, "purchase",
                            Json::object({{"store", "fake"}, {"transactionId", "fake-2"}, {"productId", "gems_100"}}));
    };
    v = ask();
    CHECK(v.outcome == Outcome::Pending);
    CHECK(v.code == "bad_answer");
    CHECK(v.entitlement.is_null());

    // A refusal is final, a refusal marked retryable is not, a network failure is not.
    http->reply = [](const HttpRequest& r) {
        return signed_reply(r, kSeedHex, "error", Json::object({{"code", "invalid_receipt"}, {"message", "Nope."}}),
                            403);
    };
    v = ask();
    CHECK(v.outcome == Outcome::Refused);
    CHECK(v.code == "invalid_receipt");
    CHECK(v.message == "Nope.");
    http->reply = [](const HttpRequest& r) {
        return signed_reply(r, kSeedHex, "error",
                            Json::object({{"code", "store_unreachable"}, {"message", "Later."}, {"retryable", true}}),
                            503);
    };
    CHECK(ask().outcome == Outcome::Pending);
    http->reply = [](const HttpRequest&) { return HttpResponse{}; };
    CHECK(ask().outcome == Outcome::Pending);
}

// ---- the whole path: the fake backend, the gate and a validator on an ephemeral port -----------------------------------

namespace {

// A real HTTP client over loopback sockets for the test: each request runs on its own thread, so `done` arrives from another
// thread, as with the system's client.
class LoopbackHttp final : public HttpClient {
public:
    ~LoopbackHttp() override {
        std::lock_guard<std::mutex> lock(mutex_);
        for (auto& t : threads_) t.join();
    }
    std::string name() const override { return "loopback-test"; }
    bool available() const override { return true; }
    void send(HttpRequest request, HttpDone done) override {
        std::lock_guard<std::mutex> lock(mutex_);
        ++sent;
        threads_.emplace_back([request = std::move(request), done = std::move(done)] { done(run(request)); });
    }
    std::atomic<int> sent{0};

private:
    static HttpResponse run(const HttpRequest& request) {
        HttpResponse out;
        const std::string prefix = "http://127.0.0.1:";
        if (request.url.rfind(prefix, 0) != 0) {
            out.error = "the test client only reaches 127.0.0.1";
            return out;
        }
        const std::size_t slash = request.url.find('/', prefix.size());
        const int port = std::atoi(request.url.substr(prefix.size(), slash - prefix.size()).c_str());
        const std::string path = request.url.substr(slash);
        net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(port));
        if (s == net::kNoSocket) {
            out.error = "could not connect to 127.0.0.1:" + std::to_string(port);
            return out;
        }
        net::set_io_timeouts(s, 30000, 30000);
        net::send_all(s, request.method + " " + path +
                             " HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Type: application/json\r\nContent-Length: " +
                             std::to_string(request.body.size()) + "\r\nConnection: close\r\n\r\n" + request.body);
        std::string all;
        char buf[8192];
        std::ptrdiff_t n;
        while ((n = net::recv_some(s, buf, sizeof buf)) > 0) all.append(buf, static_cast<std::size_t>(n));
        net::close_socket(s);
        const std::size_t split = all.find("\r\n\r\n");
        if (split == std::string::npos) {
            out.error = "no answer";
            return out;
        }
        out.ok = true;
        out.status = std::atoi(all.c_str() + 9);
        out.body = all.substr(split + 4);
        return out;
    }
    std::mutex mutex_;
    std::vector<std::thread> threads_;
};

struct EndToEnd {
    testing::TempDir tmp;
    net::SocketRuntime sockets;
    ValidatorServer server;
    std::shared_ptr<LoopbackHttp> http = std::make_shared<LoopbackHttp>();
    PlatformServices ps;

    explicit EndToEnd(bool startServer = true) {
        const std::string config = (tmp.path / "validator.json").string();
        std::ofstream(stdfs::path(config), std::ios::binary) << R"({"fake":{"enabled":true}})";
        if (startServer) start(config);
    }
    void start(const std::string& config, int port = 0) {
        ValidatorOptions o;
        o.dataDir = (tmp.path / "data").string();
        o.configPath = config;
        o.gameId = kGame;
        o.port = port;
        o.env = [](const std::string& name) -> std::string { return name == kPackSigningSeedEnv ? kSeedHex : ""; };
        auto r = server.start(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        url = "http://127.0.0.1:" + std::to_string(server.status().port);
        auto c = load_platform_catalog(Json::parse(R"({
          "validator": { "url": ")" + url + R"(", "timeoutMs": 10000 },
          "purchases": { "validate": true },
          "products": [ { "id": "gems_100", "type": "consumable", "title": "100 gems", "price": 0.99 } ]
        })"));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ValidatorClientConfig vc;
        vc.url = url;
        vc.gameId = kGame;
        vc.hasPublicKey = true;
        vc.publicKey = public_of(kSeedHex);
        vc.network.hosts = {"127.0.0.1"};
        ps.set_catalog(c.value());
        ps.set_network(vc.network);
        ps.set_backend(std::make_unique<FakeBackend>());
        ps.set_purchase_gate(make_validator_purchase_gate(std::make_shared<ValidatorClient>(http, vc)));
    }
    // Runs frames until `count` answers (or events) came; a deadline far above a loopback request is only a safety net.
    std::vector<PlatformAnswer> wait_answers(std::size_t count) {
        std::vector<PlatformAnswer> all;
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (all.size() < count && std::chrono::steady_clock::now() < deadline) {
            ps.frame();
            for (auto& a : ps.take_answers()) all.push_back(std::move(a));
            if (all.size() < count) std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        return all;
    }
    std::vector<PlatformEvent> wait_events(std::size_t count) {
        std::vector<PlatformEvent> all;
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (all.size() < count && std::chrono::steady_clock::now() < deadline) {
            ps.frame();
            for (auto& e : ps.take_events()) all.push_back(std::move(e));
            if (all.size() < count) std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        return all;
    }
    ~EndToEnd() {
        server.stop();
        ps.set_purchase_gate(nullptr);
    }
    std::string url;
};

}  // namespace

TEST_CASE(
    "validator end to end: the grant arrives only after the validator's answer, and a second delivery grants once") {
    EndToEnd e;
    FakeBackend& fake = *e.ps.fake();

    auto r = e.ps.start("purchases.buy", Json::object({{"id", "gems_100"}}));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK_FALSE(r->answer.has_value());  // the fake answered at once; the gate holds that answer back
    CHECK(e.ps.pending() == 1);
    const auto answers = e.wait_answers(1);
    REQUIRE(answers.size() == 1);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    const Json& bought = answers[0].result;
    CHECK(bought["status"] == "purchased");
    CHECK(bought["validated"] == true);
    CHECK(bought["transactionId"] == "fake-1");
    CHECK(bought["entitlement"]["kind"] == "purchase");
    CHECK(bought["entitlement"]["gameId"] == kGame);
    CHECK(bought["entitlement"]["productId"] == "gems_100");
    CHECK(bought["entitlement"]["quantity"] == 1);
    CHECK(bought["entitlement"]["duplicate"] == false);
    CHECK(e.server.status().journalEntries == 1);
    // The journal has what the game sent along: the transaction, and the integrity token the fake backend offers.
    {
        std::ifstream in(stdfs::path(e.server.status().journal), std::ios::binary);
        std::string line;
        REQUIRE(std::getline(in, line));
        const Json grant = Json::parse(line);
        CHECK(grant["transactionId"] == "fake-1");
        CHECK(grant["integrityToken"].is_string());
        CHECK(grant.contains("receipt") == false);
    }

    // The store delivers the same transaction again (an unfinished purchase of an earlier run): one more answer from the validator,
    // the same entitlement, nothing granted twice.
    REQUIRE(fake.emit("purchase", Json::parse(R"({"status":"purchased","productId":"gems_100","transactionId":"fake-1",
                                                   "receipt":"fake-receipt-1"})"))
                .ok());
    const auto events = e.wait_events(1);
    REQUIRE(events.size() == 1);
    CHECK(events[0].data["status"] == "purchased");
    CHECK(events[0].data["validated"] == true);
    CHECK(events[0].data["entitlement"]["duplicate"] == true);
    CHECK(events[0].data["entitlement"]["grantedAt"] == bought["entitlement"]["grantedAt"]);
    CHECK(e.server.status().journalEntries == 1);

    // The game finishes the transaction only now.
    auto fin = e.ps.start("purchases.finish", Json::object({{"transactionId", "fake-1"}}));
    REQUIRE(fin.ok());
    REQUIRE(fin->answer.has_value());
    CHECK(fin->answer->ok);
}

TEST_CASE("validator end to end: a validator that is down leaves the purchase pending and unfinished, and it is "
          "granted when it is back") {
    EndToEnd e;
    const int port = e.server.status().port;
    const std::string config = (e.tmp.path / "validator.json").string();
    e.server.stop();

    auto r = e.ps.start("purchases.buy", Json::object({{"id", "gems_100"}}));
    REQUIRE(r.ok());
    auto answers = e.wait_answers(1);
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["status"] == "pending");
    CHECK(answers[0].result["validated"] == false);
    CHECK_FALSE(answers[0].result["reason"].get<std::string>().empty());
    CHECK(e.ps.fake()->state()["unfinished"].size() == 1);  // the store still holds the transaction
    auto fin = e.ps.start("purchases.finish", Json::object({{"transactionId", "fake-1"}}));
    REQUIRE(fin.ok());
    REQUIRE(fin->answer.has_value());
    CHECK_FALSE(fin->answer->ok);

    // The validator comes back on the same port; the store delivers the transaction again.
    ValidatorOptions o;
    o.dataDir = (e.tmp.path / "data").string();
    o.configPath = config;
    o.gameId = kGame;
    o.port = port;
    o.env = [](const std::string& name) -> std::string { return name == kPackSigningSeedEnv ? kSeedHex : ""; };
    auto started = e.server.start(o);
    if (!started.ok()) return;  // the port was taken by another program in between: nothing more to show
    REQUIRE(e.ps.fake()
                ->emit("purchase", Json::parse(R"({"status":"purchased","productId":"gems_100","transactionId":"fake-1",
                                                           "receipt":"fake-receipt-1"})"))
                .ok());
    const auto events = e.wait_events(1);
    REQUIRE(events.size() == 1);
    CHECK(events[0].data["status"] == "purchased");
    CHECK(events[0].data["validated"] == true);
    CHECK(e.server.status().journalEntries == 1);
}

TEST_CASE("validator end to end: a receipt the checker refuses fails the purchase and grants nothing") {
    EndToEnd e;
    REQUIRE(e.ps.fake()
                ->respond("purchases.buy", Json::parse(R"({"transactionId":"x-1","receipt":"not-a-fake-receipt"})"))
                .ok());
    REQUIRE(e.ps.start("purchases.buy", Json::object({{"id", "gems_100"}})).ok());
    const auto answers = e.wait_answers(1);
    REQUIRE(answers.size() == 1);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.code == "failed");
    CHECK(answers[0].error.message.find("fake backend") != std::string::npos);
    CHECK(e.server.status().journalEntries == 0);
}

// ---- the validator as a clock source (game.today({ source: "validator" }), engine/runtime/validator_clock.h)

namespace {

std::shared_ptr<ValidatorClient> time_client(const std::shared_ptr<HttpClient>& http, const std::string& url) {
    ValidatorClientConfig vc;
    vc.url = url;
    vc.gameId = kGame;
    vc.hasPublicKey = true;
    vc.publicKey = public_of(kSeedHex);
    vc.network.hosts = {"127.0.0.1"};
    return std::make_shared<ValidatorClient>(http, vc);
}

ValidatorTimeReading read_until_not_pending(ValidatorTimeSource& source) {
    // A deadline far above a loopback request: only a safety net.
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(60);
    ValidatorTimeReading r = source.read();
    while (r.state == ValidatorTimeReading::State::Pending && std::chrono::steady_clock::now() < deadline) {
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
        r = source.read();
    }
    return r;
}

}  // namespace

TEST_CASE("validator time source: the signed time of the server arrives, then advances with the monotonic clock") {
    EndToEnd e;
    auto mono = std::make_shared<std::atomic<std::int64_t>>(5000);
    ValidatorTimeSource source(time_client(e.http, e.url), [mono] { return mono->load(); });

    const ValidatorTimeReading first = read_until_not_pending(source);
    REQUIRE_MESSAGE(first.state == ValidatorTimeReading::State::Ok, first.message);
    const std::int64_t nowMs =
        std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::system_clock::now().time_since_epoch())
            .count();
    CHECK(std::llabs(first.utcMs - nowMs) < 10LL * 60 * 1000);  // the validator runs on this machine: the same clock

    mono->fetch_add(10800);  // 10.8 s of the monotonic clock
    const ValidatorTimeReading later = source.read();
    CHECK(later.state == ValidatorTimeReading::State::Ok);
    CHECK(later.utcMs - first.utcMs == 10800);
    CHECK(e.http->sent == 1);  // the refresh interval (an hour) has not passed: one request

    mono->fetch_add(kValidatorTimeRefreshMs);  // an hour later it asks again, and keeps answering meanwhile
    const ValidatorTimeReading refresh = source.read();
    CHECK(refresh.state == ValidatorTimeReading::State::Ok);
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(60);
    while (e.http->sent < 2 && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    CHECK(e.http->sent == 2);
}

TEST_CASE("validator time source: a validator that is down is Unavailable with a message, and it is asked again after "
          "the retry time") {
    EndToEnd e(false);
    auto mono = std::make_shared<std::atomic<std::int64_t>>(0);
    // Port 1 on loopback: nothing listens there.
    ValidatorTimeSource source(time_client(e.http, "http://127.0.0.1:1"), [mono] { return mono->load(); });

    const ValidatorTimeReading first = read_until_not_pending(source);
    CHECK(first.state == ValidatorTimeReading::State::Unavailable);
    CHECK_FALSE(first.message.empty());
    CHECK(e.http->sent == 1);

    CHECK(source.read().state == ValidatorTimeReading::State::Unavailable);  // inside the retry time: no new request
    CHECK(e.http->sent == 1);

    mono->fetch_add(kValidatorTimeRetryMs);
    source.read();
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(60);
    while (e.http->sent < 2 && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    CHECK(e.http->sent == 2);
}
