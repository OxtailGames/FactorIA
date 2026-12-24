// PlatformServices: the request dispatcher between the game and a platform backend (fa/services/platform.h).
#include "fa/services/platform.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <cmath>
#include <cstring>
#include <deque>
#include <format>
#include <mutex>
#include <set>
#include <thread>
#include <utility>

#include "fa/core/crypto.h"
#include "fa/core/log.h"
#include "fa/core/pubkey.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"
#include "fa/services/fake_platform.h"
#include "fa/services/network.h"

namespace fa {

// ------------------------------------------------------------------------------------------------------ tables ----
const std::vector<std::string>& platform_services_all() {
    static const std::vector<std::string> v = {"achievements", "stats",      "leaderboards", "cloudSave",
                                               "purchases",    "overlay",    "presence",     "integrity",
                                               "ads",          "remotePlay", "ownership"};
    return v;
}

const std::vector<std::string>& platform_events() {
    static const std::vector<std::string> v = {"purchase", "overlay", "player", "remotePlay"};
    return v;
}

const std::vector<std::string>& platform_error_codes() {
    static const std::vector<std::string> v = {"unavailable", "notSignedIn", "notAllowed",
                                               "unknownId",   "network",     "failed"};
    return v;
}

const std::vector<PlatformMethodInfo>& platform_methods() {
    static const std::vector<PlatformMethodInfo> v = {
        {"player.signIn", "", "Sign the player in (or read who is signed in)."},
        {"achievements.unlock", "achievements", "Unlock one achievement."},
        {"achievements.progress", "achievements",
         "Report progress (0..1) toward an achievement; 1 or more unlocks it."},
        {"achievements.list", "achievements", "Read the state of every achievement of the catalog."},
        {"achievements.reset", "achievements", "Development only: lock every achievement again."},
        {"stats.get", "stats", "Read one stat."},
        {"stats.set", "stats", "Set one stat."},
        {"stats.add", "stats",
         "Add a delta to one stat on the value the store holds when it serves the request (args: id, delta; result: "
         "id, value). Only the fake "
         "backend gets it: a real store gets a stats.get and a stats.set."},
        {"leaderboards.submit", "leaderboards", "Submit a score to a leaderboard."},
        {"leaderboards.entries", "leaderboards",
         "Read the top, the neighbours of the player, or the friends' entries."},
        {"cloud.save", "cloudSave", "Store a text under a key in the player's cloud."},
        {"cloud.load", "cloudSave", "Read the text stored under a key."},
        {"cloud.list", "cloudSave", "List the keys stored in the player's cloud."},
        {"cloud.remove", "cloudSave", "Delete a key from the player's cloud."},
        {"cloud.stat", "cloudSave",
         "Read the size and the modified time of a key without returning its text (result: exists, and when it does: "
         "size in bytes, modified in "
         "Unix seconds or null when the store keeps no time)."},
        {"purchases.products", "purchases", "Read the store's titles and prices of products."},
        {"purchases.buy", "purchases", "Start the purchase of a product."},
        {"purchases.finish", "purchases", "Tell the store the game delivered what a purchase paid for."},
        {"purchases.restore", "purchases", "List the non-consumables and subscriptions the player owns."},
        {"overlay.open", "overlay", "Open a page of the store's overlay."},
        {"presence.set", "presence", "Set the rich presence text friends see."},
        {"integrity.token", "integrity",
         "Get a signed token that says this is the genuine app on a genuine device, for the game's own server to "
         "verify (args: challenge, "
         "the server's nonce; result: token)."},
        {"ownership.get", "ownership",
         "Ask the store whether the player owns this game and its DLC (the game passes no args; with a validator the "
         "engine passes {nonce} for the backend to bind into its proof; result: owned, kind, dlc, verified, source, "
         "and a proof for the validator when the store can make one). verified is always false from a store backend: "
         "only the validator's verdict on a proof sets it, and validatorError says why it could not."},
        {"ads.available", "ads",
         "Ask whether a rewarded ad is ready to show at a placement (args: placement; result: available)."},
        {"ads.showRewarded", "ads",
         "Show a rewarded ad at a placement (args: placement; result: rewarded, and reason when it is false: "
         "closedEarly, noFill or "
         "consentRefused)."},
        {"ads.consent", "ads",
         "Read what the player answered to the consent sheets (result: gdpr, tracking, canShowAds, privacyOptions)."},
        {"ads.setUnderAge", "ads",
         "Tell the ad network whether the player is under the age of consent, after the game asked their age (args: "
         "underAge)."},
        {"ads.privacyOptions", "ads",
         "Open the consent form where the player changes their ad choices, when ads.consent says privacyOptions is "
         "\"required\" "
         "(result: shown)."},
        {"remotePlay.sessions", "remotePlay",
         "List the guests connected through Remote Play Together now (result: an array of { id, guestName, guestId, "
         "deviceName, formFactor, "
         "resolution })."},
        {"wallet.balance", "wallet",
         "Read the player's balances kept on the game's validator (args: ticket, identity, optional; result: balances, "
         "verified). Not a store service: the validator answers it."},
        {"wallet.spend", "wallet",
         "Take currency from the player's balance on the validator, once per idempotency key (args: currency, amount, "
         "key, "
         "reason, ticket, identity; result: balance, balances, duplicate, verified). Not a store service: the "
         "validator answers it."},
        {"http.fetch", "http",
         "Send an HTTP request to a host the game declared in factoria.json \"network\" (args: url, method, headers, "
         "body, timeout; "
         "result: status, headers, text). Not a store service: the engine answers it itself, or the fake backend in "
         "tests."},
    };
    return v;
}

const PlatformMethodInfo* find_platform_method(const std::string& name) {
    for (const PlatformMethodInfo& m : platform_methods())
        if (m.name == name) return &m;
    return nullptr;
}

namespace {

std::string in_quotes(const std::string& s) { return Json(s).dump(); }

bool contains(const std::vector<std::string>& v, const std::string& s) {
    return std::find(v.begin(), v.end(), s) != v.end();
}

bool valid_cloud_key(const std::string& s) {
    if (s.empty() || s.size() > 64) return false;
    return std::all_of(s.begin(), s.end(),
                       [](unsigned char c) { return std::isalnum(c) || c == '_' || c == '.' || c == '-'; });
}

// ownership.get: the most DLC entries and the longest id, source and proof token a backend may answer (a count and sizes, not a
// time: a Steam game lists dozens of DLC, a 4 KiB App Store JWS or Play Integrity token is the largest proof).
inline constexpr std::size_t kOwnershipMaxDlc = 1024, kOwnershipMaxIdBytes = 256, kOwnershipMaxTokenBytes = 65536;

// What a backend answered to ownership.get, as the game gets it: {owned, kind, dlc, verified, source}, and the `proof` the
// answer carried (null when it had none) apart, so the script never sees a token. Missing parts get their defaults (owned null,
// kind "unknown", dlc [], source the backend's name); `verified` is always false here: only a validator's verdict on the proof
// sets it. Returns the problem as a message when the answer cannot be read.
Result<Json> normalise_ownership(const Json& in, const std::string& backendName, Json& proof) {
    const std::string who = "the " + in_quotes(backendName) + " backend answered ownership.get ";
    const std::string hint =
        "This is a bug in the backend; the answer must be {\"owned\": true | false | null, \"kind\": "
        "\"purchased\" | \"familyShared\" | \"free\" | \"unknown\", \"dlc\": [{\"id\": \"...\", \"owned\": "
        "true}], \"source\": \"...\"}; in a test, script it as game.platform.respond(\"ownership.get\", "
        "{ owned: false, kind: \"free\" }).";
    proof = Json();
    if (!in.is_object()) return make_error(who + "with " + describe_json_value(in) + ", not an object", hint);
    Json out = Json::object();
    if (auto it = in.find("owned"); it == in.end() || it->is_null())
        out["owned"] = nullptr;
    else if (it->is_boolean())
        out["owned"] = *it;
    else
        return make_error(who + "with \"owned\" = " + describe_json_value(*it) + ", not true, false or null", hint);
    std::string kind = "unknown";
    if (auto it = in.find("kind"); it != in.end() && it->is_string()) {
        const std::string& k = it->get_ref<const std::string&>();
        if (k == "purchased" || k == "familyShared" || k == "free") kind = k;
    }
    out["kind"] = kind;
    Json dlc = Json::array();
    if (auto it = in.find("dlc"); it != in.end() && !it->is_null()) {
        if (!it->is_array())
            return make_error(who + "with \"dlc\" = " + describe_json_value(*it) + ", not an array", hint);
        if (it->size() > kOwnershipMaxDlc)
            return make_error(who + "with " + std::to_string(it->size()) + " DLC entries; the most is " +
                                  std::to_string(kOwnershipMaxDlc),
                              hint);
        std::size_t i = 0;
        for (const Json& e : *it) {
            const std::string at = "/dlc/" + std::to_string(i++);
            if (!e.is_object() || !e.contains("id") || !e["id"].is_string() ||
                e["id"].get_ref<const std::string&>().empty() ||
                e["id"].get_ref<const std::string&>().size() > kOwnershipMaxIdBytes || !e.contains("owned") ||
                !e["owned"].is_boolean())
                return make_error(who + "with " + at + " = " + describe_json_value(e) +
                                      ", which is not {\"id\": a text of 1 to " + std::to_string(kOwnershipMaxIdBytes) +
                                      " bytes, \"owned\": true | false}",
                                  hint);
            dlc.push_back(Json::object({{"id", e["id"]}, {"owned", e["owned"]}}));
        }
    }
    out["dlc"] = std::move(dlc);
    out["verified"] = false;
    std::string source = backendName;
    if (auto it = in.find("source"); it != in.end() && it->is_string() && !it->get_ref<const std::string&>().empty() &&
                                     it->get_ref<const std::string&>().size() <= kOwnershipMaxIdBytes)
        source = it->get<std::string>();
    out["source"] = source;
    if (auto it = in.find("proof"); it != in.end() && !it->is_null()) {
        const bool shaped = it->is_object() && it->contains("kind") && (*it)["kind"].is_string() &&
                            it->contains("token") && (*it)["token"].is_string() &&
                            !(*it)["token"].get_ref<const std::string&>().empty();
        const std::string pk = shaped ? (*it)["kind"].get<std::string>() : std::string();
        if (!shaped || (pk != "playIntegrity" && pk != "appTransaction" && pk != "steamTicket"))
            return make_error(
                who +
                    "with a \"proof\" that is not {\"kind\": \"playIntegrity\" | \"appTransaction\" | \"steamTicket\", "
                    "\"token\": a text} (the token is not shown here)",
                hint);
        if ((*it)["token"].get_ref<const std::string&>().size() > kOwnershipMaxTokenBytes)
            return make_error(
                who + "with a proof token of more than " + std::to_string(kOwnershipMaxTokenBytes) + " bytes", hint);
        proof = Json::object({{"kind", pk}, {"token", (*it)["token"]}});
    }
    return out;
}

// `text` cut to at most `most` bytes, never inside a UTF-8 character.
std::string cap_text(std::string text, std::size_t most) {
    if (text.size() <= most) return text;
    std::size_t n = most;
    while (n > 0 && (static_cast<unsigned char>(text[n]) & 0xC0) == 0x80) --n;
    text.resize(n);
    return text;
}

Json unknown_player() { return Json::object({{"id", ""}, {"name", ""}, {"signedIn", false}}); }

// The characters of integrity.token's challenge: URL-safe Base64 (A-Z a-z 0-9 - _ =).
bool challenge_char(unsigned char c) {
    return (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '-' || c == '_' ||
           c == '=';
}

// The character at byte `i` of `s` for a message: ASCII is quoted ("+", " ", "\n"), anything else is named only, so that
// the message is valid UTF-8 whatever bytes the string holds. `position` counts characters from 1.
std::string describe_char(const std::string& s, std::size_t i, std::size_t& position) {
    position = 1 + utf8_length(std::string_view(s).substr(0, i));
    const unsigned char c = static_cast<unsigned char>(s[i]);
    return c < 0x80 ? in_quotes(std::string(1, static_cast<char>(c))) : "a non-ASCII character";
}

// ---------------------------------------------------------------------------------------------- preparing requests --
// A programmer's mistake found before the request leaves the game. Thrown by the helpers below and caught in start();
// it never crosses the module.
struct Bad {
    std::string message, hint;
};
// A request that is well formed but names something the platform does not know (an unfinished transaction that is not
// there): the game gets a rejected Promise with this code, like a store answering unknownId.
struct Reject {
    std::string code, message, hint;
};

const Json& need(const Json& args, const char* key, const char* what) {
    auto it = args.find(key);
    if (it == args.end() || it->is_null())
        throw Bad{std::string("the argument \"") + key + "\" is missing (" + what + ")", {}};
    return *it;
}

const std::string& need_string(const Json& args, const char* key, const char* what) {
    const Json& v = need(args, key, what);
    if (!v.is_string())
        throw Bad{std::string("\"") + key + "\" must be a string (" + what + "), got " + describe_json_value(v), {}};
    return v.get_ref<const std::string&>();
}

double need_number(const Json& args, const char* key, const char* what) {
    const Json& v = need(args, key, what);
    if (!v.is_number() || !std::isfinite(v.get<double>()))
        throw Bad{std::string("\"") + key + "\" must be a finite number (" + what + "), got " + describe_json_value(v),
                  {}};
    return v.get<double>();
}

bool is_whole(double v) { return std::floor(v) == v && std::fabs(v) < 9e15; }

template <class T>
std::vector<std::string> ids_of(const std::vector<T>& v) {
    std::vector<std::string> out;
    for (const T& e : v) out.push_back(e.id);
    return out;
}

// The catalog entry `id` of one section, or the teaching error. `phrase`: "an achievement", `section`: "achievements".
template <class T>
const T& lookup(const std::vector<T>& entries, const std::string& id, const char* phrase, const char* section,
                const char* example) {
    for (const T& e : entries)
        if (e.id == id) return e;
    const std::vector<std::string> ids = ids_of(entries);
    const std::string best = closest_match(id, ids);
    std::string message = in_quotes(id) + " is not " + phrase + " of this game";
    if (ids.empty()) message += ": the game declares none";
    if (!best.empty()) message += " (did you mean " + in_quotes(best) + "?)";
    message += "; declare it in factoria.json platform." + std::string(section);
    std::string hint;
    if (ids.empty()) {
        if (std::string(section) == "ads.placements")
            hint = std::string("Add it to factoria.json, e.g. \"platform\": {\"ads\": {\"placements\": [") + example +
                   "]}}.";
        else
            hint = std::string("Add it to factoria.json, e.g. \"platform\": {\"") + section + "\": [" + example + "]}.";
    } else {
        hint = std::string("The game's ") + (std::string(section) == "ads.placements" ? "placements" : section) + ":";
        for (std::size_t i = 0; i < ids.size() && i < 12; ++i) hint += (i ? ", " : " ") + in_quotes(ids[i]);
        if (ids.size() > 12) hint += ", ... (" + std::to_string(ids.size() - 12) + " more)";
        hint += ".";
    }
    throw Bad{std::move(message), std::move(hint)};
}

struct PrepareContext {
    const PlatformCatalog& catalog;
    const std::string& backend;
    const std::map<std::string, std::string>& transactions;  // transactionId -> product id
    const PlatformServices::Translator& translator;
    CalendarDate today;
    std::optional<bool> underAge;  // what the game told ads.setUnderAge, if it did
    bool release = false;
    const NetworkPolicy& network;
};

// The key of the board a score belongs to: "" for allTime, the day for daily, the Monday of the week for weekly.
std::string period_key(const std::string& period, const CalendarDate& today) {
    if (period == "daily") return today.iso();
    if (period == "weekly") {
        const long days = today.days_since_epoch();
        return calendar_date_from_days(days - (((days + 3) % 7) + 7) % 7).iso();  // 1970-01-01 was a Thursday
    }
    return {};
}

// The text of a catalog entry in the current language: its locale key translated, else the plain text, else the key.
std::string localized(const std::string& text, const std::string& key, const PlatformServices::Translator& translate) {
    if (key.empty()) return text;
    if (translate)
        if (auto t = translate(key)) return *t;
    return text.empty() ? key : text;
}

Json id_pair(const PlatformEntry& e, const std::string& backend) {
    return Json::object({{"id", e.id}, {"storeId", e.store_id(backend)}});
}

template <class T>
Json id_pairs(const std::vector<T>& entries, const std::string& backend) {
    Json a = Json::array();
    for (const T& e : entries) a.push_back(id_pair(e, backend));
    return a;
}

Json product_args(const PlatformProduct& p, const std::string& backend, bool withCatalogData,
                  const PlatformServices::Translator& tr) {
    Json j = id_pair(p, backend);
    j["type"] = p.type;
    if (withCatalogData) {  // for backends that have no store to ask (the fake); real stores answer with their own
        j["title"] = localized(p.title, p.titleKey, tr);
        j["description"] = localized(p.description, p.descriptionKey, tr);
        j["price"] = p.price;
        j["currency"] = p.currency;
    }
    return j;
}

const char* kAchievementExample = "{\"id\": \"first_win\", \"name\": \"First win\"}";

// leaderboards.submit's proof options (docs/platform/PLATFORM_VALIDATOR.md, "Scores"): `proof` ("none", "replay" or
// "limits"; the board's own `proof` when the call has none), `level` and `timeMs`. Only a proved submit puts "proof" in
// `out`: a call without the option stays as it always was.
void prepare_proof(const Json& in, const PlatformLeaderboard& l, Json& out) {
    static const std::vector<std::string> proofs = {"none", "replay", "limits"};
    std::string proof = l.proof;
    if (auto it = in.find("proof"); it != in.end() && !it->is_null()) {
        if (!it->is_string() || !contains(proofs, it->get<std::string>())) {
            const std::string best = it->is_string() ? closest_match(it->get<std::string>(), proofs) : std::string();
            throw Bad{"\"proof\" must be \"none\", \"replay\" or \"limits\", got " + describe_json_value(*it) +
                          (best.empty() ? std::string() : " (did you mean " + in_quotes(best) + "?)"),
                      "\"replay\" sends the run's input recording to the validator, \"limits\" lets it refuse an "
                      "impossible score without one, \"none\" submits as before."};
        }
        proof = it->get<std::string>();
    }
    std::string level;
    if (auto it = in.find("level"); it != in.end() && !it->is_null()) {
        const bool ok = it->is_string() && !it->get<std::string>().empty() && it->get<std::string>().size() <= 64 &&
                        it->get<std::string>().find_first_not_of(
                            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_.-") == std::string::npos;
        if (!ok)
            throw Bad{"\"level\" must be a name of 1 to 64 letters, digits, '_', '.' or '-', got " +
                          describe_json_value(*it),
                      "It names the level the score was made in, as factoria.json limits.minTimeMs does: { level: "
                      "\"forest_2\" }."};
        level = it->get<std::string>();
    }
    std::optional<long long> timeMs;
    if (auto it = in.find("timeMs"); it != in.end() && !it->is_null()) {
        const double t = it->is_number() ? it->get<double>() : -1.0;
        if (!(t >= 0.0) || !is_whole(t) || t > 9e12)
            throw Bad{"\"timeMs\" must be a whole number of milliseconds from 0, got " + describe_json_value(*it),
                      "It is how long the run took (game.time * 1000, rounded): { timeMs: 83450 }."};
        timeMs = static_cast<long long>(t);
    }
    if (proof == "none") return;
    if (proof == "replay" && l.proof != "replay")
        throw Bad{
            "the leaderboard " + in_quotes(l.id) + " does not declare \"proof\": \"replay\", so the engine does " +
                "not record the run to send it",
            "Add \"proof\": \"replay\" to this leaderboard in factoria.json platform.leaderboards (the engine then "
            "records the input from the first frame), or submit with { proof: \"none\" }."};
    if (proof == "limits" && !l.limits.any())
        throw Bad{"the leaderboard " + in_quotes(l.id) +
                      " declares no \"limits\", so there is nothing to check a score against",
                  "Add \"limits\": {\"maxScore\": 50000, \"minTimeMs\": {\"level1\": 30000}} to this leaderboard in "
                  "factoria.json platform.leaderboards."};
    out["proof"] = proof;
    if (!level.empty()) out["level"] = level;
    if (timeMs) out["timeMs"] = *timeMs;
    // With Steam the validator asks Steam who the player is: the session ticket (platform.integrity.token) and the challenge it was
    // made for ride with a proved score (the game's script adds them; they never reach the store backend).
    for (const char* name : {"ticket", "identity"}) {
        const auto it = in.find(name);
        if (it == in.end() || it->is_null()) continue;
        if (!it->is_string() || it->get_ref<const std::string&>().size() > 16 * 1024)
            throw Bad{std::string("\"") + name + "\" must be a string of at most 16 KB, got " +
                          describe_json_value(*it),
                      "It is the Steam session ticket (platform.integrity.token) and the challenge it was made for."};
        out[name] = *it;
    }
}

// The arguments a backend receives for `method` (the table of docs/PLATFORM.md), from the ones the script gave.
Json prepare(const std::string& method, const Json& in, const PrepareContext& c) {
    const PlatformCatalog& cat = c.catalog;
    const std::string& be = c.backend;
    if (!in.is_object()) throw Bad{"the arguments must be an object, got " + describe_json_value(in), {}};

    if (method == "player.signIn") return Json::object();

    if (method == "achievements.unlock" || method == "achievements.progress") {
        const auto& a = lookup(cat.achievements, need_string(in, "id", "the id of an achievement"), "an achievement",
                               "achievements", kAchievementExample);
        Json out = id_pair(a, be);
        if (method == "achievements.progress") {
            const double p = need_number(in, "progress", "a fraction from 0 to 1");
            if (p < 0.0 || p > 1.0)
                throw Bad{"\"progress\" must be a fraction from 0 to 1, got " + describe_json_value(in["progress"]),
                          "Report 0.5 for half way; 1 unlocks the achievement."};
            out["progress"] = p;
        }
        return out;
    }
    if (method == "achievements.list" || method == "achievements.reset") {
        Json list = id_pairs(cat.achievements, be);
        if (method ==
            "achievements.list")  // the catalog's texts, in the current language, for a backend with none of its own
            for (std::size_t i = 0; i < list.size(); ++i) {
                list[i]["name"] = localized(cat.achievements[i].name, cat.achievements[i].nameKey, c.translator);
                list[i]["description"] =
                    localized(cat.achievements[i].description, cat.achievements[i].descriptionKey, c.translator);
            }
        return Json::object({{"achievements", std::move(list)}});
    }

    if (method == "stats.get" || method == "stats.set" || method == "stats.add") {
        const auto& s = lookup(cat.stats, need_string(in, "id", "the id of a stat"), "a stat", "stats",
                               "{\"id\": \"wins\", \"type\": \"int\"}");
        Json out = id_pair(s, be);
        out["type"] = s.type;
        if (method == "stats.set") {
            const double v = need_number(in, "value", "the new value of the stat");
            if (s.type == "int") {
                if (!is_whole(v))
                    throw Bad{"the stat " + in_quotes(s.id) + " is an int: \"value\" must be a whole number, got " +
                                  describe_json_value(in["value"]),
                              "Declare it with \"type\": \"float\" in factoria.json platform.stats to keep fractions."};
                out["value"] = static_cast<long long>(v);
            } else {
                out["value"] = v;
            }
        }
        if (method == "stats.add") {
            const double d = need_number(in, "delta", "the amount to add to the stat");
            if (s.type == "int" && !is_whole(d))
                throw Bad{"the stat " + in_quotes(s.id) + " is an int: \"delta\" must be a whole number, got " +
                              describe_json_value(in["delta"]),
                          "Declare it with \"type\": \"float\" in factoria.json platform.stats to keep fractions."};
            out["delta"] = d;
        }
        return out;
    }

    if (method == "leaderboards.submit" || method == "leaderboards.entries") {
        const auto& l = lookup(cat.leaderboards, need_string(in, "id", "the id of a leaderboard"), "a leaderboard",
                               "leaderboards", "{\"id\": \"high_score\", \"name\": \"High score\"}");
        Json out = id_pair(l, be);
        out["name"] = localized(l.name, l.nameKey,
                                c.translator);  // in the current language, for backends with no name of their own
        out["order"] = l.order;
        out["period"] =
            l.period;  // the board of "periodKey" (the day, or the Monday of the week; "" for allTime) in "date"'s calendar
        std::string day;  // "day": the board of another day, daily boards only
        if (auto it = in.find("day"); it != in.end() && !it->is_null()) {
            const std::string shown = describe_json_value(*it);
            if (!it->is_string())
                throw Bad{"\"day\" must be a string \"YYYY-MM-DD\", got " + shown, "Example: { day: \"2026-10-23\" }."};
            if (l.period != "daily")
                throw Bad{"\"day\" only addresses a daily board, but " + in_quotes(l.id) + " is " +
                              (l.period.empty() || l.period == "allTime" ? std::string("an allTime board")
                                                                         : "a " + l.period + " board"),
                          "Drop the option, or declare \"period\": \"daily\" for this leaderboard in factoria.json "
                          "platform.leaderboards."};
            auto parsed = parse_calendar_date(it->get<std::string>(), "\"day\"");
            if (!parsed.ok() || it->get<std::string>().size() != 10)
                throw Bad{"\"day\" must be a date \"YYYY-MM-DD\", got " + shown,
                          "Example: { day: \"2026-10-23\" }; game.today().iso is today's local day, "
                          "game.today().utc.iso the UTC one."};
            day = parsed->iso();
            // Game Center and Play Games only know the store's own current day.
            if ((be == "apple" || be == "googleplay") && day != c.today.iso() && day != c.today.utc().iso())
                throw Reject{"unsupported",
                             "the " + in_quotes(be) + " backend cannot address the leaderboard " + in_quotes(l.id) +
                                 " on " + day + ": its store only has the current daily board",
                             "Omit \"day\" or pass game.today().utc.iso; other days are kept by the fake and Steam "
                             "backends only."};
        }
        out["periodKey"] = day.empty() ? period_key(l.period, c.today) : day;
        out["date"] = c.today.iso();
        if (method == "leaderboards.submit") {
            const double score = need_number(in, "score", "the score to submit");
            if (!is_whole(score))
                throw Bad{
                    "\"score\" must be a whole number, got " + describe_json_value(in["score"]),
                    "Stores keep integer scores: submit a time in milliseconds (1234) instead of seconds (1.234)."};
            out["score"] = static_cast<long long>(score);
            prepare_proof(in, l, out);
        } else {
            std::string range = "top";
            if (auto it = in.find("range"); it != in.end() && !it->is_null()) {
                const std::vector<std::string> ranges = {"top", "around", "friends"};
                if (!it->is_string() || !contains(ranges, it->get<std::string>())) {
                    const std::string best =
                        it->is_string() ? closest_match(it->get<std::string>(), ranges) : std::string();
                    throw Bad{"\"range\" must be one of \"top\", \"around\", \"friends\", got " +
                                  describe_json_value(*it) +
                                  (best.empty() ? std::string() : " (did you mean " + in_quotes(best) + "?)"),
                              "\"top\" is the best entries, \"around\" the ones next to the player, \"friends\" the "
                              "player's friends."};
                }
                range = it->get<std::string>();
            }
            double count = 10;
            if (auto it = in.find("count"); it != in.end() && !it->is_null())
                count = need_number(in, "count", "how many entries");
            if (!is_whole(count) || count < 1 || count > 100)
                throw Bad{"\"count\" must be a whole number from 1 to 100, got " + describe_json_value(in["count"]),
                          "Ask for a page of entries, e.g. { count: 10 }."};
            out["range"] = range;
            out["count"] = static_cast<long long>(count);
        }
        return out;
    }

    if (method.rfind("cloud.", 0) == 0) {
        if (method == "cloud.list") return Json::object();
        const std::string& key = need_string(in, "key", "the name of the saved data");
        if (!valid_cloud_key(key))
            throw Bad{"the cloud key " + in_quotes(key) + " is not valid; use 1-64 letters, digits, '_', '.' or '-'",
                      "Example: platform.cloud.save(\"slot1\", data)."};
        Json out = Json::object({{"key", key}});
        if (method == "cloud.save") out["data"] = need_string(in, "data", "the saved value as JSON text");
        return out;
    }

    if (method == "purchases.products") {
        Json list = Json::array();
        if (auto it = in.find("ids"); it != in.end() && !it->is_null()) {
            if (!it->is_array())
                throw Bad{"\"ids\" must be an array of product ids, got " + describe_json_value(*it), {}};
            for (const Json& id : *it) {
                if (!id.is_string())
                    throw Bad{"\"ids\" must hold product ids (strings), got " + describe_json_value(id), {}};
                list.push_back(
                    product_args(lookup(cat.products, id.get<std::string>(), "a product", "products",
                                        "{\"id\": \"gems_100\", \"type\": \"consumable\", \"title\": \"100 gems\"}"),
                                 be, true, c.translator));
            }
        } else {
            for (const PlatformProduct& p : cat.products) list.push_back(product_args(p, be, true, c.translator));
        }
        return Json::object({{"products", list}});
    }
    if (method == "purchases.restore") {
        Json list = Json::array();
        for (const PlatformProduct& p : cat.products) list.push_back(product_args(p, be, false, c.translator));
        return Json::object({{"products", list}});
    }
    if (method == "purchases.buy") {
        const auto& p = lookup(cat.products, need_string(in, "id", "the id of a product"), "a product", "products",
                               "{\"id\": \"gems_100\", \"type\": \"consumable\", \"title\": \"100 gems\"}");
        return product_args(p, be, false, c.translator);
    }
    if (method == "purchases.finish") {
        const std::string& tx = need_string(in, "transactionId", "the transactionId of a purchase result or event");
        auto it = c.transactions.find(tx);
        if (it == c.transactions.end())
            throw Reject{"unknownId", "the transaction " + in_quotes(tx) + " is not one this game was told about",
                         "Pass the transactionId of a purchases.buy() result, a platform.on(\"purchase\") event or a "
                         "restore() entry, and finish "
                         "each transaction once."};
        const PlatformProduct* p = cat.find_product(it->second);
        Json out = p ? product_args(*p, be, false, c.translator)
                     : Json::object({{"id", it->second}, {"storeId", it->second}, {"type", "consumable"}});
        out["transactionId"] = tx;
        return out;
    }

    if (method == "http.fetch") {
        const std::string& urlText = need_string(in, "url", "the address to call, https://host/path");
        Result<HttpUrl> url = check_http_url(urlText, c.network);
        if (!url.ok()) throw Bad{url.error().message, url.error().hint};
        std::string verb = "GET";
        if (auto it = in.find("method"); it != in.end() && !it->is_null()) {
            if (!it->is_string())
                throw Bad{"\"method\" must be a string, got " + describe_json_value(*it),
                          "Use \"GET\", \"POST\", \"PUT\", \"PATCH\", \"DELETE\" or \"HEAD\"."};
            verb = it->get<std::string>();
            for (char& ch : verb) ch = static_cast<char>(std::toupper(static_cast<unsigned char>(ch)));
            const std::vector<std::string> verbs = {"GET", "HEAD", "POST", "PUT", "PATCH", "DELETE"};
            if (!contains(verbs, verb)) {
                const std::string best = closest_match(verb, verbs);
                throw Bad{in_quotes(it->get<std::string>()) +
                              " is not a method http.fetch sends; use GET, HEAD, POST, PUT, PATCH or DELETE" +
                              (best.empty() ? std::string() : " (did you mean " + in_quotes(best) + "?)"),
                          "Example: http.fetch(url, { method: \"POST\", body: \"...\" })."};
            }
        }
        Json headers = Json::object();
        if (auto it = in.find("headers"); it != in.end() && !it->is_null()) {
            if (!it->is_object())
                throw Bad{"\"headers\" must be an object of strings, got " + describe_json_value(*it),
                          "Example: { headers: { Authorization: \"Bearer abc\" } }."};
            static const std::vector<std::string> forbidden = {
                "host", "content-length", "connection", "transfer-encoding",   "upgrade",         "expect",
                "te",   "trailer",        "keep-alive", "proxy-authorization", "proxy-connection"};
            if (it->size() > 32)
                throw Bad{"\"headers\" has " + std::to_string(it->size()) + " entries; the most is 32", {}};
            std::set<std::string> seen;
            std::size_t total = 0;
            for (auto h = it->begin(); h != it->end(); ++h) {
                const std::string& name = h.key();
                if (name.empty() || !std::all_of(name.begin(), name.end(), [](unsigned char ch) {
                        return std::isalnum(ch) || std::strchr("!#$%&'*+-.^_`|~", ch);
                    }))
                    throw Bad{"the header name " + in_quotes(name) + " is not valid",
                              "A header name has letters, digits and - (for example \"Content-Type\")."};
                std::string key = name;
                for (char& ch : key) ch = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
                if (contains(forbidden, key) || key.rfind("sec-", 0) == 0)
                    throw Bad{"the header " + in_quotes(name) + " is set by the system and cannot be changed",
                              "Remove it; the system sets Host, Content-Length, Connection and the like itself."};
                if (!seen.insert(key).second)
                    throw Bad{"the header " + in_quotes(name) + " is given twice (header names ignore case)",
                              "Keep one."};
                if (!h.value().is_string())
                    throw Bad{"the header " + in_quotes(name) + " must be a string, got " +
                                  describe_json_value(h.value()),
                              "Convert it first: { \"X-Level\": String(level) }."};
                const std::string& value = h.value().get_ref<const std::string&>();
                if (std::any_of(value.begin(), value.end(), [](unsigned char ch) { return ch < 0x20 && ch != '\t'; }) ||
                    value.size() > 4096)
                    throw Bad{"the value of the header " + in_quotes(name) +
                                  " has a line break or control character, or is longer than 4096 bytes",
                              {}};
                total += name.size() + value.size();
                headers[name] = value;
            }
            if (total > 16 * 1024)
                throw Bad{"the headers are " + std::to_string(total) + " bytes; the most is 16384", {}};
        }
        Json out = Json::object(
            {{"url", url->url}, {"host", url->host}, {"method", verb}, {"headers", headers}, {"timeout", 15.0}});
        if (auto it = in.find("body"); it != in.end() && !it->is_null()) {
            if (!it->is_string())
                throw Bad{
                    "\"body\" must be a string, got " + describe_json_value(*it),
                    "http.fetch turns an object into JSON for you; at this level pass text: JSON.stringify(value)."};
            if (verb == "GET" || verb == "HEAD")
                throw Bad{"a " + verb + " request cannot have a body",
                          "Use method \"POST\" (or PUT, PATCH), or move the data into the URL's query."};
            if (it->get_ref<const std::string&>().size() > 1024 * 1024)
                throw Bad{
                    "\"body\" is " + std::to_string(it->get_ref<const std::string&>().size()) +
                        " bytes; the most is 1048576 (1 MB)",
                    "http.fetch is for small texts; send big files through the store's cloud save or your own upload."};
            out["body"] = *it;
        }
        if (auto it = in.find("timeout"); it != in.end() && !it->is_null()) {
            if (!it->is_number() || !std::isfinite(it->get<double>()) || it->get<double>() <= 0.0 ||
                it->get<double>() > 120.0)
                throw Bad{"\"timeout\" must be a number of seconds above 0 and at most 120, got " +
                              describe_json_value(*it),
                          "The default is 15 seconds: { timeout: 30 }."};
            out["timeout"] = it->get<double>();
        }
        return out;
    }

    if (method.rfind("ads.", 0) == 0) {
        // What every ads request carries for the network: who plays and whether the game is shipped. A game for children
        // counts every player as under age; "mixed" and "general" games pass what ads.setUnderAge said (null: not asked).
        const bool children = cat.adsAudience == "children";
        Json out = Json::object();
        if (method == "ads.available" || method == "ads.showRewarded") {
            const auto& pl = lookup(cat.placements, need_string(in, "placement", "the id of an ad placement"),
                                    "an ad placement", "ads.placements", "{\"id\": \"more_time\"}");
            // `ids` is every network's id of the placement: AdMob has one ad unit per platform (the Android one is ids.admob, the
            // iOS one ids.admob_ios), and only the plugin knows which platform it runs on.
            Json ids = Json::object();
            for (const auto& [network, unit] : pl.ids) ids[network] = unit;
            out = Json::object({{"placement", pl.id}, {"adUnitId", pl.store_id(be)}, {"type", pl.type}, {"ids", ids}});
        } else if (method == "ads.setUnderAge") {
            const Json& v = need(in, "underAge", "true when the player is under the age of consent");
            if (!v.is_boolean())
                throw Bad{
                    "\"underAge\" must be true or false, got " + describe_json_value(v),
                    "Ask the player's age with a neutral screen (the menu kit's ageGate part) and pass the answer: "
                    "platform.ads.setUnderAge(age < 16)."};
            if (children && !v.get<bool>())
                throw Bad{"platform.ads.audience is \"children\": every player counts as a child, so underAge cannot "
                          "be false",
                          "Remove the setUnderAge(false) call, or set \"audience\" to \"mixed\" in factoria.json "
                          "platform.ads if adults play too."};
            out = Json::object({{"underAge", v.get<bool>()}});
        }
        out["audience"] = cat.adsAudience;
        if (method != "ads.setUnderAge")
            out["underAge"] = children ? Json(true) : c.underAge ? Json(*c.underAge) : Json(nullptr);
        out["release"] = c.release;
        return out;
    }

    if (method == "overlay.open") {
        const std::string& page =
            need_string(in, "page", "\"achievements\", \"leaderboards\", \"friends\" or \"store\"");
        const std::vector<std::string> pages = {"achievements", "leaderboards", "friends", "store"};
        if (!contains(pages, page)) {
            const std::string best = closest_match(page, pages);
            throw Bad{in_quotes(page) +
                          " is not an overlay page; use \"achievements\", \"leaderboards\", \"friends\" or \"store\"" +
                          (best.empty() ? std::string() : " (did you mean " + in_quotes(best) + "?)"),
                      "Example: platform.overlay.open(\"achievements\")."};
        }
        Json out = Json::object({{"page", page}});
        if (auto it = in.find("id"); it != in.end() && !it->is_null()) {
            if (!it->is_string()) throw Bad{"\"id\" must be a string, got " + describe_json_value(*it), {}};
            const std::string& id = it->get_ref<const std::string&>();
            if (page == "friends")
                throw Bad{"the \"friends\" page takes no id", "Call platform.overlay.open(\"friends\")."};
            if (page == "achievements")
                out.update(
                    id_pair(lookup(cat.achievements, id, "an achievement", "achievements", kAchievementExample), be));
            else if (page == "leaderboards")
                out.update(id_pair(lookup(cat.leaderboards, id, "a leaderboard", "leaderboards",
                                          "{\"id\": \"high_score\", \"name\": \"High score\"}"),
                                   be));
            else
                out.update(id_pair(lookup(cat.products, id, "a product", "products",
                                          "{\"id\": \"gems_100\", \"type\": \"consumable\", \"title\": \"100 gems\"}"),
                                   be));
        }
        return out;
    }

    if (method == "presence.set") {
        const std::string& text = need_string(in, "text", "the text friends see; \"\" clears it");
        Json data = Json::object();
        if (auto it = in.find("data"); it != in.end() && !it->is_null()) {
            if (!it->is_object())
                throw Bad{"\"data\" must be an object of string values, got " + describe_json_value(*it), {}};
            for (auto di = it->begin(); di != it->end(); ++di)
                if (!di->is_string())
                    throw Bad{"presence data values must be strings; " + in_quotes(di.key()) + " is " +
                                  describe_json_value(*di),
                              "Write numbers as text: { score: String(score) }."};
            data = *it;
        }
        return Json::object({{"text", text}, {"data", data}});
    }

    if (method == "wallet.balance" || method == "wallet.spend") {
        Json out = Json::object();
        for (const char* name : {"ticket", "identity"}) {
            const auto it = in.find(name);
            if (it == in.end() || it->is_null()) continue;
            if (!it->is_string())
                throw Bad{
                    std::string("\"") + name + "\" must be a string, got " + describe_json_value(*it),
                    "It is the Steam session ticket (platform.integrity.token) and the challenge it was made for."};
            if (it->get_ref<const std::string&>().size() > 16 * 1024)
                throw Bad{std::string("\"") + name + "\" is too long", {}};
            out[name] = *it;
        }
        if (method == "wallet.balance") return out;
        const std::string& currency =
            need_string(in, "currency", "the currency to take, as the catalog of the validator names it");
        const bool nameOk = !currency.empty() && currency.size() <= 32 &&
                            std::all_of(currency.begin(), currency.end(),
                                        [](unsigned char ch) { return std::isalnum(ch) || ch == '_' || ch == '-'; });
        if (!nameOk)
            throw Bad{
                "\"currency\" " + in_quotes(currency) + " is not a currency name",
                "Use 1 to 32 letters, digits, '_' or '-': the name in the product's \"currency\" of validator.json."};
        const double amount = need_number(in, "amount", "how much to take, a whole number from 1");
        if (!is_whole(amount) || amount < 1.0 || amount > 1e9)
            throw Bad{"\"amount\" must be a whole number from 1 to 1000000000, got " +
                          describe_json_value(in["amount"]),
                      "Example: platform.wallet.spend(\"gems\", 30, \"shop-17\")."};
        const std::string& key = need_string(in, "key", "the idempotency key of this spend");
        const bool keyOk =
            !key.empty() && key.size() <= 128 && std::all_of(key.begin(), key.end(), [](unsigned char ch) {
                return std::isalnum(ch) || ch == '.' || ch == '_' || ch == ':' || ch == '-';
            });
        if (!keyOk)
            throw Bad{"\"key\" " + in_quotes(key) + " is not an idempotency key",
                      "Use 1 to 128 letters, digits, '.', '_', ':' or '-'. The same key asked again takes nothing "
                      "more, so make "
                      "one per purchase of the player (\"shop-\" plus a counter you save) and keep it until the call "
                      "answered."};
        out["currency"] = currency;
        out["amount"] = static_cast<long long>(amount);
        out["key"] = key;
        if (auto it = in.find("reason"); it != in.end() && !it->is_null()) {
            if (!it->is_string() || it->get_ref<const std::string&>().size() > 128)
                throw Bad{"\"reason\" must be a text of at most 128 bytes, got " + describe_json_value(*it), {}};
            out["reason"] = *it;
        }
        return out;
    }

    if (method == "integrity.token") {
        const std::string hint = "Make the challenge on your server: 16 or more random bytes as URL-safe Base64 (a "
                                 "nonce), send it to the game, and check it "
                                 "inside the decoded token; a token without a fresh challenge can be replayed.";
        const auto it = in.find("challenge");
        if (it == in.end() || it->is_null())
            throw Bad{"the argument \"challenge\" is missing (a nonce from your server, 16 to 500 characters of "
                      "URL-safe Base64)",
                      hint};
        if (!it->is_string())
            throw Bad{"\"challenge\" must be a string (a nonce from your server, 16 to 500 characters of URL-safe "
                      "Base64), got " +
                          describe_json_value(*it),
                      hint};
        const std::string& challenge = it->get_ref<const std::string&>();
        for (std::size_t i = 0; i < challenge.size(); ++i) {
            if (challenge_char(static_cast<unsigned char>(challenge[i]))) continue;
            std::size_t position = 0;
            const std::string what = describe_char(challenge, i, position);
            throw Bad{"the challenge has " + (what[0] == '"' ? "the character " : std::string()) + what +
                          " at position " + std::to_string(position) +
                          "; only A-Z a-z 0-9 - _ = are allowed (URL-safe Base64)",
                      hint + (challenge[i] == '+' || challenge[i] == '/'
                                  ? " Standard Base64 writes + and /; URL-safe Base64 writes - and _ instead."
                                  : std::string())};
        }
        if (challenge.size() < 16 || challenge.size() > 500)
            throw Bad{"the challenge is too " + std::string(challenge.size() < 16 ? "short" : "long") + ": " +
                          std::to_string(challenge.size()) + " characters, it needs 16 to 500",
                      hint};
        return Json::object({{"challenge", challenge}});
    }

    if (method == "remotePlay.sessions" || method == "ownership.get") return Json::object();

    throw Bad{"no preparation for " + method, "This is an engine bug; report it."};
}

}  // namespace

Result<Json> normalise_ownership_answer(const Json& in, const std::string& backendName, Json& proof) {
    return normalise_ownership(in, backendName, proof);
}

// ------------------------------------------------------------------------------------------------------- state ----
struct PlatformSink::State {
    std::mutex mutex;              // guards everything below: backends answer from any thread
    std::uint64_t generation = 1;  // of the current backend: a replaced backend's sink does nothing
    std::uint64_t nextId = 1;
    PlatformCatalog catalog;
    PlatformServices::Translator translator;
    PlatformServices::DateSource dateSource;
    bool release = false;
    std::string backendName = "none";
    std::string
        adsBackendName;  // the ads backend, "" when there is none (the store backend then serves ads, if it offers them)
    std::string
        httpBackendName;  // the http backend, "" when there is none (the store backend then serves http, if it offers it: the fake)
    std::vector<std::string> storeServices, adsServices, httpServices, services;  // `services`: all together
    std::optional<bool> underAge;                                                 // the answer of ads.setUnderAge
    NetworkPolicy network;  // factoria.json "network": the hosts http.fetch may call

    void rebuild_services() {
        services = storeServices;
        // An http backend decides alone whether http is offered: a client that cannot run (no libcurl) must not fall back to the fake.
        if (!httpBackendName.empty())
            services.erase(std::remove(services.begin(), services.end(), std::string("http")), services.end());
        for (const std::vector<std::string>* more : {&adsServices, &httpServices})
            for (const std::string& s : *more)
                if (!contains(services, s)) services.push_back(s);
    }

    struct Pending {
        std::string method;
        Json args;                // as the backend got them
        std::uint64_t frame = 0;  // the engine frame of the request (for the http log)
        double deadline =
            -1.0;              // on the clock: the engine answers "network" from here on; < 0 = none (the fake backend)
        double seconds = 0.0;  // the time the request was given, for the message
        int route = 0;         // who got it: 0 the store backend, 1 the ads backend, 2 the http backend
        std::uint64_t gateKey =
            0;       // an integrity.token the purchase gate asked for (its answer goes to that job, not to the game)
        Json merge;  // fields added to a successful answer (a proved score the validator accepted: proof, verified)
        std::size_t gateEntry = 0;  // with gateKey: the entry of the job the token is for
    };
    std::map<std::uint64_t, Pending> pending;
    // The http log (log_http): requests in the order they were made, each with its answer once it has one.
    const std::uint64_t* frameClock = nullptr;
    bool logHttp = false;
    std::deque<std::pair<std::uint64_t, std::optional<HttpLogEntry>>> httpLog;
    std::vector<PlatformAnswer> answers;
    std::vector<PlatformEvent> events;
    std::vector<Json> lobbyMessages;
    Json player = unknown_player();
    std::map<std::string, std::string> transactions;  // transactionId -> catalog product id, until finished

    // The request start() is handing to the backend: an answer given on this thread, inside request(), is returned by
    // start() instead of being queued.
    std::uint64_t startingId = 0;
    std::thread::id startingThread;
    std::optional<PlatformAnswer> syncAnswer;

    bool warnedLate = false;
    std::set<std::string> warnedEvents;

    PlatformServices::Clock clock;  // empty = std::chrono::steady_clock
    std::map<std::string, double> timeoutOverrides;
    std::uint64_t droppedEvents = 0, droppedAnswers = 0, timedOut = 0;
    bool warnedEventOverflow = false, warnedAnswerOverflow = false, warnedLatePurchase = false;
    // purchases.buy / .restore the engine gave up on (by id; the oldest go past kPlatformMaxWatchedPurchases): a successful answer that
    // still comes means the store took the money, so it is delivered as a `purchase` event instead of being ignored.
    struct Watched {
        std::string method;
        Json args;
    };
    std::map<std::uint64_t, Watched> watched;

    double now() const {
        if (clock) return clock();
        return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
    }

    // Seconds `method` may stay unanswered (PlatformServices::request_timeout); the lock is held.
    double timeout_for(const std::string& method, const Json& args) const {
        const auto over = timeoutOverrides.find(method);
        if (method == "http.fetch") {
            double own = 15.0;  // prepare() always sets "timeout"; a request that skipped it gets the default
            if (args.is_object())
                if (auto it = args.find("timeout"); it != args.end() && it->is_number())
                    own = std::clamp(it->get<double>(), 0.0, 120.0);
            return own + (over != timeoutOverrides.end() ? over->second : kPlatformHttpGraceSeconds);
        }
        if (over != timeoutOverrides.end()) return over->second;
        for (const char* interactive :
             {"purchases.buy", "purchases.restore", "ads.showRewarded", "ads.privacyOptions", "player.signIn"})
            if (method == interactive) return kPlatformInteractiveTimeoutSeconds;
        for (const char* flow : {"ads.consent", "ads.available", "ads.setUnderAge"})
            if (method == flow) return kPlatformAdsFlowTimeoutSeconds;
        return kPlatformDefaultTimeoutSeconds;
    }

    // Keeps the queue at its cap: the OLDEST entries go (counted; one warning per session).
    template <class T>
    void cap_queue(std::vector<T>& queue, std::size_t cap, std::uint64_t& dropped, bool& warned, const char* what) {
        if (queue.size() <= cap) return;
        const std::size_t extra = queue.size() - cap;
        queue.erase(queue.begin(), queue.begin() + static_cast<std::ptrdiff_t>(extra));
        dropped += extra;
        if (!warned) {
            warned = true;
            FA_WARN("platform",
                    "{} {} are waiting for the game and the limit is {}: the oldest are dropped (counted in "
                    "platform.state()). "
                    "Take them every frame; a script layer that is not running cannot receive them.",
                    what, queue.size() + extra, cap);
        }
    }

    // Keeps the event queue at its cap. The oldest events that are not purchases go first (overlay, player, remotePlay: a later one
    // says the same), a `purchase` only when nothing else is left: it carries a transaction the game must grant and finish.
    void cap_events() {
        if (events.size() <= kPlatformMaxQueuedEvents) return;
        std::size_t extra = events.size() - kPlatformMaxQueuedEvents;
        const std::size_t total = extra;
        bool lostPurchase = false;
        std::vector<PlatformEvent> kept;
        kept.reserve(events.size() - extra);
        for (auto& e : events) {
            if (extra > 0 && e.name != "purchase")
                --extra;
            else
                kept.push_back(std::move(e));
        }
        if (extra > 0) {  // everything left is a purchase: the oldest go
            kept.erase(kept.begin(), kept.begin() + static_cast<std::ptrdiff_t>(extra));
            lostPurchase = true;
        }
        events = std::move(kept);
        droppedEvents += total;
        if (!warnedEventOverflow) {
            warnedEventOverflow = true;
            FA_WARN("platform",
                    "{} platform events are waiting for the game and the limit is {}: the oldest {} dropped{} (counted "
                    "in platform.state()). "
                    "Take them every frame; a script layer that is not running cannot receive them.",
                    events.size() + total, kPlatformMaxQueuedEvents, total,
                    lostPurchase ? ", PURCHASES among them" : " (never a purchase)");
        }
    }

    // The catalog id of a product as a backend wrote it: a store id, or already the catalog id.
    std::string product_id_from(const std::string& v) const {
        if (catalog.find_product(v)) return v;
        for (const PlatformProduct& p : catalog.products)
            if (p.store_id(backendName) == v) return p.id;
        return v;
    }

    // `productId` of a purchase result, event or restore entry is the catalog id; `fallback` is the product asked for.
    void fix_purchase(Json& o, const std::string& fallback) const {
        if (!o.is_object()) return;
        std::string pid = fallback;
        for (const char* key : {"productId", "id", "storeId"})
            if (auto it = o.find(key); it != o.end() && it->is_string() && !it->get<std::string>().empty()) {
                pid = it->get<std::string>();
                break;
            }
        if (pid.empty()) return;
        o["productId"] = product_id_from(pid);
        o.erase("id");  // the store's name for the product: the game gets the catalog's, as productId
        o.erase("storeId");
    }

    void remember(const Json& o) {
        if (!o.is_object()) return;
        auto tx = o.find("transactionId");
        if (tx == o.end() || !tx->is_string() || tx->get<std::string>().empty()) return;
        transactions[tx->get<std::string>()] = o.value("productId", std::string());
    }

    void fix_result(const Pending& p, Json& result) {
        const std::string& m = p.method;
        if (m == "player.signIn") {
            if (result.is_object()) merge_player(result);
        } else if (m == "achievements.list" || m == "purchases.products") {
            if (!result.is_array()) return;
            const Json* asked =
                m == "achievements.list" && p.args.contains("achievements") ? &p.args["achievements"] : nullptr;
            for (Json& e : result) {
                if (asked && e.is_object())  // a backend list without texts gets the catalog's, as prepared
                    for (const Json& a : *asked) {
                        const std::string id = a.value("id", std::string()), store = a.value("storeId", std::string());
                        if (e.value("id", std::string()) != id && e.value("storeId", std::string()) != store) continue;
                        for (const char* key : {"name", "description"})
                            if (!e.contains(key) && a.contains(key)) e[key] = a[key];
                        break;
                    }
                if (!e.is_object() || e.contains("id") || !e.contains("storeId") || !e["storeId"].is_string()) continue;
                const std::string store = e["storeId"].get<std::string>();
                e["id"] = m == "purchases.products" ? product_id_from(store) : store_to_achievement(store);
            }
        } else if (m == "purchases.buy") {
            fix_purchase(result, p.args.value("id", std::string()));
            // With validation on, the transaction is remembered when the validator grants it (finish_gate_job_locked).
            if (result.is_object() && result.value("status", std::string()) == "purchased" &&
                !catalog.validatePurchases)
                remember(result);
        } else if (m == "purchases.restore") {
            if (!result.is_array()) return;
            for (Json& e : result) {
                fix_purchase(e, std::string());
                if (!catalog.validatePurchases) remember(e);
            }
        } else if (m == "purchases.finish") {
            transactions.erase(p.args.value("transactionId", std::string()));
        }
    }

    std::string store_to_achievement(const std::string& store) const {
        for (const PlatformAchievement& a : catalog.achievements)
            if (a.store_id(backendName) == store) return a.id;
        return store;
    }

    void merge_player(const Json& from) {
        for (const char* key : {"id", "name", "signedIn"})
            if (auto it = from.find(key); it != from.end()) player[key] = *it;
    }

    void complete(std::uint64_t gen, std::uint64_t id, bool ok, Json result, PlatformError error) {
        std::lock_guard<std::mutex> lock(mutex);
        complete_locked(gen, id, ok, std::move(result), std::move(error));
    }

    // An answer for a request the engine already ended: a purchase the store did complete is not lost (docs/PLATFORM.md, "Deadlines").
    void deliver_late(const Watched& w, bool ok, Json& result) {
        if (!ok) return;  // nothing was bought
        std::vector<Json> bought;
        if (w.method == "purchases.buy" && result.is_object() && result.value("status", std::string()) == "purchased") {
            fix_purchase(result, w.args.value("id", std::string()));
            bought.push_back(std::move(result));
        } else if (w.method == "purchases.restore" && result.is_array()) {
            for (Json& e : result)
                if (e.is_object()) {
                    if (!e.contains("status")) e["status"] = "purchased";
                    bought.push_back(std::move(e));
                }
        }
        if (bought.empty()) return;
        if (!warnedLatePurchase) {  // once per session; every one is still delivered
            warnedLatePurchase = true;
            FA_WARN("platform",
                    "backend '{}' answered platform.{} after the engine gave up on it: {} purchase(s) delivered as "
                    "`purchase` events "
                    "(grant them, then finish them). This is logged once.",
                    backendName, w.method, bought.size());
        }
        for (Json& e : bought) emit_locked("purchase", std::move(e));
    }

    // The lock is held and the generation was checked by the caller (complete) or taken under the same lock (frame).
    void complete_locked(std::uint64_t gen, std::uint64_t id, bool ok, Json result, PlatformError error) {
        if (gen != generation) return;
        auto it = pending.find(id);
        if (it == pending.end()) {  // answered twice, or nobody asked
            if (auto w = watched.find(id); w != watched.end()) {
                Watched watch = std::move(w->second);
                watched.erase(w);
                deliver_late(watch, ok, result);
                return;
            }
            if (!warnedLate) {
                warnedLate = true;
                FA_WARN("platform",
                        "backend '{}' answered request {} which is not pending (answered twice, not asked, or after "
                        "its deadline): ignored",
                        backendName, id);
            }
            return;
        }
        Pending p = std::move(it->second);
        pending.erase(it);
        if (p.gateKey != 0) {  // the integrity token a gated purchase asked for: it rides with the purchase
            gate_token_answered_locked(p.gateKey, p.gateEntry, ok, result);
            return;
        }
        // A game sends this answer to its server: one without a token is a failure here, not something to forward.
        if (ok && p.method == "integrity.token" &&
            !(result.is_object() && result.contains("token") && result["token"].is_string())) {
            ok = false;
            error = {"failed",
                     "the " + in_quotes(backendName) +
                         " backend answered integrity.token without a string \"token\": got " +
                         describe_json_value(result),
                     "This is a bug in the backend; the answer must be {\"token\": \"<string>\"}."};
        }
        // The game builds its Response from this answer: a malformed one is a failure here.
        if (ok && p.method == "http.fetch") {
            const bool shaped = result.is_object() && result.contains("status") &&
                                result["status"].is_number_integer() && result.contains("text") &&
                                result["text"].is_string() && result.contains("headers") &&
                                result["headers"].is_object();
            if (!shaped) {
                ok = false;
                error = {"failed",
                         "the " + in_quotes(backendName) +
                             " backend answered http.fetch without {status, headers, text}: got " +
                             describe_json_value(result),
                         "This is a bug in the backend; in a test, script it as game.platform.respond(\"http.fetch\", "
                         "{ status: 200, text: \"...\" })."};
            }
        }
        // The game builds its result from this answer: normalise it, and keep the proof (if any) off the script's copy.
        Json proof;
        if (ok && p.method == "ownership.get") {
            Result<Json> shaped = normalise_ownership(result, backendName, proof);
            if (shaped.ok()) {
                result = std::move(*shaped);
                if (ownershipGate && !proof.is_null() && p.args.is_object() && p.args.contains("nonce") &&
                    p.args["nonce"].is_string()) {
                    OwnershipJob job;
                    job.nonce = p.args["nonce"].get<std::string>();
                    job.proof = std::move(proof);
                    job.device = std::move(result);
                    if (ownershipJobs.size() >=
                        kPlatformMaxOwnershipJobs) {  // the device's answer, and why it is not verified
                        PlatformAnswer busy;
                        busy.id = id;
                        busy.method = p.method;
                        busy.result = std::move(job.device);
                        busy.result["validatorError"] =
                            Json::object({{"code", "busy"},
                                          {"message", "too many ownership proofs are waiting for the validator (" +
                                                          std::to_string(kPlatformMaxOwnershipJobs) +
                                                          "), so this answer is not verified"}});
                        push_answer_locked(std::move(busy));
                        return;
                    }
                    ownershipJobs[id] = std::move(job);
                    ownershipInbox.push_back(id);
                    return;
                }
            } else {
                ok = false;
                error = {"failed", shaped.error().message, shaped.error().hint};
            }
        }
        PlatformAnswer a;
        a.id = id;
        a.method = p.method;
        a.ok = ok;
        a.proof = std::move(proof);
        if (ok) {
            fix_result(p, result);
            if (p.merge.is_object() && result.is_object())
                for (auto m = p.merge.begin(); m != p.merge.end(); ++m) result[m.key()] = m.value();
            if (catalog.validatePurchases && start_gate_for_answer_locked(id, p, result)) return;
            a.result = std::move(result);
        } else {
            if (!contains(platform_error_codes(), error.code)) {
                error.message += (error.message.empty() ? "" : " ") + std::string("(the backend used the error code ") +
                                 in_quotes(error.code) +
                                 ", which is not one of: " + join(platform_error_codes(), ", ") + ")";
                error.code = "failed";
            }
            if (error.message.empty())
                error.message = "the " + in_quotes(backendName) + " backend reported a failure without a message";
            a.error = std::move(error);
        }
        if (logHttp && a.method == "http.fetch") {
            for (auto& slot : httpLog)
                if (slot.first == id) {
                    HttpLogEntry e;
                    e.frame = p.frame;
                    if (a.ok)
                        e.answer = Json::object({{"result", a.result}});
                    else
                        e.answer = Json::object(
                            {{"error", a.error.code}, {"message", a.error.message}, {"hint", a.error.hint}});
                    slot.second = std::move(e);
                    break;
                }
        }
        if (id == startingId && std::this_thread::get_id() == startingThread) {
            syncAnswer = std::move(a);
            return;
        }
        answers.push_back(std::move(a));
        cap_queue(answers, kPlatformMaxQueuedAnswers, droppedAnswers, warnedAnswerOverflow,
                  "answers of platform requests");
    }

    void emit(std::uint64_t gen, const std::string& event, Json data) {
        std::lock_guard<std::mutex> lock(mutex);
        if (gen != generation) return;
        emit_locked(event, std::move(data));
    }

    void emit_locked(const std::string& event, Json data) {
        if (event == "lobby") {  // the lobby client's, not the game's
            if (lobbyMessages.size() < kPlatformMaxQueuedEvents) lobbyMessages.push_back(std::move(data));
            return;
        }
        if (!contains(platform_events(), event)) {
            if (warnedEvents.insert(event).second)
                FA_WARN("platform", "backend '{}' sent the event {} which games do not get (events: {}): dropped",
                        backendName, in_quotes(event), join(platform_events(), ", "));
            return;
        }
        if (event == "purchase" && data.is_object()) {
            fix_purchase(data, std::string());
            const std::string status = data.value("status", std::string());
            if (status == "purchased") {
                if (catalog.validatePurchases) {  // delivered once the validator granted it
                    GateJob job;
                    job.kind = GateJob::Kind::Event;
                    job.entries.push_back({std::move(data), true, GateEntry::Phase::Waiting, {}});
                    submit_gate_locked(std::move(job));
                    return;
                }
                remember(data);
            } else if (status == "revoked")
                transactions.erase(data.value("transactionId", std::string()));  // refunded: nothing left to finish
        } else if (event == "player" && data.is_object()) {
            merge_player(data);
        }
        push_event_locked(event, std::move(data));
    }

    void push_event_locked(const std::string& event, Json data) {
        events.push_back({event, std::move(data)});
        cap_events();
    }

    void push_answer_locked(PlatformAnswer a) {
        answers.push_back(std::move(a));
        cap_queue(answers, kPlatformMaxQueuedAnswers, droppedAnswers, warnedAnswerOverflow,
                  "answers of platform requests");
    }

    // ---- the purchase gate (PurchaseGate in platform.h) ----
    struct GateEntry {
        Json data;          // the purchase as the game gets it (productId is the catalog's)
        bool check = true;  // false: delivered as it is (a restore entry that is not a purchase)
        enum class Phase {
            Waiting,
            Token,
            Sent,
            Done
        } phase = Phase::Waiting;  // Token: its integrity.token is being made
        double sentAt = 0.0;       // the clock when it went to the gate
        PurchaseGateVerdict verdict;
        // The integrity token that rides along with THIS entry, "" when there is none. Every entry has its own: a token is
        // used once (a Play Integrity token, an App Attest assertion with its counter), so a restore of several purchases
        // asks one per purchase and sends them one after the other, which keeps an App Attest counter in order.
        std::string token, challenge;
        bool tokenDone = false;  // the token was made (or none can be): the entry may go to the gate
    };
    struct GateJob {
        enum class Kind { Buy, Event, Restore } kind = Kind::Buy;
        std::uint64_t answerId = 0;  // Buy and Restore: the request the game waits on
        std::string method;
        std::vector<GateEntry> entries;
        std::size_t open = 0;  // entries without a verdict
    };
    std::shared_ptr<PurchaseGate> gate;
    std::map<std::uint64_t, GateJob> gateJobs;
    std::deque<std::uint64_t> gateInbox;  // jobs that wait for the decision about the integrity token
    std::deque<std::uint64_t> gateReady;  // jobs ready to go to the gate
    std::uint64_t nextGateKey = 1;
    std::uint64_t markGateKey = 0;  // set while the gate's own integrity.token is being started
    std::size_t markGateEntry = 0;  // ... and the entry it is for

    void clear_gate() {
        gateJobs.clear();
        gateInbox.clear();
        gateReady.clear();
        markGateKey = 0;
        markGateEntry = 0;
        walletJobs.clear();
        walletInbox.clear();
        ownershipJobs.clear();
        ownershipInbox.clear();
        scoreJobs.clear();
        scoreInbox.clear();
        scoreForward.clear();
    }

    // ---- the wallet gate (WalletGate in platform.h) ----
    struct WalletJob {
        std::string method;  // "wallet.balance" | "wallet.spend"
        Json args;
        bool sent = false;
        double sentAt = 0.0;
    };
    std::shared_ptr<WalletGate> walletGate;
    std::map<std::uint64_t, WalletJob> walletJobs;  // by request id: the game waits on each
    std::deque<std::uint64_t> walletInbox;          // jobs to hand to the gate

    WalletGateRequest wallet_request_locked(const WalletJob& job) const {
        WalletGateRequest r;
        r.method = job.method == "wallet.spend" ? "spend" : "balance";
        const Json& a = job.args;
        r.currency = a.value("currency", std::string());
        r.amount = a.value("amount", 0LL);
        r.key = a.value("key", std::string());
        r.reason = a.value("reason", std::string());
        r.ticket = a.value("ticket", std::string());
        r.identity = a.value("identity", std::string());
        if (player.is_object() && player.value("signedIn", false) && player.contains("id") && player["id"].is_string())
            r.playerId = player["id"].get<std::string>();
        return r;
    }

    // The gate answered. The lock is held.
    void wallet_verdict_locked(std::uint64_t id, WalletGateVerdict verdict) {
        const auto it = walletJobs.find(id);
        if (it == walletJobs.end() || !it->second.sent) return;
        PlatformAnswer a;
        a.id = id;
        a.method = it->second.method;
        if (verdict.ok) {
            a.result = std::move(verdict.result);
        } else {
            a.ok = false;
            a.error = {verdict.code.empty() ? std::string("failed") : verdict.code,
                       "the validator's wallet refused " + it->second.method + ": " + verdict.message, verdict.hint};
        }
        walletJobs.erase(it);
        push_answer_locked(std::move(a));
    }

    // ---- the ownership gate (OwnershipGate in platform.h) ----
    struct OwnershipJob {
        Json
            device;  // what the backend answered, normalised (verified false): the game's answer when the validator cannot judge
        Json proof;  // {kind, token}: never in an answer, a log or a message
        std::string nonce;
        bool sent = false;
        double sentAt = 0.0;
    };
    std::shared_ptr<OwnershipGate> ownershipGate;
    std::map<std::uint64_t, OwnershipJob> ownershipJobs;  // by request id: the game waits on each
    std::deque<std::uint64_t> ownershipInbox;             // jobs to hand to the gate

    // The gate answered. The lock is held. A verdict the validator signed replaces the device's answer (verified true); anything
    // else leaves the device's answer, verified false, with a validatorError that says why.
    void ownership_verdict_locked(std::uint64_t id, OwnershipGateVerdict verdict) {
        const auto it = ownershipJobs.find(id);
        if (it == ownershipJobs.end() || !it->second.sent) return;
        OwnershipJob job = std::move(it->second);
        ownershipJobs.erase(it);
        PlatformAnswer a;
        a.id = id;
        a.method = "ownership.get";
        a.result = job.device;
        if (verdict.ok) {
            const Json& r = verdict.result;
            std::string problem;
            if (!r.is_object() || !r.contains("owned") || !r["owned"].is_boolean()) {
                problem = "the validator's verdict has no true or false \"owned\": got " + describe_json_value(r);
            } else {
                Json in = Json::object({{"owned", r["owned"]},
                                        {"kind", r.contains("ownershipKind") ? r["ownershipKind"] : Json()},
                                        {"dlc", r.contains("dlc") ? r["dlc"] : Json::array()}});
                Json none;
                Result<Json> shaped = normalise_ownership(in, "validator", none);
                if (shaped.ok()) {
                    a.result = std::move(*shaped);
                    a.result["verified"] = true;
                    a.result["source"] = job.device.value("source", backendName);
                    push_answer_locked(std::move(a));
                    return;
                }
                problem = shaped.error().message;
            }
            verdict.ok = false;
            verdict.code = "bad_answer";
            verdict.message = problem;
            verdict.hint.clear();
        }
        const std::string message =
            verdict.message.empty() ? std::string("the validator gave no reason") : verdict.message;
        a.result["validatorError"] = Json::object(
            {{"code", cap_text(verdict.code.empty() ? std::string("failed") : verdict.code, 64)},
             {"message", cap_text(message + (verdict.hint.empty() ? std::string() : " " + verdict.hint), 600)}});
        push_answer_locked(std::move(a));
    }

    // ---- the score gate (ScoreGate in platform.h) ----
    struct ScoreJob {
        Json args;  // leaderboards.submit as prepared (the backend gets it unchanged after an accept)
        std::uint64_t frame = 0;
        enum class Phase { Waiting, Sent, Forwarding } phase = Phase::Waiting;
        double sentAt = 0.0;
        ScoreGateVerdict verdict;
    };
    std::shared_ptr<ScoreGate> scoreGate;
    std::map<std::uint64_t, ScoreJob> scoreJobs;  // by request id: the game waits on each
    std::deque<std::uint64_t> scoreInbox;         // jobs to hand to the gate
    std::deque<std::uint64_t> scoreForward;       // accepted jobs to send to the store

    ScoreGateRequest score_request_locked(const ScoreJob& job) const {
        ScoreGateRequest r;
        const Json& a = job.args;
        r.store = backendName;
        r.boardId = a.value("id", std::string());
        r.storeBoardId = a.value("storeId", r.boardId);
        r.score = a.value("score", 0LL);
        r.proof = a.value("proof", std::string());
        r.level = a.value("level", std::string());
        if (auto t = a.find("timeMs"); t != a.end() && t->is_number_integer()) r.timeMs = t->get<long long>();
        r.order = a.value("order", std::string());
        r.period = a.value("period", std::string());
        r.periodKey = a.value("periodKey", std::string());
        if (player.is_object() && player.value("signedIn", false) && player.contains("id") && player["id"].is_string())
            r.playerId = player["id"].get<std::string>();
        r.ticket = a.value("ticket", std::string());
        r.identity = a.value("identity", std::string());
        r.frame = job.frame;
        return r;
    }

    // The gate answered. An accept that the validator did not forward goes on to the store (pump_scores); everything
    // else is the game's answer now. The lock is held.
    void score_verdict_locked(std::uint64_t id, ScoreGateVerdict verdict) {
        const auto it = scoreJobs.find(id);
        if (it == scoreJobs.end() || it->second.phase != ScoreJob::Phase::Sent) return;
        ScoreJob& job = it->second;
        using Outcome = ScoreGateVerdict::Outcome;
        if (verdict.outcome == Outcome::Accepted && !verdict.forwarded) {
            job.verdict = std::move(verdict);
            job.phase = ScoreJob::Phase::Forwarding;
            scoreForward.push_back(id);
            return;
        }
        PlatformAnswer a;
        a.id = id;
        a.method = "leaderboards.submit";
        const std::string board = job.args.value("id", std::string());
        const std::string why = verdict.message.empty() ? std::string("the validator gave no reason") : verdict.message;
        if (verdict.outcome == Outcome::Accepted) {
            Json r = Json::object({{"id", board},
                                   {"score", job.args.value("score", 0LL)},
                                   {"proof", job.args.value("proof", std::string())},
                                   {"verified", verdict.verified},
                                   {"forwarded", true}});
            if (verdict.info.is_object())
                if (auto b = verdict.info.find("best"); b != verdict.info.end() && b->is_number_integer())
                    r["best"] = *b;
            a.result = std::move(r);
        } else if (verdict.outcome == Outcome::Refused) {
            a.ok = false;
            a.error = {"failed", "the validator refused the score for " + in_quotes(board) + ": " + why,
                       "Nothing reached the store" +
                           (verdict.code.empty() ? std::string() : " (" + verdict.code + ")") +
                           ". A refusal is final for this recording: play the run again."};
        } else {
            a.ok = false;
            a.error = {"network", "the score for " + in_quotes(board) + " could not be proved: " + why,
                       "Nothing reached the store. Try again later" +
                           (verdict.code.empty() ? std::string() : " (" + verdict.code + ")") + "."};
        }
        scoreJobs.erase(it);
        push_answer_locked(std::move(a));
    }

    // Takes a job: the game's answer or event waits until every entry has a verdict. The lock is held.
    void submit_gate_locked(GateJob job) {
        job.open = 0;
        for (const GateEntry& e : job.entries)
            if (e.check) ++job.open;
        if (gateJobs.size() >= kPlatformMaxGatedJobs) {  // a backend that never stops: answer now, grant nothing
            for (GateEntry& e : job.entries)
                if (e.check) {
                    e.verdict.outcome = PurchaseGateVerdict::Outcome::Pending;
                    e.verdict.message = "too many purchases are waiting for the validator (" +
                                        std::to_string(kPlatformMaxGatedJobs) + ")";
                    e.phase = GateEntry::Phase::Done;
                }
            finish_gate_job_locked(job);
            return;
        }
        const std::uint64_t key = nextGateKey++;
        gateJobs[key] = std::move(job);
        gateInbox.push_back(key);
    }

    // A purchases.buy or purchases.restore answer that holds purchases to check: true when it was taken (the game gets
    // its answer later).
    bool start_gate_for_answer_locked(std::uint64_t id, const Pending& p, Json& result) {
        GateJob job;
        job.answerId = id;
        job.method = p.method;
        if (p.method == "purchases.buy") {
            if (!result.is_object() || result.value("status", std::string()) != "purchased") return false;
            job.kind = GateJob::Kind::Buy;
            job.entries.push_back({std::move(result), true, GateEntry::Phase::Waiting, {}});
        } else if (p.method == "purchases.restore") {
            if (!result.is_array()) return false;
            job.kind = GateJob::Kind::Restore;
            bool any = false;
            for (Json& e : result) {
                const bool purchase = e.is_object() && e.contains("transactionId") && e["transactionId"].is_string() &&
                                      (!e.contains("status") || e["status"] == "purchased");
                any = any || purchase;
                job.entries.push_back({std::move(e), purchase, GateEntry::Phase::Waiting, {}});
            }
            if (!any) {
                for (GateEntry& e : job.entries) result[&e - job.entries.data()] = std::move(e.data);
                return false;
            }
        } else {
            return false;
        }
        submit_gate_locked(std::move(job));
        return true;
    }

    void gate_token_answered_locked(std::uint64_t key, std::size_t index, bool ok, const Json& result) {
        const auto it = gateJobs.find(key);
        if (it == gateJobs.end() || index >= it->second.entries.size()) return;
        GateEntry& e = it->second.entries[index];
        if (e.phase != GateEntry::Phase::Token) return;
        if (ok && result.is_object() && result.contains("token") && result["token"].is_string())
            e.token = result["token"].get<std::string>();
        else
            e.challenge.clear();  // no token: nothing rides along
        e.phase = GateEntry::Phase::Waiting;
        e.tokenDone = true;
        gateReady.push_back(key);
    }

    PurchaseGateRequest gate_request_locked(const GateEntry& e) const {
        PurchaseGateRequest r;
        r.store = backendName;
        r.productId = e.data.value("productId", std::string());
        r.storeProductId = r.productId;
        if (const PlatformProduct* product = catalog.find_product(r.productId)) {
            r.productType = product->type;
            r.storeProductId = product->store_id(backendName);
        }
        r.transactionId = e.data.value("transactionId", std::string());
        r.receipt = e.data.value("receipt", std::string());
        if (player.is_object() && player.value("signedIn", false) && player.contains("id") && player["id"].is_string())
            r.playerId = player["id"].get<std::string>();
        r.integrityToken = e.token;
        r.integrityChallenge = e.challenge;
        return r;
    }

    void gate_verdict_locked(std::uint64_t key, std::size_t index, PurchaseGateVerdict verdict) {
        const auto it = gateJobs.find(key);
        if (it == gateJobs.end() || index >= it->second.entries.size()) return;
        GateEntry& e = it->second.entries[index];
        if (e.phase != GateEntry::Phase::Sent) return;
        e.verdict = std::move(verdict);
        e.phase = GateEntry::Phase::Done;
        if (it->second.open > 0) --it->second.open;
        if (it->second.open > 0) {
            gateInbox.push_back(key);  // the next entry of a restore asks for its own token
            return;
        }
        GateJob job = std::move(it->second);
        gateJobs.erase(it);
        finish_gate_job_locked(job);
    }

    // A purchase the validator granted, as the game gets it.
    void grant_entry_locked(GateEntry& e) {
        if (e.data.is_object()) {
            e.data["validated"] = true;
            e.data["entitlement"] = e.verdict.entitlement;
        }
        remember(e.data);
    }

    static std::string verdict_reason(const PurchaseGateVerdict& v) {
        return v.message.empty() ? std::string("the purchase validator gave no reason") : v.message;
    }

    void finish_gate_job_locked(GateJob& job) {
        using Outcome = PurchaseGateVerdict::Outcome;
        if (job.kind == GateJob::Kind::Event) {
            GateEntry& e = job.entries.front();
            if (e.verdict.outcome == Outcome::Granted) {
                grant_entry_locked(e);
                push_event_locked("purchase", std::move(e.data));
                return;
            }
            Json d = Json::object({{"status", e.verdict.outcome == Outcome::Pending ? "pending" : "failed"},
                                   {"productId", e.data.value("productId", std::string())},
                                   {"transactionId", e.data.value("transactionId", std::string())},
                                   {"validated", false}});
            d[e.verdict.outcome == Outcome::Pending ? "reason" : "message"] = verdict_reason(e.verdict);
            if (!e.verdict.code.empty()) d["code"] = e.verdict.code;
            push_event_locked("purchase", std::move(d));
            return;
        }
        PlatformAnswer a;
        a.id = job.answerId;
        a.method = job.method;
        if (job.kind == GateJob::Kind::Buy) {
            GateEntry& e = job.entries.front();
            if (e.verdict.outcome == Outcome::Granted) {
                grant_entry_locked(e);
                a.result = std::move(e.data);
            } else if (e.verdict.outcome == Outcome::Pending) {
                a.result = Json::object({{"status", "pending"},
                                         {"productId", e.data.value("productId", std::string())},
                                         {"reason", verdict_reason(e.verdict)},
                                         {"validated", false}});
            } else {
                a.ok = false;
                a.error = {"failed", verdict_reason(e.verdict),
                           "The validator refused this purchase" +
                               (e.verdict.code.empty() ? std::string() : " (" + e.verdict.code + ")") +
                               ": nothing was granted."};
            }
        } else {  // restore
            std::size_t unsure = 0;
            std::string reason;
            for (const GateEntry& e : job.entries)
                if (e.check && e.verdict.outcome == Outcome::Pending) {
                    if (unsure++ == 0) reason = verdict_reason(e.verdict);
                }
            if (unsure > 0) {  // nothing is delivered: the game restores again later, the validator answers the same
                a.ok = false;
                a.error = {"network",
                           std::to_string(unsure) +
                               " restored purchase(s) could not be checked by the validator: " + reason,
                           "Nothing was granted; offer the restore again later."};
            } else {
                Json list = Json::array();
                for (GateEntry& e : job.entries) {
                    if (!e.check) {
                        list.push_back(std::move(e.data));
                    } else if (e.verdict.outcome == Outcome::Granted) {
                        grant_entry_locked(e);
                        list.push_back(std::move(e.data));
                    } else {
                        FA_WARN("platform", "the validator refused the restored purchase {} of {}: {}",
                                e.data.value("transactionId", std::string()), e.data.value("productId", std::string()),
                                verdict_reason(e.verdict));
                    }
                }
                a.result = std::move(list);
            }
        }
        push_answer_locked(std::move(a));
    }
};

// -------------------------------------------------------------------------------------------------------- sink ----
void PlatformSink::complete(std::uint64_t id, Json result) const {
    if (auto s = state_.lock()) s->complete(generation_, id, true, std::move(result), {});
}
void PlatformSink::fail(std::uint64_t id, PlatformError error) const {
    if (auto s = state_.lock()) s->complete(generation_, id, false, Json(), std::move(error));
}
void PlatformSink::emit(const std::string& event, Json data) const {
    if (auto s = state_.lock()) s->emit(generation_, event, std::move(data));
}
bool PlatformSink::alive() const {
    auto s = state_.lock();
    if (!s) return false;
    std::lock_guard<std::mutex> lock(s->mutex);
    return s->generation == generation_;
}

// ---------------------------------------------------------------------------------------------------- "none" ----
namespace {

class NoneBackend final : public PlatformBackend {
public:
    std::string name() const override { return "none"; }
    std::vector<std::string> services() const override { return {}; }
    void request(std::uint64_t id, const std::string& method, const Json&, const PlatformSink& sink) override {
        if (method == "player.signIn")
            sink.complete(id, unknown_player());
        else
            sink.fail(id, {"unavailable", "the \"none\" backend answers nothing but player.signIn", {}});
    }
};

}  // namespace

std::unique_ptr<PlatformBackend> make_none_backend() { return std::make_unique<NoneBackend>(); }

// ----------------------------------------------------------------------------------------------- the dispatcher --
PlatformServices::PlatformServices() : state_(std::make_shared<PlatformSink::State>()), backend_(make_none_backend()) {
    backend_->attach(sink());
}

PlatformServices::~PlatformServices() {
    // Sinks held by plugins and backends outlive this object: they must find it gone.
    std::lock_guard<std::mutex> lock(state_->mutex);
    ++state_->generation;
    state_->pending.clear();
    state_->watched.clear();
    state_->clear_gate();
}

void PlatformServices::set_catalog(PlatformCatalog catalog) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->catalog = std::move(catalog);
}

void PlatformServices::set_date_source(DateSource source) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->dateSource = std::move(source);
}

void PlatformServices::set_release(bool release) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->release = release;
}

