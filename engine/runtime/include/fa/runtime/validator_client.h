// The game's side of the purchase validator (`factoria platform.serve_validator`, docs/platform/PLATFORM_VALIDATOR.md): an
// asynchronous client that asks the developer's server a question, checks that the answer is signed by THIS game's key and
// answers THIS question, and hands the payload back. Purchases use it (the purchase gate); scores and signed time use the same
// call with their own route and kind.
//
// The wire format (version 1). A request is a JSON object the game posts:
//   {"v":1, "gameId":"<factoria.json id>", "nonce":"<32 hex characters, fresh for each request>", ...the route's fields}
// An answer is the envelope  {"v":1, "payload":"<JSON text>", "keyId":"<hex>", "sig":"<hex>"}  where sig is the Ed25519 signature
// over kValidatorSignDomain followed by the bytes of the payload text exactly as sent (no canonical form is needed: the text
// is signed, not the parsed object). The payload always holds `kind` ("purchase", "time", ... or "error"), `gameId`, `nonce`
// (the request's) and `issuedAt` (the server's UTC clock in milliseconds); an error payload holds `code`, `message` and `hint`.
//
// What the client checks before it believes an answer: the envelope is well formed, the key id is the one of the project's
// public key, the signature verifies, the payload is a JSON object, and its gameId and nonce are the request's. Its kind must
// be the one the caller expects, or "error" (a refusal the server signed: not a broken network). Anything else is `BadAnswer`.
//
// Threads: post() from the game thread only (it uses HttpClient::send); `done` runs on ANY thread, exactly once, possibly
// before post() returns. The client never blocks the frame.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <string_view>

#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "fa/platform/http.h"
#include "fa/services/network.h"
#include "fa/services/platform.h"

namespace fa {

// The text the signature starts with: binds a signature to this protocol, so it cannot be a signature of something else the
// same key made (a pack, a patch).
inline constexpr const char* kValidatorSignDomain = "factoria.validator.v1\n";
inline constexpr int kValidatorProtocolVersion = 1;
// The server refuses a request body above this many bytes; the client does not send more.
inline constexpr std::size_t kValidatorMaxBodyBytes = 64 * 1024;
// The answer a client accepts is at most this long (a signed answer is a few hundred bytes).
inline constexpr std::size_t kValidatorMaxAnswerBytes = 64 * 1024;

enum class ValidatorFailure {
    None,
    NotConfigured,  // no url, no public key or a url the network policy refuses: nothing was sent
    Network,  // no answer from the server (no connection, a timeout, a 5xx or 429 that is not a signed answer): retry later
    BadAnswer,  // an answer that is not what the server of this game sends (wrong key, nonce, game or kind, or tampered)
    Refused     // the server answered, signed, and said no: `code`, `message` and `hint` are the server's
};
const char* validator_failure_name(ValidatorFailure f);  // "none", "notConfigured", "network", "badAnswer", "refused"

struct ValidatorResult {
    bool ok = false;
    Json payload;  // ok: the verified payload object
    ValidatorFailure failure = ValidatorFailure::None;
    std::string
        code;  // Refused: the server's code ("rate_limited", "refused_receipt"...); otherwise a short name of the failure
    std::string message;  // what happened, in a sentence
    std::string hint;
    // Refused: the server marked the refusal as temporary (a store that did not answer, the rate limit): try again later.
    bool retryable = false;
};

// The pure part (tests, and any code that already has the bytes): checks `answerText` as described above. `expectedKind` may be
// "" to accept any kind except that "error" is still reported as Refused.
ValidatorResult validator_verify_answer(std::string_view answerText, const crypto::Ed25519PublicKey& publicKey,
                                        std::string_view expectedKind, std::string_view expectedNonce,
                                        std::string_view expectedGameId);

struct ValidatorClientConfig {
    std::string url;     // the server's base address ("https://validator.example.com"; the route is appended)
    std::string gameId;  // factoria.json "id"
    bool hasPublicKey = false;
    crypto::Ed25519PublicKey publicKey{};  // the project's (the player slot of an exported player)
    int timeoutMs = 10000;
    NetworkPolicy network;  // factoria.json "network": the host of `url` must be declared (and https unless loopback)
};

class ValidatorClient {
public:
    using Done = std::function<void(ValidatorResult)>;
    // `http` outlives the client or is shared by it.
    ValidatorClient(std::shared_ptr<HttpClient> http, ValidatorClientConfig config);

    // Whether post() can send: a url, a public key, and a host the policy allows. `why` (optional) gets the reason when not.
    bool configured(std::string* why = nullptr) const;
    const ValidatorClientConfig& config() const { return config_; }

    // POSTs `fields` (an object) to `route` ("/v1/purchase") with v, gameId and a fresh random nonce added, and verifies the
    // answer: `expectedKind` is the kind of a good answer. Game thread only; `done` exactly once, on any thread.
    void post(const std::string& route, Json fields, const std::string& expectedKind, Done done);
    // The same with limits of its own: a route whose request is bigger than a receipt or whose answer takes longer than
    // config().timeoutMs (POST /v1/score sends a run's input recording and waits for the validator to play it again).
    struct PostLimits {
        std::size_t maxBodyBytes =
            kValidatorMaxBodyBytes;  // the client sends no more (the server's own cap for that route)
        int timeoutMs = 0;           // 0: config().timeoutMs
        // The request's nonce when the caller made it (a proof that binds the nonce, POST /v1/ownership): 16 to 128 characters of
        // A-Z a-z 0-9 - _, the server's rule. "" = a fresh make_nonce().
        std::string nonce;
    };
    void post(const std::string& route, Json fields, const std::string& expectedKind, Done done,
              const PostLimits& limits);

    // A fresh nonce: 16 random bytes as 32 lower-case hex characters. Empty when the system has no random bytes to give.
    static std::string make_nonce();

private:
    std::shared_ptr<HttpClient> http_;
    ValidatorClientConfig config_;
};

// The purchase gate of PlatformServices (platform.purchases.validate): POSTs each store purchase to /v1/purchase through `client`
// (the store's name, the catalog id and the store's id, the type, the transaction, the receipt, the player id and the integrity
// token when the backend gave one), checks that the answer is the entitlement of THAT transaction and product, and says
//   Granted  the validator granted it (the verified payload is the entitlement),
//   Refused  it said no and not "try later" (the server's code and message),
//   Pending  it could not be reached, said "try later", or its answer could not be verified (a wrong key, nonce or game): nothing is
//            granted and the transaction stays unfinished; the store delivers it again.
// A client that is not configured (no url, no public key) makes every purchase Pending with the reason.
std::shared_ptr<PurchaseGate> make_validator_purchase_gate(std::shared_ptr<ValidatorClient> client);

}  // namespace fa
