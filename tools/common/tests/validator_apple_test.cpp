// The validator's Apple checker (tools/common/src/validator_apple.cpp): StoreKit 2 signed transactions checked offline against a
// pinned root, and online against the App Store Server API. No test talks to Apple: the pinned root is the test's own (the
// `apple_seams()` of the private header; validator.json has no such key), the certificates and receipts are built here with the
// signer of fa_tooling, and the "App Store" is a loopback server on an ephemeral port. What is real: Apple Root CA - G3's bytes
// and fingerprint, and the real intermediate (WWDR G6) chaining to it.
#include <doctest.h>

#include <atomic>
#include <cctype>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <functional>
#include <future>
#include <limits>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/pubkey.h"
#include "fa/platform/http.h"
#include "fa/runtime/validator_client.h"
#include "fa/services/platform.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/ecdsa_sign.h"
#include "fa/tooling/net.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_checker.h"
#include "test_helpers.h"
#include "validator_apple.h"

using namespace fa;
using fa::crypto::Bytes;

namespace {

// ---- bytes ---------------------------------------------------------------------------------------------------------------

Bytes unhex(std::string_view text) {
    Bytes out;
    for (std::size_t i = 0; i + 1 < text.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(text.substr(i, 2)), nullptr, 16)));
    return out;
}

std::string base64_standard(const Bytes& data) {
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
    const std::string b64 = base64_standard(der);
    std::string out = "-----BEGIN " + label + "-----\n";
    for (std::size_t i = 0; i < b64.size(); i += 64) out += b64.substr(i, 64) + "\n";
    return out + "-----END " + label + "-----\n";
}

// ---- a small DER writer, enough for the test certificates ------------------------------------------------------------------

Bytes tlv(std::uint8_t tag, const Bytes& content) {
    Bytes out{tag};
    if (content.size() < 128) {
        out.push_back(std::uint8_t(content.size()));
    } else if (content.size() < 256) {
        out.push_back(0x81);
        out.push_back(std::uint8_t(content.size()));
    } else {
        out.push_back(0x82);
        out.push_back(std::uint8_t(content.size() >> 8));
        out.push_back(std::uint8_t(content.size() & 255));
    }
    out.insert(out.end(), content.begin(), content.end());
    return out;
}

Bytes join(std::initializer_list<Bytes> parts) {
    Bytes out;
    for (const Bytes& p : parts) out.insert(out.end(), p.begin(), p.end());
    return out;
}

Bytes sequence(std::initializer_list<Bytes> parts) { return tlv(0x30, join(parts)); }

Bytes integer_of(Bytes big) {  // an unsigned big-endian number
    std::size_t skip = 0;
    while (skip + 1 < big.size() && big[skip] == 0) ++skip;
    big.erase(big.begin(), big.begin() + std::ptrdiff_t(skip));
    if (big[0] & 0x80) big.insert(big.begin(), 0);
    return tlv(0x02, big);
}

Bytes oid_of(const char* hexOid) { return tlv(0x06, unhex(hexOid)); }

Bytes name_of(const std::string& commonName) {
    return sequence({tlv(0x31, sequence({oid_of("550403"), tlv(0x0c, Bytes(commonName.begin(), commonName.end()))}))});
}

struct Day {
    int year, month, day;
};

Bytes time_of(Day d) {
    char text[16];
    std::snprintf(text, sizeof text, "%02d%02d%02d000000Z", d.year % 100, d.month, d.day);
    return tlv(0x17, Bytes(text, text + 13));
}

Bytes extension(const char* hexOid, bool critical, const Bytes& valueDer) {
    Bytes body = oid_of(hexOid);
    if (critical) body = join({body, Bytes{0x01, 0x01, 0xff}});
    return sequence({join({body, tlv(0x04, valueDer)})});
}

Bytes ecdsa_sha256_algorithm() { return sequence({oid_of("2a8648ce3d040302")}); }

Bytes make_key_scalar(std::uint8_t label) { return Bytes(32, label); }

EcPrivateKey key_of_label(std::uint8_t label) {
    auto key = ec_private_key_from_scalar(make_key_scalar(label));
    REQUIRE(key.ok());
    return std::move(*key);
}

constexpr const char* kOidLeafMarker = "2a864886f76364060b01";          // 1.2.840.113635.100.6.11.1
constexpr const char* kOidIntermediateMarker = "2a864886f76364060201";  // 1.2.840.113635.100.6.2.1

Bytes make_certificate(const std::string& subject, const EcPrivateKey& subjectKey, const std::string& issuer,
                       const EcPrivateKey& issuerKey, int serial, Day from, Day to, bool ca, const char* markerOid,
                       bool markerCritical = false) {
    Bytes extensions;
    if (ca) {
        extensions = join({extension("551d13", true, sequence({Bytes{0x01, 0x01, 0xff}})),
                           extension("551d0f", true, Bytes{0x03, 0x02, 0x02, 0x04})});
    }
    if (!ca && !markerOid)
        extensions = extension("551d13", false, sequence({}));  // an empty extension list is not a certificate
    if (markerOid) extensions = join({extensions, extension(markerOid, markerCritical, Bytes{0x05, 0x00})});
    Bytes spki = sequence({sequence({oid_of("2a8648ce3d0201"), oid_of("2a8648ce3d030107")}),
                           tlv(0x03, join({Bytes{0x00}, subjectKey.publicPoint}))});
    Bytes tbs = sequence({tlv(0xa0, Bytes{0x02, 0x01, 0x02}), integer_of(Bytes{std::uint8_t(serial)}),
                          ecdsa_sha256_algorithm(), name_of(issuer), sequence({time_of(from), time_of(to)}),
                          name_of(subject), spki, tlv(0xa3, sequence({extensions}))});
    auto raw = ecdsa_sign_p256_sha256(issuerKey, tbs);
    REQUIRE(raw.ok());
    const Bytes r(raw->begin(), raw->begin() + 32);
    const Bytes s(raw->begin() + 32, raw->end());
    return sequence(
        {tbs, ecdsa_sha256_algorithm(), tlv(0x03, join({Bytes{0x00}, sequence({integer_of(r), integer_of(s)})}))});
}

// A test PKI shaped like Apple's: a root, an intermediate and a receipt-signing leaf.
struct PkiOptions {
    std::uint8_t seed = 0x10;  // another seed is another PKI
    const char* leafMarker = kOidLeafMarker;
    const char* intermediateMarker = kOidIntermediateMarker;
    bool markersCritical = false;  // Apple's certificates may mark their own extensions critical
    Day leafFrom{2024, 1, 1}, leafTo{2035, 1, 1};
};

struct Pki {
    EcPrivateKey rootKey, intermediateKey, leafKey;
    Bytes root, intermediate, leaf;
    explicit Pki(const PkiOptions& o = {})
        : rootKey(key_of_label(o.seed)), intermediateKey(key_of_label(std::uint8_t(o.seed + 1))),
          leafKey(key_of_label(std::uint8_t(o.seed + 2))) {
        root = make_certificate("Test Apple Root", rootKey, "Test Apple Root", rootKey, 1, {2000, 1, 1}, {2049, 1, 1},
                                true, nullptr);
        intermediate = make_certificate("Test WWDR", intermediateKey, "Test Apple Root", rootKey, 2, {2010, 1, 1},
                                        {2045, 1, 1}, true, o.intermediateMarker, o.markersCritical);
        leaf = make_certificate("Test Receipt Signer", leafKey, "Test WWDR", intermediateKey, 3, o.leafFrom, o.leafTo,
                                false, o.leafMarker, o.markersCritical);
    }
    std::vector<Bytes> x5c(bool withRoot = true) const {
        std::vector<Bytes> chain = {leaf, intermediate};
        if (withRoot) chain.push_back(root);
        return chain;
    }
};

// A compact JWS with this header and payload text, signed by `key` (raw r||s over `header.payload`).
std::string jws_of(const Json& header, const std::string& payloadText, const EcPrivateKey& key) {
    const std::string h = header.dump();
    const std::string signingInput = crypto::base64url_encode(Bytes(h.begin(), h.end())) + "." +
                                     crypto::base64url_encode(Bytes(payloadText.begin(), payloadText.end()));
    auto signature = ecdsa_sign_p256_sha256(key, Bytes(signingInput.begin(), signingInput.end()));
    REQUIRE(signature.ok());
    return signingInput + "." + crypto::base64url_encode(*signature);
}

