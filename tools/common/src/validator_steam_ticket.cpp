// The Steam session-ticket helper (docs/platform/PLATFORM_VALIDATOR.md, "Who the player is, and what that proves", and
// docs/platform/PLATFORM_VALIDATOR_STORES.md, "Steam"): the one function every route that must know a Steam player calls.
#include "fa/tooling/validator_steam.h"
#include "validator_steam_api.h"

namespace fa {

SteamTicketResult steam_resolve_ticket(const ValidatorCheckers& checkers, const std::string& ticket,
                                       const std::string& identity) {
    SteamTicketResult out;
    const StoreChecker* checker = checkers.find("steam");
    if (!checker) {
        out.refusal.code = "store_not_configured";
        out.refusal.message =
            "This validator has no \"steam\" section in its validator.json, so it cannot tell who a Steam player is.";
        out.refusal.hint = "Add {\"steam\": {\"appId\": \"480\", \"publisherKeyEnv\": \"STEAM_PUBLISHER_KEY\"}} to the "
                           "server's validator.json.";
        out.refusal.httpStatus = 403;
        return out;
    }
    if (!checker->enabled()) {
        out.refusal.code = "store_disabled";
        out.refusal.message = "The store \"steam\" is switched off on this validator.";
        out.refusal.hint = checker->describe();
        out.refusal.httpStatus = 403;
        return out;
    }
    const SteamService* service = dynamic_cast<const SteamService*>(checker);
    if (!service) {
        out.refusal.code = "store_not_configured";
        out.refusal.message = "The installed \"steam\" checker cannot resolve session tickets.";
        out.refusal.httpStatus = 403;
        return out;
    }
    return service->resolve_ticket(ticket, identity);
}

const SteamService* steam_service(const ValidatorCheckers& checkers) {
    const StoreChecker* checker = checkers.find("steam");
    return checker && checker->enabled() ? dynamic_cast<const SteamService*>(checker) : nullptr;
}

}  // namespace fa
