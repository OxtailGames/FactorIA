// The Steam store checker of the purchase validator (tools/common/src/validator_steam*.cpp): the Web API through a fake Steam on an
// ephemeral loopback port (InitTxn, QueryTxn, FinalizeTxn, AuthenticateUserTicket, the sandbox interface), the checker's refusals,
// the session-ticket helper, the catalog's "steam" entry, and the whole path from the game's client through the validator server.
#include <doctest.h>

#include <atomic>
#include <cctype>
#include <chrono>
#include <cstdlib>
#include <fstream>
#include <functional>
#include <future>
#include <map>
#include <memory>
#include <mutex>
#include <set>
#include <string>
#include <thread>
#include <vector>

#include "fa/platform/http.h"
#include "fa/runtime/validator_client.h"
#include "fa/runtime/wallet_gate.h"
#include "fa/services/platform.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/net.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_integrity.h"
#include "fa/tooling/validator_routes.h"
#include "fa/tooling/validator_steam.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kKey = "PUBLISHER-KEY-0123456789ABCDEF";
constexpr const char* kKeyEnv = "STEAM_PUBLISHER_KEY";
constexpr const char* kApp = "480";
constexpr const char* kPlayer = "76561198000000001";
constexpr const char* kOther = "76561198000000002";
constexpr const char* kTicket = "0a1b2c3d4e5f";
constexpr const char* kOrder = "4611686018427387904";
constexpr const char* kProducts =
    R"({"gems_100":{"type":"consumable","steam":{"itemId":"1001","amount":99,"description":"100 gems","category":"gems"}},
        "gems_500":{"type":"consumable","steam":{"itemId":"1002","amount":399,"currency":"EUR","description":"500 gems"}},
        "no_ads":{"type":"nonConsumable","steam":"1003"},
        "vip":{"type":"subscription"}})";

std::string header_of(const std::string& head, const std::string& name) {
    std::string lower = head;
    for (char& c : lower) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    const std::size_t at = lower.find("\r\n" + name + ":");
    if (at == std::string::npos) return {};
    const std::size_t from = at + name.size() + 3;
    const std::size_t end = head.find("\r\n", from);
    std::string v = head.substr(from, end - from);
    while (!v.empty() && v.front() == ' ') v.erase(v.begin());
    return v;
}

std::string url_decode(const std::string& s) {
    std::string out;
    for (std::size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '%' && i + 2 < s.size() + 0 && std::isxdigit(static_cast<unsigned char>(s[i + 1]))) {
            out += static_cast<char>(std::strtol(s.substr(i + 1, 2).c_str(), nullptr, 16));
            i += 2;
        } else {
            out += s[i];
        }
    }
    return out;
}

std::map<std::string, std::string> form_params(const std::string& text) {
    std::map<std::string, std::string> out;
    std::size_t at = 0;
    while (at <= text.size()) {
        std::size_t end = text.find('&', at);
        if (end == std::string::npos) end = text.size();
        const std::string part = text.substr(at, end - at);
        if (const std::size_t eq = part.find('='); eq != std::string::npos)
            out[url_decode(part.substr(0, eq))] = url_decode(part.substr(eq + 1));
        at = end + 1;
    }
    return out;
}

HttpResponse loopback_request(const HttpRequest& request) {
    HttpResponse out;
    const std::string prefix = "http://127.0.0.1:";
    if (request.url.rfind(prefix, 0) != 0) {
        out.error = "the test client only reaches 127.0.0.1";
        return out;
    }
    const std::size_t slash = request.url.find('/', prefix.size());
    const int port = std::atoi(request.url.substr(prefix.size(), slash - prefix.size()).c_str());
    net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(port));
    if (s == net::kNoSocket) {
        out.error = "could not connect to 127.0.0.1:" + std::to_string(port);
        return out;
    }
    net::set_io_timeouts(s, 30000, 30000);
    std::string head = request.method + " " + request.url.substr(slash) + " HTTP/1.1\r\nHost: 127.0.0.1\r\n";
    for (const auto& [k, v] : request.headers) head += k + ": " + v + "\r\n";
    head += "Content-Length: " + std::to_string(request.body.size()) + "\r\nConnection: close\r\n\r\n";
    net::send_all(s, head + request.body);
    std::string all;
    char buf[8192];
    std::ptrdiff_t n;
    while ((n = net::recv_some(s, buf, sizeof buf)) > 0) all.append(buf, static_cast<std::size_t>(n));
    net::close_socket(s);
    const std::size_t split = all.find("\r\n\r\n");
    if (split == std::string::npos) {
        out.error = "no answer";
        return out;
    }
    out.ok = true;
    out.status = std::atoi(all.c_str() + 9);
    out.body = all.substr(split + 4);
    return out;
}

// A fake Steam Web API on a loopback port: the partner interfaces with the state of an order.
class FakeSteam {
public:
    struct Order {
        std::string steamId = kPlayer;
        std::string status = "Init";
        std::string itemId = "1001";
        long long qty = 1, amount = 99;
        int itemCount = 1;
        std::string currency = "USD";
    };
    struct Seen {
        std::string method, path, key;
        std::map<std::string, std::string> params;
    };
    struct Ticket {
        std::string steamId = kPlayer, identity;
        bool publisherBanned = false;
    };
    // What CheckAppOwnership says about one account and one app (keyed "<steamid>:<appid>"; no entry: the account does not own it).
    struct License {
        bool permanent = true, siteLicense = false, timedTrial = false;
        std::string owner;  // the lender's SteamID64 under Family Sharing; "" = the account itself
    };

    FakeSteam() {
        auto l = net::listen_tcp(false);
        REQUIRE_MESSAGE(l.ok(), (l.ok() ? std::string() : l.error().message));
        listener_ = *l;
        acceptor_ = std::thread([this] {
            for (;;) {
                net::Socket s = net::accept_connection(listener_.socket);
                if (s == net::kNoSocket) return;
                if (stopping_) {
                    net::close_socket(s);
                    return;
                }
                std::lock_guard<std::mutex> lock(threadsMutex_);
                threads_.emplace_back([this, s] { serve(s); });
            }
        });
    }
    ~FakeSteam() {
        stopping_ = true;
        net::shutdown_socket(listener_.socket);
        const net::Socket wake = net::connect_loopback(listener_.port);
        if (wake != net::kNoSocket) net::close_socket(wake);
        acceptor_.join();
        net::close_socket(listener_.socket);
        for (auto& t : threads_) t.join();
    }
    std::string base() const { return "http://127.0.0.1:" + std::to_string(listener_.port); }

    std::vector<Seen> requests() {
        std::lock_guard<std::mutex> lock(mutex);
        return seen;
    }
    int count(const std::string& method) {
        std::lock_guard<std::mutex> lock(mutex);
        int n = 0;
        for (const Seen& s : seen) n += s.path.find("/" + method + "/") != std::string::npos ? 1 : 0;
        return n;
    }
    Order order(const std::string& id) {
        std::lock_guard<std::mutex> lock(mutex);
        return orders[id];
    }
    void set_order(const std::string& id, Order o) {
        std::lock_guard<std::mutex> lock(mutex);
        orders[id] = std::move(o);
    }
    void set_status(const std::string& id, const std::string& status) {
        std::lock_guard<std::mutex> lock(mutex);
        orders[id].status = status;
    }

    std::mutex mutex;
    std::map<std::string, Order> orders;
    std::map<std::string, Ticket> tickets;
    std::map<std::string, License> licenses;
    int ownershipStatus = 200;  // CheckAppOwnership alone answers this HTTP status with a body that is not the API's
    std::vector<Seen> seen;
    bool sandbox = false;        // which interface exists: ISteamMicroTxn or ISteamMicroTxnSandbox
    bool finalizeFails = false;  // FinalizeTxn answers a Steam error and leaves the order as it is
    bool finalizeConverts =
        false;  // FinalizeTxn succeeds and the order then reports the player's wallet currency and amount
    bool finalizeRaces = false;  // FinalizeTxn answers a Steam error, but another request finalised the order meanwhile
    int httpStatus = 200;        // every answer is this HTTP status with a body that is not the API's (Steam down: 503)
    std::string queryError;      // QueryTxn answers this Steam error text instead of the order
    int queryErrorCode =
        8;  // ... with this Steam error code (8 is the one Steam's documentation shows for an unknown order)
    std::string initError;  // InitTxn answers this Steam error text

private:
    void serve(net::Socket s) {
        net::set_io_timeouts(s, 10000, 10000);
        std::string all;
        char buf[8192];
        std::size_t split = std::string::npos, want = 0;
        for (;;) {
            if (split == std::string::npos) {
                split = all.find("\r\n\r\n");
                if (split != std::string::npos)
                    want = split + 4 +
                           std::strtoul(header_of(all.substr(0, split + 2), "content-length").c_str(), nullptr, 10);
            }
            if (split != std::string::npos && all.size() >= want) break;
            const std::ptrdiff_t n = net::recv_some(s, buf, sizeof buf);
            if (n <= 0) break;
            all.append(buf, static_cast<std::size_t>(n));
        }
        int status = 500;
        std::string body = "{}";
        if (split != std::string::npos) {
            const std::string line = all.substr(0, all.find("\r\n"));
            const std::size_t sp1 = line.find(' '), sp2 = line.find(' ', sp1 + 1);
            Seen req;
            req.method = line.substr(0, sp1);
            std::string target = line.substr(sp1 + 1, sp2 - sp1 - 1);
            std::string query;
            if (const std::size_t q = target.find('?'); q != std::string::npos) {
                query = target.substr(q + 1);
                target = target.substr(0, q);
            }
            req.path = target;
            req.params = form_params(query);
            for (const auto& [k, v] : form_params(all.substr(split + 4))) req.params[k] = v;
            req.key = req.params.count("key") ? req.params["key"] : std::string();
            std::tie(status, body) = handle(req);
        }
        const std::string text =
            "HTTP/1.1 " + std::to_string(status) +
            " X\r\nContent-Type: application/json\r\nContent-Length: " + std::to_string(body.size()) +
            "\r\nConnection: close\r\n\r\n" + body;
        net::send_all(s, text);
        net::linger_close(s);
        net::close_socket(s);
    }

