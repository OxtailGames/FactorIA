// The Google Play checker of the purchase validator (tools/common/src/validator_google.cpp): the receipt's signature and what it
// names (offline), the Developer API through a fake Google on an ephemeral port (OAuth token, products and subscriptions), the
// cached token, and the whole path from the game's client through the validator server.
//
// Keys: throw-away RSA test keys of engine/core/tests/pubkey_vectors.h (no PEM text is stored in the repository: the PEM forms
// are built here from the DER bytes). The "licence key" of the app is the 2048-bit one, the service account's the 3072-bit one.
#include <doctest.h>

#include <atomic>
#include <cctype>
#include <chrono>
#include <cstdlib>
#include <fstream>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <set>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/pubkey.h"
#include "fa/platform/http.h"
#include "fa/runtime/validator_client.h"
#include "fa/services/platform.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/net.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/rsa_sign.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_google.h"
#include "fa/tooling/validator_journal.h"
#include "test_helpers.h"

#if defined(__clang__)
#pragma clang diagnostic ignored "-Wunused-const-variable"
#endif
#include "../../../engine/core/tests/pubkey_vectors.h"

using namespace fa;
using fa::crypto::Bytes;
namespace stdfs = std::filesystem;

namespace {

// A P-256 public key (SubjectPublicKeyInfo, hex) from the known-answer vectors of fa/core/pubkey.h.
const char* const kEcP256SpkiHex =
    "3059301306072a8648ce3d020106082a8648ce3d03010703420004b63da75b9ecd88b9e77ad1a218cd758dd1da16cb423f98"
    "1899d6ac555c07865e1bf4a5f618a17607b0508bb033aa089cb6030df14d9dad439fa705f8c119d943";

constexpr const char* kPackage = "com.example.game";
constexpr const char* kStoreProduct = "gems_100_gp";
constexpr const char* kToken = "token-abc";
constexpr const char* kSubProduct = "vip_monthly";
constexpr const char* kAccountEnv = "GOOGLE_SA";
constexpr const char* kAccountEmail = "validator@example-project.iam.gserviceaccount.com";
constexpr std::int64_t kNow = 1700000000000LL;  // 2023-11-14T22:13:20Z
constexpr const char* kFuture = "2023-12-14T22:13:20.000Z";
constexpr const char* kPast = "2023-11-13T22:13:20.000Z";

Bytes unhex(std::string_view hexText) {
    Bytes out;
    for (std::size_t i = 0; i + 1 < hexText.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(hexText.substr(i, 2)), nullptr, 16)));
    return out;
}

std::string base64_of(const Bytes& data) {
    static const char* const kAlphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < data.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(data[i]) << 16) |
                                (i + 1 < data.size() ? std::uint32_t(data[i + 1]) << 8 : 0u) |
                                (i + 2 < data.size() ? data[i + 2] : 0u);
        out += kAlphabet[(v >> 18) & 63];
        out += kAlphabet[(v >> 12) & 63];
        out += i + 1 < data.size() ? kAlphabet[(v >> 6) & 63] : '=';
        out += i + 2 < data.size() ? kAlphabet[v & 63] : '=';
    }
    return out;
}

std::string pem_of(const Bytes& der, const std::string& label) {
    const std::string b64 = base64_of(der);
    std::string out = "-----BEGIN " + label + "-----\n";
    for (std::size_t i = 0; i < b64.size(); i += 64) out += b64.substr(i, 64) + "\n";
    return out + "-----END " + label + "-----\n";
}

const RsaPrivateKey& licence_private() {
    static RsaPrivateKey key = std::move(rsa_private_key_from_der(unhex(kRsa2048Pkcs8)).value());
    return key;
}
const RsaPrivateKey& account_private() {
    static RsaPrivateKey key = std::move(rsa_private_key_from_der(unhex(kRsa3072Pkcs8)).value());
    return key;
}
std::string licence_key_text() { return base64_of(unhex(kRsa2048Spki)); }

std::string account_json(const std::string& email = kAccountEmail) {
    return Json::object({{"type", "service_account"},
                         {"project_id", "example-project"},
                         {"private_key_id", "kid-1"},
                         {"private_key", pem_of(unhex(kRsa3072Pkcs8), "PRIVATE KEY")},
                         {"client_email", email},
                         {"token_uri", "https://oauth2.googleapis.com/token"}})
        .dump();
}

StoreEnvLookup env_with(const std::string& value, const std::string& name = kAccountEnv) {
    return [=](const std::string& n) { return n == name ? value : std::string(); };
}

// The purchase JSON Billing Library hands to the game (`getOriginalJson`), with some fields replaced.
std::string purchase_json(const std::map<std::string, Json>& replace = {}, const std::vector<std::string>& drop = {}) {
    Json j = Json::object({{"orderId", "GPA.3333-4444-5555-66666"},
                           {"packageName", kPackage},
                           {"productId", kStoreProduct},
                           {"purchaseTime", 1700000000000LL},
                           {"purchaseState", 0},
                           {"purchaseToken", kToken},
                           {"quantity", 1},
                           {"acknowledged", false}});
    for (const auto& [k, v] : replace) j[k] = v;
    for (const std::string& k : drop) j.erase(k);
    return j.dump();
}

// {"signedData", "signature"}: what the Google Play plugin returns as the receipt.
std::string receipt_of(const std::string& signedData, const RsaPrivateKey& key = licence_private()) {
    const Bytes message(signedData.begin(), signedData.end());
    auto sig = rsa_sign_pkcs1_sha1(key, message);
    REQUIRE_MESSAGE(sig.ok(), (sig.ok() ? std::string() : sig.error().message));
    return Json::object({{"signedData", signedData}, {"signature", base64_of(*sig)}}).dump();
}

CheckContext context(const std::string& receipt, const char* type = "consumable") {
    CheckContext c;
    c.gameId = "com.example.game.id";
    c.productId = "gems_100";
    c.storeProductId = kStoreProduct;
    c.productType = type;
    c.transactionId = kToken;
    c.receipt = receipt;
    c.nowMs = kNow;
    return c;
}

CheckContext subscription_context() {
    CheckContext c = context("", "subscription");
    c.productId = "vip";
    c.storeProductId = kSubProduct;
    return c;
}

// A "google" section of validator.json read into a checker, or the error that stopped it.
struct Rig {
    ValidatorCheckers checkers;
    const StoreChecker* google = nullptr;
    std::string error;  // message + hint of the configuration error, "" when it was read

    explicit Rig(const Json& section, const StoreEnvLookup& env = env_with(account_json())) {
        register_google_checker(checkers);
        checkers.set_environment(env);
        auto r = parse_validator_config(Json::object({{"google", section}}).dump(), "validator.json", checkers);
        if (!r.ok())
            error = r.error().message + " | " + r.error().hint;
        else
            google = checkers.find("google");
    }
    CheckOutcome check(const CheckContext& c) const {
        REQUIRE(google != nullptr);
        return google->check(c);
    }
};

Json offline_section() { return Json::object({{"packageName", kPackage}, {"licenseKey", licence_key_text()}}); }
Json online_section() {
    return Json::object({{"packageName", kPackage}, {"developerApi", {{"serviceAccountEnv", kAccountEnv}}}});
}
Json both_section() {
    Json j = offline_section();
    j["developerApi"] = Json::object({{"serviceAccountEnv", kAccountEnv}});
    return j;
}

std::string refusal_text(const CheckOutcome& o) {
    return o.refusal.code + ": " + o.refusal.message + " " + o.refusal.hint;
}

// ---- a fake Google on 127.0.0.1 -----------------------------------------------------------------------------------------

std::string header_of(const std::string& head, const std::string& name) {
    std::string lower = head;
    for (char& c : lower) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    const std::size_t at = lower.find("\r\n" + name + ":");
    if (at == std::string::npos) return {};
    std::size_t from = at + name.size() + 3;
    while (from < head.size() && head[from] == ' ') ++from;
    return head.substr(from, head.find("\r\n", from) - from);
}

