#include "fa/scene/weather.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <map>
#include <mutex>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/time_of_day.h"

namespace fa {

// ---------------------------------------------------------------------------------------------------------------- the store --

WeatherStore& weather_store(World& world) { return *world.weather_; }
const WeatherStore& weather_store(const World& world) { return *world.weather_; }
const WeatherOutput& weather_output(const World& world) { return weather_store(world).output; }

namespace {

float sat01(float x) { return x < 0.0f ? 0.0f : (x > 1.0f ? 1.0f : (x == x ? x : 0.0f)); }
float smooth01(float t) {
    t = sat01(t);
    return t * t * (3.0f - 2.0f * t);
}

// ------------------------------------------------------------------------------------------------------------ the built-ins --
const std::vector<std::string>& kind_names() {
    static const std::vector<std::string> names = {"none", "rain", "snow", "dust"};
    return names;
}

struct BuiltinTable {
    std::vector<std::string> names;
    std::map<std::string, std::shared_ptr<const WeatherState>, std::less<>> states;
};

const BuiltinTable& builtins() {
    static const BuiltinTable table = [] {
        BuiltinTable t;
        auto add = [&](const char* name, float cover, float density, float fog, float windSpeed, float gust, float dim,
                       float exposure, float precip, PrecipitationKind kind, float wet, float snow, float puddles,
                       float lightning, std::optional<Color> fogColor = std::nullopt) {
            auto s = std::make_shared<WeatherState>();
            s->name = name;
            s->cloudCoverage = cover;
            s->cloudDensity = density;
            s->fogDensity = fog;
            s->windSpeed = windSpeed;
            s->windGust = gust;
            s->sunDim = dim;
            s->exposure = exposure;
            s->precipitation = precip;
            s->precipitationKind = kind;
            s->wetness = wet;
            s->snowCover = snow;
            s->puddles = puddles;
            s->lightning = lightning;
            s->fogColor = fogColor;
            t.names.push_back(name);
            t.states[name] = s;
        };
        using K = PrecipitationKind;
        //   name         cover density fog     wind gust  dim   exp    precip kind       wet   snow  pud   flash
        add("clear", 0.10f, 0.50f, 0.0f, 2.0f, 0.15f, 0.00f, 0.0f, 0.0f, K::None, 0.0f, 0.0f, 0.0f, 0.0f);
        add("cloudy", 0.65f, 0.70f, 0.0f, 4.0f, 0.25f, 0.25f, 0.0f, 0.0f, K::None, 0.0f, 0.0f, 0.0f, 0.0f);
        add("rain", 0.85f, 0.85f, 0.004f, 5.0f, 0.35f, 0.50f, 0.0f, 0.6f, K::Rain, 0.9f, 0.0f, 0.6f, 0.0f);
        add("storm", 1.00f, 1.00f, 0.008f, 12.0f, 0.70f, 0.75f, -0.3f, 1.0f, K::Rain, 1.0f, 0.0f, 1.0f, 6.0f);
        add("snow", 0.80f, 0.75f, 0.006f, 3.0f, 0.20f, 0.35f, 0.0f, 0.6f, K::Snow, 0.2f, 1.0f, 0.0f, 0.0f);
        add("fog", 0.50f, 0.50f, 0.040f, 1.0f, 0.05f, 0.30f, 0.0f, 0.0f, K::None, 0.2f, 0.0f, 0.0f, 0.0f,
            Color{0.70f, 0.72f, 0.75f, 1.0f});
        add("sandstorm", 0.50f, 0.40f, 0.030f, 14.0f, 0.60f, 0.50f, -0.2f, 0.8f, K::Dust, 0.0f, 0.0f, 0.0f, 0.0f,
            Color{0.75f, 0.60f, 0.40f, 1.0f});
        return t;
    }();
    return table;
}

Error state_error(std::string_view source, const std::string& pointer, const std::string& message,
                  const std::string& hint) {
    return Error{std::format("{}: {}: {}", source, pointer.empty() ? "/" : pointer, message), hint};
}

const char* kStateForm =
    "A weather state is {\"cloudCoverage\": 0.9, \"fogDensity\": 0.01, \"windSpeed\": 8, \"sunDim\": 0.5, "
    "\"precipitation\": "
    "0.6, \"precipitationKind\": \"rain\", \"wetness\": 0.9, \"lightning\": 6}; every key is optional.";

}  // namespace

// ------------------------------------------------------------------------------------------------------------- the document --

const std::vector<std::string>& builtin_weather_state_names() { return builtins().names; }

std::shared_ptr<const WeatherState> builtin_weather_state(std::string_view name) {
    const auto& t = builtins().states;
    const auto it = t.find(name);
    return it == t.end() ? nullptr : it->second;
}

Result<std::shared_ptr<const WeatherState>> parse_weather_state(const Json& json, std::string_view source) {
    if (!json.is_object()) return state_error(source, "", "a weather state is a JSON object", kStateForm);
    static const std::vector<std::string> keys = {
        "version",  "cloudCoverage", "cloudDensity",      "fogDensity",     "fogColor",  "wind",    "windSpeed",
        "windGust", "precipitation", "precipitationKind", "wetness",        "snowCover", "puddles", "lightning",
        "sunDim",   "exposure",      "ambience",          "ambienceVolume", "thunder"};
    for (auto it = json.begin(); it != json.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            return state_error(source, "/" + it.key(), std::format("unknown key '{}'", it.key()),
                               did_you_mean(it.key(), keys) + " " + kStateForm);
    if (json.contains("version") && (!json["version"].is_number_integer() || json["version"].get<long long>() != 1))
        return state_error(source, "/version", "\"version\" must be 1", "Write \"version\": 1 or leave it out.");

    auto st = std::make_shared<WeatherState>();
    st->name = std::string(source);
    std::optional<Error> failure;
    // A number of a key (when present) inside [lo, hi]; false when the key is absent.
    auto number = [&](const char* key, double lo, double hi, float& out) {
        if (failure || !json.contains(key)) return false;
        const Json& v = json[key];
        if (!v.is_number() || !std::isfinite(v.get<double>()) || v.get<double>() < lo || v.get<double>() > hi) {
            failure = state_error(source, std::string("/") + key,
                                  std::format("\"{}\" must be a number from {} to {}", key, lo, hi),
                                  std::string("Write a value inside that range. ") + kStateForm);
            return false;
        }
        out = float(v.get<double>());
        return true;
    };
    float x = 0.0f;
    if (number("cloudCoverage", 0, 1, x)) st->cloudCoverage = x;
    if (number("cloudDensity", 0, 1, x)) st->cloudDensity = x;
    if (number("windSpeed", 0, 1000, x)) st->windSpeed = x;
    if (number("windGust", 0, 1, x)) st->windGust = x;
    number("fogDensity", 0, 10, st->fogDensity);
    number("precipitation", 0, 1, st->precipitation);
    number("wetness", 0, 1, st->wetness);
    number("snowCover", 0, 1, st->snowCover);
    number("puddles", 0, 1, st->puddles);
    number("lightning", 0, 120, st->lightning);
    number("sunDim", 0, 1, st->sunDim);
    number("exposure", -4, 4, st->exposure);
    number("ambienceVolume", 0, 1, st->ambienceVolume);
    if (failure) return *failure;
    if (json.contains("ambience")) {
        if (!json["ambience"].is_string())
            return state_error(source, "/ambience", "\"ambience\" must be the project path of a sound file",
                               "Write e.g. \"audio/rain_loop.ogg\", or leave the key out for a state with no bed.");
        st->ambience = json["ambience"].get<std::string>();
    }
    if (json.contains("thunder")) {
        const Json& t = json["thunder"];
        if (!t.is_array() || t.size() > std::size_t(kWeatherMaxThunder))
            return state_error(source, "/thunder",
                               std::format("\"thunder\" must be a list of at most {} sound paths", kWeatherMaxThunder),
                               "Write e.g. [\"audio/thunder1.ogg\", \"audio/thunder2.ogg\"].");
        for (std::size_t i = 0; i < t.size(); ++i) {
            if (!t[i].is_string())
                return state_error(source, "/thunder/" + std::to_string(i),
                                   "a thunder entry must be a sound path (text)", "Write e.g. \"audio/thunder1.ogg\".");
            st->thunder.push_back(t[i].get<std::string>());
        }
    }
    if (json.contains("fogColor")) {
        Color c;
        std::string err;
        if (!json_to(json["fogColor"], c, &err))
            return state_error(source, "/fogColor", "\"fogColor\" is not a colour: " + err,
                               "Write [r, g, b] from 0 to 1, or a text such as \"#8090a0\".");
        st->fogColor = c;
    }
    if (json.contains("wind")) {
        Vec3 v;
        std::string err;
        if (!json_to(json["wind"], v, &err) || !std::isfinite(v.x) || !std::isfinite(v.y) || !std::isfinite(v.z))
            return state_error(
                source, "/wind", "\"wind\" is not a vector: " + err,
                "Write [x, y, z] in metres per second, e.g. [6, 0, 2]; use windSpeed to keep the direction.");
        st->wind = v;
    }
    if (json.contains("precipitationKind")) {
        const Json& k = json["precipitationKind"];
        const auto& names = kind_names();
        const auto it = k.is_string() ? std::find(names.begin(), names.end(), k.get<std::string>()) : names.end();
        if (it == names.end())
            return state_error(source, "/precipitationKind", "\"precipitationKind\" must be none, rain, snow or dust",
                               k.is_string() ? did_you_mean(k.get<std::string>(), names) : std::string());
        st->precipitationKind = PrecipitationKind(it - names.begin());
    } else if (st->precipitation > 0.0f) {
        st->precipitationKind = PrecipitationKind::Rain;
    }
    return std::shared_ptr<const WeatherState>(std::move(st));
}

namespace {
struct CacheEntry {
    std::int64_t mtime = 0;
    std::int64_t size = 0;
    std::shared_ptr<const WeatherState> doc;
};
std::mutex g_cacheMutex;
std::map<std::string, CacheEntry>& cache() {
    static auto* c = new std::map<std::string, CacheEntry>();  // leaked: a game may step while statics are destroyed
    return *c;
}
}  // namespace

Result<std::shared_ptr<const WeatherState>> load_weather_state(std::string_view pathView) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    {
        std::lock_guard lock(g_cacheMutex);
        auto it = cache().find(path);
        if (it != cache().end() && it->second.mtime == mtime && it->second.size == size) return it->second.doc;
    }
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the weather state: " + text.error().message,
                          text.error().hint.empty() ? "Weather states are *.weather.json files; check the path."
                                                    : text.error().hint);
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto parsed = parse_weather_state(*json, path);
    if (!parsed) return parsed.error();
    auto doc = std::make_shared<WeatherState>(**parsed);
    doc->mtime = mtime;
    std::shared_ptr<const WeatherState> shared = doc;
    std::lock_guard lock(g_cacheMutex);
    cache()[path] = CacheEntry{mtime, size, shared};
    return shared;
}

