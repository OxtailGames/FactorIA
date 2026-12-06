// The ownership route and the Play Integrity judge (tools/common/src/validator_integrity.cpp, validator_play_integrity.cpp,
// validator_ownership.cpp): each field of the verdict, the nonce and the age of the token, what Google's errors become, the
// "integrity" section of validator.json, and the purchase route's integrityToken with and without integrity.require.
//
// Google is a lambda in the checker hooks (no socket): it answers the OAuth token endpoint, the Play Integrity decode call and the
// Developer API's product read, and records what it was asked. The service account is a throw-away RSA key of
// engine/core/tests/pubkey_vectors.h (its PEM form is built here from the DER bytes).
#include <doctest.h>

#include <atomic>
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
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/pubkey.h"
#include "fa/platform/http.h"
#include "fa/runtime/ownership_gate.h"
#include "fa/runtime/validator_client.h"
#include "fa/services/fake_platform.h"
#include "fa/services/platform.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_google.h"
#include "fa/tooling/validator_integrity.h"
#include "fa/tooling/validator_journal.h"
#include "test_helpers.h"

#if defined(__clang__)
#pragma clang diagnostic ignored "-Wunused-const-variable"
#endif
#include "../../../engine/core/tests/pubkey_vectors.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kPublicHex = "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a";
constexpr const char* kGame = "com.example.integritytest";
constexpr const char* kPackage = "com.example.game";
constexpr const char* kAccountEnv = "GOOGLE_SA";
constexpr const char* kAccountEmail = "validator@example-project.iam.gserviceaccount.com";
constexpr std::int64_t kNow = 1700000000000LL;
constexpr const char* kPlayToken = "play-integrity-token-0001";

std::string base64_of(const std::vector<std::uint8_t>& data) {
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

std::vector<std::uint8_t> unhex(std::string_view hexText) {
    std::vector<std::uint8_t> out;
    for (std::size_t i = 0; i + 1 < hexText.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(hexText.substr(i, 2)), nullptr, 16)));
    return out;
}

std::string account_json() {
    const std::string b64 = base64_of(unhex(kRsa3072Pkcs8));
    std::string pem = "-----BEGIN PRIVATE KEY-----\n";
    for (std::size_t i = 0; i < b64.size(); i += 64) pem += b64.substr(i, 64) + "\n";
    pem += "-----END PRIVATE KEY-----\n";
    return Json::object({{"type", "service_account"},
                         {"project_id", "example-project"},
                         {"private_key_id", "kid-1"},
                         {"private_key", pem},
                         {"client_email", kAccountEmail},
                         {"token_uri", "https://oauth2.googleapis.com/token"}})
        .dump();
}

crypto::Ed25519PublicKey public_key() {
    auto k = crypto::public_key_from_hex(kPublicHex);
    REQUIRE(k.ok());
    return *k;
}

// What Play Integrity's decode call returns for a good token made for `nonce` at kNow; `replace` changes top-level members of
// tokenPayloadExternal.
Json payload_for(const std::string& nonce, const std::map<std::string, Json>& replace = {}) {
    Json p = Json::object(
        {{"requestDetails",
          Json::object(
              {{"requestPackageName", kPackage}, {"nonce", nonce}, {"timestampMillis", std::to_string(kNow - 5000)}})},
         {"appIntegrity", Json::object({{"appRecognitionVerdict", "PLAY_RECOGNIZED"}, {"packageName", kPackage}})},
         {"deviceIntegrity", Json::object({{"deviceRecognitionVerdict", Json::array({"MEETS_DEVICE_INTEGRITY"})}})},
         {"accountDetails", Json::object({{"appLicensingVerdict", "LICENSED"}})}});
    for (const auto& [k, v] : replace) p[k] = v;
    return p;
}

Json decoded(Json payload) { return Json::object({{"tokenPayloadExternal", std::move(payload)}}); }

// A fake Google behind the hooks' transport: the answer of the decode call is whatever `decode` makes of the request, until it is
// changed. Everything it was asked is kept (under a lock: the server's workers call it, though these tests call from one thread).
struct World {
    std::mutex mutex;
    std::function<HttpResponse(const HttpRequest&)> decode;
    std::atomic<bool> down{false};
    std::atomic<bool> timeout{false};
    std::atomic<bool> decodeDown{false};  // only the Play Integrity API is unreachable
    std::vector<HttpRequest> decodes;
    std::vector<std::string> scopes;  // the scope of every access token asked for
    std::vector<std::string> tokenBodies;
    int products = 0;
    int tokensIssued = 0;
    int rejectTokens = 0;  // the next N decode calls answer 401

    World() {
        GoogleCheckerHooks hooks;
        hooks.tokenUrl = "http://google.test/token";
        hooks.apiBaseUrl = "http://google.test";
        hooks.integrityApiBaseUrl = "http://integrity.test";
        hooks.transport = [this](const HttpRequest& r) { return answer(r); };
        set_google_checker_hooks(std::move(hooks));
    }
    ~World() { set_google_checker_hooks({}); }
    World(const World&) = delete;
    World& operator=(const World&) = delete;

    static HttpResponse json_answer(int status, const Json& body) {
        HttpResponse r;
        r.ok = true;
        r.status = status;
        r.body = body.dump();
        return r;
    }
    // The decoded token: the nonce comes from `nonce`, so a test says what the game asked.
    void answers(Json payload) {
        std::lock_guard<std::mutex> lock(mutex);
        decode = [payload](const HttpRequest&) { return json_answer(200, decoded(payload)); };
    }
    void answers_status(int status, Json body = Json::object({{"error", Json::object({{"message", "nope"}})}})) {
        std::lock_guard<std::mutex> lock(mutex);
        decode = [status, body](const HttpRequest&) { return json_answer(status, body); };
    }
    std::size_t decode_calls() {
        std::lock_guard<std::mutex> lock(mutex);
        return decodes.size();
    }

    HttpResponse answer(const HttpRequest& r) {
        if (timeout) {
            HttpResponse failure;
            failure.timedOut = true;
            failure.error = "the request to integrity.test timed out after 10 s";
            return failure;
        }
        if (down || (decodeDown && r.url.find(":decodeIntegrityToken") != std::string::npos)) {
            HttpResponse failure;
            failure.error = "could not connect to playintegrity.googleapis.com";
            failure.hint = "Check the network.";
            return failure;
        }
        std::lock_guard<std::mutex> lock(mutex);
        if (r.url == "http://google.test/token") {
            tokenBodies.push_back(r.body);
            const std::size_t at = r.body.find("assertion=");
            const std::string jwt = at == std::string::npos ? std::string() : r.body.substr(at + 10);
            const std::size_t dot = jwt.find('.');
            const std::size_t dot2 = dot == std::string::npos ? dot : jwt.find('.', dot + 1);
            if (dot2 != std::string::npos) {
                auto claims = crypto::base64url_decode(jwt.substr(dot + 1, dot2 - dot - 1));
                if (claims.ok()) {
                    const Json j = Json::parse(std::string(claims->begin(), claims->end()), nullptr, false);
                    if (j.is_object()) scopes.push_back(j.value("scope", std::string()));
                }
            }
            return json_answer(200, Json::object({{"access_token", "access-" + std::to_string(++tokensIssued)},
                                                  {"expires_in", 3600},
                                                  {"token_type", "Bearer"}}));
        }
        if (r.url.find(":decodeIntegrityToken") != std::string::npos) {
            decodes.push_back(r);
            if (rejectTokens > 0) {
                --rejectTokens;
                return json_answer(401, Json::object({{"error", Json::object({{"message", "expired"}})}}));
            }
            REQUIRE(decode);
            return decode(r);
        }
        if (r.url.find("/purchases/products/") != std::string::npos) {
            ++products;
            const std::string purchaseToken = r.url.substr(r.url.rfind("/tokens/") + 8);
            return json_answer(200, Json::object({{"kind", "androidpublisher#productPurchase"},
                                                  {"purchaseTimeMillis", "1700000000000"},
                                                  {"purchaseState", 0},
                                                  {"consumptionState", 0},
                                                  {"orderId", "GPA.3333-4444-5555-66666"},
                                                  {"quantity", 1},
                                                  {"purchaseToken", purchaseToken},
                                                  {"productId", "gems_100_gp"}}));
        }
        return json_answer(404, Json::object({{"error", "unexpected " + r.url}}));
    }
};