Json header_of(const std::vector<Bytes>& chain, const char* alg = "ES256") {
    Json x5c = Json::array();
    for (const Bytes& der : chain) x5c.push_back(base64_standard(der));
    return Json::object({{"alg", alg}, {"x5c", x5c}});
}

std::string receipt_of(const Pki& pki, const Json& payload, bool withRoot = true) {
    return jws_of(header_of(pki.x5c(withRoot)), payload.dump(), pki.leafKey);
}

// ---- the fixture the cases share ---------------------------------------------------------------------------------------------

constexpr const char* kBundle = "com.example.game";
constexpr const char* kTransaction = "2000000123456";
const std::int64_t kNowMs = crypto::unix_time_utc(2025, 6, 1, 12, 0, 0) * 1000;

Json transaction(std::int64_t signedMs = kNowMs - 1000) {
    return Json::object({{"transactionId", kTransaction},
                         {"originalTransactionId", kTransaction},
                         {"bundleId", kBundle},
                         {"productId", "gems_100"},
                         {"purchaseDate", signedMs - 5000},
                         {"quantity", 1},
                         {"type", "Consumable"},
                         {"environment", "Production"},
                         {"signedDate", signedMs}});
}

// The process-wide seams, put back as they were.
// The environment the checkers read the .p8 key from (the server's ValidatorOptions::env); empty: nothing is set.
StoreEnvLookup& test_env() {
    static StoreEnvLookup env;
    return env;
}

struct ScopedSeams {
    AppleSeams saved;
    ScopedSeams() : saved(apple_seams()) {}
    ~ScopedSeams() {
        apple_seams() = saved;
        test_env() = nullptr;
    }
};

struct Rig {
    Pki pki;
    ScopedSeams guard;
    std::unique_ptr<StoreChecker> checker;

    explicit Rig(const PkiOptions& o = {}) : pki(o) { apple_seams().pinnedRoot = pki.root; }

    Result<void> configure(const Json& section) {
        ValidatorCheckers registry;
        registry.set_environment([](const std::string& name) { return test_env() ? test_env()(name) : std::string(); });
        register_apple_checker(registry);
        checker = registry.create("apple");
        return checker->configure(section, "/apple");
    }
    void ready(const Json& section = Json::object({{"bundleId", kBundle}})) {
        auto r = configure(section);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().message));
    }
    static CheckContext context(const std::string& receipt, std::int64_t nowMs = kNowMs) {
        CheckContext c;
        c.gameId = "com.example.clienttest";
        c.productId = "gems_100";
        c.storeProductId = "gems_100";
        c.productType = "consumable";
        c.transactionId = kTransaction;
        c.receipt = receipt;
        c.nowMs = nowMs;
        return c;
    }
    CheckOutcome check(const std::string& receipt, std::int64_t nowMs = kNowMs) const {
        return checker->check(context(receipt, nowMs));
    }
    CheckOutcome check(const CheckContext& c) const { return checker->check(c); }
};

void expect_refused(const CheckOutcome& o, const std::string& code, int status = 403, bool retryable = false) {
    REQUIRE_MESSAGE(!o.ok(), "expected the refusal " << code << ", but the purchase was granted");
    CHECK(o.refusal.code == code);
    CHECK_FALSE(o.refusal.message.empty());
    CHECK_FALSE(o.refusal.hint.empty());
    CHECK(o.refusal.httpStatus == status);
    CHECK(o.refusal.retryable == retryable);
}

void expect_granted(const CheckOutcome& o) { REQUIRE_MESSAGE(o.ok(), (o.refusal.code + ": " + o.refusal.message)); }

// ---- the loopback "App Store" -----------------------------------------------------------------------------------------------

struct SeenRequest {
    std::string method, path, authorization;
};

struct FakeReply {
    int status = 200;  // 0: close the connection without an answer
    std::string body;
};

class FakeAppStore {
public:
    using Handler = std::function<FakeReply(const SeenRequest&)>;

    explicit FakeAppStore(Handler handler) : handler_(std::move(handler)) {
        auto listener = net::listen_tcp_on("127.0.0.1", 0);
        REQUIRE(listener.ok());
        socket_ = listener->socket;
        net::set_nonblocking(socket_, true);
        port_ = listener->port;
        thread_ = std::thread([this] { serve(); });
    }
    ~FakeAppStore() {
        stop_ = true;
        thread_.join();
        net::close_socket(socket_);
    }
    std::string base() const { return "http://127.0.0.1:" + std::to_string(port_); }
    std::vector<SeenRequest> seen() const {
        std::lock_guard<std::mutex> lock(mutex_);
        return seen_;
    }

private:
    void serve() {
        while (!stop_) {
            if (net::wait_readable(socket_, 50) != 1) continue;
            net::Socket client = net::kNoSocket;
            if (net::accept_pending(socket_, client) != net::Accepted::Connection) continue;
            handle(client);
        }
    }
    void handle(net::Socket client) {
        net::set_io_timeouts(client, 5000, 5000);
        std::string text;
        char buffer[4096];
        while (text.find("\r\n\r\n") == std::string::npos && text.size() < 65536) {
            const std::ptrdiff_t n = net::recv_some(client, buffer, sizeof buffer);
            if (n <= 0) break;
            text.append(buffer, std::size_t(n));
        }
        SeenRequest request;
        const std::size_t firstEnd = text.find("\r\n");
        const std::string first = text.substr(0, firstEnd);
        const std::size_t sp1 = first.find(' ');
        const std::size_t sp2 = first.find(' ', sp1 + 1);
        if (sp1 != std::string::npos && sp2 != std::string::npos) {
            request.method = first.substr(0, sp1);
            request.path = first.substr(sp1 + 1, sp2 - sp1 - 1);
        }
        for (std::size_t at = firstEnd; at != std::string::npos && at < text.size();) {
            const std::size_t next = text.find("\r\n", at + 2);
            const std::string line = text.substr(at + 2, next == std::string::npos ? std::string::npos : next - at - 2);
            std::string lower = line.substr(0, 14);
            for (char& ch : lower) ch = char(std::tolower(static_cast<unsigned char>(ch)));
            if (lower == "authorization:") request.authorization = line.substr(line.find(':') + 1);
            at = next;
        }
        while (!request.authorization.empty() && request.authorization.front() == ' ')
            request.authorization.erase(0, 1);
        {
            std::lock_guard<std::mutex> lock(mutex_);
            seen_.push_back(request);
        }
        const FakeReply reply = handler_(request);
        if (reply.status != 0) {
            net::send_all(client, "HTTP/1.1 " + std::to_string(reply.status) +
                                      " X\r\nContent-Type: application/json\r\nContent-Length: " +
                                      std::to_string(reply.body.size()) + "\r\nConnection: close\r\n\r\n" + reply.body);
            net::linger_close(client);
        }
        net::close_socket(client);
    }

    Handler handler_;
    net::Socket socket_ = net::kNoSocket;
    std::uint16_t port_ = 0;
    std::thread thread_;
    std::atomic<bool> stop_{false};
    mutable std::mutex mutex_;
    std::vector<SeenRequest> seen_;
};

// A plain HTTP/1.1 request over loopback (the checker's `http` seam, and the game's client in the end-to-end case).
HttpResponse loopback_request(const HttpRequest& request) {
    HttpResponse out;
    const std::string prefix = "http://127.0.0.1:";
    if (request.url.rfind(prefix, 0) != 0) {
        out.error = "the test client only reaches 127.0.0.1";
        return out;
    }
    const std::size_t slash = request.url.find('/', prefix.size());
    const int port = std::atoi(request.url.substr(prefix.size(), slash - prefix.size()).c_str());
    const net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(port));
    if (s == net::kNoSocket) {
        out.error = "could not connect to 127.0.0.1:" + std::to_string(port);
        return out;
    }
    net::set_io_timeouts(s, 30000, 30000);
    std::string headers;
    for (const auto& [name, value] : request.headers) headers += name + ": " + value + "\r\n";
    net::send_all(s, request.method + " " + request.url.substr(slash) + " HTTP/1.1\r\nHost: 127.0.0.1\r\n" + headers +
                         "Content-Length: " + std::to_string(request.body.size()) + "\r\nConnection: close\r\n\r\n" +
                         request.body);
    std::string all;
    char buf[8192];
    std::ptrdiff_t n;
    while ((n = net::recv_some(s, buf, sizeof buf)) > 0) all.append(buf, std::size_t(n));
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
        threads_.emplace_back(
            [request = std::move(request), done = std::move(done)] { done(loopback_request(request)); });
    }