bool PlatformServices::release() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->release;
}

void PlatformServices::set_translator(Translator translator) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->translator = std::move(translator);
}

const PlatformCatalog& PlatformServices::catalog() const { return state_->catalog; }

void PlatformServices::set_backend(std::unique_ptr<PlatformBackend> backend, std::string why) {
    if (!backend) backend = make_none_backend();
    {
        std::lock_guard<std::mutex> lock(state_->mutex);
        ++state_->generation;
        state_->pending.clear();
        state_->watched.clear();
        state_->clear_gate();
        state_->answers.clear();
        state_->transactions.clear();
        state_->backendName = backend->name();
        state_->storeServices = backend->services();
        state_->rebuild_services();
    }
    backend_ = std::move(backend);
    why_ = std::move(why);
    backend_->attach(sink());
    if (adsBackend_) adsBackend_->attach(sink());  // a new generation: the ads backend needs the new sink
    if (httpBackend_) httpBackend_->attach(sink());
}

void PlatformServices::set_network(NetworkPolicy network) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->network = std::move(network);
}

const NetworkPolicy& PlatformServices::network() const { return state_->network; }

void PlatformServices::set_http_backend(std::unique_ptr<PlatformBackend> backend, std::string why) {
    {
        std::lock_guard<std::mutex> lock(state_->mutex);
        state_->httpBackendName = backend ? backend->name() : std::string();
        state_->httpServices = backend ? backend->services() : std::vector<std::string>{};
        state_->rebuild_services();
    }
    httpBackend_ = std::move(backend);
    httpWhy_ = std::move(why);
    if (httpBackend_) httpBackend_->attach(sink());
}