// A validator app with the given validator.json and a service account in the environment.
struct Fixture {
    World world;
    fa::testing::TempDir tmp;
    std::unique_ptr<ValidatorApp> app;
    std::string error;
    int counter = 0;
    std::int64_t clock = kNow;

    static Json integrity_on(bool require = false) {
        return Json::object({{"require", require}, {"playIntegrity", Json::object()}});
    }
    static Json google() {
        return Json::object({{"packageName", kPackage}, {"developerApi", {{"serviceAccountEnv", kAccountEnv}}}});
    }
    static Json standard(const Json& integrity) {
        Json c = Json::object(
            {{"google", google()},
             {"products",
              Json::object({{"gems_100", Json::object({{"type", "consumable"}, {"google", "gems_100_gp"}})}})}});
        if (!integrity.is_null()) c["integrity"] = integrity;
        return c;
    }

    explicit Fixture(const Json& config = standard(integrity_on())) { start(config); }

    void start(const Json& config) {
        app.reset();
        error.clear();
        const stdfs::path file = tmp.path / "validator.json";
        std::ofstream(file, std::ios::binary) << config.dump();
        ValidatorOptions o;
        o.dataDir = fs::path_to_utf8(tmp.path / "data");
        o.configPath = fs::path_to_utf8(file);
        o.gameId = kGame;
        o.nowMs = [this] { return clock; };
        const std::string account = account_json();
        o.env = [account](const std::string& name) -> std::string {
            if (name == kPackSigningSeedEnv) return kSeedHex;
            return name == kAccountEnv ? account : std::string();
        };
        auto r = ValidatorApp::create(o, nullptr);
        if (!r.ok()) {
            error = r.error().message + " | " + r.error().hint;
            return;
        }
        app = std::move(*r);
    }

    std::string nonce() { return "ownership-nonce-" + std::to_string(1000 + counter++); }
    // kPlayToken for the first request, another text for each one after it.
    static std::string tokenText(int n) {
        return n == 0 ? std::string(kPlayToken) : std::string(kPlayToken) + "-" + std::to_string(n);
    }