private:
    std::mutex mutex_;
    std::vector<std::thread> threads_;
};

// The App Store Server API key of the tests: a throw-away P-256 key (PKCS#8, the form of a .p8 file), made by openssl for these
// cases. The PEM text is built from the DER here, so no key text sits in the repository.
constexpr const char* kP8Hex = "308187020100301306072a8648ce3d020106082a8648ce3d030107046d306b0201010420c77baf335b9eb2e"
                               "bec0cf686619065afee6eb8188b42ca084879"
                               "bbfb5fc99b4ca144034200042808e779c928086f51ef33f01ac72ee4751903a189d4223a531aa5e171730f6"
                               "db3319e249fde47aa4fb40863bb9c41783d79"
                               "6458d2f37c8fc85cabac32c06a22";
constexpr const char* kKeyEnv = "FA_TEST_APPLE_KEY";
constexpr const char* kIssuer = "57246542-96fe-1a63-e053-0824d011072a";
constexpr const char* kKeyId = "ABCDE12345";

std::string p8_pem() { return pem_of(unhex(kP8Hex), "PRIVATE KEY"); }

Json server_api_section(const char* envName = kKeyEnv) {
    return Json::object({{"issuerId", kIssuer}, {"keyId", kKeyId}, {"privateKeyEnv", envName}});
}

Json online_section(bool allowSandbox = false) {
    return Json::object({{"bundleId", kBundle}, {"allowSandbox", allowSandbox}, {"serverApi", server_api_section()}});
}

// The seams of an online case: the loopback store at /production and /sandbox, the key in the "environment".
void point_at(const FakeAppStore& store) {
    AppleSeams& seams = apple_seams();
    seams.productionBase = store.base() + "/production";
    seams.sandboxBase = store.base() + "/sandbox";
    seams.http = loopback_request;
    test_env() = [](const std::string& name) { return name == kKeyEnv ? p8_pem() : std::string(); };
}

std::string answer_body(const Pki& pki, const Json& payload) {
    return Json::object({{"signedTransactionInfo", receipt_of(pki, payload)}}).dump();
}

const char* const kNotFound = R"({"errorCode":4040010,"errorMessage":"Transaction id not found."})";

}  // namespace

// ---- Apple's own certificates ---------------------------------------------------------------------------------------------------

TEST_CASE("apple checker: the pinned root is Apple Root CA - G3 (its SHA-256 is the one Apple publishes)") {
    const Bytes& der = apple_root_ca_g3_der();
    const auto digest = crypto::sha256(der);
    CHECK(crypto::hex_encode(Bytes(digest.begin(), digest.end())) ==
          "63343abfb89a6a03ebb57e9b3f5fa7be7c4f5c756f3017b3a8c488c3653e9179");
    auto root = crypto::parse_certificate(der);
    REQUIRE_MESSAGE(root.ok(), (root.ok() ? "" : root.error().message));
    CHECK(root->subjectCommonName == "Apple Root CA - G3");
    CHECK(root->isCa);
}

TEST_CASE("apple checker: the real WWDR G6 intermediate chains to the pinned root and carries Apple's marker") {
    static const char* const kWwdrG6 =
        "308203163082029ca003020102021422c1a1470a747369ef538612c9c69f3d38f36cd7300a06082a8648ce3d040303306731"
        "1b301906035504030c124170706c6520526f6f74204341202d20473331263024060355040b0c1d4170706c65204365727469"
        "6669636174696f6e20417574686f7269747931133011060355040a0c0a4170706c6520496e632e310b300906035504061302"
        "5553301e170d3231303331373230333731305a170d3336303331393030303030305a30753144304206035504030c3b417070"
        "6c6520576f726c647769646520446576656c6f7065722052656c6174696f6e732043657274696669636174696f6e20417574"
        "686f72697479310b3009060355040b0c02473631133011060355040a0c0a4170706c6520496e632e310b3009060355040613"
        "0255533076301006072a8648ce3d020106052b81040022036200046ec40a0bde0fae55a66579d782dc7375524bf13d121989"
        "e00d11a99e09f737a3d3f093046fb1438b86c198f8429d9dffb2ae8f17f70670a5d6b0be6f3ad791872278e71dc048fedc38"
        "1f9a6a8f747dca714affc46456e78806cd8191a1221a48a381fa3081f730120603551d130101ff040830060101ff02010030"
        "1f0603551d23041830168014bbb0dea15833889aa48a99debebdebafdacb24ab304606082b06010505070101043a30383036"
        "06082b06010505073001862a687474703a2f2f6f6373702e6170706c652e636f6d2f6f63737030332d6170706c65726f6f74"
        "6361673330370603551d1f0430302e302ca02aa0288626687474703a2f2f63726c2e6170706c652e636f6d2f6170706c6572"
        "6f6f74636167332e63726c301d0603551d0e041604143f2f942351d350c99a283dedb07ce5cfa5906299300e0603551d0f01"
        "01ff0404030201063010060a2a864886f7636406020104020500300a06082a8648ce3d04030303680030650230405e14aae4"
        "8c8aa203023edc38f7405a07aefb09a106257b9f401fc4a9919de824a3882b4e9ee3136d75579b1c5cc5f9023100d348fc5a"
        "ad95ef36b9315374e450c237df2cef1555514f8c315890bdf783ac75c678f9118db180f247982676bd270c68";
    const Bytes wwdr = unhex(kWwdrG6);
    auto chain = crypto::verify_chain(std::vector<Bytes>{wwdr}, apple_root_ca_g3_der(), kNowMs / 1000);
    REQUIRE_MESSAGE(chain.ok(), (chain.ok() ? "" : chain.error().message));
    CHECK((*chain)[0].find_extension("1.2.840.113635.100.6.2.1") != nullptr);
    CHECK((*chain)[0].find_extension("1.2.840.113635.100.6.11.1") == nullptr);
}

// ---- the test PKI works like Apple's ---------------------------------------------------------------------------------------------

TEST_CASE("apple checker: a consumable receipt of the test chain is granted, with and without the root in x5c") {
    Rig rig;
    rig.ready();
    for (bool withRoot : {true, false}) {
        const auto outcome = rig.check(receipt_of(rig.pki, transaction(), withRoot));
        expect_granted(outcome);
        const CheckedPurchase& p = *outcome.purchase;
        CHECK(p.store == "apple");
        CHECK(p.productId == "gems_100");
        CHECK(p.transactionId == kTransaction);
        CHECK(p.kind == PurchaseKind::Consumable);
        CHECK(p.quantity == 1);
        CHECK_FALSE(p.expiresAtMs.has_value());
        CHECK(p.environment == "production");
    }
}

TEST_CASE(
    "apple checker: Apple's markers may be critical extensions (the checker reads them itself), the others may not") {
    for (bool critical : {false, true}) {
        PkiOptions options;
        options.markersCritical = critical;
        Rig rig(options);
        rig.ready();
        const auto outcome = rig.check(receipt_of(rig.pki, transaction()));
        REQUIRE_MESSAGE(outcome.ok(), ((critical ? "critical markers: " : "plain markers: ") + outcome.refusal.code +
                                       " " + outcome.refusal.message));
        CHECK(outcome.purchase->productId == "gems_100");
    }
    // A critical marker is only forgiven because the checker looks for it: a missing one still refuses.
    PkiOptions noLeaf;
    noLeaf.markersCritical = true;
    noLeaf.leafMarker = nullptr;
    Rig rig(noLeaf);
    rig.ready();
    expect_refused(rig.check(receipt_of(rig.pki, transaction())), "not_an_app_store_certificate");
}