PlatformBackend* PlatformServices::http_backend() const { return httpBackend_.get(); }

void PlatformServices::set_frame_clock(const std::uint64_t* frame) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->frameClock = frame;
}

void PlatformServices::log_http(bool on) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->logHttp = on;
    if (!on) state_->httpLog.clear();
}

std::vector<HttpLogEntry> PlatformServices::take_http_log() {
    std::lock_guard<std::mutex> lock(state_->mutex);
    std::vector<HttpLogEntry> out;
    while (!state_->httpLog.empty() && state_->httpLog.front().second) {  // up to the first request still waiting
        out.push_back(std::move(*state_->httpLog.front().second));
        state_->httpLog.pop_front();
    }
    return out;
}

void PlatformServices::set_ads_backend(std::unique_ptr<PlatformBackend> backend, std::string why) {
    {
        std::lock_guard<std::mutex> lock(state_->mutex);
        state_->adsBackendName = backend ? backend->name() : std::string();
        state_->adsServices = backend ? backend->services() : std::vector<std::string>{};
        state_->rebuild_services();
    }
    adsBackend_ = std::move(backend);
    adsWhy_ = std::move(why);
    if (adsBackend_) adsBackend_->attach(sink());
}

PlatformBackend* PlatformServices::ads_backend() const { return adsBackend_.get(); }

