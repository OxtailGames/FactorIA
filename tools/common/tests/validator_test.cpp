// platform.serve_validator: the routes, the journal, the signed answers and the limits. Most cases call ValidatorApp::handle (no
// socket); one case runs the server on an ephemeral port and one runs the command. Nothing waits on a fixed sleep.
#include <doctest.h>

#include <chrono>

#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/hash.h"
#include "fa/runtime/validator_client.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/net.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_journal.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// RFC 8032 test 1: a seed and its public key.
constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kPublicHex = "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a";
constexpr const char* kGame = "com.example.validatortest";

ExportEnvLookup test_env() {
    return [](const std::string& name) -> std::string { return name == kPackSigningSeedEnv ? kSeedHex : ""; };
}

crypto::Ed25519PublicKey public_key() {
    auto k = crypto::public_key_from_hex(kPublicHex);
    REQUIRE(k.ok());
    return *k;
}

std::string nonce_of(int n) { return "nonce-0000000000" + std::to_string(1000 + n); }

void write_text(const stdfs::path& p, const std::string& text) {
    std::ofstream out(p, std::ios::binary);
    out << text;
}

struct Fixture {
    testing::TempDir tmp;
    std::string config = (tmp.path / "validator.json").string();
    std::int64_t now = 1'700'000'000'000;

    Fixture() { write_text(config, R"({"fake":{"enabled":true}})"); }

    ValidatorOptions options() const {
        ValidatorOptions o;
        o.dataDir = (tmp.path / "data").string();
        o.configPath = config;
        o.gameId = kGame;
        o.env = test_env();
        o.nowMs = [this] { return now; };
        return o;
    }
    std::unique_ptr<ValidatorApp> app(ValidatorOptions o, std::vector<std::string>* warnings = nullptr) {
        auto r = ValidatorApp::create(o, warnings);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        return std::move(*r);
    }
    std::unique_ptr<ValidatorApp> app() { return app(options()); }
};

Json base_body(const std::string& nonce) { return Json::object({{"v", 1}, {"gameId", kGame}, {"nonce", nonce}}); }

Json purchase_body(const std::string& nonce, const std::string& transaction, const std::string& product = "coins100",
                   const std::string& receipt = "fake-receipt-1") {
    Json b = base_body(nonce);
    b["store"] = "fake";
    b["productId"] = product;
    b["transactionId"] = transaction;
    b["receipt"] = receipt;
    b["productType"] = "consumable";
    return b;
}

ValidatorResponse post(ValidatorApp& app, const std::string& path, const Json& body,
                       const std::string& peer = "10.0.0.1", std::int64_t mono = 0) {
    return app.handle("POST", path, body.dump(), peer, mono);
}

ValidatorResult verify(const ValidatorResponse& r, const std::string& kind, const std::string& nonce) {
    return validator_verify_answer(r.body, public_key(), kind, nonce, kGame);
}

}  // namespace

TEST_CASE("validator: GET /v1/health says who answers, not signed") {
    Fixture f;
    auto app = f.app();
    const auto r = app->handle("GET", "/v1/health", "", "10.0.0.1", 0);
    CHECK(r.status == 200);
    const Json j = Json::parse(r.body);
    CHECK(j["ok"] == true);
    CHECK(j["gameId"] == kGame);
    CHECK(j["keyId"] == crypto::hex_encode(crypto::key_id_of(public_key())));
    REQUIRE(j["stores"].is_array());
    CHECK(j["stores"][0] == "fake");
    CHECK(j.contains("payload") == false);
}

TEST_CASE("validator: POST /v1/time answers the server's UTC clock, signed") {
    Fixture f;
    auto app = f.app();
    const auto r = post(*app, "/v1/time", base_body(nonce_of(1)));
    REQUIRE(r.status == 200);
    const auto v = verify(r, "time", nonce_of(1));
    REQUIRE_MESSAGE(v.ok, v.message);
    CHECK(v.payload["utcMs"] == f.now);
    CHECK(v.payload["issuedAt"] == f.now);
    CHECK(v.payload["gameId"] == kGame);
}

TEST_CASE("validator: unknown path is 404 and a wrong method is 405 with Allow") {
    Fixture f;
    auto app = f.app();
    const auto missing = app->handle("GET", "/v1/helth", "", "10.0.0.1", 0);
    CHECK(missing.status == 404);
    CHECK(missing.body.find("/v1/health") != std::string::npos);  // did you mean
    const auto wrong = app->handle("GET", "/v1/purchase", "", "10.0.0.1", 0);
    CHECK(wrong.status == 405);
    bool allow = false;
    for (const auto& h : wrong.headers) allow = allow || (h.first == "Allow" && h.second == "POST");
    CHECK(allow);
}

TEST_CASE("validator: a request the common rules refuse is a 400, signed when it has a nonce") {
    Fixture f;
    auto app = f.app();
    // Not JSON: nothing to sign with, a plain error.
    auto r = app->handle("POST", "/v1/time", "not json", "10.0.0.1", 0);
    CHECK(r.status == 400);
    CHECK(Json::parse(r.body).contains("error"));
    // Another game: signed, so the game knows it is a refusal and not a broken network.
    Json wrong = base_body(nonce_of(2));
    wrong["gameId"] = "com.example.other";
    r = post(*app, "/v1/time", wrong);
    CHECK(r.status == 400);
    auto v = verify(r, "time", nonce_of(2));
    CHECK_FALSE(v.ok);
    CHECK(v.failure == ValidatorFailure::Refused);
    CHECK(v.code == "wrong_game");
    // No version.
    Json noV = base_body(nonce_of(3));
    noV.erase("v");
    r = post(*app, "/v1/time", noV);
    CHECK(r.status == 400);
    // A nonce that is too short.
    Json shortNonce = base_body("abc");
    r = post(*app, "/v1/time", shortNonce);
    CHECK(r.status == 400);
    CHECK(Json::parse(r.body).contains("error"));
}

TEST_CASE("validator: the signature is over the domain line plus the exact payload bytes") {
    Fixture f;
    auto app = f.app();
    const auto r = post(*app, "/v1/time", base_body(nonce_of(4)));
    const Json envelope = Json::parse(r.body);
    CHECK(envelope["v"] == 1);
    const std::string payload = envelope["payload"].get<std::string>();
    CHECK(envelope["keyId"] == crypto::hex_encode(crypto::key_id_of(public_key())));
    const std::string sigHex = envelope["sig"].get<std::string>();
    REQUIRE(sigHex.size() == 128);
    crypto::Ed25519Signature sig{};
    for (std::size_t i = 0; i < sig.size(); ++i)
        sig[i] = static_cast<std::uint8_t>(std::stoi(sigHex.substr(i * 2, 2), nullptr, 16));
    const std::string signed_ = std::string("factoria.validator.v1\n") + payload;
    const auto bytes = [](const std::string& s) {
        return crypto::ByteView(reinterpret_cast<const std::uint8_t*>(s.data()), s.size());
    };
    CHECK(crypto::ed25519_verify(public_key(), bytes(signed_), sig));
    // One byte of the payload, or no domain line, and it no longer verifies.
    std::string tampered = signed_;
    tampered.back() = tampered.back() == '}' ? ' ' : '}';
    CHECK_FALSE(crypto::ed25519_verify(public_key(), bytes(tampered), sig));
    CHECK_FALSE(crypto::ed25519_verify(public_key(), bytes(payload), sig));
    // The payload is JSON text with the four fields every answer has.
    const Json p = Json::parse(payload);
    CHECK(p["kind"] == "time");
    CHECK(p["gameId"] == kGame);
    CHECK(p["nonce"] == nonce_of(4));
    CHECK(p["issuedAt"] == f.now);
}