    static std::string error_body(const std::string& desc, int code = 8) {
        return Json::object(
                   {{"response", Json::object({{"result", "Failure"},
                                               {"error", Json::object({{"errorcode", code}, {"errordesc", desc}})}})}})
            .dump();
    }

    std::pair<int, std::string> handle(const Seen& req) {
        std::lock_guard<std::mutex> lock(mutex);
        seen.push_back(req);
        if (httpStatus != 200) return {httpStatus, "<html>Service Unavailable</html>"};
        if (req.key != kKey) return {403, "<html>Forbidden</html>"};
        const std::string micro = sandbox ? "/ISteamMicroTxnSandbox/" : "/ISteamMicroTxn/";
        const std::string& path = req.path;
        auto ok = [](Json params) {
            return Json::object({{"response", Json::object({{"result", "OK"}, {"params", std::move(params)}})}}).dump();
        };
        if (path == "/ISteamUserAuth/AuthenticateUserTicket/v1/" && req.method == "GET") {
            const auto t = tickets.find(req.params.count("ticket") ? req.params.at("ticket") : std::string());
            const std::string identity = req.params.count("identity") ? req.params.at("identity") : std::string();
            if ((req.params.count("appid") ? req.params.at("appid") : std::string()) != kApp || t == tickets.end() ||
                t->second.identity != identity)
                return {200,
                        Json::object(
                            {{"response", Json::object({{"error", Json::object({{"errorcode", 3},
                                                                                {"errordesc", "Invalid ticket"}})}})}})
                            .dump()};
            return {200, ok(Json::object({{"result", "OK"},
                                          {"steamid", t->second.steamId},
                                          {"ownersteamid", t->second.steamId},
                                          {"vacbanned", false},
                                          {"publisherbanned", t->second.publisherBanned}}))};
        }
        if (path == "/ISteamUser/CheckAppOwnership/v2/" && req.method == "GET") {
            if (ownershipStatus != 200) return {ownershipStatus, "<html>Service Unavailable</html>"};
            const std::string id = req.params.count("steamid") ? req.params.at("steamid") : std::string();
            const std::string app = req.params.count("appid") ? req.params.at("appid") : std::string();
            const auto l = licenses.find(id + ":" + app);
            Json body = Json::object({{"ownsapp", l != licenses.end()}, {"result", "OK"}});
            if (l != licenses.end()) {
                body["permanent"] = l->second.permanent;
                body["sitelicense"] = l->second.siteLicense;
                body["timedtrial"] = l->second.timedTrial;
                body["ownersteamid"] = l->second.owner.empty() ? id : l->second.owner;
                body["timestamp"] = "2024-05-06T07:08:09Z";
            }
            // Steam's own shape: the object is under "appownership", not "response".
            return {200, Json::object({{"appownership", body}}).dump()};
        }
        if (path.rfind(micro, 0) != 0) return {404, "{}"};
        const std::string method = path.substr(micro.size());
        const std::string orderId = req.params.count("orderid") ? req.params.at("orderid") : std::string();
        if (method == "InitTxn/v3/" && req.method == "POST") {
            if (!initError.empty()) return {200, error_body(initError, 2)};
            Order o;
            o.steamId = req.params.count("steamid") ? req.params.at("steamid") : std::string();
            o.itemId = req.params.count("itemid[0]") ? req.params.at("itemid[0]") : std::string();
            o.qty = std::atoll(req.params.count("qty[0]") ? req.params.at("qty[0]").c_str() : "1");
            o.amount = std::atoll(req.params.count("amount[0]") ? req.params.at("amount[0]").c_str() : "0");
            if (req.params.count("currency")) o.currency = req.params.at("currency");
            orders[orderId] = o;
            return {200, ok(Json::object({{"orderid", orderId}, {"transid", "999"}}))};
        }
        if (method == "QueryTxn/v3/" && req.method == "GET") {
            if (!queryError.empty()) return {200, error_body(queryError, queryErrorCode)};
            const auto it = orders.find(orderId);
            if (it == orders.end()) return {200, error_body("Order not found")};
            const Order& o = it->second;
            Json items = Json::array();
            for (int i = 0; i < o.itemCount; ++i)
                items.push_back(Json::object({{"itemid", std::atoll(o.itemId.c_str())},
                                              {"qty", o.qty},
                                              {"amount", o.amount},
                                              {"vat", 0},
                                              {"itemstatus", o.status}}));
            return {200, ok(Json::object({{"orderid", orderId},
                                          {"transid", "999"},
                                          {"steamid", o.steamId},
                                          {"status", o.status},
                                          {"currency", o.currency},
                                          {"country", "US"},
                                          {"items", items}}))};
        }
        if (method == "FinalizeTxn/v2/" && req.method == "POST") {
            const auto it = orders.find(orderId);
            if (it == orders.end()) return {200, error_body("Order not found")};
            if (finalizeRaces) it->second.status = "Succeeded";
            if (finalizeFails || finalizeRaces) return {200, error_body("Transaction already finalized", 9)};
            if (it->second.status != "Approved") return {200, error_body("Order not approved", 9)};
            it->second.status = "Succeeded";
            if (finalizeConverts) {
                it->second.currency = "EUR";
                it->second.amount = 85;
            }
            return {200, ok(Json::object({{"orderid", orderId}, {"transid", "999"}}))};
        }
        return {404, "{}"};
    }

    net::Listener listener_;
    std::atomic<bool> stopping_{false};
    std::thread acceptor_;
    std::mutex threadsMutex_;
    std::vector<std::thread> threads_;
};

// Points the checkers made while it lives at the fake.
struct SteamWorld {
    net::SocketRuntime sockets;
    FakeSteam steam;
    std::atomic<bool> down{false};
    SteamWorld() {
        steam.tickets[kTicket] = {kPlayer, "challenge-1"};
        steam.tickets["beef"] = {kOther, ""};
        SteamHooks hooks;
        hooks.baseUrl = steam.base();
        hooks.transport = [this](const HttpRequest& r) {
            if (down) {
                HttpResponse failure;
                failure.error = "could not connect to partner.steam-api.com";
                return failure;
            }
            return loopback_request(r);
        };
        set_steam_hooks(std::move(hooks));
    }
    ~SteamWorld() { set_steam_hooks({}); }
    SteamWorld(const SteamWorld&) = delete;
    SteamWorld& operator=(const SteamWorld&) = delete;
};

StoreEnvLookup key_env(const std::string& value = kKey) {
    return [value](const std::string& name) -> std::string { return name == kKeyEnv ? value : std::string(); };
}

Json section(const std::map<std::string, Json>& replace = {}, const std::vector<std::string>& drop = {}) {
    Json j = Json::object({{"appId", kApp}, {"publisherKeyEnv", kKeyEnv}});
    for (const auto& [k, v] : replace) j[k] = v;
    for (const std::string& d : drop) j.erase(d);
    return j;
}

// validator.json text with a steam section and a catalog.
std::string config_text(const Json& steam = section(), const std::string& products = kProducts,
                        const std::string& integrity = "") {
    return Json::object({{"steam", steam}}).dump().substr(0, 0) + "{\"steam\":" + steam.dump() +
           ",\"products\":" + products + (integrity.empty() ? "" : ",\"integrity\":" + integrity) + "}";
}

struct Rig {
    ValidatorCheckers checkers;
    ValidatorServerSettings settings;
    std::string error;
    explicit Rig(const std::string& text = config_text(), const StoreEnvLookup& env = key_env()) {
        register_steam_checker(checkers);
        register_apple_checker(checkers);  // so a catalog may name "apple" too
        register_steam_ticket_judge(checkers.judges());
        checkers.set_environment(env);
        auto r = parse_validator_config(text, "validator.json", checkers, &settings);
        if (!r.ok()) error = r.error().message + " | " + r.error().hint;
    }
    const StoreChecker* steam() const { return checkers.find("steam"); }
    CheckContext context(const std::string& productId, const std::string& order = kOrder,
                         const std::string& ticket = kTicket, const std::string& identity = "challenge-1") const {
        CheckContext c;
        c.gameId = "game";
        c.productId = productId;
        c.product = settings.catalog.find(productId);
        c.storeProductId = c.product ? c.product->store_id("steam", productId) : productId;
        c.productType = c.product ? purchase_kind_name(c.product->type) : "";
        c.transactionId = order;
        c.receipt = order;
        c.integrityToken = ticket;
        c.integrityChallenge = identity;
        return c;
    }
    CheckOutcome check(const CheckContext& c) const {
        REQUIRE_MESSAGE(steam() != nullptr, error);
        return steam()->check(c);
    }
};

