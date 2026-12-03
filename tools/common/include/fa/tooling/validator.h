// `platform.serve_validator`: the purchase validator, part of the `factoria` binary
// (docs/platform/PLATFORM_VALIDATOR.md).
//
// A small HTTP/1.1 server the developer runs on their own machine or server. A game with platform.purchases.validate on
// sends each store purchase here; the validator checks it against the store (a StoreChecker per store), remembers what
// it granted (the journal) and answers with an entitlement signed with the project's key, which the game checks before
// it grants anything.
//   - Plain HTTP. TLS belongs to a terminator in front of it (nginx,
//     Caddy, a cloud load balancer): the game refuses a validator
//     address that is not https unless it is loopback.
//   - Limits, all counts: head 32 KB, body 64 KB, 8 connections
//     served at a time and 32 waiting (more are closed), a request
//     that does not arrive within 5 s (a byte) / 10 s (the whole head)
//     is closed, and at most `rateLimit` requests per address
//     per `rateWindowMs` (429, signed, retryable), plus a much higher
//     ceiling for all addresses together. Behind a terminator on
//     this machine (a trusted proxy) the client address is the one
//     X-Forwarded-For names, so each player has their own window.
//   - One request per connection ("Connection: close").
//
// The pieces, each in its own header: validator_core.h (request, response, signer), validator_routes.h (the route
// registry), validator_checker.h (store checkers), validator_config.h (validator.json), validator_journal.h (the
// grants).
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_core.h"
#include "fa/tooling/validator_journal.h"
#include "fa/tooling/validator_routes.h"
#include "fa/tooling/validator_wallet.h"

