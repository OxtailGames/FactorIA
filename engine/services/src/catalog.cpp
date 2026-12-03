// The "platform" section of factoria.json: parsing with errors that teach, and lookups by id.
#include <algorithm>
#include <cmath>
#include <limits>
#include <set>

#include "fa/core/strings.h"
#include "fa/services/network.h"
#include "fa/services/platform.h"

namespace fa {

namespace {

const std::vector<std::string>& platform_names_list() {
    static const std::vector<std::string> names = {"windows", "macos", "linux", "ios", "android", "web"};
    return names;
}

bool valid_id(const std::string& s) {
    if (s.empty() || s.size() > 64) return false;
    return std::all_of(s.begin(), s.end(),
                       [](unsigned char c) { return std::isalnum(c) || c == '_' || c == '.' || c == '-'; });
}

bool valid_backend_name(const std::string& s) {
    return !s.empty() && s.size() <= 64 && s[0] >= 'a' && s[0] <= 'z' && std::all_of(s.begin(), s.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_';
    });
}

// ca-app-pub-<16 digits><separator><10 digits>: an AdMob app id has a '~', an ad unit id a '/'.
bool admob_id_shape(const std::string& s, char separator) {
    static const std::string prefix = "ca-app-pub-";
    if (s.size() != prefix.size() + 16 + 1 + 10 || s.compare(0, prefix.size(), prefix) != 0) return false;
    for (std::size_t i = prefix.size(); i < s.size(); ++i) {
        const bool sep = i == prefix.size() + 16;
        if (sep ? s[i] != separator : !std::isdigit(static_cast<unsigned char>(s[i]))) return false;
    }
    return true;
}

std::string in_quotes(const std::string& s) { return Json(s).dump(); }

std::string in_quotes_list(const std::vector<std::string>& items) {
    std::string out;
    for (std::size_t i = 0; i < items.size(); ++i) out += (i ? ", " : "") + in_quotes(items[i]);
    return out;
}

// ` (did you mean "x"?)` or nothing.
std::string suggestion(const std::string& input, const std::vector<std::string>& candidates) {
    const std::string best = closest_match(input, candidates);
    return best.empty() ? std::string() : " (did you mean " + in_quotes(best) + "?)";
}

// Reads one section into the catalog, collecting issues. Keeps the context (section name, pointers) in one place.
struct Parser {
    PlatformCatalogParse out;

    void issue(const std::string& pointer, std::string message, std::string hint, bool warning = false) {
        out.issues.push_back({pointer, std::move(message), std::move(hint), warning});
    }

    // Keys of `obj` that are not in `known`: warnings with a suggestion.
    void unknown_keys(const Json& obj, const std::string& pointer, const std::vector<std::string>& known) {
        for (auto it = obj.begin(); it != obj.end(); ++it)
            if (std::find(known.begin(), known.end(), it.key()) == known.end())
                issue(pointer + "/" + it.key(),
                      "unknown key " + in_quotes(it.key()) + "; the keys here are " + in_quotes_list(known) +
                          suggestion(it.key(), known),
                      "Remove it, or fix the spelling (docs/PLATFORM.md, \"The catalog\").", true);
    }