std::string PlatformServices::ads_why() const {
    if (adsBackend_ || !adsWhy_.empty())
        return adsWhy_;  // without a backend, the reason the engine gave for using none
    std::lock_guard<std::mutex> lock(state_->mutex);
    if (contains(state_->storeServices, "ads"))
        return "the " + in_quotes(state_->backendName) + " backend serves ads itself (no ads plugin is in use)";
    return "no backend offers the ads service: the game has no ads plugin on this platform (docs/PLATFORM.md, \"Ads\")";
}

PlatformBackend& PlatformServices::backend() const { return *backend_; }

void PlatformServices::refresh_backend() {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->backendName = backend_->name();
    state_->storeServices = backend_->services();
    if (adsBackend_) state_->adsServices = adsBackend_->services();
    if (httpBackend_) state_->httpServices = httpBackend_->services();
    state_->rebuild_services();
}

FakeBackend* PlatformServices::fake() const { return dynamic_cast<FakeBackend*>(backend_.get()); }

bool PlatformServices::has_service(const std::string& service) const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return contains(state_->services, service);
}

PlatformSink PlatformServices::sink() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return PlatformSink(state_, state_->generation);
}

Result<PlatformServices::StartInfo> PlatformServices::start(const std::string& method, const Json& args) {
    PlatformSink::State& s = *state_;
    const PlatformMethodInfo* info = find_platform_method(method);
    if (!info) {
        std::vector<std::string> names;
        for (const PlatformMethodInfo& m : platform_methods()) names.push_back(m.name);
        return make_error("unknown platform method " + in_quotes(method), did_you_mean(method, names));
    }

    StartInfo out;
    Json prepared;
    std::string backendName;
    bool offered = true;
    // Ads go to the ads backend when there is one (a plugin that offers nothing else); everything else to the store backend.
    bool viaAds = false;
    bool viaHttp = false;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        viaAds = info->service == "ads" && !s.adsBackendName.empty() && contains(s.adsServices, "ads");
        viaHttp = info->service == "http" && !s.httpBackendName.empty();
        backendName = viaAds ? s.adsBackendName : viaHttp ? s.httpBackendName : s.backendName;
        try {
            CalendarDate today;
            if (s.dateSource)
                today = s.dateSource();
            else if (auto d = parse_calendar_date(kDefaultDate); d.ok())
                today = d.value();
            prepared = prepare(
                method, args,
                {s.catalog, backendName, s.transactions, s.translator, today, s.underAge, s.release, s.network});
        } catch (const Bad& b) {
            return make_error(b.message, b.hint);
        } catch (const Reject& r) {
            out.id = s.nextId++;
            PlatformAnswer a;
            a.id = out.id;
            a.method = method;
            a.ok = false;
            a.error = {r.code, r.message, r.hint};
            out.answer = std::move(a);
            return out;
        }
        out.id = s.nextId++;
        // With a validator the backend gets a nonce to bind into its proof (ownership.get: the validator echoes it, so an old
        // answer cannot be replayed). Not world.rng: a nonce nobody can guess.
        if (method == "ownership.get" && s.ownershipGate) {
            std::uint8_t bytes[32];
            if (!crypto::random_bytes(bytes).ok()) {
                PlatformAnswer a;
                a.id = out.id;
                a.method = method;
                a.ok = false;
                a.error = {"failed", "the system has no random bytes to make the ownership nonce with",
                           "Try again; this is a problem of the operating system."};
                out.answer = std::move(a);
                return out;
            }
            prepared["nonce"] = crypto::base64url_encode(bytes);
        }
        offered =
            info->service.empty() || (viaHttp ? contains(s.httpServices, "http") : contains(s.services, info->service));
        if (offered && method == "ads.setUnderAge") s.underAge = prepared.value("underAge", false);
        // A game for adults and children (audience "mixed") shows no ad before it knows the player's age.
        if (offered && s.catalog.adsAudience == "mixed" && !s.underAge &&
            (method == "ads.available" || method == "ads.showRewarded")) {
            PlatformAnswer a;
            a.id = out.id;
            a.method = method;
            a.result = method == "ads.available" ? Json::object({{"available", false}})
                                                 : Json::object({{"rewarded", false}, {"reason", "consentRefused"}});
            out.answer = std::move(a);
            return out;
        }
        if (info->service == "wallet") {  // answered by the validator, not by a store backend
            PlatformAnswer a;
            a.id = out.id;
            a.method = method;
            a.ok = false;
            if (!s.walletGate) {
                a.error = {"unavailable", method + " is not available: this run has no validator",
                           "Set \"platform\": {\"validator\": {\"url\": \"https://...\"}} in factoria.json "
                           "(docs/platform/PLATFORM_VALIDATOR.md, \"Currency kept on the server\"), and check "
                           "platform.has(\"wallet\") before calling it."};
            } else if (s.walletJobs.size() >= kPlatformMaxWalletJobs) {
                a.error = {"network",
                           "too many wallet calls are waiting for the validator (" +
                               std::to_string(kPlatformMaxWalletJobs) + ")",
                           "Wait for the earlier calls to settle before sending another."};
            } else {
                PlatformSink::State::WalletJob job;
                job.method = method;
                job.args = prepared;
                s.walletJobs[out.id] = std::move(job);
                s.walletInbox.push_back(out.id);
                return out;
            }
            out.answer = std::move(a);
            return out;
        }
        if (offered && method == "leaderboards.submit" && !prepared.value("proof", std::string()).empty()) {
            // A proved score waits for the score gate; the store gets it only after the accept (pump_scores).
            if (s.scoreJobs.size() >= kPlatformMaxScoreJobs) {
                PlatformAnswer a;
                a.id = out.id;
                a.method = method;
                a.ok = false;
                a.error = {"network",
                           "too many proved scores are waiting for the validator (" +
                               std::to_string(kPlatformMaxScoreJobs) + ")",
                           "Wait for the earlier submits to settle before sending another."};
                out.answer = std::move(a);
                return out;
            }
            PlatformSink::State::ScoreJob job;
            job.args = prepared;
            job.frame = s.frameClock ? *s.frameClock : 0;
            s.scoreJobs[out.id] = std::move(job);
            s.scoreInbox.push_back(out.id);
            return out;
        }
        if (offered) {
            // The deadline: none for the fake backend (its answers are scripted and counted in frames, and a test must not depend on the speed
            // of the machine); the others get request_timeout() seconds from now.
            PlatformBackend* target = viaAds ? adsBackend_.get() : viaHttp ? httpBackend_.get() : backend_.get();
            const bool timed = dynamic_cast<FakeBackend*>(target) == nullptr;
            const double seconds = s.timeout_for(method, prepared);
            s.pending[out.id] = {method,
                                 prepared,
                                 s.frameClock ? *s.frameClock : 0,
                                 timed ? s.now() + seconds : -1.0,
                                 seconds,
                                 viaAds    ? 1
                                 : viaHttp ? 2
                                           : 0,
                                 s.markGateKey,
                                 Json(),
                                 s.markGateEntry};
            if (s.logHttp && method == "http.fetch") s.httpLog.emplace_back(out.id, std::nullopt);
            s.startingId = out.id;
            s.startingThread = std::this_thread::get_id();
            s.syncAnswer.reset();
        }
    }
    if (!offered) {
        PlatformAnswer a;
        a.id = out.id;
        a.method = method;
        a.ok = false;
        a.error.code = "unavailable";
        if (viaHttp) {  // an http backend that cannot run on this computer
            a.error.message =
                method + " is not available: " +
                (httpWhy_.empty() ? "the " + in_quotes(backendName) + " client cannot run here" : httpWhy_);
            a.error.hint = "Check platform.has(\"http\") before calling it, and let the game carry on offline.";
            out.answer = std::move(a);
            return out;
        }
        a.error.message = "platform." + method + " is not available: the " + in_quotes(backendName) +
                          " backend does not offer the " + in_quotes(info->service) + " service";
        a.error.hint =
            "Check platform.has(" + in_quotes(info->service) + ") before calling it. " +
            (backendName == "none"
                 ? "This game has no store backend here (exported games get one from a plugin; headless runs "
                   "and tests use the fake backend): docs/PLATFORM.md."
                 : "See the backend table in docs/PLATFORM.md.");
        out.answer = std::move(a);
        return out;
    }

    const PlatformSink handle = sink();
    try {
        (viaAds ? adsBackend_ : viaHttp ? httpBackend_ : backend_)->request(out.id, method, prepared, handle);
    } catch (const std::exception& e) {  // a backend must not throw; the game still gets an answer
        handle.fail(out.id, {"failed",
                             std::string("the ") + in_quotes(backendName) + " backend threw while handling " + method +
                                 ": " + e.what(),
                             {}});
    }
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        s.startingId = 0;
        out.answer = std::move(s.syncAnswer);
        s.syncAnswer.reset();
    }
    return out;
}