class FakeGoogle {
public:
    struct Reply {
        int status = 200;
        std::string body;
    };
    struct Seen {
        std::string method, path, authorization, body;
    };

    FakeGoogle() {
        auto l = net::listen_tcp(false);
        REQUIRE_MESSAGE(l.ok(), (l.ok() ? std::string() : l.error().message));
        listener_ = *l;
        acceptor_ = std::thread([this] {
            for (;;) {
                net::Socket s = net::accept_connection(listener_.socket);
                if (s == net::kNoSocket) return;
                if (stopping_) {
                    net::close_socket(s);
                    return;
                }
                std::lock_guard<std::mutex> lock(threadsMutex_);
                threads_.emplace_back([this, s] { serve(s); });
            }
        });
    }
    ~FakeGoogle() {
        stopping_ = true;
        net::shutdown_socket(listener_.socket);
        const net::Socket wake =
            net::connect_loopback(listener_.port);  // some systems do not wake accept() by shutdown
        if (wake != net::kNoSocket) net::close_socket(wake);
        acceptor_.join();
        net::close_socket(listener_.socket);
        for (auto& t : threads_) t.join();
    }
    std::string base() const { return "http://127.0.0.1:" + std::to_string(listener_.port); }

    // What the fake answers (set before the checks, read by its threads: under the mutex).
    void answer(const std::string& path, int status, const std::string& body) {
        std::lock_guard<std::mutex> lock(mutex);
        api[path] = {status, body};
    }
    void answer_product(const Json& body, const char* product = kStoreProduct) {
        answer(std::string("/androidpublisher/v3/applications/") + kPackage + "/purchases/products/" + product +
                   "/tokens/" + kToken,
               200, body.dump());
    }
    void answer_subscription(const Json& body) {
        answer(std::string("/androidpublisher/v3/applications/") + kPackage + "/purchases/subscriptionsv2/tokens/" +
                   kToken,
               200, body.dump());
    }
    void revoke_tokens() {
        std::lock_guard<std::mutex> lock(mutex);
        validTokens.clear();
    }
    int count_api() {
        std::lock_guard<std::mutex> lock(mutex);
        return static_cast<int>(seen.size()) - tokenRequests;
    }
    std::vector<Seen> requests() {
        std::lock_guard<std::mutex> lock(mutex);
        return seen;
    }

    std::mutex mutex;
    std::map<std::string, Reply> api;
    std::set<std::string> validTokens;
    std::vector<Seen> seen;
    std::vector<std::string> problems;  // what was wrong with a token request (claims, signature)
    int tokenRequests = 0;
    int expiresIn = 3600;
    int tokenStatus = 200;
    int tokenDelayMs = 0;

private:
    void serve(net::Socket s) {
        net::set_io_timeouts(s, 10000, 10000);
        std::string all;
        char buf[8192];
        std::size_t split = std::string::npos;
        std::size_t want = 0;
        for (;;) {
            if (split == std::string::npos) {
                split = all.find("\r\n\r\n");
                if (split != std::string::npos)
                    want = split + 4 +
                           std::strtoul(header_of(all.substr(0, split + 2), "content-length").c_str(), nullptr, 10);
            }
            if (split != std::string::npos && all.size() >= want) break;
            const std::ptrdiff_t n = net::recv_some(s, buf, sizeof buf);
            if (n <= 0) break;
            all.append(buf, static_cast<std::size_t>(n));
        }
        Reply reply{500, "{}"};
        if (split != std::string::npos) {
            const std::string head = all.substr(0, split + 2);
            const std::size_t eol = head.find("\r\n");
            const std::string line = head.substr(0, eol);
            const std::size_t sp1 = line.find(' '), sp2 = line.find(' ', sp1 + 1);
            Seen req{line.substr(0, sp1), line.substr(sp1 + 1, sp2 - sp1 - 1), header_of(head, "authorization"),
                     all.substr(split + 4)};
            reply = handle(req);
        }
        const std::string text =
            "HTTP/1.1 " + std::to_string(reply.status) +
            " X\r\nContent-Type: application/json\r\nContent-Length: " + std::to_string(reply.body.size()) +
            "\r\nConnection: close\r\n\r\n" + reply.body;
        net::send_all(s, text);
        net::linger_close(s);
        net::close_socket(s);
    }

    Reply handle(const Seen& req) {
        if (req.method == "POST" && req.path == "/token") return token(req);
        std::lock_guard<std::mutex> lock(mutex);
        seen.push_back(req);
        if (req.authorization.rfind("Bearer ", 0) != 0 || !validTokens.count(req.authorization.substr(7)))
            return {401, R"({"error":{"code":401,"message":"Invalid Credentials"}})"};
        const auto it = api.find(req.path);
        if (it == api.end()) return {404, R"({"error":{"code":404,"message":"The purchase token was not found."}})"};
        return it->second;
    }

    Reply token(const Seen& req) {
        std::string assertion;
        const std::string key = "assertion=";
        if (const std::size_t at = req.body.find(key); at != std::string::npos)
            assertion = req.body.substr(at + key.size());
        std::vector<std::string> bad;
        if (req.body.find("grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer") != 0)
            bad.push_back("grant_type");
        auto jws = crypto::jws_parse(assertion);
        if (!jws.ok()) {
            bad.push_back("not a JWT");
        } else {
            if (jws->alg != "RS256") bad.push_back("alg");
            if (jws->kid != "kid-1") bad.push_back("kid");
            if (!crypto::jws_verify(*jws, account_private().public_key()).ok()) bad.push_back("signature");
            const Json claims = Json::parse(std::string(jws->payload.begin(), jws->payload.end()), nullptr, false);
            if (!claims.is_object()) {
                bad.push_back("claims");
            } else {
                if (claims.value("iss", "") != kAccountEmail) bad.push_back("iss");
                if (claims.value("scope", "") != "https://www.googleapis.com/auth/androidpublisher")
                    bad.push_back("scope");
                if (claims.value("aud", "") != "https://oauth2.googleapis.com/token") bad.push_back("aud");
                if (claims.value("iat", 0LL) != kNow / 1000) bad.push_back("iat");
                if (claims.value("exp", 0LL) != kNow / 1000 + 3600) bad.push_back("exp");
            }
        }
        if (tokenDelayMs > 0) std::this_thread::sleep_for(std::chrono::milliseconds(tokenDelayMs));
        std::lock_guard<std::mutex> lock(mutex);
        seen.push_back(req);
        ++tokenRequests;
        for (const std::string& b : bad) problems.push_back(b);
        if (tokenStatus != 200)
            return {tokenStatus, R"({"error":"invalid_grant","error_description":"Invalid JWT Signature."})"};
        const std::string t = "tok-" + std::to_string(tokenRequests);
        validTokens.insert(t);
        return {200, Json::object({{"access_token", t}, {"expires_in", expiresIn}, {"token_type", "Bearer"}}).dump()};
    }

    net::Listener listener_;
    std::atomic<bool> stopping_{false};
    std::thread acceptor_;
    std::mutex threadsMutex_;
    std::vector<std::thread> threads_;
};

// A synchronous HTTP client over loopback sockets: the checker's transport (and the game's, in the end-to-end test).
HttpResponse loopback_request(const HttpRequest& request) {
    HttpResponse out;
    const std::string prefix = "http://127.0.0.1:";
    if (request.url.rfind(prefix, 0) != 0) {
        out.error = "the test client only reaches 127.0.0.1 (asked for " + request.url + ")";
        return out;
    }
    const std::size_t slash = request.url.find('/', prefix.size());
    const int port = std::atoi(request.url.substr(prefix.size(), slash - prefix.size()).c_str());
    net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(port));
    if (s == net::kNoSocket) {
        out.error = "could not connect to 127.0.0.1:" + std::to_string(port);
        return out;
    }
    net::set_io_timeouts(s, 30000, 30000);
    std::string head = request.method + " " + request.url.substr(slash) + " HTTP/1.1\r\nHost: 127.0.0.1\r\n";
    for (const auto& [k, v] : request.headers) head += k + ": " + v + "\r\n";
    head += "Content-Length: " + std::to_string(request.body.size()) + "\r\nConnection: close\r\n\r\n";
    net::send_all(s, head + request.body);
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