    // A required, non-empty string.
    bool need_string(const Json& obj, const std::string& pointer, const char* key, std::string& dst,
                     const std::string& example) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) {
            issue(pointer + "/" + key, std::string("missing ") + in_quotes(key),
                  "Add it, e.g. \"" + std::string(key) + "\": " + example + ".");
            return false;
        }
        if (!it->is_string() || it->get<std::string>().empty()) {
            issue(pointer + "/" + key, std::string("expected a non-empty string, got ") + describe_json_value(*it),
                  "Write the " + std::string(key) + " as text, e.g. \"" + std::string(key) + "\": " + example + ".");
            return false;
        }
        dst = it->get<std::string>();
        return true;
    }

    void opt_string(const Json& obj, const std::string& pointer, const char* key, std::string& dst) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) return;
        if (!it->is_string()) {
            issue(pointer + "/" + key, "expected a string, got " + describe_json_value(*it), "Write it as text.");
            return;
        }
        dst = it->get<std::string>();
    }

    // A text that is either written in factoria.json (`key`) or names a locale key (`keyKey`, e.g. "name" / "nameKey"). The
    // text is required unless `required` is false; one of the two must be there when it is required.
    void text_or_key(const Json& obj, const std::string& pointer, const char* key, const char* keyKey,
                     std::string& text, std::string& locKey, bool required, const std::string& example) {
        const bool hasKey = obj.contains(keyKey) && !obj[keyKey].is_null();
        if (hasKey) {
            const Json& v = obj[keyKey];
            if (!v.is_string() || v.get<std::string>().empty()) {
                issue(pointer + "/" + keyKey,
                      "expected a locale key (a non-empty string), got " + describe_json_value(v),
                      "Write the key of locales/<language>.json, e.g. \"" + std::string(keyKey) +
                          "\": \"store.first_win.name\".");
                return;
            }
            locKey = v.get<std::string>();
            out.catalog.textKeyRefs.push_back({pointer + "/" + keyKey, locKey});
        }
        if (required && !hasKey)
            need_string(obj, pointer, key, text, example);
        else
            opt_string(obj, pointer, key, text);
    }

    void opt_bool(const Json& obj, const std::string& pointer, const char* key, bool& dst) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) return;
        if (!it->is_boolean()) {
            issue(pointer + "/" + key, "expected true or false, got " + describe_json_value(*it), "Use true or false.");
            return;
        }
        dst = it->get<bool>();
    }

    // A whole number in [lo, hi] (a limit of a leaderboard).
    bool limit_number(const Json& v, const std::string& pointer, long long lo, long long& dst) {
        constexpr double kMax = 9.0e15;  // exact in a double and far above any score
        if (!v.is_number() || !std::isfinite(v.get<double>()) || v.get<double>() != std::floor(v.get<double>()) ||
            v.get<double>() < static_cast<double>(lo) || v.get<double>() > kMax) {
            issue(pointer,
                  "expected a whole number of at least " + std::to_string(lo) + ", got " + describe_json_value(v),
                  "Write a whole number, e.g. 5000.");
            return false;
        }
        dst = static_cast<long long>(v.get<double>());
        return true;
    }

    // "limits" of a leaderboard: {"maxScore": n, "minScore": n, "minTimeMs": n | {"<level>": n}}.
    void read_limits(const Json& obj, const std::string& pointer, PlatformLeaderboard::Limits& dst) {
        auto it = obj.find("limits");
        if (it == obj.end() || it->is_null()) return;
        const std::string lp = pointer + "/limits";
        if (!it->is_object()) {
            issue(lp,
                  "expected an object like {\"maxScore\": 5000, \"minTimeMs\": 30000}, got " + describe_json_value(*it),
                  "Declare the best possible score and the least possible time of a run "
                  "(docs/platform/PLATFORM_VALIDATOR.md, \"Scores\").");
            return;
        }
        unknown_keys(*it, lp, {"maxScore", "minScore", "minTimeMs"});
        long long v = 0;
        if (auto m = it->find("maxScore"); m != it->end() && !m->is_null()) {
            if (limit_number(*m, lp + "/maxScore", -9000000000000000LL, v)) dst.maxScore = v;
        }
        if (auto m = it->find("minScore"); m != it->end() && !m->is_null()) {
            if (limit_number(*m, lp + "/minScore", -9000000000000000LL, v)) dst.minScore = v;
        }
        if (auto m = it->find("minTimeMs"); m != it->end() && !m->is_null()) {
            if (m->is_object()) {
                for (auto li = m->begin(); li != m->end(); ++li) {
                    if (limit_number(li.value(), lp + "/minTimeMs/" + li.key(), 0, v))
                        dst.minTimeMsByLevel[li.key()] = v;
                }
            } else if (limit_number(*m, lp + "/minTimeMs", 0, v)) {
                dst.minTimeMs = v;
            }
        }
        if (dst.maxScore && dst.minScore && *dst.minScore > *dst.maxScore)
            issue(lp + "/minScore",
                  "minScore (" + std::to_string(*dst.minScore) + ") is above maxScore (" +
                      std::to_string(*dst.maxScore) + "): no score would pass",
                  "Make minScore at most maxScore.");
    }

    // An enum string; `dst` keeps its default when the key is absent. `required`: absent is an error.
    bool read_enum(const Json& obj, const std::string& pointer, const char* key, const std::vector<std::string>& values,
                   const std::string& what, std::string& dst, bool required) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) {
            if (required)
                issue(pointer + "/" + key,
                      std::string("missing ") + in_quotes(key) + "; use one of " + in_quotes_list(values),
                      "Add it, e.g. \"" + std::string(key) + "\": " + in_quotes(values[0]) + ".");
            return !required;
        }
        const std::string got = it->is_string() ? it->get<std::string>() : std::string();
        if (!it->is_string() || std::find(values.begin(), values.end(), got) == values.end()) {
            const std::string shown = it->is_string() ? in_quotes(got) : describe_json_value(*it);
            issue(pointer + "/" + key,
                  shown + " is not " + what + "; use one of " + in_quotes_list(values) +
                      (it->is_string() ? suggestion(got, values) : std::string()),
                  "Fix the value in factoria.json (docs/PLATFORM.md, \"The catalog\").");
            return false;
        }
        dst = got;
        return true;
    }

    // "ids": {"steam": "ACH_WIN"} - the store id for each backend.
    void read_ids(const Json& obj, const std::string& pointer, PlatformEntry& e) {
        auto it = obj.find("ids");
        if (it == obj.end() || it->is_null()) return;
        if (!it->is_object()) {
            issue(pointer + "/ids",
                  "expected an object mapping backend names to store ids, got " + describe_json_value(*it),
                  "Example: \"ids\": {\"steam\": \"ACH_WIN_ONE_GAME\", \"apple\": \"com.studio.game.first_win\"}.");
            return;
        }
        for (auto ii = it->begin(); ii != it->end(); ++ii) {
            const std::string p = pointer + "/ids/" + ii.key();
            if (!valid_backend_name(ii.key())) {
                issue(p,
                      in_quotes(ii.key()) +
                          " is not a backend name; use the name the backend registers, lower-case letters, digits and "
                          "underscores (\"steam\", \"apple\")",
                      "The keys of \"ids\" are backend names; the value is the id that store uses.");
                continue;
            }
            if (!ii->is_string() || ii->get<std::string>().empty()) {
                issue(p, "expected the store's id as a non-empty string, got " + describe_json_value(*ii),
                      "Example: \"" + ii.key() + "\": \"ACH_WIN_ONE_GAME\".");
                continue;
            }
            e.ids[ii.key()] = ii->get<std::string>();
        }
    }

    // id: required, valid, unique within the section. Returns false when the entry cannot be used.
    bool read_id(const Json& obj, const std::string& pointer, const std::string& noun, std::set<std::string>& seen,
                 std::map<std::string, std::string>& firstAt, PlatformEntry& e) {
        auto it = obj.find("id");
        if (it == obj.end() || it->is_null()) {
            issue(pointer + "/id", "missing \"id\"; every " + noun + " needs the unique id scripts use",
                  "Add one, e.g. \"id\": \"first_win\" (1-64 letters, digits, '_', '.' or '-').");
            return false;
        }
        if (!it->is_string() || !valid_id(it->get<std::string>())) {
            issue(pointer + "/id",
                  describe_json_value(*it) + " is not a valid id; use 1-64 letters, digits, '_', '.' or '-'",
                  "Example: \"id\": \"first_win\". The id is what scripts pass to platform.*; the store's own id goes "
                  "in \"ids\".");
            return false;
        }
        e.id = it->get<std::string>();
        if (!seen.insert(e.id).second) {
            issue(pointer + "/id", "the id " + in_quotes(e.id) + " is used twice (first at " + firstAt[e.id] + ")",
                  "Ids are unique within the section: rename one.");
            return false;
        }
        firstAt[e.id] = pointer + "/id";
        return true;
    }

    template <class T, class F>
    void read_section(const Json& root, const char* key, const std::string& noun, F&& readEntry, std::vector<T>& dst,
                      const std::string& base = "/platform/") {
        auto it = root.find(key);
        if (it == root.end() || it->is_null()) return;
        const std::string pointer = base + key;
        if (!it->is_array()) {
            issue(pointer, "expected an array of " + noun + "s, got " + describe_json_value(*it),
                  "Write a list: \"" + std::string(key) + "\": [{\"id\": \"...\"}].");
            return;
        }
        std::set<std::string> seen;
        std::map<std::string, std::string> firstAt;
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& e = (*it)[i];
            const std::string p = pointer + "/" + std::to_string(i);
            if (!e.is_object()) {
                issue(p, "expected an object describing the " + noun + ", got " + describe_json_value(e),
                      "Example: {\"id\": \"...\"}.");
                continue;
            }
            T entry;
            const std::size_t before = out.issues.size();
            const bool idOk = read_id(e, p, noun, seen, firstAt, entry);
            readEntry(e, p, entry);
            bool failed = !idOk;
            for (std::size_t k = before; k < out.issues.size(); ++k) failed = failed || !out.issues[k].warning;
            if (!failed) dst.push_back(std::move(entry));
        }
    }

    // platform.ads.appIds / audience / backend.
    void read_ads_settings(const Json& ads) {
        const std::string base = "/platform/ads";
        read_app_ids(ads, base);
        read_enum(ads, base, "audience", {"general", "children", "mixed"}, "an audience", out.catalog.adsAudience,
                  false);
        opt_bool(ads, base, "trackingPrompt", out.catalog.adsTrackingPrompt);
        text_or_key(ads, base, "trackingDescription", "trackingDescriptionKey", out.catalog.adsTrackingDescription,
                    out.catalog.adsTrackingDescriptionKey, false,
                    "\"Your data is used to show you ads that fit you.\"");
        if (out.catalog.adsTrackingPrompt && out.catalog.adsAudience == "children")
            issue(base + "/trackingPrompt",
                  "trackingPrompt is true but the audience is \"children\": a game for children must not ask to track "
                  "the player",
                  "Remove trackingPrompt (the App Store rules for the Kids category forbid the tracking sheet and "
                  "third-party "
                  "advertising), or set \"audience\" to \"mixed\" so that only an adult is asked (docs/PLATFORM.md, "
                  "\"Children and consent\").");
        if (auto it = ads.find("backend"); it != ads.end() && !it->is_null()) {
            const std::string pointer = base + "/backend";
            if (!it->is_string() || !valid_backend_name(it->get<std::string>())) {
                issue(pointer, "expected \"auto\" or the name of an ads plugin, got " + describe_json_value(*it),
                      "Use \"auto\" (the default) or the name of a plugin declared in \"plugins\" that offers only "
                      "ads, e.g. \"admob\".");
            } else if (it->get<std::string>() != "auto") {
                out.catalog.adsBackend = it->get<std::string>();
                out.catalog.adsBackendPointer = pointer;
                out.catalog.backendRefs.push_back({pointer, out.catalog.adsBackend});
            }
        }
    }

    void read_app_ids(const Json& ads, const std::string& base) {
        auto it = ads.find("appIds");
        if (it == ads.end() || it->is_null()) return;
        const std::string pointer = base + "/appIds";
        if (!it->is_object()) {
            issue(pointer,
                  "expected an object like {\"android\": \"ca-app-pub-1234567890123456~1234567890\"}, got " +
                      describe_json_value(*it),
                  "Copy the app id from the AdMob console (Apps > App settings), one per platform.");
            return;
        }
        static const std::vector<std::string> known = {"android", "ios"};
        for (auto ai = it->begin(); ai != it->end(); ++ai) {
            const std::string p = pointer + "/" + ai.key();
            if (std::find(known.begin(), known.end(), ai.key()) == known.end()) {
                issue(p,
                      in_quotes(ai.key()) + " is not a platform with an ad network; use " + in_quotes_list(known) +
                          suggestion(ai.key(), known),
                      "Example: \"appIds\": {\"android\": \"ca-app-pub-1234567890123456~1234567890\"}.");
                continue;
            }
            if (!ai->is_string() || ai->get<std::string>().empty()) {
                issue(p, "expected the app id as a non-empty string, got " + describe_json_value(*ai),
                      "AdMob app ids look like ca-app-pub-1234567890123456~1234567890 (a tilde, not a slash: the slash "
                      "form is an ad unit).");
                continue;
            }
            if (!admob_id_shape(ai->get<std::string>(), '~')) {
                issue(p,
                      in_quotes(ai->get<std::string>()) +
                          " is not an AdMob app id: they look like ca-app-pub-1234567890123456~1234567890",
                      "Copy it from the AdMob console (Apps > App settings > App ID). An id with a slash "
                      "(ca-app-pub-.../...) is an ad unit: it goes in "
                      "a placement's \"ids\": {\"admob\": \"...\"} (Android) or {\"admob_ios\": \"...\"} (iOS). The "
                      "wrong id in the manifest "
                      "stops the app at start.");
                continue;
            }
            out.catalog.adsAppIds[ai.key()] = ai->get<std::string>();
        }
    }

    // "validator": {"url", "timeoutMs"} and "purchases": {"validate"}: the purchase validator (docs/platform/PLATFORM_VALIDATOR.md).
    void read_validator(const Json& root) {
        PlatformCatalog& c = out.catalog;
        if (auto it = root.find("validator"); it != root.end() && !it->is_null()) {
            if (!it->is_object()) {
                issue("/platform/validator",
                      "expected an object like {\"url\": \"https://validator.example.com\"}, got " +
                          describe_json_value(*it),
                      "Example: \"validator\": {\"url\": \"https://validator.example.com\", \"timeoutMs\": 10000} "
                      "(docs/platform/PLATFORM_VALIDATOR.md).");
            } else {
                unknown_keys(*it, "/platform/validator", {"url", "timeoutMs"});
                opt_string(*it, "/platform/validator", "url", c.validatorUrl);
                if (!c.validatorUrl.empty()) {
                    auto url = parse_http_url(c.validatorUrl);
                    if (!url.ok())
                        issue("/platform/validator/url", "the address is not usable: " + url.error().message,
                              "Write the base address of the validator, e.g. \"https://validator.example.com\".");
                    else if (url->scheme != "https" && !NetworkPolicy::is_loopback(url->host))
                        issue("/platform/validator/url",
                              "the validator address " + in_quotes(c.validatorUrl) +
                                  " is plain http: it must be https unless the host is loopback",
                              "Put a TLS terminator in front of the validator and write \"https://" + url->host +
                                  "...\" (http://localhost works while developing; "
                                  "docs/platform/PLATFORM_VALIDATOR.md).");
                }
                if (auto t = it->find("timeoutMs"); t != it->end() && !t->is_null()) {
                    if (!t->is_number_integer() || t->get<long long>() < 1000 || t->get<long long>() > 60000)
                        issue("/platform/validator/timeoutMs",
                              "expected a whole number of milliseconds from 1000 to 60000, got " +
                                  describe_json_value(*t),
                              "How long the game waits for the validator before it keeps the purchase unfinished; the "
                              "default is 10000.");
                    else
                        c.validatorTimeoutMs = static_cast<int>(t->get<long long>());
                }
            }
        }
        if (auto it = root.find("purchases"); it != root.end() && !it->is_null()) {
            if (!it->is_object()) {
                issue("/platform/purchases",
                      "expected an object like {\"validate\": true}, got " + describe_json_value(*it),
                      "Example: \"purchases\": {\"validate\": true} (docs/platform/PLATFORM_VALIDATOR.md).");
            } else {
                unknown_keys(*it, "/platform/purchases", {"validate"});
                opt_bool(*it, "/platform/purchases", "validate", c.validatePurchases);
            }
        }
        if (c.validatePurchases && c.validatorUrl.empty())
            issue(
                "/platform/purchases/validate",
                "purchases.validate is on but platform.validator.url is not set, so there is nothing to validate with",
                "Add \"validator\": {\"url\": \"https://validator.example.com\"} next to \"purchases\", or set "
                "\"validate\": false "
                "(run the validator with `factoria validator`, docs/platform/PLATFORM_VALIDATOR.md).");
    }

    void read_backend(const Json& root) {
        auto it = root.find("backend");
        if (it == root.end() || it->is_null()) return;
        const std::string pointer = "/platform/backend";
        const std::string hint =
            "Use \"auto\" (the default), the name of a plugin declared in \"plugins\" (\"steam\"), or an object per "
            "platform: {\"windows\": \"steam\", \"macos\": \"steam\", \"ios\": \"apple\"}.";
        auto name = [&](const Json& v, const std::string& p) -> std::optional<std::string> {
            if (!v.is_string() || !valid_backend_name(v.get<std::string>())) {
                issue(p, "expected \"auto\" or a plugin name, got " + describe_json_value(v), hint);
                return std::nullopt;
            }
            return v.get<std::string>() == "auto" ? std::string() : v.get<std::string>();
        };
        if (it->is_object()) {
            for (auto pi = it->begin(); pi != it->end(); ++pi) {
                const std::string p = pointer + "/" + pi.key();
                const auto& all = platform_names_list();
                if (std::find(all.begin(), all.end(), pi.key()) == all.end()) {
                    issue(p,
                          in_quotes(pi.key()) + " is not a platform; use " + in_quotes_list(all) +
                              suggestion(pi.key(), all),
                          hint);
                    continue;
                }
                if (auto n = name(*pi, p)) {
                    out.catalog.backendByPlatform[pi.key()] = *n;
                    if (!n->empty()) out.catalog.backendRefs.push_back({p, *n});
                }
            }
        } else if (auto n = name(*it, pointer)) {
            out.catalog.backend = *n;
            if (!n->empty()) out.catalog.backendRefs.push_back({pointer, *n});
        }
    }
};

}  // namespace