std::string refusal_text(const CheckOutcome& o) {
    return o.refusal.code + ": " + o.refusal.message + " | " + o.refusal.hint;
}

}  // namespace

TEST_CASE("steam config: every mistake names the pointer, what is wrong and how to fix it") {
    struct Case {
        Json section;
        const char* expect;
    };
    const std::vector<Case> cases = {
        {section({{"appid", "480"}}), "/steam/appid"},
        {section({{"appId", "abc"}}), "/steam/appId: must be the game's Steam app id"},
        {section({}, {"appId"}), "/steam/appId: missing"},
        {section({}, {"publisherKeyEnv"}), "/steam/publisherKeyEnv: missing"},
        {section({{"publisherKeyEnv", "not a name!"}}), "NAME of an environment variable"},
        {section({{"sandbox", "yes"}}), "/steam/sandbox: must be true or false"},
        {section({{"enabled", 1}}), "/steam/enabled: must be true or false"},
        {section({{"currency", "usd"}}), "/steam/currency: must be an ISO 4217 code"},
        {section({{"language", ""}}), "/steam/language"},
    };
    for (const Case& c : cases) {
        const Rig rig(config_text(c.section));
        INFO(c.section.dump());
        REQUIRE_FALSE(rig.error.empty());
        CHECK(rig.error.find(c.expect) != std::string::npos);
        CHECK(rig.error.find(" | ") != std::string::npos);
    }
    // The key itself is never read from validator.json: the variable must exist, and its value never appears in an error.
    const Rig unset(config_text(), key_env(""));
    CHECK(unset.error.find("STEAM_PUBLISHER_KEY is not set") != std::string::npos);
    CHECK(unset.error.find(kKey) == std::string::npos);
    // A switched-off section needs no key.
    const Rig off(config_text(section({{"enabled", false}})), key_env(""));
    CHECK(off.error.empty());
    REQUIRE(off.steam() != nullptr);
    CHECK_FALSE(off.steam()->enabled());
    // The app id may be a number.
    CHECK(Rig(config_text(section({{"appId", 480}}))).error.empty());
    const Rig good;
    REQUIRE(good.error.empty());
    CHECK(good.steam()->describe().find("app 480") != std::string::npos);
    CHECK(good.steam()->describe().find(kKey) == std::string::npos);
}

TEST_CASE("steam catalog: the string and object forms, one store id per product, JSON pointers escaped") {
    const Rig rig;
    REQUIRE_MESSAGE(rig.error.empty(), rig.error);
    const ValidatorProduct* gems = rig.settings.catalog.find("gems_100");
    REQUIRE(gems != nullptr);
    CHECK(gems->store_id("steam", "gems_100") == "1001");
    REQUIRE(gems->steam.has_value());
    CHECK(gems->steam->amount == 99);
    CHECK(gems->steam->description == "100 gems");
    CHECK(gems->steam->category == "gems");
    CHECK(gems->steam->currency.empty());
    CHECK(rig.settings.catalog.find("gems_500")->steam->currency == "EUR");
    const ValidatorProduct* ads = rig.settings.catalog.find("no_ads");
    CHECK(ads->store_id("steam", "no_ads") == "1003");
    CHECK_FALSE(ads->steam.has_value());  // the string form has no price: the checker works, an order cannot be started
    // The object form without itemId uses the game's id, which must then be a number.
    CHECK(Rig(config_text(section(), R"({"2001":{"type":"consumable","steam":{"amount":5,"description":"x"}}})"))
              .error.empty());
    const Rig word(config_text(section(), R"({"gems":{"type":"consumable","steam":{"amount":5,"description":"x"}}})"));
    CHECK(word.error.find("/products/gems/steam: the Steam item id \"gems\" is not a whole number") !=
          std::string::npos);

    struct Case {
        const char* products;
        const char* expect;
    };
    const std::vector<Case> cases = {
        {R"({"a":{"type":"consumable","steam":"10"},"b":{"type":"consumable","steam":"10"}})",
         "/products/a/steam and /products/b/steam: two products are sold under the steam id \"10\""},
        // A default equal to another product's explicit id counts.
        {R"({"7":{"type":"consumable"},"b":{"type":"consumable","steam":"7"}})", "/products/7 and /products/b/steam"},
        {R"({"a":{"type":"consumable","apple":"x"},"b":{"type":"consumable","apple":"x"}})",
         "/products/a/apple and /products/b/apple: two products are sold under the apple id \"x\""},
        {R"({"a":{"type":"subscription","steam":"10"}})", "not subscriptions"},
        {R"({"a":{"type":"consumable","steam":{"amount":0,"itemId":"1","description":"d"}}})",
         "/products/a/steam/amount"},
        {R"({"a":{"type":"consumable","steam":{"amount":5,"itemId":"1"}}})", "/products/a/steam/description: missing"},
        {R"({"a":{"type":"consumable","steam":{"description":"d","itemId":"1"}}})",
         "/products/a/steam/amount: missing"},
        {R"({"a":{"type":"consumable","steam":{"amount":5,"itemId":"1","description":"d","price":1}}})",
         "/products/a/steam/price: unknown key"},
        {R"({"a":{"type":"consumable","steam":{"amount":5,"itemId":"1","description":"d","currency":"dollars"}}})",
         "/products/a/steam/currency"},
        {R"({"a":{"type":"consumable","steam":7}})", "must be a string (the item id) or an object"},
        {R"({"a":{"type":"consumable","steam":"99999999999"}})", "is not a whole number"},
        // RFC 6901: "/" is ~1 and "~" is ~0 in a pointer.
        {R"({"a/b":{"type":"consumable","steam":"1"},"c~d":{"type":"consumable","steam":"1"}})",
         "/products/a~1b/steam and /products/c~0d/steam"},
        {R"({"a/b":{"type":"nope"}})", "/products/a~1b/type"},
    };
    for (const Case& c : cases) {
        const Rig bad(config_text(section(), c.products));
        INFO(c.products << " -> " << bad.error);
        REQUIRE_FALSE(bad.error.empty());
        CHECK(bad.error.find(c.expect) != std::string::npos);
    }
    // An unknown section suggests the other sections too, and an empty catalog logs "none".
    ValidatorCheckers checkers;
    register_steam_checker(checkers);
    checkers.set_environment(key_env());
    auto r = parse_validator_config(R"({"product":{}})", "validator.json", checkers);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().hint.find("products") != std::string::npos);
    CHECK(ValidatorCatalog().ids() == "none");
}

TEST_CASE("steam ticket helper: Steam says who the player is, the request never does") {
    SteamWorld world;
    const Rig rig;
    REQUIRE(rig.error.empty());
    const SteamTicketResult good = steam_resolve_ticket(rig.checkers, kTicket, "challenge-1");
    REQUIRE(good.ok());
    CHECK(good.steamId == kPlayer);
    const auto seen = world.steam.requests();
    REQUIRE(seen.size() == 1);
    CHECK(seen[0].method == "GET");
    CHECK(seen[0].params.at("appid") == kApp);
    CHECK(seen[0].params.at("identity") == "challenge-1");
    CHECK(seen[0].key == kKey);

    CHECK(steam_resolve_ticket(rig.checkers, "beef", "").steamId == kOther);  // no identity asked, none given
    struct Case {
        const char* ticket;
        const char* identity;
    };
    for (const Case& c :
         std::vector<Case>{{"", ""}, {"not hex!", ""}, {"abc", ""}, {"cafe", ""}, {kTicket, "another identity"}}) {
        const SteamTicketResult r = steam_resolve_ticket(rig.checkers, c.ticket, c.identity);
        INFO(c.ticket << " / " << c.identity);
        CHECK_FALSE(r.ok());
        CHECK(r.refusal.code == "invalid_ticket");
        CHECK(r.refusal.httpStatus == 403);
        CHECK_FALSE(r.refusal.retryable);
        CHECK_FALSE(r.refusal.hint.empty());
    }
    world.steam.tickets["dead"] = {kPlayer, "", true};
    CHECK(steam_resolve_ticket(rig.checkers, "dead", "").refusal.code == "player_banned");

    // Steam down, a 503 or a wrong key: a retryable refusal that says nothing of the key or the address.
    world.down = true;
    SteamTicketResult down = steam_resolve_ticket(rig.checkers, kTicket, "challenge-1");
    CHECK(down.refusal.code == "store_unavailable");
    CHECK(down.refusal.retryable);
    CHECK(down.refusal.httpStatus == 503);
    world.down = false;
    world.steam.httpStatus = 503;
    CHECK(steam_resolve_ticket(rig.checkers, kTicket, "challenge-1").refusal.retryable);
    world.steam.httpStatus = 200;
    const Rig wrongKey(config_text(), key_env("another-key"));
    const SteamTicketResult denied = steam_resolve_ticket(wrongKey.checkers, kTicket, "challenge-1");
    CHECK(denied.refusal.code == "store_unavailable");
    CHECK(denied.refusal.message.find("another-key") == std::string::npos);
    CHECK(denied.refusal.hint.find("another-key") == std::string::npos);

    // No section, or a switched-off one.
    ValidatorCheckers none;
    register_steam_checker(none);
    CHECK(steam_resolve_ticket(none, kTicket, "").refusal.code == "store_not_configured");
    const Rig off(config_text(section({{"enabled", false}})), key_env(""));
    CHECK(steam_resolve_ticket(off.checkers, kTicket, "").refusal.code == "store_disabled");
}