// Points the checkers made while it lives at `google`; `down` makes every request fail like an unreachable Google.
struct GoogleWorld {
    net::SocketRuntime sockets;  // Windows: before the first socket
    FakeGoogle google;
    std::atomic<bool> down{false};
    std::atomic<int> transports{0};

    GoogleWorld() {
        GoogleCheckerHooks hooks;
        hooks.tokenUrl = google.base() + "/token";
        hooks.apiBaseUrl = google.base();
        hooks.transport = [this](const HttpRequest& r) {
            ++transports;
            if (down) {
                HttpResponse failure;
                failure.error = "could not connect to androidpublisher.googleapis.com";
                failure.hint = "Check the network.";
                return failure;
            }
            return loopback_request(r);
        };
        set_google_checker_hooks(std::move(hooks));
    }
    ~GoogleWorld() { set_google_checker_hooks({}); }
    GoogleWorld(const GoogleWorld&) = delete;
    GoogleWorld& operator=(const GoogleWorld&) = delete;
};

Json product_answer(const std::map<std::string, Json>& replace = {}) {
    Json j = Json::object({{"kind", "androidpublisher#productPurchase"},
                           {"purchaseTimeMillis", "1700000000000"},
                           {"purchaseState", 0},
                           {"consumptionState", 0},
                           {"orderId", "GPA.3333-4444-5555-66666"},
                           {"acknowledgementState", 0},
                           {"quantity", 1},
                           {"purchaseToken", kToken},
                           {"productId", kStoreProduct}});
    for (const auto& [k, v] : replace) j[k] = v;
    return j;
}

Json subscription_answer(const std::string& state, const std::string& expiry = kFuture,
                         const char* product = kSubProduct) {
    return Json::object({{"kind", "androidpublisher#subscriptionPurchaseV2"},
                         {"subscriptionState", state},
                         {"startTime", "2023-10-14T22:13:20.000Z"},
                         {"latestOrderId", "GPA.1111-2222-3333-44444"},
                         {"lineItems", Json::array({Json::object({{"productId", product}, {"expiryTime", expiry}})})}});
}

}  // namespace

// ---- RSA-SHA1 signing for the fixtures ------------------------------------------------------------------------------------

TEST_CASE("google fixtures: rsa_sign_pkcs1_sha1 makes a SHA1withRSA signature the core verifier accepts, and only for "
          "that message") {
    const Bytes message = {'s', 'i', 'g', 'n', 'e', 'd', 'D', 'a', 't', 'a'};
    auto sig = rsa_sign_pkcs1_sha1(licence_private(), message);
    REQUIRE(sig.ok());
    CHECK(sig->size() == 256);
    CHECK(crypto::rsa_pkcs1_verify(licence_private().public_key(), crypto::HashAlg::Sha1, message, *sig).ok());
    CHECK_FALSE(crypto::rsa_pkcs1_verify(licence_private().public_key(), crypto::HashAlg::Sha256, message, *sig).ok());
    const Bytes other = {'o', 't', 'h', 'e', 'r'};
    CHECK_FALSE(crypto::rsa_pkcs1_verify(licence_private().public_key(), crypto::HashAlg::Sha1, other, *sig).ok());
}

// ---- offline ----------------------------------------------------------------------------------------------------------------

TEST_CASE("google offline: a receipt signed with the licence key is a purchase, and the transaction id is the purchase "
          "token") {
    Rig rig(offline_section());
    REQUIRE_MESSAGE(rig.google != nullptr, rig.error);
    CHECK(rig.google->enabled());
    CHECK(rig.google->store() == "google");
    CHECK(rig.google->describe().find("licence key only") != std::string::npos);
    const auto out = rig.check(context(receipt_of(purchase_json({{"quantity", 3}}))));
    REQUIRE_MESSAGE(out.ok(), refusal_text(out));
    CHECK(out.purchase->store == "google");
    CHECK(out.purchase->productId == kStoreProduct);
    CHECK(out.purchase->transactionId == kToken);
    CHECK(out.purchase->kind == PurchaseKind::Consumable);
    CHECK(out.purchase->quantity == 3);
    CHECK_FALSE(out.purchase->expiresAtMs.has_value());
    CHECK(out.purchase->environment == "unknown");
    // A non-consumable keeps its kind; a Billing receipt with productIds (a list) names the product too; an absent purchaseState is
    // the library's own default (purchased).
    const auto nonConsumable = rig.check(context(receipt_of(purchase_json({}, {"purchaseState"})), "nonConsumable"));
    REQUIRE_MESSAGE(nonConsumable.ok(), refusal_text(nonConsumable));
    CHECK(nonConsumable.purchase->kind == PurchaseKind::NonConsumable);
    const auto list = rig.check(
        context(receipt_of(purchase_json({{"productIds", Json::array({"other", kStoreProduct})}}, {"productId"}))));
    CHECK(list.ok());
    // The licence key may be written with line breaks, as Play Console's page wraps it.
    Json wrapped = offline_section();
    std::string key = licence_key_text();
    wrapped["licenseKey"] = key.substr(0, 40) + "\n" + key.substr(40);
    Rig rigWrapped(wrapped);
    CHECK_MESSAGE(rigWrapped.google != nullptr, rigWrapped.error);
}

TEST_CASE("google offline: every refusal says its code, what is wrong and how to fix it") {
    Rig rig(offline_section());
    REQUIRE(rig.google != nullptr);
    const auto refused = [&](const CheckContext& c, const char* code) {
        const auto out = rig.check(c);
        CHECK_FALSE(out.ok());
        CHECK_MESSAGE(out.refusal.code == code, refusal_text(out));
        CHECK_FALSE(out.refusal.message.empty());
        CHECK_FALSE(out.refusal.hint.empty());
        return out;
    };
    SUBCASE("no receipt, or one that is not the plugin's") {
        refused(context(""), "invalid_receipt");
        refused(context("not json"), "invalid_receipt");
        refused(context(R"({"signedData":"x"})"), "invalid_receipt");
        refused(context(R"({"signedData":5,"signature":"AAAA"})"), "invalid_receipt");
        refused(context(Json::object({{"signedData", purchase_json()}, {"signature", "not base64!"}}).dump()),
                "invalid_receipt");
    }
    SUBCASE("a signature made with another key, or over another text") {
        refused(context(receipt_of(purchase_json(), account_private())), "invalid_signature");
        Json r = Json::parse(receipt_of(purchase_json()));
        r["signedData"] = purchase_json({{"quantity", 99}});  // altered after Google signed it
        refused(context(r.dump()), "invalid_signature");
        const auto out = refused(context(receipt_of(purchase_json(), account_private())), "invalid_signature");
        CHECK(out.refusal.hint.find("licenseKey") != std::string::npos);
        CHECK_FALSE(out.refusal.retryable);
    }
    SUBCASE("a receipt of another app, product or purchase") {
        const auto pkg =
            refused(context(receipt_of(purchase_json({{"packageName", "com.other.app"}}))), "package_mismatch");
        CHECK(pkg.refusal.message.find("com.other.app") != std::string::npos);
        refused(context(receipt_of(purchase_json({{"productId", "gems_999"}}))), "product_mismatch");
        const auto tx =
            refused(context(receipt_of(purchase_json({{"purchaseToken", "token-other"}}))), "transaction_mismatch");
        CHECK(tx.refusal.httpStatus == 409);
        refused(context(receipt_of(purchase_json({}, {"purchaseToken"}))), "transaction_mismatch");
    }
    SUBCASE("a purchase that is pending or cancelled") {
        const auto pending = refused(context(receipt_of(purchase_json({{"purchaseState", 4}}))), "pending");
        CHECK(pending.refusal.retryable);
        const auto cancelled = refused(context(receipt_of(purchase_json({{"purchaseState", 1}}))), "purchase_canceled");
        CHECK_FALSE(cancelled.refusal.retryable);
        refused(context(receipt_of(purchase_json({{"purchaseState", 2}}))), "purchase_canceled");
    }
    SUBCASE("a subscription needs the Developer API: its receipt says nothing about the period") {
        const auto sub = refused(context(receipt_of(purchase_json()), "subscription"), "developer_api_required");
        CHECK(sub.refusal.hint.find("developerApi") != std::string::npos);
    }
    SUBCASE("the receipt decides what it is, whatever the client says the product type is") {
        // A subscription's purchase JSON has autoRenewing; it was signed as purchased, and is still not granted forever.
        const std::string signedSub = purchase_json({{"autoRenewing", false}});
        for (const char* lie : {"consumable", "nonConsumable", "", "something else", "subscription"})
            refused(context(receipt_of(signedSub), lie), "developer_api_required");
        refused(context(receipt_of(purchase_json({{"autoRenewing", true}, {"purchaseState", 4}})), "consumable"),
                "pending");
        // The reverse costs nothing: a plain purchase said to be a subscription is not granted either.
        refused(context(receipt_of(purchase_json()), "subscription"), "developer_api_required");
    }
}

