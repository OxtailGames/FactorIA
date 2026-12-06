// ValidatorApp: the validator without its sockets (fa/tooling/validator.h), and the rate limiter.
#include <algorithm>
#include <cctype>
#include <chrono>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_integrity.h"
#include "fa/tooling/validator_scores.h"

namespace fa {

// ---- rate limiter ----

ValidatorRateLimiter::ValidatorRateLimiter(int limit, int windowMs, int maxAddresses)
    : limit_(std::max(1, limit)), windowMs_(std::max(1, windowMs)), maxAddresses_(std::max(1, maxAddresses)) {}

bool ValidatorRateLimiter::allow(const std::string& address, std::int64_t nowMs, int* retryAfterSec) {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = windows_.find(address);
    if (it == windows_.end()) {
        if (static_cast<int>(windows_.size()) >= maxAddresses_) {
            // The table is full: forget the windows that ended. When none did, a new address waits for one to end: the
            // number of addresses the server remembers is a count, not a time.
            for (auto w = windows_.begin(); w != windows_.end();)
                w = nowMs - w->second.start >= windowMs_ ? windows_.erase(w) : std::next(w);
            if (static_cast<int>(windows_.size()) >= maxAddresses_) {
                if (retryAfterSec) *retryAfterSec = std::max(1, windowMs_ / 1000);
                return false;
            }
        }
        it = windows_.emplace(address, Window{nowMs, 0}).first;
    }
    Window& w = it->second;
    if (nowMs - w.start >= windowMs_) {
        w.start = nowMs;
        w.count = 0;
    }
    if (w.count >= limit_) {
        if (retryAfterSec)
            *retryAfterSec = static_cast<int>(std::max<std::int64_t>(1, (w.start + windowMs_ - nowMs + 999) / 1000));
        return false;
    }
    ++w.count;
    return true;
}

std::size_t ValidatorRateLimiter::addresses() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return windows_.size();
}

// ---- the app ----

namespace {

bool valid_nonce(const std::string& s) {
    if (s.size() < 16 || s.size() > 128) return false;
    return std::all_of(s.begin(), s.end(), [](unsigned char c) { return std::isalnum(c) || c == '-' || c == '_'; });
}

std::int64_t system_now_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::system_clock::now().time_since_epoch())
        .count();
}

ValidatorResponse plain_error(int status, const std::string& code, const std::string& message,
                              const std::string& hint) {
    ValidatorResponse r;
    r.status = status;
    r.body = Json::object({{"error", Json::object({{"code", code}, {"message", message}, {"hint", hint}})}})
                 .dump(-1, ' ', false, Json::error_handler_t::replace);
    return r;
}

}  // namespace

ValidatorApp::~ValidatorApp() = default;