TEST_CASE("apple checker: non-consumables, quantities and subscriptions map to what the validator grants") {
    Rig rig;
    rig.ready();
    Json t = transaction();
    t["type"] = "Non-Consumable";
    auto outcome = rig.check(receipt_of(rig.pki, t));
    expect_granted(outcome);
    CHECK(outcome.purchase->kind == PurchaseKind::NonConsumable);

    t = transaction();
    t["quantity"] = 5;
    outcome = rig.check(receipt_of(rig.pki, t));
    expect_granted(outcome);
    CHECK(outcome.purchase->quantity == 5);

    for (const char* type : {"Auto-Renewable Subscription", "Non-Renewing Subscription"}) {
        t = transaction();
        t["type"] = type;
        t["expiresDate"] = kNowMs + 86400000;
        outcome = rig.check(receipt_of(rig.pki, t));
        expect_granted(outcome);
        CHECK(outcome.purchase->kind == PurchaseKind::Subscription);
        REQUIRE(outcome.purchase->expiresAtMs.has_value());
        CHECK(*outcome.purchase->expiresAtMs == kNowMs + 86400000);
    }
}

TEST_CASE("apple checker: sandbox and Xcode transactions need allowSandbox") {
    Rig rig;
    rig.ready();
    Json t = transaction();
    t["environment"] = "Sandbox";
    auto outcome = rig.check(receipt_of(rig.pki, t));
    expect_refused(outcome, "environment_not_allowed");
    CHECK(outcome.refusal.hint.find("allowSandbox") != std::string::npos);
    t["environment"] = "Xcode";
    expect_refused(rig.check(receipt_of(rig.pki, t)), "environment_not_allowed");
    t["environment"] = "Mars";
    expect_refused(rig.check(receipt_of(rig.pki, t)), "environment_not_allowed");

    rig.ready(Json::object({{"bundleId", kBundle}, {"allowSandbox", true}}));
    t["environment"] = "Sandbox";
    outcome = rig.check(receipt_of(rig.pki, t));
    expect_granted(outcome);
    CHECK(outcome.purchase->environment == "sandbox");
    t["environment"] = "Xcode";
    outcome = rig.check(receipt_of(rig.pki, t));
    expect_granted(outcome);
    CHECK(outcome.purchase->environment == "test");
    t["environment"] = "Mars";
    expect_refused(rig.check(receipt_of(rig.pki, t)), "environment_not_allowed");
}

// ---- every refusal -----------------------------------------------------------------------------------------------------------------

TEST_CASE("apple checker: a receipt that is not a StoreKit 2 transaction is invalid_receipt") {
    Rig rig;
    rig.ready();
    expect_refused(rig.check(""), "invalid_receipt");
    expect_refused(rig.check("not a token"), "invalid_receipt");
    expect_refused(rig.check("a.b.c"), "invalid_receipt");

    // Another algorithm: only ES256.
    Json header = header_of(rig.pki.x5c(), "ES384");
    const std::string h = header.dump();
    const std::string p = "{}";
    const std::string es384 = crypto::base64url_encode(Bytes(h.begin(), h.end())) + "." +
                              crypto::base64url_encode(Bytes(p.begin(), p.end())) + "." +
                              crypto::base64url_encode(Bytes(96, 1));
    auto outcome = rig.check(es384);
    expect_refused(outcome, "invalid_receipt");
    CHECK(outcome.refusal.message.find("ES256") != std::string::npos);

    // No certificate chain.
    expect_refused(rig.check(jws_of(Json::object({{"alg", "ES256"}}), transaction().dump(), rig.pki.leafKey)),
                   "invalid_receipt");
    // A payload that is not an object.
    expect_refused(rig.check(jws_of(header_of(rig.pki.x5c()), "[1,2]", rig.pki.leafKey)), "invalid_receipt");
    expect_refused(rig.check(jws_of(header_of(rig.pki.x5c()), "not json", rig.pki.leafKey)), "invalid_receipt");
    // A payload without the fields of a transaction.
    expect_refused(rig.check(jws_of(header_of(rig.pki.x5c()), R"({"bundleId":"com.example.game"})", rig.pki.leafKey)),
                   "invalid_receipt");
    // A quantity that is not a count.
    Json t = transaction();
    t["quantity"] = 0;
    expect_refused(rig.check(receipt_of(rig.pki, t)), "invalid_receipt");
    t["quantity"] = "many";
    expect_refused(rig.check(receipt_of(rig.pki, t)), "invalid_receipt");
}

TEST_CASE("apple checker: a chain that does not end at Apple's root is untrusted_certificate_chain") {
    Rig rig;
    rig.ready();
    // The whole chain of another PKI (an attacker's own), and a chain with its intermediate missing.
    PkiOptions otherOptions;
    otherOptions.seed = 0x40;
    const Pki other(otherOptions);
    auto outcome = rig.check(receipt_of(other, transaction()));
    expect_refused(outcome, "untrusted_certificate_chain");
    CHECK(outcome.refusal.hint.find("Apple Root CA - G3") != std::string::npos);
    expect_refused(rig.check(jws_of(header_of({rig.pki.leaf}), transaction().dump(), rig.pki.leafKey)),
                   "untrusted_certificate_chain");
}

TEST_CASE("apple checker: the chain is judged when Apple signed the receipt, not when the server looks at it") {
    PkiOptions options;
    options.leafFrom = {2025, 1, 1};
    options.leafTo = {2025, 3, 1};  // expired by kNowMs (2025-06-01)
    Rig rig(options);
    rig.ready();
    // Signed in February, while the leaf was valid: still vouched for.
    const std::int64_t february = crypto::unix_time_utc(2025, 2, 1, 0, 0, 0) * 1000;
    expect_granted(rig.check(receipt_of(rig.pki, transaction(february))));
    // Signed in April (leaf expired) or in 2024 (not yet valid): not valid at that date.
    expect_refused(rig.check(receipt_of(rig.pki, transaction(crypto::unix_time_utc(2025, 4, 1, 0, 0, 0) * 1000))),
                   "untrusted_certificate_chain");
    expect_refused(rig.check(receipt_of(rig.pki, transaction(crypto::unix_time_utc(2024, 12, 1, 0, 0, 0) * 1000))),
                   "untrusted_certificate_chain");
    // No signedDate: judged now, and the leaf has expired.
    Json t = transaction();
    t.erase("signedDate");
    expect_refused(rig.check(receipt_of(rig.pki, t)), "untrusted_certificate_chain");
}

TEST_CASE("apple checker: only a leaf and an intermediate with Apple's markers can vouch for a purchase") {
    PkiOptions noLeaf;
    noLeaf.leafMarker = nullptr;
    Rig a(noLeaf);
    a.ready();
    auto outcome = a.check(receipt_of(a.pki, transaction()));
    expect_refused(outcome, "not_an_app_store_certificate");
    CHECK(outcome.refusal.hint.find("1.2.840.113635.100.6.11.1") != std::string::npos);

    PkiOptions noIntermediate;
    noIntermediate.intermediateMarker = nullptr;
    Rig b(noIntermediate);
    b.ready();
    outcome = b.check(receipt_of(b.pki, transaction()));
    expect_refused(outcome, "not_an_app_store_certificate");
    CHECK(outcome.refusal.hint.find("1.2.840.113635.100.6.2.1") != std::string::npos);

    // The markers swapped (the leaf with the intermediate's, the intermediate with the leaf's).
    PkiOptions swapped;
    swapped.leafMarker = kOidIntermediateMarker;
    swapped.intermediateMarker = kOidLeafMarker;
    Rig c(swapped);
    c.ready();
    expect_refused(c.check(receipt_of(c.pki, transaction())), "not_an_app_store_certificate");
}

TEST_CASE(
    "apple checker: a signature that is not the leaf's, or a payload changed after signing, is invalid_signature") {
    Rig rig;
    rig.ready();
    // Signed by another key than the leaf's.
    const EcPrivateKey stranger = key_of_label(0x77);
    auto outcome = rig.check(jws_of(header_of(rig.pki.x5c()), transaction().dump(), stranger));
    expect_refused(outcome, "invalid_signature");

    // The payload of one receipt under the signature of another.
    const std::string good = receipt_of(rig.pki, transaction());
    Json other = transaction();
    other["productId"] = "gems_9999";
    const std::string forged = receipt_of(rig.pki, other);
    const std::size_t g1 = good.find('.');
    const std::size_t g2 = good.find('.', g1 + 1);
    const std::size_t f1 = forged.find('.');
    const std::size_t f2 = forged.find('.', f1 + 1);
    expect_refused(rig.check(good.substr(0, g1) + forged.substr(f1, f2 - f1) + good.substr(g2)), "invalid_signature");
}