Result<std::shared_ptr<const WeatherState>> resolve_weather_state(std::string_view nameOrPath) {
    if (auto b = builtin_weather_state(nameOrPath)) return b;
    const bool looksLikeFile = nameOrPath.find('/') != std::string_view::npos ||
                               nameOrPath.find('\\') != std::string_view::npos ||
                               (nameOrPath.size() > 5 && nameOrPath.substr(nameOrPath.size() - 5) == ".json");
    if (looksLikeFile) return load_weather_state(nameOrPath);
    return make_error(std::format("unknown weather state '{}'", nameOrPath),
                      did_you_mean(std::string(nameOrPath), builtin_weather_state_names()) +
                          " The built-in states are clear, cloudy, rain, storm, snow, fog and sandstorm; a state of "
                          "your own is the path of a *.weather.json, e.g. \"assets/weather/monsoon.weather.json\".");
}

void clear_weather_cache() {
    std::lock_guard lock(g_cacheMutex);
    cache().clear();
}

// ------------------------------------------------------------------------------------------------- the blendable values --

namespace {

constexpr int kValueFloats = 6 * 5 + 8;
using Packed = std::array<float, kValueFloats>;

// Every float of the values in a fixed order (V is WeatherValues or const WeatherValues, F takes a float& or const float&).
template <class V, class F>
void visit_values(V& v, F&& f) {
    auto ov = [&](auto& o) {
        for (int i = 0; i < 4; ++i) f(o.av[i]);
        f(o.a);
    };
    ov(v.cloudCoverage);
    ov(v.cloudDensity);
    ov(v.fogColor);
    ov(v.wind);
    ov(v.windSpeed);
    ov(v.windGust);
    f(v.fogDensity);
    f(v.exposure);
    f(v.sunDim);
    f(v.precipitation);
    f(v.wetness);
    f(v.snowCover);
    f(v.puddles);
    f(v.lightning);
}

Packed pack(const WeatherValues& v) {
    Packed p{};
    int i = 0;
    visit_values(v, [&](const float& x) { p[std::size_t(i++)] = x; });
    return p;
}

void set_ov(WeatherOv& o, const float* v, int n) {
    for (int i = 0; i < n; ++i) o.av[i] = v[i];
    o.a = 1.0f;
}

}  // namespace

WeatherValues weather_values_of(const WeatherState& s) {
    WeatherValues v;
    if (s.cloudCoverage) set_ov(v.cloudCoverage, &*s.cloudCoverage, 1);
    if (s.cloudDensity) set_ov(v.cloudDensity, &*s.cloudDensity, 1);
    if (s.fogColor) {
        const float c[3] = {s.fogColor->r, s.fogColor->g, s.fogColor->b};
        set_ov(v.fogColor, c, 3);
    }
    if (s.wind) {
        const float w[3] = {s.wind->x, s.wind->y, s.wind->z};
        set_ov(v.wind, w, 3);
    }
    if (s.windSpeed) set_ov(v.windSpeed, &*s.windSpeed, 1);
    if (s.windGust) set_ov(v.windGust, &*s.windGust, 1);
    v.fogDensity = s.fogDensity;
    v.exposure = s.exposure;
    v.sunDim = s.sunDim;
    v.precipitation = s.precipitation;
    v.kind = s.precipitation > 0.0f ? s.precipitationKind : PrecipitationKind::None;
    v.wetness = s.wetness;
    v.snowCover = s.snowCover;
    v.puddles = s.puddles;
    v.lightning = s.lightning;
    return v;
}