void PlatformServices::pump_gate() {
    PlatformSink::State& s = *state_;
    std::shared_ptr<PurchaseGate> gate;
    std::vector<std::uint64_t> inbox;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        if (s.gateInbox.empty() && s.gateReady.empty()) return;
        gate = s.gate;
        inbox.assign(s.gateInbox.begin(), s.gateInbox.end());
        s.gateInbox.clear();
    }
    // Step 1: a backend that offers integrity.token is asked for one token per purchase, so each rides along with its own
    // purchase (a token is used once). A restore's entries go one after the other (the next asks when the one before has its
    // verdict), so an App Attest counter rises in the order the validator sees it. A failure only means no token (the
    // validator stores it, it does not need it).
    using GatePhase = PlatformSink::State::GateEntry::Phase;
    for (const std::uint64_t key : inbox) {
        bool offered = false;
        bool busy = false;
        std::size_t next = 0;
        bool haveNext = false;
        {
            std::lock_guard<std::mutex> lock(s.mutex);
            const auto it = s.gateJobs.find(key);
            if (it == s.gateJobs.end()) continue;
            offered = contains(s.services, "integrity") && gate;
            bool released = false;
            for (std::size_t i = 0; i < it->second.entries.size(); ++i) {
                PlatformSink::State::GateEntry& e = it->second.entries[i];
                if (!e.check) continue;
                if (!offered) {  // no token to make: every entry goes at once
                    if (e.phase == GatePhase::Waiting && !e.tokenDone) {
                        e.tokenDone = true;
                        released = true;
                    }
                    continue;
                }
                if (e.phase == GatePhase::Token || e.phase == GatePhase::Sent ||
                    (e.phase == GatePhase::Waiting && e.tokenDone))
                    busy = true;
                else if (e.phase == GatePhase::Waiting && !haveNext) {
                    haveNext = true;
                    next = i;
                }
            }
            if (released) s.gateReady.push_back(key);
        }
        if (!offered || busy || !haveNext) continue;
        const std::string challenge = gate->make_challenge();
        if (challenge.empty()) {
            std::lock_guard<std::mutex> lock(s.mutex);
            const auto it = s.gateJobs.find(key);
            if (it == s.gateJobs.end() || next >= it->second.entries.size()) continue;
            for (PlatformSink::State::GateEntry& e : it->second.entries)  // the gate wants no token: all go at once
                if (e.check && e.phase == GatePhase::Waiting) e.tokenDone = true;
            s.gateReady.push_back(key);
            continue;
        }
        {
            std::lock_guard<std::mutex> lock(s.mutex);
            const auto it = s.gateJobs.find(key);
            if (it == s.gateJobs.end() || next >= it->second.entries.size()) continue;
            PlatformSink::State::GateEntry& e = it->second.entries[next];
            e.challenge = challenge;
            e.phase = GatePhase::Token;
            s.markGateKey = key;
            s.markGateEntry = next;
        }
        const Result<StartInfo> r = start("integrity.token", Json::object({{"challenge", challenge}}));
        std::lock_guard<std::mutex> lock(s.mutex);
        s.markGateKey = 0;
        s.markGateEntry = 0;
        if (!r.ok() || r.value().answer) {  // nothing was sent: go on without a token
            const auto it = s.gateJobs.find(key);
            if (it == s.gateJobs.end() || next >= it->second.entries.size()) continue;
            PlatformSink::State::GateEntry& e = it->second.entries[next];
            e.challenge.clear();
            e.phase = GatePhase::Waiting;
            e.tokenDone = true;
            s.gateReady.push_back(key);
        }
    }

    // Step 2: every job that is ready goes to the gate, outside the lock (check() may answer at once).
    struct Send {
        std::uint64_t key;
        std::size_t index;
        PurchaseGateRequest request;
    };
    std::vector<Send> sends;
    std::uint64_t generation = 0;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        gate = s.gate;
        generation = s.generation;
        for (; !s.gateReady.empty(); s.gateReady.pop_front()) {
            const auto it = s.gateJobs.find(s.gateReady.front());
            if (it == s.gateJobs.end()) continue;
            for (std::size_t i = 0; i < it->second.entries.size(); ++i) {
                PlatformSink::State::GateEntry& e = it->second.entries[i];
                if (!e.check || e.phase != PlatformSink::State::GateEntry::Phase::Waiting || !e.tokenDone) continue;
                e.phase = PlatformSink::State::GateEntry::Phase::Sent;
                e.sentAt = s.now();
                sends.push_back({it->first, i, s.gate_request_locked(e)});
            }
        }
    }
    for (Send& send : sends) {
        auto done = [weak = std::weak_ptr<PlatformSink::State>(state_), generation, key = send.key,
                     index = send.index](PurchaseGateVerdict verdict) {
            const auto st = weak.lock();
            if (!st) return;
            std::lock_guard<std::mutex> lock(st->mutex);
            if (st->generation == generation) st->gate_verdict_locked(key, index, std::move(verdict));
        };
        if (!gate) {
            PurchaseGateVerdict v;
            v.outcome = PurchaseGateVerdict::Outcome::Pending;
            v.message = "no purchase validator is set up in this run, so nothing can be granted";
            done(std::move(v));
            continue;
        }
        try {
            gate->check(std::move(send.request), done);
        } catch (const std::exception& e) {  // a gate must not throw; the purchase stays pending
            PurchaseGateVerdict v;
            v.message = std::string("the purchase validator failed: ") + e.what();
            done(std::move(v));
        }
    }
}