TEST_CASE("apple checker: the receipt must be this app's, this transaction and this product") {
    Rig rig;
    rig.ready();
    Json t = transaction();
    t["bundleId"] = "com.example.other";
    auto outcome = rig.check(receipt_of(rig.pki, t));
    expect_refused(outcome, "bundle_mismatch");
    CHECK(outcome.refusal.message.find("com.example.other") != std::string::npos);

    t = transaction();
    t["transactionId"] = "2000000999999";
    expect_refused(rig.check(receipt_of(rig.pki, t)), "transaction_mismatch", 409);

    t = transaction();
    t["productId"] = "gems_9999";
    outcome = rig.check(receipt_of(rig.pki, t));
    expect_refused(outcome, "product_mismatch");
    CHECK(outcome.refusal.message.find("gems_9999") != std::string::npos);
    CHECK(outcome.refusal.message.find("gems_100") != std::string::npos);

    // The store product id, not the catalog id, is what the receipt names.
    CheckContext c = Rig::context(receipt_of(rig.pki, transaction()));
    c.productId = "gems";
    c.storeProductId = "com.example.game.gems100";
    expect_refused(rig.check(c), "product_mismatch");
    t = transaction();
    t["productId"] = "com.example.game.gems100";
    c.receipt = receipt_of(rig.pki, t);
    expect_granted(rig.check(c));
}

TEST_CASE(
    "apple checker: revoked purchases, unknown types, receipts from the future and ended subscriptions are refused") {
    Rig rig;
    rig.ready();
    Json t = transaction();
    t["revocationDate"] = kNowMs - 500;
    t["revocationReason"] = 1;
    auto outcome = rig.check(receipt_of(rig.pki, t));
    expect_refused(outcome, "purchase_revoked");
    CHECK(outcome.refusal.message.find("reason 1") != std::string::npos);

    t = transaction();
    t["type"] = "Gift Card";
    expect_refused(rig.check(receipt_of(rig.pki, t)), "unsupported_product_type");

    // Signed ten minutes ahead of the server's clock: refused; four minutes: inside the allowed skew.
    expect_refused(rig.check(receipt_of(rig.pki, transaction(kNowMs + 10 * 60 * 1000))), "receipt_from_future");
    expect_granted(rig.check(receipt_of(rig.pki, transaction(kNowMs + 4 * 60 * 1000))));

    t = transaction();
    t["type"] = "Auto-Renewable Subscription";
    t["expiresDate"] = kNowMs - 1;
    expect_refused(rig.check(receipt_of(rig.pki, t)), "subscription_expired");
    t["expiresDate"] = kNowMs;
    expect_refused(rig.check(receipt_of(rig.pki, t)), "subscription_expired");
    t.erase("expiresDate");
    expect_refused(rig.check(receipt_of(rig.pki, t)), "invalid_receipt");

    // A date that is there but is not a whole number is a damaged receipt, never "absent" (a revocation must not vanish that way).
    for (const char* key : {"revocationDate", "expiresDate"}) {
        // 2^64-1 is a JSON integer too, but it does not fit a signed 64-bit one (it would wrap to -1).
        for (const Json& bad : {Json("1700000000000"), Json(1.5), Json(true), Json::array(), Json::object(),
                                Json(std::numeric_limits<std::uint64_t>::max())}) {
            Json d = transaction();
            d["type"] = "Auto-Renewable Subscription";
            d["expiresDate"] = kNowMs + 1000000;
            d[key] = bad;
            const auto o = rig.check(receipt_of(rig.pki, d));
            expect_refused(o, "invalid_receipt");
            CHECK(o.refusal.message.find(key) != std::string::npos);
        }
        Json nul = transaction();
        nul[key] = nullptr;  // null still means "not set"
        nul["type"] = "Auto-Renewable Subscription";
        nul["expiresDate"] = kNowMs + 1000000;
        nul["revocationDate"] = nullptr;
        expect_granted(rig.check(receipt_of(rig.pki, nul)));
    }
}

TEST_CASE("apple checker: a section that says enabled false refuses with store_disabled") {
    Rig rig;
    rig.ready(Json::object({{"enabled", false}}));  // no bundle id is needed while it is off
    CHECK_FALSE(rig.checker->enabled());
    CHECK(rig.checker->describe().find("\"enabled\": false") != std::string::npos);
    expect_refused(rig.check(receipt_of(rig.pki, transaction())), "store_disabled");
}

// ---- the section of validator.json -------------------------------------------------------------------------------------------------

TEST_CASE("apple checker: section errors name the pointer and teach") {
    Rig rig;
    auto bad = [&](const Json& section) {
        auto r = rig.configure(section);
        REQUIRE_FALSE(r.ok());
        CHECK_FALSE(r.error().hint.empty());
        return r.error();
    };
    auto e = bad(Json::object({{"bundelId", kBundle}}));
    CHECK(e.message.find("/apple/bundelId") != std::string::npos);
    CHECK(e.hint.find("bundleId") != std::string::npos);  // did you mean
    e = bad(Json::object({{"allowSandbox", true}}));
    CHECK(e.message.find("/apple/bundleId") != std::string::npos);
    e = bad(Json::object({{"bundleId", "com example"}}));
    CHECK(e.message.find("/apple/bundleId") != std::string::npos);
    e = bad(Json::object({{"bundleId", 7}}));
    CHECK(e.message.find("/apple/bundleId") != std::string::npos);
    e = bad(Json::object({{"bundleId", kBundle}, {"allowSandbox", "yes"}}));
    CHECK(e.message.find("/apple/allowSandbox") != std::string::npos);
    e = bad(Json::object({{"bundleId", kBundle}, {"enabled", 1}}));
    CHECK(e.message.find("/apple/enabled") != std::string::npos);
    e = bad(Json::array());
    CHECK(e.message.find("/apple") != std::string::npos);

    // serverApi.
    test_env() = [](const std::string&) { return p8_pem(); };
    auto api = [&](Json serverApi) {
        return bad(Json::object({{"bundleId", kBundle}, {"serverApi", std::move(serverApi)}}));
    };
    e = api(Json::object({{"issuerId", kIssuer}, {"keyId", kKeyId}, {"privateKeyEnv", kKeyEnv}, {"keyID", "x"}}));
    CHECK(e.message.find("/apple/serverApi/keyID") != std::string::npos);
    CHECK(e.hint.find("keyId") != std::string::npos);
    e = api(Json::object({{"keyId", kKeyId}, {"privateKeyEnv", kKeyEnv}}));
    CHECK(e.message.find("/apple/serverApi/issuerId") != std::string::npos);
    e = api(Json::object({{"issuerId", kIssuer}, {"privateKeyEnv", kKeyEnv}}));
    CHECK(e.message.find("/apple/serverApi/keyId") != std::string::npos);
    e = api(Json::object({{"issuerId", kIssuer}, {"keyId", kKeyId}}));
    CHECK(e.message.find("/apple/serverApi/privateKeyEnv") != std::string::npos);
    e = api(Json::object({{"issuerId", "not an id!"}, {"keyId", kKeyId}, {"privateKeyEnv", kKeyEnv}}));
    CHECK(e.message.find("/apple/serverApi/issuerId") != std::string::npos);
    e = api(Json::object({{"issuerId", kIssuer}, {"keyId", "bad key"}, {"privateKeyEnv", kKeyEnv}}));
    CHECK(e.message.find("/apple/serverApi/keyId") != std::string::npos);
    e = api(Json("a string"));
    CHECK(e.message.find("/apple/serverApi") != std::string::npos);

    // The key itself never goes into validator.json: a PEM where the variable's NAME belongs is refused, and the text of the key is
    // never repeated in the error.
    e = api(Json::object({{"issuerId", kIssuer}, {"keyId", kKeyId}, {"privateKeyEnv", p8_pem()}}));
    CHECK(e.message.find("/apple/serverApi/privateKeyEnv") != std::string::npos);
    CHECK(e.message.find("NAME") != std::string::npos);
    CHECK(e.message.find("MIGHAgEA") == std::string::npos);
    CHECK(e.hint.find("MIGHAgEA") == std::string::npos);
}

