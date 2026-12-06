// The Steam Web API as the validator's Steam checker, its start-an-order route and the ticket helper use it (private to
// fa_tooling and its tests). One object holds the publisher key, the app id and the sandbox switch and sends the requests; the
// key goes in the request (a POST body or the query of a GET, as Steam wants) and is never logged.
#pragma once

#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/tooling/validator_steam.h"

namespace fa {

using SteamParams = std::vector<std::pair<std::string, std::string>>;

// What Steam answered to one call.
struct SteamReply {
    bool reachable = false;  // false: no HTTP answer (the detail is in `failure`, never shown to a player)
    int status = 0;          // the HTTP status
    Json json;               // the "response" object of the answer (null when the body was not one)
    std::string failure;     // for the log
    // Steam's own error of an answer that arrived: {"error": {"errorcode": n, "errordesc": "..."}} (also under "params").
    bool has_error() const;
    int error_code() const;
    std::string error_desc() const;
    // 200 and no error: the answer can be read.
    bool usable() const { return reachable && status == 200 && json.is_object() && !has_error(); }
};

// What ISteamUser/CheckAppOwnership says about one player and one app (the publisher key's own call): the answer of the "Steam" judge
// of POST /v1/ownership (steamTicket).
struct SteamAppOwnership {
    bool ownsApp = false;    // the account has a licence for the app (a borrowed one, a free weekend and a trial count)
    bool permanent = false;  // the licence does not end (a free weekend and a timed trial are not)
    bool siteLicense = false;  // a licence of an internet cafe
    bool timedTrial = false;
    std::string
        ownerSteamId;  // the account that holds the licence: the player's own, or the lender's under Family Sharing
    std::string timestamp;  // when the licence began, as Steam writes it (clipped; "" when Steam says none)
};

struct SteamOwnershipResult {
    std::optional<SteamAppOwnership> ownership;
    CheckRefusal refusal;  // set when there is no ownership: Steam cannot be asked (store_unavailable, 503)
    bool ok() const { return ownership.has_value(); }
};

class SteamApi {
public:
    SteamHooks hooks;
    std::string key;    // the publisher Web API key (from the environment)
    std::string appId;  // the game's Steam app id, digits
    bool sandbox = false;

    // "ISteamMicroTxn" or, in sandbox mode, "ISteamMicroTxnSandbox".
    std::string micro_interface() const { return sandbox ? "ISteamMicroTxnSandbox" : "ISteamMicroTxn"; }
    SteamReply get(const std::string& iface, const std::string& method, int version, SteamParams params) const;
    SteamReply post(const std::string& iface, const std::string& method, int version, SteamParams params) const;
    SteamTicketResult authenticate_ticket(const std::string& ticket, const std::string& identity) const;
    // ISteamUser/CheckAppOwnership v2 for `steamId` and `app` (digits): whether the account has a licence and which one.
    SteamOwnershipResult check_app_ownership(const std::string& steamId, const std::string& app) const;

private:
    SteamReply send(HttpRequest request) const;
};

// "Steam cannot be asked right now": the generic retryable answer; `detail` goes to the log, never to the player.
CheckRefusal steam_unavailable(const std::string& detail);
// The same for POST /v1/ownership: nothing was accepted, and the game asks again (the device's own answer stays meanwhile).
CheckRefusal steam_ownership_unavailable(const std::string& detail);

// What the steam checker lets the start-an-order route and the ticket helper reach, through the installed StoreChecker.
class SteamService {
public:
    virtual ~SteamService() = default;
    virtual SteamTicketResult resolve_ticket(const std::string& ticket, const std::string& identity) const = 0;
    virtual SteamOwnershipResult check_app_ownership(const std::string& steamId, const std::string& app) const = 0;
    virtual const std::string& app_id() const = 0;  // the game's app id, digits
};

// The Steam checker installed in `checkers` as a SteamService; null when there is no enabled "steam" section.
const SteamService* steam_service(const ValidatorCheckers& checkers);

}  // namespace fa