WeatherValues lerp_weather_values(const WeatherValues& a, const WeatherValues& b, float t) {
    t = sat01(t);
    const Packed pa = pack(a), pb = pack(b);
    WeatherValues r;
    int i = 0;
    // a * (1 - t) + b * t: exactly `a` at 0 and exactly `b` at 1.
    visit_values(r, [&](float& x) {
        x = pa[std::size_t(i)] * (1.0f - t) + pb[std::size_t(i)] * t;
        ++i;
    });
    const float wa = (1.0f - t) * a.precipitation, wb = t * b.precipitation;
    r.kind = (wb > wa || (wb == wa && t >= 0.5f)) ? b.kind : a.kind;
    if (!(r.precipitation > 0.0f)) r.kind = PrecipitationKind::None;
    return r;
}

// ------------------------------------------------------------------------------------------------------------------ region --

float weather_region_influence(const Weather& w, const Mat4& m, Vec3 point, bool perspective) {
    if (w.shape == PostShape::Global) return 1.0f;
    const Vec3 axes[3] = {m.transform_dir({1, 0, 0}), m.transform_dir({0, 1, 0}), m.transform_dir({0, 0, 1})};
    float scale[3];
    for (int i = 0; i < 3; ++i) scale[i] = length(axes[i]);
    const Vec3 d = point - m.translation();
    const float size[3] = {std::fabs(w.size.x), std::fabs(w.size.y), std::fabs(w.size.z)};
    if (!std::isfinite(d.x) || !std::isfinite(d.y) || !std::isfinite(d.z)) return 0.0f;
    for (int i = 0; i < 3; ++i)
        if (!std::isfinite(scale[i]) || !std::isfinite(size[i])) return 0.0f;
    float local[3];
    for (int i = 0; i < 3; ++i) local[i] = scale[i] > kEpsilon ? dot(d, axes[i]) / scale[i] : 0.0f;
    if (!perspective) local[2] = 0.0f;
    float dist = 0.0f;  // world units from the point to the shape, 0 inside
    switch (w.shape) {
        case PostShape::Box: {
            float sq = 0.0f;
            for (int i = 0; i < (perspective ? 3 : 2); ++i) {
                const float over = std::fabs(local[i]) - size[i] * scale[i] * 0.5f;
                if (over > 0.0f) sq += over * over;
            }
            dist = std::sqrt(sq);
            break;
        }
        case PostShape::Circle: {
            const float radius = size[0] * std::max(scale[0], scale[1]);
            dist = std::max(0.0f, std::sqrt(local[0] * local[0] + local[1] * local[1]) - radius);
            break;
        }
        case PostShape::Sphere: {
            const float radius =
                size[0] * (perspective ? std::max({scale[0], scale[1], scale[2]}) : std::max(scale[0], scale[1]));
            dist = std::max(0.0f, std::sqrt(local[0] * local[0] + local[1] * local[1] + local[2] * local[2]) - radius);
            break;
        }
        case PostShape::Global: break;
    }
    if (!(dist > 0.0f)) return 1.0f;
    const float blend = std::isfinite(w.blendDistance) ? w.blendDistance : 0.0f;
    if (blend <= 0.0f) return 0.0f;
    return std::clamp(1.0f - dist / blend, 0.0f, 1.0f);
}

// --------------------------------------------------------------------------------------------------------------- the fields --