const std::string& PlatformEntry::store_id(const std::string& backend) const {
    auto it = ids.find(backend);
    return it != ids.end() ? it->second : id;
}

std::string PlatformCatalog::backend_for(const std::string& platform) const {
    auto it = backendByPlatform.find(platform);
    return it != backendByPlatform.end() ? it->second : backend;
}

namespace {
template <class T>
const T* find_by_id(const std::vector<T>& v, const std::string& id) {
    auto it = std::find_if(v.begin(), v.end(), [&](const T& e) { return e.id == id; });
    return it == v.end() ? nullptr : &*it;
}
template <class T>
Json ids_of(const std::vector<T>& v) {
    Json a = Json::array();
    for (const T& e : v) a.push_back(e.id);
    return a;
}
}  // namespace

const PlatformAchievement* PlatformCatalog::find_achievement(const std::string& id) const {
    return find_by_id(achievements, id);
}
const PlatformStat* PlatformCatalog::find_stat(const std::string& id) const { return find_by_id(stats, id); }
const PlatformLeaderboard* PlatformCatalog::find_leaderboard(const std::string& id) const {
    return find_by_id(leaderboards, id);
}
const PlatformProduct* PlatformCatalog::find_product(const std::string& id) const { return find_by_id(products, id); }
const PlatformPlacement* PlatformCatalog::find_placement(const std::string& id) const {
    return find_by_id(placements, id);
}