TEST_CASE("validator: an error is signed too, with code, message and hint") {
    Fixture f;
    auto app = f.app();
    Json b = purchase_body(nonce_of(5), "fake-1", "coins100", "not-a-fake-receipt");
    const auto r = post(*app, "/v1/purchase", b);
    CHECK(r.status == 403);
    const auto v = verify(r, "purchase", nonce_of(5));
    CHECK_FALSE(v.ok);
    CHECK(v.failure == ValidatorFailure::Refused);
    CHECK(v.code == "invalid_receipt");
    CHECK_FALSE(v.message.empty());
    CHECK_FALSE(v.hint.empty());
    CHECK_FALSE(v.retryable);
    // Nothing was granted.
    CHECK(app->journal().size() == 0);
}

TEST_CASE("validator: a purchase is granted, answered signed and a second request with the same transaction answers "
          "the same entitlement") {
    Fixture f;
    auto app = f.app();
    const auto first = post(*app, "/v1/purchase", purchase_body(nonce_of(6), "fake-1"));
    REQUIRE(first.status == 200);
    const auto v1 = verify(first, "purchase", nonce_of(6));
    REQUIRE_MESSAGE(v1.ok, v1.message);
    CHECK(v1.payload["transactionId"] == "fake-1");
    CHECK(v1.payload["productId"] == "coins100");
    CHECK(v1.payload["store"] == "fake");
    CHECK(v1.payload["type"] == "consumable");
    CHECK(v1.payload["duplicate"] == false);
    CHECK(app->journal().size() == 1);

    f.now += 5000;
    const auto again = post(*app, "/v1/purchase", purchase_body(nonce_of(7), "fake-1"));
    REQUIRE(again.status == 200);
    const auto v2 = verify(again, "purchase", nonce_of(7));
    REQUIRE_MESSAGE(v2.ok, v2.message);
    CHECK(v2.payload["duplicate"] == true);
    CHECK(v2.payload["grantedAt"] == v1.payload["grantedAt"]);  // the first grant's time: nothing new was written
    CHECK(app->journal().size() == 1);

    // The same transaction for another product is a refusal, not a second grant.
    const auto other = post(*app, "/v1/purchase", purchase_body(nonce_of(8), "fake-1", "gems5"));
    CHECK(other.status == 409);
    const auto v3 = verify(other, "purchase", nonce_of(8));
    CHECK(v3.code == "transaction_mismatch");
    CHECK(app->journal().size() == 1);

    // A request that knows nothing of the first purchase (another receipt) is judged by the store first: a wrong receipt is a bad
    // receipt, and does not tell the sender that the transaction id exists. Only a valid receipt for another product meets the 409.
    const auto wrong = post(*app, "/v1/purchase", purchase_body(nonce_of(9), "fake-1", "gems5", "not-a-fake-receipt"));
    CHECK(wrong.status == 403);
    CHECK(verify(wrong, "purchase", nonce_of(9)).code == "invalid_receipt");
    const auto valid = post(*app, "/v1/purchase", purchase_body(nonce_of(10), "fake-1", "gems5", "fake-receipt-2"));
    CHECK(valid.status == 409);
    CHECK(verify(valid, "purchase", nonce_of(10)).code == "transaction_mismatch");
    CHECK(app->journal().size() == 1);
}

TEST_CASE("validator: the journal is one JSON line per grant and survives a restart") {
    Fixture f;
    std::string journalPath;
    {
        auto app = f.app();
        journalPath = app->journal().path();
        REQUIRE(post(*app, "/v1/purchase", purchase_body(nonce_of(9), "fake-10")).status == 200);
        REQUIRE(post(*app, "/v1/purchase", purchase_body(nonce_of(10), "fake-11")).status == 200);
    }
    std::ifstream in(stdfs::path(journalPath), std::ios::binary);
    std::string line;
    int lines = 0;
    while (std::getline(in, line)) {
        if (line.empty()) continue;
        ++lines;
        CHECK(Json::parse(line).contains("transactionId"));
    }
    CHECK(lines == 2);

    std::vector<std::string> warnings;
    auto app = f.app(f.options(), &warnings);
    CHECK(app->journal().size() == 2);
    const auto r = post(*app, "/v1/purchase", purchase_body(nonce_of(11), "fake-10"));
    const auto v = verify(r, "purchase", nonce_of(11));
    REQUIRE_MESSAGE(v.ok, v.message);
    CHECK(v.payload["duplicate"] == true);
    CHECK(app->journal().size() == 2);
}

TEST_CASE(
    "validator: a torn last line of the journal is skipped with a warning and the next grant starts on a new line") {
    Fixture f;
    std::string journalPath;
    {
        auto app = f.app();
        journalPath = app->journal().path();
        REQUIRE(post(*app, "/v1/purchase", purchase_body(nonce_of(12), "fake-20")).status == 200);
    }
    {
        std::ofstream out(stdfs::path(journalPath), std::ios::binary | std::ios::app);
        out << R"({"store":"fake","transactionId":"fake-21","prod)";  // a crash in the middle of a write
    }
    std::vector<std::string> warnings;
    auto app = f.app(f.options(), &warnings);
    CHECK(app->journal().size() == 1);
    bool warned = false;
    for (const auto& w : warnings) warned = warned || w.find("line 2") != std::string::npos;
    CHECK_MESSAGE(warned, "no warning names line 2");
    REQUIRE(post(*app, "/v1/purchase", purchase_body(nonce_of(13), "fake-22")).status == 200);
    app.reset();
    std::vector<std::string> again;
    auto reopened = f.app(f.options(), &again);
    CHECK(reopened->journal().size() == 2);  // fake-20 and fake-22; the torn line stays apart
    CHECK(reopened->journal().find("fake", "fake-22").has_value());
    CHECK_FALSE(reopened->journal().find("fake", "fake-21").has_value());
}