TEST_CASE("google: a switched off section refuses and needs nothing else") {
    Rig rig(Json::object({{"enabled", false}}));
    REQUIRE_MESSAGE(rig.google != nullptr, rig.error);
    CHECK_FALSE(rig.google->enabled());
    const auto out = rig.check(context(""));
    CHECK(out.refusal.code == "store_disabled");
    // Without "enabled" the section is on.
    Rig on(offline_section());
    REQUIRE(on.google != nullptr);
    CHECK(on.google->enabled());
}

// ---- the configuration -------------------------------------------------------------------------------------------------------

TEST_CASE("google config: every mistake names the pointer, what is wrong and how to fix it") {
    const auto error_of = [](const Json& section, const StoreEnvLookup& env = env_with(account_json())) {
        Rig rig(section, env);
        CHECK_MESSAGE(rig.google == nullptr, "the section was accepted: " << section.dump());
        return rig.error;
    };
    const auto has = [](const std::string& text, const char* part) {
        CHECK_MESSAGE(text.find(part) != std::string::npos, "'" << part << "' is not in: " << text);
    };
    SUBCASE("keys and types") {
        Json typo = offline_section();
        typo["licenseKy"] = "x";
        const std::string e = error_of(typo);
        has(e, "validator.json /google/licenseKy: unknown key");
        has(e, "licenseKey");  // did you mean
        has(error_of(Json::array()), "/google: the section");
        Json en = offline_section();
        en["enabled"] = "yes";
        has(error_of(en), "/google/enabled: must be true or false");
        Json api = both_section();
        api["developerApi"]["serviceAccount"] = "x";
        has(error_of(api), "/google/developerApi/serviceAccount: unknown key");
        has(error_of(api), "serviceAccountEnv");
    }
    SUBCASE("package name") {
        has(error_of(Json::object({{"licenseKey", licence_key_text()}})), "/google/packageName: missing");
        for (const char* bad : {"game", "com..game", "1com.game", "com.game-x", ""}) {
            Json j = offline_section();
            j["packageName"] = bad;
            has(error_of(j), "/google/packageName: must be the app's package name");
        }
        Json j = offline_section();
        j["packageName"] = 5;
        has(error_of(j), "/google/packageName");
    }
    SUBCASE("licence key") {
        Json j = offline_section();
        j["licenseKey"] = "!!!not base64!!!";
        has(error_of(j), "/google/licenseKey: is not base64 text");
        j["licenseKey"] = base64_of(unhex("30020500"));  // base64 of something that is not a key
        has(error_of(j), "/google/licenseKey: is not a usable public key");
        j["licenseKey"] = "";
        has(error_of(j), "/google/licenseKey: is empty");
        j["licenseKey"] = 7;
        has(error_of(j), "/google/licenseKey: must be the licence key as text");
        // An EC key is a key, but not the one Google signs with.
        j["licenseKey"] = base64_of(unhex(kEcP256SpkiHex));
        has(error_of(j), "/google/licenseKey: is not an RSA key");
    }
    SUBCASE("something must check the purchase") {
        has(error_of(Json::object({{"packageName", kPackage}})), "neither \"licenseKey\" nor \"developerApi\"");
    }
    SUBCASE("the service account") {
        has(error_of(online_section(), env_with("")), "the environment variable GOOGLE_SA is not set");
        has(error_of(online_section(), env_with("not json")), "does not hold a JSON object");
        has(error_of(online_section(), env_with(R"({"type":"authorized_user"})")), "not a service account");
        has(error_of(online_section(), env_with(R"({"type":"service_account","private_key":"x"})")),
            "no \"client_email\"");
        has(error_of(online_section(), env_with(R"({"type":"service_account","client_email":"a@b"})")),
            "no \"private_key\"");
        const std::string bad = error_of(
            online_section(),
            env_with(Json::object({{"client_email", "a@b"},
                                   {"private_key", "-----BEGIN PRIVATE KEY-----\nAAAA\n-----END PRIVATE KEY-----\n"}})
                         .dump()));
        has(bad, "the private key in GOOGLE_SA cannot be used");
        Json noName = online_section();
        noName["developerApi"] = Json::object();
        has(error_of(noName), "/google/developerApi/serviceAccountEnv: missing");
        Json badName = online_section();
        badName["developerApi"]["serviceAccountEnv"] = "{\"type\":\"service_account\"}";
        const std::string e = error_of(badName);
        has(e, "must be the NAME of an environment variable");
        CHECK(e.find("service_account") == std::string::npos);  // a pasted key is not repeated in the message
        Json notObject = online_section();
        notObject["developerApi"] = "GOOGLE_SA";
        has(error_of(notObject), "/google/developerApi: must be an object");
    }
    SUBCASE("a private key is never repeated in an error") {
        const std::string json = account_json();
        const std::string e = error_of(online_section(), env_with(json.substr(0, json.size() / 2)));
        CHECK(e.find("MIIG") == std::string::npos);
        CHECK(e.find("PRIVATE KEY") == std::string::npos);
    }
    SUBCASE("a switched off section needs no secret") {
        Json j = online_section();
        j["enabled"] = false;
        Rig rig(j, env_with(""));
        CHECK_MESSAGE(rig.google != nullptr, rig.error);
    }
}

// ---- online: the Developer API ----------------------------------------------------------------------------------------------

TEST_CASE("google online: a purchased product is granted, the token is cached and the request is the Developer API's") {
    GoogleWorld world;
    world.google.answer_product(product_answer({{"quantity", 2}}));
    Rig rig(online_section());
    REQUIRE_MESSAGE(rig.google != nullptr, rig.error);
    CHECK(rig.google->describe().find("$GOOGLE_SA") != std::string::npos);
    CHECK(rig.google->describe().find("BEGIN") == std::string::npos);
    const auto out = rig.check(context(""));  // no receipt is needed with the Developer API alone
    REQUIRE_MESSAGE(out.ok(), refusal_text(out));
    CHECK(out.purchase->transactionId == kToken);
    CHECK(out.purchase->productId == kStoreProduct);
    CHECK(out.purchase->quantity == 2);
    CHECK(out.purchase->environment == "production");
    CHECK(world.google.tokenRequests == 1);
    CHECK(world.google.problems.empty());
    const auto seen = world.google.requests();
    REQUIRE(seen.size() == 2);
    CHECK(seen[0].path == "/token");
    CHECK(seen[1].method == "GET");
    CHECK(seen[1].path == std::string("/androidpublisher/v3/applications/") + kPackage + "/purchases/products/" +
                              kStoreProduct + "/tokens/" + kToken);
    CHECK(seen[1].authorization == "Bearer tok-1");
    // The second check reuses the token.
    CHECK(rig.check(context("")).ok());
    CHECK(world.google.tokenRequests == 1);
    CHECK(world.google.count_api() == 2);
}

