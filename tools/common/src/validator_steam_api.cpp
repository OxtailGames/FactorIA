// The Steam Web API calls of the validator's Steam support: the request plumbing and AuthenticateUserTicket.
#include "validator_steam_api.h"

#include <cctype>
#include <chrono>
#include <future>
#include <memory>
#include <mutex>

#include "fa/core/log.h"

namespace fa {

namespace {

constexpr double kRequestTimeoutSec = 10.0;
constexpr std::size_t kMaxAnswerBytes = 256 * 1024;
constexpr std::size_t kMaxTicketChars = 8192;  // a web api ticket is about 2 KB of hex

std::mutex& hooks_mutex() {
    static std::mutex m;
    return m;
}
SteamHooks& hooks_storage() {
    static SteamHooks h;
    return h;
}

std::string url_encode(const std::string& text) {
    static const char* hex = "0123456789ABCDEF";
    std::string out;
    for (const char ch : text) {
        const unsigned char u = static_cast<unsigned char>(ch);
        if (std::isalnum(u) || ch == '-' || ch == '_' || ch == '.' || ch == '~') {
            out += ch;
        } else {
            out += '%';
            out += hex[u >> 4];
            out += hex[u & 15];
        }
    }
    return out;
}

std::string form_of(const SteamParams& params) {
    std::string out;
    for (const auto& p : params) {
        if (!out.empty()) out += '&';
        out += url_encode(p.first) + "=" + url_encode(p.second);
    }
    return out;
}

bool is_hex(const std::string& text) {
    for (const char ch : text)
        if (!std::isxdigit(static_cast<unsigned char>(ch))) return false;
    return true;
}

CheckRefusal refusal_of(std::string code, std::string message, std::string hint, int status, bool retryable = false) {
    CheckRefusal r;
    r.code = std::move(code);
    r.message = std::move(message);
    r.hint = std::move(hint);
    r.httpStatus = status;
    r.retryable = retryable;
    return r;
}

}  // namespace

SteamHooks steam_hooks() {
    std::lock_guard<std::mutex> lock(hooks_mutex());
    return hooks_storage();
}

void set_steam_hooks(SteamHooks hooks) {
    std::lock_guard<std::mutex> lock(hooks_mutex());
    hooks_storage() = std::move(hooks);
}

CheckRefusal steam_unavailable(const std::string& detail) {
    FA_WARN("validator", "Steam checker: {}", detail);
    return refusal_of("store_unavailable", "Steam cannot be asked right now.",
                      "The game keeps the purchase and asks again later; nothing was granted.", 503, true);
}

CheckRefusal steam_ownership_unavailable(const std::string& detail) {
    FA_WARN("validator", "Steam checker: {}", detail);
    return refusal_of(
        "store_unavailable", "Steam cannot be asked right now.",
        "No ownership was decided: platform.ownership() can be asked again later, and until then the game keeps the "
        "device's own answer.",
        503, true);
}

bool SteamReply::has_error() const {
    if (!json.is_object()) return false;
    if (const auto it = json.find("error"); it != json.end() && it->is_object()) return true;
    const auto result = json.find("result");
    return result != json.end() && result->is_string() && result->get<std::string>() != "OK";
}

int SteamReply::error_code() const {
    if (!json.is_object()) return 0;
    const auto it = json.find("error");
    if (it == json.end() || !it->is_object()) return 0;
    const auto code = it->find("errorcode");
    return code != it->end() && code->is_number_integer() ? static_cast<int>(code->get<long long>() % 100000) : 0;
}

std::string SteamReply::error_desc() const {
    if (!json.is_object()) return {};
    const auto it = json.find("error");
    if (it == json.end() || !it->is_object()) return {};
    const auto desc = it->find("errordesc");
    if (desc == it->end() || !desc->is_string()) return {};
    std::string text = desc->get<std::string>();
    if (text.size() > 200) text.resize(200);
    for (char& ch : text)
        if (static_cast<unsigned char>(ch) < 0x20) ch = ' ';
    return text;
}

SteamReply SteamApi::send(HttpRequest request) const {
    request.timeoutSec = kRequestTimeoutSec;
    request.maxResponseBytes = kMaxAnswerBytes;
    HttpResponse http;
    if (hooks.transport) {
        http = hooks.transport(request);
    } else {
        // The platform client lives as long as the process: a request may still be finishing inside it.
        // The curl client off Windows: the system client of macOS is for the game thread only (validator_apple.cpp does the same).
#if defined(_WIN32)
        static HttpClient* client = make_system_http_client().release();
#else
        static HttpClient* client = make_curl_http_client().release();
#endif
        if (!client->available()) {
            http.error = "this machine cannot send HTTP requests: " + client->unavailable_reason();
        } else {
            auto promise = std::make_shared<std::promise<HttpResponse>>();
            std::future<HttpResponse> answer = promise->get_future();
            client->send(std::move(request), [promise](HttpResponse r) { promise->set_value(std::move(r)); });
            if (answer.wait_for(std::chrono::duration<double>(kRequestTimeoutSec + 5.0)) != std::future_status::ready) {
                http.error = "the request did not finish in time";
            } else {
                http = answer.get();
            }
        }
    }
    SteamReply reply;
    if (!http.ok) {
        reply.failure = "could not reach Steam: " + http.error;
        return reply;
    }
    reply.reachable = true;
    reply.status = http.status;
    const Json doc = parse_json_lenient(http.body);
    if (!doc.is_discarded() && doc.is_object()) {
        // Every partner call answers {"response": {...}}, but ISteamUser/CheckAppOwnership answers {"appownership": {...}}.
        auto it = doc.find("response");
        if (it == doc.end()) it = doc.find("appownership");
        if (it != doc.end() && it->is_object()) reply.json = *it;
    }
    reply.failure = "Steam answered HTTP " + std::to_string(http.status);
    return reply;
}

SteamReply SteamApi::get(const std::string& iface, const std::string& method, int version, SteamParams params) const {
    params.insert(params.begin(), {{"key", key}, {"format", "json"}});
    HttpRequest request;
    request.method = "GET";
    // The key is part of the URL Steam wants for a GET: nothing logs this URL.
    request.url = hooks.baseUrl + "/" + iface + "/" + method + "/v" + std::to_string(version) + "/?" + form_of(params);
    request.headers = {{"Accept", "application/json"}};
    return send(std::move(request));
}

SteamReply SteamApi::post(const std::string& iface, const std::string& method, int version, SteamParams params) const {
    params.insert(params.begin(), {{"key", key}, {"format", "json"}});
    HttpRequest request;
    request.method = "POST";
    request.url = hooks.baseUrl + "/" + iface + "/" + method + "/v" + std::to_string(version) + "/";
    request.headers = {{"Accept", "application/json"}, {"Content-Type", "application/x-www-form-urlencoded"}};
    request.body = form_of(params);
    return send(std::move(request));
}

SteamTicketResult SteamApi::authenticate_ticket(const std::string& ticket, const std::string& identity) const {
    SteamTicketResult out;
    if (ticket.empty() || ticket.size() > kMaxTicketChars || ticket.size() % 2 != 0 || !is_hex(ticket)) {
        out.refusal =
            refusal_of("invalid_ticket", "The Steam session ticket is missing or is not the hex text of a ticket.",
                       "Send the ticket the steam plugin's platform.integrity.token gives (ISteamUser::"
                       "GetAuthTicketForWebApi, as hex).",
                       403);
        return out;
    }
    SteamParams params = {{"appid", appId}, {"ticket", ticket}};
    if (!identity.empty()) params.emplace_back("identity", identity);
    const SteamReply reply = get("ISteamUserAuth", "AuthenticateUserTicket", 1, std::move(params));
    if (!reply.reachable) {
        out.refusal = steam_unavailable(reply.failure);
        return out;
    }
    if (reply.status >= 500 || reply.status == 429 || reply.status == 401 || reply.status == 403 ||
        !reply.json.is_object()) {
        out.refusal =
            steam_unavailable(reply.failure + " for AuthenticateUserTicket" +
                              (reply.status == 401 || reply.status == 403
                                   ? " (check the publisher key in the environment variable of validator.json)"
                                   : ""));
        return out;
    }
    // {"response": {"params": {"result": "OK", "steamid": "...", "publisherbanned": false}}} or {"response": {"error": {...}}}
    const auto params_it = reply.json.find("params");
    if (reply.has_error() || params_it == reply.json.end() || !params_it->is_object()) {
        FA_WARN("validator", "Steam checker: AuthenticateUserTicket refused a ticket (error {}: {})",
                reply.error_code(), reply.error_desc());
        out.steamReason = reply.error_desc();
        out.refusal =
            refusal_of("invalid_ticket", "Steam does not accept this session ticket.",
                       "The ticket is for one app, one identity and a few minutes: ask the steam plugin for a "
                       "fresh one (platform.integrity.token).",
                       403);
        return out;
    }
    const Json& p = *params_it;
    const auto result = p.find("result");
    const auto id = p.find("steamid");
    if (result == p.end() || !result->is_string() || result->get<std::string>() != "OK" || id == p.end() ||
        !id->is_string() || id->get<std::string>().size() < 15 || id->get<std::string>().size() > 20 ||
        id->get<std::string>().find_first_not_of("0123456789") != std::string::npos) {
        out.refusal = refusal_of("invalid_ticket", "Steam does not accept this session ticket.",
                                 "Ask the steam plugin for a fresh ticket (platform.integrity.token).", 403);
        return out;
    }
    const auto banned = p.find("publisherbanned");
    if (banned != p.end() && banned->is_boolean() && banned->get<bool>()) {
        out.refusal = refusal_of("player_banned", "This Steam account is banned from this publisher's games.",
                                 "Nothing can be bought with it.", 403);
        return out;
    }
    out.steamId = id->get<std::string>();
    return out;
}

SteamOwnershipResult SteamApi::check_app_ownership(const std::string& steamId, const std::string& app) const {
    SteamOwnershipResult out;
    const SteamReply reply = get("ISteamUser", "CheckAppOwnership", 2, {{"steamid", steamId}, {"appid", app}});
    if (!reply.reachable) {
        out.refusal = steam_ownership_unavailable(reply.failure + " for CheckAppOwnership of app " + app);
        return out;
    }
    if (reply.status == 400 || reply.status == 404)
        FA_WARN("validator",
                "Steam checker: CheckAppOwnership answered HTTP {} for app {}: that is a configuration problem, not an "
                "outage "
                "(check the app id in the \"steam\" section or in integrity.steamTicket.dlcAppIds of validator.json)",
                reply.status, app);
    if (reply.status != 200 || !reply.json.is_object() || reply.has_error()) {
        out.refusal = steam_ownership_unavailable(
            reply.failure + " for CheckAppOwnership of app " + app +
            (reply.has_error() ? " (error " + std::to_string(reply.error_code()) + ")" : "") +
            (reply.status == 401 || reply.status == 403
                 ? " (check the publisher key in the environment variable of validator.json)"
                 : ""));
        return out;
    }
    const auto flag = [&reply](const char* name, bool& into) {
        const auto it = reply.json.find(name);
        if (it == reply.json.end() || !it->is_boolean()) return false;
        into = it->get<bool>();
        return true;
    };
    SteamAppOwnership found;
    if (!flag("ownsapp", found.ownsApp)) {
        out.refusal = steam_ownership_unavailable("CheckAppOwnership answered without ownsapp for app " + app);
        return out;
    }
    flag("permanent", found.permanent);
    flag("sitelicense", found.siteLicense);
    flag("timedtrial", found.timedTrial);
    const auto owner = reply.json.find("ownersteamid");
    if (owner != reply.json.end() && owner->is_string() && owner->get<std::string>().size() >= 15 &&
        owner->get<std::string>().size() <= 20 &&
        owner->get<std::string>().find_first_not_of("0123456789") == std::string::npos)
        found.ownerSteamId = owner->get<std::string>();
    const auto stamp = reply.json.find("timestamp");
    if (stamp != reply.json.end() && stamp->is_string()) {
        found.timestamp = stamp->get<std::string>().substr(0, 40);
        for (char& ch : found.timestamp)
            if (static_cast<unsigned char>(ch) < 0x20) ch = ' ';
    }
    out.ownership = std::move(found);
    return out;
}

}  // namespace fa
