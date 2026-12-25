// The Steam methods about the store: purchases (Steam's in-game purchases are DLC), the overlay and rich presence
// (docs/PLATFORM.md lists every method with its arguments and result).
#include <algorithm>
#include <chrono>
#include <cstddef>
#include <cstdlib>

#include "backend.h"

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

namespace steam_plugin {

namespace {

struct Dlc {
    u32 appId = 0;
    bool available = false;
    std::string name;
};

// Every DLC Steam lists for the game.
std::vector<Dlc> dlc_list() {
    SteamApi& s = steam();
    std::vector<Dlc> out;
    const int count = s.SteamAPI_ISteamApps_GetDLCCount(s.apps);
    for (int i = 0; i < count; ++i) {
        Dlc d;
        char name[256] = {0};
        if (!s.SteamAPI_ISteamApps_BGetDLCDataByIndex(s.apps, i, &d.appId, &d.available, name,
                                                      static_cast<int>(sizeof name)))
            continue;
        d.name = name;
        out.push_back(d);
    }
    return out;
}

const Dlc* find_dlc(const std::vector<Dlc>& list, u32 appId) {
    for (const Dlc& d : list)
        if (d.appId == appId) return &d;
    return nullptr;
}

struct Product {
    std::string id, storeId, type;
    u32 dlc = 0;  // the DLC's app id, 0 when the product has no numeric Steam id
};

std::vector<Product> products_of(const Json& args) {
    std::vector<Product> out;
    if (const Json* list = args.find("products"); list && list->is_array())
        for (const Json& e : list->items()) {
            Product p{e.string_or("id"), e.string_or("storeId", e.string_or("id")),
                      e.string_or("type", "nonConsumable"), 0};
            parse_app_id(p.storeId, p.dlc);
            out.push_back(p);
        }
    return out;
}

Product product_of(const Json& args) {
    Product p{args.string_or("id"), args.string_or("storeId", args.string_or("id")),
              args.string_or("type", "nonConsumable"), 0};
    parse_app_id(p.storeId, p.dlc);
    return p;
}

std::string dlc_help(const Product& p) {
    return "Set ids.steam of the product " + quoted(p.id) +
           " in factoria.json platform.products to the app id of its DLC (the number in "
           "the DLC's store page URL, store.steampowered.com/app/<id>).";
}

std::string transaction_of(u32 appId) { return "dlc-" + std::to_string(appId); }

void purchases_products(FaRequest* r, const Json& a) {
    const std::vector<Dlc> dlc = dlc_list();
    Json out = Json::array();
    for (const Product& p : products_of(a)) {
        const Dlc* d = p.dlc ? find_dlc(dlc, p.dlc) : nullptr;
        if (!d) {
            warn_once("product:" + p.id, "The product " + quoted(p.id) + " is not a DLC of " + app_text() +
                                             " (ids.steam is " + quoted(p.storeId) +
                                             "): platform.purchases.products() leaves it out. " + dlc_help(p));
            continue;
        }
        // Steam gives a DLC's name, not a price: the game shows its own price text or none.
        out.push(Json::object()
                     .set("id", p.id)
                     .set("title", d->name)
                     .set("description", "")
                     .set("price", "")
                     .set("priceValue", Json())
                     .set("currency", "")
                     .set("type", p.type));
    }
    resolve(r, out);
}

void purchases_buy(FaRequest* r, const Json& a) {
    const Product p = product_of(a);
    if (p.type != "nonConsumable") {
        reject(r, "unavailable",
               "Steam cannot sell the " + std::string(p.type == "subscription" ? "subscription " : "consumable ") +
                   quoted(p.id) + " from the game: Steam's in-game purchases are DLC (a non-consumable product)",
               "Consumables and subscriptions on Steam are microtransactions (ISteamMicroTxn): they start on the "
               "validator, not here. Ask it for an order (POST /v1/steam/init, "
               "docs/platform/PLATFORM_VALIDATOR_STORES.md, "
               "\"Steam\"), announce the order with plugins.steam.expectOrder(orderId, itemId) and let the player "
               "approve it in the overlay. For a DLC instead declare the product as \"nonConsumable\" and set "
               "ids.steam to the DLC's app id.");
        return;
    }
    if (!p.dlc) {
        reject(r, "unknownId",
               "The product " + quoted(p.id) + " has no DLC app id for Steam (ids.steam is " + quoted(p.storeId) + ")",
               dlc_help(p));
        return;
    }
    SteamApi& s = steam();
    if (s.SteamAPI_ISteamApps_BIsDlcInstalled(s.apps, p.dlc)) {  // already owned: nothing to buy
        resolve(r, Json::object()
                       .set("status", "purchased")
                       .set("productId", p.id)
                       .set("transactionId", transaction_of(p.dlc)));
        return;
    }
    if (!find_dlc(dlc_list(), p.dlc)) {
        reject(r, "unknownId",
               "Steam lists no DLC " + std::to_string(p.dlc) + " for " + app_text() + " (the product is " +
                   quoted(p.id) + ")",
               "Check the DLC's app id, and that the DLC is added to the game's DLC list in the Steamworks partner "
               "site (App Admin > "
               "DLC) and published.");
        return;
    }
    // The purchase happens in the Steam overlay, outside the game: answer "pending". When the player owns the DLC, Steam sends
    // DlcInstalled and the game gets a "purchase" event (platform.on("purchase")).
    s.SteamAPI_ISteamFriends_ActivateGameOverlayToStore(s.friends, p.dlc, kOverlayToStoreAddToCartAndShow);
    resolve(r, Json::object().set("status", "pending").set("productId", p.id));
}

void purchases_restore(FaRequest* r, const Json& a) {
    SteamApi& s = steam();
    Json out = Json::array();
    for (const Product& p : products_of(a))
        if (p.type == "nonConsumable" && p.dlc && s.SteamAPI_ISteamApps_BIsDlcInstalled(s.apps, p.dlc))
            out.push(Json::object().set("productId", p.id).set("transactionId", transaction_of(p.dlc)));
    resolve(r, out);
}

void purchases_finish(FaRequest* r, const Json&) { resolve(r, Json::object()); }  // Steam has no transactions to finish

// ------------------------------------------------------------------------------------------------------- ownership --
// Asks Steam for a web API session ticket made for `identity` and registers `r` to be answered when it arrives
// (web_api_ticket_ready). With `local`, `r` is an ownership.get that answers `*local` plus the ticket as its proof. Returns 0 when
// Steam gave no ticket: nothing is registered then.
u32 begin_web_api_ticket(FaRequest* r, const std::string& identity, const Json* local);

// ownership.get {nonce?}: whether the signed-in Steam account holds a licence for the game and how (the Steam client's own
// answer). Every DLC Steam lists for the game is reported with its app id as the id and whether the account is subscribed to it:
// BIsSubscribedApp, not BIsDlcInstalled (a DLC can be owned and not installed).
// With a nonce (the engine sends one when the game has a validator) the answer also carries a proof the validator checks with
// Steam's Web API: a session ticket made for the nonce as its identity, `proof: {kind: "steamTicket", token: <hex>}`
// (GetAuthTicketForWebApi, the code of integrity.token). The answer waits for the ticket, at most FA_STEAM_OWNERSHIP_WAIT_MS
// (default 20 s, below the engine's 30 s watchdog); a ticket that does not come, a library without GetAuthTicketForWebApi and a
// Steam that refuses it leave the answer without a proof (logged once): the game still gets the licence, unverified.
void ownership_get(FaRequest* r, const Json& a) {
    SteamApi& s = steam();
    const bool owned = s.SteamAPI_ISteamApps_BIsSubscribedApp(s.apps, backend().appId);
    // The licence kind: a free weekend and a borrowed (Family Sharing) licence are not a purchase. An old library without the
    // two functions can only say "purchased".
    std::string kind = "unknown";
    if (owned) {
        kind = "purchased";
        if (s.SteamAPI_ISteamApps_BIsSubscribedFromFreeWeekend &&
            s.SteamAPI_ISteamApps_BIsSubscribedFromFreeWeekend(s.apps))
            kind = "free";
        else if (s.SteamAPI_ISteamApps_BIsSubscribedFromFamilySharing &&
                 s.SteamAPI_ISteamApps_BIsSubscribedFromFamilySharing(s.apps))
            kind = "familyShared";
    }
    Json dlc = Json::array();
    for (const Dlc& d : dlc_list())
        dlc.push(Json::object()
                     .set("id", std::to_string(d.appId))
                     .set("owned", s.SteamAPI_ISteamApps_BIsSubscribedApp(s.apps, d.appId)));
    Json answer = Json::object().set("owned", owned).set("kind", kind).set("dlc", dlc).set("source", "steam");
    const std::string nonce = a.string_or("nonce");
    if (!nonce.empty() && s.SteamAPI_ISteamUser_GetAuthTicketForWebApi) {
        if (begin_web_api_ticket(r, nonce, &answer) != 0) return;  // web_api_ticket_ready answers it
        warn_once(
            "ownershipproof",
            "Steam gave no session ticket, so the ownership answer has no proof for the validator (the player may "
            "be offline); it is the Steam client's own answer, not verified");
    }
    resolve(r, answer);
}

// ---------------------------------------------------------------------------------------------------------- overlay --
void overlay_open(FaRequest* r, const Json& a) {
    SteamApi& s = steam();
    if (!s.SteamAPI_ISteamUtils_IsOverlayEnabled(s.utils)) {
        reject(r, "unavailable", "The Steam overlay is not available",
               "The overlay needs Steam > Settings > In Game > \"Enable the Steam Overlay while in-game\", and the "
               "game started from the "
               "Steam client (or, in development, Steam running with a steam_appid.txt); it takes a few seconds to "
               "load after the game "
               "starts. On macOS it needs the game to be started by Steam.");
        return;
    }
    const std::string page = a.string_or("page");
    if (page == "achievements") {
        s.SteamAPI_ISteamFriends_ActivateGameOverlay(s.friends, "Achievements");
    } else if (page == "friends") {
        s.SteamAPI_ISteamFriends_ActivateGameOverlay(s.friends, "Friends");
    } else if (page ==
               "leaderboards") {  // there is no overlay dialog for them: the game's leaderboards on the Community
        const std::string url =
            "https://steamcommunity.com/stats/" + std::to_string(backend().appId) + "/leaderboards/";
        s.SteamAPI_ISteamFriends_ActivateGameOverlayToWebPage(s.friends, url.c_str(), kWebPageDefault);
    } else {  // "store": the game's own page, or the DLC of a product
        u32 dlc = 0;
        if (!parse_app_id(a.string_or("storeId"), dlc)) dlc = backend().appId;
        s.SteamAPI_ISteamFriends_ActivateGameOverlayToStore(s.friends, dlc, kOverlayToStoreNone);
    }
    resolve(r, Json::object());
}

// ---------------------------------------------------------------------------------------------------------- presence --
void presence_set(FaRequest* r, const Json& a) {
    SteamApi& s = steam();
    std::vector<std::pair<std::string, std::string>> entries;
    const std::string text = a.string_or("text");
    if (!text.empty()) entries.emplace_back("status", text);
    if (const Json* data = a.find("data"); data && data->is_object())
        for (const auto& m : data->members())
            if (m.second.is_string() && !m.second.str().empty()) entries.emplace_back(m.first, m.second.str());
    // Steam's limits (isteamfriends.h): 30 keys, keys of 64 bytes, values of 256. Check them all before changing anything.
    if (entries.size() > 30) {
        reject(r, "failed",
               "Steam rich presence holds 30 keys at most, but " + std::to_string(entries.size()) + " were given",
               "Send fewer keys in platform.presence.set(text, data).");
        return;
    }
    for (const auto& e : entries)
        if (e.first.size() > 64 || e.second.size() > 256) {
            reject(r, "failed",
                   "The rich presence key " + quoted(e.first) +
                       " is too long for Steam: keys hold 64 bytes, values 256",
                   "Shorten it. Use steam_display with a localization token (\"#Status_InMatch\") for text that is "
                   "long or translated.");
            return;
        }
    s.SteamAPI_ISteamFriends_ClearRichPresence(s.friends);  // set() replaces what was shown
    for (const auto& e : entries)
        if (!s.SteamAPI_ISteamFriends_SetRichPresence(s.friends, e.first.c_str(), e.second.c_str())) {
            reject(r, "failed", "Steam refused the rich presence key " + quoted(e.first),
                   "Rich presence holds 30 keys of 64 bytes with values of 256 bytes; \"status\", \"connect\" and "
                   "\"steam_display\" have a "
                   "meaning for Steam (docs/PLATFORM.md, \"Steam\").");
            return;
        }
    std::set<std::string> keys;
    for (const auto& e : entries) keys.insert(e.first);
    lobby_presence_replaced(keys);  // a lobby's way in stays, unless the game gave its own
    resolve(r, Json::object());
}

// ---------------------------------------------------------------------------------------------- microtransactions --
// The overlay's order dialog and the session ticket the game's validator checks. Steam tells the game only the order id of
// an approved order, so the game announces the order (the item it buys) before the player sees the dialog.

std::string hex_of(const std::uint8_t* data, std::size_t n) {
    static const char digits[] = "0123456789abcdef";
    std::string out;
    out.reserve(n * 2);
    for (std::size_t i = 0; i < n; ++i) {
        out.push_back(digits[data[i] >> 4]);
        out.push_back(digits[data[i] & 15]);
    }
    return out;
}

// How long a ticket request waits for Steam, and how long a ticket handed to the game stays valid (the game sends it to
// its validator within seconds, and the script side reuses one for 60 s, so the lifetime is longer).
// FA_STEAM_TICKET_WAIT_MS and FA_STEAM_TICKET_LIVE_MS replace them: the tests shorten them, nothing else sets them.
std::chrono::milliseconds ticket_limit(const char* variable, long long fallbackMs) {
#ifdef _WIN32
    // The plugin is a DLL with its own C runtime, whose environment is a copy taken when it loaded: ask the system, so a
    // value set after the load (the tests do) is seen.
    char buffer[64];
    const DWORD length = GetEnvironmentVariableA(variable, buffer, sizeof buffer);
    const char* text = length > 0 && length < sizeof buffer ? buffer : nullptr;
#else
    const char* text = std::getenv(variable);
#endif
    if (text) {
        char* end = nullptr;
        const long long ms = std::strtoll(text, &end, 10);
        if (end != text && *end == '\0' && ms > 0 && ms < 3600000) return std::chrono::milliseconds(ms);
    }
    return std::chrono::milliseconds(fallbackMs);
}

constexpr std::size_t kMaxLiveTickets = 64;  // tickets handed to the game and still valid; the oldest ends past this

void cancel_ticket(u32 ticket) {
    SteamApi& s = steam();
    if (ticket != 0 && s.SteamAPI_ISteamUser_CancelAuthTicket) s.SteamAPI_ISteamUser_CancelAuthTicket(s.user, ticket);
}

u32 begin_web_api_ticket(FaRequest* r, const std::string& identity, const Json* local) {
    SteamApi& s = steam();
    const u32 ticket = s.SteamAPI_ISteamUser_GetAuthTicketForWebApi(s.user, identity.c_str());
    if (ticket == 0) return 0;  // k_HAuthTicketInvalid
    Backend::PendingTicket pending;
    pending.request = r;
    pending.since = std::chrono::steady_clock::now();
    if (local) {
        pending.ownership = true;
        pending.local = *local;
    }
    backend().tickets[ticket] = pending;  // GetTicketForWebApiResponse_t resolves it
    return ticket;
}

// integrity.token {challenge}: a Steam session ticket for the game's server (GetAuthTicketForWebApi, with the challenge as
// the identity the server names when it verifies the ticket). The token is the ticket as hex.
void integrity_token(FaRequest* r, const Json& a) {
    SteamApi& s = steam();
    const std::string challenge = a.string_or("challenge");
    if (!s.SteamAPI_ISteamUser_GetAuthTicketForWebApi) {
        reject(r, "unavailable", "This Steam library cannot give a session ticket for a web API",
               "GetAuthTicketForWebApi needs the Steamworks redistributable of SDK 1.57 or newer.");
        return;
    }
    if (begin_web_api_ticket(r, challenge, nullptr) == 0) {
        if (!s.SteamAPI_ISteamUser_BLoggedOn(s.user))
            reject(r, "notSignedIn", "Steam gave no session ticket: the player is not signed in to Steam",
                   "Check platform.player.signedIn, and offer a retry when Steam is online.");
        else
            reject(r, "failed", "Steam refused to start a session ticket",
                   "Steam is not ready (the player may be offline). Try again in a moment.");
    }
}

}  // namespace

void web_api_ticket_ready(const GetTicketForWebApiResponse& t) {
    Backend& b = backend();
    auto it = b.tickets.find(t.authTicket);
    if (it == b.tickets.end()) return;  // a ticket nobody here asked for
    const Backend::PendingTicket pending = it->second;
    FaRequest* request = pending.request;
    b.tickets.erase(it);
    const int length = std::clamp<int>(t.ticketLength, 0, kMaxWebApiTicket);
    if (t.result != kResultOk || length == 0) {
        cancel_ticket(t.authTicket);
        if (pending.ownership) {  // the licence is still the answer, without a proof
            warn_once(
                "ownershipproof",
                "Steam could not give a session ticket (EResult " + std::to_string(t.result) +
                    "), so the ownership answer has no proof for the validator; it is the Steam client's own answer, "
                    "not verified");
            resolve(request, pending.local);
            return;
        }
        reject(request, t.result == kResultNoConnection || t.result == kResultTimeout ? "network" : "failed",
               "Steam could not give a session ticket (EResult " + std::to_string(t.result) + ")",
               "Check that Steam is online and offer the player a retry.");
        return;
    }
    // The game gets this ticket. Tickets given before stay valid: another caller may still be about to send one. Only
    // kMaxLiveTickets of them, though: past that the oldest ends (a game that asks for tickets in a loop never holds
    // more than that many sessions open in Steam).
    while (b.liveTickets.size() >= kMaxLiveTickets) {
        auto oldest = b.liveTickets.begin();  // the lowest handle wins a tie of times
        for (auto candidate = b.liveTickets.begin(); candidate != b.liveTickets.end(); ++candidate)
            if (candidate->second < oldest->second) oldest = candidate;
        cancel_ticket(oldest->first);
        b.liveTickets.erase(oldest);
    }
    b.liveTickets[t.authTicket] = std::chrono::steady_clock::now();
    const std::string token = hex_of(t.ticket, static_cast<std::size_t>(length));
    if (pending.ownership) {
        Json answer = pending.local;
        answer.set("proof", Json::object().set("kind", "steamTicket").set("token", token));
        resolve(request, answer);
        return;
    }
    resolve(request, Json::object().set("token", token));
}

void expire_tickets() {
    Backend& b = backend();
    if (b.tickets.empty() && b.liveTickets.empty()) return;
    const auto now = std::chrono::steady_clock::now();
    const auto wait = ticket_limit("FA_STEAM_TICKET_WAIT_MS", 30000);
    // An ownership.get waits less: its answer is the engine's, whose own watchdog is 30 s, and it can do without the proof.
    const auto ownershipWait = ticket_limit("FA_STEAM_OWNERSHIP_WAIT_MS", 20000);
    for (auto it = b.tickets.begin(); it != b.tickets.end();) {
        if (now - it->second.since < (it->second.ownership ? ownershipWait : wait)) {
            ++it;
            continue;
        }
        FaRequest* request = it->second.request;
        const u32 ticket = it->first;
        const Backend::PendingTicket pending = it->second;
        it = b.tickets.erase(it);
        cancel_ticket(ticket);
        if (pending.ownership) {
            warn_once("ownershipproof",
                      "Steam did not give a session ticket in time, so the ownership answer has no proof for the "
                      "validator; it is the Steam client's own answer, not verified");
            resolve(request, pending.local);
            continue;
        }
        reject(request, "network", "Steam did not answer the session ticket request in time",
               "Check that Steam is online and offer the player a retry.");
    }
    const auto live = ticket_limit("FA_STEAM_TICKET_LIVE_MS", 300000);
    for (auto it = b.liveTickets.begin(); it != b.liveTickets.end();) {
        if (now - it->second < live) {
            ++it;
            continue;
        }
        cancel_ticket(it->first);
        it = b.liveTickets.erase(it);
    }
}

// Every ticket this plugin holds, cancelled once (the process is ending: on_exit in plugin.cpp, not on Windows, where
// Steam releases them when the process ends).
void cancel_all_tickets() {
    Backend& b = backend();
    for (const auto& entry : b.tickets) cancel_ticket(entry.first);
    for (const auto& entry : b.liveTickets) cancel_ticket(entry.first);
    b.tickets.clear();
    b.liveTickets.clear();
}

// plugins.steam.expectOrder(orderId, itemId): the game announces an order the validator started (its steamInit answer has
// both), so the approval Steam reports in the overlay becomes the purchase of that item.
void expect_order(FaCall* call, const char* argsJson, void*) {
    const Backend& b = backend();
    Json args;
    std::string error;
    if (!Json::parse(argsJson ? argsJson : "[]", args, error) || !args.is_array() || args.items().size() != 2) {
        b.api->fail(
            call, "expectOrder takes two arguments: (orderId, itemId)",
            "Call plugins.steam.expectOrder(init.orderId, init.itemId) with the answer of POST /v1/steam/init.");
        return;
    }
    auto text_of = [](const Json& v) {
        if (v.is_string()) return v.str();
        if (v.is_number() && v.num() >= 0 && v.num() < 9e15) return std::to_string(static_cast<long long>(v.num()));
        return std::string();
    };
    const std::string order = text_of(args.items()[0]), item = text_of(args.items()[1]);
    u64 id = 0;
    bool digits = !order.empty() && order.size() <= 19;
    for (char c : order) {
        if (c < '0' || c > '9')
            digits = false;
        else if (digits)
            id = id * 10 + static_cast<u64>(c - '0');
    }
    if (!digits || id == 0 || item.empty()) {
        const std::string message = "expectOrder needs an order id (digits, as a string) and the item id, got " +
                                    quoted(order) + " and " + quoted(item);
        b.api->fail(call, message.c_str(),
                    "Pass the orderId and itemId of the validator's steamInit answer unchanged.");
        return;
    }
    if (backend().orders.size() >= 64)
        backend().orders.erase(backend().orders.begin());  // a game announces a few at a time
    backend().orders[id] = item;
    b.api->reply(call, "null");
}

void micro_txn_authorized(const MicroTxnAuthorizationResponse& r) {
    Backend& b = backend();
    if (r.appId != b.appId) return;  // an order of another app
    const u64 orderId =
        r.orderId;  // a copy: Steam's callback structs are packed, a reference to the field is misaligned
    auto it = b.orders.find(orderId);
    const std::string order = std::to_string(orderId);
    if (it == b.orders.end()) {
        warn_once("order" + order, "Steam reported the order " + order +
                                       " but the game did not announce it with "
                                       "plugins.steam.expectOrder(orderId, itemId): ignored");
        return;
    }
    const std::string item = it->second;
    b.orders.erase(it);
    if (r.authorized == 0) {
        emit("purchase", Json::object()
                             .set("status", "failed")
                             .set("productId", item)
                             .set("transactionId", order)
                             .set("code", "cancelled")
                             .set("message", "The player declined the Steam order " + order));
        return;
    }
    // The engine turns the item id (the product's ids.steam) into the catalog's id and sends the order id to the validator,
    // which asks Steam about it and finalises it.
    emit("purchase", Json::object()
                         .set("status", "purchased")
                         .set("productId", item)
                         .set("transactionId", order)
                         .set("receipt", order));
}

const std::map<std::string, Handler>& store_methods() {
    static const std::map<std::string, Handler> methods = {
        {"purchases.products", purchases_products},
        {"purchases.buy", purchases_buy},
        {"purchases.restore", purchases_restore},
        {"purchases.finish", purchases_finish},
        {"ownership.get", ownership_get},
        {"integrity.token", integrity_token},
        {"overlay.open", overlay_open},
        {"presence.set", presence_set},
    };
    return methods;
}

}  // namespace steam_plugin