namespace {

bool usable(const World& w, Entity e) { return !e.is_null() && w.alive(e) && !w.pending_destroy(e); }

enum Field {
    SunIntensity,
    MoonIntensity,
    Ambient,
    FogColor,
    FogDensity,
    CloudCoverage,
    CloudDensity,
    SkyExposure,
    Wind,
    WindGust,
    kFields
};
const char* const kFieldNames[kFields] = {"sunIntensity",  "moonIntensity", "ambientLight", "fogColor", "fogDensity",
                                          "cloudCoverage", "cloudDensity",  "skyExposure",  "wind",     "windGust"};

struct Targets {
    Light* sun = nullptr;
    Light* moon = nullptr;
    SceneSettings* ss = nullptr;
};

int read_field(Field f, const Targets& t, float out[4]) {
    auto col = [&](const Color& c) {
        out[0] = c.r;
        out[1] = c.g;
        out[2] = c.b;
        out[3] = c.a;
        return 4;
    };
    auto one = [&](float v) {
        out[0] = v;
        return 1;
    };
    switch (f) {
        case SunIntensity: return t.sun ? one(t.sun->intensity) : 0;
        case MoonIntensity: return t.moon ? one(t.moon->intensity) : 0;
        case Ambient: return col(t.ss->ambientLight);
        case FogColor: return col(t.ss->fogColor);
        case FogDensity: return one(t.ss->fogDensity);
        case CloudCoverage: return one(t.ss->cloudCoverage);
        case CloudDensity: return one(t.ss->cloudDensity);
        case SkyExposure: return one(t.ss->skyExposure);
        case Wind:
            out[0] = t.ss->wind.x;
            out[1] = t.ss->wind.y;
            out[2] = t.ss->wind.z;
            return 3;
        case WindGust: return one(t.ss->windGust);
        default: return 0;
    }
}
void write_field(Field f, Targets& t, const float v[4]) {
    switch (f) {
        case SunIntensity: t.sun->intensity = v[0]; break;
        case MoonIntensity: t.moon->intensity = v[0]; break;
        case Ambient: t.ss->ambientLight = Color{v[0], v[1], v[2], v[3]}; break;
        case FogColor: t.ss->fogColor = Color{v[0], v[1], v[2], v[3]}; break;
        case FogDensity: t.ss->fogDensity = v[0]; break;
        case CloudCoverage: t.ss->cloudCoverage = v[0]; break;
        case CloudDensity: t.ss->cloudDensity = v[0]; break;
        case SkyExposure: t.ss->skyExposure = v[0]; break;
        case Wind: t.ss->wind = Vec3{v[0], v[1], v[2]}; break;
        case WindGust: t.ss->windGust = v[0]; break;
        default: break;
    }
}

Targets targets_of(World& world, const WeatherStore& st) {
    return Targets{usable(world, st.sun) ? world.get<Light>(st.sun) : nullptr,
                   usable(world, st.moon) ? world.get<Light>(st.moon) : nullptr, &world.settings()};
}

// The base and the written value of every driven field as float bits (a saved game keeps them).
Json outdoor_to_json(const OutdoorState& st) {
    Json out = Json::object();
    for (const auto& [name, slot] : st.slots) {
        if (!slot.known || !slot.driven) continue;
        Json b = Json::array(), w = Json::array();
        for (int i = 0; i < 4; ++i) {
            std::uint32_t bb, ww;
            std::memcpy(&bb, &slot.base[i], 4);
            std::memcpy(&ww, &slot.written[i], 4);
            b.push_back(bb);
            w.push_back(ww);
        }
        out[name] = Json::object({{"base", std::move(b)}, {"written", std::move(w)}});
    }
    return out;
}

void outdoor_from_json(const Json& j, OutdoorState& st) {
    st.clear();
    if (!j.is_object()) return;
    for (int f = 0; f < kFields; ++f) {
        const auto it = j.find(kFieldNames[f]);
        if (it == j.end() || !it->is_object() || !it->contains("base") || !it->contains("written")) continue;
        const Json& b = (*it)["base"];
        const Json& w = (*it)["written"];
        if (!b.is_array() || !w.is_array() || b.size() != 4 || w.size() != 4) continue;
        OutdoorSlot slot;
        bool ok = true;
        for (int i = 0; i < 4; ++i) {
            if (!b[i].is_number_unsigned() || !w[i].is_number_unsigned()) {
                ok = false;
                break;
            }
            const std::uint32_t bb = std::uint32_t(b[i].get<std::uint64_t>()),
                                ww = std::uint32_t(w[i].get<std::uint64_t>());
            std::memcpy(&slot.base[i], &bb, 4);
            std::memcpy(&slot.written[i], &ww, 4);
        }
        if (!ok) continue;
        slot.known = true;
        slot.driven = true;
        st.slot(kFieldNames[f]) = slot;
    }
}

struct Item {
    Entity entity;
    Weather* w;
};

// The Weather components that drive: alive, enabled and active in the hierarchy.
std::vector<Item> active_weathers(World& world, const TypeInfo* type, bool& anyDisabled) {
    std::vector<Item> items;
    for (Entity e : world.entities_with(type)) {
        if (!usable(world, e)) continue;
        Weather* w = world.get<Weather>(e);
        if (!w) continue;
        if (!w->enabled || !world.active_in_hierarchy(e)) {
            anyDisabled = true;
            continue;
        }
        items.push_back({e, w});
    }
    std::sort(items.begin(), items.end(), [&](const Item& a, const Item& b) {
        if (a.w->priority != b.w->priority) return a.w->priority < b.w->priority;
        const std::string& ia = world.id_of(a.entity);
        const std::string& ib = world.id_of(b.entity);
        if (ia != ib) return ia < ib;
        return a.entity.bits() < b.entity.bits();
    });
    return items;
}

TimeOfDay* active_time_of_day(World& world) {
    const TypeInfo* tt = World::type_of_or_null<TimeOfDay>();
    if (!tt || world.count(tt) == 0) return nullptr;
    for (Entity e : world.entities_with(tt))
        if (usable(world, e) && world.active_in_hierarchy(e)) return world.get<TimeOfDay>(e);
    return nullptr;
}

void lights_of(World& world, const Weather& w, Entity& sun, Entity& moon) {
    TimeOfDay* tod = active_time_of_day(world);
    sun = usable(world, w.sun) ? w.sun : (tod && usable(world, tod->sun) ? tod->sun : kNullEntity);
    moon = usable(world, w.moon) ? w.moon : (tod && usable(world, tod->moon) ? tod->moon : kNullEntity);
    if (!sun.is_null() && !world.get<Light>(sun)) sun = kNullEntity;
    if (!moon.is_null() && !world.get<Light>(moon)) moon = kNullEntity;
}

// Reads the slots a saved game kept. Once per world (World::clear() starts it again).
void ensure_loaded(World& world, WeatherStore& st) {
    if (st.seen) return;
    const TypeInfo* type = World::type_of_or_null<Weather>();
    if (!type || world.count(type) == 0) return;
    st.seen = true;
    // The saved base is on the first Weather that drove, which may be disabled now (a loaded game whose Weather is switched off
    // keeps its saved base, so the authored values come back the first step and again if it is enabled later).
    bool anyDisabled = false;
    const std::vector<Item> items = active_weathers(world, type, anyDisabled);
    Weather* holder = nullptr;
    Weather* any = nullptr;
    auto consider = [&](Weather* w) {
        if (!any) any = w;
        if (!holder && w->outdoorBase.is_object() && !w->outdoorBase.empty()) holder = w;
    };
    for (const Item& it : items) consider(it.w);
    if (!holder)
        for (Entity e : world.entities_with(type))
            if (usable(world, e))
                if (Weather* w = world.get<Weather>(e)) consider(w);
    if (holder) {
        outdoor_from_json(holder->outdoorBase, st.outdoor);
        st.applied = !st.outdoor.empty();
        st.justLoaded = st.applied;
    }
    if (any) lights_of(world, items.empty() ? *any : *items[0].w, st.sun, st.moon);
}

// Puts back the base of every field whose value is still what Weather wrote (a loaded game: within the rounding of the file).
void undo_slots(World& world, WeatherStore& st) {
    if (!st.applied) return;
    Targets t = targets_of(world, st);
    for (int i = 0; i < kFields; ++i) {
        auto it = st.outdoor.slots.find(kFieldNames[i]);
        if (it == st.outdoor.slots.end() || !it->second.known) continue;
        float cur[4];
        const int n = read_field(Field(i), t, cur);
        if (n <= 0) continue;
        bool same = std::memcmp(cur, it->second.written, sizeof(float) * std::size_t(n)) == 0;
        if (!same && st.justLoaded) {
            same = true;
            for (int k = 0; k < n; ++k) same = same && std::abs(cur[k] - it->second.written[k]) <= 0.01f;
        }
        if (same) write_field(Field(i), t, it->second.base);
    }
    st.applied = false;
    st.justLoaded = false;
}

void release_store(World& world, WeatherStore& st) {
    undo_slots(world, st);
    st.outdoor.clear();
    st.output = WeatherOutput{};
    st.sun = st.moon = kNullEntity;
    st.base = kNullEntity;
    st.applied = false;
}

// -------------------------------------------------------------------------------------------------------- random streams --
struct Stream {
    std::uint64_t& s;
    std::uint32_t next() {
        s += 0x9E3779B97F4A7C15ULL;
        std::uint64_t z = s;
        z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
        z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
        z ^= z >> 31;
        return std::uint32_t(z >> 32);
    }
    float unit() { return float(next() >> 8) * (1.0f / 16777216.0f); }  // [0, 1)
};

void seed_streams(WeatherRuntime& rt, std::int32_t seed) {
    rt.rngPick = ((std::uint64_t(std::uint32_t(seed)) << 1) | 1ULL) * 0x9E3779B97F4A7C15ULL;
    rt.rngLight = rt.rngPick ^ 0xD1B54A32D192ED03ULL;
    rt.seedUsed = seed;
}

// ------------------------------------------------------------------------------------------------------------- the state --
Json floats_json(const WeatherValues& v) {
    Json a = Json::array();
    visit_values(v, [&](const float& x) { a.push_back(double(x)); });
    a.push_back(int(v.kind));
    return a;
}
bool floats_from_json(const Json& j, WeatherValues& v) {
    if (!j.is_array() || j.size() != std::size_t(kValueFloats + 1)) return false;
    for (const Json& x : j)
        if (!x.is_number()) return false;
    std::size_t i = 0;
    visit_values(v, [&](float& x) { x = float(j[i++].get<double>()); });
    const int kind = int(std::clamp(j[i].get<double>(), 0.0, 3.0));
    v.kind = PrecipitationKind(kind);
    return true;
}
Json words_json(std::uint64_t v) { return Json::array({std::uint32_t(v & 0xFFFFFFFFu), std::uint32_t(v >> 32)}); }
bool words_from_json(const Json& j, std::uint64_t& out) {
    if (!j.is_array() || j.size() != 2 || !j[0].is_number_unsigned() || !j[1].is_number_unsigned()) return false;
    out = std::uint64_t(j[0].get<std::uint64_t>() & 0xFFFFFFFFu) | (std::uint64_t(j[1].get<std::uint64_t>()) << 32);
    return true;
}

Json runtime_to_json(const WeatherRuntime& rt) {
    Json j = Json::object();
    j["init"] = rt.initialized;
    j["from"] = floats_json(rt.from);
    j["to"] = floats_json(rt.to);
    j["fromName"] = rt.fromName;
    j["toName"] = rt.toName;
    j["blending"] = rt.blending;
    j["elapsed"] = double(rt.elapsed);
    j["duration"] = double(rt.duration);
    j["wetness"] = double(rt.wetness);
    j["snowCover"] = double(rt.snowCover);
    j["puddles"] = double(rt.puddles);
    j["flash"] = double(rt.flash);
    j["lightAcc"] = double(rt.lightAcc);
    j["lightThreshold"] = double(rt.lightThreshold);
    j["rngPick"] = words_json(rt.rngPick);
    j["rngLight"] = words_json(rt.rngLight);
    j["seedUsed"] = rt.seedUsed;
    j["remaining"] = double(rt.seededRemaining);
    j["scheduleIndex"] = rt.scheduleIndex;
    j["clock"] = rt.clock;
    j["lastWritten"] = rt.lastWritten;
    return j;
}

void runtime_from_json(const Json& j, WeatherRuntime& rt) {
    if (!j.is_object() || !j.contains("init") || !j["init"].is_boolean() || !j["init"].get<bool>()) return;
    WeatherRuntime r = rt;
    auto num = [&](const char* key, auto& out) {
        const auto it = j.find(key);
        if (it != j.end() && it->is_number())
            out = static_cast<std::remove_reference_t<decltype(out)>>(it->template get<double>());
    };
    auto str = [&](const char* key, std::string& out) {
        const auto it = j.find(key);
        if (it != j.end() && it->is_string()) out = it->template get<std::string>();
    };
    bool ok = j.contains("from") && j.contains("to") && floats_from_json(j["from"], r.from) &&
              floats_from_json(j["to"], r.to) && j.contains("rngPick") && words_from_json(j["rngPick"], r.rngPick) &&
              j.contains("rngLight") && words_from_json(j["rngLight"], r.rngLight);
    if (!ok) return;  // a state this version cannot read: start again from the component's `state`
    str("fromName", r.fromName);
    str("toName", r.toName);
    str("lastWritten", r.lastWritten);
    if (const auto it = j.find("blending"); it != j.end() && it->is_boolean()) r.blending = it->get<bool>();
    num("elapsed", r.elapsed);
    num("duration", r.duration);
    num("wetness", r.wetness);
    num("snowCover", r.snowCover);
    num("puddles", r.puddles);
    num("flash", r.flash);
    num("lightAcc", r.lightAcc);
    num("lightThreshold", r.lightThreshold);
    num("seedUsed", r.seedUsed);
    num("remaining", r.seededRemaining);
    num("scheduleIndex", r.scheduleIndex);
    num("clock", r.clock);
    if (r.toName.empty()) return;
    r.initialized = true;
    r.docMtime = r.docSize = -1;
    rt = std::move(r);
}

// ----------------------------------------------------------------------------------------------------------------- picking --
struct ScheduleEntry {
    double hour = 0.0;
    std::string state;
};

std::vector<ScheduleEntry> parse_schedule(const Json& j) {
    std::vector<ScheduleEntry> out;
    if (!j.is_array()) return out;
    for (const Json& e : j) {
        if (int(out.size()) >= kWeatherMaxScheduleEntries) break;
        if (!e.is_object() || !e.contains("hour") || !e["hour"].is_number() || !e.contains("state") ||
            !e["state"].is_string())
            continue;
        const double h = e["hour"].get<double>();
        if (!std::isfinite(h) || h < 0.0 || h >= 24.0) continue;
        out.push_back({h, e["state"].get<std::string>()});
    }
    std::stable_sort(out.begin(), out.end(),
                     [](const ScheduleEntry& a, const ScheduleEntry& b) { return a.hour < b.hour; });
    return out;
}

// The entry in force at `hour`: the last one at or before it, or the last of the day before.
int schedule_index(const std::vector<ScheduleEntry>& s, double hour) {
    if (s.empty()) return -1;
    int idx = int(s.size()) - 1;
    for (int i = 0; i < int(s.size()); ++i)
        if (s[std::size_t(i)].hour <= hour) idx = i;
    return idx;
}

// The state a seeded Weather moves to next (two numbers from its stream: the state and, in the caller, the duration).
std::string pick_pool(Weather& w, Stream& stream) {
    struct P {
        std::string state;
        double weight;
    };
    std::vector<P> items;
    double total = 0.0;
    if (w.pool.is_array())
        for (const Json& e : w.pool) {
            if (int(items.size()) >= kWeatherMaxPoolEntries) break;
            if (!e.is_object() || !e.contains("state") || !e["state"].is_string()) continue;
            double wt = 1.0;
            if (e.contains("weight")) {
                if (!e["weight"].is_number() || !std::isfinite(e["weight"].get<double>()) ||
                    e["weight"].get<double>() < 0.0)
                    continue;
                wt = e["weight"].get<double>();
            }
            items.push_back({e["state"].get<std::string>(), wt});
            total += wt;
        }
    if (items.empty() || !(total > 0.0)) {
        if (!w.rt.warnedPool) {
            w.rt.warnedPool = true;
            FA_WARN(
                "weather",
                "Weather.mode is seeded but Weather.pool has no state with a weight above 0, so the weather stays as "
                "it is. "
                "Hint: set pool to [{{\"state\": \"clear\", \"weight\": 3}}, {{\"state\": \"rain\", \"weight\": 1}}].");
        }
        return {};
    }
    double r = double(stream.unit()) * total;
    for (const P& p : items) {
        if (r < p.weight) return p.state;
        r -= p.weight;
    }
    return items.back().state;
}

// ------------------------------------------------------------------------------------------------------------------ tick --
struct Ctx {
    World& world;
    Entity entity;
    Weather& w;
    WeatherRuntime& rt;
};

WeatherValues blend_now(const WeatherRuntime& rt) {
    if (!rt.blending) return rt.to;
    return lerp_weather_values(rt.from, rt.to, smooth01(rt.duration > 0.0f ? rt.elapsed / rt.duration : 1.0f));
}

void send_event(Ctx& c, const char* name, Json data) {
    c.world.events().game.push_back(GameEvent{name, std::move(data), c.entity});
}

void adopt_doc(WeatherRuntime& rt, const std::string& name, std::shared_ptr<const WeatherState> doc) {
    rt.doc = std::move(doc);
    rt.docTried = true;
    if (builtin_weather_state(name)) {
        rt.docMtime = rt.docSize = -1;
    } else {
        rt.docMtime = fs::modified_time(name);
        rt.docSize = fs::file_size(name);
    }
    rt.sinceDocCheck = 0;
}

// Starts blending to `name`. False (nothing changed) when the state cannot be loaded.
bool begin_blend(Ctx& c, const std::string& name, bool instant) {
    WeatherRuntime& rt = c.rt;
    auto doc = resolve_weather_state(name);
    if (!doc) {
        FA_WARN("weather", "Weather.state \"{}\": {} Hint: {} The weather stays {}.", name, doc.error().message,
                doc.error().hint, rt.toName.empty() ? std::string("clear") : "\"" + rt.toName + "\"");
        return false;
    }
    const WeatherValues target = weather_values_of(**doc);
    const bool announce = rt.initialized;
    const std::string previous = rt.toName;
    if (!rt.initialized || instant || !(c.w.transition > 0.0f)) {
        rt.from = rt.to = target;
        rt.blending = false;
        rt.elapsed = rt.duration = 0.0f;
    } else {
        rt.from = blend_now(rt);
        rt.to = target;
        rt.blending = true;
        rt.elapsed = 0.0f;
        rt.duration = c.w.transition;
    }
    rt.fromName = previous;
    rt.fromDoc = rt.blending ? rt.doc : nullptr;
    rt.fromDocTried = rt.blending && rt.doc;
    rt.toName = name;
    adopt_doc(rt, name, *doc);
    if (announce) {
        send_event(c, "weather.changed",
                   Json::object({{"state", name},
                                 {"previous", previous},
                                 {"transition", double(rt.blending ? rt.duration : 0.0f)},
                                 {"region", c.w.shape != PostShape::Global}}));
        if (!rt.blending) send_event(c, "weather.settled", Json::object({{"state", name}}));
    }
    return true;
}

// The document of the target changed on disk: a good one replaces it, a broken one keeps the previous document.
void check_doc(Ctx& c) {
    WeatherRuntime& rt = c.rt;
    if (rt.toName.empty()) return;
    if (builtin_weather_state(rt.toName)) {
        if (!rt.doc) rt.doc = builtin_weather_state(rt.toName);
        return;
    }
    // The file is looked at every 60 steps, and read again only when its time or size changed. A document that was never read (a
    // loaded game) is tried at once; if that fails, it is tried again only when the file changes.
    if (rt.docTried && ++rt.sinceDocCheck < 60) return;
    rt.sinceDocCheck = 0;
    const std::int64_t mtime = fs::modified_time(rt.toName), size = fs::file_size(rt.toName);
    if (rt.docTried && mtime == rt.docMtime && size == rt.docSize) return;
    rt.docTried = true;
    rt.docMtime = mtime;
    rt.docSize = size;
    auto loaded = load_weather_state(rt.toName);
    if (!loaded) {
        FA_WARN("weather", "Weather.state: {} Hint: {} {}", loaded.error().message, loaded.error().hint,
                rt.doc ? "The previous document is kept until the file is fixed."
                       : "The saved values of the state are kept until the file is fixed.");
        return;
    }
    rt.doc = *loaded;
    const WeatherValues target = weather_values_of(**loaded);
    rt.to = target;
    if (!rt.blending) rt.from = target;
}

void approach(float& v, float target, float rise, float fall, float dt) {
    rise = std::max(0.0f, rise);
    fall = std::max(0.0f, fall);
    if (target > v)
        v = std::min(target, v + rise * dt);
    else
        v = std::max(target, v - fall * dt);
}

// Advances one Weather by dt. `hour` is the hour of the day the schedule reads.
void tick(Ctx& c, float dt, double hour) {
    Weather& w = c.w;
    WeatherRuntime& rt = c.rt;
    if (!rt.seen) {
        rt.seen = true;
        runtime_from_json(w.weatherState, rt);
        if (!rt.initialized) seed_streams(rt, w.seed);
    }
    if (rt.initialized) check_doc(c);
    rt.clock += double(dt);

    if (!rt.initialized) {
        // The first step: start in the state the mode picks, with no blend and no events.
        std::string first = w.state;
        if (w.mode == WeatherMode::Schedule) {
            const auto sched = parse_schedule(w.schedule);
            const int idx = schedule_index(sched, hour);
            if (idx >= 0) {
                first = sched[std::size_t(idx)].state;
                rt.scheduleIndex = idx;
            }
        } else if (w.mode == WeatherMode::Seeded) {
            Stream pick{rt.rngPick};
            const std::string p = pick_pool(w, pick);
            if (!p.empty()) first = p;
            const float lo = std::max(0.0f, w.minDuration), hi = std::max(lo, w.maxDuration);
            rt.seededRemaining = std::max(0.5f, lo + (hi - lo) * pick.unit());
        }
        if (!begin_blend(c, first, true)) {
            if (!begin_blend(c, "clear", true)) return;
        }
        rt.initialized = true;
        rt.wetness = rt.to.wetness;
        rt.snowCover = rt.to.snowCover;
        rt.puddles = rt.to.puddles;
        Stream light{rt.rngLight};
        rt.lightThreshold = 0.5f + light.unit();
        w.state = rt.toName;
        rt.lastWritten = rt.toName;
    } else {
        if (w.seed != rt.seedUsed) seed_streams(rt, w.seed);
        std::string desired;
        if (w.state != rt.lastWritten) {
            desired = w.state;  // a script or the editor asked for it
        } else if (w.mode == WeatherMode::Schedule) {
            const auto sched = parse_schedule(w.schedule);
            const int idx = schedule_index(sched, hour);
            if (idx >= 0 && idx != rt.scheduleIndex) {
                desired = sched[std::size_t(idx)].state;
                rt.scheduleIndex = idx;
            } else if (idx < 0 && !rt.warnedSchedule) {
                rt.warnedSchedule = true;
                FA_WARN(
                    "weather",
                    "Weather.mode is schedule but Weather.schedule has no valid entry, so the weather stays as it is. "
                    "Hint: set schedule to [{{\"hour\": 6, \"state\": \"clear\"}}, {{\"hour\": 15, \"state\": "
                    "\"rain\"}}].");
            }
        } else if (w.mode == WeatherMode::Seeded) {
            rt.seededRemaining -= dt;
            if (rt.seededRemaining <= 0.0f) {
                Stream pick{rt.rngPick};
                desired = pick_pool(w, pick);
                const float lo = std::max(0.0f, w.minDuration), hi = std::max(lo, w.maxDuration);
                rt.seededRemaining = std::max(0.5f, lo + (hi - lo) * pick.unit());
            }
        }
        if (!desired.empty() && desired != rt.toName) begin_blend(c, desired, false);
        w.state = rt.toName;
        rt.lastWritten = rt.toName;
    }

    if (rt.blending) {
        rt.elapsed += dt;
        if (rt.elapsed >= rt.duration) {
            rt.blending = false;
            rt.fromDoc = nullptr;
            rt.from = rt.to;
            rt.elapsed = 0.0f;
            send_event(c, "weather.settled", Json::object({{"state", rt.toName}}));
        }
    }
    WeatherValues cur = blend_now(rt);

    approach(rt.wetness, cur.wetness, w.wetnessRise, w.wetnessFall, dt);
    approach(rt.snowCover, cur.snowCover, w.snowRise, w.snowFall, dt);
    approach(rt.puddles, cur.puddles, w.puddleRise, w.puddleFall, dt);
    cur.wetness = rt.wetness;
    cur.snowCover = rt.snowCover;
    cur.puddles = rt.puddles;

    // Lightning: flashes owed grow with the rate; each flash takes its threshold from the lightning stream.
    rt.flash = std::max(0.0f, rt.flash - dt / kWeatherFlashSeconds);
    if (cur.lightning > 0.0f && dt > 0.0f) {
        rt.lightAcc += cur.lightning / 60.0f * dt;
        if (rt.lightAcc >= rt.lightThreshold) {
            Stream light{rt.rngLight};
            rt.lightAcc -= rt.lightThreshold;
            rt.lightThreshold = 0.5f + light.unit();
            const float strength = 0.6f + 0.4f * light.unit();
            rt.flash = strength;
            // How far the strike is and which thunder clip answers it: two more numbers of the same stream, so the sound is
            // the same on every run and platform.
            const float distance = light.unit();
            const float pick = light.unit();
            if (rt.strength > 0.0f)
                send_event(c, "weather.lightning",
                           Json::object({{"strength", std::round(double(strength) * 1000.0) / 1000.0},
                                         {"distance", std::round(double(distance) * 1000.0) / 1000.0},
                                         {"pick", std::round(double(pick) * 1000.0) / 1000.0},
                                         {"state", rt.toName}}));
        }
    }
    rt.current = cur;
    w.weatherState = runtime_to_json(rt);
}

// The active camera: the primary one with the lowest depth.
bool camera_point(World& world, Vec3& point, bool& perspective) {
    const TypeInfo* ct = World::type_of_or_null<Camera>();
    if (!ct || world.count(ct) == 0) return false;
    bool found = false;
    int bestDepth = 0;
    for (Entity e : world.entities_with(ct)) {
        if (!usable(world, e) || !world.active_in_hierarchy(e)) continue;
        const Camera* cam = world.get<Camera>(e);
        if (!cam || !cam->primary) continue;
        if (found && cam->depth >= bestDepth) continue;
        found = true;
        bestDepth = cam->depth;
        point = world.world_matrix(e).translation();
        perspective = cam->projection == Projection::Perspective;
    }
    return found;
}

// ------------------------------------------------------------------------------------------------------------------ ambience --
// The beds of every Weather folded like the values: no allocation (the strings are views of documents and components that outlive
// the step).
struct BedMix {
    struct Entry {
        std::string_view clip, bus;
        float volume = 0.0f;
    };
    std::array<Entry, 2 * kWeatherMaxBeds> items;
    int count = 0;
    void scale(float k) {
        for (int i = 0; i < count; ++i) items[std::size_t(i)].volume *= k;
    }
    void add(std::string_view clip, std::string_view bus, float volume) {
        if (clip.empty() || !(volume > 0.0f)) return;
        for (int i = 0; i < count; ++i)
            if (items[std::size_t(i)].clip == clip) {
                items[std::size_t(i)].volume += volume;
                return;
            }
        if (count < int(items.size())) items[std::size_t(count++)] = Entry{clip, bus, volume};
    }
};

void sort_beds(BedMix& m) {
    std::stable_sort(m.items.begin(), m.items.begin() + m.count,
                     [](const BedMix::Entry& a, const BedMix::Entry& b) { return a.volume > b.volume; });
    if (m.count > kWeatherMaxBeds) m.count = kWeatherMaxBeds;
}

// The bed of one state for a Weather: the clip and its level (0..1), or an empty clip.
void bed_of(const Weather& w, const WeatherState& doc, std::string_view name, std::string_view& clip, float& level) {
    clip = {};
    level = 0.0f;
    float volume = doc.ambienceVolume;
    if (w.ambienceClips.is_object()) {
        for (auto it = w.ambienceClips.begin(); it != w.ambienceClips.end(); ++it) {
            if (it.key() != name) continue;
            const Json& e = *it;
            if (e.is_string()) {
                clip = e.get_ref<const std::string&>();
            } else if (e.is_object() && e.contains("clip") && e["clip"].is_string()) {
                clip = e["clip"].get_ref<const std::string&>();
                if (e.contains("volume") && e["volume"].is_number()) volume = sat01(float(e["volume"].get<double>()));
            }  // false, null or anything else: this state has no bed
            if (clip.empty()) return;
            break;
        }
    }
    if (clip.empty()) clip = doc.ambience;
    if (clip.empty()) return;
    float drive = 1.0f;
    if (doc.precipitation > 0.0f) {
        drive = 0.35f + 0.65f * sat01(doc.precipitation);
    } else if (doc.windSpeed && *doc.windSpeed > 0.0f) {
        drive = 0.35f + 0.65f * sat01(*doc.windSpeed / 20.0f);
    }
    level = sat01(volume) * sat01(w.ambienceVolume) * drive;
}

// Folds one Weather's beds over the ones before it: they keep (1 - s) of their level, this one adds s of its own. During a blend the
// bed of the old state fades out as the one of the new state fades in.
void add_beds(World& world, Weather& w, float s, BedMix& mix) {
    mix.scale(1.0f - s);
    if (!w.ambience || !(s > 0.0f)) return;
    WeatherRuntime& rt = w.rt;
    float t = 1.0f;
    if (rt.blending) t = smooth01(rt.duration > 0.0f ? rt.elapsed / rt.duration : 1.0f);
    std::string_view clip;
    float level = 0.0f;
    if (rt.doc) {
        bed_of(w, *rt.doc, rt.toName, clip, level);
        mix.add(clip, w.ambienceBus, level * s * t);
    }
    if (rt.blending && t < 1.0f) {
        if (!rt.fromDoc && !rt.fromDocTried) {  // a loaded game: the old document is read once
            rt.fromDocTried = true;
            if (auto d = resolve_weather_state(rt.fromName)) rt.fromDoc = *d;
        }
        if (rt.fromDoc) {
            bed_of(w, *rt.fromDoc, rt.fromName, clip, level);
            mix.add(clip, w.ambienceBus, level * s * (1.0f - t));
        }
    }
    (void)world;
}

}  // namespace