TEST_CASE("google online: the access token is renewed a minute before it expires, and again after a 401") {
    GoogleWorld world;
    world.google.answer_product(product_answer());
    Rig rig(online_section());
    REQUIRE(rig.google != nullptr);
    CheckContext c = context("");
    REQUIRE(rig.check(c).ok());
    CHECK(world.google.tokenRequests == 1);
    c.nowMs = kNow + 3500 * 1000;  // 3600 s of life, replaced 60 s early: still good at 3500 s
    CHECK(rig.check(c).ok());
    CHECK(world.google.tokenRequests == 1);
    c.nowMs = kNow + 3541 * 1000;  // past the margin
    // The fake checks the claims against kNow: for the second token the claims differ in iat/exp, which is fine to ignore here.
    CHECK(rig.check(c).ok());
    CHECK(world.google.tokenRequests == 2);
    CHECK(world.google.requests().back().authorization == "Bearer tok-2");
    // Google revokes the token early: one 401, a new token, the answer.
    world.google.revoke_tokens();
    c.nowMs = kNow + 3542 * 1000;
    CHECK(rig.check(c).ok());
    CHECK(world.google.tokenRequests == 3);
    // A token that lives less than two minutes is replaced at half its life.
    GoogleWorld other;
    other.google.expiresIn = 100;
    other.google.answer_product(product_answer());
    Rig shortRig(online_section());
    CheckContext s = context("");
    REQUIRE(shortRig.check(s).ok());
    s.nowMs = kNow + 49 * 1000;
    CHECK(shortRig.check(s).ok());
    CHECK(other.google.tokenRequests == 1);
    s.nowMs = kNow + 51 * 1000;
    CHECK(shortRig.check(s).ok());
    CHECK(other.google.tokenRequests == 2);
}

TEST_CASE("google online: several threads asking at once make one token request") {
    GoogleWorld world;
    world.google.tokenDelayMs = 100;  // widens the overlap; the result does not depend on it
    world.google.answer_product(product_answer());
    Rig rig(online_section());
    REQUIRE(rig.google != nullptr);
    std::atomic<int> granted{0};
    std::vector<std::thread> threads;
    for (int i = 0; i < 8; ++i)
        threads.emplace_back([&] {
            if (rig.google->check(context("")).ok()) ++granted;
        });
    for (auto& t : threads) t.join();
    CHECK(granted == 8);
    CHECK(world.google.tokenRequests == 1);
}

TEST_CASE("google online: the state of a product decides") {
    GoogleWorld world;
    Rig rig(online_section());
    REQUIRE(rig.google != nullptr);
    const auto refused = [&](const char* code, bool retryable = false) {
        const auto out = rig.check(context(""));
        CHECK_FALSE(out.ok());
        CHECK_MESSAGE(out.refusal.code == code, refusal_text(out));
        CHECK(out.refusal.retryable == retryable);
        return out;
    };
    SUBCASE("cancelled or refunded") {
        world.google.answer_product(product_answer({{"purchaseState", 1}}));
        refused("purchase_voided");
        world.google.answer_product(product_answer({{"refundableQuantity", 0}}));
        refused("purchase_voided");
        world.google.answer_product(product_answer({{"quantity", 2}, {"refundableQuantity", 1}}));
        CHECK(rig.check(context("")).ok());  // a partial refund leaves a purchase
    }
    SUBCASE("pending") {
        world.google.answer_product(product_answer({{"purchaseState", 2}}));
        const auto out = refused("pending", true);
        CHECK(out.refusal.httpStatus == 409);
    }
    SUBCASE("consumed: a consumable is used up, a non-consumable has no such state") {
        world.google.answer_product(product_answer({{"consumptionState", 1}}));
        const auto out = refused("already_consumed");
        CHECK(out.refusal.hint.find("finishes") != std::string::npos);
        // The game's word for the type is a hint: "nonConsumable" (or none at all) does not skip the check.
        const auto non = rig.check(context("", "nonConsumable"));
        CHECK(non.refusal.code == "already_consumed");
        CHECK(rig.check(context("", "")).refusal.code == "already_consumed");
        world.google.answer_product(product_answer());  // not consumed
        CHECK(rig.check(context("", "nonConsumable")).ok());
    }
    SUBCASE("an answer without a product is refused unless a signed receipt names it") {
        Json noProduct = product_answer();
        noProduct.erase("productId");
        world.google.answer_product(noProduct);
        refused("product_mismatch");
    }
    SUBCASE("another product or token in the answer") {
        world.google.answer_product(product_answer({{"productId", "gems_999"}}));
        refused("product_mismatch");
        world.google.answer_product(product_answer({{"purchaseToken", "token-other"}}));
        refused("transaction_mismatch");
    }
    SUBCASE("a test purchase is sandbox") {
        world.google.answer_product(product_answer({{"purchaseType", 0}}));
        const auto out = rig.check(context(""));
        REQUIRE(out.ok());
        CHECK(out.purchase->environment == "sandbox");
    }
    SUBCASE("an answer that is not what the API documents") {
        world.google.answer_product(Json::object({{"kind", "x"}}));
        refused("store_unavailable", true);
        world.google.answer(std::string("/androidpublisher/v3/applications/") + kPackage + "/purchases/products/" +
                                kStoreProduct + "/tokens/" + kToken,
                            200, "not json");
        refused("store_unavailable", true);
    }
}

TEST_CASE("google online: Google's HTTP errors are a refusal the game can act on") {
    GoogleWorld world;
    Rig rig(online_section());
    REQUIRE(rig.google != nullptr);
    const std::string path = std::string("/androidpublisher/v3/applications/") + kPackage + "/purchases/products/" +
                             kStoreProduct + "/tokens/" + kToken;
    const auto check = [&] { return rig.check(context("")); };
    SUBCASE("a token Google does not know is final") {
        // no answer registered: the fake says 404
        const auto out = check();
        CHECK(out.refusal.code == "purchase_not_found");
        CHECK_FALSE(out.refusal.retryable);
        CHECK(out.refusal.message.find("The purchase token was not found") ==
              std::string::npos);  // Google's words stay in the log
        world.google.answer(path, 400, R"({"error":{"code":400,"message":"Invalid value"}})");
        CHECK(check().refusal.code == "purchase_not_found");
        world.google.answer(path, 410, "{}");
        CHECK(check().refusal.code == "purchase_not_found");
    }
    SUBCASE("a service account without access, a 5xx or a 429 is retryable: the game asks again") {
        world.google.answer(path, 403, R"({"error":{"code":403,"message":"The caller does not have permission"}})");
        auto out = check();
        CHECK(out.refusal.code == "store_unavailable");
        CHECK(out.refusal.retryable);
        CHECK(out.refusal.httpStatus == 503);
        // What the operator must fix goes to the log; the answer every player sees says nothing of the account.
        CHECK(refusal_text(out).find(kAccountEmail) == std::string::npos);
        CHECK(refusal_text(out).find("financial") == std::string::npos);
        CHECK(refusal_text(out).find("permission") == std::string::npos);
        for (const int status : {500, 502, 503, 429}) {
            world.google.answer(path, status, "{}");
            out = check();
            CHECK_MESSAGE(out.refusal.code == "store_unavailable", status);
            CHECK(out.refusal.retryable);
        }
    }
    SUBCASE("Google unreachable") {
        world.down = true;
        const auto out = check();
        CHECK(out.refusal.code == "store_unavailable");
        CHECK(out.refusal.retryable);
        CHECK(refusal_text(out).find("could not connect") == std::string::npos);
        CHECK(refusal_text(out).find("googleapis") == std::string::npos);
    }
    SUBCASE("the token server refuses the service account") {
        world.google.tokenStatus = 400;
        const auto out = check();
        CHECK(out.refusal.code == "store_unavailable");
        CHECK(out.refusal.retryable);
        CHECK(refusal_text(out).find("Invalid JWT Signature") == std::string::npos);
        CHECK(refusal_text(out).find(kAccountEnv) == std::string::npos);
        CHECK(refusal_text(out).find(kAccountEmail) == std::string::npos);
        // A failure is remembered for a few seconds: the next checks answer at once, with no new request to Google (with Google
        // down every waiting thread would otherwise try for the whole request timeout)...
        world.google.tokenStatus = 200;
        world.google.answer_product(product_answer());
        CHECK(check().refusal.code == "store_unavailable");
        CHECK(check().refusal.retryable);
        CHECK(world.google.tokenRequests == 1);
        // A request that began before the failure (an older clock reading) waited for it too: it answers at once as
        // well.
        CheckContext earlier = context("");
        earlier.nowMs -= 1000;
        CHECK(rig.check(earlier).refusal.code == "store_unavailable");
        CHECK(world.google.tokenRequests == 1);
        // A wall clock that stepped back by an hour is not held by the failure of the old time: it asks again at once.
        CheckContext stepped = context("");
        stepped.nowMs -= 3600 * 1000;
        CHECK(rig.check(stepped).ok());
        CHECK(world.google.tokenRequests == 2);
        // ...and then it asks again, and works when Google is back.
        CheckContext later = context("");
        later.nowMs += 6000;
        CHECK(rig.check(later).ok());
        CHECK(world.google.tokenRequests == 3);
    }
    SUBCASE("nothing of a secret is in a refusal") {
        world.google.answer(path, 403, "{}");
        const auto out = check();
        const std::string text = refusal_text(out);
        CHECK(text.find("tok-") == std::string::npos);
        CHECK(text.find("BEGIN") == std::string::npos);
    }
}