void PlatformServices::pump_scores() {
    PlatformSink::State& s = *state_;
    struct Send {
        std::uint64_t id;
        ScoreGateRequest request;
    };
    struct Forward {
        std::uint64_t id;
        Json args;
    };
    std::vector<Send> sends;
    std::vector<Forward> forwards;
    std::shared_ptr<ScoreGate> gate;
    std::uint64_t generation = 0;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        if (s.scoreInbox.empty() && s.scoreForward.empty()) return;
        gate = s.scoreGate;
        generation = s.generation;
        for (; !s.scoreInbox.empty(); s.scoreInbox.pop_front()) {
            const auto it = s.scoreJobs.find(s.scoreInbox.front());
            if (it == s.scoreJobs.end() || it->second.phase != PlatformSink::State::ScoreJob::Phase::Waiting) continue;
            it->second.phase = PlatformSink::State::ScoreJob::Phase::Sent;
            it->second.sentAt = s.now();
            sends.push_back({it->first, s.score_request_locked(it->second)});
        }
        // An accepted score the validator did not put on the store's board: the game's own request goes now, as it
        // always did.
        for (; !s.scoreForward.empty(); s.scoreForward.pop_front()) {
            const auto it = s.scoreJobs.find(s.scoreForward.front());
            if (it == s.scoreJobs.end()) continue;
            PlatformSink::State::ScoreJob job = std::move(it->second);
            s.scoreJobs.erase(it);
            const double seconds = s.timeout_for("leaderboards.submit", job.args);
            const bool timed = dynamic_cast<FakeBackend*>(backend_.get()) == nullptr;
            PlatformSink::State::Pending p{"leaderboards.submit",
                                           job.args,
                                           s.frameClock ? *s.frameClock : 0,
                                           timed ? s.now() + seconds : -1.0,
                                           seconds,
                                           0,
                                           0,
                                           Json::object({{"proof", job.args.value("proof", std::string())},
                                                         {"verified", job.verdict.verified},
                                                         {"forwarded", false}})};
            s.pending[s.scoreForward.front()] = std::move(p);
            job.args.erase("ticket");  // the validator's business: the store backend never sees the session ticket
            job.args.erase("identity");
            forwards.push_back({s.scoreForward.front(), std::move(job.args)});
        }
    }
    for (Send& send : sends) {
        auto done = [weak = std::weak_ptr<PlatformSink::State>(state_), generation,
                     id = send.id](ScoreGateVerdict verdict) {
            const auto st = weak.lock();
            if (!st) return;
            std::lock_guard<std::mutex> lock(st->mutex);
            if (st->generation == generation) st->score_verdict_locked(id, std::move(verdict));
        };
        if (!gate) {
            ScoreGateVerdict v;
            v.outcome = ScoreGateVerdict::Outcome::Pending;
            v.code = "no_validator";
            v.message = "no validator is set up in this run (platform.validator.url in factoria.json)";
            // Not retryable by waiting: say so with the code the game can switch on.
            std::lock_guard<std::mutex> lock(s.mutex);
            if (s.generation == generation) {
                const auto it = s.scoreJobs.find(send.id);
                if (it != s.scoreJobs.end()) {
                    PlatformAnswer a;
                    a.id = send.id;
                    a.method = "leaderboards.submit";
                    a.ok = false;
                    a.error = {"unavailable",
                               "the score for " + in_quotes(send.request.boardId) + " cannot be proved: " + v.message,
                               "Set \"platform\": {\"validator\": {\"url\": \"https://...\"}} "
                               "(docs/platform/PLATFORM_VALIDATOR.md, "
                               "\"Scores\"), or submit with { proof: \"none\" }. Nothing reached the store."};
                    s.scoreJobs.erase(it);
                    s.push_answer_locked(std::move(a));
                }
            }
            continue;
        }
        try {
            gate->submit(std::move(send.request), done);
        } catch (const std::exception& e) {  // a gate must not throw; the score is not proved
            ScoreGateVerdict v;
            v.message = std::string("the score gate failed: ") + e.what();
            done(std::move(v));
        }
    }
    const PlatformSink handle = sink();
    for (Forward& f : forwards) {
        try {
            backend_->request(f.id, "leaderboards.submit", f.args, handle);
        } catch (const std::exception& e) {
            handle.fail(f.id, {"failed",
                               std::string("the ") + in_quotes(s.backendName) +
                                   " backend threw while handling leaderboards.submit: " + e.what(),
                               {}});
        }
    }
}