TEST_CASE("validator: the fake checker is refused unless validator.json enables it") {
    Fixture f;
    // Not enabled.
    write_text(f.config, R"({"fake":{"enabled":false}})");
    {
        auto app = f.app();
        const auto r = post(*app, "/v1/purchase", purchase_body(nonce_of(14), "fake-30"));
        CHECK(r.status == 403);
        const auto v = verify(r, "purchase", nonce_of(14));
        CHECK(v.code == "store_disabled");
        CHECK(v.hint.find("enabled") != std::string::npos);
        CHECK(app->journal().size() == 0);
    }
    // No section at all.
    write_text(f.config, "{}");
    {
        auto app = f.app();
        const auto r = post(*app, "/v1/purchase", purchase_body(nonce_of(15), "fake-31"));
        CHECK(r.status == 403);
        CHECK(verify(r, "purchase", nonce_of(15)).code == "store_not_configured");
    }
    // No config file at all.
    {
        ValidatorOptions o = f.options();
        o.configPath.clear();
        auto app = f.app(o);
        const auto r = post(*app, "/v1/purchase", purchase_body(nonce_of(16), "fake-32"));
        CHECK(verify(r, "purchase", nonce_of(16)).code == "store_not_configured");
    }
}

TEST_CASE("validator: an unknown section or key of validator.json is an error with did you mean") {
    ValidatorCheckers checkers;
    register_fake_checker(checkers);
    auto r = parse_validator_config(R"({"fak":{"enabled":true}})", "validator.json", checkers);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/fak") != std::string::npos);
    CHECK(r.error().message.find("validator.json") != std::string::npos);
    CHECK(r.error().hint.find("fake") != std::string::npos);

    ValidatorCheckers keys;
    register_fake_checker(keys);
    r = parse_validator_config(R"({"fake":{"enable":true}})", "validator.json", keys);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/fake/enable") != std::string::npos);
    CHECK(r.error().hint.find("enabled") != std::string::npos);

    ValidatorCheckers types;
    register_fake_checker(types);
    r = parse_validator_config(R"({"fake":{"enabled":"yes"}})", "validator.json", types);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/fake/enabled") != std::string::npos);

    ValidatorCheckers notObject;
    register_fake_checker(notObject);
    CHECK_FALSE(parse_validator_config("[1]", "validator.json", notObject).ok());

    ValidatorCheckers good;
    register_fake_checker(good);
    CHECK(parse_validator_config(R"({"fake":{"enabled":true}})", "validator.json", good).ok());
    CHECK(good.installed() == std::vector<std::string>{"fake"});
}

TEST_CASE("validator: the server does not start without a key or a game, and says how to fix it") {
    Fixture f;
    ValidatorOptions o = f.options();
    o.env = [](const std::string&) { return std::string(); };
    auto r = ValidatorApp::create(o, nullptr);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find(kPackSigningSeedEnv) != std::string::npos);

    o = f.options();
    o.gameId.clear();
    r = ValidatorApp::create(o, nullptr);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().hint.find("gameId") != std::string::npos);

    o = f.options();
    o.dataDir.clear();
    CHECK_FALSE(ValidatorApp::create(o, nullptr).ok());
}

TEST_CASE("validator: the rate limit is a count per address and window, signed and retryable") {
    Fixture f;
    ValidatorOptions o = f.options();
    o.rateLimit = 3;
    o.rateWindowMs = 60000;
    auto app = f.app(o);
    for (int i = 0; i < 3; ++i)
        CHECK(post(*app, "/v1/time", base_body(nonce_of(20 + i)), "10.0.0.1", 1000 + i).status == 200);
    const auto limited = post(*app, "/v1/time", base_body(nonce_of(30)), "10.0.0.1", 1010);
    CHECK(limited.status == 429);
    const auto v = verify(limited, "time", nonce_of(30));
    CHECK(v.failure == ValidatorFailure::Refused);
    CHECK(v.code == "rate_limited");
    CHECK(v.retryable);
    bool retryAfter = false;
    for (const auto& h : limited.headers) retryAfter = retryAfter || h.first == "Retry-After";
    CHECK(retryAfter);
    CHECK(app->rate_limited() == 1);
    // Another address has its own count; the window ending gives the first one a new count.
    CHECK(post(*app, "/v1/time", base_body(nonce_of(31)), "10.0.0.2", 1011).status == 200);
    CHECK(post(*app, "/v1/time", base_body(nonce_of(32)), "10.0.0.1", 1000 + 60001).status == 200);
}

TEST_CASE("validator: the rate limiter remembers a bounded number of addresses") {
    ValidatorRateLimiter limiter(2, 1000, 3);
    int retry = 0;
    CHECK(limiter.allow("a", 0, &retry));
    CHECK(limiter.allow("b", 0));
    CHECK(limiter.allow("c", 0));
    CHECK(limiter.addresses() == 3);
    // A fourth address inside the same window is not remembered: it waits for the window to end.
    CHECK_FALSE(limiter.allow("d", 10, &retry));
    CHECK(retry >= 1);
    CHECK(limiter.addresses() == 3);
    CHECK(limiter.allow("a", 20));
    CHECK_FALSE(limiter.allow("a", 30));
    // When the windows ended the table makes room again.
    CHECK(limiter.allow("d", 5000));
    CHECK(limiter.addresses() <= 3);
}

TEST_CASE("net: listen_tcp_on binds a host and a port and peer_address names the other end") {
    net::SocketRuntime sockets;
    auto l = net::listen_tcp_on("127.0.0.1", 0);
    REQUIRE_MESSAGE(l.ok(), (l.ok() ? "" : l.error().to_string()));
    CHECK(l->port != 0);
    net::Socket c = net::connect_loopback(l->port);
    REQUIRE(c != net::kNoSocket);
    net::Socket s = net::accept_connection(l->socket);
    REQUIRE(s != net::kNoSocket);
    CHECK(net::peer_address(s) == "127.0.0.1");
    net::close_socket(s);
    net::close_socket(c);
    // The same port again is refused and the error says which call failed.
    auto busy = net::listen_tcp_on("127.0.0.1", l->port);
    CHECK_FALSE(busy.ok());
    net::close_socket(l->socket);
    CHECK_FALSE(net::listen_tcp_on("not an address", 0).ok());
    CHECK_FALSE(net::listen_tcp_on("127.0.0.1", 70000).ok());
}

namespace {

struct Reply {
    int status = 0;
    std::string head, body;
};

Reply raw_request(int port, const std::string& request) {
    Reply r;
    net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(port));
    if (s == net::kNoSocket) return r;
    net::set_io_timeouts(s, 30000, 30000);
    net::send_all(s, request);
    std::string all;
    char buf[8192];
    std::ptrdiff_t n;
    while ((n = net::recv_some(s, buf, sizeof(buf))) > 0) all.append(buf, static_cast<std::size_t>(n));
    net::close_socket(s);
    const std::size_t split = all.find("\r\n\r\n");
    if (split == std::string::npos) return r;
    r.head = all.substr(0, split);
    r.body = all.substr(split + 4);
    if (r.head.size() > 12) r.status = std::atoi(r.head.c_str() + 9);
    return r;
}