TEST_CASE("steam checker: an approved order is finalised and granted, a finished one is granted again without a second "
          "finalise") {
    SteamWorld world;
    const Rig rig;
    REQUIRE(rig.error.empty());
    world.steam.set_order(kOrder, {kPlayer, "Approved", "1001", 1, 99});

    const CheckOutcome first = rig.check(rig.context("gems_100", kOrder, kTicket, "challenge-1"));
    REQUIRE_MESSAGE(first.ok(), refusal_text(first));
    CHECK(first.purchase->store == "steam");
    CHECK(first.purchase->productId == "1001");
    CHECK(first.purchase->transactionId == kOrder);
    CHECK(first.purchase->kind == PurchaseKind::Consumable);
    CHECK(first.purchase->quantity == 1);
    CHECK(first.purchase->environment == "production");
    CHECK(first.purchase->playerId == kPlayer);  // from Steam's order
    CHECK(world.steam.count("FinalizeTxn") == 1);
    CHECK(world.steam.order(kOrder).status == "Succeeded");
    // Steam is asked with the app, the order and the key (as Steam wants it), on the production interface.
    bool queried = false;
    for (const auto& s : world.steam.requests()) {
        CHECK(s.key == kKey);
        if (s.path == "/ISteamMicroTxn/QueryTxn/v3/") {
            queried = true;
            CHECK(s.params.at("appid") == kApp);
            CHECK(s.params.at("orderid") == kOrder);
        }
        if (s.path == "/ISteamMicroTxn/FinalizeTxn/v2/") {
            CHECK(s.method == "POST");
            CHECK(s.params.at("orderid") == kOrder);
        }
    }
    CHECK(queried);

    // A retry of the same order: Steam says Succeeded, nothing is finalised again.
    const CheckOutcome again = rig.check(rig.context("gems_100", kOrder));
    REQUIRE_MESSAGE(again.ok(), refusal_text(again));
    CHECK(world.steam.count("FinalizeTxn") == 1);

    // The non-consumable keeps its type; the quantity is the order's, clamped.
    world.steam.set_order("55", {kPlayer, "Succeeded", "1003", 3, 1000});
    const CheckOutcome ads = rig.check(rig.context("no_ads", "55"));
    REQUIRE_MESSAGE(ads.ok(), refusal_text(ads));
    CHECK(ads.purchase->kind == PurchaseKind::NonConsumable);
    CHECK(ads.purchase->quantity == 3);  // qty 3: the price of a line of several is not compared
    world.steam.set_order("56", {kPlayer, "Succeeded", "1001", 9999999, 99});
    CHECK(rig.check(rig.context("gems_100", "56")).purchase->quantity == 100000);

    // Two requests finalise at once: ours fails because the other one won, the order is read again and granted.
    world.steam.set_order("57", {kPlayer, "Approved", "1001", 1, 99});
    world.steam.finalizeRaces = true;
    CHECK(rig.check(rig.context("gems_100", "57")).ok());
}

TEST_CASE("steam checker: every refusal says its code and what to do") {
    SteamWorld world;
    const Rig rig;
    REQUIRE(rig.error.empty());
    auto order = [&](const std::string& id, const std::string& status, const std::string& item = "1001",
                     long long amount = 99) { world.steam.set_order(id, {kPlayer, status, item, 1, amount}); };

    order("1", "Init");
    CheckOutcome o = rig.check(rig.context("gems_100", "1"));
    CHECK(o.refusal.code == "purchase_pending");
    CHECK(o.refusal.retryable);
    CHECK(o.refusal.httpStatus == 409);
    CHECK(world.steam.count("FinalizeTxn") == 0);

    order("2", "Failed");
    o = rig.check(rig.context("gems_100", "2"));
    CHECK(o.refusal.code == "purchase_failed");
    CHECK_FALSE(o.refusal.retryable);
    for (const char* status : {"Refunded", "PartialRefund", "Chargeback", "RefundedSuspected", "PartialRefundSuspected",
                               "RefundedFraudulent"}) {
        order("3", status);
        o = rig.check(rig.context("gems_100", "3"));
        INFO(status);
        CHECK(o.refusal.code == "purchase_voided");
        CHECK_FALSE(o.refusal.retryable);
    }
    order("4", "SomethingNew");
    o = rig.check(rig.context("gems_100", "4"));
    CHECK(o.refusal.code == "store_unavailable");
    CHECK(o.refusal.retryable);

    const int queriesBefore = world.steam.count("QueryTxn");
    o = rig.check(rig.context("gems_100", "999999"));  // Steam does not know it
    CHECK(o.refusal.code == "transaction_not_found");
    CHECK(o.refusal.httpStatus == 404);
    for (const char* bad : {"", "abc", "12 3", "99999999999999999999", "-5", "9223372036854775808"}) {
        o = rig.check(rig.context("gems_100", bad));
        INFO(bad);
        CHECK(o.refusal.code == "invalid_order_id");
        CHECK(o.refusal.httpStatus == 400);
    }
    CHECK(world.steam.count("QueryTxn") ==
          queriesBefore + 1);  // only the unknown order reached Steam, the bad ids never did

    // The order is for another item or has a different price than the catalog says: the route's product_mismatch and our price check.
    order("5", "Succeeded", "1002");
    o = rig.check(rig.context("gems_100", "5"));
    CHECK(o.refusal.code == "product_mismatch");
    // A Succeeded order was paid already: its amount (Steam converts it to the player's wallet currency) is logged, never refused.
    order("6", "Succeeded", "1001", 1);
    o = rig.check(rig.context("gems_100", "6"));
    CHECK_MESSAGE(o.ok(), refusal_text(o));
    FakeSteam::Order two;
    two.itemCount = 2;
    two.status = "Succeeded";
    world.steam.set_order("7", two);
    CHECK(rig.check(rig.context("gems_100", "7")).refusal.code == "unsupported_order");

    // A product that is not a Steam item: no item id, a subscription, no ticket match.
    CHECK(rig.check(rig.context("vip", "1")).refusal.code == "product_not_on_steam");
    CheckContext notNumber = rig.context("gems_100", "1");
    notNumber.storeProductId = "gems";
    notNumber.productType = "consumable";
    CHECK(rig.check(notNumber).refusal.code == "product_not_on_steam");

    // The ticket must belong to the order's player.
    order("8", "Approved");
    o = rig.check(rig.context("gems_100", "8", "beef", ""));
    CHECK(o.refusal.code == "order_not_yours");
    CHECK(world.steam.count("FinalizeTxn") == 0);  // nobody was charged for a ticket of someone else
    o = rig.check(rig.context("gems_100", "8", "0000", ""));
    CHECK(o.refusal.code == "invalid_ticket");

    // Steam failing is retryable and says nothing of the key.
    world.down = true;
    o = rig.check(rig.context("gems_100", "1"));
    CHECK(o.refusal.code == "store_unavailable");
    CHECK(o.refusal.retryable);
    CHECK(o.refusal.httpStatus == 503);
    world.down = false;
    world.steam.httpStatus = 500;
    CHECK(rig.check(rig.context("gems_100", "1")).refusal.retryable);
    world.steam.httpStatus = 200;
    world.steam.queryError = "Internal error";  // an error that is not "order not found" may pass: asked again
    o = rig.check(rig.context("gems_100", "1"));
    CHECK(o.refusal.code == "store_unavailable");
    world.steam.queryError.clear();
    // "Order not found" under another error code is not taken for an unknown order: asked again (V4: the text alone is not enough).
    world.steam.queryError = "Order not found";
    world.steam.queryErrorCode = 2;
    o = rig.check(rig.context("gems_100", "1"));
    CHECK(o.refusal.code == "store_unavailable");
    CHECK(o.refusal.retryable);
    world.steam.queryErrorCode = 8;
    o = rig.check(rig.context("gems_100", "1"));
    CHECK(o.refusal.code == "transaction_not_found");
    world.steam.queryError.clear();
    const Rig wrongKey(config_text(), key_env("another-key"));
    o = wrongKey.check(wrongKey.context("gems_100", "1"));
    CHECK(o.refusal.code == "store_unavailable");
    CHECK(refusal_text(o).find("another-key") == std::string::npos);
    CHECK(refusal_text(o).find(kKey) == std::string::npos);

    // Finalising fails and the order is still only approved: nothing is granted, the game asks again.
    order("9", "Approved");
    world.steam.finalizeFails = true;
    o = rig.check(rig.context("gems_100", "9"));
    CHECK_FALSE(o.ok());
    CHECK(o.refusal.retryable);
}