void PlatformServices::pump_wallet() {
    PlatformSink::State& s = *state_;
    struct Send {
        std::uint64_t id;
        WalletGateRequest request;
    };
    std::vector<Send> sends;
    std::shared_ptr<WalletGate> gate;
    std::uint64_t generation = 0;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        if (s.walletInbox.empty()) return;
        gate = s.walletGate;
        generation = s.generation;
        for (; !s.walletInbox.empty(); s.walletInbox.pop_front()) {
            const auto it = s.walletJobs.find(s.walletInbox.front());
            if (it == s.walletJobs.end() || it->second.sent) continue;
            it->second.sent = true;
            it->second.sentAt = s.now();
            sends.push_back({it->first, s.wallet_request_locked(it->second)});
        }
    }
    for (Send& send : sends) {
        auto done = [weak = std::weak_ptr<PlatformSink::State>(state_), generation,
                     id = send.id](WalletGateVerdict verdict) {
            const auto st = weak.lock();
            if (!st) return;
            std::lock_guard<std::mutex> lock(st->mutex);
            if (st->generation == generation) st->wallet_verdict_locked(id, std::move(verdict));
        };
        if (!gate) {
            WalletGateVerdict v;
            v.code = "unavailable";
            v.message = "no validator is set up in this run";
            done(std::move(v));
            continue;
        }
        try {
            gate->call(std::move(send.request), done);
        } catch (const std::exception& e) {  // a gate must not throw
            WalletGateVerdict v;
            v.code = "failed";
            v.message = std::string("the wallet gate failed: ") + e.what();
            done(std::move(v));
        }
    }
}

