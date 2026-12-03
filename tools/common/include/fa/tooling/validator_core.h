// The validator server's shared pieces (docs/platform/PLATFORM_VALIDATOR.md): a request and a response without any socket in
// them, the signer that turns a payload into the signed envelope, and the context every route handler gets. A route, a store
// checker and the server only know these types, so they are tested and extended without a socket.
//
// The signed answer: {"v":1,"payload":"<JSON text>","keyId":"<hex>","sig":"<hex>"}, sig = Ed25519 over
// kValidatorSignDomain + the payload text (fa/runtime/validator_client.h has the whole wire format and the game's check).
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/runtime/validator_client.h"
#include "fa/tooling/crypto_sign.h"

namespace fa {

class ValidatorJournal;
class ValidatorCheckers;
class ValidatorScores;
class ValidatorWallet;
struct ValidatorCatalog;

// Signs payloads with the project's key. gameId is factoria.json's `id`.
class ValidatorSigner {
public:
    ValidatorSigner(Ed25519KeyPair key, std::string gameId);
    const std::string& game_id() const { return gameId_; }
    const std::string& key_id_hex() const { return keyId_; }
    const std::string& public_key_hex() const { return publicKey_; }
    // The envelope text for `payload` (compact JSON; text that is not valid UTF-8 is replaced, never an exception).
    std::string envelope(const Json& payload) const;
    // The envelope for a payload text that is already the bytes to sign.
    std::string envelope_of_text(const std::string& payloadText) const;

private:
    Ed25519KeyPair key_;
    std::string gameId_, keyId_, publicKey_;
};

// One request as the routes see it: the head is parsed, a POST body is a JSON object that already passed the common checks
// (version 1, this game's id, a nonce of 16 to 128 characters of A-Z a-z 0-9 - _).
struct ValidatorRequest {
    std::string method, path;
    Json body;  // POST: the object; GET: null
    std::string nonce;
    std::string peer;  // the address the connection came from ("" when unknown)
};

struct ValidatorResponse {
    int status = 200;
    std::string contentType = "application/json";
    std::string body;
    std::vector<std::pair<std::string, std::string>> headers;  // extra response headers (Retry-After)
};

// What a handler may use. Everything is owned by the server and outlives the request; a handler runs on one of the pool's
// threads, several at a time, so what it touches must be thread-safe (the journal and the signer are).
struct ValidatorContext {
    const ValidatorSigner* signer = nullptr;
    ValidatorJournal* journal = nullptr;
    const ValidatorCheckers* checkers = nullptr;
    ValidatorScores* scores =
        nullptr;  // the "scores" section of validator.json; null when it has none (validator_scores.h)
    std::function<std::int64_t()> nowMs;  // the server's UTC clock in milliseconds (tests set their own)
    std::vector<std::string> configuredStores;
    ValidatorWallet* wallet =
        nullptr;  // the server-kept currency (validator_wallet.h); null when validator.json has no wallet
    const ValidatorCatalog* catalog =
        nullptr;  // the "products" of validator.json (null: none; the routes treat it as absent)

    // The signed answer: `fields` plus kind, gameId, nonce (the request's) and issuedAt.
    ValidatorResponse ok(const ValidatorRequest& request, const std::string& kind, Json fields = Json::object()) const;
    // The signed refusal: {kind:"error", code, message, hint, retryable} with the HTTP status. A game tells it from a broken
    // network because it is signed.
    ValidatorResponse error(const ValidatorRequest& request, int httpStatus, const std::string& code,
                            const std::string& message, const std::string& hint, bool retryable = false) const;
};

// HTTP reason phrase of the statuses the validator answers.
const char* validator_status_text(int status);

}  // namespace fa