Reply http_post(int port, const std::string& path, const std::string& body) {
    return raw_request(port, "POST " + path +
                                 " HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Type: application/json\r\nContent-Length: " +
                                 std::to_string(body.size()) + "\r\nConnection: close\r\n\r\n" + body);
}

}  // namespace

TEST_CASE("validator server: a client that trickles the large body of /v1/score is dropped, not served for the whole "
          "deadline") {
    Fixture f;
    net::SocketRuntime sockets;
    ValidatorServer server;
    auto st = server.start(f.options());
    REQUIRE_MESSAGE(st.ok(), (st.ok() ? "" : st.error().to_string()));
    net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(server.status().port));
    REQUIRE(s != net::kNoSocket);
    net::set_io_timeouts(s, 400, 5000);
    const auto t0 = std::chrono::steady_clock::now();
    REQUIRE(
        net::send_all(s, "POST /v1/score HTTP/1.1\r\nHost: x\r\nContent-Length: 100000\r\nConnection: close\r\n\r\n{"));
    bool dropped = false;
    char buf[256];
    for (int i = 0; i < 30 && !dropped; ++i) {  // one byte per ~0.4 s: far under 8 KB/s
        if (!net::send_all(s, "x")) {
            dropped = true;
            break;
        }
        dropped = net::recv_some(s, buf, sizeof buf) >= 0;  // 0: closed; a negative number is this recv's own timeout
    }
    const double seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    net::close_socket(s);
    CHECK(dropped);
    CHECK(seconds < 10.0);  // not the 60 s deadline
    server.stop();
}

TEST_CASE("validator server: answers over a socket, caps the body at 64 KB and stops") {
    Fixture f;
    net::SocketRuntime sockets;
    ValidatorServer server;
    auto st = server.start(f.options());
    REQUIRE_MESSAGE(st.ok(), (st.ok() ? "" : st.error().to_string()));
    const ValidatorStatus status = server.status();
    REQUIRE(status.running);
    CHECK(status.port != 0);
    CHECK(status.gameId == kGame);
    CHECK(status.publicKey == kPublicHex);
    CHECK(status.url == "http://127.0.0.1:" + std::to_string(status.port));
    CHECK(status.stores == std::vector<std::string>{"fake"});

    const Reply health = raw_request(status.port, "GET /v1/health HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n");
    CHECK(health.status == 200);
    CHECK(Json::parse(health.body)["gameId"] == kGame);

    const Reply time = http_post(status.port, "/v1/time", base_body(nonce_of(40)).dump());
    REQUIRE(time.status == 200);
    CHECK(validator_verify_answer(time.body, public_key(), "time", nonce_of(40), kGame).ok);

    const Reply bought = http_post(status.port, "/v1/purchase", purchase_body(nonce_of(41), "fake-40").dump());
    REQUIRE(bought.status == 200);
    CHECK(validator_verify_answer(bought.body, public_key(), "purchase", nonce_of(41), kGame).ok);

    // The body cap is a count of bytes: a Content-Length above it is refused before the body is read.
    const Reply big =
        raw_request(status.port, "POST /v1/time HTTP/1.1\r\nHost: x\r\nContent-Length: " +
                                     std::to_string(kValidatorMaxBodyBytes + 1) + "\r\nConnection: close\r\n\r\n");
    CHECK(big.status == 413);
    // Exactly the cap is still read (and then refused by its content, not its size).
    Json pad = base_body(nonce_of(42));
    std::string padded = pad.dump();
    padded.insert(padded.size() - 1,
                  ",\"pad\":\"" + std::string(kValidatorMaxBodyBytes - padded.size() - 10, 'x') + "\"");
    REQUIRE(padded.size() <= kValidatorMaxBodyBytes);
    CHECK(http_post(status.port, "/v1/time", padded).status == 200);

    // 405 for a method the server does not speak.
    CHECK(raw_request(status.port, "DELETE /v1/time HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n").status == 405);

    server.stop();
    CHECK_FALSE(server.running());
    CHECK(raw_request(status.port, "GET /v1/health HTTP/1.1\r\nHost: x\r\n\r\n").status == 0);
}

TEST_CASE("platform.serve_validator: starts, reports the status and stops; a start that cannot work says why") {
    Fixture f;
    net::SocketRuntime sockets;
    CommandRegistry registry;
    register_validator_commands(registry, "");

    Json args = Json::object({{"port", 0}, {"dataDir", f.options().dataDir}, {"config", f.config}, {"gameId", kGame}});
    // The key comes from the process environment: this test cannot set it, so a start without it must say so.
    const bool hasEnvKey = std::getenv(kPackSigningSeedEnv) != nullptr;
    if (!hasEnvKey) {
        const auto r = registry.call("platform.serve_validator", args);
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find(kPackSigningSeedEnv) != std::string::npos);
    }
    // No dataDir: the error names it.
    const auto noData = registry.call("platform.serve_validator", Json::object({{"gameId", kGame}}));
    REQUIRE_FALSE(noData.ok);
    CHECK(noData.error.dump().find("dataDir") != std::string::npos);

    const auto stop = registry.call("platform.serve_validator", Json::object({{"stop", true}}));
    REQUIRE(stop.ok);
    CHECK(stop.result["running"] == false);
    validator_shutdown();
}

// ---- the review's round: receipts behind duplicates, the address behind a proxy, restarts ----

TEST_CASE("validator: a granted transaction answers again only for the receipt it was granted with") {
    Fixture f;
    auto app = f.app();
    const auto first = post(*app, "/v1/purchase", purchase_body(nonce_of(50), "fake-7", "coins100", "fake-receipt-7"));
    REQUIRE(first.status == 200);
    const auto granted = verify(first, "purchase", nonce_of(50));
    REQUIRE(granted.ok);

    // The same receipt: the stored answer, nothing written.
    const auto same =
        verify(post(*app, "/v1/purchase", purchase_body(nonce_of(51), "fake-7", "coins100", "fake-receipt-7")),
               "purchase", nonce_of(51));
    REQUIRE_MESSAGE(same.ok, same.message);
    CHECK(same.payload["duplicate"] == true);
    CHECK(same.payload["grantedAt"] == granted.payload["grantedAt"]);

    // The id of a transaction alone is not a proof: another receipt that the checker refuses gets no entitlement...
    const auto forged = post(*app, "/v1/purchase", purchase_body(nonce_of(52), "fake-7", "coins100", "guessed-the-id"));
    CHECK(forged.status == 403);
    const auto refused = verify(forged, "purchase", nonce_of(52));
    CHECK(refused.failure == ValidatorFailure::Refused);
    CHECK(refused.code == "invalid_receipt");
    // ... and so does no receipt at all.
    CHECK(post(*app, "/v1/purchase", purchase_body(nonce_of(53), "fake-7", "coins100", "")).status == 403);

    // Another receipt that the store accepts is looked at by the checker and answers the old record: still one grant.
    const auto other =
        verify(post(*app, "/v1/purchase", purchase_body(nonce_of(54), "fake-7", "coins100", "fake-receipt-99")),
               "purchase", nonce_of(54));
    REQUIRE_MESSAGE(other.ok, other.message);
    CHECK(other.payload["duplicate"] == true);
    CHECK(app->journal().size() == 1);
}