TEST_CASE(
    "apple checker: the .p8 key comes from the environment, and a missing or unusable one is a configuration error") {
    Rig rig;
    const Json section = online_section();
    test_env() = [](const std::string&) { return std::string(); };
    auto r = rig.configure(section);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/apple/serverApi/privateKeyEnv") != std::string::npos);
    CHECK(r.error().message.find(kKeyEnv) != std::string::npos);

    test_env() = [](const std::string&) { return std::string("this is not a key"); };
    r = rig.configure(section);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/apple/serverApi/privateKeyEnv") != std::string::npos);
    CHECK(r.error().message.find("this is not a key") == std::string::npos);

    test_env() = [](const std::string&) {
        return std::string("-----BEGIN ENCRYPTED PRIVATE KEY-----\nAAAA\n-----END ENCRYPTED PRIVATE KEY-----\n");
    };
    r = rig.configure(section);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("encrypted") != std::string::npos);

    // Another curve than P-256 (the OID of secp384r1 where prime256v1 is).
    std::string other = kP8Hex;
    other.replace(other.find("2a8648ce3d030107"), 16, "2b81040022222222");
    test_env() = [other](const std::string&) { return pem_of(unhex(other), "PRIVATE KEY"); };
    CHECK_FALSE(rig.configure(section).ok());

    test_env() = [](const std::string&) { return p8_pem(); };
    CHECK(rig.configure(section).ok());
    CHECK(rig.checker->describe().find("App Store Server API") != std::string::npos);

    // An EnvironmentFile, a .env file or a hosting panel keeps the key on one line with a literal backslash-n between the lines.
    test_env() = [](const std::string&) {
        std::string text = p8_pem();
        std::string oneLine;
        for (char c : text) {
            if (c == '\n')
                oneLine += "\\n";
            else
                oneLine += c;
        }
        REQUIRE(oneLine.find('\n') == std::string::npos);
        return oneLine;
    };
    auto escaped = rig.configure(section);
    CHECK_MESSAGE(escaped.ok(), (escaped.ok() ? "" : escaped.error().message));

    // A .env file often wraps the value in quotes: one pair is taken off, with real or escaped line breaks.
    test_env() = [](const std::string&) { return "\"" + p8_pem() + "\""; };
    auto quoted = rig.configure(section);
    CHECK_MESSAGE(quoted.ok(), (quoted.ok() ? "" : quoted.error().message));
    test_env() = [](const std::string&) {
        std::string oneLine = "'";
        for (char c : p8_pem()) {
            if (c == '\n')
                oneLine += "\\n";
            else
                oneLine += c;
        }
        return oneLine + "'";
    };
    quoted = rig.configure(section);
    CHECK_MESSAGE(quoted.ok(), (quoted.ok() ? "" : quoted.error().message));

    // Switched off: the key is neither needed nor read.
    test_env() = [](const std::string&) { return std::string(); };
    CHECK(rig.configure(Json::object({{"enabled", false}, {"serverApi", server_api_section()}})).ok());
}

TEST_CASE("apple checker: describe says what is and is not checked") {
    Rig rig;
    rig.ready();
    CHECK(rig.checker->describe().find("com.example.game") != std::string::npos);
    CHECK(rig.checker->describe().find("no serverApi") != std::string::npos);
    CHECK(rig.checker->describe().find("sandbox") == std::string::npos);
    rig.ready(Json::object({{"bundleId", kBundle}, {"allowSandbox", true}}));
    CHECK(rig.checker->describe().find("sandbox") != std::string::npos);
    CHECK(rig.checker->store() == "apple");
}

// ---- the App Store Server API ------------------------------------------------------------------------------------------------------

TEST_CASE(
    "apple checker online: production answers, the token is the developer's ES256 JWT, and the purchase is granted") {
    Rig rig;
    FakeAppStore store([&](const SeenRequest&) { return FakeReply{200, answer_body(rig.pki, transaction())}; });
    point_at(store);
    rig.ready(online_section());
    expect_granted(rig.check(receipt_of(rig.pki, transaction())));

    const auto seen = store.seen();
    REQUIRE(seen.size() == 1);
    CHECK(seen[0].method == "GET");
    CHECK(seen[0].path == std::string("/production/inApps/v1/transactions/") + kTransaction);
    REQUIRE(seen[0].authorization.rfind("Bearer ", 0) == 0);
    auto token = crypto::jws_parse(seen[0].authorization.substr(7));
    REQUIRE(token.ok());
    CHECK(token->alg == "ES256");
    CHECK(token->kid == kKeyId);
    auto key = ec_private_key_from_der(unhex(kP8Hex));
    REQUIRE(key.ok());
    CHECK(crypto::jws_verify(*token, key->public_key()).ok());
    const Json claims = Json::parse(std::string(token->payload.begin(), token->payload.end()));
    CHECK(claims["iss"] == kIssuer);
    CHECK(claims["aud"] == "appstoreconnect-v1");
    CHECK(claims["bid"] == kBundle);
    CHECK(claims["iat"] == kNowMs / 1000);
    const std::int64_t lifetime = claims["exp"].get<std::int64_t>() - claims["iat"].get<std::int64_t>();
    CHECK(lifetime > 0);
    CHECK(lifetime <= 3600);  // Apple refuses a token that lives longer than an hour
}

TEST_CASE(
    "apple checker online: a transaction production does not know is looked up in the sandbox when that is allowed") {
    Rig rig;
    Json t = transaction();
    t["environment"] = "Sandbox";
    FakeAppStore store([&](const SeenRequest& r) {
        if (r.path.rfind("/production/", 0) == 0) return FakeReply{404, kNotFound};
        return FakeReply{200, answer_body(rig.pki, t)};
    });
    point_at(store);
    rig.ready(online_section(true));
    auto outcome = rig.check(receipt_of(rig.pki, t));
    expect_granted(outcome);
    CHECK(outcome.purchase->environment == "sandbox");
    const auto seen = store.seen();
    REQUIRE(seen.size() == 2);
    CHECK(seen[0].path.rfind("/production/", 0) == 0);
    CHECK(seen[1].path.rfind("/sandbox/", 0) == 0);

    // Not allowed: the sandbox is never asked (the receipt is refused first, offline).
    rig.ready(online_section(false));
    expect_refused(rig.check(receipt_of(rig.pki, t)), "environment_not_allowed");
    CHECK(store.seen().size() == 2);
}

TEST_CASE("apple checker online: Apple not knowing the transaction anywhere is transaction_not_found, and says how to "
          "fix it") {
    Rig rig;
    FakeAppStore store([&](const SeenRequest&) { return FakeReply{404, kNotFound}; });
    point_at(store);
    rig.ready(online_section(false));
    auto outcome = rig.check(receipt_of(rig.pki, transaction()));
    expect_refused(outcome, "transaction_not_found");
    CHECK(outcome.refusal.hint.find("allowSandbox") != std::string::npos);
    CHECK(store.seen().size() == 1);

    rig.ready(online_section(true));
    outcome = rig.check(receipt_of(rig.pki, transaction()));
    expect_refused(outcome, "transaction_not_found");
    CHECK(store.seen().size() == 3);  // one more for production and one for the sandbox
}

TEST_CASE("apple checker online: an error body of Apple's with odd types is a refusal, never a crash") {
    Rig rig;
    std::atomic<int> variant{0};
    FakeAppStore store([&](const SeenRequest&) {
        switch (variant.load()) {
            case 0: return FakeReply{500, R"({"errorCode":5000001,"errorMessage":42})"};
            case 1: return FakeReply{400, R"({"errorCode":"4000006","errorMessage":["x"]})"};
            case 2: return FakeReply{404, R"({"errorCode":4040010,"errorMessage":{"a":1}})"};
            default: return FakeReply{400, R"([1,2,3])"};
        }
    });
    point_at(store);
    rig.ready(online_section());
    const std::string receipt = receipt_of(rig.pki, transaction());
    expect_refused(rig.check(receipt), "store_unavailable", 503, true);
    variant = 1;
    expect_refused(rig.check(receipt), "store_rejected");
    variant = 2;
    expect_refused(rig.check(receipt), "transaction_not_found");
    variant = 3;
    expect_refused(rig.check(receipt), "store_rejected");
}

