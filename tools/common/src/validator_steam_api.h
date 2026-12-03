// The Steam Web API as the validator's Steam checker, its start-an-order route and the ticket helper use it (private to
// fa_tooling and its tests). One object holds the publisher key, the app id and the sandbox switch and sends the requests; the
// key goes in the request (a POST body or the query of a GET, as Steam wants) and is never logged.
#pragma once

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

private:
    SteamReply send(HttpRequest request) const;
};

// "Steam cannot be asked right now": the generic retryable answer; `detail` goes to the log, never to the player.
CheckRefusal steam_unavailable(const std::string& detail);

// What the steam checker lets the start-an-order route and the ticket helper reach, through the installed StoreChecker.
class SteamService {
public:
    virtual ~SteamService() = default;
    virtual SteamTicketResult resolve_ticket(const std::string& ticket, const std::string& identity) const = 0;
};

}  // namespace fa
