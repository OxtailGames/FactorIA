// The signer, the signed answers and the registries of the validator (fa/tooling/validator_core.h and its siblings).
#include <algorithm>
#include <cstring>

#include "fa/core/crypto.h"
#include "fa/core/strings.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_core.h"
#include "fa/tooling/validator_integrity.h"
#include "fa/tooling/validator_routes.h"

namespace fa {

namespace {
std::string compact(const Json& j) { return j.dump(-1, ' ', false, Json::error_handler_t::replace); }
}  // namespace

ValidatorSigner::ValidatorSigner(Ed25519KeyPair key, std::string gameId)
    : key_(std::move(key)), gameId_(std::move(gameId)) {
    keyId_ = crypto::hex_encode(crypto::key_id_of(key_.publicKey));
    publicKey_ = crypto::hex_encode(key_.publicKey);
}

std::string ValidatorSigner::envelope_of_text(const std::string& payloadText) const {
    std::vector<std::uint8_t> message;
    const std::size_t domainSize = std::strlen(kValidatorSignDomain);
    message.reserve(domainSize + payloadText.size());
    message.insert(message.end(), kValidatorSignDomain, kValidatorSignDomain + domainSize);
    message.insert(message.end(), payloadText.begin(), payloadText.end());
    const crypto::Ed25519Signature sig = ed25519_sign(key_, message);
    Json envelope = Json::object();
    envelope["v"] = kValidatorProtocolVersion;
    envelope["payload"] = payloadText;
    envelope["keyId"] = keyId_;
    envelope["sig"] = crypto::hex_encode(sig);
    return compact(envelope);
}

std::string ValidatorSigner::envelope(const Json& payload) const { return envelope_of_text(compact(payload)); }

const char* validator_status_text(int status) {
    switch (status) {
        case 200: return "OK";
        case 400: return "Bad Request";
        case 403: return "Forbidden";
        case 404: return "Not Found";
        case 405: return "Method Not Allowed";
        case 408: return "Request Timeout";
        case 409: return "Conflict";
        case 413: return "Payload Too Large";
        case 429: return "Too Many Requests";
        case 431: return "Request Header Fields Too Large";
        case 500: return "Internal Server Error";
        case 501: return "Not Implemented";
        case 503: return "Service Unavailable";
        default: return "Error";
    }
}

ValidatorResponse ValidatorContext::ok(const ValidatorRequest& request, const std::string& kind, Json fields) const {
    Json payload = fields.is_object() ? std::move(fields) : Json::object();
    payload["kind"] = kind;
    payload["gameId"] = signer->game_id();
    payload["nonce"] = request.nonce;
    payload["issuedAt"] = nowMs();
    ValidatorResponse r;
    r.body = signer->envelope(payload);
    return r;
}

ValidatorResponse ValidatorContext::error(const ValidatorRequest& request, int httpStatus, const std::string& code,
                                          const std::string& message, const std::string& hint, bool retryable) const {
    Json fields = Json::object({{"code", code}, {"message", message}, {"hint", hint}, {"retryable", retryable}});
    ValidatorResponse r = ok(request, "error", std::move(fields));
    r.status = httpStatus;
    return r;
}

// ---- checkers ----

const char* purchase_kind_name(PurchaseKind kind) {
    switch (kind) {
        case PurchaseKind::Consumable: return "consumable";
        case PurchaseKind::NonConsumable: return "nonConsumable";
        case PurchaseKind::Subscription: return "subscription";
    }
    return "consumable";
}

std::optional<PurchaseKind> purchase_kind_from_name(const std::string& name) {
    for (PurchaseKind k : {PurchaseKind::Consumable, PurchaseKind::NonConsumable, PurchaseKind::Subscription})
        if (name == purchase_kind_name(k)) return k;
    return std::nullopt;
}

CheckOutcome CheckOutcome::granted(CheckedPurchase p) {
    CheckOutcome o;
    o.purchase = std::move(p);
    return o;
}

CheckOutcome CheckOutcome::refused(std::string code, std::string message, std::string hint, bool retryable,
                                   int httpStatus) {
    CheckOutcome o;
    o.refusal = {std::move(code), std::move(message), std::move(hint), retryable, httpStatus};
    return o;
}

ValidatorCheckers::ValidatorCheckers() : judges_(std::make_unique<ValidatorJudges>()) {}
ValidatorCheckers::~ValidatorCheckers() = default;

void ValidatorCheckers::add_factory(const std::string& store, StoreCheckerFactory factory) {
    factories_[store] = std::move(factory);
}

std::vector<std::string> ValidatorCheckers::names() const {
    std::vector<std::string> out;
    for (const auto& [name, f] : factories_) out.push_back(name);
    return out;
}

bool ValidatorCheckers::known(const std::string& store) const { return factories_.count(store) != 0; }

std::unique_ptr<StoreChecker> ValidatorCheckers::create(const std::string& store) const {
    const auto it = factories_.find(store);
    if (it == factories_.end()) return nullptr;
    std::unique_ptr<StoreChecker> checker = it->second();
    if (checker && env_) checker->set_environment(env_);
    return checker;
}

void ValidatorCheckers::install(std::unique_ptr<StoreChecker> checker) {
    const std::string name = checker->store();
    installed_[name] = std::move(checker);
}

const StoreChecker* ValidatorCheckers::find(const std::string& store) const {
    const auto it = installed_.find(store);
    return it == installed_.end() ? nullptr : it->second.get();
}

std::vector<std::string> ValidatorCheckers::installed() const {
    std::vector<std::string> out;
    for (const auto& [name, c] : installed_) out.push_back(name);
    return out;
}

// ---- routes ----

void ValidatorRoutes::add(ValidatorRoute route) {
    for (ValidatorRoute& r : routes_)
        if (r.method == route.method && r.path == route.path) {
            r = std::move(route);
            return;
        }
    routes_.push_back(std::move(route));
}

const ValidatorRoute* ValidatorRoutes::find(const std::string& method, const std::string& path) const {
    for (const ValidatorRoute& r : routes_)
        if (r.method == method && r.path == path) return &r;
    return nullptr;
}

std::string ValidatorRoutes::allowed_methods(const std::string& path) const {
    std::vector<std::string> methods;
    for (const ValidatorRoute& r : routes_)
        if (r.path == path) methods.push_back(r.method);
    std::sort(methods.begin(), methods.end());
    return join(methods, ", ");
}

std::vector<std::string> ValidatorRoutes::paths() const {
    std::vector<std::string> out;
    for (const ValidatorRoute& r : routes_) out.push_back(r.path);
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
    return out;
}

}  // namespace fa