TEST_CASE("apple checker online: a store that does not answer is a retryable refusal, never a grant") {
    Rig rig;
    std::atomic<int> status{401};
    FakeAppStore store([&](const SeenRequest&) { return FakeReply{status.load(), R"({"errorCode":4010001})"}; });
    point_at(store);
    rig.ready(online_section());
    const std::string receipt = receipt_of(rig.pki, transaction());

    auto outcome = rig.check(receipt);
    expect_refused(outcome, "store_unauthorized", 503, true);
    CHECK(outcome.refusal.hint.find(kKeyEnv) != std::string::npos);
    status = 429;
    expect_refused(rig.check(receipt), "store_unavailable", 503, true);
    status = 500;
    expect_refused(rig.check(receipt), "store_unavailable", 503, true);
    status = 503;
    expect_refused(rig.check(receipt), "store_unavailable", 503, true);
    status = 0;  // the connection closes without an answer
    expect_refused(rig.check(receipt), "store_unreachable", 503, true);
    // A refusal that is Apple's decision, not a failure to answer: not retryable.
    status = 400;
    outcome = rig.check(receipt);
    expect_refused(outcome, "store_rejected");
    CHECK(outcome.refusal.message.find("HTTP 400") != std::string::npos);
    CHECK(outcome.refusal.message.find("4010001") != std::string::npos);
}

TEST_CASE("apple checker online: no server at all (nothing listens) is store_unreachable") {
    Rig rig;
    int port = 0;
    {
        auto listener = net::listen_tcp_on("127.0.0.1", 0);
        REQUIRE(listener.ok());
        port = listener->port;
        net::close_socket(listener->socket);  // the port is free again: nobody answers there
    }
    apple_seams().productionBase = "http://127.0.0.1:" + std::to_string(port);
    apple_seams().http = loopback_request;
    test_env() = [](const std::string&) { return p8_pem(); };
    rig.ready(online_section());
    expect_refused(rig.check(receipt_of(rig.pki, transaction())), "store_unreachable", 503, true);
}

TEST_CASE("apple checker online: a refund Apple recorded after it signed the receipt is purchase_revoked") {
    Rig rig;
    Json refunded = transaction();
    refunded["revocationDate"] = kNowMs - 100;
    refunded["revocationReason"] = 0;
    FakeAppStore store([&](const SeenRequest&) { return FakeReply{200, answer_body(rig.pki, refunded)}; });
    point_at(store);
    rig.ready(online_section());
    // The receipt in the player's hands is still clean: offline alone would have granted it.
    const std::string receipt = receipt_of(rig.pki, transaction());
    rig.ready();  // offline only: it would have granted this receipt
    expect_granted(rig.check(receipt));
    rig.ready(online_section());
    auto outcome = rig.check(receipt);
    expect_refused(outcome, "purchase_revoked");
    CHECK(outcome.refusal.message.find("revoked") != std::string::npos);

    // The answer says the subscription ended.
    Json ended = transaction();
    ended["type"] = "Auto-Renewable Subscription";
    ended["expiresDate"] = kNowMs - 1;
    Json running = ended;
    running["expiresDate"] = kNowMs + 1000000;
    FakeAppStore other([&](const SeenRequest&) { return FakeReply{200, answer_body(rig.pki, ended)}; });
    point_at(other);
    rig.ready(online_section());
    expect_refused(rig.check(receipt_of(rig.pki, running)), "subscription_expired");
}

TEST_CASE("apple checker online: an answer that is not Apple's, or that is about something else, is not trusted") {
    Rig rig;
    PkiOptions strangerOptions;
    strangerOptions.seed = 0x50;
    const Pki stranger(strangerOptions);
    std::atomic<int> mode{0};
    Json different = transaction();
    different["productId"] = "gems_9999";
    FakeAppStore store([&](const SeenRequest&) {
        switch (mode.load()) {
            case 0: return FakeReply{200, answer_body(stranger, transaction())};      // signed by another root
            case 1: return FakeReply{200, "{\"signedTransactionInfo\": 7}"};          // no token
            case 2: return FakeReply{200, "not json"};                                // not even JSON
            case 3: return FakeReply{200, answer_body(rig.pki, different)};           // another product
            case 4: return FakeReply{200, "{\"signedTransactionInfo\": \"x.y.z\"}"};  // not a JWS
            default: return FakeReply{200, answer_body(rig.pki, transaction())};
        }
    });
    point_at(store);
    rig.ready(online_section());
    const std::string receipt = receipt_of(rig.pki, transaction());

    mode = 0;
    expect_refused(rig.check(receipt), "untrusted_certificate_chain");
    mode = 1;
    expect_refused(rig.check(receipt), "store_bad_answer", 503, true);
    mode = 2;
    expect_refused(rig.check(receipt), "store_bad_answer", 503, true);
    mode = 3;
    expect_refused(rig.check(receipt), "store_bad_answer", 503, true);
    mode = 4;
    expect_refused(rig.check(receipt), "invalid_receipt");
    mode = 5;
    expect_granted(rig.check(receipt));
}

TEST_CASE("apple checker online: a receipt the offline check refuses never reaches Apple") {
    Rig rig;
    FakeAppStore store([&](const SeenRequest&) { return FakeReply{200, answer_body(rig.pki, transaction())}; });
    point_at(store);
    rig.ready(online_section());
    Json t = transaction();
    t["bundleId"] = "com.example.other";
    expect_refused(rig.check(receipt_of(rig.pki, t)), "bundle_mismatch");
    expect_refused(rig.check("garbage"), "invalid_receipt");
    // A transaction id that is not a number cannot be put in the API's path.
    Json odd = transaction();
    odd["transactionId"] = "12/../34";
    CheckContext c = Rig::context(receipt_of(rig.pki, odd));
    c.transactionId = "12/../34";
    expect_refused(rig.check(c), "invalid_receipt");
    CHECK(store.seen().empty());
}

namespace {
// An environment variable set for one scope (a CI machine's http_proxy must not reroute a request to the loopback store).
struct ScopedVariable {
    std::string name;
    std::optional<std::string> old;
    ScopedVariable(const char* n, const char* value) : name(n) {
        if (const char* cur = std::getenv(n)) old = cur;
        set(value);
    }
    ~ScopedVariable() { set(old ? old->c_str() : nullptr); }
    ScopedVariable(const ScopedVariable&) = delete;
    ScopedVariable& operator=(const ScopedVariable&) = delete;
    void set(const char* value) const {
#if defined(_WIN32)
        _putenv_s(name.c_str(), value ? value : "");
#else
        if (value)
            setenv(name.c_str(), value, 1);
        else
            unsetenv(name.c_str());
#endif
    }
};
}  // namespace

TEST_CASE("apple checker online: the system's own HTTP client reaches the server API too") {
    Rig rig;
    // libcurl takes proxies from the environment; the loopback store is never behind one.
    ScopedVariable noProxyUpper("NO_PROXY", "127.0.0.1,localhost");
    ScopedVariable noProxyLower("no_proxy", "127.0.0.1,localhost");
    FakeAppStore store([&](const SeenRequest&) { return FakeReply{200, answer_body(rig.pki, transaction())}; });
#if defined(_WIN32)
    const bool available = make_system_http_client()->available();
#else
    const bool available = make_curl_http_client()->available();
#endif
    if (!available) {
        MESSAGE("this machine has no HTTP client (libcurl is missing): the real client is not exercised here");
        return;
    }
    point_at(store);
    apple_seams().http = nullptr;  // the checker's own client
    rig.ready(online_section());
    auto outcome = rig.check(receipt_of(rig.pki, transaction()));
    expect_granted(outcome);
    const auto seen = store.seen();
    REQUIRE(seen.size() == 1);
    CHECK(seen[0].authorization.rfind("Bearer ", 0) == 0);
}

// ---- through the validator server, with the game's client ----------------------------------------------------------------------------

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kGame = "com.example.clienttest";

struct ServerRig {
    testing::TempDir tmp;
    net::SocketRuntime sockets;
    ValidatorServer server;
    std::shared_ptr<ValidatorClient> client;
    std::shared_ptr<PurchaseGate> gate;