Result<std::unique_ptr<ValidatorApp>> ValidatorApp::create(const ValidatorOptions& options,
                                                           std::vector<std::string>* warnings) {
    std::unique_ptr<ValidatorApp> app(new ValidatorApp());
    app->options_ = options;
    const ExportEnvLookup env = options.env ? options.env : system_export_env();

    // The game and its key.
    std::string gameId = options.gameId;
    std::unique_ptr<Ed25519KeyPair> key;
    if (!options.projectDir.empty()) {
        auto keys = load_project_keys(options.projectDir, env);
        if (!keys.ok()) return keys.error();
        if (!options.gameId.empty() && options.gameId != keys->paths.projectId)
            return make_error("gameId \"" + options.gameId + "\" is not the id of the project in '" +
                                  options.projectDir + "' (\"" + keys->paths.projectId + "\").",
                              "Pass only one of projectDir and gameId, or the matching ones.");
        if (!keys->hasSigningKey)
            return make_error(
                "The project \"" + keys->paths.projectId + "\" has no signing key to sign answers with.",
                std::string(
                    "Create the keys on this machine (factoria call project.keys '{\"action\":\"create\"}') or set ") +
                    kPackSigningSeedEnv + " to the key's 64 hex characters.");
        gameId = keys->paths.projectId;
        key = std::make_unique<Ed25519KeyPair>(std::move(keys->signing));
    } else {
        if (gameId.empty())
            return make_error("The validator does not know which game it serves.",
                              "Pass projectDir (a folder with factoria.json) or gameId (factoria.json's \"id\") with "
                              "the signing key in " +
                                  std::string(kPackSigningSeedEnv) + ".");
        const std::string seedText = env(kPackSigningSeedEnv);
        if (seedText.empty())
            return make_error(
                std::string("There is no signing key for the game \"") + gameId + "\": " + kPackSigningSeedEnv +
                    " is not set.",
                std::string("Set ") + kPackSigningSeedEnv +
                    " in the server's environment to the project's signing seed (64 hex characters; `factoria call "
                    "project.keys '{\"action\":\"exportEnv\",\"file\":\"...\"}'` writes it).");
        auto seed = seed_from_hex(seedText);
        if (!seed.ok())
            return make_error(std::string(kPackSigningSeedEnv) + ": " + seed.error().message, seed.error().hint);
        key = std::make_unique<Ed25519KeyPair>(ed25519_keypair_from_seed(*seed));
    }
    app->signer_ = std::make_unique<ValidatorSigner>(std::move(*key), gameId);

    // Checkers, routes and validator.json.
    register_builtin_validator_parts(app->checkers_, app->routes_);
    app->checkers_.set_environment(env);
    if (!options.configPath.empty()) {
        if (auto r = load_validator_config(options.configPath, app->checkers_, &app->settings_); !r.ok())
            return r.error();
    }
    if (auto r = check_wallet_credit_setup(app->settings_, app->checkers_); !r.ok()) return r.error();
    if (app->settings_.globalRateLimit > 0) app->options_.globalRateLimit = app->settings_.globalRateLimit;
    std::vector<std::string> local;
    std::vector<std::string>& out = warnings ? *warnings : local;
    if (app->checkers_.installed().empty())
        out.push_back(options.configPath.empty()
                          ? "No validator.json: no store is configured, so every purchase will be refused. Pass config "
                            "(a file like {\"fake\": {\"enabled\": true}})."
                          : "validator.json has no store section: every purchase will be refused.");
    for (const std::string& name : app->checkers_.installed())
        FA_INFO("validator", "store {}: {}", name, app->checkers_.find(name)->describe());
    for (const std::string& name : app->checkers_.judges().installed())
        FA_INFO("validator", "integrity judge {}: {}{}", name, app->checkers_.judges().find(name)->describe(),
                app->checkers_.judges().settings().require ? " (required for purchases of its store)" : "");
    if (app->settings_.catalog.present) {
        FA_INFO("validator", "products: {}", app->settings_.catalog.ids());
    } else {
        bool real = false;
        for (const std::string& name : app->checkers_.installed()) real = real || name != "fake";
        if (real) {
            const std::string text = "validator.json has no \"products\" section: every purchase of a real store is "
                                     "refused (no_catalog) until "
                                     "it lists the products this game sells, {\"products\": {\"<gameProductId>\": "
                                     "{\"type\": \"consumable\"}}}.";
            FA_WARN("validator", "{}", text);
            out.push_back(text);
        }
    }
    {
        // The fake store grants anything that looks like a fake receipt: on an address other computers reach, anyone
        // could grant themselves anything.
        const std::string& host = options.host;
        const bool loopback = host.empty() || host == "localhost" || host.rfind("127.", 0) == 0;
        const StoreChecker* fake = app->checkers_.find("fake");
        if (fake && fake->enabled() && !loopback) {
            const std::string text =
                "WARNING: the fake store is enabled while the validator listens on " + host +
                ", which other computers can reach: anyone can grant themselves anything. Use the fake store "
                "only on 127.0.0.1, never on a server that serves real players.";
            FA_WARN("validator", "{}", text);
            out.push_back(text);
        }
    }

    if (app->settings_.scores.is_object()) {
        namespace stdfs = std::filesystem;
        stdfs::path baseDir =
            options.configPath.empty() ? stdfs::path(".") : fs::path_from_utf8(options.configPath).parent_path();
        if (baseDir.empty()) baseDir = ".";
        auto scores =
            ValidatorScores::create(app->settings_.scores, options.configPath, baseDir, gameId, options.dataDir, env);
        if (!scores.ok()) return scores.error();
        app->scores_ = std::move(*scores);
        FA_INFO("validator", "{}", app->scores_->describe());
    }

    auto journal = ValidatorJournal::open(options.dataDir, &out);
    if (!journal.ok()) return journal.error();
    app->journal_ = std::move(*journal);
    {
        IntegrityStartContext start;
        start.dataDir = options.dataDir;
        start.warnings = &out;
        if (auto r = app->checkers_.judges().start(start); !r.ok()) return r.error();
    }

    if (app->settings_.wallet.enabled) {
        auto wallet = ValidatorWallet::open(options.dataDir, app->settings_.wallet, &out);
        if (!wallet.ok()) return wallet.error();
        app->wallet_ = std::move(*wallet);
        const std::string text =
            std::string("wallet: balances kept in ") + app->wallet_->path() + " for " +
            (app->settings_.wallet.unverifiedPlayers ? "Steam players and for the playerId the game sends (UNVERIFIED: "
                                                       "anyone who knows an id can spend that "
                                                       "balance)"
                                                     : "players a store vouches for (Steam session tickets)");
        FA_INFO("validator", "{}", text);
        if (app->settings_.wallet.unverifiedPlayers) out.push_back(text);
    }

    app->limiter_ =
        std::make_unique<ValidatorRateLimiter>(options.rateLimit, options.rateWindowMs, options.maxAddresses);
    app->globalLimiter_ =
        std::make_unique<ValidatorRateLimiter>(app->options_.globalRateLimit, options.rateWindowMs, 1);
    app->context_.signer = app->signer_.get();
    app->context_.journal = app->journal_.get();
    app->context_.checkers = &app->checkers_;
    app->context_.scores = app->scores_.get();
    app->context_.wallet = app->wallet_.get();
    app->context_.catalog = &app->settings_.catalog;
    app->context_.nowMs = options.nowMs ? options.nowMs : std::function<std::int64_t()>(system_now_ms);
    for (const std::string& name : app->checkers_.installed())
        if (app->checkers_.find(name)->enabled()) app->context_.configuredStores.push_back(name);
    return app;
}