    // A request and its signed answer, verified with the project's key.
    struct Answer {
        int status = 0;
        ValidatorResult verified;
        Json body;
    };
    Answer post(const std::string& path, Json body, const std::string& expectedKind) {
        const std::string nonceText = body["nonce"].get<std::string>();
        const ValidatorResponse r = app->handle("POST", path, body.dump(), "10.0.0.1", 0);
        Answer a;
        a.status = r.status;
        a.verified = validator_verify_answer(r.body, public_key(), expectedKind, nonceText, kGame);
        a.body = Json::parse(r.body, nullptr, false);
        return a;
    }
    Json ownership_body(const std::string& nonceText, const std::string& kind = "playIntegrity",
                        const std::string& token = kPlayToken) {
        return Json::object({{"v", 1},
                             {"gameId", kGame},
                             {"nonce", nonceText},
                             {"proof", Json::object({{"kind", kind}, {"token", token}})}});
    }
    // The ownership of a token made for the request's own nonce, with `replace` changing the decoded payload.
    Answer own(const std::map<std::string, Json>& replace = {}, const std::string& expectedKind = "ownership") {
        REQUIRE_MESSAGE(app != nullptr, error);
        const std::string token = tokenText(counter);  // a token is accepted once: every request has its own
        const std::string n = nonce();
        world.answers(payload_for(n, replace));
        return post("/v1/ownership", ownership_body(n, "playIntegrity", token), expectedKind);
    }
    // A purchase request. The challenge the token was made for is the request's nonce (the server refuses any other).
    Json purchase_body(const std::string& transactionId, const std::string& token, const std::string& challenge) {
        Json b = Json::object({{"v", 1},
                               {"gameId", kGame},
                               {"nonce", challenge.empty() ? nonce() : challenge},
                               {"store", "google"},
                               {"productId", "gems_100"},
                               {"transactionId", transactionId}});
        if (!token.empty()) b["integrityToken"] = token;
        if (!challenge.empty()) b["integrityChallenge"] = challenge;
        return b;
    }
    std::string read_file(const char* name) const {
        std::ifstream in(tmp.path / "data" / name, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
};

void expect_refused(const Fixture::Answer& a, int status, const std::string& code, bool retryable) {
    CHECK(a.status == status);
    CHECK(a.verified.failure == ValidatorFailure::Refused);
    CHECK(a.verified.code == code);
    CHECK(a.verified.retryable == retryable);
    CHECK(!a.verified.message.empty());
}

}  // namespace

// ---- the verdict, field by field -------------------------------------------------------------------------------------------

TEST_CASE("ownership: a token for this app, this request and a trusted device that Google says is LICENSED is owned") {
    Fixture f;
    const auto a = f.own();
    REQUIRE_MESSAGE(a.verified.ok, a.verified.message);
    CHECK(a.status == 200);
    const Json& p = a.verified.payload;
    CHECK(p["kind"] == "ownership");
    CHECK(p["owned"] == true);
    CHECK(p["ownershipKind"] == "purchased");
    CHECK(p["proofKind"] == "playIntegrity");
    CHECK(p["dlc"].is_array());
    CHECK(p["time"].get<long long>() == kNow);
    const Json& v = p["verdict"];
    CHECK(v["valid"] == true);
    CHECK(v["trusted"] == true);
    CHECK(v["ok"] == true);
    CHECK(!v.contains("problem"));
    CHECK(v["requestPackageName"] == kPackage);
    CHECK(v["appRecognitionVerdict"] == "PLAY_RECOGNIZED");
    CHECK(v["deviceRecognitionVerdict"][0] == "MEETS_DEVICE_INTEGRITY");
    CHECK(v["appLicensingVerdict"] == "LICENSED");
    for (const char* check : {"package", "nonce", "fresh", "app", "device", "licensed"})
        CHECK(v["checks"][check] == true);
    // What was asked of Google: the token, on the Play Integrity API of the app's package, with a token of the right scope.
    REQUIRE(f.world.decodes.size() == 1);
    CHECK(f.world.decodes[0].url == "http://integrity.test/v1/com.example.game:decodeIntegrityToken");
    CHECK(f.world.decodes[0].method == "POST");
    CHECK(Json::parse(f.world.decodes[0].body)["integrity_token"] == kPlayToken);
    REQUIRE(f.world.scopes.size() == 1);
    CHECK(f.world.scopes[0] == "https://www.googleapis.com/auth/playintegrity");
}

TEST_CASE("ownership: the license verdicts UNLICENSED and UNEVALUATED are answered as not owned, with the verdict") {
    Fixture f;
    for (const char* licensing : {"UNLICENSED", "UNEVALUATED", "LICENSE_UNKNOWN"}) {
        INFO(licensing);
        const auto a = f.own({{"accountDetails", Json::object({{"appLicensingVerdict", licensing}})}});
        REQUIRE_MESSAGE(a.verified.ok, a.verified.message);
        CHECK(a.verified.payload["owned"] == false);
        CHECK(a.verified.payload["ownershipKind"] == "unknown");
        CHECK(a.verified.payload["verdict"]["ok"] ==
              true);  // a real proof of a real app, from a player who does not have it
        CHECK(a.verified.payload["verdict"]["appLicensingVerdict"] == licensing);
        CHECK(a.verified.payload["verdict"]["checks"]["licensed"] == false);
    }
    const auto none = f.own({{"accountDetails", Json::object()}});
    REQUIRE(none.verified.ok);
    CHECK(none.verified.payload["owned"] == false);
}

TEST_CASE("ownership: a token that is not a proof for this app and this request is refused, whatever else it says") {
    struct Case {
        const char* name;
        std::map<std::string, Json> replace;
        const char* problem;
    };
    const std::vector<Case> cases = {
        {"another package",
         {{"requestDetails", Json::object({{"requestPackageName", "com.other.app"},
                                           {"nonce", "x"},
                                           {"timestampMillis", std::to_string(kNow - 1000)}})}},
         "package_mismatch"},
        {"a token that is five minutes and a second old",
         {{"requestDetails", Json::object({{"requestPackageName", kPackage},
                                           {"nonce", "x"},
                                           {"timestampMillis", std::to_string(kNow - 301000)}})}},
         "stale_token"},
        {"a token from two minutes in the future",
         {{"requestDetails", Json::object({{"requestPackageName", kPackage},
                                           {"nonce", "x"},
                                           {"timestampMillis", std::to_string(kNow + 120000)}})}},
         "stale_token"},
        {"no timestamp",
         {{"requestDetails", Json::object({{"requestPackageName", kPackage}, {"nonce", "x"}})}},
         "stale_token"},
        {"a timestamp that is not a number",
         {{"requestDetails",
           Json::object({{"requestPackageName", kPackage}, {"nonce", "x"}, {"timestampMillis", "soon"}})}},
         "stale_token"},
    };
    Fixture f;
    for (const Case& c : cases) {
        INFO(c.name);
        std::map<std::string, Json> replace = c.replace;
        // A nonce that is the request's own, so that the nonce is not what fails (the first two cases set "x" on purpose to
        // show the package or the age is found first or in order).
        Json& details = replace["requestDetails"];
        const std::string n = f.nonce();
        details["nonce"] = n;
        f.world.answers(payload_for(n, replace));
        const auto a = f.post("/v1/ownership", f.ownership_body(n), "ownership");
        expect_refused(a, 403, "proof_refused", false);
        CHECK(a.verified.message.find(c.problem) != std::string::npos);
    }
    // The verdict of a refused proof is in the journal for the operator.
    const std::string journal = f.read_file("ownership.jsonl");
    CHECK(journal.find("\"problem\":\"package_mismatch\"") != std::string::npos);
    CHECK(journal.find("\"problem\":\"stale_token\"") != std::string::npos);
}

TEST_CASE("ownership: the nonce of the token must be the request's: another one (a replay) and none are refused") {
    Fixture f;
    const std::string n = f.nonce();
    f.world.answers(payload_for("a-nonce-of-another-request-00000000"));
    const auto replay = f.post("/v1/ownership", f.ownership_body(n), "ownership");
    expect_refused(replay, 403, "proof_refused", false);
    CHECK(replay.verified.message.find("nonce_mismatch") != std::string::npos);

    // No nonce in the decoded token at all.
    Json bare = payload_for("unused");
    bare["requestDetails"].erase("nonce");
    const std::string n2 = f.nonce();
    f.world.answers(bare);
    const auto none = f.post("/v1/ownership", f.ownership_body(n2), "ownership");
    expect_refused(none, 403, "proof_refused", false);
    CHECK(none.verified.message.find("nonce_mismatch") != std::string::npos);

    // A "standard" request carries the nonce as requestHash.
    Json hashed = payload_for("unused");
    const std::string n3 = f.nonce();
    hashed["requestDetails"].erase("nonce");
    hashed["requestDetails"]["requestHash"] = n3;
    f.world.answers(hashed);
    const auto standard = f.post("/v1/ownership", f.ownership_body(n3), "ownership");
    REQUIRE_MESSAGE(standard.verified.ok, standard.verified.message);
    CHECK(standard.verified.payload["owned"] == true);
}

TEST_CASE("ownership: a valid proof of an app or a device the store does not trust is answered, not owned") {
    Fixture f;
    const auto sideloaded =
        f.own({{"appIntegrity", Json::object({{"appRecognitionVerdict", "UNRECOGNIZED_VERSION"}})}});
    REQUIRE_MESSAGE(sideloaded.verified.ok, sideloaded.verified.message);
    CHECK(sideloaded.verified.payload["owned"] == false);
    CHECK(sideloaded.verified.payload["verdict"]["valid"] == true);
    CHECK(sideloaded.verified.payload["verdict"]["trusted"] == false);
    CHECK(sideloaded.verified.payload["verdict"]["problem"] == "app_not_recognized");
    CHECK(sideloaded.verified.payload["verdict"]["appRecognitionVerdict"] == "UNRECOGNIZED_VERSION");

    const auto unmet = f.own({{"appIntegrity", Json::object()}});
    REQUIRE(unmet.verified.ok);
    CHECK(unmet.verified.payload["verdict"]["problem"] == "app_not_recognized");

    const auto emulator = f.own({{"deviceIntegrity", Json::object({{"deviceRecognitionVerdict", Json::array()}})}});
    REQUIRE(emulator.verified.ok);
    CHECK(emulator.verified.payload["owned"] == false);
    CHECK(emulator.verified.payload["verdict"]["problem"] == "device_not_trusted");
    CHECK(emulator.verified.payload["verdict"]["checks"]["device"] == false);

    const auto basic = f.own(
        {{"deviceIntegrity", Json::object({{"deviceRecognitionVerdict", Json::array({"MEETS_BASIC_INTEGRITY"})}})}});
    REQUIRE(basic.verified.ok);
    CHECK(basic.verified.payload["verdict"]["problem"] == "device_not_trusted");

    const auto missing = f.own({{"deviceIntegrity", Json::object()}});
    REQUIRE(missing.verified.ok);
    CHECK(missing.verified.payload["verdict"]["problem"] == "device_not_trusted");

    // A device that meets the strong level also meets the device level when Google lists both.
    const auto strong = f.own(
        {{"deviceIntegrity",
          Json::object({{"deviceRecognitionVerdict", Json::array({"MEETS_BASIC_INTEGRITY", "MEETS_DEVICE_INTEGRITY",
                                                                  "MEETS_STRONG_INTEGRITY"})}})}});
    REQUIRE(strong.verified.ok);
    CHECK(strong.verified.payload["owned"] == true);
}

TEST_CASE("ownership: deviceVerdicts, requireRecognizedApp and maxAgeSeconds change what is trusted") {
    Json section = Json::object({{"deviceVerdicts", Json::array({"MEETS_STRONG_INTEGRITY"})}});
    Fixture strong(Fixture::standard(Json::object({{"playIntegrity", section}})));
    const auto deviceOnly = strong.own();
    REQUIRE(deviceOnly.verified.ok);
    CHECK(deviceOnly.verified.payload["verdict"]["problem"] == "device_not_trusted");

    Fixture lax(Fixture::standard(Json::object(
        {{"playIntegrity", Json::object({{"deviceVerdicts", Json::array()}, {"requireRecognizedApp", false}})}})));
    const auto sideloaded =
        lax.own({{"appIntegrity", Json::object({{"appRecognitionVerdict", "UNRECOGNIZED_VERSION"}})},
                 {"deviceIntegrity", Json::object()}});
    REQUIRE(sideloaded.verified.ok);
    CHECK(sideloaded.verified.payload["owned"] == true);

    Fixture quick(Fixture::standard(Json::object({{"maxAgeSeconds", 10}, {"playIntegrity", Json::object()}})));
    const std::string n = quick.nonce();
    quick.world.answers(
        payload_for(n, {{"requestDetails", Json::object({{"requestPackageName", kPackage},
                                                         {"nonce", n},
                                                         {"timestampMillis", std::to_string(kNow - 11000)}})}}));
    expect_refused(quick.post("/v1/ownership", quick.ownership_body(n), "ownership"), 403, "proof_refused", false);
}

// ---- Google's errors ---------------------------------------------------------------------------------------------------------

TEST_CASE("ownership: Google that cannot decode the token, cannot be reached or refuses the account is told apart") {
    Fixture f;
    const std::string n = f.nonce();
    const Json body = f.ownership_body(n);

    f.world.answers_status(400);
    const auto bad = f.post("/v1/ownership", body, "ownership");
    expect_refused(bad, 403, "invalid_proof", false);

    for (const int status : {403, 500, 503, 429}) {
        INFO(status);
        f.world.answers_status(
            status,
            Json::object({{"error", Json::object({{"message", "PERMISSION_DENIED " + std::string(kAccountEmail)}})}}));
        const auto a = f.post("/v1/ownership", f.ownership_body(f.nonce()), "ownership");
        expect_refused(a, 503, "store_unavailable", true);
        // What went wrong is for the operator's log: the player's game never sees the service account.
        CHECK(a.verified.message.find(kAccountEmail) == std::string::npos);
        CHECK(a.verified.hint.find(kAccountEmail) == std::string::npos);
    }

    f.world.answers(payload_for("x"));
    f.world.down = true;
    expect_refused(f.post("/v1/ownership", f.ownership_body(f.nonce()), "ownership"), 503, "store_unavailable", true);
    f.world.down = false;
    f.world.timeout = true;
    expect_refused(f.post("/v1/ownership", f.ownership_body(f.nonce()), "ownership"), 503, "store_unavailable", true);
    f.world.timeout = false;

    // An answer without the decoded token (not what Play Integrity returns) is not a verdict.
    {
        std::lock_guard<std::mutex> lock(f.world.mutex);
        f.world.decode = [](const HttpRequest&) { return World::json_answer(200, Json::object({{"other", 1}})); };
    }
    expect_refused(f.post("/v1/ownership", f.ownership_body(f.nonce()), "ownership"), 503, "store_unavailable", true);
    // None of those was judged: nothing was written for them.
    CHECK(f.read_file("ownership.jsonl").empty());
}

TEST_CASE("ownership: an access token Google revoked is replaced once, then the call is made again") {
    Fixture f;
    f.world.rejectTokens = 1;
    const auto a = f.own();
    REQUIRE_MESSAGE(a.verified.ok, a.verified.message);
    CHECK(a.verified.payload["owned"] == true);
    CHECK(f.world.tokensIssued == 2);
    CHECK(f.world.decodes.size() == 2);
    CHECK(f.world.decodes[0].headers != f.world.decodes[1].headers);  // the second carries the new access token
}

TEST_CASE("ownership: the access token is kept between requests and every Google call has a deadline") {
    Fixture f;
    REQUIRE(f.own().verified.ok);
    REQUIRE(f.own().verified.ok);
    CHECK(f.world.tokensIssued == 1);
    CHECK(f.world.decodes.size() == 2);
    for (const HttpRequest& r : f.world.decodes) CHECK(r.timeoutSec <= 15.0);
}

namespace {

// The validator's app behind an HttpClient with no socket: what the game's gate posts is handled by the app, and its signed answer
// goes back as the HTTP answer. `lastNonce` is the nonce of the request being handled (a Play token is made for it).
class InProcessValidator final : public HttpClient {
public:
    explicit InProcessValidator(ValidatorApp& app) : app_(app) {}
    std::string name() const override { return "in-process validator"; }
    bool available() const override { return true; }
    void send(HttpRequest request, HttpDone done) override {
        const std::size_t host = request.url.find("//");
        const std::size_t path = host == std::string::npos ? std::string::npos : request.url.find('/', host + 2);
        const Json body = Json::parse(request.body, nullptr, false);
        if (body.is_object()) lastNonce = body.value("nonce", std::string());
        paths.push_back(path == std::string::npos ? std::string() : request.url.substr(path));
        const ValidatorResponse r = app_.handle(request.method, paths.back(), request.body, "10.0.0.1", 0);
        HttpResponse out;
        out.ok = true;
        out.status = r.status;
        out.body = r.body;
        done(std::move(out));
    }
    std::string lastNonce;
    std::vector<std::string> paths;

private:
    ValidatorApp& app_;
};

}  // namespace

TEST_CASE("ownership: the game's gate and the validator's route agree end to end, with a Play judge behind it") {
    Fixture f;
    REQUIRE_MESSAGE(f.app != nullptr, f.error);
    auto http = std::make_shared<InProcessValidator>(*f.app);
    {
        // Google's decode answer carries the nonce of the request that is being handled: the one the game's gate made.
        std::lock_guard<std::mutex> lock(f.world.mutex);
        f.world.decode = [http](const HttpRequest&) {
            return World::json_answer(200, decoded(payload_for(http->lastNonce)));
        };
    }
    ValidatorClientConfig vc;
    vc.url = "https://validator.example.com";
    vc.gameId = kGame;
    vc.hasPublicKey = true;
    vc.publicKey = public_key();
    vc.network.hosts = {"validator.example.com"};

    PlatformServices ps;
    auto catalog = load_platform_catalog(Json::parse(R"({ "validator": { "url": "https://validator.example.com" } })"));
    REQUIRE_MESSAGE(catalog.ok(), (catalog.ok() ? std::string() : catalog.error().to_string()));
    ps.set_catalog(catalog.value());
    ps.set_backend(std::make_unique<FakeBackend>());
    ps.set_network(vc.network);
    ps.set_ownership_gate(
        make_validator_ownership_gate(std::make_shared<ValidatorClient>(http, vc), [] { return kNow; }));
    // The store's own answer says owned and carries the Play Integrity token it made for the game's nonce.
    Json result = Json::object({{"owned", false}, {"kind", "unknown"}, {"dlc", Json::array()}});
    result["proof"] = Json::object({{"kind", "playIntegrity"}, {"token", kPlayToken}});
    REQUIRE(ps.fake()->respond("ownership.get", Json::object({{"result", result}})).ok());

    auto started = ps.start("ownership.get", Json::object());
    REQUIRE_MESSAGE(started.ok(), (started.ok() ? std::string() : started.error().to_string()));
    PlatformAnswer answer;
    bool answered = false;
    if (started->answer) {
        answer = *started->answer;
        answered = true;
    }
    for (int i = 0; i < 6 && !answered; ++i) {
        ps.frame();
        for (auto& a : ps.take_answers())
            if (a.id == started->id) {
                answer = a;
                answered = true;
            }
    }
    REQUIRE_MESSAGE(answered, "ownership.get was never answered");
    REQUIRE_MESSAGE(answer.ok, answer.error.message);
    // The server's verdict, not the device's: Google says LICENSED on a trusted device, so purchased, owned and verified.
    CHECK(answer.result["owned"] == true);
    CHECK(answer.result["kind"] == "purchased");
    CHECK(answer.result["verified"] == true);
    CHECK_FALSE(answer.result.contains("validatorError"));
    CHECK(http->paths == std::vector<std::string>{"/v1/ownership"});
    CHECK(f.world.decode_calls() == 1);
    CHECK(f.read_file("ownership.jsonl").find("\"proofKind\":\"playIntegrity\"") != std::string::npos);
    CHECK(f.read_file("ownership.jsonl").find(kPlayToken) == std::string::npos);
}

TEST_CASE("ownership: requests that find the access token missing at the same time ask Google for one") {
    Fixture f;
    constexpr int kThreads = 8;
    std::string nonces[kThreads], tokens[kThreads];
    std::map<std::string, std::string> nonceOf;  // token -> the nonce Google's answer carries
    for (int i = 0; i < kThreads; ++i) {
        nonces[i] = f.nonce();
        tokens[i] = Fixture::tokenText(i);
        nonceOf[tokens[i]] = nonces[i];
    }
    {
        std::lock_guard<std::mutex> lock(f.world.mutex);
        f.world.decode = [nonceOf](const HttpRequest& r) {
            const Json body = Json::parse(r.body, nullptr, false);
            const std::string token = body.is_object() ? body.value("integrity_token", std::string()) : std::string();
            const auto it = nonceOf.find(token);
            return World::json_answer(200, decoded(payload_for(it == nonceOf.end() ? std::string() : it->second)));
        };
    }
    std::atomic<int> ready{0};
    int status[kThreads] = {};
    std::thread threads[kThreads];
    for (int i = 0; i < kThreads; ++i)
        threads[i] = std::thread([&, i] {
            ++ready;
            while (ready < kThreads) std::this_thread::yield();
            const Json body = f.ownership_body(nonces[i], "playIntegrity", tokens[i]);
            status[i] =
                f.app->handle("POST", "/v1/ownership", body.dump(), "10.0.0." + std::to_string(i + 1), 0).status;
        });
    for (auto& t : threads) t.join();
    for (int i = 0; i < kThreads; ++i) CHECK_MESSAGE(status[i] == 200, "request " << i);
    CHECK(f.world.tokensIssued == 1);  // one thread asked for the access token, the others waited for its answer
    CHECK(f.world.decode_calls() == kThreads);
}

// ---- the request ---------------------------------------------------------------------------------------------------------------

TEST_CASE("ownership: a request without a usable proof is a signed bad_request that names the field") {
    Fixture f;
    const auto refuse = [&](Json body, const std::string& pointer) {
        INFO(pointer);
        const auto a = f.post("/v1/ownership", std::move(body), "ownership");
        expect_refused(a, 400, "bad_request", false);
        CHECK(a.verified.message.find(pointer) != std::string::npos);
    };
    Json none = f.ownership_body(f.nonce());
    none.erase("proof");
    refuse(none, "/proof");
    Json notObject = f.ownership_body(f.nonce());
    notObject["proof"] = "abc";
    refuse(notObject, "/proof");
    Json noKind = f.ownership_body(f.nonce());
    noKind["proof"].erase("kind");
    refuse(noKind, "/proof/kind");
    Json noToken = f.ownership_body(f.nonce());
    noToken["proof"]["token"] = "";
    refuse(noToken, "/proof/token");
    Json numberToken = f.ownership_body(f.nonce());
    numberToken["proof"]["token"] = 7;
    refuse(numberToken, "/proof/token");
    Json bigToken = f.ownership_body(f.nonce());
    bigToken["proof"]["token"] = std::string(16 * 1024 + 1, 'a');
    refuse(bigToken, "/proof/token");
    Json longKind = f.ownership_body(f.nonce());
    longKind["proof"]["kind"] = std::string(33, 'k');
    refuse(longKind, "/proof/kind");
    CHECK(f.world.decode_calls() == 0);
    // A token at the limit is judged.
    f.world.answers(payload_for("whatever"));
    const std::string n = f.nonce();
    const auto atLimit =
        f.post("/v1/ownership", f.ownership_body(n, "playIntegrity", std::string(16 * 1024, 'a')), "ownership");
    CHECK(atLimit.status == 403);  // judged: the nonce is not this request's
    CHECK(f.world.decode_calls() == 1);
}

TEST_CASE("ownership: an unknown kind says the closest, an unconfigured kind (the Apple ones included) says how") {
    Fixture f;
    const auto typo = f.post("/v1/ownership", f.ownership_body(f.nonce(), "playIntegrty"), "ownership");
    expect_refused(typo, 400, "unknown_proof_kind", false);
    CHECK(typo.verified.hint.find("playIntegrity") != std::string::npos);

    const auto txn = f.post("/v1/ownership", f.ownership_body(f.nonce(), "appTransaction"), "ownership");
    expect_refused(txn, 403, "proof_kind_not_configured", false);
    CHECK(txn.verified.hint.find("integrity") != std::string::npos);
    expect_refused(f.post("/v1/ownership", f.ownership_body(f.nonce(), "appAttest"), "ownership"), 403,
                   "proof_kind_not_configured", false);

    Fixture without(Fixture::standard(Json()));
    const auto off = without.post("/v1/ownership", without.ownership_body(without.nonce()), "ownership");
    expect_refused(off, 403, "proof_kind_not_configured", false);
    CHECK(off.verified.hint.find("integrity") != std::string::npos);
    CHECK(without.world.decode_calls() == 0);

    // The route, like the others, needs a GET to be refused with Allow.
    const auto get = f.app->handle("GET", "/v1/ownership", "", "10.0.0.1", 0);
    CHECK(get.status == 405);
}

TEST_CASE("ownership: a token that was accepted is refused the second time, with its nonce or with another") {
    Fixture f;
    const std::string n = f.nonce();
    f.world.answers(payload_for(n));
    REQUIRE(f.post("/v1/ownership", f.ownership_body(n), "ownership").verified.ok);
    CHECK(f.world.decode_calls() == 1);
    const std::size_t lines = f.read_file("ownership.jsonl").size();

    // The same token and nonce again (a replay, or a loop that would fill ownership.jsonl): refused before Google is asked.
    const auto replay = f.post("/v1/ownership", f.ownership_body(n), "ownership");
    expect_refused(replay, 403, "proof_reused", false);
    CHECK(replay.verified.hint.find("new one") != std::string::npos);
    CHECK(f.world.decode_calls() == 1);
    CHECK(f.read_file("ownership.jsonl").size() == lines);
    // The same token for another request is the same token.
    expect_refused(f.post("/v1/ownership", f.ownership_body(f.nonce()), "ownership"), 403, "proof_reused", false);

    // Another token for a nonce it was not made for is judged, and refused as before.
    const std::string n2 = f.nonce();
    expect_refused(
        f.post("/v1/ownership", f.ownership_body(n2, "playIntegrity", "play-integrity-token-0002"), "ownership"), 403,
        "proof_refused", false);

    // A token is remembered for maxAgeSeconds: when its age no longer passes the judge, it may be used again (it is stale then).
    f.clock += 301 * 1000;
    f.world.answers(
        payload_for(n2, {{"requestDetails", Json::object({{"requestPackageName", kPackage},
                                                          {"nonce", n2},
                                                          {"timestampMillis", std::to_string(f.clock - 1000)}})}}));
    REQUIRE(f.post("/v1/ownership", f.ownership_body(n2), "ownership").verified.ok);
}

TEST_CASE("ownership: a token whose answer failed (the journal could not be written) can be sent again") {
    Fixture f;
    std::error_code ec;
    stdfs::create_directories(f.tmp.path / "data" / "ownership.jsonl", ec);  // a folder where the file should be
    REQUIRE(!ec);
    const std::string n = f.nonce();
    f.world.answers(payload_for(n));
    const auto failed = f.post("/v1/ownership", f.ownership_body(n), "error");
    CHECK(failed.status == 503);
    stdfs::remove(f.tmp.path / "data" / "ownership.jsonl", ec);
    REQUIRE(!ec);
    CHECK(f.post("/v1/ownership", f.ownership_body(n), "ownership").verified.ok);
}

// ---- what is written -------------------------------------------------------------------------------------------------------

TEST_CASE("ownership: the journal line has who asked and what was found, and never the proof") {
    Fixture f;
    const std::string n = f.nonce();
    f.world.answers(payload_for(n));
    REQUIRE(f.post("/v1/ownership", f.ownership_body(n), "ownership").verified.ok);
    const std::string text = f.read_file("ownership.jsonl");
    REQUIRE(!text.empty());
    CHECK(text.back() == '\n');
    CHECK(text.find(kPlayToken) == std::string::npos);
    const Json line = Json::parse(text.substr(0, text.size() - 1));
    CHECK(line["at"].get<long long>() == kNow);
    CHECK(line["gameId"] == kGame);
    CHECK(line["nonce"] == n);
    CHECK(line["proofKind"] == "playIntegrity");
    CHECK(line["tokenHash"] == sha256_hex(kPlayToken));
    CHECK(line["owned"] == true);
    CHECK(line["ownershipKind"] == "purchased");
    CHECK(line["verdict"]["appLicensingVerdict"] == "LICENSED");
    CHECK(f.app->journal().size() == 0);  // not a grant
#ifndef _WIN32
    std::error_code ec;
    const auto perms = stdfs::status(f.tmp.path / "data" / "ownership.jsonl", ec).permissions();
    CHECK((perms & (stdfs::perms::group_all | stdfs::perms::others_all)) == stdfs::perms::none);
#endif
}

TEST_CASE("ownership: a journal that cannot be written answers a retryable error and no verdict") {
    Fixture f;
    // A folder where the file should be: the journal cannot open it for appending.
    std::error_code ec;
    stdfs::create_directories(f.tmp.path / "data" / "ownership.jsonl", ec);
    REQUIRE(!ec);
    const auto a = f.own({}, "error");
    CHECK(a.status == 503);
    CHECK(a.verified.code == "journal_unavailable");
    CHECK(a.verified.retryable);
}

TEST_CASE("ownership: a journal at its size limit answers journal_unavailable and says to archive it") {
    Fixture f;
    struct LimitGuard {
        std::uint64_t saved = validator_proof_journal_limit();
        ~LimitGuard() { validator_proof_journal_limit() = saved; }
    } guard;
    validator_proof_journal_limit() = 100;  // one verdict line is more than that
    const auto first = f.own();
    REQUIRE_MESSAGE(first.verified.ok, first.verified.message);  // it was empty: the line is written
    const std::string before = f.read_file("ownership.jsonl");
    CHECK(before.size() > 100);
    const auto second = f.own({}, "error");
    validator_proof_journal_limit() = guard.saved;
    CHECK(second.status == 503);
    CHECK(second.verified.code == "journal_unavailable");
    CHECK(second.verified.retryable);
    CHECK(second.verified.message.find("its limit") != std::string::npos);
    CHECK(second.verified.hint.find("Archive ownership.jsonl") != std::string::npos);
    CHECK(f.read_file("ownership.jsonl") == before);  // nothing was added
    CHECK(f.own().verified.ok);                       // with the file archived (the limit back) it goes on
}

#ifndef _WIN32
TEST_CASE("ownership: an ownership.jsonl that others can read is closed to them when the validator starts") {
    Fixture f;
    const stdfs::path file = f.tmp.path / "data" / "ownership.jsonl";
    std::ofstream(file, std::ios::binary) << "\n";
    std::error_code ec;
    stdfs::permissions(file, stdfs::perms::owner_all | stdfs::perms::group_read | stdfs::perms::others_read,
                       stdfs::perm_options::replace, ec);
    REQUIRE(!ec);
    f.start(Fixture::standard(Fixture::integrity_on()));
    REQUIRE_MESSAGE(f.app != nullptr, f.error);
    const auto perms = stdfs::status(file, ec).permissions();
    CHECK((perms & (stdfs::perms::group_all | stdfs::perms::others_all)) == stdfs::perms::none);
    CHECK((perms & stdfs::perms::owner_read) != stdfs::perms::none);
}
#endif

// ---- validator.json ----------------------------------------------------------------------------------------------------------

TEST_CASE("validator.json: the integrity section is checked with a JSON pointer, a hint and a suggestion") {
    const auto error_of = [](const Json& integrity, const Json& google = Fixture::google()) {
        Fixture f(Json::object({{"google", google}, {"integrity", integrity}}));
        REQUIRE_MESSAGE(f.app == nullptr, "the section was accepted");
        return f.error;
    };
    const auto contains = [](const std::string& text, const std::string& part) {
        return text.find(part) != std::string::npos;
    };

    CHECK(contains(error_of(Json::array()), "/integrity: the integrity section must be an object"));
    const std::string typo = error_of(Json::object({{"requier", true}}));
    CHECK(contains(typo, "/integrity/requier"));
    CHECK(contains(typo, "require"));
    CHECK(contains(error_of(Json::object({{"require", "yes"}})), "/integrity/require: must be true or false"));
    CHECK(contains(error_of(Json::object({{"maxAgeSeconds", 5}})), "/integrity/maxAgeSeconds"));
    CHECK(contains(error_of(Json::object({{"maxAgeSeconds", 3601}})), "/integrity/maxAgeSeconds"));
    CHECK(contains(error_of(Json::object({{"maxAgeSeconds", "300"}})), "/integrity/maxAgeSeconds"));
    CHECK(contains(error_of(Json::object({{"playIntegrity", 1}})), "/integrity/playIntegrity"));
    const std::string key =
        error_of(Json::object({{"playIntegrity", Json::object({{"deviceVerdict", Json::array()}})}}));
    CHECK(contains(key, "/integrity/playIntegrity/deviceVerdict"));
    CHECK(contains(key, "deviceVerdicts"));
    CHECK(contains(
        error_of(Json::object({{"playIntegrity", Json::object({{"deviceVerdicts", "MEETS_DEVICE_INTEGRITY"}})}})),
        "/integrity/playIntegrity/deviceVerdicts"));
    CHECK(contains(error_of(Json::object({{"playIntegrity", Json::object({{"deviceVerdicts", Json::array({1})}})}})),
                   "/integrity/playIntegrity/deviceVerdicts/0"));
    CHECK(contains(error_of(Json::object({{"playIntegrity", Json::object({{"requireRecognizedApp", 1}})}})),
                   "/integrity/playIntegrity/requireRecognizedApp"));
    CHECK(contains(error_of(Json::object({{"playIntegrity", Json::object({{"packageName", "not a package"}})}})),
                   "/integrity/playIntegrity/packageName"));
    CHECK(contains(error_of(Json::object({{"playIntegrity", Json::object({{"serviceAccountEnv", "has space"}})}})),
                   "/integrity/playIntegrity/serviceAccountEnv"));
    // Without a google section the judge needs its own package and service account.
    Fixture alone(Json::object({{"integrity", Json::object({{"playIntegrity", Json::object()}})}}));
    REQUIRE(alone.app == nullptr);
    CHECK(contains(alone.error, "/integrity/playIntegrity/packageName"));
    Fixture noEnv(
        Json::object({{"integrity", Json::object({{"playIntegrity", Json::object({{"packageName", kPackage}})}})}}));
    REQUIRE(noEnv.app == nullptr);
    CHECK(contains(noEnv.error, "/integrity/playIntegrity/serviceAccountEnv"));
    // A service account that is not in the environment is an error that names the variable.
    Fixture missing(Json::object(
        {{"integrity", Json::object({{"playIntegrity", Json::object({{"packageName", kPackage},
                                                                     {"serviceAccountEnv", "NOT_SET"}})}})}}));
    REQUIRE(missing.app == nullptr);
    CHECK(contains(missing.error, "NOT_SET"));
    // A kind this build cannot judge is a clear error, not a silent no-op.
    // The Apple judges are judged by their own tests (validator_app_attest_test.cpp, "judges"): appTransaction needs the apple
    // section's bundleId, which a Google-only validator.json does not have.
    const std::string apple = error_of(Json::object({{"appTransaction", Json::object()}}));
    CHECK(contains(apple, "/integrity/appTransaction"));
    CHECK(contains(apple, "bundleId"));
    // require with no judge of a store's integrity token would refuse nothing: an error that says what to add.
    const std::string required = error_of(Json::object({{"require", true}}));
    CHECK(contains(required, "/integrity/require"));
    CHECK(contains(required, "playIntegrity"));
    CHECK(contains(required, "appAttest"));
    const std::string ownershipOnly = error_of(Json::object({{"require", true}, {"appTransaction", Json::object()}}));
    CHECK(contains(ownershipOnly, "/integrity/appTransaction"));  // its own error first: no bundleId
    // The section is for the judges only: a purchase of the google store still works without it.
    Fixture fine(Fixture::standard(Json()));
    CHECK(fine.app != nullptr);
}

TEST_CASE("validator.json: the section's own settings reach the judges") {
    Fixture f(
        Fixture::standard(Json::object({{"require", true}, {"maxAgeSeconds", 60}, {"playIntegrity", Json::object()}})));
    REQUIRE(f.app != nullptr);
    const ValidatorJudges& judges = f.app->checkers().judges();
    CHECK(judges.settings().require);
    CHECK(judges.settings().maxAgeMs == 60000);
    CHECK(judges.installed() == std::vector<std::string>{"playIntegrity"});
    CHECK(judges.find("playIntegrity")->describe().find("com.example.game") != std::string::npos);
    CHECK(judges.find_for_store("google") == judges.find("playIntegrity"));
    CHECK(judges.find_for_store("apple") == nullptr);
    CHECK(judges.find_for_store("") == nullptr);
    // The known kinds are the ones this build can name, configured or not.
    const std::vector<std::string> names = judges.names();
    CHECK(std::find(names.begin(), names.end(), "appTransaction") != names.end());
    CHECK(std::find(names.begin(), names.end(), "playIntegrity") != names.end());
}

// ---- the purchase route --------------------------------------------------------------------------------------------------------

TEST_CASE("purchase: without the integrity section an integrityToken is stored as before and nothing is judged") {
    Fixture f(Fixture::standard(Json()));
    const Json body = f.purchase_body("purchase-token-1", kPlayToken, "challenge-0000000001");
    const auto a = f.post("/v1/purchase", body, "purchase");
    REQUIRE_MESSAGE(a.verified.ok, a.verified.message);
    CHECK(!a.verified.payload.contains("integrity"));
    CHECK(f.world.decode_calls() == 0);
    CHECK(f.read_file("grants.jsonl").find(kPlayToken) != std::string::npos);
    CHECK(f.read_file("grants.jsonl").find("integrityVerdict") == std::string::npos);
}

TEST_CASE(
    "purchase: a judged token adds its verdict to the answer and to the journal, and refuses nothing by default") {
    Fixture f(Fixture::standard(Fixture::integrity_on(false)));
    const std::string challenge = "challenge-0000000001";
    f.world.answers(payload_for(challenge));
    const auto good = f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase");
    REQUIRE_MESSAGE(good.verified.ok, good.verified.message);
    const Json& integrity = good.verified.payload["integrity"];
    CHECK(integrity["kind"] == "playIntegrity");
    CHECK(integrity["judged"] == true);
    CHECK(integrity["ok"] == true);
    CHECK(integrity["appLicensingVerdict"] == "LICENSED");
    CHECK(f.world.scopes.size() == 2);  // one access token for the purchase (androidpublisher), one for the judge
    CHECK(std::set<std::string>(f.world.scopes.begin(), f.world.scopes.end()) ==
          std::set<std::string>{"https://www.googleapis.com/auth/androidpublisher",
                                "https://www.googleapis.com/auth/playintegrity"});
    const std::string journal = f.read_file("grants.jsonl");
    CHECK(journal.find("\"integrityVerdict\"") != std::string::npos);
    CHECK(journal.find("\"appLicensingVerdict\":\"LICENSED\"") != std::string::npos);

    // The same purchase asked again (it had no receipt to be told apart by, so it is checked again) is the same grant: the answer
    // carries the summary of the verdict the journal kept, which is the first one.
    const auto again = f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase");
    REQUIRE(again.verified.ok);
    CHECK(again.verified.payload["duplicate"] == true);
    CHECK(again.verified.payload["integrity"]["ok"] == true);
    CHECK(again.verified.payload["integrity"]["judged"] == true);
    CHECK(!again.verified.payload["integrity"].contains("appLicensingVerdict"));

    // A token judged bad is recorded and answered; the purchase stands.
    f.world.answers(payload_for("another-challenge-0000000"));
    const auto bad =
        f.post("/v1/purchase", f.purchase_body("purchase-token-2", "play-integrity-token-0002", challenge), "purchase");
    REQUIRE_MESSAGE(bad.verified.ok, bad.verified.message);
    CHECK(bad.verified.payload["integrity"]["ok"] == false);
    CHECK(bad.verified.payload["integrity"]["problem"] == "nonce_mismatch");

    // The Play Integrity API that cannot be asked: the purchase stands, the answer says it was not judged.
    f.world.decodeDown = true;
    const auto unjudged =
        f.post("/v1/purchase", f.purchase_body("purchase-token-3", "play-integrity-token-0003", challenge), "purchase");
    f.world.decodeDown = false;
    REQUIRE_MESSAGE(unjudged.verified.ok, unjudged.verified.message);
    CHECK(unjudged.verified.payload["integrity"]["judged"] == false);
    CHECK(unjudged.verified.payload["integrity"]["error"] == "store_unavailable");
    CHECK(f.app->journal().size() == 3);

    // A purchase with no token has no verdict.
    const auto bare = f.post("/v1/purchase", f.purchase_body("purchase-token-4", "", ""), "purchase");
    REQUIRE(bare.verified.ok);
    CHECK(!bare.verified.payload.contains("integrity"));

    // The store that was just found down is not asked again for a few seconds: the purchase does not wait for its time-out, and
    // its answer says it was not judged. After that it is asked again.
    f.world.answers(payload_for(challenge));
    const std::size_t asked = f.world.decode_calls();
    const auto remembered =
        f.post("/v1/purchase", f.purchase_body("purchase-token-5", "play-integrity-token-0005", challenge), "purchase");
    REQUIRE_MESSAGE(remembered.verified.ok, remembered.verified.message);
    CHECK(remembered.verified.payload["integrity"]["judged"] == false);
    CHECK(remembered.verified.payload["integrity"]["error"] == "store_unavailable");
    CHECK(f.world.decode_calls() == asked);
    f.clock += ValidatorJudges::kUnavailableMemoryMs + 1;
    const auto later =
        f.post("/v1/purchase", f.purchase_body("purchase-token-6", "play-integrity-token-0006", challenge), "purchase");
    REQUIRE_MESSAGE(later.verified.ok, later.verified.message);
    CHECK(later.verified.payload["integrity"]["judged"] == true);
    CHECK(f.world.decode_calls() == asked + 1);
}

TEST_CASE("purchase: integrity.require refuses a missing token, a bad verdict and a store that cannot be asked") {
    Fixture f(Fixture::standard(Fixture::integrity_on(true)));
    const std::string challenge = "challenge-0000000001";

    // No token.
    const auto none = f.post("/v1/purchase", f.purchase_body("purchase-token-1", "", ""), "purchase");
    expect_refused(none, 403, "integrity_required", false);
    CHECK(none.verified.message.find("google") != std::string::npos);

    // Each way a verdict is bad.
    const std::vector<std::pair<const char*, std::map<std::string, Json>>> bad = {
        {"package",
         {{"requestDetails", Json::object({{"requestPackageName", "com.other"},
                                           {"nonce", challenge},
                                           {"timestampMillis", std::to_string(kNow)}})}}},
        {"nonce",
         {{"requestDetails", Json::object({{"requestPackageName", kPackage},
                                           {"nonce", "other-challenge-000000"},
                                           {"timestampMillis", std::to_string(kNow)}})}}},
        {"age",
         {{"requestDetails", Json::object({{"requestPackageName", kPackage},
                                           {"nonce", challenge},
                                           {"timestampMillis", std::to_string(kNow - 3600000)}})}}},
        {"app", {{"appIntegrity", Json::object({{"appRecognitionVerdict", "UNEVALUATED"}})}}},
        {"device", {{"deviceIntegrity", Json::object()}}},
    };
    for (const auto& [name, replace] : bad) {
        INFO(name);
        f.world.answers(payload_for(challenge, replace));
        const auto a = f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase");
        expect_refused(a, 403, "integrity_refused", false);
    }
    // A token that has no challenge to be bound to cannot be a proof.
    expect_refused(f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, ""), "purchase"), 403,
                   "integrity_refused", false);
    // A challenge that is not the request's nonce is refused before anything is asked of Google.
    const std::size_t decodes = f.world.decode_calls();
    Json other = f.purchase_body("purchase-token-1", kPlayToken, challenge);
    other["nonce"] = "another-request-nonce-0001";
    expect_refused(f.post("/v1/purchase", other, "purchase"), 400, "integrity_challenge_mismatch", false);
    CHECK(f.world.decode_calls() == decodes);
    CHECK(f.app->journal().size() == 0);  // none of those granted anything

    // Not licensed is a verdict about ownership, not about the integrity of the app: the purchase is the player's.
    f.world.answers(
        payload_for(challenge, {{"accountDetails", Json::object({{"appLicensingVerdict", "UNLICENSED"}})}}));
    const auto unlicensed =
        f.post("/v1/purchase", f.purchase_body("purchase-token-unlicensed", "play-integrity-token-0009", challenge),
               "purchase");
    REQUIRE_MESSAGE(unlicensed.verified.ok, unlicensed.verified.message);
    CHECK(unlicensed.verified.payload["integrity"]["judged"] == true);
    CHECK(unlicensed.verified.payload["integrity"]["ok"] == true);
    CHECK(unlicensed.verified.payload["integrity"]["appLicensingVerdict"] == "UNLICENSED");
    CHECK(f.app->journal().size() == 1);

    // Google that cannot decode: a retryable refusal; the game asks again.
    f.world.decodeDown = true;
    expect_refused(f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase"), 503,
                   "store_unavailable", true);
    f.world.decodeDown = false;
    f.world.answers_status(500);
    expect_refused(f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase"), 503,
                   "store_unavailable", true);
    f.world.answers_status(400);
    expect_refused(f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase"), 403,
                   "invalid_proof", false);
    CHECK(f.app->journal().size() == 1);  // the unlicensed one only

    // A good token: granted.
    f.world.answers(payload_for(challenge));
    const auto good = f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase");
    REQUIRE_MESSAGE(good.verified.ok, good.verified.message);
    CHECK(good.verified.payload["integrity"]["ok"] == true);
    CHECK(f.app->journal().size() == 2);
}

TEST_CASE("purchase: a restore of several purchases sends one token per purchase and every one is granted and judged") {
    // The engine's purchase gate sends each restored purchase as its own request with its own token and challenge (a token is
    // used once), one after the other.
    for (const bool require : {true, false}) {
        INFO("require: " << require);
        Fixture f(Fixture::standard(Fixture::integrity_on(require)));
        for (int i = 1; i <= 3; ++i) {
            const std::string challenge = "restore-challenge-00000" + std::to_string(i);
            f.world.answers(payload_for(challenge));
            const auto a = f.post("/v1/purchase",
                                  f.purchase_body("purchase-token-" + std::to_string(i),
                                                  "play-integrity-token-100" + std::to_string(i), challenge),
                                  "purchase");
            REQUIRE_MESSAGE(a.verified.ok, a.verified.message);
            CHECK(a.verified.payload["integrity"]["judged"] == true);
            CHECK(a.verified.payload["integrity"]["ok"] == true);
        }
        CHECK(f.app->journal().size() == 3);
        const std::string journal = f.read_file("grants.jsonl");
        std::size_t judged = 0;
        for (std::size_t at = journal.find("\"judged\":true"); at != std::string::npos;
             at = journal.find("\"judged\":true", at + 1))
            ++judged;
        CHECK(judged == 3);
        CHECK(journal.find("proof_reused") == std::string::npos);
    }
}

TEST_CASE("purchase: the verdict survives a restart of the validator as a summary") {
    Fixture f(Fixture::standard(Fixture::integrity_on(false)));
    const std::string challenge = "challenge-0000000001";
    f.world.answers(payload_for("unrelated-challenge-00000"));
    REQUIRE(f.post("/v1/purchase", f.purchase_body("purchase-token-1", kPlayToken, challenge), "purchase").verified.ok);
    const Json config = Fixture::standard(Fixture::integrity_on(false));
    f.start(config);
    REQUIRE(f.app != nullptr);
    const auto record = f.app->journal().find("google", "purchase-token-1");
    REQUIRE(record.has_value());
    CHECK(record->integrityVerdict["ok"] == false);
    CHECK(record->integrityVerdict["problem"] == "nonce_mismatch");
    CHECK(!record->integrityVerdict.contains("requestPackageName"));  // the summary, not the whole verdict
    CHECK(record->integrityToken.empty());
    CHECK(record->integrityTokenHash == sha256_hex(kPlayToken));
}