// ----------------------------------------------------------------------------------------------------------------- system --

void weather_undo_frame(World& world) {
    WeatherStore& st = weather_store(world);
    if (!st.seen) ensure_loaded(world, st);
    undo_slots(world, st);
}

void update_weather(World& world, float dt) {
    WeatherStore& store = weather_store(world);
    const TypeInfo* type = World::type_of_or_null<Weather>();
    if (!type || world.count(type) == 0) {
        if (store.applied || !store.outdoor.empty() || store.output.active) release_store(world, store);
        return;
    }
    ensure_loaded(world, store);
    bool anyDisabled = false;
    const std::vector<Item> items = active_weathers(world, type, anyDisabled);
    if (items.empty()) {
        release_store(world, store);
        for (Entity e : world.entities_with(type))
            if (Weather* w = world.get<Weather>(e); w && !w->outdoorBase.empty()) w->outdoorBase = Json::object();
        return;
    }
    undo_slots(world, store);
    if (!(dt > 0.0f) || !std::isfinite(dt)) dt = 0.0f;

    // The strength of every Weather at the camera: weight * influence.
    Vec3 camPos{0, 0, 0};
    bool camPerspective = true;
    bool needCamera = false;
    for (const Item& it : items) needCamera = needCamera || it.w->shape != PostShape::Global;
    if (needCamera && !camera_point(world, camPos, camPerspective)) camPos = Vec3{0, 0, 0};
    for (const Item& it : items) {
        const float influence = weather_region_influence(*it.w, world.world_matrix(it.entity), camPos, camPerspective);
        it.w->rt.strength = sat01(it.w->weight) * influence;
    }

    TimeOfDay* tod = active_time_of_day(world);
    for (const Item& it : items) {
        const double hour =
            tod ? double(tod->time) : std::fmod(it.w->rt.clock / std::max(double(it.w->dayLength), 1e-3) * 24.0, 24.0);
        Ctx c{world, it.entity, *it.w, it.w->rt};
        tick(c, dt, hour);
    }

    // The fold: the base first, then each Weather over it by its strength, ascending priority.
    WeatherValues mix;
    float flash = 0.0f;
    float bestStrength = 0.0f;
    std::string stateName = items[0].w->rt.toName;
    BedMix o_beds;
    for (const Item& it : items) {
        const float s = it.w->rt.strength;
        if (!(s > 0.0f)) continue;
        mix = lerp_weather_values(mix, it.w->rt.current, s);
        flash = std::max(flash, it.w->rt.flash * s);
        if (s >= bestStrength) {  // the strongest; of equal ones the later by priority
            bestStrength = s;
            stateName = it.w->rt.toName;
        }
        add_beds(world, *it.w, s, o_beds);
    }
    sort_beds(o_beds);

    // The lights this frame (the first Weather's `sun` and `moon`, else the TimeOfDay's).
    lights_of(world, *items[0].w, store.sun, store.moon);
    store.base = items[0].entity;
    Targets t = targets_of(world, store);
    float in[kFields][4] = {};
    int count[kFields] = {};
    for (int i = 0; i < kFields; ++i) count[i] = read_field(Field(i), t, in[i]);

    float out[kFields][4];
    std::memcpy(out, in, sizeof(out));
    auto apply1 = [&](const WeatherOv& o, float base) { return base * (1.0f - o.a) + o.av[0]; };
    out[CloudCoverage][0] = sat01(apply1(mix.cloudCoverage, in[CloudCoverage][0]));
    out[CloudDensity][0] = sat01(apply1(mix.cloudDensity, in[CloudDensity][0]));
    out[FogDensity][0] = std::clamp(in[FogDensity][0] + std::max(0.0f, mix.fogDensity), 0.0f, 10.0f);
    for (int i = 0; i < 3; ++i) out[FogColor][i] = in[FogColor][i] * (1.0f - mix.fogColor.a) + mix.fogColor.av[i];
    out[WindGust][0] = sat01(apply1(mix.windGust, in[WindGust][0]));
    out[SkyExposure][0] = in[SkyExposure][0] * float(det::f64::exp2(double(std::clamp(mix.exposure, -4.0f, 4.0f))));
    {
        float b[3];
        for (int i = 0; i < 3; ++i) b[i] = in[Wind][i] * (1.0f - mix.wind.a) + mix.wind.av[i];
        const float len = std::sqrt(b[0] * b[0] + b[1] * b[1] + b[2] * b[2]);
        if (mix.windSpeed.a > 0.0f) {
            const float speed = std::max(0.0f, len * (1.0f - mix.windSpeed.a) + mix.windSpeed.av[0]);
            const float dir[3] = {len > kEpsilon ? b[0] / len : 1.0f, len > kEpsilon ? b[1] / len : 0.0f,
                                  len > kEpsilon ? b[2] / len : 0.0f};
            for (int i = 0; i < 3; ++i) out[Wind][i] = dir[i] * speed;
        } else {
            for (int i = 0; i < 3; ++i) out[Wind][i] = b[i];
        }
    }
    const float dim = sat01(mix.sunDim);
    out[SunIntensity][0] = in[SunIntensity][0] * (1.0f - dim);
    out[MoonIntensity][0] = in[MoonIntensity][0] * (1.0f - dim);
    for (int i = 0; i < 3; ++i) out[Ambient][i] = in[Ambient][i] * (1.0f - kWeatherAmbientDim * dim);

    for (int i = 0; i < kFields; ++i) {
        const int n = count[i];
        if (n <= 0) {
            store.outdoor.slots.erase(kFieldNames[i]);
            continue;
        }
        OutdoorSlot& slot = store.outdoor.slot(kFieldNames[i]);
        std::memcpy(slot.base, in[i], sizeof(float) * std::size_t(n));
        slot.known = true;
        write_field(Field(i), t, out[i]);
        slot.wrote(out[i], n);
    }
    store.applied = true;
    store.justLoaded = false;

    WeatherOutput& o = store.output;
    o.active = true;
    o.state = stateName;
    o.precipitation = sat01(mix.precipitation);
    o.kind = o.precipitation > 0.0f ? mix.kind : PrecipitationKind::None;
    o.wetness = sat01(mix.wetness);
    o.snowCover = sat01(mix.snowCover);
    o.puddles = sat01(mix.puddles);
    o.lightningFlash = sat01(flash);
    o.wind = Vec3{out[Wind][0], out[Wind][1], out[Wind][2]};
    o.cloudCoverage = out[CloudCoverage][0];
    o.fogDensity = out[FogDensity][0];
    o.sunDim = dim;
    o.bedCount = 0;
    for (int i = 0; i < o_beds.count; ++i) {
        const BedMix::Entry& b = o_beds.items[std::size_t(i)];
        if (!(b.volume > 0.001f)) continue;
        WeatherBed& out_bed = o.beds[std::size_t(o.bedCount++)];
        out_bed.clip.assign(b.clip);
        out_bed.bus.assign(b.bus);
        out_bed.volume = std::min(1.0f, b.volume);
    }

    const Json saved = outdoor_to_json(store.outdoor);
    for (std::size_t i = 0; i < items.size(); ++i) items[i].w->outdoorBase = i == 0 ? saved : Json::object();
}

}  // namespace fa