void ValidatorApp::cancel_work() {
    if (scores_) scores_->cancel();
}

std::size_t ValidatorApp::body_limit(const std::string& method, const std::string& path) const {
    const ValidatorRoute* route = routes_.find(method, path);
    return route && route->maxBodyBytes > 0 ? std::max(route->maxBodyBytes, options_.maxBodyBytes)
                                            : options_.maxBodyBytes;
}

std::uint64_t ValidatorApp::requests() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return requests_;
}
std::uint64_t ValidatorApp::rate_limited() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return rateLimited_;
}

namespace {

// An entry of X-Forwarded-For / X-Real-IP that looks like an address (IPv4 or IPv6 text), so it is safe as a key and in
// a log.
bool plausible_address(const std::string& s) {
    if (s.empty() || s.size() > 45) return false;
    return std::all_of(s.begin(), s.end(), [](unsigned char c) { return std::isxdigit(c) || c == '.' || c == ':'; });
}

// Some proxies write "203.0.113.5:51234" (an IPv4 address and the client's port): the address is what counts.
std::string without_ipv4_port(const std::string& entry) {
    const std::size_t colon = entry.find(':');
    if (colon == std::string::npos || entry.find(':', colon + 1) != std::string::npos ||
        entry.find('.') == std::string::npos)  // no port, or an IPv6 address (more colons)
        return entry;
    return entry.substr(0, colon);
}

}  // namespace

std::string ValidatorApp::client_address(const std::string& peer, const std::string& forwardedFor,
                                         const std::string& realIp) const {
    if (!settings_.is_trusted(peer)) return peer;  // a header from anyone else is a claim, not a fact
    // The right-most entry that is not itself a trusted proxy: what the nearest proxy saw. Entries to its left are the
    // client's own claims.
    std::vector<std::string> entries;
    std::size_t at = 0;
    while (at <= forwardedFor.size()) {
        std::size_t end = forwardedFor.find(',', at);
        if (end == std::string::npos) end = forwardedFor.size();
        std::string e = forwardedFor.substr(at, end - at);
        const std::size_t a = e.find_first_not_of(" \t"), b = e.find_last_not_of(" \t");
        entries.push_back(a == std::string::npos ? std::string() : without_ipv4_port(e.substr(a, b - a + 1)));
        at = end + 1;
    }
    for (auto it = entries.rbegin(); it != entries.rend(); ++it) {
        if (it->empty()) continue;
        if (!plausible_address(*it)) return peer;
        if (settings_.is_trusted(*it)) continue;
        return *it;
    }
    std::string real = realIp;
    const std::size_t a = real.find_first_not_of(" \t"), b = real.find_last_not_of(" \t");
    real = a == std::string::npos ? std::string() : without_ipv4_port(real.substr(a, b - a + 1));
    if (plausible_address(real) && !settings_.is_trusted(real)) return real;
    return peer;
}