TEST_CASE("google online: a subscription is granted until its period ends") {
    GoogleWorld world;
    Rig rig(online_section());
    REQUIRE(rig.google != nullptr);
    std::int64_t later =
        0;  // the refusal of an ended period is remembered for a few seconds: each question gets its own time
    const auto outcome = [&](const std::string& state, const std::string& expiry = kFuture) {
        world.google.answer_subscription(subscription_answer(state, expiry));
        CheckContext c = subscription_context();
        c.nowMs += later;
        return rig.check(c);
    };
    const auto out = outcome("SUBSCRIPTION_STATE_ACTIVE");
    REQUIRE_MESSAGE(out.ok(), refusal_text(out));
    CHECK(out.purchase->kind == PurchaseKind::Subscription);
    CHECK(out.purchase->productId == kSubProduct);
    CHECK(out.purchase->transactionId == kToken);
    REQUIRE(out.purchase->expiresAtMs.has_value());
    CHECK(*out.purchase->expiresAtMs == 1702592000000LL);  // 2023-12-14T22:13:20Z
    CHECK(out.purchase->environment == "production");
    const auto seen = world.google.requests();
    CHECK(seen.back().path ==
          std::string("/androidpublisher/v3/applications/") + kPackage + "/purchases/subscriptionsv2/tokens/" + kToken);
    // Cancelled by the player but paid until the end of the period: still granted until then.
    CHECK(outcome("SUBSCRIPTION_STATE_CANCELED").ok());
    // The grace period grants a day at a time when the period ended.
    const auto grace = outcome("SUBSCRIPTION_STATE_IN_GRACE_PERIOD", kPast);
    REQUIRE_MESSAGE(grace.ok(), refusal_text(grace));
    CHECK(*grace.purchase->expiresAtMs == kNow + 24LL * 3600 * 1000);
    CHECK(outcome("SUBSCRIPTION_STATE_IN_GRACE_PERIOD").ok());
    // A fractional second, an offset and no fraction all parse.
    const auto offset = outcome("SUBSCRIPTION_STATE_ACTIVE", "2023-12-14T23:13:20+01:00");
    REQUIRE(offset.ok());
    CHECK(*offset.purchase->expiresAtMs == 1702592000000LL);
    CHECK(*outcome("SUBSCRIPTION_STATE_ACTIVE", "2023-12-14T22:13:20.5Z").purchase->expiresAtMs == 1702592000500LL);
    // Refusals.
    later = 100000;
    later += 6000;
    const auto expired = outcome("SUBSCRIPTION_STATE_EXPIRED");
    CHECK(expired.refusal.code == "subscription_expired");
    later += 6000;
    CHECK(outcome("SUBSCRIPTION_STATE_ACTIVE", kPast).refusal.code == "subscription_expired");
    later += 6000;
    CHECK(outcome("SUBSCRIPTION_STATE_CANCELED", kPast).refusal.code == "subscription_expired");
    later += 6000;
    CHECK(outcome("SUBSCRIPTION_STATE_ON_HOLD").refusal.code == "subscription_on_hold");
    later += 6000;
    CHECK(outcome("SUBSCRIPTION_STATE_PAUSED").refusal.code == "subscription_on_hold");
    later += 6000;
    const auto pending = outcome("SUBSCRIPTION_STATE_PENDING");
    CHECK(pending.refusal.code == "pending");
    CHECK(pending.refusal.retryable);
    later += 6000;
    CHECK(outcome("SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED").refusal.code == "purchase_voided");
    later += 6000;
    CHECK(outcome("SUBSCRIPTION_STATE_NEW_ONE").refusal.code == "invalid_receipt");
    later += 6000;
    const auto badExpiry = outcome("SUBSCRIPTION_STATE_ACTIVE", "tomorrow");
    CHECK(badExpiry.refusal.code == "store_unavailable");
    CHECK(badExpiry.refusal.retryable);
    // Another product, a test purchase.
    world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE", kFuture, "vip_yearly"));
    CHECK(rig.check(subscription_context()).refusal.code == "product_mismatch");
    Json test = subscription_answer("SUBSCRIPTION_STATE_ACTIVE");
    test["testPurchase"] = Json::object();
    world.google.answer_subscription(test);
    CHECK(rig.check(subscription_context()).purchase->environment == "sandbox");
}

TEST_CASE(
    "google online: an expired subscription's refusal is remembered a few seconds, and Google is asked again after") {
    GoogleWorld world;
    Rig rig(online_section());
    REQUIRE(rig.google != nullptr);
    world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE", kPast));
    CheckContext c = subscription_context();
    CHECK(rig.check(c).refusal.code == "subscription_expired");
    const std::size_t asked = world.google.requests().size();
    CHECK(rig.check(c).refusal.code == "subscription_expired");  // a game that resends the receipt: no new question
    CHECK(rig.check(c).refusal.code == "subscription_expired");
    CHECK(world.google.requests().size() == asked);
    // After the memory's few seconds Google is asked again, and a renewal is seen.
    world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE", kFuture));
    c.nowMs += 6000;
    CHECK(rig.check(c).ok());
    CHECK(world.google.requests().size() > asked);  // Google was asked again
}

TEST_CASE("google online: with a licence key too, the signature is checked first and the Developer API decides") {
    GoogleWorld world;
    Rig rig(both_section());
    REQUIRE_MESSAGE(rig.google != nullptr, rig.error);
    CHECK(rig.google->describe().find("Developer API, which decides") != std::string::npos);
    world.google.answer_product(product_answer({{"quantity", 4}}));
    // A forged receipt never reaches Google.
    const auto forged = rig.check(context(receipt_of(purchase_json(), account_private())));
    CHECK(forged.refusal.code == "invalid_signature");
    CHECK(world.transports == 0);
    // Without a receipt the signature has nothing to check: refused too, since the licence key is configured.
    CHECK(rig.check(context("")).refusal.code == "invalid_receipt");
    CHECK(world.transports == 0);
    // A good receipt: the online answer's quantity wins.
    const auto good = rig.check(context(receipt_of(purchase_json())));
    REQUIRE_MESSAGE(good.ok(), refusal_text(good));
    CHECK(good.purchase->quantity == 4);
    CHECK(good.purchase->transactionId == kToken);
    // A genuine receipt of a purchase Google says was refunded.
    world.google.answer_product(product_answer({{"purchaseState", 1}}));
    CHECK(rig.check(context(receipt_of(purchase_json()))).refusal.code == "purchase_voided");
    // A genuine subscription receipt, checked online.
    world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE"));
    CheckContext sub = subscription_context();
    sub.receipt = receipt_of(purchase_json({{"productId", kSubProduct}}));
    const auto subOut = rig.check(sub);
    REQUIRE_MESSAGE(subOut.ok(), refusal_text(subOut));
    CHECK(subOut.purchase->expiresAtMs.has_value());
    // Google down: retryable, never a grant.
    world.down = true;
    const auto down = rig.check(context(receipt_of(purchase_json())));
    CHECK(down.refusal.retryable);
    CHECK(down.refusal.code == "store_unavailable");
}