TEST_CASE("steam checker: an order that is not the product's is refused before Steam charges the player") {
    SteamWorld world;
    const Rig rig;
    REQUIRE(rig.error.empty());
    // The wrong item, the wrong price, the wrong currency and two lines: every one is an Approved order that FinalizeTxn would
    // charge, and none is finalised.
    world.steam.set_order("11", {kPlayer, "Approved", "1002", 1, 99});
    CHECK(rig.check(rig.context("gems_100", "11")).refusal.code == "product_mismatch");
    world.steam.set_order("12", {kPlayer, "Approved", "1001", 1, 1});
    CHECK(rig.check(rig.context("gems_100", "12")).refusal.code == "amount_mismatch");
    FakeSteam::Order euro{kPlayer, "Approved", "1002", 1, 399};  // gems_500 is sold in EUR
    euro.currency = "USD";
    world.steam.set_order("13", euro);
    CHECK(rig.check(rig.context("gems_500", "13")).refusal.code == "amount_mismatch");
    FakeSteam::Order two;
    two.status = "Approved";
    two.itemCount = 2;
    world.steam.set_order("14", two);
    CHECK(rig.check(rig.context("gems_100", "14")).refusal.code == "unsupported_order");
    CHECK(world.steam.count("FinalizeTxn") == 0);
    for (const auto& id : {"11", "12", "13", "14"}) CHECK(world.steam.order(id).status == "Approved");
    // The right currency is granted (and finalised once). The order Steam reports after finalising may be in the player's wallet
    // currency and another amount: it was charged, so it is granted (the amount and the currency were judged before).
    world.steam.finalizeConverts = true;
    world.steam.set_order("16", {kPlayer, "Approved", "1001", 1, 99});
    const CheckOutcome converted = rig.check(rig.context("gems_100", "16"));
    REQUIRE_MESSAGE(converted.ok(), refusal_text(converted));
    CHECK(world.steam.order("16").currency == "EUR");
    world.steam.finalizeConverts = false;
    CHECK(world.steam.count("FinalizeTxn") == 1);
    // A retry of a finished order that Steam reports in another currency is granted too.
    FakeSteam::Order done{kPlayer, "Succeeded", "1001", 1, 85};
    done.currency = "EUR";
    world.steam.set_order("17", done);
    const CheckOutcome retry = rig.check(rig.context("gems_100", "17"));
    CHECK_MESSAGE(retry.ok(), refusal_text(retry));
    // The right currency is granted (and finalised once more).
    euro.currency = "EUR";
    world.steam.set_order("15", euro);
    const CheckOutcome ok = rig.check(rig.context("gems_500", "15"));
    REQUIRE_MESSAGE(ok.ok(), refusal_text(ok));
    CHECK(world.steam.count("FinalizeTxn") == 2);
}

TEST_CASE("steam checker: a purchase without the player's session ticket is refused, and nothing is asked of Steam") {
    SteamWorld world;
    const Rig rig;
    REQUIRE(rig.error.empty());
    world.steam.set_order(kOrder, {kPlayer, "Approved", "1001", 1, 99});
    const CheckOutcome o = rig.check(rig.context("gems_100", kOrder, "", ""));
    CHECK(o.refusal.code == "invalid_ticket");
    CHECK(o.refusal.httpStatus == 403);
    CHECK(o.refusal.hint.find("integrityToken") != std::string::npos);
    CHECK(world.steam.count("QueryTxn") == 0);
    CHECK(world.steam.count("FinalizeTxn") == 0);
}

TEST_CASE("steam checker: the sandbox switch uses ISteamMicroTxnSandbox and says so") {
    SteamWorld world;
    world.steam.sandbox = true;
    const Rig rig(config_text(section({{"sandbox", true}})));
    REQUIRE(rig.error.empty());
    CHECK(rig.steam()->describe().find("SANDBOX") != std::string::npos);
    world.steam.set_order(kOrder, {kPlayer, "Approved", "1001", 1, 99});
    const CheckOutcome o = rig.check(rig.context("gems_100", kOrder));
    REQUIRE_MESSAGE(o.ok(), refusal_text(o));
    CHECK(o.purchase->environment == "sandbox");
    for (const auto& s : world.steam.requests())
        if (s.path.find("MicroTxn") != std::string::npos)
            CHECK(s.path.find("ISteamMicroTxnSandbox") != std::string::npos);
    // A production checker does not find a sandbox order: Steam's interface for it does not exist there.
    const Rig production;
    CHECK_FALSE(production.check(production.context("gems_100", kOrder)).ok());
}

// ---- the whole path: the game's client, the validator server, the checker and the fake Steam -------------------------------------

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kGame = "com.example.steamtest";

class SyncHttp final : public HttpClient {
public:
    std::string name() const override { return "loopback-test"; }
    bool available() const override { return true; }
    void send(HttpRequest request, HttpDone done) override { done(loopback_request(request)); }
};

// A store backend that answers like the Steam plugin: a session ticket for integrity.token, and the purchase events the
// authorization callback makes (`authorize` plays MicroTxnAuthorizationResponse_t).
class SteamBackend final : public PlatformBackend {
public:
    explicit SteamBackend(FakeSteam& steam) : steam_(steam) {}
    std::string name() const override { return "steam"; }
    std::vector<std::string> services() const override { return {"purchases", "integrity"}; }
    void attach(const PlatformSink& s) override { sink = s; }
    void request(std::uint64_t id, const std::string& method, const Json& args, const PlatformSink& s) override {
        if (method == "integrity.token") {
            const std::string challenge = args.value("challenge", std::string());
            {
                std::lock_guard<std::mutex> lock(steam_.mutex);
                steam_.tickets[ticket] = {player, challenge};
            }
            s.complete(id, Json::object({{"token", ticket}}));
        } else if (method == "purchases.finish") {
            ++finished;
            s.complete(id, Json::object());
        } else {
            s.fail(id, {"unavailable", "the test backend only answers tokens and finish", ""});
        }
    }
    void authorize(const std::string& orderId, const std::string& itemId) {
        sink.emit(
            "purchase",
            Json::object(
                {{"status", "purchased"}, {"productId", itemId}, {"transactionId", orderId}, {"receipt", orderId}}));
    }
    PlatformSink sink;
    std::string ticket = kTicket, player = kPlayer;
    int finished = 0;

private:
    FakeSteam& steam_;
};

struct GameAndValidator {
    testing::TempDir tmp;
    net::SocketRuntime sockets;
    SteamWorld world;
    ValidatorServer server;
    std::shared_ptr<SyncHttp> http = std::make_shared<SyncHttp>();
    std::shared_ptr<ValidatorClient> client;
    PlatformServices ps;
    SteamBackend* backend = nullptr;