TEST_CASE("validator: the journal keeps a hash of the receipt, never the receipt, and a reload keeps it") {
    Fixture f;
    std::string journalPath;
    {
        auto app = f.app();
        journalPath = app->journal().path();
        REQUIRE(
            post(*app, "/v1/purchase", purchase_body(nonce_of(55), "fake-8", "coins100", "fake-receipt-8")).status ==
            200);
    }
    std::ifstream in(stdfs::path(journalPath), std::ios::binary);
    std::string line;
    REQUIRE(std::getline(in, line));
    const Json grant = Json::parse(line);
    CHECK(grant["receiptHash"] == sha256_hex(std::string("fake-receipt-8")));
    CHECK(line.find("fake-receipt-8") == std::string::npos);
    CHECK(grant.contains("receipt") == false);

    auto app = f.app();  // reloaded
    CHECK(app->journal().find("fake", "fake-8")->receiptHash == sha256_hex(std::string("fake-receipt-8")));
    CHECK(post(*app, "/v1/purchase", purchase_body(nonce_of(56), "fake-8", "coins100", "wrong")).status == 403);
    const auto same =
        verify(post(*app, "/v1/purchase", purchase_body(nonce_of(57), "fake-8", "coins100", "fake-receipt-8")),
               "purchase", nonce_of(57));
    REQUIRE(same.ok);
    CHECK(same.payload["duplicate"] == true);
}

#ifndef _WIN32
TEST_CASE("validator: grants.jsonl is readable by its owner only") {
    Fixture f;
    auto app = f.app();
    const auto perms = stdfs::status(stdfs::path(app->journal().path())).permissions();
    CHECK((perms & (stdfs::perms::group_all | stdfs::perms::others_all)) == stdfs::perms::none);
}
#endif

TEST_CASE("validator: behind a trusted proxy each forwarded address has its own rate window; a forged header from "
          "anyone else is ignored") {
    Fixture f;
    ValidatorOptions o = f.options();
    o.rateLimit = 2;
    auto app = f.app(o);
    const auto post_from = [&](const std::string& peer, const std::string& forwarded, int n,
                               const std::string& realIp = {}) {
        return app->handle("POST", "/v1/time", base_body(nonce_of(n)).dump(), peer, 1000, forwarded, realIp).status;
    };
    // The terminator on this machine: two players behind it, two requests each.
    CHECK(post_from("127.0.0.1", "203.0.113.5", 60) == 200);
    CHECK(post_from("127.0.0.1", "203.0.113.5", 61) == 200);
    CHECK(post_from("127.0.0.1", "203.0.113.5", 62) == 429);
    CHECK(post_from("127.0.0.1", "203.0.113.6", 63) == 200);
    CHECK(post_from("127.0.0.1", "", 64, "203.0.113.7") == 200);  // X-Real-IP when there is no X-Forwarded-For
    // The right-most entry that is not a proxy is the one the proxy saw; what the client wrote to its left is its own claim.
    CHECK(app->client_address("127.0.0.1", "1.1.1.1, 203.0.113.5, 127.0.0.1", "") == "203.0.113.5");
    CHECK(app->client_address("127.0.0.1", "garbage", "") == "127.0.0.1");
    CHECK(app->client_address("127.0.0.1", "", "") == "127.0.0.1");
    // A balancer that writes ip:port: the port is not part of the address (each connection has its own, so it would be
    // a new rate bucket every time).
    CHECK(app->client_address("127.0.0.1", "203.0.113.5:49152", "") == "203.0.113.5");
    CHECK(app->client_address("127.0.0.1", "", "203.0.113.5:49153") == "203.0.113.5");
    // A peer that is not a proxy cannot choose its address.
    CHECK(app->client_address("198.51.100.9", "203.0.113.99", "203.0.113.98") == "198.51.100.9");
    CHECK(post_from("198.51.100.9", "10.9.9.1", 65) == 200);
    CHECK(post_from("198.51.100.9", "10.9.9.2", 66) == 200);
    CHECK(post_from("198.51.100.9", "10.9.9.3", 67) ==
          429);  // one bucket for the peer: the forged headers changed nothing
}

TEST_CASE("validator: a ceiling for all addresses together stops a flood from many addresses") {
    Fixture f;
    ValidatorOptions o = f.options();
    o.globalRateLimit = 5;
    auto app = f.app(o);
    int ok = 0, limited = 0;
    for (int i = 0; i < 8; ++i) {
        const auto r = app->handle("POST", "/v1/time", base_body(nonce_of(70 + i)).dump(), "127.0.0.1", 1000,
                                   "198.51.100." + std::to_string(i + 1), "");
        (r.status == 200 ? ok : limited) += 1;
    }
    CHECK(ok == 5);
    CHECK(limited == 3);
    // The window ends: counting starts again.
    CHECK(app->handle("POST", "/v1/time", base_body(nonce_of(80)).dump(), "127.0.0.1", 1000 + 60001, "198.51.100.1", "")
              .status == 200);
}

TEST_CASE(
    "validator.json: the server section sets the trusted proxies and the global ceiling, and its mistakes say where") {
    Fixture f;
    write_text(
        f.config,
        R"({"fake":{"enabled":true},"server":{"trustedProxies":["10.0.0.0/8","192.168.1.5"],"globalRateLimit":50}})");
    auto app = f.app();
    // 127.0.0.1 is no longer a proxy: a header from it is ignored; 10.x is.
    CHECK(app->client_address("127.0.0.1", "203.0.113.5", "") == "127.0.0.1");
    CHECK(app->client_address("10.2.3.4", "203.0.113.5", "") == "203.0.113.5");
    CHECK(app->client_address("192.168.1.5", "203.0.113.5", "") == "203.0.113.5");
    CHECK(app->client_address("192.168.1.6", "203.0.113.5", "") == "192.168.1.6");
    CHECK(app->options().globalRateLimit == 50);

    const auto bad = [&](const std::string& text) {
        write_text(f.config, text);
        auto r = ValidatorApp::create(f.options(), nullptr);
        REQUIRE_FALSE(r.ok());
        return r.error().message + " " + r.error().hint;
    };
    CHECK(bad(R"({"server":{"trustedProxies":["10.0.0.0/33"]}})").find("/server/trustedProxies/0") !=
          std::string::npos);
    CHECK(bad(R"({"server":{"trustedProxies":["not an address"]}})").find("/server/trustedProxies/0") !=
          std::string::npos);
    CHECK(bad(R"({"server":{"trustedProxies":"127.0.0.1"}})").find("/server/trustedProxies") != std::string::npos);
    CHECK(bad(R"({"server":{"globalRateLimit":0}})").find("/server/globalRateLimit") != std::string::npos);
    const std::string typo = bad(R"({"server":{"trustedProxy":[]}})");
    CHECK(typo.find("/server/trustedProxy") != std::string::npos);
    CHECK(typo.find("trustedProxies") != std::string::npos);
}

