// The Steam store checker of the purchase validator (validator_steam.cpp, docs/platform/PLATFORM_VALIDATOR_STORES.md, "Steam"). Its
// settings are the "steam" section of validator.json. This header holds the two things other code uses: the session-ticket
// helper (who is this player, as Steam says it) and the hooks that move the checker to a fake Steam server in the tests.
#pragma once

#include <functional>
#include <string>

#include "fa/platform/http.h"
#include "fa/tooling/validator_checker.h"

namespace fa {

// Where the checker talks to, and how. The default is Steam's Web API host and the system's HTTP client; a test points
// both at a server of its own on 127.0.0.1. A checker copies the hooks when it is created, so a change affects only the
// checkers made afterwards.
struct SteamHooks {
    // The Steam Web API's partner host, without a trailing slash (the interface paths are added to it).
    std::string baseUrl = "https://partner.steam-api.com";
    // Sends one request and waits for the answer (called from the server's worker threads, several at a time). Empty: the
    // system's HTTP client of this platform.
    std::function<HttpResponse(const HttpRequest&)> transport;
    // For tests: the clock (milliseconds) and the length of the budget the steamTicket judge has for all of one proof's DLC
    // lookups. Empty / 0: the steady clock and 8000 ms.
    std::function<long long()> clockMs;
    long long ownershipBudgetMs = 0;
};

// The hooks the next Steam checker will use (a copy), and a replacement for them; `set_steam_hooks({})` restores the defaults.
// Thread-safe. For tests: a real server never changes them.
SteamHooks steam_hooks();
void set_steam_hooks(SteamHooks hooks);

// The answer of steam_resolve_ticket: the player's SteamID64, or the refusal to give the game.
struct SteamTicketResult {
    std::string steamId;      // the 17-digit SteamID64 Steam proves for the ticket; empty when the ticket was refused
    std::string steamReason;  // when Steam itself refused the ticket: its own words (clipped, one line), for a message
    CheckRefusal
        refusal;  // set when steamId is empty: code, message, hint, retryable and httpStatus, ready for ctx.error
    bool ok() const { return !steamId.empty(); }
};

// Who holds this Steam session ticket: asks Steam's ISteamUserAuth/AuthenticateUserTicket with the validator's publisher key
// (the "steam" section of validator.json, the checker installed in `checkers`). `ticket` is the hex text the game got from
// ISteamUser::GetAuthTicketForWebApi (the steam plugin's `integrity.token`), `identity` the string it asked the ticket for
// (empty: none). The SteamID64 comes from Steam, never from the request. Every route that must know the player (the purchase of
// a Steam order, the start of one, a score) calls this and never reads a SteamID out of a request body.
//
// Refusals: `store_not_configured` / `store_disabled` (no usable "steam" section, 403), `invalid_ticket` (empty, not hex, too
// long, or Steam does not accept it: 403), `player_banned` (the account is banned from this publisher's games: 403) and
// `store_unavailable` (Steam did not answer: 503, retryable). Blocks while Steam answers (at most ~10 s): call it from a route
// handler (a worker thread), never from the accept thread.
SteamTicketResult steam_resolve_ticket(const ValidatorCheckers& checkers, const std::string& ticket,
                                       const std::string& identity);

}  // namespace fa