    explicit GameAndValidator(const std::string& steamSection = section().dump(),
                              const std::string& products = kProducts, const std::string& integrity = "") {
        const std::string config = (tmp.path / "validator.json").string();
        std::ofstream(stdfs::path(config), std::ios::binary)
            << config_text(Json::parse(steamSection), products, integrity);
        ValidatorOptions o;
        o.dataDir = (tmp.path / "data").string();
        o.configPath = config;
        o.gameId = kGame;
        o.port = 0;
        o.env = [](const std::string& name) -> std::string {
            if (name == kPackSigningSeedEnv) return kSeedHex;
            return name == kKeyEnv ? std::string(kKey) : std::string();
        };
        auto r = server.start(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const std::string url = "http://127.0.0.1:" + std::to_string(server.status().port);
        auto c = load_platform_catalog(Json::parse(R"({
          "validator": { "url": ")" + url + R"(", "timeoutMs": 20000 },
          "purchases": { "validate": true },
          "products": [ { "id": "gems_100", "type": "consumable", "title": "100 gems", "price": 0.99, "ids": { "steam": "1001" } },
                        { "id": "no_ads", "type": "nonConsumable", "title": "No ads", "price": 2.99, "ids": { "steam": "1003" } } ]
        })"));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ValidatorClientConfig vc;
        vc.url = url;
        vc.gameId = kGame;
        vc.hasPublicKey = true;
        auto seed = seed_from_hex(kSeedHex);
        REQUIRE(seed.ok());
        vc.publicKey = ed25519_keypair_from_seed(*seed).publicKey;
        vc.network.hosts = {"127.0.0.1"};
        client = std::make_shared<ValidatorClient>(http, vc);
        ps.set_catalog(c.value());
        ps.set_network(vc.network);
        auto be = std::make_unique<SteamBackend>(world.steam);
        backend = be.get();
        ps.set_backend(std::move(be));
        ps.set_purchase_gate(make_validator_purchase_gate(client));
        ps.set_wallet_gate(make_validator_wallet_gate(client));
    }
    ~GameAndValidator() {
        server.stop();
        ps.set_purchase_gate(nullptr);
        ps.set_wallet_gate(nullptr);
    }
    // What the game's script does with http.fetch: a signed POST, answered with the verified payload.
    ValidatorResult post(const std::string& route, const Json& fields, const std::string& kind) {
        std::promise<ValidatorResult> done;
        client->post(route, fields, kind, [&done](ValidatorResult r) { done.set_value(std::move(r)); });
        return done.get_future().get();
    }
    // platform.ownership() as the Steam plugin sends it: the ticket and the nonce it was made for, answered with the verified payload.
    ValidatorResult ownership(const std::string& nonce, const std::string& token,
                              const std::string& kind = "steamTicket") {
        std::promise<ValidatorResult> done;
        ValidatorClient::PostLimits limits;
        limits.nonce = nonce;
        client->post(
            "/v1/ownership", Json::object({{"proof", Json::object({{"kind", kind}, {"token", token}})}}), "ownership",
            [&done](ValidatorResult r) { done.set_value(std::move(r)); }, limits);
        return done.get_future().get();
    }
    // platform.wallet.* as the script starts it: one call, settled at the frames, answered by the validator over HTTP.
    PlatformAnswer wallet_call(const std::string& method, const Json& args) {
        auto r = ps.start(method, args);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        if (r->answer) return *r->answer;
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (std::chrono::steady_clock::now() < deadline) {
            ps.frame();
            for (auto& a : ps.take_answers())
                if (a.id == r->id) return a;
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        FAIL("the wallet call was never answered");
        return {};
    }
    std::vector<PlatformEvent> wait_events(std::size_t count) {
        std::vector<PlatformEvent> all;
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (all.size() < count && std::chrono::steady_clock::now() < deadline) {
            ps.frame();
            for (auto& e : ps.take_events()) all.push_back(std::move(e));
            if (all.size() < count) std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        return all;
    }
};

}  // namespace

TEST_CASE(
    "steam end to end: init, the overlay's authorization, finalise and grant, with the player taken from the ticket") {
    GameAndValidator g;
    // 1. The game asks the validator to start the order: the ticket proves who the player is, the catalog gives item and price.
    const std::string identity = "init-identity";
    g.world.steam.tickets["c0de"] = {kPlayer, identity};
    ValidatorResult init = g.post("/v1/steam/init",
                                  Json::object({{"productId", "gems_100"},
                                                {"ticket", "c0de"},
                                                {"identity", identity},
                                                {"steamId", kOther},
                                                {"amount", 1},
                                                {"itemId", "9"}}),
                                  "steamInit");
    REQUIRE_MESSAGE(init.ok, init.message);
    const std::string orderId = init.payload["orderId"].get<std::string>();
    CHECK(init.payload["itemId"] == "1001");
    CHECK(init.payload["amount"] == 99);
    CHECK(init.payload["currency"] == "USD");
    CHECK(init.payload["steamId"] == kPlayer);  // never the body's
    CHECK(init.payload["sandbox"] == false);
    const FakeSteam::Order started = g.world.steam.order(orderId);
    CHECK(started.steamId == kPlayer);
    CHECK(started.itemId == "1001");  // the catalog's item and price, whatever the body said
    CHECK(started.amount == 99);
    CHECK(started.status == "Init");
    for (const auto& s : g.world.steam.requests()) {
        if (s.path != "/ISteamMicroTxn/InitTxn/v3/") continue;
        CHECK(s.method == "POST");
        CHECK(s.params.at("appid") == kApp);
        CHECK(s.params.at("itemcount") == "1");
        CHECK(s.params.at("currency") == "USD");
        CHECK(s.params.at("description[0]") == "100 gems");
        CHECK(s.params.at("category[0]") == "gems");
        CHECK(s.params.at("usersession") == "client");
        CHECK(s.params.at("language") == "en");
    }

    // 2. The player has not approved yet: the callback never came, so a purchase for it stays pending (retryable refusal).
    g.backend->authorize(orderId, "1001");
    std::vector<PlatformEvent> events = g.wait_events(1);
    REQUIRE(events.size() == 1);
    CHECK(events[0].name == "purchase");
    CHECK(events[0].data["status"] == "pending");
    CHECK(g.server.status().journalEntries == 0);

    // 3. The player approves in the overlay: the callback arrives, the gate asks the validator, which finalises and grants.
    g.world.steam.set_status(orderId, "Approved");
    g.backend->authorize(orderId, "1001");
    events = g.wait_events(1);
    REQUIRE(events.size() == 1);
    REQUIRE(events[0].name == "purchase");
    const Json& bought = events[0].data;
    REQUIRE_MESSAGE(bought["status"] == "purchased", bought.dump());
    CHECK(bought["validated"] == true);
    CHECK(bought["productId"] == "gems_100");
    CHECK(bought["transactionId"] == orderId);
    CHECK(bought["entitlement"]["store"] == "steam");
    CHECK(bought["entitlement"]["storeProductId"] == "1001");
    CHECK(bought["entitlement"]["environment"] == "production");
    CHECK(bought["entitlement"]["playerId"] == kPlayer);
    CHECK(g.world.steam.order(orderId).status == "Succeeded");
    CHECK(g.world.steam.count("FinalizeTxn") == 1);
    CHECK(g.server.status().journalEntries == 1);
    // The journal keeps the grant, never the player's session ticket (a leaked ticket can be replayed until Steam expires it).
    const std::string journal = testing::read_text(g.tmp.path / "data" / "grants.jsonl");
    CHECK(journal.find(orderId) != std::string::npos);
    CHECK(journal.find(kTicket) == std::string::npos);

    // 4. The same event again (Steam may deliver the callback twice): the journal answers, nothing is granted or finalised twice.
    g.backend->authorize(orderId, "1001");
    events = g.wait_events(1);
    REQUIRE(events.size() == 1);
    REQUIRE_MESSAGE(events[0].data["status"] == "purchased", events[0].data.dump());
    CHECK(events[0].data["entitlement"]["duplicate"] == true);
    CHECK(g.world.steam.count("FinalizeTxn") == 1);
    CHECK(g.server.status().journalEntries == 1);
}

TEST_CASE("steam end to end: the start of an order refuses what it cannot sell, and a ticket of another player cannot "
          "claim an order") {
    GameAndValidator g;
    g.world.steam.tickets["c0de"] = {kPlayer, ""};
    auto init = [&](const Json& fields) { return g.post("/v1/steam/init", fields, "steamInit"); };

    ValidatorResult r = init(Json::object({{"productId", "nope"}, {"ticket", "c0de"}}));
    CHECK(r.failure == ValidatorFailure::Refused);
    CHECK(r.code == "unknown_product");
    r = init(Json::object({{"productId", "gems_10"}, {"ticket", "c0de"}}));  // one letter short of a product
    CHECK(r.code == "unknown_product");
    CHECK(r.hint.find("gems_100") != std::string::npos);
    r = init(Json::object({{"productId", "no_ads"}, {"ticket", "c0de"}}));  // the string form has no price
    CHECK(r.code == "product_not_on_steam");
    r = init(Json::object({{"productId", "gems_100"}, {"ticket", "zz"}}));
    CHECK(r.code == "invalid_ticket");
    r = init(Json::object({{"productId", "gems_100"}}));
    CHECK(r.code == "bad_request");
    r = init(Json::object({{"productId", "gems_100"}, {"ticket", 5}}));
    CHECK(r.code == "bad_request");
    CHECK(g.world.steam.count("InitTxn") == 0);

    g.world.steam.initError = "User is not eligible";
    r = init(Json::object({{"productId", "gems_100"}, {"ticket", "c0de"}}));
    CHECK(r.code == "steam_order_refused");
    CHECK(r.hint.find("User is not eligible") == std::string::npos);  // Steam's words are for the validator's log
    CHECK(r.message.find("User is not eligible") == std::string::npos);
    g.world.steam.initError.clear();
    g.world.down = true;
    r = init(Json::object({{"productId", "gems_100"}, {"ticket", "c0de"}}));
    CHECK(r.code == "store_unavailable");
    CHECK(r.retryable);
    g.world.down = false;

    // An order of player A presented by player B (B's ticket rides with the purchase): refused, and nobody is charged.
    ValidatorResult ok = init(Json::object({{"productId", "gems_100"}, {"ticket", "c0de"}}));
    REQUIRE_MESSAGE(ok.ok, ok.message);
    const std::string orderId = ok.payload["orderId"].get<std::string>();
    g.world.steam.set_status(orderId, "Approved");
    g.backend->player = kOther;
    g.backend->ticket = "beef";
    g.backend->authorize(orderId, "1001");
    const auto events = g.wait_events(1);
    REQUIRE(events.size() == 1);
    CHECK(events[0].data["status"] != "purchased");
    CHECK(g.world.steam.count("FinalizeTxn") == 0);
    CHECK(g.server.status().journalEntries == 0);
}

TEST_CASE("steam end to end: a switched-off or missing Steam section answers the init route with a refusal that says "
          "how to turn it on") {
    GameAndValidator g(section({{"enabled", false}}).dump());
    const ValidatorResult r =
        g.post("/v1/steam/init", Json::object({{"productId", "gems_100"}, {"ticket", "c0de"}}), "steamInit");
    CHECK(r.code == "store_disabled");
    CHECK(g.world.steam.count("InitTxn") == 0);
}

TEST_CASE("steam end to end: a purchase credits the wallet once, and the game reads and spends the server's balance") {
    const std::string products =
        R"({"gems_100":{"type":"consumable","currency":{"gems":100},"steam":{"itemId":"1001","amount":99,"description":"100 gems"}}})";
    GameAndValidator g(section().dump(), products);
    const std::string identity = "wallet-identity";
    g.world.steam.tickets["c0de"] = {kPlayer, identity};
    const Json proof = Json::object({{"ticket", "c0de"}, {"identity", identity}});
    auto with = [&](Json args) {
        for (auto it = proof.begin(); it != proof.end(); ++it) args[it.key()] = it.value();
        return args;
    };

    PlatformAnswer none = g.wallet_call("wallet.balance", proof);
    REQUIRE_MESSAGE(none.ok, none.error.message);
    CHECK(none.result["balances"].empty());

    ValidatorResult init =
        g.post("/v1/steam/init", Json::object({{"productId", "gems_100"}, {"ticket", "c0de"}, {"identity", identity}}),
               "steamInit");
    REQUIRE_MESSAGE(init.ok, init.message);
    const std::string orderId = init.payload["orderId"].get<std::string>();
    g.world.steam.set_status(orderId, "Approved");
    g.backend->authorize(orderId, "1001");
    auto events = g.wait_events(1);
    REQUIRE(events.size() == 1);
    REQUIRE_MESSAGE(events[0].data["status"] == "purchased", events[0].data.dump());
    CHECK(events[0].data["entitlement"]["wallet"]["credited"] == true);
    CHECK(events[0].data["entitlement"]["wallet"]["player"] == std::string("steam:") + kPlayer);

    // The same purchase delivered again credits nothing more.
    g.backend->authorize(orderId, "1001");
    events = g.wait_events(1);
    REQUIRE(events.size() == 1);
    CHECK(events[0].data["entitlement"]["wallet"]["duplicate"] == true);

    PlatformAnswer bal = g.wallet_call("wallet.balance", proof);
    REQUIRE_MESSAGE(bal.ok, bal.error.message);
    CHECK(bal.result["balances"]["gems"] == 100);
    CHECK(bal.result["verified"] == true);

    PlatformAnswer spent =
        g.wallet_call("wallet.spend", with(Json::object({{"currency", "gems"}, {"amount", 30}, {"key", "shop-1"}})));
    REQUIRE_MESSAGE(spent.ok, spent.error.message);
    CHECK(spent.result["balance"] == 70);
    CHECK(spent.result["duplicate"] == false);
    // The same key asked again (the first answer was lost): the answer repeats, nothing more is taken.
    spent =
        g.wallet_call("wallet.spend", with(Json::object({{"currency", "gems"}, {"amount", 30}, {"key", "shop-1"}})));
    REQUIRE_MESSAGE(spent.ok, spent.error.message);
    CHECK(spent.result["balance"] == 70);
    CHECK(spent.result["duplicate"] == true);
    // More than the player has: refused with the validator's code, nothing taken.
    PlatformAnswer over =
        g.wallet_call("wallet.spend", with(Json::object({{"currency", "gems"}, {"amount", 500}, {"key", "shop-2"}})));
    CHECK_FALSE(over.ok);
    CHECK(over.error.code == "insufficient_funds");
    // A body's playerId does not move the balance of the ticket's player.
    PlatformAnswer again = g.wallet_call("wallet.balance", proof);
    CHECK(again.result["balances"]["gems"] == 70);
}

// ---- the steamTicket judge of POST /v1/ownership ------------------------------------------------------------------------------------

namespace {

constexpr const char* kOwnershipIntegrity = R"({"steamTicket":{}})";
constexpr const char* kNonce1 = "steam-ownership-nonce-0001";
constexpr const char* kNonce2 = "steam-ownership-nonce-0002";

std::string why(const ValidatorResult& r) { return r.code + ": " + r.message; }

std::string licence_key(const std::string& player, const std::string& app = kApp) { return player + ":" + app; }

// A validator with the "steam" section and the steamTicket judge, and a ticket of `player` made for `nonce`.
struct OwnershipRig {
    GameAndValidator g;
    OwnershipRig() : g(section().dump(), kProducts, kOwnershipIntegrity) {}
    void ticket(const std::string& hex, const std::string& nonce, const std::string& player = kPlayer) {
        g.world.steam.tickets[hex] = {player, nonce};
    }
    int steam_calls(const char* method) { return g.world.steam.count(method); }
};

}  // namespace

TEST_CASE("steamTicket judge: the configuration says what is wrong and how to fix it") {
    struct Case {
        std::string steam, integrity, pointer, hint;
    };
    const std::vector<Case> cases = {
        {section().dump(), R"({"steamTicket":{"dlcId":["1"]}})", "/integrity/steamTicket/dlcId", "dlcAppIds"},
        {section().dump(), R"({"steamTicket":7})", "/integrity/steamTicket", "steamTicket\": {}"},
        {section().dump(), R"({"steamTicket":{"dlcAppIds":"1234"}})", "/integrity/steamTicket/dlcAppIds", "list"},
        {section().dump(), R"({"steamTicket":{"dlcAppIds":["12","x1"]}})", "/integrity/steamTicket/dlcAppIds/1",
         "app id"},
        {section().dump(), R"({"steamTicket":{"dlcAppIds":["12",12]}})", "/integrity/steamTicket/dlcAppIds/1", "twice"},
        {section({{"enabled", false}}).dump(), R"({"steamTicket":{}})", "/integrity/steamTicket", "\"steam\" section"},
    };
    for (const Case& c : cases) {
        INFO(c.integrity << " with " << c.steam);
        const Rig rig(config_text(Json::parse(c.steam), kProducts, c.integrity));
        CHECK(rig.error.find(c.pointer) != std::string::npos);
        CHECK(rig.error.find(c.hint) != std::string::npos);
    }
    std::vector<std::string> many;
    for (int i = 0; i < 65; ++i) many.push_back(std::to_string(1000 + i));
    const Rig tooMany(
        config_text(section(), kProducts, Json::object({{"steamTicket", Json::object({{"dlcAppIds", many}})}}).dump()));
    CHECK(tooMany.error.find("/integrity/steamTicket/dlcAppIds") != std::string::npos);
    CHECK(tooMany.error.find("at most 64") != std::string::npos);
    many.pop_back();
    CHECK(Rig(config_text(section(), kProducts,
                          Json::object({{"steamTicket", Json::object({{"dlcAppIds", many}})}}).dump()))
              .error.empty());
    CHECK(Rig(config_text(section(), kProducts, R"({"steamTicket":{"dlcAppIds":["12",34]}})")).error.empty());
    CHECK(Rig(config_text(section(), kProducts, kOwnershipIntegrity)).error.empty());
    // No "steam" section at all: the judge has nothing to ask.
    const Rig bare(R"({"products":{},"integrity":{"steamTicket":{}}})");
    CHECK(bare.error.find("/integrity/steamTicket") != std::string::npos);
    CHECK(bare.error.find("steam") != std::string::npos);
}

TEST_CASE(
    "steamTicket judge: a bought app is owned and purchased, the player is the ticket's, and the proof is single use") {
    OwnershipRig r;
    r.ticket("a0a0", kNonce1);
    r.g.world.steam.licenses[licence_key(kPlayer)] = {};
    const ValidatorResult a = r.g.ownership(kNonce1, "a0a0");
    REQUIRE_MESSAGE(a.ok, why(a));
    CHECK(a.payload["proofKind"] == "steamTicket");
    CHECK(a.payload["owned"] == true);
    CHECK(a.payload["ownershipKind"] == "purchased");
    CHECK(a.payload["dlc"] == Json::array());
    const Json& verdict = a.payload["verdict"];
    CHECK(verdict["kind"] == "steamTicket");
    CHECK(verdict["valid"] == true);
    CHECK(verdict["trusted"] == true);
    CHECK(verdict["steamId"] == kPlayer);
    CHECK(verdict["appId"] == kApp);
    CHECK(verdict["permanent"] == true);
    CHECK_FALSE(verdict.contains("ownerSteamId"));
    CHECK(verdict["checks"]["ticket"] == true);
    CHECK(verdict["checks"]["identity"] == true);
    CHECK(verdict["checks"]["ownsApp"] == true);
    // Steam was asked with the publisher key, for this app and the identity the ticket was made for.
    for (const auto& s : r.g.world.steam.requests()) {
        CHECK(s.key == kKey);
        if (s.path == "/ISteamUserAuth/AuthenticateUserTicket/v1/") {
            CHECK(s.params.at("identity") == kNonce1);
            CHECK(s.params.at("appid") == kApp);
        }
        if (s.path == "/ISteamUser/CheckAppOwnership/v2/") {
            CHECK(s.params.at("steamid") == kPlayer);
            CHECK(s.params.at("appid") == kApp);
        }
    }
    // The journal keeps the verdict, never the ticket.
    const std::string journal = testing::read_text(r.g.tmp.path / "data" / "ownership.jsonl");
    CHECK(journal.find("\"proofKind\":\"steamTicket\"") != std::string::npos);
    CHECK(journal.find("a0a0") == std::string::npos);
    // The same ticket again (a replayed proof): refused before Steam is asked.
    const int asked = r.steam_calls("AuthenticateUserTicket");
    const ValidatorResult again = r.g.ownership(kNonce1, "a0a0");
    CHECK_FALSE(again.ok);
    CHECK(again.code == "proof_reused");
    CHECK(r.steam_calls("AuthenticateUserTicket") == asked);
}

TEST_CASE("steamTicket judge: family sharing, a free licence and an app that is not owned each answer their own kind") {
    OwnershipRig r;
    r.ticket("b1b1", kNonce1);
    r.ticket("b2b2", kNonce2);
    r.ticket("b3b3", "steam-ownership-nonce-0003");
    r.ticket("b4b4", "steam-ownership-nonce-0004");

    // Borrowed from a relative: the licence's owner is another account (even though the licence is permanent).
    r.g.world.steam.licenses[licence_key(kPlayer)] = {true, false, false, kOther};
    ValidatorResult shared = r.g.ownership(kNonce1, "b1b1");
    REQUIRE_MESSAGE(shared.ok, why(shared));
    CHECK(shared.payload["owned"] == true);
    CHECK(shared.payload["ownershipKind"] == "familyShared");
    CHECK(shared.payload["verdict"]["ownerSteamId"] == kOther);

    // A licence that does not last (a free weekend, a timed trial): free.
    r.g.world.steam.licenses[licence_key(kPlayer)] = {false, false, true, ""};
    ValidatorResult trial = r.g.ownership(kNonce2, "b2b2");
    REQUIRE_MESSAGE(trial.ok, why(trial));
    CHECK(trial.payload["owned"] == true);
    CHECK(trial.payload["ownershipKind"] == "free");
    CHECK(trial.payload["verdict"]["timedTrial"] == true);

    // No licence: a verified answer that says the player does not have the app (never an error).
    r.g.world.steam.licenses.clear();
    ValidatorResult none = r.g.ownership("steam-ownership-nonce-0003", "b3b3");
    REQUIRE_MESSAGE(none.ok, why(none));
    CHECK(none.payload["owned"] == false);
    CHECK(none.payload["ownershipKind"] == "unknown");
    CHECK(none.payload["verdict"]["valid"] == true);
    CHECK(none.payload["verdict"]["checks"]["ownsApp"] == false);

    // Another player's ticket is judged for that player: the licence of kPlayer does not count for kOther.
    r.g.world.steam.licenses[licence_key(kPlayer)] = {};
    r.ticket("b4b4", "steam-ownership-nonce-0004", kOther);
    ValidatorResult other = r.g.ownership("steam-ownership-nonce-0004", "b4b4");
    REQUIRE_MESSAGE(other.ok, why(other));
    CHECK(other.payload["owned"] == false);
    CHECK(other.payload["verdict"]["steamId"] == kOther);
}

TEST_CASE("steamTicket judge: a ticket Steam refuses, or one made for another request, is refused with Steam's reason "
          "and a hint") {
    OwnershipRig r;
    r.g.world.steam.licenses[licence_key(kPlayer)] = {};
    r.ticket("c1c1", kNonce1);

    const ValidatorResult unknown = r.g.ownership(kNonce1, "c2c2");  // a ticket Steam never issued
    CHECK_FALSE(unknown.ok);
    CHECK(unknown.code == "invalid_proof");
    CHECK_FALSE(unknown.retryable);
    CHECK(unknown.message.find("Invalid ticket") != std::string::npos);  // Steam's own words
    CHECK(unknown.hint.find("nonce") != std::string::npos);
    CHECK(r.steam_calls("CheckAppOwnership") == 0);

    // The identity of the ticket is another request's nonce: Steam refuses it for this one, and the hint says why that can be.
    const ValidatorResult mismatch = r.g.ownership(kNonce2, "c1c1");
    CHECK_FALSE(mismatch.ok);
    CHECK(mismatch.code == "invalid_proof");
    CHECK(mismatch.hint.find("THIS request") != std::string::npos);
    CHECK(mismatch.hint.find("platform.ownership()") != std::string::npos);
    CHECK(r.steam_calls("CheckAppOwnership") == 0);

    // A token that is not a ticket at all never reaches Steam.
    const int asked = r.steam_calls("AuthenticateUserTicket");
    const ValidatorResult text = r.g.ownership("steam-ownership-nonce-0003", "not hex!");
    CHECK(text.code == "invalid_proof");
    CHECK(r.steam_calls("AuthenticateUserTicket") == asked);

    // A banned account is refused as it is on the purchase route.
    r.g.world.steam.tickets["dead"] = {kPlayer, "steam-ownership-nonce-0004", true};
    CHECK(r.g.ownership("steam-ownership-nonce-0004", "dead").code == "player_banned");

    // A refused ticket was never accepted: the right ticket for the nonce is still good afterwards.
    const ValidatorResult good = r.g.ownership(kNonce1, "c1c1");
    CHECK_MESSAGE(good.ok, why(good));
}

TEST_CASE("steamTicket judge: Steam being down is a retryable 503, and the same proof can be sent again afterwards") {
    OwnershipRig r;
    r.ticket("d1d1", kNonce1);
    r.g.world.steam.licenses[licence_key(kPlayer)] = {};

    r.g.world.steam.httpStatus = 503;  // every call, ticket included
    const ValidatorResult ticketDown = r.g.ownership(kNonce1, "d1d1");
    CHECK_FALSE(ticketDown.ok);
    CHECK(ticketDown.code == "store_unavailable");
    CHECK(ticketDown.retryable);
    r.g.world.steam.httpStatus = 200;

    r.g.world.steam.ownershipStatus = 500;  // the ticket resolves, the ownership call fails
    const ValidatorResult ownershipDown = r.g.ownership(kNonce1, "d1d1");
    CHECK_FALSE(ownershipDown.ok);
    CHECK(ownershipDown.code == "store_unavailable");
    CHECK(ownershipDown.retryable);
    CHECK(ownershipDown.message.find(kKey) == std::string::npos);
    r.g.world.steam.ownershipStatus = 200;

    r.g.world.down = true;  // no answer at all
    CHECK(r.g.ownership(kNonce1, "d1d1").retryable);
    r.g.world.down = false;

    // Nothing was accepted, so nothing is spent: the same ticket and nonce are judged now.
    const ValidatorResult back = r.g.ownership(kNonce1, "d1d1");
    REQUIRE_MESSAGE(back.ok, why(back));
    CHECK(back.payload["owned"] == true);
}

TEST_CASE("steamTicket judge: the DLC the configuration lists are asked one by one, and one that cannot be asked fails "
          "the whole answer") {
    const std::string integrity = R"({"steamTicket":{"dlcAppIds":["1001","1002",1003]}})";
    GameAndValidator g(section().dump(), kProducts, integrity);
    g.world.steam.tickets["e1e1"] = {kPlayer, kNonce1};
    g.world.steam.tickets["e2e2"] = {kPlayer, kNonce2};
    g.world.steam.licenses[licence_key(kPlayer)] = {};
    g.world.steam.licenses[licence_key(kPlayer, "1002")] = {};
    g.world.steam.licenses[licence_key(kPlayer, "1003")] = {true, false, false, kOther};

    const ValidatorResult a = g.ownership(kNonce1, "e1e1");
    REQUIRE_MESSAGE(a.ok, why(a));
    CHECK(a.payload["owned"] == true);
    REQUIRE(a.payload["dlc"].is_array());
    CHECK(a.payload["dlc"] ==
          Json::parse(R"([{"id":"1001","owned":false},{"id":"1002","owned":true},{"id":"1003","owned":true}])"));
    CHECK(g.world.steam.count("CheckAppOwnership") == 4);  // the app and its three DLC
    CHECK(testing::read_text(g.tmp.path / "data" / "ownership.jsonl").find("\"id\":\"1002\"") != std::string::npos);

    // The device's own list is replaced by this one, so a DLC lookup that fails must not read as "not owned".
    g.world.steam.ownershipStatus = 500;
    const ValidatorResult down = g.ownership(kNonce2, "e2e2");
    CHECK_FALSE(down.ok);
    CHECK(down.code == "store_unavailable");
    CHECK(down.retryable);
}

TEST_CASE(
    "steamTicket judge: the DLC lookups of one proof share a budget, and a slow Steam fails the proof, retryable") {
    const std::string integrity = R"({"steamTicket":{"dlcAppIds":["1001","1002","1003"]}})";
    GameAndValidator g(section().dump(), kProducts, integrity);
    g.world.steam.tickets["c1c1"] = {kPlayer, kNonce1};
    g.world.steam.licenses[licence_key(kPlayer)] = {};
    // A clock that moves 5 s at every look: the first DLC is asked (5 s since the start), the second is past the 8 s budget.
    auto ticks = std::make_shared<std::atomic<long long>>(0);
    SteamHooks hooks = steam_hooks();
    hooks.clockMs = [ticks] { return ticks->fetch_add(5000); };
    hooks.ownershipBudgetMs = 8000;
    set_steam_hooks(std::move(hooks));
    // The judge reads the hooks of the moment, so the proof below runs with this clock.
    const ValidatorResult slow = g.ownership(kNonce1, "c1c1");
    CHECK_FALSE(slow.ok);
    CHECK(slow.code == "store_unavailable");
    CHECK(slow.retryable);
    CHECK(slow.message.find("too slowly") != std::string::npos);
    CHECK(slow.hint.find("dlcAppIds") != std::string::npos);
    CHECK(g.world.steam.count("CheckAppOwnership") == 2);  // the app and the first DLC, then it stopped

    // Nothing was accepted: with the normal clock the same ticket is judged.
    SteamHooks normal = steam_hooks();
    normal.clockMs = nullptr;
    normal.ownershipBudgetMs = 0;
    set_steam_hooks(std::move(normal));
    const ValidatorResult back = g.ownership(kNonce1, "c1c1");
    REQUIRE_MESSAGE(back.ok, why(back));
    CHECK(back.payload["dlc"].size() == 3);
}

TEST_CASE(
    "steamTicket judge: with no judge in the integrity section the proof kind is refused and says how to add it") {
    GameAndValidator g;  // a "steam" section and no "integrity"
    g.world.steam.tickets["f1f1"] = {kPlayer, kNonce1};
    const ValidatorResult r = g.ownership(kNonce1, "f1f1");
    CHECK_FALSE(r.ok);
    CHECK(r.code == "proof_kind_not_configured");
    CHECK(r.hint.find("steamTicket") != std::string::npos);
    CHECK(g.world.steam.count("AuthenticateUserTicket") == 0);
}