namespace fa {

struct ValidatorOptions {
    std::string host = "127.0.0.1";  // an IPv4 address; 0.0.0.0 listens on every interface
    int port = 0;                    // 0 = a free port (the status says which)
    std::string dataDir;             // the journal's folder (created); required
    std::string configPath;          // validator.json; "" = none (no store is configured)
    std::string
        projectDir;  // a folder with factoria.json: its `id` is the game and its signing key (key store or environment) signs
    std::string gameId;  // without projectDir: the game's id; the key must come from FACTORIA_PACK_SIGNING_SEED
    // Limits (counts; the defaults are what the docs say, tests make them smaller).
    int rateLimit = 120;       // requests per address per window
    int rateWindowMs = 60000;  // the window
    int maxAddresses =
        4096;  // addresses the limiter remembers at once; past it, new addresses wait for the window to end
    // The ceiling for ALL addresses together (POST requests per window), so a flood from many addresses cannot starve
    // the host; validator.json's server.globalRateLimit overrides it.
    int globalRateLimit = 6000;
    std::size_t maxBodyBytes = kValidatorMaxBodyBytes;
    // Tests and embedding.
    ExportEnvLookup env;                  // empty = the process environment
    std::function<std::int64_t()> nowMs;  // empty = the system clock
};

// A fixed window per address. Thread-safe.
class ValidatorRateLimiter {
public:
    ValidatorRateLimiter(int limit, int windowMs, int maxAddresses);
    // True when `address` may make one more request at `nowMs` (a monotonic clock); false: retryAfterSec (optional)
    // says when.
    bool allow(const std::string& address, std::int64_t nowMs, int* retryAfterSec = nullptr);
    std::size_t addresses() const;

private:
    struct Window {
        std::int64_t start = 0;
        int count = 0;
    };
    int limit_, windowMs_, maxAddresses_;
    mutable std::mutex mutex_;
    std::map<std::string, Window> windows_;
};

// Everything but the sockets: the signer, the journal, the checkers and the routes, and the common rules of a request.
// The server calls handle(); tests call it directly.
class ValidatorApp {
public:
    // Loads the key and the game id, the config and the journal.
    // `warnings` gets what the start should say (a torn journal line, no store configured). The error says what stopped
    // the start.
    static Result<std::unique_ptr<ValidatorApp>> create(const ValidatorOptions& options,
                                                        std::vector<std::string>* warnings);
    ~ValidatorApp();
    // Answers one request: `bodyText` is the raw body of a POST (at most options.maxBodyBytes: the server checks that
    // first).
    // `monotonicMs` feeds the rate limiter. `forwardedFor` (the X-Forwarded-For headers joined with ",") and `realIp`
    // are believed only when `peer` is one of the trusted proxies (validator.json server.trustedProxies, default:
    // loopback); then the rate limit counts the client address they name. Never throws.
    ValidatorResponse handle(const std::string& method, const std::string& path, const std::string& bodyText,
                             const std::string& peer, std::int64_t monotonicMs, const std::string& forwardedFor = {},
                             const std::string& realIp = {});
    // The address a request counts as for the rate limit (public for tests): `peer`, or the one a trusted proxy
    // forwarded.
    std::string client_address(const std::string& peer, const std::string& forwardedFor,
                               const std::string& realIp) const;
    // True when `peer` is one of the trusted proxies (validator.json server.trustedProxies, default: loopback): the
    // server does not count its connections per address, because every player's connection comes from it.
    bool is_trusted_proxy(const std::string& peer) const { return settings_.is_trusted(peer); }
    // The body a request to `method path` may have, in bytes: the route's own cap (a score takes the input recording)
    // or the options' one. The server checks it before it reads the body.
    std::size_t body_limit(const std::string& method, const std::string& path) const;
    ValidatorRoutes& routes() { return routes_; }
    ValidatorScores* scores() { return scores_.get(); }
    // The server is stopping: what runs for long (the replays of /v1/score) is ended now, not after its own limit.
    void cancel_work();
    ValidatorCheckers& checkers() { return checkers_; }
    ValidatorJournal& journal() { return *journal_; }
    const ValidatorSigner& signer() const { return *signer_; }
    const ValidatorOptions& options() const { return options_; }
    std::uint64_t requests() const;
    std::uint64_t rate_limited() const;

private:
    ValidatorApp() = default;
    ValidatorOptions options_;
    std::unique_ptr<ValidatorSigner> signer_;
    std::unique_ptr<ValidatorJournal> journal_;
    ValidatorCheckers checkers_;
    ValidatorRoutes routes_;
    std::unique_ptr<ValidatorRateLimiter> limiter_, globalLimiter_;
    ValidatorServerSettings settings_;
    std::unique_ptr<ValidatorScores> scores_;
    std::unique_ptr<ValidatorWallet> wallet_;
    ValidatorContext context_;
    mutable std::mutex mutex_;
    std::uint64_t requests_ = 0, rateLimited_ = 0;
};

struct ValidatorStatus {
    bool running = false;
    std::string host;
    int port = 0;
    std::string url;  // http://host:port
    std::string gameId, keyId, publicKey, dataDir, journal;
    std::vector<std::string> stores;  // configured stores
    std::size_t journalEntries = 0;
    std::uint64_t requests = 0, rateLimited = 0;
    std::vector<std::string> warnings;
    Json to_json() const;
};

class ValidatorServer {
public:
    ValidatorServer();
    ~ValidatorServer();  // stop()
    ValidatorServer(const ValidatorServer&) = delete;
    ValidatorServer& operator=(const ValidatorServer&) = delete;
    // Loads everything, binds the listener (the error says which step failed) and starts the threads; returns at once.
    // Restarts a running server.
    Result<void> start(const ValidatorOptions& options);
    void stop();  // closes every connection; a no-op when not running
    bool running() const;
    ValidatorStatus status() const;

private:
    struct Impl;
    std::shared_ptr<Impl> impl_;
    mutable std::mutex ptrMutex_;
    std::mutex lifecycleMutex_;
};

// The server of this process (the command's).
ValidatorServer& validator_server();
void validator_shutdown();

// Registers `platform.serve_validator`. `projectDir` is the default for the command's projectDir (empty: none).
void register_validator_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