TEST_CASE("validator: the fake store on an address other computers reach is a loud warning in the status") {
    Fixture f;
    std::vector<std::string> warnings;
    ValidatorOptions o = f.options();
    o.host = "0.0.0.0";
    auto app = f.app(o, &warnings);
    bool loud = false;
    for (const std::string& w : warnings)
        loud = loud || (w.find("WARNING") != std::string::npos && w.find("fake") != std::string::npos);
    CHECK(loud);
    warnings.clear();
    o.host = "127.0.0.1";
    auto local = f.app(o, &warnings);
    for (const std::string& w : warnings) CHECK(w.find("fake store is enabled") == std::string::npos);
}

TEST_CASE("validator server: a POST without Content-Length or with a chunked body is 411, and a port is free again "
          "after a stop") {
    Fixture f;
    net::SocketRuntime sockets;
    ValidatorServer server;
    REQUIRE(server.start(f.options()).ok());
    const int port = server.status().port;
    const Reply none = raw_request(port, "POST /v1/time HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n");
    CHECK(none.status == 411);
    CHECK(none.body.find("Content-Length") != std::string::npos);
    const Reply chunked = raw_request(
        port, "POST /v1/time HTTP/1.1\r\nHost: x\r\nTransfer-Encoding: chunked\r\nConnection: close\r\n\r\n0\r\n\r\n");
    CHECK(chunked.status == 411);
    // A request was served and its connection closed: the next start on the same port must not wait for TIME_WAIT.
    REQUIRE(http_post(port, "/v1/time", base_body(nonce_of(90)).dump()).status == 200);

    // A second server on the port that is in use says so.
    ValidatorServer second;
    ValidatorOptions o = f.options();
    o.port = port;
    o.dataDir = (f.tmp.path / "data2").string();
    const auto busy = second.start(o);
    REQUIRE_FALSE(busy.ok());
    CHECK(busy.error().message.find("in use") != std::string::npos);
    CHECK(busy.error().hint.find("--port") != std::string::npos);

    server.stop();
#ifndef _WIN32
    // Linux and macOS: SO_REUSEADDR lets the port be bound again at once. Windows may keep it for a moment after a
    // close (the exclusive bind), so the same check there would be a race.
    o.dataDir = (f.tmp.path / "data").string();
    const auto again = second.start(o);
    REQUIRE_MESSAGE(again.ok(), (again.ok() ? "" : again.error().to_string()));
    CHECK(second.status().port == port);
    CHECK(http_post(port, "/v1/time", base_body(nonce_of(91)).dump()).status == 200);
#endif
}

namespace {

GrantRecord subscription_grant(const std::string& id, std::int64_t expiresAt) {
    GrantRecord g;
    g.store = "fake";
    g.transactionId = id;
    g.productId = "vip";
    g.storeProductId = "vip_monthly";
    g.kind = PurchaseKind::Subscription;
    g.expiresAtMs = expiresAt;
    g.environment = "production";
    g.receiptHash = std::string(64, 'a');
    g.grantedAtMs = 1000;
    return g;
}

std::vector<std::string> lines_of(const std::string& path) {
    std::ifstream in(stdfs::path(path), std::ios::binary);
    std::vector<std::string> out;
    std::string line;
    while (std::getline(in, line))
        if (!line.empty()) out.push_back(line);
    return out;
}

}  // namespace

TEST_CASE(
    "validator journal: a renewal raises the expiry with an update line, never lowers it, and a reload folds it in") {
    testing::TempDir tmp;
    const std::string dir = (tmp.path / "data").string();
    std::string path;
    {
        std::vector<std::string> warnings;
        auto journal = ValidatorJournal::open(dir, &warnings);
        REQUIRE(journal.ok());
        path = (*journal)->path();
        REQUIRE((*journal)->grant(subscription_grant("sub-1", 5000)).ok());
        REQUIRE((*journal)->grant(subscription_grant("sub-2", 6000)).ok());

        const auto renewed = (*journal)->extend("fake", "sub-1", 9000, std::string(64, 'b'), 7000);
        REQUIRE(renewed.ok());
        CHECK(renewed->duplicate);
        CHECK(*renewed->record.expiresAtMs == 9000);
        CHECK(renewed->record.receiptHash == std::string(64, 'b'));
        CHECK(renewed->record.grantedAtMs == 1000);  // the first line stays the identity
        CHECK(lines_of(path).size() == 3);
        const Json update = Json::parse(lines_of(path).back());
        CHECK(update["update"] == "expiresAt");
        CHECK(update["transactionId"] == "sub-1");
        CHECK(update["expiresAt"] == 9000);
        CHECK(update["updatedAt"] == 7000);

        // Not later than what is recorded: nothing is written and the record stays.
        const auto lower = (*journal)->extend("fake", "sub-1", 8000, "", 7100);
        REQUIRE(lower.ok());
        CHECK(*lower->record.expiresAtMs == 9000);
        CHECK(lines_of(path).size() == 3);
        // A grant that does not exist cannot be extended.
        CHECK_FALSE((*journal)->extend("fake", "nope", 9000, "", 7100).ok());
        CHECK((*journal)->size() == 2);
    }
    {
        std::vector<std::string> warnings;
        auto journal = ValidatorJournal::open(dir, &warnings);
        REQUIRE(journal.ok());
        CHECK(warnings.empty());
        CHECK((*journal)->size() == 2);
        CHECK(*(*journal)->find("fake", "sub-1")->expiresAtMs == 9000);
        CHECK((*journal)->find("fake", "sub-1")->receiptHash == std::string(64, 'b'));
        CHECK(*(*journal)->find("fake", "sub-2")->expiresAtMs == 6000);
    }
    {
        // An update of a grant the file does not have, and an update that would lower the expiry (written by hand).
        std::ofstream out(stdfs::path(path), std::ios::binary | std::ios::app);
        out << R"({"update":"expiresAt","store":"fake","transactionId":"ghost","expiresAt":1,"updatedAt":2})" << "\n";
        out << R"({"update":"expiresAt","store":"fake","transactionId":"sub-1","expiresAt":10,"updatedAt":2})" << "\n";
    }
    std::vector<std::string> warnings;
    auto journal = ValidatorJournal::open(dir, &warnings);
    REQUIRE(journal.ok());
    REQUIRE(warnings.size() == 1);
    CHECK(warnings[0].find("ghost") == std::string::npos);
    CHECK(warnings[0].find("line 4") != std::string::npos);
    CHECK(*(*journal)->find("fake", "sub-1")->expiresAtMs == 9000);
}

// ---- the product catalog ("products" of validator.json) ----