TEST_CASE("google online: what the client says the product type is picks the first question, never the answer") {
    GoogleWorld world;
    const std::string productPath = std::string("/androidpublisher/v3/applications/") + kPackage +
                                    "/purchases/products/" + kStoreProduct + "/tokens/" + kToken;
    const std::string subPath =
        std::string("/androidpublisher/v3/applications/") + kPackage + "/purchases/subscriptionsv2/tokens/" + kToken;
    const auto paths = [&] {
        std::vector<std::string> out;
        for (const auto& r : world.google.requests())
            if (r.path != "/token") out.push_back(r.path);
        return out;
    };
    SUBCASE("a one-time product sold as a subscription, or with no type: Google's answer says what it is") {
        Rig rig(online_section());
        REQUIRE(rig.google != nullptr);
        world.google.answer_product(product_answer());
        for (const char* lie : {"subscription", "", "nonsense"}) {
            const auto out = rig.check(context("", lie));
            REQUIRE_MESSAGE(out.ok(), refusal_text(out));
            CHECK(out.purchase->kind != PurchaseKind::Subscription);
            CHECK_FALSE(out.purchase->expiresAtMs.has_value());
        }
        // "subscription" asked the subscription endpoint first and found nothing there.
        const auto seen = paths();
        REQUIRE(seen.size() >= 2);
        CHECK(seen[0] == subPath);
        CHECK(seen[1] == productPath);
        // A consumed token is consumed whatever the type says.
        world.google.answer_product(product_answer({{"consumptionState", 1}}));
        for (const char* lie : {"subscription", "nonConsumable", ""})
            CHECK(rig.check(context("", lie)).refusal.code == "already_consumed");
    }
    SUBCASE("a subscription sold as a consumable is checked as a subscription and granted with its period") {
        Rig rig(online_section());
        REQUIRE(rig.google != nullptr);
        world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE"));
        CheckContext c = subscription_context();
        for (const char* lie : {"consumable", "nonConsumable", ""}) {
            c.productType = lie;
            const auto out = rig.check(c);
            REQUIRE_MESSAGE(out.ok(), refusal_text(out));
            CHECK(out.purchase->kind == PurchaseKind::Subscription);
            CHECK(out.purchase->expiresAtMs.has_value());
        }
        // An expired subscription is not a consumable that never expires.
        world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_EXPIRED"));
        for (const char* lie : {"consumable", "nonConsumable", ""}) {
            c.productType = lie;
            CHECK(rig.check(c).refusal.code == "subscription_expired");
        }
    }
    SUBCASE("a token neither endpoint knows is refused after both were asked") {
        Rig rig(online_section());
        REQUIRE(rig.google != nullptr);
        const auto out = rig.check(context(""));
        CHECK(out.refusal.code == "purchase_not_found");
        CHECK(paths() == std::vector<std::string>{productPath, subPath});
    }
    SUBCASE("an error of the second question is the answer, not a guess") {
        Rig rig(online_section());
        REQUIRE(rig.google != nullptr);
        world.google.answer(subPath, 503, "{}");
        const auto out = rig.check(context(""));
        CHECK(out.refusal.code == "store_unavailable");
        CHECK(out.refusal.retryable);
    }
    SUBCASE("a signed receipt of a subscription fixes the endpoint: the product endpoint is never asked") {
        Rig rig(both_section());
        REQUIRE_MESSAGE(rig.google != nullptr, rig.error);
        world.google.answer_product(product_answer({{"productId", kSubProduct}}));
        world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE"));
        CheckContext c = subscription_context();
        for (const char* lie : {"consumable", "nonConsumable", ""}) {
            c.productType = lie;
            c.receipt = receipt_of(purchase_json({{"productId", kSubProduct}, {"autoRenewing", true}}));
            const auto out = rig.check(c);
            REQUIRE_MESSAGE(out.ok(), refusal_text(out));
            CHECK(out.purchase->kind == PurchaseKind::Subscription);
            CHECK(out.purchase->expiresAtMs.has_value());
        }
        for (const std::string& path : paths()) CHECK(path == subPath);
        // The same receipt with a subscription Google says has expired: refused, not granted as a consumable.
        world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_EXPIRED"));
        c.productType = "consumable";
        CHECK(rig.check(c).refusal.code == "subscription_expired");
    }
    SUBCASE("an answer that leaves out the product is fine when the signed receipt names it") {
        Rig rig(both_section());
        REQUIRE_MESSAGE(rig.google != nullptr, rig.error);
        Json noProduct = product_answer();
        noProduct.erase("productId");
        world.google.answer_product(noProduct);
        CHECK(rig.check(context(receipt_of(purchase_json()))).ok());
    }
}

TEST_CASE("google online: a subscription's expiry is read as RFC 3339 with a zone, and a date that does not exist is "
          "refused") {
    GoogleWorld world;
    Rig rig(online_section());
    REQUIRE(rig.google != nullptr);
    const auto expiry = [&](const std::string& text) {
        world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE", text));
        return rig.check(subscription_context());
    };
    CHECK(expiry("2024-02-29T10:00:00Z").ok());  // a leap day
    CHECK(*expiry("2024-02-29T10:00:00Z").purchase->expiresAtMs == 1709200800000LL);
    CHECK(expiry("2024-12-31T23:59:59.999+00:00").ok());
    for (const char* bad :
         {"2024-12-14T22:13:20", "2024-12-14T22:13:20.123", "2025-02-29T10:00:00Z", "2024-02-30T10:00:00Z",
          "2024-04-31T10:00:00Z", "2024-06-31T10:00:00Z", "2024-13-01T10:00:00Z", "2024-12-14T25:13:20Z",
          "2024-12-14T22:13:20.Z", "2024-12-14T22:13:20+0100"}) {
        const auto out = expiry(bad);
        CHECK_MESSAGE(out.refusal.code == "store_unavailable", bad);
    }
}

// ---- the whole path: the game's client, the validator server, the checker and the fake Google ----------------------------------

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kGame = "com.example.googletest";

class SyncHttp final : public HttpClient {
public:
    std::string name() const override { return "loopback-test"; }
    bool available() const override { return true; }
    void send(HttpRequest request, HttpDone done) override { done(loopback_request(request)); }
};

// A store backend that answers like the Google Play plugin: a purchase with the receipt the test scripted.
class GooglePlayBackend final : public PlatformBackend {
public:
    std::string name() const override { return "google"; }
    std::vector<std::string> services() const override { return {"purchases"}; }
    void request(std::uint64_t id, const std::string& method, const Json& args, const PlatformSink& sink) override {
        if (method == "purchases.buy") {
            sink.complete(id, Json::object({{"status", "purchased"},
                                            {"productId", args.value("storeId", std::string())},
                                            {"transactionId", kToken},
                                            {"receipt", receipt}}));
        } else if (method == "purchases.finish") {
            ++finished;
            sink.complete(id, Json::object());
        } else {
            sink.fail(id, {"unavailable", "the test backend only buys", ""});
        }
    }
    std::string receipt;
    int finished = 0;
};

struct GameAndValidator {
    testing::TempDir tmp;
    net::SocketRuntime sockets;
    GoogleWorld world;
    std::atomic<std::int64_t> clock{kNow};  // the validator's UTC clock
    ValidatorServer server;
    std::shared_ptr<SyncHttp> http = std::make_shared<SyncHttp>();
    PlatformServices ps;
    GooglePlayBackend* backend = nullptr;