Json PlatformLeaderboard::Limits::to_json() const {
    Json j = Json::object();
    if (maxScore) j["maxScore"] = *maxScore;
    if (minScore) j["minScore"] = *minScore;
    if (minTimeMs) j["minTimeMs"] = *minTimeMs;
    if (!minTimeMsByLevel.empty()) {
        Json m = Json::object();
        for (const auto& [k, v] : minTimeMsByLevel) m[k] = v;
        j["minTimeMs"] = m;
    }
    return j;
}

Json PlatformCatalog::ids_json() const {
    return Json::object({{"achievements", ids_of(achievements)},
                         {"stats", ids_of(stats)},
                         {"leaderboards", ids_of(leaderboards)},
                         {"products", ids_of(products)},
                         {"placements", ids_of(placements)}});
}

Error PlatformIssue::to_error() const { return make_error("factoria.json#" + pointer + ": " + message, hint); }

bool PlatformCatalogParse::ok() const {
    return std::none_of(issues.begin(), issues.end(), [](const PlatformIssue& i) { return !i.warning; });
}

PlatformCatalogParse parse_platform_catalog(const Json& section) {
    Parser p;
    if (section.is_null()) return p.out;
    if (!section.is_object()) {
        p.issue("/platform", "expected an object like {\"achievements\": [...]}, got " + describe_json_value(section),
                "The section holds optional lists: achievements, stats, leaderboards, products, and \"backend\" "
                "(docs/PLATFORM.md).");
        return std::move(p.out);
    }
    p.unknown_keys(section, "/platform",
                   {"backend", "achievements", "stats", "leaderboards", "products", "ads", "validator", "purchases"});
    p.read_backend(section);

    p.read_section<PlatformAchievement>(
        section, "achievements", "achievement",
        [&](const Json& e, const std::string& ptr, PlatformAchievement& a) {
            p.unknown_keys(e, ptr, {"id", "name", "nameKey", "description", "descriptionKey", "hidden", "ids"});
            p.text_or_key(e, ptr, "name", "nameKey", a.name, a.nameKey, true,
                          "\"First win\" (or \"nameKey\": a locale key)");
            p.text_or_key(e, ptr, "description", "descriptionKey", a.description, a.descriptionKey, false, "");
            p.opt_bool(e, ptr, "hidden", a.hidden);
            p.read_ids(e, ptr, a);
        },
        p.out.catalog.achievements);

    p.read_section<PlatformStat>(
        section, "stats", "stat",
        [&](const Json& e, const std::string& ptr, PlatformStat& s) {
            p.unknown_keys(e, ptr, {"id", "type", "ids"});
            p.read_enum(e, ptr, "type", {"int", "float"}, "a stat type", s.type, false);
            p.read_ids(e, ptr, s);
        },
        p.out.catalog.stats);

    p.read_section<PlatformLeaderboard>(
        section, "leaderboards", "leaderboard",
        [&](const Json& e, const std::string& ptr, PlatformLeaderboard& l) {
            p.unknown_keys(e, ptr, {"id", "name", "nameKey", "order", "period", "ids", "proof", "limits"});
            p.text_or_key(e, ptr, "name", "nameKey", l.name, l.nameKey, true,
                          "\"High score\" (or \"nameKey\": a locale key)");
            p.read_enum(e, ptr, "order", {"descending", "ascending"}, "a leaderboard order", l.order, false);
            p.read_enum(e, ptr, "period", {"allTime", "daily", "weekly"}, "a leaderboard period", l.period, false);
            p.read_enum(e, ptr, "proof", {"none", "replay", "limits"}, "a score proof", l.proof, false);
            p.read_limits(e, ptr, l.limits);
            if (l.proof == "limits" && !l.limits.any())
                p.issue(
                    ptr + "/limits", "\"proof\": \"limits\" needs limits that refuse something",
                    "Add \"limits\": {\"maxScore\": 5000} (and/or minScore, minTimeMs), or use \"proof\": \"replay\".");
            p.read_ids(e, ptr, l);
        },
        p.out.catalog.leaderboards);

    p.read_section<PlatformProduct>(
        section, "products", "product",
        [&](const Json& e, const std::string& ptr, PlatformProduct& pr) {
            p.unknown_keys(
                e, ptr,
                {"id", "type", "title", "titleKey", "description", "descriptionKey", "price", "currency", "ids"});
            p.read_enum(e, ptr, "type", {"consumable", "nonConsumable", "subscription"}, "a product type", pr.type,
                        true);
            p.text_or_key(e, ptr, "title", "titleKey", pr.title, pr.titleKey, true,
                          "\"100 gems\" (or \"titleKey\": a locale key)");
            p.text_or_key(e, ptr, "description", "descriptionKey", pr.description, pr.descriptionKey, false, "");
            if (auto it = e.find("price"); it != e.end() && !it->is_null()) {
                if (!it->is_number() || !std::isfinite(it->get<double>()) || it->get<double>() < 0)
                    p.issue(ptr + "/price", "expected a number of at least 0, got " + describe_json_value(*it),
                            "The price is only used by the fake backend (real stores give their own), e.g. \"price\": "
                            "0.99.");
                else
                    pr.price = it->get<double>();
            }
            if (auto it = e.find("currency"); it != e.end() && !it->is_null()) {
                if (!it->is_string() || it->get<std::string>().empty())
                    p.issue(ptr + "/currency",
                            "expected a currency code such as \"USD\", got " + describe_json_value(*it),
                            "Example: \"currency\": \"EUR\". The default is \"USD\".");
                else
                    pr.currency = it->get<std::string>();
            }
            p.read_ids(e, ptr, pr);
        },
        p.out.catalog.products);

    // "ads": {"placements": [...]}
    if (auto it = section.find("ads"); it != section.end() && !it->is_null()) {
        if (!it->is_object()) {
            p.issue("/platform/ads", "expected an object like {\"placements\": [...]}, got " + describe_json_value(*it),
                    "Example: \"ads\": {\"placements\": [{\"id\": \"more_time\"}]} (docs/PLATFORM.md, \"Ads\").");
        } else {
            p.unknown_keys(*it, "/platform/ads",
                           {"placements", "appIds", "audience", "backend", "trackingPrompt", "trackingDescription",
                            "trackingDescriptionKey"});
            p.read_ads_settings(*it);
            p.read_section<PlatformPlacement>(
                *it, "placements", "ad placement",
                [&](const Json& e, const std::string& ptr, PlatformPlacement& pl) {
                    p.unknown_keys(e, ptr, {"id", "type", "description", "ids"});
                    p.read_enum(e, ptr, "type", {"rewarded"}, "an ad type", pl.type, false);
                    p.opt_string(e, ptr, "description", pl.description);
                    p.read_ids(e, ptr, pl);
                },
                p.out.catalog.placements, "/platform/ads/");
        }
    }

    p.read_validator(section);
    // A board that is proved by the validator needs one to ask.
    if (p.out.catalog.validatorUrl.empty()) {
        for (std::size_t i = 0; i < p.out.catalog.leaderboards.size(); ++i)
            if (p.out.catalog.leaderboards[i].proof != "none")
                p.issue("/platform/leaderboards/" + std::to_string(i) + "/proof",
                        "the leaderboard " + in_quotes(p.out.catalog.leaderboards[i].id) + " declares \"proof\": " +
                            in_quotes(p.out.catalog.leaderboards[i].proof) + " but platform.validator.url is not set",
                        "Add \"validator\": {\"url\": \"https://validator.example.com\"} to \"platform\" (run the "
                        "validator with "
                        "`factoria validator`, docs/platform/PLATFORM_VALIDATOR.md, \"Scores\"), or remove the proof.");
    }
    return std::move(p.out);
}

Result<PlatformCatalog> load_platform_catalog(const Json& section) {
    PlatformCatalogParse parsed = parse_platform_catalog(section);
    for (const PlatformIssue& i : parsed.issues)
        if (!i.warning) return i.to_error();
    return std::move(parsed.catalog);
}

}  // namespace fa
