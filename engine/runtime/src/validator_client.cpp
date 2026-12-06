#include "fa/runtime/validator_client.h"

#include <algorithm>
#include <cctype>
#include <cstring>
#include <vector>

#include "fa/core/strings.h"

namespace fa {

namespace {

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

bool hex_decode_exact(std::string_view text, std::uint8_t* out, std::size_t bytes) {
    if (text.size() != bytes * 2) return false;
    for (std::size_t i = 0; i < bytes; ++i) {
        const int hi = hex_digit(text[2 * i]), lo = hex_digit(text[2 * i + 1]);
        if (hi < 0 || lo < 0) return false;
        out[i] = static_cast<std::uint8_t>(hi * 16 + lo);
    }
    return true;
}

// Text that came from outside before the answer's signature is checked (a key id, the HTTP client's error): printable ASCII only,
// at most `most` characters, "..." when cut, so a hostile server cannot fill the game's messages with its own words.
std::string printable_capped(std::string_view text, std::size_t most) {
    std::string out;
    for (const char c : text) {
        if (out.size() >= most) {
            out += "...";
            break;
        }
        out += (c >= 0x20 && c < 0x7f) ? c : '?';
    }
    return out;
}

ValidatorResult fail(ValidatorFailure kind, std::string code, std::string message, std::string hint = {}) {
    ValidatorResult r;
    r.failure = kind;
    r.code = std::move(code);
    r.message = std::move(message);
    r.hint = std::move(hint);
    return r;
}

ValidatorResult bad(std::string message) {
    return fail(ValidatorFailure::BadAnswer, "bad_answer", std::move(message),
                "The validator the game talks to is not the one of this project, or something between them changed the "
                "answer. Check platform.validator.url and that the server runs with this project's signing key "
                "(docs/platform/PLATFORM_VALIDATOR.md).");
}

}  // namespace

const char* validator_failure_name(ValidatorFailure f) {
    switch (f) {
        case ValidatorFailure::None: return "none";
        case ValidatorFailure::NotConfigured: return "notConfigured";
        case ValidatorFailure::Network: return "network";
        case ValidatorFailure::BadAnswer: return "badAnswer";
        case ValidatorFailure::Refused: return "refused";
    }
    return "none";
}

ValidatorResult validator_verify_answer(std::string_view answerText, const crypto::Ed25519PublicKey& publicKey,
                                        std::string_view expectedKind, std::string_view expectedNonce,
                                        std::string_view expectedGameId) {
    if (answerText.size() > kValidatorMaxAnswerBytes) return bad("the answer is larger than 64 KB");
    const Json envelope = parse_json_lenient(answerText);
    if (!envelope.is_object()) return bad("the answer is not a JSON object");
    const auto field = [&](const char* key) -> const std::string* {
        const auto it = envelope.find(key);
        return it != envelope.end() && it->is_string() ? &it->get_ref<const std::string&>() : nullptr;
    };
    const auto v = envelope.find("v");
    if (v == envelope.end() || !v->is_number_integer() || v->get<long long>() != kValidatorProtocolVersion)
        return bad("the answer does not say it is version 1 of the protocol");
    const std::string* payloadText = field("payload");
    const std::string* keyIdText = field("keyId");
    const std::string* sigText = field("sig");
    if (!payloadText || !keyIdText || !sigText) return bad("the answer lacks payload, keyId or sig");
    const crypto::KeyId ownKeyId = crypto::key_id_of(publicKey);
    if (crypto::hex_encode(ownKeyId) != to_lower(*keyIdText))
        return bad("the answer is signed by key " + printable_capped(*keyIdText, 16) + ", not by this project's key " +
                   crypto::hex_encode(ownKeyId));
    crypto::Ed25519Signature sig{};
    if (!hex_decode_exact(*sigText, sig.data(), sig.size())) return bad("the signature is not 128 hex characters");
    std::vector<std::uint8_t> message;
    const std::size_t domainSize = std::strlen(kValidatorSignDomain);
    message.reserve(domainSize + payloadText->size());
    message.insert(message.end(), kValidatorSignDomain, kValidatorSignDomain + domainSize);
    message.insert(message.end(), payloadText->begin(), payloadText->end());
    if (!crypto::ed25519_verify(publicKey, message, sig)) return bad("the signature does not match the payload");

    Json payload = parse_json_lenient(*payloadText);
    if (!payload.is_object()) return bad("the payload is not a JSON object");
    const auto text = [&](const char* key) -> std::string {
        const auto it = payload.find(key);
        return it != payload.end() && it->is_string() ? it->get<std::string>() : std::string();
    };
    if (text("gameId") != expectedGameId)
        return bad("the answer is for the game \"" + text("gameId") + "\", not \"" + std::string(expectedGameId) +
                   "\"");
    if (expectedNonce.empty() || text("nonce") != expectedNonce)
        return bad("the answer repeats another request's nonce (an old answer sent again?)");
    const std::string kind = text("kind");
    if (kind == "error") {
        ValidatorResult r = fail(ValidatorFailure::Refused, text("code"), text("message"), text("hint"));
        if (r.code.empty()) r.code = "refused";
        if (r.message.empty()) r.message = "the validator refused the request";
        const auto retry = payload.find("retryable");
        r.retryable = retry != payload.end() && retry->is_boolean() && retry->get<bool>();
        r.payload = std::move(payload);
        return r;
    }
    if (!expectedKind.empty() && kind != expectedKind)
        return bad("the answer is of kind \"" + kind + "\", not \"" + std::string(expectedKind) + "\"");
    ValidatorResult r;
    r.ok = true;
    r.payload = std::move(payload);
    return r;
}

ValidatorClient::ValidatorClient(std::shared_ptr<HttpClient> http, ValidatorClientConfig config)
    : http_(std::move(http)), config_(std::move(config)) {}

std::string ValidatorClient::make_nonce() {
    std::uint8_t bytes[16];
    if (!crypto::random_bytes(bytes).ok()) return {};
    return crypto::hex_encode(bytes);
}

bool ValidatorClient::configured(std::string* why) const {
    const auto no = [&](std::string reason) {
        if (why) *why = std::move(reason);
        return false;
    };
    if (config_.url.empty()) return no("factoria.json platform.validator.url is empty");
    if (!config_.hasPublicKey)
        return no("this run has no public key of the project to check the validator's answers with (an exported player "
                  "carries it; in the editor and `factoria run` it is read from the project's key store: run "
                  "`factoria project.keys {\"action\":\"create\"}`)");
    if (!http_ || !http_->available())
        return no(http_ ? "the HTTP client is not available here: " + http_->unavailable_reason()
                        : std::string("no HTTP client"));
    if (auto u = check_http_url(config_.url, config_.network); !u.ok())
        return no("platform.validator.url: " + u.error().message +
                  (u.error().hint.empty() ? "" : " " + u.error().hint));
    return true;
}

void ValidatorClient::post(const std::string& route, Json fields, const std::string& expectedKind, Done done) {
    post(route, std::move(fields), expectedKind, std::move(done), PostLimits{});
}

void ValidatorClient::post(const std::string& route, Json fields, const std::string& expectedKind, Done done,
                           const PostLimits& limits) {
    std::string why;
    if (!configured(&why)) {
        done(fail(ValidatorFailure::NotConfigured, "not_configured", "The validator cannot be asked: " + why + ".",
                  "Set platform.validator.url (https) and declare its host in network.hosts "
                  "(docs/platform/PLATFORM_VALIDATOR.md)."));
        return;
    }
    const std::string nonce = limits.nonce.empty() ? make_nonce() : limits.nonce;
    if (!limits.nonce.empty() && (limits.nonce.size() < 16 || limits.nonce.size() > 128 ||
                                  !std::all_of(limits.nonce.begin(), limits.nonce.end(), [](unsigned char c) {
                                      return std::isalnum(c) != 0 || c == '-' || c == '_';
                                  }))) {
        done(fail(
            ValidatorFailure::NotConfigured, "bad_nonce",
            "The request's nonce is not 16 to 128 characters of A-Z a-z 0-9 - _, so the validator would refuse it.",
            "This is an engine bug; report it."));
        return;
    }
    if (nonce.empty()) {
        done(fail(ValidatorFailure::NotConfigured, "no_random", "The system has no random bytes to make a nonce with.",
                  "Try again; this is a problem of the operating system."));
        return;
    }
    if (!fields.is_object()) fields = Json::object();
    fields["v"] = kValidatorProtocolVersion;
    fields["gameId"] = config_.gameId;
    fields["nonce"] = nonce;
    HttpRequest request;
    request.method = "POST";
    std::string base = config_.url;
    while (!base.empty() && base.back() == '/') base.pop_back();
    request.url = base + route;
    request.headers.emplace_back("Content-Type", "application/json");
    request.headers.emplace_back("Accept", "application/json");
    request.body = fields.dump(-1, ' ', false, Json::error_handler_t::replace);
    request.timeoutSec = std::max(1, limits.timeoutMs > 0 ? limits.timeoutMs : config_.timeoutMs) / 1000.0;
    request.maxResponseBytes = kValidatorMaxAnswerBytes;
    if (request.body.size() > limits.maxBodyBytes) {
        done(fail(ValidatorFailure::NotConfigured, "too_large",
                  "The request is " + std::to_string(request.body.size()) + " bytes; the validator takes at most " +
                      std::to_string(limits.maxBodyBytes) + ".",
                  "A store receipt that large is not expected: check what the backend returned."));
        return;
    }
    const crypto::Ed25519PublicKey key = config_.publicKey;
    const std::string gameId = config_.gameId;
    http_->send(std::move(request), [key, nonce, gameId, expectedKind, done = std::move(done)](HttpResponse response) {
        if (!response.ok) {
            done(fail(ValidatorFailure::Network, "network",
                      "The validator did not answer: " + (response.error.empty()
                                                              ? std::string("no connection")
                                                              : printable_capped(response.error, 300)),
                      response.hint.empty()
                          ? "Check the connection and platform.validator.url; the purchase stays unfinished "
                            "at the store and is checked again later."
                          : response.hint));
            return;
        }
        ValidatorResult r = validator_verify_answer(response.body, key, expectedKind, nonce, gameId);
        if (!r.ok && r.failure == ValidatorFailure::BadAnswer &&
            (response.status >= 500 || response.status == 429 || response.status == 408)) {
            // A proxy or an overloaded host in front of the validator answered with its own page: the server did not answer.
            done(fail(ValidatorFailure::Network, "network",
                      "The validator answered HTTP " + std::to_string(response.status) + " without a signed answer.",
                      "Try again later; if it stays, check the server and the TLS terminator in front of it."));
            return;
        }
        done(std::move(r));
    });
}

namespace {

class ValidatorPurchaseGate final : public PurchaseGate {
public:
    explicit ValidatorPurchaseGate(std::shared_ptr<ValidatorClient> client) : client_(std::move(client)) {}