namespace {

Json catalog_body(const std::string& nonce, const std::string& transaction, const std::string& product) {
    Json b = purchase_body(nonce, transaction, product, "fake-receipt-1");
    b.erase("productType");
    return b;
}

std::string error_of(const std::string& text) {
    ValidatorCheckers checkers;
    register_fake_checker(checkers);
    register_apple_checker(checkers);
    auto r = parse_validator_config(text, "validator.json", checkers);
    REQUIRE_FALSE(r.ok());
    return r.error().message + " | " + r.error().hint;
}

}  // namespace

TEST_CASE("validator: the products section is read with its store ids, and every mistake names its pointer") {
    ValidatorCheckers checkers;
    register_fake_checker(checkers);
    register_apple_checker(checkers);
    ValidatorServerSettings settings;
    auto r = parse_validator_config(
        R"({"fake":{"enabled":true},"products":{"gems":{"type":"consumable","apple":"com.x.gems"},"vip":{"type":"subscription"}}})",
        "validator.json", checkers, &settings);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    REQUIRE(settings.catalog.present);
    REQUIRE(settings.catalog.find("gems") != nullptr);
    CHECK(settings.catalog.find("gems")->store_id("apple", "gems") == "com.x.gems");
    CHECK(settings.catalog.find("gems")->store_id("google", "gems") == "gems");  // absent key: the game's id
    CHECK(settings.catalog.find("vip")->type == PurchaseKind::Subscription);
    CHECK(settings.catalog.find("nope") == nullptr);

    ValidatorServerSettings none;
    REQUIRE(parse_validator_config(R"({"fake":{"enabled":true}})", "validator.json", checkers, &none).ok());
    CHECK_FALSE(none.catalog.present);

    std::string e = error_of(R"({"products":[1]})");
    CHECK(e.find("/products") != std::string::npos);
    e = error_of(R"({"products":{"gems":5}})");
    CHECK(e.find("/products/gems") != std::string::npos);
    e = error_of(R"({"products":{"gems":{"apple":"x"}}})");
    CHECK(e.find("/products/gems/type") != std::string::npos);
    CHECK(e.find("subscription") != std::string::npos);
    e = error_of(R"({"products":{"gems":{"type":"consumble"}}})");
    CHECK(e.find("/products/gems/type") != std::string::npos);
    e = error_of(R"({"products":{"gems":{"type":"consumable","aple":"x"}}})");
    CHECK(e.find("/products/gems/aple") != std::string::npos);
    CHECK(e.find("apple") != std::string::npos);  // did you mean, and the stores that exist
    e = error_of(R"({"products":{"gems":{"type":"consumable","apple":7}}})");
    CHECK(e.find("/products/gems/apple") != std::string::npos);
    e = error_of(R"({"products":{"gems":{"type":"consumable","apple":""}}})");
    CHECK(e.find("/products/gems/apple") != std::string::npos);
    e = error_of(R"({"products":{"":{"type":"consumable"}}})");
    CHECK(e.find("/products") != std::string::npos);
}

TEST_CASE("validator: a product the catalog does not have is refused and names only what the client sent") {
    Fixture f;
    write_text(f.config, R"({"fake":{"enabled":true},"products":{"coins100":{"type":"consumable"}}})");
    auto app = f.app();
    const auto r = post(*app, "/v1/purchase", catalog_body(nonce_of(30), "fake-50", "gems_10000"));
    CHECK(r.status == 403);
    const auto v = verify(r, "purchase", nonce_of(30));
    CHECK(v.code == "unknown_product");
    CHECK(v.message.find("gems_10000") != std::string::npos);
    CHECK(v.message.find("coins100") == std::string::npos);
    CHECK(v.hint.find("coins100") == std::string::npos);
    CHECK(app->journal().size() == 0);
}

TEST_CASE(
    "validator: the catalog decides the store id and the type, and the request's storeProductId and productType are "
    "ignored") {
    Fixture f;
    write_text(f.config, R"({"fake":{"enabled":true},"products":{
        "coins100":{"type":"consumable","fake":"fake.coins.100"},"vip":{"type":"subscription"}}})");
    auto app = f.app();
    Json b = catalog_body(nonce_of(31), "fake-51", "coins100");
    b["storeProductId"] = "gems_10000_store";
    b["productType"] = "subscription";
    const auto r = post(*app, "/v1/purchase", b);
    REQUIRE(r.status == 200);
    const auto v = verify(r, "purchase", nonce_of(31));
    REQUIRE_MESSAGE(v.ok, v.message);
    CHECK(v.payload["productId"] == "coins100");
    CHECK(v.payload["storeProductId"] == "fake.coins.100");
    CHECK(v.payload["type"] == "consumable");
    CHECK_FALSE(v.payload.contains("expiresAt"));

    // A product without a store key is sold under the game's id; a subscription is a subscription whatever the body says.
    Json s = catalog_body(nonce_of(32), "fake-52", "vip");
    s["productType"] = "consumable";
    const auto sub = post(*app, "/v1/purchase", s);
    REQUIRE(sub.status == 200);
    const auto vs = verify(sub, "purchase", nonce_of(32));
    CHECK(vs.payload["storeProductId"] == "vip");
    CHECK(vs.payload["type"] == "subscription");
    CHECK(vs.payload.contains("expiresAt"));
}

TEST_CASE("validator: without a catalog only the fake store works, and a real store is refused with no_catalog and a "
          "warning at start") {
    Fixture f;
    {
        // The fake store keeps working as before (tests): the request's fields apply.
        auto app = f.app();
        const auto r = post(*app, "/v1/purchase", purchase_body(nonce_of(33), "fake-53"));
        CHECK(r.status == 200);
    }
    write_text(f.config, R"({"apple":{"bundleId":"com.example.game"}})");
    std::vector<std::string> warnings;
    auto app = f.app(f.options(), &warnings);
    bool said = false;
    for (const std::string& w : warnings)
        said = said || (w.find("no_catalog") != std::string::npos && w.find("products") != std::string::npos);
    CHECK(said);
    Json b = purchase_body(nonce_of(34), "2000000111111", "gems_100", "not-a-receipt");
    b["store"] = "apple";
    const auto r = post(*app, "/v1/purchase", b);
    CHECK(r.status == 403);
    const auto v = verify(r, "purchase", nonce_of(34));
    CHECK(v.code == "no_catalog");
    CHECK(v.hint.find("products") != std::string::npos);
    CHECK(app->journal().size() == 1);  // the fake grant above, nothing of the apple request

    // With the fake store alone there is nothing to warn about.
    write_text(f.config, R"({"fake":{"enabled":true}})");
    warnings.clear();
    auto fake = f.app(f.options(), &warnings);
    for (const std::string& w : warnings) CHECK(w.find("no_catalog") == std::string::npos);
}