void PlatformServices::pump_ownership() {
    PlatformSink::State& s = *state_;
    struct Send {
        std::uint64_t id;
        OwnershipGateRequest request;
    };
    std::vector<Send> sends;
    std::shared_ptr<OwnershipGate> gate;
    std::uint64_t generation = 0;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        if (s.ownershipInbox.empty()) return;
        gate = s.ownershipGate;
        generation = s.generation;
        for (; !s.ownershipInbox.empty(); s.ownershipInbox.pop_front()) {
            const auto it = s.ownershipJobs.find(s.ownershipInbox.front());
            if (it == s.ownershipJobs.end() || it->second.sent) continue;
            it->second.sent = true;
            it->second.sentAt = s.now();
            sends.push_back({it->first,
                             {it->second.nonce, it->second.proof.value("kind", std::string()),
                              it->second.proof.value("token", std::string()), s.backendName}});
        }
    }
    for (Send& send : sends) {
        auto done = [weak = std::weak_ptr<PlatformSink::State>(state_), generation,
                     id = send.id](OwnershipGateVerdict verdict) {
            const auto st = weak.lock();
            if (!st) return;
            std::lock_guard<std::mutex> lock(st->mutex);
            if (st->generation == generation) st->ownership_verdict_locked(id, std::move(verdict));
        };
        if (!gate) {
            OwnershipGateVerdict v;
            v.code = "not_configured";
            v.message = "no validator is set up in this run";
            done(std::move(v));
            continue;
        }
        try {
            gate->check(std::move(send.request), done);
        } catch (const std::exception& e) {  // a gate must not throw; the answer stays the device's own
            OwnershipGateVerdict v;
            v.code = "failed";
            v.message = std::string("the ownership gate failed: ") + e.what();
            done(std::move(v));
        }
    }
}

void PlatformServices::frame() {
    backend_->frame();
    if (adsBackend_) adsBackend_->frame();
    if (httpBackend_) httpBackend_->frame();
    pump_gate();
    pump_scores();
    pump_wallet();
    pump_ownership();
    {
        // An ownership proof the gate never answered (its HTTP client lost the callback): the device's answer, "timeout".
        PlatformSink::State& s = *state_;
        std::lock_guard<std::mutex> lock(s.mutex);
        if (!s.ownershipJobs.empty()) {
            const double now = s.now();
            const double limit = s.catalog.validatorTimeoutMs / 1000.0 + kPlatformOwnershipGraceSeconds;
            std::vector<std::uint64_t> overdue;
            for (const auto& [id, job] : s.ownershipJobs)
                if (job.sent && now - job.sentAt >= limit) overdue.push_back(id);
            for (const std::uint64_t id : overdue) {
                OwnershipGateVerdict v;
                v.code = "timeout";
                v.message = "the validator did not answer in " + std::to_string(static_cast<int>(limit)) + " s";
                v.hint = "The answer is the device's own and is not verified.";
                s.ownership_verdict_locked(id, std::move(v));
            }
        }
    }
    {
        // A wallet call the gate never answered (its HTTP client lost the callback): closed as "network".
        PlatformSink::State& s = *state_;
        std::lock_guard<std::mutex> lock(s.mutex);
        if (!s.walletJobs.empty()) {
            const double now = s.now();
            const double limit = s.catalog.validatorTimeoutMs / 1000.0 + kPlatformWalletGraceSeconds;
            std::vector<std::uint64_t> overdue;
            for (const auto& [id, job] : s.walletJobs)
                if (job.sent && now - job.sentAt >= limit) overdue.push_back(id);
            for (const std::uint64_t id : overdue) {
                WalletGateVerdict v;
                v.code = "network";
                v.message = "the validator did not answer in " + std::to_string(static_cast<int>(limit)) + " s";
                v.hint = "Nothing is known about the call: ask the balance before asking the same spend again, or ask "
                         "the same "
                         "spend with the same key.";
                s.wallet_verdict_locked(id, std::move(v));
            }
        }
    }
    {
        // A proved score the gate never answered (its HTTP client lost the callback): closed as "network", so submit()
        // does not wait for ever.
        PlatformSink::State& s = *state_;
        std::lock_guard<std::mutex> lock(s.mutex);
        if (!s.scoreJobs.empty()) {
            const double now = s.now();
            std::vector<std::uint64_t> overdue;
            for (const auto& [id, job] : s.scoreJobs)
                if (job.phase == PlatformSink::State::ScoreJob::Phase::Sent &&
                    now - job.sentAt >= kPlatformScoreGateSeconds)
                    overdue.push_back(id);
            for (const std::uint64_t id : overdue) {
                ScoreGateVerdict v;
                v.code = "timeout";
                v.message = "the validator did not answer in " +
                            std::to_string(static_cast<int>(kPlatformScoreGateSeconds)) + " s";
                s.score_verdict_locked(id, std::move(v));
            }
        }
    }
    {
        // A purchase the gate never answered (its HTTP client lost the callback): closed as pending, so buy() does not
        // wait for ever. Only an entry that went to the gate (Phase::Sent) is timed here. One that still waits for its
        // integrity.token is bounded by that request's own deadline below, per entry and not per job (a restore asks one
        // token for each of its entries, one after the other, so each has its own deadline): a pending request of a real
        // backend times out, and the timeout answers the gate job through gate_token_answered_locked, which sends that
        // entry on without a token and goes on with the next.
        PlatformSink::State& s = *state_;
        std::lock_guard<std::mutex> lock(s.mutex);
        if (!s.gateJobs.empty()) {
            const double now = s.now();
            const double limit = s.catalog.validatorTimeoutMs / 1000.0 + kPlatformGateGraceSeconds;
            std::vector<std::pair<std::uint64_t, std::size_t>> overdue;
            for (const auto& [key, job] : s.gateJobs)
                for (std::size_t i = 0; i < job.entries.size(); ++i)
                    if (job.entries[i].check && job.entries[i].phase == PlatformSink::State::GateEntry::Phase::Sent &&
                        now - job.entries[i].sentAt >= limit)
                        overdue.emplace_back(key, i);
            for (const auto& [key, index] : overdue) {
                PurchaseGateVerdict v;
                v.outcome = PurchaseGateVerdict::Outcome::Pending;
                v.code = "timeout";
                v.message =
                    "the purchase validator did not answer in " + std::to_string(static_cast<int>(limit)) + " s";
                s.gate_verdict_locked(key, index, std::move(v));
            }
        }
    }

    // Requests past their deadline. Each is taken out of `pending` and answered under ONE lock, so a backend's answer cannot land in
    // between and be counted as a timeout; the backends are told (cancel) after the lock is released, since cancel() may call back.
    struct Cancelled {
        std::uint64_t id;
        int route;
    };
    std::vector<Cancelled> cancelled;
    {
        std::lock_guard<std::mutex> lock(state_->mutex);
        const double now = state_->now();
        std::vector<std::uint64_t> overdue;
        for (const auto& [id, p] : state_->pending)
            if (p.deadline >= 0.0 && now >= p.deadline) overdue.push_back(id);
        for (std::uint64_t id : overdue) {
            const auto it = state_->pending.find(id);
            const PlatformSink::State::Pending p = it->second;  // complete_locked erases it
            const std::string& backend = p.route == 1   ? state_->adsBackendName
                                         : p.route == 2 ? state_->httpBackendName
                                                        : state_->backendName;
            ++state_->timedOut;
            if (p.method == "purchases.buy" || p.method == "purchases.restore") {
                state_->watched[id] = {p.method, p.args};
                while (state_->watched.size() > kPlatformMaxWatchedPurchases)
                    state_->watched.erase(state_->watched.begin());
            }
            state_->complete_locked(state_->generation, id, false, Json(),
                                    {"network",
                                     "platform." + p.method + " got no answer from the " + in_quotes(backend) +
                                         " backend in " + std::format("{:g}", p.seconds) +
                                         " s, so the engine gave up on it",
                                     "Offer a retry; an answer that arrives later is ignored" +
                                         std::string(p.method == "purchases.buy" || p.method == "purchases.restore"
                                                         ? " (but a purchase that did go through reaches "
                                                           "platform.on(\"purchase\"), so grant what arrives there)"
                                                         : "") +
                                         "."});
            cancelled.push_back({id, p.route});
        }
    }
    for (const Cancelled& c : cancelled) {
        PlatformBackend* b = c.route == 1 ? adsBackend_.get() : c.route == 2 ? httpBackend_.get() : backend_.get();
        if (b) b->cancel(c.id);
    }
}

double PlatformServices::request_timeout(const std::string& method, const Json& args) const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->timeout_for(method, args);
}

void PlatformServices::set_request_timeout(const std::string& method, double seconds) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    if (seconds > 0.0 && std::isfinite(seconds))
        state_->timeoutOverrides[method] = seconds;
    else
        state_->timeoutOverrides.erase(method);
}

void PlatformServices::set_clock(Clock clock) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->clock = std::move(clock);
}

std::uint64_t PlatformServices::dropped_events() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->droppedEvents;
}
std::uint64_t PlatformServices::dropped_answers() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->droppedAnswers;
}
std::uint64_t PlatformServices::timed_out() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->timedOut;
}

std::vector<PlatformAnswer> PlatformServices::take_answers() {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return std::exchange(state_->answers, {});
}

std::vector<PlatformEvent> PlatformServices::take_events() {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return std::exchange(state_->events, {});
}

Result<void> PlatformServices::lobby_send(const Json& message) {
    if (!has_service("lobbies"))
        return Error{"the " + backend_->name() + " platform has no lobbies",
                     "Use your own server: \"network\": {\"lobbies\": \"relay\", \"relay\": \"host:port\"} in "
                     "factoria.json (docs/MULTIPLAYER.md)."};
    // No request of the game's: it has no id to answer, so what the backend completes it with is ignored.
    backend_->request(0, "lobby.send", Json::object({{"message", message}}), sink());
    return {};
}

std::vector<Json> PlatformServices::take_lobby_messages() {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return std::exchange(state_->lobbyMessages, {});
}

Json PlatformServices::player() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->player;
}

std::size_t PlatformServices::pending() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->pending.size() + state_->gateJobs.size() + state_->scoreJobs.size() + state_->walletJobs.size() +
           state_->ownershipJobs.size();
}

std::size_t PlatformServices::gated() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->gateJobs.size();
}

std::size_t PlatformServices::scoring() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    return state_->scoreJobs.size();
}

void PlatformServices::set_score_gate(std::shared_ptr<ScoreGate> gate) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->scoreGate = std::move(gate);
}

void PlatformServices::set_wallet_gate(std::shared_ptr<WalletGate> gate) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->walletGate = std::move(gate);
}

void PlatformServices::set_ownership_gate(std::shared_ptr<OwnershipGate> gate) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->ownershipGate = std::move(gate);
}

void PlatformServices::set_purchase_gate(std::shared_ptr<PurchaseGate> gate) {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->gate = std::move(gate);
}

Json PlatformServices::info() const {
    std::lock_guard<std::mutex> lock(state_->mutex);
    Json services = Json::array();
    for (const std::string& s : state_->services) services.push_back(s);
    if (state_->walletGate) services.push_back("wallet");  // answered by the validator, whatever the store backend
    // The backend that answers ads.*: the ads plugin, else the store backend when it offers ads, else "none".
    const std::string adsBackend = !state_->adsBackendName.empty()          ? state_->adsBackendName
                                   : contains(state_->storeServices, "ads") ? state_->backendName
                                                                            : std::string("none");
    // The backend that answers http.fetch: the engine's client, else the store backend when it offers http (the fake), else "none".
    const std::string httpBackend = !state_->httpBackendName.empty()          ? state_->httpBackendName
                                    : contains(state_->storeServices, "http") ? state_->backendName
                                                                              : std::string("none");
    Json hosts = Json::array();
    for (const std::string& h : state_->network.hosts) hosts.push_back(h);
    return Json::object({{"backend", state_->backendName},
                         {"adsBackend", adsBackend},
                         {"httpBackend", httpBackend},
                         {"networkHosts", hosts},
                         {"release", state_->release},
                         {"services", services},
                         {"audience", state_->catalog.adsAudience},
                         {"underAge", state_->catalog.adsAudience == "children" ? Json(true)
                                      : state_->underAge                        ? Json(*state_->underAge)
                                                                                : Json(nullptr)},
                         {"player", state_->player},
                         {"pending", state_->pending.size() + state_->gateJobs.size()},
                         {"droppedEvents", state_->droppedEvents},
                         {"timedOut", state_->timedOut}});
}

void PlatformServices::forget_under_age() {
    std::lock_guard<std::mutex> lock(state_->mutex);
    state_->underAge.reset();
}

void PlatformServices::reset_session() {
    {
        std::lock_guard<std::mutex> lock(state_->mutex);
        state_->pending.clear();
        state_->watched.clear();
        state_->clear_gate();
        state_->answers.clear();
        state_->events.clear();
        state_->lobbyMessages.clear();
        state_->transactions.clear();
        state_->player = unknown_player();
        state_->underAge.reset();
        state_->droppedEvents = state_->droppedAnswers = state_->timedOut = 0;
        state_->warnedEventOverflow = state_->warnedAnswerOverflow = state_->warnedLatePurchase = false;
    }
    if (FakeBackend* f = fake()) f->reset();
    refresh_backend();
}

}  // namespace fa