    std::string make_challenge() override { return ValidatorClient::make_nonce(); }

    void check(PurchaseGateRequest request, std::function<void(PurchaseGateVerdict)> done) override {
        using Outcome = PurchaseGateVerdict::Outcome;
        std::string why;
        if (!client_ || !client_->configured(&why)) {
            PurchaseGateVerdict v;
            v.outcome = Outcome::Pending;
            v.code = "not_configured";
            v.message = "the purchase validator is not set up: " + why;
            done(std::move(v));
            return;
        }
        Json fields = Json::object({{"store", request.store},
                                    {"productId", request.productId},
                                    {"storeProductId", request.storeProductId},
                                    {"productType", request.productType},
                                    {"transactionId", request.transactionId},
                                    {"receipt", request.receipt}});
        if (!request.playerId.empty()) fields["playerId"] = request.playerId;
        ValidatorClient::PostLimits limits;
        if (!request.integrityToken.empty()) {
            fields["integrityToken"] = request.integrityToken;
            fields["integrityChallenge"] = request.integrityChallenge;
            // The token was made for this challenge: the server wants it to be the request's nonce too, so a token cannot be
            // kept with a challenge of the client's choosing.
            limits.nonce = request.integrityChallenge;
        }
        client_->post(
            "/v1/purchase", std::move(fields), "purchase",
            [done = std::move(done), request = std::move(request)](ValidatorResult r) {
                PurchaseGateVerdict v;
                if (r.ok) {
                    // The entitlement must be for this very purchase: a valid answer to another one proves nothing.
                    if (r.payload.value("store", std::string()) != request.store ||
                        r.payload.value("transactionId", std::string()) != request.transactionId ||
                        r.payload.value("productId", std::string()) != request.productId) {
                        v.outcome = Outcome::Pending;
                        v.code = "bad_answer";
                        v.message = "the validator's entitlement is for another purchase than transaction " +
                                    request.transactionId + " of " + request.productId;
                    } else {
                        v.outcome = Outcome::Granted;
                        v.entitlement = std::move(r.payload);
                    }
                } else if (r.failure == ValidatorFailure::Refused && !r.retryable) {
                    v.outcome = Outcome::Refused;
                    v.code = r.code;
                    v.message = r.message;
                } else {
                    v.outcome = Outcome::Pending;
                    v.code = r.code;
                    v.message = r.message;
                }
                done(std::move(v));
            },
            limits);
    }

private:
    std::shared_ptr<ValidatorClient> client_;
};

}  // namespace

std::shared_ptr<PurchaseGate> make_validator_purchase_gate(std::shared_ptr<ValidatorClient> client) {
    return std::make_shared<ValidatorPurchaseGate>(std::move(client));
}

}  // namespace fa