    GameAndValidator() {
        const std::string config = (tmp.path / "validator.json").string();
        std::ofstream(stdfs::path(config), std::ios::binary)
            << Json::parse(R"({"google":)" + both_section().dump() + R"(,"products":{
              "gems_100":{"type":"consumable","google":"gems_100_gp"},"vip":{"type":"subscription","google":"vip_monthly"}}})")
                   .dump();
        ValidatorOptions o;
        o.dataDir = (tmp.path / "data").string();
        o.configPath = config;
        o.gameId = kGame;
        o.port = 0;
        o.nowMs = [this] { return clock.load(); };
        const std::string account = account_json();
        o.env = [account](const std::string& name) -> std::string {
            if (name == kPackSigningSeedEnv) return kSeedHex;
            return name == kAccountEnv ? account : std::string();
        };
        auto r = server.start(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const std::string url = "http://127.0.0.1:" + std::to_string(server.status().port);
        auto c = load_platform_catalog(Json::parse(R"({
          "validator": { "url": ")" + url + R"(", "timeoutMs": 20000 },
          "purchases": { "validate": true },
          "products": [ { "id": "gems_100", "type": "consumable", "title": "100 gems", "price": 0.99,
                          "ids": { "google": "gems_100_gp" } },
                        { "id": "vip", "type": "subscription", "title": "VIP", "price": 4.99,
                          "ids": { "google": "vip_monthly" } } ]
        })"));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ValidatorClientConfig vc;
        vc.url = url;
        vc.gameId = kGame;
        vc.hasPublicKey = true;
        auto seed = seed_from_hex(kSeedHex);
        REQUIRE(seed.ok());
        vc.publicKey = ed25519_keypair_from_seed(*seed).publicKey;
        vc.network.hosts = {"127.0.0.1"};
        ps.set_catalog(c.value());
        ps.set_network(vc.network);
        auto be = std::make_unique<GooglePlayBackend>();
        backend = be.get();
        ps.set_backend(std::move(be));
        ps.set_purchase_gate(make_validator_purchase_gate(std::make_shared<ValidatorClient>(http, vc)));
    }
    ~GameAndValidator() {
        server.stop();
        ps.set_purchase_gate(nullptr);
    }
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
};

}  // namespace

TEST_CASE("google end to end: the game's purchase is granted only for a receipt Google signed and the Developer API "
          "confirms") {
    GameAndValidator g;
    g.world.google.answer_product(product_answer());

    // A purchase with a receipt signed by someone else: refused by the signature, Google is never asked.
    g.backend->receipt = receipt_of(purchase_json(), account_private());
    REQUIRE(g.ps.start("purchases.buy", Json::object({{"id", "gems_100"}})).ok());
    auto answers = g.wait_answers(1);
    REQUIRE(answers.size() == 1);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.message.find("licence key") != std::string::npos);
    CHECK(g.server.status().journalEntries == 0);
    CHECK(g.world.transports == 0);

    // The real receipt: granted, and the entitlement is for the purchase token.
    g.backend->receipt = receipt_of(purchase_json());
    REQUIRE(g.ps.start("purchases.buy", Json::object({{"id", "gems_100"}})).ok());
    answers = g.wait_answers(1);
    REQUIRE(answers.size() == 1);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    const Json& bought = answers[0].result;
    CHECK(bought["status"] == "purchased");
    CHECK(bought["validated"] == true);
    CHECK(bought["transactionId"] == kToken);
    CHECK(bought["entitlement"]["store"] == "google");
    CHECK(bought["entitlement"]["productId"] == "gems_100");
    CHECK(bought["entitlement"]["storeProductId"] == kStoreProduct);
    CHECK(bought["entitlement"]["environment"] == "production");
    CHECK(bought["entitlement"]["duplicate"] == false);
    CHECK(g.server.status().journalEntries == 1);
    CHECK(g.world.google.count_api() == 1);
    CHECK(g.world.google.tokenRequests == 1);

    // The same receipt again answers from the journal: Google is not asked and nothing is granted twice.
    REQUIRE(g.ps.start("purchases.buy", Json::object({{"id", "gems_100"}})).ok());
    answers = g.wait_answers(1);
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["entitlement"]["duplicate"] == true);
    CHECK(g.world.google.count_api() == 1);
    CHECK(g.server.status().journalEntries == 1);
}

TEST_CASE("google end to end: Google down leaves the purchase pending, a refund is refused for good") {
    GameAndValidator g;
    g.backend->receipt = receipt_of(purchase_json());

    // Google does not answer: the validator says "retryable", the game keeps the purchase pending and unfinished.
    g.world.down = true;
    REQUIRE(g.ps.start("purchases.buy", Json::object({{"id", "gems_100"}})).ok());
    auto answers = g.wait_answers(1);
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["status"] == "pending");
    CHECK(answers[0].result["validated"] == false);
    CHECK(g.server.status().journalEntries == 0);
    CHECK(g.backend->finished == 0);

    // Google is back and says the purchase was refunded: a refusal that is final.
    g.world.down = false;
    g.clock += 6000;  // the failed token request is remembered for a few seconds
    g.world.google.answer_product(product_answer({{"purchaseState", 1}}));
    REQUIRE(g.ps.start("purchases.buy", Json::object({{"id", "gems_100"}})).ok());
    answers = g.wait_answers(1);
    REQUIRE(answers.size() == 1);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.message.find("cancelled or refunded") != std::string::npos);
    CHECK(g.server.status().journalEntries == 0);
}

TEST_CASE("google end to end: a renewed subscription answers with its new period, an expired one is refused") {
    GameAndValidator g;
    g.backend->receipt = receipt_of(purchase_json({{"productId", kSubProduct}, {"autoRenewing", true}}));
    const auto buy = [&] {
        REQUIRE(g.ps.start("purchases.buy", Json::object({{"id", "vip"}})).ok());
        return g.wait_answers(1);
    };

    // Granted until 2023-12-14T22:13:20Z.
    g.world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE", "2023-12-14T22:13:20.000Z"));
    auto answers = buy();
    REQUIRE(answers.size() == 1);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    CHECK(answers[0].result["entitlement"]["type"] == "subscription");
    CHECK(answers[0].result["entitlement"]["expiresAt"] == 1702592000000LL);
    CHECK(answers[0].result["entitlement"]["duplicate"] == false);
    CHECK(g.world.google.count_api() == 1);

    // While the period lasts the journal answers: Google is not asked.
    answers = buy();
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["entitlement"]["duplicate"] == true);
    CHECK(answers[0].result["entitlement"]["expiresAt"] == 1702592000000LL);
    CHECK(g.world.google.count_api() == 1);

    // The period ended and Google renewed it: the same receipt asks Google again and the new end of the period comes back.
    g.clock = 1702592000000LL + 3600 * 1000;
    g.world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_ACTIVE", "2024-01-14T22:13:20.000Z"));
    answers = buy();
    REQUIRE(answers.size() == 1);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    CHECK(answers[0].result["entitlement"]["expiresAt"] == 1705270400000LL);
    CHECK(answers[0].result["entitlement"]["duplicate"] == true);  // the same grant: nothing is granted twice
    CHECK(g.server.status().journalEntries == 1);
    CHECK(g.world.google.count_api() == 2);
    answers = buy();  // and again from the journal
    REQUIRE(answers.size() == 1);
    REQUIRE(answers[0].ok);
    CHECK(answers[0].result["entitlement"]["expiresAt"] == 1705270400000LL);
    CHECK(g.world.google.count_api() == 2);

    // The period ended again and the subscription was cancelled: refused, and the journal keeps the last period.
    g.clock = 1705270400000LL + 3600 * 1000;
    g.world.google.answer_subscription(subscription_answer("SUBSCRIPTION_STATE_EXPIRED", "2024-01-14T22:13:20.000Z"));
    answers = buy();
    REQUIRE(answers.size() == 1);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.message.find("expired") != std::string::npos);

    // A restart reads the update line of the journal.
    g.server.stop();
    std::vector<std::string> warnings;
    auto journal = ValidatorJournal::open((g.tmp.path / "data").string(), &warnings);
    REQUIRE(journal.ok());
    CHECK(warnings.empty());
    CHECK((*journal)->size() == 1);
    CHECK(*(*journal)->find("google", kToken)->expiresAtMs == 1705270400000LL);
}