ValidatorResponse ValidatorApp::handle(const std::string& method, const std::string& path, const std::string& bodyText,
                                       const std::string& peer, std::int64_t monotonicMs,
                                       const std::string& forwardedFor, const std::string& realIp) {
    {
        std::lock_guard<std::mutex> lock(mutex_);
        ++requests_;
    }
    ValidatorRequest req;
    req.method = method;
    req.path = path;
    req.peer = peer;
    try {
        Json body;
        if (method == "POST") {
            body = parse_json_lenient(bodyText);
            if (body.is_object()) {
                const auto it = body.find("nonce");
                if (it != body.end() && it->is_string() && valid_nonce(it->get<std::string>()))
                    req.nonce = it->get<std::string>();
            }
        }
        // An error is signed when the request carried a nonce to repeat; otherwise the sender gets plain JSON.
        const auto refuse = [&](int status, const std::string& code, const std::string& message,
                                const std::string& hint, bool retryable) {
            if (!req.nonce.empty()) return context_.error(req, status, code, message, hint, retryable);
            return plain_error(status, code, message, hint);
        };

        const ValidatorRoute* route = routes_.find(method, path);
        if (!route) {
            const std::string allowed = routes_.allowed_methods(path);
            if (!allowed.empty()) {
                ValidatorResponse r = refuse(405, "method_not_allowed", method + " is not allowed on " + path + ".",
                                             "Use " + allowed + ".", false);
                r.headers.emplace_back("Allow", allowed);
                return r;
            }
            return refuse(404, "not_found", "There is no route " + path + ".", did_you_mean(path, routes_.paths()),
                          false);
        }
        if (method == "POST") {
            int retryAfter = 1;
            const std::string client = client_address(peer, forwardedFor, realIp);
            // The window of this address first (a refused request does not use the host's ceiling), then every address
            // together.
            const bool addressOk = limiter_->allow(client, monotonicMs, &retryAfter);
            const bool globalOk = !addressOk || globalLimiter_->allow("*", monotonicMs, &retryAfter);
            if (!addressOk || !globalOk) {
                {
                    std::lock_guard<std::mutex> lock(mutex_);
                    ++rateLimited_;
                }
                ValidatorResponse r = refuse(
                    429, "rate_limited",
                    addressOk ? "The validator is receiving too many requests (at most " +
                                    std::to_string(options_.globalRateLimit) + " per " +
                                    std::to_string(options_.rateWindowMs / 1000) + " s in all)."
                              : "Too many requests from this address (at most " + std::to_string(options_.rateLimit) +
                                    " per " + std::to_string(options_.rateWindowMs / 1000) + " s).",
                    "Try again in " + std::to_string(retryAfter) + " s.", true);
                r.headers.emplace_back("Retry-After", std::to_string(retryAfter));
                return r;
            }
            if (!body.is_object())
                return refuse(400, "bad_request", "The body is not a JSON object.",
                              "POST a JSON object with v, gameId and nonce (docs/platform/PLATFORM_VALIDATOR.md).",
                              false);
            const auto v = body.find("v");
            if (v == body.end() || !v->is_number_integer() || v->get<long long>() != kValidatorProtocolVersion)
                return refuse(400, "bad_request", "The request does not say \"v\": 1.",
                              "This validator speaks version 1 of the protocol.", false);
            if (req.nonce.empty())
                return refuse(400, "bad_request",
                              "The request has no valid \"nonce\" (16 to 128 characters of A-Z a-z 0-9 - _).",
                              "The game makes a fresh random nonce for each request; the answer repeats it.", false);
            const auto g = body.find("gameId");
            if (g == body.end() || !g->is_string() || g->get<std::string>() != signer_->game_id())
                return refuse(400, "wrong_game",
                              "This validator serves the game \"" + signer_->game_id() +
                                  "\", not the one in the request.",
                              "Check platform.validator.url: it points at another game's validator.", false);
            req.body = std::move(body);
        }
        return route->handler(req, context_);
    } catch (const std::exception& e) {
        FA_WARN("validator", "{} {}: {}", method, path, e.what());
    } catch (...) {
        FA_WARN("validator", "{} {}: unknown exception", method, path);
    }
    if (!req.nonce.empty())
        return context_.error(req, 500, "internal_error", "The validator failed while answering.",
                              "Try again; the server log has the reason.", true);
    return plain_error(500, "internal_error", "The validator failed while answering.",
                       "Try again; the server log has the reason.");
}

}  // namespace fa