    // The catalog: the sold product and a dearer one whose store id the receipts of these tests never carry (two products may
    // not share an Apple id: the validator refuses such a file when it loads).
    static Json default_products() {
        return Json::parse(R"({"gems_100":{"type":"consumable"},
                               "gems_10000":{"type":"consumable","apple":"com.example.gems10000"}})");
    }

    explicit ServerRig(const Json& config, const Json& products = default_products()) {
        const std::string path = (tmp.path / "validator.json").string();
        std::ofstream(std::filesystem::path(path), std::ios::binary)
            << Json::object({{"apple", config}, {"products", products}}).dump();
        ValidatorOptions o;
        o.dataDir = (tmp.path / "data").string();
        o.configPath = path;
        o.gameId = kGame;
        o.port = 0;
        o.env = [](const std::string& name) -> std::string {
            if (name == kPackSigningSeedEnv) return kSeedHex;
            return test_env() ? test_env()(name) : std::string();
        };
        auto r = server.start(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        ValidatorClientConfig vc;
        vc.url = "http://127.0.0.1:" + std::to_string(server.status().port);
        vc.gameId = kGame;
        vc.hasPublicKey = true;
        auto seed = seed_from_hex(kSeedHex);
        REQUIRE(seed.ok());
        vc.publicKey = ed25519_keypair_from_seed(*seed).publicKey;
        vc.network.hosts = {"127.0.0.1"};
        client = std::make_shared<ValidatorClient>(std::make_shared<LoopbackHttp>(), vc);
        gate = make_validator_purchase_gate(client);
    }
    ~ServerRig() { server.stop(); }

    PurchaseGateVerdict buy(const std::string& receipt, const std::string& transactionId = kTransaction,
                            const std::string& productId = "gems_100", const std::string& bodyStoreId = {},
                            const std::string& bodyType = "consumable") {
        PurchaseGateRequest request;
        request.store = "apple";
        request.productId = productId;
        request.storeProductId = bodyStoreId.empty() ? productId : bodyStoreId;
        request.productType = bodyType;
        request.transactionId = transactionId;
        request.receipt = receipt;
        auto promise = std::make_shared<std::promise<PurchaseGateVerdict>>();
        auto answer = promise->get_future();
        gate->check(std::move(request), [promise](PurchaseGateVerdict v) { promise->set_value(std::move(v)); });
        REQUIRE(answer.wait_for(std::chrono::seconds(120)) == std::future_status::ready);
        return answer.get();
    }
};

std::int64_t real_now_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::system_clock::now().time_since_epoch())
        .count();
}

}  // namespace

TEST_CASE("apple checker end to end: the game's client gets a signed entitlement for a real-looking receipt, and "
          "refusals with their codes") {
    Rig rig;  // the pinned root and the test PKI
    ServerRig s(Json::object({{"bundleId", kBundle}}));
    CHECK(s.server.status().stores == std::vector<std::string>{"apple"});

    const std::int64_t now = real_now_ms();
    const std::string receipt = receipt_of(rig.pki, transaction(now - 2000));
    auto verdict = s.buy(receipt);
    REQUIRE_MESSAGE(verdict.outcome == PurchaseGateVerdict::Outcome::Granted, (verdict.code + ": " + verdict.message));
    CHECK(verdict.entitlement["productId"] == "gems_100");
    CHECK(verdict.entitlement["transactionId"] == kTransaction);
    CHECK(verdict.entitlement["quantity"] == 1);
    CHECK(verdict.entitlement["duplicate"] == false);
    CHECK(s.server.status().journalEntries == 1);

    // The same receipt again: the same entitlement, granted once.
    verdict = s.buy(receipt);
    REQUIRE(verdict.outcome == PurchaseGateVerdict::Outcome::Granted);
    CHECK(verdict.entitlement["duplicate"] == true);
    CHECK(s.server.status().journalEntries == 1);

    // Another app's receipt for a new transaction.
    Json other = transaction(now - 2000);
    other["bundleId"] = "com.example.other";
    other["transactionId"] = "2000000777777";
    verdict = s.buy(receipt_of(rig.pki, other), "2000000777777");
    CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Refused);
    CHECK(verdict.code == "bundle_mismatch");
    CHECK_FALSE(verdict.message.empty());

    // A receipt that Apple did not sign.
    PkiOptions strangerOptions;
    strangerOptions.seed = 0x60;
    const Pki stranger(strangerOptions);
    Json forged = transaction(now - 2000);
    forged["transactionId"] = "2000000888888";
    verdict = s.buy(receipt_of(stranger, forged), "2000000888888");
    CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Refused);
    CHECK(verdict.code == "untrusted_certificate_chain");

    // The receipt of one transaction offered for another.
    verdict = s.buy(receipt, "2000000555555");
    CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Refused);
    CHECK(verdict.code == "transaction_mismatch");
    CHECK(s.server.status().journalEntries == 1);
}

TEST_CASE(
    "apple checker end to end: the product, its type and its store id come from the catalog, never from the request") {
    Rig rig;
    ServerRig s(Json::object({{"bundleId", kBundle}}));
    const std::int64_t now = real_now_ms();
    const std::string cheap = receipt_of(rig.pki, transaction(now - 2000));  // a receipt for the store's "gems_100"

    // The attack: the cheap receipt sent under the dear product, with the cheap store id in the body so that every check of the
    // request agrees with the receipt. The catalog says the dear product is another store item.
    auto verdict = s.buy(cheap, kTransaction, "gems_10000", "gems_100");
    CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Refused);
    CHECK(verdict.code == "product_mismatch");
    CHECK(s.server.status().journalEntries == 0);

    // A product the catalog does not have, and the same attack under its name.
    verdict = s.buy(cheap, kTransaction, "gems_999999", "gems_100");
    CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Refused);
    CHECK(verdict.code == "unknown_product");
    CHECK(verdict.message.find("gems_10000") == std::string::npos);  // it names nothing but what the client sent
    CHECK(verdict.message.find("gems_999999") != std::string::npos);

    // The catalog's type must agree with what the receipt proves: a catalog that calls the store's consumable a non-consumable.
    {
        ServerRig typed(Json::object({{"bundleId", kBundle}}), Json::parse(R"({"gems_100":{"type":"nonConsumable"}})"));
        verdict = typed.buy(cheap, kTransaction, "gems_100", "gems_100", "consumable");
        CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Refused);
        CHECK(verdict.code == "product_mismatch");
        CHECK(verdict.message.find("consumable") != std::string::npos);
        CHECK(typed.server.status().journalEntries == 0);
    }

    // A wrong storeProductId and productType in the body are ignored: the catalog's decide.
    verdict = s.buy(cheap, kTransaction, "gems_100", "com.example.gems10000", "subscription");
    REQUIRE_MESSAGE(verdict.outcome == PurchaseGateVerdict::Outcome::Granted, (verdict.code + ": " + verdict.message));
    CHECK(verdict.entitlement["productId"] == "gems_100");
    CHECK(verdict.entitlement["storeProductId"] == "gems_100");
    CHECK(verdict.entitlement["type"] == "consumable");
}

TEST_CASE("apple checker end to end: with serverApi a refund Apple knows about stops the grant, and a store that is "
          "down leaves it pending") {
    Rig rig;
    std::atomic<int> mode{0};  // 0: Apple answers the clean transaction, 1: refunded, 2: down
    const std::int64_t now = real_now_ms();
    Json refunded = transaction(now - 2000);
    refunded["revocationDate"] = now - 100;
    FakeAppStore store([&](const SeenRequest&) {
        switch (mode.load()) {
            case 0: return FakeReply{200, answer_body(rig.pki, transaction(now - 2000))};
            case 1: return FakeReply{200, answer_body(rig.pki, refunded)};
            default: return FakeReply{503, "{}"};
        }
    });
    point_at(store);
    ServerRig s(Json::object({{"bundleId", kBundle}, {"serverApi", server_api_section()}}));
    const std::string receipt = receipt_of(rig.pki, transaction(now - 2000));

    mode = 2;
    auto verdict = s.buy(receipt);
    CHECK(verdict.outcome ==
          PurchaseGateVerdict::Outcome::Pending);  // retryable: the game keeps the purchase unfinished
    CHECK(s.server.status().journalEntries == 0);
    mode = 1;
    verdict = s.buy(receipt);
    CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Refused);
    CHECK(verdict.code == "purchase_revoked");
    CHECK(s.server.status().journalEntries == 0);
    mode = 0;
    verdict = s.buy(receipt);
    CHECK(verdict.outcome == PurchaseGateVerdict::Outcome::Granted);
    CHECK(s.server.status().journalEntries == 1);
}