TEST_CASE("validator journal: the memory keeps a hash of the integrity token, the file keeps the token") {
    testing::TempDir tmp;
    const std::string dir = (tmp.path / "data").string();
    const std::string token(5000, 'T');
    std::string path;
    {
        auto journal = ValidatorJournal::open(dir, nullptr);
        REQUIRE(journal.ok());
        path = (*journal)->path();
        GrantRecord g = subscription_grant("tok-1", 5000);
        g.integrityToken = token;
        const auto granted = (*journal)->grant(g);
        REQUIRE(granted.ok());
        CHECK(granted->record.integrityToken.empty());
        CHECK(granted->record.integrityTokenHash == sha256_hex(token));
        CHECK((*journal)->find("fake", "tok-1")->integrityToken.empty());
    }
    const auto lines = lines_of(path);
    REQUIRE(lines.size() == 1);
    CHECK(Json::parse(lines[0])["integrityToken"] == token);
    auto reloaded = ValidatorJournal::open(dir, nullptr);  // a reload folds the file into the same compact form
    REQUIRE(reloaded.ok());
    const auto again = (*reloaded)->find("fake", "tok-1");
    REQUIRE(again);
    CHECK(again->integrityToken.empty());
    CHECK(again->integrityTokenHash == sha256_hex(token));
}

TEST_CASE("validator journal: a file replaced by one of the same size is read again from the start") {
    testing::TempDir tmp;
    const std::string dir = (tmp.path / "data").string();
    auto journal = ValidatorJournal::open(dir, nullptr);
    REQUIRE(journal.ok());
    const std::string path = (*journal)->path();
    REQUIRE((*journal)->grant(subscription_grant("sub-1", 5000)).ok());
    CHECK((*journal)->find("fake", "sub-1"));

    std::string text;
    {
        std::ifstream in(stdfs::path(path), std::ios::binary);
        text.assign(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    const std::size_t at = text.find("sub-1");
    REQUIRE(at != std::string::npos);
    text.replace(at, 5, "sub-9");  // the same size: only the bytes differ
    write_text(stdfs::path(path), text);

    REQUIRE((*journal)->grant(subscription_grant("sub-2", 6000)).ok());  // catches up first
    CHECK_FALSE((*journal)->find("fake", "sub-1"));
    CHECK((*journal)->find("fake", "sub-9"));
    CHECK((*journal)->find("fake", "sub-2"));
}

#ifndef _WIN32
TEST_CASE("validator journal: a journal that others can read is closed to them when it is opened, with a warning") {
    testing::TempDir tmp;
    const std::string dir = (tmp.path / "data").string();
    std::string path;
    {
        auto journal = ValidatorJournal::open(dir, nullptr);
        REQUIRE(journal.ok());
        path = (*journal)->path();
    }
    stdfs::permissions(stdfs::path(path), stdfs::perms::group_read | stdfs::perms::others_read,
                       stdfs::perm_options::add);
    std::vector<std::string> warnings;
    auto journal = ValidatorJournal::open(dir, &warnings);
    REQUIRE(journal.ok());
    const auto perms = stdfs::status(stdfs::path(path)).permissions();
    CHECK((perms & (stdfs::perms::group_all | stdfs::perms::others_all)) == stdfs::perms::none);
    REQUIRE(warnings.size() == 1);
    CHECK(warnings[0].find("other users") != std::string::npos);
}
#endif

TEST_CASE("validator journal: extend on an unknown transaction says what to check") {
    testing::TempDir tmp;
    auto journal = ValidatorJournal::open((tmp.path / "data").string(), nullptr);
    REQUIRE(journal.ok());
    const auto r = (*journal)->extend("fake", "nobody", 9000, "", 7000);
    REQUIRE_FALSE(r.ok());
    CHECK_FALSE(r.error().hint.empty());
}

TEST_CASE(
    "validator server: a head that ends past 32 KB inside one chunk is refused, and a GET with a body is answered") {
    Fixture f;
    net::SocketRuntime sockets;
    ValidatorServer server;
    REQUIRE(server.start(f.options()).ok());
    const int port = server.status().port;
    const Reply fat = raw_request(port, "GET /v1/health HTTP/1.1\r\nHost: x\r\nX-Pad: " + std::string(32760, 'a') +
                                            "\r\nConnection: close\r\n\r\n");
    CHECK(fat.status == 431);
    const Reply withBody =
        raw_request(port, "GET /v1/health HTTP/1.1\r\nHost: x\r\nContent-Length: 5\r\nConnection: close\r\n\r\nhello");
    CHECK(withBody.status == 200);
    server.stop();
}

TEST_CASE("validator server: one address cannot take every worker, a trusted proxy's address is not counted") {
    Fixture f;
    // The loopback is a trusted proxy by default; with another range the test's own address counts as a client.
    write_text(f.config, R"({"fake":{"enabled":true},"server":{"trustedProxies":["10.0.0.0/8"]}})");
    net::SocketRuntime sockets;
    ValidatorServer server;
    REQUIRE(server.start(f.options()).ok());
    const int port = server.status().port;
    std::vector<net::Socket> idle;
    for (int i = 0; i < 4; ++i) {  // four connections that never send a byte: the most one address may hold
        idle.push_back(net::connect_loopback(static_cast<std::uint16_t>(port)));
        REQUIRE(idle.back() != net::kNoSocket);
    }
    // The fifth is closed by the server at once (a FIN or a reset), not queued behind the idle ones, and its request is
    // never answered. The request is a whole valid one: without the cap the server would answer it with a 200 (at once,
    // or once an idle connection times out after 5 s), so that answer is what the test tells apart, not the close (an
    // idle connection is closed after 5 s too). The probe waits up to 20 s, not 4: the wait ends the moment the
    // server closes (milliseconds), so the limit only matters on a loaded 4-vCPU CI VM whose accept thread is slow to
    // be scheduled.
    net::Socket fifth = net::connect_loopback(static_cast<std::uint16_t>(port));
    REQUIRE(fifth != net::kNoSocket);
    net::set_io_timeouts(fifth, 20000, 4000);
    net::send_all(fifth, "GET /v1/health HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n");  // may fail: already reset
    char answer[16];
    CHECK(net::recv_some(fifth, answer, sizeof answer) <= 0);
    net::close_socket(fifth);
    for (net::Socket s : idle) net::close_socket(s);
    // The slots are given back as the workers see the closes: the address is served again.
    int status = 0;
    for (int i = 0; i < 200 && status != 200; ++i) {
        status = http_post(port, "/v1/time", base_body(nonce_of(100 + i)).dump()).status;
        if (status != 200) std::this_thread::sleep_for(std::chrono::milliseconds(50));
    }
    CHECK(status == 200);
    server.stop();
}

TEST_CASE("net: a fixed port on an address this computer does not have says so") {
    net::SocketRuntime sockets;
    auto l = net::listen_tcp_on("203.0.113.77", 47123);  // TEST-NET-3: nobody's address
    if (l.ok()) {                                        // a machine that binds any address (ip_nonlocal_bind)
        net::close_socket(l->socket);
        return;
    }
    CHECK(l.error().message.find("no address") != std::string::npos);
    CHECK(l.error().hint.find("127.0.0.1") != std::string::npos);
}
