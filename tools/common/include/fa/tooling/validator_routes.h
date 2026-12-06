// The routes of the validator server: a registry of {method, path, handler}. A feature that needs a route (purchases, scores
// with a replay proof, signed time) adds one file with a function `register_x_routes(ValidatorRoutes&)` and one line in
// validator_builtin.cpp; the server itself has no switch on paths.
//
// Common rules the server applies before a handler runs (so a handler never repeats them): the method and path exist (404, or
// 405 with Allow), a POST body is at most 64 KB and a JSON object with "v":1, this game's "gameId" and a "nonce" (400 otherwise,
// signed when the nonce is known), and the sender is within its rate limit (429). A handler returns the response with
// ctx.ok(...) or ctx.error(...); an exception it lets through is a signed internal_error (500).
#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <vector>

#include "fa/tooling/validator_core.h"

namespace fa {

using ValidatorHandler = std::function<ValidatorResponse(const ValidatorRequest&, ValidatorContext&)>;

struct ValidatorRoute {
    std::string method;  // "GET" or "POST"
    std::string path;    // "/v1/purchase"
    ValidatorHandler handler;
    // GET routes only: the answer is not signed (health). A POST route always answers signed, so the game can trust it.
    std::string summary;  // one line for the docs and the 404 hint
    // POST routes: the body this route reads, in bytes (0 = the server's own cap, 64 KB). A route that takes a file (a score's input
    // recording) says how much; the server reads no more than that and answers 413 past it.
    std::size_t maxBodyBytes = 0;
};

class ValidatorRoutes {
public:
    // Adds a route; a second one for the same method and path replaces the first (a test or a plugin overriding a built-in).
    void add(ValidatorRoute route);
    const ValidatorRoute* find(const std::string& method, const std::string& path) const;
    // Methods registered for `path` ("GET, POST"); empty when the path has no route.
    std::string allowed_methods(const std::string& path) const;
    std::vector<std::string> paths() const;  // sorted, unique: for did_you_mean and the docs

private:
    std::vector<ValidatorRoute> routes_;
};

// The routes P0 ships: GET /v1/health, POST /v1/purchase, POST /v1/time (validator_builtin.cpp calls these).
void register_health_route(ValidatorRoutes& routes);
void register_purchase_route(ValidatorRoutes& routes);
void register_time_route(ValidatorRoutes& routes);
void register_steam_routes(ValidatorRoutes& routes);     // POST /v1/steam/init (validator_steam.cpp)
void register_score_route(ValidatorRoutes& routes);      // validator_scores.h: POST /v1/score
void register_ownership_route(ValidatorRoutes& routes);  // validator_ownership.cpp: POST /v1/ownership

struct ValidatorCatalog;
// One warning per 10 s for the products a client asks for that validator.json's catalog does not have (a client can send them as
// fast as the rate limit lets it); the others are counted and named in the next line. `productId` is the client's text: the log line
// keeps it short and free of control characters. Thread-safe.
void validator_warn_unknown_product(const std::string& productId, const ValidatorCatalog& catalog, std::int64_t nowMs);

}  // namespace fa
